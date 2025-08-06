# Scripts untuk Testing Workflow

## 1. Test Basic Prompt Generation

### PowerShell Script

```powershell
# test-prompt-generator.ps1
$headers = @{
    "Content-Type" = "application/json"
}

$body = @{
    prompt = "Bagaimana cara belajar programming yang efektif?"
    type = "educational"
    creativity = 0.7
    language = "Indonesian"
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri "http://localhost:5678/webhook/generate-prompt" -Method POST -Headers $headers -Body $body
    Write-Host "Success!" -ForegroundColor Green
    Write-Host ($response | ConvertTo-Json -Depth 10)
} catch {
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
}
```

### cURL Command

```bash
curl -X POST http://localhost:5678/webhook/generate-prompt \
  -H "Content-Type: application/json" \
  -d '{
    "prompt": "Bagaimana cara belajar programming yang efektif?",
    "type": "educational",
    "creativity": 0.7,
    "language": "Indonesian"
  }'
```

## 2. Test Different Prompt Types

### Creative Writing Test

```json
{
  "prompt": "Cerita tentang robot yang belajar mencintai",
  "type": "creative-writing",
  "creativity": 0.9,
  "language": "Indonesian"
}
```

### Technical Test

```json
{
  "prompt": "Jelaskan konsep microservices architecture",
  "type": "technical",
  "creativity": 0.3,
  "language": "Indonesian"
}
```

### Marketing Test

```json
{
  "prompt": "Buat copy untuk aplikasi food delivery",
  "type": "marketing",
  "creativity": 0.8,
  "language": "Indonesian"
}
```

## 3. Batch Testing Script

```powershell
# batch-test.ps1
$testCases = @(
    @{
        name = "Educational Low Creativity"
        data = @{
            prompt = "Cara belajar matematika"
            type = "educational"
            creativity = 0.2
            language = "Indonesian"
        }
    },
    @{
        name = "Creative High Creativity"
        data = @{
            prompt = "Petualangan di luar angkasa"
            type = "creative-writing"
            creativity = 0.9
            language = "Indonesian"
        }
    },
    @{
        name = "Technical Medium Creativity"
        data = @{
            prompt = "Setup CI/CD pipeline"
            type = "technical"
            creativity = 0.5
            language = "Indonesian"
        }
    }
)

foreach ($test in $testCases) {
    Write-Host "Testing: $($test.name)" -ForegroundColor Yellow

    $headers = @{ "Content-Type" = "application/json" }
    $body = $test.data | ConvertTo-Json

    try {
        $response = Invoke-RestMethod -Uri "http://localhost:5678/webhook/generate-prompt" -Method POST -Headers $headers -Body $body
        Write-Host "✓ Success" -ForegroundColor Green
        Write-Host "Enhanced Prompt: $($response.enhanced_prompt)" -ForegroundColor Cyan
        Write-Host "---"
    } catch {
        Write-Host "✗ Failed: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host "---"
    }

    Start-Sleep -Seconds 1
}
```

## 4. Performance Testing

```powershell
# performance-test.ps1
$iterations = 10
$times = @()

for ($i = 1; $i -le $iterations; $i++) {
    Write-Host "Iteration $i of $iterations"

    $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()

    $headers = @{ "Content-Type" = "application/json" }
    $body = @{
        prompt = "Test prompt iteration $i"
        type = "general"
        creativity = 0.5
        language = "Indonesian"
    } | ConvertTo-Json

    try {
        $response = Invoke-RestMethod -Uri "http://localhost:5678/webhook/generate-prompt" -Method POST -Headers $headers -Body $body
        $stopwatch.Stop()
        $times += $stopwatch.ElapsedMilliseconds
        Write-Host "✓ Completed in $($stopwatch.ElapsedMilliseconds)ms" -ForegroundColor Green
    } catch {
        $stopwatch.Stop()
        Write-Host "✗ Failed: $($_.Exception.Message)" -ForegroundColor Red
    }
}

$avgTime = ($times | Measure-Object -Average).Average
$minTime = ($times | Measure-Object -Minimum).Minimum
$maxTime = ($times | Measure-Object -Maximum).Maximum

Write-Host "`nPerformance Summary:" -ForegroundColor Yellow
Write-Host "Average: $([math]::Round($avgTime, 2))ms"
Write-Host "Minimum: $minTime ms"
Write-Host "Maximum: $maxTime ms"
```

## 5. Validation Testing

```powershell
# validation-test.ps1
function Test-RequiredFields {
    param($testName, $payload, $shouldSucceed = $true)

    Write-Host "Testing: $testName" -ForegroundColor Yellow

    $headers = @{ "Content-Type" = "application/json" }
    $body = $payload | ConvertTo-Json

    try {
        $response = Invoke-RestMethod -Uri "http://localhost:5678/webhook/generate-prompt" -Method POST -Headers $headers -Body $body

        if ($shouldSucceed) {
            Write-Host "✓ Success as expected" -ForegroundColor Green

            # Validate response structure
            if ($response.enhanced_prompt) {
                Write-Host "✓ Enhanced prompt present" -ForegroundColor Green
            } else {
                Write-Host "✗ Enhanced prompt missing" -ForegroundColor Red
            }

            if ($response.metadata) {
                Write-Host "✓ Metadata present" -ForegroundColor Green
            } else {
                Write-Host "✗ Metadata missing" -ForegroundColor Red
            }
        } else {
            Write-Host "✗ Should have failed but succeeded" -ForegroundColor Red
        }
    } catch {
        if ($shouldSucceed) {
            Write-Host "✗ Failed unexpectedly: $($_.Exception.Message)" -ForegroundColor Red
        } else {
            Write-Host "✓ Failed as expected" -ForegroundColor Green
        }
    }

    Write-Host "---"
}

# Test cases
Test-RequiredFields "Complete payload" @{
    prompt = "Test prompt"
    type = "general"
    creativity = 0.5
    language = "Indonesian"
}

Test-RequiredFields "Missing prompt" @{
    type = "general"
    creativity = 0.5
    language = "Indonesian"
}

Test-RequiredFields "Invalid creativity level" @{
    prompt = "Test prompt"
    type = "general"
    creativity = 1.5
    language = "Indonesian"
}

Test-RequiredFields "Unknown type" @{
    prompt = "Test prompt"
    type = "unknown-type"
    creativity = 0.5
    language = "Indonesian"
}
```
