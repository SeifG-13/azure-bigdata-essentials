<#
.SYNOPSIS
    Azure First Pipeline - Setup Resources Script

.DESCRIPTION
    This PowerShell script deploys the infrastructure for your first Azure data pipeline.
    It creates:
    - Resource Group
    - ADLS Gen2 Storage Account with containers
    - Azure Data Factory with Managed Identity
    - Azure Key Vault
    - RBAC role assignments

.PARAMETER Environment
    The environment name (dev, staging, prod). Default: dev

.PARAMETER Location
    The Azure region for resources. Default: westeurope

.PARAMETER SubscriptionId
    Optional. The Azure subscription ID to use.

.EXAMPLE
    .\setup_resources.ps1 -Environment dev -Location westeurope

.EXAMPLE
    .\setup_resources.ps1 -Environment prod -Location eastus -SubscriptionId "your-sub-id"

.NOTES
    Author: Azure Big Data Interview Prep
    Requires: Az PowerShell module (Install-Module -Name Az)
#>

[CmdletBinding()]
param(
    [Parameter()]
    [ValidateSet("dev", "staging", "prod")]
    [string]$Environment = "dev",

    [Parameter()]
    [string]$Location = "westeurope",

    [Parameter()]
    [string]$SubscriptionId = "",

    [Parameter()]
    [string]$ProjectName = "firstpipeline"
)

#Requires -Modules Az.Accounts, Az.Resources, Az.Storage, Az.DataFactory, Az.KeyVault

# ============================================================================
# Configuration
# ============================================================================

$ErrorActionPreference = "Stop"

# Generate unique suffix
$UniqueSuffix = (Get-FileHash -InputStream ([System.IO.MemoryStream]::new([System.Text.Encoding]::UTF8.GetBytes("$ProjectName-$Location"))) -Algorithm MD5).Hash.Substring(0, 6).ToLower()

# Resource names
$ResourceGroupName = "rg-first-pipeline-$Environment"
$StorageAccountName = "st$ProjectName$UniqueSuffix"
$DataFactoryName = "adf-$ProjectName-$Environment"
$KeyVaultName = "kv-$ProjectName-$UniqueSuffix"
$Containers = @("bronze", "silver", "gold")

$Tags = @{
    environment = $Environment
    project     = $ProjectName
    deployedBy  = "PowerShell"
    deployedAt  = (Get-Date -Format "yyyy-MM-ddTHH:mm:ssZ")
}

# ============================================================================
# Helper Functions
# ============================================================================

