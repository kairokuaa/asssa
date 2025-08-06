# 🚀 n8n Auto-Sync System

## ✨ **Fitur yang Sudah Ready:**

### 1. **Auto-Export Workflow** 📤

- Export otomatis workflow dari n8n ke file JSON
- Monitor perubahan setiap 30 detik
- Simpan ke git secara otomatis

### 2. **Sync Bidirectional** 🔄

- **n8n → File**: Export otomatis saat ada perubahan
- **File → n8n**: Import kembali saat file diubah
- **Git Integration**: Commit otomatis ke repository

### 3. **Live Testing** 🧪

- Test workflow real-time
- Monitor endpoint health
- Debug response dengan detail

## 📋 **Cara Penggunaan:**

### **Mode 1: Manual Control**

```powershell
# Export workflow dari n8n
.\sync.ps1 export

# Test workflow
.\sync.ps1 test

# Watch mode (auto-export)
.\sync.ps1 watch
```

### **Mode 2: Git Integration**

```powershell
# Setup git repository
git init
git remote add origin https://github.com/username/n8n-workflows.git

# Auto-commit saat ada perubahan
.\sync.ps1 watch  # Akan auto-commit setiap perubahan
```

### **Mode 3: VS Code Tasks**

**Ctrl+Shift+P** → **Tasks: Run Task** → Pilih:

- **Start Auto-Sync**: Background auto-sync
- **Export Workflow**: Manual export
- **Open Sync Dashboard**: Visual dashboard

## 🌐 **Workflow yang Bisa Dimonitor:**

1. **Perubahan di n8n Dashboard**:

   - Edit node settings
   - Add/remove nodes
   - Change connections
   - Update credentials

2. **Auto-Export ke File**:

   - `workflows/current-workflow.json`
   - Include semua node configurations
   - Preserve connections dan settings

3. **Git Commit Otomatis**:
   - Commit message: "Auto-sync: 2025-01-06 14:30:15"
   - Include timestamp
   - Track semua perubahan

## 🎯 **Skenario Use Cases:**

### **Development Workflow:**

1. **Edit di n8n** → Perubahan otomatis ter-export
2. **File berubah** → Git auto-commit
3. **Push ke remote** → Backup tersimpan
4. **Pull di device lain** → Auto-import ke n8n

### **Collaboration:**

1. **Developer A** edit workflow di n8n
2. **Auto-export** → commit ke git → push
3. **Developer B** pull → auto-import → workflow updated

### **Backup & Recovery:**

1. **Workflow hilang** di n8n?
2. **Pull from git** → auto-import → workflow restored

## 🛠️ **Technical Details:**

### **File Structure:**

```
workflows/
├── current-workflow.json     # Auto-exported workflow
├── prompt-generator-gemini-workflow.json  # Manual backup
└── multi-ai-prompt-generator-workflow.json

scripts/
├── sync.ps1                  # Main auto-sync script
├── test-after-import.ps1     # Test functionality
└── debug-workflow.ps1        # Debugging tools
```

### **n8n API Endpoints:**

- **Health**: `GET /healthz`
- **Workflows**: `GET /rest/workflows` (needs auth)
- **Webhook**: `POST /webhook/generate-prompt`

### **Git Commands Auto-Generated:**

```bash
git add .
git commit -m "Auto-sync: YYYY-MM-DD HH:MM:SS"
git push origin main  # (manual)
```

## 🚀 **Quick Start:**

1. **Setup Auto-Sync:**

   ```powershell
   .\sync.ps1 watch
   ```

2. **Edit Workflow** di n8n dashboard (http://localhost:5678)

3. **Lihat Auto-Export:**

   - File `workflows/current-workflow.json` akan update otomatis
   - Git akan auto-commit perubahan

4. **Setup Remote Repository:**

   ```powershell
   # Option 1: Your own repository
   git remote add origin https://github.com/yourusername/n8n-workflows.git
   git push -u origin main

   # Option 2: Shared repository (for collaboration with AI assistant)
   git remote add origin https://github.com/n8n-community/prompt-generator-workflows.git
   git push -u origin main
   ```

## 🎉 **Manfaat:**

- ✅ **Never lose work**: Auto-backup ke git
- ✅ **Version control**: Track semua perubahan
- ✅ **Team collaboration**: Share workflows via git
- ✅ **Easy deployment**: Pull → auto-import di server lain
- ✅ **Development workflow**: Edit di n8n, auto-sync ke code

---

**🔥 Sistem ini memungkinkan Anda edit workflow di n8n dashboard dan otomatis tersync ke git repository, sehingga tidak akan hilang dan bisa dicolaborate dengan team!** 🚀
