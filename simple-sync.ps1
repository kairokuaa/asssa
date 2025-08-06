# n8n Workflow Auto-Sync
param([string]$Action = "help")

$n8nUrl = "http://localhost:5678"
$workflowFile = "workflows/prompt-generator-gemini-workflow.json"

Write-Host "=== n8n Auto-Sync ===" -ForegroundColor Yellow

if ($Action -eq "export") {
    Write-Host "📤 Exporting workflow..." -ForegroundColor Cyan
    
    try {
        $workflows = Invoke-RestMethod -Uri "$n8nUrl/rest/workflows" -Method GET
        $target = $workflows.data | Where-Object { $_.name -like "*Gemini*" -or $_.name -like "*Prompt*" }
        
        if ($target) {
            $detail = Invoke-RestMethod -Uri "$n8nUrl/rest/workflows/$($target.id)" -Method GET
            
            $exportData = @{
                name = $detail.name
                nodes = $detail.nodes
                connections = $detail.connections
                settings = $detail.settings
                staticData = $detail.staticData
                tags = $detail.tags
                meta = @{ exportedAt = (Get-Date).ToString() }
            }
            
            $json = $exportData | ConvertTo-Json -Depth 10
            Set-Content -Path $workflowFile -Value $json -Encoding UTF8
            
            Write-Host "✅ Exported: $($detail.name)" -ForegroundColor Green
            Write-Host "📁 File: $workflowFile" -ForegroundColor Gray
        } else {
            Write-Host "❌ No workflow found" -ForegroundColor Red
        }
    } catch {
        Write-Host "❌ Export failed: $($_.Exception.Message)" -ForegroundColor Red
    }
}

elseif ($Action -eq "import") {
    Write-Host "📥 Importing workflow..." -ForegroundColor Cyan
    
    if (Test-Path $workflowFile) {
        try {
            $workflowData = Get-Content $workflowFile -Raw | ConvertFrom-Json
            
            $workflows = Invoke-RestMethod -Uri "$n8nUrl/rest/workflows" -Method GET
            $existing = $workflows.data | Where-Object { $_.name -eq $workflowData.name }
            
            if ($existing) {
                $updateData = @{
                    name = $workflowData.name
                    nodes = $workflowData.nodes
                    connections = $workflowData.connections
                    settings = $workflowData.settings
                    staticData = $workflowData.staticData
                    tags = $workflowData.tags
                } | ConvertTo-Json -Depth 10
                
                Invoke-RestMethod -Uri "$n8nUrl/rest/workflows/$($existing.id)" -Method PUT -Body $updateData -ContentType "application/json"
                Write-Host "✅ Updated: $($workflowData.name)" -ForegroundColor Green
            } else {
                $createData = $workflowData | ConvertTo-Json -Depth 10
                Invoke-RestMethod -Uri "$n8nUrl/rest/workflows" -Method POST -Body $createData -ContentType "application/json"
                Write-Host "✅ Created: $($workflowData.name)" -ForegroundColor Green
            }
        } catch {
            Write-Host "❌ Import failed: $($_.Exception.Message)" -ForegroundColor Red
        }
    } else {
        Write-Host "❌ File not found: $workflowFile" -ForegroundColor Red
    }
}

elseif ($Action -eq "test") {
    Write-Host "🧪 Testing workflow..." -ForegroundColor Cyan
    
    try {
        $testData = @{
            prompt = "Test auto-sync"
            type = "general"
            creativity = 0.7
            language = "Indonesian"
        } | ConvertTo-Json
        
        $response = Invoke-RestMethod -Uri "$n8nUrl/webhook/generate-prompt" -Method POST -Body $testData -ContentType "application/json" -TimeoutSec 10
        
        if ($response.enhanced_prompt) {
            Write-Host "✅ Test successful!" -ForegroundColor Green
            Write-Host "Result: $($response.enhanced_prompt)" -ForegroundColor Gray
        } else {
            Write-Host "⚠️ No enhanced prompt in response" -ForegroundColor Yellow
        }
    } catch {
        Write-Host "❌ Test failed: $($_.Exception.Message)" -ForegroundColor Red
    }
}