function Write-Banner {
    Write-Host ""
    Write-Host "╔════════════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
    Write-Host "║           Azure First Pipeline - Infrastructure Setup              ║" -ForegroundColor Cyan
    Write-Host "╠════════════════════════════════════════════════════════════════════╣" -ForegroundColor Cyan
    Write-Host "║  Environment:      $($Environment.PadRight(45))║" -ForegroundColor Cyan
    Write-Host "║  Location:         $($Location.PadRight(45))║" -ForegroundColor Cyan
    Write-Host "║  Resource Group:   $($ResourceGroupName.PadRight(45))║" -ForegroundColor Cyan
    Write-Host "║  Storage Account:  $($StorageAccountName.PadRight(45))║" -ForegroundColor Cyan
    Write-Host "║  Data Factory:     $($DataFactoryName.PadRight(45))║" -ForegroundColor Cyan
    Write-Host "║  Key Vault:        $($KeyVaultName.PadRight(45))║" -ForegroundColor Cyan
    Write-Host "╚════════════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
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

    # Set subscription if provided
    if ($SubscriptionId) {
        Write-Step "Setting subscription to: $SubscriptionId"
        Set-AzContext -SubscriptionId $SubscriptionId | Out-Null
    }
    Write-Info "Using subscription: $((Get-AzContext).Subscription.Name)"

    # Create Resource Group
    Write-Step "Creating Resource Group: $ResourceGroupName..."
    $rg = Get-AzResourceGroup -Name $ResourceGroupName -ErrorAction SilentlyContinue
    if ($rg) {
        Write-Warning "Resource Group already exists. Skipping creation."
    }
    else {
        New-AzResourceGroup -Name $ResourceGroupName -Location $Location -Tag $Tags | Out-Null
        Write-Success "Resource Group created!"
    }

    # Create Storage Account
    Write-Step "Creating Storage Account (ADLS Gen2): $StorageAccountName..."
    $storage = Get-AzStorageAccount -ResourceGroupName $ResourceGroupName -Name $StorageAccountName -ErrorAction SilentlyContinue
    if ($storage) {
        Write-Warning "Storage Account already exists. Skipping creation."
    }
    else {
        $storage = New-AzStorageAccount `
            -ResourceGroupName $ResourceGroupName `
            -Name $StorageAccountName `
            -Location $Location `
            -SkuName Standard_LRS `
            -Kind StorageV2 `
            -EnableHierarchicalNamespace $true `
            -EnableHttpsTrafficOnly $true `
            -MinimumTlsVersion TLS1_2 `
            -AllowBlobPublicAccess $false `
            -Tag $Tags
        Write-Success "Storage Account created!"
    }

    # Create Containers
    Write-Step "Creating storage containers..."
    $ctx = $storage.Context
    foreach ($container in $Containers) {
        $existing = Get-AzStorageContainer -Name $container -Context $ctx -ErrorAction SilentlyContinue
        if ($existing) {
            Write-Warning "Container '$container' already exists. Skipping."
        }
        else {
            New-AzStorageContainer -Name $container -Context $ctx -Permission Off | Out-Null
            Write-Info "Container '$container' created."
        }
    }
    Write-Success "Containers created!"

    # Create Key Vault
    Write-Step "Creating Key Vault: $KeyVaultName..."
    $kv = Get-AzKeyVault -VaultName $KeyVaultName -ResourceGroupName $ResourceGroupName -ErrorAction SilentlyContinue
    if ($kv) {
        Write-Warning "Key Vault already exists. Skipping creation."
    }
    else {
        $kv = New-AzKeyVault `
            -VaultName $KeyVaultName `
            -ResourceGroupName $ResourceGroupName `
            -Location $Location `
            -EnableRbacAuthorization `
            -EnableSoftDelete `
            -SoftDeleteRetentionInDays 7 `
            -Tag $Tags
        Write-Success "Key Vault created!"
    }

    # Create Data Factory
    Write-Step "Creating Data Factory: $DataFactoryName..."
    $adf = Get-AzDataFactoryV2 -ResourceGroupName $ResourceGroupName -Name $DataFactoryName -ErrorAction SilentlyContinue
    if ($adf) {
        Write-Warning "Data Factory already exists. Skipping creation."
    }
    else {
        $adf = Set-AzDataFactoryV2 `
            -ResourceGroupName $ResourceGroupName `
            -Name $DataFactoryName `
            -Location $Location `
            -Tag $Tags
        Write-Success "Data Factory created!"
    }

    # Get Data Factory Managed Identity
    Write-Step "Configuring RBAC permissions..."
    $adf = Get-AzDataFactoryV2 -ResourceGroupName $ResourceGroupName -Name $DataFactoryName
    $principalId = $adf.Identity.PrincipalId

    if ($principalId) {
        # Assign Storage Blob Data Contributor
        Write-Info "Assigning Storage Blob Data Contributor to Data Factory..."
        $existingAssignment = Get-AzRoleAssignment `
            -ObjectId $principalId `
            -RoleDefinitionName "Storage Blob Data Contributor" `
            -Scope $storage.Id `
            -ErrorAction SilentlyContinue

        if (-not $existingAssignment) {
            New-AzRoleAssignment `
                -ObjectId $principalId `
                -RoleDefinitionName "Storage Blob Data Contributor" `
                -Scope $storage.Id | Out-Null
        }

        # Assign Key Vault Secrets User
        Write-Info "Assigning Key Vault Secrets User to Data Factory..."
        $existingKvAssignment = Get-AzRoleAssignment `
            -ObjectId $principalId `
            -RoleDefinitionName "Key Vault Secrets User" `
            -Scope $kv.ResourceId `
            -ErrorAction SilentlyContinue

        if (-not $existingKvAssignment) {
            New-AzRoleAssignment `
                -ObjectId $principalId `
                -RoleDefinitionName "Key Vault Secrets User" `
                -Scope $kv.ResourceId | Out-Null
        }

        Write-Success "RBAC permissions configured!"
    }
    else {
        Write-Warning "Could not get Data Factory principal ID. RBAC not configured."
    }

    # Print Summary
    Write-Host ""
    Write-Host "╔════════════════════════════════════════════════════════════════════╗" -ForegroundColor Green
    Write-Host "║                      Deployment Complete!                          ║" -ForegroundColor Green
    Write-Host "╠════════════════════════════════════════════════════════════════════╣" -ForegroundColor Green
    Write-Host "║                                                                    ║" -ForegroundColor Green
    Write-Host "║  Resources Created:                                                ║" -ForegroundColor Green
    Write-Host "║  ────────────────────────────────────────────────────────────────  ║" -ForegroundColor Green
    Write-Host "║  Resource Group:   $($ResourceGroupName.PadRight(43))║" -ForegroundColor Green
    Write-Host "║  Storage Account:  $($StorageAccountName.PadRight(43))║" -ForegroundColor Green
    Write-Host "║  Containers:       bronze, silver, gold                            ║" -ForegroundColor Green
    Write-Host "║  Data Factory:     $($DataFactoryName.PadRight(43))║" -ForegroundColor Green
    Write-Host "║  Key Vault:        $($KeyVaultName.PadRight(43))║" -ForegroundColor Green
    Write-Host "║                                                                    ║" -ForegroundColor Green
    Write-Host "╠════════════════════════════════════════════════════════════════════╣" -ForegroundColor Green
    Write-Host "║  Next Steps:                                                       ║" -ForegroundColor Green
    Write-Host "║  1. Open Data Factory Studio: https://adf.azure.com                ║" -ForegroundColor Green
    Write-Host "║  2. Create Linked Services and Datasets                            ║" -ForegroundColor Green
    Write-Host "║  3. Build your first pipeline!                                     ║" -ForegroundColor Green
    Write-Host "╚════════════════════════════════════════════════════════════════════╝" -ForegroundColor Green
    Write-Host ""

    # Export variables
    Write-Host "# Variables for future use:" -ForegroundColor Cyan
    Write-Host "`$ResourceGroupName = `"$ResourceGroupName`""
    Write-Host "`$StorageAccountName = `"$StorageAccountName`""
    Write-Host "`$DataFactoryName = `"$DataFactoryName`""
    Write-Host "`$KeyVaultName = `"$KeyVaultName`""

}
catch {
    Write-Host ""
    Write-Host "[ERROR] " -ForegroundColor Red -NoNewline
    Write-Host "Deployment failed: $_"
    Write-Host $_.ScriptStackTrace
    exit 1
}