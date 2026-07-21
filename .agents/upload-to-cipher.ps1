param(
    [switch]$DryRun = $false,
    [string]$Phase = "",
    [string]$Summary = ""
)

<#
.SYNOPSIS
    Gate 8: Cipher Memory Upload — captures development session context and prepares it
    for upload to Cipher knowledge memory via MCP.

.DESCRIPTION
    Gathers git commits, changed files, project state, and documentation to build a
    comprehensive session summary. This summary is then ready for upload to Cipher
    using the cipher_extract_and_operate_memory MCP tool.

    Replaces manual context gathering that would otherwise be repeated every session.

.PARAMETER Phase
    Current development phase (e.g., "D2", "D3"). Auto-detected from project-state-and-phases.md if omitted.

.PARAMETER Summary
    Optional one-line summary override. If omitted, auto-generates from git log.

.PARAMETER DryRun
    Preview what would be uploaded without actually writing files.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .agents/upload-to-cipher.ps1
    powershell -ExecutionPolicy Bypass -File .agents/upload-to-cipher.ps1 -Phase "D3" -DryRun
#>

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Gate 8: Cipher Memory Upload" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

$projectRoot = Split-Path $PSScriptRoot -Parent
Push-Location $projectRoot

try {

# ─── Step 1: Auto-detect phase if not provided ───────────────────────────────

if (-not $Phase) {
    $stateFile = ".agents/project-state-and-phases.md"
    if (Test-Path $stateFile) {
        $stateContent = Get-Content $stateFile -Raw
        # Find the last "IN PROGRESS" or most recently "COMPLETED" phase
        if ($stateContent -match '(D\d+).*IN PROGRESS') {
            $Phase = $Matches[1]
        } elseif ($stateContent -match '(D\d+).*COMPLETED.*(\d{4}-\d{2}-\d{2})') {
            $Phase = $Matches[1]
        } else {
            $Phase = "UNKNOWN"
        }
    } else {
        $Phase = "UNKNOWN"
    }
}

Write-Host "[1/6] Phase detected: $Phase" -ForegroundColor Yellow

# ─── Step 2: Sync specs from Qoder cache ─────────────────────────────────────

Write-Host "`n[2/6] Syncing specs from Qoder cache..." -ForegroundColor Yellow

$syncSpecScript = Join-Path $PSScriptRoot "sync-specs.ps1"
if (Test-Path $syncSpecScript) {
    if ($DryRun) {
        & $syncSpecScript -DryRun
    } else {
        & $syncSpecScript
    }
} else {
    Write-Host "  [SKIP] sync-specs.ps1 not found" -ForegroundColor Gray
}

# ─── Step 3: Extract git context ─────────────────────────────────────────────

Write-Host "`n[3/6] Extracting git context..." -ForegroundColor Yellow

$lastUploadFile = ".agents/.last-cipher-upload"
$lastUploadDate = if (Test-Path $lastUploadFile) {
    (Get-Content $lastUploadFile).Trim()
} else {
    (Get-Date).AddDays(-7).ToString("yyyy-MM-dd")
}

$commits = git log --since="$lastUploadDate" --oneline 2>$null
if (-not $commits) {
    Write-Host "  [SKIP] No new commits since last upload ($lastUploadDate)" -ForegroundColor Yellow
    Write-Host "  Use -Phase to force upload without new commits." -ForegroundColor Gray
    exit 0
}

$commitCount = ($commits | Measure-Object).Count
Write-Host "  Found $commitCount commits since $lastUploadDate" -ForegroundColor Green

# ─── Step 4: Gather changed files and test results ───────────────────────────

Write-Host "`n[4/6] Analyzing changes..." -ForegroundColor Yellow

$changedFiles = git diff --name-status "HEAD~$([Math]::Min($commitCount, 20))..HEAD" 2>$null |
    Where-Object { $_ -match '\.(dart|md|yaml|ps1)$' }
$fileCount = ($changedFiles | Measure-Object).Count
Write-Host "  Changed files: $fileCount" -ForegroundColor Green

# Get test count from project state
$testInfo = "Unknown"
if (Test-Path ".agents/project-state-and-phases.md") {
    $stateContent = Get-Content ".agents/project-state-and-phases.md" -Raw
    if ($stateContent -match '(\d+)\s*(tests?\s*pass|pass)') {
        $testInfo = $Matches[0]
    }
}
Write-Host "  Tests: $testInfo" -ForegroundColor Green

# ─── Step 5: Read relevant documentation ─────────────────────────────────────

Write-Host "`n[5/6] Reading documentation..." -ForegroundColor Yellow

$docs = @{}

# Project state (always relevant)
if (Test-Path ".agents/project-state-and-phases.md") {
    $docs["Project State"] = Get-Content ".agents/project-state-and-phases.md" -Raw
}

# Phase-specific docs (dynamic lookup)
$phasePrefix = $Phase.ToLower() -replace '^d', 'phase-'
$phaseDocs = Get-ChildItem ".agents/" -Filter "*${phasePrefix}*" -ErrorAction SilentlyContinue
foreach ($doc in $phaseDocs) {
    $docs[$doc.BaseName] = Get-Content $doc.FullName -Raw
}

# Specs (all in docs/specs/)
$specFiles = Get-ChildItem "docs/specs/" -Filter "*.md" -ErrorAction SilentlyContinue
foreach ($spec in $specFiles) {
    $docs["spec:$($spec.BaseName)"] = Get-Content $spec.FullName -Raw
}

Write-Host "  Loaded $($docs.Count) documentation sources" -ForegroundColor Green

# ─── Step 6: Build and output session summary ────────────────────────────────

Write-Host "`n[6/6] Building session summary..." -ForegroundColor Yellow

$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

$summaryLines = @()
$summaryLines += "# PULSE Development Session - Phase $Phase"
$summaryLines += ""
$summaryLines += "## Metadata"
$summaryLines += "- **Date:** $timestamp"
$summaryLines += "- **Phase:** $Phase"
$summaryLines += "- **Commits since last upload:** $commitCount"
$summaryLines += "- **Files changed:** $fileCount"
$summaryLines += "- **Tests:** $testInfo"
$summaryLines += "- **Last upload:** $lastUploadDate"
$summaryLines += ""
$summaryLines += "---"
$summaryLines += ""
$summaryLines += "## Git Commits"
$summaryLines += '```'
$summaryLines += ($commits | Out-String).Trim()
$summaryLines += '```'
$summaryLines += ""
$summaryLines += "---"
$summaryLines += ""
$summaryLines += "## Changed Files"
$summaryLines += '```'
$summaryLines += ($changedFiles | Out-String).Trim()
$summaryLines += '```'
$summaryLines += ""

# Append docs (truncated to keep manageable)
foreach ($key in $docs.Keys) {
    $content = $docs[$key]
    if ($content.Length -gt 3000) {
        $content = $content.Substring(0, 3000) + "`n... (truncated)"
    }
    $summaryLines += "---"
    $summaryLines += ""
    $summaryLines += "## $key"
    $summaryLines += $content
    $summaryLines += ""
}

$summaryText = $summaryLines -join "`n"

# Output
$outputFile = ".agents/cipher-upload-latest.md"

if ($DryRun) {
    Write-Host "`n[DRY RUN] Session summary preview ($($summaryText.Length) chars):" -ForegroundColor Yellow
    Write-Host "─────────────────────────────────────────" -ForegroundColor Gray
    Write-Host ($summaryText.Substring(0, [Math]::Min(1000, $summaryText.Length)))
    if ($summaryText.Length -gt 1000) {
        Write-Host "... (truncated for preview, full length: $($summaryText.Length) chars)"
    }
    Write-Host "─────────────────────────────────────────" -ForegroundColor Gray
    Write-Host "`n[DRY RUN] No files written." -ForegroundColor Yellow
} else {
    $summaryText | Out-File $outputFile -Encoding UTF8
    (Get-Date -Format "yyyy-MM-dd") | Out-File $lastUploadFile -Encoding UTF8

    Write-Host "`n========================================" -ForegroundColor Cyan
    Write-Host "[SUCCESS] Gate 8: Cipher Upload Ready" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  Output:  $outputFile" -ForegroundColor White
    Write-Host "  Size:    $($summaryText.Length) chars" -ForegroundColor White
    Write-Host "  Commits: $commitCount" -ForegroundColor White
    Write-Host "  Files:   $fileCount" -ForegroundColor White
    Write-Host ""
    Write-Host "  Next step: In your Qoder session, run:" -ForegroundColor Cyan
    Write-Host "    'Upload .agents/cipher-upload-latest.md to Cipher memory'" -ForegroundColor White
    Write-Host ""
    Write-Host "  Or the agent will auto-upload when it detects this file." -ForegroundColor Gray
    Write-Host ""
}

} finally {
    Pop-Location
}
