# 🌊 Azure Synapse Pipelines - Guide Complet

> **Orchestration de données intégrée dans Azure Synapse Analytics**

[![Azure](https://img.shields.io/badge/Azure-Synapse%20Pipelines-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/services/synapse-analytics/)

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Synapse Pipelines vs Data Factory](#-synapse-pipelines-vs-data-factory)
- [Architecture](#-architecture)
- [Composants](#-composants)
- [Activities Synapse-Specific](#-activities-synapse-specific)
- [Intégration Spark & SQL](#-intégration-spark--sql)
- [Data Flows](#-data-flows)
- [Triggers](#-triggers)
- [Paramètres et Expressions](#-paramètres-et-expressions)
- [Monitoring](#-monitoring)
- [CI/CD](#-cicd)
- [Sécurité](#-sécurité)
- [Bonnes Pratiques](#-bonnes-pratiques)
- [Checklist Entretien](#-checklist-entretien)

---

## 🎯 Vue d'ensemble

### Qu'est-ce que Synapse Pipelines ?

**Synapse Pipelines** est le moteur d'orchestration intégré dans Azure Synapse Analytics. Il partage la même base de code qu'Azure Data Factory mais est **nativement intégré** avec les autres composants Synapse (Spark Pools, SQL Pools, Serverless SQL).

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE SYNAPSE ANALYTICS                               │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                      SYNAPSE STUDIO                                │  │
│  │     Develop │ Integrate │ Monitor │ Manage │ Data │ ML            │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                    SYNAPSE PIPELINES                             │   │
│  │              (Integrate Hub - Orchestration)                     │   │
│  │                                                                  │   │
│  │   ┌─────────┐  ┌─────────┐  ┌─────────┐  ┌─────────┐           │   │
│  │   │  Copy   │  │  Data   │  │ Notebook│  │  SQL    │           │   │
│  │   │Activity │  │  Flow   │  │ Activity│  │  Script │           │   │
│  │   └────┬────┘  └────┬────┘  └────┬────┘  └────┬────┘           │   │
│  │        │            │            │            │                 │   │
│  └────────┼────────────┼────────────┼────────────┼─────────────────┘   │
│           │            │            │            │                      │
│           ▼            ▼            ▼            ▼                      │
│  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐ ┌─────────────┐       │
│  │   Linked    │ │   Spark     │ │   Spark     │ │ Dedicated/  │       │
│  │  Services   │ │   Cluster   │ │   Pool      │ │ Serverless  │       │
│  │  (Sources)  │ │ (Data Flow) │ │ (Notebook)  │ │  SQL Pool   │       │
│  └─────────────┘ └─────────────┘ └─────────────┘ └─────────────┘       │
│           │                                              │              │
│           └──────────────────┬───────────────────────────┘              │
│                              │                                          │
│                              ▼                                          │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                 AZURE DATA LAKE STORAGE GEN2                       │  │
│  │                    (Primary Storage)                               │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Caractéristiques Principales

| Caractéristique | Description |
|-----------------|-------------|
| **Intégration Native** | Accès direct aux Spark Pools, SQL Pools |
| **Unified Experience** | Un seul Studio pour tout (Data + Pipelines) |
| **Shared Metadata** | Lake Database partagée entre moteurs |
| **90+ Connecteurs** | Mêmes connecteurs qu'ADF |
| **Data Flows** | Transformations Spark visuelles |
| **Git Integration** | DevOps natif |

### Cas d'Usage

| Cas d'Usage | Description |
|-------------|-------------|
| **Lakehouse ETL** | Ingestion → Transform → Curate dans ADLS |
| **DWH Loading** | Alimenter Dedicated SQL Pool |
| **Spark Orchestration** | Coordonner notebooks Spark |
| **Hybrid Pipelines** | Combiner SQL + Spark dans un pipeline |
| **Real-time + Batch** | Unifier streaming et batch processing |

---

## ⚖️ Synapse Pipelines vs Data Factory

### Comparaison Détaillée

| Aspect | Synapse Pipelines | Azure Data Factory |
|--------|-------------------|-------------------|
| **Localisation** | Dans Synapse Workspace | Service standalone |
| **Interface** | Synapse Studio | ADF Studio |
| **Spark Pools** | ✅ Natif | Via Linked Service |
| **SQL Pools** | ✅ Natif (Dedicated + Serverless) | Via Linked Service |
| **Notebooks** | ✅ Synapse Notebooks | Databricks uniquement |
| **Data Flows** | ✅ Identical | ✅ Identical |
| **Mapping Data Flows** | Spark dans Synapse | Spark managé ADF |
| **Triggers** | ✅ Identical | ✅ Identical |
| **SSIS** | ❌ Non supporté | ✅ Azure-SSIS IR |
| **Pricing** | Inclus dans Synapse | Séparé |
| **Git** | ✅ Identical | ✅ Identical |
| **Managed VNet** | ✅ Synapse Managed VNet | ✅ ADF Managed VNet |

### Quand Choisir Quoi ?

```
┌─────────────────────────────────────────────────────────────────────────┐
│                      DECISION GUIDE                                      │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  USE SYNAPSE PIPELINES when:                                            │
│  ├── Already using Synapse workspace                                   │
│  ├── Need native Spark Pool integration                                │
│  ├── Want unified experience (SQL + Spark + Pipelines)                 │
│  ├── Building a Lakehouse architecture                                 │
│  ├── Data stays within Synapse ecosystem                               │
│  └── Want single billing model                                         │
│                                                                         │
│  USE DATA FACTORY when:                                                 │
│  ├── SSIS migration required (Azure-SSIS IR)                           │
│  ├── Standalone ETL service needed                                     │
│  ├── Multi-workspace orchestration                                     │
│  ├── Already invested in ADF                                           │
│  ├── Need to orchestrate non-Synapse resources primarily              │
│  └── Want separation of concerns (ETL vs Analytics)                   │
│                                                                         │
│  NOTE: Both share 95%+ of features and can be used together!           │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Code Compatibility

```json
// Pipeline JSON est 100% compatible entre ADF et Synapse
// Seules différences: Linked Services spécifiques Synapse

// ADF - Databricks Notebook
{
    "type": "DatabricksNotebook",
    "linkedServiceName": {"referenceName": "AzureDatabricks"}
}

// Synapse - Synapse Notebook (natif)
{
    "type": "SynapseNotebook",
    "linkedServiceName": {"referenceName": "synapse-workspace"}
}
```

---

## 🏗️ Architecture

### Architecture Synapse Pipelines

```
┌─────────────────────────────────────────────────────────────────────────┐
│                 SYNAPSE PIPELINES ARCHITECTURE                           │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│                    ┌─────────────────────────┐                          │
│                    │      TRIGGERS           │                          │
│                    │  Schedule│Event│Manual  │                          │
│                    └───────────┬─────────────┘                          │
│                                │                                        │
│                                ▼                                        │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                      PIPELINE                                    │   │
│  │                                                                  │   │
│  │   ┌─────────────────────────────────────────────────────────┐   │   │
│  │   │                    ACTIVITIES                            │   │   │
│  │   │                                                          │   │   │
│  │   │  ┌──────────┐  ┌──────────┐  ┌──────────┐              │   │   │
│  │   │  │   Copy   │  │  Data    │  │ Notebook │              │   │   │
│  │   │  │ Activity │─▶│  Flow    │─▶│ Activity │              │   │   │
│  │   │  └──────────┘  └──────────┘  └──────────┘              │   │   │
│  │   │       │                            │                    │   │   │
│  │   │       │    ┌──────────────┐        │                    │   │   │
│  │   │       └───▶│  SQL Script  │◀───────┘                    │   │   │
│  │   │            │   Activity   │                             │   │   │
│  │   │            └──────────────┘                             │   │   │
│  │   │                                                          │   │   │
│  │   └─────────────────────────────────────────────────────────┘   │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                │                                        │
│       ┌────────────────────────┼────────────────────────────┐          │
│       │                        │                            │          │
│       ▼                        ▼                            ▼          │
│  ┌─────────────┐        ┌─────────────┐            ┌─────────────┐    │
│  │   Spark     │        │ Dedicated   │            │  Serverless │    │
│  │   Pool      │        │  SQL Pool   │            │  SQL Pool   │    │
│  │             │        │             │            │             │    │
│  │ - Notebooks │        │ - Stored    │            │ - Ad-hoc    │    │
│  │ - Data Flows│        │   Procs     │            │   Queries   │    │
│  │ - Spark Jobs│        │ - CTAS      │            │ - OPENROWSET│    │
│  └─────────────┘        └─────────────┘            └─────────────┘    │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                    LINKED SERVICES                                 │  │
│  │  ┌────────┐ ┌────────┐ ┌────────┐ ┌────────┐ ┌────────┐          │  │
│  │  │  ADLS  │ │ Azure  │ │ Cosmos │ │  REST  │ │  SFTP  │          │  │
│  │  │  Gen2  │ │  SQL   │ │   DB   │ │  API   │ │        │          │  │
│  │  └────────┘ └────────┘ └────────┘ └────────┘ └────────┘          │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Integrate Hub dans Synapse Studio

```
Synapse Studio → Integrate Hub
│
├── Pipelines
│   ├── pl_ingest_daily
│   ├── pl_transform_sales
│   └── pl_load_warehouse
│
├── Datasets
│   ├── ds_adls_raw
│   ├── ds_adls_curated
│   └── ds_sql_warehouse
│
├── Linked Services
│   ├── ls_adls_primary (auto-created)
│   ├── ls_synapse_sql (auto-created)
│   └── ls_external_api
│
├── Triggers
│   ├── tr_daily_6am
│   └── tr_file_arrival
│
└── Integration Runtimes
    ├── AutoResolveIntegrationRuntime
    └── SelfHostedIR (if configured)
```

---

## 🧩 Composants

### Hierarchy des Ressources

```
Synapse Workspace
    └── Integrate Hub
            ├── Pipelines
            │   └── Activities
            ├── Datasets
            ├── Linked Services
            ├── Triggers
            ├── Data Flows
            └── Integration Runtimes
```

### Pipeline Structure

```json
{
    "name": "pl_daily_etl",
    "properties": {
        "description": "Daily ETL pipeline for sales data",
        "activities": [
            {
                "name": "Copy_Raw_Data",
                "type": "Copy",
                "dependsOn": [],
                "policy": {
                    "timeout": "7.00:00:00",
                    "retry": 2,
                    "retryIntervalInSeconds": 30
                },
                "typeProperties": {...}
            },
            {
                "name": "Transform_Notebook",
                "type": "SynapseNotebook",
                "dependsOn": [
                    {"activity": "Copy_Raw_Data", "dependencyConditions": ["Succeeded"]}
                ],
                "typeProperties": {...}
            }
        ],
        "parameters": {
            "runDate": {"type": "String", "defaultValue": "@utcnow()"}
        },
        "variables": {
            "recordCount": {"type": "Integer", "defaultValue": 0}
        },
        "folder": {
            "name": "ETL/Daily"
        },
        "annotations": ["production", "daily"]
    }
}
```

---

## ⚡ Activities Synapse-Specific

### Synapse Notebook Activity

```json
{
    "name": "Run_Transform_Notebook",
    "type": "SynapseNotebook",
    "dependsOn": [],
    "policy": {
        "timeout": "7.00:00:00",
        "retry": 2,
        "retryIntervalInSeconds": 60
    },
    "typeProperties": {
        "notebook": {
            "referenceName": "nb_transform_sales",
            "type": "NotebookReference"
        },
        "sparkPool": {
            "referenceName": "sparkpool01",
            "type": "BigDataPoolReference"
        },
        "parameters": {
            "input_path": {
                "value": {
                    "value": "@pipeline().parameters.sourcePath",
                    "type": "Expression"
                },
                "type": "string"
            },
            "output_path": {
                "value": {
                    "value": "@pipeline().parameters.targetPath",
                    "type": "Expression"
                },
                "type": "string"
            },
            "run_date": {
                "value": {
                    "value": "@formatDateTime(utcnow(), 'yyyy-MM-dd')",
                    "type": "Expression"
                },
                "type": "string"
            }
        },
        "conf": {
            "spark.dynamicAllocation.enabled": true,
            "spark.dynamicAllocation.minExecutors": 2,
            "spark.dynamicAllocation.maxExecutors": 10
        },
        "numExecutors": null
    }
}
```

### Synapse SQL Pool Stored Procedure

```json
{
    "name": "Execute_Merge_Procedure",
    "type": "SqlPoolStoredProcedure",
    "dependsOn": [
        {"activity": "Run_Transform_Notebook", "dependencyConditions": ["Succeeded"]}
    ],
    "policy": {
        "timeout": "7.00:00:00",
        "retry": 2
    },
    "typeProperties": {
        "sqlPool": {
            "referenceName": "dedicatedpool01",
            "type": "SqlPoolReference"
        },
        "storedProcedureName": "[dbo].[usp_MergeSalesData]",
        "storedProcedureParameters": {
            "LoadDate": {
                "value": {
                    "value": "@pipeline().parameters.runDate",
                    "type": "Expression"
                },
                "type": "DateTime"
            },
            "SourceTable": {
                "value": "staging.sales_daily",
                "type": "String"
            }
        }
    }
}
```

### SQL Script Activity (Serverless)

```json
{
    "name": "Run_Serverless_Query",
    "type": "SqlServerStoredProcedure",
    "typeProperties": {
        "storedProcedureName": "EXEC",
        "storedProcedureParameters": {
            "query": {
                "value": {
                    "value": "SELECT COUNT(*) as cnt FROM OPENROWSET(BULK '@{pipeline().parameters.filePath}', FORMAT='PARQUET') AS [result]",
                    "type": "Expression"
                },
                "type": "String"
            }
        }
    },
    "linkedServiceName": {
        "referenceName": "synapse-serverless",
        "type": "LinkedServiceReference"
    }
}
```

### Spark Job Definition Activity

```json
{
    "name": "Run_Spark_Job",
    "type": "SynapseSparkJobDefinition",
    "typeProperties": {
        "sparkJob": {
            "referenceName": "spark_job_etl",
            "type": "SparkJobDefinitionReference"
        },
        "file": "abfss://jars@storage.dfs.core.windows.net/etl-job.jar",
        "className": "com.company.etl.MainJob",
        "args": [
            "@pipeline().parameters.inputPath",
            "@pipeline().parameters.outputPath"
        ],
        "targetSparkPool": {
            "referenceName": "sparkpool01",
            "type": "BigDataPoolReference"
        },
        "conf": {
            "spark.executor.memory": "4g",
            "spark.executor.cores": "4"
        }
    }
}
```

### Comparison: Activity Types

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    SYNAPSE-SPECIFIC ACTIVITIES                           │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  COMPUTE ACTIVITIES                                                     │
│  ──────────────────                                                     │
│                                                                         │
│  ┌───────────────────────┐    ┌───────────────────────┐                │
│  │  SynapseNotebook      │    │  SynapseSparkJobDef   │                │
│  │                       │    │                       │                │
│  │  - Interactive code   │    │  - JAR/Python jobs    │                │
│  │  - Multiple languages │    │  - Batch processing   │                │
│  │  - Parameters         │    │  - Scheduled          │                │
│  └───────────────────────┘    └───────────────────────┘                │
│                                                                         │
│  ┌───────────────────────┐    ┌───────────────────────┐                │
│  │  SqlPoolStoredProc    │    │  Script Activity      │                │
│  │                       │    │  (Serverless SQL)     │                │
│  │  - Dedicated SQL Pool │    │                       │                │
│  │  - Stored procedures  │    │  - Ad-hoc queries     │                │
│  │  - DWH operations     │    │  - OPENROWSET         │                │
│  └───────────────────────┘    └───────────────────────┘                │
│                                                                         │
│  SHARED WITH ADF                                                        │
│  ───────────────                                                        │
│                                                                         │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐     │
│  │   Copy   │ │  Data    │ │  Lookup  │ │ ForEach  │ │   If     │     │
│  │ Activity │ │  Flow    │ │          │ │          │ │Condition │     │
│  └──────────┘ └──────────┘ └──────────┘ └──────────┘ └──────────┘     │
│                                                                         │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐     │
│  │  Until   │ │  Switch  │ │   Wait   │ │   Web    │ │  Azure   │     │
│  │          │ │          │ │          │ │ Activity │ │ Function │     │
│  └──────────┘ └──────────┘ └──────────┘ └──────────┘ └──────────┘     │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Intégration Spark & SQL

### Pattern: Spark → SQL Pool Loading

```
┌─────────────────────────────────────────────────────────────────────────┐
│              SPARK TO SQL POOL LOADING PATTERN                           │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌─────────┐    ┌─────────┐    ┌─────────┐    ┌─────────┐             │
│  │  Copy   │───▶│Notebook │───▶│  Copy   │───▶│ Stored  │             │
│  │ to Raw  │    │Transform│    │to Staging│   │  Proc   │             │
│  └─────────┘    └─────────┘    └─────────┘    └─────────┘             │
│       │              │              │              │                   │
│       ▼              ▼              ▼              ▼                   │
│  ┌─────────┐    ┌─────────┐    ┌─────────┐    ┌─────────┐             │
│  │  ADLS   │    │  ADLS   │    │ External│    │Dedicated│             │
│  │  /raw/  │    │/curated/│    │  Table  │    │SQL Pool │             │
│  └─────────┘    └─────────┘    └─────────┘    └─────────┘             │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Notebook with SQL Pool Write

```python
# Dans le Synapse Notebook

# Lire les données curated
df = spark.read.format("delta").load("abfss://curated@storage.dfs.core.windows.net/sales/")

# Écrire vers Dedicated SQL Pool (via Synapse Connector)
df.write \
    .synapsesql("dedicatedpool.dbo.sales_fact") \
    .mode("append")

# Ou avec options avancées
df.write \
    .format("com.databricks.spark.sqldw") \
    .option("url", synapse_jdbc_url) \
    .option("tempDir", "abfss://temp@storage.dfs.core.windows.net/staging") \
    .option("forwardSparkAzureStorageCredentials", "true") \
    .option("dbTable", "dbo.sales_fact") \
    .option("tableOptions", "DISTRIBUTION = HASH(product_id), CLUSTERED COLUMNSTORE INDEX") \
    .mode("overwrite") \
    .save()
```

### Pattern: Serverless SQL in Pipeline

```json
{
    "name": "Validate_Data_Quality",
    "type": "Lookup",
    "typeProperties": {
        "source": {
            "type": "SqlPoolSource",
            "sqlReaderQuery": {
                "value": "SELECT COUNT(*) as total_rows, SUM(CASE WHEN amount IS NULL THEN 1 ELSE 0 END) as null_count FROM OPENROWSET(BULK '@{pipeline().parameters.filePath}', FORMAT='PARQUET') WITH (order_id BIGINT, amount DECIMAL(10,2)) AS [data]",
                "type": "Expression"
            }
        },
        "dataset": {
            "referenceName": "ds_serverless_sql",
            "type": "DatasetReference"
        }
    }
}
```

### Lake Database Integration

```sql
-- Créer une Lake Database accessible depuis Pipeline
CREATE DATABASE sales_lake;

USE sales_lake;

-- Table Delta (accessible par Spark ET Serverless SQL)
CREATE TABLE orders (
    order_id BIGINT,
    customer_id BIGINT,
    amount DECIMAL(10,2),
    order_date DATE
)
USING DELTA
LOCATION 'abfss://curated@storage.dfs.core.windows.net/orders/';

-- Cette table peut être:
-- 1. Écrite par un Notebook Spark dans le pipeline
-- 2. Lue par une activité SQL Serverless
-- 3. Copiée vers Dedicated SQL Pool
```

---

## 🌊 Data Flows

### Data Flow dans Synapse

Les Data Flows dans Synapse sont **identiques** à ceux d'ADF et s'exécutent sur des clusters Spark managés.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    DATA FLOW IN SYNAPSE                                  │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                    DATA FLOW DESIGNER                            │   │
│  │                                                                  │   │
│  │   ┌────────┐    ┌────────┐    ┌────────┐    ┌────────┐         │   │
│  │   │ Source │───▶│ Filter │───▶│  Join  │───▶│  Sink  │         │   │
│  │   │ (ADLS) │    │        │    │        │    │(SQL DW)│         │   │
│  │   └────────┘    └────────┘    └────────┘    └────────┘         │   │
│  │                                    ▲                             │   │
│  │                      ┌────────┐    │                             │   │
│  │                      │ Source │────┘                             │   │
│  │                      │(Lookup)│                                  │   │
│  │                      └────────┘                                  │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                              │                                          │
│                              ▼                                          │
│                    ┌─────────────────────┐                             │
│                    │   SPARK CLUSTER     │                             │
│                    │   (Auto-managed)    │                             │
│                    │                     │                             │
│                    │ - General Purpose   │                             │
│                    │ - Compute Optimized │                             │
│                    │ - Memory Optimized  │                             │
│                    │                     │                             │
│                    │ Cores: 8-256        │                             │
│                    │ TTL: Configurable   │                             │
│                    └─────────────────────┘                             │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Data Flow Activity

```json
{
    "name": "Transform_Sales_DataFlow",
    "type": "ExecuteDataFlow",
    "dependsOn": [{"activity": "Copy_Raw", "dependencyConditions": ["Succeeded"]}],
    "policy": {
        "timeout": "1.00:00:00",
        "retry": 2
    },
    "typeProperties": {
        "dataFlow": {
            "referenceName": "df_transform_sales",
            "type": "DataFlowReference",
            "parameters": {
                "inputPath": {
                    "value": "'@{pipeline().parameters.sourcePath}'",
                    "type": "Expression"
                }
            }
        },
        "compute": {
            "coreCount": 16,
            "computeType": "General"
        },
        "traceLevel": "Fine",
        "runConcurrently": true,
        "staging": {
            "linkedService": {
                "referenceName": "ls_adls_staging",
                "type": "LinkedServiceReference"
            },
            "folderPath": "staging/dataflow"
        }
    }
}
```

### Data Flow vs Notebook

| Aspect | Data Flow | Synapse Notebook |
|--------|-----------|------------------|
| **Interface** | Visual designer | Code (Python/Scala/SQL) |
| **Skill Level** | Low-code | Developer |
| **Flexibility** | Limited | Full Spark API |
| **Debugging** | Data preview | Cell-by-cell |
| **Reusability** | Parameters | Functions/Libraries |
| **Performance** | Good (managed) | Tunable |
| **Use Case** | Standard ETL | Complex logic, ML |

---

## ⏰ Triggers

### Types de Triggers (Same as ADF)

```json
// Schedule Trigger
{
    "name": "tr_daily_6am",
    "properties": {
        "type": "ScheduleTrigger",
        "typeProperties": {
            "recurrence": {
                "frequency": "Day",
                "interval": 1,
                "startTime": "2024-01-01T06:00:00Z",
                "timeZone": "Romance Standard Time"
            }
        },
        "pipelines": [
            {
                "pipelineReference": {
                    "referenceName": "pl_daily_etl",
                    "type": "PipelineReference"
                },
                "parameters": {
                    "runDate": "@trigger().scheduledTime"
                }
            }
        ]
    }
}

// Tumbling Window Trigger
{
    "name": "tr_hourly_window",
    "properties": {
        "type": "TumblingWindowTrigger",
        "typeProperties": {
            "frequency": "Hour",
            "interval": 1,
            "startTime": "2024-01-01T00:00:00Z",
            "delay": "00:15:00",
            "maxConcurrency": 5,
            "retryPolicy": {
                "count": 3,
                "intervalInSeconds": 60
            }
        },
        "pipeline": {
            "pipelineReference": {
                "referenceName": "pl_hourly_aggregation"
            },
            "parameters": {
                "windowStart": "@trigger().outputs.windowStartTime",
                "windowEnd": "@trigger().outputs.windowEndTime"
            }
        }
    }
}

// Storage Event Trigger
{
    "name": "tr_file_arrival",
    "properties": {
        "type": "BlobEventsTrigger",
        "typeProperties": {
            "blobPathBeginsWith": "/raw/sales/",
            "blobPathEndsWith": ".parquet",
            "ignoreEmptyBlobs": true,
            "scope": "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Storage/storageAccounts/{account}",
            "events": ["Microsoft.Storage.BlobCreated"]
        },
        "pipelines": [
            {
                "pipelineReference": {
                    "referenceName": "pl_process_new_file"
                },
                "parameters": {
                    "fileName": "@triggerBody().fileName",
                    "folderPath": "@triggerBody().folderPath"
                }
            }
        ]
    }
}
```

---

## 🔧 Paramètres et Expressions

### Pipeline Parameters

```json
{
    "parameters": {
        "environment": {
            "type": "String",
            "defaultValue": "dev"
        },
        "sourcePath": {
            "type": "String"
        },
        "targetSchema": {
            "type": "String",
            "defaultValue": "dbo"
        },
        "runDate": {
            "type": "String",
            "defaultValue": "@utcnow()"
        },
        "enableValidation": {
            "type": "Bool",
            "defaultValue": true
        }
    }
}
```

### Expressions Synapse-Specific

```javascript
// Accès aux outputs Notebook
@activity('NotebookActivity').output.status.Output.result.exitValue

// Vérifier le statut d'un notebook
@equals(activity('NotebookActivity').output.status.Status, 'Succeeded')

// Accès aux paramètres de sortie du notebook (via mssparkutils.notebook.exit())
@activity('NotebookActivity').output.status.Output.result.exitValue

// SQL Pool stored procedure output
@activity('StoredProcedure').output.firstRow.recordCount

// Construction de chemins ADLS
@concat('abfss://curated@', pipeline().globalParameters.storageAccount, '.dfs.core.windows.net/', pipeline().parameters.targetPath)

// Format date pour partitioning
@formatDateTime(pipeline().parameters.runDate, 'yyyy/MM/dd')

// Accès aux global parameters (workspace-level)
@pipeline().globalParameters.environment
@pipeline().globalParameters.keyVaultName
```

### Global Parameters

Les **Global Parameters** sont définis au niveau du workspace et partagés entre tous les pipelines :

```json
// Manage Hub → Global parameters
{
    "environment": {
        "type": "String",
        "value": "production"
    },
    "storageAccount": {
        "type": "String",
        "value": "prodstorageaccount"
    },
    "keyVaultName": {
        "type": "String", 
        "value": "kv-prod-synapse"
    }
}

// Usage dans pipeline
@pipeline().globalParameters.environment
```

---

## 📊 Monitoring

### Monitor Hub dans Synapse Studio

```
Synapse Studio → Monitor Hub
│
├── Pipeline runs
│   ├── Filter by: Status, Pipeline, Time
│   ├── Run details: Activities, Duration, I/O
│   └── Rerun capabilities
│
├── Trigger runs
│   ├── Trigger name, Time, Status
│   └── Pipeline triggered
│
├── Integration runtime
│   ├── Self-hosted IR status
│   └── Activity counts
│
├── Apache Spark applications
│   ├── Notebook runs
│   ├── Spark job runs
│   └── Data Flow runs
│
└── SQL requests
    ├── Dedicated pool queries
    └── Serverless pool queries
```

### Pipeline Run Details

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    PIPELINE RUN MONITORING                               │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  Run ID: xxxxx-xxxx-xxxx-xxxx                                          │
│  Status: ✓ Succeeded                                                    │
│  Duration: 15m 32s                                                      │
│  Trigger: tr_daily_6am                                                  │
│                                                                         │
│  ACTIVITY RUNS:                                                         │
│  ─────────────                                                          │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │ [✓] Copy_Raw_Data                      Duration: 2m 15s         │   │
│  │     Type: Copy                                                   │   │
│  │     Data Read: 1.2 GB                                           │   │
│  │     Data Written: 1.2 GB                                        │   │
│  │     Rows: 5,234,567                                             │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                              │                                          │
│                              ▼                                          │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │ [✓] Transform_Notebook                 Duration: 10m 45s        │   │
│  │     Type: SynapseNotebook                                       │   │
│  │     Spark Pool: sparkpool01                                     │   │
│  │     Spark App ID: application_xxx                               │   │
│  │     → Click to view Spark UI                                    │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                              │                                          │
│                              ▼                                          │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │ [✓] Load_SQL_Pool                      Duration: 2m 32s         │   │
│  │     Type: SqlPoolStoredProcedure                                │   │
│  │     SQL Pool: dedicatedpool01                                   │   │
│  │     Rows Affected: 5,234,567                                    │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Log Analytics Integration

```bash
# Activer les diagnostics
az synapse workspace update \
    --name synapse-workspace \
    --resource-group rg-analytics \
    --enable-diagnostic \
    --workspace-id "/subscriptions/{sub}/.../workspaces/{la-workspace}"
```

```kusto
// KQL: Failed pipelines
SynapsePipelineRuns
| where Status == "Failed"
| where TimeGenerated > ago(24h)
| project TimeGenerated, PipelineName, ErrorMessage

// KQL: Long-running activities
SynapseActivityRuns
| where DurationMs > 600000 // > 10 minutes
| summarize AvgDuration = avg(DurationMs) by ActivityName, PipelineName
| order by AvgDuration desc

// KQL: Spark application metrics
SynapseSparkApplications
| where TimeGenerated > ago(1d)
| summarize TotalRuns = count(), AvgDuration = avg(DurationMs) by AppName
```

### Alertes

```json
{
    "type": "Microsoft.Insights/metricAlerts",
    "properties": {
        "description": "Alert on pipeline failures",
        "severity": 2,
        "enabled": true,
        "scopes": ["/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Synapse/workspaces/{workspace}"],
        "evaluationFrequency": "PT5M",
        "windowSize": "PT15M",
        "criteria": {
            "allOf": [
                {
                    "metricName": "IntegrationPipelineRunsEnded",
                    "dimensions": [
                        {"name": "Result", "operator": "Include", "values": ["Failed"]}
                    ],
                    "operator": "GreaterThan",
                    "threshold": 0,
                    "timeAggregation": "Total"
                }
            ]
        }
    }
}
```

---

## 🚀 CI/CD

### Git Integration

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    SYNAPSE GIT INTEGRATION                               │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  Synapse Studio → Manage Hub → Git configuration                       │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                    GIT REPOSITORY                                │   │
│  │                                                                  │   │
│  │   synapse-workspace-repo/                                       │   │
│  │   ├── pipeline/                                                 │   │
│  │   │   ├── pl_daily_etl.json                                    │   │
│  │   │   └── pl_transform.json                                    │   │
│  │   ├── dataflow/                                                 │   │
│  │   │   └── df_transform_sales.json                              │   │
│  │   ├── dataset/                                                  │   │
│  │   │   ├── ds_adls_raw.json                                     │   │
│  │   │   └── ds_sql_warehouse.json                                │   │
│  │   ├── linkedService/                                            │   │
│  │   │   └── ls_adls_primary.json                                 │   │
│  │   ├── trigger/                                                  │   │
│  │   │   └── tr_daily_6am.json                                    │   │
│  │   ├── notebook/                                                 │   │
│  │   │   └── nb_transform_sales.ipynb                             │   │
│  │   ├── sqlscript/                                                │   │
│  │   │   └── create_tables.sql                                    │   │
│  │   ├── sparkJobDefinition/                                       │   │
│  │   └── publish_config.json                                       │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  BRANCHES:                                                              │
│  ├── main (collaboration branch)                                       │
│  ├── workspace_publish (auto-generated ARM templates)                  │
│  └── feature/* (development)                                           │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Deployment Pipeline

```yaml
# azure-pipelines.yml
trigger:
  branches:
    include:
      - main

pool:
  vmImage: 'ubuntu-latest'

stages:
  - stage: Build
    jobs:
      - job: ValidateAndBuild
        steps:
          - task: Synapse workspace deployment@2
            inputs:
              operation: 'validate'
              TemplateFile: '$(Build.SourcesDirectory)/TemplateForWorkspace.json'
              ParametersFile: '$(Build.SourcesDirectory)/TemplateParametersForWorkspace.json'

          - publish: $(Build.SourcesDirectory)
            artifact: SynapseArtifacts

  - stage: DeployToDev
    dependsOn: Build
    jobs:
      - deployment: DeployDev
        environment: 'synapse-dev'
        strategy:
          runOnce:
            deploy:
              steps:
                - task: Synapse workspace deployment@2
                  inputs:
                    operation: 'deploy'
                    TargetWorkspaceName: 'synapse-dev'
                    TemplateFile: '$(Pipeline.Workspace)/SynapseArtifacts/TemplateForWorkspace.json'
                    ParametersFile: '$(Pipeline.Workspace)/SynapseArtifacts/TemplateParametersForWorkspace.json'
                    OverrideArmParameters: '-workspaceName synapse-dev -sqlPoolName devpool'

  - stage: DeployToProd
    dependsOn: DeployToDev
    jobs:
      - deployment: DeployProd
        environment: 'synapse-prod'
        strategy:
          runOnce:
            deploy:
              steps:
                - task: Synapse workspace deployment@2
                  inputs:
                    operation: 'deploy'
                    TargetWorkspaceName: 'synapse-prod'
                    TemplateFile: '$(Pipeline.Workspace)/SynapseArtifacts/TemplateForWorkspace.json'
                    ParametersFile: '$(Pipeline.Workspace)/SynapseArtifacts/TemplateParametersForWorkspace-prod.json'
                    DeleteArtifactsNotInTemplate: true
```

### Parameter Files per Environment

```json
// TemplateParametersForWorkspace-dev.json
{
    "workspaceName": {"value": "synapse-dev"},
    "sqlPoolName": {"value": "devpool"},
    "sparkPoolName": {"value": "sparkdev"},
    "storageAccountName": {"value": "devstorageaccount"},
    "keyVaultName": {"value": "kv-dev-synapse"}
}

// TemplateParametersForWorkspace-prod.json
{
    "workspaceName": {"value": "synapse-prod"},
    "sqlPoolName": {"value": "prodpool"},
    "sparkPoolName": {"value": "sparkprod"},
    "storageAccountName": {"value": "prodstorageaccount"},
    "keyVaultName": {"value": "kv-prod-synapse"}
}
```

---

## 🔒 Sécurité

### Managed Identity

```json
// Linked Service avec Managed Identity
{
    "name": "ls_adls_managed_identity",
    "properties": {
        "type": "AzureBlobFS",
        "typeProperties": {
            "url": "https://storageaccount.dfs.core.windows.net"
        }
        // Pas de credentials - utilise le Managed Identity du workspace
    }
}
```

### Key Vault Integration

```json
// Linked Service pour Key Vault
{
    "name": "ls_keyvault",
    "properties": {
        "type": "AzureKeyVault",
        "typeProperties": {
            "baseUrl": "https://kv-synapse.vault.azure.net/"
        }
    }
}

// Utilisation dans un autre Linked Service
{
    "name": "ls_sql_with_secret",
    "properties": {
        "type": "AzureSqlDatabase",
        "typeProperties": {
            "connectionString": {
                "type": "AzureKeyVaultSecret",
                "store": {
                    "referenceName": "ls_keyvault",
                    "type": "LinkedServiceReference"
                },
                "secretName": "sql-connection-string"
            }
        }
    }
}
```

### Managed Private Endpoints

```bash
# Créer un private endpoint managé
az synapse managed-private-endpoints create \
    --workspace-name synapse-workspace \
    --resource-group rg-analytics \
    --pe-name pe-storage \
    --target-resource-id "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Storage/storageAccounts/{account}" \
    --group-id dfs
```

---

## ✅ Bonnes Pratiques

### 1. Pipeline Design

```
Best Practices:
│
├── Modularization
│   ├── Separate pipelines by domain (sales, inventory, etc.)
│   ├── Use Execute Pipeline for reusable logic
│   └── Keep activities focused (single responsibility)
│
├── Error Handling
│   ├── Configure retry policies
│   ├── Use dependency conditions (Failed, Completed)
│   ├── Add notification activities on failure
│   └── Log errors to central table
│
├── Performance
│   ├── Parallelize where possible
│   ├── Right-size Spark pools for notebooks
│   ├── Use staging for Data Flows
│   └── Optimize SQL queries in activities
│
└── Maintainability
    ├── Use folders to organize pipelines
    ├── Add descriptions to activities
    ├── Use parameters over hardcoding
    └── Version control with Git
```

### 2. Naming Conventions

```
Naming Standards:
│
├── Pipelines:       pl_{domain}_{action}_{frequency}
│                    pl_sales_transform_daily
│
├── Datasets:        ds_{source}_{format}_{name}
│                    ds_adls_parquet_sales
│
├── Linked Services: ls_{type}_{purpose}
│                    ls_adls_curated
│
├── Data Flows:      df_{action}_{domain}
│                    df_transform_sales
│
├── Notebooks:       nb_{purpose}_{domain}
│                    nb_transform_sales
│
├── Triggers:        tr_{frequency}_{pipeline}
│                    tr_daily_sales_etl
│
└── Spark Pools:     spark{purpose}{size}
                     sparketlmedium
```

### 3. Monitoring & Alerting

```
Monitoring Checklist:
│
├── Enable Diagnostic Settings
│   └── Send to Log Analytics
│
├── Configure Alerts
│   ├── Pipeline failures
│   ├── Long-running activities
│   └── Spark pool capacity
│
├── Dashboard
│   ├── Pipeline success rate
│   ├── Average duration trends
│   └── Resource utilization
│
└── Regular Review
    ├── Failed run analysis
    ├── Performance optimization
    └── Cost analysis
```

---

## 📝 Checklist Entretien

```
┌─────────────────────────────────────────────────────────────────────────┐
│                CHECKLIST ENTRETIEN SYNAPSE PIPELINES                     │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  CONCEPTS DE BASE:                                                       │
│  □ Qu'est-ce que Synapse Pipelines ?                                    │
│    → Orchestration intégrée dans Synapse (basée sur ADF)               │
│  □ Différence avec Data Factory ?                                       │
│    → Intégration native Spark/SQL Pools, même workspace                │
│  □ Avantage principal ?                                                 │
│    → Unified experience: data + compute + orchestration                │
│                                                                          │
│  ACTIVITIES SPÉCIFIQUES:                                                 │
│  □ Activities Synapse-specific ?                                        │
│    → SynapseNotebook, SynapseSparkJobDef, SqlPoolStoredProc           │
│  □ Comment exécuter un notebook Spark ?                                 │
│    → SynapseNotebook activity avec sparkPool reference                 │
│  □ Comment charger dans SQL Pool ?                                      │
│    → Copy activity, COPY command, ou Spark synapsesql()               │
│                                                                          │
│  INTÉGRATION:                                                            │
│  □ Comment Spark écrit vers SQL Pool ?                                  │
│    → df.write.synapsesql("table") ou Synapse Connector                 │
│  □ Lake Database ?                                                      │
│    → Tables partagées entre Spark et Serverless SQL                    │
│  □ Global Parameters ?                                                  │
│    → Paramètres workspace-level partagés entre pipelines              │
│                                                                          │
│  TRIGGERS:                                                               │
│  □ Types de triggers ?                                                  │
│    → Schedule, Tumbling Window, Storage Event (same as ADF)           │
│  □ Comment passer windowStart/End ?                                     │
│    → @trigger().outputs.windowStartTime                                │
│                                                                          │
│  CI/CD:                                                                  │
│  □ Git integration ?                                                    │
│    → Manage Hub → Git configuration (Azure DevOps ou GitHub)          │
│  □ workspace_publish branch ?                                           │
│    → Contient les ARM templates auto-générés                           │
│  □ Déploiement multi-environnement ?                                    │
│    → Parameter files différents par environnement                      │
│                                                                          │
│  MONITORING:                                                             │
│  □ Où voir les runs ?                                                   │
│    → Monitor Hub → Pipeline runs / Spark applications                  │
│  □ Comment accéder au Spark UI ?                                        │
│    → Click sur Spark application dans Monitor Hub                      │
│                                                                          │
│  SÉCURITÉ:                                                               │
│  □ Authentication recommandée ?                                         │
│    → Managed Identity du workspace                                     │
│  □ Secrets ?                                                            │
│    → Key Vault Linked Service                                          │
│  □ Réseau privé ?                                                       │
│    → Managed VNet + Private Endpoints                                  │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Ressources

| Ressource | Lien |
|-----------|------|
| Documentation Synapse Pipelines | [docs.microsoft.com/azure/synapse-analytics/get-started-pipelines](https://docs.microsoft.com/azure/synapse-analytics/get-started-pipelines) |
| Activities | [docs.microsoft.com/azure/data-factory/concepts-pipelines-activities](https://docs.microsoft.com/azure/data-factory/concepts-pipelines-activities) |
| CI/CD Synapse | [docs.microsoft.com/azure/synapse-analytics/cicd/continuous-integration-delivery](https://docs.microsoft.com/azure/synapse-analytics/cicd/continuous-integration-delivery) |
| Synapse Notebook Activity | [docs.microsoft.com/azure/synapse-analytics/synapse-notebook-activity](https://docs.microsoft.com/azure/synapse-analytics/synapse-notebook-activity) |

---

<div align="center">

**Synapse Pipelines = ADF + Native Spark/SQL Integration = Unified Analytics 🌊**

</div>