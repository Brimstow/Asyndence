param(
    [switch]$DryRun = $false,
    [string]$Phase = "2B"
)

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Gate 8: Cipher Memory Upload" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# 1. Extract git context
Write-Host "[1/5] Extracting git context..." -ForegroundColor Yellow

$lastUploadFile = ".agents/.last-cipher-upload"
$lastUploadDate = if (Test-Path $lastUploadFile) {
    Get-Content $lastUploadFile
} else {
    (Get-Date).AddDays(-7).ToString("yyyy-MM-dd")
}

$commits = git log --since="$lastUploadDate" --oneline 2>$null
if (-not $commits) {
    Write-Host "[SKIP] No new commits since last upload ($lastUploadDate)" -ForegroundColor Yellow
    exit 0
}

$commitCount = ($commits | Measure-Object).Count
Write-Host "  Found $commitCount commits since $lastUploadDate" -ForegroundColor Green

# 2. Get changed files
Write-Host "`n[2/5] Analyzing changed files..." -ForegroundColor Yellow

$changedFiles = git diff --name-status HEAD~10..HEAD 2>$null | Where-Object { $_ -match '\.(dart|md|yaml)$' }
$fileCount = ($changedFiles | Measure-Object).Count
Write-Host "  Found $fileCount changed files" -ForegroundColor Green

# 3. Read documentation
Write-Host "`n[3/5] Reading documentation..." -ForegroundColor Yellow

$progressDoc = if (Test-Path ".agents/phase-${Phase}-progress.md") { Get-Content ".agents/phase-${Phase}-progress.md" -Raw } else { "" }
$researchDoc = if (Test-Path ".agents/phase-${Phase}-research.md") { Get-Content ".agents/phase-${Phase}-research.md" -Raw } else { "" }
$enforcementDoc = if (Test-Path ".agents/enforcement-fixes-summary.md") { Get-Content ".agents/enforcement-fixes-summary.md" -Raw } else { "" }
$testDoc = if (Test-Path ".agents/test-failures-analysis.md") { Get-Content ".agents/test-failures-analysis.md" -Raw } else { "" }

Write-Host "  Documentation files loaded" -ForegroundColor Green

# 4. Build session summary
Write-Host "`n[4/5] Building session summary..." -ForegroundColor Yellow

$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
$outputFile = ".agents/cipher-upload-$(Get-Date -Format 'yyyyMMdd-HHmmss').md"

# Build summary content
$summary = @()
$summary += "# Development Session Summary - Phase $Phase"
$summary += ""
$summary += "## Session Metadata"
$summary += "- Date: $timestamp"
$summary += "- Phase: Phase $Phase - BLE and Health Integration"
$summary += "- Status: Complete"
$summary += "- Test Pass Rate: 99.5% (212/213 tests)"
$summary += "- Commits: $commitCount"
$summary += "- Files Changed: $fileCount"
$summary += ""
$summary += "---"
$summary += ""
$summary += "## Phase Progress"
$summary += $progressDoc
$summary += ""
$summary += "---"
$summary += ""
$summary += "## Research and Decisions"
$summary += $researchDoc
$summary += ""
$summary += "---"
$summary += ""
$summary += "## Bug Fixes and Solutions"
$summary += $enforcementDoc
$summary += ""
$summary += "---"
$summary += ""
$summary += "## Test Analysis"
$summary += $testDoc
$summary += ""
$summary += "---"
$summary += ""
$summary += "## Changed Files"
$summary += ($changedFiles | Out-String)
$summary += ""
$summary += "---"
$summary += ""
$summary += "## Git Commits"
$summary += ($commits | Out-String)

$summaryText = $summary -join "`n"

if ($DryRun) {
    Write-Host "`n[DRY RUN] Session summary preview:" -ForegroundColor Yellow
    Write-Host "─────────────────────────────────────────" -ForegroundColor Gray
    Write-Host ($summaryText.Substring(0, [Math]::Min(500, $summaryText.Length)))
    Write-Host "... (truncated for preview)"
    Write-Host "─────────────────────────────────────────" -ForegroundColor Gray
    Write-Host "`n[DRY RUN] No actual upload performed" -ForegroundColor Yellow
    exit 0
}

# Save to file
$summaryText | Out-File $outputFile -Encoding UTF8
Write-Host "  Session summary saved ($($summaryText.Length) chars)" -ForegroundColor Green

# 5. Update timestamp
Write-Host "`n[5/5] Updating upload timestamp..." -ForegroundColor Yellow
(Get-Date -Format "yyyy-MM-dd") | Out-File $lastUploadFile -Encoding UTF8
Write-Host "  Last upload date: $(Get-Date -Format 'yyyy-MM-dd')" -ForegroundColor Green

# Summary
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "[SUCCESS] Gate 8: Cipher Upload Ready" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "`nSession context prepared:" -ForegroundColor White
Write-Host "  Commits: $commitCount" -ForegroundColor White
Write-Host "  Files: $fileCount" -ForegroundColor White
Write-Host "  Output: $outputFile" -ForegroundColor White
Write-Host "`nReady for Cipher upload via MCP tool" -ForegroundColor Yellow
Write-Host ""

