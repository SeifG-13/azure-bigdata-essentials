# 💪 Bicep - Guide Complet

> **Infrastructure as Code moderne pour Azure**

[![Azure](https://img.shields.io/badge/Azure-Bicep-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://docs.microsoft.com/azure/azure-resource-manager/bicep/)

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Syntaxe de Base](#-syntaxe-de-base)
- [Parameters](#-parameters)
- [Variables](#-variables)
- [Resources](#-resources)
- [Outputs](#-outputs)
- [Modules](#-modules)
- [Conditions et Boucles](#-conditions-et-boucles)
- [Deployment](#-deployment)
- [Big Data avec Bicep](#-big-data-avec-bicep)
- [Bonnes Pratiques](#-bonnes-pratiques)
- [Checklist Entretien](#-checklist-entretien)

---

## 🎯 Vue d'ensemble

### Qu'est-ce que Bicep ?

**Bicep** est un langage déclaratif (DSL) pour déployer des ressources Azure. Il offre une syntaxe plus concise et lisible que les ARM Templates JSON, tout en compilant vers ARM.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    BICEP OVERVIEW                                        │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  BICEP = Domain-Specific Language for Azure IaC                        │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                                                                    │  │
│  │   BICEP FILE (.bicep)              ARM TEMPLATE (.json)           │  │
│  │   ┌─────────────────────┐          ┌─────────────────────┐       │  │
│  │   │                     │          │                     │       │  │
│  │   │ param location      │          │ {                   │       │  │
│  │   │   string = 'west...'│   ──▶   │   "parameters": {  │       │  │
│  │   │                     │  Compile │     "location": {  │       │  │
│  │   │ resource storage    │          │       "type": "str"│       │  │
│  │   │   'Microsoft....' = │          │     }              │       │  │
│  │   │ {                   │          │   },               │       │  │
│  │   │   name: 'mystorage' │          │   "resources": [...]│       │  │
│  │   │   location: location│          │ }                   │       │  │
│  │   │ }                   │          │                     │       │  │
│  │   │                     │          │                     │       │  │
│  │   └─────────────────────┘          └─────────────────────┘       │  │
│  │                                              │                    │  │
│  │                                              │ Deploy             │  │
│  │                                              ▼                    │  │
│  │                                    ┌─────────────────────┐       │  │
│  │                                    │  Azure Resource     │       │  │
│  │                                    │  Manager            │       │  │
│  │                                    └─────────────────────┘       │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  WHY BICEP:                                                             │
│  ├── Cleaner syntax (no JSON noise)                                   │
│  ├── Type safety and IntelliSense                                     │
│  ├── Modules for reusability                                          │
│  ├── No state file (like ARM)                                        │
│  ├── Day-0 support for new Azure features                            │
│  └── Transparent compilation to ARM                                   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Bicep vs ARM vs Terraform

| Feature | Bicep | ARM Templates | Terraform |
|---------|-------|---------------|-----------|
| **Syntax** | DSL (clean) | JSON (verbose) | HCL |
| **Learning curve** | Easy | Medium | Medium |
| **Multi-cloud** | ❌ Azure only | ❌ Azure only | ✅ Yes |
| **State file** | ❌ No | ❌ No | ✅ Required |
| **Modules** | ✅ Native | ✅ Linked templates | ✅ Modules |
| **Day-0 support** | ✅ Yes | ✅ Yes | ⏳ Delay |
| **IntelliSense** | ✅ Excellent | ⚠️ Limited | ✅ Good |

### Install Bicep

```bash
# Azure CLI (includes Bicep)
az bicep install
az bicep upgrade

# Verify installation
az bicep version

# VS Code extension
# Install "Bicep" extension for syntax highlighting and IntelliSense
```

---

## 📝 Syntaxe de Base

### Bicep File Structure

```bicep
// main.bicep

// Target scope (default: resourceGroup)
targetScope = 'resourceGroup'

// Parameters
param environment string
param location string = resourceGroup().location

// Variables
var storageAccountName = 'st${uniqueString(resourceGroup().id)}'

// Resources
resource storageAccount 'Microsoft.Storage/storageAccounts@2023-01-01' = {
  name: storageAccountName
  location: location
  sku: {
    name: 'Standard_LRS'
  }
  kind: 'StorageV2'
  properties: {
    supportsHttpsTrafficOnly: true
  }
}

// Outputs
output storageAccountId string = storageAccount.id
output blobEndpoint string = storageAccount.properties.primaryEndpoints.blob
```

### Comparison: Bicep vs ARM JSON

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    BICEP vs ARM JSON                                     │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  BICEP (25 lines)                    ARM JSON (60+ lines)              │
│  ───────────────                     ────────────────────              │
│                                                                         │
│  param location string               {                                  │
│                                        "$schema": "...",               │
│  resource sa 'Microsoft...' = {        "contentVersion": "1.0",       │
│    name: 'mystorage'                   "parameters": {                 │
│    location: location                    "location": {                 │
│    sku: {                                  "type": "string"           │
│      name: 'Standard_LRS'                }                             │
│    }                                   },                               │
│    kind: 'StorageV2'                   "resources": [{                 │
│  }                                       "type": "Microsoft...",       │
│                                          "apiVersion": "...",          │
│  output id string = sa.id                "name": "mystorage",         │
│                                          "location": "[param...]",    │
│                                          "sku": {                      │
│                                            "name": "Standard_LRS"     │
│                                          },                            │
│                                          "kind": "StorageV2"          │
│                                        }],                             │
│                                        "outputs": {                    │
│                                          "id": {                       │
│                                            "type": "string",          │
│                                            "value": "[resourceId...]" │
│                                          }                             │
│                                        }                               │
│                                      }                                  │
│                                                                         │
│  ✅ No schema boilerplate           ❌ Verbose JSON structure          │
│  ✅ Implicit dependencies           ❌ Manual dependsOn                │
│  ✅ Direct property access          ❌ reference() function            │
│  ✅ String interpolation            ❌ concat() function               │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📥 Parameters

### Parameter Syntax

```bicep
// Basic parameters
param storageAccountName string
param location string = resourceGroup().location
param enableHns bool = true

// With decorators
@description('Name of the storage account')
@minLength(3)
@maxLength(24)
param storageAccountName string

@description('SKU for the storage account')
@allowed([
  'Standard_LRS'
  'Standard_GRS'
  'Standard_ZRS'
  'Premium_LRS'
])
param storageSku string = 'Standard_LRS'

@description('Tags for resources')
param tags object = {
  environment: 'dev'
  project: 'data-platform'
}

@description('List of containers to create')
param containers array = [
  'raw'
  'curated'
  'sandbox'
]

// Secure parameters (not logged)
@secure()
param sqlAdminPassword string

// Metadata
@metadata({
  author: 'Data Team'
  version: '1.0'
})
param deploymentName string
```

### Parameter Decorators

```bicep
// All available decorators
@description('Description text')      // Documentation
@minLength(3)                         // Minimum string length
@maxLength(24)                        // Maximum string length
@minValue(1)                          // Minimum number value
@maxValue(100)                        // Maximum number value
@allowed(['a', 'b', 'c'])            // Allowed values (enum)
@secure()                             // Secure string/object
@metadata({...})                      // Custom metadata
```

### Parameter File (bicepparam)

```bicep
// main.bicepparam (Bicep parameter file)
using './main.bicep'

param environment = 'prod'
param location = 'westeurope'
param storageAccountName = 'stproddata'
param tags = {
  environment: 'prod'
  costCenter: 'IT-1234'
}
```

```json
// main.parameters.json (JSON parameter file - also supported)
{
  "$schema": "https://schema.management.azure.com/schemas/2019-04-01/deploymentParameters.json#",
  "contentVersion": "1.0.0.0",
  "parameters": {
    "environment": { "value": "prod" },
    "location": { "value": "westeurope" }
  }
}
```

---

## 🔧 Variables

### Variable Syntax

```bicep
// Simple variable
var location = resourceGroup().location

// String interpolation
var storageAccountName = 'st${environment}${uniqueString(resourceGroup().id)}'

// Object variable
var networkConfig = {
  vnetName: 'vnet-${environment}'
  addressPrefix: '10.0.0.0/16'
  subnets: [
    {
      name: 'subnet-data'
      prefix: '10.0.1.0/24'
    }
    {
      name: 'subnet-compute'
      prefix: '10.0.2.0/24'
    }
  ]
}

// Array variable
var allowedLocations = [
  'westeurope'
  'northeurope'
  'eastus'
]

// Conditional variable
var isProd = environment == 'prod'
var skuName = isProd ? 'Standard_GRS' : 'Standard_LRS'

// Using functions
var resourcePrefix = toLower('${projectName}-${environment}')
var uniqueSuffix = substring(uniqueString(resourceGroup().id), 0, 6)
```

---

## 🏗️ Resources

### Resource Syntax

```bicep
// Basic resource
resource storageAccount 'Microsoft.Storage/storageAccounts@2023-01-01' = {
  name: storageAccountName
  location: location
  tags: tags
  sku: {
    name: storageSku
  }
  kind: 'StorageV2'
  properties: {
    accessTier: 'Hot'
    supportsHttpsTrafficOnly: true
    isHnsEnabled: enableHns
    minimumTlsVersion: 'TLS1_2'
    allowBlobPublicAccess: false
    networkAcls: {
      defaultAction: 'Deny'
      bypass: 'AzureServices'
    }
  }
}
```

### Child Resources

```bicep
// Option 1: Nested child resource
resource storageAccount 'Microsoft.Storage/storageAccounts@2023-01-01' = {
  name: storageAccountName
  location: location
  // ... properties
  
  resource blobService 'blobServices' = {
    name: 'default'
    
    resource container 'containers' = {
      name: 'raw'
      properties: {
        publicAccess: 'None'
      }
    }
  }
}

// Option 2: Separate resource with parent
resource blobService 'Microsoft.Storage/storageAccounts/blobServices@2023-01-01' = {
  parent: storageAccount
  name: 'default'
}

resource container 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-01-01' = {
  parent: blobService
  name: 'raw'
  properties: {
    publicAccess: 'None'
  }
}
```

### Dependencies

```bicep
// Implicit dependency (automatic)
resource storageAccount 'Microsoft.Storage/storageAccounts@2023-01-01' = {
  name: storageAccountName
  // ...
}

resource dataFactory 'Microsoft.DataFactory/factories@2018-06-01' = {
  name: dataFactoryName
  location: location
  // Implicit dependency: Bicep detects storageAccount.id reference
  properties: {
    // Reference creates automatic dependency
  }
}

resource linkedService 'Microsoft.DataFactory/factories/linkedservices@2018-06-01' = {
  parent: dataFactory
  name: 'ls_storage'
  properties: {
    type: 'AzureBlobFS'
    typeProperties: {
      url: storageAccount.properties.primaryEndpoints.dfs  // Implicit dependency
    }
  }
}

// Explicit dependency (when no reference exists)
resource roleAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(storageAccount.id, dataFactory.id)
  scope: storageAccount
  dependsOn: [
    dataFactory  // Explicit dependency
  ]
  properties: {
    principalId: dataFactory.identity.principalId
    roleDefinitionId: storageBlobDataContributorRole
  }
}
```

### Existing Resources

```bicep
// Reference existing resource in same resource group
resource existingStorage 'Microsoft.Storage/storageAccounts@2023-01-01' existing = {
  name: 'existingstorageaccount'
}

// Reference existing resource in different resource group
resource existingKeyVault 'Microsoft.KeyVault/vaults@2023-02-01' existing = {
  name: 'existing-keyvault'
  scope: resourceGroup('rg-shared-services')
}

// Use existing resource
output existingStorageEndpoint string = existingStorage.properties.primaryEndpoints.blob
```

---

## 📤 Outputs

### Output Syntax

```bicep
// Simple output
output storageAccountId string = storageAccount.id
output storageAccountName string = storageAccount.name

// Object output
output primaryEndpoints object = storageAccount.properties.primaryEndpoints

// Specific property
output blobEndpoint string = storageAccount.properties.primaryEndpoints.blob

// Conditional output
output keyVaultUri string = deployKeyVault ? keyVault.properties.vaultUri : ''

// Array output
output containerNames array = [for container in containers: container.name]

// From module
output dataFactoryPrincipalId string = dataFactoryModule.outputs.principalId
```

---

## 📦 Modules

### Module Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    BICEP MODULES                                         │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  MODULES = Reusable Bicep files                                        │
│                                                                         │
│  PROJECT STRUCTURE:                                                     │
│  ──────────────────                                                     │
│                                                                         │
│  infrastructure/                                                       │
│  ├── main.bicep                    # Orchestrator                      │
│  ├── main.bicepparam               # Parameters                        │
│  │                                                                      │
│  ├── modules/                                                          │
│  │   ├── networking/                                                   │
│  │   │   └── vnet.bicep           # VNet module                       │
│  │   ├── storage/                                                      │
│  │   │   └── adls.bicep           # ADLS module                       │
│  │   ├── security/                                                     │
│  │   │   └── keyvault.bicep       # Key Vault module                  │
│  │   └── data/                                                         │
│  │       ├── datafactory.bicep    # ADF module                        │
│  │       └── databricks.bicep     # Databricks module                 │
│  │                                                                      │
│  └── parameters/                                                       │
│      ├── dev.bicepparam                                                │
│      ├── staging.bicepparam                                            │
│      └── prod.bicepparam                                               │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Module Definition

```bicep
// modules/storage/adls.bicep

@description('Name of the storage account')
param storageAccountName string

@description('Location for the storage account')
param location string

@description('Tags for the resource')
param tags object = {}

@description('Containers to create')
param containers array = ['raw', 'curated', 'sandbox']

@description('Subnet IDs for network rules')
param allowedSubnetIds array = []

resource storageAccount 'Microsoft.Storage/storageAccounts@2023-01-01' = {
  name: storageAccountName
  location: location
  tags: tags
  sku: {
    name: 'Standard_GRS'
  }
  kind: 'StorageV2'
  properties: {
    isHnsEnabled: true
    accessTier: 'Hot'
    supportsHttpsTrafficOnly: true
    minimumTlsVersion: 'TLS1_2'
    allowBlobPublicAccess: false
    networkAcls: {
      defaultAction: 'Deny'
      bypass: 'AzureServices'
      virtualNetworkRules: [for subnetId in allowedSubnetIds: {
        id: subnetId
        action: 'Allow'
      }]
    }
  }
}

resource blobService 'Microsoft.Storage/storageAccounts/blobServices@2023-01-01' = {
  parent: storageAccount
  name: 'default'
}

resource blobContainers 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-01-01' = [for container in containers: {
  parent: blobService
  name: container
  properties: {
    publicAccess: 'None'
  }
}]

// Outputs
output storageAccountId string = storageAccount.id
output storageAccountName string = storageAccount.name
output primaryEndpoints object = storageAccount.properties.primaryEndpoints
output dfsEndpoint string = storageAccount.properties.primaryEndpoints.dfs
```

### Using Modules

```bicep
// main.bicep

targetScope = 'resourceGroup'

param environment string
param location string = resourceGroup().location
param tags object = {}

// Variables
var resourcePrefix = 'dp-${environment}'

// Deploy networking module
module networking 'modules/networking/vnet.bicep' = {
  name: 'networking-deployment'
  params: {
    vnetName: '${resourcePrefix}-vnet'
    location: location
    tags: tags
  }
}

// Deploy storage module
module storage 'modules/storage/adls.bicep' = {
  name: 'storage-deployment'
  params: {
    storageAccountName: 'st${environment}${uniqueString(resourceGroup().id)}'
    location: location
    tags: tags
    containers: ['raw', 'curated', 'sandbox', 'logs']
    allowedSubnetIds: [
      networking.outputs.dataSubnetId
    ]
  }
}

// Deploy Key Vault module
module keyVault 'modules/security/keyvault.bicep' = {
  name: 'keyvault-deployment'
  params: {
    keyVaultName: 'kv-${resourcePrefix}'
    location: location
    tags: tags
  }
}

// Deploy Data Factory module
module dataFactory 'modules/data/datafactory.bicep' = {
  name: 'datafactory-deployment'
  params: {
    dataFactoryName: 'adf-${resourcePrefix}'
    location: location
    tags: tags
    storageAccountId: storage.outputs.storageAccountId
    keyVaultId: keyVault.outputs.keyVaultId
  }
}

// Outputs
output storageAccountName string = storage.outputs.storageAccountName
output dataFactoryName string = dataFactory.outputs.dataFactoryName
output vnetId string = networking.outputs.vnetId
```

### Module to Different Scope

```bicep
// Deploy to subscription scope
module resourceGroup 'modules/resourcegroup.bicep' = {
  name: 'rg-deployment'
  scope: subscription()
  params: {
    resourceGroupName: 'rg-data-platform'
    location: 'westeurope'
  }
}

// Deploy to different resource group
module sharedResources 'modules/shared.bicep' = {
  name: 'shared-deployment'
  scope: resourceGroup('rg-shared-services')
  params: {
    // ...
  }
}
```

### Bicep Registry

```bicep
// Use module from Bicep registry
module storage 'br:myregistry.azurecr.io/bicep/modules/storage:v1.0' = {
  name: 'storage-deployment'
  params: {
    storageAccountName: 'mystorage'
  }
}

// Use module from public registry
module vnet 'br/public:network/virtual-network:1.0.1' = {
  name: 'vnet-deployment'
  params: {
    // ...
  }
}
```

---

## 🔄 Conditions et Boucles

### Conditional Deployment

```bicep
param deployBastion bool = false
param environment string

// Conditional resource
resource bastion 'Microsoft.Network/bastionHosts@2023-04-01' = if (deployBastion) {
  name: 'bastion-host'
  location: location
  properties: {
    // ...
  }
}

// Conditional property
resource storageAccount 'Microsoft.Storage/storageAccounts@2023-01-01' = {
  name: storageAccountName
  location: location
  sku: {
    name: environment == 'prod' ? 'Standard_GRS' : 'Standard_LRS'
  }
  kind: 'StorageV2'
  properties: {
    // ...
  }
}

// Conditional module
module monitoring 'modules/monitoring.bicep' = if (environment == 'prod') {
  name: 'monitoring-deployment'
  params: {
    // ...
  }
}
```

### Loops

```bicep
param containers array = ['raw', 'curated', 'sandbox']
param storageAccounts array = [
  { name: 'stdata', sku: 'Standard_GRS' }
  { name: 'stlogs', sku: 'Standard_LRS' }
]

// Loop over array
resource blobContainers 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-01-01' = [for container in containers: {
  parent: blobService
  name: container
  properties: {
    publicAccess: 'None'
  }
}]

// Loop with index
resource storageAccountsLoop 'Microsoft.Storage/storageAccounts@2023-01-01' = [for (account, i) in storageAccounts: {
  name: '${account.name}${i}'
  location: location
  sku: {
    name: account.sku
  }
  kind: 'StorageV2'
  properties: {}
}]

// Loop with range
resource networkInterfaces 'Microsoft.Network/networkInterfaces@2023-04-01' = [for i in range(0, 3): {
  name: 'nic-${i}'
  location: location
  properties: {
    // ...
  }
}]

// Loop with condition (filter)
resource prodContainers 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-01-01' = [for container in containers: if (container != 'sandbox') {
  parent: blobService
  name: container
  properties: {
    publicAccess: 'None'
  }
}]

// Nested loops
var subnets = [
  { name: 'subnet-1', prefix: '10.0.1.0/24' }
  { name: 'subnet-2', prefix: '10.0.2.0/24' }
]

resource nsgs 'Microsoft.Network/networkSecurityGroups@2023-04-01' = [for subnet in subnets: {
  name: 'nsg-${subnet.name}'
  location: location
  properties: {
    securityRules: [
      {
        name: 'allow-https'
        properties: {
          // ...
        }
      }
    ]
  }
}]
```

### Loop Outputs

```bicep
// Output from loop
output containerIds array = [for (container, i) in containers: blobContainers[i].id]

output storageAccountEndpoints array = [for (account, i) in storageAccounts: {
  name: storageAccountsLoop[i].name
  endpoint: storageAccountsLoop[i].properties.primaryEndpoints.blob
}]
```

---

## 🚀 Deployment

### Deployment Commands

```bash
# Build (compile to ARM)
az bicep build --file main.bicep
az bicep build --file main.bicep --outfile main.json

# Decompile ARM to Bicep
az bicep decompile --file azuredeploy.json

# Validate
az deployment group validate \
    --resource-group rg-data-platform \
    --template-file main.bicep \
    --parameters main.bicepparam

# What-if (preview changes)
az deployment group what-if \
    --resource-group rg-data-platform \
    --template-file main.bicep \
    --parameters main.bicepparam

# Deploy to resource group
az deployment group create \
    --resource-group rg-data-platform \
    --template-file main.bicep \
    --parameters main.bicepparam \
    --name data-platform-deployment

# Deploy to subscription
az deployment sub create \
    --location westeurope \
    --template-file main.bicep \
    --parameters environment=prod

# Deploy with inline parameters
az deployment group create \
    --resource-group rg-data-platform \
    --template-file main.bicep \
    --parameters environment=dev location=westeurope
```

### CI/CD Pipeline

```yaml
# azure-pipelines.yml
trigger:
  branches:
    include:
      - main
  paths:
    include:
      - infrastructure/**

stages:
  - stage: Validate
    jobs:
      - job: ValidateBicep
        pool:
          vmImage: 'ubuntu-latest'
        steps:
          - task: AzureCLI@2
            displayName: 'Validate Bicep'
            inputs:
              azureSubscription: 'azure-connection'
              scriptType: 'bash'
              scriptLocation: 'inlineScript'
              inlineScript: |
                az bicep build --file infrastructure/main.bicep
                az deployment group validate \
                  --resource-group rg-data-platform \
                  --template-file infrastructure/main.bicep \
                  --parameters infrastructure/parameters/dev.bicepparam

  - stage: Preview
    dependsOn: Validate
    jobs:
      - job: WhatIf
        pool:
          vmImage: 'ubuntu-latest'
        steps:
          - task: AzureCLI@2
            displayName: 'What-If'
            inputs:
              azureSubscription: 'azure-connection'
              scriptType: 'bash'
              scriptLocation: 'inlineScript'
              inlineScript: |
                az deployment group what-if \
                  --resource-group rg-data-platform \
                  --template-file infrastructure/main.bicep \
                  --parameters infrastructure/parameters/dev.bicepparam

  - stage: Deploy
    dependsOn: Preview
    jobs:
      - deployment: DeployInfra
        environment: 'infrastructure-dev'
        strategy:
          runOnce:
            deploy:
              steps:
                - task: AzureCLI@2
                  displayName: 'Deploy Bicep'
                  inputs:
                    azureSubscription: 'azure-connection'
                    scriptType: 'bash'
                    scriptLocation: 'inlineScript'
                    inlineScript: |
                      az deployment group create \
                        --resource-group rg-data-platform \
                        --template-file infrastructure/main.bicep \
                        --parameters infrastructure/parameters/dev.bicepparam
```

---

## 🔬 Big Data avec Bicep

### Complete Data Platform

```bicep
// main.bicep - Data Platform Infrastructure

targetScope = 'resourceGroup'

@description('Environment name')
@allowed(['dev', 'staging', 'prod'])
param environment string

@description('Location for resources')
param location string = resourceGroup().location

@description('Project name')
param projectName string = 'dataplatform'

// Variables
var resourcePrefix = '${projectName}-${environment}'
var tags = {
  environment: environment
  project: projectName
  managedBy: 'bicep'
}

// ============================================
// NETWORKING
// ============================================
module networking 'modules/networking.bicep' = {
  name: 'networking'
  params: {
    vnetName: 'vnet-${resourcePrefix}'
    location: location
    tags: tags
    addressPrefix: '10.0.0.0/16'
    subnets: [
      { name: 'subnet-data', prefix: '10.0.1.0/24' }
      { name: 'subnet-compute', prefix: '10.0.2.0/24' }
      { name: 'subnet-privateendpoints', prefix: '10.0.3.0/24' }
    ]
  }
}

// ============================================
// STORAGE (ADLS Gen2)
// ============================================
module storage 'modules/storage/adls.bicep' = {
  name: 'storage'
  params: {
    storageAccountName: 'st${environment}${uniqueString(resourceGroup().id)}'
    location: location
    tags: tags
    containers: ['raw', 'curated', 'sandbox', 'logs']
    allowedSubnetIds: [
      networking.outputs.dataSubnetId
      networking.outputs.computeSubnetId
    ]
  }
}

// ============================================
// KEY VAULT
// ============================================
module keyVault 'modules/security/keyvault.bicep' = {
  name: 'keyvault'
  params: {
    keyVaultName: 'kv-${resourcePrefix}'
    location: location
    tags: tags
    allowedSubnetIds: [
      networking.outputs.dataSubnetId
    ]
  }
}

// ============================================
// DATA FACTORY
// ============================================
module dataFactory 'modules/data/datafactory.bicep' = {
  name: 'datafactory'
  params: {
    dataFactoryName: 'adf-${resourcePrefix}'
    location: location
    tags: tags
  }
}

// RBAC: Data Factory -> Storage
module adfStorageRbac 'modules/rbac/storage-blob-contributor.bicep' = {
  name: 'adf-storage-rbac'
  params: {
    storageAccountName: storage.outputs.storageAccountName
    principalId: dataFactory.outputs.principalId
  }
}

// RBAC: Data Factory -> Key Vault
module adfKeyVaultRbac 'modules/rbac/keyvault-secrets-user.bicep' = {
  name: 'adf-keyvault-rbac'
  params: {
    keyVaultName: keyVault.outputs.keyVaultName
    principalId: dataFactory.outputs.principalId
  }
}

// ============================================
// EVENT HUBS
// ============================================
module eventHubs 'modules/streaming/eventhubs.bicep' = {
  name: 'eventhubs'
  params: {
    namespaceName: 'evhns-${resourcePrefix}'
    location: location
    tags: tags
    eventHubs: ['ingestion', 'processed', 'errors']
    sku: environment == 'prod' ? 'Standard' : 'Basic'
  }
}

// ============================================
// OUTPUTS
// ============================================
output storageAccountName string = storage.outputs.storageAccountName
output storageEndpoint string = storage.outputs.dfsEndpoint
output dataFactoryName string = dataFactory.outputs.dataFactoryName
output keyVaultName string = keyVault.outputs.keyVaultName
output eventHubsNamespace string = eventHubs.outputs.namespaceName
output vnetId string = networking.outputs.vnetId
```

### Storage Module

```bicep
// modules/storage/adls.bicep

@description('Storage account name')
param storageAccountName string

@description('Location')
param location string

@description('Tags')
param tags object = {}

@description('Containers to create')
param containers array = ['raw', 'curated', 'sandbox']

@description('Allowed subnet IDs')
param allowedSubnetIds array = []

resource storageAccount 'Microsoft.Storage/storageAccounts@2023-01-01' = {
  name: storageAccountName
  location: location
  tags: tags
  sku: {
    name: 'Standard_GRS'
  }
  kind: 'StorageV2'
  properties: {
    isHnsEnabled: true
    accessTier: 'Hot'
    supportsHttpsTrafficOnly: true
    minimumTlsVersion: 'TLS1_2'
    allowBlobPublicAccess: false
    allowSharedKeyAccess: false
    networkAcls: {
      defaultAction: 'Deny'
      bypass: 'AzureServices'
      virtualNetworkRules: [for subnetId in allowedSubnetIds: {
        id: subnetId
        action: 'Allow'
      }]
    }
  }
}

resource blobService 'Microsoft.Storage/storageAccounts/blobServices@2023-01-01' = {
  parent: storageAccount
  name: 'default'
  properties: {
    deleteRetentionPolicy: {
      enabled: true
      days: 7
    }
  }
}

resource blobContainers 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-01-01' = [for container in containers: {
  parent: blobService
  name: container
  properties: {
    publicAccess: 'None'
  }
}]

output storageAccountId string = storageAccount.id
output storageAccountName string = storageAccount.name
output primaryEndpoints object = storageAccount.properties.primaryEndpoints
output dfsEndpoint string = storageAccount.properties.primaryEndpoints.dfs
```

---

## ✅ Bonnes Pratiques

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    BICEP BEST PRACTICES                                  │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  STRUCTURE                                                              │
│  ─────────                                                              │
│  ✅ Use modules for reusability                                        │
│  ✅ Organize modules by domain (networking, storage, data)            │
│  ✅ Keep main.bicep as orchestrator only                              │
│  ✅ Use consistent file naming                                         │
│                                                                         │
│  PARAMETERS                                                             │
│  ──────────                                                             │
│  ✅ Use @description for documentation                                 │
│  ✅ Use @allowed for enum values                                       │
│  ✅ Use @secure() for sensitive values                                 │
│  ✅ Provide sensible defaults                                          │
│  ✅ Use .bicepparam files for environments                            │
│                                                                         │
│  RESOURCES                                                              │
│  ─────────                                                              │
│  ✅ Let Bicep handle dependencies (implicit)                          │
│  ✅ Use symbolic names (not string references)                        │
│  ✅ Use existing keyword for references                                │
│  ✅ Always specify API version                                        │
│                                                                         │
│  SECURITY                                                               │
│  ────────                                                               │
│  ✅ Never hardcode secrets                                             │
│  ✅ Use Key Vault references                                           │
│  ✅ Enable Managed Identities                                          │
│  ✅ Use @secure() for passwords                                        │
│                                                                         │
│  CI/CD                                                                  │
│  ─────                                                                  │
│  ✅ Validate before deploy                                             │
│  ✅ Use what-if to preview changes                                     │
│  ✅ Version templates in Git                                           │
│  ✅ Consider Bicep Registry for shared modules                        │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📝 Checklist Entretien

```
┌─────────────────────────────────────────────────────────────────────────┐
│                 CHECKLIST ENTRETIEN BICEP                                │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  CONCEPTS:                                                               │
│  □ Qu'est-ce que Bicep ?                                                │
│    → DSL déclaratif pour Azure, compile vers ARM JSON                  │
│  □ Bicep vs ARM ?                                                       │
│    → Bicep=syntaxe propre, ARM=JSON verbeux, même capabilities        │
│  □ Bicep vs Terraform ?                                                 │
│    → Bicep=Azure native/no state, Terraform=multi-cloud/state file    │
│                                                                          │
│  SYNTAXE:                                                                │
│  □ Déclarer un paramètre ?                                              │
│    → param name string = 'default'                                     │
│  □ Déclarer une resource ?                                              │
│    → resource name 'Type@version' = { ... }                           │
│  □ Interpolation de string ?                                            │
│    → 'prefix-${variable}-suffix'                                      │
│                                                                          │
│  MODULES:                                                                │
│  □ Qu'est-ce qu'un module ?                                             │
│    → Fichier Bicep réutilisable avec params/outputs                   │
│  □ Comment utiliser un module ?                                         │
│    → module name 'path.bicep' = { params: { ... } }                   │
│  □ Bicep Registry ?                                                     │
│    → Stockage centralisé de modules (ACR ou public)                   │
│                                                                          │
│  FONCTIONNALITÉS:                                                        │
│  □ Conditions ?                                                         │
│    → resource x ... = if (condition) { ... }                          │
│  □ Boucles ?                                                            │
│    → [for item in array: { ... }]                                     │
│  □ Dépendances ?                                                        │
│    → Implicites (auto), explicites avec dependsOn                     │
│                                                                          │
│  DÉPLOIEMENT:                                                            │
│  □ Commandes ?                                                          │
│    → az bicep build, az deployment group create                       │
│  □ What-if ?                                                            │
│    → Preview des changements avant déploiement                        │
│  □ Scopes de déploiement ?                                              │
│    → resourceGroup, subscription, managementGroup, tenant             │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Ressources

| Ressource | Lien |
|-----------|------|
| Bicep Documentation | [docs.microsoft.com/azure/azure-resource-manager/bicep](https://docs.microsoft.com/azure/azure-resource-manager/bicep/) |
| Bicep Playground | [bicepdemo.z22.web.core.windows.net](https://bicepdemo.z22.web.core.windows.net/) |
| Bicep GitHub | [github.com/Azure/bicep](https://github.com/Azure/bicep) |
| VS Code Extension | [marketplace.visualstudio.com/items?itemName=ms-azuretools.vscode-bicep](https://marketplace.visualstudio.com/items?itemName=ms-azuretools.vscode-bicep) |

---

<div align="center">

**Bicep = Clean Syntax + Type Safety + Modules = Modern Azure IaC 💪**

</div>