elseif ($Action -eq "watch") {
    Write-Host "� Starting watch mode..." -ForegroundColor Yellow
    Write-Host "Monitoring every 30 seconds. Press Ctrl+C to stop." -ForegroundColor Gray
    
    while ($true) {
        Start-Sleep -Seconds 30
        Write-Host "." -NoNewline -ForegroundColor Gray
        
        # Export current state
        try {
            $workflows = Invoke-RestMethod -Uri "$n8nUrl/rest/workflows" -Method GET
            $target = $workflows.data | Where-Object { $_.name -like "*Gemini*" -or $_.name -like "*Prompt*" }
            
            if ($target) {
                $detail = Invoke-RestMethod -Uri "$n8nUrl/rest/workflows/$($target.id)" -Method GET
                
                $exportData = @{
                    name = $detail.name
                    nodes = $detail.nodes
                    connections = $detail.connections
                    settings = $detail.settings
                    staticData = $detail.staticData
                    tags = $detail.tags
                    meta = @{ exportedAt = (Get-Date).ToString() }
                }
                
                $json = $exportData | ConvertTo-Json -Depth 10
                $currentContent = Get-Content $workflowFile -Raw -ErrorAction SilentlyContinue
                
                if ($json -ne $currentContent) {
                    Set-Content -Path $workflowFile -Value $json -Encoding UTF8
                    Write-Host "`n🔄 Changes detected and exported!" -ForegroundColor Green
                    
                    # Git commit if available
                    if (Get-Command git -ErrorAction SilentlyContinue) {
                        git add .
                        $commitMsg = "Auto-sync: " + (Get-Date -Format "yyyy-MM-dd HH:mm:ss")
                        git commit -m $commitMsg
                        Write-Host "📝 Committed to git" -ForegroundColor Cyan
                    }
                }
            }
        } catch {
            Write-Host "`n❌ Watch error: $($_.Exception.Message)" -ForegroundColor Red
        }
    }
}

else {
    Write-Host "Usage: .\simple-sync.ps1 -Action [export|import|test|watch]" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Commands:" -ForegroundColor Cyan
    Write-Host "  export - Export workflow from n8n to file" -ForegroundColor Gray
    Write-Host "  import - Import workflow from file to n8n" -ForegroundColor Gray
    Write-Host "  test   - Test workflow" -ForegroundColor Gray
    Write-Host "  watch  - Auto-export changes (with git commit)" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Examples:" -ForegroundColor Green
    Write-Host "  .\simple-sync.ps1 -Action export" -ForegroundColor White
    Write-Host "  .\simple-sync.ps1 -Action watch" -ForegroundColor White
}

function Import-WorkflowSimple {
    Write-Host "📥 Importing workflow to n8n..." -ForegroundColor Cyan
    
    if (!(Test-Path $workflowFile)) {
        Write-Host "❌ File not found: $workflowFile" -ForegroundColor Red
        return $false
    }
    
    try {
        # Read workflow file
        $workflowData = Get-Content $workflowFile -Raw | ConvertFrom-Json
        
        # Check if workflow already exists
        $workflows = Invoke-RestMethod -Uri "$n8nUrl/rest/workflows" -Method GET
        $existingWorkflow = $workflows.data | Where-Object { $_.name -eq $workflowData.name }
        
        if ($existingWorkflow) {
            # Update existing workflow
            $updateData = @{
                name = $workflowData.name
                nodes = $workflowData.nodes
                connections = $workflowData.connections
                settings = $workflowData.settings
                staticData = $workflowData.staticData
                tags = $workflowData.tags
            } | ConvertTo-Json -Depth 10
            
            $response = Invoke-RestMethod -Uri "$n8nUrl/rest/workflows/$($existingWorkflow.id)" -Method PUT -Body $updateData -ContentType "application/json"
            Write-Host "✅ Updated existing workflow: $($workflowData.name)" -ForegroundColor Green
        } else {
            # Create new workflow
            $createData = $workflowData | ConvertTo-Json -Depth 10
            $response = Invoke-RestMethod -Uri "$n8nUrl/rest/workflows" -Method POST -Body $createData -ContentType "application/json"
            Write-Host "✅ Created new workflow: $($workflowData.name)" -ForegroundColor Green
        }
        
        return $true
    } catch {
        Write-Host "❌ Import failed: $($_.Exception.Message)" -ForegroundColor Red
        return $false
    }
}

