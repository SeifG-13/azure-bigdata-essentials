// ============================================================================
// Azure First Pipeline - Bicep Template
// ============================================================================
// This template deploys the infrastructure for your first Azure data pipeline:
// - ADLS Gen2 Storage Account with bronze/silver/gold containers
// - Azure Data Factory with Managed Identity
// - Azure Key Vault
// - RBAC role assignments
// - Pre-configured Linked Services
//
// Usage:
//   az deployment group create \
//     --resource-group rg-first-pipeline \
//     --template-file main.bicep \
//     --parameters environment=dev
// ============================================================================

// ----------------------------------------------------------------------------
// Parameters
// ----------------------------------------------------------------------------

@description('Environment name')
@allowed(['dev', 'staging', 'prod'])
param environment string = 'dev'

@description('Location for all resources')
param location string = resourceGroup().location

@description('Project name used for resource naming')
param projectName string = 'firstpipeline'

@description('Containers to create in storage account')
param containers array = ['bronze', 'silver', 'gold']

// ----------------------------------------------------------------------------
// Variables
// ----------------------------------------------------------------------------

var uniqueSuffix = substring(uniqueString(resourceGroup().id), 0, 6)
var storageAccountName = 'st${projectName}${uniqueSuffix}'
var dataFactoryName = 'adf-${projectName}-${environment}'
var keyVaultName = 'kv-${projectName}-${uniqueSuffix}'

var tags = {
  environment: environment
  project: projectName
  deployedBy: 'Bicep'
}

// Role Definition IDs
var storageBlobDataContributorRoleId = subscriptionResourceId('Microsoft.Authorization/roleDefinitions', 'ba92f5b4-2d11-453d-a403-e96b0029c9fe')
var keyVaultSecretsUserRoleId = subscriptionResourceId('Microsoft.Authorization/roleDefinitions', '4633458b-17de-408a-b874-0445c86b69e6')

// ----------------------------------------------------------------------------
// Storage Account (ADLS Gen2)
// ----------------------------------------------------------------------------

resource storageAccount 'Microsoft.Storage/storageAccounts@2023-01-01' = {
  name: storageAccountName
  location: location
  tags: tags
  sku: {
    name: 'Standard_LRS'
  }
  kind: 'StorageV2'
  properties: {
    accessTier: 'Hot'
    supportsHttpsTrafficOnly: true
    isHnsEnabled: true // Enable hierarchical namespace for ADLS Gen2
    minimumTlsVersion: 'TLS1_2'
    allowBlobPublicAccess: false
    allowSharedKeyAccess: true
    networkAcls: {
      defaultAction: 'Allow'
      bypass: 'AzureServices'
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

resource storageContainers 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-01-01' = [for container in containers: {
  parent: blobService
  name: container
  properties: {
    publicAccess: 'None'
  }
}]

// ----------------------------------------------------------------------------
// Key Vault
// ----------------------------------------------------------------------------

resource keyVault 'Microsoft.KeyVault/vaults@2023-02-01' = {
  name: keyVaultName
  location: location
  tags: tags
  properties: {
    sku: {
      family: 'A'
      name: 'standard'
    }
    tenantId: subscription().tenantId
    enableRbacAuthorization: true
    enableSoftDelete: true
    softDeleteRetentionInDays: 7
    enablePurgeProtection: false
    publicNetworkAccess: 'Enabled'
  }
}

// ----------------------------------------------------------------------------
// Data Factory
// ----------------------------------------------------------------------------

resource dataFactory 'Microsoft.DataFactory/factories@2018-06-01' = {
  name: dataFactoryName
  location: location
  tags: tags
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    publicNetworkAccess: 'Enabled'
  }
}

// ----------------------------------------------------------------------------
// RBAC Role Assignments
// ----------------------------------------------------------------------------

// Data Factory -> Storage Blob Data Contributor
resource adfStorageRoleAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(storageAccount.id, dataFactory.id, 'StorageBlobDataContributor')
  scope: storageAccount
  properties: {
    principalId: dataFactory.identity.principalId
    roleDefinitionId: storageBlobDataContributorRoleId
    principalType: 'ServicePrincipal'
  }
}

// Data Factory -> Key Vault Secrets User
resource adfKeyVaultRoleAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(keyVault.id, dataFactory.id, 'KeyVaultSecretsUser')
  scope: keyVault
  properties: {
    principalId: dataFactory.identity.principalId
    roleDefinitionId: keyVaultSecretsUserRoleId
    principalType: 'ServicePrincipal'
  }
}

// ----------------------------------------------------------------------------
// Data Factory Linked Services
// ----------------------------------------------------------------------------

resource lsAdlsDatalake 'Microsoft.DataFactory/factories/linkedservices@2018-06-01' = {
  parent: dataFactory
  name: 'ls_adls_datalake'
  dependsOn: [
    adfStorageRoleAssignment // Wait for RBAC to propagate
  ]
  properties: {
    type: 'AzureBlobFS'
    typeProperties: {
      url: storageAccount.properties.primaryEndpoints.dfs
    }
    annotations: []
    description: 'Linked service to ADLS Gen2 Data Lake'
  }
}

