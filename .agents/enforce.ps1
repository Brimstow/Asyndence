# AGENTS.md Enforcement Gates - PowerShell
# Run with: powershell -ExecutionPolicy Bypass -File .agents/enforce.ps1
#
# Exit codes:
#   0 - all gates passed (warnings allowed)
#   1 - one or more violations (gate failed)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Continue"

$violations = 0
$warnings   = 0

function Write-Pass([string]$msg) { Write-Host "[PASS] $msg" -ForegroundColor Green }
function Write-Fail([string]$msg) { Write-Host "[FAIL] $msg" -ForegroundColor Red }
function Write-Warn([string]$msg) { Write-Host "[WARN] $msg" -ForegroundColor Yellow }
function Write-Info([string]$msg) { Write-Host "[INFO] $msg" -ForegroundColor Cyan }
function Write-Gate([int]$n,[string]$t) { Write-Host "`nGate ${n}: $t" -ForegroundColor Blue }

# Production source files (excludes generated, .freezed, anything under a test directory)
function Get-ProductionDartFiles {
    param([string]$Path = "lib")
    if (-not (Test-Path $Path)) { return @() }
    Get-ChildItem -Path $Path -Recurse -Filter "*.dart" -File -ErrorAction SilentlyContinue |
        Where-Object {
            $_.Name -notmatch '\.g\.dart$' -and
            $_.Name -notmatch '\.freezed\.dart$' -and
            $_.FullName -notmatch '[\\/]test[\\/]'
        }
}

Write-Host "Running AGENTS.md Enforcement Gates"   -ForegroundColor Blue
Write-Host "===================================" -ForegroundColor Blue

# ---------------------------------------------------------------------------
# Gate 1: Dependency direction
# ---------------------------------------------------------------------------
Write-Gate 1 "Dependency direction (domain layer purity)"

$domainFiles = Get-ProductionDartFiles |
    Where-Object { $_.FullName -match '[\\/]features[\\/][^\\/]+[\\/]domain[\\/]' }

$bannedDomain = [ordered]@{
    "Flutter framework"        = "import\s+'package:flutter[/_]"
    "data layer"               = "import\s+'package:[^']+/features/[^/]+/data/"
    "presentation layer"       = "import\s+'package:[^']+/features/[^/]+/presentation/"
    "Hive (data concern)"      = "import\s+'package:hive[/_]"
    "Dio/HTTP (data concern)"  = "import\s+'package:(dio|http)/"
}

$gate1Failed = $false
foreach ($label in $bannedDomain.Keys) {
    $hits = $domainFiles | Select-String -Pattern $bannedDomain[$label]
    if ($hits) {
        Write-Fail "Domain importing $label"
        $hits | Select-Object -First 5 | ForEach-Object {
            Write-Host "  $($_.Path):$($_.LineNumber)" -ForegroundColor Yellow
        }
        $gate1Failed = $true
    }
}
if (-not $gate1Failed) { Write-Pass "Domain layer is pure" } else { $violations++ }

# ---------------------------------------------------------------------------
# Gate 2: Error handling
# ---------------------------------------------------------------------------
Write-Gate 2 "Error handling (no silent failures, no print)"

$prodFiles = Get-ProductionDartFiles

# Multi-line empty catch detection
$emptyCatchHits = @()
foreach ($f in $prodFiles) {
    $content = Get-Content -Raw -LiteralPath $f.FullName -ErrorAction SilentlyContinue
    if (-not $content) { continue }
    $regex = [regex]'catch\s*\([^)]*\)\s*\{\s*\}'
    foreach ($m in $regex.Matches($content)) {
        $line = ($content.Substring(0, $m.Index) -split "`n").Count
        $emptyCatchHits += [pscustomobject]@{ Path = $f.FullName; LineNumber = $line }
    }
}
if ($emptyCatchHits) {
    Write-Fail "Empty catch blocks"
    $emptyCatchHits | Select-Object -First 5 | ForEach-Object {
        Write-Host "  $($_.Path):$($_.LineNumber)" -ForegroundColor Yellow
    }
    $violations++
} else {
    Write-Pass "No empty catch blocks"
}

