# Setup Auto-Sync System
Write-Host "=== Setting up n8n Auto-Sync System ===" -ForegroundColor Yellow

# 1. Test n8n connection
Write-Host "`n1. Testing n8n connection..." -ForegroundColor Cyan
try {
    $health = Invoke-RestMethod -Uri "http://localhost:5678/healthz" -Method GET
    Write-Host "✅ n8n is running and healthy" -ForegroundColor Green
} catch {
    Write-Host "❌ n8n is not accessible. Make sure it's running!" -ForegroundColor Red
    exit 1
}

# 2. Export current workflow
Write-Host "`n2. Exporting current workflow..." -ForegroundColor Cyan
.\auto-sync.ps1 -Action export

# 3. Initialize git repository
Write-Host "`n3. Setting up git repository..." -ForegroundColor Cyan
.\git-sync.ps1 -Action setup

# 4. Create initial commit
Write-Host "`n4. Creating initial commit..." -ForegroundColor Cyan
.\git-sync.ps1 -Action commit

# 5. Setup VS Code tasks for auto-sync
Write-Host "`n5. Setting up VS Code tasks..." -ForegroundColor Cyan
$tasksDir = ".vscode"
if (!(Test-Path $tasksDir)) {
    New-Item -ItemType Directory -Path $tasksDir
}

$tasksContent = @"
{
    "version": "2.0.0",
    "tasks": [
        {
            "label": "Start Auto-Sync",
            "type": "shell",
            "command": "powershell",
            "args": ["-File", "./auto-sync.ps1", "-Action", "sync"],
            "group": "build",
            "isBackground": true,
            "presentation": {
                "echo": true,
                "reveal": "always",
                "focus": false,
                "panel": "new",
                "showReuseMessage": true,
                "clear": false
            },
            "problemMatcher": []
        },
        {
            "label": "Export Workflow",
            "type": "shell",
            "command": "powershell",
            "args": ["-File", "./auto-sync.ps1", "-Action", "export"],
            "group": "build",
            "isBackground": false
        },
        {
            "label": "Import Workflow",
            "type": "shell",
            "command": "powershell",
            "args": ["-File", "./auto-sync.ps1", "-Action", "import"],
            "group": "build",
            "isBackground": false
        },
        {
            "label": "Git Push",
            "type": "shell",
            "command": "powershell",
            "args": ["-File", "./git-sync.ps1", "-Action", "push"],
            "group": "build",
            "isBackground": false
        },
        {
            "label": "Git Pull & Import",
            "type": "shell",
            "command": "powershell",
            "args": ["-File", "./git-sync.ps1", "-Action", "pull"],
            "group": "build",
            "isBackground": false
        },
        {
            "label": "Open Sync Dashboard",
            "type": "shell",
            "command": "start",
            "args": ["sync-dashboard.html"],
            "group": "test",
            "isBackground": false
        }
    ]
}
"@

Set-Content -Path "$tasksDir/tasks.json" -Value $tasksContent

Write-Host "`n✅ Setup complete!" -ForegroundColor Green
Write-Host "`n📋 Available commands:" -ForegroundColor Yellow
Write-Host "  Auto-Sync:" -ForegroundColor Cyan
Write-Host "    .\auto-sync.ps1 -Action watch     # Watch for file changes" -ForegroundColor Gray
Write-Host "    .\auto-sync.ps1 -Action export    # Export from n8n to file" -ForegroundColor Gray
Write-Host "    .\auto-sync.ps1 -Action import    # Import from file to n8n" -ForegroundColor Gray
Write-Host "    .\auto-sync.ps1 -Action sync      # Bidirectional sync" -ForegroundColor Gray

Write-Host "`n  Git Integration:" -ForegroundColor Cyan
Write-Host "    .\git-sync.ps1 -Action commit     # Commit changes" -ForegroundColor Gray
Write-Host "    .\git-sync.ps1 -Action push       # Push to remote" -ForegroundColor Gray
Write-Host "    .\git-sync.ps1 -Action pull       # Pull and auto-import" -ForegroundColor Gray
Write-Host "    .\git-sync.ps1 -Action auto       # Continuous auto-sync" -ForegroundColor Gray

Write-Host "`n  VS Code Tasks (Ctrl+Shift+P > Tasks: Run Task):" -ForegroundColor Cyan
Write-Host "    Start Auto-Sync                   # Background auto-sync" -ForegroundColor Gray
Write-Host "    Export/Import Workflow            # Manual sync" -ForegroundColor Gray
Write-Host "    Git Push/Pull                     # Git operations" -ForegroundColor Gray
Write-Host "    Open Sync Dashboard               # Visual dashboard" -ForegroundColor Gray

Write-Host "`n🚀 Quick Start:" -ForegroundColor Green
Write-Host "1. Open sync-dashboard.html in browser for visual control" -ForegroundColor White
Write-Host "2. Or run: .\auto-sync.ps1 -Action sync (for CLI auto-sync)" -ForegroundColor White
Write-Host "3. Make changes in n8n dashboard" -ForegroundColor White
Write-Host "4. Changes will auto-export and commit to git!" -ForegroundColor White

Write-Host "`n🌐 Next: Add remote repository:" -ForegroundColor Yellow
Write-Host ".\git-sync.ps1 -Action setup -RemoteUrl https://github.com/username/n8n-workflows.git" -ForegroundColor Gray
