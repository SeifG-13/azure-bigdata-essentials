# ⚡ Azure Databricks - Guide Complet

> **Plateforme Apache Spark unifiée pour le Big Data et le Machine Learning**

[![Azure](https://img.shields.io/badge/Azure-Databricks-FF3621?style=for-the-badge&logo=databricks&logoColor=white)](https://azure.microsoft.com/services/databricks/)

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Concepts Clés](#-concepts-clés)
- [Architecture](#-architecture)
- [Workspace et Organisation](#-workspace-et-organisation)
- [Clusters](#-clusters)
- [Notebooks](#-notebooks)
- [Delta Lake](#-delta-lake)
- [Unity Catalog](#-unity-catalog)
- [Jobs et Workflows](#-jobs-et-workflows)
- [Spark sur Databricks](#-spark-sur-databricks)
- [MLflow et Machine Learning](#-mlflow-et-machine-learning)
- [SQL Analytics](#-sql-analytics)
- [Sécurité](#-sécurité)
- [Bonnes Pratiques](#-bonnes-pratiques)
- [Erreurs Courantes](#-erreurs-courantes)
- [Monitoring](#-monitoring)
- [Checklist Entretien](#-checklist-entretien)

---

## 🎯 Vue d'ensemble

### Qu'est-ce qu'Azure Databricks ?

Azure Databricks est une plateforme d'analytique **Big Data** et de **Machine Learning** basée sur **Apache Spark**, optimisée pour Azure. C'est un service first-party développé en collaboration entre Microsoft et Databricks.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                       AZURE DATABRICKS PLATFORM                          │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                      UNIFIED ANALYTICS                           │   │
│  │                                                                  │   │
│  │   ┌───────────┐  ┌───────────┐  ┌───────────┐  ┌───────────┐   │   │
│  │   │   Data    │  │   Data    │  │  Machine  │  │    SQL    │   │   │
│  │   │Engineering│  │  Science  │  │  Learning │  │ Analytics │   │   │
│  │   └─────┬─────┘  └─────┬─────┘  └─────┬─────┘  └─────┬─────┘   │   │
│  │         │              │              │              │          │   │
│  │         └──────────────┴──────────────┴──────────────┘          │   │
│  │                              │                                   │   │
│  │                              ▼                                   │   │
│  │         ┌─────────────────────────────────────────┐             │   │
│  │         │         DATABRICKS RUNTIME              │             │   │
│  │         │   ┌─────────┐  ┌─────────┐  ┌───────┐  │             │   │
│  │         │   │  Spark  │  │  Delta  │  │MLflow │  │             │   │
│  │         │   │ Engine  │  │  Lake   │  │       │  │             │   │
│  │         │   └─────────┘  └─────────┘  └───────┘  │             │   │
│  │         └─────────────────────────────────────────┘             │   │
│  │                              │                                   │   │
│  └──────────────────────────────┼───────────────────────────────────┘   │
│                                 │                                       │
│  ┌──────────────────────────────┼───────────────────────────────────┐   │
│  │                     AZURE INFRASTRUCTURE                          │   │
│  │                              │                                    │   │
│  │   ┌──────────┐  ┌───────────▼───────────┐  ┌──────────────────┐  │   │
│  │   │  Azure   │  │   Virtual Machines    │  │   Azure Data     │  │   │
│  │   │   AD     │  │   (Clusters)          │  │   Lake Storage   │  │   │
│  │   └──────────┘  └───────────────────────┘  └──────────────────┘  │   │
│  │                                                                   │   │
│  └───────────────────────────────────────────────────────────────────┘   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Composants Principaux

| Composant | Description |
|-----------|-------------|
| **Workspace** | Environnement collaboratif pour notebooks, clusters, jobs |
| **Clusters** | Ressources compute Spark (VMs managées) |
| **Notebooks** | Interface interactive (Python, Scala, SQL, R) |
| **Delta Lake** | Format de stockage optimisé avec ACID |
| **MLflow** | Plateforme MLOps intégrée |
| **Unity Catalog** | Gouvernance de données unifiée |
| **SQL Warehouses** | Compute optimisé pour SQL analytics |
| **Jobs** | Orchestration de workflows |

### Cas d'Usage

| Cas d'Usage | Description |
|-------------|-------------|
| **ETL/ELT** | Pipelines de transformation de données à grande échelle |
| **Data Lake** | Construction de lakehouse avec Delta Lake |
| **Machine Learning** | Training et déploiement de modèles ML |
| **Real-time Analytics** | Streaming avec Structured Streaming |
| **BI & Reporting** | SQL Analytics et dashboards |
| **Data Science** | Exploration et analyse collaborative |

### Databricks vs Spark Open Source

| Aspect | Spark OSS | Azure Databricks |
|--------|-----------|------------------|
| **Gestion** | Self-managed | Fully managed |
| **Performance** | Standard | Optimisé (3-5x faster) |
| **Delta Lake** | Add-on | Natif |
| **Collaboration** | Manuel | Notebooks partagés |
| **MLOps** | Setup manuel | MLflow intégré |
| **Governance** | DIY | Unity Catalog |
| **Auto-scaling** | Configuration | Automatique |
| **Support** | Community | Enterprise |

---

## 🔑 Concepts Clés

### Hiérarchie des Ressources

```
Azure Subscription
    └── Resource Group
            └── Databricks Workspace
                    ├── Clusters
                    │   ├── All-Purpose Clusters
                    │   └── Job Clusters
                    ├── SQL Warehouses
                    ├── Notebooks
                    ├── Repos (Git)
                    ├── Jobs/Workflows
                    ├── Delta Tables
                    └── Unity Catalog
                            ├── Catalogs
                            │   └── Schemas
                            │       └── Tables/Views
                            └── External Locations
```

### Terminologie Essentielle

| Terme | Description |
|-------|-------------|
| **Workspace** | Conteneur logique pour toutes les ressources Databricks |
| **Cluster** | Ensemble de VMs pour exécuter Spark |
| **Driver** | Nœud maître qui coordonne l'exécution |
| **Worker** | Nœuds qui exécutent les tâches |
| **DBU** | Databricks Unit - unité de facturation |
| **Runtime** | Version packagée de Spark + librairies |
| **Delta Table** | Table avec support ACID sur Data Lake |
| **Catalog** | Conteneur de métadonnées (Unity Catalog) |

### Databricks Runtime Versions

| Runtime | Spark Version | Use Case |
|---------|---------------|----------|
| **Standard** | Varie | General purpose |
| **ML Runtime** | + ML libs | Machine Learning |
| **Photon Runtime** | + Photon Engine | SQL/ETL optimisé |
| **GPU Runtime** | + GPU support | Deep Learning |

---

## 🏗️ Architecture

### Architecture Globale

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE DATABRICKS ARCHITECTURE                         │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                     CONTROL PLANE (Databricks)                   │   │
│  │                                                                  │   │
│  │   ┌────────────┐  ┌────────────┐  ┌────────────┐               │   │
│  │   │  Workspace │  │   Cluster  │  │    Job     │               │   │
│  │   │  Manager   │  │  Manager   │  │  Scheduler │               │   │
│  │   └────────────┘  └────────────┘  └────────────┘               │   │
│  │                                                                  │   │
│  │   ┌────────────┐  ┌────────────┐  ┌────────────┐               │   │
│  │   │   Unity    │  │  Secrets   │  │    REST    │               │   │
│  │   │  Catalog   │  │  Manager   │  │    APIs    │               │   │
│  │   └────────────┘  └────────────┘  └────────────┘               │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                              │                                          │
│                              │ Management                               │
│                              ▼                                          │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                    DATA PLANE (Azure Subscription)               │   │
│  │                                                                  │   │
│  │   ┌───────────────────────────────────────────────────────────┐ │   │
│  │   │                  VIRTUAL NETWORK                           │ │   │
│  │   │                                                            │ │   │
│  │   │   ┌─────────────────────────────────────────────────────┐ │ │   │
│  │   │   │              DATABRICKS CLUSTER                      │ │ │   │
│  │   │   │                                                      │ │ │   │
│  │   │   │   ┌─────────┐    ┌─────────┐    ┌─────────┐        │ │ │   │
│  │   │   │   │ Driver  │    │ Worker  │    │ Worker  │        │ │ │   │
│  │   │   │   │  Node   │    │  Node   │    │  Node   │        │ │ │   │
│  │   │   │   │         │    │         │    │         │        │ │ │   │
│  │   │   │   │ Spark   │◄──▶│ Spark   │◄──▶│ Spark   │        │ │ │   │
│  │   │   │   │ Driver  │    │Executor │    │Executor │        │ │ │   │
│  │   │   │   └─────────┘    └─────────┘    └─────────┘        │ │ │   │
│  │   │   │                                                      │ │ │   │
│  │   │   └─────────────────────────────────────────────────────┘ │ │   │
│  │   │                            │                               │ │   │
│  │   └────────────────────────────┼───────────────────────────────┘ │   │
│  │                                │                                  │   │
│  │   ┌────────────────────────────▼───────────────────────────────┐ │   │
│  │   │                    AZURE STORAGE                            │ │   │
│  │   │                                                             │ │   │
│  │   │   ┌───────────────┐   ┌───────────────┐                    │ │   │
│  │   │   │  ADLS Gen2    │   │  Blob Storage │                    │ │   │
│  │   │   │  (Data Lake)  │   │  (DBFS Root)  │                    │ │   │
│  │   │   └───────────────┘   └───────────────┘                    │ │   │
│  │   │                                                             │ │   │
│  │   └─────────────────────────────────────────────────────────────┘ │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Control Plane vs Data Plane

| Aspect | Control Plane | Data Plane |
|--------|---------------|------------|
| **Géré par** | Databricks | Client Azure subscription |
| **Contient** | Web app, APIs, metadata | Clusters, Storage |
| **Réseau** | Databricks-managed | Customer VNet |
| **Données** | Métadonnées uniquement | Données client |

---

## 🏢 Workspace et Organisation

### Types de Workspaces

| Type | Description | Use Case |
|------|-------------|----------|
| **Standard** | Features de base | Dev, small teams |
| **Premium** | + RBAC, Audit logs, Unity Catalog | Enterprise |
| **Trial** | 14 jours gratuit | Évaluation |

### Organisation Recommandée

```
Enterprise Setup:
│
├── Workspace: DEV
│   ├── Clusters: dev-cluster (auto-terminate: 30min)
│   ├── Notebooks: /Users/{user}/dev/
│   └── Jobs: dev-pipelines
│
├── Workspace: STAGING
│   ├── Clusters: staging-cluster
│   ├── Notebooks: /Repos/staging/
│   └── Jobs: staging-pipelines
│
└── Workspace: PROD
    ├── Clusters: prod-cluster (high availability)
    ├── Notebooks: /Repos/prod/
    └── Jobs: prod-pipelines (scheduled)
```

### Créer un Workspace (CLI)

```bash
# Créer un workspace Databricks
az databricks workspace create \
    --resource-group rg-bigdata \
    --name dbw-analytics \
    --location westeurope \
    --sku premium \
    --enable-no-public-ip false

# Avec VNet injection
az databricks workspace create \
    --resource-group rg-bigdata \
    --name dbw-analytics \
    --location westeurope \
    --sku premium \
    --vnet-address-prefix 10.1 \
    --private-subnet-name private-subnet \
    --public-subnet-name public-subnet
```

---

## 💻 Clusters

### Types de Clusters

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         CLUSTER TYPES                                    │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ALL-PURPOSE CLUSTER                    JOB CLUSTER                     │
│  ───────────────────                    ───────────                     │
│                                                                         │
│  ┌─────────────────────┐               ┌─────────────────────┐         │
│  │                     │               │                     │         │
│  │  - Notebooks        │               │  - Jobs uniquement  │         │
│  │  - Interactive      │               │  - Créé à la demande│         │
│  │  - Partagé          │               │  - Détruit après job│         │
│  │  - Long-running     │               │  - Optimisé coût    │         │
│  │                     │               │                     │         │
│  │  Use: Dev, Explore  │               │  Use: Production    │         │
│  │                     │               │                     │         │
│  └─────────────────────┘               └─────────────────────┘         │
│                                                                         │
│  SQL WAREHOUSE                          SERVERLESS                      │
│  ─────────────                          ──────────                      │
│                                                                         │
│  ┌─────────────────────┐               ┌─────────────────────┐         │
│  │                     │               │                     │         │
│  │  - SQL Analytics    │               │  - Auto-provisioned │         │
│  │  - BI Tools         │               │  - No cluster mgmt  │         │
│  │  - Optimisé requêtes│               │  - Pay per use      │         │
│  │                     │               │                     │         │
│  │  Use: Dashboards,BI │               │  Use: Variable load │         │
│  │                     │               │                     │         │
│  └─────────────────────┘               └─────────────────────┘         │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Configuration d'un Cluster

```json
{
    "cluster_name": "analytics-cluster",
    "spark_version": "13.3.x-scala2.12",
    "node_type_id": "Standard_DS3_v2",
    "driver_node_type_id": "Standard_DS3_v2",
    "num_workers": 4,
    "autoscale": {
        "min_workers": 2,
        "max_workers": 8
    },
    "auto_termination_minutes": 60,
    "spark_conf": {
        "spark.databricks.delta.preview.enabled": "true",
        "spark.sql.shuffle.partitions": "auto"
    },
    "spark_env_vars": {
        "ENVIRONMENT": "production"
    },
    "custom_tags": {
        "project": "analytics",
        "cost-center": "data-team"
    }
}
```

### Sélection des VM Types

| Workload | VM Type Recommandé | Caractéristiques |
|----------|-------------------|------------------|
| **General** | Standard_DS3_v2 | Balanced |
| **Memory-intensive** | Standard_E8s_v3 | High memory |
| **Compute-intensive** | Standard_F8s_v2 | High CPU |
| **ML/Deep Learning** | Standard_NC6s_v3 | GPU |
| **Cost-optimized** | Standard_D4s_v3 | Spot instances |

### Auto-scaling

```python
# Configuration auto-scaling optimale
{
    "autoscale": {
        "min_workers": 2,      # Minimum pour HA
        "max_workers": 20      # Maximum selon workload
    },
    "auto_termination_minutes": 30,  # Dev: 30, Prod: disable
    
    # Spark config pour auto-scale
    "spark_conf": {
        "spark.databricks.cluster.profile": "singleNode",  # ou "serverless"
        "spark.dynamicAllocation.enabled": "true",
        "spark.dynamicAllocation.minExecutors": "2",
        "spark.dynamicAllocation.maxExecutors": "20"
    }
}
```

### Cluster Pools

Les **Cluster Pools** réduisent le temps de démarrage en gardant des VMs en idle :

```python
# Créer un pool
pool_config = {
    "instance_pool_name": "analytics-pool",
    "node_type_id": "Standard_DS3_v2",
    "min_idle_instances": 2,
    "max_capacity": 50,
    "idle_instance_autotermination_minutes": 30,
    "preloaded_spark_versions": ["13.3.x-scala2.12"]
}
```

---

## 📓 Notebooks

### Langages Supportés

| Langage | Magic Command | Use Case |
|---------|---------------|----------|
| **Python** | `%python` (default) | Data Engineering, ML |
| **SQL** | `%sql` | Queries, Exploration |
| **Scala** | `%scala` | Performance-critical |
| **R** | `%r` | Statistical analysis |
| **Markdown** | `%md` | Documentation |
| **Shell** | `%sh` | System commands |
| **File System** | `%fs` | DBFS operations |

### Exemple de Notebook Multi-Langages

```python
# %md
# # Sales Analysis Pipeline
# This notebook processes daily sales data

# %python
# Load data
df = spark.read.format("delta").load("/mnt/data/sales")

# %sql
-- Quick exploration
SELECT 
    region,
    SUM(amount) as total_sales
FROM sales
GROUP BY region
ORDER BY total_sales DESC

# %python
# ML Processing
from pyspark.ml.feature import VectorAssembler
assembler = VectorAssembler(inputCols=["feature1", "feature2"], outputCol="features")
transformed_df = assembler.transform(df)

# %scala
// Performance-critical transformation
val optimizedDF = spark.read.parquet("/mnt/data/large_dataset")
    .filter($"date" > "2024-01-01")
    .groupBy("category")
    .agg(sum("value").as("total"))
```

### Widgets (Paramètres)

```python
# Créer des widgets pour paramétrer les notebooks
dbutils.widgets.text("date", "2024-12-01", "Processing Date")
dbutils.widgets.dropdown("env", "dev", ["dev", "staging", "prod"], "Environment")
dbutils.widgets.multiselect("regions", "US", ["US", "EU", "APAC"], "Regions")

# Récupérer les valeurs
processing_date = dbutils.widgets.get("date")
environment = dbutils.widgets.get("env")
regions = dbutils.widgets.get("regions").split(",")

# Utiliser dans le code
df = spark.read.format("delta").load(f"/mnt/{environment}/sales")
df_filtered = df.filter(df.date == processing_date)
```

### DBUtils - Utilitaires

```python
# File System
dbutils.fs.ls("/mnt/data")
dbutils.fs.cp("/src/file.csv", "/dest/file.csv")
dbutils.fs.rm("/path/to/delete", recurse=True)
dbutils.fs.mkdirs("/new/directory")

# Secrets
password = dbutils.secrets.get(scope="my-scope", key="db-password")

# Notebook Orchestration
dbutils.notebook.run("./child-notebook", timeout_seconds=3600, arguments={"param": "value"})

# Widgets
dbutils.widgets.text("name", "default")
value = dbutils.widgets.get("name")
dbutils.widgets.remove("name")
dbutils.widgets.removeAll()

# Library Management
dbutils.library.installPyPI("pandas")
dbutils.library.restartPython()
```

---

## 🔷 Delta Lake

### Qu'est-ce que Delta Lake ?

**Delta Lake** est un format de stockage open-source qui apporte la fiabilité ACID aux Data Lakes.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         DELTA LAKE ARCHITECTURE                          │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│                      ┌─────────────────────┐                            │
│                      │    DELTA TABLE      │                            │
│                      │                     │                            │
│                      │   ┌─────────────┐   │                            │
│                      │   │Transaction  │   │  ← _delta_log/            │
│                      │   │    Log      │   │    (JSON commits)         │
│                      │   └─────────────┘   │                            │
│                      │         │           │                            │
│                      │         ▼           │                            │
│                      │   ┌─────────────┐   │                            │
│                      │   │   Parquet   │   │  ← Data files             │
│                      │   │   Files     │   │    (versioned)            │
│                      │   │ ┌───┐ ┌───┐ │   │                            │
│                      │   │ │ 1 │ │ 2 │ │   │                            │
│                      │   │ └───┘ └───┘ │   │                            │
│                      │   │ ┌───┐ ┌───┐ │   │                            │
│                      │   │ │ 3 │ │ 4 │ │   │                            │
│                      │   │ └───┘ └───┘ │   │                            │
│                      │   └─────────────┘   │                            │
│                      │                     │                            │
│                      └─────────────────────┘                            │
│                                                                         │
│  FEATURES:                                                              │
│  ├── ACID Transactions                                                  │
│  ├── Schema Enforcement & Evolution                                     │
│  ├── Time Travel (versioning)                                          │
│  ├── Unified Batch & Streaming                                         │
│  ├── Data Skipping & Z-Ordering                                        │
│  └── MERGE/UPDATE/DELETE support                                        │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Opérations Delta Lake

```python
# Créer une Delta Table
df.write.format("delta").save("/mnt/delta/events")

# Créer une table managée
df.write.format("delta").saveAsTable("events")

# Lire une Delta Table
df = spark.read.format("delta").load("/mnt/delta/events")
# ou
df = spark.table("events")

# MERGE (Upsert)
from delta.tables import DeltaTable

deltaTable = DeltaTable.forPath(spark, "/mnt/delta/events")

deltaTable.alias("target").merge(
    updates_df.alias("source"),
    "target.id = source.id"
).whenMatchedUpdate(set={
    "value": "source.value",
    "updated_at": "current_timestamp()"
}).whenNotMatchedInsert(values={
    "id": "source.id",
    "value": "source.value",
    "created_at": "current_timestamp()"
}).execute()

# UPDATE
deltaTable.update(
    condition="category = 'A'",
    set={"status": "'updated'"}
)

# DELETE
deltaTable.delete("date < '2023-01-01'")
```

### Time Travel

```python
# Lire une version spécifique
df_v1 = spark.read.format("delta").option("versionAsOf", 1).load("/mnt/delta/events")

# Lire à un timestamp
df_yesterday = spark.read.format("delta").option("timestampAsOf", "2024-12-07").load("/mnt/delta/events")

# Voir l'historique
deltaTable.history().show()

# Restaurer une version
deltaTable.restoreToVersion(5)
# ou
deltaTable.restoreToTimestamp("2024-12-07")
```

### Optimisation Delta

```python
# OPTIMIZE - Compacte les petits fichiers
spark.sql("OPTIMIZE events")

# OPTIMIZE avec Z-ORDER
spark.sql("OPTIMIZE events ZORDER BY (date, category)")

# VACUUM - Supprime les anciens fichiers
spark.sql("VACUUM events RETAIN 168 HOURS")  # 7 jours

# Auto-optimize (recommandé)
spark.conf.set("spark.databricks.delta.optimizeWrite.enabled", "true")
spark.conf.set("spark.databricks.delta.autoCompact.enabled", "true")
```

### Schema Evolution

```python
# Permettre l'ajout de colonnes
df.write.format("delta") \
    .option("mergeSchema", "true") \
    .mode("append") \
    .save("/mnt/delta/events")

# Ou pour écraser le schema
df.write.format("delta") \
    .option("overwriteSchema", "true") \
    .mode("overwrite") \
    .save("/mnt/delta/events")
```

---

## 🏛️ Unity Catalog

### Architecture Unity Catalog

```
┌─────────────────────────────────────────────────────────────────────────┐
│                      UNITY CATALOG HIERARCHY                             │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                        METASTORE                                 │   │
│  │                    (Account-level)                               │   │
│  │                                                                  │   │
│  │   ┌────────────────────────────────────────────────────────┐    │   │
│  │   │                      CATALOG                            │    │   │
│  │   │                   (e.g., "prod")                        │    │   │
│  │   │                                                         │    │   │
│  │   │   ┌────────────────────────────────────────────────┐   │    │   │
│  │   │   │                   SCHEMA                        │   │    │   │
│  │   │   │              (e.g., "sales")                    │   │    │   │
│  │   │   │                                                 │   │    │   │
│  │   │   │   ┌────────┐  ┌────────┐  ┌────────────┐      │   │    │   │
│  │   │   │   │ TABLE  │  │ VIEW   │  │ FUNCTION   │      │   │    │   │
│  │   │   │   │orders  │  │summary │  │ calc_tax() │      │   │    │   │
│  │   │   │   └────────┘  └────────┘  └────────────┘      │   │    │   │
│  │   │   │                                                 │   │    │   │
│  │   │   └────────────────────────────────────────────────┘   │    │   │
│  │   │                                                         │    │   │
│  │   └────────────────────────────────────────────────────────┘    │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  THREE-LEVEL NAMESPACE:  catalog.schema.table                           │
│  Example: prod.sales.orders                                             │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Créer des Objets Unity Catalog

```sql
-- Créer un catalog
CREATE CATALOG IF NOT EXISTS analytics;

-- Utiliser un catalog
USE CATALOG analytics;

-- Créer un schema
CREATE SCHEMA IF NOT EXISTS analytics.sales;

-- Créer une table managée
CREATE TABLE analytics.sales.orders (
    order_id BIGINT,
    customer_id BIGINT,
    amount DECIMAL(10, 2),
    order_date DATE
) USING DELTA;

-- Créer une table externe
CREATE TABLE analytics.sales.external_orders
USING DELTA
LOCATION 'abfss://container@storage.dfs.core.windows.net/orders';

-- Créer une vue
CREATE VIEW analytics.sales.order_summary AS
SELECT 
    customer_id,
    COUNT(*) as order_count,
    SUM(amount) as total_amount
FROM analytics.sales.orders
GROUP BY customer_id;
```

### Gestion des Permissions

```sql
-- Accorder l'accès à un catalog
GRANT USE CATALOG ON CATALOG analytics TO `data-team@company.com`;

-- Accorder l'accès à un schema
GRANT USE SCHEMA ON SCHEMA analytics.sales TO `data-team@company.com`;

-- Accorder SELECT sur une table
GRANT SELECT ON TABLE analytics.sales.orders TO `analysts@company.com`;

-- Accorder tous les privilèges
GRANT ALL PRIVILEGES ON TABLE analytics.sales.orders TO `admin@company.com`;

-- Révoquer
REVOKE SELECT ON TABLE analytics.sales.orders FROM `user@company.com`;

-- Voir les permissions
SHOW GRANTS ON TABLE analytics.sales.orders;
```

---

## ⚙️ Jobs et Workflows

### Types de Jobs

| Type | Description | Use Case |
|------|-------------|----------|
| **Notebook** | Exécute un notebook | ETL simple |
| **Python Script** | Script .py | Pipelines complexes |
| **JAR** | Application Spark JAR | Performance |
| **SQL** | Requêtes SQL | Transformations SQL |
| **dbt** | dbt Core tasks | Analytics Engineering |
| **Pipeline (DLT)** | Delta Live Tables | Streaming ETL |

### Workflow Multi-Task

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         WORKFLOW EXAMPLE                                 │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│                         ┌───────────────┐                               │
│                         │   Extract     │                               │
│                         │   (Notebook)  │                               │
│                         └───────┬───────┘                               │
│                                 │                                       │
│                    ┌────────────┴────────────┐                         │
│                    │                         │                         │
│                    ▼                         ▼                         │
│           ┌───────────────┐         ┌───────────────┐                  │
│           │  Transform    │         │  Validate     │                  │
│           │  Sales        │         │  Data Quality │                  │
│           └───────┬───────┘         └───────┬───────┘                  │
│                   │                         │                          │
│                   └────────────┬────────────┘                          │
│                                │                                       │
│                                ▼                                       │
│                       ┌───────────────┐                                │
│                       │    Load       │                                │
│                       │  (Delta)      │                                │
│                       └───────┬───────┘                                │
│                               │                                        │
│                               ▼                                        │
│                       ┌───────────────┐                                │
│                       │   Notify      │                                │
│                       │   (Email)     │                                │
│                       └───────────────┘                                │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Configuration Job (JSON)

```json
{
    "name": "daily-sales-etl",
    "email_notifications": {
        "on_failure": ["data-team@company.com"],
        "on_success": ["alerts@company.com"]
    },
    "schedule": {
        "quartz_cron_expression": "0 0 6 * * ?",
        "timezone_id": "Europe/Paris"
    },
    "max_concurrent_runs": 1,
    "tasks": [
        {
            "task_key": "extract",
            "notebook_task": {
                "notebook_path": "/Repos/prod/etl/extract"
            },
            "new_cluster": {
                "spark_version": "13.3.x-scala2.12",
                "node_type_id": "Standard_DS3_v2",
                "num_workers": 2
            }
        },
        {
            "task_key": "transform",
            "depends_on": [{"task_key": "extract"}],
            "notebook_task": {
                "notebook_path": "/Repos/prod/etl/transform",
                "base_parameters": {"date": "{{job.start_time.iso_date}}"}
            },
            "existing_cluster_id": "cluster-id"
        },
        {
            "task_key": "load",
            "depends_on": [{"task_key": "transform"}],
            "notebook_task": {
                "notebook_path": "/Repos/prod/etl/load"
            },
            "job_cluster_key": "job-cluster"
        }
    ],
    "job_clusters": [
        {
            "job_cluster_key": "job-cluster",
            "new_cluster": {
                "spark_version": "13.3.x-scala2.12",
                "node_type_id": "Standard_DS4_v2",
                "autoscale": {"min_workers": 2, "max_workers": 8}
            }
        }
    ]
}
```

### Delta Live Tables (DLT)

```python
# Pipeline DLT
import dlt
from pyspark.sql.functions import *

@dlt.table(
    comment="Raw sales data ingested from source",
    table_properties={"quality": "bronze"}
)
def sales_raw():
    return spark.readStream.format("cloudFiles") \
        .option("cloudFiles.format", "json") \
        .load("/mnt/landing/sales/")

@dlt.table(
    comment="Cleaned sales data",
    table_properties={"quality": "silver"}
)
@dlt.expect_or_drop("valid_amount", "amount > 0")
@dlt.expect_or_drop("valid_date", "order_date IS NOT NULL")
def sales_cleaned():
    return dlt.read_stream("sales_raw") \
        .withColumn("amount", col("amount").cast("decimal(10,2)")) \
        .withColumn("order_date", to_date("order_date"))

@dlt.table(
    comment="Sales aggregations by region",
    table_properties={"quality": "gold"}
)
def sales_by_region():
    return dlt.read("sales_cleaned") \
        .groupBy("region", "order_date") \
        .agg(
            sum("amount").alias("total_sales"),
            count("*").alias("order_count")
        )
```

---

## 🚀 Spark sur Databricks

### Configuration Spark

```python
# Voir la configuration
spark.sparkContext.getConf().getAll()

# Modifier la configuration
spark.conf.set("spark.sql.shuffle.partitions", "200")
spark.conf.set("spark.databricks.delta.optimizeWrite.enabled", "true")

# Configuration recommandée pour performance
spark.conf.set("spark.sql.adaptive.enabled", "true")
spark.conf.set("spark.sql.adaptive.coalescePartitions.enabled", "true")
spark.conf.set("spark.databricks.io.cache.enabled", "true")
```

### Lecture de Données

```python
# CSV
df = spark.read.format("csv") \
    .option("header", "true") \
    .option("inferSchema", "true") \
    .load("/mnt/data/sales.csv")

# Parquet
df = spark.read.parquet("/mnt/data/events/")

# Delta
df = spark.read.format("delta").load("/mnt/delta/customers")

# JSON
df = spark.read.json("/mnt/data/logs/")

# JDBC (SQL Database)
df = spark.read.format("jdbc") \
    .option("url", "jdbc:sqlserver://server.database.windows.net:1433;database=mydb") \
    .option("dbtable", "sales.orders") \
    .option("user", dbutils.secrets.get("scope", "sql-user")) \
    .option("password", dbutils.secrets.get("scope", "sql-password")) \
    .load()

# Event Hubs / Kafka
df = spark.readStream.format("kafka") \
    .option("kafka.bootstrap.servers", "eventhub.servicebus.windows.net:9093") \
    .option("subscribe", "events") \
    .option("kafka.sasl.mechanism", "PLAIN") \
    .option("kafka.security.protocol", "SASL_SSL") \
    .load()
```

### Écriture de Données

```python
# Delta (recommandé)
df.write.format("delta") \
    .mode("overwrite") \
    .partitionBy("date") \
    .save("/mnt/delta/sales")

# Parquet
df.write.parquet("/mnt/data/output/", mode="overwrite")

# Table managée
df.write.saveAsTable("catalog.schema.table")

# Azure SQL
df.write.format("jdbc") \
    .option("url", jdbc_url) \
    .option("dbtable", "staging.sales") \
    .option("user", username) \
    .option("password", password) \
    .mode("append") \
    .save()
```

### Structured Streaming

```python
# Stream depuis Event Hubs
stream_df = spark.readStream \
    .format("eventhubs") \
    .options(**eh_conf) \
    .load()

# Transformation
transformed = stream_df \
    .withColumn("body", col("body").cast("string")) \
    .withColumn("data", from_json(col("body"), schema)) \
    .select("data.*")

# Écriture streaming vers Delta
query = transformed.writeStream \
    .format("delta") \
    .outputMode("append") \
    .option("checkpointLocation", "/mnt/checkpoints/events") \
    .trigger(processingTime="10 seconds") \
    .table("streaming_events")

# Monitoring
query.status
query.lastProgress
query.stop()
```

---

## 🤖 MLflow et Machine Learning

### MLflow Tracking

```python
import mlflow
import mlflow.sklearn
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import accuracy_score

# Démarrer une expérience
mlflow.set_experiment("/Users/user@company.com/sales-prediction")

# Entraînement avec tracking
with mlflow.start_run(run_name="rf-baseline"):
    # Paramètres
    n_estimators = 100
    max_depth = 10
    
    mlflow.log_param("n_estimators", n_estimators)
    mlflow.log_param("max_depth", max_depth)
    
    # Training
    model = RandomForestClassifier(n_estimators=n_estimators, max_depth=max_depth)
    model.fit(X_train, y_train)
    
    # Métriques
    predictions = model.predict(X_test)
    accuracy = accuracy_score(y_test, predictions)
    mlflow.log_metric("accuracy", accuracy)
    
    # Log du modèle
    mlflow.sklearn.log_model(model, "model")
    
    # Artifacts
    mlflow.log_artifact("feature_importance.png")
```

### Model Registry

```python
# Enregistrer un modèle
model_uri = f"runs:/{run_id}/model"
mlflow.register_model(model_uri, "sales-prediction-model")

# Charger un modèle du registry
model = mlflow.pyfunc.load_model("models:/sales-prediction-model/Production")

# Transition de stage
from mlflow.tracking import MlflowClient

client = MlflowClient()
client.transition_model_version_stage(
    name="sales-prediction-model",
    version=1,
    stage="Production"
)
```

### AutoML

```python
from databricks import automl

# Classification automatique
summary = automl.classify(
    dataset=train_df,
    target_col="label",
    primary_metric="f1",
    timeout_minutes=30
)

# Meilleur modèle
best_model = summary.best_trial.load_model()

# Notebook généré
print(summary.best_trial.notebook_path)
```

### Feature Store

```python
from databricks.feature_store import FeatureStoreClient

fs = FeatureStoreClient()

# Créer une feature table
fs.create_table(
    name="feature_store.customer_features",
    primary_keys=["customer_id"],
    df=features_df,
    description="Customer features for ML models"
)

# Utiliser les features pour training
training_set = fs.create_training_set(
    df=labels_df,
    feature_lookups=[
        FeatureLookup(
            table_name="feature_store.customer_features",
            feature_names=["age", "tenure", "total_spend"],
            lookup_key="customer_id"
        )
    ],
    label="churn"
)

training_df = training_set.load_df()
```

---

## 📊 SQL Analytics

### SQL Warehouse

```sql
-- Créer des requêtes analytiques optimisées
SELECT 
    date_trunc('month', order_date) as month,
    region,
    product_category,
    SUM(amount) as total_sales,
    COUNT(DISTINCT customer_id) as unique_customers,
    AVG(amount) as avg_order_value
FROM catalog.schema.orders
WHERE order_date >= '2024-01-01'
GROUP BY 1, 2, 3
ORDER BY month, total_sales DESC;
```

### Dashboards

Les dashboards Databricks SQL permettent de visualiser les données :

```sql
-- Widget de métriques
SELECT 
    SUM(amount) as total_revenue,
    COUNT(*) as total_orders,
    AVG(amount) as avg_order_value
FROM orders
WHERE date >= CURRENT_DATE - INTERVAL 30 DAYS;

-- Graphique temporel
SELECT 
    date,
    SUM(amount) as daily_revenue
FROM orders
WHERE date >= CURRENT_DATE - INTERVAL 90 DAYS
GROUP BY date
ORDER BY date;
```

---

## 🔒 Sécurité

### Authentication

| Méthode | Use Case |
|---------|----------|
| **Azure AD** | Users interactifs |
| **Service Principal** | Automation, CI/CD |
| **PAT (Personal Access Token)** | API access |
| **Managed Identity** | Azure services |

### Configuration Service Principal

```bash
# Créer un service principal
az ad sp create-for-rbac --name "databricks-sp" --role contributor \
    --scopes /subscriptions/{sub}/resourceGroups/{rg}

# Dans Databricks
# Add Service Principal to workspace via Admin Console
```

### Secret Scopes

```python
# Créer un scope (via CLI ou API)
# databricks secrets create-scope --scope my-scope

# Azure Key Vault-backed scope (recommandé)
# Lier un Key Vault existant

# Utiliser les secrets
password = dbutils.secrets.get(scope="my-scope", key="db-password")
```

### RBAC Unity Catalog

```sql
-- Niveaux de permissions
-- CATALOG > SCHEMA > TABLE/VIEW/FUNCTION

-- Permissions disponibles
-- USE CATALOG/SCHEMA
-- SELECT, MODIFY, CREATE, READ FILES, WRITE FILES
-- ALL PRIVILEGES

-- Exemple de hiérarchie
GRANT USE CATALOG ON CATALOG prod TO `data-engineers`;
GRANT USE SCHEMA ON SCHEMA prod.sales TO `data-engineers`;
GRANT SELECT ON TABLE prod.sales.orders TO `analysts`;
GRANT MODIFY ON TABLE prod.sales.orders TO `data-engineers`;
```

---

## ✅ Bonnes Pratiques

### 1. Organisation des Notebooks

```
/Repos/
├── project-name/
│   ├── notebooks/
│   │   ├── bronze/          # Ingestion
│   │   ├── silver/          # Transformation
│   │   └── gold/            # Aggregations
│   ├── includes/            # Fonctions communes
│   ├── tests/               # Tests unitaires
│   └── config/              # Configuration
```

### 2. Performance

```python
# ✅ Bonnes pratiques
# Utiliser Delta Lake
df.write.format("delta").save(path)

# Partitionner intelligemment
df.write.partitionBy("date").format("delta").save(path)

# Cache les DataFrames réutilisés
df.cache()

# Utiliser les broadcast pour les petites tables
from pyspark.sql.functions import broadcast
result = large_df.join(broadcast(small_df), "key")

# ❌ À éviter
# Collecter de gros DataFrames
df.collect()  # Dangereux si df est grand

# Trop de partitions
df.repartition(1000)  # Souvent trop

# UDFs Python non optimisés
@udf
def my_udf(x):  # Préférer les fonctions natives Spark
    return x * 2
```

### 3. Cost Optimization

```
Cost Optimization Checklist:

□ Auto-terminate clusters (30-60 min pour dev)
□ Utiliser Job Clusters pour production
□ Spot instances pour workloads fault-tolerant
□ Right-size les VMs
□ Cluster pools pour réduire startup time
□ Photon pour SQL workloads
□ Delta Lake OPTIMIZE et VACUUM
□ Monitoring des DBUs
```

### 4. CI/CD avec Repos

```yaml
# azure-pipelines.yml
trigger:
  branches:
    include:
      - main

stages:
  - stage: Deploy
    jobs:
      - job: DeployNotebooks
        steps:
          - task: UsePythonVersion@0
            inputs:
              versionSpec: '3.9'
          
          - script: |
              pip install databricks-cli
              databricks repos update --path /Repos/prod/project --branch main
            env:
              DATABRICKS_HOST: $(DATABRICKS_HOST)
              DATABRICKS_TOKEN: $(DATABRICKS_TOKEN)
```

---

## ❌ Erreurs Courantes

### 1. Cluster Not Found

```
Error: Cluster xxx does not exist
```

**Solutions:**
- Vérifier que le cluster est démarré
- Auto-terminate peut avoir arrêté le cluster
- Utiliser `%sh databricks clusters list`

### 2. Permission Denied

```
Error: User does not have permission to access path
```

**Solutions:**
```python
# Vérifier les permissions
dbutils.fs.ls("/mnt/data")

# Vérifier le montage
dbutils.fs.mounts()

# Unity Catalog: vérifier les grants
# SHOW GRANTS ON TABLE catalog.schema.table
```

### 3. Out of Memory

```
Error: java.lang.OutOfMemoryError
```

**Solutions:**
```python
# Augmenter le nombre de partitions
spark.conf.set("spark.sql.shuffle.partitions", "400")

# Utiliser un cluster plus grand
# Ou persister sur disque
df.persist(StorageLevel.DISK_ONLY)

# Éviter collect()
# df.collect()  # ❌
df.take(100)    # ✅
```

### 4. Delta ConcurrentModificationException

```
Error: ConcurrentModificationException
```

**Solutions:**
```python
# Activer les retries
spark.conf.set("spark.databricks.delta.retryWriteConflict.enabled", "true")

# Utiliser MERGE avec conditions précises
# Éviter les opérations concurrentes sur mêmes partitions
```

---

## 📊 Monitoring

### Métriques Importantes

| Métrique | Description | Action |
|----------|-------------|--------|
| **DBU Consumption** | Unités consommées | Cost control |
| **Cluster Utilization** | CPU/Memory usage | Right-sizing |
| **Job Duration** | Temps d'exécution | Performance |
| **Job Failures** | Échecs | Alerting |
| **Storage Used** | Espace Delta | Cleanup |

### Ganglia Metrics (Cluster)

Accessible via l'UI Cluster → Metrics tab :
- CPU utilization
- Memory usage
- Network I/O
- Disk I/O

### Spark UI

```python
# Accéder au Spark UI
# Cluster → Apps → Spark UI

# Éléments à surveiller:
# - Jobs: durée, stages
# - Stages: shuffle read/write
# - Executors: memory, tasks
# - SQL: query plans
```

### Alertes Jobs

```python
# Via Webhook
{
    "on_failure": ["https://hooks.slack.com/..."],
    "on_success": ["https://api.company.com/notify"]
}

# Via Email
{
    "email_notifications": {
        "on_failure": ["team@company.com"],
        "on_start": ["team@company.com"],
        "on_success": []
    }
}
```

---

## 📝 Checklist Entretien

```
┌─────────────────────────────────────────────────────────────────────────┐
│                CHECKLIST ENTRETIEN AZURE DATABRICKS                      │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  CONCEPTS DE BASE:                                                       │
│  □ Qu'est-ce que Databricks ?                                           │
│    → Plateforme unifiée Big Data + ML basée sur Spark                   │
│  □ Control Plane vs Data Plane ?                                        │
│    → Control = Databricks-managed, Data = Customer subscription         │
│  □ Qu'est-ce qu'un DBU ?                                                │
│    → Databricks Unit, unité de facturation                              │
│                                                                          │
│  CLUSTERS:                                                               │
│  □ Types de clusters ?                                                  │
│    → All-purpose (interactive), Job (automated), SQL Warehouse          │
│  □ Driver vs Worker ?                                                   │
│    → Driver coordonne, Workers exécutent                                │
│  □ Auto-scaling ?                                                       │
│    → min/max workers, scale selon workload                              │
│                                                                          │
│  DELTA LAKE:                                                             │
│  □ Qu'est-ce que Delta Lake ?                                           │
│    → Format storage avec ACID, time travel, schema evolution            │
│  □ Transaction Log ?                                                    │
│    → _delta_log/ contient l'historique des modifications               │
│  □ Time Travel ?                                                        │
│    → Lire versions historiques via versionAsOf/timestampAsOf           │
│  □ OPTIMIZE vs VACUUM ?                                                 │
│    → OPTIMIZE compacte, VACUUM supprime anciens fichiers               │
│                                                                          │
│  UNITY CATALOG:                                                          │
│  □ Hiérarchie ?                                                         │
│    → Metastore > Catalog > Schema > Table                               │
│  □ Three-level namespace ?                                              │
│    → catalog.schema.table                                               │
│                                                                          │
│  NOTEBOOKS:                                                              │
│  □ Langages supportés ?                                                 │
│    → Python, SQL, Scala, R (+ %md, %sh, %fs)                           │
│  □ dbutils ?                                                            │
│    → Utilitaires (fs, secrets, widgets, notebook.run)                  │
│                                                                          │
│  JOBS:                                                                   │
│  □ Job Cluster vs All-purpose ?                                         │
│    → Job = créé/détruit par job, All-purpose = persistent              │
│  □ Delta Live Tables ?                                                  │
│    → Pipelines déclaratifs avec data quality                           │
│                                                                          │
│  MLFLOW:                                                                 │
│  □ Composants MLflow ?                                                  │
│    → Tracking, Projects, Models, Registry                               │
│  □ Model Registry stages ?                                              │
│    → None, Staging, Production, Archived                                │
│                                                                          │
│  PERFORMANCE:                                                            │
│  □ Photon ?                                                             │
│    → Engine C++ vectorisé pour SQL/Delta (3-8x faster)                 │
│  □ Adaptive Query Execution ?                                           │
│    → Optimisation runtime des plans Spark                               │
│                                                                          │
│  SÉCURITÉ:                                                               │
│  □ Secret Scopes ?                                                      │
│    → Stockage sécurisé (Databricks-backed ou Key Vault)                │
│  □ Authentication methods ?                                             │
│    → Azure AD, Service Principal, PAT, Managed Identity                │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Ressources

| Ressource | Lien |
|-----------|------|
| Documentation Azure | [docs.microsoft.com/azure/databricks](https://docs.microsoft.com/azure/databricks) |
| Documentation Databricks | [docs.databricks.com](https://docs.databricks.com) |
| Delta Lake | [delta.io](https://delta.io) |
| MLflow | [mlflow.org](https://mlflow.org) |
| Databricks Academy | [academy.databricks.com](https://academy.databricks.com) |
| Certifications | [databricks.com/learn/certification](https://databricks.com/learn/certification) |

---

<div align="center">

**Azure Databricks = Spark + Delta + ML = Lakehouse 🏠**

</div>