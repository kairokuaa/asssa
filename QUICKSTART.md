# Quick Start Guide - Repository "asssa"

## 🚀 **Setup Repository GitHub:**

### **Step 1: Selesaikan Pembuatan Repository**

1. **Klik "Create repository"** di GitHub
2. **Pastikan visibility = Public** (agar AI assistant bisa monitor)
3. **Jangan centang** "Add README", "Add .gitignore" (kita sudah punya)

### **Step 2: Push ke GitHub**

```powershell
# Setelah repository dibuat:
git push -u origin main
```

### **Step 3: Repository URL untuk Monitoring**

```
https://github.com/kairokuaa/asssa
```

## 🤖 **AI Assistant Monitoring Ready:**

- ✅ **Workflow structure** analysis
- ✅ **Error debugging** dari logs
- ✅ **Performance optimization**
- ✅ **Best practices** recommendations

---

## 🚀 Menjalankan n8n Prompt Generator

Ikuti langkah-langkah berikut untuk menjalankan sistem prompt generator:

### 1. Start Docker Services

```powershell
# Di VS Code, gunakan Task Runner (Ctrl+Shift+P > Tasks: Run Task)
# Pilih "Start n8n with Docker"

# Atau manual di terminal:
docker-compose up -d
```

### 2. Access n8n Dashboard

1. Buka browser ke: http://localhost:5678
2. Setup account admin pertama kali
3. Login ke dashboard

### 3. Import Workflow

1. Di n8n dashboard, klik menu "Workflows"
2. Klik "Import from file"
3. Upload file: `workflows/prompt-generator-workflow.json`
4. Activate workflow (toggle switch di kanan atas)

### 4. Test Workflow

```powershell
# Test basic functionality
$headers = @{ "Content-Type" = "application/json" }
$body = @{
    prompt = "Bagaimana cara belajar AI?"
    type = "educational"
    creativity = 0.7
    language = "Indonesian"
} | ConvertTo-Json

$response = Invoke-RestMethod -Uri "http://localhost:5678/webhook/generate-prompt" -Method POST -Headers $headers -Body $body
Write-Host ($response | ConvertTo-Json -Depth 10)
```

## 🎯 Available Endpoints

### POST /webhook/generate-prompt

Generate dan enhance prompts dengan AI

**Request Body:**

```json
{
  "prompt": "Your input prompt",
  "type": "educational|creative-writing|technical|marketing|general",
  "creativity": 0.1, // 0.1 to 1.0
  "language": "Indonesian|English"
}
```

**Response:**

```json
{
  "success": true,
  "original_prompt": "Your input",
  "enhanced_prompt": "AI enhanced version",
  "metadata": {
    "prompt_type": "educational",
    "creativity_level": 0.7,
    "language": "Indonesian",
    "timestamp": "2025-01-08T10:00:00.000Z"
  }
}
```

## 🔧 Configuration

### AI Provider Setup (Optional)

Untuk menggunakan OpenAI integration:

1. **Get OpenAI API Key**:

   - Daftar di https://platform.openai.com/
   - Generate API key

2. **Add Credentials di n8n**:

   - Settings > Credentials
   - Add New Credential > OpenAI
   - Input API key

3. **Enable AI Integration**:
   - Edit workflow
   - Set prompt type = "technical" untuk trigger AI request
   - Atau modify kondisi di node "Check AI Integration"

### Customize Templates

Edit file `templates/prompt-templates.md` untuk menambah template baru, lalu update workflow code.

## 📊 Monitoring

### Check Container Status

```powershell
docker ps
docker-compose logs n8n
```

### n8n Health Check

```powershell
curl http://localhost:5678/healthz
```

## 🛠️ Development

### Edit Workflow

1. Modify workflow di n8n interface
2. Export workflow: Settings > Export
3. Replace file di `workflows/prompt-generator-workflow.json`

### Add New Features

1. Edit template di `templates/`
2. Update workflow logic
3. Test dengan scripts di `scripts/test-scripts.md`

## 🚨 Troubleshooting

### Port 5678 Already in Use

```powershell
# Check what's using the port
netstat -ano | findstr :5678

# Change port in docker-compose.yml if needed
ports:
  - "5679:5678"  # Change external port
```

### Workflow Not Responding

1. Check workflow is activated
2. Verify webhook URL: http://localhost:5678/webhook/generate-prompt
3. Check n8n logs for errors

### Performance Issues

1. Increase Docker memory allocation
2. Enable Redis caching (uncomment in docker-compose.yml)
3. Optimize prompt templates

---

**🎉 Selamat! Sistem n8n Prompt Generator sudah siap digunakan!**

Access n8n dashboard di: http://localhost:5678
