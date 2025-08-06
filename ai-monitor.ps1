# AI Assistant Monitoring Commands

# Quick export untuk sharing dengan AI assistant
Write-Host "=== Exporting untuk AI Assistant Monitoring ===" -ForegroundColor Yellow

# 1. Export current workflow
Write-Host "`n1. Exporting current workflow..." -ForegroundColor Cyan
.\sync.ps1 export

# 2. Create summary file
Write-Host "2. Creating workflow summary..." -ForegroundColor Cyan

$summary = @"
# n8n Workflow Status Report
Generated: $(Get-Date)

## Workflow Structure:
$(if (Test-Path "workflows/current-workflow.json") {
    $workflow = Get-Content "workflows/current-workflow.json" -Raw | ConvertFrom-Json
    "- Name: $($workflow.name)"
    "- Nodes: $($workflow.nodes.Count)"
    "- Node Types: $($workflow.nodes.type | Sort-Object | Get-Unique)"
} else {
    "- No workflow exported yet"
})

## Docker Status:
$(docker ps --format "table {{.Names}}\t{{.Status}}")

## n8n Health:
$(try {
    $health = Invoke-RestMethod -Uri "http://localhost:5678/healthz" -Method GET -TimeoutSec 5
    "Status: $($health.status)"
} catch {
    "Status: Error - $($_.Exception.Message)"
})

## Webhook Test:
$(try {
    $testData = @{ prompt = "Test"; type = "general" } | ConvertTo-Json
    $response = Invoke-RestMethod -Uri "http://localhost:5678/webhook/generate-prompt" -Method POST -Body $testData -ContentType "application/json" -TimeoutSec 10
    if ($response.enhanced_prompt) {
        "Status: Working ✅"
        "Response: $($response.enhanced_prompt)"
    } else {
        "Status: Responding but empty response ⚠️"
    }
} catch {
    "Status: Error - $($_.Exception.Message)"
})

## Git Status:
$(git status --short 2>$null)

## Files:
$(Get-ChildItem -Recurse -Include "*.json","*.ps1","*.md" | Select-Object Name, Length, LastWriteTime | Format-Table -AutoSize | Out-String)
"@

Set-Content -Path "AI-ASSISTANT-REPORT.md" -Value $summary

# 3. Show summary
Write-Host "3. Workflow Status Summary:" -ForegroundColor Green
Get-Content "AI-ASSISTANT-REPORT.md"

Write-Host "`n=== Files Ready untuk AI Assistant ===" -ForegroundColor Green
Write-Host "workflows/current-workflow.json - Current workflow export" -ForegroundColor Gray
Write-Host "AI-ASSISTANT-REPORT.md - Status summary" -ForegroundColor Gray
Write-Host "AUTO-SYNC-GUIDE.md - Setup documentation" -ForegroundColor Gray

Write-Host "`nShare repository URL atau copy file contents untuk AI monitoring!" -ForegroundColor Yellow
