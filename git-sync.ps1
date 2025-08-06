# Git Integration for n8n Workflows
param(
    [string]$Action = "setup",
    [string]$RemoteUrl = "",
    [string]$Branch = "main"
)

Write-Host "=== Git Integration for n8n Workflows ===" -ForegroundColor Yellow

function Initialize-GitRepo {
    if (!(Test-Path ".git")) {
        Write-Host "🚀 Initializing Git repository..." -ForegroundColor Cyan
        git init
        
        # Create .gitignore
        $gitignore = @"
# n8n data files
n8n_data/database.sqlite
n8n_data/crash.journal
n8n_data/n8nEventLog.log
n8n_data/binaryData/
n8n_data/credentials/
n8n_data/ssh/

# Docker volumes
.env.local

# Logs
*.log

# Temporary files
*.tmp
*.temp

# OS files
.DS_Store
Thumbs.db
"@
        Set-Content -Path ".gitignore" -Value $gitignore
        
        Write-Host "✅ Git repository initialized!" -ForegroundColor Green
    } else {
        Write-Host "ℹ️ Git repository already exists" -ForegroundColor Gray
    }
}

function Add-GitRemote {
    param($Url)
    
    if ($Url) {
        try {
            $existingRemote = git remote get-url origin 2>$null
            if ($existingRemote) {
                Write-Host "🔄 Updating remote URL..." -ForegroundColor Cyan
                git remote set-url origin $Url
            } else {
                Write-Host "➕ Adding remote repository..." -ForegroundColor Cyan
                git remote add origin $Url
            }
            Write-Host "✅ Remote added: $Url" -ForegroundColor Green
        } catch {
            Write-Host "❌ Failed to add remote: $($_.Exception.Message)" -ForegroundColor Red
        }
    }
}

function Commit-Changes {
    param($Message = "Auto-sync workflow changes")
    
    Write-Host "📝 Committing changes..." -ForegroundColor Cyan
    
    git add .
    git commit -m $Message
    
    Write-Host "✅ Changes committed!" -ForegroundColor Green
}

function Push-ToRemote {
    Write-Host "⬆️ Pushing to remote..." -ForegroundColor Cyan
    
    try {
        git push origin $Branch
        Write-Host "✅ Pushed to remote successfully!" -ForegroundColor Green
    } catch {
        Write-Host "❌ Push failed: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host "💡 Try: git push -u origin $Branch (for first push)" -ForegroundColor Yellow
    }
}

function Pull-FromRemote {
    Write-Host "⬇️ Pulling from remote..." -ForegroundColor Cyan
    
    try {
        git pull origin $Branch
        Write-Host "✅ Pulled from remote successfully!" -ForegroundColor Green
        
        # Auto-import updated workflows
        Write-Host "🔄 Auto-importing updated workflows..." -ForegroundColor Cyan
        .\auto-sync.ps1 -Action import
        
    } catch {
        Write-Host "❌ Pull failed: $($_.Exception.Message)" -ForegroundColor Red
    }
}

function Start-AutoGitSync {
    Write-Host "🔄 Starting auto-git sync..." -ForegroundColor Yellow
    Write-Host "This will:" -ForegroundColor Gray
    Write-Host "  1. Export workflow from n8n" -ForegroundColor Gray
    Write-Host "  2. Commit changes to git" -ForegroundColor Gray
    Write-Host "  3. Push to remote repository" -ForegroundColor Gray
    Write-Host "  4. Watch for file changes" -ForegroundColor Gray
    Write-Host "Press Ctrl+C to stop..." -ForegroundColor Gray
    
    while ($true) {
        Start-Sleep -Seconds 30
        
        # Export current workflow
        .\auto-sync.ps1 -Action export
        
        # Check for changes
        $status = git status --porcelain
        if ($status) {
            Write-Host "`n📝 Changes detected, committing..." -ForegroundColor Cyan
            Commit-Changes "Auto-sync: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
            Push-ToRemote
        } else {
            Write-Host "." -NoNewline -ForegroundColor Gray
        }
    }
}

# Main execution
switch ($Action.ToLower()) {
    "setup" {
        Initialize-GitRepo
        if ($RemoteUrl) {
            Add-GitRemote $RemoteUrl
        }
        Write-Host "`n📋 Setup complete! Next steps:" -ForegroundColor Green
        Write-Host "  1. Run: .\git-sync.ps1 -Action commit" -ForegroundColor Gray
        Write-Host "  2. Run: .\git-sync.ps1 -Action push" -ForegroundColor Gray
        Write-Host "  3. Run: .\git-sync.ps1 -Action auto (for continuous sync)" -ForegroundColor Gray
    }
    "commit" {
        Commit-Changes
    }
    "push" {
        Push-ToRemote
    }
    "pull" {
        Pull-FromRemote
    }
    "auto" {
        Start-AutoGitSync
    }
    default {
        Write-Host "Usage: .\git-sync.ps1 -Action [setup|commit|push|pull|auto] [-RemoteUrl <url>]" -ForegroundColor Yellow
        Write-Host "  setup  - Initialize git repo and add remote" -ForegroundColor Gray
        Write-Host "  commit - Commit current changes" -ForegroundColor Gray
        Write-Host "  push   - Push to remote repository" -ForegroundColor Gray
        Write-Host "  pull   - Pull from remote and auto-import" -ForegroundColor Gray
        Write-Host "  auto   - Continuous auto-sync (export + commit + push)" -ForegroundColor Gray
    }
}
