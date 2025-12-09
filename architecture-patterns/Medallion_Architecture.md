# 🏅 Medallion Architecture (Bronze/Silver/Gold)

> **Architecture Data Lakehouse moderne pour la qualité des données**

[![Azure](https://img.shields.io/badge/Azure-Lakehouse-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/solutions/data-lake/)

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Les Trois Couches](#-les-trois-couches)
- [Bronze Layer](#-bronze-layer-raw)
- [Silver Layer](#-silver-layer-cleansed)
- [Gold Layer](#-gold-layer-curated)
- [Implémentation Azure](#-implémentation-azure)
- [Delta Lake](#-delta-lake)
- [Data Quality](#-data-quality)
- [Patterns ETL](#-patterns-etl)
- [Structure des Dossiers](#-structure-des-dossiers)
- [Streaming dans Medallion](#-streaming-dans-medallion)
- [Gouvernance](#-gouvernance)
- [Bonnes Pratiques](#-bonnes-pratiques)
- [Checklist Entretien](#-checklist-entretien)

---

## 🎯 Vue d'ensemble

### Qu'est-ce que la Medallion Architecture ?

La **Medallion Architecture** (aussi appelée **Multi-Hop Architecture**) est un pattern de design pour les **Data Lakehouses** qui organise les données en couches progressives de qualité : **Bronze** (raw), **Silver** (cleansed), et **Gold** (curated).

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    MEDALLION ARCHITECTURE                                │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  DATA SOURCES                                                           │
│  ────────────                                                           │
│  ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐                         │
│  │ APIs │ │ DBs  │ │ IoT  │ │Files │ │Streams│                         │
│  └──┬───┘ └──┬───┘ └──┬───┘ └──┬───┘ └──┬───┘                         │
│     └────────┴───────┴────────┴────────┘                               │
│                       │                                                 │
│                       ▼                                                 │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                    🥉 BRONZE (Raw)                               │   │
│  │                                                                  │   │
│  │   "Land data as-is"                                             │   │
│  │   ├── Raw ingestion, no transformation                          │   │
│  │   ├── Preserve original format                                  │   │
│  │   ├── Append-only, immutable                                    │   │
│  │   └── Source of truth for replay                                │   │
│  │                                                                  │   │
│  └────────────────────────────┬────────────────────────────────────┘   │
│                               │                                         │
│                               ▼                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                    🥈 SILVER (Cleansed)                          │   │
│  │                                                                  │   │
│  │   "Clean and conform"                                           │   │
│  │   ├── Schema enforcement                                        │   │
│  │   ├── Data quality checks                                       │   │
│  │   ├── Deduplication                                             │   │
│  │   ├── Type casting                                              │   │
│  │   └── Joins with reference data                                 │   │
│  │                                                                  │   │
│  └────────────────────────────┬────────────────────────────────────┘   │
│                               │                                         │
│                               ▼                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                    🥇 GOLD (Curated)                             │   │
│  │                                                                  │   │
│  │   "Business-ready"                                              │   │
│  │   ├── Aggregated metrics                                        │   │
│  │   ├── Business logic applied                                    │   │
│  │   ├── Optimized for consumption                                 │   │
│  │   ├── Star schema / data marts                                  │   │
│  │   └── ML feature tables                                         │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                               │                                         │
│              ┌────────────────┼────────────────┐                       │
│              │                │                │                       │
│              ▼                ▼                ▼                       │
│         ┌────────┐      ┌────────┐      ┌────────┐                    │
│         │Power BI│      │   ML   │      │  APIs  │                    │
│         │   BI   │      │ Models │      │  Apps  │                    │
│         └────────┘      └────────┘      └────────┘                    │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Pourquoi Medallion ?

| Benefit | Description |
|---------|-------------|
| **Data Quality** | Progressive improvement through layers |
| **Auditability** | Raw data always preserved for replay |
| **Flexibility** | Each layer serves different needs |
| **Performance** | Gold layer optimized for queries |
| **Governance** | Clear lineage from source to consumption |
| **Reprocessing** | Can rebuild Silver/Gold from Bronze |

---

## 🏆 Les Trois Couches

### Comparaison des Couches

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    LAYER COMPARISON                                      │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  Aspect          │ BRONZE          │ SILVER          │ GOLD            │
│  ────────────────┼─────────────────┼─────────────────┼─────────────────│
│  Also called     │ Raw, Landing    │ Cleansed,       │ Curated,        │
│                  │                 │ Conformed       │ Business        │
│  ────────────────┼─────────────────┼─────────────────┼─────────────────│
│  Data State      │ As-is from      │ Cleaned,        │ Aggregated,     │
│                  │ source          │ validated       │ modeled         │
│  ────────────────┼─────────────────┼─────────────────┼─────────────────│
│  Schema          │ Schema-on-read  │ Schema-on-write │ Schema-on-write │
│                  │ (flexible)      │ (enforced)      │ (strict)        │
│  ────────────────┼─────────────────┼─────────────────┼─────────────────│
│  Quality         │ Low (raw)       │ Medium (clean)  │ High (trusted)  │
│  ────────────────┼─────────────────┼─────────────────┼─────────────────│
│  Duplicates      │ May exist       │ Removed         │ None            │
│  ────────────────┼─────────────────┼─────────────────┼─────────────────│
│  Updates         │ Append-only     │ Upsert/Merge    │ Aggregated      │
│  ────────────────┼─────────────────┼─────────────────┼─────────────────│
│  Retention       │ Long (years)    │ Medium          │ As needed       │
│  ────────────────┼─────────────────┼─────────────────┼─────────────────│
│  Users           │ Data Engineers  │ Data Engineers  │ Analysts, BI    │
│                  │                 │ Data Scientists │ ML Engineers    │
│  ────────────────┼─────────────────┼─────────────────┼─────────────────│
│  Format          │ Original or     │ Delta Lake      │ Delta Lake      │
│                  │ Delta Lake      │ (Parquet)       │ (Parquet)       │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🥉 Bronze Layer (Raw)

### Caractéristiques

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    BRONZE LAYER                                          │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  PURPOSE: Land data exactly as received from source                    │
│                                                                         │
│  CHARACTERISTICS:                                                       │
│  ├── Raw, unprocessed data                                             │
│  ├── Original schema preserved                                         │
│  ├── Append-only (immutable)                                          │
│  ├── Include metadata (source, timestamp, batch_id)                   │
│  ├── No business logic                                                 │
│  └── Source of truth for reprocessing                                 │
│                                                                         │
│  TRANSFORMATIONS (minimal):                                            │
│  ├── Add ingestion metadata                                           │
│  ├── Convert to Delta Lake (optional but recommended)                 │
│  └── Partition by ingestion date                                      │
│                                                                         │
│  METADATA COLUMNS TO ADD:                                              │
│  ├── _ingestion_timestamp                                             │
│  ├── _source_file                                                     │
│  ├── _batch_id                                                        │
│  └── _source_system                                                   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Code Example - Bronze Ingestion

```python
# Bronze Layer - Raw Data Ingestion
from pyspark.sql import SparkSession
from pyspark.sql.functions import *

spark = SparkSession.builder.appName("BronzeIngestion").getOrCreate()

# Read from source (example: API response as JSON files)
raw_data = spark.read.format("json").load(
    "abfss://landing@datalake.dfs.core.windows.net/sales/*.json"
)

# Add metadata columns (minimal transformation)
bronze_data = raw_data \
    .withColumn("_ingestion_timestamp", current_timestamp()) \
    .withColumn("_source_file", input_file_name()) \
    .withColumn("_batch_id", lit("batch_20241208_001")) \
    .withColumn("_source_system", lit("salesforce"))

# Write to Bronze layer as Delta Lake
bronze_data.write \
    .format("delta") \
    .mode("append") \
    .partitionBy("_ingestion_timestamp") \
    .save("abfss://bronze@datalake.dfs.core.windows.net/sales/")

# Create/Update Delta table for SQL access
spark.sql("""
    CREATE TABLE IF NOT EXISTS bronze.sales
    USING DELTA
    LOCATION 'abfss://bronze@datalake.dfs.core.windows.net/sales/'
""")
```

### Streaming Bronze Ingestion

```python
# Bronze - Streaming from Event Hubs
stream_df = spark.readStream \
    .format("eventhubs") \
    .options(**eh_config) \
    .load()

bronze_stream = stream_df \
    .withColumn("_ingestion_timestamp", current_timestamp()) \
    .withColumn("_event_hub_offset", col("offset")) \
    .withColumn("_event_hub_sequence", col("sequenceNumber"))

bronze_stream.writeStream \
    .format("delta") \
    .outputMode("append") \
    .option("checkpointLocation", "abfss://checkpoints@datalake.dfs.core.windows.net/bronze/events/") \
    .trigger(processingTime="1 minute") \
    .start("abfss://bronze@datalake.dfs.core.windows.net/events/")
```

---

## 🥈 Silver Layer (Cleansed)

### Caractéristiques

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    SILVER LAYER                                          │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  PURPOSE: Clean, validate, and conform data                            │
│                                                                         │
│  TRANSFORMATIONS:                                                       │
│  ├── Schema enforcement (strict types)                                 │
│  ├── Null handling                                                     │
│  ├── Deduplication                                                     │
│  ├── Data quality validation                                           │
│  ├── Standardization (dates, currencies, codes)                       │
│  ├── Join with reference/dimension data                               │
│  ├── Filter invalid records                                           │
│  └── SCD Type 2 for slowly changing dimensions                        │
│                                                                         │
│  DATA MODEL:                                                            │
│  ├── Entity-centric (one table per entity)                            │
│  ├── Normalized or semi-normalized                                    │
│  ├── Current state (with history for SCD)                             │
│  └── Ready for analytics                                               │
│                                                                         │
│  QUALITY CHECKS:                                                        │
│  ├── Completeness (non-null required fields)                          │
│  ├── Uniqueness (primary keys)                                        │
│  ├── Validity (format, range, domain)                                 │
│  ├── Consistency (cross-field rules)                                  │
│  └── Timeliness (data freshness)                                      │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Code Example - Silver Transformation

```python
# Silver Layer - Data Cleansing and Validation
from pyspark.sql import SparkSession
from pyspark.sql.functions import *
from pyspark.sql.types import *
from delta.tables import DeltaTable

spark = SparkSession.builder.appName("SilverTransform").getOrCreate()

# Read from Bronze
bronze_df = spark.read.format("delta").load(
    "abfss://bronze@datalake.dfs.core.windows.net/sales/"
)

# 1. Schema enforcement with explicit types
silver_schema = StructType([
    StructField("order_id", StringType(), False),
    StructField("customer_id", StringType(), False),
    StructField("product_id", StringType(), False),
    StructField("quantity", IntegerType(), False),
    StructField("unit_price", DecimalType(10, 2), False),
    StructField("order_date", DateType(), False),
    StructField("status", StringType(), False)
])

# 2. Clean and transform
silver_df = bronze_df \
    .select(
        col("orderId").alias("order_id"),
        col("customerId").alias("customer_id"),
        col("productId").alias("product_id"),
        col("qty").cast("int").alias("quantity"),
        col("price").cast("decimal(10,2)").alias("unit_price"),
        to_date(col("orderDate"), "yyyy-MM-dd").alias("order_date"),
        upper(trim(col("status"))).alias("status"),
        col("_ingestion_timestamp"),
        col("_source_system")
    )

# 3. Data quality filters
silver_df = silver_df \
    .filter(col("order_id").isNotNull()) \
    .filter(col("quantity") > 0) \
    .filter(col("unit_price") > 0) \
    .filter(col("order_date").isNotNull())

# 4. Deduplication (keep latest)
silver_df = silver_df \
    .withColumn("row_num", row_number().over(
        Window.partitionBy("order_id").orderBy(col("_ingestion_timestamp").desc())
    )) \
    .filter(col("row_num") == 1) \
    .drop("row_num")

# 5. Add derived columns
silver_df = silver_df \
    .withColumn("total_amount", col("quantity") * col("unit_price")) \
    .withColumn("order_year", year(col("order_date"))) \
    .withColumn("order_month", month(col("order_date"))) \
    .withColumn("_silver_timestamp", current_timestamp())

# 6. Write to Silver (MERGE for upsert)
silver_path = "abfss://silver@datalake.dfs.core.windows.net/sales/"

if DeltaTable.isDeltaTable(spark, silver_path):
    # MERGE (upsert) for incremental updates
    delta_table = DeltaTable.forPath(spark, silver_path)
    
    delta_table.alias("target").merge(
        silver_df.alias("source"),
        "target.order_id = source.order_id"
    ).whenMatchedUpdate(
        condition="source._ingestion_timestamp > target._ingestion_timestamp",
        set={
            "customer_id": "source.customer_id",
            "product_id": "source.product_id",
            "quantity": "source.quantity",
            "unit_price": "source.unit_price",
            "order_date": "source.order_date",
            "status": "source.status",
            "total_amount": "source.total_amount",
            "_ingestion_timestamp": "source._ingestion_timestamp",
            "_silver_timestamp": "source._silver_timestamp"
        }
    ).whenNotMatchedInsertAll().execute()
else:
    # Initial load
    silver_df.write \
        .format("delta") \
        .mode("overwrite") \
        .partitionBy("order_year", "order_month") \
        .save(silver_path)
```

### Data Quality with Great Expectations

```python
# Data Quality Validation
import great_expectations as gx

# Create expectation suite
context = gx.get_context()
suite = context.add_expectation_suite("silver_sales_suite")

# Define expectations
suite.add_expectation(
    gx.expectations.ExpectColumnValuesToNotBeNull(column="order_id")
)
suite.add_expectation(
    gx.expectations.ExpectColumnValuesToBeUnique(column="order_id")
)
suite.add_expectation(
    gx.expectations.ExpectColumnValuesToBeBetween(
        column="quantity", min_value=1, max_value=10000
    )
)
suite.add_expectation(
    gx.expectations.ExpectColumnValuesToBeInSet(
        column="status", 
        value_set=["PENDING", "CONFIRMED", "SHIPPED", "DELIVERED", "CANCELLED"]
    )
)

# Run validation
results = context.run_validation(silver_df, suite)

if not results.success:
    # Log failures, send alerts
    failed_expectations = [r for r in results.results if not r.success]
    raise DataQualityException(f"Quality check failed: {failed_expectations}")
```

---

## 🥇 Gold Layer (Curated)

### Caractéristiques

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    GOLD LAYER                                            │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  PURPOSE: Business-ready, consumption-optimized data                   │
│                                                                         │
│  TRANSFORMATIONS:                                                       │
│  ├── Business logic and rules                                          │
│  ├── Aggregations (daily, monthly, YTD)                               │
│  ├── KPIs and metrics calculation                                     │
│  ├── Star schema modeling (facts + dimensions)                        │
│  ├── Data mart creation                                               │
│  └── ML feature engineering                                           │
│                                                                         │
│  DATA MODELS:                                                           │
│  ├── Star Schema                                                       │
│  │   ├── Fact tables (transactions, events)                           │
│  │   └── Dimension tables (customer, product, time)                   │
│  ├── Wide Tables (denormalized for BI)                                │
│  ├── Aggregated Tables (pre-computed metrics)                         │
│  └── Feature Tables (for ML)                                          │
│                                                                         │
│  CONSUMERS:                                                             │
│  ├── Business Analysts                                                 │
│  ├── BI Tools (Power BI, Tableau)                                     │
│  ├── Data Scientists (ML models)                                      │
│  ├── Executive Dashboards                                             │
│  └── APIs and Applications                                            │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Code Example - Gold Aggregations

```python
# Gold Layer - Business Metrics and Aggregations
from pyspark.sql import SparkSession
from pyspark.sql.functions import *

spark = SparkSession.builder.appName("GoldTransform").getOrCreate()

# Read from Silver
silver_sales = spark.read.format("delta").load(
    "abfss://silver@datalake.dfs.core.windows.net/sales/"
)
silver_customers = spark.read.format("delta").load(
    "abfss://silver@datalake.dfs.core.windows.net/customers/"
)
silver_products = spark.read.format("delta").load(
    "abfss://silver@datalake.dfs.core.windows.net/products/"
)

# ============================================
# GOLD TABLE 1: Daily Sales Summary
# ============================================
gold_daily_sales = silver_sales \
    .groupBy("order_date", "product_id") \
    .agg(
        count("order_id").alias("order_count"),
        sum("quantity").alias("total_quantity"),
        sum("total_amount").alias("total_revenue"),
        avg("total_amount").alias("avg_order_value"),
        countDistinct("customer_id").alias("unique_customers")
    ) \
    .withColumn("_gold_timestamp", current_timestamp())

gold_daily_sales.write \
    .format("delta") \
    .mode("overwrite") \
    .partitionBy("order_date") \
    .save("abfss://gold@datalake.dfs.core.windows.net/daily_sales_summary/")

# ============================================
# GOLD TABLE 2: Customer 360 View
# ============================================
customer_metrics = silver_sales \
    .groupBy("customer_id") \
    .agg(
        count("order_id").alias("total_orders"),
        sum("total_amount").alias("lifetime_value"),
        avg("total_amount").alias("avg_order_value"),
        min("order_date").alias("first_order_date"),
        max("order_date").alias("last_order_date"),
        countDistinct("product_id").alias("unique_products_bought")
    )

gold_customer_360 = silver_customers \
    .join(customer_metrics, "customer_id", "left") \
    .withColumn("customer_segment", 
        when(col("lifetime_value") > 10000, "Premium")
        .when(col("lifetime_value") > 1000, "Standard")
        .otherwise("Basic")
    ) \
    .withColumn("days_since_last_order", 
        datediff(current_date(), col("last_order_date"))
    ) \
    .withColumn("is_active", col("days_since_last_order") < 90)

gold_customer_360.write \
    .format("delta") \
    .mode("overwrite") \
    .save("abfss://gold@datalake.dfs.core.windows.net/customer_360/")

# ============================================
# GOLD TABLE 3: Star Schema Fact Table
# ============================================
fact_sales = silver_sales \
    .select(
        col("order_id").alias("sale_id"),
        col("customer_id"),
        col("product_id"),
        col("order_date").alias("date_id"),
        col("quantity"),
        col("unit_price"),
        col("total_amount"),
        col("status")
    )

fact_sales.write \
    .format("delta") \
    .mode("overwrite") \
    .partitionBy("date_id") \
    .save("abfss://gold@datalake.dfs.core.windows.net/fact_sales/")

# ============================================
# GOLD TABLE 4: ML Feature Table
# ============================================
ml_features = gold_customer_360 \
    .select(
        "customer_id",
        "total_orders",
        "lifetime_value",
        "avg_order_value",
        "unique_products_bought",
        "days_since_last_order",
        "customer_segment",
        # Derived features
        (col("lifetime_value") / col("total_orders")).alias("revenue_per_order"),
        when(col("is_active"), 1).otherwise(0).alias("is_active_flag")
    )

ml_features.write \
    .format("delta") \
    .mode("overwrite") \
    .save("abfss://gold@datalake.dfs.core.windows.net/ml_features/customers/")
```

---

## ☁️ Implémentation Azure

### Architecture Azure Complète

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    MEDALLION ON AZURE                                    │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  INGESTION                                                              │
│  ─────────                                                              │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │  Event Hubs │ IoT Hub │ Data Factory │ APIs │ File Drops        │   │
│  └────────────────────────────┬────────────────────────────────────┘   │
│                               │                                         │
│                               ▼                                         │
│  STORAGE (ADLS Gen2)                                                   │
│  ───────────────────                                                    │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                                                                  │   │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐             │   │
│  │  │ 🥉 BRONZE   │  │ 🥈 SILVER   │  │ 🥇 GOLD     │             │   │
│  │  │ Container   │  │ Container   │  │ Container   │             │   │
│  │  │             │  │             │  │             │             │   │
│  │  │ /sales/     │  │ /sales/     │  │ /fact_sales │             │   │
│  │  │ /customers/ │  │ /customers/ │  │ /dim_*      │             │   │
│  │  │ /products/  │  │ /products/  │  │ /agg_*      │             │   │
│  │  │ /events/    │  │ /events/    │  │ /ml_*       │             │   │
│  │  │             │  │             │  │             │             │   │
│  │  │ Delta Lake  │  │ Delta Lake  │  │ Delta Lake  │             │   │
│  │  └─────────────┘  └─────────────┘  └─────────────┘             │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  COMPUTE                                                                │
│  ───────                                                                │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                                                                  │   │
│  │  ┌──────────────────┐          ┌──────────────────┐            │   │
│  │  │   DATABRICKS     │    or    │   SYNAPSE        │            │   │
│  │  │                  │          │                  │            │   │
│  │  │ - Notebooks      │          │ - Spark Pools    │            │   │
│  │  │ - Jobs           │          │ - Pipelines      │            │   │
│  │  │ - Delta Live     │          │ - Serverless SQL │            │   │
│  │  │   Tables         │          │                  │            │   │
│  │  └──────────────────┘          └──────────────────┘            │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  SERVING                                                                │
│  ───────                                                                │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │  Power BI │ Synapse SQL │ Databricks SQL │ APIs │ ML Models     │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  ORCHESTRATION                                                          │
│  ─────────────                                                          │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │  Data Factory │ Synapse Pipelines │ Databricks Workflows        │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  GOVERNANCE                                                             │
│  ──────────                                                             │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │  Microsoft Purview │ Unity Catalog │ Azure AD │ Key Vault       │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📊 Delta Lake

### Pourquoi Delta Lake pour Medallion ?

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    DELTA LAKE BENEFITS                                   │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ACID TRANSACTIONS                                                      │
│  ─────────────────                                                      │
│  ├── Atomicity: All or nothing                                         │
│  ├── Consistency: Valid state to valid state                          │
│  ├── Isolation: Concurrent operations safe                            │
│  └── Durability: Committed data persists                              │
│                                                                         │
│  TIME TRAVEL                                                            │
│  ───────────                                                            │
│  ├── Query historical versions                                         │
│  ├── Rollback to previous state                                       │
│  └── Audit trail of changes                                           │
│                                                                         │
│  SCHEMA EVOLUTION                                                       │
│  ────────────────                                                       │
│  ├── Add columns without rewriting                                    │
│  ├── Schema enforcement (prevent bad data)                            │
│  └── Merge schema on write                                            │
│                                                                         │
│  UPSERTS (MERGE)                                                        │
│  ───────────────                                                        │
│  ├── Update existing + Insert new                                     │
│  └── Essential for Silver layer                                       │
│                                                                         │
│  OPTIMIZE & Z-ORDER                                                     │
│  ──────────────────                                                     │
│  ├── Compact small files                                              │
│  └── Co-locate related data for faster queries                        │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Delta Lake Operations

```python
# Delta Lake Essential Operations

# 1. TIME TRAVEL - Query historical data
# By version
df_v5 = spark.read.format("delta").option("versionAsOf", 5).load(silver_path)

# By timestamp
df_yesterday = spark.read.format("delta") \
    .option("timestampAsOf", "2024-12-07") \
    .load(silver_path)

# 2. DESCRIBE HISTORY
spark.sql("DESCRIBE HISTORY silver.sales").show()

# 3. RESTORE to previous version
spark.sql("RESTORE TABLE silver.sales TO VERSION AS OF 5")

# 4. VACUUM - Clean up old files
spark.sql("VACUUM silver.sales RETAIN 168 HOURS")  # Keep 7 days

# 5. OPTIMIZE - Compact small files
spark.sql("OPTIMIZE silver.sales")

# 6. Z-ORDER - Co-locate by columns
spark.sql("OPTIMIZE silver.sales ZORDER BY (customer_id, order_date)")

# 7. SCHEMA EVOLUTION
df.write.format("delta") \
    .mode("append") \
    .option("mergeSchema", "true") \
    .save(silver_path)
```

---

## 📁 Structure des Dossiers

### Recommended Folder Structure

```
ADLS Gen2 Storage Account
│
├── bronze/                          # Container
│   ├── sales/
│   │   ├── _delta_log/
│   │   ├── year=2024/
│   │   │   ├── month=12/
│   │   │   │   ├── day=08/
│   │   │   │   │   └── part-00000.parquet
│   │   │   │   └── ...
│   │   │   └── ...
│   │   └── ...
│   ├── customers/
│   ├── products/
│   └── events/
│
├── silver/                          # Container
│   ├── sales/
│   │   ├── _delta_log/
│   │   ├── order_year=2024/
│   │   │   ├── order_month=12/
│   │   │   │   └── part-00000.parquet
│   │   │   └── ...
│   │   └── ...
│   ├── customers/                   # No partitioning (small)
│   ├── products/
│   └── events/
│
├── gold/                            # Container
│   ├── fact_sales/
│   │   ├── _delta_log/
│   │   └── date_id=2024-12-08/
│   ├── dim_customer/
│   ├── dim_product/
│   ├── dim_date/
│   ├── agg_daily_sales/
│   ├── agg_monthly_revenue/
│   ├── customer_360/
│   └── ml_features/
│       ├── customer_features/
│       └── product_features/
│
├── sandbox/                         # Container (for exploration)
│   └── analyst_name/
│
└── checkpoints/                     # Container (streaming)
    ├── bronze/
    └── silver/
```

---

## ⚡ Streaming dans Medallion

### Streaming Bronze → Silver → Gold

```python
# Streaming Medallion Pipeline

# ============================================
# BRONZE - Stream from Event Hubs
# ============================================
bronze_stream = spark.readStream \
    .format("eventhubs") \
    .options(**eh_config) \
    .load() \
    .withColumn("_ingestion_time", current_timestamp())

bronze_stream.writeStream \
    .format("delta") \
    .outputMode("append") \
    .option("checkpointLocation", "abfss://checkpoints@dl.dfs.core.windows.net/bronze/events/") \
    .trigger(processingTime="1 minute") \
    .toTable("bronze.events")

# ============================================
# SILVER - Stream from Bronze Delta
# ============================================
silver_stream = spark.readStream \
    .format("delta") \
    .table("bronze.events") \
    .select(
        from_json(col("body").cast("string"), event_schema).alias("event"),
        col("_ingestion_time")
    ) \
    .select("event.*", "_ingestion_time") \
    .filter(col("event_id").isNotNull()) \
    .dropDuplicates(["event_id"])

silver_stream.writeStream \
    .format("delta") \
    .outputMode("append") \
    .option("checkpointLocation", "abfss://checkpoints@dl.dfs.core.windows.net/silver/events/") \
    .trigger(processingTime="5 minutes") \
    .toTable("silver.events")

# ============================================
# GOLD - Aggregated Stream
# ============================================
gold_stream = spark.readStream \
    .format("delta") \
    .table("silver.events") \
    .withWatermark("event_time", "10 minutes") \
    .groupBy(
        window("event_time", "1 hour"),
        "event_type"
    ) \
    .agg(
        count("*").alias("event_count"),
        approx_count_distinct("user_id").alias("unique_users")
    )

gold_stream.writeStream \
    .format("delta") \
    .outputMode("complete") \
    .option("checkpointLocation", "abfss://checkpoints@dl.dfs.core.windows.net/gold/hourly_events/") \
    .trigger(processingTime="10 minutes") \
    .toTable("gold.hourly_event_summary")
```

---

## 🏛️ Gouvernance

### Data Governance avec Unity Catalog

```python
# Unity Catalog - Data Governance

# 1. Create Catalog
spark.sql("CREATE CATALOG IF NOT EXISTS enterprise_data")

# 2. Create Schemas for each layer
spark.sql("CREATE SCHEMA IF NOT EXISTS enterprise_data.bronze")
spark.sql("CREATE SCHEMA IF NOT EXISTS enterprise_data.silver")
spark.sql("CREATE SCHEMA IF NOT EXISTS enterprise_data.gold")

# 3. Register tables with metadata
spark.sql("""
    CREATE TABLE IF NOT EXISTS enterprise_data.gold.fact_sales
    USING DELTA
    LOCATION 'abfss://gold@datalake.dfs.core.windows.net/fact_sales/'
    COMMENT 'Sales fact table - daily granularity'
    TBLPROPERTIES (
        'data_owner' = 'data_team',
        'pii_columns' = 'none',
        'quality_score' = 'high',
        'refresh_frequency' = 'daily'
    )
""")

# 4. Grant permissions
spark.sql("""
    GRANT SELECT ON TABLE enterprise_data.gold.fact_sales 
    TO `analysts@company.com`
""")

spark.sql("""
    GRANT SELECT, MODIFY ON SCHEMA enterprise_data.silver 
    TO `data_engineers@company.com`
""")

# 5. Set row-level security
spark.sql("""
    CREATE FUNCTION enterprise_data.gold.region_filter(region STRING)
    RETURNS BOOLEAN
    RETURN (
        IS_ACCOUNT_GROUP_MEMBER('global_access') 
        OR region = CURRENT_USER_ATTRIBUTE('region')
    )
""")
```

### Data Lineage

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    DATA LINEAGE TRACKING                                 │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  SOURCE                BRONZE              SILVER              GOLD     │
│  ──────                ──────              ──────              ────     │
│                                                                         │
│  Salesforce   ───────► bronze.sales ────► silver.sales ──┬─► gold.fact_sales
│  API                                                      │             │
│                                                           ├─► gold.daily_summary
│                                                           │             │
│  ERP          ───────► bronze.orders ───► silver.orders ─┘             │
│  Database                                                               │
│                                                                         │
│  Customer DB  ───────► bronze.customers─► silver.customers──► gold.dim_customer
│                                                             │           │
│                                                             └─► gold.customer_360
│                                                                         │
│  LINEAGE METADATA:                                                      │
│  ├── Source system                                                     │
│  ├── Transformation applied                                            │
│  ├── Last updated timestamp                                            │
│  ├── Data quality score                                                │
│  └── Downstream dependencies                                           │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## ✅ Bonnes Pratiques

### Design Guidelines

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    MEDALLION BEST PRACTICES                              │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  BRONZE LAYER                                                           │
│  ────────────                                                           │
│  ✅ Keep raw data exactly as received                                  │
│  ✅ Add metadata columns (ingestion time, source, batch)               │
│  ✅ Use append-only mode                                               │
│  ✅ Partition by ingestion date                                        │
│  ✅ Retain for compliance/reprocessing                                 │
│  ❌ Don't apply business logic                                         │
│  ❌ Don't filter or deduplicate                                        │
│                                                                         │
│  SILVER LAYER                                                           │
│  ────────────                                                           │
│  ✅ Enforce schema strictly                                            │
│  ✅ Deduplicate data                                                   │
│  ✅ Apply data quality checks                                          │
│  ✅ Use MERGE for upserts                                              │
│  ✅ Standardize formats (dates, codes)                                 │
│  ✅ Join with reference data                                           │
│  ❌ Don't apply business aggregations                                  │
│                                                                         │
│  GOLD LAYER                                                             │
│  ──────────                                                             │
│  ✅ Apply business logic                                               │
│  ✅ Create aggregations for common queries                             │
│  ✅ Optimize for consumption patterns                                  │
│  ✅ Document business rules                                            │
│  ✅ Use star schema for BI                                             │
│  ✅ Create feature tables for ML                                       │
│                                                                         │
│  GENERAL                                                                │
│  ───────                                                                │
│  ✅ Use Delta Lake for all layers                                      │
│  ✅ Version your transformations                                       │
│  ✅ Implement data quality at each hop                                 │
│  ✅ Document lineage                                                   │
│  ✅ Monitor pipeline health                                            │
│  ✅ Use consistent naming conventions                                  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📝 Checklist Entretien

```
┌─────────────────────────────────────────────────────────────────────────┐
│                 CHECKLIST ENTRETIEN MEDALLION ARCHITECTURE               │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  CONCEPTS:                                                               │
│  □ Qu'est-ce que Medallion Architecture ?                               │
│    → Pattern Data Lakehouse: Bronze (raw) → Silver (clean) → Gold (BI) │
│  □ Pourquoi "Medallion" ?                                               │
│    → Bronze/Silver/Gold = progression en qualité des données           │
│                                                                          │
│  BRONZE LAYER:                                                           │
│  □ Rôle ?                                                               │
│    → Land raw data as-is, source of truth                              │
│  □ Transformations ?                                                    │
│    → Aucune (sauf metadata: ingestion_time, source, batch_id)          │
│  □ Mode d'écriture ?                                                    │
│    → Append-only, immutable                                            │
│                                                                          │
│  SILVER LAYER:                                                           │
│  □ Rôle ?                                                               │
│    → Clean, validate, deduplicate, conform                             │
│  □ Transformations ?                                                    │
│    → Schema enforcement, quality checks, standardization               │
│  □ Mode d'écriture ?                                                    │
│    → MERGE (upsert) for incremental updates                            │
│                                                                          │
│  GOLD LAYER:                                                             │
│  □ Rôle ?                                                               │
│    → Business-ready, consumption-optimized                             │
│  □ Types de tables ?                                                    │
│    → Facts, Dimensions, Aggregates, ML Features                        │
│  □ Consommateurs ?                                                      │
│    → BI (Power BI), Analysts, ML, APIs                                 │
│                                                                          │
│  DELTA LAKE:                                                             │
│  □ Pourquoi Delta Lake ?                                                │
│    → ACID, Time Travel, Schema Evolution, MERGE, OPTIMIZE              │
│  □ Time Travel ?                                                        │
│    → Query historical versions, rollback                               │
│                                                                          │
│  PRATIQUE:                                                               │
│  □ Comment gérer les updates ?                                          │
│    → Bronze=append, Silver=MERGE, Gold=rebuild or incremental          │
│  □ Data quality ?                                                       │
│    → Great Expectations ou rules à chaque couche                       │
│  □ Streaming possible ?                                                 │
│    → Oui, Delta-to-Delta streaming                                     │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Ressources

| Ressource | Lien |
|-----------|------|
| Databricks Medallion | [databricks.com/glossary/medallion-architecture](https://databricks.com/glossary/medallion-architecture) |
| Delta Lake | [delta.io](https://delta.io) |
| Azure Lakehouse | [docs.microsoft.com/azure/databricks/lakehouse](https://docs.microsoft.com/azure/databricks/lakehouse/) |

---

<div align="center">

**Medallion = Bronze (Raw) → Silver (Clean) → Gold (Business) = Data Quality Journey 🏅**

</div>