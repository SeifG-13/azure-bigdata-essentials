# 🚀 Azure Big Data Interview Prep

> **Guide complet de préparation aux entretiens Azure Big Data & Data Engineering**

[![Azure](https://img.shields.io/badge/Azure-Big%20Data-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/)
[![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)](LICENSE)
[![Docs](https://img.shields.io/badge/Docs-36%20Guides-orange?style=for-the-badge)](.)

---

## 📋 Table des Matières

- [À Propos](#-à-propos)
- [Structure du Repository](#-structure-du-repository)
- [Guide de Démarrage](#-guide-de-démarrage)
- [Contenu par Catégorie](#-contenu-par-catégorie)
- [Parcours d'Apprentissage](#-parcours-dapprentissage)
- [Premier Pipeline Pratique](#-premier-pipeline-pratique)
- [Ressources Supplémentaires](#-ressources-supplémentaires)
- [Contribution](#-contribution)
- [Licence](#-licence)

---

## 🎯 À Propos

Ce repository contient **36 guides complets** couvrant l'ensemble de l'écosystème Azure Big Data. Chaque guide inclut:

- 📚 **Concepts fondamentaux** expliqués clairement
- 🏗️ **Architecture** avec diagrammes ASCII
- 💻 **Exemples de code** prêts à l'emploi
- 🔧 **Commandes Azure CLI** pratiques
- ✅ **Checklists d'entretien** pour révision rapide
- 🎯 **Bonnes pratiques** de production

### Public Cible

- 🎓 Data Engineers préparant des entretiens
- 💼 Professionnels migrant vers Azure
- 🔄 DevOps/Platform Engineers
- 📊 Data Architects

---

## 📁 Structure du Repository

```
azure-bigdata-interview-prep/
│
├── 📘 azure-fundamentals/          # Bases Azure
│   ├── Azure_Concepts_Resume.md
│   └── Azure_CLI_Resume.md
│
├── 📡 streaming/                   # Ingestion temps réel
│   ├── Event_Hubs_Resume.md
│   ├── Stream_Analytics_Resume.md
│   └── Event_Grid_Resume.md
│
├── ⚡ processing/                  # Traitement de données
│   ├── Databricks_Resume.md
│   ├── Synapse_Spark_Resume.md
│   └── HDInsight_Resume.md
│
├── 🔄 orchestration/               # Orchestration & ETL
│   ├── Data_Factory_Resume.md
│   ├── Synapse_Pipelines_Resume.md
│   └── Logic_Apps_Resume.md
│
├── 💾 storage/                     # Stockage de données
│   ├── Azure_Storage_Resume.md
│   └── ADLS_Gen2_Resume.md
│
├── 🗄️ databases/                   # Bases de données
│   ├── Azure_Databases_Overview.md
│   ├── Cosmos_DB_Resume.md
│   └── Synapse_SQL_Resume.md
│
├── 🏛️ architecture-patterns/       # Patterns d'architecture
│   ├── Lambda_Architecture_Resume.md
│   ├── Medallion_Architecture_Resume.md
│   └── Cost_Optimization_Resume.md
│
├── ⚡ serverless/                  # Compute serverless
│   ├── Azure_Functions_Resume.md
│   └── Container_Apps_Resume.md
│
├── 📊 monitoring/                  # Monitoring & Observabilité
│   ├── Azure_Monitor_Resume.md
│   ├── Log_Analytics_Resume.md
│   └── Application_Insights_Resume.md
│
├── 🔐 security/                    # Sécurité
│   ├── Azure_Security_Resume.md
│   ├── Key_Vault_Resume.md
│   └── Network_Security_Resume.md
│
├── 🚀 devops/                      # CI/CD & IaC
│   ├── Azure_DevOps_Resume.md
│   ├── ARM_Templates_Resume.md
│   └── Bicep_Resume.md
│
├── 🔬 first_pipeline/              # Projet pratique
│   ├── AZURE_PIPELINE_GUIDE.md
│   ├── deploy.sh
│   ├── arm-templates/
│   ├── bicep/
│   └── scripts/
│
├── README.md
├── LICENSE
└── .gitignore
```

---

## 🚀 Guide de Démarrage

### Prérequis

```bash
# Azure CLI
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash
az login

# (Optionnel) Bicep
az bicep install

# (Optionnel) PowerShell
sudo apt-get install -y powershell
```

### Cloner le Repository

```bash
git clone https://github.com/your-username/azure-bigdata-interview-prep.git
cd azure-bigdata-interview-prep
```

### Navigation Rapide

| Je veux apprendre... | Commencer par |
|---------------------|---------------|
| Les bases d'Azure | `azure-fundamentals/` |
| L'ingestion de données | `streaming/Event_Hubs_Resume.md` |
| Le traitement Big Data | `processing/Databricks_Resume.md` |
| L'orchestration ETL | `orchestration/Data_Factory_Resume.md` |
| Le stockage Data Lake | `storage/ADLS_Gen2_Resume.md` |
| La sécurité | `security/Azure_Security_Resume.md` |
| Le CI/CD | `devops/Azure_DevOps_Resume.md` |
| **Un projet complet** | `first_pipeline/` |

---

## 📚 Contenu par Catégorie

### 📘 Azure Fundamentals (2 guides)

| Guide | Description | Concepts Clés |
|-------|-------------|---------------|
| **Azure Concepts** | Fondamentaux Azure | Subscriptions, Resource Groups, Regions, ARM |
| **Azure CLI** | Ligne de commande | az commands, scripting, automation |

### 📡 Streaming (3 guides)

| Guide | Description | Concepts Clés |
|-------|-------------|---------------|
| **Event Hubs** | Ingestion temps réel | Partitions, Consumer Groups, Capture, Kafka |
| **Stream Analytics** | Traitement streaming | Windowing, Temporal Joins, Reference Data |
| **Event Grid** | Événements serverless | Topics, Subscriptions, Event Handlers |

### ⚡ Processing (3 guides)

| Guide | Description | Concepts Clés |
|-------|-------------|---------------|
| **Databricks** | Apache Spark managé | Clusters, Notebooks, Delta Lake, Unity Catalog |
| **Synapse Spark** | Spark dans Synapse | Spark Pools, Integration, Serverless |
| **HDInsight** | Hadoop/Spark clusters | Hadoop, Hive, HBase, Kafka |

### 🔄 Orchestration (3 guides)

| Guide | Description | Concepts Clés |
|-------|-------------|---------------|
| **Data Factory** | ETL/ELT | Pipelines, Activities, Triggers, Data Flows |
| **Synapse Pipelines** | Orchestration unifiée | Integration avec Synapse, Spark |
| **Logic Apps** | Workflows low-code | Connectors, Triggers, Enterprise Integration |

### 💾 Storage (2 guides)

| Guide | Description | Concepts Clés |
|-------|-------------|---------------|
| **Azure Storage** | Stockage cloud | Blob, Queue, Table, Files, Tiers |
| **ADLS Gen2** | Data Lake | Hierarchical Namespace, ACLs, Performance |

### 🗄️ Databases (3 guides)

| Guide | Description | Concepts Clés |
|-------|-------------|---------------|
| **Databases Overview** | Vue d'ensemble | SQL, NoSQL, choix de service |
| **Cosmos DB** | NoSQL global | APIs, Partitioning, Consistency, RU |
| **Synapse SQL** | Analytics SQL | Dedicated Pools, Serverless, Distribution |

### 🏛️ Architecture Patterns (3 guides)

| Guide | Description | Concepts Clés |
|-------|-------------|---------------|
| **Lambda Architecture** | Batch + Speed | Batch Layer, Speed Layer, Serving Layer |
| **Medallion Architecture** | Bronze/Silver/Gold | Data Quality, Delta Lake, Lakehouse |
| **Cost Optimization** | Optimisation coûts | Reserved Capacity, Scaling, Monitoring |

### ⚡ Serverless (2 guides)

| Guide | Description | Concepts Clés |
|-------|-------------|---------------|
| **Azure Functions** | Compute serverless | Triggers, Bindings, Durable Functions |
| **Container Apps** | Containers serverless | KEDA, Dapr, Microservices |

### 📊 Monitoring (3 guides)

| Guide | Description | Concepts Clés |
|-------|-------------|---------------|
| **Azure Monitor** | Monitoring unifié | Metrics, Alerts, Dashboards, Autoscale |
| **Log Analytics** | Analyse de logs | KQL, Workspaces, Data Collection |
| **Application Insights** | APM | Distributed Tracing, Smart Detection |

### 🔐 Security (3 guides)

| Guide | Description | Concepts Clés |
|-------|-------------|---------------|
| **Azure Security** | Sécurité globale | Identity, RBAC, Defender, Policy |
| **Key Vault** | Gestion des secrets | Secrets, Keys, Certificates |
| **Network Security** | Sécurité réseau | VNet, NSG, Private Endpoints, Firewall |

### 🚀 DevOps (3 guides)

| Guide | Description | Concepts Clés |
|-------|-------------|---------------|
| **Azure DevOps** | CI/CD | Pipelines, Repos, Artifacts |
| **ARM Templates** | IaC JSON | Template structure, Functions, Deployment |
| **Bicep** | IaC moderne | Syntax, Modules, Best Practices |

### 🔬 First Pipeline (Projet Pratique)

| Fichier | Description |
|---------|-------------|
| **AZURE_PIPELINE_GUIDE.md** | Guide pas à pas complet |
| **deploy.sh** | Script Bash de déploiement |
| **arm-templates/main.json** | Template ARM |
| **bicep/main.bicep** | Template Bicep avec pipeline |
| **scripts/setup_resources.ps1** | Setup PowerShell |
| **scripts/cleanup_resources.ps1** | Cleanup PowerShell |

---

## 📈 Parcours d'Apprentissage

### 🎯 Parcours Data Engineer (4-6 semaines)

```
Semaine 1: Fondamentaux
├── azure-fundamentals/
├── storage/
└── databases/Azure_Databases_Overview.md

Semaine 2: Ingestion & Streaming
├── streaming/Event_Hubs_Resume.md
├── streaming/Stream_Analytics_Resume.md
└── first_pipeline/ (pratique)

Semaine 3: Traitement & Transformation
├── processing/Databricks_Resume.md
├── processing/Synapse_Spark_Resume.md
└── architecture-patterns/Medallion_Architecture_Resume.md

Semaine 4: Orchestration & ETL
├── orchestration/Data_Factory_Resume.md
├── databases/Synapse_SQL_Resume.md
└── databases/Cosmos_DB_Resume.md

Semaine 5: Production & Sécurité
├── security/ (tous les guides)
├── monitoring/ (tous les guides)
└── architecture-patterns/Cost_Optimization_Resume.md

Semaine 6: DevOps & Révision
├── devops/ (tous les guides)
└── Révision des checklists d'entretien
```

### ⚡ Parcours Express (1 semaine)

```
Jour 1: azure-fundamentals/ + storage/ADLS_Gen2_Resume.md
Jour 2: streaming/Event_Hubs_Resume.md + processing/Databricks_Resume.md
Jour 3: orchestration/Data_Factory_Resume.md + databases/Synapse_SQL_Resume.md
Jour 4: security/Azure_Security_Resume.md + monitoring/Azure_Monitor_Resume.md
Jour 5: devops/Azure_DevOps_Resume.md + Révision checklists
```

---

## 🔬 Premier Pipeline Pratique

Le dossier `first_pipeline/` contient un **projet pratique complet** pour déployer votre premier pipeline de données Azure.

### Quick Start

```bash
cd first_pipeline

# Option 1: Script Bash
chmod +x deploy.sh
./deploy.sh

# Option 2: Bicep
az deployment group create \
    --resource-group rg-first-pipeline \
    --template-file bicep/main.bicep

# Option 3: ARM
az deployment group create \
    --resource-group rg-first-pipeline \
    --template-file arm-templates/main.json
```

### Ce que vous allez déployer

```
┌─────────────────────────────────────────────────────────────┐
│                                                              │
│  API (HTTP) ──▶ Data Factory ──▶ ADLS Gen2                 │
│                    │              ├── bronze/               │
│                    │              ├── silver/               │
│                    ▼              └── gold/                 │
│               Key Vault                                     │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### Nettoyage

```bash
# Bash
az group delete --name rg-first-pipeline --yes

# PowerShell
./scripts/cleanup_resources.ps1
```

---

## 📖 Ressources Supplémentaires

### Documentation Officielle

| Ressource | Lien |
|-----------|------|
| Azure Documentation | [docs.microsoft.com/azure](https://docs.microsoft.com/azure/) |
| Azure Architecture Center | [docs.microsoft.com/azure/architecture](https://docs.microsoft.com/azure/architecture/) |
| Azure Pricing Calculator | [azure.microsoft.com/pricing/calculator](https://azure.microsoft.com/pricing/calculator/) |
| Microsoft Learn | [learn.microsoft.com](https://learn.microsoft.com/) |

### Certifications Recommandées

| Certification | Description |
|---------------|-------------|
| **AZ-900** | Azure Fundamentals |
| **DP-900** | Azure Data Fundamentals |
| **DP-203** | Azure Data Engineer Associate |
| **AZ-104** | Azure Administrator |
| **AZ-400** | Azure DevOps Engineer |

### Outils Utiles

```bash
# Azure CLI
az --version

# Azure Storage Explorer
# https://azure.microsoft.com/features/storage-explorer/

# VS Code Extensions
# - Azure Account
# - Azure Resources
# - Bicep
# - Azure Data Factory
```

---

## 🤝 Contribution

Les contributions sont les bienvenues ! 

### Comment Contribuer

1. **Fork** le repository
2. **Créez** une branche (`git checkout -b feature/nouveau-guide`)
3. **Committez** vos changements (`git commit -m 'Ajout guide XYZ'`)
4. **Pushez** (`git push origin feature/nouveau-guide`)
5. **Ouvrez** une Pull Request

### Guidelines

- Suivre le format existant des guides
- Inclure des exemples de code testés
- Ajouter une checklist d'entretien
- Mettre à jour le README si nécessaire

---

## 📄 Licence

Ce projet est sous licence MIT - voir le fichier [LICENSE](LICENSE) pour plus de détails.

---

## ⭐ Support

Si ce repository vous a été utile, n'hésitez pas à lui donner une ⭐ !

---

<div align="center">

**Bonne préparation et bonne chance pour vos entretiens ! 🚀**

[![Azure](https://img.shields.io/badge/Made%20for-Azure-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/)

</div>