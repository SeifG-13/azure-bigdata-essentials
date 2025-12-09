# 🗄️ Azure Databases - Guide Complet

> **Vue d'ensemble des services de bases de données Azure pour le Big Data**

[![Azure](https://img.shields.io/badge/Azure-Databases-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/products/category/databases/)

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Services de Bases de Données](#-services-de-bases-de-données)
- [Comparaison Rapide](#-comparaison-rapide)
- [Azure SQL Database](#-azure-sql-database)
- [Azure SQL Managed Instance](#-azure-sql-managed-instance)
- [Azure Database for PostgreSQL](#-azure-database-for-postgresql)
- [Azure Database for MySQL](#-azure-database-for-mysql)
- [Azure Cosmos DB](#-azure-cosmos-db)
- [Synapse SQL Pools](#-synapse-sql-pools)
- [Azure Cache for Redis](#-azure-cache-for-redis)
- [Cas d'Usage Big Data](#-cas-dusage-big-data)
- [Sécurité](#-sécurité)
- [Matrice de Décision](#-matrice-de-décision)
- [Checklist Entretien](#-checklist-entretien)

---

## 🎯 Vue d'ensemble

### Paysage des Bases de Données Azure

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE DATABASE SERVICES                               │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  RELATIONAL (SQL)                      NOSQL                            │
│  ────────────────                      ─────                            │
│                                                                         │
│  ┌─────────────────┐                   ┌─────────────────┐              │
│  │  Azure SQL      │                   │  Cosmos DB      │              │
│  │  Database       │                   │                 │              │
│  │  (PaaS)         │                   │  - Document     │              │
│  └─────────────────┘                   │  - Key-Value    │              │
│                                        │  - Graph        │              │
│  ┌─────────────────┐                   │  - Column       │              │
│  │  SQL Managed    │                   │  - Table        │              │
│  │  Instance       │                   └─────────────────┘              │
│  │  (Near 100% SQL)│                                                    │
│  └─────────────────┘                   ┌─────────────────┐              │
│                                        │  Table Storage  │              │
│  ┌─────────────────┐                   │  (Simple K-V)   │              │
│  │  PostgreSQL     │                   └─────────────────┘              │
│  │  Flexible Server│                                                    │
│  └─────────────────┘                                                    │
│                                                                         │
│  ┌─────────────────┐                   ANALYTICS / DATA WAREHOUSE       │
│  │  MySQL          │                   ───────────────────────────      │
│  │  Flexible Server│                                                    │
│  └─────────────────┘                   ┌─────────────────┐              │
│                                        │  Synapse SQL    │              │
│  ┌─────────────────┐                   │  - Dedicated    │              │
│  │  MariaDB        │                   │  - Serverless   │              │
│  │                 │                   └─────────────────┘              │
│  └─────────────────┘                                                    │
│                                                                         │
│  IN-MEMORY / CACHE                     TIME SERIES                      │
│  ─────────────────                     ───────────                      │
│                                                                         │
│  ┌─────────────────┐                   ┌─────────────────┐              │
│  │  Azure Cache    │                   │  Azure Data     │              │
│  │  for Redis      │                   │  Explorer       │              │
│  └─────────────────┘                   │  (Kusto)        │              │
│                                        └─────────────────┘              │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Positionnement des Services

| Service | Type | Workload | Latence | Scale |
|---------|------|----------|---------|-------|
| **Azure SQL DB** | Relational | OLTP | ms | Vertical/Horizontal |
| **SQL Managed Instance** | Relational | OLTP (lift-and-shift) | ms | Vertical |
| **PostgreSQL** | Relational | OLTP/OLAP | ms | Vertical |
| **Cosmos DB** | Multi-model NoSQL | Any | < 10ms | Global, Unlimited |
| **Synapse Dedicated** | MPP DWH | OLAP | seconds | Horizontal |
| **Synapse Serverless** | Query Engine | Ad-hoc | seconds | Auto |
| **Redis Cache** | In-Memory | Cache | < 1ms | Clustered |
| **Data Explorer** | Time-series | Logs/Telemetry | ms | Horizontal |

---

## 📊 Services de Bases de Données

### Classification par Modèle

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    DATABASE MODELS                                       │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  RELATIONAL                                                             │
│  ──────────                                                             │
│  Tables with rows and columns, SQL queries, ACID transactions          │
│  → Azure SQL, PostgreSQL, MySQL, MariaDB                               │
│                                                                         │
│  DOCUMENT                                                               │
│  ────────                                                               │
│  JSON/BSON documents, flexible schema, nested data                     │
│  → Cosmos DB (SQL API, MongoDB API)                                    │
│                                                                         │
│  KEY-VALUE                                                              │
│  ─────────                                                              │
│  Simple key-value pairs, fast lookups                                  │
│  → Cosmos DB (Table API), Redis Cache, Table Storage                   │
│                                                                         │
│  COLUMN-FAMILY                                                          │
│  ─────────────                                                          │
│  Wide columns, sparse data, time-series                                │
│  → Cosmos DB (Cassandra API)                                           │
│                                                                         │
│  GRAPH                                                                  │
│  ─────                                                                  │
│  Nodes and edges, relationship-centric queries                         │
│  → Cosmos DB (Gremlin API)                                             │
│                                                                         │
│  TIME-SERIES                                                            │
│  ───────────                                                            │
│  Timestamped data, aggregations, analytics                             │
│  → Azure Data Explorer (Kusto)                                         │
│                                                                         │
│  MPP DATA WAREHOUSE                                                     │
│  ─────────────────                                                      │
│  Massively parallel, analytical workloads, large-scale                 │
│  → Synapse Dedicated SQL Pool                                          │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## ⚖️ Comparaison Rapide

### Tableau Comparatif

| Service | Max Size | Throughput | Global Dist | Pricing Model |
|---------|----------|------------|-------------|---------------|
| **Azure SQL DB** | 100 TB | High | Geo-replicas | DTU or vCore |
| **SQL MI** | 16 TB | High | Failover groups | vCore |
| **PostgreSQL** | 64 TB | High | Read replicas | vCore |
| **Cosmos DB** | Unlimited | Unlimited | Multi-master | RU/s |
| **Synapse Dedicated** | 240 TB | Very High | N/A | DWU |
| **Synapse Serverless** | Data Lake | Auto | N/A | TB processed |
| **Redis** | 1.2 TB | Very High | Geo-replicas | Memory |

### Quand Utiliser Quoi

```
Use Case → Recommended Service
│
├── OLTP transactionnel
│   ├── SQL Server experience → Azure SQL DB / SQL MI
│   ├── Open source required → PostgreSQL / MySQL
│   └── Global distribution → Cosmos DB
│
├── Data Warehouse / OLAP
│   ├── Dedicated resources → Synapse Dedicated Pool
│   ├── Ad-hoc queries on lake → Synapse Serverless
│   └── Time-series analytics → Azure Data Explorer
│
├── NoSQL workloads
│   ├── Document store → Cosmos DB (SQL/MongoDB)
│   ├── Key-value → Cosmos DB (Table) / Redis
│   ├── Wide column → Cosmos DB (Cassandra)
│   └── Graph → Cosmos DB (Gremlin)
│
├── Caching
│   └── Low-latency cache → Azure Cache for Redis
│
└── Logs / Telemetry
    └── Time-series analysis → Azure Data Explorer
```

---

## 🔷 Azure SQL Database

### Vue d'ensemble

Azure SQL Database est un service PaaS entièrement managé basé sur SQL Server.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE SQL DATABASE                                    │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  DEPLOYMENT OPTIONS                                                     │
│  ──────────────────                                                     │
│                                                                         │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐         │
│  │  Single         │  │  Elastic Pool   │  │  Hyperscale     │         │
│  │  Database       │  │                 │  │                 │         │
│  │                 │  │  Shared         │  │  100+ TB        │         │
│  │  Dedicated      │  │  resources      │  │  Rapid scale    │         │
│  │  resources      │  │  Multi-tenant   │  │  Fast backup    │         │
│  └─────────────────┘  └─────────────────┘  └─────────────────┘         │
│                                                                         │
│  PURCHASING MODELS                                                      │
│  ─────────────────                                                      │
│                                                                         │
│  DTU (Database Transaction Unit)    vCore                               │
│  - Bundled compute/storage/IO       - Flexible compute/storage          │
│  - Simple, predictable              - Azure Hybrid Benefit              │
│  - Basic, Standard, Premium         - Provisioned or Serverless         │
│                                                                         │
│  SERVICE TIERS                                                          │
│  ─────────────                                                          │
│                                                                         │
│  General Purpose        Business Critical     Hyperscale               │
│  - Standard workloads   - Low latency         - Large databases        │
│  - Remote storage       - Local SSD           - 100 TB                 │
│  - 99.99% SLA          - 99.99% SLA          - Rapid scale-out        │
│                        - Read replicas       - Near-instant backup    │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Caractéristiques Clés

| Feature | Description |
|---------|-------------|
| **Auto-tuning** | Index recommendations, query optimization |
| **Intelligent Insights** | Performance diagnostics |
| **Geo-replication** | Up to 4 readable secondaries |
| **Auto-failover Groups** | Automatic failover |
| **Serverless** | Auto-pause, pay per second |
| **Elastic Pools** | Share resources across DBs |

### Création

```bash
# Créer un serveur SQL
az sql server create \
    --name mysqlserver \
    --resource-group rg-data \
    --location westeurope \
    --admin-user sqladmin \
    --admin-password 'SecureP@ssw0rd!'

# Créer une base de données
az sql db create \
    --resource-group rg-data \
    --server mysqlserver \
    --name mydb \
    --edition GeneralPurpose \
    --family Gen5 \
    --capacity 2 \
    --compute-model Serverless \
    --auto-pause-delay 60
```

---

## 🔶 Azure SQL Managed Instance

### Vue d'ensemble

SQL Managed Instance offre une compatibilité quasi-totale avec SQL Server on-premises.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                SQL MANAGED INSTANCE vs SQL DATABASE                      │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  Feature                SQL Database       SQL Managed Instance         │
│  ───────                ────────────       ────────────────────         │
│                                                                         │
│  SQL Agent              ❌                 ✅                           │
│  Cross-DB queries       ❌ (Elastic)       ✅                           │
│  CLR                    ❌                 ✅                           │
│  Service Broker         ❌                 ✅                           │
│  Linked Servers         ❌                 ✅                           │
│  Database Mail          ❌                 ✅                           │
│  Native backup/restore  ❌                 ✅                           │
│  Instance-level         ❌                 ✅                           │
│                                                                         │
│  USE CASE:                                                              │
│  SQL Database → New cloud-native apps                                  │
│  SQL MI → Lift-and-shift from on-premises                              │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🐘 Azure Database for PostgreSQL

### Options de Déploiement

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    POSTGRESQL OPTIONS                                    │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  FLEXIBLE SERVER (Recommended)                                          │
│  ─────────────────────────────                                          │
│  ├── Zone-redundant HA                                                 │
│  ├── Configurable maintenance window                                   │
│  ├── Stop/Start capability                                             │
│  ├── Burstable tier (B-series)                                        │
│  ├── Up to 64 TB storage                                              │
│  └── Read replicas (up to 5)                                          │
│                                                                         │
│  COSMOS DB FOR POSTGRESQL (Citus)                                      │
│  ────────────────────────────────                                      │
│  ├── Distributed PostgreSQL                                            │
│  ├── Horizontal scale-out                                              │
│  ├── Multi-node clusters                                               │
│  ├── Sharding (distributed tables)                                     │
│  └── For high-throughput OLTP or HTAP                                 │
│                                                                         │
│  SINGLE SERVER (Legacy - retiring)                                     │
│  ─────────────────────────────────                                     │
│  └── Migrate to Flexible Server                                        │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Création Flexible Server

```bash
az postgres flexible-server create \
    --name mypostgres \
    --resource-group rg-data \
    --location westeurope \
    --sku-name Standard_D2ds_v4 \
    --tier GeneralPurpose \
    --version 15 \
    --storage-size 128 \
    --admin-user pgadmin \
    --admin-password 'SecureP@ssw0rd!' \
    --high-availability ZoneRedundant
```

---

## 🔵 Azure Database for MySQL

### Flexible Server

```bash
az mysql flexible-server create \
    --name mymysql \
    --resource-group rg-data \
    --location westeurope \
    --sku-name Standard_D2ds_v4 \
    --tier GeneralPurpose \
    --version 8.0.21 \
    --storage-size 128 \
    --admin-user mysqladmin \
    --admin-password 'SecureP@ssw0rd!' \
    --high-availability ZoneRedundant
```

---

## 🌍 Azure Cosmos DB

### Vue d'ensemble

Cosmos DB est une base de données NoSQL multi-modèle, distribuée globalement.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    COSMOS DB OVERVIEW                                    │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  MULTI-MODEL APIs                                                       │
│  ───────────────                                                        │
│                                                                         │
│  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐ ┌─────────────┐       │
│  │  SQL API    │ │ MongoDB API │ │Cassandra API│ │ Gremlin API │       │
│  │  (Native)   │ │             │ │             │ │  (Graph)    │       │
│  └─────────────┘ └─────────────┘ └─────────────┘ └─────────────┘       │
│                                                                         │
│  ┌─────────────┐                                                        │
│  │  Table API  │                                                        │
│  │ (Key-Value) │                                                        │
│  └─────────────┘                                                        │
│                                                                         │
│  KEY FEATURES                                                           │
│  ────────────                                                           │
│  ├── Global distribution (any Azure region)                            │
│  ├── Multi-master writes                                               │
│  ├── Single-digit millisecond latency                                  │
│  ├── 99.999% availability SLA                                          │
│  ├── Automatic indexing                                                │
│  ├── 5 consistency levels                                              │
│  └── Serverless or Provisioned throughput                              │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Consistency Levels

```
Strong ◄────────────────────────────────────────► Eventual
       │                                         │
       │  Strong    Bounded   Session  Consistent Eventual
       │            Staleness          Prefix
       │
       │  Latency:  ─────────────────────────────►
       │  LOW ◄──────────────────────────────► HIGH
       │
       │  Availability: ──────────────────────────►
       │  LOW ◄──────────────────────────────► HIGH
       │
       └── Most apps use: Session (default)
```

### Voir le guide détaillé : [Cosmos_DB_Resume.md](./Cosmos_DB_Resume.md)

---

## 📊 Synapse SQL Pools

### Dedicated vs Serverless

```
┌─────────────────────────────────────────────────────────────────────────┐
│              SYNAPSE SQL: DEDICATED vs SERVERLESS                        │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  DEDICATED SQL POOL                    SERVERLESS SQL POOL              │
│  ──────────────────                    ────────────────────             │
│                                                                         │
│  ┌───────────────────┐                 ┌───────────────────┐            │
│  │  Pre-provisioned  │                 │   On-demand       │            │
│  │  MPP Engine       │                 │   Query Engine    │            │
│  │                   │                 │                   │            │
│  │  ┌─────────────┐  │                 │  Query Data Lake  │            │
│  │  │ Distributions│  │                 │  directly         │            │
│  │  │  (60 nodes) │  │                 │                   │            │
│  │  └─────────────┘  │                 │  No data loading  │            │
│  │                   │                 │  required         │            │
│  │  Data loaded      │                 │                   │            │
│  │  into tables      │                 │  OPENROWSET()     │            │
│  │                   │                 │  External Tables  │            │
│  └───────────────────┘                 └───────────────────┘            │
│                                                                         │
│  Billing: DWU-hours                    Billing: TB processed            │
│  Use: Enterprise DWH                   Use: Ad-hoc exploration          │
│  Performance: Predictable              Performance: Variable            │
│  Data: In pool tables                  Data: In Data Lake              │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Voir le guide détaillé : [Synapse_SQL_Pools_Resume.md](./Synapse_SQL_Pools_Resume.md)

---

## ⚡ Azure Cache for Redis

### Vue d'ensemble

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE CACHE FOR REDIS                                 │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  USE CASES                                                              │
│  ─────────                                                              │
│  ├── Session cache                                                     │
│  ├── Output caching                                                    │
│  ├── Distributed cache                                                 │
│  ├── Message broker (pub/sub)                                          │
│  └── Leaderboards (sorted sets)                                        │
│                                                                         │
│  TIERS                                                                  │
│  ─────                                                                  │
│  Basic      → Single node, no SLA (dev/test)                          │
│  Standard   → Replicated (primary + replica)                           │
│  Premium    → Clustering, persistence, VNet                            │
│  Enterprise → Redis Enterprise (modules, active geo)                   │
│                                                                         │
│  KEY FEATURES                                                           │
│  ────────────                                                           │
│  ├── Sub-millisecond latency                                           │
│  ├── Up to 1.2 TB cache size                                          │
│  ├── Redis cluster (up to 10 shards)                                  │
│  ├── Geo-replication (active-passive)                                 │
│  └── Data persistence (RDB/AOF)                                       │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Création

```bash
az redis create \
    --name myredis \
    --resource-group rg-data \
    --location westeurope \
    --sku Premium \
    --vm-size P1 \
    --shard-count 2 \
    --enable-non-ssl-port false
```

---

## 🎯 Cas d'Usage Big Data

### Architecture Data Platform

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    BIG DATA ARCHITECTURE WITH AZURE DATABASES            │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  SOURCES                    PROCESSING                 SERVING          │
│  ───────                    ──────────                 ───────          │
│                                                                         │
│  ┌─────────┐                                          ┌─────────┐      │
│  │  OLTP   │                                          │ Power BI│      │
│  │  SQL DB │──────┐                            ┌─────▶│ Reports │      │
│  └─────────┘      │                            │      └─────────┘      │
│                   │     ┌─────────────────┐    │                        │
│  ┌─────────┐      │     │                 │    │      ┌─────────┐      │
│  │ Cosmos  │──────┼────▶│   Data Lake     │────┼─────▶│ Synapse │      │
│  │   DB    │      │     │   (ADLS Gen2)   │    │      │Dedicated│      │
│  └─────────┘      │     │                 │    │      └─────────┘      │
│                   │     └────────┬────────┘    │                        │
│  ┌─────────┐      │              │             │      ┌─────────┐      │
│  │  IoT    │──────┤              │             └─────▶│ Synapse │      │
│  │ Devices │      │              ▼                    │Serverless│     │
│  └─────────┘      │     ┌─────────────────┐           └─────────┘      │
│                   │     │                 │                             │
│  ┌─────────┐      │     │  Spark/         │           ┌─────────┐      │
│  │  APIs   │──────┘     │  Databricks     │──────────▶│ Cosmos  │      │
│  │         │            │                 │           │(Serving)│      │
│  └─────────┘            └─────────────────┘           └─────────┘      │
│                                                                         │
│                                                        ┌─────────┐      │
│                                                        │  Redis  │      │
│                                                        │ (Cache) │      │
│                                                        └─────────┘      │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Patterns Communs

| Pattern | Databases Used |
|---------|---------------|
| **OLTP → DWH** | SQL DB → Data Lake → Synapse Dedicated |
| **Real-time Serving** | Event Hubs → Cosmos DB → App |
| **ML Feature Store** | Data Lake → Redis (hot) + Cosmos (warm) |
| **IoT Analytics** | IoT Hub → Data Explorer → Cosmos DB |
| **E-commerce** | SQL DB (catalog) + Cosmos (cart) + Redis (session) |

---

## 🔒 Sécurité

### Sécurité Commune à Tous les Services

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    DATABASE SECURITY                                     │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  NETWORK                                                                │
│  ───────                                                                │
│  ├── Private Endpoints                                                 │
│  ├── VNet Integration                                                  │
│  ├── Firewall rules (IP whitelist)                                    │
│  └── Service Endpoints                                                 │
│                                                                         │
│  AUTHENTICATION                                                         │
│  ──────────────                                                         │
│  ├── Azure AD authentication                                           │
│  ├── SQL authentication                                                │
│  ├── Managed Identity                                                  │
│  └── Certificate authentication                                        │
│                                                                         │
│  AUTHORIZATION                                                          │
│  ─────────────                                                          │
│  ├── RBAC (control plane)                                              │
│  ├── Database permissions (data plane)                                 │
│  └── Row-level security (SQL)                                          │
│                                                                         │
│  ENCRYPTION                                                             │
│  ──────────                                                             │
│  ├── TDE (Transparent Data Encryption)                                 │
│  ├── Always Encrypted (client-side)                                    │
│  ├── TLS in transit                                                    │
│  └── Customer-managed keys (CMK)                                       │
│                                                                         │
│  AUDITING & MONITORING                                                  │
│  ────────────────────                                                   │
│  ├── Audit logs                                                        │
│  ├── Diagnostic settings                                               │
│  ├── Advanced Threat Protection                                        │
│  └── Vulnerability Assessment                                          │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📋 Matrice de Décision

### Quick Decision Guide

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    DECISION MATRIX                                       │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  QUESTION                              → RECOMMENDATION                 │
│  ────────                              ────────────────                 │
│                                                                         │
│  SQL Server lift-and-shift?            → SQL Managed Instance          │
│  New cloud-native SQL app?             → Azure SQL Database            │
│  Open source PostgreSQL?               → PostgreSQL Flexible Server    │
│  Open source MySQL?                    → MySQL Flexible Server         │
│                                                                         │
│  Global distribution needed?           → Cosmos DB                     │
│  Sub-10ms latency required?            → Cosmos DB or Redis            │
│  Document/JSON storage?                → Cosmos DB (SQL API)           │
│  Graph queries?                        → Cosmos DB (Gremlin)           │
│                                                                         │
│  Data Warehouse (TB-PB)?               → Synapse Dedicated Pool        │
│  Ad-hoc queries on Data Lake?          → Synapse Serverless           │
│  Time-series / logs?                   → Azure Data Explorer          │
│                                                                         │
│  Application caching?                  → Azure Cache for Redis         │
│  Session storage?                      → Azure Cache for Redis         │
│                                                                         │
│  Simple key-value (low cost)?          → Table Storage                 │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📝 Checklist Entretien

```
┌─────────────────────────────────────────────────────────────────────────┐
│                 CHECKLIST ENTRETIEN AZURE DATABASES                      │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  CONCEPTS GÉNÉRAUX:                                                      │
│  □ Différence OLTP vs OLAP ?                                            │
│    → OLTP = transactions, OLAP = analytics                             │
│  □ PaaS vs IaaS pour databases ?                                        │
│    → PaaS = managed (SQL DB), IaaS = VMs (SQL Server on VM)           │
│                                                                          │
│  SQL SERVICES:                                                           │
│  □ SQL DB vs SQL Managed Instance ?                                     │
│    → SQL MI = near 100% SQL Server compat (lift-and-shift)            │
│  □ DTU vs vCore ?                                                       │
│    → DTU = bundled, vCore = flexible                                   │
│  □ Hyperscale tier ?                                                    │
│    → 100TB, rapid scale, near-instant backup                          │
│                                                                          │
│  COSMOS DB:                                                              │
│  □ APIs disponibles ?                                                   │
│    → SQL, MongoDB, Cassandra, Gremlin, Table                          │
│  □ Consistency levels ?                                                 │
│    → Strong, Bounded, Session, Consistent Prefix, Eventual            │
│  □ Request Units (RU) ?                                                 │
│    → Throughput currency (provisioned or serverless)                  │
│  □ Partition key importance ?                                           │
│    → Determines data distribution, critical for scale                 │
│                                                                          │
│  SYNAPSE SQL:                                                            │
│  □ Dedicated vs Serverless ?                                            │
│    → Dedicated = DWH, Serverless = query Data Lake                    │
│  □ Distributions (60) ?                                                 │
│    → Data partitioning across compute nodes                           │
│  □ Distribution types ?                                                 │
│    → Hash, Round-robin, Replicated                                    │
│                                                                          │
│  USE CASES:                                                              │
│  □ When Cosmos DB vs SQL ?                                              │
│    → Cosmos = global, flexible schema; SQL = relational, ACID         │
│  □ When Synapse vs SQL DB ?                                             │
│    → Synapse = analytics (TB/PB); SQL DB = OLTP                       │
│  □ When Redis ?                                                         │
│    → Caching, sessions, sub-ms latency                                │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Ressources

| Service | Documentation |
|---------|---------------|
| Azure SQL | [docs.microsoft.com/azure/azure-sql](https://docs.microsoft.com/azure/azure-sql/) |
| Cosmos DB | [docs.microsoft.com/azure/cosmos-db](https://docs.microsoft.com/azure/cosmos-db/) |
| PostgreSQL | [docs.microsoft.com/azure/postgresql](https://docs.microsoft.com/azure/postgresql/) |
| Synapse SQL | [docs.microsoft.com/azure/synapse-analytics](https://docs.microsoft.com/azure/synapse-analytics/) |
| Redis | [docs.microsoft.com/azure/azure-cache-for-redis](https://docs.microsoft.com/azure/azure-cache-for-redis/) |

---

<div align="center">

**Azure Databases = Right tool for the right job 🗄️**

</div>