# ⚡ Azure Functions - Guide Complet

> **Plateforme serverless event-driven pour le Big Data**

[![Azure](https://img.shields.io/badge/Azure-Functions-0078D4?style=for-the-badge&logo=azure-functions&logoColor=white)](https://azure.microsoft.com/services/functions/)

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Concepts Fondamentaux](#-concepts-fondamentaux)
- [Triggers et Bindings](#-triggers-et-bindings)
- [Plans d'Hébergement](#-plans-dhébergement)
- [Développement](#-développement)
- [Durable Functions](#-durable-functions)
- [Intégration Big Data](#-intégration-big-data)
- [Monitoring et Logging](#-monitoring-et-logging)
- [Sécurité](#-sécurité)
- [Performance et Scaling](#-performance-et-scaling)
- [Bonnes Pratiques](#-bonnes-pratiques)
- [Checklist Entretien](#-checklist-entretien)

---

## 🎯 Vue d'ensemble

### Qu'est-ce qu'Azure Functions ?

**Azure Functions** est une plateforme de calcul **serverless** qui permet d'exécuter du code en réponse à des événements sans gérer l'infrastructure. C'est le service FaaS (Function-as-a-Service) de Microsoft Azure.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE FUNCTIONS OVERVIEW                              │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  SERVERLESS = No servers to manage + Auto-scale + Pay per execution    │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                                                                    │  │
│  │   EVENT SOURCES              AZURE FUNCTIONS           OUTPUTS    │  │
│  │   ─────────────              ───────────────           ───────    │  │
│  │                                                                    │  │
│  │   ┌──────────┐              ┌──────────────┐        ┌──────────┐ │  │
│  │   │  HTTP    │─────────────▶│              │───────▶│  Blob    │ │  │
│  │   │ Request  │              │              │        │ Storage  │ │  │
│  │   └──────────┘              │              │        └──────────┘ │  │
│  │                             │    YOUR      │                      │  │
│  │   ┌──────────┐              │    CODE      │        ┌──────────┐ │  │
│  │   │  Timer   │─────────────▶│              │───────▶│  Queue   │ │  │
│  │   │ Schedule │              │  C#, Python  │        │ Message  │ │  │
│  │   └──────────┘              │  JavaScript  │        └──────────┘ │  │
│  │                             │  Java, etc.  │                      │  │
│  │   ┌──────────┐              │              │        ┌──────────┐ │  │
│  │   │  Queue   │─────────────▶│              │───────▶│ Cosmos   │ │  │
│  │   │ Message  │              │              │        │   DB     │ │  │
│  │   └──────────┘              │              │        └──────────┘ │  │
│  │                             │              │                      │  │
│  │   ┌──────────┐              │              │        ┌──────────┐ │  │
│  │   │  Event   │─────────────▶│              │───────▶│  Event   │ │  │
│  │   │  Hubs    │              │              │        │  Grid    │ │  │
│  │   └──────────┘              └──────────────┘        └──────────┘ │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  KEY BENEFITS:                                                          │
│  ├── No infrastructure management                                      │
│  ├── Auto-scale (0 to thousands of instances)                         │
│  ├── Pay only when code runs                                          │
│  ├── Event-driven architecture                                        │
│  └── Multiple language support                                        │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Azure Functions vs Autres Services

| Aspect | Azure Functions | Logic Apps | Container Apps | App Service |
|--------|----------------|------------|----------------|-------------|
| **Type** | FaaS (code) | iPaaS (workflow) | Container | PaaS (web) |
| **Scaling** | Event-driven | Per workflow | HTTP/Event | Manual/Auto |
| **Pricing** | Per execution | Per action | Per vCPU-s | Per hour |
| **Use Case** | Event processing | Integration | Microservices | Web apps |
| **Cold Start** | Yes (Consumption) | No | Yes | No |
| **State** | Stateless* | Stateful | Stateless | Stateful |

*Durable Functions enables stateful workflows

---

## 📐 Concepts Fondamentaux

### Architecture d'une Function App

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    FUNCTION APP ARCHITECTURE                             │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  FUNCTION APP (Container for functions)                                │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                                                                    │  │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐   │  │
│  │  │   Function 1    │  │   Function 2    │  │   Function 3    │   │  │
│  │  │                 │  │                 │  │                 │   │  │
│  │  │ HTTP Trigger    │  │ Timer Trigger   │  │ Queue Trigger   │   │  │
│  │  │ + Blob Output   │  │ + CosmosDB Out  │  │ + HTTP Output   │   │  │
│  │  │                 │  │                 │  │                 │   │  │
│  │  │ ProcessOrder()  │  │ DailyCleanup()  │  │ SendEmail()     │   │  │
│  │  └─────────────────┘  └─────────────────┘  └─────────────────┘   │  │
│  │                                                                    │  │
│  │  SHARED CONFIGURATION:                                            │  │
│  │  ├── Application Settings (env variables)                        │  │
│  │  ├── Connection Strings                                          │  │
│  │  ├── Managed Identity                                            │  │
│  │  └── host.json (runtime settings)                                │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  ASSOCIATED RESOURCES:                                                  │
│  ├── Storage Account (required for state, triggers)                   │
│  ├── Application Insights (monitoring)                                │
│  └── App Service Plan (for Premium/Dedicated)                        │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Anatomie d'une Function

```python
# Python Function Example
import azure.functions as func
import logging

# The function is defined with a trigger (input) and optional bindings (output)
def main(
    # TRIGGER: What starts the function
    req: func.HttpRequest,
    
    # INPUT BINDING: Data to read
    inputBlob: func.InputStream,
    
    # OUTPUT BINDING: Where to write
    outputQueue: func.Out[str]
) -> func.HttpResponse:
    
    logging.info('Python HTTP trigger function processed a request.')
    
    # Your business logic here
    data = inputBlob.read().decode('utf-8')
    processed = process_data(data)
    
    # Write to output binding
    outputQueue.set(processed)
    
    return func.HttpResponse(
        "Processing complete",
        status_code=200
    )
```

### Structure de Projet

```
my-function-app/
│
├── host.json                 # Runtime configuration
├── local.settings.json       # Local dev settings (not deployed)
├── requirements.txt          # Python dependencies
│
├── HttpTriggerFunction/
│   ├── __init__.py          # Function code
│   └── function.json        # Trigger/binding configuration
│
├── TimerTriggerFunction/
│   ├── __init__.py
│   └── function.json
│
├── QueueTriggerFunction/
│   ├── __init__.py
│   └── function.json
│
└── shared_code/             # Shared modules
    └── utils.py
```

---

## 🔗 Triggers et Bindings

### Types de Triggers

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    TRIGGERS (What starts the function)                   │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  HTTP TRIGGER                                                           │
│  ────────────                                                           │
│  ├── REST API endpoints                                                │
│  ├── Webhooks                                                          │
│  ├── Auth: Anonymous, Function key, Admin key, Azure AD               │
│  └── Methods: GET, POST, PUT, DELETE, etc.                            │
│                                                                         │
│  TIMER TRIGGER                                                          │
│  ─────────────                                                          │
│  ├── Scheduled execution (CRON expression)                            │
│  ├── "0 */5 * * * *" = every 5 minutes                               │
│  ├── "0 0 * * * *" = every hour                                      │
│  └── "0 0 0 * * *" = daily at midnight                               │
│                                                                         │
│  BLOB TRIGGER                                                           │
│  ────────────                                                           │
│  ├── New/updated blob in container                                    │
│  ├── Path pattern: "input/{name}.csv"                                │
│  └── Best for: File processing pipelines                              │
│                                                                         │
│  QUEUE TRIGGER                                                          │
│  ─────────────                                                          │
│  ├── Storage Queue or Service Bus Queue                               │
│  ├── Message-driven processing                                        │
│  └── Built-in retry and dead-letter                                   │
│                                                                         │
│  EVENT HUB TRIGGER                                                      │
│  ─────────────────                                                      │
│  ├── Stream processing                                                │
│  ├── Batch of events per invocation                                   │
│  └── Checkpointing for exactly-once                                   │
│                                                                         │
│  COSMOS DB TRIGGER                                                      │
│  ─────────────────                                                      │
│  ├── Change Feed processing                                           │
│  ├── React to document changes                                        │
│  └── Leases for distributed processing                                │
│                                                                         │
│  EVENT GRID TRIGGER                                                     │
│  ──────────────────                                                     │
│  ├── React to Azure events                                            │
│  ├── Custom topics                                                    │
│  └── Low latency event delivery                                       │
│                                                                         │
│  SERVICE BUS TRIGGER                                                    │
│  ───────────────────                                                    │
│  ├── Queue or Topic subscription                                      │
│  ├── Enterprise messaging                                             │
│  └── Sessions, transactions support                                   │
│                                                                         │
│  KAFKA TRIGGER                                                          │
│  ─────────────                                                          │
│  ├── Apache Kafka / Confluent Cloud                                   │
│  └── Stream processing                                                │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Bindings Configuration

```json
// function.json - Trigger and Bindings configuration
{
  "scriptFile": "__init__.py",
  "bindings": [
    {
      // INPUT TRIGGER
      "name": "req",
      "type": "httpTrigger",
      "direction": "in",
      "authLevel": "function",
      "methods": ["post"],
      "route": "orders/{orderId}"
    },
    {
      // INPUT BINDING - Read from Cosmos DB
      "name": "inputDocument",
      "type": "cosmosDB",
      "direction": "in",
      "databaseName": "OrdersDB",
      "containerName": "Orders",
      "connection": "CosmosDBConnection",
      "id": "{orderId}",
      "partitionKey": "{orderId}"
    },
    {
      // OUTPUT BINDING - Write to Queue
      "name": "outputQueue",
      "type": "queue",
      "direction": "out",
      "queueName": "processed-orders",
      "connection": "AzureWebJobsStorage"
    },
    {
      // OUTPUT - HTTP Response
      "name": "$return",
      "type": "http",
      "direction": "out"
    }
  ]
}
```

### Common Trigger Examples

```python
# 1. HTTP Trigger
import azure.functions as func

def main(req: func.HttpRequest) -> func.HttpResponse:
    name = req.params.get('name')
    return func.HttpResponse(f"Hello, {name}!")

# 2. Timer Trigger (every 5 minutes)
def main(mytimer: func.TimerRequest) -> None:
    if mytimer.past_due:
        logging.info('Timer is running late!')
    logging.info('Timer trigger executed')

# 3. Blob Trigger
def main(myblob: func.InputStream) -> None:
    logging.info(f"Blob trigger: {myblob.name}, Size: {myblob.length} bytes")
    content = myblob.read()
    # Process blob content

# 4. Queue Trigger
def main(msg: func.QueueMessage) -> None:
    logging.info(f"Queue message: {msg.get_body().decode('utf-8')}")

# 5. Event Hub Trigger (batch)
def main(events: List[func.EventHubEvent]) -> None:
    for event in events:
        logging.info(f"Event: {event.get_body().decode('utf-8')}")

# 6. Cosmos DB Trigger (Change Feed)
def main(documents: func.DocumentList) -> None:
    for doc in documents:
        logging.info(f"Changed document: {doc['id']}")

# 7. Event Grid Trigger
def main(event: func.EventGridEvent) -> None:
    logging.info(f"Event type: {event.event_type}")
    logging.info(f"Data: {event.get_json()}")
```

---

## 💰 Plans d'Hébergement

### Comparaison des Plans

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    HOSTING PLANS COMPARISON                              │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  Plan          Consumption    Premium         Dedicated       Container │
│  ────          ───────────    ───────         ─────────       ───────── │
│                                                                         │
│  Scaling       Auto (0-200)   Auto (1-100)    Manual/Auto     KEDA      │
│  Cold Start    Yes (seconds)  No (pre-warm)   No              Yes       │
│  Timeout       5-10 min       60 min          Unlimited       Unlimited │
│  VNet          No             Yes             Yes             Yes       │
│  Min Instances 0              1               1+              0         │
│  Max Instances 200            100             30              Varies    │
│                                                                         │
│  PRICING:                                                               │
│  ────────                                                               │
│  Consumption:  $0.20/million executions + $0.000016/GB-s              │
│                First 1M executions FREE                                │
│                                                                         │
│  Premium:      ~$0.173/vCPU-hour + executions                         │
│                Pre-warmed instances + VNet                             │
│                                                                         │
│  Dedicated:    App Service Plan pricing                               │
│                Same VM for multiple apps                               │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                   DECISION GUIDE                                 │   │
│  │                                                                  │   │
│  │  Sporadic traffic, cost-sensitive     →  Consumption           │   │
│  │  Always-on, low latency needed        →  Premium                │   │
│  │  VNet integration required            →  Premium or Dedicated   │   │
│  │  Long-running (>10 min)               →  Premium or Dedicated   │   │
│  │  Predictable high volume              →  Dedicated              │   │
│  │  Kubernetes environment               →  Container Apps         │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Cost Estimation

```python
def estimate_functions_cost(
    executions_per_month: int,
    avg_duration_ms: int,
    avg_memory_mb: int = 256,
    plan: str = "consumption"
) -> dict:
    """Estimate monthly Azure Functions cost"""
    
    if plan == "consumption":
        # Consumption pricing
        execution_price = 0.20 / 1_000_000  # per execution
        gb_second_price = 0.000016
        
        # Free tier
        free_executions = 1_000_000
        free_gb_seconds = 400_000
        
        # Calculate GB-seconds
        duration_seconds = avg_duration_ms / 1000
        memory_gb = avg_memory_mb / 1024
        total_gb_seconds = executions_per_month * duration_seconds * memory_gb
        
        # Billable amounts
        billable_executions = max(0, executions_per_month - free_executions)
        billable_gb_seconds = max(0, total_gb_seconds - free_gb_seconds)
        
        execution_cost = billable_executions * execution_price
        compute_cost = billable_gb_seconds * gb_second_price
        
        return {
            "plan": "Consumption",
            "executions": executions_per_month,
            "gb_seconds": round(total_gb_seconds, 2),
            "execution_cost": round(execution_cost, 2),
            "compute_cost": round(compute_cost, 2),
            "total_monthly": round(execution_cost + compute_cost, 2)
        }
    
    elif plan == "premium":
        # Premium EP1 (~1 vCPU, 3.5 GB)
        hourly_rate = 0.173
        hours_per_month = 730
        
        return {
            "plan": "Premium EP1",
            "base_cost": round(hourly_rate * hours_per_month, 2),
            "note": "Plus execution charges for burst"
        }

# Examples
print(estimate_functions_cost(500_000, 200))   # 500K executions, 200ms avg
print(estimate_functions_cost(10_000_000, 100))  # 10M executions, 100ms avg
```

---

## 💻 Développement

### Configuration Local

```bash
# Install Azure Functions Core Tools
npm install -g azure-functions-core-tools@4 --unsafe-perm true

# Or on macOS
brew install azure-functions-core-tools@4

# Create new project
func init MyFunctionApp --python

# Create new function
func new --name HttpTrigger --template "HTTP trigger"

# Run locally
func start

# Deploy to Azure
func azure functionapp publish <app-name>
```

### local.settings.json

```json
{
  "IsEncrypted": false,
  "Values": {
    "FUNCTIONS_WORKER_RUNTIME": "python",
    "AzureWebJobsStorage": "UseDevelopmentStorage=true",
    "CosmosDBConnection": "AccountEndpoint=https://...",
    "EventHubConnection": "Endpoint=sb://...",
    "APPINSIGHTS_INSTRUMENTATIONKEY": "xxx-xxx-xxx"
  },
  "ConnectionStrings": {
    "SqlConnection": "Server=..."
  }
}
```

### host.json Configuration

```json
{
  "version": "2.0",
  "logging": {
    "applicationInsights": {
      "samplingSettings": {
        "isEnabled": true,
        "maxTelemetryItemsPerSecond": 20
      }
    },
    "logLevel": {
      "default": "Information",
      "Host.Results": "Error",
      "Function": "Information"
    }
  },
  "extensions": {
    "eventHubs": {
      "batchCheckpointFrequency": 5,
      "eventProcessorOptions": {
        "maxBatchSize": 256,
        "prefetchCount": 512
      }
    },
    "queues": {
      "batchSize": 16,
      "maxPollingInterval": "00:00:02",
      "visibilityTimeout": "00:00:30",
      "maxDequeueCount": 5
    },
    "cosmosDB": {
      "connectionMode": "Direct",
      "protocol": "Tcp",
      "leaseOptions": {
        "feedPollDelay": "00:00:05"
      }
    }
  },
  "functionTimeout": "00:10:00",
  "healthMonitor": {
    "enabled": true,
    "healthCheckInterval": "00:00:10"
  }
}
```

---

## 🔄 Durable Functions

### Qu'est-ce que Durable Functions ?

**Durable Functions** est une extension qui permet d'écrire des **workflows stateful** dans Azure Functions. Elle gère automatiquement l'état, les checkpoints et les reprises.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    DURABLE FUNCTIONS PATTERNS                            │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  1. FUNCTION CHAINING                                                   │
│  ────────────────────                                                   │
│  F1 ──► F2 ──► F3 ──► F4                                              │
│  Sequential execution, output of one is input to next                  │
│                                                                         │
│  2. FAN-OUT/FAN-IN                                                      │
│  ─────────────────                                                      │
│       ┌──► F2a ──┐                                                     │
│  F1 ──┼──► F2b ──┼──► F3 (aggregate)                                  │
│       └──► F2c ──┘                                                     │
│  Parallel execution, then aggregate results                            │
│                                                                         │
│  3. ASYNC HTTP APIs                                                     │
│  ──────────────────                                                     │
│  Client ──► Start ──► Poll status ──► Get result                      │
│  Long-running operations with status endpoint                          │
│                                                                         │
│  4. MONITOR PATTERN                                                     │
│  ─────────────────                                                      │
│  Check ──► Wait ──► Check ──► Wait ──► Done                           │
│  Polling with flexible delays                                          │
│                                                                         │
│  5. HUMAN INTERACTION                                                   │
│  ────────────────────                                                   │
│  Start ──► Wait for approval ──► Continue                             │
│  Approval workflows with timeouts                                      │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Durable Functions Example

```python
# Orchestrator Function
import azure.durable_functions as df

def orchestrator_function(context: df.DurableOrchestrationContext):
    """
    Fan-out/Fan-in pattern: Process multiple files in parallel
    """
    # Get input
    files = context.get_input()
    
    # Fan-out: Process files in parallel
    tasks = []
    for file in files:
        task = context.call_activity("ProcessFile", file)
        tasks.append(task)
    
    # Fan-in: Wait for all to complete
    results = yield context.task_all(tasks)
    
    # Aggregate results
    summary = yield context.call_activity("AggregateResults", results)
    
    return summary

main = df.Orchestrator.create(orchestrator_function)

# Activity Function - ProcessFile
def process_file(file_path: str) -> dict:
    """Process a single file"""
    # Your processing logic
    return {"file": file_path, "status": "processed", "records": 1000}

# Activity Function - AggregateResults
def aggregate_results(results: list) -> dict:
    """Aggregate all processing results"""
    total_records = sum(r["records"] for r in results)
    return {"total_files": len(results), "total_records": total_records}

# Client Function - Start orchestration
async def main(req: func.HttpRequest, starter: str) -> func.HttpResponse:
    client = df.DurableOrchestrationClient(starter)
    
    files = ["file1.csv", "file2.csv", "file3.csv"]
    instance_id = await client.start_new("Orchestrator", None, files)
    
    return client.create_check_status_response(req, instance_id)
```

### Durable Functions for ETL

```python
# ETL Pipeline Orchestrator
def etl_orchestrator(context: df.DurableOrchestrationContext):
    """
    ETL Pipeline: Extract → Transform → Load
    """
    config = context.get_input()
    
    # Step 1: Extract data from multiple sources
    extract_tasks = [
        context.call_activity("ExtractFromSQL", config["sql_source"]),
        context.call_activity("ExtractFromAPI", config["api_source"]),
        context.call_activity("ExtractFromBlob", config["blob_source"])
    ]
    extracted_data = yield context.task_all(extract_tasks)
    
    # Step 2: Transform data (can be parallelized)
    transform_tasks = [
        context.call_activity("TransformData", data)
        for data in extracted_data
    ]
    transformed_data = yield context.task_all(transform_tasks)
    
    # Step 3: Load to destination
    load_result = yield context.call_activity(
        "LoadToDataLake",
        {"data": transformed_data, "destination": config["destination"]}
    )
    
    # Step 4: Update metadata/catalog
    yield context.call_activity("UpdateCatalog", load_result)
    
    return {
        "status": "completed",
        "records_processed": load_result["record_count"],
        "duration": context.current_utc_datetime.isoformat()
    }
```

---

## 🔬 Intégration Big Data

### Event Processing Pipeline

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    BIG DATA INTEGRATION PATTERNS                         │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  PATTERN 1: EVENT HUB STREAM PROCESSING                                │
│  ──────────────────────────────────────                                │
│                                                                         │
│  ┌──────────┐    ┌──────────────┐    ┌──────────┐    ┌──────────┐    │
│  │  Event   │───▶│   Azure      │───▶│  ADLS    │───▶│Databricks│    │
│  │  Hubs    │    │  Functions   │    │  Gen2    │    │  (Batch) │    │
│  └──────────┘    │              │    └──────────┘    └──────────┘    │
│                  │ - Filter     │                                      │
│                  │ - Enrich     │                                      │
│                  │ - Transform  │                                      │
│                  └──────────────┘                                      │
│                                                                         │
│  PATTERN 2: BLOB TRIGGER ETL                                           │
│  ───────────────────────────                                           │
│                                                                         │
│  ┌──────────┐    ┌──────────────┐    ┌──────────┐                     │
│  │  Blob    │───▶│   Azure      │───▶│  Cosmos  │                     │
│  │ Storage  │    │  Functions   │    │    DB    │                     │
│  │ (landing)│    │              │    │          │                     │
│  └──────────┘    │ - Parse CSV  │    └──────────┘                     │
│                  │ - Validate   │           │                          │
│                  │ - Transform  │           ▼                          │
│                  └──────────────┘    ┌──────────┐                     │
│                                      │ Power BI │                     │
│                                      └──────────┘                     │
│                                                                         │
│  PATTERN 3: COSMOS DB CHANGE FEED                                      │
│  ────────────────────────────────                                      │
│                                                                         │
│  ┌──────────┐    ┌──────────────┐    ┌──────────┐                     │
│  │  Cosmos  │───▶│   Azure      │───▶│  Search  │                     │
│  │    DB    │    │  Functions   │    │  Index   │                     │
│  │ (source) │    │              │    │          │                     │
│  └──────────┘    │ - Materialize│    └──────────┘                     │
│   Change Feed    │ - Denormalize│           │                          │
│                  │ - Index      │           ▼                          │
│                  └──────────────┘    ┌──────────┐                     │
│                                      │  Redis   │                     │
│                                      │  Cache   │                     │
│                                      └──────────┘                     │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Event Hub Processing Function

```python
# Event Hub Trigger - Process IoT telemetry
import json
import azure.functions as func
from azure.storage.filedatalake import DataLakeServiceClient
from datetime import datetime

def main(
    events: func.EventHubEvent,
    outputBlob: func.Out[str]
) -> None:
    """
    Process batch of events from Event Hub
    Write to ADLS Gen2 in Parquet-like JSON format
    """
    processed_records = []
    
    for event in events:
        try:
            # Parse event
            body = event.get_body().decode('utf-8')
            data = json.loads(body)
            
            # Enrich with metadata
            enriched = {
                "device_id": data.get("deviceId"),
                "temperature": data.get("temperature"),
                "humidity": data.get("humidity"),
                "timestamp": data.get("timestamp"),
                "event_enqueued_time": str(event.enqueued_time),
                "partition_id": event.partition_key,
                "sequence_number": event.sequence_number,
                "processed_at": datetime.utcnow().isoformat()
            }
            
            # Validate
            if enriched["temperature"] is not None and -50 <= enriched["temperature"] <= 100:
                processed_records.append(enriched)
            else:
                logging.warning(f"Invalid temperature: {enriched}")
                
        except Exception as e:
            logging.error(f"Error processing event: {e}")
    
    # Write batch to output (Blob/ADLS)
    if processed_records:
        output_data = "\n".join(json.dumps(r) for r in processed_records)
        outputBlob.set(output_data)
        
        logging.info(f"Processed {len(processed_records)} records")
```

### Cosmos DB Change Feed Processing

```python
# Cosmos DB Trigger - Materialize views
import azure.functions as func
import json

def main(
    documents: func.DocumentList,
    outputDoc: func.Out[func.Document]
) -> None:
    """
    Process Cosmos DB changes and create materialized view
    """
    for doc in documents:
        # Create denormalized view
        if doc.get("type") == "order":
            materialized = {
                "id": f"view_{doc['id']}",
                "partitionKey": doc["customerId"],
                "orderId": doc["id"],
                "customerName": doc.get("customerName"),
                "orderTotal": doc.get("total"),
                "itemCount": len(doc.get("items", [])),
                "status": doc.get("status"),
                "lastUpdated": doc.get("_ts")
            }
            
            outputDoc.set(func.Document.from_dict(materialized))
            logging.info(f"Materialized view created for order {doc['id']}")
```

### Data Factory Trigger

```python
# HTTP Trigger - Called by Data Factory
import azure.functions as func
import json
from azure.identity import DefaultAzureCredential
from azure.mgmt.datafactory import DataFactoryManagementClient

def main(req: func.HttpRequest) -> func.HttpResponse:
    """
    Trigger Data Factory pipeline from Function
    """
    try:
        body = req.get_json()
        pipeline_name = body.get("pipeline")
        parameters = body.get("parameters", {})
        
        # Create ADF client
        credential = DefaultAzureCredential()
        adf_client = DataFactoryManagementClient(
            credential,
            subscription_id="your-subscription-id"
        )
        
        # Trigger pipeline
        run = adf_client.pipelines.create_run(
            resource_group_name="rg-data",
            factory_name="adf-prod",
            pipeline_name=pipeline_name,
            parameters=parameters
        )
        
        return func.HttpResponse(
            json.dumps({
                "run_id": run.run_id,
                "status": "triggered"
            }),
            status_code=202,
            mimetype="application/json"
        )
        
    except Exception as e:
        return func.HttpResponse(
            json.dumps({"error": str(e)}),
            status_code=500
        )
```

---

## 📊 Monitoring et Logging

### Application Insights Integration

```python
# Structured logging with Application Insights
import logging
import azure.functions as func
from opencensus.ext.azure.log_exporter import AzureLogHandler

# Configure logger
logger = logging.getLogger(__name__)
logger.addHandler(AzureLogHandler(
    connection_string='InstrumentationKey=xxx'
))

def main(req: func.HttpRequest) -> func.HttpResponse:
    # Structured logging
    logger.info("Processing request", extra={
        'custom_dimensions': {
            'request_id': req.headers.get('x-request-id'),
            'user_agent': req.headers.get('user-agent'),
            'method': req.method
        }
    })
    
    try:
        # Business logic
        result = process_request(req)
        
        logger.info("Request processed successfully", extra={
            'custom_dimensions': {
                'records_processed': result['count'],
                'duration_ms': result['duration']
            }
        })
        
        return func.HttpResponse(json.dumps(result), status_code=200)
        
    except Exception as e:
        logger.exception("Error processing request", extra={
            'custom_dimensions': {
                'error_type': type(e).__name__
            }
        })
        return func.HttpResponse(str(e), status_code=500)
```

### Key Metrics to Monitor

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    FUNCTIONS MONITORING                                  │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  KEY METRICS:                                                           │
│  ────────────                                                           │
│  ├── Function Execution Count                                          │
│  ├── Function Execution Duration                                       │
│  ├── Function Success/Failure Rate                                     │
│  ├── Active Instances (scaling)                                        │
│  ├── Memory Usage                                                      │
│  └── Queue Length (for queue triggers)                                 │
│                                                                         │
│  KUSTO QUERIES (Application Insights):                                 │
│  ─────────────────────────────────────                                 │
│                                                                         │
│  // Function execution summary                                         │
│  requests                                                              │
│  | where timestamp > ago(24h)                                         │
│  | summarize count(), avg(duration), percentile(duration, 95)         │
│    by name, success                                                   │
│                                                                         │
│  // Failed executions                                                  │
│  requests                                                              │
│  | where timestamp > ago(1h) and success == false                    │
│  | project timestamp, name, resultCode, duration                     │
│                                                                         │
│  // Scaling activity                                                   │
│  performanceCounters                                                   │
│  | where timestamp > ago(1h)                                         │
│  | where name == "Function Execution Count"                          │
│  | summarize sum(value) by bin(timestamp, 5m)                        │
│                                                                         │
│  ALERTS TO SET:                                                        │
│  ───────────────                                                       │
│  ├── Error rate > 5%                                                  │
│  ├── P95 latency > threshold                                         │
│  ├── Dead letter queue not empty                                     │
│  └── Function failures                                                │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔒 Sécurité

### Authentication Options

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    FUNCTIONS SECURITY                                    │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  HTTP TRIGGER AUTH LEVELS:                                             │
│  ─────────────────────────                                             │
│  ├── anonymous   - No key required                                     │
│  ├── function    - Function-specific key                              │
│  ├── admin       - Master key (full access)                           │
│  └── Azure AD    - OAuth 2.0 / JWT tokens                             │
│                                                                         │
│  MANAGED IDENTITY (Recommended):                                       │
│  ──────────────────────────────                                        │
│  ├── System-assigned or User-assigned                                 │
│  ├── Access Azure resources without credentials                       │
│  ├── Storage, Key Vault, SQL, Cosmos DB, etc.                        │
│  └── RBAC for fine-grained permissions                               │
│                                                                         │
│  SECRETS MANAGEMENT:                                                   │
│  ───────────────────                                                   │
│  ├── Key Vault references in App Settings                            │
│  │   @Microsoft.KeyVault(SecretUri=https://kv.vault.../secret)       │
│  ├── Never store secrets in code                                      │
│  └── Use Managed Identity to access Key Vault                        │
│                                                                         │
│  NETWORK SECURITY:                                                      │
│  ─────────────────                                                      │
│  ├── VNet Integration (Premium/Dedicated plans)                       │
│  ├── Private Endpoints                                                │
│  ├── IP restrictions                                                  │
│  └── Service Endpoints                                                │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Managed Identity Example

```python
# Using Managed Identity to access Azure resources
from azure.identity import DefaultAzureCredential
from azure.storage.blob import BlobServiceClient
from azure.cosmos import CosmosClient
from azure.keyvault.secrets import SecretClient

def main(req: func.HttpRequest) -> func.HttpResponse:
    # DefaultAzureCredential automatically uses Managed Identity in Azure
    credential = DefaultAzureCredential()
    
    # Access Blob Storage
    blob_client = BlobServiceClient(
        account_url="https://mystorageaccount.blob.core.windows.net",
        credential=credential
    )
    
    # Access Cosmos DB
    cosmos_client = CosmosClient(
        url="https://mycosmosaccount.documents.azure.com",
        credential=credential
    )
    
    # Access Key Vault
    secret_client = SecretClient(
        vault_url="https://mykeyvault.vault.azure.net",
        credential=credential
    )
    
    secret = secret_client.get_secret("my-secret")
    
    return func.HttpResponse("Success")
```

---

## ⚡ Performance et Scaling

### Scaling Behavior

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    FUNCTIONS SCALING                                     │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  CONSUMPTION PLAN SCALING:                                             │
│  ─────────────────────────                                             │
│                                                                         │
│  Trigger Type     Scale Controller Behavior                            │
│  ────────────     ──────────────────────────                           │
│  Queue            Based on queue length (target: 0)                    │
│  Event Hub        Based on partition count                             │
│  HTTP             Based on concurrent requests                         │
│  Cosmos DB        Based on change feed lag                             │
│  Blob             Based on blob count in container                     │
│                                                                         │
│  Scale-out: Add instances (up to 200)                                  │
│  Scale-in: Remove instances (down to 0)                               │
│                                                                         │
│  COLD START MITIGATION:                                                │
│  ──────────────────────                                                │
│  ├── Use Premium plan (pre-warmed instances)                          │
│  ├── Keep functions warm with timer pings                             │
│  ├── Reduce package size                                              │
│  ├── Use fewer dependencies                                           │
│  └── Enable ReadyToRun compilation (.NET)                             │
│                                                                         │
│  PERFORMANCE TIPS:                                                      │
│  ─────────────────                                                      │
│  ├── Reuse connections (static clients)                               │
│  ├── Use async/await properly                                         │
│  ├── Batch operations when possible                                   │
│  ├── Optimize memory usage                                            │
│  └── Profile and optimize hot paths                                   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Connection Best Practices

```python
# GOOD: Reuse connections with static clients
import azure.functions as func
from azure.cosmos import CosmosClient
import os

# Initialize client once (module level)
_cosmos_client = None

def get_cosmos_client():
    global _cosmos_client
    if _cosmos_client is None:
        _cosmos_client = CosmosClient(
            url=os.environ["COSMOS_ENDPOINT"],
            credential=os.environ["COSMOS_KEY"]
        )
    return _cosmos_client

def main(req: func.HttpRequest) -> func.HttpResponse:
    # Reuse the client
    client = get_cosmos_client()
    container = client.get_database_client("mydb").get_container_client("mycontainer")
    
    # Query
    items = list(container.query_items(
        query="SELECT * FROM c WHERE c.status = 'active'",
        enable_cross_partition_query=True
    ))
    
    return func.HttpResponse(json.dumps(items))

# BAD: Creating new connection per invocation
def main_bad(req: func.HttpRequest) -> func.HttpResponse:
    # DON'T DO THIS - creates connection overhead
    client = CosmosClient(url, key)  # New connection each time!
    ...
```

---

## ✅ Bonnes Pratiques

### Design Guidelines

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE FUNCTIONS BEST PRACTICES                        │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  FUNCTION DESIGN                                                        │
│  ───────────────                                                        │
│  ✅ Keep functions small and focused (single responsibility)          │
│  ✅ Make functions idempotent (safe to retry)                         │
│  ✅ Use bindings instead of SDKs when possible                        │
│  ✅ Handle failures gracefully                                        │
│  ✅ Log structured data for debugging                                 │
│  ❌ Avoid long-running functions (use Durable Functions)              │
│  ❌ Don't store state in function memory                              │
│                                                                         │
│  PERFORMANCE                                                            │
│  ───────────                                                            │
│  ✅ Reuse connections (static clients)                                │
│  ✅ Use async/await properly                                          │
│  ✅ Batch operations when possible                                    │
│  ✅ Minimize cold starts (Premium or keep warm)                       │
│  ❌ Don't block on I/O                                                │
│                                                                         │
│  SECURITY                                                               │
│  ────────                                                               │
│  ✅ Use Managed Identity                                              │
│  ✅ Store secrets in Key Vault                                        │
│  ✅ Use appropriate auth levels                                       │
│  ✅ Enable VNet integration for sensitive workloads                   │
│  ❌ Never hardcode credentials                                        │
│                                                                         │
│  RELIABILITY                                                            │
│  ───────────                                                            │
│  ✅ Design for retries (idempotency)                                  │
│  ✅ Use dead-letter queues                                            │
│  ✅ Implement circuit breaker pattern                                 │
│  ✅ Monitor and alert on failures                                     │
│  ✅ Test locally before deploying                                     │
│                                                                         │
│  COST                                                                   │
│  ────                                                                   │
│  ✅ Right-size function timeout                                       │
│  ✅ Use Consumption for sporadic workloads                            │
│  ✅ Use Premium for latency-sensitive                                 │
│  ✅ Monitor execution counts and duration                             │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📝 Checklist Entretien

```
┌─────────────────────────────────────────────────────────────────────────┐
│                 CHECKLIST ENTRETIEN AZURE FUNCTIONS                      │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  CONCEPTS:                                                               │
│  □ Qu'est-ce qu'Azure Functions ?                                       │
│    → Serverless FaaS, event-driven, auto-scale, pay per execution      │
│  □ Différence avec Logic Apps ?                                         │
│    → Functions=code, Logic Apps=visual workflow/integration            │
│  □ Trigger vs Binding ?                                                 │
│    → Trigger=what starts function, Binding=input/output data          │
│                                                                          │
│  HOSTING PLANS:                                                          │
│  □ Consumption vs Premium vs Dedicated ?                                │
│    → Consumption: pay-per-use, cold start, 0-200 instances            │
│    → Premium: pre-warmed, VNet, 60min timeout                         │
│    → Dedicated: App Service, unlimited timeout                        │
│  □ Cold start ?                                                         │
│    → Delay when scaling from 0, use Premium to avoid                  │
│                                                                          │
│  TRIGGERS:                                                               │
│  □ Types de triggers principaux ?                                       │
│    → HTTP, Timer, Queue, Blob, Event Hub, Cosmos DB, Event Grid       │
│  □ Timer trigger syntax ?                                               │
│    → CRON: "0 */5 * * * *" = every 5 minutes                         │
│                                                                          │
│  DURABLE FUNCTIONS:                                                      │
│  □ C'est quoi ?                                                         │
│    → Extension for stateful workflows                                  │
│  □ Patterns ?                                                           │
│    → Chaining, Fan-out/Fan-in, Async HTTP, Monitor, Human interaction │
│                                                                          │
│  BIG DATA:                                                               │
│  □ Comment intégrer avec Event Hubs ?                                   │
│    → Event Hub trigger, batch processing, write to ADLS               │
│  □ Cosmos DB Change Feed ?                                              │
│    → Cosmos DB trigger, materialized views, event sourcing            │
│                                                                          │
│  SÉCURITÉ:                                                               │
│  □ Auth levels HTTP ?                                                   │
│    → anonymous, function, admin, Azure AD                             │
│  □ Comment accéder aux secrets ?                                        │
│    → Key Vault references + Managed Identity                          │
│                                                                          │
│  PERFORMANCE:                                                            │
│  □ Comment optimiser ?                                                  │
│    → Reuse connections, async, batch, reduce package size             │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Ressources

| Ressource | Lien |
|-----------|------|
| Azure Functions Documentation | [docs.microsoft.com/azure/azure-functions](https://docs.microsoft.com/azure/azure-functions/) |
| Durable Functions | [docs.microsoft.com/azure/azure-functions/durable](https://docs.microsoft.com/azure/azure-functions/durable/) |
| Best Practices | [docs.microsoft.com/azure/azure-functions/functions-best-practices](https://docs.microsoft.com/azure/azure-functions/functions-best-practices) |
| Pricing | [azure.microsoft.com/pricing/details/functions](https://azure.microsoft.com/pricing/details/functions/) |

---

<div align="center">

**Azure Functions = Event-Driven + Serverless + Auto-Scale = Modern Data Processing ⚡**

</div>