# 🏭 Azure Data Factory - Guide Complet

> **Service d'orchestration ETL/ELT cloud-native - Équivalent Azure d'Apache Airflow**

[![Azure](https://img.shields.io/badge/Azure-Data%20Factory-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/services/data-factory/)

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Comparaison ADF vs Airflow](#-comparaison-adf-vs-airflow)
- [Architecture](#-architecture)
- [Composants Principaux](#-composants-principaux)
- [Pipelines](#-pipelines)
- [Activities](#-activities)
- [Datasets et Linked Services](#-datasets-et-linked-services)
- [Data Flows](#-data-flows)
- [Triggers](#-triggers)
- [Integration Runtime](#-integration-runtime)
- [Paramètres et Variables](#-paramètres-et-variables)
- [Control Flow](#-control-flow)
- [Monitoring](#-monitoring)
- [CI/CD et DevOps](#-cicd-et-devops)
- [Sécurité](#-sécurité)
- [Bonnes Pratiques](#-bonnes-pratiques)
- [Patterns Courants](#-patterns-courants)
- [Erreurs Courantes](#-erreurs-courantes)
- [Checklist Entretien](#-checklist-entretien)

---

## 🎯 Vue d'ensemble

### Qu'est-ce qu'Azure Data Factory ?

Azure Data Factory (ADF) est un service **ETL/ELT cloud-native** pour l'orchestration et l'intégration de données à grande échelle. C'est l'équivalent managé d'**Apache Airflow** sur Azure.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                      AZURE DATA FACTORY                                  │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                     ADF STUDIO (UI)                                │  │
│  │      Author │ Monitor │ Manage │ Git Integration                  │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                      PIPELINES                                     │  │
│  │                                                                    │  │
│  │   ┌─────────┐    ┌─────────┐    ┌─────────┐    ┌─────────┐      │  │
│  │   │ Copy    │───▶│ Data    │───▶│ Databricks│──▶│ Stored  │      │  │
│  │   │ Activity│    │  Flow   │    │ Notebook │   │  Proc   │      │  │
│  │   └─────────┘    └─────────┘    └─────────┘    └─────────┘      │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                    │                                    │
│       ┌────────────────────────────┼────────────────────────────────┐  │
│       │                            │                                │  │
│       ▼                            ▼                                ▼  │
│  ┌─────────────┐            ┌─────────────┐            ┌─────────────┐ │
│  │  Linked     │            │  Datasets   │            │  Triggers   │ │
│  │  Services   │            │             │            │             │ │
│  │ (Connections)│           │ (Data refs) │            │ (Schedule)  │ │
│  └─────────────┘            └─────────────┘            └─────────────┘ │
│                                    │                                    │
│                                    ▼                                    │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                   INTEGRATION RUNTIME                              │  │
│  │                                                                    │  │
│  │   ┌─────────────┐   ┌─────────────┐   ┌─────────────┐            │  │
│  │   │   Azure     │   │ Self-Hosted │   │  Azure-SSIS │            │  │
│  │   │   (Cloud)   │   │ (On-Premise)│   │  (SSIS Pkgs)│            │  │
│  │   └─────────────┘   └─────────────┘   └─────────────┘            │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Caractéristiques Principales

| Caractéristique | Description |
|-----------------|-------------|
| **90+ Connecteurs** | Sources cloud et on-premise |
| **Code-Free ETL** | Data Flows visuels |
| **Orchestration** | Pipelines avec dépendances |
| **Hybrid** | Self-hosted IR pour on-premise |
| **Serverless** | Pay-per-use, auto-scale |
| **Enterprise** | VNet, Private Link, RBAC |
| **DevOps** | Git integration, CI/CD |

### Cas d'Usage

| Cas d'Usage | Description |
|-------------|-------------|
| **Data Lake Ingestion** | Copier des données vers ADLS |
| **ETL/ELT Pipelines** | Transformer et charger des données |
| **Data Warehouse Loading** | Alimenter Synapse SQL |
| **Hybrid Integration** | Connecter on-premise et cloud |
| **Orchestration** | Coordonner Databricks, Synapse, etc. |
| **SSIS Migration** | Lift-and-shift packages SSIS |

---

## ⚖️ Comparaison ADF vs Airflow

### Tableau Comparatif Détaillé

| Aspect | Azure Data Factory | Apache Airflow |
|--------|-------------------|----------------|
| **Type** | Managed PaaS | Open-source (self-hosted ou managed) |
| **Interface** | UI visuelle + JSON | Code Python (DAGs) |
| **Langage** | JSON/ARM + UI | Python |
| **Scheduling** | Triggers (Schedule, Event, Tumbling) | Cron-based scheduler |
| **Connecteurs** | 90+ natifs | Operators/Hooks extensibles |
| **Transformation** | Data Flows (Spark) | Via external systems |
| **Copy Activity** | Native, optimisé | Via operators |
| **On-Premise** | Self-hosted IR | Nécessite setup réseau |
| **Coût** | Pay-per-use | Infrastructure + maintenance |
| **Learning Curve** | Faible (UI) | Moyenne (Python) |
| **Flexibilité** | Moyenne | Haute |
| **Debugging** | UI Monitor | Logs, UI (managed) |
| **Git Integration** | Native | Native |
| **Testing** | Limité | pytest, unittest |

### Équivalences Conceptuelles

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    ADF vs AIRFLOW CONCEPTS                               │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│   AZURE DATA FACTORY              APACHE AIRFLOW                        │
│   ──────────────────              ──────────────                        │
│                                                                         │
│   Pipeline            ═══════     DAG (Directed Acyclic Graph)         │
│                                                                         │
│   Activity            ═══════     Task / Operator                       │
│                                                                         │
│   Linked Service      ═══════     Connection                            │
│                                                                         │
│   Dataset             ═══════     (Pas d'équivalent direct)            │
│                                                                         │
│   Trigger             ═══════     Schedule / Sensor                     │
│                                                                         │
│   Integration Runtime ═══════     Executor (Celery, K8s, etc.)         │
│                                                                         │
│   Data Flow           ═══════     SparkSubmitOperator                  │
│                                                                         │
│   Copy Activity       ═══════     Transfer Operators                    │
│                                                                         │
│   Parameters          ═══════     DAG params / Variables               │
│                                                                         │
│   Variables           ═══════     XCom                                  │
│                                                                         │
│   ForEach Activity    ═══════     Dynamic Task Mapping                 │
│                                                                         │
│   If Condition        ═══════     BranchPythonOperator                 │
│                                                                         │
│   Execute Pipeline    ═══════     TriggerDagRunOperator                │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Migration Airflow → ADF

```python
# AIRFLOW DAG
from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.providers.databricks.operators.databricks import DatabricksSubmitRunOperator
from datetime import datetime

with DAG('etl_pipeline', start_date=datetime(2024,1,1), schedule='@daily') as dag:
    
    extract = PythonOperator(
        task_id='extract',
        python_callable=extract_data
    )
    
    transform = DatabricksSubmitRunOperator(
        task_id='transform',
        databricks_conn_id='databricks',
        json={'notebook_path': '/transform'}
    )
    
    load = PythonOperator(
        task_id='load',
        python_callable=load_data
    )
    
    extract >> transform >> load
```

```json
// ADF PIPELINE EQUIVALENT
{
    "name": "etl_pipeline",
    "properties": {
        "activities": [
            {
                "name": "Extract",
                "type": "Copy",
                "dependsOn": [],
                "inputs": [{"referenceName": "SourceDataset"}],
                "outputs": [{"referenceName": "RawDataset"}]
            },
            {
                "name": "Transform",
                "type": "DatabricksNotebook",
                "dependsOn": [{"activity": "Extract", "dependencyConditions": ["Succeeded"]}],
                "linkedServiceName": {"referenceName": "DatabricksLinkedService"},
                "typeProperties": {
                    "notebookPath": "/transform"
                }
            },
            {
                "name": "Load",
                "type": "Copy",
                "dependsOn": [{"activity": "Transform", "dependencyConditions": ["Succeeded"]}],
                "inputs": [{"referenceName": "TransformedDataset"}],
                "outputs": [{"referenceName": "WarehouseDataset"}]
            }
        ]
    }
}
```

---

## 🏗️ Architecture

### Architecture Globale

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    ADF ARCHITECTURE                                      │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│                        ┌─────────────────┐                              │
│                        │   ADF SERVICE   │                              │
│                        │   (Control)     │                              │
│                        └────────┬────────┘                              │
│                                 │                                       │
│              ┌──────────────────┼──────────────────┐                   │
│              │                  │                  │                   │
│              ▼                  ▼                  ▼                   │
│  ┌───────────────────┐ ┌───────────────────┐ ┌───────────────────┐    │
│  │   AZURE IR        │ │  SELF-HOSTED IR   │ │   AZURE-SSIS IR   │    │
│  │                   │ │                   │ │                   │    │
│  │  - Cloud compute  │ │  - On-premise    │ │  - SSIS packages  │    │
│  │  - Data Movement  │ │  - Private VNet  │ │  - Lift & shift   │    │
│  │  - Data Flows     │ │  - Firewall      │ │                   │    │
│  └─────────┬─────────┘ └─────────┬─────────┘ └─────────┬─────────┘    │
│            │                     │                     │               │
│            ▼                     ▼                     ▼               │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                      DATA SOURCES & SINKS                        │   │
│  │                                                                  │   │
│  │  ┌────────┐ ┌────────┐ ┌────────┐ ┌────────┐ ┌────────┐        │   │
│  │  │ Azure  │ │ Azure  │ │ SQL    │ │  On-   │ │ SaaS   │        │   │
│  │  │ Blob   │ │ SQL    │ │ Server │ │ Premise│ │(Sales- │        │   │
│  │  │Storage │ │  DB    │ │  (VM)  │ │  DBs   │ │ force) │        │   │
│  │  └────────┘ └────────┘ └────────┘ └────────┘ └────────┘        │   │
│  │                                                                  │   │
│  │  ┌────────┐ ┌────────┐ ┌────────┐ ┌────────┐ ┌────────┐        │   │
│  │  │ ADLS   │ │Synapse │ │Cosmos  │ │ AWS S3 │ │ REST   │        │   │
│  │  │ Gen2   │ │Analytics│ │  DB    │ │        │ │  API   │        │   │
│  │  └────────┘ └────────┘ └────────┘ └────────┘ └────────┘        │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Flux de Données Typique

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    TYPICAL DATA FLOW                                     │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  SOURCE              INGESTION           TRANSFORM           SINK       │
│                                                                         │
│  ┌─────────┐        ┌─────────┐         ┌─────────┐       ┌─────────┐  │
│  │         │        │  Copy   │         │  Data   │       │         │  │
│  │ On-Prem │───────▶│Activity │────────▶│  Flow   │──────▶│  ADLS   │  │
│  │   SQL   │        │         │         │ (Spark) │       │  Gen2   │  │
│  │         │        └─────────┘         └─────────┘       └────┬────┘  │
│  └─────────┘                                                   │       │
│                                                                │       │
│  ┌─────────┐        ┌─────────┐                               │       │
│  │         │        │  Copy   │                               │       │
│  │  REST   │───────▶│Activity │───────────────────────────────┤       │
│  │  API    │        │         │                               │       │
│  │         │        └─────────┘                               │       │
│  └─────────┘                                                   │       │
│                                                                ▼       │
│                                                          ┌─────────┐  │
│                                                          │ Synapse │  │
│                                                          │   SQL   │  │
│                                                          │  Pool   │  │
│                                                          └─────────┘  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🧩 Composants Principaux

### Hiérarchie des Ressources

```
Azure Subscription
    └── Resource Group
            └── Data Factory
                    ├── Pipelines
                    │   └── Activities
                    ├── Datasets
                    ├── Linked Services
                    ├── Data Flows
                    ├── Triggers
                    └── Integration Runtimes
```

### Créer une Data Factory (CLI)

```bash
# Créer une Data Factory
az datafactory create \
    --resource-group rg-data \
    --factory-name adf-analytics \
    --location westeurope

# Avec Managed VNet (recommandé pour sécurité)
az datafactory create \
    --resource-group rg-data \
    --factory-name adf-analytics \
    --location westeurope \
    --global-parameters \
        '{"environment": {"type": "String", "value": "production"}}'

# Lister les factories
az datafactory list --resource-group rg-data -o table
```

---

## 🔄 Pipelines

### Structure d'un Pipeline

```json
{
    "name": "IncrementalLoadPipeline",
    "properties": {
        "description": "Pipeline pour chargement incrémental",
        "activities": [...],
        "parameters": {
            "windowStart": {
                "type": "String"
            },
            "windowEnd": {
                "type": "String"
            }
        },
        "variables": {
            "rowCount": {
                "type": "Integer",
                "defaultValue": 0
            }
        },
        "annotations": ["ETL", "Daily"],
        "folder": {
            "name": "Sales"
        }
    }
}
```

### Pipeline avec Dépendances

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    PIPELINE WITH DEPENDENCIES                            │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│                    ┌───────────────┐                                    │
│                    │    Start      │                                    │
│                    └───────┬───────┘                                    │
│                            │                                            │
│               ┌────────────┴────────────┐                              │
│               │                         │                              │
│               ▼                         ▼                              │
│      ┌───────────────┐         ┌───────────────┐                      │
│      │ Copy Sales    │         │ Copy Products │                      │
│      │ (Succeeded)   │         │ (Succeeded)   │                      │
│      └───────┬───────┘         └───────┬───────┘                      │
│              │                         │                               │
│              └────────────┬────────────┘                               │
│                           │                                            │
│                           ▼                                            │
│                  ┌───────────────┐                                     │
│                  │  Data Flow    │                                     │
│                  │  Transform    │                                     │
│                  └───────┬───────┘                                     │
│                          │                                             │
│             ┌────────────┼────────────┐                               │
│             │            │            │                               │
│             ▼            ▼            ▼                               │
│    (Succeeded)    (Failed)     (Completed)                           │
│         │            │            │                                   │
│         ▼            ▼            ▼                                   │
│  ┌───────────┐ ┌───────────┐ ┌───────────┐                          │
│  │   Load    │ │   Send    │ │   Log     │                          │
│  │   DWH     │ │   Alert   │ │  Metrics  │                          │
│  └───────────┘ └───────────┘ └───────────┘                          │
│                                                                         │
│  DEPENDENCY CONDITIONS:                                                 │
│  ├── Succeeded: Continue if previous succeeded                         │
│  ├── Failed: Execute only if previous failed                           │
│  ├── Completed: Execute regardless of outcome                          │
│  └── Skipped: Execute if previous was skipped                          │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Exemple Pipeline JSON Complet

```json
{
    "name": "DailyETLPipeline",
    "properties": {
        "activities": [
            {
                "name": "GetLastWatermark",
                "type": "Lookup",
                "dependsOn": [],
                "policy": {
                    "timeout": "7.00:00:00",
                    "retry": 3,
                    "retryIntervalInSeconds": 30
                },
                "typeProperties": {
                    "source": {
                        "type": "AzureSqlSource",
                        "sqlReaderQuery": "SELECT MAX(ModifiedDate) as LastWatermark FROM dbo.watermarks WHERE TableName = 'Sales'"
                    },
                    "dataset": {
                        "referenceName": "WatermarkDataset",
                        "type": "DatasetReference"
                    }
                }
            },
            {
                "name": "CopyIncrementalData",
                "type": "Copy",
                "dependsOn": [
                    {
                        "activity": "GetLastWatermark",
                        "dependencyConditions": ["Succeeded"]
                    }
                ],
                "typeProperties": {
                    "source": {
                        "type": "SqlServerSource",
                        "sqlReaderQuery": {
                            "value": "SELECT * FROM Sales WHERE ModifiedDate > '@{activity('GetLastWatermark').output.firstRow.LastWatermark}'",
                            "type": "Expression"
                        }
                    },
                    "sink": {
                        "type": "ParquetSink",
                        "storeSettings": {
                            "type": "AzureBlobFSWriteSettings"
                        }
                    }
                },
                "inputs": [
                    {
                        "referenceName": "SqlServerSalesDataset",
                        "type": "DatasetReference"
                    }
                ],
                "outputs": [
                    {
                        "referenceName": "ADLSParquetDataset",
                        "type": "DatasetReference",
                        "parameters": {
                            "folderPath": {
                                "value": "@concat('sales/', formatDateTime(utcnow(), 'yyyy/MM/dd'))",
                                "type": "Expression"
                            }
                        }
                    }
                ]
            },
            {
                "name": "UpdateWatermark",
                "type": "StoredProcedure",
                "dependsOn": [
                    {
                        "activity": "CopyIncrementalData",
                        "dependencyConditions": ["Succeeded"]
                    }
                ],
                "typeProperties": {
                    "storedProcedureName": "dbo.UpdateWatermark",
                    "storedProcedureParameters": {
                        "TableName": {"value": "Sales", "type": "String"},
                        "NewWatermark": {
                            "value": {"value": "@utcnow()", "type": "Expression"},
                            "type": "DateTime"
                        }
                    }
                },
                "linkedServiceName": {
                    "referenceName": "AzureSqlLinkedService",
                    "type": "LinkedServiceReference"
                }
            }
        ],
        "parameters": {
            "runDate": {
                "type": "String",
                "defaultValue": "@utcnow()"
            }
        }
    }
}
```

---

## ⚙️ Activities

### Types d'Activities

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        ACTIVITY TYPES                                    │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  DATA MOVEMENT                    TRANSFORMATION                        │
│  ─────────────                    ──────────────                        │
│  ┌─────────────────┐              ┌─────────────────┐                  │
│  │ Copy Activity   │              │ Data Flow       │                  │
│  │ (90+ sources)   │              │ (Visual Spark)  │                  │
│  └─────────────────┘              └─────────────────┘                  │
│                                   ┌─────────────────┐                  │
│                                   │ Databricks      │                  │
│                                   │ Notebook/Jar    │                  │
│                                   └─────────────────┘                  │
│                                   ┌─────────────────┐                  │
│                                   │ HDInsight       │                  │
│                                   │ Spark/Hive/Pig  │                  │
│                                   └─────────────────┘                  │
│                                   ┌─────────────────┐                  │
│                                   │ Synapse         │                  │
│                                   │ Notebook/Spark  │                  │
│                                   └─────────────────┘                  │
│                                   ┌─────────────────┐                  │
│                                   │ Stored Procedure│                  │
│                                   └─────────────────┘                  │
│                                                                         │
│  CONTROL FLOW                     EXTERNAL                             │
│  ────────────                     ────────                             │
│  ┌─────────────────┐              ┌─────────────────┐                  │
│  │ ForEach         │              │ Web Activity    │                  │
│  │ If Condition    │              │ (REST API)      │                  │
│  │ Switch          │              └─────────────────┘                  │
│  │ Until           │              ┌─────────────────┐                  │
│  │ Wait            │              │ Azure Function  │                  │
│  │ Execute Pipeline│              └─────────────────┘                  │
│  │ Set Variable    │              ┌─────────────────┐                  │
│  │ Append Variable │              │ Azure Batch     │                  │
│  │ Lookup          │              └─────────────────┘                  │
│  │ Get Metadata    │              ┌─────────────────┐                  │
│  │ Validation      │              │ Azure ML        │                  │
│  │ Filter          │              └─────────────────┘                  │
│  │ Fail            │              ┌─────────────────┐                  │
│  └─────────────────┘              │ Logic App       │                  │
│                                   └─────────────────┘                  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Copy Activity

```json
{
    "name": "CopyFromSQLToADLS",
    "type": "Copy",
    "typeProperties": {
        "source": {
            "type": "AzureSqlSource",
            "sqlReaderQuery": "SELECT * FROM Sales WHERE Date >= '2024-01-01'"
        },
        "sink": {
            "type": "ParquetSink",
            "storeSettings": {
                "type": "AzureBlobFSWriteSettings",
                "copyBehavior": "PreserveHierarchy"
            },
            "formatSettings": {
                "type": "ParquetWriteSettings",
                "maxRowsPerFile": 1000000
            }
        },
        "enableStaging": true,
        "stagingSettings": {
            "linkedServiceName": {
                "referenceName": "StagingBlobStorage",
                "type": "LinkedServiceReference"
            },
            "path": "staging"
        },
        "parallelCopies": 32,
        "dataIntegrationUnits": 32
    }
}
```

### Databricks Notebook Activity

```json
{
    "name": "TransformData",
    "type": "DatabricksNotebook",
    "dependsOn": [
        {
            "activity": "CopyRawData",
            "dependencyConditions": ["Succeeded"]
        }
    ],
    "policy": {
        "timeout": "2.00:00:00",
        "retry": 2,
        "retryIntervalInSeconds": 60
    },
    "typeProperties": {
        "notebookPath": "/Repos/production/etl/transform_sales",
        "baseParameters": {
            "input_path": {
                "value": "@pipeline().parameters.sourcePath",
                "type": "Expression"
            },
            "output_path": {
                "value": "@pipeline().parameters.targetPath",
                "type": "Expression"
            },
            "run_date": {
                "value": "@formatDateTime(utcnow(), 'yyyy-MM-dd')",
                "type": "Expression"
            }
        },
        "libraries": [
            {"pypi": {"package": "great-expectations"}}
        ]
    },
    "linkedServiceName": {
        "referenceName": "AzureDatabricks",
        "type": "LinkedServiceReference"
    }
}
```

### Lookup Activity

```json
{
    "name": "GetTableList",
    "type": "Lookup",
    "typeProperties": {
        "source": {
            "type": "AzureSqlSource",
            "sqlReaderQuery": "SELECT TableName, SchemaName FROM dbo.ETLConfig WHERE IsActive = 1"
        },
        "dataset": {
            "referenceName": "ConfigDataset",
            "type": "DatasetReference"
        },
        "firstRowOnly": false
    }
}
```

### ForEach Activity

```json
{
    "name": "ProcessEachTable",
    "type": "ForEach",
    "dependsOn": [
        {
            "activity": "GetTableList",
            "dependencyConditions": ["Succeeded"]
        }
    ],
    "typeProperties": {
        "items": {
            "value": "@activity('GetTableList').output.value",
            "type": "Expression"
        },
        "isSequential": false,
        "batchCount": 10,
        "activities": [
            {
                "name": "CopyTable",
                "type": "Copy",
                "typeProperties": {
                    "source": {
                        "type": "AzureSqlSource",
                        "sqlReaderQuery": {
                            "value": "SELECT * FROM @{item().SchemaName}.@{item().TableName}",
                            "type": "Expression"
                        }
                    },
                    "sink": {
                        "type": "ParquetSink"
                    }
                }
            }
        ]
    }
}
```

---

## 📦 Datasets et Linked Services

### Linked Service (Connection)

```json
// Azure SQL Database
{
    "name": "AzureSqlLinkedService",
    "type": "Microsoft.DataFactory/factories/linkedservices",
    "properties": {
        "type": "AzureSqlDatabase",
        "typeProperties": {
            "connectionString": {
                "type": "AzureKeyVaultSecret",
                "store": {
                    "referenceName": "KeyVaultLinkedService",
                    "type": "LinkedServiceReference"
                },
                "secretName": "sql-connection-string"
            }
        }
    }
}

// Azure Data Lake Storage Gen2
{
    "name": "ADLSGen2LinkedService",
    "properties": {
        "type": "AzureBlobFS",
        "typeProperties": {
            "url": "https://mydatalake.dfs.core.windows.net",
            "accountKey": {
                "type": "AzureKeyVaultSecret",
                "store": {"referenceName": "KeyVaultLinkedService"},
                "secretName": "adls-account-key"
            }
        }
    }
}

// Databricks
{
    "name": "DatabricksLinkedService",
    "properties": {
        "type": "AzureDatabricks",
        "typeProperties": {
            "domain": "https://adb-xxxx.azuredatabricks.net",
            "authentication": "MSI",
            "workspaceResourceId": "/subscriptions/.../resourceGroups/.../providers/Microsoft.Databricks/workspaces/my-workspace",
            "newClusterNodeType": "Standard_DS3_v2",
            "newClusterNumOfWorker": "2:8",
            "newClusterSparkEnvVars": {
                "PYSPARK_PYTHON": "/databricks/python3/bin/python3"
            }
        }
    }
}
```

### Dataset

```json
// Parquet sur ADLS
{
    "name": "SalesParquetDataset",
    "properties": {
        "type": "Parquet",
        "linkedServiceName": {
            "referenceName": "ADLSGen2LinkedService",
            "type": "LinkedServiceReference"
        },
        "parameters": {
            "folderPath": {
                "type": "String"
            },
            "fileName": {
                "type": "String"
            }
        },
        "typeProperties": {
            "location": {
                "type": "AzureBlobFSLocation",
                "fileName": {
                    "value": "@dataset().fileName",
                    "type": "Expression"
                },
                "folderPath": {
                    "value": "@dataset().folderPath",
                    "type": "Expression"
                },
                "fileSystem": "curated"
            },
            "compressionCodec": "snappy"
        },
        "schema": [
            {"name": "order_id", "type": "INT64"},
            {"name": "customer_id", "type": "INT64"},
            {"name": "amount", "type": "DECIMAL"},
            {"name": "order_date", "type": "DATE"}
        ]
    }
}

// Delta Lake
{
    "name": "SalesDeltaDataset",
    "properties": {
        "type": "AzureDatabricksDeltaLakeDataset",
        "linkedServiceName": {
            "referenceName": "DatabricksLinkedService"
        },
        "typeProperties": {
            "table": "sales.orders"
        }
    }
}
```

---

## 🌊 Data Flows

### Qu'est-ce qu'un Data Flow ?

Les **Data Flows** permettent de créer des transformations visuellement, exécutées sur **Spark** en arrière-plan.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         DATA FLOW EXAMPLE                                │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌─────────┐    ┌─────────┐    ┌─────────┐    ┌─────────┐             │
│  │ Source  │───▶│ Filter  │───▶│  Join   │───▶│Aggregate│             │
│  │ (Sales) │    │(Active) │    │(Product)│    │(by Reg) │             │
│  └─────────┘    └─────────┘    └────┬────┘    └────┬────┘             │
│                                     │              │                   │
│                 ┌─────────┐         │              │                   │
│                 │ Source  │─────────┘              │                   │
│                 │(Products)│                        │                   │
│                 └─────────┘                        │                   │
│                                                    ▼                   │
│                                   ┌─────────┐    ┌─────────┐          │
│                                   │ Derived │───▶│  Sink   │          │
│                                   │ Column  │    │ (ADLS)  │          │
│                                   └─────────┘    └─────────┘          │
│                                                                         │
│  TRANSFORMATIONS DISPONIBLES:                                          │
│  ├── Source / Sink                                                     │
│  ├── Filter / Select / Sort                                            │
│  ├── Join (Inner, Left, Right, Full, Cross)                           │
│  ├── Aggregate (Group By, Window)                                      │
│  ├── Derived Column                                                    │
│  ├── Pivot / Unpivot                                                   │
│  ├── Union / Exists / Lookup                                           │
│  ├── Conditional Split                                                  │
│  ├── Alter Row (Insert, Update, Delete, Upsert)                       │
│  ├── Window Functions                                                  │
│  ├── Rank / Surrogate Key                                              │
│  ├── Flatten (JSON arrays)                                             │
│  └── External Call (REST API)                                          │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Data Flow JSON

```json
{
    "name": "TransformSalesDataFlow",
    "properties": {
        "type": "MappingDataFlow",
        "typeProperties": {
            "sources": [
                {
                    "name": "SalesSource",
                    "dataset": {"referenceName": "RawSalesDataset"}
                },
                {
                    "name": "ProductsSource",
                    "dataset": {"referenceName": "ProductsDataset"}
                }
            ],
            "sinks": [
                {
                    "name": "OutputSink",
                    "dataset": {"referenceName": "CuratedSalesDataset"}
                }
            ],
            "transformations": [
                {
                    "name": "FilterActive",
                    "description": "Filter active sales only"
                },
                {
                    "name": "JoinProducts",
                    "description": "Enrich with product info"
                },
                {
                    "name": "AggregateByRegion",
                    "description": "Sum by region"
                }
            ],
            "script": "source(output(...), allowSchemaDrift: true) ~> SalesSource\nSalesSource filter(status == 'ACTIVE') ~> FilterActive\nFilterActive, ProductsSource join(product_id == Products.id) ~> JoinProducts\nJoinProducts aggregate(groupBy(region), total = sum(amount)) ~> AggregateByRegion\nAggregateByRegion sink(allowSchemaDrift: true) ~> OutputSink"
        }
    }
}
```

### Data Flow Activity dans Pipeline

```json
{
    "name": "ExecuteDataFlow",
    "type": "ExecuteDataFlow",
    "typeProperties": {
        "dataFlow": {
            "referenceName": "TransformSalesDataFlow",
            "type": "DataFlowReference"
        },
        "compute": {
            "coreCount": 8,
            "computeType": "General"
        },
        "traceLevel": "Fine",
        "staging": {
            "linkedService": {
                "referenceName": "StagingBlobStorage"
            },
            "folderPath": "staging/dataflow"
        }
    }
}
```

---

## ⏰ Triggers

### Types de Triggers

```
┌─────────────────────────────────────────────────────────────────────────┐
│                          TRIGGER TYPES                                   │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  SCHEDULE TRIGGER                 TUMBLING WINDOW TRIGGER               │
│  ────────────────                 ───────────────────────               │
│                                                                         │
│  ┌─────┬─────┬─────┬─────┐       ┌─────┬─────┬─────┬─────┐            │
│  │ Run │ Run │ Run │ Run │       │Win1 │Win2 │Win3 │Win4 │            │
│  └──┬──┴──┬──┴──┬──┴──┬──┘       └──┬──┴──┬──┴──┬──┴──┬──┘            │
│     │     │     │     │             │     │     │     │                │
│  ───●─────●─────●─────●───▶      ───┼─────┼─────┼─────┼───▶           │
│     6AM   6AM   6AM   6AM           │     │     │     │                │
│                                      │     │     │     │                │
│  - Cron-like schedule              - Fixed-size windows               │
│  - One-time or recurring           - Supports backfill                │
│  - Independent runs                - Dependencies between windows     │
│                                     - Retry with state                 │
│                                                                         │
│  EVENT TRIGGER                     CUSTOM EVENT TRIGGER                 │
│  ─────────────                     ────────────────────                 │
│                                                                         │
│  Blob Created ───▶ Pipeline       Event Grid ───▶ Pipeline             │
│                                                                         │
│  - Blob storage events            - Azure Event Grid events            │
│  - File arrival patterns          - Custom event schemas               │
│  - Folder monitoring              - Any Event Grid source              │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Schedule Trigger

```json
{
    "name": "DailyTrigger",
    "properties": {
        "type": "ScheduleTrigger",
        "typeProperties": {
            "recurrence": {
                "frequency": "Day",
                "interval": 1,
                "startTime": "2024-01-01T06:00:00Z",
                "timeZone": "Romance Standard Time",
                "schedule": {
                    "hours": [6],
                    "minutes": [0]
                }
            }
        },
        "pipelines": [
            {
                "pipelineReference": {
                    "referenceName": "DailyETLPipeline",
                    "type": "PipelineReference"
                },
                "parameters": {
                    "runDate": "@trigger().scheduledTime"
                }
            }
        ]
    }
}
```

### Tumbling Window Trigger

```json
{
    "name": "HourlyTumblingWindow",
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
            },
            "dependsOn": [
                {
                    "type": "TumblingWindowTriggerDependencyReference",
                    "referenceTrigger": {
                        "referenceName": "UpstreamTrigger"
                    },
                    "offset": "-01:00:00",
                    "size": "01:00:00"
                }
            ]
        },
        "pipeline": {
            "pipelineReference": {
                "referenceName": "HourlyProcessingPipeline"
            },
            "parameters": {
                "windowStart": "@trigger().outputs.windowStartTime",
                "windowEnd": "@trigger().outputs.windowEndTime"
            }
        }
    }
}
```

### Blob Event Trigger

```json
{
    "name": "NewFileTrigger",
    "properties": {
        "type": "BlobEventsTrigger",
        "typeProperties": {
            "blobPathBeginsWith": "/raw/sales/",
            "blobPathEndsWith": ".csv",
            "ignoreEmptyBlobs": true,
            "scope": "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Storage/storageAccounts/{account}",
            "events": ["Microsoft.Storage.BlobCreated"]
        },
        "pipelines": [
            {
                "pipelineReference": {
                    "referenceName": "ProcessNewFilePipeline"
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

## 🖥️ Integration Runtime

### Types d'Integration Runtime

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    INTEGRATION RUNTIME TYPES                             │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  AZURE IR                                                               │
│  ─────────                                                              │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │  • Auto-provisioned by Azure                                     │   │
│  │  • Serverless, scales automatically                              │   │
│  │  • Used for cloud-to-cloud data movement                        │   │
│  │  • Runs Data Flows (Spark clusters)                             │   │
│  │  • Managed VNet option for security                             │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  SELF-HOSTED IR                                                         │
│  ──────────────                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │  • Installed on-premise or in Azure VM                          │   │
│  │  • Access to private network resources                          │   │
│  │  • Firewall traversal (outbound only)                           │   │
│  │  • High availability (multiple nodes)                           │   │
│  │  • Used for on-premise data sources                             │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  AZURE-SSIS IR                                                          │
│  ─────────────                                                          │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │  • Dedicated cluster for SSIS packages                          │   │
│  │  • Lift-and-shift existing SSIS workloads                       │   │
│  │  • SSISDB catalog in Azure SQL                                  │   │
│  │  • VNet integration                                              │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Créer un Self-Hosted IR

```bash
# Créer via CLI
az datafactory integration-runtime self-hosted create \
    --resource-group rg-data \
    --factory-name adf-analytics \
    --name SelfHostedIR

# Récupérer la clé d'authentification
az datafactory integration-runtime list-auth-key \
    --resource-group rg-data \
    --factory-name adf-analytics \
    --integration-runtime-name SelfHostedIR

# Installer sur le serveur on-premise:
# 1. Télécharger depuis https://www.microsoft.com/download/details.aspx?id=39717
# 2. Installer et configurer avec la clé
```

### Azure IR avec Managed VNet

```json
{
    "name": "ManagedVNetIR",
    "properties": {
        "type": "Managed",
        "typeProperties": {
            "computeProperties": {
                "location": "West Europe",
                "dataFlowProperties": {
                    "computeType": "General",
                    "coreCount": 8,
                    "timeToLive": 10
                }
            }
        },
        "managedVirtualNetwork": {
            "type": "ManagedVirtualNetworkReference",
            "referenceName": "default"
        }
    }
}
```

---

## 🔧 Paramètres et Variables

### Pipeline Parameters

```json
{
    "name": "ParameterizedPipeline",
    "properties": {
        "parameters": {
            "sourceTable": {
                "type": "String",
                "defaultValue": "sales"
            },
            "targetPath": {
                "type": "String"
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
}
```

### Variables

```json
{
    "variables": {
        "rowCount": {
            "type": "Integer",
            "defaultValue": 0
        },
        "errorMessages": {
            "type": "Array",
            "defaultValue": []
        },
        "status": {
            "type": "String",
            "defaultValue": "PENDING"
        }
    }
}
```

### Set Variable Activity

```json
{
    "name": "SetRowCount",
    "type": "SetVariable",
    "typeProperties": {
        "variableName": "rowCount",
        "value": {
            "value": "@activity('CopyData').output.rowsCopied",
            "type": "Expression"
        }
    }
}
```

### Expressions Utiles

```javascript
// Date/Time
@utcnow()                                    // Current UTC time
@formatDateTime(utcnow(), 'yyyy-MM-dd')     // Format date
@adddays(utcnow(), -1)                       // Yesterday
@startOfDay(utcnow())                        // Start of today
@startOfMonth(utcnow())                      // Start of month

// String
@concat('prefix_', pipeline().parameters.name)
@substring('hello world', 0, 5)              // 'hello'
@replace('hello', 'l', 'L')                  // 'heLLo'
@toLower('HELLO')                            // 'hello'
@split('a,b,c', ',')                         // ['a','b','c']

// Pipeline Info
@pipeline().RunId                             // Current run ID
@pipeline().TriggerName                       // Trigger name
@pipeline().parameters.paramName              // Parameter value

// Activity Outputs
@activity('LookupActivity').output.firstRow.column1
@activity('CopyActivity').output.rowsCopied
@activity('CopyActivity').output.dataWritten

// Conditions
@if(equals(pipeline().parameters.env, 'prod'), 'production', 'development')
@coalesce(pipeline().parameters.value, 'default')

// Arrays
@first(activity('Lookup').output.value)
@last(activity('Lookup').output.value)
@length(activity('Lookup').output.value)

// Trigger
@trigger().outputs.windowStartTime           // Tumbling window start
@trigger().outputs.windowEndTime             // Tumbling window end
@trigger().scheduledTime                     // Schedule trigger time
@triggerBody().fileName                      // Blob event trigger
```

---

## 🔀 Control Flow

### If Condition

```json
{
    "name": "CheckRowCount",
    "type": "IfCondition",
    "typeProperties": {
        "expression": {
            "value": "@greater(activity('CopyData').output.rowsCopied, 0)",
            "type": "Expression"
        },
        "ifTrueActivities": [
            {
                "name": "LogSuccess",
                "type": "Web",
                "typeProperties": {
                    "url": "https://api.example.com/log",
                    "method": "POST",
                    "body": {"status": "success", "rows": "@activity('CopyData').output.rowsCopied"}
                }
            }
        ],
        "ifFalseActivities": [
            {
                "name": "SendAlert",
                "type": "Web",
                "typeProperties": {
                    "url": "https://api.example.com/alert",
                    "method": "POST",
                    "body": {"message": "No data found"}
                }
            }
        ]
    }
}
```

### Switch

```json
{
    "name": "RouteByRegion",
    "type": "Switch",
    "typeProperties": {
        "on": {
            "value": "@pipeline().parameters.region",
            "type": "Expression"
        },
        "cases": [
            {
                "value": "US",
                "activities": [...]
            },
            {
                "value": "EU",
                "activities": [...]
            }
        ],
        "defaultActivities": [...]
    }
}
```

### Until Loop

```json
{
    "name": "WaitForCompletion",
    "type": "Until",
    "typeProperties": {
        "expression": {
            "value": "@equals(variables('status'), 'COMPLETED')",
            "type": "Expression"
        },
        "timeout": "01:00:00",
        "activities": [
            {
                "name": "CheckStatus",
                "type": "Web",
                "typeProperties": {
                    "url": "https://api.example.com/status/@{pipeline().RunId}",
                    "method": "GET"
                }
            },
            {
                "name": "UpdateStatus",
                "type": "SetVariable",
                "dependsOn": [{"activity": "CheckStatus", "dependencyConditions": ["Succeeded"]}],
                "typeProperties": {
                    "variableName": "status",
                    "value": "@activity('CheckStatus').output.status"
                }
            },
            {
                "name": "Wait30Seconds",
                "type": "Wait",
                "dependsOn": [{"activity": "UpdateStatus", "dependencyConditions": ["Succeeded"]}],
                "typeProperties": {
                    "waitTimeInSeconds": 30
                }
            }
        ]
    }
}
```

### Execute Pipeline (Child Pipeline)

```json
{
    "name": "CallChildPipeline",
    "type": "ExecutePipeline",
    "typeProperties": {
        "pipeline": {
            "referenceName": "ChildPipeline",
            "type": "PipelineReference"
        },
        "waitOnCompletion": true,
        "parameters": {
            "inputPath": "@pipeline().parameters.sourcePath",
            "outputPath": "@pipeline().parameters.targetPath"
        }
    }
}
```

---

## 📊 Monitoring

### ADF Monitor UI

```
┌─────────────────────────────────────────────────────────────────────────┐
│                      ADF MONITOR DASHBOARD                               │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  Pipeline Runs                                                          │
│  ├── Filter by: Status, Pipeline, Trigger, Time range                  │
│  ├── Run ID, Start/End time, Duration, Status                         │
│  └── Drill-down to Activity runs                                       │
│                                                                         │
│  Activity Runs                                                          │
│  ├── Activity name, Type, Duration, Status                             │
│  ├── Input/Output JSON                                                 │
│  └── Error details                                                     │
│                                                                         │
│  Trigger Runs                                                           │
│  ├── Trigger name, Type, Time, Status                                  │
│  └── Parameters passed                                                 │
│                                                                         │
│  Integration Runtime                                                    │
│  ├── Node status, CPU/Memory usage                                     │
│  └── Concurrent jobs                                                   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Log Analytics Integration

```bash
# Activer les diagnostics
az monitor diagnostic-settings create \
    --name adf-diagnostics \
    --resource "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.DataFactory/factories/{factory}" \
    --workspace "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.OperationalInsights/workspaces/{workspace}" \
    --logs '[
        {"category": "PipelineRuns", "enabled": true},
        {"category": "ActivityRuns", "enabled": true},
        {"category": "TriggerRuns", "enabled": true}
    ]'
```

### KQL Queries

```kusto
// Pipeline failures last 24h
ADFPipelineRun
| where TimeGenerated > ago(24h)
| where Status == "Failed"
| project TimeGenerated, PipelineName, Status, ErrorMessage
| order by TimeGenerated desc

// Average duration by pipeline
ADFPipelineRun
| where TimeGenerated > ago(7d)
| where Status == "Succeeded"
| summarize AvgDuration = avg(End - Start) by PipelineName
| order by AvgDuration desc

// Activity errors
ADFActivityRun
| where TimeGenerated > ago(24h)
| where Status == "Failed"
| project TimeGenerated, PipelineName, ActivityName, ErrorMessage
| order by TimeGenerated desc

// Data volume copied
ADFActivityRun
| where TimeGenerated > ago(7d)
| where ActivityType == "Copy"
| summarize TotalDataRead = sum(DataRead), TotalDataWritten = sum(DataWritten) by bin(TimeGenerated, 1d)
```

### Alertes

```json
{
    "type": "Microsoft.Insights/metricAlerts",
    "properties": {
        "description": "Alert on pipeline failures",
        "severity": 2,
        "enabled": true,
        "scopes": ["/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.DataFactory/factories/{factory}"],
        "evaluationFrequency": "PT5M",
        "windowSize": "PT15M",
        "criteria": {
            "allOf": [
                {
                    "name": "PipelineFailedRuns",
                    "metricName": "PipelineFailedRuns",
                    "operator": "GreaterThan",
                    "threshold": 0,
                    "timeAggregation": "Total"
                }
            ]
        },
        "actions": [
            {
                "actionGroupId": "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Insights/actionGroups/{ag}"
            }
        ]
    }
}
```

---

## 🚀 CI/CD et DevOps

### Git Integration

```
┌─────────────────────────────────────────────────────────────────────────┐
│                      GIT INTEGRATION WORKFLOW                            │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│   DEVELOPMENT                    PRODUCTION                             │
│                                                                         │
│   ┌───────────────┐             ┌───────────────┐                      │
│   │  ADF Studio   │             │  ADF Studio   │                      │
│   │  (DEV)        │             │  (PROD)       │                      │
│   └───────┬───────┘             └───────▲───────┘                      │
│           │                             │                               │
│           │ Push                        │ Deploy                        │
│           ▼                             │                               │
│   ┌───────────────┐    PR/Review  ┌─────┴─────────┐                    │
│   │  Feature      │──────────────▶│    Main       │                    │
│   │  Branch       │               │    Branch     │                    │
│   └───────────────┘               └───────┬───────┘                    │
│                                           │                             │
│                                           │ CI/CD                       │
│                                           ▼                             │
│                                   ┌───────────────┐                    │
│                                   │ Azure DevOps/ │                    │
│                                   │ GitHub Actions│                    │
│                                   └───────────────┘                    │
│                                                                         │
│  BRANCH STRUCTURE:                                                      │
│  ├── main (production-ready)                                           │
│  ├── develop (integration)                                             │
│  └── feature/* (development)                                           │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### ARM Template Deployment

```yaml
# azure-pipelines.yml
trigger:
  branches:
    include:
      - main

pool:
  vmImage: 'ubuntu-latest'

variables:
  - group: adf-prod-vars

stages:
  - stage: Build
    jobs:
      - job: BuildARMTemplate
        steps:
          - task: NodeTool@0
            inputs:
              versionSpec: '14.x'
          
          - task: Npm@1
            inputs:
              command: 'install'
              workingDir: '$(Build.Repository.LocalPath)'
              
          - task: Npm@1
            inputs:
              command: 'custom'
              customCommand: 'run build export $(Build.Repository.LocalPath) /subscriptions/$(subscriptionId)/resourceGroups/$(resourceGroup)/providers/Microsoft.DataFactory/factories/$(factoryName)'
              workingDir: '$(Build.Repository.LocalPath)'
          
          - publish: $(Build.Repository.LocalPath)/armTemplate
            artifact: ArmTemplates

  - stage: DeployToProd
    dependsOn: Build
    jobs:
      - deployment: DeployADF
        environment: 'production'
        strategy:
          runOnce:
            deploy:
              steps:
                - task: AzureResourceManagerTemplateDeployment@3
                  inputs:
                    azureResourceManagerConnection: 'AzureConnection'
                    subscriptionId: '$(subscriptionId)'
                    resourceGroupName: '$(resourceGroup)'
                    location: 'West Europe'
                    templateLocation: 'Pipeline'
                    csmFile: '$(Pipeline.Workspace)/ArmTemplates/ARMTemplateForFactory.json'
                    csmParametersFile: '$(Pipeline.Workspace)/ArmTemplates/ARMTemplateParametersForFactory.json'
                    overrideParameters: '-factoryName $(prodFactoryName) -AzureSqlLinkedService_connectionString $(sqlConnectionString)'
```

### Paramétrage Multi-Environnement

```json
// ARMTemplateParametersForFactory.json
{
    "$schema": "https://schema.management.azure.com/schemas/2015-01-01/deploymentParameters.json#",
    "contentVersion": "1.0.0.0",
    "parameters": {
        "factoryName": {
            "value": "adf-prod"
        },
        "AzureSqlLinkedService_connectionString": {
            "value": ""
        },
        "ADLSLinkedService_accountKey": {
            "reference": {
                "keyVault": {
                    "id": "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.KeyVault/vaults/{vault}"
                },
                "secretName": "adls-account-key"
            }
        }
    }
}
```

---

## 🔒 Sécurité

### Authentication Methods

| Méthode | Use Case |
|---------|----------|
| **Managed Identity** | Azure resources (recommandé) |
| **Service Principal** | Cross-tenant, non-Azure |
| **SQL Authentication** | SQL Server legacy |
| **Key Vault** | Secrets management |
| **Account Key** | Storage accounts |

### Managed Identity

```json
{
    "name": "ADLSLinkedService",
    "properties": {
        "type": "AzureBlobFS",
        "typeProperties": {
            "url": "https://mydatalake.dfs.core.windows.net"
        },
        "connectVia": {
            "referenceName": "AutoResolveIntegrationRuntime",
            "type": "IntegrationRuntimeReference"
        }
    }
}

// Assigner le rôle Storage Blob Data Contributor à l'identité ADF
```

### Private Endpoints

```bash
# Créer un private endpoint pour ADF
az network private-endpoint create \
    --name adf-private-endpoint \
    --resource-group rg-data \
    --vnet-name my-vnet \
    --subnet private-subnet \
    --private-connection-resource-id "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.DataFactory/factories/{factory}" \
    --group-id dataFactory \
    --connection-name adf-connection
```

### RBAC Roles

| Role | Description |
|------|-------------|
| **Data Factory Contributor** | Full access except permissions |
| **Data Factory Operator** | Run/Monitor pipelines |
| **Contributor** | All including permissions |
| **Reader** | View only |

---

## ✅ Bonnes Pratiques

### 1. Organisation

```
ADF Structure:
│
├── Pipelines/
│   ├── Ingestion/
│   │   ├── pl_ingest_sql_to_raw
│   │   └── pl_ingest_api_to_raw
│   ├── Transformation/
│   │   ├── pl_transform_sales
│   │   └── pl_transform_inventory
│   ├── Loading/
│   │   ├── pl_load_dwh
│   │   └── pl_load_curated
│   └── Orchestration/
│       └── pl_master_daily_etl
│
├── DataFlows/
│   ├── df_transform_sales
│   └── df_aggregate_metrics
│
├── Datasets/
│   ├── ds_sql_*
│   ├── ds_adls_raw_*
│   ├── ds_adls_curated_*
│   └── ds_synapse_*
│
└── LinkedServices/
    ├── ls_keyvault
    ├── ls_sql_source
    ├── ls_adls
    └── ls_synapse
```

### 2. Naming Conventions

```
Naming Standards:
│
├── Pipelines:      pl_{action}_{source}_{target}
│                   pl_ingest_sql_to_adls
│
├── Datasets:       ds_{system}_{format}_{name}
│                   ds_adls_parquet_sales
│
├── Linked Services: ls_{system}_{env}
│                   ls_sql_prod
│
├── Data Flows:     df_{action}_{domain}
│                   df_transform_sales
│
├── Triggers:       tr_{frequency}_{pipeline}
│                   tr_daily_etl_master
│
└── Integration RT: ir_{type}_{location}
                   ir_selfhosted_onprem
```

### 3. Error Handling

```json
{
    "name": "MasterPipeline",
    "activities": [
        {
            "name": "TryBlock",
            "type": "ExecutePipeline",
            "typeProperties": {
                "pipeline": {"referenceName": "ETLPipeline"}
            }
        },
        {
            "name": "CatchBlock",
            "type": "Web",
            "dependsOn": [
                {"activity": "TryBlock", "dependencyConditions": ["Failed"]}
            ],
            "typeProperties": {
                "url": "https://hooks.slack.com/services/xxx",
                "method": "POST",
                "body": {
                    "text": "Pipeline failed: @{pipeline().Pipeline} - @{activity('TryBlock').Error.message}"
                }
            }
        },
        {
            "name": "FinallyBlock",
            "type": "StoredProcedure",
            "dependsOn": [
                {"activity": "TryBlock", "dependencyConditions": ["Completed"]}
            ],
            "typeProperties": {
                "storedProcedureName": "LogPipelineRun"
            }
        }
    ]
}
```

### 4. Performance

```
Performance Checklist:
│
├── Copy Activity
│   ├── Use DIU (Data Integration Units) 2-256
│   ├── Enable staging for large copies
│   ├── Parallel copies: 2-50
│   └── Use PolyBase for Synapse
│
├── Data Flows
│   ├── Right-size compute (General, Compute, Memory)
│   ├── Use TTL for warm clusters
│   ├── Partition data appropriately
│   └── Enable Debug mode judiciously
│
└── General
    ├── Use Managed VNet to reduce latency
    ├── Choose IR close to data sources
    └── Monitor and tune DIU usage
```

---

## 🔄 Patterns Courants

### Pattern: Incremental Load

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    INCREMENTAL LOAD PATTERN                              │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│   ┌────────────┐    ┌────────────┐    ┌────────────┐    ┌────────────┐│
│   │  Lookup    │───▶│   Copy     │───▶│  Update    │───▶│   Log      ││
│   │ Watermark  │    │ Delta Data │    │ Watermark  │    │  Result    ││
│   └────────────┘    └────────────┘    └────────────┘    └────────────┘│
│                                                                         │
│   Watermark Table:                                                      │
│   ┌──────────────┬───────────────────────┐                             │
│   │ TableName    │ LastModifiedDate      │                             │
│   ├──────────────┼───────────────────────┤                             │
│   │ Sales        │ 2024-12-07 23:59:59   │                             │
│   └──────────────┴───────────────────────┘                             │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Pattern: Dynamic Pipeline

```json
{
    "name": "DynamicTableCopy",
    "activities": [
        {
            "name": "GetTables",
            "type": "Lookup",
            "typeProperties": {
                "source": {"type": "AzureSqlSource", "sqlReaderQuery": "SELECT * FROM config.tables WHERE active=1"},
                "firstRowOnly": false
            }
        },
        {
            "name": "ForEachTable",
            "type": "ForEach",
            "dependsOn": [{"activity": "GetTables", "dependencyConditions": ["Succeeded"]}],
            "typeProperties": {
                "items": "@activity('GetTables').output.value",
                "isSequential": false,
                "batchCount": 10,
                "activities": [
                    {
                        "name": "CopyTable",
                        "type": "Copy",
                        "typeProperties": {
                            "source": {
                                "type": "AzureSqlSource",
                                "sqlReaderQuery": "SELECT * FROM @{item().schema}.@{item().table}"
                            },
                            "sink": {
                                "type": "ParquetSink"
                            }
                        },
                        "outputs": [{
                            "referenceName": "GenericParquetDataset",
                            "parameters": {"path": "@{item().schema}/@{item().table}"}
                        }]
                    }
                ]
            }
        }
    ]
}
```

### Pattern: Master-Child Pipelines

```
Master Pipeline                     Child Pipelines
────────────────                    ────────────────

┌──────────────────┐
│ pl_master_daily  │
│                  │
│  ┌────────────┐  │               ┌──────────────────┐
│  │ Execute    │──┼──────────────▶│ pl_ingest_sales  │
│  │ Ingest     │  │               └──────────────────┘
│  └─────┬──────┘  │
│        │         │               ┌──────────────────┐
│  ┌─────▼──────┐  │               │ pl_transform_    │
│  │ Execute    │──┼──────────────▶│ sales            │
│  │ Transform  │  │               └──────────────────┘
│  └─────┬──────┘  │
│        │         │               ┌──────────────────┐
│  ┌─────▼──────┐  │               │ pl_load_         │
│  │ Execute    │──┼──────────────▶│ warehouse        │
│  │ Load       │  │               └──────────────────┘
│  └────────────┘  │
│                  │
└──────────────────┘
```

---

## ❌ Erreurs Courantes

### 1. Integration Runtime Not Available

```
Error: The Integration Runtime 'SelfHostedIR' is not available
```

**Solutions:**
- Vérifier que le service IR est démarré
- Vérifier la connectivité réseau
- Augmenter le nombre de nodes IR

### 2. Copy Activity Timeout

```
Error: Copy activity timed out
```

**Solutions:**
- Augmenter le timeout dans la policy
- Utiliser le staging pour grandes copies
- Augmenter les DIU (Data Integration Units)
- Vérifier la performance du source/sink

### 3. Expression Evaluation Error

```
Error: Expression cannot be evaluated
```

**Solutions:**
- Vérifier la syntaxe de l'expression
- Utiliser `@coalesce()` pour les valeurs null
- Tester dans le mode Debug

### 4. Concurrent Limit Exceeded

```
Error: Maximum concurrent runs exceeded
```

**Solutions:**
- Réduire la concurrence dans ForEach
- Ajuster le max concurrent runs du trigger
- Utiliser des queues ou delays

---

## 📝 Checklist Entretien

```
┌─────────────────────────────────────────────────────────────────────────┐
│                 CHECKLIST ENTRETIEN AZURE DATA FACTORY                   │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  CONCEPTS DE BASE:                                                       │
│  □ Qu'est-ce qu'Azure Data Factory ?                                    │
│    → Service ETL/ELT managé pour orchestration de données               │
│  □ Comparaison avec Airflow ?                                           │
│    → ADF = UI visuelle/JSON, Airflow = Python DAGs                     │
│  □ Principaux composants ?                                              │
│    → Pipelines, Activities, Datasets, Linked Services, Triggers, IR    │
│                                                                          │
│  PIPELINES ET ACTIVITIES:                                                │
│  □ Types d'activities ?                                                 │
│    → Copy, Data Flow, Databricks, ForEach, If, Execute Pipeline...     │
│  □ Dependency conditions ?                                              │
│    → Succeeded, Failed, Completed, Skipped                              │
│  □ Différence Pipeline vs Data Flow ?                                   │
│    → Pipeline = orchestration, Data Flow = transformation Spark        │
│                                                                          │
│  TRIGGERS:                                                               │
│  □ Types de triggers ?                                                  │
│    → Schedule, Tumbling Window, Event (Blob, Custom)                   │
│  □ Différence Schedule vs Tumbling Window ?                             │
│    → Tumbling = fenêtres fixes avec state, backfill, dépendances       │
│                                                                          │
│  INTEGRATION RUNTIME:                                                    │
│  □ Types d'IR ?                                                         │
│    → Azure (cloud), Self-hosted (on-prem), Azure-SSIS                  │
│  □ Quand utiliser Self-hosted IR ?                                      │
│    → Accès on-premise, private network, firewall                       │
│                                                                          │
│  DATA FLOWS:                                                             │
│  □ Qu'est-ce qu'un Data Flow ?                                          │
│    → Transformation visuelle exécutée sur Spark                        │
│  □ Types de transformations ?                                           │
│    → Join, Aggregate, Derived Column, Conditional Split, etc.          │
│                                                                          │
│  EXPRESSIONS:                                                            │
│  □ Comment accéder à la sortie d'une activité ?                        │
│    → @activity('ActivityName').output.property                         │
│  □ Comment passer des paramètres du trigger ?                           │
│    → @trigger().outputs.windowStartTime (Tumbling)                     │
│                                                                          │
│  SÉCURITÉ:                                                               │
│  □ Méthodes d'authentification ?                                        │
│    → Managed Identity, Service Principal, Key Vault                    │
│  □ Comment sécuriser les secrets ?                                      │
│    → Azure Key Vault Linked Service                                    │
│                                                                          │
│  CI/CD:                                                                  │
│  □ Comment versionner ADF ?                                             │
│    → Git integration (Azure DevOps, GitHub)                            │
│  □ Comment déployer entre environnements ?                              │
│    → ARM templates avec paramètres par environnement                   │
│                                                                          │
│  PATTERNS:                                                               │
│  □ Incremental Load ?                                                   │
│    → Watermark table + Lookup + Copy delta + Update watermark          │
│  □ Dynamic Pipeline ?                                                   │
│    → Lookup config + ForEach + parameterized datasets                  │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Ressources

| Ressource | Lien |
|-----------|------|
| Documentation ADF | [docs.microsoft.com/azure/data-factory](https://docs.microsoft.com/azure/data-factory) |
| Expressions | [docs.microsoft.com/azure/data-factory/control-flow-expression-language-functions](https://docs.microsoft.com/azure/data-factory/control-flow-expression-language-functions) |
| Templates | [github.com/Azure/Azure-DataFactory](https://github.com/Azure/Azure-DataFactory) |
| Pricing | [azure.microsoft.com/pricing/details/data-factory](https://azure.microsoft.com/pricing/details/data-factory/) |

---

<div align="center">

**Azure Data Factory = Pipelines + Activities + Triggers = ETL Cloud-Native 🏭**

</div>