function Test-WorkflowSimple {
    Write-Host "🧪 Testing workflow..." -ForegroundColor Cyan
    
    try {
        $testData = @{
            prompt = "Test auto-sync system"
            type = "general"
            creativity = 0.7
            language = "Indonesian"
        } | ConvertTo-Json
        
        $response = Invoke-RestMethod -Uri "$n8nUrl/webhook/generate-prompt" -Method POST -Body $testData -ContentType "application/json" -TimeoutSec 10
        
        if ($response.enhanced_prompt) {
            Write-Host "✅ Workflow test successful!" -ForegroundColor Green
            Write-Host "Response: $($response.enhanced_prompt)" -ForegroundColor Gray
            return $true
        } else {
            Write-Host "⚠️ Workflow responding but no enhanced prompt" -ForegroundColor Yellow
            return $false
        }
    } catch {
        Write-Host "❌ Workflow test failed: $($_.Exception.Message)" -ForegroundColor Red
        return $false
    }
}

function Start-AutoWatch {
    Write-Host "👀 Starting auto-watch mode..." -ForegroundColor Yellow
    Write-Host "Monitoring n8n for changes every 30 seconds" -ForegroundColor Gray
    Write-Host "Press Ctrl+C to stop" -ForegroundColor Gray
    
    $lastExport = Get-Date
    
    while ($true) {
        Start-Sleep -Seconds 30
        
        Write-Host "." -NoNewline -ForegroundColor Gray
        
        # Export current state
        if (Export-WorkflowSimple) {
            # Check if file was modified (meaning there were changes)
            $fileTime = (Get-Item $workflowFile).LastWriteTime
            if ($fileTime -gt $lastExport) {
                Write-Host "`n🔄 Changes detected and exported!" -ForegroundColor Green
                $lastExport = Get-Date
                
                # Auto-commit if git is available
                if (Get-Command git -ErrorAction SilentlyContinue) {
                    git add .
                    git commit -m "Auto-sync: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
                    Write-Host "📝 Changes committed to git" -ForegroundColor Cyan
                }
            }
        }
    }
}

# Main execution
switch ($Action.ToLower()) {
    "export" {
        Export-WorkflowSimple
    }
    "import" {
        Import-WorkflowSimple
    }
    "test" {
        Test-WorkflowSimple
    }
    "watch" {
        Start-AutoWatch
    }
    "sync" {
        Write-Host "🔄 Running full sync..." -ForegroundColor Yellow
        Export-WorkflowSimple
        Test-WorkflowSimple
    }
    default {
        Write-Host "Usage: .\simple-sync.ps1 -Action [export|import|test|watch|sync]" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "Commands:" -ForegroundColor Cyan
        Write-Host "  export - Export workflow from n8n to file" -ForegroundColor Gray
        Write-Host "  import - Import workflow from file to n8n" -ForegroundColor Gray
        Write-Host "  test   - Test workflow functionality" -ForegroundColor Gray
        Write-Host "  watch  - Auto-export changes (with git commit)" -ForegroundColor Gray
        Write-Host "  sync   - Export + Test" -ForegroundColor Gray
        Write-Host ""
        Write-Host "Examples:" -ForegroundColor Green
        Write-Host "  .\simple-sync.ps1 -Action export" -ForegroundColor White
        Write-Host "  .\simple-sync.ps1 -Action watch" -ForegroundColor White
    }
}
