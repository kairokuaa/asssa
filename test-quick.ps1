# Quick Test - Copy Paste ke PowerShell
Write-Host "Testing n8n Prompt Generator Workflow..." -ForegroundColor Yellow

# Test 1: Basic
Write-Host "`nTest 1: Basic Educational Prompt" -ForegroundColor Cyan
$headers = @{ "Content-Type" = "application/json" }
$body = @{
    prompt = "Bagaimana cara belajar programming?"
    type = "educational"
    creativity = 0.7
    language = "Indonesian"
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri "http://localhost:5678/webhook/generate-prompt" -Method POST -Headers $headers -Body $body
    Write-Host "SUCCESS!" -ForegroundColor Green
    Write-Host "`nResponse:" -ForegroundColor White
    Write-Host "Original: $($response.original_prompt)" -ForegroundColor Gray
    Write-Host "Enhanced: $($response.enhanced_prompt)" -ForegroundColor Green
    if ($response.ai_response) {
        Write-Host "AI Response: $($response.ai_response)" -ForegroundColor Magenta
    }
    Write-Host "`nMetadata:" -ForegroundColor White
    Write-Host "Type: $($response.metadata.prompt_type)" -ForegroundColor Gray
    Write-Host "Creativity: $($response.metadata.creativity_level)" -ForegroundColor Gray
    Write-Host "Language: $($response.metadata.language)" -ForegroundColor Gray
} catch {
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
}

# Test 2: Creative Writing
Write-Host "`nTest 2: Creative Writing Prompt" -ForegroundColor Cyan
$body2 = @{
    prompt = "Cerita tentang robot yang belajar mencintai"
    type = "creative-writing"
    creativity = 0.9
    language = "Indonesian"
} | ConvertTo-Json

try {
    $response2 = Invoke-RestMethod -Uri "http://localhost:5678/webhook/generate-prompt" -Method POST -Headers $headers -Body $body2
    Write-Host "SUCCESS!" -ForegroundColor Green
    Write-Host "Enhanced: $($response2.enhanced_prompt)" -ForegroundColor Green
} catch {
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
}

# Test 3: Technical
Write-Host "`nTest 3: Technical Prompt" -ForegroundColor Cyan
$body3 = @{
    prompt = "Explain Docker containers"
    type = "technical"
    creativity = 0.3
    language = "English"
} | ConvertTo-Json

try {
    $response3 = Invoke-RestMethod -Uri "http://localhost:5678/webhook/generate-prompt" -Method POST -Headers $headers -Body $body3
    Write-Host "SUCCESS!" -ForegroundColor Green
    Write-Host "Enhanced: $($response3.enhanced_prompt)" -ForegroundColor Green
} catch {
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`nTesting Complete!" -ForegroundColor Yellow
