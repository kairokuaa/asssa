# Auto Sync n8n Workflow
param(
    [string]$Action = "watch",
    [string]$WorkflowName = "prompt-generator-gemini",
    [int]$Interval = 5
)

$workflowFile = "workflows\$WorkflowName-workflow.json"
$n8nApiBase = "http://localhost:5678/rest"

Write-Host "=== n8n Auto Sync System ===" -ForegroundColor Yellow
Write-Host "Mode: $Action" -ForegroundColor Cyan
Write-Host "Workflow: $WorkflowName" -ForegroundColor Cyan
Write-Host "File: $workflowFile" -ForegroundColor Gray

function Get-N8nWorkflows {
    try {
        $workflows = Invoke-RestMethod -Uri "$n8nApiBase/workflows" -Method GET
        return $workflows.data
    } catch {
        Write-Host "❌ Cannot connect to n8n API: $($_.Exception.Message)" -ForegroundColor Red
        return $null
    }
}

function Export-WorkflowFromN8n {
    param($WorkflowId)
    
    try {
        $workflow = Invoke-RestMethod -Uri "$n8nApiBase/workflows/$WorkflowId" -Method GET
        
        # Clean up for export (remove runtime data)
        $cleanWorkflow = @{
            name = $workflow.name
            nodes = $workflow.nodes
            connections = $workflow.connections
            settings = $workflow.settings
            staticData = $workflow.staticData
            tags = $workflow.tags
            meta = @{
                exportedAt = (Get-Date).ToString("yyyy-MM-ddTHH:mm:ss.fffZ")
                version = "1.0"
            }
        }
        
        $json = $cleanWorkflow | ConvertTo-Json -Depth 10
        Set-Content -Path $workflowFile -Value $json -Encoding UTF8
        
        Write-Host "✅ Exported workflow to: $workflowFile" -ForegroundColor Green
        return $true
    } catch {
        Write-Host "❌ Export failed: $($_.Exception.Message)" -ForegroundColor Red
        return $false
    }
}

function Import-WorkflowToN8n {
    param($FilePath)
    
    if (!(Test-Path $FilePath)) {
        Write-Host "❌ File not found: $FilePath" -ForegroundColor Red
        return $false
    }
    
    try {
        $workflowData = Get-Content $FilePath -Raw | ConvertFrom-Json
        
        # Find existing workflow
        $workflows = Get-N8nWorkflows
        $existingWorkflow = $workflows | Where-Object { $_.name -eq $workflowData.name }
        
        if ($existingWorkflow) {
            # Update existing workflow
            $updateData = @{
                name = $workflowData.name
                nodes = $workflowData.nodes
                connections = $workflowData.connections
                settings = $workflowData.settings
                staticData = $workflowData.staticData
                tags = $workflowData.tags
            }
            
            $response = Invoke-RestMethod -Uri "$n8nApiBase/workflows/$($existingWorkflow.id)" -Method PUT -Body ($updateData | ConvertTo-Json -Depth 10) -ContentType "application/json"
            Write-Host "✅ Updated existing workflow: $($workflowData.name)" -ForegroundColor Green
        } else {
            # Create new workflow
            $response = Invoke-RestMethod -Uri "$n8nApiBase/workflows" -Method POST -Body ($workflowData | ConvertTo-Json -Depth 10) -ContentType "application/json"
            Write-Host "✅ Created new workflow: $($workflowData.name)" -ForegroundColor Green
        }
        
        return $true
    } catch {
        Write-Host "❌ Import failed: $($_.Exception.Message)" -ForegroundColor Red
        return $false
    }
}

function Watch-WorkflowChanges {
    $lastModified = (Get-Item $workflowFile -ErrorAction SilentlyContinue).LastWriteTime
    
    Write-Host "👀 Watching for changes in: $workflowFile" -ForegroundColor Yellow
    Write-Host "Press Ctrl+C to stop watching..." -ForegroundColor Gray
    
    while ($true) {
        Start-Sleep -Seconds $Interval
        
        if (Test-Path $workflowFile) {
            $currentModified = (Get-Item $workflowFile).LastWriteTime
            
            if ($currentModified -gt $lastModified) {
                Write-Host "`n🔄 File changed, importing to n8n..." -ForegroundColor Cyan
                
                if (Import-WorkflowToN8n $workflowFile) {
                    Write-Host "✅ Auto-import successful!" -ForegroundColor Green
                } else {
                    Write-Host "❌ Auto-import failed!" -ForegroundColor Red
                }
                
                $lastModified = $currentModified
            }
        } else {
            Write-Host "⚠️ Workflow file not found: $workflowFile" -ForegroundColor Yellow
        }
    }
}

function Sync-Bidirectional {
    Write-Host "🔄 Starting bidirectional sync..." -ForegroundColor Yellow
    
    # First, export current state from n8n
    $workflows = Get-N8nWorkflows
    $targetWorkflow = $workflows | Where-Object { $_.name -like "*$WorkflowName*" }
    
    if ($targetWorkflow) {
        Write-Host "📥 Exporting current workflow from n8n..." -ForegroundColor Cyan
        Export-WorkflowFromN8n $targetWorkflow.id
    }
    
    # Then start watching for file changes
    Watch-WorkflowChanges
}

# Main execution
switch ($Action.ToLower()) {
    "watch" {
        Watch-WorkflowChanges
    }
    "export" {
        $workflows = Get-N8nWorkflows
        $targetWorkflow = $workflows | Where-Object { $_.name -like "*$WorkflowName*" }
        if ($targetWorkflow) {
            Export-WorkflowFromN8n $targetWorkflow.id
        } else {
            Write-Host "❌ Workflow not found in n8n" -ForegroundColor Red
        }
    }
    "import" {
        Import-WorkflowToN8n $workflowFile
    }
    "sync" {
        Sync-Bidirectional
    }
    default {
        Write-Host "Usage: .\auto-sync.ps1 -Action [watch|export|import|sync]" -ForegroundColor Yellow
        Write-Host "  watch  - Watch file changes and auto-import" -ForegroundColor Gray
        Write-Host "  export - Export workflow from n8n to file" -ForegroundColor Gray
        Write-Host "  import - Import workflow from file to n8n" -ForegroundColor Gray
        Write-Host "  sync   - Bidirectional sync (export + watch)" -ForegroundColor Gray
    }
}
