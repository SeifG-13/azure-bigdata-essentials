# 🌍 Azure Cosmos DB - Guide Complet

> **Base de données NoSQL multi-modèle, distribuée globalement**

[![Azure](https://img.shields.io/badge/Azure-Cosmos%20DB-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/services/cosmos-db/)

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Architecture](#-architecture)
- [APIs et Modèles de Données](#-apis-et-modèles-de-données)
- [Partitionnement](#-partitionnement)
- [Request Units (RU)](#-request-units-ru)
- [Consistency Levels](#-consistency-levels)
- [Distribution Globale](#-distribution-globale)
- [Indexation](#-indexation)
- [Change Feed](#-change-feed)
- [Serverless vs Provisioned](#-serverless-vs-provisioned)
- [Sécurité](#-sécurité)
- [Monitoring](#-monitoring)
- [Bonnes Pratiques](#-bonnes-pratiques)
- [SDK et Requêtes](#-sdk-et-requêtes)
- [Intégration Big Data](#-intégration-big-data)
- [Checklist Entretien](#-checklist-entretien)

---

## 🎯 Vue d'ensemble

### Qu'est-ce que Cosmos DB ?

Azure Cosmos DB est une base de données **NoSQL** entièrement managée, conçue pour les applications modernes nécessitant une **faible latence** et une **distribution globale**.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE COSMOS DB                                       │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                    GLOBAL DISTRIBUTION                             │  │
│  │                                                                    │  │
│  │     🌍 Europe      🌎 Americas      🌏 Asia-Pacific               │  │
│  │    ┌───────┐       ┌───────┐       ┌───────┐                      │  │
│  │    │Replica│◄─────▶│Replica│◄─────▶│Replica│                      │  │
│  │    │  R/W  │       │  R/W  │       │  R/W  │                      │  │
│  │    └───────┘       └───────┘       └───────┘                      │  │
│  │         ▲               ▲               ▲                          │  │
│  │         │               │               │                          │  │
│  │         ▼               ▼               ▼                          │  │
│  │    ┌─────────────────────────────────────────┐                    │  │
│  │    │        AUTOMATIC SYNCHRONIZATION         │                    │  │
│  │    │     (Configurable Consistency Level)     │                    │  │
│  │    └─────────────────────────────────────────┘                    │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  KEY GUARANTEES (SLAs)                                                  │
│  ─────────────────────                                                  │
│  ├── < 10ms latency (read/write) at P99                               │
│  ├── 99.999% availability (multi-region)                              │
│  ├── Unlimited throughput and storage                                 │
│  ├── 5 well-defined consistency models                                │
│  └── Automatic indexing                                               │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Caractéristiques Principales

| Feature | Description |
|---------|-------------|
| **Multi-model** | Document, Key-Value, Graph, Column-family, Table |
| **Multi-API** | SQL, MongoDB, Cassandra, Gremlin, Table |
| **Global Distribution** | Any Azure region, multi-master |
| **Elastic Scale** | Unlimited throughput and storage |
| **Low Latency** | < 10ms at P99 |
| **SLA** | 99.999% availability (5 nines) |
| **Serverless** | Pay-per-request option |

### Cas d'Usage

| Use Case | Why Cosmos DB |
|----------|---------------|
| **IoT / Telemetry** | High ingestion, global distribution |
| **E-commerce** | Product catalog, shopping cart |
| **Gaming** | Leaderboards, player data |
| **Social Media** | User profiles, feeds |
| **Personalization** | Real-time recommendations |
| **Content Management** | Flexible schema, fast reads |

---

## 🏗️ Architecture

### Hiérarchie des Ressources

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    COSMOS DB RESOURCE HIERARCHY                          │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  Azure Subscription                                                     │
│      └── Resource Group                                                │
│              └── Cosmos DB Account                                     │
│                      │                                                 │
│                      ├── Database 1                                    │
│                      │       ├── Container 1                           │
│                      │       │       ├── Items (documents)             │
│                      │       │       ├── Stored Procedures             │
│                      │       │       ├── User Defined Functions        │
│                      │       │       └── Triggers                      │
│                      │       │                                         │
│                      │       └── Container 2                           │
│                      │               └── Items                         │
│                      │                                                 │
│                      └── Database 2                                    │
│                              └── Container 3                           │
│                                                                         │
│  TERMINOLOGY BY API:                                                    │
│  ──────────────────                                                     │
│  SQL API:       Database → Container → Item                            │
│  MongoDB API:   Database → Collection → Document                       │
│  Cassandra API: Keyspace → Table → Row                                 │
│  Gremlin API:   Database → Graph → Vertex/Edge                         │
│  Table API:     N/A → Table → Entity                                   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Physical Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    PHYSICAL PARTITIONING                                 │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  Container (Logical)                                                    │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                                                                   │  │
│  │   Logical Partition 1    Logical Partition 2    Logical Part. 3  │  │
│  │   (PK: "user-001")       (PK: "user-002")       (PK: "user-003") │  │
│  │   ┌─────────────┐        ┌─────────────┐        ┌─────────────┐  │  │
│  │   │ Doc1        │        │ Doc4        │        │ Doc6        │  │  │
│  │   │ Doc2        │        │ Doc5        │        │ Doc7        │  │  │
│  │   │ Doc3        │        │             │        │             │  │  │
│  │   └─────────────┘        └─────────────┘        └─────────────┘  │  │
│  │                                                                   │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                          │                                              │
│                          ▼                                              │
│  Physical Partitions (Replica Sets)                                    │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                                                                 │   │
│  │  Physical Partition 1         Physical Partition 2              │   │
│  │  ┌───────────────────┐        ┌───────────────────┐            │   │
│  │  │ Logical Part. 1   │        │ Logical Part. 3   │            │   │
│  │  │ Logical Part. 2   │        │ ...               │            │   │
│  │  │                   │        │                   │            │   │
│  │  │ 4 replicas        │        │ 4 replicas        │            │   │
│  │  │ (1 leader,        │        │ (1 leader,        │            │   │
│  │  │  3 followers)     │        │  3 followers)     │            │   │
│  │  └───────────────────┘        └───────────────────┘            │   │
│  │                                                                 │   │
│  │  Each physical partition: max 50 GB, ~10,000 RU/s              │   │
│  │                                                                 │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔌 APIs et Modèles de Données

### APIs Disponibles

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    COSMOS DB APIs                                        │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  SQL API (NoSQL) - Native, Recommended                                 │
│  ─────────────────────────────────────                                 │
│  ├── JSON documents                                                    │
│  ├── SQL-like query language                                           │
│  ├── Best feature support                                              │
│  └── SDKs: .NET, Java, Python, Node.js                                │
│                                                                         │
│  MongoDB API                                                            │
│  ───────────                                                            │
│  ├── MongoDB wire protocol compatible                                  │
│  ├── Use existing MongoDB drivers                                      │
│  ├── Migrate MongoDB apps                                              │
│  └── Version support: 3.2, 3.6, 4.0, 4.2                              │
│                                                                         │
│  Cassandra API                                                          │
│  ─────────────                                                          │
│  ├── CQL (Cassandra Query Language)                                    │
│  ├── Wide-column store                                                 │
│  ├── Use existing Cassandra drivers                                    │
│  └── Good for time-series, IoT                                        │
│                                                                         │
│  Gremlin API                                                            │
│  ───────────                                                            │
│  ├── Graph database                                                    │
│  ├── Apache TinkerPop Gremlin                                         │
│  ├── Vertices and Edges                                                │
│  └── Use: Social, recommendations, fraud                              │
│                                                                         │
│  Table API                                                              │
│  ─────────                                                              │
│  ├── Key-Value store                                                   │
│  ├── Azure Table Storage compatible                                    │
│  ├── Migration from Table Storage                                      │
│  └── Premium features over Table Storage                              │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Choisir une API

| API | Best For | Avoid If |
|-----|----------|----------|
| **SQL (NoSQL)** | New projects, flexible queries | Need specific protocol compatibility |
| **MongoDB** | Existing MongoDB apps | Need latest MongoDB features |
| **Cassandra** | Time-series, wide-column | Complex queries needed |
| **Gremlin** | Graph relationships | Not graph use case |
| **Table** | Simple key-value, migration | Need complex queries |

### Document Example (SQL API)

```json
{
    "id": "order-12345",
    "customerId": "cust-001",
    "orderDate": "2024-12-08T10:30:00Z",
    "status": "shipped",
    "items": [
        {
            "productId": "prod-abc",
            "name": "Widget",
            "quantity": 2,
            "price": 29.99
        },
        {
            "productId": "prod-xyz",
            "name": "Gadget",
            "quantity": 1,
            "price": 49.99
        }
    ],
    "shippingAddress": {
        "street": "123 Main St",
        "city": "Paris",
        "country": "France"
    },
    "total": 109.97,
    "_partitionKey": "cust-001"
}
```

---

## 🔑 Partitionnement

### Partition Key - Le Choix le Plus Important

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    PARTITION KEY IMPORTANCE                              │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ⚠️  CRITICAL: La partition key ne peut PAS être changée après         │
│      création du container!                                             │
│                                                                         │
│  GOOD PARTITION KEY CHARACTERISTICS:                                    │
│  ───────────────────────────────────                                    │
│                                                                         │
│  ✅ High Cardinality (many distinct values)                            │
│     → Permet distribution uniforme                                     │
│     → Ex: userId, deviceId, tenantId                                   │
│                                                                         │
│  ✅ Even Distribution                                                   │
│     → Évite les "hot partitions"                                       │
│     → Chaque partition reçoit ~même charge                             │
│                                                                         │
│  ✅ Included in Most Queries                                           │
│     → Cross-partition queries = expensive                              │
│     → Point reads need partition key                                   │
│                                                                         │
│  ❌ BAD PARTITION KEYS:                                                │
│     → "status" (few values: active/inactive)                          │
│     → "country" (uneven: US >> Luxembourg)                            │
│     → "createdDate" (only today's data hot)                           │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Exemples de Partition Keys

| Scenario | Good Partition Key | Why |
|----------|-------------------|-----|
| **E-commerce orders** | `customerId` | Queries by customer, many customers |
| **IoT telemetry** | `deviceId` | Queries by device, many devices |
| **Multi-tenant SaaS** | `tenantId` | Isolation per tenant |
| **Social posts** | `userId` | Queries by user |
| **Gaming leaderboard** | `gameId` | Queries by game |

### Synthetic Partition Keys

```json
// Problème: customerId peut avoir trop de données (>20GB)
// Solution: synthetic partition key

{
    "id": "order-12345",
    "customerId": "cust-bigcompany",
    "partitionKey": "cust-bigcompany-2024-12",  // Synthetic!
    // customerId + year-month suffix
}

// Ou avec hash pour randomisation
{
    "partitionKey": "cust-bigcompany-3"  // suffix 0-9 based on hash
}
```

### Hierarchical Partition Keys (Preview)

```json
// Multi-level partition key for fine-grained distribution
{
    "tenantId": "tenant-001",
    "userId": "user-abc",
    "sessionId": "session-xyz",
    // Hierarchical PK: /tenantId/userId
}
```

---

## 💰 Request Units (RU)

### Comprendre les RU

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    REQUEST UNITS (RU)                                    │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  DEFINITION:                                                            │
│  ───────────                                                            │
│  1 RU = Cost of reading a single 1KB item by its ID and partition key  │
│                                                                         │
│  RU CONSUMPTION FACTORS:                                                │
│  ───────────────────────                                                │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │  Factor               Impact                                    │   │
│  │  ──────               ──────                                    │   │
│  │  Item size            Larger = more RUs                         │   │
│  │  Indexing             More indexes = more write RUs             │   │
│  │  Consistency          Strong = 2x read RUs                      │   │
│  │  Query complexity     Joins, aggregates = more RUs              │   │
│  │  Cross-partition      Multiple partitions = more RUs            │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  TYPICAL COSTS:                                                         │
│  ──────────────                                                         │
│                                                                         │
│  Operation                              Approximate RUs                 │
│  ─────────                              ─────────────────               │
│  Point read (1KB, by ID+PK)             1 RU                           │
│  Point read (1KB, Strong)               2 RU                           │
│  Write (1KB item)                       ~5-10 RU                       │
│  Write (1KB, more indexes)              ~10-20 RU                      │
│  Query (simple, 1 partition)            ~3-10 RU                       │
│  Query (cross-partition)                ~10-100+ RU                    │
│  Query (aggregate)                      ~10-1000+ RU                   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Provisioned vs Serverless

```
┌─────────────────────────────────────────────────────────────────────────┐
│              PROVISIONED vs SERVERLESS THROUGHPUT                        │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  PROVISIONED THROUGHPUT                                                 │
│  ──────────────────────                                                 │
│  ├── Set RU/s (e.g., 400 RU/s, 10,000 RU/s)                           │
│  ├── Billed hourly for provisioned capacity                            │
│  ├── Manual or Autoscale                                               │
│  │   ├── Manual: Fixed RU/s                                           │
│  │   └── Autoscale: 10% - 100% of max RU/s                           │
│  ├── 429 error if exceeded                                             │
│  └── Best for: Predictable workloads, production                       │
│                                                                         │
│  Minimum: 400 RU/s per container (or 100 RU/s with shared DB)         │
│  Maximum: Unlimited (partitioned)                                       │
│                                                                         │
│  ═══════════════════════════════════════════════════════════════════   │
│                                                                         │
│  SERVERLESS                                                             │
│  ──────────                                                             │
│  ├── Pay per RU consumed                                               │
│  ├── No minimum, no provisioning                                       │
│  ├── Automatic scaling                                                 │
│  ├── Max 5,000 RU/s per container (burst)                             │
│  ├── Max 1 TB storage per container                                   │
│  ├── Single region only                                                │
│  └── Best for: Dev/test, sporadic traffic, low volume                 │
│                                                                         │
│  COMPARISON:                                                            │
│  ───────────                                                            │
│                                                                         │
│  │ Monthly Ops │ Provisioned (400 RU/s) │ Serverless      │ Winner   │ │
│  │─────────────│────────────────────────│─────────────────│──────────│ │
│  │ 1M reads    │ ~$24/month             │ ~$0.25/month    │Serverless│ │
│  │ 10M reads   │ ~$24/month             │ ~$2.50/month    │Serverless│ │
│  │ 100M reads  │ ~$24/month             │ ~$25/month      │ Tie      │ │
│  │ 1B reads    │ ~$24/month             │ ~$250/month     │Provisioned││
│  │                                                                     │ │
└─────────────────────────────────────────────────────────────────────────┘
```

### Autoscale Configuration

```bash
# Create container with autoscale
az cosmosdb sql container create \
    --account-name mycosmosdb \
    --database-name mydb \
    --name mycontainer \
    --partition-key-path "/customerId" \
    --max-throughput 10000  # Autoscale: 1,000 - 10,000 RU/s
```

---

## 🎚️ Consistency Levels

### Les 5 Niveaux de Consistance

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    CONSISTENCY LEVELS                                    │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  STRONG ◄───────────────────────────────────────────────► EVENTUAL     │
│                                                                         │
│  ┌─────────┐  ┌─────────┐  ┌─────────┐  ┌─────────┐  ┌─────────┐      │
│  │ STRONG  │  │ BOUNDED │  │ SESSION │  │CONSISTENT│ │EVENTUAL │      │
│  │         │  │STALENESS│  │         │  │ PREFIX  │  │         │      │
│  └─────────┘  └─────────┘  └─────────┘  └─────────┘  └─────────┘      │
│       │            │            │            │            │            │
│       ▼            ▼            ▼            ▼            ▼            │
│  Linearizable  Time/version  Read your   Ordered     No ordering      │
│  Global order  bounded lag   own writes  updates     guarantee        │
│                                                                         │
│  ════════════════════════════════════════════════════════════════════  │
│                                                                         │
│  STRONG:                                                                │
│  - Guaranteed to read most recent write                                │
│  - Higher latency (quorum required)                                    │
│  - 2x RU cost for reads                                                │
│  - Single region write only                                            │
│  - Use: Financial transactions, inventory                              │
│                                                                         │
│  BOUNDED STALENESS:                                                     │
│  - Reads lag behind writes by K versions or T time                    │
│  - Consistent order globally                                           │
│  - Use: Global apps needing order guarantee                           │
│                                                                         │
│  SESSION (Default - Recommended):                                       │
│  - Read your own writes within session                                 │
│  - Monotonic reads/writes                                              │
│  - Most popular choice (~73% of accounts)                              │
│  - Use: Most applications                                              │
│                                                                         │
│  CONSISTENT PREFIX:                                                     │
│  - Reads never see out-of-order writes                                │
│  - No "A" without preceding updates                                   │
│  - Use: Updates with dependencies                                      │
│                                                                         │
│  EVENTUAL:                                                              │
│  - Lowest latency                                                      │
│  - No ordering guarantee                                               │
│  - Use: Non-critical reads (counts, likes)                            │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Choisir la Consistance

| Level | Latency | Availability | RU Cost | Use Case |
|-------|---------|--------------|---------|----------|
| **Strong** | Highest | Lower | 2x | Banking, inventory |
| **Bounded** | High | Medium | 1x | Global ordering needed |
| **Session** | Low | High | 1x | Most apps (default) |
| **Consistent Prefix** | Low | High | 1x | Updates with deps |
| **Eventual** | Lowest | Highest | 1x | Counters, likes |

---

## 🌐 Distribution Globale

### Multi-Region Configuration

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    GLOBAL DISTRIBUTION                                   │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  SINGLE WRITE REGION (Default)                                         │
│  ─────────────────────────────                                         │
│                                                                         │
│      West Europe (Write)                                               │
│      ┌───────────────┐                                                 │
│      │   Primary     │───────┬───────────────┐                        │
│      │   (R/W)       │       │               │                        │
│      └───────────────┘       │               │                        │
│                              ▼               ▼                         │
│      East US (Read)     Southeast Asia (Read)                         │
│      ┌───────────────┐  ┌───────────────┐                             │
│      │   Secondary   │  │   Secondary   │                             │
│      │   (R only)    │  │   (R only)    │                             │
│      └───────────────┘  └───────────────┘                             │
│                                                                         │
│  ════════════════════════════════════════════════════════════════════  │
│                                                                         │
│  MULTI-REGION WRITES (Multi-Master)                                    │
│  ──────────────────────────────────                                    │
│                                                                         │
│      West Europe            East US           Southeast Asia           │
│      ┌───────────────┐  ┌───────────────┐  ┌───────────────┐          │
│      │   Primary     │  │   Primary     │  │   Primary     │          │
│      │   (R/W)       │◄▶│   (R/W)       │◄▶│   (R/W)       │          │
│      └───────────────┘  └───────────────┘  └───────────────┘          │
│             ▲                   ▲                   ▲                   │
│             └───────────────────┴───────────────────┘                   │
│                    Automatic conflict resolution                       │
│                                                                         │
│  Conflict Resolution Policies:                                         │
│  - Last Writer Wins (LWW) - default, by _ts                           │
│  - Custom (stored procedure)                                           │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Configuration CLI

```bash
# Ajouter une région
az cosmosdb update \
    --name mycosmosdb \
    --resource-group rg-data \
    --locations regionName=westeurope failoverPriority=0 isZoneRedundant=true \
    --locations regionName=eastus failoverPriority=1 isZoneRedundant=false

# Activer multi-region writes
az cosmosdb update \
    --name mycosmosdb \
    --resource-group rg-data \
    --enable-multiple-write-locations true
```

---

## 📇 Indexation

### Indexation Automatique

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    INDEXING IN COSMOS DB                                 │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  DEFAULT: All properties indexed automatically                         │
│                                                                         │
│  INDEX TYPES:                                                           │
│  ────────────                                                           │
│                                                                         │
│  Range Index (default)                                                 │
│  ├── Equality: WHERE status = 'active'                                │
│  ├── Range: WHERE price > 100                                         │
│  └── ORDER BY                                                          │
│                                                                         │
│  Spatial Index                                                          │
│  ├── ST_DISTANCE, ST_WITHIN                                           │
│  └── For geographic data (Point, Polygon)                             │
│                                                                         │
│  Composite Index                                                        │
│  ├── Multiple properties in ORDER BY                                  │
│  └── Optimize multi-field queries                                     │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Indexing Policy

```json
{
    "indexingMode": "consistent",
    "automatic": true,
    "includedPaths": [
        {
            "path": "/*"
        }
    ],
    "excludedPaths": [
        {
            "path": "/largeTextField/*"
        },
        {
            "path": "/_etag/?"
        }
    ],
    "compositeIndexes": [
        [
            { "path": "/status", "order": "ascending" },
            { "path": "/createdDate", "order": "descending" }
        ]
    ],
    "spatialIndexes": [
        {
            "path": "/location/*",
            "types": ["Point", "Polygon"]
        }
    ]
}
```

---

## 📡 Change Feed

### Qu'est-ce que Change Feed ?

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    CHANGE FEED                                           │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  Change Feed = Persistent, ordered log of all changes (inserts/updates)│
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                    COSMOS DB CONTAINER                             │  │
│  │                                                                    │  │
│  │   Insert ──┐                                                       │  │
│  │   Update ──┼──▶ ┌────────────────────────────────┐               │  │
│  │   Insert ──┘    │       CHANGE FEED              │               │  │
│  │                 │   (ordered by _ts)             │               │  │
│  │                 │                                │               │  │
│  │                 │ [doc1] [doc2] [doc3] [doc4]   │               │  │
│  │                 └────────────────────────────────┘               │  │
│  │                              │                                    │  │
│  └──────────────────────────────┼────────────────────────────────────┘  │
│                                 │                                        │
│               ┌─────────────────┼─────────────────┐                     │
│               │                 │                 │                     │
│               ▼                 ▼                 ▼                     │
│        ┌──────────┐      ┌──────────┐      ┌──────────┐                │
│        │ Azure    │      │ Event    │      │ Custom   │                │
│        │ Functions│      │ Hubs     │      │ App      │                │
│        │ (Trigger)│      │          │      │ (SDK)    │                │
│        └──────────┘      └──────────┘      └──────────┘                │
│                                                                         │
│  USE CASES:                                                             │
│  ├── Real-time analytics                                               │
│  ├── Event-driven architectures                                        │
│  ├── Data synchronization                                              │
│  ├── Materialized views                                                │
│  └── Microservices communication                                       │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Azure Functions Trigger

```csharp
[FunctionName("ProcessChanges")]
public static void Run(
    [CosmosDBTrigger(
        databaseName: "mydb",
        containerName: "mycontainer",
        Connection = "CosmosDBConnection",
        LeaseContainerName = "leases",
        CreateLeaseContainerIfNotExists = true)]
    IReadOnlyList<Document> documents,
    ILogger log)
{
    foreach (var doc in documents)
    {
        log.LogInformation($"Document modified: {doc.Id}");
        // Process the change
    }
}
```

---

## 🔒 Sécurité

### Security Features

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    COSMOS DB SECURITY                                    │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  NETWORK                                                                │
│  ───────                                                                │
│  ├── Private Endpoints                                                 │
│  ├── VNet Service Endpoints                                            │
│  ├── IP Firewall                                                       │
│  └── Allow Azure services                                              │
│                                                                         │
│  AUTHENTICATION                                                         │
│  ──────────────                                                         │
│  ├── Primary/Secondary keys (full access)                              │
│  ├── Resource tokens (scoped, temporary)                               │
│  ├── Azure AD (RBAC) - data plane                                     │
│  └── Managed Identity                                                  │
│                                                                         │
│  ENCRYPTION                                                             │
│  ──────────                                                             │
│  ├── At-rest (always enabled, AES-256)                                │
│  ├── In-transit (TLS 1.2+)                                            │
│  └── Customer-managed keys (CMK)                                       │
│                                                                         │
│  RBAC DATA PLANE ROLES                                                  │
│  ─────────────────────                                                  │
│  ├── Cosmos DB Built-in Data Reader                                   │
│  ├── Cosmos DB Built-in Data Contributor                              │
│  └── Custom role definitions                                           │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Configuration Sécurité

```bash
# Activer Azure AD authentication
az cosmosdb update \
    --name mycosmosdb \
    --resource-group rg-data \
    --enable-analytical-storage false

# Configurer le firewall
az cosmosdb update \
    --name mycosmosdb \
    --resource-group rg-data \
    --ip-range-filter "104.42.195.92,40.76.54.131"

# Créer Private Endpoint
az network private-endpoint create \
    --name pe-cosmosdb \
    --resource-group rg-data \
    --vnet-name myvnet \
    --subnet privateendpoints \
    --private-connection-resource-id "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.DocumentDB/databaseAccounts/{account}" \
    --group-id Sql \
    --connection-name cosmosdb-connection
```

---

## 💻 SDK et Requêtes

### Python SDK

```python
from azure.cosmos import CosmosClient, PartitionKey

# Connection
client = CosmosClient(endpoint, credential=key)
database = client.get_database_client("mydb")
container = database.get_container_client("mycontainer")

# Create item
item = {
    "id": "order-001",
    "customerId": "cust-123",
    "total": 99.99,
    "items": [{"productId": "prod-1", "qty": 2}]
}
container.create_item(body=item)

# Point read (most efficient)
item = container.read_item(
    item="order-001",
    partition_key="cust-123"
)

# Query
query = "SELECT * FROM c WHERE c.customerId = @customerId AND c.total > @minTotal"
params = [
    {"name": "@customerId", "value": "cust-123"},
    {"name": "@minTotal", "value": 50}
]

items = container.query_items(
    query=query,
    parameters=params,
    partition_key="cust-123"  # Efficient: single partition
)

for item in items:
    print(item)

# Cross-partition query (expensive)
all_items = container.query_items(
    query="SELECT * FROM c WHERE c.total > 100",
    enable_cross_partition_query=True
)
```

### SQL Query Examples

```sql
-- Basic query
SELECT * FROM c WHERE c.status = 'active'

-- Projection
SELECT c.id, c.customerId, c.total FROM c

-- Nested properties
SELECT c.id, c.shippingAddress.city FROM c

-- Array operations
SELECT c.id, item.productId 
FROM c 
JOIN item IN c.items
WHERE item.quantity > 5

-- Aggregations
SELECT COUNT(1) as orderCount, SUM(c.total) as totalRevenue
FROM c
WHERE c.orderDate >= '2024-01-01'

-- TOP and ORDER BY
SELECT TOP 10 * FROM c 
ORDER BY c.orderDate DESC

-- Spatial query
SELECT * FROM c 
WHERE ST_DISTANCE(c.location, {'type': 'Point', 'coordinates': [2.35, 48.85]}) < 1000
```

---

## 🔗 Intégration Big Data

### Synapse Link

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE SYNAPSE LINK                                    │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  HTAP (Hybrid Transactional/Analytical Processing)                     │
│  ─────────────────────────────────────────────────                     │
│                                                                         │
│  ┌───────────────────┐          ┌───────────────────┐                  │
│  │   COSMOS DB       │          │   SYNAPSE         │                  │
│  │   (Transactional) │          │   (Analytical)    │                  │
│  │                   │          │                   │                  │
│  │   Row Store       │  ═════▶  │   Column Store    │                  │
│  │   (OLTP)          │   Auto   │   (OLAP)          │                  │
│  │                   │   Sync   │                   │                  │
│  │   ┌───────────┐   │          │   ┌───────────┐   │                  │
│  │   │ Container │   │          │   │Analytical │   │                  │
│  │   │           │───┼──────────┼──▶│  Store    │   │                  │
│  │   └───────────┘   │          │   └───────────┘   │                  │
│  │                   │          │         │         │                  │
│  └───────────────────┘          │         ▼         │                  │
│                                 │   ┌───────────┐   │                  │
│  No impact on                   │   │  Spark /  │   │                  │
│  transactional workload         │   │ Serverless│   │                  │
│                                 │   │   SQL     │   │                  │
│  Near real-time sync            │   └───────────┘   │                  │
│  (~2 min latency)               │                   │                  │
│                                 └───────────────────┘                  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Spark Connector

```python
# Read from Cosmos DB in Databricks/Synapse
df = spark.read \
    .format("cosmos.oltp") \
    .option("spark.synapse.linkedService", "CosmosDb1") \
    .option("spark.cosmos.container", "mycontainer") \
    .load()

# With Synapse Link (analytical store)
df = spark.read \
    .format("cosmos.olap") \
    .option("spark.synapse.linkedService", "CosmosDb1") \
    .option("spark.cosmos.container", "mycontainer") \
    .load()

# Write to Cosmos DB
df.write \
    .format("cosmos.oltp") \
    .option("spark.synapse.linkedService", "CosmosDb1") \
    .option("spark.cosmos.container", "mycontainer") \
    .option("spark.cosmos.write.strategy", "ItemOverwrite") \
    .mode("append") \
    .save()
```

---

## ✅ Bonnes Pratiques

### Design Best Practices

```
Best Practices:
│
├── Partition Key
│   ├── Choose high-cardinality key
│   ├── Include in most queries
│   ├── Avoid hot partitions
│   └── Consider synthetic keys for large items
│
├── Data Modeling
│   ├── Denormalize for read performance
│   ├── Embed related data when queried together
│   ├── Reference for large/independent data
│   └── Use arrays for bounded lists only
│
├── Queries
│   ├── Use point reads (id + partition key)
│   ├── Avoid cross-partition queries
│   ├── Use SELECT projection (not SELECT *)
│   └── Create composite indexes for ORDER BY
│
├── Indexing
│   ├── Exclude large unused properties
│   ├── Create composite indexes proactively
│   └── Use spatial indexes for geo queries
│
└── Cost Optimization
    ├── Use autoscale for variable workloads
    ├── Use serverless for dev/test
    ├── Monitor RU consumption
    └── Archive old data to cheaper storage
```

---

## 📝 Checklist Entretien

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    CHECKLIST ENTRETIEN COSMOS DB                         │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  CONCEPTS DE BASE:                                                       │
│  □ Qu'est-ce que Cosmos DB ?                                            │
│    → NoSQL multi-model, globally distributed, < 10ms latency           │
│  □ APIs disponibles ?                                                   │
│    → SQL, MongoDB, Cassandra, Gremlin, Table                          │
│  □ Resource hierarchy ?                                                 │
│    → Account → Database → Container → Items                           │
│                                                                          │
│  PARTITIONNEMENT:                                                        │
│  □ Importance partition key ?                                           │
│    → Distribution, performance, scalability - cannot change!           │
│  □ Caractéristiques good partition key ?                                │
│    → High cardinality, even distribution, in queries                  │
│  □ Logical vs Physical partition ?                                      │
│    → Logical = by PK value, Physical = storage unit (50GB, 10K RU)    │
│                                                                          │
│  REQUEST UNITS:                                                          │
│  □ Qu'est-ce qu'un RU ?                                                 │
│    → Cost unit: 1 RU = 1KB point read                                 │
│  □ Provisioned vs Serverless ?                                          │
│    → Provisioned = fixed/autoscale, Serverless = pay-per-request      │
│  □ Facteurs impactant RU ?                                              │
│    → Size, indexing, consistency, query complexity                    │
│                                                                          │
│  CONSISTENCY:                                                            │
│  □ 5 niveaux ?                                                          │
│    → Strong, Bounded, Session, Consistent Prefix, Eventual            │
│  □ Niveau par défaut et recommandé ?                                    │
│    → Session (read your own writes)                                   │
│  □ Impact de Strong ?                                                   │
│    → 2x RU reads, single write region only                           │
│                                                                          │
│  GLOBAL DISTRIBUTION:                                                    │
│  □ Multi-master ?                                                       │
│    → Write to any region, automatic sync                              │
│  □ Conflict resolution ?                                                │
│    → Last Writer Wins (LWW) or custom stored proc                    │
│                                                                          │
│  CHANGE FEED:                                                            │
│  □ Qu'est-ce que c'est ?                                                │
│    → Ordered log of changes for event-driven patterns                 │
│  □ Use cases ?                                                          │
│    → Real-time analytics, sync, materialized views                    │
│                                                                          │
│  SYNAPSE LINK:                                                           │
│  □ Qu'est-ce que Synapse Link ?                                         │
│    → HTAP: auto-sync to analytical store for Spark/SQL                │
│  □ Avantage ?                                                           │
│    → No ETL, no impact on OLTP, near real-time                       │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Ressources

| Ressource | Lien |
|-----------|------|
| Documentation | [docs.microsoft.com/azure/cosmos-db](https://docs.microsoft.com/azure/cosmos-db/) |
| Capacity Calculator | [cosmos.azure.com/capacitycalculator](https://cosmos.azure.com/capacitycalculator/) |
| Data Modeling | [docs.microsoft.com/azure/cosmos-db/modeling-data](https://docs.microsoft.com/azure/cosmos-db/modeling-data) |
| Partition Key | [docs.microsoft.com/azure/cosmos-db/partitioning-overview](https://docs.microsoft.com/azure/cosmos-db/partitioning-overview) |

---

<div align="center">

**Cosmos DB = Global + Fast + Multi-model = Planet-scale database 🌍**

</div>