# print() but NOT debugPrint, sprint, dev.print, print() inside a comment
$printHits = $prodFiles |
    Select-String -Pattern '(?<![\w.])print\s*\(' |
    Where-Object { $_.Line -notmatch '^\s*//' }
if ($printHits) {
    Write-Fail "print() statements in production code"
    $printHits | Select-Object -First 5 | ForEach-Object {
        Write-Host "  $($_.Path):$($_.LineNumber)" -ForegroundColor Yellow
    }
    $violations++
} else {
    Write-Pass "No print() statements (debugPrint and dev.log are allowed)"
}

# ---------------------------------------------------------------------------
# Gate 3: Repository implementations route through Either
# ---------------------------------------------------------------------------
Write-Gate 3 "Repository implementations don't throw out-of-band"

$repoImpls = Get-ProductionDartFiles |
    Where-Object { $_.FullName -match '[\\/]features[\\/][^\\/]+[\\/]data[\\/]repositories[\\/]' }

# Match `throw ` or `orElse: () => throw ` at start of line (after whitespace).
# Skip rethrows inside catch handlers — those are fine.
$throwHits = $repoImpls |
    Select-String -Pattern '^\s*(throw\s+|orElse:\s*\(\s*\)\s*=>\s*throw\s+)' |
    Where-Object { $_.Line -notmatch '\brethrow\b' }

if ($throwHits) {
    Write-Warn "throw statements in repository implementations (use Either<Failure, T>)"
    $throwHits | Select-Object -First 5 | ForEach-Object {
        Write-Host "  $($_.Path):$($_.LineNumber): $($_.Line.Trim())" -ForegroundColor Yellow
    }
    $warnings++
} else {
    Write-Pass "Repository implementations route errors through Either"
}

# ---------------------------------------------------------------------------
# Gate 4: Feature isolation
# ---------------------------------------------------------------------------
Write-Gate 4 "Feature isolation (no direct cross-feature imports)"

$features = Get-ChildItem -Path "lib/features" -Directory -ErrorAction SilentlyContinue
$crossFeatureCount = 0

if ($features) {
    foreach ($feature in $features) {
        $own = [regex]::Escape($feature.Name)
        $crossImports = Get-ProductionDartFiles -Path $feature.FullName |
            Select-String -Pattern "import\s+'package:[^']+/features/" |
            Where-Object { $_.Line -notmatch "/features/$own/" }
        if ($crossImports) {
            Write-Fail "Feature '$($feature.Name)' imports another feature"
            $crossImports | Select-Object -First 3 | ForEach-Object {
                Write-Host "  $($_.Path):$($_.LineNumber): $($_.Line.Trim())" -ForegroundColor Yellow
            }
            $crossFeatureCount++
        }
    }
}

if ($crossFeatureCount -eq 0) { Write-Pass "Features are isolated" } else { $violations++ }

# ---------------------------------------------------------------------------
# Gate 5: Test coverage (parses lcov.info directly, no external tool)
#
# Mirrors Get-ProductionDartFiles: ignores generated files (.g.dart,
# .freezed.dart) and anything under a test directory so the threshold is
# computed against the same set of files Gate 1 considers production code.
# ---------------------------------------------------------------------------
Write-Gate 5 "Test coverage"

$lcov = "coverage/lcov.info"
if (Test-Path $lcov) {
    $linesFound = 0
    $linesHit   = 0
    $currentFile = $null
    $skipCurrent = $false
    Get-Content -LiteralPath $lcov | ForEach-Object {
        if ($_ -match '^SF:(.+)$') {
            $currentFile = $Matches[1]
            $skipCurrent =
                ($currentFile -match '\.g\.dart$') -or
                ($currentFile -match '\.freezed\.dart$') -or
                ($currentFile -match '[\\/]test[\\/]')
        }
        elseif (-not $skipCurrent) {
            if     ($_ -match '^LF:(\d+)') { $linesFound += [int]$Matches[1] }
            elseif ($_ -match '^LH:(\d+)') { $linesHit   += [int]$Matches[1] }
        }
    }
    if ($linesFound -gt 0) {
        $pct = [math]::Round(($linesHit / $linesFound) * 100, 2)
        if ($pct -ge 80) {
            Write-Pass "Coverage $pct% ($linesHit/$linesFound lines)"
        } else {
            Write-Warn "Coverage $pct% is below 80% target ($linesHit/$linesFound lines)"
            $warnings++
        }
    } else {
        Write-Warn "lcov.info exists but contains no LF/LH records"
        $warnings++
    }
} else {
    Write-Warn "No coverage data. Run 'flutter test --coverage' first."
    $warnings++
}

