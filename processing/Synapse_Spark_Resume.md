# 🌊 Azure Synapse Spark - Guide Complet

> **Apache Spark intégré dans Azure Synapse Analytics**

[![Azure](https://img.shields.io/badge/Azure-Synapse%20Spark-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/services/synapse-analytics/)

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Synapse vs Databricks](#-synapse-spark-vs-databricks)
- [Architecture](#-architecture)
- [Spark Pools](#-spark-pools)
- [Notebooks Synapse](#-notebooks-synapse)
- [Data Integration](#-data-integration)
- [Lake Database](#-lake-database)
- [Pipelines et Orchestration](#-pipelines-et-orchestration)
- [Performance](#-performance)
- [Sécurité](#-sécurité)
- [Bonnes Pratiques](#-bonnes-pratiques)
- [Monitoring](#-monitoring)
- [Checklist Entretien](#-checklist-entretien)

---

## 🎯 Vue d'ensemble

### Qu'est-ce qu'Azure Synapse Analytics ?

Azure Synapse est un **service d'analytique unifié** qui combine :
- **Data Warehousing** (SQL Pools)
- **Big Data Processing** (Spark Pools)
- **Data Integration** (Pipelines)
- **Data Exploration** (Serverless SQL)

```
┌─────────────────────────────────────────────────────────────────────────┐
│                     AZURE SYNAPSE ANALYTICS                              │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                      SYNAPSE STUDIO                                │  │
│  │         (Interface unifiée pour tous les services)                 │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                    │                                    │
│       ┌────────────────────────────┼────────────────────────────┐      │
│       │                            │                            │      │
│       ▼                            ▼                            ▼      │
│  ┌─────────────┐            ┌─────────────┐            ┌─────────────┐ │
│  │  Dedicated  │            │   Apache    │            │  Serverless │ │
│  │  SQL Pool   │            │   Spark     │            │  SQL Pool   │ │
│  │             │            │   Pool      │            │             │ │
│  │ (DWH)       │            │ (Big Data)  │            │ (Ad-hoc)    │ │
│  └─────────────┘            └─────────────┘            └─────────────┘ │
│       │                            │                            │      │
│       └────────────────────────────┼────────────────────────────┘      │
│                                    │                                    │
│                                    ▼                                    │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                    AZURE DATA LAKE STORAGE GEN2                    │  │
│  │                      (Stockage unifié)                             │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                      SYNAPSE PIPELINES                             │  │
│  │              (Orchestration & Data Integration)                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Composants de Synapse

| Composant | Description | Use Case |
|-----------|-------------|----------|
| **Dedicated SQL Pool** | Data Warehouse MPP | Analytics BI, Reporting |
| **Serverless SQL Pool** | Query-on-demand | Exploration, Ad-hoc |
| **Apache Spark Pool** | Big Data Processing | ETL, ML, Data Science |
| **Synapse Pipelines** | ETL/ELT Orchestration | Data Integration |
| **Data Explorer** | Time-series analytics | Logs, IoT telemetry |
| **Synapse Link** | HTAP connectivity | Real-time analytics |

### Cas d'Usage Spark dans Synapse

| Cas d'Usage | Description |
|-------------|-------------|
| **Data Lake ETL** | Transformation de données sur ADLS |
| **Data Preparation** | Préparation pour SQL Pool |
| **Machine Learning** | Training de modèles à grande échelle |
| **Streaming** | Traitement temps réel |
| **Data Exploration** | Analyse interactive dans notebooks |

---

## ⚖️ Synapse Spark vs Databricks

### Tableau Comparatif

| Aspect | Synapse Spark | Azure Databricks |
|--------|---------------|------------------|
| **Focus** | Analytique intégrée | Big Data & ML spécialisé |
| **Interface** | Synapse Studio | Databricks Workspace |
| **SQL Integration** | Natif (SQL Pools) | Via JDBC/connecteurs |
| **Delta Lake** | Supporté | Natif + optimisé |
| **MLflow** | Supporté | Natif + intégré |
| **Collaboration** | Basic | Avancée |
| **Auto-scaling** | Oui | Oui (plus granulaire) |
| **Runtime** | Synapse Runtime | Databricks Runtime |
| **Photon Engine** | Non | Oui |
| **Unity Catalog** | Non | Oui |
| **Cost Model** | vCore-hours | DBU |
| **Serverless Spark** | Preview | GA |

### Quand Choisir Quoi ?

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         DECISION GUIDE                                   │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  CHOISIR SYNAPSE SPARK si:                                              │
│  ├── Déjà client Synapse (SQL Pools)                                   │
│  ├── Besoin d'intégration SQL native                                   │
│  ├── Pipeline unique ETL vers DWH                                      │
│  ├── Data Lake + Data Warehouse unifié                                 │
│  └── Budget limité pour Spark workloads                                │
│                                                                         │
│  CHOISIR DATABRICKS si:                                                 │
│  ├── Focus Data Engineering / ML                                       │
│  ├── Collaboration data science avancée                                │
│  ├── Performance Spark critique (Photon)                               │
│  ├── Delta Lake en production                                          │
│  ├── MLOps mature requis                                               │
│  └── Gouvernance data (Unity Catalog)                                  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🏗️ Architecture

### Architecture Synapse Workspace

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    SYNAPSE WORKSPACE ARCHITECTURE                        │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                      SYNAPSE WORKSPACE                             │  │
│  │                                                                    │  │
│  │   ┌─────────────┐  ┌─────────────┐  ┌─────────────┐              │  │
│  │   │   Spark     │  │   Spark     │  │   Spark     │              │  │
│  │   │   Pool 1    │  │   Pool 2    │  │   Pool 3    │              │  │
│  │   │  (Small)    │  │  (Medium)   │  │  (Large)    │              │  │
│  │   └─────────────┘  └─────────────┘  └─────────────┘              │  │
│  │                                                                    │  │
│  │   ┌─────────────┐  ┌─────────────┐                               │  │
│  │   │  Dedicated  │  │  Serverless │                               │  │
│  │   │  SQL Pool   │  │  SQL Pool   │                               │  │
│  │   └─────────────┘  └─────────────┘                               │  │
│  │                                                                    │  │
│  │   ┌───────────────────────────────────────────────────────────┐  │  │
│  │   │                    SYNAPSE LINK                            │  │  │
│  │   │  ┌──────────┐  ┌──────────┐  ┌──────────┐                │  │  │
│  │   │  │ Cosmos   │  │ Dataverse│  │   SQL    │                │  │  │
│  │   │  │   DB     │  │          │  │  Server  │                │  │  │
│  │   │  └──────────┘  └──────────┘  └──────────┘                │  │  │
│  │   └───────────────────────────────────────────────────────────┘  │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                    │                                    │
│                                    ▼                                    │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                    PRIMARY STORAGE (ADLS GEN2)                     │  │
│  │                                                                    │  │
│  │   /synapse/                                                       │  │
│  │   ├── workspaces/{workspace}/                                     │  │
│  │   │   ├── warehouse/                                              │  │
│  │   │   ├── spark-pools/                                            │  │
│  │   │   └── lake-databases/                                         │  │
│  │   └── data/                                                       │  │
│  │       ├── raw/                                                    │  │
│  │       ├── curated/                                                │  │
│  │       └── analytics/                                              │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Intégration avec Data Lake

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    DATA LAKE INTEGRATION                                 │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│                      ┌─────────────────────┐                            │
│                      │   SYNAPSE SPARK     │                            │
│                      └──────────┬──────────┘                            │
│                                 │                                       │
│                    ┌────────────┴────────────┐                         │
│                    │                         │                         │
│                    ▼                         ▼                         │
│        ┌─────────────────────┐   ┌─────────────────────┐              │
│        │  PRIMARY STORAGE    │   │  LINKED SERVICES    │              │
│        │  (Default ADLS)     │   │  (External Storage) │              │
│        │                     │   │                     │              │
│        │  abfss://container@ │   │  ├── Azure Blob    │              │
│        │  workspace.dfs...   │   │  ├── Other ADLS    │              │
│        │                     │   │  ├── Azure SQL     │              │
│        └─────────────────────┘   │  └── Cosmos DB     │              │
│                                   └─────────────────────┘              │
│                                                                         │
│  ACCESS PATTERNS:                                                       │
│  ├── abfss://container@account.dfs.core.windows.net/path               │
│  ├── wasbs://container@account.blob.core.windows.net/path              │
│  └── Linked Service reference                                          │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## ⚡ Spark Pools

### Configuration d'un Spark Pool

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         SPARK POOL CONFIG                                │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  NODE SIZES:                                                            │
│  ├── Small:  4 vCores,  32 GB Memory                                   │
│  ├── Medium: 8 vCores,  64 GB Memory                                   │
│  ├── Large:  16 vCores, 128 GB Memory                                  │
│  ├── XLarge: 32 vCores, 256 GB Memory                                  │
│  └── XXLarge: 64 vCores, 512 GB Memory                                 │
│                                                                         │
│  AUTOSCALE:                                                             │
│  ├── Min nodes: 3 (minimum pour production)                            │
│  ├── Max nodes: 200 (selon quota)                                      │
│  └── Auto-pause: 5-1440 minutes                                        │
│                                                                         │
│  RUNTIME:                                                               │
│  ├── Apache Spark 3.3 (recommandé)                                     │
│  ├── Apache Spark 3.2                                                  │
│  └── Apache Spark 3.1                                                  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Créer un Spark Pool (CLI)

```bash
# Créer un Spark Pool
az synapse spark pool create \
    --resource-group rg-analytics \
    --workspace-name synapse-workspace \
    --name spark-pool-medium \
    --node-size Medium \
    --node-count 3 \
    --min-node-count 3 \
    --max-node-count 10 \
    --enable-auto-scale true \
    --enable-auto-pause true \
    --delay 15 \
    --spark-version 3.3 \
    --node-size-family MemoryOptimized

# Lister les pools
az synapse spark pool list \
    --resource-group rg-analytics \
    --workspace-name synapse-workspace \
    -o table
```

### Configuration via JSON

```json
{
    "name": "spark-analytics",
    "nodeSize": "Medium",
    "nodeSizeFamily": "MemoryOptimized",
    "autoScale": {
        "enabled": true,
        "minNodeCount": 3,
        "maxNodeCount": 20
    },
    "autoPause": {
        "enabled": true,
        "delayInMinutes": 15
    },
    "sparkVersion": "3.3",
    "sparkConfigProperties": {
        "spark.sql.shuffle.partitions": "auto",
        "spark.dynamicAllocation.enabled": "true",
        "spark.dynamicAllocation.minExecutors": "2",
        "spark.dynamicAllocation.maxExecutors": "20"
    },
    "libraryRequirements": {
        "filename": "requirements.txt",
        "content": "pandas==1.5.0\nscikit-learn==1.1.0"
    }
}
```

### Packages et Libraries

```python
# requirements.txt pour le pool
pandas==1.5.0
numpy==1.24.0
scikit-learn==1.1.0
azure-storage-blob==12.14.0
pyarrow==10.0.0

# Installer des packages dans la session
%%configure
{
    "conf": {
        "spark.jars.packages": "io.delta:delta-core_2.12:2.2.0,org.apache.spark:spark-avro_2.12:3.3.0"
    }
}

# Ou via pip dans le notebook
%pip install great_expectations
```

---

## 📓 Notebooks Synapse

### Langages Supportés

| Langage | Magic | Description |
|---------|-------|-------------|
| **PySpark** | `%%pyspark` | Python avec Spark |
| **Spark SQL** | `%%sql` | Requêtes SQL |
| **Scala** | `%%spark` | Scala Spark |
| **C# (Spark.NET)** | `%%csharp` | .NET pour Spark |
| **SparkR** | `%%sparkr` | R avec Spark |

### Structure d'un Notebook

```python
# %%pyspark
# Cell 1: Configuration
from pyspark.sql import SparkSession
from pyspark.sql.functions import *

spark = SparkSession.builder.getOrCreate()

# %%pyspark
# Cell 2: Lecture des données
df = spark.read \
    .format("parquet") \
    .load("abfss://data@datalake.dfs.core.windows.net/raw/sales/")

df.printSchema()

# %%sql
-- Cell 3: Exploration SQL
SELECT 
    date,
    product_category,
    SUM(amount) as total_sales
FROM sales_view
GROUP BY date, product_category
ORDER BY total_sales DESC
LIMIT 10

# %%pyspark
# Cell 4: Transformation
df_transformed = df \
    .withColumn("year", year("date")) \
    .withColumn("month", month("date")) \
    .groupBy("year", "month", "category") \
    .agg(
        sum("amount").alias("total_amount"),
        count("*").alias("transaction_count"),
        avg("amount").alias("avg_amount")
    )

# %%pyspark
# Cell 5: Écriture
df_transformed.write \
    .format("delta") \
    .mode("overwrite") \
    .partitionBy("year", "month") \
    .save("abfss://data@datalake.dfs.core.windows.net/curated/sales_monthly/")
```

### MSSparkUtils (Équivalent dbutils)

```python
# File System Operations
from notebookutils import mssparkutils

# Lister les fichiers
files = mssparkutils.fs.ls("abfss://container@account.dfs.core.windows.net/")
for file in files:
    print(f"{file.name} - {file.size}")

# Copier
mssparkutils.fs.cp(
    "abfss://src@account.dfs.core.windows.net/file.csv",
    "abfss://dest@account.dfs.core.windows.net/file.csv"
)

# Supprimer
mssparkutils.fs.rm("abfss://container@account.dfs.core.windows.net/temp/", recurse=True)

# Mount (si nécessaire)
mssparkutils.fs.mount(
    "abfss://container@account.dfs.core.windows.net/",
    "/mnt/data",
    {"linkedService": "ls_adls"}
)

# Secrets
password = mssparkutils.credentials.getSecretWithLS("KeyVaultLinkedService", "db-password")

# Notebook Orchestration
result = mssparkutils.notebook.run("./child-notebook", 3600, {"param1": "value1"})
```

### Widgets et Paramètres

```python
# Définir des paramètres pour le notebook
# Via %%configure ou UI

# Récupérer les paramètres passés au notebook
from notebookutils import mssparkutils

# Si passé via pipeline ou notebook.run()
date_param = spark.conf.get("spark.synapse.notebook.args.date", "2024-01-01")

# Ou via widgets (Synapse ne supporte pas directement les widgets comme Databricks)
# Utiliser des parameters dans %%configure
```

### Visualisation Intégrée

```python
# Synapse offre des visualisations natives
# Sélectionner "Chart" dans la cellule après exécution

# Ou utiliser displayHTML
displayHTML("""
<h2>Sales Dashboard</h2>
<p>Total: $1,234,567</p>
""")

# Utiliser matplotlib/seaborn
import matplotlib.pyplot as plt
import seaborn as sns

# Convertir en Pandas pour visualisation
pdf = df.select("category", "amount").toPandas()

plt.figure(figsize=(10, 6))
sns.barplot(data=pdf, x="category", y="amount")
plt.title("Sales by Category")
plt.show()
```

---

## 🔗 Data Integration

### Linked Services

```python
# Accès via Linked Service
df = spark.read \
    .format("parquet") \
    .synapsesql("SELECT * FROM dbo.customers") \  # SQL Pool
    .load()

# Via JDBC avec Linked Service
jdbc_url = "jdbc:sqlserver://server.database.windows.net:1433;database=mydb"
df = spark.read \
    .format("jdbc") \
    .option("url", jdbc_url) \
    .option("dbtable", "sales.orders") \
    .option("authentication", "ActiveDirectoryServicePrincipal") \
    .option("AADSecurePrincipalId", sp_id) \
    .option("AADSecurePrincipalSecret", mssparkutils.credentials.getSecret(...)) \
    .load()
```

### Synapse Link pour Cosmos DB

```python
# Lire depuis Cosmos DB via Synapse Link (pas d'ETL nécessaire!)
df_cosmos = spark.read \
    .format("cosmos.olap") \
    .option("spark.synapse.linkedService", "CosmosDbLinkedService") \
    .option("spark.cosmos.container", "orders") \
    .load()

# Transformations
df_aggregated = df_cosmos \
    .groupBy("region") \
    .agg(sum("amount").alias("total"))

# Pas de sync nécessaire - données analytiques en temps réel!
```

### Écriture vers SQL Pool

```python
# OPTION 1: Via JDBC
df.write \
    .format("jdbc") \
    .option("url", sql_pool_url) \
    .option("dbtable", "staging.processed_data") \
    .option("dbTable", "staging.processed_data") \
    .mode("overwrite") \
    .save()

# OPTION 2: Via Synapse Connector (recommandé - plus rapide)
df.write \
    .format("com.databricks.spark.sqldw") \
    .option("url", sql_dw_url) \
    .option("tempDir", "abfss://temp@storage.dfs.core.windows.net/staging") \
    .option("forwardSparkAzureStorageCredentials", "true") \
    .option("dbTable", "dbo.processed_data") \
    .mode("overwrite") \
    .save()

# OPTION 3: Via synapsesql() (Synapse-specific)
df.write.synapsesql(
    "dedicated_pool.dbo.processed_data",
    Constants.INTERNAL,
    mode="overwrite"
)
```

---

## 🗄️ Lake Database

### Qu'est-ce qu'un Lake Database ?

Un **Lake Database** permet de créer des tables sur le Data Lake avec métadonnées partagées entre Spark et SQL Serverless.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        LAKE DATABASE                                     │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│                     ┌─────────────────────┐                             │
│                     │   LAKE DATABASE     │                             │
│                     │   "sales_db"        │                             │
│                     └──────────┬──────────┘                             │
│                                │                                        │
│           ┌────────────────────┼────────────────────┐                  │
│           │                    │                    │                  │
│           ▼                    ▼                    ▼                  │
│   ┌───────────────┐   ┌───────────────┐   ┌───────────────┐           │
│   │    TABLE      │   │    TABLE      │   │    TABLE      │           │
│   │   orders      │   │   customers   │   │   products    │           │
│   │  (Parquet)    │   │   (Delta)     │   │   (CSV)       │           │
│   └───────┬───────┘   └───────┬───────┘   └───────┬───────┘           │
│           │                   │                   │                    │
│           └───────────────────┼───────────────────┘                    │
│                               │                                        │
│                               ▼                                        │
│           ┌─────────────────────────────────────────────┐              │
│           │            AZURE DATA LAKE GEN2             │              │
│           │                                             │              │
│           │  /sales_db/orders/*.parquet                │              │
│           │  /sales_db/customers/_delta_log/           │              │
│           │  /sales_db/products/*.csv                  │              │
│           │                                             │              │
│           └─────────────────────────────────────────────┘              │
│                                                                         │
│  ACCESSIBLE VIA:                                                        │
│  ├── Spark SQL: SELECT * FROM sales_db.orders                          │
│  ├── Serverless SQL: SELECT * FROM sales_db.dbo.orders                │
│  └── External tools via Serverless endpoint                            │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Créer un Lake Database

```sql
-- Via Spark SQL
CREATE DATABASE IF NOT EXISTS sales_lake;

USE sales_lake;

-- Table managée (données dans le storage default)
CREATE TABLE orders (
    order_id BIGINT,
    customer_id BIGINT,
    amount DECIMAL(10, 2),
    order_date DATE
) USING DELTA;

-- Table externe (données dans un path spécifique)
CREATE TABLE customers
USING PARQUET
LOCATION 'abfss://data@datalake.dfs.core.windows.net/customers/';

-- Voir les tables
SHOW TABLES;

-- Décrire une table
DESCRIBE TABLE EXTENDED orders;
```

### Accès Cross-Engine

```python
# Spark: Écrire une table
df.write.format("delta").saveAsTable("sales_lake.daily_summary")

# Serverless SQL: Lire la même table
# (via le endpoint Serverless SQL)
# SELECT * FROM sales_lake.dbo.daily_summary

# Cette interopérabilité est unique à Synapse!
```

---

## 🔄 Pipelines et Orchestration

### Activité Spark dans Pipeline

```json
{
    "name": "SparkTransformation",
    "type": "SynapseNotebook",
    "dependsOn": [],
    "policy": {
        "timeout": "7.00:00:00",
        "retry": 2,
        "retryIntervalInSeconds": 30
    },
    "typeProperties": {
        "notebook": {
            "referenceName": "etl_transform",
            "type": "NotebookReference"
        },
        "parameters": {
            "date": {
                "value": {
                    "value": "@pipeline().parameters.processing_date",
                    "type": "Expression"
                },
                "type": "string"
            },
            "source_path": {
                "value": "@pipeline().parameters.source_path",
                "type": "string"
            }
        },
        "sparkPool": {
            "referenceName": "spark-pool-medium",
            "type": "BigDataPoolReference"
        },
        "conf": {
            "spark.dynamicAllocation.enabled": "true"
        }
    }
}
```

### Pipeline ETL Complet

```
┌─────────────────────────────────────────────────────────────────────────┐
│                      SYNAPSE PIPELINE EXAMPLE                            │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌──────────────┐                                                       │
│  │   Trigger    │   (Scheduled: Daily 6:00 AM)                         │
│  └──────┬───────┘                                                       │
│         │                                                               │
│         ▼                                                               │
│  ┌──────────────┐                                                       │
│  │  Copy Data   │   (Landing → Raw)                                    │
│  │  Activity    │                                                       │
│  └──────┬───────┘                                                       │
│         │                                                               │
│         ▼                                                               │
│  ┌──────────────┐                                                       │
│  │   Notebook   │   (Raw → Curated)                                    │
│  │   Activity   │   Spark transformations                              │
│  │              │   Data quality checks                                │
│  └──────┬───────┘                                                       │
│         │                                                               │
│    ┌────┴────┐                                                         │
│    │         │                                                         │
│    ▼         ▼                                                         │
│ ┌──────┐  ┌──────┐                                                     │
│ │Delta │  │ SQL  │   (Parallel writes)                                │
│ │Lake  │  │ Pool │                                                     │
│ └──┬───┘  └──┬───┘                                                     │
│    │         │                                                         │
│    └────┬────┘                                                         │
│         │                                                               │
│         ▼                                                               │
│  ┌──────────────┐                                                       │
│  │   Stored     │   (Refresh aggregates)                               │
│  │  Procedure   │                                                       │
│  └──────┬───────┘                                                       │
│         │                                                               │
│         ▼                                                               │
│  ┌──────────────┐                                                       │
│  │    Web       │   (Notification)                                     │
│  │  Activity    │                                                       │
│  └──────────────┘                                                       │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Passer des Paramètres

```python
# Dans le notebook, récupérer les paramètres du pipeline
from notebookutils import mssparkutils

# Méthode 1: Via spark.conf
processing_date = spark.conf.get("spark.synapse.notebook.args.date", "2024-01-01")
source_path = spark.conf.get("spark.synapse.notebook.args.source_path", "/default/")

# Méthode 2: Via variable du notebook (si paramètre nommé)
# Le paramètre apparaît comme variable dans le notebook
print(f"Processing date: {date}")
print(f"Source: {source_path}")

# Retourner une valeur au pipeline
mssparkutils.notebook.exit(f"Processed {record_count} records")
```

---

## ⚡ Performance

### Optimisations Spark

```python
# Configuration optimisée pour Synapse
spark.conf.set("spark.sql.adaptive.enabled", "true")
spark.conf.set("spark.sql.adaptive.coalescePartitions.enabled", "true")
spark.conf.set("spark.sql.adaptive.localShuffleReader.enabled", "true")
spark.conf.set("spark.sql.adaptive.skewJoin.enabled", "true")

# Partitionnement optimal
spark.conf.set("spark.sql.shuffle.partitions", "auto")  # AQE décide

# Cache pour datasets réutilisés
df.cache()  # Memory
df.persist(StorageLevel.DISK_ONLY)  # Disk si mémoire limitée

# Broadcast pour petites tables
from pyspark.sql.functions import broadcast
result = large_df.join(broadcast(small_df), "key")
```

### Delta Lake Optimizations

```python
# Activer les optimisations Delta
spark.conf.set("spark.databricks.delta.optimizeWrite.enabled", "true")
spark.conf.set("spark.databricks.delta.autoCompact.enabled", "true")

# Z-Ordering pour queries filtrées
spark.sql("""
    OPTIMIZE delta.`abfss://data@lake.dfs.core.windows.net/sales/`
    ZORDER BY (date, region)
""")

# Vacuum les anciens fichiers
spark.sql("""
    VACUUM delta.`abfss://data@lake.dfs.core.windows.net/sales/`
    RETAIN 168 HOURS
""")
```

### Hyperspace (Index)

```python
# Hyperspace est disponible dans Synapse pour indexation
from hyperspace import Hyperspace

hs = Hyperspace(spark)

# Créer un index
hs.createIndex(df, IndexConfig("idx_customer", ["customer_id"], ["name", "email"]))

# Activer l'utilisation des index
spark.enableHyperspace()

# Les queries utiliseront automatiquement les index
df.filter("customer_id = 123").show()
```

### Recommandations Pool Size

| Workload | Node Size | Min Nodes | Max Nodes |
|----------|-----------|-----------|-----------|
| **Dev/Test** | Small | 3 | 5 |
| **ETL Light** | Medium | 3 | 10 |
| **ETL Heavy** | Large | 5 | 20 |
| **ML Training** | XLarge | 5 | 50 |
| **Streaming** | Medium | 5 | 20 |

---

## 🔒 Sécurité

### Authentification

| Méthode | Use Case |
|---------|----------|
| **Azure AD** | Users, Interactive |
| **Managed Identity** | Service-to-Service |
| **Service Principal** | Automation |
| **SAS Token** | Accès temporaire Storage |

### Accès au Storage

```python
# Option 1: Linked Service (recommandé)
df = spark.read.load("abfss://container@account.dfs.core.windows.net/path",
                     format="parquet",
                     linkedService="MyStorageLinkedService")

# Option 2: Workspace Managed Identity (automatique pour primary storage)
df = spark.read.parquet("abfss://container@primary-storage.dfs.core.windows.net/path")

# Option 3: Service Principal explicite
spark.conf.set("fs.azure.account.auth.type.account.dfs.core.windows.net", "OAuth")
spark.conf.set("fs.azure.account.oauth.provider.type.account.dfs.core.windows.net",
               "org.apache.hadoop.fs.azurebfs.oauth2.ClientCredsTokenProvider")
spark.conf.set("fs.azure.account.oauth2.client.id.account.dfs.core.windows.net", client_id)
spark.conf.set("fs.azure.account.oauth2.client.secret.account.dfs.core.windows.net", 
               mssparkutils.credentials.getSecret("keyvault", "sp-secret"))
spark.conf.set("fs.azure.account.oauth2.client.endpoint.account.dfs.core.windows.net",
               f"https://login.microsoftonline.com/{tenant_id}/oauth2/token")
```

### RBAC Synapse

| Role | Permissions |
|------|-------------|
| **Synapse Administrator** | Full control |
| **Synapse SQL Administrator** | SQL Pools management |
| **Synapse Spark Administrator** | Spark Pools management |
| **Synapse Contributor** | Create/manage resources |
| **Synapse User** | Execute notebooks/pipelines |
| **Synapse Artifact Publisher** | Publish pipelines |

### Data Exfiltration Protection

```bash
# Activer la protection contre l'exfiltration
az synapse workspace update \
    --resource-group rg-analytics \
    --name synapse-workspace \
    --enable-data-exfiltration-protection true
```

---

## ✅ Bonnes Pratiques

### 1. Organisation du Workspace

```
Synapse Workspace Structure:
│
├── Notebooks/
│   ├── Development/
│   │   └── {user}/
│   ├── Shared/
│   │   ├── bronze/      # Ingestion
│   │   ├── silver/      # Transformation
│   │   └── gold/        # Aggregation
│   └── Libraries/
│       └── common/      # Fonctions partagées
│
├── SQL Scripts/
│   ├── DDL/
│   ├── Queries/
│   └── Stored Procedures/
│
├── Pipelines/
│   ├── Ingestion/
│   ├── Transformation/
│   └── Publishing/
│
└── Spark Pools/
    ├── dev-small
    ├── staging-medium
    └── prod-large
```

### 2. Gestion des Pools

```
Pool Strategy:
│
├── DEV Pool
│   ├── Size: Small (4 vCores)
│   ├── Nodes: 3-5
│   ├── Auto-pause: 15 minutes
│   └── Purpose: Development, testing
│
├── STAGING Pool
│   ├── Size: Medium (8 vCores)
│   ├── Nodes: 3-10
│   ├── Auto-pause: 30 minutes
│   └── Purpose: Integration testing
│
└── PROD Pool
    ├── Size: Large (16 vCores)
    ├── Nodes: 5-20
    ├── Auto-pause: Disabled
    └── Purpose: Production workloads
```

### 3. Data Lake Organization

```
Data Lake Structure (Medallion):
│
├── /raw/                    # Bronze: données brutes
│   ├── source1/
│   │   └── yyyy/mm/dd/
│   └── source2/
│       └── yyyy/mm/dd/
│
├── /curated/               # Silver: données nettoyées
│   ├── domain1/
│   │   └── table1/         # Delta format
│   └── domain2/
│       └── table2/
│
├── /analytics/             # Gold: données agrégées
│   ├── reports/
│   └── ml_features/
│
└── /temp/                  # Staging temporaire
    └── {session_id}/
```

### 4. Error Handling

```python
from notebookutils import mssparkutils
import logging

def run_transformation():
    try:
        # Transformation logic
        df = spark.read.format("delta").load(source_path)
        
        # Data quality checks
        if df.count() == 0:
            raise ValueError("No data found in source")
        
        # Transform
        result = transform(df)
        
        # Write
        result.write.format("delta").mode("overwrite").save(target_path)
        
        return {"status": "success", "records": result.count()}
        
    except Exception as e:
        logging.error(f"Transformation failed: {str(e)}")
        mssparkutils.notebook.exit(f"FAILED: {str(e)}")
        raise

# Exécution avec retry dans pipeline (géré par pipeline policy)
result = run_transformation()
mssparkutils.notebook.exit(str(result))
```

---

## 📊 Monitoring

### Métriques Spark Pool

| Métrique | Description |
|----------|-------------|
| **vCore Hours** | Consommation compute |
| **Memory Usage** | Utilisation mémoire |
| **Active Executors** | Nombre d'executors actifs |
| **Failed Tasks** | Tâches échouées |
| **Shuffle Read/Write** | I/O shuffle |

### Monitoring dans Synapse Studio

```
Synapse Studio → Monitor → Apache Spark applications
│
├── Running applications
├── Completed applications
│   ├── Duration
│   ├── Data read/written
│   └── Spark UI link
└── Failed applications
    └── Error details
```

### Spark History Server

```python
# Accéder au Spark History Server
# Synapse Studio → Monitor → Apache Spark applications → [App] → Spark UI

# Éléments à surveiller:
# - Jobs: Durée, Stages
# - Stages: Tasks, Shuffle
# - Storage: Cached data
# - Environment: Configuration
# - Executors: Memory, Tasks
# - SQL: Query plans
```

### Alertes

```bash
# Créer une alerte sur l'utilisation du pool
az monitor metrics alert create \
    --name "spark-pool-high-usage" \
    --resource-group rg-analytics \
    --scopes "/subscriptions/{sub}/resourceGroups/rg/providers/Microsoft.Synapse/workspaces/ws/bigDataPools/spark-pool" \
    --condition "avg CoreCount > 50" \
    --window-size 15m \
    --action-group ag-alerts
```

---

## 📝 Checklist Entretien

```
┌─────────────────────────────────────────────────────────────────────────┐
│                 CHECKLIST ENTRETIEN SYNAPSE SPARK                        │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  CONCEPTS DE BASE:                                                       │
│  □ Qu'est-ce que Synapse Analytics ?                                    │
│    → Service analytique unifié (DWH + Spark + Pipelines)                │
│  □ Différence avec Databricks ?                                         │
│    → Synapse = intégration SQL, Databricks = spécialisé Big Data/ML    │
│  □ Qu'est-ce qu'un Spark Pool ?                                         │
│    → Cluster Spark managé dans Synapse                                  │
│                                                                          │
│  ARCHITECTURE:                                                           │
│  □ Composants Synapse ?                                                 │
│    → Dedicated SQL, Serverless SQL, Spark Pools, Pipelines             │
│  □ Primary Storage ?                                                    │
│    → ADLS Gen2 lié au workspace                                         │
│  □ Lake Database ?                                                      │
│    → Tables sur Data Lake accessibles via Spark ET SQL Serverless      │
│                                                                          │
│  SPARK POOLS:                                                            │
│  □ Node sizes disponibles ?                                             │
│    → Small (4 vCore) à XXLarge (64 vCore)                              │
│  □ Auto-scale ?                                                         │
│    → Min/Max nodes, scale automatique                                   │
│  □ Auto-pause ?                                                         │
│    → Pause après X minutes d'inactivité                                 │
│                                                                          │
│  DATA INTEGRATION:                                                       │
│  □ Synapse Link ?                                                       │
│    → Connexion temps réel vers Cosmos DB/Dataverse sans ETL            │
│  □ Comment écrire vers SQL Pool ?                                       │
│    → synapsesql(), JDBC, ou Synapse Connector                          │
│  □ MSSparkUtils ?                                                       │
│    → Équivalent dbutils (fs, credentials, notebook.run)                │
│                                                                          │
│  NOTEBOOKS:                                                              │
│  □ Langages supportés ?                                                 │
│    → PySpark, Spark SQL, Scala, C# (.NET), SparkR                      │
│  □ Comment passer des paramètres ?                                      │
│    → Via pipeline parameters ou %%configure                             │
│                                                                          │
│  DELTA LAKE:                                                             │
│  □ Support Delta dans Synapse ?                                         │
│    → Oui, natif dans Spark pools                                        │
│  □ Optimisations Delta ?                                                │
│    → OPTIMIZE, VACUUM, Z-ORDER, auto-compact                           │
│                                                                          │
│  SÉCURITÉ:                                                               │
│  □ Authentification Storage ?                                           │
│    → Managed Identity, Service Principal, Linked Services              │
│  □ Data exfiltration protection ?                                       │
│    → Oui, configurable au niveau workspace                              │
│                                                                          │
│  PERFORMANCE:                                                            │
│  □ Hyperspace ?                                                         │
│    → Framework d'indexation pour Spark                                  │
│  □ AQE (Adaptive Query Execution) ?                                     │
│    → Optimisation runtime des plans Spark                               │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Ressources

| Ressource | Lien |
|-----------|------|
| Documentation Synapse | [docs.microsoft.com/azure/synapse-analytics](https://docs.microsoft.com/azure/synapse-analytics) |
| Spark in Synapse | [docs.microsoft.com/azure/synapse-analytics/spark](https://docs.microsoft.com/azure/synapse-analytics/spark/apache-spark-overview) |
| Delta Lake Synapse | [docs.microsoft.com/azure/synapse-analytics/spark/apache-spark-delta-lake-overview](https://docs.microsoft.com/azure/synapse-analytics/spark/apache-spark-delta-lake-overview) |
| MSSparkUtils | [docs.microsoft.com/azure/synapse-analytics/spark/microsoft-spark-utilities](https://docs.microsoft.com/azure/synapse-analytics/spark/microsoft-spark-utilities) |

---

<div align="center">

**Synapse Spark = Spark + SQL + Pipelines = Analytique Unifiée 🌊**

</div>