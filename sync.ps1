# n8n Auto-Sync System
param([string]$Mode = "help")

Write-Host "=== n8n Auto-Sync ===" -ForegroundColor Yellow

if ($Mode -eq "export") {
    Write-Host "Exporting workflow..." -ForegroundColor Cyan
    
    $workflows = Invoke-RestMethod -Uri "http://localhost:5678/rest/workflows" -Method GET
    $target = $workflows.data | Where-Object { $_.name -like "*Gemini*" }
    
    if ($target) {
        $detail = Invoke-RestMethod -Uri "http://localhost:5678/rest/workflows/$($target.id)" -Method GET
        $detail | ConvertTo-Json -Depth 10 | Set-Content "workflows/current-workflow.json" -Encoding UTF8
        Write-Host "Exported to: workflows/current-workflow.json" -ForegroundColor Green
    } else {
        Write-Host "No Gemini workflow found" -ForegroundColor Red
    }
}

elseif ($Mode -eq "test") {
    Write-Host "Testing workflow..." -ForegroundColor Cyan
    
    $body = @{
        prompt = "Test auto-sync"
        type = "general"
        creativity = 0.7
        language = "Indonesian"
    } | ConvertTo-Json
    
    $response = Invoke-RestMethod -Uri "http://localhost:5678/webhook/generate-prompt" -Method POST -Body $body -ContentType "application/json"
    
    if ($response.enhanced_prompt) {
        Write-Host "Test successful!" -ForegroundColor Green
    } else {
        Write-Host "Response empty" -ForegroundColor Yellow
    }
}

elseif ($Mode -eq "watch") {
    Write-Host "Starting watch mode..." -ForegroundColor Yellow
    Write-Host "Press Ctrl+C to stop" -ForegroundColor Gray
    
    while ($true) {
        Start-Sleep 30
        Write-Host "." -NoNewline -ForegroundColor Gray
        
        $workflows = Invoke-RestMethod -Uri "http://localhost:5678/rest/workflows" -Method GET
        $target = $workflows.data | Where-Object { $_.name -like "*Gemini*" }
        
        if ($target) {
            $detail = Invoke-RestMethod -Uri "http://localhost:5678/rest/workflows/$($target.id)" -Method GET
            $newJson = $detail | ConvertTo-Json -Depth 10
            $oldJson = Get-Content "workflows/current-workflow.json" -Raw -ErrorAction SilentlyContinue
            
            if ($newJson -ne $oldJson) {
                $newJson | Set-Content "workflows/current-workflow.json" -Encoding UTF8
                Write-Host "Changes exported!" -ForegroundColor Green
            }
        }
    }
}

else {
    Write-Host "Usage: .\sync.ps1 [export|test|watch]" -ForegroundColor Yellow
    Write-Host "  export - Export current workflow" -ForegroundColor Gray
    Write-Host "  test   - Test workflow" -ForegroundColor Gray
    Write-Host "  watch  - Auto-export changes" -ForegroundColor Gray
}
