<#
.SYNOPSIS
    Azure First Pipeline - Cleanup Resources Script

.DESCRIPTION
    This PowerShell script removes all resources created for the first Azure data pipeline.
    It deletes the entire resource group and all contained resources.

.PARAMETER Environment
    The environment name (dev, staging, prod). Default: dev

.PARAMETER ResourceGroupName
    Optional. Override the resource group name to delete.

.PARAMETER Force
    Skip confirmation prompt.

.EXAMPLE
    .\cleanup_resources.ps1 -Environment dev

.EXAMPLE
    .\cleanup_resources.ps1 -ResourceGroupName "rg-first-pipeline-dev" -Force

.NOTES
    Author: Azure Big Data Interview Prep
    Requires: Az PowerShell module (Install-Module -Name Az)
    WARNING: This script permanently deletes resources!
#>

[CmdletBinding()]
param(
    [Parameter()]
    [ValidateSet("dev", "staging", "prod")]
    [string]$Environment = "dev",

    [Parameter()]
    [string]$ResourceGroupName = "",

    [Parameter()]
    [switch]$Force
)

#Requires -Modules Az.Accounts, Az.Resources

# ============================================================================
# Configuration
# ============================================================================

$ErrorActionPreference = "Stop"

if (-not $ResourceGroupName) {
    $ResourceGroupName = "rg-first-pipeline-$Environment"
}

# ============================================================================
# Helper Functions
# ============================================================================

function Write-Banner {
    Write-Host ""
    Write-Host "╔════════════════════════════════════════════════════════════════════╗" -ForegroundColor Red
    Write-Host "║           Azure First Pipeline - Resource Cleanup                   ║" -ForegroundColor Red
    Write-Host "╠════════════════════════════════════════════════════════════════════╣" -ForegroundColor Red
    Write-Host "║                                                                    ║" -ForegroundColor Red
    Write-Host "║  ⚠️  WARNING: This will PERMANENTLY DELETE all resources!          ║" -ForegroundColor Red
    Write-Host "║                                                                    ║" -ForegroundColor Red
    Write-Host "║  Resource Group: $($ResourceGroupName.PadRight(44))║" -ForegroundColor Red
    Write-Host "║                                                                    ║" -ForegroundColor Red
    Write-Host "╚════════════════════════════════════════════════════════════════════╝" -ForegroundColor Red
    Write-Host ""
}

function Write-Step {
    param([string]$Message)
    Write-Host "[STEP] " -ForegroundColor Blue -NoNewline
    Write-Host $Message
}

function Write-Success {
    param([string]$Message)
    Write-Host "[SUCCESS] " -ForegroundColor Green -NoNewline
    Write-Host $Message
}

function Write-Warning {
    param([string]$Message)
    Write-Host "[WARNING] " -ForegroundColor Yellow -NoNewline
    Write-Host $Message
}

function Write-Info {
    param([string]$Message)
    Write-Host "[INFO] " -ForegroundColor Cyan -NoNewline
    Write-Host $Message
}

# ============================================================================
# Main Script
# ============================================================================

