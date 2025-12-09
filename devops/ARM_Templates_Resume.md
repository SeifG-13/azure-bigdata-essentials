# 📄 ARM Templates - Guide Complet

> **Infrastructure as Code natif pour Azure**

[![Azure](https://img.shields.io/badge/Azure-ARM%20Templates-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://docs.microsoft.com/azure/azure-resource-manager/templates/)

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Structure du Template](#-structure-du-template)
- [Parameters](#-parameters)
- [Variables](#-variables)
- [Resources](#-resources)
- [Outputs](#-outputs)
- [Functions](#-functions)
- [Linked Templates](#-linked-templates)
- [Deployment](#-deployment)
- [Big Data Templates](#-big-data-templates)
- [Bonnes Pratiques](#-bonnes-pratiques)
- [Checklist Entretien](#-checklist-entretien)

---

## 🎯 Vue d'ensemble

### Qu'est-ce qu'un ARM Template ?

**ARM Templates** (Azure Resource Manager Templates) sont des fichiers JSON déclaratifs qui définissent l'infrastructure et la configuration des ressources Azure. C'est l'approche native "Infrastructure as Code" de Microsoft Azure.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    ARM TEMPLATES OVERVIEW                                │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ARM TEMPLATE = Declarative Infrastructure as Code                     │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                                                                    │  │
│  │   ARM TEMPLATE (JSON)                                             │  │
│  │   ┌─────────────────────────────────────────────────────────────┐ │  │
│  │   │ {                                                            │ │  │
│  │   │   "$schema": "...",                                         │ │  │
│  │   │   "contentVersion": "1.0.0.0",                              │ │  │
│  │   │   "parameters": { ... },                                    │ │  │
│  │   │   "variables": { ... },                                     │ │  │
│  │   │   "resources": [ ... ],                                     │ │  │
│  │   │   "outputs": { ... }                                        │ │  │
│  │   │ }                                                            │ │  │
│  │   └─────────────────────────────────────────────────────────────┘ │  │
│  │                         │                                         │  │
│  │                         │ Deploy                                  │  │
│  │                         ▼                                         │  │
│  │   ┌─────────────────────────────────────────────────────────────┐ │  │
│  │   │            AZURE RESOURCE MANAGER                            │ │  │
│  │   │                                                              │ │  │
│  │   │  - Validates template                                       │ │  │
│  │   │  - Orchestrates deployment                                  │ │  │
│  │   │  - Manages dependencies                                     │ │  │
│  │   │  - Parallel deployment                                      │ │  │
│  │   │  - Idempotent (same result on re-run)                      │ │  │
│  │   └─────────────────────────────────────────────────────────────┘ │  │
│  │                         │                                         │  │
│  │                         ▼                                         │  │
│  │   ┌─────────────────────────────────────────────────────────────┐ │  │
│  │   │                  AZURE RESOURCES                             │ │  │
│  │   │                                                              │ │  │
│  │   │   Storage   SQL DB   Key Vault   Event Hub   Data Factory   │ │  │
│  │   │                                                              │ │  │
│  │   └─────────────────────────────────────────────────────────────┘ │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  BENEFITS:                                                              │
│  ├── Declarative: Define what, not how                                │
│  ├── Idempotent: Safe to re-run                                       │
│  ├── Version controlled: Git history                                  │
│  ├── Validated: Before deployment                                     │
│  └── Native: No additional tools needed                               │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### ARM vs Bicep vs Terraform

| Feature | ARM Templates | Bicep | Terraform |
|---------|---------------|-------|-----------|
| **Format** | JSON | DSL (cleaner) | HCL |
| **Native** | ✅ Yes | ✅ Yes (compiles to ARM) | ❌ Third-party |
| **Multi-cloud** | ❌ Azure only | ❌ Azure only | ✅ Yes |
| **State file** | ❌ No | ❌ No | ✅ Required |
| **Learning curve** | Medium | Easy | Medium |
| **Tooling** | VS Code, Azure | VS Code, Azure CLI | Terraform CLI |

---

## 📐 Structure du Template

### Complete Template Structure

```json
{
    "$schema": "https://schema.management.azure.com/schemas/2019-04-01/deploymentTemplate.json#",
    "contentVersion": "1.0.0.0",
    
    "parameters": {
        // Input values provided at deployment
    },
    
    "variables": {
        // Calculated values used in template
    },
    
    "functions": [
        // User-defined functions (optional)
    ],
    
    "resources": [
        // Azure resources to deploy
    ],
    
    "outputs": {
        // Values returned after deployment
    }
}
```

### Schema Types

| Scope | Schema URL |
|-------|------------|
| Resource Group | `https://schema.management.azure.com/schemas/2019-04-01/deploymentTemplate.json#` |
| Subscription | `https://schema.management.azure.com/schemas/2018-05-01/subscriptionDeploymentTemplate.json#` |
| Management Group | `https://schema.management.azure.com/schemas/2019-08-01/managementGroupDeploymentTemplate.json#` |
| Tenant | `https://schema.management.azure.com/schemas/2019-08-01/tenantDeploymentTemplate.json#` |

---

## 📥 Parameters

### Parameter Definition

```json
{
    "parameters": {
        "storageAccountName": {
            "type": "string",
            "minLength": 3,
            "maxLength": 24,
            "metadata": {
                "description": "Name of the storage account"
            }
        },
        "location": {
            "type": "string",
            "defaultValue": "[resourceGroup().location]",
            "metadata": {
                "description": "Location for resources"
            }
        },
        "storageAccountType": {
            "type": "string",
            "defaultValue": "Standard_LRS",
            "allowedValues": [
                "Standard_LRS",
                "Standard_GRS",
                "Standard_ZRS",
                "Premium_LRS"
            ],
            "metadata": {
                "description": "Storage account SKU"
            }
        },
        "enableHierarchicalNamespace": {
            "type": "bool",
            "defaultValue": true,
            "metadata": {
                "description": "Enable ADLS Gen2"
            }
        },
        "tags": {
            "type": "object",
            "defaultValue": {
                "environment": "dev",
                "project": "data-platform"
            }
        },
        "subnetIds": {
            "type": "array",
            "defaultValue": [],
            "metadata": {
                "description": "List of subnet IDs for service endpoints"
            }
        }
    }
}
```

### Parameter Types

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    PARAMETER TYPES                                       │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  TYPE          EXAMPLE                           CONSTRAINTS           │
│  ────          ───────                           ───────────           │
│  string        "myvalue"                         minLength, maxLength  │
│  int           42                                minValue, maxValue    │
│  bool          true                              -                     │
│  object        {"key": "value"}                  -                     │
│  array         ["a", "b", "c"]                   -                     │
│  secureString  "s3cr3t"                          Not logged           │
│  secureObject  {"password": "s3cr3t"}            Not logged           │
│                                                                         │
│  CONSTRAINTS:                                                           │
│  ├── defaultValue: Default if not provided                            │
│  ├── allowedValues: Enum of valid values                              │
│  ├── minLength/maxLength: String length                               │
│  ├── minValue/maxValue: Number range                                  │
│  └── metadata.description: Documentation                              │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Parameter File

```json
// azuredeploy.parameters.json
{
    "$schema": "https://schema.management.azure.com/schemas/2019-04-01/deploymentParameters.json#",
    "contentVersion": "1.0.0.0",
    "parameters": {
        "storageAccountName": {
            "value": "stmydataplatform"
        },
        "location": {
            "value": "westeurope"
        },
        "storageAccountType": {
            "value": "Standard_GRS"
        },
        "enableHierarchicalNamespace": {
            "value": true
        },
        "tags": {
            "value": {
                "environment": "prod",
                "project": "data-platform",
                "costCenter": "IT-1234"
            }
        }
    }
}
```

### Reference Key Vault Secrets

```json
// Parameter file with Key Vault reference
{
    "$schema": "https://schema.management.azure.com/schemas/2019-04-01/deploymentParameters.json#",
    "contentVersion": "1.0.0.0",
    "parameters": {
        "sqlAdminPassword": {
            "reference": {
                "keyVault": {
                    "id": "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.KeyVault/vaults/{vault}"
                },
                "secretName": "sql-admin-password"
            }
        }
    }
}
```

---

## 🔧 Variables

### Variable Definition

```json
{
    "variables": {
        // Simple variable
        "storageAccountName": "[concat('st', uniqueString(resourceGroup().id))]",
        
        // Using parameters
        "storageEndpoint": "[concat('https://', parameters('storageAccountName'), '.blob.core.windows.net')]",
        
        // Object variable
        "networkConfig": {
            "vnetName": "vnet-data",
            "subnetName": "subnet-data",
            "addressPrefix": "10.0.0.0/16"
        },
        
        // Array variable
        "availabilityZones": ["1", "2", "3"],
        
        // Copy for iteration
        "copy": [
            {
                "name": "storageAccounts",
                "count": 3,
                "input": {
                    "name": "[concat('st', copyIndex('storageAccounts'))]",
                    "sku": "Standard_LRS"
                }
            }
        ],
        
        // Conditional variable
        "isProd": "[equals(parameters('environment'), 'prod')]",
        "skuName": "[if(variables('isProd'), 'Standard_GRS', 'Standard_LRS')]"
    }
}
```

### Using Variables

```json
{
    "resources": [
        {
            "type": "Microsoft.Storage/storageAccounts",
            "name": "[variables('storageAccountName')]",
            "location": "[parameters('location')]",
            "sku": {
                "name": "[variables('skuName')]"
            },
            "properties": {
                "networkAcls": {
                    "virtualNetworkRules": [
                        {
                            "id": "[concat(resourceId('Microsoft.Network/virtualNetworks', variables('networkConfig').vnetName), '/subnets/', variables('networkConfig').subnetName)]"
                        }
                    ]
                }
            }
        }
    ]
}
```

---

## 🏗️ Resources

### Resource Definition

```json
{
    "resources": [
        {
            "type": "Microsoft.Storage/storageAccounts",
            "apiVersion": "2023-01-01",
            "name": "[parameters('storageAccountName')]",
            "location": "[parameters('location')]",
            "tags": "[parameters('tags')]",
            "sku": {
                "name": "[parameters('storageAccountType')]"
            },
            "kind": "StorageV2",
            "properties": {
                "accessTier": "Hot",
                "supportsHttpsTrafficOnly": true,
                "isHnsEnabled": "[parameters('enableHierarchicalNamespace')]",
                "minimumTlsVersion": "TLS1_2",
                "allowBlobPublicAccess": false,
                "networkAcls": {
                    "defaultAction": "Deny",
                    "bypass": "AzureServices"
                }
            }
        }
    ]
}
```

### Resource Dependencies

```json
{
    "resources": [
        {
            "type": "Microsoft.Storage/storageAccounts",
            "apiVersion": "2023-01-01",
            "name": "[variables('storageAccountName')]",
            "location": "[parameters('location')]",
            "sku": { "name": "Standard_LRS" },
            "kind": "StorageV2",
            "properties": {}
        },
        {
            "type": "Microsoft.DataFactory/factories",
            "apiVersion": "2018-06-01",
            "name": "[parameters('dataFactoryName')]",
            "location": "[parameters('location')]",
            "dependsOn": [
                // Explicit dependency
                "[resourceId('Microsoft.Storage/storageAccounts', variables('storageAccountName'))]"
            ],
            "properties": {}
        }
    ]
}
```

### Child Resources

```json
{
    "resources": [
        {
            "type": "Microsoft.Storage/storageAccounts",
            "apiVersion": "2023-01-01",
            "name": "[parameters('storageAccountName')]",
            "location": "[parameters('location')]",
            "sku": { "name": "Standard_LRS" },
            "kind": "StorageV2",
            "properties": {
                "isHnsEnabled": true
            },
            "resources": [
                {
                    // Child resource: Blob services
                    "type": "blobServices",
                    "apiVersion": "2023-01-01",
                    "name": "default",
                    "dependsOn": [
                        "[resourceId('Microsoft.Storage/storageAccounts', parameters('storageAccountName'))]"
                    ],
                    "resources": [
                        {
                            // Grandchild: Container
                            "type": "containers",
                            "apiVersion": "2023-01-01",
                            "name": "raw",
                            "dependsOn": [
                                "[resourceId('Microsoft.Storage/storageAccounts/blobServices', parameters('storageAccountName'), 'default')]"
                            ],
                            "properties": {
                                "publicAccess": "None"
                            }
                        }
                    ]
                }
            ]
        }
    ]
}
```

### Resource Iteration (Copy)

```json
{
    "parameters": {
        "storageCount": {
            "type": "int",
            "defaultValue": 3
        }
    },
    "resources": [
        {
            "type": "Microsoft.Storage/storageAccounts",
            "apiVersion": "2023-01-01",
            "name": "[concat('st', copyIndex())]",
            "location": "[parameters('location')]",
            "sku": { "name": "Standard_LRS" },
            "kind": "StorageV2",
            "copy": {
                "name": "storageCopy",
                "count": "[parameters('storageCount')]",
                "mode": "Parallel"  // or "Serial"
            },
            "properties": {}
        }
    ]
}
```

### Conditional Deployment

```json
{
    "parameters": {
        "deployBastion": {
            "type": "bool",
            "defaultValue": false
        }
    },
    "resources": [
        {
            "condition": "[parameters('deployBastion')]",
            "type": "Microsoft.Network/bastionHosts",
            "apiVersion": "2023-04-01",
            "name": "bastion-host",
            "location": "[parameters('location')]",
            "properties": {}
        }
    ]
}
```

---

## 📤 Outputs

### Output Definition

```json
{
    "outputs": {
        "storageAccountId": {
            "type": "string",
            "value": "[resourceId('Microsoft.Storage/storageAccounts', parameters('storageAccountName'))]"
        },
        "storageAccountName": {
            "type": "string",
            "value": "[parameters('storageAccountName')]"
        },
        "primaryEndpoints": {
            "type": "object",
            "value": "[reference(resourceId('Microsoft.Storage/storageAccounts', parameters('storageAccountName'))).primaryEndpoints]"
        },
        "blobEndpoint": {
            "type": "string",
            "value": "[reference(resourceId('Microsoft.Storage/storageAccounts', parameters('storageAccountName'))).primaryEndpoints.blob]"
        },
        "connectionString": {
            "type": "string",
            "value": "[concat('DefaultEndpointsProtocol=https;AccountName=', parameters('storageAccountName'), ';AccountKey=', listKeys(resourceId('Microsoft.Storage/storageAccounts', parameters('storageAccountName')), '2023-01-01').keys[0].value)]"
        }
    }
}
```

---

## 🔧 Functions

### Common ARM Functions

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    ARM TEMPLATE FUNCTIONS                                │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  RESOURCE FUNCTIONS:                                                    │
│  ───────────────────                                                    │
│  resourceId()         Get resource ID                                  │
│  reference()          Get resource properties                          │
│  listKeys()           Get storage/service keys                         │
│  list*()              Various list functions                           │
│  resourceGroup()      Current resource group info                      │
│  subscription()       Current subscription info                        │
│                                                                         │
│  STRING FUNCTIONS:                                                      │
│  ─────────────────                                                      │
│  concat()             Concatenate strings                              │
│  substring()          Extract substring                                │
│  replace()            Replace text                                     │
│  toLower()/toUpper()  Case conversion                                 │
│  split()              Split string to array                           │
│  trim()               Remove whitespace                                │
│  uniqueString()       Generate deterministic hash                      │
│  format()             Format string                                    │
│  guid()               Generate GUID                                    │
│                                                                         │
│  LOGICAL FUNCTIONS:                                                     │
│  ──────────────────                                                     │
│  if(condition, true, false)   Conditional value                       │
│  and(a, b)            Logical AND                                      │
│  or(a, b)             Logical OR                                       │
│  not(a)               Logical NOT                                      │
│  equals(a, b)         Equality check                                   │
│  empty()              Check if empty                                   │
│  contains()           Check if contains                                │
│                                                                         │
│  ARRAY FUNCTIONS:                                                       │
│  ────────────────                                                       │
│  length()             Array/string length                              │
│  first()/last()       First/last element                              │
│  union()              Combine arrays                                   │
│  intersection()       Common elements                                  │
│  createArray()        Create array                                     │
│  range()              Number range                                     │
│                                                                         │
│  NUMERIC FUNCTIONS:                                                     │
│  ──────────────────                                                     │
│  add(), sub(), mul(), div()   Arithmetic                              │
│  mod()                Modulo                                           │
│  min(), max()         Min/max value                                   │
│  copyIndex()          Current iteration index                         │
│                                                                         │
│  DATE FUNCTIONS:                                                        │
│  ───────────────                                                        │
│  utcNow()             Current UTC timestamp                           │
│  dateTimeAdd()        Add to datetime                                 │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Function Examples

```json
{
    "variables": {
        // Generate unique name
        "uniqueSuffix": "[uniqueString(resourceGroup().id)]",
        "storageAccountName": "[concat('st', variables('uniqueSuffix'))]",
        
        // Conditional value
        "skuName": "[if(equals(parameters('environment'), 'prod'), 'Standard_GRS', 'Standard_LRS')]",
        
        // Resource group info
        "location": "[resourceGroup().location]",
        "rgName": "[resourceGroup().name]",
        
        // String manipulation
        "lowerEnv": "[toLower(parameters('environment'))]",
        "resourcePrefix": "[format('{0}-{1}', parameters('projectName'), variables('lowerEnv'))]",
        
        // Array operations
        "allTags": "[union(parameters('baseTags'), parameters('additionalTags'))]"
    },
    "resources": [
        {
            "type": "Microsoft.Storage/storageAccounts",
            "apiVersion": "2023-01-01",
            "name": "[variables('storageAccountName')]",
            "location": "[variables('location')]",
            "properties": {}
        }
    ],
    "outputs": {
        // Get deployed resource properties
        "storageKey": {
            "type": "string",
            "value": "[listKeys(resourceId('Microsoft.Storage/storageAccounts', variables('storageAccountName')), '2023-01-01').keys[0].value]"
        },
        "blobEndpoint": {
            "type": "string",
            "value": "[reference(resourceId('Microsoft.Storage/storageAccounts', variables('storageAccountName'))).primaryEndpoints.blob]"
        }
    }
}
```

---

## 🔗 Linked Templates

### Linked Template Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    LINKED TEMPLATES                                      │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  LINKED TEMPLATES = Modular, reusable template structure               │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                                                                    │  │
│  │   main.json (Orchestrator)                                        │  │
│  │   ┌─────────────────────────────────────────────────────────────┐ │  │
│  │   │                                                              │ │  │
│  │   │  parameters: { environment, location, ... }                 │ │  │
│  │   │                                                              │ │  │
│  │   │  resources:                                                  │ │  │
│  │   │  ├── deployment: networking.json ───────────────────────┐   │ │  │
│  │   │  ├── deployment: storage.json ──────────────────────┐   │   │ │  │
│  │   │  ├── deployment: keyvault.json ─────────────────┐   │   │   │ │  │
│  │   │  └── deployment: datafactory.json ──────────┐   │   │   │   │ │  │
│  │   │                                             │   │   │   │   │ │  │
│  │   └─────────────────────────────────────────────┼───┼───┼───┼───┘ │  │
│  │                                                 │   │   │   │     │  │
│  │   ┌─────────────────────────────────────────────┼───┼───┼───┼───┐ │  │
│  │   │  LINKED TEMPLATES                           │   │   │   │   │ │  │
│  │   │                                             ▼   │   │   │   │ │  │
│  │   │  ┌───────────────┐  ┌───────────────┐      │   │   │   │   │ │  │
│  │   │  │ networking    │  │ datafactory   │◀─────┘   │   │   │   │ │  │
│  │   │  │ .json         │  │ .json         │          │   │   │   │ │  │
│  │   │  │               │  │               │          │   │   │   │ │  │
│  │   │  │ - VNet        │  │ - ADF         │          │   │   │   │ │  │
│  │   │  │ - Subnets     │  │ - Linked Svcs │          │   │   │   │ │  │
│  │   │  │ - NSGs        │  │ - Pipelines   │          │   │   │   │ │  │
│  │   │  └───────────────┘  └───────────────┘          │   │   │   │ │  │
│  │   │                                                 │   │   │   │ │  │
│  │   │  ┌───────────────┐  ┌───────────────┐          │   │   │   │ │  │
│  │   │  │ storage       │◀─┼────────────────┼─────────┘   │   │   │ │  │
│  │   │  │ .json         │  │ keyvault      │◀─────────────┘   │   │ │  │
│  │   │  │               │  │ .json         │                  │   │ │  │
│  │   │  │ - ADLS Gen2   │  │               │◀─────────────────┘   │ │  │
│  │   │  │ - Containers  │  │ - Key Vault   │                      │ │  │
│  │   │  └───────────────┘  │ - Secrets     │                      │ │  │
│  │   │                     └───────────────┘                      │ │  │
│  │   └────────────────────────────────────────────────────────────┘ │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Linked Template Deployment

```json
// main.json
{
    "$schema": "https://schema.management.azure.com/schemas/2019-04-01/deploymentTemplate.json#",
    "contentVersion": "1.0.0.0",
    "parameters": {
        "environment": { "type": "string" },
        "location": { "type": "string" },
        "_artifactsLocation": {
            "type": "string",
            "defaultValue": "[deployment().properties.templateLink.uri]"
        },
        "_artifactsLocationSasToken": {
            "type": "secureString",
            "defaultValue": ""
        }
    },
    "variables": {
        "networkingTemplateUri": "[uri(parameters('_artifactsLocation'), concat('linked/networking.json', parameters('_artifactsLocationSasToken')))]",
        "storageTemplateUri": "[uri(parameters('_artifactsLocation'), concat('linked/storage.json', parameters('_artifactsLocationSasToken')))]"
    },
    "resources": [
        {
            "type": "Microsoft.Resources/deployments",
            "apiVersion": "2021-04-01",
            "name": "networkingDeployment",
            "properties": {
                "mode": "Incremental",
                "templateLink": {
                    "uri": "[variables('networkingTemplateUri')]",
                    "contentVersion": "1.0.0.0"
                },
                "parameters": {
                    "environment": { "value": "[parameters('environment')]" },
                    "location": { "value": "[parameters('location')]" }
                }
            }
        },
        {
            "type": "Microsoft.Resources/deployments",
            "apiVersion": "2021-04-01",
            "name": "storageDeployment",
            "dependsOn": [
                "networkingDeployment"
            ],
            "properties": {
                "mode": "Incremental",
                "templateLink": {
                    "uri": "[variables('storageTemplateUri')]",
                    "contentVersion": "1.0.0.0"
                },
                "parameters": {
                    "environment": { "value": "[parameters('environment')]" },
                    "location": { "value": "[parameters('location')]" },
                    "subnetId": { 
                        "value": "[reference('networkingDeployment').outputs.subnetId.value]" 
                    }
                }
            }
        }
    ],
    "outputs": {
        "storageAccountName": {
            "type": "string",
            "value": "[reference('storageDeployment').outputs.storageAccountName.value]"
        }
    }
}
```

### Template Specs

```bash
# Create template spec
az ts create \
    --name "storage-account" \
    --version "1.0" \
    --resource-group "rg-templates" \
    --location "westeurope" \
    --template-file "storage.json"

# Deploy using template spec
az deployment group create \
    --resource-group "rg-data-prod" \
    --template-spec "/subscriptions/{sub}/resourceGroups/rg-templates/providers/Microsoft.Resources/templateSpecs/storage-account/versions/1.0" \
    --parameters storageAccountName="stproddata"
```

---

## 🚀 Deployment

### Deployment Commands

```bash
# Validate template
az deployment group validate \
    --resource-group "rg-data-platform" \
    --template-file "azuredeploy.json" \
    --parameters "azuredeploy.parameters.json"

# What-if (preview changes)
az deployment group what-if \
    --resource-group "rg-data-platform" \
    --template-file "azuredeploy.json" \
    --parameters "azuredeploy.parameters.json"

# Deploy to resource group
az deployment group create \
    --resource-group "rg-data-platform" \
    --template-file "azuredeploy.json" \
    --parameters "azuredeploy.parameters.json" \
    --name "data-platform-deployment"

# Deploy to subscription (for resource groups, policies)
az deployment sub create \
    --location "westeurope" \
    --template-file "subscription.json" \
    --parameters "subscription.parameters.json"

# Deploy with inline parameters
az deployment group create \
    --resource-group "rg-data-platform" \
    --template-file "azuredeploy.json" \
    --parameters environment="prod" location="westeurope"

# Deploy from URL
az deployment group create \
    --resource-group "rg-data-platform" \
    --template-uri "https://raw.githubusercontent.com/org/repo/main/azuredeploy.json"
```

### Deployment Modes

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    DEPLOYMENT MODES                                      │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  INCREMENTAL (Default)                                                 │
│  ─────────────────────                                                 │
│  ├── Add/update resources in template                                 │
│  ├── Resources not in template are UNCHANGED                          │
│  └── Safe for most deployments                                        │
│                                                                         │
│  COMPLETE                                                               │
│  ────────                                                               │
│  ├── Add/update resources in template                                 │
│  ├── Resources not in template are DELETED                            │
│  └── ⚠️ Use with caution!                                              │
│                                                                         │
│  Example:                                                               │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │  Existing RG: [StorageA, StorageB, KeyVault]                    │   │
│  │  Template: [StorageA, StorageC]                                 │   │
│  │                                                                  │   │
│  │  Incremental → [StorageA*, StorageB, KeyVault, StorageC]       │   │
│  │  Complete    → [StorageA*, StorageC]  (B and KV deleted!)      │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔬 Big Data Templates

### ADLS Gen2 Template

```json
{
    "$schema": "https://schema.management.azure.com/schemas/2019-04-01/deploymentTemplate.json#",
    "contentVersion": "1.0.0.0",
    "parameters": {
        "storageAccountName": { "type": "string" },
        "location": { "type": "string", "defaultValue": "[resourceGroup().location]" },
        "containers": {
            "type": "array",
            "defaultValue": ["raw", "curated", "sandbox"]
        }
    },
    "resources": [
        {
            "type": "Microsoft.Storage/storageAccounts",
            "apiVersion": "2023-01-01",
            "name": "[parameters('storageAccountName')]",
            "location": "[parameters('location')]",
            "sku": { "name": "Standard_GRS" },
            "kind": "StorageV2",
            "properties": {
                "isHnsEnabled": true,
                "accessTier": "Hot",
                "supportsHttpsTrafficOnly": true,
                "minimumTlsVersion": "TLS1_2",
                "allowBlobPublicAccess": false,
                "networkAcls": {
                    "defaultAction": "Deny",
                    "bypass": "AzureServices"
                }
            }
        },
        {
            "type": "Microsoft.Storage/storageAccounts/blobServices/containers",
            "apiVersion": "2023-01-01",
            "name": "[concat(parameters('storageAccountName'), '/default/', parameters('containers')[copyIndex()])]",
            "dependsOn": [
                "[resourceId('Microsoft.Storage/storageAccounts', parameters('storageAccountName'))]"
            ],
            "copy": {
                "name": "containerCopy",
                "count": "[length(parameters('containers'))]"
            },
            "properties": {
                "publicAccess": "None"
            }
        }
    ],
    "outputs": {
        "storageAccountId": {
            "type": "string",
            "value": "[resourceId('Microsoft.Storage/storageAccounts', parameters('storageAccountName'))]"
        },
        "dfsEndpoint": {
            "type": "string",
            "value": "[reference(parameters('storageAccountName')).primaryEndpoints.dfs]"
        }
    }
}
```

### Data Factory Template

```json
{
    "$schema": "https://schema.management.azure.com/schemas/2019-04-01/deploymentTemplate.json#",
    "contentVersion": "1.0.0.0",
    "parameters": {
        "dataFactoryName": { "type": "string" },
        "location": { "type": "string" },
        "storageAccountName": { "type": "string" }
    },
    "resources": [
        {
            "type": "Microsoft.DataFactory/factories",
            "apiVersion": "2018-06-01",
            "name": "[parameters('dataFactoryName')]",
            "location": "[parameters('location')]",
            "identity": {
                "type": "SystemAssigned"
            },
            "properties": {
                "publicNetworkAccess": "Disabled"
            }
        },
        {
            "type": "Microsoft.DataFactory/factories/linkedservices",
            "apiVersion": "2018-06-01",
            "name": "[concat(parameters('dataFactoryName'), '/ls_adls')]",
            "dependsOn": [
                "[resourceId('Microsoft.DataFactory/factories', parameters('dataFactoryName'))]"
            ],
            "properties": {
                "type": "AzureBlobFS",
                "typeProperties": {
                    "url": "[concat('https://', parameters('storageAccountName'), '.dfs.core.windows.net')]"
                }
            }
        }
    ],
    "outputs": {
        "dataFactoryId": {
            "type": "string",
            "value": "[resourceId('Microsoft.DataFactory/factories', parameters('dataFactoryName'))]"
        },
        "principalId": {
            "type": "string",
            "value": "[reference(resourceId('Microsoft.DataFactory/factories', parameters('dataFactoryName')), '2018-06-01', 'Full').identity.principalId]"
        }
    }
}
```

---

## ✅ Bonnes Pratiques

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    ARM TEMPLATES BEST PRACTICES                          │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  STRUCTURE                                                              │
│  ─────────                                                              │
│  ✅ Use parameters for values that change per environment             │
│  ✅ Use variables for computed/repeated values                        │
│  ✅ Use linked templates for modularity                               │
│  ✅ Group related resources in same template                          │
│  ❌ Don't hardcode environment-specific values                        │
│                                                                         │
│  NAMING                                                                 │
│  ──────                                                                 │
│  ✅ Use consistent naming conventions                                  │
│  ✅ Use uniqueString() for globally unique names                      │
│  ✅ Add metadata descriptions                                         │
│                                                                         │
│  SECURITY                                                               │
│  ────────                                                               │
│  ✅ Use secureString for passwords                                    │
│  ✅ Reference Key Vault secrets in parameter files                    │
│  ✅ Never commit secrets to source control                            │
│  ✅ Use Managed Identities                                            │
│                                                                         │
│  DEPLOYMENT                                                             │
│  ──────────                                                             │
│  ✅ Always validate before deploying                                  │
│  ✅ Use what-if to preview changes                                    │
│  ✅ Use Incremental mode (not Complete)                               │
│  ✅ Version your templates                                            │
│                                                                         │
│  CONSIDER BICEP                                                         │
│  ──────────────                                                         │
│  ✅ Bicep is cleaner and recommended for new projects                 │
│  ✅ Bicep compiles to ARM (same capabilities)                         │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📝 Checklist Entretien

```
┌─────────────────────────────────────────────────────────────────────────┐
│                 CHECKLIST ENTRETIEN ARM TEMPLATES                        │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  CONCEPTS:                                                               │
│  □ Qu'est-ce qu'un ARM Template ?                                       │
│    → Fichier JSON déclaratif pour déployer des ressources Azure        │
│  □ Avantages ?                                                          │
│    → Déclaratif, idempotent, versionné, validé avant déploiement      │
│                                                                          │
│  STRUCTURE:                                                              │
│  □ Sections d'un template ?                                             │
│    → parameters, variables, resources, outputs                         │
│  □ Parameters vs Variables ?                                            │
│    → Parameters=input externe, Variables=valeurs calculées internes   │
│                                                                          │
│  FONCTIONS:                                                              │
│  □ Fonctions courantes ?                                                │
│    → resourceId(), reference(), concat(), uniqueString(), if()        │
│  □ Comment obtenir une clé de storage ?                                 │
│    → listKeys(resourceId(...), apiVersion)                            │
│                                                                          │
│  DÉPLOIEMENT:                                                            │
│  □ Deployment modes ?                                                   │
│    → Incremental (default, safe), Complete (deletes missing)          │
│  □ Comment valider avant déploiement ?                                  │
│    → az deployment group validate, az deployment group what-if        │
│                                                                          │
│  AVANCÉ:                                                                 │
│  □ Linked templates ?                                                   │
│    → Templates modulaires référencés depuis un template principal     │
│  □ Template Specs ?                                                     │
│    → Templates versionnés stockés dans Azure comme ressources         │
│  □ Secrets ?                                                            │
│    → secureString parameter + Key Vault reference                     │
│                                                                          │
│  COMPARAISON:                                                            │
│  □ ARM vs Bicep ?                                                       │
│    → Bicep=DSL plus simple, compile vers ARM                          │
│  □ ARM vs Terraform ?                                                   │
│    → ARM=natif Azure, Terraform=multi-cloud+state file               │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Ressources

| Ressource | Lien |
|-----------|------|
| ARM Template Documentation | [docs.microsoft.com/azure/azure-resource-manager/templates](https://docs.microsoft.com/azure/azure-resource-manager/templates/) |
| Template Reference | [docs.microsoft.com/azure/templates](https://docs.microsoft.com/azure/templates/) |
| ARM Functions | [docs.microsoft.com/azure/azure-resource-manager/templates/template-functions](https://docs.microsoft.com/azure/azure-resource-manager/templates/template-functions) |
| Quickstart Templates | [github.com/Azure/azure-quickstart-templates](https://github.com/Azure/azure-quickstart-templates) |

---

<div align="center">

**ARM Templates = Declarative + Idempotent + Native = Infrastructure as Code 📄**

</div>