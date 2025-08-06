# Debug Workflow
Write-Host "=== Debugging n8n Workflow ===" -ForegroundColor Yellow

# Test 1: Basic webhook response
Write-Host "`n1. Testing webhook endpoint..." -ForegroundColor Cyan
$headers = @{ "Content-Type" = "application/json" }
$body = @{
    prompt = "Buat prompt untuk chatbot customer service"
    type = "business"
    creativity = 0.7
    language = "Indonesian"
} | ConvertTo-Json

Write-Host "Sending request:" -ForegroundColor Gray
Write-Host $body -ForegroundColor Gray

try {
    $response = Invoke-RestMethod -Uri "http://localhost:5678/webhook/generate-prompt" -Method POST -Headers $headers -Body $body -TimeoutSec 30
    
    Write-Host "`nResponse received:" -ForegroundColor Green
    Write-Host ($response | ConvertTo-Json -Depth 5) -ForegroundColor White
    
    if ($response.enhanced_prompt) {
        Write-Host "`n✅ SUCCESS! Enhanced prompt generated!" -ForegroundColor Green
        Write-Host "Original: $($response.original_prompt)" -ForegroundColor Cyan
        Write-Host "Enhanced: $($response.enhanced_prompt)" -ForegroundColor Yellow
    } else {
        Write-Host "`n❌ No enhanced prompt in response" -ForegroundColor Red
    }
    
} catch {
    Write-Host "`n❌ ERROR: $($_.Exception.Message)" -ForegroundColor Red
    
    if ($_.Exception.Response) {
        $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
        $responseBody = $reader.ReadToEnd()
        Write-Host "Response body: $responseBody" -ForegroundColor Gray
    }
}

# Test 2: Check n8n health
Write-Host "`n2. Checking n8n health..." -ForegroundColor Cyan
try {
    $health = Invoke-RestMethod -Uri "http://localhost:5678/healthz" -Method GET
    Write-Host "Health: $($health | ConvertTo-Json)" -ForegroundColor Green
} catch {
    Write-Host "Health check failed: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n=== Debug Complete ===" -ForegroundColor Yellow
Write-Host "Next steps if still not working:" -ForegroundColor White
Write-Host "1. Check workflow is ACTIVE (toggle switch ON)" -ForegroundColor Gray
Write-Host "2. Check credential is connected to HTTP Request node" -ForegroundColor Gray
Write-Host "3. Check Gemini API quota/limits" -ForegroundColor Gray
Write-Host "4. Check workflow execution logs in n8n dashboard" -ForegroundColor Gray
