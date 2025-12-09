# 🔬 Application Insights - Guide Complet

> **Application Performance Monitoring (APM) pour Azure**

[![Azure](https://img.shields.io/badge/Azure-Application%20Insights-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/services/monitor/)

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Architecture](#-architecture)
- [Instrumentation](#-instrumentation)
- [Télémétrie](#-télémétrie)
- [Distributed Tracing](#-distributed-tracing)
- [Smart Detection](#-smart-detection)
- [Application Map](#-application-map)
- [Live Metrics](#-live-metrics)
- [Availability Tests](#-availability-tests)
- [Requêtes KQL](#-requêtes-kql)
- [Intégration Big Data](#-intégration-big-data)
- [Bonnes Pratiques](#-bonnes-pratiques)
- [Checklist Entretien](#-checklist-entretien)

---

## 🎯 Vue d'ensemble

### Qu'est-ce qu'Application Insights ?

**Application Insights** est le service d'**Application Performance Monitoring (APM)** d'Azure. Il collecte automatiquement la télémétrie de vos applications et fournit des insights sur les performances, les erreurs et l'utilisation.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    APPLICATION INSIGHTS OVERVIEW                         │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  APPLICATION INSIGHTS = APM + Distributed Tracing + Analytics          │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                                                                    │  │
│  │   YOUR APPLICATION          APPLICATION INSIGHTS                  │  │
│  │   ────────────────          ────────────────────                  │  │
│  │                                                                    │  │
│  │   ┌──────────────┐         ┌─────────────────────┐               │  │
│  │   │   Web App    │────────▶│                     │               │  │
│  │   │   (SDK)      │         │   ┌─────────────┐   │               │  │
│  │   └──────────────┘         │   │  Requests   │   │               │  │
│  │                            │   │  Dependencies│   │               │  │
│  │   ┌──────────────┐         │   │  Exceptions │   │               │  │
│  │   │   API        │────────▶│   │  Traces     │   │               │  │
│  │   │   (SDK)      │         │   │  Metrics    │   │               │  │
│  │   └──────────────┘         │   │  Events     │   │               │  │
│  │                            │   └─────────────┘   │               │  │
│  │   ┌──────────────┐         │                     │               │  │
│  │   │  Function    │────────▶│   ┌─────────────┐   │               │  │
│  │   │  (Auto)      │         │   │  Analytics  │   │               │  │
│  │   └──────────────┘         │   │  Alerts     │   │               │  │
│  │                            │   │  Dashboards │   │               │  │
│  │   ┌──────────────┐         │   │  Smart Det. │   │               │  │
│  │   │  Browser     │────────▶│   └─────────────┘   │               │  │
│  │   │  (JS SDK)    │         │                     │               │  │
│  │   └──────────────┘         └─────────────────────┘               │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  KEY CAPABILITIES:                                                      │
│  ├── Request monitoring (HTTP, dependencies)                          │
│  ├── Exception tracking                                               │
│  ├── Distributed tracing (end-to-end)                                │
│  ├── Performance profiling                                            │
│  ├── User analytics                                                   │
│  ├── Availability monitoring                                          │
│  └── Smart detection (anomalies)                                     │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Application Insights vs Log Analytics

| Aspect | Application Insights | Log Analytics |
|--------|---------------------|---------------|
| **Focus** | Application telemetry | Infrastructure logs |
| **Data** | Requests, dependencies, traces | Any structured logs |
| **Auto-collection** | Yes (with SDK) | Via agents/diagnostics |
| **Smart Detection** | Yes | No |
| **Application Map** | Yes | No |
| **Live Metrics** | Yes | No |
| **Storage** | Workspace-based | Native |

---

## 🏗️ Architecture

### Workspace-Based Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    APPLICATION INSIGHTS ARCHITECTURE                     │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  MODERN ARCHITECTURE (Workspace-based)                                 │
│  ─────────────────────────────────────                                 │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                                                                    │  │
│  │   APPLICATION          APP INSIGHTS         LOG ANALYTICS         │  │
│  │                        RESOURCE             WORKSPACE             │  │
│  │   ┌──────────┐        ┌──────────┐        ┌──────────────────┐   │  │
│  │   │          │        │          │        │                   │   │  │
│  │   │   Your   │───────▶│  Config  │───────▶│  AppRequests     │   │  │
│  │   │   App    │        │  Keys    │        │  AppDependencies │   │  │
│  │   │          │        │  Settings│        │  AppExceptions   │   │  │
│  │   │          │        │          │        │  AppTraces       │   │  │
│  │   └──────────┘        └──────────┘        │  AppMetrics      │   │  │
│  │                              │             │  AppPageViews    │   │  │
│  │                              │             │  AppEvents       │   │  │
│  │                              ▼             │                   │   │  │
│  │                       ┌──────────┐        │  + Other logs    │   │  │
│  │                       │ Features │        │    from infra    │   │  │
│  │                       │──────────│        │                   │   │  │
│  │                       │ App Map  │        └──────────────────┘   │  │
│  │                       │ Live     │               │               │  │
│  │                       │ Smart    │               ▼               │  │
│  │                       │ Avail.   │        ┌──────────────────┐   │  │
│  │                       └──────────┘        │   KQL Queries    │   │  │
│  │                                           │   Alerts         │   │  │
│  │                                           │   Dashboards     │   │  │
│  │                                           └──────────────────┘   │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  BENEFITS:                                                              │
│  ├── Single query across apps and infrastructure                      │
│  ├── Unified retention and access control                             │
│  ├── Cross-resource correlation                                       │
│  └── Cost optimization (single workspace)                             │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Create Application Insights

```bash
# Create workspace-based Application Insights
az monitor app-insights component create \
    --app "ai-myapp-prod" \
    --location westeurope \
    --resource-group rg-monitoring \
    --workspace "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.OperationalInsights/workspaces/{workspace}" \
    --application-type web

# Get instrumentation key and connection string
az monitor app-insights component show \
    --app "ai-myapp-prod" \
    --resource-group rg-monitoring \
    --query "{InstrumentationKey:instrumentationKey, ConnectionString:connectionString}"
```

---

## 🔧 Instrumentation

### SDK Installation

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    INSTRUMENTATION OPTIONS                               │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  AUTO-INSTRUMENTATION (Recommended for supported platforms)            │
│  ──────────────────────────────────────────────────────────            │
│  ├── Azure App Service: Enable in portal (no code change)             │
│  ├── Azure Functions: Built-in integration                            │
│  ├── Azure VMs: Application Insights Agent                            │
│  ├── AKS: Auto-instrumentation via annotations                        │
│  └── Supported: .NET, Java, Node.js, Python                           │
│                                                                         │
│  SDK INSTRUMENTATION (More control)                                    │
│  ──────────────────────────────────                                    │
│  ├── Add SDK package to application                                   │
│  ├── Configure connection string                                       │
│  ├── Custom telemetry support                                         │
│  └── All languages supported                                          │
│                                                                         │
│  OPENCENSUS/OPENTELEMETRY                                              │
│  ────────────────────────                                              │
│  ├── Vendor-neutral instrumentation                                   │
│  ├── OpenTelemetry SDK + Azure exporter                              │
│  └── Future direction for observability                               │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Python SDK Setup

```python
# Install: pip install opencensus-ext-azure

from opencensus.ext.azure.log_exporter import AzureLogHandler
from opencensus.ext.azure.trace_exporter import AzureExporter
from opencensus.ext.azure import metrics_exporter
from opencensus.trace.samplers import ProbabilitySampler
from opencensus.trace.tracer import Tracer
import logging

# Connection string from environment
CONNECTION_STRING = "InstrumentationKey=xxx;IngestionEndpoint=https://..."

# Configure logging
logger = logging.getLogger(__name__)
logger.addHandler(AzureLogHandler(connection_string=CONNECTION_STRING))
logger.setLevel(logging.INFO)

# Configure tracing
tracer = Tracer(
    exporter=AzureExporter(connection_string=CONNECTION_STRING),
    sampler=ProbabilitySampler(1.0)
)

# Configure metrics
exporter = metrics_exporter.new_metrics_exporter(
    connection_string=CONNECTION_STRING
)

# Usage
def process_data(data):
    with tracer.span(name="process_data") as span:
        span.add_attribute("data_size", len(data))
        
        logger.info("Processing data", extra={
            'custom_dimensions': {
                'data_size': len(data),
                'data_type': type(data).__name__
            }
        })
        
        # Your logic here
        result = transform(data)
        
        return result
```

### .NET Setup

```csharp
// Install: dotnet add package Microsoft.ApplicationInsights.AspNetCore

// Program.cs (.NET 6+)
var builder = WebApplication.CreateBuilder(args);

// Add Application Insights
builder.Services.AddApplicationInsightsTelemetry(
    builder.Configuration["ApplicationInsights:ConnectionString"]
);

// Custom telemetry
public class MyService
{
    private readonly TelemetryClient _telemetry;
    
    public MyService(TelemetryClient telemetry)
    {
        _telemetry = telemetry;
    }
    
    public void ProcessOrder(Order order)
    {
        // Track custom event
        _telemetry.TrackEvent("OrderProcessed", new Dictionary<string, string>
        {
            { "OrderId", order.Id.ToString() },
            { "CustomerId", order.CustomerId }
        }, new Dictionary<string, double>
        {
            { "OrderTotal", (double)order.Total }
        });
        
        // Track custom metric
        _telemetry.GetMetric("OrdersProcessed").TrackValue(1);
        
        // Track dependency manually
        using (_telemetry.StartOperation<DependencyTelemetry>("PaymentGateway"))
        {
            // Call external service
        }
    }
}
```

### JavaScript SDK (Browser)

```html
<!-- Add to <head> -->
<script type="text/javascript">
!function(T,l,y){/* Application Insights snippet */}(window,document,{
    connectionString: "InstrumentationKey=xxx;IngestionEndpoint=https://...",
    enableAutoRouteTracking: true,
    enableCorsCorrelation: true
});
</script>
```

```javascript
// Track custom events
appInsights.trackEvent({
    name: "ButtonClicked",
    properties: {
        buttonId: "submit-order",
        page: window.location.pathname
    }
});

// Track page view with custom data
appInsights.trackPageView({
    name: "ProductPage",
    properties: {
        productId: "12345",
        category: "Electronics"
    }
});

// Track exception
try {
    // Code that might fail
} catch (error) {
    appInsights.trackException({ exception: error });
}
```

---

## 📊 Télémétrie

### Telemetry Types

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    TELEMETRY TYPES                                       │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  REQUESTS (AppRequests)                                                │
│  ──────────────────────                                                │
│  ├── Incoming HTTP requests                                           │
│  ├── Duration, response code, success                                 │
│  ├── URL, method, client IP                                          │
│  └── Automatically correlated with dependencies                       │
│                                                                         │
│  DEPENDENCIES (AppDependencies)                                        │
│  ──────────────────────────────                                        │
│  ├── Outbound calls (HTTP, SQL, Redis, etc.)                         │
│  ├── Duration, success, target                                        │
│  ├── Auto-detected for common frameworks                             │
│  └── Manual tracking for custom dependencies                          │
│                                                                         │
│  EXCEPTIONS (AppExceptions)                                            │
│  ──────────────────────────                                            │
│  ├── Unhandled exceptions                                             │
│  ├── Stack trace, exception type                                      │
│  ├── Handled exceptions (manual)                                      │
│  └── Problem ID for grouping                                         │
│                                                                         │
│  TRACES (AppTraces)                                                    │
│  ──────────────────                                                    │
│  ├── Log messages (ILogger, etc.)                                    │
│  ├── Severity level                                                   │
│  ├── Custom properties                                                │
│  └── Correlated with requests                                         │
│                                                                         │
│  CUSTOM EVENTS (AppEvents)                                             │
│  ─────────────────────────                                             │
│  ├── Business events                                                  │
│  ├── User actions                                                     │
│  ├── Custom properties and metrics                                   │
│  └── Funnels and cohorts analysis                                    │
│                                                                         │
│  PAGE VIEWS (AppPageViews)                                             │
│  ─────────────────────────                                             │
│  ├── Browser page loads                                               │
│  ├── Load time, URL                                                   │
│  └── User sessions                                                    │
│                                                                         │
│  METRICS (AppMetrics)                                                  │
│  ────────────────────                                                  │
│  ├── Pre-aggregated measurements                                      │
│  ├── Custom metrics                                                   │
│  └── Performance counters                                             │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Custom Telemetry

```python
# Python - Custom telemetry
from opencensus.ext.azure import metrics_exporter
from opencensus.stats import aggregation as aggregation_module
from opencensus.stats import measure as measure_module
from opencensus.stats import stats as stats_module
from opencensus.stats import view as view_module

# Custom metric
orders_processed = measure_module.MeasureInt(
    "orders_processed",
    "Number of orders processed",
    "orders"
)

orders_view = view_module.View(
    "orders_processed_view",
    "Orders processed",
    [],
    orders_processed,
    aggregation_module.CountAggregation()
)

stats_module.stats.view_manager.register_view(orders_view)

# Record metric
mmap = stats_module.stats.stats_recorder.new_measurement_map()
mmap.measure_int_put(orders_processed, 1)
mmap.record()

# Custom event with properties
logger.info("OrderProcessed", extra={
    'custom_dimensions': {
        'orderId': order_id,
        'customerId': customer_id,
        'amount': order_amount,
        'region': customer_region
    }
})
```

---

## 🔗 Distributed Tracing

### End-to-End Correlation

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    DISTRIBUTED TRACING                                   │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  CORRELATION CONTEXT                                                   │
│  ───────────────────                                                   │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                                                                  │   │
│  │   Client Request                                                │   │
│  │   operation_Id: abc123                                          │   │
│  │   │                                                             │   │
│  │   ▼                                                             │   │
│  │   ┌──────────────────┐                                          │   │
│  │   │   Web API        │  id: abc123-001                         │   │
│  │   │   (Request)      │  parent_id: abc123                      │   │
│  │   └────────┬─────────┘                                          │   │
│  │            │                                                     │   │
│  │   ┌────────┴────────┐                                           │   │
│  │   │                 │                                           │   │
│  │   ▼                 ▼                                           │   │
│  │   ┌──────────┐     ┌──────────┐                                │   │
│  │   │  SQL DB  │     │ Redis    │  id: abc123-002, abc123-003   │   │
│  │   │  (Dep)   │     │ (Dep)    │  parent_id: abc123-001        │   │
│  │   └──────────┘     └────┬─────┘                                │   │
│  │                         │                                       │   │
│  │                         ▼                                       │   │
│  │                    ┌──────────┐                                │   │
│  │                    │  Queue   │  id: abc123-004               │   │
│  │                    │ Message  │  parent_id: abc123-003        │   │
│  │                    └────┬─────┘                                │   │
│  │                         │                                       │   │
│  │                         ▼                                       │   │
│  │                    ┌──────────┐                                │   │
│  │                    │ Function │  id: abc123-005               │   │
│  │                    │(Request) │  operation_Id: abc123         │   │
│  │                    └──────────┘                                │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  All telemetry with same operation_Id is correlated!                  │
│                                                                         │
│  HEADERS (W3C Trace Context):                                          │
│  ├── traceparent: 00-abc123...-001-01                                │
│  └── tracestate: (vendor-specific)                                    │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Query Distributed Trace

```kusto
// Find all telemetry for an operation
let operationId = "abc123";

union AppRequests, AppDependencies, AppExceptions, AppTraces
| where operation_Id == operationId
| project 
    TimeGenerated,
    Type = $table,
    Name = coalesce(Name, OperationName, ProblemId),
    Duration = DurationMs,
    Success = coalesce(Success, true),
    Message
| order by TimeGenerated asc

// End-to-end transaction view
AppRequests
| where TimeGenerated > ago(1h)
| where Success == false
| project operation_Id, Name, DurationMs, ResultCode
| join kind=inner (
    AppDependencies
    | where Success == false
    | project operation_Id, DependencyName = Name, DependencyDuration = DurationMs
) on operation_Id
| join kind=leftouter (
    AppExceptions
    | project operation_Id, ExceptionType = Type, ExceptionMessage = OuterMessage
) on operation_Id
```

---

## 🧠 Smart Detection

### Automatic Anomaly Detection

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    SMART DETECTION                                       │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  SMART DETECTION = ML-based anomaly detection                          │
│                                                                         │
│  DETECTION TYPES:                                                       │
│  ────────────────                                                       │
│                                                                         │
│  Failure Anomalies                                                     │
│  ├── Unusual rise in failed request rate                              │
│  ├── Unusual rise in exception rate                                   │
│  └── Compared to normal patterns                                      │
│                                                                         │
│  Performance Anomalies                                                 │
│  ├── Response time degradation                                        │
│  ├── Dependency duration degradation                                  │
│  └── Slow page load times                                            │
│                                                                         │
│  Memory Leak Detection                                                 │
│  ├── Memory consumption patterns                                      │
│  └── .NET applications                                                │
│                                                                         │
│  Trace Severity Anomalies                                             │
│  ├── Unusual ratio of error/warning traces                           │
│  └── Compared to baseline                                             │
│                                                                         │
│  Security Detection                                                    │
│  ├── Unusual geographic access                                        │
│  └── Suspicious patterns                                              │
│                                                                         │
│  CONFIGURATION:                                                         │
│  ──────────────                                                         │
│  ├── Enabled by default                                               │
│  ├── Configurable sensitivity                                         │
│  ├── Email notifications                                              │
│  └── Webhook integration                                              │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🗺️ Application Map

### Visualize Dependencies

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    APPLICATION MAP                                       │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  APPLICATION MAP = Visual representation of app topology               │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                                                                  │   │
│  │         ┌──────────┐                                            │   │
│  │         │  Users   │                                            │   │
│  │         │  (1.2K)  │                                            │   │
│  │         └────┬─────┘                                            │   │
│  │              │                                                   │   │
│  │              ▼                                                   │   │
│  │         ┌──────────┐     ┌──────────┐     ┌──────────┐        │   │
│  │         │  Web     │────▶│  API     │────▶│  SQL DB  │        │   │
│  │         │  App     │     │  Service │     │          │        │   │
│  │         │          │     │          │     │  50ms    │        │   │
│  │         │  99.5%   │     │  98.2%   │     │  99.9%   │        │   │
│  │         └──────────┘     └────┬─────┘     └──────────┘        │   │
│  │                               │                                 │   │
│  │              ┌────────────────┴────────────────┐               │   │
│  │              │                                 │               │   │
│  │              ▼                                 ▼               │   │
│  │         ┌──────────┐                     ┌──────────┐        │   │
│  │         │  Redis   │                     │  Event   │        │   │
│  │         │  Cache   │                     │  Hubs    │        │   │
│  │         │          │                     │          │        │   │
│  │         │  99.9%   │                     │  100%    │        │   │
│  │         └──────────┘                     └────┬─────┘        │   │
│  │                                               │               │   │
│  │                                               ▼               │   │
│  │                                          ┌──────────┐        │   │
│  │                                          │ Function │        │   │
│  │                                          │          │        │   │
│  │                                          │  97.5%   │        │   │
│  │                                          └──────────┘        │   │
│  │                                                                │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  INSIGHTS:                                                              │
│  ├── Call count between components                                    │
│  ├── Average response time                                            │
│  ├── Success rate (color-coded)                                       │
│  ├── Drill-down to failures                                           │
│  └── Cross-subscription visibility                                    │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## ⚡ Live Metrics

### Real-Time Monitoring

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    LIVE METRICS STREAM                                   │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  LIVE METRICS = Real-time dashboard with ~1 second latency            │
│                                                                         │
│  METRICS DISPLAYED:                                                     │
│  ──────────────────                                                     │
│  ├── Incoming requests rate                                           │
│  ├── Outgoing requests rate (dependencies)                            │
│  ├── Request duration (distribution)                                  │
│  ├── Failure rate                                                     │
│  ├── CPU usage                                                        │
│  ├── Memory usage                                                     │
│  └── Server count                                                     │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │  Incoming Requests: 1,234/sec   Failed: 2/sec (0.16%)          │   │
│  │  ████████████████████████████████████░░░░░░░░░░░░░░░░░░        │   │
│  │                                                                  │   │
│  │  Response Time Distribution:                                    │   │
│  │  <100ms: 85%  <500ms: 12%  <1s: 2%  >1s: 1%                   │   │
│  │                                                                  │   │
│  │  Sample Telemetry (Live):                                       │   │
│  │  ├── 12:34:56 GET /api/orders 200 45ms                        │   │
│  │  ├── 12:34:56 POST /api/orders 201 123ms                      │   │
│  │  ├── 12:34:57 GET /api/products 500 ← Exception               │   │
│  │  └── 12:34:57 GET /api/orders/123 200 32ms                    │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  USE CASES:                                                             │
│  ├── Deployment monitoring                                            │
│  ├── Incident investigation                                           │
│  ├── Load test observation                                            │
│  └── Demo and presentations                                           │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🧪 Availability Tests

### Configure Availability Monitoring

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AVAILABILITY TESTS                                    │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  TEST TYPES:                                                            │
│  ───────────                                                            │
│                                                                         │
│  URL Ping Test (Standard)                                              │
│  ├── Simple HTTP request                                              │
│  ├── Check response code                                              │
│  ├── Check response content                                           │
│  └── Multiple locations                                               │
│                                                                         │
│  Multi-step Web Test                                                   │
│  ├── Sequence of requests                                             │
│  ├── Form submissions                                                 │
│  ├── Authentication flows                                             │
│  └── Visual Studio Web Test file                                      │
│                                                                         │
│  Custom TrackAvailability                                              │
│  ├── Run from anywhere (Azure Functions, etc.)                       │
│  ├── Custom logic                                                     │
│  └── Report results to App Insights                                   │
│                                                                         │
│  CONFIGURATION:                                                         │
│  ──────────────                                                         │
│  ├── Test frequency: 5, 10, 15 minutes                               │
│  ├── Test locations: 5+ Azure regions                                │
│  ├── Success criteria: HTTP code, content match, SSL validity        │
│  └── Alerts: On X failures from Y locations                          │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Create Availability Test

```bash
# Create URL ping test
az monitor app-insights web-test create \
    --resource-group rg-monitoring \
    --name "api-health-check" \
    --defined-web-test-name "API Health Check" \
    --location westeurope \
    --tags "hidden-link:/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Insights/components/{ai}" \
    --web-test "
        <WebTest Name='API Health Check' Enabled='True' Timeout='120' xmlns='http://microsoft.com/schemas/VisualStudio/TeamTest/2010'>
            <Items>
                <Request Method='GET' Version='1.1' Url='https://myapi.azurewebsites.net/health' />
            </Items>
        </WebTest>
    " \
    --kind "ping" \
    --frequency 300 \
    --retry-enabled true \
    --locations "us-tx-sn1-azr" "emea-nl-ams-azr" "apac-sg-sin-azr"
```

### Custom Availability Test (Azure Function)

```python
# Azure Function - Custom availability test
import azure.functions as func
from opencensus.ext.azure import metrics_exporter
from datetime import datetime
import requests
import time

def main(timer: func.TimerRequest) -> None:
    test_name = "Custom API Test"
    test_location = "Azure Function"
    
    start_time = time.time()
    success = False
    message = ""
    
    try:
        # Your custom test logic
        response = requests.get(
            "https://myapi.azurewebsites.net/api/complex-endpoint",
            timeout=30
        )
        
        if response.status_code == 200:
            data = response.json()
            if data.get("status") == "healthy":
                success = True
                message = "All checks passed"
            else:
                message = f"Unhealthy status: {data.get('status')}"
        else:
            message = f"HTTP {response.status_code}"
            
    except Exception as e:
        message = str(e)
    
    duration = (time.time() - start_time) * 1000  # milliseconds
    
    # Track availability
    from opencensus.ext.azure.trace_exporter import AzureExporter
    from opencensus.trace.tracer import Tracer
    
    tracer = Tracer(exporter=AzureExporter(connection_string=CONNECTION_STRING))
    
    # Custom availability telemetry
    tracer.span_context.trace_options.set_enabled(True)
    with tracer.span(name=test_name) as span:
        span.add_attribute("availability.testName", test_name)
        span.add_attribute("availability.runLocation", test_location)
        span.add_attribute("availability.success", success)
        span.add_attribute("availability.message", message)
        span.add_attribute("availability.duration", duration)
```

---

## 📝 Requêtes KQL

### Common Application Insights Queries

```kusto
// Request performance by endpoint
AppRequests
| where TimeGenerated > ago(1h)
| summarize 
    RequestCount = count(),
    AvgDuration = avg(DurationMs),
    P95Duration = percentile(DurationMs, 95),
    FailedCount = countif(Success == false)
  by Name
| extend FailRate = round(100.0 * FailedCount / RequestCount, 2)
| order by RequestCount desc

// Slowest requests
AppRequests
| where TimeGenerated > ago(1h)
| where DurationMs > 1000
| project TimeGenerated, Name, DurationMs, ResultCode, operation_Id
| order by DurationMs desc
| take 50

// Exception analysis
AppExceptions
| where TimeGenerated > ago(24h)
| summarize ExceptionCount = count() by ProblemId, OuterType, OuterMessage
| order by ExceptionCount desc
| take 20

// Dependency performance
AppDependencies
| where TimeGenerated > ago(1h)
| summarize 
    Calls = count(),
    AvgDuration = avg(DurationMs),
    FailRate = round(100.0 * countif(Success == false) / count(), 2)
  by Name, Type
| order by Calls desc

// User sessions analysis
AppPageViews
| where TimeGenerated > ago(24h)
| summarize 
    PageViews = count(),
    UniqueUsers = dcount(user_Id),
    AvgDuration = avg(DurationMs)
  by Name
| order by PageViews desc

// Failed requests with exceptions
AppRequests
| where TimeGenerated > ago(1h)
| where Success == false
| join kind=inner (
    AppExceptions
    | where TimeGenerated > ago(1h)
) on operation_Id
| project 
    TimeGenerated,
    RequestName = Name,
    ResultCode,
    ExceptionType = Type,
    ExceptionMessage = OuterMessage,
    operation_Id
| order by TimeGenerated desc

// Response time trend
AppRequests
| where TimeGenerated > ago(7d)
| summarize 
    P50 = percentile(DurationMs, 50),
    P90 = percentile(DurationMs, 90),
    P99 = percentile(DurationMs, 99)
  by bin(TimeGenerated, 1h)
| render timechart

// Error rate by hour
AppRequests
| where TimeGenerated > ago(24h)
| summarize 
    Total = count(),
    Failed = countif(Success == false)
  by bin(TimeGenerated, 1h)
| extend ErrorRate = round(100.0 * Failed / Total, 2)
| project TimeGenerated, ErrorRate
| render timechart
```

---

## 🔬 Intégration Big Data

### Monitoring Data Pipelines

```kusto
// Azure Functions performance (for data processing)
AppRequests
| where TimeGenerated > ago(1h)
| where AppRoleName contains "func-"
| summarize 
    Invocations = count(),
    AvgDuration = avg(DurationMs),
    MaxDuration = max(DurationMs),
    Failures = countif(Success == false)
  by AppRoleName, Name
| order by Invocations desc

// Track data processing events
AppTraces
| where TimeGenerated > ago(1h)
| where Message contains "processed"
| extend 
    RecordsProcessed = toint(extract("processed (\\d+)", 1, Message)),
    ProcessingTime = todouble(extract("in (\\d+\\.?\\d*)", 1, Message))
| summarize 
    TotalRecords = sum(RecordsProcessed),
    AvgProcessingTime = avg(ProcessingTime)
  by bin(TimeGenerated, 5m)
| render timechart

// Event Hub trigger performance
AppDependencies
| where TimeGenerated > ago(1h)
| where Type == "Azure Event Hubs"
| summarize 
    Calls = count(),
    AvgLatency = avg(DurationMs),
    Failures = countif(Success == false)
  by bin(TimeGenerated, 5m), Name
| render timechart

// Cosmos DB operations from application
AppDependencies
| where TimeGenerated > ago(1h)
| where Type == "Azure DocumentDB"
| summarize 
    Operations = count(),
    AvgLatency = avg(DurationMs),
    AvgRU = avg(todouble(customDimensions.requestCharge))
  by Name, Target
| order by Operations desc
```

### Custom Data Pipeline Telemetry

```python
# Track data pipeline metrics
from opencensus.ext.azure.log_exporter import AzureLogHandler
import logging

logger = logging.getLogger("data-pipeline")
logger.addHandler(AzureLogHandler(connection_string=CONNECTION_STRING))

class DataPipelineTracker:
    def __init__(self, pipeline_name):
        self.pipeline_name = pipeline_name
        self.start_time = None
        
    def start(self):
        self.start_time = datetime.utcnow()
        logger.info("Pipeline started", extra={
            'custom_dimensions': {
                'pipeline': self.pipeline_name,
                'event': 'pipeline_start'
            }
        })
    
    def track_stage(self, stage_name, records_processed, duration_ms):
        logger.info(f"Stage completed: {stage_name}", extra={
            'custom_dimensions': {
                'pipeline': self.pipeline_name,
                'stage': stage_name,
                'records_processed': records_processed,
                'duration_ms': duration_ms,
                'event': 'stage_complete'
            }
        })
    
    def complete(self, total_records, status='success'):
        duration = (datetime.utcnow() - self.start_time).total_seconds() * 1000
        logger.info("Pipeline completed", extra={
            'custom_dimensions': {
                'pipeline': self.pipeline_name,
                'status': status,
                'total_records': total_records,
                'total_duration_ms': duration,
                'event': 'pipeline_complete'
            }
        })

# Usage
tracker = DataPipelineTracker("daily-etl")
tracker.start()
tracker.track_stage("extract", 10000, 5000)
tracker.track_stage("transform", 10000, 8000)
tracker.track_stage("load", 10000, 3000)
tracker.complete(10000)
```

---

## ✅ Bonnes Pratiques

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    APPLICATION INSIGHTS BEST PRACTICES                   │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  INSTRUMENTATION                                                        │
│  ───────────────                                                        │
│  ✅ Use auto-instrumentation when available                           │
│  ✅ Use workspace-based App Insights                                   │
│  ✅ Configure sampling for high-volume apps                           │
│  ✅ Add custom dimensions for business context                        │
│  ❌ Don't log sensitive data (PII, secrets)                          │
│                                                                         │
│  TELEMETRY                                                              │
│  ──────────                                                             │
│  ✅ Track business events, not just technical                         │
│  ✅ Use consistent naming conventions                                 │
│  ✅ Correlate custom telemetry with requests                         │
│  ✅ Track dependencies for external services                          │
│                                                                         │
│  ALERTING                                                               │
│  ────────                                                               │
│  ✅ Alert on availability test failures                               │
│  ✅ Alert on exception rate spikes                                    │
│  ✅ Use smart detection (enabled by default)                         │
│  ✅ Alert on SLI/SLO breaches                                        │
│                                                                         │
│  ANALYSIS                                                               │
│  ────────                                                               │
│  ✅ Use Application Map for topology                                  │
│  ✅ Use Transaction Search for debugging                              │
│  ✅ Create workbooks for team dashboards                              │
│  ✅ Review failures regularly                                         │
│                                                                         │
│  COST                                                                   │
│  ────                                                                   │
│  ✅ Configure sampling for high-volume                                │
│  ✅ Set daily caps if needed                                          │
│  ✅ Review data volume regularly                                      │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📝 Checklist Entretien

```
┌─────────────────────────────────────────────────────────────────────────┐
│                 CHECKLIST ENTRETIEN APPLICATION INSIGHTS                 │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  CONCEPTS:                                                               │
│  □ Qu'est-ce qu'Application Insights ?                                  │
│    → APM: requests, dependencies, exceptions, traces, metrics          │
│  □ Différence avec Log Analytics ?                                      │
│    → App Insights=app telemetry, Log Analytics=any logs                │
│                                                                          │
│  TÉLÉMÉTRIE:                                                             │
│  □ Types de télémétrie ?                                                │
│    → Requests, Dependencies, Exceptions, Traces, Events, PageViews    │
│  □ Comment instrumenter ?                                               │
│    → Auto-instrumentation (portal), SDK, OpenTelemetry                │
│                                                                          │
│  DISTRIBUTED TRACING:                                                    │
│  □ Comment ça marche ?                                                  │
│    → operation_Id propagé entre composants, W3C trace context         │
│  □ Application Map ?                                                    │
│    → Visualisation topologie, dépendances, success rates              │
│                                                                          │
│  FEATURES:                                                               │
│  □ Smart Detection ?                                                    │
│    → ML anomaly detection: failures, perf degradation, memory leak    │
│  □ Live Metrics ?                                                       │
│    → Real-time dashboard, ~1 sec latency                              │
│  □ Availability Tests ?                                                 │
│    → URL ping, multi-step, custom tests from Azure regions           │
│                                                                          │
│  BIG DATA:                                                               │
│  □ Monitoring Functions ?                                               │
│    → Auto-instrumented, track in AppRequests/AppDependencies          │
│  □ Custom pipeline tracking ?                                           │
│    → Custom events/traces avec dimensions métier                      │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Ressources

| Ressource | Lien |
|-----------|------|
| Application Insights | [docs.microsoft.com/azure/azure-monitor/app](https://docs.microsoft.com/azure/azure-monitor/app/app-insights-overview) |
| SDK Reference | [docs.microsoft.com/azure/azure-monitor/app/sdk](https://docs.microsoft.com/azure/azure-monitor/app/platforms) |
| OpenTelemetry | [opentelemetry.io](https://opentelemetry.io/) |
| Pricing | [azure.microsoft.com/pricing/details/monitor](https://azure.microsoft.com/pricing/details/monitor/) |

---

<div align="center">

**Application Insights = APM + Distributed Tracing + Smart Detection = Application Observability 🔬**

</div>