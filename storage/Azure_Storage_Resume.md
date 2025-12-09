# 💾 Azure Storage - Guide Complet

> **Services de stockage cloud Azure - Fondation du Data Lake**

[![Azure](https://img.shields.io/badge/Azure-Storage-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/services/storage/)

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Types de Stockage](#-types-de-stockage)
- [Architecture](#-architecture)
- [Azure Blob Storage](#-azure-blob-storage)
- [Azure Data Lake Storage Gen2](#-azure-data-lake-storage-gen2)
- [Accès aux Données](#-accès-aux-données)
- [Sécurité](#-sécurité)
- [Performance](#-performance)
- [Lifecycle Management](#-lifecycle-management)
- [Réplication et Haute Disponibilité](#-réplication-et-haute-disponibilité)
- [Monitoring](#-monitoring)
- [Coûts](#-coûts)
- [Bonnes Pratiques](#-bonnes-pratiques)
- [CLI et SDK](#-cli-et-sdk)
- [Checklist Entretien](#-checklist-entretien)

---

## 🎯 Vue d'ensemble

### Qu'est-ce qu'Azure Storage ?

Azure Storage est la solution de **stockage cloud** de Microsoft, offrant un stockage durable, hautement disponible et massivement scalable pour tous types de données.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        AZURE STORAGE SERVICES                            │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                    STORAGE ACCOUNT                                 │  │
│  │                                                                    │  │
│  │   ┌─────────────┐  ┌─────────────┐  ┌─────────────┐              │  │
│  │   │    BLOB     │  │    FILES    │  │   QUEUES    │              │  │
│  │   │   Storage   │  │   Storage   │  │   Storage   │              │  │
│  │   │             │  │             │  │             │              │  │
│  │   │ - Objects   │  │ - SMB/NFS   │  │ - Messages  │              │  │
│  │   │ - Data Lake │  │ - File      │  │ - Async     │              │  │
│  │   │ - Unstructured│ │   Shares   │  │   Processing│              │  │
│  │   └─────────────┘  └─────────────┘  └─────────────┘              │  │
│  │                                                                    │  │
│  │   ┌─────────────┐  ┌─────────────┐                               │  │
│  │   │   TABLES    │  │    DISKS    │                               │  │
│  │   │   Storage   │  │  (Managed)  │                               │  │
│  │   │             │  │             │                               │  │
│  │   │ - NoSQL     │  │ - VM Disks  │                               │  │
│  │   │ - Key-Value │  │ - SSD/HDD   │                               │  │
│  │   └─────────────┘  └─────────────┘                               │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  ENDPOINTS:                                                             │
│  ├── Blob:   https://<account>.blob.core.windows.net                   │
│  ├── ADLS:   https://<account>.dfs.core.windows.net                    │
│  ├── Files:  https://<account>.file.core.windows.net                   │
│  ├── Queue:  https://<account>.queue.core.windows.net                  │
│  └── Table:  https://<account>.table.core.windows.net                  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Caractéristiques Principales

| Caractéristique | Description |
|-----------------|-------------|
| **Durabilité** | 99.999999999% (11 nines) pour LRS |
| **Disponibilité** | 99.9% à 99.99% selon redondance |
| **Scalabilité** | Exaoctets de données |
| **Sécurité** | Encryption at-rest, RBAC, Private Endpoints |
| **Global** | 60+ régions Azure |
| **Cost-Effective** | Tiers Hot/Cool/Cold/Archive |

### Cas d'Usage Big Data

| Cas d'Usage | Service Recommandé |
|-------------|-------------------|
| **Data Lake** | ADLS Gen2 |
| **Backup/Archive** | Blob Storage (Cool/Archive) |
| **Analytics** | ADLS Gen2 + Synapse/Databricks |
| **Streaming Landing** | Blob Storage + Event Grid |
| **ML Datasets** | ADLS Gen2 |
| **Log Storage** | Blob Storage |

---

## 📦 Types de Stockage

### Comparaison des Services

| Service | Type | Use Case | Protocol |
|---------|------|----------|----------|
| **Blob Storage** | Object | Unstructured data, media | REST, SDK |
| **ADLS Gen2** | Object + Hierarchical | Data Lake, Big Data | REST, ABFS, SDK |
| **Azure Files** | File | SMB shares, lift-and-shift | SMB 3.0, NFS 4.1 |
| **Queue Storage** | Message | Async messaging | REST, SDK |
| **Table Storage** | NoSQL | Key-value, simple queries | REST, SDK |

### Types de Comptes de Stockage

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    STORAGE ACCOUNT TYPES                                 │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  STANDARD GENERAL-PURPOSE V2 (Recommended)                              │
│  ─────────────────────────────────────────                              │
│  ├── All storage services (Blob, Files, Queue, Table)                  │
│  ├── All redundancy options (LRS, ZRS, GRS, GZRS)                      │
│  ├── All access tiers (Hot, Cool, Cold, Archive)                       │
│  ├── Data Lake Storage Gen2 (optional)                                 │
│  └── HDD-based (cost-effective)                                        │
│                                                                         │
│  PREMIUM BLOCK BLOBS                                                    │
│  ───────────────────                                                    │
│  ├── Block blobs and append blobs only                                 │
│  ├── SSD-based (low latency, high transactions)                        │
│  ├── LRS and ZRS only                                                  │
│  └── Use case: High-performance analytics                              │
│                                                                         │
│  PREMIUM FILE SHARES                                                    │
│  ──────────────────                                                     │
│  ├── Azure Files only                                                  │
│  ├── SSD-based                                                         │
│  ├── SMB and NFS                                                       │
│  └── Use case: Enterprise file shares                                  │
│                                                                         │
│  PREMIUM PAGE BLOBS                                                     │
│  ─────────────────                                                      │
│  ├── Page blobs only                                                   │
│  ├── SSD-based                                                         │
│  └── Use case: VM disks (unmanaged)                                    │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Créer un Storage Account

```bash
# Standard GPv2 avec ADLS Gen2
az storage account create \
    --name mystorageaccount \
    --resource-group rg-data \
    --location westeurope \
    --sku Standard_LRS \
    --kind StorageV2 \
    --enable-hierarchical-namespace true \
    --min-tls-version TLS1_2 \
    --allow-blob-public-access false

# Premium Block Blobs (high-performance)
az storage account create \
    --name premiumstorage \
    --resource-group rg-data \
    --location westeurope \
    --sku Premium_LRS \
    --kind BlockBlobStorage \
    --enable-hierarchical-namespace true
```

---

## 🏗️ Architecture

### Hiérarchie des Ressources

```
Azure Subscription
    └── Resource Group
            └── Storage Account
                    ├── Blob Service
                    │   ├── Container 1
                    │   │   ├── Blob A
                    │   │   └── Blob B
                    │   └── Container 2
                    │       └── Blob C
                    │
                    ├── Data Lake (if HNS enabled)
                    │   ├── File System 1
                    │   │   ├── Directory/
                    │   │   │   └── File
                    │   │   └── File
                    │   └── File System 2
                    │
                    ├── File Service
                    │   └── File Share
                    │       └── Files/Directories
                    │
                    ├── Queue Service
                    │   └── Queue
                    │       └── Messages
                    │
                    └── Table Service
                        └── Table
                            └── Entities
```

### Blob vs ADLS Gen2 Structure

```
┌─────────────────────────────────────────────────────────────────────────┐
│              BLOB STORAGE vs ADLS GEN2 STRUCTURE                         │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  BLOB STORAGE (Flat namespace)         ADLS GEN2 (Hierarchical)        │
│  ─────────────────────────────         ────────────────────────        │
│                                                                         │
│  Container: raw                        File System: raw                 │
│  │                                     │                                │
│  ├── sales/2024/01/file1.parquet      ├── sales/                       │
│  ├── sales/2024/01/file2.parquet      │   └── 2024/                    │
│  ├── sales/2024/02/file1.parquet      │       ├── 01/                  │
│  └── inventory/data.csv               │       │   ├── file1.parquet    │
│                                        │       │   └── file2.parquet    │
│  Note: "/" is part of blob NAME        │       └── 02/                  │
│  No real directories exist             │           └── file1.parquet    │
│                                        └── inventory/                   │
│                                            └── data.csv                 │
│                                                                         │
│                                        Note: Real directories with      │
│                                        - ACLs per directory             │
│                                        - Atomic directory operations    │
│                                        - Rename is O(1)                │
│                                                                         │
│  ENDPOINT:                             ENDPOINT:                        │
│  blob.core.windows.net                 dfs.core.windows.net            │
│  wasbs://                              abfss://                         │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📁 Azure Blob Storage

### Types de Blobs

| Type | Description | Max Size | Use Case |
|------|-------------|----------|----------|
| **Block Blob** | Blocks of data | 190.7 TiB | Files, media, backups |
| **Append Blob** | Append-optimized | 195 GiB | Logs, audit trails |
| **Page Blob** | Random read/write | 8 TiB | VM disks |

### Access Tiers

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        ACCESS TIERS                                      │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  HOT          COOL         COLD         ARCHIVE                         │
│  ───          ────         ────         ───────                         │
│                                                                         │
│  ████████     ██████       ████         ██                              │
│  Storage $    Storage $    Storage $    Storage $                       │
│  HIGH         MEDIUM       LOW          LOWEST                          │
│                                                                         │
│  ██           ████         ██████       ████████                        │
│  Access $     Access $     Access $     Access $                        │
│  LOW          MEDIUM       HIGH         HIGHEST                         │
│                                                                         │
│  Access:      Access:      Access:      Access:                         │
│  Frequent     Infrequent   Rare         Rare                           │
│               (30+ days)   (90+ days)   (180+ days)                    │
│                                                                         │
│  Latency:     Latency:     Latency:     Latency:                       │
│  ms           ms           ms           hours (rehydrate)              │
│                                                                         │
│  Min          Min          Min          Min                             │
│  Duration:    Duration:    Duration:    Duration:                       │
│  None         30 days      90 days      180 days                       │
│                                                                         │
│  USE CASES:                                                             │
│  - Active     - Backup     - Compliance - Long-term                    │
│    data       - DR         - Historical   archive                      │
│  - Streaming  - Monthly    - Regulatory - Legal hold                   │
│               reports                                                   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Opérations Blob (CLI)

```bash
# Créer un container
az storage container create \
    --name raw \
    --account-name mystorageaccount \
    --auth-mode login

# Upload un fichier
az storage blob upload \
    --account-name mystorageaccount \
    --container-name raw \
    --name data/sales/2024/01/sales.parquet \
    --file ./sales.parquet \
    --tier Hot

# Upload un dossier (récursif)
az storage blob upload-batch \
    --account-name mystorageaccount \
    --destination raw \
    --source ./local-folder \
    --pattern "*.parquet"

# Lister les blobs
az storage blob list \
    --account-name mystorageaccount \
    --container-name raw \
    --prefix "data/sales/2024/" \
    --output table

# Changer le tier
az storage blob set-tier \
    --account-name mystorageaccount \
    --container-name raw \
    --name data/archive/old-data.parquet \
    --tier Archive

# Télécharger
az storage blob download \
    --account-name mystorageaccount \
    --container-name raw \
    --name data/sales/report.csv \
    --file ./report.csv

# Supprimer
az storage blob delete \
    --account-name mystorageaccount \
    --container-name raw \
    --name data/temp/file.txt
```

---

## 🌊 Azure Data Lake Storage Gen2

### Caractéristiques ADLS Gen2

| Feature | Description |
|---------|-------------|
| **Hierarchical Namespace** | Vraies directories avec opérations atomiques |
| **POSIX ACLs** | Permissions granulaires (rwx) |
| **Atomic Operations** | Rename directory = O(1) |
| **Big Data Optimized** | Compatible Hadoop, Spark, Databricks |
| **Blob API Compatible** | Toutes les features Blob disponibles |
| **Access Tiers** | Hot, Cool, Cold, Archive |

### ABFS Driver (Hadoop/Spark)

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    ABFS vs WASB COMPARISON                               │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  WASB (Legacy - Blob Storage)          ABFS (ADLS Gen2)                │
│  ────────────────────────────          ─────────────────                │
│                                                                         │
│  URI: wasbs://container@account        URI: abfss://filesystem@account │
│       .blob.core.windows.net/path           .dfs.core.windows.net/path │
│                                                                         │
│  Protocol: HTTPS to Blob API           Protocol: HTTPS to DFS API      │
│                                                                         │
│  Features:                             Features:                        │
│  - Basic blob operations               - Hierarchical namespace         │
│  - No real directories                 - Directory operations           │
│  - Rename = copy + delete              - Atomic rename O(1)            │
│  - No ACLs                             - POSIX ACLs                     │
│                                                                         │
│  Performance:                          Performance:                     │
│  - Good for blob access                - Optimized for analytics       │
│  - Not optimized for analytics         - Better throughput             │
│                                        - Parallel operations           │
│                                                                         │
│  Use: Legacy applications              Use: Big Data, Analytics        │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Opérations ADLS Gen2 (CLI)

```bash
# Créer un file system (container avec HNS)
az storage fs create \
    --name datalake \
    --account-name myadlsaccount \
    --auth-mode login

# Créer un directory
az storage fs directory create \
    --name "raw/sales/2024/01" \
    --file-system datalake \
    --account-name myadlsaccount

# Upload un fichier
az storage fs file upload \
    --source ./data.parquet \
    --path "raw/sales/2024/01/data.parquet" \
    --file-system datalake \
    --account-name myadlsaccount

# Lister le contenu
az storage fs file list \
    --file-system datalake \
    --path "raw/sales" \
    --account-name myadlsaccount \
    --recursive

# Renommer (atomique!)
az storage fs file move \
    --source-path "raw/temp/file.parquet" \
    --new-path "raw/processed/file.parquet" \
    --file-system datalake \
    --account-name myadlsaccount

# Définir les ACLs
az storage fs access set \
    --acl "user::rwx,group::r-x,other::---,user:xxxxxxxx-xxxx:rwx" \
    --path "raw/sales" \
    --file-system datalake \
    --account-name myadlsaccount

# Voir les ACLs
az storage fs access show \
    --path "raw/sales" \
    --file-system datalake \
    --account-name myadlsaccount
```

### Structure Data Lake Recommandée

```
Data Lake Structure (Medallion Architecture):
│
├── raw/                          # Bronze - données brutes
│   ├── source1/
│   │   └── yyyy/MM/dd/          # Partitionnement temporel
│   │       └── *.parquet
│   └── source2/
│       └── yyyy/MM/dd/
│
├── curated/                      # Silver - données nettoyées
│   ├── domain1/
│   │   └── table1/              # Delta Lake tables
│   │       ├── _delta_log/
│   │       └── *.parquet
│   └── domain2/
│
├── analytics/                    # Gold - données agrégées
│   ├── reports/
│   └── ml_features/
│
├── sandbox/                      # Exploration
│   └── {user}/
│
└── temp/                         # Staging temporaire
    └── {job_id}/
```

---

## 🔑 Accès aux Données

### Méthodes d'Authentification

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AUTHENTICATION METHODS                                │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  1. AZURE AD (Recommended)                                              │
│  ─────────────────────────                                              │
│  ├── User identity (interactive)                                       │
│  ├── Service Principal (applications)                                  │
│  ├── Managed Identity (Azure services)                                 │
│  └── RBAC roles: Storage Blob Data Reader/Contributor/Owner            │
│                                                                         │
│  2. SHARED KEY (Account Key)                                           │
│  ───────────────────────────                                           │
│  ├── Full access to storage account                                    │
│  ├── 2 keys for rotation                                               │
│  └── Use: Legacy, admin scripts                                        │
│                                                                         │
│  3. SAS (Shared Access Signature)                                      │
│  ────────────────────────────────                                      │
│  ├── Account SAS: Multiple services                                    │
│  ├── Service SAS: Single service                                       │
│  ├── User Delegation SAS: Azure AD-backed (most secure)               │
│  └── Time-limited, permission-scoped                                   │
│                                                                         │
│  4. ANONYMOUS ACCESS                                                    │
│  ───────────────────                                                   │
│  ├── Public read access                                                │
│  ├── Container-level or blob-level                                     │
│  └── Use: Public websites, CDN                                         │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### RBAC Roles

| Role | Permissions |
|------|-------------|
| **Storage Blob Data Owner** | Full access + ACL management |
| **Storage Blob Data Contributor** | Read, write, delete blobs |
| **Storage Blob Data Reader** | Read blobs only |
| **Storage Blob Delegator** | Generate user delegation SAS |
| **Storage Account Contributor** | Manage account (not data) |

### Assigner un Rôle RBAC

```bash
# Assigner Storage Blob Data Contributor à un user
az role assignment create \
    --assignee user@company.com \
    --role "Storage Blob Data Contributor" \
    --scope "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Storage/storageAccounts/{account}"

# Assigner à un service principal
az role assignment create \
    --assignee {sp-object-id} \
    --role "Storage Blob Data Contributor" \
    --scope "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Storage/storageAccounts/{account}/blobServices/default/containers/{container}"

# Assigner à une managed identity
az role assignment create \
    --assignee {managed-identity-principal-id} \
    --role "Storage Blob Data Reader" \
    --scope "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Storage/storageAccounts/{account}"
```

### Générer un SAS Token

```bash
# SAS pour un container (User Delegation - recommandé)
az storage container generate-sas \
    --account-name mystorageaccount \
    --name raw \
    --permissions rl \
    --expiry 2024-12-31T23:59:59Z \
    --auth-mode login \
    --as-user

# SAS pour un blob
az storage blob generate-sas \
    --account-name mystorageaccount \
    --container-name raw \
    --name data/file.parquet \
    --permissions r \
    --expiry 2024-12-31T23:59:59Z \
    --auth-mode login \
    --as-user \
    --full-uri

# Account SAS (avec account key)
az storage account generate-sas \
    --account-name mystorageaccount \
    --permissions rwdlacup \
    --resource-types sco \
    --services b \
    --expiry 2024-12-31T23:59:59Z
```

### Accès depuis Spark (Databricks/Synapse)

```python
# Option 1: Azure AD passthrough (Databricks)
# Configuré au niveau cluster, utilise l'identité de l'utilisateur

# Option 2: Service Principal
spark.conf.set("fs.azure.account.auth.type.{account}.dfs.core.windows.net", "OAuth")
spark.conf.set("fs.azure.account.oauth.provider.type.{account}.dfs.core.windows.net", 
               "org.apache.hadoop.fs.azurebfs.oauth2.ClientCredsTokenProvider")
spark.conf.set("fs.azure.account.oauth2.client.id.{account}.dfs.core.windows.net", client_id)
spark.conf.set("fs.azure.account.oauth2.client.secret.{account}.dfs.core.windows.net", client_secret)
spark.conf.set("fs.azure.account.oauth2.client.endpoint.{account}.dfs.core.windows.net", 
               f"https://login.microsoftonline.com/{tenant_id}/oauth2/token")

# Option 3: Account Key (non recommandé en production)
spark.conf.set("fs.azure.account.key.{account}.dfs.core.windows.net", account_key)

# Lire les données
df = spark.read.parquet("abfss://raw@{account}.dfs.core.windows.net/sales/")
```

---

## 🔒 Sécurité

### Encryption

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        ENCRYPTION OPTIONS                                │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  AT REST (Always enabled)                                               │
│  ────────────────────────                                               │
│  ├── Microsoft-managed keys (default)                                  │
│  │   └── Automatic, no configuration                                   │
│  ├── Customer-managed keys (CMK)                                       │
│  │   └── Azure Key Vault integration                                   │
│  └── Customer-provided keys                                            │
│      └── Per-request encryption key                                    │
│                                                                         │
│  IN TRANSIT                                                             │
│  ──────────                                                             │
│  ├── HTTPS required (TLS 1.2+)                                         │
│  ├── SMB 3.0 encryption (Azure Files)                                  │
│  └── Secure transfer required (account setting)                        │
│                                                                         │
│  INFRASTRUCTURE ENCRYPTION                                              │
│  ─────────────────────────                                              │
│  └── Double encryption at infrastructure level                         │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Network Security

```bash
# Activer le firewall (deny by default)
az storage account update \
    --name mystorageaccount \
    --resource-group rg-data \
    --default-action Deny

# Autoriser un VNet/Subnet
az storage account network-rule add \
    --account-name mystorageaccount \
    --vnet-name myvnet \
    --subnet mysubnet

# Autoriser une IP
az storage account network-rule add \
    --account-name mystorageaccount \
    --ip-address 203.0.113.0/24

# Créer un Private Endpoint
az network private-endpoint create \
    --name pe-storage \
    --resource-group rg-data \
    --vnet-name myvnet \
    --subnet private-endpoints \
    --private-connection-resource-id "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Storage/storageAccounts/{account}" \
    --group-id blob \
    --connection-name storage-connection
```

### Soft Delete et Versioning

```bash
# Activer soft delete pour blobs
az storage blob service-properties delete-policy update \
    --account-name mystorageaccount \
    --enable true \
    --days-retained 30

# Activer soft delete pour containers
az storage account blob-service-properties update \
    --account-name mystorageaccount \
    --enable-container-delete-retention true \
    --container-delete-retention-days 30

# Activer le versioning
az storage account blob-service-properties update \
    --account-name mystorageaccount \
    --enable-versioning true
```

---

## ⚡ Performance

### Limites et Quotas

| Ressource | Limite |
|-----------|--------|
| **Max account size** | 5 PiB |
| **Max container/blob size** | 190.7 TiB (block blob) |
| **Max block size** | 4000 MiB |
| **Max request rate (account)** | 20,000 requests/sec |
| **Max ingress (account)** | 25 Gbps (GRS), 50 Gbps (LRS) |
| **Max egress (account)** | 50 Gbps |
| **Max IOPS (Premium)** | 20,000 per container |

### Optimisations Performance

```
Performance Best Practices:
│
├── Naming Convention
│   ├── Éviter les prefixes séquentiels (001, 002...)
│   ├── Utiliser des prefixes distribués (hash)
│   └── Permet meilleur partitioning Azure
│
├── Transfer Optimization
│   ├── Utiliser azcopy pour transfers large
│   ├── Parallel uploads/downloads
│   ├── Block size optimization (--block-size-mb)
│   └── Utiliser Premium pour high-throughput
│
├── Access Patterns
│   ├── Hot tier pour accès fréquent
│   ├── Batch reads (list + download)
│   ├── Éviter small files (combiner si possible)
│   └── Compression des données
│
└── Architecture
    ├── Multiple storage accounts si > 50 Gbps needed
    ├── Region proche des compute resources
    └── CDN pour distribution globale
```

### AzCopy (High-Performance Transfer)

```bash
# Login avec Azure AD
azcopy login

# Copier un fichier
azcopy copy "./local/file.parquet" "https://account.blob.core.windows.net/container/path/"

# Copier un dossier (récursif)
azcopy copy "./local/folder" "https://account.blob.core.windows.net/container/" --recursive

# Sync (comme rsync)
azcopy sync "./local/" "https://account.blob.core.windows.net/container/" --recursive

# Copier entre storage accounts
azcopy copy "https://source.blob.core.windows.net/container/*" \
    "https://dest.blob.core.windows.net/container/" \
    --recursive

# Options performance
azcopy copy ... \
    --block-size-mb 256 \
    --cap-mbps 1000 \
    --parallel-level 32
```

---

## 🔄 Lifecycle Management

### Règles de Lifecycle

```json
{
    "rules": [
        {
            "name": "move-to-cool-after-30-days",
            "enabled": true,
            "type": "Lifecycle",
            "definition": {
                "filters": {
                    "blobTypes": ["blockBlob"],
                    "prefixMatch": ["raw/"]
                },
                "actions": {
                    "baseBlob": {
                        "tierToCool": {
                            "daysAfterModificationGreaterThan": 30
                        }
                    }
                }
            }
        },
        {
            "name": "archive-old-data",
            "enabled": true,
            "type": "Lifecycle",
            "definition": {
                "filters": {
                    "blobTypes": ["blockBlob"],
                    "prefixMatch": ["archive/"]
                },
                "actions": {
                    "baseBlob": {
                        "tierToArchive": {
                            "daysAfterModificationGreaterThan": 180
                        }
                    }
                }
            }
        },
        {
            "name": "delete-old-versions",
            "enabled": true,
            "type": "Lifecycle",
            "definition": {
                "filters": {
                    "blobTypes": ["blockBlob"]
                },
                "actions": {
                    "version": {
                        "delete": {
                            "daysAfterCreationGreaterThan": 90
                        }
                    }
                }
            }
        },
        {
            "name": "cleanup-temp",
            "enabled": true,
            "type": "Lifecycle",
            "definition": {
                "filters": {
                    "blobTypes": ["blockBlob"],
                    "prefixMatch": ["temp/"]
                },
                "actions": {
                    "baseBlob": {
                        "delete": {
                            "daysAfterModificationGreaterThan": 7
                        }
                    }
                }
            }
        }
    ]
}
```

### Appliquer les Règles

```bash
# Créer/Mettre à jour les règles de lifecycle
az storage account management-policy create \
    --account-name mystorageaccount \
    --resource-group rg-data \
    --policy @lifecycle-policy.json
```

---

## 🔁 Réplication et Haute Disponibilité

### Options de Redondance

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    REDUNDANCY OPTIONS                                    │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  LRS (Locally Redundant)              ZRS (Zone Redundant)             │
│  ───────────────────────              ────────────────────             │
│                                                                         │
│  ┌─────────────────────┐              ┌─────────────────────┐          │
│  │   Single Region     │              │   Single Region     │          │
│  │   Single Zone       │              │   3 Zones           │          │
│  │                     │              │                     │          │
│  │   ┌───┐ ┌───┐ ┌───┐│              │ Zone1 Zone2 Zone3  │          │
│  │   │ 1 │ │ 2 │ │ 3 ││              │ ┌───┐ ┌───┐ ┌───┐  │          │
│  │   └───┘ └───┘ └───┘│              │ │ 1 │ │ 2 │ │ 3 │  │          │
│  │   (3 copies)       │              │ └───┘ └───┘ └───┘  │          │
│  └─────────────────────┘              └─────────────────────┘          │
│  Durability: 11 nines                 Durability: 12 nines             │
│  Availability: 99.9%                  Availability: 99.9%              │
│  Cost: Lowest                         Cost: Low                        │
│                                                                         │
│  GRS (Geo Redundant)                  GZRS (Geo-Zone Redundant)        │
│  ───────────────────                  ─────────────────────────        │
│                                                                         │
│  ┌─────────────────────┐              ┌─────────────────────┐          │
│  │ Primary  Secondary  │              │ Primary  Secondary  │          │
│  │ Region   Region     │              │ Region   Region     │          │
│  │                     │              │                     │          │
│  │ ┌───┐    ┌───┐     │              │ ZRS      LRS        │          │
│  │ │LRS│───▶│LRS│     │              │ ┌───┐    ┌───┐      │          │
│  │ └───┘    └───┘     │              │ │3AZ│───▶│LRS│      │          │
│  │                     │              │ └───┘    └───┘      │          │
│  └─────────────────────┘              └─────────────────────┘          │
│  Durability: 16 nines                 Durability: 16 nines             │
│  Availability: 99.9% (99.99% RA)      Availability: 99.9% (99.99% RA) │
│  Cost: Medium                         Cost: Highest                    │
│                                                                         │
│  RA-GRS / RA-GZRS: Read Access to secondary region                     │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Failover

```bash
# Initier un failover (GRS/GZRS)
az storage account failover \
    --name mystorageaccount \
    --resource-group rg-data \
    --no-wait

# Vérifier le statut
az storage account show \
    --name mystorageaccount \
    --query "failoverInProgress"
```

---

## 📊 Monitoring

### Métriques

| Métrique | Description |
|----------|-------------|
| **Transactions** | Nombre de requêtes |
| **Ingress/Egress** | Données entrantes/sortantes |
| **Availability** | Disponibilité du service |
| **E2E Latency** | Latence end-to-end |
| **Server Latency** | Latence côté serveur |
| **Capacity** | Espace utilisé |

### Diagnostic Logs

```bash
# Activer les logs de diagnostic
az monitor diagnostic-settings create \
    --name storage-diagnostics \
    --resource "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Storage/storageAccounts/{account}/blobServices/default" \
    --workspace "/subscriptions/{sub}/.../workspaces/{workspace}" \
    --logs '[
        {"category": "StorageRead", "enabled": true},
        {"category": "StorageWrite", "enabled": true},
        {"category": "StorageDelete", "enabled": true}
    ]' \
    --metrics '[{"category": "Transaction", "enabled": true}]'
```

### KQL Queries

```kusto
// Opérations par type
StorageBlobLogs
| where TimeGenerated > ago(24h)
| summarize count() by OperationName
| order by count_ desc

// Erreurs
StorageBlobLogs
| where TimeGenerated > ago(24h)
| where StatusCode >= 400
| summarize count() by StatusCode, StatusText
| order by count_ desc

// Latence par opération
StorageBlobLogs
| where TimeGenerated > ago(1h)
| summarize 
    avg(DurationMs) as AvgLatency,
    percentile(DurationMs, 95) as P95Latency,
    percentile(DurationMs, 99) as P99Latency
    by OperationName
```

---

## 💰 Coûts

### Facteurs de Coût

| Facteur | Description |
|---------|-------------|
| **Capacity** | GB stockés (varie par tier) |
| **Operations** | Transactions (read, write, list) |
| **Data Transfer** | Egress (sortie Azure) |
| **Redundancy** | LRS < ZRS < GRS < GZRS |
| **Tier** | Hot > Cool > Cold > Archive |

### Estimation (West Europe, LRS)

| Tier | Storage ($/GB/month) | Read ($/10K ops) | Write ($/10K ops) |
|------|---------------------|------------------|-------------------|
| **Hot** | $0.0208 | $0.0044 | $0.055 |
| **Cool** | $0.01 | $0.01 | $0.10 |
| **Cold** | $0.0045 | $0.01 | $0.18 |
| **Archive** | $0.002 | $5.00 | $0.10 |

---

## ✅ Bonnes Pratiques

### 1. Organisation

```
Data Lake Best Practices:
│
├── Structure
│   ├── Utiliser Medallion (raw/curated/analytics)
│   ├── Partitionner par date (yyyy/MM/dd)
│   ├── Formats columnar (Parquet, Delta)
│   └── Éviter les petits fichiers (<128MB)
│
├── Sécurité
│   ├── Azure AD + RBAC (pas de shared keys)
│   ├── Private Endpoints
│   ├── Disable public access
│   └── ACLs pour granularité (ADLS Gen2)
│
├── Performance
│   ├── Premium pour high-throughput
│   ├── Prefixes distribués
│   ├── Compression (Snappy/ZSTD)
│   └── Region proche du compute
│
└── Coûts
    ├── Lifecycle management
    ├── Access tiers appropriés
    ├── Reserved capacity (1-3 ans)
    └── Monitoring de l'utilisation
```

### 2. Naming Convention

```
Naming Standards:
│
├── Storage Account: st{project}{env}{region}
│                    stdatadevwesteu
│
├── Containers/FS:   {layer} ou {domain}
│                    raw, curated, analytics
│
├── Paths:           {domain}/{table}/yyyy/MM/dd/
│                    sales/orders/2024/12/08/
│
└── Files:           {table}_{timestamp}.{format}
                     orders_20241208_120000.parquet
```

---

## 💻 CLI et SDK

### Python SDK

```python
from azure.storage.blob import BlobServiceClient
from azure.identity import DefaultAzureCredential

# Connexion avec Azure AD
credential = DefaultAzureCredential()
blob_service = BlobServiceClient(
    account_url="https://mystorageaccount.blob.core.windows.net",
    credential=credential
)

# Upload
container_client = blob_service.get_container_client("raw")
blob_client = container_client.get_blob_client("data/file.parquet")

with open("./local/file.parquet", "rb") as data:
    blob_client.upload_blob(data, overwrite=True)

# Download
with open("./downloaded.parquet", "wb") as file:
    download_stream = blob_client.download_blob()
    file.write(download_stream.readall())

# List blobs
for blob in container_client.list_blobs(name_starts_with="data/"):
    print(f"{blob.name} - {blob.size} bytes")
```

### ADLS Gen2 SDK

```python
from azure.storage.filedatalake import DataLakeServiceClient
from azure.identity import DefaultAzureCredential

# Connexion
credential = DefaultAzureCredential()
datalake_service = DataLakeServiceClient(
    account_url="https://mystorageaccount.dfs.core.windows.net",
    credential=credential
)

# Créer un directory
file_system_client = datalake_service.get_file_system_client("datalake")
directory_client = file_system_client.create_directory("raw/sales/2024")

# Upload
file_client = directory_client.create_file("data.parquet")
with open("./local/data.parquet", "rb") as data:
    file_client.upload_data(data, overwrite=True)

# Set ACL
file_client.set_access_control(acl="user::rwx,group::r-x,other::---")

# List with hierarchy
paths = file_system_client.get_paths(path="raw/", recursive=True)
for path in paths:
    print(f"{'DIR' if path.is_directory else 'FILE'}: {path.name}")
```

---

## 📝 Checklist Entretien

```
┌─────────────────────────────────────────────────────────────────────────┐
│                  CHECKLIST ENTRETIEN AZURE STORAGE                       │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  CONCEPTS DE BASE:                                                       │
│  □ Services de stockage Azure ?                                         │
│    → Blob, Files, Queue, Table, ADLS Gen2                              │
│  □ Types de blobs ?                                                     │
│    → Block (files), Append (logs), Page (disks)                        │
│  □ Types de storage accounts ?                                          │
│    → Standard GPv2, Premium Block, Premium Files                       │
│                                                                          │
│  ADLS GEN2:                                                              │
│  □ Qu'est-ce que HNS ?                                                  │
│    → Hierarchical Namespace - vraies directories                       │
│  □ Avantages ADLS Gen2 vs Blob ?                                        │
│    → ACLs, atomic rename, directory ops, analytics optimized          │
│  □ ABFS vs WASB ?                                                       │
│    → ABFS = DFS endpoint (Gen2), WASB = Blob endpoint (legacy)        │
│                                                                          │
│  ACCESS TIERS:                                                           │
│  □ Tiers disponibles ?                                                  │
│    → Hot, Cool, Cold, Archive                                          │
│  □ Archive tier latency ?                                               │
│    → Heures (rehydration nécessaire)                                   │
│  □ Lifecycle management ?                                               │
│    → Règles automatiques pour tier/delete                              │
│                                                                          │
│  SÉCURITÉ:                                                               │
│  □ Méthodes d'authentification ?                                        │
│    → Azure AD/RBAC, Shared Key, SAS                                    │
│  □ User Delegation SAS ?                                                │
│    → SAS signé avec Azure AD (plus sécurisé)                          │
│  □ Private Endpoint ?                                                   │
│    → Accès privé via VNet                                              │
│                                                                          │
│  REDONDANCE:                                                             │
│  □ Options de redondance ?                                              │
│    → LRS, ZRS, GRS, GZRS (+ RA- variants)                             │
│  □ Différence GRS vs ZRS ?                                              │
│    → GRS = cross-region, ZRS = cross-zone (même région)               │
│                                                                          │
│  PERFORMANCE:                                                            │
│  □ Premium storage use cases ?                                          │
│    → High-throughput, low-latency (SSD)                                │
│  □ Best practices performance ?                                         │
│    → Distributed prefixes, azcopy, compression                         │
│                                                                          │
│  BIG DATA:                                                               │
│  □ Structure Data Lake recommandée ?                                    │
│    → Medallion: raw/curated/analytics                                  │
│  □ Format de fichiers recommandé ?                                      │
│    → Parquet, Delta Lake (columnar, compressed)                        │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Ressources

| Ressource | Lien |
|-----------|------|
| Documentation Blob Storage | [docs.microsoft.com/azure/storage/blobs](https://docs.microsoft.com/azure/storage/blobs/) |
| Documentation ADLS Gen2 | [docs.microsoft.com/azure/storage/blobs/data-lake-storage-introduction](https://docs.microsoft.com/azure/storage/blobs/data-lake-storage-introduction) |
| Best Practices | [docs.microsoft.com/azure/storage/blobs/data-lake-storage-best-practices](https://docs.microsoft.com/azure/storage/blobs/data-lake-storage-best-practices) |
| Pricing Calculator | [azure.microsoft.com/pricing/calculator](https://azure.microsoft.com/pricing/calculator/) |

---

<div align="center">

**Azure Storage = Blob + ADLS Gen2 = Foundation for Data Lake 💾**

</div>