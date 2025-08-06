# Auto-refresh PowerShell Test
# Jalankan ini untuk auto-test setiap beberapa detik

param(
    [int]$IntervalSeconds = 10,
    [switch]$Continuous = $true
)

Write-Host "🔄 Auto-refresh PowerShell Test Started" -ForegroundColor Yellow
Write-Host "⏱️  Testing every $IntervalSeconds seconds" -ForegroundColor Cyan
Write-Host "⏹️  Press Ctrl+C to stop" -ForegroundColor Gray
Write-Host "=" * 50

$testCount = 0

do {
    $testCount++
    $timestamp = Get-Date -Format "HH:mm:ss"
    
    Write-Host "`n🧪 Test #$testCount at $timestamp" -ForegroundColor Yellow
    
    # Quick connection test
    $headers = @{ "Content-Type" = "application/json" }
    $body = @{
        prompt = "Auto-test $testCount at $timestamp"
        type = "general"
        creativity = 0.5
        language = "Indonesian"
    } | ConvertTo-Json

    try {
        $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
        $response = Invoke-RestMethod -Uri "http://localhost:5678/webhook/generate-prompt" -Method POST -Headers $headers -Body $body -TimeoutSec 5
        $stopwatch.Stop()
        
        Write-Host "✅ SUCCESS ($($stopwatch.ElapsedMilliseconds)ms)" -ForegroundColor Green
        Write-Host "📝 Enhanced: $($response.enhanced_prompt)" -ForegroundColor Cyan
        
        if ($response.ai_response) {
            Write-Host "🤖 AI Response: $($response.ai_response)" -ForegroundColor Magenta
        }
        
    } catch {
        Write-Host "❌ FAILED: $($_.Exception.Message)" -ForegroundColor Red
        
        # Check if n8n is running
        try {
            $healthCheck = Invoke-WebRequest -Uri "http://localhost:5678/healthz" -TimeoutSec 2
            Write-Host "ℹ️  n8n is running but workflow may not be imported/activated" -ForegroundColor Yellow
        } catch {
            Write-Host "⚠️  n8n appears to be down" -ForegroundColor Red
        }
    }
    
    if ($Continuous) {
        Write-Host "⏳ Waiting $IntervalSeconds seconds..." -ForegroundColor Gray
        Start-Sleep -Seconds $IntervalSeconds
    }
    
} while ($Continuous)

Write-Host "`n🏁 Auto-refresh test completed" -ForegroundColor Yellow
