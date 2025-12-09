# 🔄 Azure Logic Apps - Guide Complet

> **Service d'orchestration low-code pour workflows et intégrations**

[![Azure](https://img.shields.io/badge/Azure-Logic%20Apps-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/services/logic-apps/)

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Logic Apps vs Data Factory vs Functions](#-logic-apps-vs-data-factory-vs-functions)
- [Architecture](#-architecture)
- [Types de Logic Apps](#-types-de-logic-apps)
- [Triggers et Actions](#-triggers-et-actions)
- [Connecteurs](#-connecteurs)
- [Workflow Design](#-workflow-design)
- [Expressions et Fonctions](#-expressions-et-fonctions)
- [Intégration Big Data](#-intégration-big-data)
- [Sécurité](#-sécurité)
- [Monitoring](#-monitoring)
- [Bonnes Pratiques](#-bonnes-pratiques)
- [Checklist Entretien](#-checklist-entretien)

---

## 🎯 Vue d'ensemble

### Qu'est-ce qu'Azure Logic Apps ?

Azure Logic Apps est un service **iPaaS** (Integration Platform as a Service) permettant de créer des workflows automatisés avec une approche **low-code/no-code**.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        AZURE LOGIC APPS                                  │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                     LOGIC APPS DESIGNER                            │  │
│  │         Visual workflow builder with 400+ connectors              │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                      WORKFLOW                                    │   │
│  │                                                                  │   │
│  │   ┌─────────┐    ┌─────────┐    ┌─────────┐    ┌─────────┐     │   │
│  │   │ Trigger │───▶│ Action  │───▶│ Action  │───▶│ Action  │     │   │
│  │   │ (Event) │    │(Process)│    │(Transform)   │ (Send)  │     │   │
│  │   └─────────┘    └─────────┘    └─────────┘    └─────────┘     │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                    │                                    │
│       ┌────────────────────────────┼────────────────────────────┐      │
│       │                            │                            │      │
│       ▼                            ▼                            ▼      │
│  ┌─────────────┐            ┌─────────────┐            ┌─────────────┐ │
│  │   Azure     │            │    SaaS     │            │  On-Premise │ │
│  │  Services   │            │   Apps      │            │   Systems   │ │
│  │             │            │             │            │             │ │
│  │ - Storage   │            │ - Office365 │            │ - SQL Server│ │
│  │ - SQL       │            │ - Salesforce│            │ - SAP       │ │
│  │ - Event Hub │            │ - Dynamics  │            │ - File Share│ │
│  │ - Service   │            │ - Twitter   │            │             │ │
│  │   Bus       │            │ - Slack     │            │             │ │
│  └─────────────┘            └─────────────┘            └─────────────┘ │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Caractéristiques Principales

| Caractéristique | Description |
|-----------------|-------------|
| **400+ Connecteurs** | Azure, SaaS, on-premise |
| **Low-Code** | Designer visuel |
| **Event-Driven** | Réagit aux événements en temps réel |
| **Serverless** | Consumption plan (pay-per-execution) |
| **Enterprise** | ISE (Isolated), Standard plan |
| **B2B** | EDI, AS2, X12, EDIFACT |
| **Hybrid** | On-premises data gateway |

### Cas d'Usage

| Cas d'Usage | Description |
|-------------|-------------|
| **System Integration** | Connecter applications hétérogènes |
| **Event Processing** | Réagir aux événements (fichiers, messages) |
| **B2B Integration** | EDI, échanges partenaires |
| **Workflow Automation** | Approbations, notifications |
| **Data Orchestration** | Déclencher pipelines Data Factory |
| **API Orchestration** | Composer des APIs |
| **IoT Processing** | Traiter événements IoT Hub |

---

## ⚖️ Logic Apps vs Data Factory vs Functions

### Tableau Comparatif

| Aspect | Logic Apps | Data Factory | Azure Functions |
|--------|------------|--------------|-----------------|
| **Type** | iPaaS / Workflow | ETL/ELT | Serverless Compute |
| **Interface** | Visual Designer | Visual + JSON | Code (C#, Python, JS) |
| **Focus** | Integration, Events | Data Movement | Custom Logic |
| **Connecteurs** | 400+ (SaaS, B2B) | 90+ (Data sources) | Bindings |
| **Data Volume** | Low-Medium | High (TB/PB) | Low-Medium |
| **Latency** | Seconds | Minutes-Hours | Milliseconds |
| **State** | Stateful workflows | Pipeline runs | Stateless (default) |
| **Cost Model** | Per execution | Per activity | Per execution |
| **B2B/EDI** | ✅ Native | ❌ | Manual |
| **Complex ETL** | ❌ | ✅ Native | ❌ |

### Quand Utiliser Quoi ?

```
┌─────────────────────────────────────────────────────────────────────────┐
│                      DECISION GUIDE                                      │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  USE LOGIC APPS when:                                                   │
│  ├── Connecting SaaS applications (Salesforce, Office365, etc.)        │
│  ├── Event-driven workflows (file arrives, email received)             │
│  ├── B2B integration (EDI, AS2)                                        │
│  ├── Human workflow (approvals, notifications)                         │
│  ├── API orchestration without custom code                             │
│  └── Quick integration without development                             │
│                                                                         │
│  USE DATA FACTORY when:                                                 │
│  ├── Moving large volumes of data (TB/PB)                              │
│  ├── Complex data transformations (Data Flows)                         │
│  ├── ETL/ELT pipelines to Data Lake/Warehouse                         │
│  ├── Batch processing on schedule                                      │
│  └── Data-centric orchestration                                        │
│                                                                         │
│  USE AZURE FUNCTIONS when:                                              │
│  ├── Custom business logic required                                    │
│  ├── High-performance, low-latency needs                               │
│  ├── Complex calculations or algorithms                                │
│  ├── Code reuse across applications                                    │
│  └── Event processing with custom handlers                             │
│                                                                         │
│  COMBINE THEM:                                                          │
│  ├── Logic Apps triggers Data Factory pipeline                         │
│  ├── Data Factory calls Azure Function for custom transform            │
│  ├── Logic Apps orchestrates multiple Functions                        │
│  └── Event Grid → Logic Apps → Data Factory → Functions               │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🏗️ Architecture

### Architecture Globale

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    LOGIC APPS ARCHITECTURE                               │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│                    ┌─────────────────────────┐                          │
│                    │   TRIGGER (Event)       │                          │
│                    │   - HTTP Request        │                          │
│                    │   - Timer (Recurrence)  │                          │
│                    │   - Event Grid          │                          │
│                    │   - Service Bus         │                          │
│                    │   - File/Blob           │                          │
│                    └───────────┬─────────────┘                          │
│                                │                                        │
│                                ▼                                        │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                    WORKFLOW ENGINE                               │   │
│  │                                                                  │   │
│  │   ┌──────────┐   ┌──────────┐   ┌──────────┐   ┌──────────┐   │   │
│  │   │ Condition│   │ ForEach  │   │  Scope   │   │  Switch  │   │   │
│  │   └──────────┘   └──────────┘   └──────────┘   └──────────┘   │   │
│  │                                                                  │   │
│  │   ┌──────────┐   ┌──────────┐   ┌──────────┐   ┌──────────┐   │   │
│  │   │  Parse   │   │   HTTP   │   │ Compose  │   │ Variable │   │   │
│  │   │   JSON   │   │  Action  │   │          │   │   Set    │   │   │
│  │   └──────────┘   └──────────┘   └──────────┘   └──────────┘   │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                │                                        │
│       ┌────────────────────────┼────────────────────────────────┐      │
│       │                        │                                │      │
│       ▼                        ▼                                ▼      │
│  ┌─────────────┐        ┌─────────────┐            ┌─────────────────┐│
│  │  MANAGED    │        │   CUSTOM    │            │   ON-PREMISES   ││
│  │ CONNECTORS  │        │ CONNECTORS  │            │     GATEWAY     ││
│  │             │        │             │            │                 ││
│  │ - Office365 │        │ - Custom API│            │ ┌─────────────┐ ││
│  │ - Salesforce│        │ - OpenAPI   │            │ │ SQL Server  │ ││
│  │ - SQL       │        │             │            │ │ File Share  │ ││
│  │ - Blob      │        │             │            │ │ SAP         │ ││
│  └─────────────┘        └─────────────┘            │ └─────────────┘ ││
│                                                     └─────────────────┘│
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Workflow Execution

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    WORKFLOW EXECUTION MODEL                              │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  1. TRIGGER FIRED                                                       │
│     │                                                                   │
│     ▼                                                                   │
│  2. WORKFLOW INSTANCE CREATED                                           │
│     │                                                                   │
│     ▼                                                                   │
│  3. ACTIONS EXECUTED SEQUENTIALLY (or parallel)                        │
│     │                                                                   │
│     ├──▶ Action 1 ──▶ Action 2 ──▶ Action 3                           │
│     │                                                                   │
│     │    (Branching)                                                    │
│     │         │                                                         │
│     │    ┌────┴────┐                                                   │
│     │    ▼         ▼                                                   │
│     │ Branch A  Branch B                                               │
│     │    │         │                                                   │
│     │    └────┬────┘                                                   │
│     │         │                                                         │
│     ▼                                                                   │
│  4. WORKFLOW COMPLETED (Success / Failed / Cancelled)                  │
│                                                                         │
│  RUN HISTORY:                                                           │
│  ├── Each run has unique Run ID                                        │
│  ├── Inputs/Outputs captured per action                                │
│  ├── Duration and status tracked                                       │
│  └── Retry and error details                                           │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📦 Types de Logic Apps

### Comparison des Types

| Feature | Consumption | Standard | ISE (Deprecated) |
|---------|-------------|----------|------------------|
| **Hosting** | Multi-tenant | Single-tenant | Isolated |
| **Pricing** | Pay-per-action | vCPU + Memory | Fixed capacity |
| **Scale** | Auto | Auto / Manual | Fixed |
| **VNet** | Via ISE | Native | Dedicated |
| **State** | External | Local or external | External |
| **Workflows** | 1 per resource | Multiple per resource | Multiple |
| **VS Code** | Limited | Full support | Limited |
| **Deployment** | ARM/Portal | ARM/DevOps/VS Code | ARM |

### Consumption (Multi-tenant)

```bash
# Créer une Logic App Consumption
az logic workflow create \
    --resource-group rg-integration \
    --name la-process-orders \
    --location westeurope \
    --definition @workflow.json
```

### Standard (Single-tenant)

```bash
# Créer une Logic App Standard (basée sur Azure Functions)
az logicapp create \
    --resource-group rg-integration \
    --name la-standard-app \
    --storage-account mystorageaccount \
    --location westeurope \
    --runtime-version ~4

# Deployer un workflow
func azure functionapp publish la-standard-app
```

---

## ⚡ Triggers et Actions

### Types de Triggers

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         TRIGGER TYPES                                    │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  POLLING TRIGGERS (Pull)              PUSH TRIGGERS (Webhook)           │
│  ──────────────────────              ────────────────────────           │
│                                                                         │
│  ┌─────────────────────┐            ┌─────────────────────┐            │
│  │ Check every X mins  │            │ Subscribe to events │            │
│  │                     │            │                     │            │
│  │ - Recurrence        │            │ - HTTP Webhook      │            │
│  │ - SQL (When row...) │            │ - Event Grid        │            │
│  │ - File (When file   │            │ - Service Bus       │            │
│  │   created)          │            │ - Event Hubs        │            │
│  │ - SharePoint        │            │ - GitHub Webhook    │            │
│  │                     │            │                     │            │
│  │ Interval: 1s - 1mo  │            │ Real-time           │            │
│  └─────────────────────┘            └─────────────────────┘            │
│                                                                         │
│  MANUAL TRIGGERS                    SCHEDULED TRIGGERS                  │
│  ───────────────                    ──────────────────                  │
│                                                                         │
│  ┌─────────────────────┐            ┌─────────────────────┐            │
│  │ - HTTP Request      │            │ - Recurrence        │            │
│  │   (REST endpoint)   │            │   (Cron-like)       │            │
│  │ - Manual trigger    │            │ - Sliding Window    │            │
│  │   (Portal button)   │            │                     │            │
│  └─────────────────────┘            └─────────────────────┘            │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Trigger Examples

```json
// HTTP Request Trigger
{
    "type": "Request",
    "kind": "Http",
    "inputs": {
        "method": "POST",
        "schema": {
            "type": "object",
            "properties": {
                "orderId": {"type": "string"},
                "amount": {"type": "number"}
            },
            "required": ["orderId"]
        }
    }
}

// Recurrence Trigger (Schedule)
{
    "type": "Recurrence",
    "recurrence": {
        "frequency": "Day",
        "interval": 1,
        "startTime": "2024-01-01T06:00:00Z",
        "timeZone": "Romance Standard Time",
        "schedule": {
            "hours": [6, 18],
            "minutes": [0]
        }
    }
}

// Blob Trigger
{
    "type": "ApiConnection",
    "inputs": {
        "host": {
            "connection": {
                "name": "@parameters('$connections')['azureblob']['connectionId']"
            }
        },
        "method": "get",
        "path": "/datasets/default/triggers/batch/onupdatedfile",
        "queries": {
            "folderId": "/raw/incoming",
            "maxFileCount": 10
        }
    },
    "recurrence": {
        "frequency": "Minute",
        "interval": 5
    }
}

// Service Bus Queue Trigger
{
    "type": "ApiConnection",
    "inputs": {
        "host": {
            "connection": {
                "name": "@parameters('$connections')['servicebus']['connectionId']"
            }
        },
        "method": "get",
        "path": "/@{encodeURIComponent('orders')}/messages/head",
        "queries": {
            "queueType": "Main"
        }
    },
    "recurrence": {
        "frequency": "Second",
        "interval": 30
    }
}
```

### Common Actions

```json
// HTTP Action (Call API)
{
    "type": "Http",
    "inputs": {
        "method": "POST",
        "uri": "https://api.example.com/orders",
        "headers": {
            "Content-Type": "application/json",
            "Authorization": "Bearer @{parameters('apiKey')}"
        },
        "body": {
            "orderId": "@triggerBody()['orderId']",
            "status": "processed"
        }
    },
    "runAfter": {}
}

// Parse JSON
{
    "type": "ParseJson",
    "inputs": {
        "content": "@body('HTTP_Action')",
        "schema": {
            "type": "object",
            "properties": {
                "id": {"type": "string"},
                "name": {"type": "string"},
                "items": {
                    "type": "array",
                    "items": {
                        "type": "object",
                        "properties": {
                            "productId": {"type": "string"},
                            "quantity": {"type": "integer"}
                        }
                    }
                }
            }
        }
    }
}

// Send Email (Office365)
{
    "type": "ApiConnection",
    "inputs": {
        "host": {
            "connection": {
                "name": "@parameters('$connections')['office365']['connectionId']"
            }
        },
        "method": "post",
        "path": "/v2/Mail",
        "body": {
            "To": "team@company.com",
            "Subject": "Order Processed: @{triggerBody()['orderId']}",
            "Body": "<p>Order has been processed successfully.</p>",
            "Importance": "Normal"
        }
    }
}

// Insert Row (SQL)
{
    "type": "ApiConnection",
    "inputs": {
        "host": {
            "connection": {
                "name": "@parameters('$connections')['sql']['connectionId']"
            }
        },
        "method": "post",
        "path": "/v2/datasets/@{encodeURIComponent('default')}/tables/@{encodeURIComponent('[dbo].[Orders]')}/items",
        "body": {
            "OrderId": "@triggerBody()['orderId']",
            "Amount": "@triggerBody()['amount']",
            "ProcessedAt": "@utcNow()"
        }
    }
}
```

---

## 🔌 Connecteurs

### Catégories de Connecteurs

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        CONNECTOR CATEGORIES                              │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  BUILT-IN (Fastest)                 MANAGED - STANDARD                  │
│  ──────────────────                 ─────────────────                   │
│  - HTTP/HTTPS                       - Azure Blob Storage                │
│  - Request/Response                 - Azure SQL Database                │
│  - Recurrence                       - Azure Service Bus                 │
│  - Compose                          - Azure Event Grid                  │
│  - Variable operations              - Azure Event Hubs                  │
│  - Control (Condition, Loop)        - Azure Functions                   │
│  - Inline Code                      - Azure Cosmos DB                   │
│                                     - Office 365                        │
│  MANAGED - PREMIUM                  - SharePoint                        │
│  ─────────────────                  - Outlook.com                       │
│  - SAP                              - OneDrive                          │
│  - IBM MQ                           - Teams                             │
│  - Salesforce                       - Dynamics 365                      │
│  - Oracle Database                  - Twitter                           │
│  - IBM DB2                          - Slack                             │
│                                     - GitHub                            │
│  ENTERPRISE (ISE/Standard)                                              │
│  ────────────────────────           CUSTOM CONNECTORS                   │
│  - AS2                              ─────────────────                   │
│  - X12                              - OpenAPI/Swagger                   │
│  - EDIFACT                          - Custom API                        │
│  - RosettaNet                       - On-premises API                   │
│  - Flat File                                                            │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Connecteurs Big Data

| Connecteur | Description |
|------------|-------------|
| **Azure Data Factory** | Déclencher/monitorer pipelines ADF |
| **Azure Databricks** | Exécuter notebooks Databricks |
| **Azure Synapse** | Déclencher pipelines Synapse |
| **Azure Data Lake** | Opérations sur fichiers ADLS |
| **Azure Event Hubs** | Envoyer/recevoir événements |
| **Azure Event Grid** | Réagir aux événements Azure |
| **Azure Service Bus** | Messaging queues et topics |
| **Azure Blob Storage** | Opérations sur blobs |
| **Azure SQL** | Requêtes et opérations SQL |
| **Cosmos DB** | Documents et requêtes |

### Custom Connector

```json
// OpenAPI Definition for Custom Connector
{
    "swagger": "2.0",
    "info": {
        "title": "Custom API Connector",
        "version": "1.0"
    },
    "host": "api.mycompany.com",
    "basePath": "/v1",
    "schemes": ["https"],
    "securityDefinitions": {
        "api_key": {
            "type": "apiKey",
            "name": "X-API-Key",
            "in": "header"
        }
    },
    "paths": {
        "/orders/{orderId}": {
            "get": {
                "operationId": "GetOrder",
                "summary": "Get order by ID",
                "parameters": [
                    {
                        "name": "orderId",
                        "in": "path",
                        "required": true,
                        "type": "string"
                    }
                ],
                "responses": {
                    "200": {
                        "description": "Success",
                        "schema": {
                            "$ref": "#/definitions/Order"
                        }
                    }
                }
            }
        }
    },
    "definitions": {
        "Order": {
            "type": "object",
            "properties": {
                "id": {"type": "string"},
                "status": {"type": "string"},
                "amount": {"type": "number"}
            }
        }
    }
}
```

---

## 🔀 Workflow Design

### Control Flow Actions

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        CONTROL FLOW ACTIONS                              │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  CONDITION (If-Then-Else)              SWITCH (Multiple branches)       │
│  ───────────────────────               ─────────────────────────       │
│                                                                         │
│       ┌─────────┐                           ┌─────────┐                │
│       │Condition│                           │ Switch  │                │
│       │ A > 10  │                           │  @var   │                │
│       └────┬────┘                           └────┬────┘                │
│       ┌────┴────┐                      ┌────────┼────────┐            │
│       │         │                      │        │        │            │
│    [True]    [False]                [Case1] [Case2] [Default]         │
│       │         │                      │        │        │            │
│       ▼         ▼                      ▼        ▼        ▼            │
│   Action A  Action B               Action 1 Action 2 Action N        │
│                                                                         │
│  FOR EACH (Loop)                       UNTIL (While loop)              │
│  ───────────────                       ──────────────────              │
│                                                                         │
│  ┌────────────────┐                   ┌────────────────┐              │
│  │ For Each item  │                   │ Until condition│              │
│  │ in @array      │                   │ is true        │              │
│  └───────┬────────┘                   └───────┬────────┘              │
│          │                                    │                        │
│    ┌─────┴─────┐                        ┌─────┴─────┐                 │
│    │ Process   │                        │ Loop body │                 │
│    │ @item     │ (parallel              │           │ (max 60 times  │
│    └───────────┘  or sequential)        └───────────┘  by default)   │
│                                                                         │
│  SCOPE (Group)                         PARALLEL BRANCHES               │
│  ─────────────                         ─────────────────               │
│                                                                         │
│  ┌─────────────────┐                        │                          │
│  │     Scope       │                   ┌────┴────┐                     │
│  │ ┌─────────────┐ │                   │         │                     │
│  │ │ Action 1    │ │               Branch 1  Branch 2                 │
│  │ │ Action 2    │ │                   │         │                     │
│  │ │ Action 3    │ │                   ▼         ▼                     │
│  │ └─────────────┘ │               Action A  Action B                 │
│  └─────────────────┘                   │         │                     │
│  (Error handling,                      └────┬────┘                     │
│   run-after config)                         │                          │
│                                        Continue                        │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Example: Conditional Workflow

```json
{
    "definition": {
        "$schema": "https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#",
        "contentVersion": "1.0.0.0",
        "triggers": {
            "When_a_HTTP_request_is_received": {
                "type": "Request",
                "kind": "Http",
                "inputs": {
                    "schema": {
                        "type": "object",
                        "properties": {
                            "orderAmount": {"type": "number"},
                            "customerType": {"type": "string"}
                        }
                    }
                }
            }
        },
        "actions": {
            "Check_Order_Amount": {
                "type": "If",
                "expression": {
                    "and": [
                        {
                            "greater": ["@triggerBody()['orderAmount']", 1000]
                        }
                    ]
                },
                "actions": {
                    "Send_Approval_Request": {
                        "type": "ApiConnectionWebhook",
                        "inputs": {
                            "host": {
                                "connection": {"name": "@parameters('$connections')['office365']['connectionId']"}
                            },
                            "body": {
                                "Message": {
                                    "To": "manager@company.com",
                                    "Subject": "Approval Required",
                                    "Body": "Order of @{triggerBody()['orderAmount']} needs approval"
                                }
                            },
                            "path": "/approvalmail/$subscriptions"
                        }
                    },
                    "Check_Approval_Response": {
                        "type": "If",
                        "runAfter": {"Send_Approval_Request": ["Succeeded"]},
                        "expression": {
                            "equals": ["@body('Send_Approval_Request')?['SelectedOption']", "Approve"]
                        },
                        "actions": {
                            "Process_Approved_Order": {
                                "type": "Http",
                                "inputs": {
                                    "method": "POST",
                                    "uri": "https://api.company.com/orders/process",
                                    "body": "@triggerBody()"
                                }
                            }
                        },
                        "else": {
                            "actions": {
                                "Reject_Order": {
                                    "type": "Http",
                                    "inputs": {
                                        "method": "POST",
                                        "uri": "https://api.company.com/orders/reject",
                                        "body": "@triggerBody()"
                                    }
                                }
                            }
                        }
                    }
                },
                "else": {
                    "actions": {
                        "Auto_Process_Small_Order": {
                            "type": "Http",
                            "inputs": {
                                "method": "POST",
                                "uri": "https://api.company.com/orders/process",
                                "body": "@triggerBody()"
                            }
                        }
                    }
                }
            }
        }
    }
}
```

### For Each with Parallelism

```json
{
    "For_Each_Item": {
        "type": "Foreach",
        "foreach": "@body('Get_Items')",
        "actions": {
            "Process_Item": {
                "type": "Http",
                "inputs": {
                    "method": "POST",
                    "uri": "https://api.company.com/process",
                    "body": "@items('For_Each_Item')"
                }
            }
        },
        "runtimeConfiguration": {
            "concurrency": {
                "repetitions": 20
            }
        }
    }
}
```

---

## 📝 Expressions et Fonctions

### Syntaxe des Expressions

```javascript
// Accéder au trigger
@triggerBody()                          // Corps du trigger
@triggerOutputs()                       // Outputs complets
@trigger().outputs.headers.x-custom     // Header spécifique

// Accéder aux actions
@body('ActionName')                     // Corps de l'action
@outputs('ActionName')                  // Outputs complets
@actions('ActionName').outputs.body     // Alternative

// Items dans ForEach
@items('ForEachName')                   // Item courant
@item()                                 // Dans le contexte ForEach

// Variables
@variables('varName')                   // Lire une variable

// Paramètres
@parameters('paramName')                // Paramètre du workflow
@parameters('$connections')['sql']      // Connection reference
```

### Fonctions Courantes

```javascript
// STRING FUNCTIONS
concat('Hello', ' ', 'World')           // "Hello World"
substring('Hello World', 0, 5)          // "Hello"
replace('Hello', 'l', 'L')              // "HeLLo"
split('a,b,c', ',')                     // ["a","b","c"]
join(['a','b','c'], ',')                // "a,b,c"
toLower('HELLO')                        // "hello"
toUpper('hello')                        // "HELLO"
trim('  hello  ')                       // "hello"
length('hello')                         // 5
indexOf('hello', 'l')                   // 2
contains('hello world', 'world')        // true
startsWith('hello', 'he')               // true
endsWith('hello', 'lo')                 // true

// DATE/TIME FUNCTIONS
utcNow()                                // Current UTC time
formatDateTime(utcNow(), 'yyyy-MM-dd')  // "2024-12-08"
addDays(utcNow(), -1)                   // Yesterday
addHours(utcNow(), 2)                   // 2 hours from now
startOfDay(utcNow())                    // Start of today
startOfMonth(utcNow())                  // Start of month
dayOfWeek(utcNow())                     // 0-6 (Sunday-Saturday)
ticks(utcNow())                         // Ticks since epoch
convertFromUtc(utcNow(), 'Romance Standard Time')

// CONVERSION FUNCTIONS
int('123')                              // 123
float('123.45')                         // 123.45
string(123)                             // "123"
json('{"a":1}')                         // Parse JSON string
xml('<root><a>1</a></root>')            // Parse XML
base64('hello')                         // Base64 encode
base64ToString('aGVsbG8=')              // Base64 decode
decodeBase64('aGVsbG8=')                // Alias
encodeUriComponent('hello world')        // "hello%20world"
decodeUriComponent('hello%20world')      // "hello world"

// COLLECTION FUNCTIONS
first(['a','b','c'])                    // "a"
last(['a','b','c'])                     // "c"
length(['a','b','c'])                   // 3
take(['a','b','c'], 2)                  // ["a","b"]
skip(['a','b','c'], 1)                  // ["b","c"]
union(['a'], ['b'])                     // ["a","b"]
intersection(['a','b'], ['b','c'])      // ["b"]
contains(['a','b'], 'a')                // true
empty([])                               // true

// LOGICAL FUNCTIONS
if(condition, valueIfTrue, valueIfFalse)
and(expr1, expr2)
or(expr1, expr2)
not(expr)
equals(value1, value2)
greater(value1, value2)
less(value1, value2)
greaterOrEquals(value1, value2)
lessOrEquals(value1, value2)

// MATH FUNCTIONS
add(1, 2)                               // 3
sub(5, 2)                               // 3
mul(2, 3)                               // 6
div(10, 2)                              // 5
mod(10, 3)                              // 1
min(1, 2, 3)                            // 1
max(1, 2, 3)                            // 3
rand(1, 100)                            // Random 1-100

// WORKFLOW FUNCTIONS
workflow().name                          // Workflow name
workflow().run.name                      // Run ID
workflow().location                      // Region
```

### Expressions Avancées

```javascript
// Coalesce (premier non-null)
@coalesce(triggerBody()?['optional'], 'default')

// Optional chaining
@triggerBody()?['nested']?['property']

// Conditional dans expression
@if(equals(triggerBody()?['type'], 'A'), 'TypeA', 'Other')

// Accès array avec index
@body('GetItems')[0]

// Filtrer un array
@filter(body('GetItems'), item => item.status == 'active')

// XPath pour XML
@xpath(xml(body('GetXML')), '/root/items/item/text()')

// JSONPath
@body('GetJSON')?['items']?[0]?['name']

// Action conditionnelle output
@if(equals(actions('MyAction').status, 'Succeeded'), 
    body('MyAction'), 
    'Failed')
```

---

## 🔗 Intégration Big Data

### Trigger Data Factory Pipeline

```json
{
    "actions": {
        "Create_Pipeline_Run": {
            "type": "ApiConnection",
            "inputs": {
                "host": {
                    "connection": {
                        "name": "@parameters('$connections')['azuredatafactory']['connectionId']"
                    }
                },
                "method": "post",
                "path": "/subscriptions/@{encodeURIComponent(parameters('subscriptionId'))}/resourceGroups/@{encodeURIComponent(parameters('resourceGroup'))}/providers/Microsoft.DataFactory/factories/@{encodeURIComponent(parameters('factoryName'))}/pipelines/@{encodeURIComponent('DailyETL')}/CreateRun",
                "queries": {
                    "api-version": "2018-06-01"
                },
                "body": {
                    "parameters": {
                        "runDate": "@{utcNow()}"
                    }
                }
            }
        },
        "Wait_For_Pipeline": {
            "type": "Until",
            "expression": "@or(equals(body('Get_Pipeline_Status')?['status'], 'Succeeded'), equals(body('Get_Pipeline_Status')?['status'], 'Failed'))",
            "limit": {
                "count": 100,
                "timeout": "PT2H"
            },
            "actions": {
                "Delay": {
                    "type": "Wait",
                    "inputs": {
                        "interval": {
                            "count": 30,
                            "unit": "Second"
                        }
                    }
                },
                "Get_Pipeline_Status": {
                    "type": "ApiConnection",
                    "runAfter": {"Delay": ["Succeeded"]},
                    "inputs": {
                        "host": {
                            "connection": {
                                "name": "@parameters('$connections')['azuredatafactory']['connectionId']"
                            }
                        },
                        "method": "get",
                        "path": "/subscriptions/.../pipelineRuns/@{body('Create_Pipeline_Run')?['runId']}"
                    }
                }
            }
        }
    }
}
```

### Execute Databricks Notebook

```json
{
    "actions": {
        "Run_Databricks_Notebook": {
            "type": "ApiConnection",
            "inputs": {
                "host": {
                    "connection": {
                        "name": "@parameters('$connections')['databricks']['connectionId']"
                    }
                },
                "method": "post",
                "path": "/jobs/runs/submit",
                "body": {
                    "run_name": "LogicApp-Triggered-Run",
                    "new_cluster": {
                        "spark_version": "13.3.x-scala2.12",
                        "node_type_id": "Standard_DS3_v2",
                        "num_workers": 2
                    },
                    "notebook_task": {
                        "notebook_path": "/Repos/prod/etl/process_data",
                        "base_parameters": {
                            "input_date": "@{formatDateTime(utcNow(), 'yyyy-MM-dd')}",
                            "source": "@triggerBody()?['source']"
                        }
                    }
                }
            }
        }
    }
}
```

### Event Hub Integration

```json
{
    "triggers": {
        "When_events_available_in_Event_Hub": {
            "type": "ApiConnection",
            "inputs": {
                "host": {
                    "connection": {
                        "name": "@parameters('$connections')['eventhubs']['connectionId']"
                    }
                },
                "method": "get",
                "path": "/@{encodeURIComponent('events')}/events/batch/head",
                "queries": {
                    "consumerGroupName": "$Default",
                    "contentType": "application/json",
                    "maximumEventsCount": 50
                }
            },
            "recurrence": {
                "frequency": "Second",
                "interval": 30
            }
        }
    },
    "actions": {
        "For_Each_Event": {
            "type": "Foreach",
            "foreach": "@triggerBody()",
            "actions": {
                "Process_Event": {
                    "type": "Http",
                    "inputs": {
                        "method": "POST",
                        "uri": "https://api.company.com/process",
                        "body": "@items('For_Each_Event')?['ContentData']"
                    }
                }
            },
            "runtimeConfiguration": {
                "concurrency": {
                    "repetitions": 20
                }
            }
        }
    }
}
```

### Pattern: File-Triggered Data Pipeline

```
┌─────────────────────────────────────────────────────────────────────────┐
│              FILE-TRIGGERED DATA PIPELINE                                │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│   ┌─────────┐    ┌─────────┐    ┌─────────┐    ┌─────────┐            │
│   │  Blob   │───▶│ Logic   │───▶│  Data   │───▶│Databricks│           │
│   │ Trigger │    │  App    │    │ Factory │    │ Notebook │           │
│   │         │    │ (Orch.) │    │(ETL Job)│    │(ML/DQ)   │           │
│   └─────────┘    └────┬────┘    └─────────┘    └────┬────┘            │
│                       │                             │                  │
│                       │         ┌─────────┐         │                  │
│                       └────────▶│  Send   │◀────────┘                  │
│                                 │  Alert  │                            │
│                                 └─────────┘                            │
│                                                                         │
│   WORKFLOW:                                                             │
│   1. File lands in Blob Storage                                        │
│   2. Logic App triggered by Event Grid                                 │
│   3. Logic App validates file metadata                                 │
│   4. Logic App triggers Data Factory pipeline                          │
│   5. ADF loads data to Delta Lake                                      │
│   6. ADF triggers Databricks for ML/DQ                                 │
│   7. Logic App sends completion notification                           │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔒 Sécurité

### Authentication Methods

| Méthode | Use Case |
|---------|----------|
| **Managed Identity** | Azure resources (recommandé) |
| **OAuth 2.0** | SaaS connectors |
| **API Key** | Custom APIs |
| **Basic Auth** | Legacy systems |
| **Certificate** | Enterprise (B2B) |

### Secure Inputs/Outputs

```json
{
    "actions": {
        "Call_Sensitive_API": {
            "type": "Http",
            "inputs": {
                "method": "POST",
                "uri": "https://api.company.com/sensitive",
                "headers": {
                    "Authorization": "@parameters('apiKey')"
                },
                "body": {
                    "ssn": "@triggerBody()?['ssn']"
                }
            },
            "runtimeConfiguration": {
                "secureData": {
                    "properties": ["inputs", "outputs"]
                }
            }
        }
    }
}
```

### IP Restrictions

```bash
# Restreindre les adresses IP entrantes
az logic workflow update \
    --resource-group rg-integration \
    --name la-secure-workflow \
    --definition @workflow.json \
    --access-control trigger.allowedCallerIpAddresses='[{"addressRange":"10.0.0.0/24"},{"addressRange":"192.168.1.0/24"}]'
```

---

## 📊 Monitoring

### Run History

```
┌─────────────────────────────────────────────────────────────────────────┐
│                      LOGIC APP RUN HISTORY                               │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  Run ID: 08585xxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx                          │
│  Status: ✓ Succeeded                                                    │
│  Start: 2024-12-08T10:00:00Z                                           │
│  Duration: 2.5s                                                         │
│                                                                         │
│  TRIGGER                                                                │
│  ├── [✓] When_HTTP_request_received  (0.1s)                           │
│  │       Input: {"orderId": "123"}                                     │
│  │       Output: 200 OK                                                │
│  │                                                                      │
│  ACTIONS                                                                │
│  ├── [✓] Get_Order_Details  (0.5s)                                    │
│  │       Input: GET /orders/123                                        │
│  │       Output: {"status": "pending", ...}                           │
│  │                                                                      │
│  ├── [✓] Condition_Check_Amount  (0.0s)                               │
│  │       Expression: @greater(body('Get_Order').amount, 100)          │
│  │       Result: true → If True branch                                │
│  │                                                                      │
│  ├── [✓] Send_Email  (1.5s)                                           │
│  │       Input: To: manager@company.com                                │
│  │       Output: 202 Accepted                                          │
│  │                                                                      │
│  └── [✓] Update_Order_Status  (0.4s)                                  │
│          Input: PATCH /orders/123 {"status": "processed"}             │
│          Output: 200 OK                                                │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Diagnostic Logs

```bash
# Activer les logs de diagnostic
az monitor diagnostic-settings create \
    --name la-diagnostics \
    --resource "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Logic/workflows/{name}" \
    --workspace "/subscriptions/{sub}/.../workspaces/{workspace}" \
    --logs '[
        {"category": "WorkflowRuntime", "enabled": true},
        {"category": "IntegrationAccountTrackingEvents", "enabled": true}
    ]' \
    --metrics '[{"category": "AllMetrics", "enabled": true}]'
```

### KQL Queries

```kusto
// Failed runs last 24h
AzureDiagnostics
| where ResourceType == "WORKFLOWS"
| where status_s == "Failed"
| where TimeGenerated > ago(24h)
| project TimeGenerated, resource_workflowName_s, error_message_s

// Average duration by workflow
AzureDiagnostics
| where ResourceType == "WORKFLOWS"
| where status_s == "Succeeded"
| summarize AvgDuration = avg(duration_d) by resource_workflowName_s
| order by AvgDuration desc

// Trigger success rate
AzureDiagnostics
| where ResourceType == "WORKFLOWS"
| where Category == "WorkflowRuntime"
| summarize 
    Total = count(),
    Succeeded = countif(status_s == "Succeeded"),
    Failed = countif(status_s == "Failed")
    by resource_workflowName_s
| extend SuccessRate = round(100.0 * Succeeded / Total, 2)
```

---

## ✅ Bonnes Pratiques

### 1. Design Patterns

```
Best Practices:
│
├── Error Handling
│   ├── Use Scope for try-catch pattern
│   ├── Configure run-after for Failed status
│   ├── Send alerts on failures
│   └── Log errors to central location
│
├── Performance
│   ├── Use parallel ForEach when possible
│   ├── Batch API calls
│   ├── Use pagination for large datasets
│   └── Avoid loops when possible (prefer batch)
│
├── Security
│   ├── Use Managed Identity
│   ├── Store secrets in Key Vault
│   ├── Secure inputs/outputs
│   └── Use private endpoints
│
└── Maintainability
    ├── Use meaningful action names
    ├── Group related actions in Scope
    ├── Add comments in Compose actions
    └── Version control with Git
```

### 2. Error Handling Pattern

```json
{
    "actions": {
        "Try_Scope": {
            "type": "Scope",
            "actions": {
                "Risky_Action": {
                    "type": "Http",
                    "inputs": {"method": "GET", "uri": "https://api.example.com"}
                }
            }
        },
        "Catch_Scope": {
            "type": "Scope",
            "runAfter": {
                "Try_Scope": ["Failed", "TimedOut"]
            },
            "actions": {
                "Log_Error": {
                    "type": "Http",
                    "inputs": {
                        "method": "POST",
                        "uri": "https://logs.company.com/error",
                        "body": {
                            "workflow": "@workflow().name",
                            "runId": "@workflow().run.name",
                            "error": "@result('Try_Scope')"
                        }
                    }
                },
                "Send_Alert": {
                    "type": "ApiConnection",
                    "runAfter": {"Log_Error": ["Succeeded"]},
                    "inputs": {
                        "host": {"connection": {"name": "@parameters('$connections')['office365']['connectionId']"}},
                        "method": "post",
                        "path": "/v2/Mail",
                        "body": {
                            "To": "alerts@company.com",
                            "Subject": "Logic App Failed: @{workflow().name}",
                            "Body": "Error details: @{result('Try_Scope')}"
                        }
                    }
                }
            }
        },
        "Finally_Scope": {
            "type": "Scope",
            "runAfter": {
                "Try_Scope": ["Succeeded", "Failed", "TimedOut"],
                "Catch_Scope": ["Succeeded", "Skipped"]
            },
            "actions": {
                "Cleanup": {
                    "type": "Http",
                    "inputs": {"method": "POST", "uri": "https://api.company.com/cleanup"}
                }
            }
        }
    }
}
```

### 3. Naming Convention

```
Naming Standards:
│
├── Workflows:      la-{domain}-{action}-{env}
│                   la-orders-process-prod
│
├── Actions:        {Verb}_{Object}_{Detail}
│                   Get_Order_Details
│                   Send_Approval_Email
│                   Update_Database_Status
│
├── Scopes:         Scope_{Purpose}
│                   Scope_Error_Handling
│                   Scope_Validation
│
├── Conditions:     Condition_{Check}
│                   Condition_Amount_Over_Threshold
│
└── Variables:      var_{name}
                    var_OrderCount
                    var_ErrorMessage
```

---

## 📝 Checklist Entretien

```
┌─────────────────────────────────────────────────────────────────────────┐
│                 CHECKLIST ENTRETIEN AZURE LOGIC APPS                     │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  CONCEPTS DE BASE:                                                       │
│  □ Qu'est-ce que Logic Apps ?                                           │
│    → Service iPaaS low-code pour workflows et intégrations              │
│  □ Différence avec Data Factory ?                                       │
│    → LA = intégration/events, ADF = ETL/data movement                  │
│  □ Types de Logic Apps ?                                                │
│    → Consumption (multi-tenant), Standard (single-tenant)              │
│                                                                          │
│  TRIGGERS ET ACTIONS:                                                    │
│  □ Types de triggers ?                                                  │
│    → Polling (Recurrence), Push (Webhook, Event Grid), Manual (HTTP)   │
│  □ Différence trigger polling vs push ?                                 │
│    → Polling = vérifie périodiquement, Push = notifié en temps réel    │
│                                                                          │
│  CONNECTEURS:                                                            │
│  □ Types de connecteurs ?                                               │
│    → Built-in, Managed (Standard/Premium), Custom                      │
│  □ Comment accéder on-premise ?                                         │
│    → On-premises Data Gateway                                           │
│                                                                          │
│  WORKFLOW DESIGN:                                                        │
│  □ Control flow actions ?                                               │
│    → Condition, Switch, ForEach, Until, Scope                          │
│  □ Comment gérer les erreurs ?                                          │
│    → Scope + run-after conditions (Failed, TimedOut)                   │
│  □ Parallel vs Sequential ForEach ?                                     │
│    → Par défaut parallel, configurable via concurrency                 │
│                                                                          │
│  EXPRESSIONS:                                                            │
│  □ Comment accéder au trigger body ?                                    │
│    → @triggerBody()                                                     │
│  □ Comment accéder à la sortie d'une action ?                          │
│    → @body('ActionName') ou @outputs('ActionName')                     │
│  □ Optional chaining ?                                                  │
│    → @triggerBody()?['optional']?['nested']                            │
│                                                                          │
│  INTÉGRATION BIG DATA:                                                   │
│  □ Comment déclencher ADF depuis Logic Apps ?                           │
│    → Azure Data Factory connector → Create Pipeline Run                │
│  □ Comment attendre la fin d'un pipeline ?                              │
│    → Until loop + Get Pipeline Run status                              │
│                                                                          │
│  SÉCURITÉ:                                                               │
│  □ Comment sécuriser les secrets ?                                      │
│    → Key Vault + Managed Identity                                       │
│  □ Comment cacher inputs/outputs sensibles ?                            │
│    → secureData.properties dans runtimeConfiguration                   │
│                                                                          │
│  MONITORING:                                                             │
│  □ Où voir l'historique des runs ?                                      │
│    → Portal → Logic App → Overview → Run history                       │
│  □ Comment configurer les alertes ?                                     │
│    → Azure Monitor + Diagnostic settings                                │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Ressources

| Ressource | Lien |
|-----------|------|
| Documentation Logic Apps | [docs.microsoft.com/azure/logic-apps](https://docs.microsoft.com/azure/logic-apps) |
| Connecteurs | [docs.microsoft.com/connectors](https://docs.microsoft.com/connectors/) |
| Expressions | [docs.microsoft.com/azure/logic-apps/workflow-definition-language-functions-reference](https://docs.microsoft.com/azure/logic-apps/workflow-definition-language-functions-reference) |
| Templates | [azure.microsoft.com/resources/templates](https://azure.microsoft.com/resources/templates/?term=logic+app) |

---

<div align="center">

**Azure Logic Apps = Triggers + Actions + Connectors = Integration Made Easy 🔄**

</div>