try {
    Write-Banner

    # Check if logged in
    Write-Step "Checking Azure login status..."
    $context = Get-AzContext
    if (-not $context) {
        Write-Warning "Not logged in to Azure. Initiating login..."
        Connect-AzAccount
        $context = Get-AzContext
    }
    Write-Success "Logged in as: $($context.Account.Id)"
    Write-Info "Using subscription: $($context.Subscription.Name)"

    # Check if resource group exists
    Write-Step "Checking if Resource Group exists..."
    $rg = Get-AzResourceGroup -Name $ResourceGroupName -ErrorAction SilentlyContinue
    
    if (-not $rg) {
        Write-Warning "Resource Group '$ResourceGroupName' does not exist. Nothing to delete."
        exit 0
    }

    # List resources that will be deleted
    Write-Step "Resources that will be deleted:"
    $resources = Get-AzResource -ResourceGroupName $ResourceGroupName
    
    if ($resources.Count -eq 0) {
        Write-Info "No resources found in the resource group."
    }
    else {
        Write-Host ""
        foreach ($resource in $resources) {
            Write-Host "  - " -NoNewline
            Write-Host "$($resource.ResourceType)" -ForegroundColor Yellow -NoNewline
            Write-Host ": " -NoNewline
            Write-Host "$($resource.Name)" -ForegroundColor Cyan
        }
        Write-Host ""
        Write-Host "  Total resources: $($resources.Count)" -ForegroundColor Magenta
        Write-Host ""
    }

    # Confirmation prompt
    if (-not $Force) {
        Write-Host ""
        Write-Host "Are you sure you want to delete the resource group '$ResourceGroupName'?" -ForegroundColor Yellow
        Write-Host "This action cannot be undone!" -ForegroundColor Red
        Write-Host ""
        $confirmation = Read-Host "Type 'yes' to confirm"
        
        if ($confirmation -ne "yes") {
            Write-Warning "Cleanup cancelled by user."
            exit 0
        }
    }

    # Delete resource group
    Write-Step "Deleting Resource Group: $ResourceGroupName..."
    Write-Info "This may take several minutes..."
    
    $startTime = Get-Date
    Remove-AzResourceGroup -Name $ResourceGroupName -Force -AsJob | Out-Null
    
    # Wait for deletion
    Write-Host ""
    $spinChars = @('|', '/', '-', '\')
    $i = 0
    
    while ($true) {
        $rg = Get-AzResourceGroup -Name $ResourceGroupName -ErrorAction SilentlyContinue
        if (-not $rg) {
            break
        }
        
        Write-Host "`r  Deleting... $($spinChars[$i % 4]) " -NoNewline
        $i++
        Start-Sleep -Seconds 2
    }
    
    $endTime = Get-Date
    $duration = $endTime - $startTime
    
    Write-Host ""
    Write-Host ""

    # Success message
    Write-Host "╔════════════════════════════════════════════════════════════════════╗" -ForegroundColor Green
    Write-Host "║                      Cleanup Complete!                              ║" -ForegroundColor Green
    Write-Host "╠════════════════════════════════════════════════════════════════════╣" -ForegroundColor Green
    Write-Host "║                                                                    ║" -ForegroundColor Green
    Write-Host "║  Resource Group '$ResourceGroupName' has been deleted.  ║" -ForegroundColor Green
    Write-Host "║                                                                    ║" -ForegroundColor Green
    Write-Host "║  Duration: $($duration.ToString('mm\:ss')) minutes                                          ║" -ForegroundColor Green
    Write-Host "║                                                                    ║" -ForegroundColor Green
    Write-Host "║  All associated resources have been permanently removed:           ║" -ForegroundColor Green
    Write-Host "║  - Storage Account                                                 ║" -ForegroundColor Green
    Write-Host "║  - Data Factory                                                    ║" -ForegroundColor Green
    Write-Host "║  - Key Vault                                                       ║" -ForegroundColor Green
    Write-Host "║  - RBAC Role Assignments                                           ║" -ForegroundColor Green
    Write-Host "║                                                                    ║" -ForegroundColor Green
    Write-Host "╚════════════════════════════════════════════════════════════════════╝" -ForegroundColor Green
    Write-Host ""

    # Note about soft delete
    Write-Host "Note: Key Vault uses soft delete by default." -ForegroundColor Yellow
    Write-Host "The vault will be recoverable for 7 days, then permanently purged." -ForegroundColor Yellow
    Write-Host "To purge immediately: Remove-AzKeyVault -VaultName <name> -InRemovedState -Location <location> -Force" -ForegroundColor Gray
    Write-Host ""

}
catch {
    Write-Host ""
    Write-Host "[ERROR] " -ForegroundColor Red -NoNewline
    Write-Host "Cleanup failed: $_"
    Write-Host $_.ScriptStackTrace
    exit 1
}