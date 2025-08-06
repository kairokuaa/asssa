# Setup Google Gemini API untuk n8n

## 🔑 Mendapatkan Gemini API Key

### 1. Akses Google AI Studio

1. Buka https://aistudio.google.com/
2. Login dengan Google Account
3. Klik "Get API Key" di sidebar kiri
4. Klik "Create API Key"
5. Pilih project atau buat project baru
6. Copy API Key yang dihasilkan

### 2. Setup Credentials di n8n

#### Manual Setup (Recommended)

1. **Di n8n Dashboard**:

   - Settings → Credentials
   - "Add New Credential"
   - Cari "Google" atau "HTTP Request"

2. **Untuk HTTP Request Method**:
   - Credential Type: "Header Auth"
   - Name: "Google Gemini API"
   - Header Name: `Authorization`
   - Header Value: `Bearer YOUR_API_KEY`

#### Alternative: Custom Credential

```json
{
  "name": "Google Gemini Credentials",
  "type": "generic",
  "data": {
    "apiKey": "YOUR_GEMINI_API_KEY_HERE"
  }
}
```

## 🚀 Workflow Options

### Option 1: Gemini Only (Recommended untuk mulai)

File: `prompt-generator-gemini-workflow.json`

- Menggunakan Google Gemini sebagai AI provider
- Lebih ekonomis dari OpenAI
- Response quality sangat baik

### Option 2: Multi-AI Provider

File: `multi-ai-prompt-generator-workflow.json`

- Support OpenAI, Gemini, dan Claude
- User bisa memilih AI provider via parameter
- Lebih fleksibel tapi butuh setup multiple credentials

### Option 3: OpenAI (Original)

File: `prompt-generator-workflow.json`

- Menggunakan OpenAI ChatGPT
- Perlu OpenAI API key yang berbayar

## 📝 API Request Format

### Gemini Only

```json
{
  "prompt": "Jelaskan tentang AI",
  "type": "technical",
  "creativity": 0.7,
  "language": "Indonesian"
}
```

### Multi-AI Provider

```json
{
  "prompt": "Jelaskan tentang AI",
  "type": "technical",
  "creativity": 0.7,
  "language": "Indonesian",
  "provider": "gemini"
}
```

**Provider Options:**

- `"gemini"` - Google Gemini (default)
- `"openai"` - OpenAI ChatGPT
- `"claude"` - Anthropic Claude

## 🔧 Gemini API Configuration

### Models Available

- `gemini-1.5-flash` - Fast, ekonomis (default)
- `gemini-1.5-pro` - Lebih powerful, lebih mahal
- `gemini-1.0-pro` - Versi lama, stabil

### Parameters

```json
{
  "generationConfig": {
    "temperature": 0.7, // 0.0-1.0 creativity
    "maxOutputTokens": 1000, // max response length
    "topP": 0.8, // nucleus sampling
    "topK": 10 // top-k sampling
  }
}
```

### Safety Settings

```json
{
  "safetySettings": [
    {
      "category": "HARM_CATEGORY_HARASSMENT",
      "threshold": "BLOCK_MEDIUM_AND_ABOVE"
    },
    {
      "category": "HARM_CATEGORY_HATE_SPEECH",
      "threshold": "BLOCK_MEDIUM_AND_ABOVE"
    }
  ]
}
```

## 💰 Cost Comparison

### Google Gemini 1.5 Flash

- **Input**: $0.075 per 1M tokens
- **Output**: $0.30 per 1M tokens
- **Free tier**: 15 requests per minute

### OpenAI GPT-3.5 Turbo

- **Input**: $0.50 per 1M tokens
- **Output**: $1.50 per 1M tokens
- **No free tier**

### Anthropic Claude 3 Haiku

- **Input**: $0.25 per 1M tokens
- **Output**: $1.25 per 1M tokens
- **No free tier**

**✅ Gemini adalah pilihan paling ekonomis!**

## 🧪 Testing

### Test Gemini API

```powershell
# Test basic Gemini integration
$headers = @{ "Content-Type" = "application/json" }
$body = @{
    prompt = "Bagaimana cara belajar programming?"
    type = "educational"
    creativity = 0.7
    language = "Indonesian"
} | ConvertTo-Json

$response = Invoke-RestMethod -Uri "http://localhost:5678/webhook/generate-prompt" -Method POST -Headers $headers -Body $body
Write-Host ($response | ConvertTo-Json -Depth 10)
```

### Test Multi-Provider

```powershell
# Test with Gemini
$body1 = @{
    prompt = "Explain quantum computing"
    type = "technical"
    creativity = 0.5
    language = "English"
    provider = "gemini"
} | ConvertTo-Json

# Test with OpenAI (if configured)
$body2 = @{
    prompt = "Explain quantum computing"
    type = "technical"
    creativity = 0.5
    language = "English"
    provider = "openai"
} | ConvertTo-Json
```

## 🛠️ Troubleshooting

### Common Gemini API Errors

1. **403 Forbidden**

   - Check API key validity
   - Verify API key permissions
   - Check quota limits

2. **400 Bad Request**

   - Verify request format
   - Check required fields
   - Validate JSON structure

3. **429 Rate Limit**
   - Reduce request frequency
   - Check rate limits in Google Cloud Console

### Debug Steps

```powershell
# Check API key validity
curl -H "Content-Type: application/json" \
     -d '{"contents":[{"parts":[{"text":"Hello"}]}]}' \
     "https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=YOUR_API_KEY"
```

## 📋 Quick Setup Checklist

- [ ] Dapatkan Gemini API key dari Google AI Studio
- [ ] Setup credentials di n8n
- [ ] Import workflow file yang diinginkan:
  - [ ] `prompt-generator-gemini-workflow.json` (Gemini only)
  - [ ] `multi-ai-prompt-generator-workflow.json` (Multiple providers)
- [ ] Activate workflow
- [ ] Test dengan sample request
- [ ] Verify response format

## 🔄 Migration dari OpenAI ke Gemini

1. **Backup existing workflow**
2. **Import Gemini workflow**
3. **Update API credentials**
4. **Test functionality**
5. **Update client applications** (jika ada perubahan response format)

**Response format tetap sama, jadi migrasi mudah!**
