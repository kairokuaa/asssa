# N8N Prompt Generator - Docker Setup

Sistem otomasi n8n untuk generating dan enhancing prompts AI dengan berbagai template dan integrasi AI provider.

## 🚀 Quick Start

### Prerequisites

- Docker Desktop untuk Windows
- PowerShell (untuk testing scripts)
- Text editor atau VS Code

### Installation

1. **Clone atau download project ini**

   ```powershell
   cd "f:\My Online job\n8n"
   ```

2. **Start n8n dengan Docker**

   ```powershell
   docker-compose up -d
   ```

3. **Access n8n Interface**

   - Buka browser: http://localhost:5678
   - Setup account pertama kali
   - Import workflow dari folder `workflows/`

4. **Import Workflow**
   - Di n8n interface, klik "Import from file"
   - Upload file `workflows/prompt-generator-workflow.json`
   - Activate workflow

## 📋 Features

### 🎯 Prompt Enhancement Engine

- **Multiple Prompt Types**: Creative writing, technical, marketing, educational, general
- **Creativity Levels**: Adjustable dari 0.1 (structured) sampai 1.0 (very creative)
- **Multi-language Support**: Indonesian, English, dll
- **Template System**: Pre-built templates untuk berbagai use case

### 🔌 AI Provider Integration

- **OpenAI GPT**: Integrasi langsung dengan ChatGPT
- **Flexible API**: Mudah ditambahkan provider lain (Anthropic, Google, dll)
- **Error Handling**: Fallback ke enhanced prompt jika AI provider tidak tersedia

### 📊 Response Format

```json
{
  "success": true,
  "original_prompt": "User input",
  "enhanced_prompt": "Enhanced version with template",
  "ai_response": "AI generated response (optional)",
  "metadata": {
    "prompt_type": "educational",
    "creativity_level": 0.7,
    "language": "Indonesian",
    "timestamp": "2025-01-08T10:00:00.000Z",
    "template_used": {...}
  }
}
```

## 🛠️ Configuration

### Environment Variables

Edit `docker-compose.yml` untuk kustomisasi:

```yaml
environment:
  - N8N_HOST=localhost # Host untuk webhook
  - N8N_PORT=5678 # Port n8n
  - GENERIC_TIMEZONE=Asia/Jakarta # Timezone
  - N8N_LOG_LEVEL=info # Log level
```

### AI Provider Setup

1. **OpenAI Integration**:

   - Daftar di https://platform.openai.com/
   - Generate API key
   - Di n8n: Settings > Credentials > Add New > OpenAI
   - Input API key

2. **Other Providers**:
   - Duplicate HTTP Request node
   - Update endpoint dan headers
   - Modify request format sesuai provider

## 📚 Usage Examples

### Basic Prompt Enhancement

```powershell
# PowerShell
$headers = @{ "Content-Type" = "application/json" }
$body = @{
    prompt = "Bagaimana cara belajar programming?"
    type = "educational"
    creativity = 0.7
    language = "Indonesian"
} | ConvertTo-Json

$response = Invoke-RestMethod -Uri "http://localhost:5678/webhook/generate-prompt" -Method POST -Headers $headers -Body $body
```

### cURL

```bash
curl -X POST http://localhost:5678/webhook/generate-prompt \
  -H "Content-Type: application/json" \
  -d '{
    "prompt": "Write a story about AI",
    "type": "creative-writing",
    "creativity": 0.9,
    "language": "English"
  }'
```

### JavaScript/Fetch

```javascript
const response = await fetch("http://localhost:5678/webhook/generate-prompt", {
  method: "POST",
  headers: { "Content-Type": "application/json" },
  body: JSON.stringify({
    prompt: "Explain quantum computing",
    type: "technical",
    creativity: 0.3,
    language: "Indonesian",
  }),
});

const result = await response.json();
console.log(result.enhanced_prompt);
```

## 🎨 Prompt Types

| Type               | Description                               | Best Use Cases                                  |
| ------------------ | ----------------------------------------- | ----------------------------------------------- |
| `creative-writing` | For stories, novels, creative content     | Fiction, blog posts, creative articles          |
| `technical`        | For technical explanations, documentation | Code documentation, tutorials, technical guides |
| `marketing`        | For promotional content, copywriting      | Product descriptions, ads, social media         |
| `educational`      | For teaching and learning content         | Tutorials, explanations, course materials       |
| `general`          | Default template for general purposes     | General questions, mixed content                |

## 🔧 Troubleshooting

### Common Issues

1. **n8n tidak bisa diakses**

   ```powershell
   # Check container status
   docker ps

   # Restart if needed
   docker-compose restart
   ```

2. **Webhook tidak respond**

   - Pastikan workflow sudah diaktifkan
   - Check logs: `docker-compose logs n8n`
   - Verify webhook URL di workflow settings

3. **AI Integration errors**
   - Verify API credentials di n8n
   - Check API quota/limits
   - Review error logs

### Performance Optimization

1. **Enable Redis Caching**

   - Uncomment Redis service di docker-compose.yml
   - Configure n8n untuk menggunakan Redis

2. **Adjust Memory Limits**
   ```yaml
   services:
     n8n:
       deploy:
         resources:
           limits:
             memory: 1G
   ```

## 📁 Project Structure

```
f:\My Online job\n8n\
├── docker-compose.yml          # Docker configuration
├── workflows/                  # n8n workflow files
│   └── prompt-generator-workflow.json
├── templates/                  # Prompt templates library
│   └── prompt-templates.md
├── scripts/                   # Testing and utility scripts
│   └── test-scripts.md
├── .github/                   # GitHub and VS Code configs
│   └── copilot-instructions.md
└── README.md                  # This file
```

## 🔄 Development Workflow

1. **Modify Templates**: Edit files di folder `templates/`
2. **Update Workflow**:
   - Edit di n8n interface
   - Export updated workflow
   - Replace file di `workflows/`
3. **Test Changes**: Use scripts di `scripts/test-scripts.md`
4. **Deploy**: Restart containers jika perlu

## 🚀 Advanced Usage

### Custom Templates

Add new templates di `prompt-templates.md` dan update workflow code:

```javascript
const promptTemplates = {
  "your-new-type": {
    prefix: "Your prefix",
    structure: "Your structure",
    suffix: "Your suffix",
  },
  // ... existing templates
};
```

### Multiple AI Providers

Duplicate dan modify HTTP Request node untuk provider lain:

```javascript
// Anthropic Claude example
const anthropicBody = {
  model: "claude-3-sonnet-20240229",
  max_tokens: 1000,
  messages: [{ role: "user", content: enhancedPrompt }],
};
```

### Webhook Security

Add authentication ke webhook:

```javascript
// Validate API key
const apiKey = $json.headers["x-api-key"];
if (apiKey !== "your-secret-key") {
  throw new Error("Unauthorized");
}
```

## 📝 Contributing

1. Fork repository ini
2. Create feature branch
3. Test changes thoroughly
4. Submit pull request dengan deskripsi lengkap

## 📄 License

MIT License - feel free to use and modify for your needs.

## 🆘 Support

Jika ada masalah atau pertanyaan:

1. Check troubleshooting section di atas
2. Review n8n logs: `docker-compose logs n8n`
3. Test dengan scripts di folder `scripts/`
4. Create issue dengan detail error dan steps to reproduce
