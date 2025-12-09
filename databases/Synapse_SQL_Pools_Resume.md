# 📊 Synapse SQL Pools - Guide Complet

> **Data Warehouse et Query Engine dans Azure Synapse Analytics**

[![Azure](https://img.shields.io/badge/Azure-Synapse%20SQL-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/services/synapse-analytics/)

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Dedicated SQL Pool](#-dedicated-sql-pool)
- [Serverless SQL Pool](#-serverless-sql-pool)
- [Comparaison Dedicated vs Serverless](#-comparaison-dedicated-vs-serverless)
- [Architecture Dedicated Pool](#-architecture-dedicated-pool)
- [Distribution des Données](#-distribution-des-données)
- [Types de Tables](#-types-de-tables)
- [Indexation](#-indexation)
- [Partitionnement](#-partitionnement)
- [Serverless: OPENROWSET et External Tables](#-serverless-openrowset-et-external-tables)
- [Performance](#-performance)
- [Sécurité](#-sécurité)
- [Monitoring](#-monitoring)
- [Bonnes Pratiques](#-bonnes-pratiques)
- [Checklist Entretien](#-checklist-entretien)

---

## 🎯 Vue d'ensemble

### Synapse SQL dans l'Écosystème

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE SYNAPSE ANALYTICS                               │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                    SYNAPSE STUDIO                                  │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐         │
│  │  SYNAPSE SQL    │  │  APACHE SPARK   │  │   PIPELINES     │         │
│  │                 │  │     POOLS       │  │                 │         │
│  │  ┌───────────┐  │  │                 │  │   Data          │         │
│  │  │ Dedicated │  │  │   Big Data      │  │   Integration   │         │
│  │  │ SQL Pool  │  │  │   Processing    │  │   & ETL         │         │
│  │  │           │  │  │                 │  │                 │         │
│  │  │   MPP     │  │  └─────────────────┘  └─────────────────┘         │
│  │  │   DWH     │  │                                                   │
│  │  └───────────┘  │                                                   │
│  │                 │  ┌─────────────────────────────────────────────┐  │
│  │  ┌───────────┐  │  │                                             │  │
│  │  │ Serverless│  │  │         AZURE DATA LAKE STORAGE GEN2        │  │
│  │  │ SQL Pool  │  │  │              (Primary Storage)               │  │
│  │  │           │  │  │                                             │  │
│  │  │  Query    │  │  └─────────────────────────────────────────────┘  │
│  │  │  Engine   │  │                                                   │
│  │  └───────────┘  │                                                   │
│  │                 │                                                   │
│  └─────────────────┘                                                   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Deux Modèles SQL

| Aspect | Dedicated SQL Pool | Serverless SQL Pool |
|--------|-------------------|---------------------|
| **Type** | MPP Data Warehouse | Query Engine |
| **Données** | Tables dans le pool | Data Lake (ADLS) |
| **Provisioning** | DWU (compute units) | On-demand |
| **Pricing** | Hourly (DWU) | Per TB scanned |
| **Use Case** | Enterprise DWH | Ad-hoc exploration |
| **Performance** | Predictable, fast | Variable |

---

## 🏢 Dedicated SQL Pool

### Qu'est-ce que le Dedicated SQL Pool ?

Le Dedicated SQL Pool est un **Data Warehouse MPP (Massively Parallel Processing)** pour les workloads analytiques d'entreprise.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    DEDICATED SQL POOL                                    │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  KEY CHARACTERISTICS:                                                   │
│  ────────────────────                                                   │
│  ├── MPP Architecture (60 distributions)                               │
│  ├── Pre-provisioned compute (DWU)                                    │
│  ├── Data loaded into pool tables                                      │
│  ├── Columnar storage (columnstore indexes)                           │
│  ├── Workload management                                               │
│  └── Based on SQL Server engine                                        │
│                                                                         │
│  DATA WAREHOUSE UNITS (DWU):                                           │
│  ──────────────────────────                                            │
│                                                                         │
│  DWU100c ─── DWU500c ─── DWU1000c ─── DWU6000c ─── DWU30000c          │
│     │           │           │            │             │               │
│    Low       Medium      Medium       High         Maximum             │
│   Scale      Scale       Scale       Scale         Scale              │
│                                                                         │
│  - More DWU = More compute nodes                                       │
│  - More DWU = Higher concurrency                                       │
│  - More DWU = Faster queries                                           │
│                                                                         │
│  USE CASES:                                                             │
│  ──────────                                                             │
│  ├── Enterprise Data Warehouse                                         │
│  ├── BI reporting (Power BI, Tableau)                                 │
│  ├── Complex analytical queries                                        │
│  ├── Data marts                                                        │
│  └── Predictable performance requirements                              │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Créer un Dedicated Pool

```sql
-- Via T-SQL
CREATE DATABASE myDWH
(
    EDITION = 'DataWarehouse',
    SERVICE_OBJECTIVE = 'DW1000c',
    MAXSIZE = 10 TB
);
```

```bash
# Via Azure CLI
az synapse sql pool create \
    --name mydedicatedpool \
    --workspace-name mysynapseworkspace \
    --resource-group rg-analytics \
    --performance-level DW1000c
```

---

## ☁️ Serverless SQL Pool

### Qu'est-ce que le Serverless SQL Pool ?

Le Serverless SQL Pool est un **query engine** qui exécute des requêtes directement sur les données du Data Lake sans les charger.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    SERVERLESS SQL POOL                                   │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  KEY CHARACTERISTICS:                                                   │
│  ────────────────────                                                   │
│  ├── Query data in-place (no loading)                                 │
│  ├── On-demand compute (auto-scale)                                   │
│  ├── Pay per TB processed                                              │
│  ├── Supports Parquet, CSV, JSON, Delta                               │
│  ├── T-SQL compatible                                                  │
│  └── Built-in to every Synapse workspace                              │
│                                                                         │
│  HOW IT WORKS:                                                          │
│  ─────────────                                                          │
│                                                                         │
│  ┌─────────────────┐          ┌─────────────────┐                      │
│  │   SQL Query     │          │   Data Lake     │                      │
│  │                 │          │   (ADLS Gen2)   │                      │
│  │ SELECT *        │          │                 │                      │
│  │ FROM OPENROWSET │─────────▶│ ┌─────────────┐ │                      │
│  │ (...)           │          │ │ Parquet     │ │                      │
│  │                 │          │ │ CSV         │ │                      │
│  └─────────────────┘          │ │ JSON        │ │                      │
│           │                   │ │ Delta       │ │                      │
│           │                   │ └─────────────┘ │                      │
│           │                   └─────────────────┘                      │
│           ▼                                                            │
│  ┌─────────────────┐                                                   │
│  │ Query Result    │  ◄── No data movement, query in-place            │
│  │ (returned to    │                                                   │
│  │  client)        │                                                   │
│  └─────────────────┘                                                   │
│                                                                         │
│  PRICING:                                                               │
│  ────────                                                               │
│  ~$5 per TB of data processed (scanned)                               │
│  Minimum charge: 10 MB per query                                       │
│                                                                         │
│  USE CASES:                                                             │
│  ──────────                                                             │
│  ├── Data exploration and discovery                                    │
│  ├── Ad-hoc queries on Data Lake                                      │
│  ├── Logical Data Warehouse                                            │
│  ├── Data transformation (CETAS)                                       │
│  └── Power BI DirectQuery on lake                                     │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Serverless est Toujours Disponible

```
Le Serverless SQL Pool est:
- Créé automatiquement avec chaque workspace
- Nommé "Built-in"
- Toujours actif (pas de provisioning)
- Gratuit si pas de queries
```

---

## ⚖️ Comparaison Dedicated vs Serverless

### Tableau Comparatif Détaillé

| Aspect | Dedicated SQL Pool | Serverless SQL Pool |
|--------|-------------------|---------------------|
| **Provisioning** | Manual (DWU) | Automatic |
| **Data Location** | Dans le pool (tables) | Data Lake (external) |
| **Data Loading** | Required (COPY, PolyBase) | Not needed |
| **Storage** | Pool storage | ADLS Gen2 |
| **Formats** | Tables internes | Parquet, CSV, JSON, Delta |
| **Performance** | Predictable, optimized | Variable |
| **Concurrency** | Limited by DWU | High |
| **Query Latency** | Fast (warm data) | Variable (cold data) |
| **Cost Model** | $/hour (DWU) | $/TB scanned |
| **Pause/Resume** | Yes | N/A (always on) |
| **Indexes** | Columnstore, rowstore | N/A |
| **Statistics** | Yes (manual/auto) | Yes (auto-created) |
| **Workload Mgmt** | Yes | Limited |

### Decision Matrix

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    WHEN TO USE WHICH                                     │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  USE DEDICATED SQL POOL FOR:                                           │
│  ───────────────────────────                                           │
│  ✅ Enterprise Data Warehouse                                          │
│  ✅ Predictable query performance                                       │
│  ✅ Complex queries with many joins                                    │
│  ✅ High-concurrency BI reporting                                      │
│  ✅ Data that's queried frequently                                     │
│  ✅ Need for workload management                                       │
│  ✅ Sub-second query response                                          │
│                                                                         │
│  USE SERVERLESS SQL POOL FOR:                                          │
│  ─────────────────────────────                                         │
│  ✅ Data exploration / discovery                                       │
│  ✅ Ad-hoc queries                                                     │
│  ✅ Logical Data Warehouse                                             │
│  ✅ Data in Data Lake (no loading)                                     │
│  ✅ Variable / sporadic workloads                                      │
│  ✅ Cost-sensitive scenarios                                           │
│  ✅ Data transformation (CETAS)                                        │
│  ✅ External data federation                                           │
│                                                                         │
│  COMMON PATTERN: Use Both Together                                     │
│  ────────────────────────────────                                      │
│                                                                         │
│  ┌──────────┐      ┌──────────┐      ┌──────────┐                     │
│  │ Raw Data │ ──▶  │Serverless│ ──▶  │Dedicated │                     │
│  │ in Lake  │      │Transform │      │  DWH     │                     │
│  │          │      │ (CETAS)  │      │(Serving) │                     │
│  └──────────┘      └──────────┘      └──────────┘                     │
│                                                                         │
│  - Serverless for exploration & transformation                         │
│  - Dedicated for optimized serving layer                              │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🏗️ Architecture Dedicated Pool

### MPP Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    MPP ARCHITECTURE                                      │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│                      ┌─────────────────┐                               │
│                      │   CONTROL NODE  │                               │
│                      │                 │                               │
│                      │  - Query parser │                               │
│                      │  - Optimizer    │                               │
│                      │  - Coordinator  │                               │
│                      └────────┬────────┘                               │
│                               │                                        │
│              ┌────────────────┼────────────────┐                       │
│              │                │                │                       │
│              ▼                ▼                ▼                       │
│  ┌───────────────┐ ┌───────────────┐ ┌───────────────┐                │
│  │ COMPUTE NODE 1│ │ COMPUTE NODE 2│ │ COMPUTE NODE N│                │
│  │               │ │               │ │               │                │
│  │ ┌───────────┐ │ │ ┌───────────┐ │ │ ┌───────────┐ │                │
│  │ │ Dist 1-10 │ │ │ │Dist 11-20 │ │ │ │Dist 51-60 │ │                │
│  │ └───────────┘ │ │ └───────────┘ │ │ └───────────┘ │                │
│  │               │ │               │ │               │                │
│  └───────────────┘ └───────────────┘ └───────────────┘                │
│         │                 │                 │                          │
│         └─────────────────┼─────────────────┘                          │
│                           │                                            │
│                           ▼                                            │
│              ┌─────────────────────────┐                               │
│              │     AZURE STORAGE       │                               │
│              │   (60 Distributions)    │                               │
│              │                         │                               │
│              │ D1  D2  D3 ... D58 D59 D60                             │
│              └─────────────────────────┘                               │
│                                                                         │
│  KEY POINTS:                                                            │
│  - 60 distributions (fixed)                                            │
│  - Compute nodes vary by DWU level                                     │
│  - Data stored in Azure Storage                                        │
│  - Compute and storage separated                                       │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### DWU to Compute Nodes Mapping

| DWU | Compute Nodes | Distributions per Node |
|-----|---------------|------------------------|
| DW100c | 1 | 60 |
| DW200c | 1 | 60 |
| DW500c | 1 | 60 |
| DW1000c | 2 | 30 |
| DW1500c | 3 | 20 |
| DW2000c | 4 | 15 |
| DW3000c | 6 | 10 |
| DW6000c | 12 | 5 |
| DW30000c | 60 | 1 |

---

## 📊 Distribution des Données

### Types de Distribution

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    DISTRIBUTION TYPES                                    │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  1. HASH DISTRIBUTION                                                   │
│  ────────────────────                                                   │
│                                                                         │
│  CREATE TABLE Sales                                                     │
│  WITH (DISTRIBUTION = HASH(ProductKey))                                │
│                                                                         │
│  ┌─────┐ Hash(ProductKey) ┌─────┬─────┬─────┬─────┐                   │
│  │Row 1│ ───────────────▶ │ D1  │ D15 │ D30 │ D45 │                   │
│  │Row 2│                  │     │     │     │     │                   │
│  │Row 3│   Deterministic  │ xxx │ xxx │ xxx │ xxx │                   │
│  │...  │   placement      │ xxx │     │ xxx │     │                   │
│  └─────┘                  └─────┴─────┴─────┴─────┘                   │
│                                                                         │
│  ✅ Best for: Large fact tables (>60M rows)                            │
│  ✅ Choose column: High cardinality, used in JOINs                     │
│  ✅ Enables collocated joins (same hash key)                           │
│  ❌ Avoid: Skewed data, frequently updated column                      │
│                                                                         │
│  ═══════════════════════════════════════════════════════════════════   │
│                                                                         │
│  2. ROUND-ROBIN DISTRIBUTION (Default)                                 │
│  ─────────────────────────────────────                                 │
│                                                                         │
│  CREATE TABLE Staging                                                   │
│  WITH (DISTRIBUTION = ROUND_ROBIN)                                     │
│                                                                         │
│  ┌─────┐                  ┌─────┬─────┬─────┬─────┐                   │
│  │Row 1│ ────────────────▶│ D1  │ D2  │ D3  │ D4  │                   │
│  │Row 2│   Sequential     │     │     │     │     │                   │
│  │Row 3│   distribution   │Row1 │Row2 │Row3 │Row4 │                   │
│  │Row 4│                  │Row5 │Row6 │Row7 │Row8 │                   │
│  └─────┘                  └─────┴─────┴─────┴─────┘                   │
│                                                                         │
│  ✅ Best for: Staging tables, fast loads                               │
│  ✅ Even distribution guaranteed                                       │
│  ❌ Causes data movement in JOINs                                      │
│                                                                         │
│  ═══════════════════════════════════════════════════════════════════   │
│                                                                         │
│  3. REPLICATED DISTRIBUTION                                            │
│  ──────────────────────────                                            │
│                                                                         │
│  CREATE TABLE DimProduct                                                │
│  WITH (DISTRIBUTION = REPLICATE)                                       │
│                                                                         │
│  ┌─────┐                  ┌─────┬─────┬─────┬─────┐                   │
│  │Table│ ────────────────▶│ D1  │ D2  │... │ D60 │                   │
│  │     │   Full copy      │     │     │     │     │                   │
│  │     │   on each node   │Full │Full │Full │Full │                   │
│  │     │                  │Copy │Copy │Copy │Copy │                   │
│  └─────┘                  └─────┴─────┴─────┴─────┘                   │
│                                                                         │
│  ✅ Best for: Small dimension tables (<2GB after compression)         │
│  ✅ Eliminates data movement for joins                                 │
│  ❌ Extra storage, slower updates                                      │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Choisir la Distribution

| Table Type | Size | Distribution | Reason |
|------------|------|--------------|--------|
| **Large Fact** | >2GB | HASH | Performance, collocated joins |
| **Small Dimension** | <2GB | REPLICATE | No data movement |
| **Staging** | Any | ROUND_ROBIN | Fast loading |
| **Unknown** | Any | ROUND_ROBIN | Default, can change later |

### Hash Distribution Key Selection

```sql
-- Good hash key: High cardinality, used in JOINs
CREATE TABLE FactSales
WITH (
    DISTRIBUTION = HASH(CustomerKey),
    CLUSTERED COLUMNSTORE INDEX
)
AS SELECT * FROM staging.Sales;

-- Check distribution skew
SELECT 
    distribution_id,
    COUNT(*) as row_count
FROM sys.pdw_distributions d
JOIN sys.pdw_table_mappings tm ON d.distribution_id = tm.distribution_id
JOIN sys.tables t ON tm.object_id = t.object_id
WHERE t.name = 'FactSales'
GROUP BY distribution_id
ORDER BY row_count DESC;
```

---

## 📋 Types de Tables

### Table Types in Dedicated Pool

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    TABLE TYPES                                           │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  PERMANENT TABLES                                                       │
│  ────────────────                                                       │
│  ├── Regular tables (persistent)                                       │
│  ├── Support all distribution types                                    │
│  └── Support all index types                                           │
│                                                                         │
│  TEMPORARY TABLES                                                       │
│  ────────────────                                                       │
│  ├── Session-scoped (#table)                                          │
│  ├── Automatically dropped at session end                             │
│  ├── Faster than permanent for intermediate results                   │
│  └── ROUND_ROBIN distribution only                                    │
│                                                                         │
│  CREATE TABLE #temp_results                                            │
│  WITH (DISTRIBUTION = ROUND_ROBIN)                                     │
│  AS SELECT * FROM staging;                                             │
│                                                                         │
│  EXTERNAL TABLES                                                        │
│  ───────────────                                                        │
│  ├── Schema on data in external storage                               │
│  ├── Polybase (ADLS, Blob, HDFS)                                      │
│  ├── Read-only (no DML)                                               │
│  └── Good for data virtualization                                     │
│                                                                         │
│  CREATE EXTERNAL TABLE ext_sales                                       │
│  WITH (                                                                 │
│      LOCATION = '/raw/sales/',                                         │
│      DATA_SOURCE = my_adls,                                            │
│      FILE_FORMAT = parquet_format                                      │
│  );                                                                     │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### CTAS (Create Table As Select)

```sql
-- Most common pattern for table creation
CREATE TABLE dbo.FactSales
WITH (
    DISTRIBUTION = HASH(ProductKey),
    CLUSTERED COLUMNSTORE INDEX,
    PARTITION (OrderDateKey RANGE RIGHT FOR VALUES 
        (20230101, 20230401, 20230701, 20231001))
)
AS
SELECT 
    ProductKey,
    CustomerKey,
    OrderDateKey,
    SalesAmount
FROM staging.Sales;
```

---

## 📇 Indexation

### Types d'Index

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    INDEX TYPES                                           │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  CLUSTERED COLUMNSTORE INDEX (CCI) - Default, Recommended              │
│  ────────────────────────────────────────────────────────              │
│                                                                         │
│  ┌─────────────────────────────────────────────────┐                   │
│  │  Column 1  │  Column 2  │  Column 3  │  ...     │                   │
│  ├────────────┼────────────┼────────────┼──────────┤                   │
│  │████████████│▓▓▓▓▓▓▓▓▓▓▓▓│░░░░░░░░░░░░│          │                   │
│  │████████████│▓▓▓▓▓▓▓▓▓▓▓▓│░░░░░░░░░░░░│ Segment  │                   │
│  │████████████│▓▓▓▓▓▓▓▓▓▓▓▓│░░░░░░░░░░░░│ (~1M rows)│                  │
│  ├────────────┼────────────┼────────────┼──────────┤                   │
│  │████████████│▓▓▓▓▓▓▓▓▓▓▓▓│░░░░░░░░░░░░│          │                   │
│  │████████████│▓▓▓▓▓▓▓▓▓▓▓▓│░░░░░░░░░░░░│ Segment  │                   │
│  └─────────────────────────────────────────────────┘                   │
│                                                                         │
│  ✅ Best compression (10x-100x)                                        │
│  ✅ Best for analytical queries (aggregations, scans)                  │
│  ✅ Batch mode execution                                               │
│  ❌ Not ideal for single row lookups                                   │
│                                                                         │
│  Syntax:                                                                │
│  CREATE TABLE ... WITH (CLUSTERED COLUMNSTORE INDEX)                   │
│                                                                         │
│  ═══════════════════════════════════════════════════════════════════   │
│                                                                         │
│  CLUSTERED INDEX (Rowstore)                                            │
│  ──────────────────────────                                            │
│                                                                         │
│  ✅ Good for: Point lookups, small result sets                        │
│  ✅ Use for: Staging tables with frequent single-row ops              │
│                                                                         │
│  CREATE TABLE ... WITH (CLUSTERED INDEX (id))                          │
│                                                                         │
│  ═══════════════════════════════════════════════════════════════════   │
│                                                                         │
│  HEAP (No index)                                                        │
│  ───────────────                                                        │
│                                                                         │
│  ✅ Fastest for loading                                                │
│  ❌ Slowest for queries                                                │
│  Use: Temporary staging only                                           │
│                                                                         │
│  CREATE TABLE ... WITH (HEAP)                                          │
│                                                                         │
│  ═══════════════════════════════════════════════════════════════════   │
│                                                                         │
│  NONCLUSTERED INDEX                                                     │
│  ──────────────────                                                     │
│                                                                         │
│  Can add on top of CCI or Heap                                         │
│  Use sparingly - maintenance overhead                                  │
│                                                                         │
│  CREATE NONCLUSTERED INDEX ix_customer                                 │
│  ON FactSales(CustomerKey);                                            │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Index Selection Guide

| Scenario | Recommended Index |
|----------|-------------------|
| Analytical workload (default) | Clustered Columnstore |
| Staging/loading tables | Heap or Clustered Columnstore |
| Frequent single-row lookups | Clustered Index (rowstore) |
| Small lookup tables | Clustered Index |
| Secondary access patterns | Nonclustered Index |

---

## 📆 Partitionnement

### Table Partitioning

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    TABLE PARTITIONING                                    │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  Partitioning = Horizontal division of table by column value           │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                      FACT_SALES TABLE                            │   │
│  ├─────────────────────────────────────────────────────────────────┤   │
│  │                                                                  │   │
│  │  ┌───────────┐ ┌───────────┐ ┌───────────┐ ┌───────────┐       │   │
│  │  │Partition 1│ │Partition 2│ │Partition 3│ │Partition 4│       │   │
│  │  │  Q1 2024  │ │  Q2 2024  │ │  Q3 2024  │ │  Q4 2024  │       │   │
│  │  │           │ │           │ │           │ │           │       │   │
│  │  │ Jan-Mar   │ │ Apr-Jun   │ │ Jul-Sep   │ │ Oct-Dec   │       │   │
│  │  │           │ │           │ │           │ │           │       │   │
│  │  └───────────┘ └───────────┘ └───────────┘ └───────────┘       │   │
│  │       ×60          ×60          ×60          ×60               │   │
│  │  distributions distributions distributions distributions        │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  Total segments = Partitions × 60 distributions                        │
│  Example: 4 partitions × 60 = 240 segments                            │
│                                                                         │
│  BENEFITS:                                                              │
│  ─────────                                                              │
│  ├── Partition elimination (query only relevant partitions)           │
│  ├── Efficient data management (archive old partitions)               │
│  ├── Partition switching (fast load/unload)                           │
│  └── Maintenance isolation                                             │
│                                                                         │
│  RECOMMENDATION:                                                        │
│  ───────────────                                                        │
│  - Each partition should have 1M+ rows per distribution               │
│  - That means 60M+ rows per partition                                 │
│  - Don't over-partition (too many small segments)                     │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Partition Syntax

```sql
-- Create partitioned table
CREATE TABLE dbo.FactSales
WITH (
    DISTRIBUTION = HASH(ProductKey),
    CLUSTERED COLUMNSTORE INDEX,
    PARTITION (
        OrderDateKey RANGE RIGHT FOR VALUES (
            20230101, 20230201, 20230301, 20230401,
            20230501, 20230601, 20230701, 20230801,
            20230901, 20231001, 20231101, 20231201
        )
    )
)
AS SELECT * FROM staging.Sales;

-- Partition switching (fast load)
ALTER TABLE staging.Sales_202312
SWITCH TO dbo.FactSales PARTITION 12;

-- View partition info
SELECT 
    partition_number,
    rows
FROM sys.partitions
WHERE object_id = OBJECT_ID('dbo.FactSales');
```

---

## 🔍 Serverless: OPENROWSET et External Tables

### OPENROWSET - Requêtes Ad-hoc

```sql
-- Query Parquet files directly
SELECT TOP 100 *
FROM OPENROWSET(
    BULK 'https://storage.dfs.core.windows.net/datalake/raw/sales/*.parquet',
    FORMAT = 'PARQUET'
) AS sales;

-- With explicit schema
SELECT 
    ProductKey,
    SalesAmount,
    OrderDate
FROM OPENROWSET(
    BULK 'https://storage.dfs.core.windows.net/datalake/raw/sales/',
    FORMAT = 'PARQUET'
) WITH (
    ProductKey INT,
    SalesAmount DECIMAL(10,2),
    OrderDate DATE
) AS sales
WHERE OrderDate >= '2024-01-01';

-- Query CSV
SELECT *
FROM OPENROWSET(
    BULK 'https://storage.dfs.core.windows.net/datalake/raw/customers.csv',
    FORMAT = 'CSV',
    PARSER_VERSION = '2.0',
    HEADER_ROW = TRUE,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
) AS customers;

-- Query Delta Lake
SELECT *
FROM OPENROWSET(
    BULK 'https://storage.dfs.core.windows.net/datalake/delta/products/',
    FORMAT = 'DELTA'
) AS products;

-- Query JSON (line-delimited)
SELECT 
    JSON_VALUE(doc, '$.id') AS id,
    JSON_VALUE(doc, '$.name') AS name
FROM OPENROWSET(
    BULK 'https://storage.dfs.core.windows.net/datalake/raw/events/*.json',
    FORMAT = 'CSV',
    FIELDTERMINATOR = '0x0b',
    FIELDQUOTE = '0x0b',
    ROWTERMINATOR = '0x0a'
) WITH (doc NVARCHAR(MAX)) AS events;
```

### External Tables - Requêtes Persistantes

```sql
-- Step 1: Create credentials
CREATE DATABASE SCOPED CREDENTIAL adls_credential
WITH IDENTITY = 'Managed Identity';

-- Step 2: Create external data source
CREATE EXTERNAL DATA SOURCE datalake
WITH (
    LOCATION = 'https://storage.dfs.core.windows.net/datalake',
    CREDENTIAL = adls_credential
);

-- Step 3: Create external file format
CREATE EXTERNAL FILE FORMAT parquet_format
WITH (
    FORMAT_TYPE = PARQUET,
    DATA_COMPRESSION = 'org.apache.hadoop.io.compress.SnappyCodec'
);

-- Step 4: Create external table
CREATE EXTERNAL TABLE ext_sales (
    ProductKey INT,
    CustomerKey INT,
    SalesAmount DECIMAL(10,2),
    OrderDate DATE
)
WITH (
    LOCATION = '/curated/sales/',
    DATA_SOURCE = datalake,
    FILE_FORMAT = parquet_format
);

-- Query like regular table
SELECT 
    ProductKey,
    SUM(SalesAmount) as TotalSales
FROM ext_sales
WHERE OrderDate >= '2024-01-01'
GROUP BY ProductKey;
```

### CETAS - Create External Table As Select

```sql
-- Transform and persist results
CREATE EXTERNAL TABLE curated.sales_summary
WITH (
    LOCATION = '/curated/sales_summary/',
    DATA_SOURCE = datalake,
    FILE_FORMAT = parquet_format
)
AS
SELECT 
    ProductKey,
    YEAR(OrderDate) AS Year,
    MONTH(OrderDate) AS Month,
    SUM(SalesAmount) AS TotalSales,
    COUNT(*) AS OrderCount
FROM OPENROWSET(
    BULK 'https://storage.dfs.core.windows.net/datalake/raw/sales/*.parquet',
    FORMAT = 'PARQUET'
) AS sales
GROUP BY ProductKey, YEAR(OrderDate), MONTH(OrderDate);
```

---

## ⚡ Performance

### Dedicated Pool Optimization

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    DEDICATED POOL OPTIMIZATION                           │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  1. DISTRIBUTION                                                        │
│  ───────────────                                                        │
│  ├── Use HASH for large fact tables                                    │
│  ├── Use REPLICATE for small dimensions                               │
│  ├── Choose high-cardinality hash column                              │
│  └── Align hash keys for collocated joins                             │
│                                                                         │
│  2. INDEXES                                                             │
│  ──────────                                                             │
│  ├── Default to Clustered Columnstore                                 │
│  ├── Ensure segments have 1M+ rows                                    │
│  ├── Rebuild fragmented indexes                                       │
│  └── Minimize nonclustered indexes                                    │
│                                                                         │
│  3. STATISTICS                                                          │
│  ─────────────                                                          │
│  ├── Auto-create enabled by default                                   │
│  ├── Manually update after large loads                                │
│  ├── CREATE STATISTICS on join/filter columns                         │
│  └── UPDATE STATISTICS regularly                                      │
│                                                                         │
│  4. QUERY PATTERNS                                                      │
│  ────────────────                                                       │
│  ├── Avoid SELECT *                                                   │
│  ├── Use partition elimination                                        │
│  ├── Filter early in query                                            │
│  └── Use CTAS for complex transformations                             │
│                                                                         │
│  5. WORKLOAD MANAGEMENT                                                 │
│  ────────────────────────                                               │
│  ├── Use resource classes appropriately                               │
│  ├── Configure workload groups                                        │
│  └── Set importance levels                                            │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Serverless Pool Optimization

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    SERVERLESS POOL OPTIMIZATION                          │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  1. FILE FORMAT                                                         │
│  ──────────────                                                         │
│  ├── Use Parquet (columnar, compressed)                               │
│  ├── Avoid CSV for large datasets                                     │
│  ├── Use Snappy compression                                           │
│  └── Consider Delta Lake for ACID                                     │
│                                                                         │
│  2. FILE SIZE                                                           │
│  ────────────                                                           │
│  ├── Optimal: 100MB - 1GB per file                                   │
│  ├── Avoid many small files                                           │
│  └── Use folder partitioning                                          │
│                                                                         │
│  3. PARTITIONING                                                        │
│  ──────────────                                                         │
│  ├── Partition by date (year/month/day)                              │
│  ├── Use filepath() function to filter                               │
│  └── Reduces data scanned = lower cost                               │
│                                                                         │
│  4. SCHEMA                                                              │
│  ────────                                                               │
│  ├── Define explicit schema (WITH clause)                             │
│  ├── Select only needed columns                                       │
│  └── Use appropriate data types                                       │
│                                                                         │
│  5. STATISTICS                                                          │
│  ─────────────                                                          │
│  └── Create external table statistics                                 │
│      CREATE STATISTICS stat_date ON ext_sales(OrderDate)              │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Using filepath() for Partition Pruning

```sql
-- Files organized: /sales/year=2024/month=01/data.parquet
SELECT *
FROM OPENROWSET(
    BULK 'https://storage.dfs.core.windows.net/datalake/sales/year=*/month=*/*.parquet',
    FORMAT = 'PARQUET'
) WITH (
    ProductKey INT,
    SalesAmount DECIMAL(10,2)
) AS sales
WHERE 
    sales.filepath(1) = '2024'  -- year partition
    AND sales.filepath(2) = '12';  -- month partition
```

---

## 🔒 Sécurité

### Sécurité Commune

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    SQL POOL SECURITY                                     │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  AUTHENTICATION                                                         │
│  ──────────────                                                         │
│  ├── Azure AD (recommended)                                            │
│  ├── SQL Authentication                                                │
│  └── Managed Identity                                                  │
│                                                                         │
│  AUTHORIZATION                                                          │
│  ─────────────                                                          │
│  ├── Database roles (db_datareader, db_datawriter)                    │
│  ├── Custom roles                                                      │
│  ├── Schema-level permissions                                          │
│  └── Object-level permissions                                          │
│                                                                         │
│  NETWORK                                                                │
│  ───────                                                                │
│  ├── Private Endpoints                                                 │
│  ├── Managed Private Endpoints                                         │
│  ├── Firewall rules                                                    │
│  └── VNet integration                                                  │
│                                                                         │
│  DATA PROTECTION                                                        │
│  ───────────────                                                        │
│  ├── TDE (Transparent Data Encryption) - always on                    │
│  ├── Dynamic Data Masking                                             │
│  ├── Row-Level Security                                                │
│  └── Column-Level Encryption                                           │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Row-Level Security Example

```sql
-- Create security predicate function
CREATE FUNCTION dbo.fn_security_predicate(@region VARCHAR(50))
RETURNS TABLE
WITH SCHEMABINDING
AS
RETURN SELECT 1 AS result
WHERE @region = USER_NAME() 
   OR USER_NAME() = 'admin';

-- Create security policy
CREATE SECURITY POLICY dbo.SalesFilter
ADD FILTER PREDICATE dbo.fn_security_predicate(Region)
ON dbo.FactSales
WITH (STATE = ON);
```

---

## 📊 Monitoring

### DMVs Importantes

```sql
-- Active queries (Dedicated)
SELECT * FROM sys.dm_pdw_exec_requests
WHERE status = 'Running';

-- Query steps (distributed execution)
SELECT * FROM sys.dm_pdw_request_steps
WHERE request_id = 'QID12345'
ORDER BY step_index;

-- Data movement
SELECT * FROM sys.dm_pdw_dms_workers
WHERE request_id = 'QID12345';

-- Distribution skew
SELECT 
    distribution_id,
    SUM(rows) as total_rows
FROM sys.dm_pdw_nodes_db_partition_stats
WHERE object_id = OBJECT_ID('dbo.FactSales')
GROUP BY distribution_id
ORDER BY total_rows DESC;

-- Columnstore health
SELECT 
    i.name AS index_name,
    p.partition_number,
    SUM(rg.total_rows) AS total_rows,
    SUM(rg.deleted_rows) AS deleted_rows,
    COUNT(*) AS segment_count
FROM sys.column_store_row_groups rg
JOIN sys.indexes i ON rg.object_id = i.object_id
JOIN sys.partitions p ON rg.partition_number = p.partition_number
WHERE i.object_id = OBJECT_ID('dbo.FactSales')
GROUP BY i.name, p.partition_number;
```

### Log Analytics Integration

```kusto
// Failed queries
SynapseBuiltinSqlPool
| where Category == "SQLSecurityAuditEvents"
| where Statement contains "SELECT"
| where Status == "Failed"
| project TimeGenerated, Statement, ErrorNumber

// Query duration
SynapseSqlPoolExecRequests
| where TimeGenerated > ago(1d)
| summarize avg(TotalElapsedTimeMs), max(TotalElapsedTimeMs) by bin(TimeGenerated, 1h)
| render timechart
```

---

## ✅ Bonnes Pratiques

### Summary of Best Practices

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    BEST PRACTICES SUMMARY                                │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  DEDICATED POOL:                                                        │
│  ───────────────                                                        │
│  ├── Design                                                            │
│  │   ├── Use star schema                                              │
│  │   ├── Hash distribute large fact tables                            │
│  │   ├── Replicate small dimension tables                             │
│  │   └── Partition large tables by date                               │
│  │                                                                     │
│  ├── Loading                                                           │
│  │   ├── Use COPY command (fastest)                                   │
│  │   ├── Load in parallel                                             │
│  │   ├── Use staging tables                                           │
│  │   └── Update statistics after load                                 │
│  │                                                                     │
│  ├── Querying                                                          │
│  │   ├── Avoid SELECT *                                               │
│  │   ├── Use partition elimination                                    │
│  │   ├── Join on distribution key                                     │
│  │   └── Use result set caching                                       │
│  │                                                                     │
│  └── Management                                                        │
│      ├── Scale DWU for workload                                       │
│      ├── Pause when not in use                                        │
│      └── Monitor and tune regularly                                   │
│                                                                         │
│  SERVERLESS POOL:                                                       │
│  ────────────────                                                       │
│  ├── Use Parquet format                                               │
│  ├── Optimize file sizes (100MB-1GB)                                  │
│  ├── Partition data folders                                           │
│  ├── Use filepath() for partition pruning                             │
│  ├── Define explicit schema                                           │
│  ├── Select only needed columns                                       │
│  └── Create external tables for repeated queries                      │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📝 Checklist Entretien

```
┌─────────────────────────────────────────────────────────────────────────┐
│                 CHECKLIST ENTRETIEN SYNAPSE SQL                          │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  DEDICATED SQL POOL:                                                     │
│  □ Qu'est-ce que le Dedicated SQL Pool ?                                │
│    → MPP Data Warehouse, pre-provisioned, for enterprise analytics     │
│  □ Qu'est-ce qu'un DWU ?                                                │
│    → Data Warehouse Unit = compute capacity (100-30000)                │
│  □ Combien de distributions ?                                           │
│    → 60 (fixed), divided across compute nodes                          │
│                                                                          │
│  DISTRIBUTION:                                                           │
│  □ Types de distribution ?                                              │
│    → Hash, Round-robin, Replicate                                      │
│  □ Quand utiliser Hash ?                                                │
│    → Large fact tables (>60M rows), join column                        │
│  □ Quand utiliser Replicate ?                                           │
│    → Small dimension tables (<2GB)                                     │
│  □ Quand utiliser Round-robin ?                                         │
│    → Staging tables, unknown pattern                                   │
│                                                                          │
│  INDEXES:                                                                │
│  □ Index par défaut ?                                                   │
│    → Clustered Columnstore Index (CCI)                                 │
│  □ Avantages CCI ?                                                      │
│    → Compression (10-100x), batch execution, analytics optimized       │
│  □ Minimum rows per segment ?                                           │
│    → ~1 million rows                                                   │
│                                                                          │
│  SERVERLESS SQL POOL:                                                    │
│  □ Qu'est-ce que Serverless SQL ?                                       │
│    → On-demand query engine for Data Lake                              │
│  □ Comment les données sont stockées ?                                  │
│    → Dans ADLS Gen2 (external), not loaded                             │
│  □ Pricing model ?                                                      │
│    → Per TB scanned (~$5/TB)                                          │
│  □ OPENROWSET vs External Table ?                                       │
│    → OPENROWSET = ad-hoc, External = persistent schema                 │
│                                                                          │
│  OPTIMISATION:                                                           │
│  □ Optimiser Serverless ?                                               │
│    → Parquet, proper file sizes, partitioning, filepath()              │
│  □ Optimiser Dedicated ?                                                │
│    → Distribution, CCI, statistics, partition elimination              │
│  □ CETAS ?                                                              │
│    → Create External Table As Select - transform & persist             │
│                                                                          │
│  USE CASES:                                                              │
│  □ Quand Dedicated vs Serverless ?                                      │
│    → Dedicated = DWH, predictable perf; Serverless = ad-hoc, lake     │
│  □ Peuvent-ils fonctionner ensemble ?                                   │
│    → Oui! Serverless explore/transform, Dedicated serve                │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Ressources

| Ressource | Lien |
|-----------|------|
| Dedicated SQL Pool | [docs.microsoft.com/azure/synapse-analytics/sql-data-warehouse](https://docs.microsoft.com/azure/synapse-analytics/sql-data-warehouse/) |
| Serverless SQL | [docs.microsoft.com/azure/synapse-analytics/sql/on-demand-workspace-overview](https://docs.microsoft.com/azure/synapse-analytics/sql/on-demand-workspace-overview) |
| Best Practices | [docs.microsoft.com/azure/synapse-analytics/sql/best-practices-dedicated-sql-pool](https://docs.microsoft.com/azure/synapse-analytics/sql/best-practices-dedicated-sql-pool) |
| Performance Tuning | [docs.microsoft.com/azure/synapse-analytics/sql-data-warehouse/sql-data-warehouse-manage-monitor](https://docs.microsoft.com/azure/synapse-analytics/sql-data-warehouse/sql-data-warehouse-manage-monitor) |

---

<div align="center">

**Synapse SQL = Dedicated (DWH) + Serverless (Lake Query) = Complete Analytics 📊**

</div>