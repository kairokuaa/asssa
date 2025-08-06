# Test Scripts untuk Prompt Generator

## 🧪 Testing via PowerShell

### Basic Test

```powershell
# Test basic prompt generation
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
    Write-Host "✅ Success!" -ForegroundColor Green
    Write-Host ($response | ConvertTo-Json -Depth 10)
} catch {
    Write-Host "❌ Error: $($_.Exception.Message)" -ForegroundColor Red
}
```

### Advanced Test with Different Types

```powershell
# Test different prompt types
$testCases = @(
    @{
        name = "Creative Writing"
        data = @{
            prompt = "Cerita tentang robot yang belajar mencintai"
            type = "creative-writing"
            creativity = 0.9
            language = "Indonesian"
        }
    },
    @{
        name = "Technical Explanation"
        data = @{
            prompt = "Jelaskan konsep microservices architecture"
            type = "technical"
            creativity = 0.3
            language = "Indonesian"
        }
    },
    @{
        name = "Marketing Copy"
        data = @{
            prompt = "Buat copy untuk aplikasi food delivery"
            type = "marketing"
            creativity = 0.8
            language = "Indonesian"
        }
    }
)

foreach ($test in $testCases) {
    Write-Host "`n🧪 Testing: $($test.name)" -ForegroundColor Yellow

    $headers = @{ "Content-Type" = "application/json" }
    $body = $test.data | ConvertTo-Json

    try {
        $response = Invoke-RestMethod -Uri "http://localhost:5678/webhook/generate-prompt" -Method POST -Headers $headers -Body $body
        Write-Host "✅ Success" -ForegroundColor Green
        Write-Host "Original: $($response.original_prompt)" -ForegroundColor Cyan
        Write-Host "Enhanced: $($response.enhanced_prompt)" -ForegroundColor Green
        if ($response.ai_response) {
            Write-Host "AI Response: $($response.ai_response)" -ForegroundColor Magenta
        }
        Write-Host "---"
    } catch {
        Write-Host "❌ Failed: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host "---"
    }
}
```

## 🌐 Testing via cURL

### Basic cURL

```bash
curl -X POST http://localhost:5678/webhook/generate-prompt \
  -H "Content-Type: application/json" \
  -d '{
    "prompt": "Bagaimana cara belajar AI?",
    "type": "educational",
    "creativity": 0.7,
    "language": "Indonesian"
  }'
```

### Different Examples

```bash
# Creative Writing
curl -X POST http://localhost:5678/webhook/generate-prompt \
  -H "Content-Type: application/json" \
  -d '{
    "prompt": "Write a story about time travel",
    "type": "creative-writing",
    "creativity": 0.9,
    "language": "English"
  }'

# Technical
curl -X POST http://localhost:5678/webhook/generate-prompt \
  -H "Content-Type: application/json" \
  -d '{
    "prompt": "Explain blockchain technology",
    "type": "technical",
    "creativity": 0.2,
    "language": "English"
  }'

# Marketing
curl -X POST http://localhost:5678/webhook/generate-prompt \
  -H "Content-Type: application/json" \
  -d '{
    "prompt": "Create ad copy for eco-friendly products",
    "type": "marketing",
    "creativity": 0.8,
    "language": "English"
  }'
```

## 🔧 Testing via Postman/Insomnia

### Request Configuration

- **Method**: POST
- **URL**: `http://localhost:5678/webhook/generate-prompt`
- **Headers**:
  ```
  Content-Type: application/json
  ```
- **Body** (raw JSON):
  ```json
  {
    "prompt": "Your input prompt here",
    "type": "educational",
    "creativity": 0.7,
    "language": "Indonesian"
  }
  ```

## 📱 Testing via Browser (JavaScript)

### Simple HTML Test Page

```html
<!DOCTYPE html>
<html>
  <head>
    <title>Prompt Generator Test</title>
  </head>
  <body>
    <h1>Test Prompt Generator</h1>

    <form id="promptForm">
      <label>Prompt:</label><br />
      <textarea
        id="prompt"
        rows="3"
        cols="50"
        placeholder="Enter your prompt..."
      ></textarea
      ><br /><br />

      <label>Type:</label><br />
      <select id="type">
        <option value="general">General</option>
        <option value="educational">Educational</option>
        <option value="creative-writing">Creative Writing</option>
        <option value="technical">Technical</option>
        <option value="marketing">Marketing</option></select
      ><br /><br />

      <label>Creativity (0.1-1.0):</label><br />
      <input
        type="number"
        id="creativity"
        value="0.7"
        min="0.1"
        max="1.0"
        step="0.1"
      /><br /><br />

      <label>Language:</label><br />
      <select id="language">
        <option value="Indonesian">Indonesian</option>
        <option value="English">English</option></select
      ><br /><br />

      <button type="submit">Generate</button>
    </form>

    <div id="result"></div>

    <script>
      document
        .getElementById("promptForm")
        .addEventListener("submit", async (e) => {
          e.preventDefault();

          const data = {
            prompt: document.getElementById("prompt").value,
            type: document.getElementById("type").value,
            creativity: parseFloat(document.getElementById("creativity").value),
            language: document.getElementById("language").value,
          };

          try {
            const response = await fetch(
              "http://localhost:5678/webhook/generate-prompt",
              {
                method: "POST",
                headers: {
                  "Content-Type": "application/json",
                },
                body: JSON.stringify(data),
              }
            );

            const result = await response.json();
            document.getElementById("result").innerHTML = `
                    <h3>Result:</h3>
                    <p><strong>Original:</strong> ${result.original_prompt}</p>
                    <p><strong>Enhanced:</strong> ${result.enhanced_prompt}</p>
                    ${
                      result.ai_response
                        ? `<p><strong>AI Response:</strong> ${result.ai_response}</p>`
                        : ""
                    }
                    <pre>${JSON.stringify(result, null, 2)}</pre>
                `;
          } catch (error) {
            document.getElementById(
              "result"
            ).innerHTML = `<p style="color: red;">Error: ${error.message}</p>`;
          }
        });
    </script>
  </body>
</html>
```

## 📊 Input Parameters

### Required Parameters

- **`prompt`** (string): Input prompt dari user

### Optional Parameters

- **`type`** (string): Tipe prompt
  - `"general"` (default)
  - `"educational"`
  - `"creative-writing"`
  - `"technical"`
  - `"marketing"`
- **`creativity`** (number): Level kreativitas 0.1-1.0 (default: 0.7)
- **`language`** (string): Bahasa output
  - `"Indonesian"` (default)
  - `"English"`

### Example Complete Request

```json
{
  "prompt": "Jelaskan tentang machine learning",
  "type": "educational",
  "creativity": 0.6,
  "language": "Indonesian"
}
```

## 🎯 Expected Response Format

```json
{
  "success": true,
  "original_prompt": "Jelaskan tentang machine learning",
  "enhanced_prompt": "Sebagai educator yang berpengalaman, ajarkan tentang machine learning. materi dengan pendekatan yang mudah dipahami. Gunakan analogi dan contoh untuk memperjelas konsep. Gunakan pendekatan yang seimbang antara kreativitas dan struktur.",
  "ai_response": "Machine learning adalah...", // Jika AI integration aktif
  "metadata": {
    "prompt_type": "educational",
    "creativity_level": 0.6,
    "language": "Indonesian",
    "timestamp": "2025-08-06T10:30:00.000Z",
    "ai_model_used": "gemini-1.5-flash", // Jika AI aktif
    "tokens_used": 150 // Jika AI aktif
  }
}
```
