# 🔍 Log Analytics - Guide Complet

> **Moteur de requêtes et stockage de logs pour Azure**

[![Azure](https://img.shields.io/badge/Azure-Log%20Analytics-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/services/monitor/)

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Workspace](#-workspace)
- [Tables et Schémas](#-tables-et-schémas)
- [KQL Fondamentaux](#-kql-fondamentaux)
- [KQL Avancé](#-kql-avancé)
- [Requêtes Big Data](#-requêtes-big-data)
- [Data Collection Rules](#-data-collection-rules)
- [Retention et Archivage](#-retention-et-archivage)
- [Performance et Coûts](#-performance-et-coûts)
- [Intégrations](#-intégrations)
- [Bonnes Pratiques](#-bonnes-pratiques)
- [Checklist Entretien](#-checklist-entretien)

---

## 🎯 Vue d'ensemble

### Qu'est-ce que Log Analytics ?

**Log Analytics** est le service de stockage et d'analyse de logs d'Azure Monitor. Il utilise le **Kusto Query Language (KQL)** pour interroger les données de logs, métriques et traces.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    LOG ANALYTICS OVERVIEW                                │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  LOG ANALYTICS = Central Log Store + KQL Query Engine                  │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                                                                    │  │
│  │   DATA SOURCES              LOG ANALYTICS           CONSUMERS     │  │
│  │   ────────────              ─────────────           ─────────     │  │
│  │                                                                    │  │
│  │   ┌──────────┐             ┌─────────────┐        ┌──────────┐   │  │
│  │   │ Azure    │────────────▶│             │───────▶│  Alerts  │   │  │
│  │   │Diagnostics│            │             │        └──────────┘   │  │
│  │   └──────────┘             │  WORKSPACE  │                       │  │
│  │                            │             │        ┌──────────┐   │  │
│  │   ┌──────────┐             │  ┌───────┐  │───────▶│ Workbooks│   │  │
│  │   │ App      │────────────▶│  │Tables │  │        └──────────┘   │  │
│  │   │ Insights │             │  │       │  │                       │  │
│  │   └──────────┘             │  │───────│  │        ┌──────────┐   │  │
│  │                            │  │ KQL   │  │───────▶│ Dashboards│   │  │
│  │   ┌──────────┐             │  │Engine │  │        └──────────┘   │  │
│  │   │ VM Agent │────────────▶│  │       │  │                       │  │
│  │   │  (AMA)   │             │  └───────┘  │        ┌──────────┐   │  │
│  │   └──────────┘             │             │───────▶│  Export  │   │  │
│  │                            │             │        └──────────┘   │  │
│  │   ┌──────────┐             │             │                       │  │
│  │   │ Custom   │────────────▶│             │        ┌──────────┐   │  │
│  │   │  Logs    │             │             │───────▶│ Power BI │   │  │
│  │   └──────────┘             └─────────────┘        └──────────┘   │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  KEY FEATURES:                                                          │
│  ├── Centralized log storage                                          │
│  ├── KQL query language (powerful analytics)                          │
│  ├── Configurable retention (30 days to 2 years)                     │
│  ├── Cross-workspace queries                                          │
│  └── Integration with alerts, workbooks, dashboards                  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### KQL vs SQL

| Aspect | KQL | SQL |
|--------|-----|-----|
| **Purpose** | Log/telemetry analysis | General data querying |
| **Data Flow** | Pipe-based (|) | Clause-based (SELECT, FROM) |
| **Time-series** | Native support | Requires functions |
| **Aggregation** | summarize | GROUP BY |
| **Filtering** | where | WHERE |
| **Projection** | project | SELECT |
| **Ordering** | order by / sort | ORDER BY |

---

## 🏢 Workspace

### Workspace Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    LOG ANALYTICS WORKSPACE                               │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  WORKSPACE = Container for log data                                    │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │  WORKSPACE: law-prod-westeurope                                    │  │
│  │                                                                    │  │
│  │  CONFIGURATION:                                                    │  │
│  │  ├── Pricing tier: Pay-As-You-Go or Commitment                   │  │
│  │  ├── Retention: 30-730 days (default 30)                         │  │
│  │  ├── Daily cap: Optional ingestion limit                         │  │
│  │  └── Network: Public or Private Link                             │  │
│  │                                                                    │  │
│  │  TABLES:                                                           │  │
│  │  ┌─────────────────────────────────────────────────────────────┐  │  │
│  │  │ Azure Tables (built-in)                                      │  │  │
│  │  │ ├── AzureDiagnostics                                        │  │  │
│  │  │ ├── AzureActivity                                           │  │  │
│  │  │ ├── AzureMetrics                                            │  │  │
│  │  │ ├── Heartbeat                                               │  │  │
│  │  │ └── ... (100+ tables)                                       │  │  │
│  │  └─────────────────────────────────────────────────────────────┘  │  │
│  │  ┌─────────────────────────────────────────────────────────────┐  │  │
│  │  │ Application Insights Tables                                  │  │  │
│  │  │ ├── AppRequests                                             │  │  │
│  │  │ ├── AppExceptions                                           │  │  │
│  │  │ ├── AppDependencies                                         │  │  │
│  │  │ └── AppTraces                                               │  │  │
│  │  └─────────────────────────────────────────────────────────────┘  │  │
│  │  ┌─────────────────────────────────────────────────────────────┐  │  │
│  │  │ Custom Tables                                                │  │  │
│  │  │ ├── MyCustomLogs_CL                                         │  │  │
│  │  │ └── ApplicationEvents_CL                                    │  │  │
│  │  └─────────────────────────────────────────────────────────────┘  │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  DESIGN PATTERNS:                                                       │
│  ├── Single workspace: Simpler, cross-correlation                     │
│  ├── Multiple workspaces: Isolation, compliance, regions              │
│  └── Hybrid: Environment separation (prod/dev)                        │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Create Workspace

```bash
# Create Log Analytics workspace
az monitor log-analytics workspace create \
    --resource-group rg-monitoring \
    --workspace-name law-prod-westeurope \
    --location westeurope \
    --retention-time 90 \
    --sku PerGB2018

# Get workspace ID
az monitor log-analytics workspace show \
    --resource-group rg-monitoring \
    --workspace-name law-prod-westeurope \
    --query customerId -o tsv

# Get workspace key
az monitor log-analytics workspace get-shared-keys \
    --resource-group rg-monitoring \
    --workspace-name law-prod-westeurope

# Set daily cap (cost control)
az monitor log-analytics workspace update \
    --resource-group rg-monitoring \
    --workspace-name law-prod-westeurope \
    --quota 10  # GB per day
```

---

## 📊 Tables et Schémas

### Common Tables

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    LOG ANALYTICS TABLES                                  │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  AZURE PLATFORM TABLES:                                                │
│  ──────────────────────                                                │
│                                                                         │
│  AzureActivity                                                         │
│  ├── Control plane operations                                         │
│  ├── Who did what, when                                               │
│  └── Columns: Caller, OperationName, ResourceGroup, etc.             │
│                                                                         │
│  AzureDiagnostics                                                      │
│  ├── Resource logs (legacy, single table)                             │
│  ├── Multiple resource types                                          │
│  └── Columns: ResourceType, Category, OperationName, etc.            │
│                                                                         │
│  AzureMetrics                                                          │
│  ├── Platform metrics (when sent to logs)                            │
│  └── Columns: MetricName, Average, Total, Count, etc.                │
│                                                                         │
│  RESOURCE-SPECIFIC TABLES:                                             │
│  ─────────────────────────                                             │
│                                                                         │
│  ADFPipelineRun         - Data Factory pipeline runs                  │
│  ADFActivityRun         - Data Factory activity runs                  │
│  ADFTriggerRun          - Data Factory trigger runs                   │
│  AEWComputePools        - Synapse compute pools                       │
│  SynapseSqlPoolExecReqs - Synapse SQL query requests                  │
│  DatabricksJobs         - Databricks job runs                         │
│  StorageBlobLogs        - Blob storage operations                     │
│  AzureCosmosDBDataPlane - Cosmos DB requests                         │
│                                                                         │
│  APPLICATION INSIGHTS TABLES:                                          │
│  ────────────────────────────                                          │
│                                                                         │
│  AppRequests            - HTTP requests                               │
│  AppDependencies        - External dependencies                       │
│  AppExceptions          - Exceptions and errors                       │
│  AppTraces              - Custom traces/logs                          │
│  AppPerformanceCounters - Performance counters                        │
│  AppPageViews           - Browser page views                          │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### View Table Schema

```kusto
// List all tables
search *
| distinct $table

// Get table schema
AzureDiagnostics
| getschema

// Sample data from table
AzureDiagnostics
| take 10

// Table row count
AzureDiagnostics
| summarize count()
```

---

## 📝 KQL Fondamentaux

### Basic Syntax

```kusto
// KQL Basic Structure
// TableName
// | operator1
// | operator2
// | ...

// Example: Get last 100 Azure activities
AzureActivity
| where TimeGenerated > ago(1d)
| take 100

// Key operators:
// where     - Filter rows
// project   - Select/rename columns
// extend    - Add calculated columns
// summarize - Aggregate data
// order by  - Sort results
// take/limit - Limit rows
// join      - Combine tables
// union     - Combine tables vertically
```

### Filtering with WHERE

```kusto
// Basic filter
AzureActivity
| where Level == "Error"

// Multiple conditions
AzureActivity
| where Level == "Error" and TimeGenerated > ago(1h)

// String operations
AzureActivity
| where OperationName contains "delete"
| where ResourceGroup startswith "rg-prod"
| where Caller !contains "@microsoft.com"

// In list
AzureActivity
| where Level in ("Error", "Warning", "Critical")

// Regex
AzureActivity
| where OperationName matches regex ".*[Dd]elete.*"

// Null check
AzureActivity
| where isnotempty(CallerIpAddress)
| where isnull(ResultSignature)

// Time filters
AzureActivity
| where TimeGenerated > ago(24h)
| where TimeGenerated between(datetime(2024-12-01) .. datetime(2024-12-08))
```

### Projection with PROJECT

```kusto
// Select specific columns
AzureActivity
| project TimeGenerated, OperationName, Caller, Level

// Rename columns
AzureActivity
| project 
    Timestamp = TimeGenerated,
    Operation = OperationName,
    User = Caller

// project-away (exclude columns)
AzureActivity
| project-away TenantId, SourceSystem

// project-reorder (reorder columns)
AzureActivity
| project-reorder TimeGenerated, Level, OperationName, *
```

### Calculated Columns with EXTEND

```kusto
// Add calculated column
StorageBlobLogs
| extend DurationSeconds = DurationMs / 1000

// String manipulation
AzureActivity
| extend ResourceName = tostring(split(ResourceId, "/")[-1])

// Conditional logic
AzureDiagnostics
| extend Severity = case(
    Level == "Error", "High",
    Level == "Warning", "Medium",
    "Low"
)

// Date extraction
AzureActivity
| extend 
    Hour = datetime_part("hour", TimeGenerated),
    DayOfWeek = dayofweek(TimeGenerated)
```

### Aggregation with SUMMARIZE

```kusto
// Count
AzureActivity
| summarize count()

// Count by group
AzureActivity
| summarize count() by Level

// Multiple aggregations
StorageBlobLogs
| summarize 
    TotalOperations = count(),
    AvgLatency = avg(DurationMs),
    MaxLatency = max(DurationMs),
    P95Latency = percentile(DurationMs, 95)
  by OperationName

// Time buckets
AzureActivity
| summarize count() by bin(TimeGenerated, 1h)

// Distinct count
AzureActivity
| summarize 
    UniqueUsers = dcount(Caller),
    UniqueOperations = dcount(OperationName)
```

### Sorting and Limiting

```kusto
// Sort descending
AzureActivity
| order by TimeGenerated desc

// Sort multiple columns
StorageBlobLogs
| order by DurationMs desc, TimeGenerated asc

// Top N
AzureActivity
| summarize count() by OperationName
| top 10 by count_ desc

// Take (limit)
AzureActivity
| take 100
```

---

## 🚀 KQL Avancé

### Joins

```kusto
// Inner join
AzureActivity
| where Level == "Error"
| join kind=inner (
    AzureMetrics
    | where MetricName == "Percentage CPU"
) on ResourceId

// Left outer join
ADFPipelineRun
| where Status == "Failed"
| join kind=leftouter (
    ADFActivityRun
    | where Status == "Failed"
) on PipelineRunId

// Join types:
// inner      - matching rows only
// leftouter  - all left + matching right
// rightouter - matching left + all right
// fullouter  - all rows
// leftanti   - left rows with no match
// rightanti  - right rows with no match
// leftsemi   - left rows with match (no right columns)
```

### Union

```kusto
// Combine tables
union AzureDiagnostics, AzureActivity
| where TimeGenerated > ago(1h)
| summarize count() by Type

// Union with different schemas
union withsource=SourceTable 
    (AppExceptions | project TimeGenerated, Message = OuterMessage),
    (AppTraces | project TimeGenerated, Message)
| order by TimeGenerated desc
```

### Subqueries

```kusto
// let statement (variables)
let ErrorThreshold = 100;
let TimeWindow = ago(1h);

AzureActivity
| where TimeGenerated > TimeWindow
| where Level == "Error"
| summarize ErrorCount = count() by ResourceGroup
| where ErrorCount > ErrorThreshold

// Scalar subquery
let AvgLatency = toscalar(
    StorageBlobLogs
    | summarize avg(DurationMs)
);

StorageBlobLogs
| where DurationMs > AvgLatency * 2
| project TimeGenerated, OperationName, DurationMs
```

### Time Series Functions

```kusto
// Make series (time series aggregation)
AzureActivity
| make-series ErrorCount = countif(Level == "Error") 
    on TimeGenerated 
    from ago(7d) to now() 
    step 1h

// Render as chart
AzureActivity
| summarize count() by bin(TimeGenerated, 1h), Level
| render timechart

// Moving average
let data = AzureMetrics
| where MetricName == "Percentage CPU"
| summarize AvgCPU = avg(Average) by bin(TimeGenerated, 5m);

data
| extend MovingAvg = series_fir(AvgCPU, repeat(1, 12), true, true)
```

### String Functions

```kusto
// Parse JSON
AzureDiagnostics
| extend ParsedJson = parse_json(properties_s)
| extend ErrorCode = ParsedJson.errorCode

// Split and extract
AzureActivity
| extend ResourceName = tostring(split(ResourceId, "/")[-1])
| extend SubscriptionId = tostring(split(ResourceId, "/")[2])

// String formatting
AzureActivity
| extend Message = strcat("Operation ", OperationName, " by ", Caller)

// Regular expressions
AzureActivity
| where OperationName matches regex "Microsoft\\.[A-Z][a-z]+/[a-z]+"
| extend Match = extract("Microsoft\\.([A-Za-z]+)/", 1, OperationName)
```

### Functions (Saved Queries)

```kusto
// Define a function
let GetErrors = (timespan:timespan) {
    AzureActivity
    | where TimeGenerated > ago(timespan)
    | where Level == "Error"
    | summarize ErrorCount = count() by ResourceGroup, OperationName
};

// Use the function
GetErrors(1h)
| where ErrorCount > 10

// Stored function (saved in workspace)
// Create via Azure Portal or API
.create function 
    with (folder = "MyFunctions", docstring = "Get resource errors")
    GetResourceErrors(resourceGroup:string, hours:int) {
        AzureActivity
        | where TimeGenerated > ago(hours * 1h)
        | where ResourceGroup == resourceGroup
        | where Level == "Error"
        | summarize count() by OperationName
    }
```

---

## 🔬 Requêtes Big Data

### Event Hubs Queries

```kusto
// Event Hub throughput
AzureDiagnostics
| where ResourceProvider == "MICROSOFT.EVENTHUB"
| where Category == "OperationalLogs"
| summarize 
    IncomingMessages = sumif(tolong(incoming_messages_d), isnotempty(incoming_messages_d)),
    OutgoingMessages = sumif(tolong(outgoing_messages_d), isnotempty(outgoing_messages_d))
  by bin(TimeGenerated, 5m), Resource
| render timechart

// Throttled requests
AzureDiagnostics
| where ResourceProvider == "MICROSOFT.EVENTHUB"
| where OperationName == "Send" and ResultType != "Success"
| summarize ThrottledCount = count() by bin(TimeGenerated, 1h)
| render timechart

// Consumer lag (Event Hubs with consumer group info)
AzureDiagnostics
| where ResourceProvider == "MICROSOFT.EVENTHUB"
| where Category == "DiagnosticLogs"
| extend ConsumerLag = tolong(offset_lag_d)
| summarize AvgLag = avg(ConsumerLag) by bin(TimeGenerated, 5m), consumergroup_s
```

### Data Factory Queries

```kusto
// Pipeline run summary
ADFPipelineRun
| where TimeGenerated > ago(24h)
| summarize 
    Succeeded = countif(Status == "Succeeded"),
    Failed = countif(Status == "Failed"),
    InProgress = countif(Status == "InProgress"),
    AvgDuration = avg(iff(Status == "Succeeded", 
        datetime_diff('second', End, Start), 
        real(null)))
  by PipelineName
| extend SuccessRate = round(100.0 * Succeeded / (Succeeded + Failed), 2)
| order by Failed desc

// Failed pipeline details
ADFPipelineRun
| where TimeGenerated > ago(24h)
| where Status == "Failed"
| join kind=inner (
    ADFActivityRun
    | where Status == "Failed"
) on PipelineRunId
| project 
    TimeGenerated, 
    Pipeline = PipelineName,
    Activity = ActivityName,
    ErrorMessage = FailureType
| order by TimeGenerated desc

// Pipeline duration trends
ADFPipelineRun
| where TimeGenerated > ago(7d)
| where Status == "Succeeded"
| extend Duration = datetime_diff('minute', End, Start)
| summarize AvgDuration = avg(Duration), P95Duration = percentile(Duration, 95)
  by PipelineName, bin(TimeGenerated, 1d)
| render timechart
```

### Databricks Queries

```kusto
// Job run status
DatabricksJobs
| where TimeGenerated > ago(24h)
| summarize 
    Total = count(),
    Succeeded = countif(ActionName == "runSucceeded"),
    Failed = countif(ActionName == "runFailed")
  by JobName = tostring(RequestParams.jobId)
| extend SuccessRate = round(100.0 * Succeeded / Total, 2)

// Cluster utilization
DatabricksClusters
| where TimeGenerated > ago(24h)
| where ActionName in ("create", "start", "delete", "terminate")
| project TimeGenerated, ClusterId, ActionName
| order by TimeGenerated desc

// Notebook execution
DatabricksNotebook
| where TimeGenerated > ago(24h)
| summarize ExecutionCount = count(), 
            AvgDuration = avg(todouble(RequestParams.executionTimeMs))
  by NotebookPath = tostring(RequestParams.path)
| order by ExecutionCount desc
```

### Synapse Analytics Queries

```kusto
// SQL Pool query performance
SynapseSqlPoolExecRequests
| where TimeGenerated > ago(1h)
| where Command !startswith "-- "
| summarize 
    QueryCount = count(),
    AvgDurationMs = avg(TotalElapsedTimeMs),
    MaxDurationMs = max(TotalElapsedTimeMs),
    AvgRowCount = avg(RowCount)
  by bin(TimeGenerated, 5m)
| render timechart

// Slow queries
SynapseSqlPoolExecRequests
| where TimeGenerated > ago(24h)
| where TotalElapsedTimeMs > 60000  // > 1 minute
| project 
    TimeGenerated,
    Command = substring(Command, 0, 200),
    DurationMin = TotalElapsedTimeMs / 60000,
    RowCount,
    ResourceClass
| order by DurationMin desc
| take 20

// DWU consumption
SynapseSqlPoolDmsWorkers
| where TimeGenerated > ago(24h)
| summarize AvgCPU = avg(CpuUsage), MaxCPU = max(CpuUsage)
  by bin(TimeGenerated, 15m)
| render timechart
```

### Cosmos DB Queries

```kusto
// Request unit consumption
AzureDiagnostics
| where ResourceProvider == "MICROSOFT.DOCUMENTDB"
| where Category == "DataPlaneRequests"
| summarize 
    TotalRU = sum(todouble(requestCharge_s)),
    AvgRU = avg(todouble(requestCharge_s)),
    RequestCount = count()
  by bin(TimeGenerated, 5m), OperationName
| render timechart

// 429 Throttling errors
AzureDiagnostics
| where ResourceProvider == "MICROSOFT.DOCUMENTDB"
| where statusCode_s == "429"
| summarize ThrottleCount = count() by bin(TimeGenerated, 5m), collectionName_s
| render timechart

// Latency analysis
AzureDiagnostics
| where ResourceProvider == "MICROSOFT.DOCUMENTDB"
| where Category == "DataPlaneRequests"
| summarize 
    AvgLatency = avg(todouble(duration_s)),
    P99Latency = percentile(todouble(duration_s), 99)
  by bin(TimeGenerated, 5m), OperationName
```

### Storage Queries

```kusto
// Blob operations
StorageBlobLogs
| where TimeGenerated > ago(1h)
| summarize 
    Operations = count(),
    AvgLatency = avg(DurationMs),
    TotalBytes = sum(ResponseBodySize)
  by OperationName
| order by Operations desc

// Failed operations
StorageBlobLogs
| where TimeGenerated > ago(1h)
| where StatusCode >= 400
| summarize FailedCount = count() by StatusCode, StatusText, OperationName
| order by FailedCount desc

// Large file operations
StorageBlobLogs
| where TimeGenerated > ago(24h)
| where ResponseBodySize > 1000000000  // > 1GB
| project TimeGenerated, Uri, OperationName, 
          SizeGB = round(ResponseBodySize / 1000000000.0, 2),
          DurationSec = DurationMs / 1000
```

---

## 📡 Data Collection Rules

### DCR Overview

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    DATA COLLECTION RULES (DCR)                           │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  DCR = Define what data to collect and where to send it               │
│                                                                         │
│  COMPONENTS:                                                            │
│  ───────────                                                            │
│                                                                         │
│  Data Sources                                                          │
│  ├── Performance counters                                             │
│  ├── Windows Event Logs                                               │
│  ├── Syslog                                                           │
│  ├── Text logs (custom)                                               │
│  └── IIS logs                                                         │
│                                                                         │
│  Transformations                                                       │
│  ├── KQL transforms at ingestion                                      │
│  ├── Filter data                                                      │
│  ├── Parse/extract fields                                             │
│  └── Reduce data volume (cost savings)                               │
│                                                                         │
│  Destinations                                                          │
│  ├── Log Analytics workspace                                          │
│  ├── Azure Monitor Metrics                                            │
│  └── Event Hub (export)                                               │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │  SOURCE ──► TRANSFORM ──► DESTINATION                           │   │
│  │                                                                  │   │
│  │  Windows    Filter by     Log Analytics                         │   │
│  │  Events  ─► EventID  ───► Workspace                            │   │
│  │             Enrich                                               │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Create DCR

```bash
# Create DCR for VM logs
az monitor data-collection rule create \
    --name "dcr-vm-logs" \
    --resource-group rg-monitoring \
    --location westeurope \
    --data-flows '[
        {
            "streams": ["Microsoft-Event"],
            "destinations": ["la-workspace"],
            "transformKql": "source | where EventLevelName != \"Information\""
        }
    ]' \
    --destinations '{
        "logAnalytics": [
            {
                "workspaceResourceId": "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.OperationalInsights/workspaces/{ws}",
                "name": "la-workspace"
            }
        ]
    }' \
    --data-sources '{
        "windowsEventLogs": [
            {
                "streams": ["Microsoft-Event"],
                "xPathQueries": [
                    "Application!*[System[(Level=1 or Level=2 or Level=3)]]",
                    "System!*[System[(Level=1 or Level=2 or Level=3)]]"
                ],
                "name": "eventLogsDataSource"
            }
        ]
    }'
```

---

## 📅 Retention et Archivage

### Retention Configuration

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    DATA RETENTION                                        │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  RETENTION TIERS:                                                       │
│  ────────────────                                                       │
│                                                                         │
│  Interactive Retention (Hot)                                           │
│  ├── Default: 30 days (free for first 31 days)                        │
│  ├── Maximum: 730 days (2 years)                                      │
│  ├── Full query performance                                           │
│  └── Charged per GB retained                                          │
│                                                                         │
│  Archive (Long-term)                                                   │
│  ├── Up to 7 years (12 years total with interactive)                 │
│  ├── Lower storage cost                                               │
│  ├── Restore to query (async)                                        │
│  └── Search jobs for archive queries                                 │
│                                                                         │
│  Basic Logs                                                            │
│  ├── Lower ingestion cost (~60% cheaper)                             │
│  ├── 8 days retention                                                │
│  ├── Limited query capabilities                                       │
│  └── Good for verbose, high-volume logs                              │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │  TIMELINE:                                                       │   │
│  │                                                                  │   │
│  │  Ingestion ──► Hot (30-730 days) ──► Archive (up to 7 years)   │   │
│  │                      │                                           │   │
│  │                      └──► Basic Logs (8 days, low cost)         │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Configure Retention

```bash
# Set workspace retention
az monitor log-analytics workspace update \
    --resource-group rg-monitoring \
    --workspace-name law-prod \
    --retention-time 90

# Set table-specific retention
az monitor log-analytics workspace table update \
    --resource-group rg-monitoring \
    --workspace-name law-prod \
    --name SecurityEvent \
    --retention-time 365 \
    --total-retention-time 730

# Configure archive
az monitor log-analytics workspace table update \
    --resource-group rg-monitoring \
    --workspace-name law-prod \
    --name AzureActivity \
    --total-retention-time 2555  # 7 years
```

---

## 💰 Performance et Coûts

### Cost Optimization

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    LOG ANALYTICS COSTS                                   │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  PRICING COMPONENTS:                                                    │
│  ───────────────────                                                    │
│                                                                         │
│  Data Ingestion                                                        │
│  ├── Pay-As-You-Go: ~$2.30/GB                                        │
│  ├── Commitment Tiers: 100GB/day = $196/day (~$1.96/GB)             │
│  └── Basic Logs: ~$0.50/GB (limited queries)                         │
│                                                                         │
│  Data Retention                                                        │
│  ├── First 31 days: Free                                             │
│  ├── Beyond 31 days: ~$0.10/GB/month                                │
│  └── Archive: ~$0.02/GB/month                                        │
│                                                                         │
│  OPTIMIZATION STRATEGIES:                                               │
│  ────────────────────────                                               │
│                                                                         │
│  1. Filter at collection                                               │
│     - Use DCR transforms                                              │
│     - Exclude verbose categories                                       │
│                                                                         │
│  2. Use Basic Logs for high-volume                                    │
│     - Container logs                                                   │
│     - Verbose diagnostics                                             │
│                                                                         │
│  3. Set daily caps                                                     │
│     - Prevent runaway costs                                           │
│     - Alert before cap reached                                        │
│                                                                         │
│  4. Commitment tiers                                                   │
│     - 100, 200, 300, 400, 500 GB/day                                 │
│     - Up to 30% savings                                               │
│                                                                         │
│  5. Archive old data                                                   │
│     - Move to archive after 90-180 days                              │
│     - 90%+ storage savings                                            │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Query Performance Tips

```kusto
// ✅ GOOD: Filter early, project only needed columns
AzureActivity
| where TimeGenerated > ago(1h)  // Time filter first
| where Level == "Error"          // Filter before aggregation
| project TimeGenerated, OperationName, Caller  // Only needed columns
| summarize count() by OperationName

// ❌ BAD: Scan everything then filter
AzureActivity
| summarize count() by OperationName, Level, TimeGenerated
| where Level == "Error"
| where TimeGenerated > ago(1h)

// ✅ GOOD: Use has instead of contains (faster)
AzureActivity
| where OperationName has "delete"  // Word boundary match

// ❌ BAD: Contains scans entire string
AzureActivity
| where OperationName contains "delete"

// ✅ GOOD: Limit join result size
Table1
| where TimeGenerated > ago(1h)
| take 10000
| join (Table2 | where TimeGenerated > ago(1h) | take 10000) on Key
```

---

## 🔌 Intégrations

### Export Data

```bash
# Export to Event Hub
az monitor log-analytics workspace data-export create \
    --resource-group rg-monitoring \
    --workspace-name law-prod \
    --name "export-to-eventhub" \
    --destination "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.EventHub/namespaces/{ns}/eventhubs/{eh}" \
    --tables AzureActivity AzureDiagnostics

# Export to Storage
az monitor log-analytics workspace data-export create \
    --resource-group rg-monitoring \
    --workspace-name law-prod \
    --name "export-to-storage" \
    --destination "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Storage/storageAccounts/{account}" \
    --tables SecurityEvent
```

### Query API

```python
# Query Log Analytics via REST API
from azure.identity import DefaultAzureCredential
from azure.monitor.query import LogsQueryClient
from datetime import timedelta

credential = DefaultAzureCredential()
client = LogsQueryClient(credential)

query = """
AzureActivity
| where TimeGenerated > ago(1h)
| where Level == "Error"
| summarize count() by OperationName
| order by count_ desc
| take 10
"""

response = client.query_workspace(
    workspace_id="workspace-guid",
    query=query,
    timespan=timedelta(hours=1)
)

for row in response.tables[0].rows:
    print(row)
```

---

## ✅ Bonnes Pratiques

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    LOG ANALYTICS BEST PRACTICES                          │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  WORKSPACE DESIGN                                                       │
│  ────────────────                                                       │
│  ✅ Single workspace per environment (simpler queries)                │
│  ✅ Separate workspaces for strict isolation (compliance)             │
│  ✅ Use resource-centric access control                               │
│  ✅ Set appropriate retention per table                               │
│                                                                         │
│  DATA COLLECTION                                                        │
│  ───────────────                                                        │
│  ✅ Collect only what you need                                        │
│  ✅ Use DCR transforms to filter/reduce                               │
│  ✅ Use Basic Logs for verbose data                                   │
│  ✅ Set daily caps to control costs                                   │
│                                                                         │
│  QUERY OPTIMIZATION                                                     │
│  ─────────────────                                                      │
│  ✅ Filter on TimeGenerated first                                     │
│  ✅ Use has instead of contains                                       │
│  ✅ Project only needed columns                                       │
│  ✅ Use summarize before join                                         │
│  ✅ Limit result sets                                                 │
│                                                                         │
│  OPERATIONS                                                             │
│  ──────────                                                             │
│  ✅ Create saved queries for common patterns                          │
│  ✅ Use functions for reusable logic                                  │
│  ✅ Monitor workspace health and costs                                │
│  ✅ Archive old data for compliance                                   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📝 Checklist Entretien

```
┌─────────────────────────────────────────────────────────────────────────┐
│                 CHECKLIST ENTRETIEN LOG ANALYTICS                        │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  CONCEPTS:                                                               │
│  □ Qu'est-ce que Log Analytics ?                                        │
│    → Central log store + KQL query engine                              │
│  □ KQL vs SQL ?                                                         │
│    → Pipe-based, optimized for time-series/logs                       │
│                                                                          │
│  KQL BASICS:                                                             │
│  □ Opérateurs principaux ?                                              │
│    → where, project, extend, summarize, join, order by                │
│  □ Filtrer par temps ?                                                  │
│    → where TimeGenerated > ago(1h)                                    │
│  □ Agréger des données ?                                                │
│    → summarize count(), avg(), sum() by column                        │
│                                                                          │
│  TABLES:                                                                 │
│  □ Tables Azure communes ?                                              │
│    → AzureActivity, AzureDiagnostics, AzureMetrics                    │
│  □ Tables Data Factory ?                                                │
│    → ADFPipelineRun, ADFActivityRun, ADFTriggerRun                    │
│  □ Tables App Insights ?                                                │
│    → AppRequests, AppExceptions, AppDependencies                      │
│                                                                          │
│  COÛTS:                                                                  │
│  □ Comment réduire les coûts ?                                          │
│    → DCR transforms, Basic Logs, daily caps, archive                  │
│  □ Basic Logs vs Analytics ?                                            │
│    → Basic: 60% cheaper, 8 days, limited queries                      │
│                                                                          │
│  RETENTION:                                                              │
│  □ Retention par défaut ?                                               │
│    → 30 days (free), max 730 days interactive                        │
│  □ Archive ?                                                            │
│    → Lower cost, up to 7 years, async restore                        │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Ressources

| Ressource | Lien |
|-----------|------|
| KQL Reference | [docs.microsoft.com/azure/data-explorer/kusto/query](https://docs.microsoft.com/azure/data-explorer/kusto/query/) |
| Log Analytics | [docs.microsoft.com/azure/azure-monitor/logs](https://docs.microsoft.com/azure/azure-monitor/logs/) |
| KQL Playground | [aka.ms/lademo](https://aka.ms/lademo) |
| Pricing | [azure.microsoft.com/pricing/details/monitor](https://azure.microsoft.com/pricing/details/monitor/) |

---

<div align="center">

**Log Analytics = Central Logs + KQL Power + Actionable Insights 🔍**

</div>