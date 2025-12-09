# 💻 Azure CLI Cheatsheet

> **Référence complète des commandes Azure CLI pour le Big Data**

[![Azure CLI](https://img.shields.io/badge/Azure-CLI-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://docs.microsoft.com/cli/azure/)

---

## 📋 Table des Matières

- [Installation et Configuration](#-installation-et-configuration)
- [Authentification](#-authentification)
- [Gestion des Ressources](#-gestion-des-ressources)
- [Storage](#-storage)
- [Compute](#-compute)
- [Networking](#-networking)
- [Databases](#-databases)
- [Big Data Services](#-big-data-services)
- [Security](#-security)
- [Monitoring](#-monitoring)
- [Useful Patterns](#-useful-patterns)

---

## 🚀 Installation et Configuration

### Installation

```bash
# Linux (Ubuntu/Debian)
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash

# macOS
brew install azure-cli

# Windows (PowerShell)
winget install Microsoft.AzureCLI

# Docker
docker run -it mcr.microsoft.com/azure-cli

# Vérifier l'installation
az version
```

### Configuration

```bash
# Configuration initiale
az configure

# Définir les valeurs par défaut
az configure --defaults group=myResourceGroup location=westeurope

# Voir la configuration
az configure --list-defaults

# Output format (json, table, yaml, tsv, jsonc, none)
az configure --defaults output=table

# Activer l'auto-complétion (bash)
echo 'source /etc/bash_completion.d/azure-cli' >> ~/.bashrc
```

---

## 🔐 Authentification

### Login

```bash
# Login interactif (navigateur)
az login

# Login avec device code (sans navigateur)
az login --use-device-code

# Login Service Principal
az login --service-principal \
    --username <app-id> \
    --password <password-or-cert> \
    --tenant <tenant-id>

# Login Managed Identity (dans Azure VM/Container)
az login --identity

# Login avec certificat
az login --service-principal \
    --username <app-id> \
    --tenant <tenant-id> \
    --password /path/to/cert.pem

# Voir le compte actuel
az account show

# Lister tous les comptes/subscriptions
az account list --output table

# Changer de subscription
az account set --subscription "My Subscription Name"
az account set --subscription xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx

# Logout
az logout
```

### Service Principal

```bash
# Créer un Service Principal
az ad sp create-for-rbac \
    --name "sp-myapp" \
    --role Contributor \
    --scopes /subscriptions/{subscription-id}

# Créer avec certificat
az ad sp create-for-rbac \
    --name "sp-myapp" \
    --create-cert

# Créer et sauvegarder les credentials
az ad sp create-for-rbac \
    --name "sp-myapp" \
    --role Contributor \
    --scopes /subscriptions/{sub-id}/resourceGroups/{rg} \
    --sdk-auth > sp-credentials.json

# Lister les Service Principals
az ad sp list --display-name "sp-myapp"

# Supprimer
az ad sp delete --id <app-id>
```

---

## 📦 Gestion des Ressources

### Subscriptions et Resource Groups

```bash
# Lister les subscriptions
az account list --output table

# Lister les resource groups
az group list --output table

# Créer un resource group
az group create \
    --name rg-analytics-prod \
    --location westeurope \
    --tags Environment=Production Team=Data

# Voir les détails d'un RG
az group show --name rg-analytics-prod

# Lister les ressources dans un RG
az resource list --resource-group rg-analytics-prod --output table

# Supprimer un RG (et toutes ses ressources!)
az group delete --name rg-analytics-prod --yes --no-wait

# Exporter le template ARM
az group export --name rg-analytics-prod > template.json
```

### Tags

```bash
# Ajouter des tags
az resource tag \
    --tags Environment=Production Team=Data \
    --ids /subscriptions/{sub}/resourceGroups/{rg}/providers/...

# Lister les ressources par tag
az resource list --tag Environment=Production --output table

# Mettre à jour les tags d'un RG
az group update \
    --name rg-analytics-prod \
    --tags Environment=Production CostCenter=12345
```

### Locks

```bash
# Créer un lock (CanNotDelete)
az lock create \
    --name "PreventDelete" \
    --resource-group rg-analytics-prod \
    --lock-type CanNotDelete

# Créer un lock (ReadOnly)
az lock create \
    --name "ReadOnlyLock" \
    --resource-group rg-analytics-prod \
    --lock-type ReadOnly

# Lister les locks
az lock list --resource-group rg-analytics-prod

# Supprimer un lock
az lock delete --name "PreventDelete" --resource-group rg-analytics-prod
```

---

## 💾 Storage

### Storage Account

```bash
# Créer un Storage Account
az storage account create \
    --name mystorageaccount \
    --resource-group rg-data \
    --location westeurope \
    --sku Standard_LRS \
    --kind StorageV2 \
    --min-tls-version TLS1_2 \
    --allow-blob-public-access false

# Créer avec ADLS Gen2 (hierarchical namespace)
az storage account create \
    --name myadlsaccount \
    --resource-group rg-data \
    --location westeurope \
    --sku Standard_LRS \
    --kind StorageV2 \
    --enable-hierarchical-namespace true

# Lister les Storage Accounts
az storage account list --output table

# Obtenir les clés
az storage account keys list \
    --account-name mystorageaccount \
    --resource-group rg-data

# Obtenir la connection string
az storage account show-connection-string \
    --name mystorageaccount \
    --resource-group rg-data

# Régénérer une clé
az storage account keys renew \
    --account-name mystorageaccount \
    --resource-group rg-data \
    --key primary
```

### Blob Storage

```bash
# Variables
export AZURE_STORAGE_ACCOUNT=mystorageaccount
export AZURE_STORAGE_KEY=$(az storage account keys list --account-name $AZURE_STORAGE_ACCOUNT --query '[0].value' -o tsv)

# Ou utiliser --auth-mode login pour Azure AD

# Créer un container
az storage container create \
    --name raw \
    --account-name mystorageaccount \
    --auth-mode login

# Lister les containers
az storage container list \
    --account-name mystorageaccount \
    --auth-mode login \
    --output table

# Upload un fichier
az storage blob upload \
    --account-name mystorageaccount \
    --container-name raw \
    --name data/file.parquet \
    --file ./local/file.parquet \
    --auth-mode login

# Upload un dossier (récursif)
az storage blob upload-batch \
    --account-name mystorageaccount \
    --destination raw \
    --source ./local-folder/ \
    --pattern "*.parquet" \
    --auth-mode login

# Lister les blobs
az storage blob list \
    --account-name mystorageaccount \
    --container-name raw \
    --prefix "data/" \
    --auth-mode login \
    --output table

# Télécharger un fichier
az storage blob download \
    --account-name mystorageaccount \
    --container-name raw \
    --name data/file.parquet \
    --file ./downloaded.parquet \
    --auth-mode login

# Télécharger un dossier
az storage blob download-batch \
    --account-name mystorageaccount \
    --source raw \
    --destination ./local-folder/ \
    --pattern "data/*" \
    --auth-mode login

# Supprimer un blob
az storage blob delete \
    --account-name mystorageaccount \
    --container-name raw \
    --name data/old-file.parquet \
    --auth-mode login

# Changer le tier
az storage blob set-tier \
    --account-name mystorageaccount \
    --container-name raw \
    --name data/archive.parquet \
    --tier Archive \
    --auth-mode login

# Générer SAS token
az storage blob generate-sas \
    --account-name mystorageaccount \
    --container-name raw \
    --name data/file.parquet \
    --permissions r \
    --expiry 2024-12-31T23:59:59Z \
    --auth-mode login \
    --as-user \
    --full-uri
```

### ADLS Gen2

```bash
# Créer un file system
az storage fs create \
    --name datalake \
    --account-name myadlsaccount \
    --auth-mode login

# Créer un directory
az storage fs directory create \
    --name "raw/sales/2024" \
    --file-system datalake \
    --account-name myadlsaccount \
    --auth-mode login

# Upload un fichier
az storage fs file upload \
    --source ./data.parquet \
    --path "raw/sales/2024/data.parquet" \
    --file-system datalake \
    --account-name myadlsaccount \
    --auth-mode login

# Lister le contenu
az storage fs file list \
    --file-system datalake \
    --path "raw/sales" \
    --account-name myadlsaccount \
    --auth-mode login \
    --output table

# Déplacer/Renommer (atomique!)
az storage fs file move \
    --source-path "raw/temp/file.parquet" \
    --new-path "raw/processed/file.parquet" \
    --file-system datalake \
    --account-name myadlsaccount \
    --auth-mode login

# Définir les ACLs
az storage fs access set \
    --acl "user::rwx,group::r-x,other::---" \
    --path "raw/sales" \
    --file-system datalake \
    --account-name myadlsaccount \
    --auth-mode login

# Voir les ACLs
az storage fs access show \
    --path "raw/sales" \
    --file-system datalake \
    --account-name myadlsaccount \
    --auth-mode login
```

---

## 💻 Compute

### Virtual Machines

```bash
# Créer une VM Linux
az vm create \
    --resource-group rg-compute \
    --name vm-spark-worker \
    --image Ubuntu2204 \
    --size Standard_D4s_v5 \
    --admin-username azureuser \
    --generate-ssh-keys \
    --public-ip-sku Standard

# Créer une VM Windows
az vm create \
    --resource-group rg-compute \
    --name vm-windows \
    --image Win2022Datacenter \
    --size Standard_D4s_v5 \
    --admin-username azureuser \
    --admin-password 'P@ssw0rd123!'

# Lister les VMs
az vm list --output table

# Démarrer/Arrêter/Redémarrer
az vm start --resource-group rg-compute --name vm-spark-worker
az vm stop --resource-group rg-compute --name vm-spark-worker
az vm restart --resource-group rg-compute --name vm-spark-worker
az vm deallocate --resource-group rg-compute --name vm-spark-worker

# Voir le statut
az vm get-instance-view \
    --resource-group rg-compute \
    --name vm-spark-worker \
    --query instanceView.statuses[1].displayStatus

# Redimensionner
az vm resize \
    --resource-group rg-compute \
    --name vm-spark-worker \
    --size Standard_D8s_v5

# Supprimer
az vm delete --resource-group rg-compute --name vm-spark-worker --yes

# SSH
az ssh vm --resource-group rg-compute --name vm-spark-worker
```

### AKS (Kubernetes)

```bash
# Créer un cluster AKS
az aks create \
    --resource-group rg-aks \
    --name aks-cluster \
    --node-count 3 \
    --node-vm-size Standard_D4s_v5 \
    --enable-managed-identity \
    --generate-ssh-keys

# Obtenir les credentials kubectl
az aks get-credentials \
    --resource-group rg-aks \
    --name aks-cluster

# Lister les clusters
az aks list --output table

# Scale le cluster
az aks scale \
    --resource-group rg-aks \
    --name aks-cluster \
    --node-count 5

# Upgrade
az aks upgrade \
    --resource-group rg-aks \
    --name aks-cluster \
    --kubernetes-version 1.28.0
```

---

## 🌐 Networking

### Virtual Network

```bash
# Créer un VNet
az network vnet create \
    --resource-group rg-network \
    --name vnet-main \
    --address-prefix 10.0.0.0/16 \
    --subnet-name subnet-default \
    --subnet-prefix 10.0.1.0/24

# Ajouter un subnet
az network vnet subnet create \
    --resource-group rg-network \
    --vnet-name vnet-main \
    --name subnet-data \
    --address-prefix 10.0.2.0/24

# Lister les VNets
az network vnet list --output table

# Lister les subnets
az network vnet subnet list \
    --resource-group rg-network \
    --vnet-name vnet-main \
    --output table
```

### Network Security Group (NSG)

```bash
# Créer un NSG
az network nsg create \
    --resource-group rg-network \
    --name nsg-web

# Ajouter une règle
az network nsg rule create \
    --resource-group rg-network \
    --nsg-name nsg-web \
    --name AllowHTTPS \
    --priority 100 \
    --destination-port-ranges 443 \
    --access Allow \
    --protocol Tcp \
    --direction Inbound

# Lister les règles
az network nsg rule list \
    --resource-group rg-network \
    --nsg-name nsg-web \
    --output table

# Associer à un subnet
az network vnet subnet update \
    --resource-group rg-network \
    --vnet-name vnet-main \
    --name subnet-web \
    --network-security-group nsg-web
```

### Private Endpoint

```bash
# Créer un Private Endpoint pour Storage
az network private-endpoint create \
    --name pe-storage \
    --resource-group rg-network \
    --vnet-name vnet-main \
    --subnet subnet-private-endpoints \
    --private-connection-resource-id "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Storage/storageAccounts/{account}" \
    --group-id blob \
    --connection-name storage-connection

# Créer la Private DNS Zone
az network private-dns zone create \
    --resource-group rg-network \
    --name "privatelink.blob.core.windows.net"

# Lier au VNet
az network private-dns link vnet create \
    --resource-group rg-network \
    --zone-name "privatelink.blob.core.windows.net" \
    --name storage-dns-link \
    --virtual-network vnet-main \
    --registration-enabled false
```

---

## 🗄️ Databases

### Azure SQL Database

```bash
# Créer un serveur SQL
az sql server create \
    --name sql-server-prod \
    --resource-group rg-data \
    --location westeurope \
    --admin-user sqladmin \
    --admin-password 'SecureP@ss123!'

# Créer une base de données
az sql db create \
    --resource-group rg-data \
    --server sql-server-prod \
    --name mydb \
    --edition GeneralPurpose \
    --family Gen5 \
    --capacity 2 \
    --compute-model Serverless \
    --auto-pause-delay 60

# Configurer le firewall
az sql server firewall-rule create \
    --resource-group rg-data \
    --server sql-server-prod \
    --name AllowMyIP \
    --start-ip-address 203.0.113.0 \
    --end-ip-address 203.0.113.255

# Autoriser les services Azure
az sql server firewall-rule create \
    --resource-group rg-data \
    --server sql-server-prod \
    --name AllowAzureServices \
    --start-ip-address 0.0.0.0 \
    --end-ip-address 0.0.0.0

# Lister les DBs
az sql db list \
    --resource-group rg-data \
    --server sql-server-prod \
    --output table

# Obtenir la connection string
az sql db show-connection-string \
    --server sql-server-prod \
    --name mydb \
    --client ado.net
```

### Cosmos DB

```bash
# Créer un compte Cosmos DB (SQL API)
az cosmosdb create \
    --name cosmos-account \
    --resource-group rg-data \
    --default-consistency-level Session \
    --locations regionName=westeurope failoverPriority=0 isZoneRedundant=true

# Créer une database
az cosmosdb sql database create \
    --account-name cosmos-account \
    --resource-group rg-data \
    --name mydb

# Créer un container
az cosmosdb sql container create \
    --account-name cosmos-account \
    --resource-group rg-data \
    --database-name mydb \
    --name mycontainer \
    --partition-key-path "/customerId" \
    --throughput 400

# Avec autoscale
az cosmosdb sql container create \
    --account-name cosmos-account \
    --resource-group rg-data \
    --database-name mydb \
    --name mycontainer \
    --partition-key-path "/customerId" \
    --max-throughput 4000

# Obtenir les clés
az cosmosdb keys list \
    --name cosmos-account \
    --resource-group rg-data

# Obtenir la connection string
az cosmosdb keys list \
    --name cosmos-account \
    --resource-group rg-data \
    --type connection-strings
```

### PostgreSQL

```bash
# Créer un serveur PostgreSQL Flexible
az postgres flexible-server create \
    --name pg-server-prod \
    --resource-group rg-data \
    --location westeurope \
    --sku-name Standard_D2ds_v4 \
    --tier GeneralPurpose \
    --version 15 \
    --storage-size 128 \
    --admin-user pgadmin \
    --admin-password 'SecureP@ss123!' \
    --high-availability ZoneRedundant

# Créer une database
az postgres flexible-server db create \
    --resource-group rg-data \
    --server-name pg-server-prod \
    --database-name mydb

# Configurer le firewall
az postgres flexible-server firewall-rule create \
    --resource-group rg-data \
    --name pg-server-prod \
    --rule-name AllowMyIP \
    --start-ip-address 203.0.113.0 \
    --end-ip-address 203.0.113.255
```

---

## 🔬 Big Data Services

### Azure Synapse Analytics

```bash
# Créer un workspace Synapse
az synapse workspace create \
    --name synapse-workspace \
    --resource-group rg-analytics \
    --location westeurope \
    --storage-account mystorageaccount \
    --file-system synapse-fs \
    --sql-admin-login-user sqladmin \
    --sql-admin-login-password 'SecureP@ss123!'

# Créer un Dedicated SQL Pool
az synapse sql pool create \
    --name dedicatedpool \
    --workspace-name synapse-workspace \
    --resource-group rg-analytics \
    --performance-level DW1000c

# Pause/Resume SQL Pool
az synapse sql pool pause \
    --name dedicatedpool \
    --workspace-name synapse-workspace \
    --resource-group rg-analytics

az synapse sql pool resume \
    --name dedicatedpool \
    --workspace-name synapse-workspace \
    --resource-group rg-analytics

# Créer un Spark Pool
az synapse spark pool create \
    --name sparkpool \
    --workspace-name synapse-workspace \
    --resource-group rg-analytics \
    --spark-version 3.3 \
    --node-count 3 \
    --node-size Medium \
    --enable-auto-scale true \
    --min-node-count 3 \
    --max-node-count 10

# Lister les pipelines
az synapse pipeline list \
    --workspace-name synapse-workspace

# Trigger un pipeline
az synapse pipeline create-run \
    --workspace-name synapse-workspace \
    --name my-pipeline
```

### Azure Data Factory

```bash
# Créer une Data Factory
az datafactory create \
    --name adf-prod \
    --resource-group rg-data \
    --location westeurope

# Lister les Data Factories
az datafactory list --output table

# Lister les pipelines
az datafactory pipeline list \
    --factory-name adf-prod \
    --resource-group rg-data

# Trigger un pipeline
az datafactory pipeline create-run \
    --factory-name adf-prod \
    --resource-group rg-data \
    --name my-pipeline

# Voir les runs
az datafactory pipeline-run query-by-factory \
    --factory-name adf-prod \
    --resource-group rg-data \
    --last-updated-after "2024-12-01T00:00:00Z" \
    --last-updated-before "2024-12-31T23:59:59Z"

# Voir le statut d'un run
az datafactory pipeline-run show \
    --factory-name adf-prod \
    --resource-group rg-data \
    --run-id xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
```

### Azure Databricks

```bash
# Créer un workspace Databricks
az databricks workspace create \
    --name dbw-analytics \
    --resource-group rg-analytics \
    --location westeurope \
    --sku premium

# Lister les workspaces
az databricks workspace list --output table

# Obtenir l'URL du workspace
az databricks workspace show \
    --name dbw-analytics \
    --resource-group rg-analytics \
    --query workspaceUrl

# Note: La gestion des clusters et jobs se fait via l'API Databricks
# ou le CLI Databricks, pas directement via Azure CLI
```

### Event Hubs

```bash
# Créer un namespace Event Hubs
az eventhubs namespace create \
    --name eh-namespace \
    --resource-group rg-streaming \
    --location westeurope \
    --sku Standard \
    --capacity 2

# Créer un Event Hub
az eventhubs eventhub create \
    --name my-eventhub \
    --namespace-name eh-namespace \
    --resource-group rg-streaming \
    --partition-count 4 \
    --message-retention 7

# Créer une authorization rule
az eventhubs eventhub authorization-rule create \
    --name my-rule \
    --eventhub-name my-eventhub \
    --namespace-name eh-namespace \
    --resource-group rg-streaming \
    --rights Listen Send

# Obtenir la connection string
az eventhubs eventhub authorization-rule keys list \
    --name my-rule \
    --eventhub-name my-eventhub \
    --namespace-name eh-namespace \
    --resource-group rg-streaming

# Créer un consumer group
az eventhubs eventhub consumer-group create \
    --name my-consumer-group \
    --eventhub-name my-eventhub \
    --namespace-name eh-namespace \
    --resource-group rg-streaming
```

### Stream Analytics

```bash
# Créer un job Stream Analytics
az stream-analytics job create \
    --name asa-job \
    --resource-group rg-streaming \
    --location westeurope \
    --sku Standard

# Démarrer le job
az stream-analytics job start \
    --name asa-job \
    --resource-group rg-streaming \
    --output-start-mode JobStartTime

# Arrêter le job
az stream-analytics job stop \
    --name asa-job \
    --resource-group rg-streaming

# Voir le statut
az stream-analytics job show \
    --name asa-job \
    --resource-group rg-streaming \
    --query jobState
```

---

## 🔒 Security

### Key Vault

```bash
# Créer un Key Vault
az keyvault create \
    --name kv-secrets \
    --resource-group rg-security \
    --location westeurope \
    --enable-rbac-authorization true

# Ajouter un secret
az keyvault secret set \
    --vault-name kv-secrets \
    --name "db-password" \
    --value "SecretPassword123!"

# Récupérer un secret
az keyvault secret show \
    --vault-name kv-secrets \
    --name "db-password" \
    --query value -o tsv

# Lister les secrets
az keyvault secret list \
    --vault-name kv-secrets \
    --output table

# Supprimer un secret
az keyvault secret delete \
    --vault-name kv-secrets \
    --name "db-password"

# Créer une clé
az keyvault key create \
    --vault-name kv-secrets \
    --name "encryption-key" \
    --kty RSA \
    --size 2048
```

### RBAC

```bash
# Assigner un rôle à un utilisateur
az role assignment create \
    --assignee user@company.com \
    --role "Contributor" \
    --scope "/subscriptions/{sub}/resourceGroups/{rg}"

# Assigner un rôle à un Service Principal
az role assignment create \
    --assignee {app-id} \
    --role "Storage Blob Data Contributor" \
    --scope "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Storage/storageAccounts/{account}"

# Assigner un rôle à une Managed Identity
az role assignment create \
    --assignee {managed-identity-principal-id} \
    --role "Storage Blob Data Reader" \
    --scope "/subscriptions/{sub}/resourceGroups/{rg}"

# Lister les role assignments
az role assignment list \
    --resource-group rg-data \
    --output table

# Lister les rôles disponibles
az role definition list --output table

# Supprimer un assignment
az role assignment delete \
    --assignee user@company.com \
    --role "Contributor" \
    --scope "/subscriptions/{sub}/resourceGroups/{rg}"
```

### Managed Identity

```bash
# Créer une User-Assigned Managed Identity
az identity create \
    --name mi-data-processor \
    --resource-group rg-identity

# Assigner à une VM
az vm identity assign \
    --resource-group rg-compute \
    --name my-vm \
    --identities "/subscriptions/{sub}/resourceGroups/rg-identity/providers/Microsoft.ManagedIdentity/userAssignedIdentities/mi-data-processor"

# Activer System-Assigned sur une VM
az vm identity assign \
    --resource-group rg-compute \
    --name my-vm

# Obtenir le principal ID
az identity show \
    --name mi-data-processor \
    --resource-group rg-identity \
    --query principalId -o tsv
```

---

## 📊 Monitoring

### Azure Monitor

```bash
# Créer un Log Analytics Workspace
az monitor log-analytics workspace create \
    --workspace-name law-analytics \
    --resource-group rg-monitoring \
    --location westeurope

# Obtenir le Workspace ID
az monitor log-analytics workspace show \
    --workspace-name law-analytics \
    --resource-group rg-monitoring \
    --query customerId -o tsv

# Obtenir la clé
az monitor log-analytics workspace get-shared-keys \
    --workspace-name law-analytics \
    --resource-group rg-monitoring

# Créer une alerte
az monitor metrics alert create \
    --name "High CPU Alert" \
    --resource-group rg-monitoring \
    --scopes "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Compute/virtualMachines/{vm}" \
    --condition "avg Percentage CPU > 80" \
    --window-size 5m \
    --evaluation-frequency 1m \
    --action "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Insights/actionGroups/{ag}"

# Voir les métriques
az monitor metrics list \
    --resource "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Storage/storageAccounts/{account}" \
    --metric "Transactions" \
    --interval PT1H
```

### Diagnostic Settings

```bash
# Activer les diagnostics sur un Storage Account
az monitor diagnostic-settings create \
    --name "storage-diagnostics" \
    --resource "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Storage/storageAccounts/{account}/blobServices/default" \
    --workspace "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.OperationalInsights/workspaces/{workspace}" \
    --logs '[{"category": "StorageRead", "enabled": true}, {"category": "StorageWrite", "enabled": true}]' \
    --metrics '[{"category": "Transaction", "enabled": true}]'
```

---

## 🎯 Useful Patterns

### Query avec JMESPath

```bash
# Obtenir juste le nom
az storage account list --query "[].name" -o tsv

# Filtrer
az vm list --query "[?location=='westeurope'].name" -o tsv

# Sélectionner plusieurs champs
az vm list --query "[].{Name:name, RG:resourceGroup, Size:hardwareProfile.vmSize}" -o table

# Premier élément
az storage account keys list --account-name myaccount --query "[0].value" -o tsv

# Contient
az resource list --query "[?contains(name, 'prod')]" -o table
```

### Variables et Scripting

```bash
# Stocker un résultat
STORAGE_KEY=$(az storage account keys list \
    --account-name mystorageaccount \
    --query "[0].value" -o tsv)

# Loop sur des ressources
for rg in $(az group list --query "[].name" -o tsv); do
    echo "Resource Group: $rg"
    az resource list --resource-group $rg --output table
done

# Créer plusieurs ressources
for i in {1..3}; do
    az vm create \
        --resource-group rg-cluster \
        --name "vm-worker-$i" \
        --image Ubuntu2204 \
        --size Standard_D4s_v5 \
        --generate-ssh-keys \
        --no-wait
done

# Attendre la fin des opérations
az vm wait --created --ids $(az vm list -g rg-cluster --query "[].id" -o tsv)
```

### Export/Import ARM Templates

```bash
# Exporter un template
az group export \
    --name rg-analytics \
    --include-parameter-default-value \
    > template.json

# Déployer un template
az deployment group create \
    --resource-group rg-analytics \
    --template-file template.json \
    --parameters @parameters.json

# Valider un template
az deployment group validate \
    --resource-group rg-analytics \
    --template-file template.json

# What-if (preview changes)
az deployment group what-if \
    --resource-group rg-analytics \
    --template-file template.json
```

### Commandes Utiles

```bash
# Voir tous les emplacements
az account list-locations --output table

# Voir les tailles de VM disponibles
az vm list-sizes --location westeurope --output table

# Voir les images disponibles
az vm image list --output table
az vm image list --publisher Canonical --all --output table

# Voir les SKUs disponibles
az vm list-skus --location westeurope --output table

# Interactive mode
az interactive

# Trouver une commande
az find "storage blob"

# Aide
az storage blob --help
az storage blob upload --help
```

---

## 📝 Quick Reference Card

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE CLI QUICK REFERENCE                             │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  LOGIN                                                                  │
│  az login                          # Interactive login                 │
│  az account set -s <sub>           # Switch subscription               │
│                                                                         │
│  RESOURCE GROUPS                                                        │
│  az group create -n <name> -l <location>                               │
│  az group delete -n <name> --yes                                       │
│                                                                         │
│  STORAGE                                                                │
│  az storage account create -n <name> -g <rg> -l <loc> --sku Standard_LRS│
│  az storage blob upload --account-name <acc> -c <cont> -f <file>       │
│                                                                         │
│  VMs                                                                    │
│  az vm create -g <rg> -n <name> --image Ubuntu2204                     │
│  az vm start/stop/deallocate -g <rg> -n <name>                        │
│                                                                         │
│  SQL                                                                    │
│  az sql server create -n <name> -g <rg> -l <loc> -u <admin> -p <pass> │
│  az sql db create -g <rg> -s <server> -n <db> --edition GeneralPurpose│
│                                                                         │
│  KEY VAULT                                                              │
│  az keyvault create -n <name> -g <rg> -l <loc>                        │
│  az keyvault secret set --vault-name <kv> -n <name> --value <val>     │
│                                                                         │
│  RBAC                                                                   │
│  az role assignment create --assignee <id> --role <role> --scope <s>  │
│                                                                         │
│  OUTPUT FORMATS                                                         │
│  -o table    # Table format                                            │
│  -o json     # JSON format                                             │
│  -o tsv      # Tab-separated (for scripting)                          │
│  -o yaml     # YAML format                                             │
│                                                                         │
│  QUERY (JMESPath)                                                       │
│  --query "[].name"                  # Get all names                    │
│  --query "[?location=='westeurope']" # Filter                          │
│  --query "[0].value"                # First element                    │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Ressources

| Ressource | Lien |
|-----------|------|
| Azure CLI Documentation | [docs.microsoft.com/cli/azure](https://docs.microsoft.com/cli/azure/) |
| Azure CLI Reference | [docs.microsoft.com/cli/azure/reference-index](https://docs.microsoft.com/cli/azure/reference-index) |
| JMESPath Tutorial | [jmespath.org/tutorial.html](https://jmespath.org/tutorial.html) |
| Azure CLI GitHub | [github.com/Azure/azure-cli](https://github.com/Azure/azure-cli) |

---

<div align="center">

**Azure CLI = Power at your fingertips 💻**

</div>