resource lsKeyVault 'Microsoft.DataFactory/factories/linkedservices@2018-06-01' = {
  parent: dataFactory
  name: 'ls_keyvault'
  dependsOn: [
    adfKeyVaultRoleAssignment // Wait for RBAC to propagate
  ]
  properties: {
    type: 'AzureKeyVault'
    typeProperties: {
      baseUrl: keyVault.properties.vaultUri
    }
    annotations: []
    description: 'Linked service to Key Vault for secrets'
  }
}

resource lsHttpJsonPlaceholder 'Microsoft.DataFactory/factories/linkedservices@2018-06-01' = {
  parent: dataFactory
  name: 'ls_http_jsonplaceholder'
  properties: {
    type: 'HttpServer'
    typeProperties: {
      url: 'https://jsonplaceholder.typicode.com'
      enableServerCertificateValidation: true
      authenticationType: 'Anonymous'
    }
    annotations: []
    description: 'HTTP linked service to JSONPlaceholder API'
  }
}

// ----------------------------------------------------------------------------
// Data Factory Datasets
// ----------------------------------------------------------------------------

resource dsHttpUsers 'Microsoft.DataFactory/factories/datasets@2018-06-01' = {
  parent: dataFactory
  name: 'ds_http_users'
  properties: {
    linkedServiceName: {
      referenceName: lsHttpJsonPlaceholder.name
      type: 'LinkedServiceReference'
    }
    type: 'Json'
    typeProperties: {
      location: {
        type: 'HttpServerLocation'
        relativeUrl: 'users'
      }
    }
    annotations: []
    description: 'Dataset for users from JSONPlaceholder API'
  }
}

resource dsAdlsBronzeUsers 'Microsoft.DataFactory/factories/datasets@2018-06-01' = {
  parent: dataFactory
  name: 'ds_adls_bronze_users'
  properties: {
    linkedServiceName: {
      referenceName: lsAdlsDatalake.name
      type: 'LinkedServiceReference'
    }
    type: 'Json'
    typeProperties: {
      location: {
        type: 'AzureBlobFSLocation'
        fileName: 'users.json'
        folderPath: 'users'
        fileSystem: 'bronze'
      }
    }
    annotations: []
    description: 'Bronze layer dataset for raw users data'
  }
}

resource dsAdlsSilverUsers 'Microsoft.DataFactory/factories/datasets@2018-06-01' = {
  parent: dataFactory
  name: 'ds_adls_silver_users'
  properties: {
    linkedServiceName: {
      referenceName: lsAdlsDatalake.name
      type: 'LinkedServiceReference'
    }
    type: 'Parquet'
    typeProperties: {
      location: {
        type: 'AzureBlobFSLocation'
        folderPath: 'users'
        fileSystem: 'silver'
      }
      compressionCodec: 'snappy'
    }
    annotations: []
    description: 'Silver layer dataset for cleaned users data in Parquet'
  }
}

// ----------------------------------------------------------------------------
// Data Factory Pipeline
// ----------------------------------------------------------------------------

resource plIngestUsersToBronze 'Microsoft.DataFactory/factories/pipelines@2018-06-01' = {
  parent: dataFactory
  name: 'pl_ingest_users_to_bronze'
  properties: {
    description: 'Pipeline to ingest users data from API to Bronze layer'
    activities: [
      {
        name: 'Copy_Users_To_Bronze'
        type: 'Copy'
        typeProperties: {
          source: {
            type: 'JsonSource'
            storeSettings: {
              type: 'HttpReadSettings'
              requestMethod: 'GET'
            }
            formatSettings: {
              type: 'JsonReadSettings'
            }
          }
          sink: {
            type: 'JsonSink'
            storeSettings: {
              type: 'AzureBlobFSWriteSettings'
            }
            formatSettings: {
              type: 'JsonWriteSettings'
            }
          }
          enableStaging: false
        }
        inputs: [
          {
            referenceName: dsHttpUsers.name
            type: 'DatasetReference'
          }
        ]
        outputs: [
          {
            referenceName: dsAdlsBronzeUsers.name
            type: 'DatasetReference'
          }
        ]
      }
    ]
    annotations: []
  }
}

// ----------------------------------------------------------------------------
// Outputs
// ----------------------------------------------------------------------------

output resourceGroupName string = resourceGroup().name
output storageAccountName string = storageAccount.name
output storageAccountId string = storageAccount.id
output dfsEndpoint string = storageAccount.properties.primaryEndpoints.dfs
output blobEndpoint string = storageAccount.properties.primaryEndpoints.blob

output dataFactoryName string = dataFactory.name
output dataFactoryId string = dataFactory.id
output dataFactoryPrincipalId string = dataFactory.identity.principalId

output keyVaultName string = keyVault.name
output keyVaultUri string = keyVault.properties.vaultUri

output containerNames array = [for (container, i) in containers: storageContainers[i].name]

output dataFactoryStudioUrl string = 'https://adf.azure.com/home?factory=${dataFactory.id}'

output nextSteps string = '''
Next Steps:
1. Open Data Factory Studio using the URL above
2. The following resources are pre-configured:
   - Linked Services: ls_adls_datalake, ls_keyvault, ls_http_jsonplaceholder
   - Datasets: ds_http_users, ds_adls_bronze_users, ds_adls_silver_users
   - Pipeline: pl_ingest_users_to_bronze
3. Run the pipeline pl_ingest_users_to_bronze to test the ingestion
4. Create additional pipelines for transformation (see AZURE_PIPELINE_GUIDE.md)
'''
