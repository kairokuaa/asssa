# Test After Import
Write-Host "Testing after workflow import..." -ForegroundColor Yellow

$headers = @{ "Content-Type" = "application/json" }
$body = @{
    prompt = "Test after import"
    type = "general"
    creativity = 0.5
    language = "Indonesian"
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri "http://localhost:5678/webhook/generate-prompt" -Method POST -Headers $headers -Body $body -TimeoutSec 10
    
    Write-Host "SUCCESS! Workflow is working!" -ForegroundColor Green
    Write-Host "Response received: $($response | ConvertTo-Json -Depth 3)" -ForegroundColor Gray
    Write-Host "Original: $($response.original_prompt)" -ForegroundColor Cyan
    Write-Host "Enhanced: $($response.enhanced_prompt)" -ForegroundColor Green
    
    if ($response.metadata) {
        Write-Host "Type: $($response.metadata.prompt_type)" -ForegroundColor Gray
        Write-Host "Language: $($response.metadata.language)" -ForegroundColor Gray
    }
    
} catch {
    Write-Host "Still not working: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Make sure to:" -ForegroundColor Yellow
    Write-Host "1. Import workflow file" -ForegroundColor White
    Write-Host "2. Activate workflow (toggle switch)" -ForegroundColor White  
    Write-Host "3. Check webhook URL in Webhook Start node" -ForegroundColor White
}
