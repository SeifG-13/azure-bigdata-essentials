# ☁️ Azure Fundamentals - Guide Complet

> **Concepts fondamentaux de Microsoft Azure pour le Big Data**

[![Azure](https://img.shields.io/badge/Microsoft-Azure-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/)

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Concepts Cloud](#-concepts-cloud)
- [Architecture Azure](#-architecture-azure)
- [Modèle de Ressources](#-modèle-de-ressources)
- [Régions et Disponibilité](#-régions-et-disponibilité)
- [Services de Calcul](#-services-de-calcul)
- [Services de Stockage](#-services-de-stockage)
- [Services Réseau](#-services-réseau)
- [Identité et Sécurité](#-identité-et-sécurité)
- [Monitoring et Gouvernance](#-monitoring-et-gouvernance)
- [Pricing et Coûts](#-pricing-et-coûts)
- [Azure pour Big Data](#-azure-pour-big-data)
- [Certifications](#-certifications)
- [Checklist Entretien](#-checklist-entretien)

---

## 🎯 Vue d'ensemble

### Qu'est-ce que Microsoft Azure ?

Microsoft Azure est une plateforme de **cloud computing** offrant plus de 200 services pour construire, déployer et gérer des applications.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    MICROSOFT AZURE PLATFORM                              │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                    AZURE SERVICES (200+)                           │  │
│  │                                                                    │  │
│  │   COMPUTE        STORAGE         NETWORKING      DATABASES        │  │
│  │   ┌──────┐       ┌──────┐        ┌──────┐        ┌──────┐        │  │
│  │   │ VMs  │       │ Blob │        │ VNet │        │ SQL  │        │  │
│  │   │ AKS  │       │ ADLS │        │ LB   │        │Cosmos│        │  │
│  │   │ App  │       │Files │        │ CDN  │        │Redis │        │  │
│  │   │Service│      │Queue │        │ VPN  │        │      │        │  │
│  │   └──────┘       └──────┘        └──────┘        └──────┘        │  │
│  │                                                                    │  │
│  │   AI/ML          ANALYTICS       DEVOPS          SECURITY         │  │
│  │   ┌──────┐       ┌──────┐        ┌──────┐        ┌──────┐        │  │
│  │   │OpenAI│       │Synapse│       │DevOps│        │  AD  │        │  │
│  │   │ ML   │       │  HDI │        │GitHub│        │KeyVlt│        │  │
│  │   │  AI  │       │Databr│        │  ACR │        │  FW  │        │  │
│  │   │      │       │      │        │      │        │      │        │  │
│  │   └──────┘       └──────┘        └──────┘        └──────┘        │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                    GLOBAL INFRASTRUCTURE                           │  │
│  │                                                                    │  │
│  │        60+ Regions    │    200+ Datacenters    │    190+ Countries │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Azure vs AWS vs GCP - Terminologie

| Concept | Azure | AWS | GCP |
|---------|-------|-----|-----|
| **Compute** | Virtual Machines | EC2 | Compute Engine |
| **Serverless** | Azure Functions | Lambda | Cloud Functions |
| **Containers** | AKS | EKS | GKE |
| **Object Storage** | Blob Storage | S3 | Cloud Storage |
| **Data Lake** | ADLS Gen2 | S3 + Lake Formation | Cloud Storage |
| **DWH** | Synapse | Redshift | BigQuery |
| **NoSQL** | Cosmos DB | DynamoDB | Firestore/Bigtable |
| **Streaming** | Event Hubs | Kinesis | Pub/Sub |
| **Spark** | Databricks/HDInsight | EMR | Dataproc |
| **ETL** | Data Factory | Glue | Dataflow |
| **IAM** | Azure AD + RBAC | IAM | IAM |

---

## ☁️ Concepts Cloud

### Modèles de Service Cloud

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    CLOUD SERVICE MODELS                                  │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ON-PREMISES        IaaS              PaaS              SaaS            │
│  ────────────       ────              ────              ────            │
│                                                                         │
│  ┌───────────┐    ┌───────────┐    ┌───────────┐    ┌───────────┐     │
│  │Application│    │Application│    │Application│    │███████████│     │
│  ├───────────┤    ├───────────┤    ├───────────┤    ├───────────┤     │
│  │   Data    │    │   Data    │    │   Data    │    │███████████│     │
│  ├───────────┤    ├───────────┤    ├───────────┤    ├───████████│     │
│  │  Runtime  │    │  Runtime  │    │███████████│    │███████████│     │
│  ├───────────┤    ├───────────┤    ├───████████┤    ├───████████│     │
│  │Middleware │    │Middleware │    │███████████│    │███████████│     │
│  ├───────────┤    ├───────────┤    ├───████████┤    ├───████████│     │
│  │    O/S    │    │    O/S    │    │███████████│    │███████████│     │
│  ├───────────┤    ├───████████┤    ├───████████┤    ├───████████│     │
│  │Virtualize │    │███████████│    │███████████│    │███████████│     │
│  ├───────────┤    ├───████████┤    ├───████████┤    ├───████████│     │
│  │  Servers  │    │███████████│    │███████████│    │███████████│     │
│  ├───────────┤    ├───████████┤    ├───████████┤    ├───████████│     │
│  │  Storage  │    │███████████│    │███████████│    │███████████│     │
│  ├───────────┤    ├───████████┤    ├───████████┤    ├───████████│     │
│  │ Networking│    │███████████│    │███████████│    │███████████│     │
│  └───────────┘    └───────────┘    └───────────┘    └───────────┘     │
│                                                                         │
│  █ = Managed by Cloud Provider                                         │
│  □ = Managed by Customer                                               │
│                                                                         │
│  EXAMPLES:                                                              │
│  IaaS: Virtual Machines, VNet, Storage Accounts                        │
│  PaaS: App Service, Azure SQL, Cosmos DB, Functions                   │
│  SaaS: Microsoft 365, Dynamics 365, Power BI                          │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Modèles de Déploiement

| Model | Description | Use Case |
|-------|-------------|----------|
| **Public Cloud** | Resources shared, pay-as-you-go | Most workloads |
| **Private Cloud** | Dedicated infrastructure | High security needs |
| **Hybrid Cloud** | Public + Private combined | Gradual migration |
| **Multi-Cloud** | Multiple cloud providers | Avoid vendor lock-in |

### Avantages du Cloud

```
Cloud Benefits:
│
├── HIGH AVAILABILITY
│   └── SLAs: 99.9% - 99.999%
│
├── SCALABILITY
│   ├── Vertical: Bigger resources
│   └── Horizontal: More resources
│
├── ELASTICITY
│   └── Auto-scale based on demand
│
├── AGILITY
│   └── Deploy in minutes, not months
│
├── GEO-DISTRIBUTION
│   └── Deploy globally in clicks
│
├── DISASTER RECOVERY
│   └── Built-in backup and replication
│
├── COST EFFICIENCY
│   ├── CapEx → OpEx
│   ├── Pay only for what you use
│   └── No upfront hardware costs
│
└── SECURITY
    └── Enterprise-grade, compliant
```

### CapEx vs OpEx

| Aspect | CapEx (On-Premises) | OpEx (Cloud) |
|--------|---------------------|--------------|
| **Cost Model** | Upfront investment | Pay-as-you-go |
| **Hardware** | Purchase and maintain | Provider manages |
| **Scaling** | Buy more hardware | Click to scale |
| **Depreciation** | Asset depreciates | No assets |
| **Flexibility** | Limited | High |

---

## 🏗️ Architecture Azure

### Hiérarchie de Gestion

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE MANAGEMENT HIERARCHY                            │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│                    ┌─────────────────────────┐                          │
│                    │    Azure AD Tenant      │                          │
│                    │    (Identity Root)      │                          │
│                    └───────────┬─────────────┘                          │
│                                │                                        │
│                    ┌───────────┴─────────────┐                          │
│                    │   Management Groups     │                          │
│                    │   (Organize Subs)       │                          │
│                    └───────────┬─────────────┘                          │
│                                │                                        │
│           ┌────────────────────┼────────────────────┐                  │
│           │                    │                    │                  │
│           ▼                    ▼                    ▼                  │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐        │
│  │  Subscription   │  │  Subscription   │  │  Subscription   │        │
│  │  (Production)   │  │  (Development)  │  │  (Sandbox)      │        │
│  │                 │  │                 │  │                 │        │
│  │  Billing Unit   │  │  Billing Unit   │  │  Billing Unit   │        │
│  └────────┬────────┘  └────────┬────────┘  └────────┬────────┘        │
│           │                    │                    │                  │
│    ┌──────┴──────┐      ┌──────┴──────┐      ┌──────┴──────┐          │
│    │             │      │             │      │             │          │
│    ▼             ▼      ▼             ▼      ▼             ▼          │
│  ┌─────┐      ┌─────┐ ┌─────┐      ┌─────┐ ┌─────┐      ┌─────┐      │
│  │ RG  │      │ RG  │ │ RG  │      │ RG  │ │ RG  │      │ RG  │      │
│  │     │      │     │ │     │      │     │ │     │      │     │      │
│  │ VM  │      │ DB  │ │ App │      │ Net │ │Test │      │Demo │      │
│  │Store│      │     │ │Store│      │     │ │ VM  │      │     │      │
│  └─────┘      └─────┘ └─────┘      └─────┘ └─────┘      └─────┘      │
│                                                                         │
│  HIERARCHY:                                                             │
│  1. Azure AD Tenant - Identity boundary                                │
│  2. Management Groups - Policy and access at scale                     │
│  3. Subscriptions - Billing and resource boundary                      │
│  4. Resource Groups - Logical container for resources                  │
│  5. Resources - VMs, Storage, DBs, etc.                               │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Azure Portals et Outils

| Tool | Description | Use Case |
|------|-------------|----------|
| **Azure Portal** | Web UI | Visual management |
| **Azure CLI** | Command line | Scripting (bash) |
| **Azure PowerShell** | PowerShell module | Scripting (Windows) |
| **Azure Cloud Shell** | Browser-based CLI | Quick access |
| **Azure Mobile App** | Mobile app | Monitoring on-the-go |
| **ARM Templates** | JSON templates | Infrastructure as Code |
| **Bicep** | DSL for ARM | Simplified IaC |
| **Terraform** | HashiCorp IaC | Multi-cloud IaC |

---

## 📦 Modèle de Ressources

### Azure Resource Manager (ARM)

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE RESOURCE MANAGER (ARM)                          │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  USER/APPLICATION                                                       │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐                  │
│  │  Portal  │ │   CLI    │ │PowerShell│ │   SDK    │                  │
│  └────┬─────┘ └────┬─────┘ └────┬─────┘ └────┬─────┘                  │
│       │            │            │            │                         │
│       └────────────┴────────────┴────────────┘                         │
│                         │                                               │
│                         ▼                                               │
│       ┌─────────────────────────────────────────┐                      │
│       │       AZURE RESOURCE MANAGER            │                      │
│       │                                         │                      │
│       │   - Authentication (Azure AD)           │                      │
│       │   - Authorization (RBAC)                │                      │
│       │   - Request routing                     │                      │
│       │   - Consistent management layer         │                      │
│       │                                         │                      │
│       └────────────────────┬────────────────────┘                      │
│                            │                                            │
│           ┌────────────────┼────────────────┐                          │
│           │                │                │                          │
│           ▼                ▼                ▼                          │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐                    │
│  │   Compute   │  │   Storage   │  │   Network   │                    │
│  │  Provider   │  │  Provider   │  │  Provider   │                    │
│  │             │  │             │  │             │                    │
│  │ VMs, AKS,   │  │ Blob, ADLS, │  │ VNet, LB,   │                    │
│  │ Functions   │  │ Files       │  │ Gateway     │                    │
│  └─────────────┘  └─────────────┘  └─────────────┘                    │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Resource Groups

```
Resource Group Characteristics:
│
├── LOGICAL CONTAINER
│   └── Groups related resources together
│
├── LIFECYCLE MANAGEMENT
│   └── Delete RG = Delete all resources inside
│
├── SCOPE FOR RBAC
│   └── Assign permissions at RG level
│
├── SCOPE FOR POLICIES
│   └── Apply Azure Policy at RG level
│
├── SCOPE FOR TAGS
│   └── Tag for cost tracking, organization
│
├── REGION INDEPENDENT
│   └── RG in West Europe can contain resources in East US
│
└── BEST PRACTICES
    ├── Group by lifecycle (deploy/delete together)
    ├── Group by application
    └── Use consistent naming convention
```

### Naming Convention

```
Recommended Naming Pattern:
{resource-type}-{workload}-{environment}-{region}-{instance}

Examples:
├── rg-analytics-prod-westeu-001      (Resource Group)
├── st-datalake-prod-westeu-001       (Storage Account)
├── vm-spark-worker-prod-westeu-001   (Virtual Machine)
├── sql-warehouse-prod-westeu-001     (SQL Database)
├── kv-secrets-prod-westeu-001        (Key Vault)
├── adf-etl-prod-westeu-001           (Data Factory)
└── dbw-analytics-prod-westeu-001     (Databricks)

Common Prefixes:
├── rg-    Resource Group
├── st-    Storage Account
├── vm-    Virtual Machine
├── vnet-  Virtual Network
├── nsg-   Network Security Group
├── pip-   Public IP
├── kv-    Key Vault
├── sql-   SQL Database
├── cosmos- Cosmos DB
├── adf-   Data Factory
├── dbw-   Databricks
├── syn-   Synapse
└── func-  Functions
```

### Tags

```json
// Common tags for resources
{
    "Environment": "Production",
    "Application": "DataPlatform",
    "Owner": "DataTeam",
    "CostCenter": "CC-12345",
    "Project": "BigDataMigration",
    "CreatedBy": "Terraform",
    "CreatedDate": "2024-12-08"
}
```

---

## 🌍 Régions et Disponibilité

### Azure Regions

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE GLOBAL INFRASTRUCTURE                           │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  GEOGRAPHY (e.g., Europe)                                              │
│  └── Contains multiple Regions                                         │
│      └── Data residency and compliance boundary                        │
│                                                                         │
│  REGION (e.g., West Europe)                                            │
│  └── Set of datacenters                                                │
│      └── Connected via low-latency network                             │
│                                                                         │
│  AVAILABILITY ZONE (e.g., Zone 1, 2, 3)                               │
│  └── Physically separate datacenter within region                      │
│      └── Independent power, cooling, networking                        │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                    EUROPE GEOGRAPHY                              │   │
│  │                                                                  │   │
│  │   ┌────────────────┐         ┌────────────────┐                │   │
│  │   │  WEST EUROPE   │         │  NORTH EUROPE  │                │   │
│  │   │  (Amsterdam)   │         │  (Dublin)      │                │   │
│  │   │                │         │                │                │   │
│  │   │  ┌──┐ ┌──┐ ┌──┐│         │  ┌──┐ ┌──┐ ┌──┐│                │   │
│  │   │  │Z1│ │Z2│ │Z3││ ◄─────► │  │Z1│ │Z2│ │Z3││                │   │
│  │   │  └──┘ └──┘ └──┘│  Paired │  └──┘ └──┘ └──┘│                │   │
│  │   │                │ Regions │                │                │   │
│  │   └────────────────┘         └────────────────┘                │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  60+ Regions worldwide                                                  │
│  Regions with Availability Zones: ~40                                  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Availability Options

| Option | Protection Level | SLA | Cost |
|--------|-----------------|-----|------|
| **Single VM (Premium SSD)** | Rack failures | 99.9% | Base |
| **Availability Set** | Rack + Update domain | 99.95% | Base |
| **Availability Zones** | Datacenter failures | 99.99% | Higher |
| **Region Pairs** | Regional disasters | 99.99%+ | Highest |

### Region Pairs

```
Region Pair Characteristics:
│
├── At least 300 miles apart
├── Automatic replication for some services
├── Prioritized recovery during outages
├── Sequential updates (not simultaneous)
└── Data residency maintained

Common Pairs:
├── West Europe ↔ North Europe
├── East US ↔ West US
├── UK South ↔ UK West
├── France Central ↔ France South
└── Germany West Central ↔ Germany North
```

---

## 💻 Services de Calcul

### Vue d'ensemble

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE COMPUTE SERVICES                                │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  VIRTUAL MACHINES                 CONTAINERS                           │
│  ────────────────                 ──────────                           │
│  ┌─────────────────┐              ┌─────────────────┐                  │
│  │  Azure VMs      │              │  AKS            │                  │
│  │  - IaaS         │              │  - Kubernetes   │                  │
│  │  - Full control │              │  - Orchestration│                  │
│  │  - Any OS       │              │  - Auto-scaling │                  │
│  └─────────────────┘              └─────────────────┘                  │
│  ┌─────────────────┐              ┌─────────────────┐                  │
│  │  VM Scale Sets  │              │  Container Inst.│                  │
│  │  - Auto-scale   │              │  - Serverless   │                  │
│  │  - Load balance │              │  - Quick start  │                  │
│  └─────────────────┘              └─────────────────┘                  │
│                                                                         │
│  SERVERLESS                       PLATFORM                             │
│  ──────────                       ────────                             │
│  ┌─────────────────┐              ┌─────────────────┐                  │
│  │  Azure Functions│              │  App Service    │                  │
│  │  - Event-driven │              │  - Web apps     │                  │
│  │  - Pay per exec │              │  - APIs         │                  │
│  │  - Auto-scale   │              │  - Mobile       │                  │
│  └─────────────────┘              └─────────────────┘                  │
│  ┌─────────────────┐              ┌─────────────────┐                  │
│  │  Logic Apps     │              │  Azure Batch    │                  │
│  │  - Workflows    │              │  - HPC          │                  │
│  │  - Integration  │              │  - Large-scale  │                  │
│  └─────────────────┘              └─────────────────┘                  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### VM Sizes Categories

| Category | Use Case | Examples |
|----------|----------|----------|
| **B-series** | Burstable, dev/test | B1s, B2s |
| **D-series** | General purpose | D4s_v5, D8s_v5 |
| **E-series** | Memory optimized | E4s_v5, E16s_v5 |
| **F-series** | Compute optimized | F4s_v2, F16s_v2 |
| **L-series** | Storage optimized | L8s_v3, L32s_v3 |
| **N-series** | GPU (AI/ML) | NC6, ND40rs_v2 |
| **M-series** | Large memory | M128s, M208s_v2 |

---

## 💾 Services de Stockage

### Types de Stockage

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE STORAGE SERVICES                                │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  AZURE STORAGE ACCOUNT                                                  │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                                                                   │  │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐              │  │
│  │  │    BLOB     │  │    FILES    │  │   QUEUES    │              │  │
│  │  │   Storage   │  │   Storage   │  │   Storage   │              │  │
│  │  │             │  │             │  │             │              │  │
│  │  │ - Objects   │  │ - SMB/NFS   │  │ - Messages  │              │  │
│  │  │ - Data Lake │  │ - Shares    │  │ - Async     │              │  │
│  │  └─────────────┘  └─────────────┘  └─────────────┘              │  │
│  │                                                                   │  │
│  │  ┌─────────────┐  ┌─────────────┐                               │  │
│  │  │   TABLES    │  │    DISKS    │                               │  │
│  │  │   Storage   │  │  (Managed)  │                               │  │
│  │  │             │  │             │                               │  │
│  │  │ - NoSQL     │  │ - VM Disks  │                               │  │
│  │  │ - Key-Value │  │ - SSD/HDD   │                               │  │
│  │  └─────────────┘  └─────────────┘                               │  │
│  │                                                                   │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  ACCESS TIERS                        REDUNDANCY                        │
│  ────────────                        ──────────                        │
│  Hot    - Frequent access            LRS  - 3 copies, 1 datacenter    │
│  Cool   - Infrequent (30+ days)      ZRS  - 3 zones, 1 region         │
│  Cold   - Rare (90+ days)            GRS  - 6 copies, 2 regions       │
│  Archive- Rare (180+ days)           GZRS - ZRS + GRS                 │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Big Data Storage

| Service | Type | Use Case |
|---------|------|----------|
| **Blob Storage** | Object | Unstructured data, backups |
| **ADLS Gen2** | Data Lake | Big Data, Spark, analytics |
| **Azure Files** | File share | Lift-and-shift, SMB |
| **Managed Disks** | Block | VM disks |
| **NetApp Files** | Enterprise NAS | High-performance NFS |

---

## 🌐 Services Réseau

### Core Networking

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE NETWORKING                                      │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  VIRTUAL NETWORK (VNet)                                                │
│  ──────────────────────                                                │
│  ├── Isolated network in Azure                                        │
│  ├── Subnets for segmentation                                         │
│  ├── IP address space (CIDR)                                          │
│  └── DNS, DHCP built-in                                               │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │  VNet: 10.0.0.0/16                                                │  │
│  │                                                                    │  │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐               │  │
│  │  │  Subnet A   │  │  Subnet B   │  │  Subnet C   │               │  │
│  │  │ 10.0.1.0/24 │  │ 10.0.2.0/24 │  │ 10.0.3.0/24 │               │  │
│  │  │             │  │             │  │             │               │  │
│  │  │  Web Tier   │  │  App Tier   │  │  DB Tier    │               │  │
│  │  │  (Public)   │  │  (Private)  │  │  (Private)  │               │  │
│  │  └─────────────┘  └─────────────┘  └─────────────┘               │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  SECURITY                                                               │
│  ────────                                                               │
│  ├── NSG (Network Security Group) - Firewall rules                    │
│  ├── Azure Firewall - Managed firewall service                        │
│  ├── DDoS Protection - Standard/Basic                                 │
│  └── Private Endpoints - Private access to PaaS                       │
│                                                                         │
│  CONNECTIVITY                                                           │
│  ────────────                                                           │
│  ├── VNet Peering - Connect VNets                                     │
│  ├── VPN Gateway - Site-to-site, Point-to-site                       │
│  ├── ExpressRoute - Private dedicated connection                      │
│  └── Azure Bastion - Secure RDP/SSH                                   │
│                                                                         │
│  LOAD BALANCING                                                         │
│  ──────────────                                                         │
│  ├── Azure Load Balancer - L4, regional                              │
│  ├── Application Gateway - L7, WAF                                    │
│  ├── Traffic Manager - DNS-based global                               │
│  └── Front Door - Global L7, CDN, WAF                                │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Private Endpoints (Important pour Big Data)

```
Private Endpoint = Private IP for PaaS services

Before (Public):
Internet ──► Storage Account (public IP)

After (Private Endpoint):
VNet ──► Private Endpoint ──► Storage Account
         (private IP)         (no public access)

Services supporting Private Endpoints:
├── Storage (Blob, ADLS, Files)
├── SQL Database
├── Cosmos DB
├── Synapse
├── Databricks
├── Key Vault
├── Event Hubs
└── Most PaaS services
```

---

## 🔐 Identité et Sécurité

### Azure Active Directory (Entra ID)

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE ACTIVE DIRECTORY                                │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  IDENTITY PROVIDER                                                      │
│  ─────────────────                                                      │
│  ├── Users and Groups                                                  │
│  ├── Service Principals (applications)                                 │
│  ├── Managed Identities (Azure resources)                             │
│  └── External identities (B2B, B2C)                                   │
│                                                                         │
│  AUTHENTICATION                                                         │
│  ──────────────                                                         │
│  ├── Single Sign-On (SSO)                                             │
│  ├── Multi-Factor Authentication (MFA)                                │
│  ├── Conditional Access                                                │
│  └── Passwordless (FIDO2, Windows Hello)                              │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                    IDENTITY TYPES                                  │  │
│  │                                                                    │  │
│  │  USER              SERVICE PRINCIPAL     MANAGED IDENTITY         │  │
│  │  ────              ─────────────────     ────────────────         │  │
│  │  Human users       App registrations     Azure resources          │  │
│  │  Interactive       Client ID + Secret    No credentials           │  │
│  │  MFA enabled       or Certificate        to manage                │  │
│  │                                          System or User           │  │
│  │                                          assigned                 │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### RBAC (Role-Based Access Control)

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE RBAC                                            │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  RBAC ASSIGNMENT = WHO + WHAT + WHERE                                  │
│  ────────────────────────────────────                                  │
│                                                                         │
│  WHO (Security Principal)                                              │
│  ├── User                                                              │
│  ├── Group                                                             │
│  ├── Service Principal                                                 │
│  └── Managed Identity                                                  │
│                                                                         │
│  WHAT (Role Definition)                                                │
│  ├── Owner - Full access + assign roles                               │
│  ├── Contributor - Full access, no role assignment                    │
│  ├── Reader - View only                                                │
│  └── Custom roles                                                      │
│                                                                         │
│  WHERE (Scope)                                                          │
│  ├── Management Group                                                  │
│  ├── Subscription                                                      │
│  ├── Resource Group                                                    │
│  └── Resource                                                          │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │  Role Assignment Example:                                         │  │
│  │                                                                    │  │
│  │  "User Alice (WHO) has Contributor role (WHAT)                   │  │
│  │   on Resource Group rg-analytics (WHERE)"                        │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  DATA PLANE ROLES (for data access):                                   │
│  ├── Storage Blob Data Reader/Contributor/Owner                       │
│  ├── Cosmos DB Data Reader/Contributor                                │
│  └── Key Vault Secrets User/Officer                                   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Key Security Services

| Service | Purpose |
|---------|---------|
| **Azure Key Vault** | Secrets, keys, certificates |
| **Azure AD** | Identity and access management |
| **Microsoft Defender** | Threat protection |
| **Azure Policy** | Governance and compliance |
| **Azure Sentinel** | SIEM and SOAR |
| **Azure DDoS Protection** | DDoS mitigation |

---

## 📊 Monitoring et Gouvernance

### Azure Monitor

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE MONITOR                                         │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  DATA SOURCES                          DATA STORES                      │
│  ────────────                          ───────────                      │
│  ├── Applications                      ├── Metrics (time-series)       │
│  ├── Operating Systems                 └── Logs (Log Analytics)        │
│  ├── Azure Resources                                                   │
│  ├── Subscriptions                                                     │
│  └── Tenants                                                           │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                                                                    │  │
│  │   ┌──────────┐    ┌──────────┐    ┌──────────┐                   │  │
│  │   │ Metrics  │    │   Logs   │    │ Traces   │                   │  │
│  │   │          │    │(KQL Query│    │(App Ins) │                   │  │
│  │   └────┬─────┘    └────┬─────┘    └────┬─────┘                   │  │
│  │        │               │               │                          │  │
│  │        └───────────────┼───────────────┘                          │  │
│  │                        │                                          │  │
│  │                        ▼                                          │  │
│  │        ┌───────────────────────────────┐                         │  │
│  │        │         INSIGHTS              │                         │  │
│  │        │  - Application Insights       │                         │  │
│  │        │  - VM Insights                │                         │  │
│  │        │  - Container Insights         │                         │  │
│  │        │  - Network Insights           │                         │  │
│  │        └───────────────────────────────┘                         │  │
│  │                        │                                          │  │
│  │        ┌───────────────┼───────────────┐                         │  │
│  │        │               │               │                          │  │
│  │        ▼               ▼               ▼                          │  │
│  │   ┌──────────┐   ┌──────────┐   ┌──────────┐                     │  │
│  │   │  Alerts  │   │Dashboards│   │Workbooks │                     │  │
│  │   │          │   │          │   │          │                     │  │
│  │   └──────────┘   └──────────┘   └──────────┘                     │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Governance Services

| Service | Purpose |
|---------|---------|
| **Azure Policy** | Enforce standards, assess compliance |
| **Azure Blueprints** | Environment templates with governance |
| **Management Groups** | Organize subscriptions, apply policy |
| **Cost Management** | Track and optimize costs |
| **Resource Locks** | Prevent accidental deletion |

### Azure Policy Example

```json
{
    "mode": "Indexed",
    "policyRule": {
        "if": {
            "field": "type",
            "equals": "Microsoft.Storage/storageAccounts"
        },
        "then": {
            "effect": "deny",
            "details": {
                "field": "Microsoft.Storage/storageAccounts/allowBlobPublicAccess",
                "equals": true
            }
        }
    }
}
```

---

## 💰 Pricing et Coûts

### Modèles de Pricing

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE PRICING MODELS                                  │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  PAY-AS-YOU-GO                                                          │
│  ─────────────                                                          │
│  ├── Pay for what you use                                              │
│  ├── No upfront commitment                                             │
│  ├── Hourly or per-second billing                                     │
│  └── Best for: Variable, unpredictable workloads                      │
│                                                                         │
│  RESERVED INSTANCES                                                     │
│  ──────────────────                                                     │
│  ├── 1-year or 3-year commitment                                      │
│  ├── Up to 72% savings                                                 │
│  ├── For VMs, SQL, Cosmos DB, etc.                                    │
│  └── Best for: Steady-state workloads                                 │
│                                                                         │
│  SPOT VMs                                                               │
│  ────────                                                               │
│  ├── Use unused capacity                                               │
│  ├── Up to 90% discount                                                │
│  ├── Can be evicted anytime                                           │
│  └── Best for: Batch, dev/test, fault-tolerant                        │
│                                                                         │
│  AZURE HYBRID BENEFIT                                                   │
│  ────────────────────                                                   │
│  ├── Use existing Windows/SQL licenses                                │
│  ├── Up to 40% savings                                                 │
│  └── Best for: Migrating from on-premises                             │
│                                                                         │
│  FREE TIER                                                              │
│  ─────────                                                              │
│  ├── 12 months free services                                          │
│  ├── Always free services (limited)                                   │
│  └── $200 credit for 30 days                                          │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Cost Management Tips

```
Cost Optimization:
│
├── RIGHT-SIZE
│   └── Match VM size to actual needs
│
├── AUTO-SHUTDOWN
│   └── Dev/test VMs off at night
│
├── RESERVED INSTANCES
│   └── For predictable workloads
│
├── SPOT VMs
│   └── For batch processing
│
├── STORAGE TIERS
│   └── Move cold data to Cool/Archive
│
├── MONITOR & ALERT
│   └── Set budget alerts
│
├── TAGS
│   └── Track costs by project/team
│
└── ADVISOR RECOMMENDATIONS
    └── Follow Azure Advisor suggestions
```

---

## 🔬 Azure pour Big Data

### Architecture Big Data Azure

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE BIG DATA ARCHITECTURE                           │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  INGEST              STORE              PROCESS           SERVE         │
│  ──────              ─────              ───────           ─────         │
│                                                                         │
│  ┌──────────┐       ┌──────────┐       ┌──────────┐    ┌──────────┐   │
│  │Event Hubs│──────▶│          │──────▶│Databricks│───▶│ Synapse  │   │
│  │          │       │          │       │  Spark   │    │Dedicated │   │
│  └──────────┘       │          │       └──────────┘    └──────────┘   │
│                     │          │                             │         │
│  ┌──────────┐       │  ADLS    │       ┌──────────┐         │         │
│  │ IoT Hub  │──────▶│  Gen2    │──────▶│ Synapse  │         ▼         │
│  │          │       │          │       │  Spark   │    ┌──────────┐   │
│  └──────────┘       │          │       └──────────┘    │ Power BI │   │
│                     │  (Data   │                       └──────────┘   │
│  ┌──────────┐       │   Lake)  │       ┌──────────┐                   │
│  │Data      │──────▶│          │──────▶│  HDI     │    ┌──────────┐   │
│  │Factory   │       │          │       │  Spark   │    │ Cosmos   │   │
│  │  Copy    │       │          │       └──────────┘    │    DB    │   │
│  └──────────┘       └──────────┘                       └──────────┘   │
│                           │                                            │
│                           │            ┌──────────┐                    │
│                           └───────────▶│ Synapse  │                    │
│                                        │Serverless│                    │
│                                        └──────────┘                    │
│                                                                         │
│  ORCHESTRATION: Data Factory / Synapse Pipelines                       │
│  GOVERNANCE: Purview (Data Catalog)                                    │
│  SECURITY: Azure AD, Key Vault, Private Endpoints                      │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Services Big Data Clés

| Category | Services |
|----------|----------|
| **Ingestion** | Event Hubs, IoT Hub, Data Factory |
| **Storage** | ADLS Gen2, Blob Storage |
| **Processing** | Databricks, Synapse Spark, HDInsight, Stream Analytics |
| **Serving** | Synapse SQL, Cosmos DB, SQL Database |
| **Orchestration** | Data Factory, Synapse Pipelines, Logic Apps |
| **Analytics** | Power BI, Synapse Serverless |
| **Governance** | Purview, Azure Policy |

---

## 🎓 Certifications

### Parcours de Certification Azure

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE CERTIFICATIONS                                  │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  FUNDAMENTALS                                                           │
│  ────────────                                                           │
│  ├── AZ-900: Azure Fundamentals                                        │
│  ├── DP-900: Data Fundamentals                                         │
│  └── AI-900: AI Fundamentals                                           │
│                                                                         │
│  ASSOCIATE                                                              │
│  ─────────                                                              │
│  ├── AZ-104: Azure Administrator                                       │
│  ├── AZ-204: Azure Developer                                           │
│  ├── DP-203: Data Engineer ★                                          │
│  ├── AZ-500: Security Engineer                                         │
│  └── AZ-700: Network Engineer                                          │
│                                                                         │
│  EXPERT                                                                 │
│  ──────                                                                 │
│  ├── AZ-305: Solutions Architect                                       │
│  └── AZ-400: DevOps Engineer                                           │
│                                                                         │
│  SPECIALTY                                                              │
│  ─────────                                                              │
│  ├── DP-420: Cosmos DB Developer                                       │
│  ├── AZ-140: Virtual Desktop                                           │
│  └── AZ-800/801: Windows Server Hybrid                                │
│                                                                         │
│  ★ RECOMMENDED FOR BIG DATA:                                           │
│  ├── DP-900 (start here)                                              │
│  ├── DP-203 (Data Engineer) ★                                         │
│  └── AZ-305 (Architect)                                                │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📝 Checklist Entretien

```
┌─────────────────────────────────────────────────────────────────────────┐
│                 CHECKLIST ENTRETIEN AZURE FUNDAMENTALS                   │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  CONCEPTS CLOUD:                                                         │
│  □ IaaS vs PaaS vs SaaS ?                                               │
│    → IaaS=VMs, PaaS=App Service, SaaS=M365                             │
│  □ CapEx vs OpEx ?                                                      │
│    → CapEx=buy hardware, OpEx=pay-as-you-go                            │
│  □ Avantages du cloud ?                                                 │
│    → Scalability, elasticity, HA, global, cost efficiency              │
│                                                                          │
│  ARCHITECTURE:                                                           │
│  □ Hiérarchie de gestion Azure ?                                        │
│    → Tenant > Management Groups > Subscriptions > RGs > Resources      │
│  □ Qu'est-ce qu'un Resource Group ?                                     │
│    → Conteneur logique, lifecycle, RBAC scope                          │
│  □ ARM (Azure Resource Manager) ?                                       │
│    → Management layer for all Azure operations                         │
│                                                                          │
│  RÉGIONS:                                                                │
│  □ Région vs Zone de Disponibilité ?                                    │
│    → Region=datacenter set, AZ=isolated datacenter in region           │
│  □ Region Pairs ?                                                       │
│    → Paired regions for DR, 300+ miles apart                           │
│  □ Options de disponibilité ?                                           │
│    → Single VM, Availability Set, Availability Zones                   │
│                                                                          │
│  IDENTITÉ:                                                               │
│  □ Azure AD (Entra ID) ?                                                │
│    → Identity provider, SSO, MFA                                       │
│  □ RBAC ?                                                               │
│    → WHO (principal) + WHAT (role) + WHERE (scope)                     │
│  □ Managed Identity ?                                                   │
│    → Identity for Azure resources, no credentials to manage            │
│                                                                          │
│  SÉCURITÉ:                                                               │
│  □ NSG vs Azure Firewall ?                                              │
│    → NSG=basic L4 rules, Firewall=managed L7 service                  │
│  □ Private Endpoint ?                                                   │
│    → Private IP for PaaS services in your VNet                        │
│  □ Key Vault ?                                                          │
│    → Secrets, keys, certificates management                            │
│                                                                          │
│  MONITORING:                                                             │
│  □ Azure Monitor ?                                                      │
│    → Metrics, Logs, Alerts, Insights                                   │
│  □ Log Analytics ?                                                      │
│    → Central log store, KQL queries                                    │
│                                                                          │
│  PRICING:                                                                │
│  □ Modèles de pricing ?                                                 │
│    → Pay-as-you-go, Reserved, Spot, Hybrid Benefit                    │
│  □ Comment réduire les coûts ?                                          │
│    → Right-size, Reserved, auto-shutdown, storage tiers               │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Ressources

| Ressource | Lien |
|-----------|------|
| Azure Documentation | [docs.microsoft.com/azure](https://docs.microsoft.com/azure/) |
| Azure Architecture Center | [docs.microsoft.com/azure/architecture](https://docs.microsoft.com/azure/architecture/) |
| Microsoft Learn | [learn.microsoft.com](https://learn.microsoft.com/) |
| Azure Pricing Calculator | [azure.microsoft.com/pricing/calculator](https://azure.microsoft.com/pricing/calculator/) |
| Azure Status | [status.azure.com](https://status.azure.com/) |

---

<div align="center">

**Azure Fundamentals = Foundation for Cloud Success ☁️**

</div>