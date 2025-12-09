# 🏗️ Lambda Architecture sur Azure

> **Architecture Big Data combinant traitement batch et temps réel**

[![Azure](https://img.shields.io/badge/Azure-Architecture-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/solutions/architecture/)

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Principes Fondamentaux](#-principes-fondamentaux)
- [Les Trois Couches](#-les-trois-couches)
- [Implémentation Azure](#-implémentation-azure)
- [Batch Layer](#-batch-layer)
- [Speed Layer](#-speed-layer)
- [Serving Layer](#-serving-layer)
- [Patterns de Données](#-patterns-de-données)
- [Kappa Architecture](#-kappa-architecture-alternative)
- [Comparaison Lambda vs Kappa](#-comparaison-lambda-vs-kappa)
- [Cas d'Usage](#-cas-dusage)
- [Bonnes Pratiques](#-bonnes-pratiques)
- [Checklist Entretien](#-checklist-entretien)

---

## 🎯 Vue d'ensemble

### Qu'est-ce que la Lambda Architecture ?

La **Lambda Architecture** est un pattern de traitement de données massives qui combine le **traitement batch** (haute latence, haute précision) avec le **traitement temps réel** (faible latence, approximatif) pour fournir des vues complètes et à jour des données.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    LAMBDA ARCHITECTURE OVERVIEW                          │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│                         ┌─────────────────┐                            │
│                         │   DATA SOURCE   │                            │
│                         │  (All Data)     │                            │
│                         └────────┬────────┘                            │
│                                  │                                      │
│                    ┌─────────────┴─────────────┐                       │
│                    │                           │                       │
│                    ▼                           ▼                       │
│  ┌─────────────────────────────┐ ┌─────────────────────────────┐      │
│  │      BATCH LAYER            │ │      SPEED LAYER            │      │
│  │                             │ │                             │      │
│  │  ┌───────────────────────┐  │ │  ┌───────────────────────┐  │      │
│  │  │    Master Dataset     │  │ │  │   Real-time Views     │  │      │
│  │  │    (Immutable)        │  │ │  │   (Recent data only)  │  │      │
│  │  └───────────────────────┘  │ │  └───────────────────────┘  │      │
│  │              │              │ │              │              │      │
│  │              ▼              │ │              ▼              │      │
│  │  ┌───────────────────────┐  │ │  ┌───────────────────────┐  │      │
│  │  │    Batch Views        │  │ │  │   Incremental Views   │  │      │
│  │  │    (Precomputed)      │  │ │  │   (Low latency)       │  │      │
│  │  └───────────────────────┘  │ │  └───────────────────────┘  │      │
│  │                             │ │                             │      │
│  │  High latency (hours)       │ │  Low latency (seconds)      │      │
│  │  Complete & accurate        │ │  Approximate & recent       │      │
│  │                             │ │                             │      │
│  └──────────────┬──────────────┘ └──────────────┬──────────────┘      │
│                 │                               │                      │
│                 └───────────────┬───────────────┘                      │
│                                 │                                      │
│                                 ▼                                      │
│                  ┌─────────────────────────────┐                       │
│                  │      SERVING LAYER          │                       │
│                  │                             │                       │
│                  │   Batch Views + Real-time   │                       │
│                  │   = Complete Current View   │                       │
│                  │                             │                       │
│                  └─────────────────────────────┘                       │
│                                 │                                      │
│                                 ▼                                      │
│                  ┌─────────────────────────────┐                       │
│                  │         QUERIES             │                       │
│                  │   (Applications, BI, API)   │                       │
│                  └─────────────────────────────┘                       │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Origine et Motivation

La Lambda Architecture a été proposée par **Nathan Marz** (créateur d'Apache Storm) pour résoudre le problème de traiter efficacement des volumes massifs de données tout en fournissant des résultats à faible latence.

**Problème résolu :**
- Le batch processing seul = haute latence (heures)
- Le stream processing seul = difficile à corriger, approximatif
- Lambda = Best of both worlds

---

## 📐 Principes Fondamentaux

### Les 3 Principes Clés

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    LAMBDA PRINCIPLES                                     │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  1. IMMUTABILITY                                                        │
│  ───────────────                                                        │
│  - Data is never updated or deleted                                    │
│  - Only append new data                                                │
│  - Master dataset is the source of truth                               │
│  - Enables recomputation at any time                                   │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │  Traditional DB:   UPDATE users SET name='Bob' WHERE id=1       │   │
│  │  Lambda approach:  INSERT (id=1, name='Bob', timestamp=T2)      │   │
│  │                    Keep original: (id=1, name='Alice', ts=T1)   │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  2. RECOMPUTATION                                                       │
│  ────────────────                                                       │
│  - Batch layer can always recompute views from master dataset          │
│  - If bug in processing → fix code → recompute                        │
│  - Human fault-tolerance                                               │
│                                                                         │
│  3. QUERY = BATCH VIEW + REAL-TIME VIEW                                │
│  ──────────────────────────────────────                                │
│  - Batch view: Accurate but stale                                      │
│  - Real-time view: Fresh but approximate                               │
│  - Merge at query time for complete picture                           │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │  Final Result = BatchView(T-6h to now) + RealTimeView(now-6h)   │   │
│  │               = Complete historical + Recent changes            │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Formule Lambda

```
Query = λ(Batch View, Real-time View)

Where:
- Batch View = function(all historical data)
- Real-time View = function(recent data since last batch)
- λ = merge function
```

---

## 🧱 Les Trois Couches

### Architecture Détaillée

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    THREE LAYERS DETAIL                                   │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                      BATCH LAYER                                   │  │
│  │                                                                    │  │
│  │  Responsibilities:                                                 │  │
│  │  ├── Store immutable, append-only master dataset                  │  │
│  │  ├── Precompute batch views (aggregations, indexes)               │  │
│  │  └── Recompute everything periodically                            │  │
│  │                                                                    │  │
│  │  Characteristics:                                                  │  │
│  │  ├── High latency (hours to process)                              │  │
│  │  ├── High throughput                                              │  │
│  │  ├── Complete accuracy                                            │  │
│  │  └── Fault-tolerant (can always recompute)                        │  │
│  │                                                                    │  │
│  │  Azure: ADLS Gen2 + Databricks/Synapse Spark                      │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                      SPEED LAYER                                   │  │
│  │                                                                    │  │
│  │  Responsibilities:                                                 │  │
│  │  ├── Process only recent data (since last batch)                  │  │
│  │  ├── Provide low-latency, approximate views                       │  │
│  │  └── Compensate for batch layer latency                           │  │
│  │                                                                    │  │
│  │  Characteristics:                                                  │  │
│  │  ├── Low latency (seconds/minutes)                                │  │
│  │  ├── Incremental updates                                          │  │
│  │  ├── Possibly approximate                                         │  │
│  │  └── Data expires when batch catches up                          │  │
│  │                                                                    │  │
│  │  Azure: Event Hubs + Stream Analytics / Spark Streaming           │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                      SERVING LAYER                                 │  │
│  │                                                                    │  │
│  │  Responsibilities:                                                 │  │
│  │  ├── Store batch views for fast querying                          │  │
│  │  ├── Merge batch + real-time views                                │  │
│  │  └── Serve queries with low latency                               │  │
│  │                                                                    │  │
│  │  Characteristics:                                                  │  │
│  │  ├── Random read access                                           │  │
│  │  ├── Batch updates (from batch layer)                             │  │
│  │  ├── Incremental updates (from speed layer)                       │  │
│  │  └── Optimized for query patterns                                 │  │
│  │                                                                    │  │
│  │  Azure: Cosmos DB / Synapse SQL / Azure SQL                       │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## ☁️ Implémentation Azure

### Architecture Azure Complète

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    LAMBDA ARCHITECTURE ON AZURE                          │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  DATA SOURCES                                                           │
│  ────────────                                                           │
│  ┌─────────┐ ┌─────────┐ ┌─────────┐ ┌─────────┐                       │
│  │   IoT   │ │  Apps   │ │  Logs   │ │  APIs   │                       │
│  │ Devices │ │ Events  │ │ Streams │ │ Feeds   │                       │
│  └────┬────┘ └────┬────┘ └────┬────┘ └────┬────┘                       │
│       │          │          │          │                               │
│       └──────────┴──────────┴──────────┘                               │
│                         │                                               │
│                         ▼                                               │
│              ┌─────────────────────┐                                   │
│              │     EVENT HUBS      │                                   │
│              │   (Unified Ingest)  │                                   │
│              └──────────┬──────────┘                                   │
│                         │                                               │
│         ┌───────────────┴───────────────┐                              │
│         │                               │                              │
│         ▼                               ▼                              │
│  ┌─────────────────────┐     ┌─────────────────────┐                  │
│  │    BATCH LAYER      │     │    SPEED LAYER      │                  │
│  │                     │     │                     │                  │
│  │  ┌───────────────┐  │     │  ┌───────────────┐  │                  │
│  │  │  ADLS Gen2    │  │     │  │    STREAM     │  │                  │
│  │  │ Master Dataset│  │     │  │   ANALYTICS   │  │                  │
│  │  │ (Raw Zone)    │  │     │  │      or       │  │                  │
│  │  └───────┬───────┘  │     │  │    SPARK      │  │                  │
│  │          │          │     │  │  STREAMING    │  │                  │
│  │          ▼          │     │  └───────┬───────┘  │                  │
│  │  ┌───────────────┐  │     │          │          │                  │
│  │  │  DATABRICKS   │  │     │          │          │                  │
│  │  │      or       │  │     │          │          │                  │
│  │  │ SYNAPSE SPARK │  │     │          │          │                  │
│  │  │ (Batch Jobs)  │  │     │          │          │                  │
│  │  └───────┬───────┘  │     │          │          │                  │
│  │          │          │     │          │          │                  │
│  └──────────┼──────────┘     └──────────┼──────────┘                  │
│             │                           │                              │
│             │    ┌──────────────────────┘                              │
│             │    │                                                     │
│             ▼    ▼                                                     │
│  ┌─────────────────────────────────────────────────┐                  │
│  │              SERVING LAYER                       │                  │
│  │                                                  │                  │
│  │  ┌─────────────┐  ┌─────────────┐              │                  │
│  │  │  COSMOS DB  │  │ SYNAPSE SQL │              │                  │
│  │  │ (Real-time  │  │ (Batch      │              │                  │
│  │  │   Views)    │  │   Views)    │              │                  │
│  │  └──────┬──────┘  └──────┬──────┘              │                  │
│  │         │                │                      │                  │
│  │         └────────┬───────┘                      │                  │
│  │                  │                              │                  │
│  └──────────────────┼──────────────────────────────┘                  │
│                     │                                                  │
│                     ▼                                                  │
│          ┌─────────────────────┐                                      │
│          │     CONSUMERS       │                                      │
│          │  ┌─────┐ ┌─────┐   │                                      │
│          │  │Power│ │ API │   │                                      │
│          │  │ BI  │ │ App │   │                                      │
│          │  └─────┘ └─────┘   │                                      │
│          └─────────────────────┘                                      │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Services Azure par Couche

| Layer | Service Options | Purpose |
|-------|----------------|---------|
| **Ingestion** | Event Hubs, IoT Hub, Kafka | Unified data intake |
| **Batch Storage** | ADLS Gen2 | Master dataset (immutable) |
| **Batch Compute** | Databricks, Synapse Spark, HDInsight | Batch processing |
| **Speed Compute** | Stream Analytics, Spark Streaming, Functions | Real-time processing |
| **Serving (Batch)** | Synapse SQL, Azure SQL, Cosmos DB | Batch views |
| **Serving (RT)** | Cosmos DB, Redis Cache | Real-time views |
| **Orchestration** | Data Factory, Synapse Pipelines | Job scheduling |

---

## 📦 Batch Layer

### Implémentation avec Databricks

```python
# Batch Layer - Databricks Job (runs every 6 hours)
from pyspark.sql import SparkSession
from pyspark.sql.functions import *
from delta.tables import DeltaTable

# Configuration
spark = SparkSession.builder.appName("BatchLayer").getOrCreate()

# 1. Read Master Dataset (all historical data)
master_data = spark.read.format("delta").load(
    "abfss://raw@datalake.dfs.core.windows.net/events/"
)

# 2. Compute Batch Views (aggregations)
# Example: Daily sales aggregation
batch_view_daily_sales = master_data \
    .filter(col("event_type") == "purchase") \
    .groupBy(
        date_trunc("day", col("event_time")).alias("date"),
        col("product_id"),
        col("category")
    ) \
    .agg(
        count("*").alias("transaction_count"),
        sum("amount").alias("total_sales"),
        avg("amount").alias("avg_sale"),
        countDistinct("user_id").alias("unique_customers")
    )

# 3. Write Batch Views to Serving Layer
batch_view_daily_sales.write \
    .format("delta") \
    .mode("overwrite") \
    .option("overwriteSchema", "true") \
    .save("abfss://curated@datalake.dfs.core.windows.net/batch_views/daily_sales/")

# 4. Also write to Synapse for BI queries
batch_view_daily_sales.write \
    .format("com.databricks.spark.sqldw") \
    .option("url", synapse_jdbc_url) \
    .option("tempDir", "abfss://temp@datalake.dfs.core.windows.net/sqldw/") \
    .option("forwardSparkAzureStorageCredentials", "true") \
    .option("dbTable", "batch_views.daily_sales") \
    .mode("overwrite") \
    .save()

# 5. Record batch timestamp for speed layer coordination
spark.sql(f"""
    INSERT INTO batch_metadata.last_batch_time
    VALUES (current_timestamp(), 'daily_sales', 'completed')
""")
```

### Structure Master Dataset

```
ADLS Gen2 Structure (Master Dataset):
│
├── raw/
│   └── events/
│       ├── year=2024/
│       │   ├── month=01/
│       │   │   ├── day=01/
│       │   │   │   ├── hour=00/
│       │   │   │   │   └── events_00.parquet
│       │   │   │   ├── hour=01/
│       │   │   │   └── ...
│       │   │   ├── day=02/
│       │   │   └── ...
│       │   ├── month=02/
│       │   └── ...
│       └── _delta_log/  (Delta Lake metadata)
│
└── curated/
    └── batch_views/
        ├── daily_sales/
        ├── hourly_metrics/
        └── user_aggregates/
```

---

## ⚡ Speed Layer

### Implémentation avec Stream Analytics

```sql
-- Stream Analytics Query
-- Real-time aggregation for sales since last batch

-- Input: Event Hub with purchase events
-- Output: Cosmos DB real-time view

WITH RecentPurchases AS (
    SELECT
        System.Timestamp() AS window_end,
        product_id,
        category,
        COUNT(*) AS transaction_count,
        SUM(amount) AS total_sales,
        AVG(amount) AS avg_sale,
        COUNT(DISTINCT user_id) AS unique_customers
    FROM
        EventHubInput TIMESTAMP BY event_time
    WHERE
        event_type = 'purchase'
        AND event_time > (
            SELECT MAX(last_batch_time) 
            FROM BatchMetadataInput
        )
    GROUP BY
        product_id,
        category,
        TumblingWindow(minute, 5)
)

SELECT
    CONCAT(product_id, '_', FORMAT(window_end, 'yyyyMMddHHmm')) AS id,
    product_id,
    category,
    window_end,
    transaction_count,
    total_sales,
    avg_sale,
    unique_customers,
    'speed_layer' AS source
INTO
    CosmosDBOutput
FROM
    RecentPurchases
```

### Implémentation avec Spark Structured Streaming

```python
# Speed Layer - Spark Structured Streaming
from pyspark.sql import SparkSession
from pyspark.sql.functions import *

spark = SparkSession.builder \
    .appName("SpeedLayer") \
    .getOrCreate()

# Read from Event Hubs
eh_conf = {
    "eventhubs.connectionString": sc._jvm.org.apache.spark.eventhubs.EventHubsUtils.encrypt(connection_string),
    "eventhubs.consumerGroup": "speed-layer"
}

raw_stream = spark.readStream \
    .format("eventhubs") \
    .options(**eh_conf) \
    .load()

# Parse events
events = raw_stream \
    .select(from_json(col("body").cast("string"), event_schema).alias("event")) \
    .select("event.*") \
    .filter(col("event_type") == "purchase")

# Get last batch time
last_batch_time = spark.read \
    .format("delta") \
    .load("abfss://metadata@datalake.dfs.core.windows.net/batch_times/") \
    .select(max("batch_time")).collect()[0][0]

# Only process events after last batch
recent_events = events.filter(col("event_time") > last_batch_time)

# Aggregate in 5-minute windows
speed_view = recent_events \
    .withWatermark("event_time", "10 minutes") \
    .groupBy(
        window("event_time", "5 minutes"),
        "product_id",
        "category"
    ) \
    .agg(
        count("*").alias("transaction_count"),
        sum("amount").alias("total_sales"),
        avg("amount").alias("avg_sale"),
        approx_count_distinct("user_id").alias("unique_customers")
    )

# Write to Cosmos DB
speed_view.writeStream \
    .format("cosmos.oltp") \
    .option("spark.synapse.linkedService", "CosmosDB") \
    .option("spark.cosmos.container", "speed_views") \
    .option("spark.cosmos.write.strategy", "ItemOverwrite") \
    .option("checkpointLocation", "abfss://checkpoints@datalake.dfs.core.windows.net/speed_layer/") \
    .outputMode("update") \
    .start()
```

---

## 🍽️ Serving Layer

### Merge Logic (Query Time)

```python
# Serving Layer - Query Merging Batch + Speed Views
from azure.cosmos import CosmosClient
import pyodbc

def get_combined_view(product_id: str, date_range: tuple) -> dict:
    """
    Combine batch view (from Synapse) with speed view (from Cosmos DB)
    """
    
    # 1. Get Batch View from Synapse SQL
    conn = pyodbc.connect(synapse_connection_string)
    cursor = conn.cursor()
    
    batch_query = """
        SELECT 
            date,
            product_id,
            transaction_count,
            total_sales,
            avg_sale,
            unique_customers
        FROM batch_views.daily_sales
        WHERE product_id = ?
        AND date BETWEEN ? AND ?
    """
    
    cursor.execute(batch_query, (product_id, date_range[0], date_range[1]))
    batch_results = cursor.fetchall()
    
    # 2. Get Speed View from Cosmos DB (recent data only)
    cosmos_client = CosmosClient(cosmos_endpoint, cosmos_key)
    container = cosmos_client.get_database_client("analytics") \
                             .get_container_client("speed_views")
    
    # Query for data since last batch
    speed_query = """
        SELECT * FROM c 
        WHERE c.product_id = @product_id
        AND c.source = 'speed_layer'
    """
    
    speed_results = list(container.query_items(
        query=speed_query,
        parameters=[{"name": "@product_id", "value": product_id}]
    ))
    
    # 3. Merge Results
    combined = {
        "product_id": product_id,
        "batch_data": batch_results,  # Historical (up to last batch)
        "realtime_data": speed_results,  # Recent (since last batch)
        "total_transactions": sum(r.transaction_count for r in batch_results) + 
                             sum(r["transaction_count"] for r in speed_results),
        "total_sales": sum(r.total_sales for r in batch_results) + 
                      sum(r["total_sales"] for r in speed_results),
        "data_freshness": "real-time"
    }
    
    return combined
```

### API Layer (Azure Functions)

```python
# Azure Function - API endpoint
import azure.functions as func
import json

def main(req: func.HttpRequest) -> func.HttpResponse:
    product_id = req.params.get('product_id')
    start_date = req.params.get('start_date')
    end_date = req.params.get('end_date')
    
    # Get combined Lambda view
    result = get_combined_view(
        product_id=product_id,
        date_range=(start_date, end_date)
    )
    
    return func.HttpResponse(
        json.dumps(result),
        mimetype="application/json"
    )
```

---

## 🔄 Patterns de Données

### Data Flow Timeline

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    LAMBDA DATA FLOW TIMELINE                             │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  TIME ────────────────────────────────────────────────────────────►    │
│                                                                         │
│  T0        T1        T2        T3        T4        T5        T6        │
│  │         │         │         │         │         │         │         │
│  │◄───────────── Batch Job Runs ────────────────►│                    │
│  │         │         │         │         │         │         │         │
│  │  Events │ Events  │ Events  │ Events  │ Events  │ Events  │         │
│  │  arrive │ arrive  │ arrive  │ arrive  │ arrive  │ arrive  │         │
│  │         │         │         │         │         │         │         │
│  ▼         ▼         ▼         ▼         ▼         ▼         ▼         │
│                                                                         │
│  MASTER DATASET (ADLS):                                                │
│  ├─ T0: [e1, e2, e3...]                                               │
│  ├─ T1: [e1, e2, e3, e4, e5, e6...]                                  │
│  ├─ ...                                                                │
│  └─ T6: [e1, e2, ... e100, e101...]  (all events ever)               │
│                                                                         │
│  BATCH VIEW (Synapse):                                                 │
│  ├─ After T0 batch: aggregates(e1-e3)                                 │
│  └─ After T6 batch: aggregates(e1-e101)                               │
│                                                                         │
│  SPEED VIEW (Cosmos DB):                                               │
│  ├─ At T1: aggregates(e4-e6)     ← new since T0 batch                │
│  ├─ At T3: aggregates(e4-e50)    ← growing                           │
│  └─ At T6: CLEARED               ← batch caught up                    │
│                                                                         │
│  QUERY RESULT:                                                          │
│  ├─ At T3: BatchView(T0) + SpeedView(T0→T3)                          │
│  └─ At T6: BatchView(T6) + SpeedView(empty) = Just BatchView          │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Coordination Pattern

```python
# Coordination between Batch and Speed layers
class LambdaCoordinator:
    def __init__(self):
        self.batch_metadata_table = "batch_metadata.run_times"
    
    def get_last_batch_time(self, view_name: str) -> datetime:
        """Get the timestamp of last completed batch for a view"""
        result = spark.sql(f"""
            SELECT MAX(batch_end_time) as last_batch
            FROM {self.batch_metadata_table}
            WHERE view_name = '{view_name}'
            AND status = 'completed'
        """).collect()[0]["last_batch"]
        return result
    
    def record_batch_completion(self, view_name: str, batch_time: datetime):
        """Record when a batch job completes"""
        spark.sql(f"""
            INSERT INTO {self.batch_metadata_table}
            VALUES ('{view_name}', '{batch_time}', 'completed', current_timestamp())
        """)
    
    def cleanup_speed_layer(self, view_name: str, batch_time: datetime):
        """Remove speed layer data that batch has now covered"""
        # Delete from Cosmos DB where timestamp < batch_time
        container.delete_item(...)
```

---

## 🔀 Kappa Architecture (Alternative)

### Qu'est-ce que Kappa ?

La **Kappa Architecture** est une simplification de Lambda qui **élimine la couche batch** et traite tout via streaming.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    KAPPA ARCHITECTURE                                    │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│                         ┌─────────────────┐                            │
│                         │   DATA SOURCE   │                            │
│                         └────────┬────────┘                            │
│                                  │                                      │
│                                  ▼                                      │
│                    ┌─────────────────────────┐                         │
│                    │     STREAMING LAYER     │                         │
│                    │                         │                         │
│                    │  ┌───────────────────┐  │                         │
│                    │  │  Event Log        │  │                         │
│                    │  │  (Kafka/EH)       │  │                         │
│                    │  │  Immutable        │  │                         │
│                    │  │  Replayable       │  │                         │
│                    │  └─────────┬─────────┘  │                         │
│                    │            │            │                         │
│                    │            ▼            │                         │
│                    │  ┌───────────────────┐  │                         │
│                    │  │  Stream Processor │  │                         │
│                    │  │  (Spark/Flink)    │  │                         │
│                    │  └─────────┬─────────┘  │                         │
│                    │            │            │                         │
│                    └────────────┼────────────┘                         │
│                                 │                                      │
│                                 ▼                                      │
│                    ┌─────────────────────────┐                         │
│                    │     SERVING LAYER       │                         │
│                    │    (Single View)        │                         │
│                    └─────────────────────────┘                         │
│                                                                         │
│  KEY DIFFERENCE:                                                        │
│  - NO separate batch layer                                             │
│  - Reprocess by replaying the log                                      │
│  - Simpler architecture, single code path                              │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Kappa sur Azure

```
Azure Implementation:
│
├── Event Log: Event Hubs (avec rétention longue) ou Kafka
├── Stream Processor: Spark Structured Streaming ou Flink
├── Serving: Cosmos DB ou Synapse SQL
│
└── Reprocessing: Replay depuis Event Hubs avec nouveau consumer group
```

---

## ⚖️ Comparaison Lambda vs Kappa

### Tableau Comparatif

| Aspect | Lambda | Kappa |
|--------|--------|-------|
| **Complexité** | Higher (2 code paths) | Lower (1 code path) |
| **Maintenance** | More effort | Less effort |
| **Accuracy** | Batch = guaranteed | Depends on stream processing |
| **Reprocessing** | Batch job | Replay event log |
| **Latency** | Real-time + batch | Real-time only |
| **Storage** | Master dataset + views | Event log + views |
| **Cost** | Higher (2 systems) | Lower |
| **Use Case** | Complex, ML models | Simpler aggregations |

### Quand choisir quoi ?

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    DECISION GUIDE                                        │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  CHOOSE LAMBDA WHEN:                                                    │
│  ───────────────────                                                    │
│  ✅ Need guaranteed accuracy (financial, compliance)                   │
│  ✅ Complex transformations (ML model training)                        │
│  ✅ Historical reprocessing with different logic                       │
│  ✅ Batch optimizations matter (cost, performance)                     │
│  ✅ Stream processing is approximate by nature                         │
│                                                                         │
│  CHOOSE KAPPA WHEN:                                                     │
│  ──────────────────                                                     │
│  ✅ Stream processing can be made exactly-once                         │
│  ✅ Simpler aggregations (counts, sums)                                │
│  ✅ Want to minimize complexity                                        │
│  ✅ Event log retention is feasible                                    │
│  ✅ Reprocessing = replay with same logic                              │
│                                                                         │
│  MODERN TREND: Many use Delta Lake / Lakehouse                         │
│  ─────────────────────────────────────────────                         │
│  → Unified batch + streaming on same data                              │
│  → Best of both worlds                                                 │
│  → See Medallion Architecture                                          │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🎯 Cas d'Usage

### E-commerce Analytics

```
Use Case: Real-time sales dashboard + historical reporting

Batch Layer:
├── Daily sales aggregation
├── Customer segmentation (ML)
├── Product recommendations training
└── Runs every 6 hours

Speed Layer:
├── Live sales counter
├── Real-time trending products
├── Cart abandonment alerts
└── Sub-second latency

Serving:
├── Dashboard shows: Batch totals + real-time delta
├── "Sales today: $1.2M (as of 2h ago) + $50K (last 2h)"
└── Merges at query time
```

### IoT Sensor Analytics

```
Use Case: Equipment monitoring + predictive maintenance

Batch Layer:
├── Historical sensor aggregations
├── Anomaly detection model training
├── Equipment health scoring
└── Runs every 4 hours

Speed Layer:
├── Real-time threshold alerts
├── Live equipment status
├── Immediate anomaly detection
└── < 1 second latency

Serving:
├── Health dashboard (batch scores + live readings)
├── Alert system (speed layer)
└── Historical analysis (batch views)
```

---

## ✅ Bonnes Pratiques

### Design Guidelines

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    LAMBDA BEST PRACTICES                                 │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  MASTER DATASET                                                         │
│  ──────────────                                                         │
│  ├── Keep raw, immutable data                                          │
│  ├── Use append-only pattern                                           │
│  ├── Partition by time (year/month/day)                               │
│  ├── Use Delta Lake for ACID                                          │
│  └── Retain forever (or based on compliance)                          │
│                                                                         │
│  BATCH LAYER                                                            │
│  ───────────                                                            │
│  ├── Optimize for throughput, not latency                             │
│  ├── Use columnar formats (Parquet)                                   │
│  ├── Precompute all needed views                                      │
│  ├── Schedule based on data freshness needs                           │
│  └── Monitor job completion                                           │
│                                                                         │
│  SPEED LAYER                                                            │
│  ───────────                                                            │
│  ├── Keep it simple (less logic than batch)                           │
│  ├── Use approximations when acceptable                               │
│  ├── Set watermarks for late data                                     │
│  ├── Checkpoint frequently                                            │
│  └── Expire data when batch catches up                                │
│                                                                         │
│  COORDINATION                                                           │
│  ────────────                                                           │
│  ├── Track batch completion timestamps                                │
│  ├── Speed layer filters by last batch time                           │
│  ├── Automate speed layer cleanup                                     │
│  └── Handle batch failures gracefully                                 │
│                                                                         │
│  SERVING LAYER                                                          │
│  ─────────────                                                          │
│  ├── Optimize for read patterns                                       │
│  ├── Merge logic should be simple                                     │
│  ├── Cache when possible                                              │
│  └── Index appropriately                                              │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📝 Checklist Entretien

```
┌─────────────────────────────────────────────────────────────────────────┐
│                 CHECKLIST ENTRETIEN LAMBDA ARCHITECTURE                  │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  CONCEPTS:                                                               │
│  □ Qu'est-ce que Lambda Architecture ?                                  │
│    → Pattern combinant batch (accuracy) + speed (low latency)          │
│  □ Qui l'a inventée ?                                                   │
│    → Nathan Marz (créateur de Storm)                                   │
│  □ Les 3 couches ?                                                      │
│    → Batch Layer, Speed Layer, Serving Layer                           │
│                                                                          │
│  BATCH LAYER:                                                            │
│  □ Rôle ?                                                               │
│    → Master dataset + precompute batch views                           │
│  □ Caractéristiques ?                                                   │
│    → Immutable, append-only, high latency, accurate                    │
│  □ Azure services ?                                                     │
│    → ADLS Gen2 + Databricks/Synapse Spark                             │
│                                                                          │
│  SPEED LAYER:                                                            │
│  □ Rôle ?                                                               │
│    → Traiter données récentes, compenser latence batch                 │
│  □ Caractéristiques ?                                                   │
│    → Low latency, incremental, peut être approximate                   │
│  □ Azure services ?                                                     │
│    → Stream Analytics, Spark Streaming, Event Hubs                     │
│                                                                          │
│  SERVING LAYER:                                                          │
│  □ Rôle ?                                                               │
│    → Stocker views, merger batch+speed, servir queries                 │
│  □ Azure services ?                                                     │
│    → Cosmos DB, Synapse SQL, Azure SQL                                 │
│                                                                          │
│  KAPPA ARCHITECTURE:                                                     │
│  □ Différence avec Lambda ?                                             │
│    → Pas de batch layer, tout en streaming, replay pour reprocess      │
│  □ Quand choisir Kappa ?                                                │
│    → Stream exactly-once possible, simpler, moins de code             │
│  □ Quand choisir Lambda ?                                               │
│    → Need accuracy garantie, ML training, complex transforms          │
│                                                                          │
│  PRATIQUE:                                                               │
│  □ Comment coordonner batch et speed ?                                  │
│    → Track batch timestamps, speed filtre par last_batch_time          │
│  □ Comment merger les vues ?                                            │
│    → Query = BatchView(historical) + SpeedView(recent)                 │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Ressources

| Ressource | Lien |
|-----------|------|
| Nathan Marz - Original Post | [nathanmarz.com/blog/how-to-beat-the-cap-theorem.html](http://nathanmarz.com/blog/how-to-beat-the-cap-theorem.html) |
| Azure Architecture Patterns | [docs.microsoft.com/azure/architecture/data-guide/big-data](https://docs.microsoft.com/azure/architecture/data-guide/big-data/) |
| Big Data Book | "Big Data: Principles and best practices" by Nathan Marz |

---

<div align="center">

**Lambda Architecture = Batch (Accuracy) + Speed (Freshness) = Complete View 🏗️**

</div>