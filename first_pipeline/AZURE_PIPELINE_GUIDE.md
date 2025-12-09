# 🚀 Premier Pipeline Azure - Guide Pas à Pas

> **Déployez votre premier pipeline de données Azure de A à Z**

[![Azure](https://img.shields.io/badge/Azure-Data%20Pipeline-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/)

---

## 📋 Table des Matières

- [Objectif](#-objectif)
- [Architecture](#-architecture)
- [Prérequis](#-prérequis)
- [Étape 1: Configuration Azure](#-étape-1-configuration-azure)
- [Étape 2: Déploiement Infrastructure](#-étape-2-déploiement-infrastructure)
- [Étape 3: Configuration Data Factory](#-étape-3-configuration-data-factory)
- [Étape 4: Création du Pipeline](#-étape-4-création-du-pipeline)
- [Étape 5: Test et Monitoring](#-étape-5-test-et-monitoring)
- [Étape 6: Nettoyage](#-étape-6-nettoyage)
- [Troubleshooting](#-troubleshooting)
- [Prochaines Étapes](#-prochaines-étapes)

---

## 🎯 Objectif

Ce guide vous accompagne dans la création d'un **pipeline de données complet** qui:

1. **Ingère** des données depuis une source HTTP (API publique)
2. **Stocke** les données brutes dans Azure Data Lake Storage Gen2
3. **Transforme** les données avec Data Factory Data Flows
4. **Organise** les données selon l'architecture Medallion (Bronze → Silver)

**Temps estimé**: 45-60 minutes

**Coût estimé**: < $5 (si supprimé après le lab)

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    FIRST PIPELINE ARCHITECTURE                           │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                                                                    │  │
│  │   SOURCE                    INGESTION              STORAGE        │  │
│  │                                                                    │  │
│  │   ┌─────────────┐          ┌─────────────┐       ┌─────────────┐ │  │
│  │   │   Public    │          │    Azure    │       │  ADLS Gen2  │ │  │
│  │   │    API      │─────────▶│    Data     │──────▶│             │ │  │
│  │   │ (JSON data) │          │   Factory   │       │  ┌───────┐  │ │  │
│  │   └─────────────┘          │             │       │  │Bronze │  │ │  │
│  │                            │  ┌───────┐  │       │  │(raw)  │  │ │  │
│  │   Sample APIs:             │  │Copy   │  │       │  └───┬───┘  │ │  │
│  │   - JSONPlaceholder        │  │Activity│ │       │      │      │ │  │
│  │   - OpenWeather            │  └───────┘  │       │      ▼      │ │  │
│  │   - GitHub API             │             │       │  ┌───────┐  │ │  │
│  │                            │  ┌───────┐  │       │  │Silver │  │ │  │
│  │                            │  │Data   │  │──────▶│  │(clean)│  │ │  │
│  │                            │  │Flow   │  │       │  └───────┘  │ │  │
│  │                            │  └───────┘  │       │             │ │  │
│  │                            └─────────────┘       └─────────────┘ │  │
│  │                                  │                               │  │
│  │                                  │                               │  │
│  │                            ┌─────▼─────┐                        │  │
│  │                            │ Key Vault │                        │  │
│  │                            │ (secrets) │                        │  │
│  │                            └───────────┘                        │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  RESOURCES CREATED:                                                     │
│  ├── Resource Group: rg-first-pipeline                                │
│  ├── Storage Account: stfirstpipeline{random} (ADLS Gen2)            │
│  ├── Data Factory: adf-first-pipeline                                 │
│  ├── Key Vault: kv-first-pipeline                                     │
│  └── Containers: bronze, silver, gold                                 │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## ✅ Prérequis

### Outils Requis

```bash
# 1. Azure CLI (version 2.50+)
az --version

# 2. Compte Azure avec subscription active
az login
az account show

# 3. (Optionnel) Bicep CLI
az bicep version

# 4. (Optionnel) PowerShell 7+ pour les scripts .ps1
pwsh --version
```

### Permissions Requises

- **Contributor** sur la subscription ou le resource group
- Capacité à créer des service principals (pour Managed Identity)

### Variables d'Environnement

```bash
# Définir les variables (à personnaliser)
export SUBSCRIPTION_ID="your-subscription-id"
export LOCATION="westeurope"
export RESOURCE_GROUP="rg-first-pipeline"
export ENVIRONMENT="dev"

# Générer un suffix unique
export UNIQUE_SUFFIX=$(echo $RANDOM | md5sum | head -c 6)
echo "Unique suffix: $UNIQUE_SUFFIX"
```

---

## 🔧 Étape 1: Configuration Azure

### 1.1 Connexion et Sélection de Subscription

```bash
# Connexion à Azure
az login

# Lister les subscriptions
az account list --output table

# Sélectionner la subscription
az account set --subscription "$SUBSCRIPTION_ID"

# Vérifier
az account show --output table
```

### 1.2 Enregistrement des Resource Providers

```bash
# Enregistrer les providers nécessaires
az provider register --namespace Microsoft.Storage
az provider register --namespace Microsoft.DataFactory
az provider register --namespace Microsoft.KeyVault

# Vérifier l'enregistrement
az provider show --namespace Microsoft.DataFactory --query "registrationState"
```

### 1.3 Création du Resource Group

```bash
# Créer le resource group
az group create \
    --name "$RESOURCE_GROUP" \
    --location "$LOCATION" \
    --tags environment="$ENVIRONMENT" project="first-pipeline"

# Vérifier
az group show --name "$RESOURCE_GROUP" --output table
```

---

## 🏗️ Étape 2: Déploiement Infrastructure

Vous avez **3 options** pour déployer l'infrastructure:

### Option A: Script Bash (Recommandé pour apprendre)

```bash
# Exécuter le script de déploiement
chmod +x deploy.sh
./deploy.sh
```

### Option B: Bicep (Recommandé pour production)

```bash
# Valider le template
az deployment group validate \
    --resource-group "$RESOURCE_GROUP" \
    --template-file bicep/main.bicep \
    --parameters environment="$ENVIRONMENT"

# Prévisualiser les changements
az deployment group what-if \
    --resource-group "$RESOURCE_GROUP" \
    --template-file bicep/main.bicep \
    --parameters environment="$ENVIRONMENT"

# Déployer
az deployment group create \
    --resource-group "$RESOURCE_GROUP" \
    --template-file bicep/main.bicep \
    --parameters environment="$ENVIRONMENT" \
    --name "first-pipeline-deployment"
```

### Option C: ARM Template

```bash
# Déployer avec ARM
az deployment group create \
    --resource-group "$RESOURCE_GROUP" \
    --template-file arm-templates/main.json \
    --parameters environment="$ENVIRONMENT" \
    --name "first-pipeline-deployment"
```

### Vérification du Déploiement

```bash
# Lister les ressources créées
az resource list \
    --resource-group "$RESOURCE_GROUP" \
    --output table

# Obtenir les outputs du déploiement
az deployment group show \
    --resource-group "$RESOURCE_GROUP" \
    --name "first-pipeline-deployment" \
    --query "properties.outputs"
```

---

## 🔄 Étape 3: Configuration Data Factory

### 3.1 Accéder à Data Factory Studio

```bash
# Obtenir l'URL de Data Factory
ADF_NAME=$(az datafactory list \
    --resource-group "$RESOURCE_GROUP" \
    --query "[0].name" -o tsv)

echo "Data Factory: $ADF_NAME"
echo "URL: https://adf.azure.com/home?factory=/subscriptions/$SUBSCRIPTION_ID/resourceGroups/$RESOURCE_GROUP/providers/Microsoft.DataFactory/factories/$ADF_NAME"
```

**Ou via le Portal:**
1. Aller sur [portal.azure.com](https://portal.azure.com)
2. Rechercher "Data Factory"
3. Sélectionner votre Data Factory
4. Cliquer sur "Launch Studio"

### 3.2 Créer les Linked Services

#### Linked Service: ADLS Gen2

```bash
# Obtenir le nom du storage account
STORAGE_NAME=$(az storage account list \
    --resource-group "$RESOURCE_GROUP" \
    --query "[0].name" -o tsv)

echo "Storage Account: $STORAGE_NAME"
```

**Dans Data Factory Studio:**

1. **Manage** → **Linked services** → **+ New**
2. Rechercher "Azure Data Lake Storage Gen2"
3. Configurer:
   - **Name**: `ls_adls_datalake`
   - **Authentication**: Managed Identity
   - **Account selection**: From Azure subscription
   - **Storage account**: Sélectionner votre storage
4. **Test connection** → **Create**

#### Linked Service: HTTP (pour l'API source)

1. **Manage** → **Linked services** → **+ New**
2. Rechercher "HTTP"
3. Configurer:
   - **Name**: `ls_http_jsonplaceholder`
   - **Base URL**: `https://jsonplaceholder.typicode.com`
   - **Authentication**: Anonymous
4. **Test connection** → **Create**

### 3.3 Créer les Datasets

#### Dataset Source: HTTP JSON

1. **Author** → **Datasets** → **+ New dataset**
2. Sélectionner "HTTP"
3. Format: JSON
4. Configurer:
   - **Name**: `ds_http_users`
   - **Linked service**: `ls_http_jsonplaceholder`
   - **Relative URL**: `users`
5. **OK**

#### Dataset Destination: ADLS Bronze

1. **Author** → **Datasets** → **+ New dataset**
2. Sélectionner "Azure Data Lake Storage Gen2"
3. Format: JSON
4. Configurer:
   - **Name**: `ds_adls_bronze_users`
   - **Linked service**: `ls_adls_datalake`
   - **File path**: 
     - Container: `bronze`
     - Directory: `users`
     - File: `users.json`
5. **OK**

#### Dataset Destination: ADLS Silver (Parquet)

1. **Author** → **Datasets** → **+ New dataset**
2. Sélectionner "Azure Data Lake Storage Gen2"
3. Format: Parquet
4. Configurer:
   - **Name**: `ds_adls_silver_users`
   - **Linked service**: `ls_adls_datalake`
   - **File path**: 
     - Container: `silver`
     - Directory: `users`
5. **OK**

---

## 🔧 Étape 4: Création du Pipeline

### 4.1 Pipeline: Ingestion (Bronze)

1. **Author** → **Pipelines** → **+ New pipeline**
2. **Name**: `pl_ingest_users_to_bronze`

**Ajouter Copy Activity:**

1. Glisser **Copy data** sur le canvas
2. **Name**: `Copy_Users_To_Bronze`
3. **Source**:
   - Dataset: `ds_http_users`
   - Request method: GET
4. **Sink**:
   - Dataset: `ds_adls_bronze_users`
   - Copy behavior: Preserve hierarchy
5. **Save all**

### 4.2 Pipeline: Transformation (Silver)

1. **Author** → **Pipelines** → **+ New pipeline**
2. **Name**: `pl_transform_users_to_silver`

**Ajouter Data Flow:**

1. Glisser **Data Flow** sur le canvas
2. **Name**: `Transform_Users`
3. Cliquer **+ New** pour créer le Data Flow

**Configurer le Data Flow:**

```
Source (Bronze JSON)
    │
    ▼
Select (colonnes utiles)
    │
    ▼
DerivedColumn (transformations)
    │
    ▼
Sink (Silver Parquet)
```

1. **Source**:
   - Name: `SourceBronzeUsers`
   - Dataset: `ds_adls_bronze_users`

2. **Select** (ajouter transformation):
   - Name: `SelectColumns`
   - Colonnes: id, name, username, email, phone, website

3. **Derived Column** (ajouter transformation):
   - Name: `AddMetadata`
   - Colonnes:
     - `ingestion_date`: `currentTimestamp()`
     - `email_domain`: `split(email, '@')[2]`

4. **Sink**:
   - Name: `SinkSilverUsers`
   - Dataset: `ds_adls_silver_users`

5. **Save all**

### 4.3 Pipeline Master (Orchestration)

1. **Author** → **Pipelines** → **+ New pipeline**
2. **Name**: `pl_master_users_pipeline`

**Ajouter les activités:**

```
┌──────────────────────────────────────────────────────────────────┐
│                                                                   │
│  ┌─────────────────┐      ┌─────────────────┐                   │
│  │  Execute       │      │  Execute        │                   │
│  │  Pipeline:     │─────▶│  Pipeline:      │                   │
│  │  pl_ingest_... │      │  pl_transform_..│                   │
│  └─────────────────┘      └─────────────────┘                   │
│                                                                   │
└──────────────────────────────────────────────────────────────────┘
```

1. Glisser **Execute Pipeline** → Name: `Ingest_Bronze`
   - Pipeline: `pl_ingest_users_to_bronze`
   - Wait on completion: ✅

2. Glisser **Execute Pipeline** → Name: `Transform_Silver`
   - Pipeline: `pl_transform_users_to_silver`
   - Wait on completion: ✅

3. Connecter: `Ingest_Bronze` → `Transform_Silver`

4. **Save all** → **Publish all**

---

## 🧪 Étape 5: Test et Monitoring

### 5.1 Exécuter le Pipeline

**Dans Data Factory Studio:**

1. Ouvrir `pl_master_users_pipeline`
2. Cliquer **Debug** (pour test) ou **Add Trigger** → **Trigger Now** (pour production)
3. Observer l'exécution dans **Monitor**

### 5.2 Vérifier les Données

```bash
# Obtenir le nom du storage
STORAGE_NAME=$(az storage account list \
    --resource-group "$RESOURCE_GROUP" \
    --query "[0].name" -o tsv)

# Lister les fichiers Bronze
az storage fs file list \
    --account-name "$STORAGE_NAME" \
    --file-system bronze \
    --auth-mode login \
    --output table

# Lister les fichiers Silver
az storage fs file list \
    --account-name "$STORAGE_NAME" \
    --file-system silver \
    --auth-mode login \
    --output table

# Télécharger et voir le fichier Bronze
az storage fs file download \
    --account-name "$STORAGE_NAME" \
    --file-system bronze \
    --path "users/users.json" \
    --destination "./users_bronze.json" \
    --auth-mode login

cat users_bronze.json | jq '.[0:2]'  # Afficher les 2 premiers enregistrements
```

### 5.3 Monitoring

**Via Data Factory Studio:**
1. **Monitor** → **Pipeline runs**
2. Voir le statut, durée, détails

**Via Azure CLI:**
```bash
# Voir les dernières exécutions
az datafactory pipeline-run query-by-factory \
    --resource-group "$RESOURCE_GROUP" \
    --factory-name "$ADF_NAME" \
    --last-updated-after "2024-01-01T00:00:00Z" \
    --last-updated-before "2025-12-31T23:59:59Z"
```

### 5.4 Créer un Trigger Schedulé

**Dans Data Factory Studio:**

1. **Manage** → **Triggers** → **+ New**
2. Configurer:
   - **Name**: `tr_daily_users_pipeline`
   - **Type**: Schedule
   - **Recurrence**: Every 1 Day at 06:00 UTC
   - **Start date**: Maintenant
   - **Activated**: Yes
3. Associer au pipeline `pl_master_users_pipeline`
4. **Publish all**

---

## 🧹 Étape 6: Nettoyage

### Option A: Script PowerShell

```powershell
# Exécuter le script de nettoyage
./scripts/cleanup_resources.ps1
```

### Option B: Azure CLI

```bash
# Supprimer tout le resource group (et toutes ses ressources)
az group delete \
    --name "$RESOURCE_GROUP" \
    --yes \
    --no-wait

# Vérifier la suppression
az group show --name "$RESOURCE_GROUP" 2>/dev/null || echo "Resource group supprimé!"
```

### Option C: Portal

1. Aller sur [portal.azure.com](https://portal.azure.com)
2. Resource groups → `rg-first-pipeline`
3. **Delete resource group**
4. Taper le nom pour confirmer
5. **Delete**

---

## 🔧 Troubleshooting

### Problèmes Courants

#### 1. "Managed Identity not authorized"

```bash
# Vérifier que le Managed Identity a les bons rôles
az role assignment list \
    --scope "/subscriptions/$SUBSCRIPTION_ID/resourceGroups/$RESOURCE_GROUP" \
    --output table

# Ajouter le rôle Storage Blob Data Contributor si manquant
ADF_PRINCIPAL_ID=$(az datafactory show \
    --resource-group "$RESOURCE_GROUP" \
    --name "$ADF_NAME" \
    --query "identity.principalId" -o tsv)

az role assignment create \
    --assignee "$ADF_PRINCIPAL_ID" \
    --role "Storage Blob Data Contributor" \
    --scope "/subscriptions/$SUBSCRIPTION_ID/resourceGroups/$RESOURCE_GROUP/providers/Microsoft.Storage/storageAccounts/$STORAGE_NAME"
```

#### 2. "Container not found"

```bash
# Créer les containers manuellement
az storage fs create \
    --account-name "$STORAGE_NAME" \
    --name bronze \
    --auth-mode login

az storage fs create \
    --account-name "$STORAGE_NAME" \
    --name silver \
    --auth-mode login

az storage fs create \
    --account-name "$STORAGE_NAME" \
    --name gold \
    --auth-mode login
```

#### 3. "HTTP connector timeout"

- Vérifier la connectivité réseau
- Augmenter le timeout dans les settings de l'activité
- Tester l'URL dans un navigateur

#### 4. "Data Flow cluster startup slow"

- Le premier Data Flow peut prendre 5-7 minutes
- Utiliser le TTL (Time To Live) pour garder le cluster warm
- En production, considérer Azure IR dédié

### Logs et Diagnostics

```bash
# Voir les logs d'activité
az monitor activity-log list \
    --resource-group "$RESOURCE_GROUP" \
    --start-time $(date -u -d '1 hour ago' +%Y-%m-%dT%H:%M:%SZ) \
    --output table

# Diagnostic settings (si configuré)
az monitor diagnostic-settings list \
    --resource "/subscriptions/$SUBSCRIPTION_ID/resourceGroups/$RESOURCE_GROUP/providers/Microsoft.DataFactory/factories/$ADF_NAME"
```

---

## 🚀 Prochaines Étapes

### Améliorations Suggérées

1. **Ajouter Event Hubs** pour l'ingestion en temps réel
2. **Configurer Azure Monitor** pour les alertes
3. **Ajouter Azure DevOps** pour CI/CD du pipeline
4. **Intégrer Databricks** pour des transformations avancées
5. **Ajouter Power BI** pour la visualisation

### Exercices Pratiques

1. **Exercice 1**: Ajouter une nouvelle source de données (GitHub API)
2. **Exercice 2**: Créer une couche Gold avec agrégations
3. **Exercice 3**: Configurer des alertes sur échec de pipeline
4. **Exercice 4**: Paramétrer le pipeline pour plusieurs sources

### Ressources Complémentaires

- [Azure Data Factory Documentation](https://docs.microsoft.com/azure/data-factory/)
- [ADLS Gen2 Best Practices](https://docs.microsoft.com/azure/storage/blobs/data-lake-storage-best-practices)
- [Data Factory Templates](https://github.com/Azure/Azure-DataFactory)

---

## 📝 Récapitulatif

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    CE QUE VOUS AVEZ APPRIS                               │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ✅ Déployer l'infrastructure avec ARM/Bicep/CLI                       │
│  ✅ Configurer Azure Data Factory avec Managed Identity                │
│  ✅ Créer des Linked Services et Datasets                              │
│  ✅ Construire un pipeline d'ingestion (Copy Activity)                 │
│  ✅ Créer des transformations avec Data Flow                           │
│  ✅ Orchestrer plusieurs pipelines                                     │
│  ✅ Monitorer et troubleshooter                                        │
│  ✅ Nettoyer les ressources                                            │
│                                                                         │
│  RESSOURCES DÉPLOYÉES:                                                  │
│  ├── ADLS Gen2 avec containers bronze/silver/gold                     │
│  ├── Data Factory avec Managed Identity                               │
│  ├── Key Vault pour les secrets                                       │
│  └── RBAC configuré automatiquement                                   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

<div align="center">

**Félicitations ! Vous avez déployé votre premier pipeline Azure ! 🎉**

</div>