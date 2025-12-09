# 📊 Azure Monitor - Guide Complet

> **Plateforme unifiée de monitoring pour Azure et Big Data**

[![Azure](https://img.shields.io/badge/Azure-Monitor-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/services/monitor/)

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Architecture](#-architecture)
- [Sources de Données](#-sources-de-données)
- [Métriques](#-métriques)
- [Alertes](#-alertes)
- [Dashboards](#-dashboards)
- [Autoscale](#-autoscale)
- [Monitoring Big Data](#-monitoring-big-data)
- [Azure Workbooks](#-azure-workbooks)
- [Action Groups](#-action-groups)
- [Bonnes Pratiques](#-bonnes-pratiques)
- [Checklist Entretien](#-checklist-entretien)

---

## 🎯 Vue d'ensemble

### Qu'est-ce qu'Azure Monitor ?

**Azure Monitor** est la plateforme unifiée de **monitoring et observabilité** de Microsoft Azure. Elle collecte, analyse et agit sur les données de télémétrie de vos ressources cloud et on-premises.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE MONITOR OVERVIEW                                │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  AZURE MONITOR = Collect + Analyze + Visualize + Act                   │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                                                                    │  │
│  │   DATA SOURCES              AZURE MONITOR           CONSUMERS     │  │
│  │   ────────────              ─────────────           ─────────     │  │
│  │                                                                    │  │
│  │   ┌──────────┐             ┌─────────────┐        ┌──────────┐   │  │
│  │   │ Azure    │────────────▶│             │───────▶│ Dashboards│   │  │
│  │   │ Resources│             │             │        └──────────┘   │  │
│  │   └──────────┘             │             │                       │  │
│  │                            │   METRICS   │        ┌──────────┐   │  │
│  │   ┌──────────┐             │     +       │───────▶│  Alerts  │   │  │
│  │   │Applications│───────────▶│   LOGS     │        └──────────┘   │  │
│  │   │ (App Ins)│             │             │                       │  │
│  │   └──────────┘             │             │        ┌──────────┐   │  │
│  │                            │             │───────▶│ Autoscale│   │  │
│  │   ┌──────────┐             │             │        └──────────┘   │  │
│  │   │   VMs    │────────────▶│             │                       │  │
│  │   │ (Agent)  │             │             │        ┌──────────┐   │  │
│  │   └──────────┘             │             │───────▶│ Workbooks│   │  │
│  │                            │             │        └──────────┘   │  │
│  │   ┌──────────┐             │             │                       │  │
│  │   │ Custom   │────────────▶│             │        ┌──────────┐   │  │
│  │   │ Sources  │             │             │───────▶│  Export  │   │  │
│  │   └──────────┘             └─────────────┘        └──────────┘   │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  KEY COMPONENTS:                                                        │
│  ├── Metrics: Numeric time-series data (near real-time)               │
│  ├── Logs: Structured/unstructured data (Log Analytics)               │
│  ├── Traces: Distributed tracing (Application Insights)               │
│  ├── Alerts: Proactive notifications                                   │
│  └── Insights: Pre-built monitoring solutions                         │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Azure Monitor Components

| Component | Description | Use Case |
|-----------|-------------|----------|
| **Metrics** | Numeric time-series | Real-time monitoring, autoscale |
| **Logs** | Text/structured data | Deep analysis, troubleshooting |
| **Application Insights** | APM for apps | App performance, dependencies |
| **Log Analytics** | Log query engine | KQL queries, analytics |
| **Alerts** | Notifications | Proactive monitoring |
| **Workbooks** | Interactive reports | Custom dashboards |
| **Insights** | Pre-built solutions | VM, Container, Network insights |

---

## 🏗️ Architecture

### Data Flow Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE MONITOR ARCHITECTURE                            │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  DATA COLLECTION                                                        │
│  ───────────────                                                        │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                      DATA SOURCES                                │   │
│  │                                                                  │   │
│  │  Azure Resources    Applications      VMs/Servers    Custom     │   │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐ ┌──────┐ │   │
│  │  │Platform Logs │  │  App Insights│  │Azure Monitor │ │ API  │ │   │
│  │  │Platform      │  │     SDK      │  │    Agent     │ │      │ │   │
│  │  │Metrics       │  │              │  │ (AMA)        │ │      │ │   │
│  │  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘ └──┬───┘ │   │
│  │         │                 │                 │            │      │   │
│  └─────────┼─────────────────┼─────────────────┼────────────┼──────┘   │
│            │                 │                 │            │          │
│            └─────────────────┴─────────────────┴────────────┘          │
│                                    │                                    │
│                                    ▼                                    │
│  DATA STORES                                                           │
│  ───────────                                                           │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                                                                  │   │
│  │  ┌──────────────────────┐    ┌──────────────────────────────┐  │   │
│  │  │     METRICS DB       │    │      LOG ANALYTICS           │  │   │
│  │  │                      │    │       WORKSPACE              │  │   │
│  │  │  - Time-series DB    │    │                              │  │   │
│  │  │  - 93 days retention │    │  - Logs (structured)         │  │   │
│  │  │  - Near real-time    │    │  - Traces                    │  │   │
│  │  │  - Platform metrics  │    │  - Custom logs               │  │   │
│  │  │  - Custom metrics    │    │  - Configurable retention    │  │   │
│  │  │                      │    │  - KQL queries               │  │   │
│  │  └──────────────────────┘    └──────────────────────────────┘  │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                    │                                    │
│                                    ▼                                    │
│  CONSUMPTION                                                           │
│  ───────────                                                           │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                                                                  │   │
│  │  ┌────────┐ ┌────────┐ ┌────────┐ ┌────────┐ ┌────────┐       │   │
│  │  │Visualize│ │ Alert │ │  Scale │ │ Export │ │Integrate│       │   │
│  │  │        │ │        │ │        │ │        │ │        │       │   │
│  │  │Dashboard│ │ Rules │ │Autoscale│ │Event  │ │ Power  │       │   │
│  │  │Workbook│ │Actions │ │        │ │ Hubs  │ │  BI    │       │   │
│  │  │Grafana │ │        │ │        │ │Storage │ │ SIEM   │       │   │
│  │  └────────┘ └────────┘ └────────┘ └────────┘ └────────┘       │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📥 Sources de Données

### Data Sources Overview

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE MONITOR DATA SOURCES                            │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  AZURE RESOURCES (Automatic)                                           │
│  ───────────────────────────                                           │
│  ├── Platform Metrics: CPU, Memory, Requests, Errors                  │
│  ├── Activity Log: Control plane operations                            │
│  └── Resource Logs: Diagnostic logs (enable per resource)             │
│                                                                         │
│  APPLICATIONS                                                           │
│  ────────────                                                           │
│  ├── Application Insights SDK: Requests, dependencies, exceptions     │
│  ├── Auto-instrumentation: .NET, Java, Node.js, Python               │
│  └── Custom telemetry: Events, metrics, traces                        │
│                                                                         │
│  VIRTUAL MACHINES                                                       │
│  ────────────────                                                       │
│  ├── Azure Monitor Agent (AMA): Logs, performance counters            │
│  ├── VM Insights: Performance, dependencies, maps                      │
│  └── Dependency Agent: Application dependencies                        │
│                                                                         │
│  CONTAINERS                                                             │
│  ──────────                                                             │
│  ├── Container Insights: AKS, Container Apps monitoring               │
│  ├── Prometheus metrics: Via Azure Monitor managed Prometheus         │
│  └── Container logs: stdout/stderr                                    │
│                                                                         │
│  CUSTOM SOURCES                                                         │
│  ──────────────                                                         │
│  ├── REST API: Push custom metrics/logs                               │
│  ├── Data Collection Rules: Define collection behavior                │
│  └── Custom logs: Text files, JSON, custom formats                   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Enable Diagnostic Settings

```bash
# Enable diagnostic settings for a resource
az monitor diagnostic-settings create \
    --name "send-to-log-analytics" \
    --resource "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Storage/storageAccounts/{account}" \
    --workspace "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.OperationalInsights/workspaces/{workspace}" \
    --logs '[
        {"category": "StorageRead", "enabled": true},
        {"category": "StorageWrite", "enabled": true},
        {"category": "StorageDelete", "enabled": true}
    ]' \
    --metrics '[
        {"category": "Transaction", "enabled": true}
    ]'

# Enable for Event Hubs
az monitor diagnostic-settings create \
    --name "eventhubs-diagnostics" \
    --resource "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.EventHub/namespaces/{namespace}" \
    --workspace "{workspace-id}" \
    --logs '[
        {"category": "ArchiveLogs", "enabled": true},
        {"category": "OperationalLogs", "enabled": true},
        {"category": "AutoScaleLogs", "enabled": true}
    ]' \
    --metrics '[
        {"category": "AllMetrics", "enabled": true}
    ]'
```

---

## 📈 Métriques

### Understanding Metrics

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE MONITOR METRICS                                 │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  CHARACTERISTICS:                                                       │
│  ────────────────                                                       │
│  ├── Time-series data (timestamp + value)                             │
│  ├── Collected at regular intervals (typically 1 min)                 │
│  ├── Retained for 93 days                                             │
│  ├── Near real-time (< 1 min delay)                                  │
│  └── Lightweight, efficient for alerting                              │
│                                                                         │
│  METRIC TYPES:                                                          │
│  ─────────────                                                          │
│                                                                         │
│  Platform Metrics (Automatic)                                          │
│  ├── Collected by default for all resources                           │
│  ├── No configuration needed                                          │
│  └── Examples: CPU%, Memory, Requests, Latency                        │
│                                                                         │
│  Custom Metrics                                                        │
│  ├── Application Insights SDK                                         │
│  ├── Azure Monitor Agent                                              │
│  └── REST API                                                         │
│                                                                         │
│  Guest OS Metrics (VMs)                                                │
│  ├── Requires Azure Monitor Agent                                     │
│  └── Performance counters, event logs                                 │
│                                                                         │
│  AGGREGATIONS:                                                          │
│  ─────────────                                                          │
│  ├── Sum: Total value                                                 │
│  ├── Count: Number of samples                                         │
│  ├── Average: Mean value                                              │
│  ├── Min: Minimum value                                               │
│  ├── Max: Maximum value                                               │
│  └── Percentile: P50, P90, P95, P99                                  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Common Metrics by Service

| Service | Key Metrics |
|---------|-------------|
| **Event Hubs** | IncomingMessages, OutgoingMessages, ThrottledRequests, CaptureBacklog |
| **Storage** | Transactions, Ingress, Egress, SuccessE2ELatency, Availability |
| **Databricks** | Jobs runs, cluster utilization (via Log Analytics) |
| **Synapse** | DWU used, Connections, Active queries, Queued queries |
| **Cosmos DB** | TotalRequests, TotalRequestUnits, DocumentCount, AvailableStorage |
| **Data Factory** | PipelineRuns, ActivityRuns, TriggerRuns, IntegrationRuntimeCPU |
| **Functions** | FunctionExecutionCount, FunctionExecutionUnits, MemoryWorkingSet |

### Query Metrics with CLI

```bash
# Get CPU metrics for a VM
az monitor metrics list \
    --resource "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Compute/virtualMachines/{vm}" \
    --metric "Percentage CPU" \
    --interval PT1H \
    --aggregation Average \
    --start-time 2024-12-08T00:00:00Z \
    --end-time 2024-12-08T12:00:00Z

# Get Event Hub metrics
az monitor metrics list \
    --resource "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.EventHub/namespaces/{namespace}" \
    --metric "IncomingMessages" "OutgoingMessages" \
    --interval PT5M \
    --aggregation Total
```

---

## 🔔 Alertes

### Alert Types

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE MONITOR ALERTS                                  │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ALERT TYPES:                                                           │
│  ────────────                                                           │
│                                                                         │
│  METRIC ALERTS                                                          │
│  ├── Based on metric thresholds                                        │
│  ├── Near real-time (1-5 min evaluation)                              │
│  ├── Static threshold: value > X                                       │
│  ├── Dynamic threshold: ML-based anomaly detection                    │
│  └── Best for: Resource health, performance                           │
│                                                                         │
│  LOG ALERTS                                                             │
│  ├── Based on KQL query results                                        │
│  ├── Configurable frequency (5 min - 24 hours)                        │
│  ├── Number of results or metric measurement                          │
│  └── Best for: Complex conditions, custom logs                        │
│                                                                         │
│  ACTIVITY LOG ALERTS                                                    │
│  ├── Based on Activity Log events                                      │
│  ├── Service Health alerts                                             │
│  ├── Resource operations (create, delete, etc.)                       │
│  └── Best for: Administrative events, service health                  │
│                                                                         │
│  SMART DETECTION (App Insights)                                        │
│  ├── Automatic anomaly detection                                       │
│  ├── Failure rate spikes                                              │
│  ├── Performance degradation                                          │
│  └── Best for: Application monitoring                                 │
│                                                                         │
│  ALERT STATES:                                                          │
│  ─────────────                                                          │
│  New → Acknowledged → Closed                                           │
│  Fired → Resolved (automatic when condition clears)                   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Create Metric Alert

```bash
# Create metric alert for high CPU
az monitor metrics alert create \
    --name "High CPU Alert" \
    --resource-group rg-monitoring \
    --scopes "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Compute/virtualMachines/{vm}" \
    --condition "avg Percentage CPU > 80" \
    --window-size 5m \
    --evaluation-frequency 1m \
    --severity 2 \
    --description "CPU usage exceeds 80%" \
    --action "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Insights/actionGroups/{ag}"

# Create alert with dynamic threshold
az monitor metrics alert create \
    --name "Dynamic CPU Alert" \
    --resource-group rg-monitoring \
    --scopes "{resource-id}" \
    --condition "avg Percentage CPU > dynamic High sensitivity" \
    --window-size 5m \
    --evaluation-frequency 1m \
    --action "{action-group-id}"
```

### Create Log Alert

```bash
# Create log alert for errors
az monitor scheduled-query create \
    --name "Application Errors Alert" \
    --resource-group rg-monitoring \
    --scopes "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.OperationalInsights/workspaces/{workspace}" \
    --condition "count > 10" \
    --condition-query "
        AppExceptions
        | where TimeGenerated > ago(5m)
        | where SeverityLevel >= 3
        | summarize count()
    " \
    --evaluation-frequency 5m \
    --window-size 5m \
    --severity 2 \
    --action "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Insights/actionGroups/{ag}"
```

### Alert Rule Examples for Big Data

```json
// Event Hub - Throttling Alert
{
  "name": "EventHub-Throttling",
  "condition": {
    "allOf": [
      {
        "metricName": "ThrottledRequests",
        "operator": "GreaterThan",
        "threshold": 0,
        "timeAggregation": "Total"
      }
    ]
  },
  "windowSize": "PT5M",
  "evaluationFrequency": "PT1M"
}

// Data Factory - Pipeline Failure
{
  "name": "ADF-Pipeline-Failure",
  "condition": {
    "allOf": [
      {
        "metricName": "PipelineFailedRuns",
        "operator": "GreaterThan",
        "threshold": 0,
        "timeAggregation": "Total"
      }
    ]
  }
}

// Cosmos DB - High RU Consumption
{
  "name": "CosmosDB-RU-Alert",
  "condition": {
    "allOf": [
      {
        "metricName": "NormalizedRUConsumption",
        "operator": "GreaterThan",
        "threshold": 80,
        "timeAggregation": "Average"
      }
    ]
  }
}
```

---

## 📊 Dashboards

### Azure Dashboard

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE DASHBOARDS                                      │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  DASHBOARD TYPES:                                                       │
│  ────────────────                                                       │
│                                                                         │
│  Azure Portal Dashboards                                               │
│  ├── Built-in to Azure Portal                                         │
│  ├── Pin metrics, logs, resources                                     │
│  ├── Share with team                                                  │
│  └── JSON export/import                                               │
│                                                                         │
│  Azure Workbooks                                                       │
│  ├── Interactive reports                                              │
│  ├── Combine metrics + logs                                           │
│  ├── Parameters and filters                                           │
│  └── Rich visualizations                                              │
│                                                                         │
│  Grafana (Azure Managed)                                               │
│  ├── Full Grafana experience                                          │
│  ├── Native Azure Monitor data source                                 │
│  ├── Advanced visualizations                                          │
│  └── Community dashboards                                             │
│                                                                         │
│  Power BI                                                              │
│  ├── Export logs/metrics to Power BI                                  │
│  ├── Business-focused dashboards                                      │
│  └── Integration with other data                                      │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Dashboard JSON Example

```json
{
  "properties": {
    "lenses": [
      {
        "parts": [
          {
            "position": {"x": 0, "y": 0, "colSpan": 6, "rowSpan": 4},
            "metadata": {
              "type": "Extension/HubsExtension/PartType/MonitorChartPart",
              "settings": {
                "chartSettings": {
                  "title": "Event Hub Throughput",
                  "metrics": [
                    {
                      "resourceId": "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.EventHub/namespaces/{ns}",
                      "name": "IncomingMessages",
                      "aggregationType": "Total"
                    },
                    {
                      "resourceId": "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.EventHub/namespaces/{ns}",
                      "name": "OutgoingMessages",
                      "aggregationType": "Total"
                    }
                  ]
                }
              }
            }
          }
        ]
      }
    ]
  }
}
```

---

## ⚖️ Autoscale

### Autoscale Configuration

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE AUTOSCALE                                       │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  SUPPORTED RESOURCES:                                                   │
│  ────────────────────                                                   │
│  ├── Virtual Machine Scale Sets                                        │
│  ├── App Service                                                       │
│  ├── Cloud Services                                                    │
│  ├── Azure Kubernetes Service (KEDA)                                   │
│  └── Container Apps (KEDA)                                             │
│                                                                         │
│  SCALE TRIGGERS:                                                        │
│  ───────────────                                                        │
│                                                                         │
│  Metric-based                                                          │
│  ├── Platform metrics (CPU, Memory, etc.)                             │
│  ├── Custom metrics                                                   │
│  └── Storage queue length                                             │
│                                                                         │
│  Schedule-based                                                        │
│  ├── Time of day                                                      │
│  ├── Day of week                                                      │
│  └── Specific dates                                                   │
│                                                                         │
│  SCALE RULES:                                                           │
│  ────────────                                                           │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                                                                  │   │
│  │   IF (avg CPU > 70% for 10 min) THEN scale out by 2            │   │
│  │   IF (avg CPU < 30% for 10 min) THEN scale in by 1             │   │
│  │                                                                  │   │
│  │   Cool-down: Wait 5 minutes between scale actions               │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  BEST PRACTICES:                                                        │
│  ───────────────                                                        │
│  ├── Scale out quickly, scale in slowly                              │
│  ├── Use appropriate cool-down periods                               │
│  ├── Set min/max instance counts                                     │
│  └── Combine metric and schedule triggers                            │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Autoscale CLI

```bash
# Create autoscale setting
az monitor autoscale create \
    --resource-group rg-app \
    --resource "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Web/serverFarms/{plan}" \
    --resource-type "Microsoft.Web/serverFarms" \
    --name "autoscale-appsvc" \
    --min-count 2 \
    --max-count 10 \
    --count 2

# Add scale-out rule
az monitor autoscale rule create \
    --resource-group rg-app \
    --autoscale-name "autoscale-appsvc" \
    --condition "CpuPercentage > 70 avg 10m" \
    --scale out 2

# Add scale-in rule
az monitor autoscale rule create \
    --resource-group rg-app \
    --autoscale-name "autoscale-appsvc" \
    --condition "CpuPercentage < 30 avg 10m" \
    --scale in 1

# Add scheduled scale
az monitor autoscale profile create \
    --resource-group rg-app \
    --autoscale-name "autoscale-appsvc" \
    --name "weekday-scale" \
    --min-count 4 \
    --max-count 10 \
    --count 4 \
    --recurrence-days "Monday" "Tuesday" "Wednesday" "Thursday" "Friday" \
    --start "08:00" \
    --end "18:00" \
    --timezone "Central European Standard Time"
```

---

## 🔬 Monitoring Big Data

### Big Data Monitoring Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    BIG DATA MONITORING ARCHITECTURE                      │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  DATA PIPELINE                                                          │
│  ─────────────                                                          │
│                                                                         │
│  ┌──────────┐   ┌──────────┐   ┌──────────┐   ┌──────────┐            │
│  │  Event   │──▶│Databricks│──▶│  Synapse │──▶│ Power BI │            │
│  │   Hubs   │   │          │   │          │   │          │            │
│  └────┬─────┘   └────┬─────┘   └────┬─────┘   └────┬─────┘            │
│       │              │              │              │                   │
│       │ Diagnostics  │ Logs/Metrics │ Diagnostics  │ Usage             │
│       ▼              ▼              ▼              ▼                   │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                    LOG ANALYTICS WORKSPACE                       │   │
│  │                                                                  │   │
│  │   ┌───────────────┐  ┌───────────────┐  ┌───────────────┐      │   │
│  │   │ Event Hub     │  │ Databricks    │  │ Synapse       │      │   │
│  │   │ Diagnostics   │  │ Spark Logs    │  │ Diagnostics   │      │   │
│  │   └───────────────┘  └───────────────┘  └───────────────┘      │   │
│  │                                                                  │   │
│  │   ┌───────────────┐  ┌───────────────┐  ┌───────────────┐      │   │
│  │   │ Data Factory  │  │ Storage       │  │ Custom App    │      │   │
│  │   │ Diagnostics   │  │ Diagnostics   │  │ Logs          │      │   │
│  │   └───────────────┘  └───────────────┘  └───────────────┘      │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                              │                                         │
│              ┌───────────────┼───────────────┐                        │
│              │               │               │                        │
│              ▼               ▼               ▼                        │
│         ┌────────┐     ┌────────┐     ┌────────┐                     │
│         │ Alerts │     │Dashboard│     │Workbooks│                    │
│         └────────┘     └────────┘     └────────┘                     │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Key Queries for Big Data Services

```kusto
// Event Hubs - Throughput and Errors
AzureDiagnostics
| where ResourceProvider == "MICROSOFT.EVENTHUB"
| where Category == "OperationalLogs"
| summarize 
    IncomingMessages = sumif(count_, OperationName == "Send"),
    Errors = countif(isnotempty(error_s))
  by bin(TimeGenerated, 5m)
| render timechart

// Data Factory - Pipeline Runs
ADFPipelineRun
| where TimeGenerated > ago(24h)
| summarize 
    Succeeded = countif(Status == "Succeeded"),
    Failed = countif(Status == "Failed"),
    InProgress = countif(Status == "InProgress")
  by bin(TimeGenerated, 1h), PipelineName
| render timechart

// Synapse - Query Performance
SynapseSqlPoolExecRequests
| where TimeGenerated > ago(1h)
| summarize 
    AvgDuration = avg(TotalElapsedTimeMs),
    MaxDuration = max(TotalElapsedTimeMs),
    QueryCount = count()
  by bin(TimeGenerated, 5m)
| render timechart

// Databricks - Job Runs
DatabricksJobs
| where TimeGenerated > ago(24h)
| summarize 
    Runs = count(),
    AvgDuration = avg(RunDuration)
  by JobName, Status
| order by Runs desc

// Storage - Transaction Latency
StorageBlobLogs
| where TimeGenerated > ago(1h)
| where OperationName in ("GetBlob", "PutBlob")
| summarize 
    AvgLatencyMs = avg(DurationMs),
    P95Latency = percentile(DurationMs, 95)
  by bin(TimeGenerated, 5m), OperationName
| render timechart
```

---

## 📑 Azure Workbooks

### Workbook Structure

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE WORKBOOKS                                       │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  WORKBOOK = Interactive, shareable reports                             │
│                                                                         │
│  COMPONENTS:                                                            │
│  ───────────                                                            │
│  ├── Text: Markdown for documentation                                  │
│  ├── Parameters: Dropdowns, time pickers, filters                     │
│  ├── Queries: KQL against Log Analytics or Metrics                    │
│  ├── Visualizations: Charts, grids, tiles, maps                       │
│  └── Links: Navigation between workbooks                              │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │  ┌─────────────────────────────────────────────────────────┐    │   │
│  │  │  PARAMETER: Time Range                                   │    │   │
│  │  │  [Last 24 hours ▼]                                      │    │   │
│  │  └─────────────────────────────────────────────────────────┘    │   │
│  │                                                                  │   │
│  │  ┌─────────────────────────────────────────────────────────┐    │   │
│  │  │  CHART: Pipeline Success Rate                           │    │   │
│  │  │  ████████████████░░░░░░░░░░░░░░░░░░░░░░░░░░░            │    │   │
│  │  │  Success: 85%    Failed: 15%                            │    │   │
│  │  └─────────────────────────────────────────────────────────┘    │   │
│  │                                                                  │   │
│  │  ┌─────────────────────────────────────────────────────────┐    │   │
│  │  │  GRID: Recent Failures                                  │    │   │
│  │  │  ┌──────────┬──────────┬──────────┬──────────────────┐ │    │   │
│  │  │  │ Pipeline │ Time     │ Error    │ Details          │ │    │   │
│  │  │  ├──────────┼──────────┼──────────┼──────────────────┤ │    │   │
│  │  │  │ ETL-Main │ 10:30    │ Timeout  │ [Link]          │ │    │   │
│  │  │  └──────────┴──────────┴──────────┴──────────────────┘ │    │   │
│  │  └─────────────────────────────────────────────────────────┘    │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Workbook Query Example

```json
// Workbook step - KQL Query
{
  "type": "query",
  "queryType": 0,
  "resourceType": "microsoft.operationalinsights/workspaces",
  "query": "
    ADFPipelineRun
    | where TimeGenerated > {TimeRange}
    | summarize 
        Succeeded = countif(Status == 'Succeeded'),
        Failed = countif(Status == 'Failed')
      by bin(TimeGenerated, 1h)
    | extend SuccessRate = Succeeded * 100.0 / (Succeeded + Failed)
  ",
  "visualization": "linechart",
  "title": "Pipeline Success Rate"
}
```

---

## 🎬 Action Groups

### Action Group Configuration

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    ACTION GROUPS                                         │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ACTION GROUP = Define what happens when alert fires                   │
│                                                                         │
│  NOTIFICATION TYPES:                                                    │
│  ───────────────────                                                    │
│  ├── Email/SMS/Voice: Direct notifications                            │
│  ├── Azure App Push: Mobile notifications                             │
│  └── Email Azure Resource Manager Role: Role-based                    │
│                                                                         │
│  ACTION TYPES:                                                          │
│  ─────────────                                                          │
│  ├── Automation Runbook: Run PowerShell/Python                        │
│  ├── Azure Function: Trigger serverless function                      │
│  ├── Logic App: Complex workflow                                      │
│  ├── Webhook: POST to external URL                                    │
│  ├── ITSM: ServiceNow, etc.                                          │
│  ├── Event Hub: Stream alerts                                         │
│  └── Secure Webhook: With AAD auth                                    │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Create Action Group

```bash
# Create action group
az monitor action-group create \
    --name "DataPlatform-Alerts" \
    --resource-group rg-monitoring \
    --short-name "DataAlerts" \
    --email-receiver name="DataTeam" email="data-team@company.com" \
    --sms-receiver name="OnCall" country-code="1" phone-number="5551234567" \
    --webhook-receiver name="Slack" uri="https://hooks.slack.com/services/xxx"

# With Azure Function action
az monitor action-group create \
    --name "Auto-Remediation" \
    --resource-group rg-monitoring \
    --action azurefunction \
        "RestartPipeline" \
        "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Web/sites/{func}/functions/RestartPipeline" \
        "https://{func}.azurewebsites.net/api/RestartPipeline"
```

---

## ✅ Bonnes Pratiques

### Monitoring Best Practices

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE MONITOR BEST PRACTICES                          │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  DATA COLLECTION                                                        │
│  ───────────────                                                        │
│  ✅ Enable diagnostics for all critical resources                     │
│  ✅ Use single Log Analytics workspace per environment                │
│  ✅ Set appropriate retention periods                                 │
│  ✅ Use Data Collection Rules for consistency                        │
│  ❌ Don't collect unnecessary data (cost)                            │
│                                                                         │
│  ALERTING                                                               │
│  ────────                                                               │
│  ✅ Alert on symptoms, not causes                                     │
│  ✅ Set appropriate thresholds (avoid noise)                         │
│  ✅ Use dynamic thresholds for variable patterns                     │
│  ✅ Group related alerts                                              │
│  ✅ Define clear escalation paths                                     │
│  ❌ Don't create too many alerts (alert fatigue)                     │
│                                                                         │
│  VISUALIZATION                                                          │
│  ─────────────                                                          │
│  ✅ Create role-specific dashboards                                   │
│  ✅ Use Workbooks for interactive analysis                           │
│  ✅ Include SLI/SLO metrics                                          │
│  ✅ Show trends, not just current state                              │
│                                                                         │
│  COST MANAGEMENT                                                        │
│  ───────────────                                                        │
│  ✅ Set data caps on Log Analytics                                    │
│  ✅ Use Basic logs for verbose data                                   │
│  ✅ Archive old logs to storage                                       │
│  ✅ Exclude non-critical log categories                               │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📝 Checklist Entretien

```
┌─────────────────────────────────────────────────────────────────────────┐
│                 CHECKLIST ENTRETIEN AZURE MONITOR                        │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  CONCEPTS:                                                               │
│  □ Qu'est-ce qu'Azure Monitor ?                                         │
│    → Plateforme unifiée: Metrics + Logs + Alerts + Insights            │
│  □ Metrics vs Logs ?                                                    │
│    → Metrics: time-series, real-time, 93 days                          │
│    → Logs: structured, KQL queries, configurable retention             │
│                                                                          │
│  COMPOSANTS:                                                             │
│  □ Log Analytics ?                                                      │
│    → Workspace for log storage and KQL queries                         │
│  □ Application Insights ?                                               │
│    → APM for applications (requests, dependencies, exceptions)         │
│  □ Action Groups ?                                                      │
│    → Define notifications and actions for alerts                       │
│                                                                          │
│  ALERTES:                                                                │
│  □ Types d'alertes ?                                                    │
│    → Metric alerts, Log alerts, Activity log alerts                   │
│  □ Dynamic thresholds ?                                                 │
│    → ML-based anomaly detection, adapts to patterns                   │
│                                                                          │
│  DATA COLLECTION:                                                        │
│  □ Comment collecter les logs ?                                         │
│    → Diagnostic settings, Azure Monitor Agent, SDKs                   │
│  □ Data Collection Rules ?                                              │
│    → Define what data to collect and where to send                    │
│                                                                          │
│  BIG DATA:                                                               │
│  □ Monitoring Event Hubs ?                                              │
│    → IncomingMessages, ThrottledRequests, CaptureBacklog              │
│  □ Monitoring Data Factory ?                                            │
│    → PipelineRuns, ActivityRuns, IntegrationRuntimeCPU                │
│  □ Monitoring Databricks ?                                              │
│    → Spark logs to Log Analytics, custom metrics                      │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Ressources

| Ressource | Lien |
|-----------|------|
| Azure Monitor Documentation | [docs.microsoft.com/azure/azure-monitor](https://docs.microsoft.com/azure/azure-monitor/) |
| KQL Reference | [docs.microsoft.com/azure/data-explorer/kusto/query](https://docs.microsoft.com/azure/data-explorer/kusto/query/) |
| Workbook Templates | [github.com/microsoft/Application-Insights-Workbooks](https://github.com/microsoft/Application-Insights-Workbooks) |
| Pricing | [azure.microsoft.com/pricing/details/monitor](https://azure.microsoft.com/pricing/details/monitor/) |

---

<div align="center">

**Azure Monitor = Collect + Analyze + Visualize + Act = Full Observability 📊**

</div>