# ---------------------------------------------------------------------------
# Gate 6: PII in logs
# ---------------------------------------------------------------------------
Write-Gate 6 "No PII in logs"

$piiPattern = '(?i)(log|logger|debugPrint|dev\.log|print)\b[^;]{0,200}\b(token|password|email|hrvReading|secret|apiKey|api_key|bearer|sessionToken|refreshToken)\b'
$piiHits = $prodFiles |
    Select-String -Pattern $piiPattern |
    Where-Object { $_.Line -notmatch '^\s*//' }

if ($piiHits) {
    Write-Fail "Possible PII in log statements"
    $piiHits | Select-Object -First 5 | ForEach-Object {
        Write-Host "  $($_.Path):$($_.LineNumber): $($_.Line.Trim())" -ForegroundColor Yellow
    }
    $violations++
} else {
    Write-Pass "No obvious PII logging"
}

# ---------------------------------------------------------------------------
# Gate 7: Sealed Failure base class
# ---------------------------------------------------------------------------
# A sealed class only requires its BASE to be `sealed`. Subtypes are
# constrained by the Dart compiler (must be base/final/sealed/interface).
# The previous version flagged subtypes as violations -- false positive.
Write-Gate 7 "Failure hierarchy is sealed at the base"

$failureBase = $prodFiles |
    Select-String -Pattern '^\s*(sealed\s+)?class\s+Failure\b(?!Handler|Reporter|Mapper)' |
    Where-Object { $_.Line -notmatch '\bextends\b' }

if (-not $failureBase) {
    Write-Warn "No base 'Failure' class found anywhere under lib/"
    $warnings++
} else {
    $unsealed = $failureBase | Where-Object { $_.Line -notmatch '^\s*sealed\s+class\s+Failure\b' }
    if ($unsealed) {
        Write-Fail "Base Failure class is not sealed"
        $unsealed | ForEach-Object {
            Write-Host "  $($_.Path):$($_.LineNumber): $($_.Line.Trim())" -ForegroundColor Yellow
        }
        $violations++
    } else {
        Write-Pass "Base Failure class is sealed"
    }
}

# ---------------------------------------------------------------------------
# Gate 8: Ban AI trailer signatures
# ---------------------------------------------------------------------------
Write-Gate 8 "No 'Made with Bob' trailers"

$trailerHits = Get-ChildItem -Path "lib","test",".agents","build.yaml" -Recurse -File -ErrorAction SilentlyContinue |
    Where-Object {
        ($_.Extension -in ".dart",".yaml",".yml",".ps1",".sh" -or $_.Name -eq "build.yaml") -and
        $_.Name -notin "enforce.ps1","enforce.sh"
    } |
    Select-String -Pattern "Made with Bob" -SimpleMatch -ErrorAction SilentlyContinue

if ($trailerHits) {
    Write-Fail "Found banned trailer text: 'Made with Bob'"
    $trailerHits | Select-Object -First 5 | ForEach-Object {
        Write-Host "  $($_.Path):$($_.LineNumber)" -ForegroundColor Yellow
    }
    $violations++
} else {
    Write-Pass "No banned trailer text found"
}

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
Write-Host "`n========================================" -ForegroundColor Blue
if ($violations -eq 0) {
    if ($warnings -gt 0) {
        Write-Host "PASSED with $warnings warning(s)" -ForegroundColor Yellow
    } else {
        Write-Host "PASSED - all enforcement gates green" -ForegroundColor Green
    }
    exit 0
} else {
    Write-Host "FAILED - $violations violation(s), $warnings warning(s)" -ForegroundColor Red
    Write-Host "Fix violations above before committing." -ForegroundColor Yellow
    exit 1
}
