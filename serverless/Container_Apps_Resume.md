# 🐳 Azure Container Apps - Guide Complet

> **Plateforme serverless pour conteneurs et microservices**

[![Azure](https://img.shields.io/badge/Azure-Container%20Apps-0078D4?style=for-the-badge&logo=docker&logoColor=white)](https://azure.microsoft.com/services/container-apps/)

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Architecture](#-architecture)
- [Concepts Clés](#-concepts-clés)
- [Scaling avec KEDA](#-scaling-avec-keda)
- [Dapr Integration](#-dapr-integration)
- [Networking](#-networking)
- [Déploiement](#-déploiement)
- [Jobs](#-jobs)
- [Intégration Big Data](#-intégration-big-data)
- [Observabilité](#-observabilité)
- [Sécurité](#-sécurité)
- [Comparaison Services](#-comparaison-services)
- [Bonnes Pratiques](#-bonnes-pratiques)
- [Checklist Entretien](#-checklist-entretien)

---

## 🎯 Vue d'ensemble

### Qu'est-ce qu'Azure Container Apps ?

**Azure Container Apps** est un service **serverless** qui permet d'exécuter des **conteneurs** sans gérer l'infrastructure Kubernetes sous-jacente. Il combine la flexibilité des conteneurs avec la simplicité du serverless.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE CONTAINER APPS OVERVIEW                         │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  SERVERLESS CONTAINERS = Run containers + Auto-scale + Pay per use     │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                                                                    │  │
│  │  ┌────────────────────────────────────────────────────────────┐   │  │
│  │  │              CONTAINER APPS ENVIRONMENT                     │   │  │
│  │  │              (Secure boundary, shared VNet)                 │   │  │
│  │  │                                                             │   │  │
│  │  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐        │   │  │
│  │  │  │  App 1      │  │  App 2      │  │  App 3      │        │   │  │
│  │  │  │ (API)       │  │ (Worker)    │  │ (Web)       │        │   │  │
│  │  │  │             │  │             │  │             │        │   │  │
│  │  │  │ ┌─────────┐ │  │ ┌─────────┐ │  │ ┌─────────┐ │        │   │  │
│  │  │  │ │Container│ │  │ │Container│ │  │ │Container│ │        │   │  │
│  │  │  │ │ Replica │ │  │ │ Replica │ │  │ │ Replica │ │        │   │  │
│  │  │  │ └─────────┘ │  │ └─────────┘ │  │ └─────────┘ │        │   │  │
│  │  │  │ ┌─────────┐ │  │ ┌─────────┐ │  │ ┌─────────┐ │        │   │  │
│  │  │  │ │ Replica │ │  │ │ Replica │ │  │ │ Replica │ │        │   │  │
│  │  │  │ └─────────┘ │  │ └─────────┘ │  │ └─────────┘ │        │   │  │
│  │  │  └─────────────┘  └─────────────┘  └─────────────┘        │   │  │
│  │  │                                                             │   │  │
│  │  │  BUILT-IN FEATURES:                                        │   │  │
│  │  │  ├── KEDA-based auto-scaling (0 to N)                     │   │  │
│  │  │  ├── Dapr for microservices                               │   │  │
│  │  │  ├── Traffic splitting (Blue/Green, A/B)                  │   │  │
│  │  │  └── Ingress with SSL                                     │   │  │
│  │  │                                                             │   │  │
│  │  └────────────────────────────────────────────────────────────┘   │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  IDEAL FOR:                                                             │
│  ├── Microservices and APIs                                           │
│  ├── Event-driven processing                                          │
│  ├── Background jobs and workers                                      │
│  ├── Long-running processes                                           │
│  └── Any containerized workload                                       │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Positionnement Azure Container Apps

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE CONTAINER SERVICES SPECTRUM                     │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  MORE CONTROL                                              LESS CONTROL │
│  ◄────────────────────────────────────────────────────────────────────► │
│                                                                         │
│  ┌──────────┐  ┌──────────┐  ┌──────────────┐  ┌──────────┐           │
│  │   AKS    │  │ App Svc  │  │  CONTAINER   │  │ Functions│           │
│  │          │  │Containers│  │    APPS      │  │          │           │
│  │ Full K8s │  │ PaaS     │  │  Serverless  │  │  FaaS    │           │
│  │ Control  │  │ Managed  │  │  Containers  │  │          │           │
│  └──────────┘  └──────────┘  └──────────────┘  └──────────┘           │
│                                                                         │
│  USE WHEN:                                                              │
│  ─────────                                                              │
│  AKS:           Need full Kubernetes control, custom operators         │
│  App Service:   Traditional web apps, Windows containers               │
│  Container Apps: Microservices, event-driven, scale-to-zero           │
│  Functions:     Small code units, short-lived, many triggers          │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🏗️ Architecture

### Components Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    CONTAINER APPS ARCHITECTURE                           │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                    CONTAINER APPS ENVIRONMENT                      │  │
│  │                                                                    │  │
│  │  ┌─────────────────────────────────────────────────────────────┐  │  │
│  │  │                    AZURE KUBERNETES SERVICE                  │  │  │
│  │  │                    (Managed, hidden from user)               │  │  │
│  │  │                                                              │  │  │
│  │  │   ┌──────────────────────────────────────────────────────┐  │  │  │
│  │  │   │                   KEDA                                │  │  │  │
│  │  │   │              (Auto-scaling engine)                    │  │  │  │
│  │  │   │                                                       │  │  │  │
│  │  │   │  HTTP  │  Queue  │  Event Hub  │  Custom  │  Cron    │  │  │  │
│  │  │   └──────────────────────────────────────────────────────┘  │  │  │
│  │  │                                                              │  │  │
│  │  │   ┌──────────────────────────────────────────────────────┐  │  │  │
│  │  │   │                    DAPR                               │  │  │  │
│  │  │   │           (Distributed Application Runtime)           │  │  │  │
│  │  │   │                                                       │  │  │  │
│  │  │   │  Service │  State  │  Pub/Sub  │  Bindings │ Secrets │  │  │  │
│  │  │   │  Invoke  │  Store  │           │           │         │  │  │  │
│  │  │   └──────────────────────────────────────────────────────┘  │  │  │
│  │  │                                                              │  │  │
│  │  │   ┌──────────────────────────────────────────────────────┐  │  │  │
│  │  │   │                  ENVOY                                │  │  │  │
│  │  │   │           (Ingress Controller)                        │  │  │  │
│  │  │   │                                                       │  │  │  │
│  │  │   │   SSL/TLS  │  Traffic Split  │  Auth  │  Routing    │  │  │  │
│  │  │   └──────────────────────────────────────────────────────┘  │  │  │
│  │  │                                                              │  │  │
│  │  └─────────────────────────────────────────────────────────────┘  │  │
│  │                                                                    │  │
│  │  LOG ANALYTICS                    AZURE MONITOR                   │  │
│  │  (Logs & Traces)                  (Metrics & Alerts)              │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  INFRASTRUCTURE (Managed by Azure):                                    │
│  ├── Kubernetes cluster (hidden)                                      │
│  ├── Container registry integration                                   │
│  ├── Network infrastructure                                           │
│  └── Monitoring stack                                                 │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔑 Concepts Clés

### Hierarchy of Resources

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    CONTAINER APPS RESOURCE HIERARCHY                     │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ENVIRONMENT                                                            │
│  ───────────                                                            │
│  ├── Secure boundary for apps                                          │
│  ├── Shared VNet and Log Analytics                                    │
│  ├── Apps can communicate internally                                  │
│  └── Isolation from other environments                                │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │  ENVIRONMENT: prod-environment                                     │  │
│  │                                                                    │  │
│  │  ┌─────────────────────────────────────────────────────────────┐  │  │
│  │  │  CONTAINER APP: api-service                                  │  │  │
│  │  │                                                              │  │  │
│  │  │  ┌───────────────────────────────────────────────────────┐  │  │  │
│  │  │  │  REVISION: api-service--v1                            │  │  │  │
│  │  │  │  (Immutable snapshot of app configuration)            │  │  │  │
│  │  │  │                                                       │  │  │  │
│  │  │  │  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐    │  │  │  │
│  │  │  │  │  REPLICA 1  │ │  REPLICA 2  │ │  REPLICA 3  │    │  │  │  │
│  │  │  │  │             │ │             │ │             │    │  │  │  │
│  │  │  │  │ ┌─────────┐ │ │ ┌─────────┐ │ │ ┌─────────┐ │    │  │  │  │
│  │  │  │  │ │Container│ │ │ │Container│ │ │ │Container│ │    │  │  │  │
│  │  │  │  │ │  (app)  │ │ │ │  (app)  │ │ │ │  (app)  │ │    │  │  │  │
│  │  │  │  │ └─────────┘ │ │ └─────────┘ │ │ └─────────┘ │    │  │  │  │
│  │  │  │  │ ┌─────────┐ │ │ ┌─────────┐ │ │ ┌─────────┐ │    │  │  │  │
│  │  │  │  │ │ Sidecar │ │ │ │ Sidecar │ │ │ │ Sidecar │ │    │  │  │  │
│  │  │  │  │ │ (Dapr)  │ │ │ │ (Dapr)  │ │ │ │ (Dapr)  │ │    │  │  │  │
│  │  │  │  │ └─────────┘ │ │ └─────────┘ │ │ └─────────┘ │    │  │  │  │
│  │  │  │  └─────────────┘ └─────────────┘ └─────────────┘    │  │  │  │
│  │  │  │                                                       │  │  │  │
│  │  │  └───────────────────────────────────────────────────────┘  │  │  │
│  │  │                                                              │  │  │
│  │  │  ┌───────────────────────────────────────────────────────┐  │  │  │
│  │  │  │  REVISION: api-service--v2 (new version)              │  │  │  │
│  │  │  │  Traffic: 20% (canary deployment)                     │  │  │  │
│  │  │  └───────────────────────────────────────────────────────┘  │  │  │
│  │  │                                                              │  │  │
│  │  └─────────────────────────────────────────────────────────────┘  │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  TERMINOLOGY:                                                           │
│  ├── Environment: Shared boundary, VNet, logging                      │
│  ├── Container App: Your application                                   │
│  ├── Revision: Immutable version of your app                          │
│  ├── Replica: Running instance of a revision                          │
│  └── Container: Docker container within replica                       │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Revisions and Traffic Splitting

```yaml
# Traffic splitting between revisions
# 80% to stable, 20% to canary

apiVersion: apps.containerapps.io/v1
kind: ContainerApp
metadata:
  name: my-api
spec:
  configuration:
    ingress:
      external: true
      targetPort: 8080
      traffic:
        - revisionName: my-api--stable
          weight: 80
        - revisionName: my-api--canary
          weight: 20
```

---

## 📈 Scaling avec KEDA

### KEDA Scale Rules

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    KEDA SCALING IN CONTAINER APPS                        │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  KEDA = Kubernetes Event-Driven Autoscaling                            │
│  Built-in to Container Apps, no setup required                         │
│                                                                         │
│  SCALE TRIGGERS:                                                        │
│  ───────────────                                                        │
│                                                                         │
│  HTTP                    Scale based on concurrent requests            │
│  ────                    Default for ingress-enabled apps              │
│                                                                         │
│  Azure Queue             Scale based on queue length                   │
│  ───────────             Target: messages per replica                  │
│                                                                         │
│  Azure Service Bus       Scale based on queue/topic length            │
│  ─────────────────       Sessions, dead-letter support                │
│                                                                         │
│  Azure Event Hubs        Scale based on consumer lag                  │
│  ────────────────        Partition-aware scaling                      │
│                                                                         │
│  Kafka                   Scale based on consumer lag                  │
│  ─────                   Works with Confluent, Event Hubs             │
│                                                                         │
│  Azure Cosmos DB         Scale based on change feed                   │
│  ──────────────          React to document changes                    │
│                                                                         │
│  Cron                    Scale on schedule                            │
│  ────                    Time-based scaling                           │
│                                                                         │
│  Custom                  Your own metrics                             │
│  ──────                  Prometheus, external APIs                    │
│                                                                         │
│  SCALING BEHAVIOR:                                                      │
│  ─────────────────                                                      │
│  ├── Min replicas: 0 (scale to zero!) or 1+                          │
│  ├── Max replicas: up to 300                                         │
│  ├── Scale out: Add replicas based on trigger                        │
│  └── Scale in: Remove replicas (cooldown period)                     │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Scale Rule Examples

```json
// Container App with multiple scale rules
{
  "properties": {
    "template": {
      "containers": [...],
      "scale": {
        "minReplicas": 0,
        "maxReplicas": 30,
        "rules": [
          {
            // HTTP-based scaling
            "name": "http-rule",
            "http": {
              "metadata": {
                "concurrentRequests": "100"
              }
            }
          },
          {
            // Azure Queue scaling
            "name": "queue-rule",
            "azureQueue": {
              "queueName": "orders-queue",
              "queueLength": 10,
              "auth": [
                {
                  "secretRef": "storage-connection",
                  "triggerParameter": "connection"
                }
              ]
            }
          },
          {
            // Event Hub scaling
            "name": "eventhub-rule",
            "custom": {
              "type": "azure-eventhub",
              "metadata": {
                "consumerGroup": "processor-group",
                "unprocessedEventThreshold": "64",
                "blobContainer": "checkpoints"
              },
              "auth": [
                {
                  "secretRef": "eventhub-connection",
                  "triggerParameter": "connection"
                }
              ]
            }
          }
        ]
      }
    }
  }
}
```

### Scale to Zero

```yaml
# Scale to zero configuration
# Great for cost optimization on sporadic workloads

scale:
  minReplicas: 0      # Scale to zero when no traffic
  maxReplicas: 10
  rules:
    - name: http-scaling
      http:
        metadata:
          concurrentRequests: "50"

# Note: First request after scale-to-zero will have cold start latency
# Similar to Azure Functions Consumption plan
```

---

## 🔗 Dapr Integration

### Dapr Overview

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    DAPR IN CONTAINER APPS                                │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  DAPR = Distributed Application Runtime                                │
│  Sidecar pattern for microservices building blocks                     │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                                                                    │  │
│  │    YOUR APP              DAPR SIDECAR                             │  │
│  │    ┌───────────┐         ┌───────────────────────────────────┐   │  │
│  │    │           │ HTTP/   │                                    │   │  │
│  │    │   Your    │ gRPC    │  ┌─────────┐  ┌─────────────────┐ │   │  │
│  │    │   Code    │◄───────►│  │ Service │  │ State Store     │ │   │  │
│  │    │           │         │  │ Invoke  │  │ (Redis, Cosmos) │ │   │  │
│  │    │           │         │  └─────────┘  └─────────────────┘ │   │  │
│  │    │           │         │                                    │   │  │
│  │    │           │         │  ┌─────────┐  ┌─────────────────┐ │   │  │
│  │    │           │         │  │ Pub/Sub │  │ Bindings        │ │   │  │
│  │    │           │         │  │ (Event  │  │ (Event Hubs,    │ │   │  │
│  │    │           │         │  │  Grid)  │  │  Queues, etc.)  │ │   │  │
│  │    │           │         │  └─────────┘  └─────────────────┘ │   │  │
│  │    │           │         │                                    │   │  │
│  │    │           │         │  ┌─────────┐  ┌─────────────────┐ │   │  │
│  │    │           │         │  │ Secrets │  │ Configuration   │ │   │  │
│  │    │           │         │  │ (KV)    │  │ (App Config)    │ │   │  │
│  │    └───────────┘         │  └─────────┘  └─────────────────┘ │   │  │
│  │                          │                                    │   │  │
│  │                          └───────────────────────────────────┘   │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  DAPR BUILDING BLOCKS:                                                 │
│  ├── Service-to-Service Invocation (with retry, mTLS)                │
│  ├── State Management (pluggable stores)                             │
│  ├── Pub/Sub Messaging (topic-based)                                 │
│  ├── Bindings (input/output to external systems)                     │
│  ├── Secrets Management                                               │
│  ├── Configuration                                                    │
│  └── Observability (tracing, metrics)                                │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Dapr Components

```yaml
# Dapr State Store Component (Cosmos DB)
apiVersion: dapr.io/v1alpha1
kind: Component
metadata:
  name: statestore
spec:
  type: state.azure.cosmosdb
  version: v1
  metadata:
    - name: url
      value: "https://mycosmosaccount.documents.azure.com:443/"
    - name: masterKey
      secretRef: cosmos-key
    - name: database
      value: "mydb"
    - name: collection
      value: "state"
```

```yaml
# Dapr Pub/Sub Component (Azure Service Bus)
apiVersion: dapr.io/v1alpha1
kind: Component
metadata:
  name: pubsub
spec:
  type: pubsub.azure.servicebus
  version: v1
  metadata:
    - name: connectionString
      secretRef: servicebus-connection
```

### Using Dapr in Code

```python
# Python example using Dapr SDK
from dapr.clients import DaprClient
import json

# Service Invocation
with DaprClient() as client:
    # Call another service
    response = client.invoke_method(
        app_id="order-service",
        method_name="orders",
        http_verb="GET"
    )
    orders = json.loads(response.data)

# State Management
with DaprClient() as client:
    # Save state
    client.save_state(
        store_name="statestore",
        key=f"order-{order_id}",
        value=json.dumps(order_data)
    )
    
    # Get state
    state = client.get_state(
        store_name="statestore",
        key=f"order-{order_id}"
    )
    order = json.loads(state.data)

# Pub/Sub
with DaprClient() as client:
    # Publish event
    client.publish_event(
        pubsub_name="pubsub",
        topic_name="orders",
        data=json.dumps({"orderId": "123", "status": "created"})
    )

# Subscribe to events (via HTTP endpoint)
from flask import Flask, request
app = Flask(__name__)

@app.route('/dapr/subscribe', methods=['GET'])
def subscribe():
    return json.dumps([{
        'pubsubname': 'pubsub',
        'topic': 'orders',
        'route': '/orders-handler'
    }])

@app.route('/orders-handler', methods=['POST'])
def orders_handler():
    event = request.json
    # Process event
    return '', 200
```

---

## 🌐 Networking

### Ingress Options

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    CONTAINER APPS NETWORKING                             │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  INGRESS MODES:                                                         │
│  ──────────────                                                         │
│                                                                         │
│  EXTERNAL (Public)                                                     │
│  ┌──────────────────────────────────────────────────────────────────┐  │
│  │                                                                   │  │
│  │   Internet ──► FQDN (myapp.azurecontainerapps.io) ──► App       │  │
│  │                                                                   │  │
│  │   - Public endpoint with auto SSL                                │  │
│  │   - Custom domains supported                                     │  │
│  │   - IP restrictions available                                    │  │
│  │                                                                   │  │
│  └──────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  INTERNAL (Private)                                                    │
│  ┌──────────────────────────────────────────────────────────────────┐  │
│  │                                                                   │  │
│  │   VNet only ──► Internal FQDN ──► App                           │  │
│  │                                                                   │  │
│  │   - Only accessible from VNet                                    │  │
│  │   - Private DNS zone integration                                 │  │
│  │   - Use with VNet-injected environment                          │  │
│  │                                                                   │  │
│  └──────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  INTERNAL APP-TO-APP                                                   │
│  ┌──────────────────────────────────────────────────────────────────┐  │
│  │                                                                   │  │
│  │   App A ──► http://app-b (internal DNS) ──► App B               │  │
│  │                                                                   │  │
│  │   - No ingress needed for internal communication                │  │
│  │   - Apps in same environment can reach each other               │  │
│  │   - Or use Dapr service invocation                              │  │
│  │                                                                   │  │
│  └──────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  VNET INTEGRATION:                                                      │
│  ─────────────────                                                      │
│  ├── Workload profiles: Inject environment into your VNet            │
│  ├── Access private resources (SQL, Storage, etc.)                  │
│  ├── Private Endpoints for Azure services                           │
│  └── Custom DNS                                                      │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🚀 Déploiement

### Azure CLI Deployment

```bash
# Create resource group
az group create --name rg-container-apps --location westeurope

# Create environment
az containerapp env create \
    --name prod-environment \
    --resource-group rg-container-apps \
    --location westeurope

# Create container app from image
az containerapp create \
    --name my-api \
    --resource-group rg-container-apps \
    --environment prod-environment \
    --image myregistry.azurecr.io/my-api:v1 \
    --target-port 8080 \
    --ingress external \
    --min-replicas 1 \
    --max-replicas 10 \
    --cpu 0.5 \
    --memory 1Gi \
    --env-vars "ENV=production" \
    --registry-server myregistry.azurecr.io \
    --registry-username <username> \
    --registry-password <password>

# Update with new image (creates new revision)
az containerapp update \
    --name my-api \
    --resource-group rg-container-apps \
    --image myregistry.azurecr.io/my-api:v2

# Traffic splitting
az containerapp ingress traffic set \
    --name my-api \
    --resource-group rg-container-apps \
    --revision-weight my-api--v1=80 my-api--v2=20

# Scale settings
az containerapp update \
    --name my-api \
    --resource-group rg-container-apps \
    --min-replicas 2 \
    --max-replicas 20
```

### Bicep/ARM Template

```bicep
// container-app.bicep
param location string = resourceGroup().location
param environmentId string
param containerImage string
param containerPort int = 8080

resource containerApp 'Microsoft.App/containerApps@2023-05-01' = {
  name: 'my-api'
  location: location
  properties: {
    managedEnvironmentId: environmentId
    configuration: {
      ingress: {
        external: true
        targetPort: containerPort
        traffic: [
          {
            latestRevision: true
            weight: 100
          }
        ]
      }
      secrets: [
        {
          name: 'db-connection'
          value: 'Server=...'
        }
      ]
    }
    template: {
      containers: [
        {
          name: 'my-api'
          image: containerImage
          resources: {
            cpu: json('0.5')
            memory: '1Gi'
          }
          env: [
            {
              name: 'DATABASE_CONNECTION'
              secretRef: 'db-connection'
            }
          ]
        }
      ]
      scale: {
        minReplicas: 1
        maxReplicas: 10
        rules: [
          {
            name: 'http-scaling'
            http: {
              metadata: {
                concurrentRequests: '100'
              }
            }
          }
        ]
      }
    }
  }
}
```

---

## ⏱️ Jobs

### Container Apps Jobs

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    CONTAINER APPS JOBS                                   │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  JOBS = Run-to-completion tasks (vs always-running apps)              │
│                                                                         │
│  JOB TYPES:                                                             │
│  ──────────                                                             │
│                                                                         │
│  MANUAL                                                                 │
│  ├── Triggered via API/CLI                                            │
│  ├── On-demand execution                                              │
│  └── Use case: Ad-hoc data processing                                │
│                                                                         │
│  SCHEDULED (Cron)                                                      │
│  ├── Cron expression trigger                                          │
│  ├── "0 0 * * *" = daily at midnight                                 │
│  └── Use case: Nightly batch jobs                                    │
│                                                                         │
│  EVENT-DRIVEN                                                          │
│  ├── KEDA scalers (Queue, Event Hub, etc.)                           │
│  ├── Scale based on event backlog                                    │
│  └── Use case: Queue processing, event handling                      │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                                                                  │   │
│  │   Event/Schedule ──► Job Triggered ──► Container Runs ──► Exit  │   │
│  │                                                                  │   │
│  │   Unlike Apps: Jobs complete and terminate                      │   │
│  │                Jobs don't have ingress                          │   │
│  │                Jobs can run in parallel                         │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Job Examples

```bash
# Create a scheduled job (daily ETL)
az containerapp job create \
    --name etl-job \
    --resource-group rg-container-apps \
    --environment prod-environment \
    --image myregistry.azurecr.io/etl-processor:v1 \
    --trigger-type Schedule \
    --cron-expression "0 0 * * *" \
    --cpu 2 \
    --memory 4Gi \
    --parallelism 1 \
    --replica-completion-count 1 \
    --env-vars "SOURCE=adls" "DEST=synapse"

# Create an event-driven job (queue processor)
az containerapp job create \
    --name queue-processor \
    --resource-group rg-container-apps \
    --environment prod-environment \
    --image myregistry.azurecr.io/queue-processor:v1 \
    --trigger-type Event \
    --min-executions 0 \
    --max-executions 10 \
    --scale-rule-name azure-queue \
    --scale-rule-type azure-queue \
    --scale-rule-metadata "queueName=tasks" "queueLength=10" \
    --scale-rule-auth "connection=storage-connection"

# Manual job execution
az containerapp job start \
    --name etl-job \
    --resource-group rg-container-apps
```

---

## 🔬 Intégration Big Data

### Big Data Processing Patterns

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    BIG DATA PATTERNS WITH CONTAINER APPS                 │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  PATTERN 1: EVENT STREAM PROCESSING                                    │
│  ──────────────────────────────────                                    │
│                                                                         │
│  ┌──────────┐    ┌────────────────────┐    ┌──────────┐               │
│  │  Event   │───▶│   Container App    │───▶│  ADLS    │               │
│  │  Hubs    │    │   (KEDA scaling)   │    │  Gen2    │               │
│  └──────────┘    │                    │    └──────────┘               │
│                  │ - Process events   │                                │
│                  │ - Transform data   │                                │
│                  │ - Scale with lag   │                                │
│                  └────────────────────┘                                │
│                                                                         │
│  PATTERN 2: QUEUE-BASED BATCH PROCESSING                              │
│  ───────────────────────────────────────                              │
│                                                                         │
│  ┌──────────┐    ┌────────────────────┐    ┌──────────┐               │
│  │  Storage │───▶│   Container Job    │───▶│  Cosmos  │               │
│  │  Queue   │    │   (Event trigger)  │    │    DB    │               │
│  └──────────┘    │                    │    └──────────┘               │
│                  │ - Process messages │                                │
│                  │ - ETL transforms   │                                │
│                  │ - Parallel workers │                                │
│                  └────────────────────┘                                │
│                                                                         │
│  PATTERN 3: SCHEDULED ETL JOBS                                        │
│  ─────────────────────────────                                        │
│                                                                         │
│  ┌──────────┐    ┌────────────────────┐    ┌──────────┐               │
│  │  ADLS    │───▶│   Container Job    │───▶│  Synapse │               │
│  │  (raw)   │    │   (Cron trigger)   │    │   SQL    │               │
│  └──────────┘    │                    │    └──────────┘               │
│                  │ - Nightly process  │                                │
│                  │ - Data validation  │                                │
│                  │ - Load to DWH      │                                │
│                  └────────────────────┘                                │
│                                                                         │
│  PATTERN 4: API GATEWAY FOR DATA SERVICES                             │
│  ────────────────────────────────────────                             │
│                                                                         │
│  ┌──────────┐    ┌────────────────────┐    ┌──────────┐               │
│  │  Clients │───▶│   Container App    │───▶│  Data    │               │
│  │          │    │   (API Gateway)    │    │ Services │               │
│  └──────────┘    │                    │    └──────────┘               │
│                  │ - REST API         │    - Databricks               │
│                  │ - Auth/Rate limit  │    - Synapse                  │
│                  │ - Caching          │    - Cosmos DB                │
│                  └────────────────────┘                                │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Event Hub Processor Example

```python
# Event Hub processor in Container App
from azure.eventhub import EventHubConsumerClient
from azure.storage.blob import BlobServiceClient
import json
import os

# Environment variables from Container App config
EVENTHUB_CONNECTION = os.environ["EVENTHUB_CONNECTION"]
EVENTHUB_NAME = os.environ["EVENTHUB_NAME"]
CONSUMER_GROUP = os.environ["CONSUMER_GROUP"]
STORAGE_CONNECTION = os.environ["STORAGE_CONNECTION"]
CHECKPOINT_CONTAINER = "checkpoints"

def process_event(partition_context, event):
    """Process individual event"""
    body = event.body_as_str()
    data = json.loads(body)
    
    # Your processing logic
    processed = transform_data(data)
    
    # Write to destination
    write_to_adls(processed)
    
    # Checkpoint
    partition_context.update_checkpoint(event)

def main():
    # Create client with checkpointing
    client = EventHubConsumerClient.from_connection_string(
        conn_str=EVENTHUB_CONNECTION,
        consumer_group=CONSUMER_GROUP,
        eventhub_name=EVENTHUB_NAME,
        checkpoint_store=BlobCheckpointStore.from_connection_string(
            STORAGE_CONNECTION,
            CHECKPOINT_CONTAINER
        )
    )
    
    # Process events
    with client:
        client.receive(
            on_event=process_event,
            starting_position="-1"  # Start from beginning
        )

if __name__ == "__main__":
    main()
```

### Data Pipeline Job

```python
# Scheduled ETL job
from azure.storage.filedatalake import DataLakeServiceClient
from azure.synapse.artifacts import ArtifactsClient
import pandas as pd
import os

def run_etl():
    """Daily ETL job running in Container Apps Job"""
    
    # 1. Read from ADLS Bronze
    datalake = DataLakeServiceClient.from_connection_string(
        os.environ["ADLS_CONNECTION"]
    )
    
    file_system = datalake.get_file_system_client("bronze")
    file_client = file_system.get_file_client("sales/daily/today.parquet")
    
    # Download and read
    download = file_client.download_file()
    df = pd.read_parquet(download)
    
    # 2. Transform (Silver layer logic)
    df_clean = df.dropna()
    df_clean['total'] = df_clean['quantity'] * df_clean['price']
    df_clean['processed_at'] = pd.Timestamp.now()
    
    # 3. Write to Silver
    silver_fs = datalake.get_file_system_client("silver")
    silver_file = silver_fs.get_file_client("sales/processed/today.parquet")
    
    silver_file.upload_data(
        df_clean.to_parquet(),
        overwrite=True
    )
    
    # 4. Trigger downstream Synapse pipeline
    synapse_client = ArtifactsClient(
        endpoint=os.environ["SYNAPSE_ENDPOINT"],
        credential=DefaultAzureCredential()
    )
    
    synapse_client.pipeline.create_pipeline_run(
        pipeline_name="load-to-gold"
    )
    
    print(f"ETL complete. Processed {len(df_clean)} records.")

if __name__ == "__main__":
    run_etl()
```

---

## 📊 Observabilité

### Monitoring Setup

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    CONTAINER APPS OBSERVABILITY                          │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  BUILT-IN LOGGING (Log Analytics):                                     │
│  ──────────────────────────────────                                    │
│  ├── Container stdout/stderr → ContainerAppConsoleLogs                │
│  ├── System logs → ContainerAppSystemLogs                             │
│  └── KQL queries for analysis                                         │
│                                                                         │
│  METRICS:                                                               │
│  ────────                                                               │
│  ├── Replica count                                                    │
│  ├── CPU/Memory utilization                                           │
│  ├── Network in/out                                                   │
│  ├── Request count                                                    │
│  └── Request latency                                                  │
│                                                                         │
│  DISTRIBUTED TRACING:                                                  │
│  ─────────────────────                                                 │
│  ├── Application Insights integration                                 │
│  ├── Dapr automatic tracing                                          │
│  └── End-to-end transaction tracking                                 │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Log Analytics Queries

```kusto
// Container logs
ContainerAppConsoleLogs
| where ContainerAppName_s == "my-api"
| where TimeGenerated > ago(1h)
| project TimeGenerated, Log_s, RevisionName_s
| order by TimeGenerated desc

// Error analysis
ContainerAppConsoleLogs
| where Log_s contains "error" or Log_s contains "exception"
| summarize count() by bin(TimeGenerated, 5m), ContainerAppName_s
| render timechart

// Replica scaling
ContainerAppSystemLogs
| where Reason_s == "ScaledUp" or Reason_s == "ScaledDown"
| project TimeGenerated, ContainerAppName_s, Reason_s, ReplicaCount_d
| order by TimeGenerated desc

// Request metrics (with ingress)
requests
| where cloud_RoleName == "my-api"
| summarize 
    requestCount = count(),
    avgDuration = avg(duration),
    p95Duration = percentile(duration, 95)
  by bin(timestamp, 5m)
| render timechart
```

---

## 🔒 Sécurité

### Security Features

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    CONTAINER APPS SECURITY                               │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  AUTHENTICATION:                                                        │
│  ───────────────                                                        │
│  ├── Built-in auth (Easy Auth)                                        │
│  │   - Azure AD, Microsoft Account                                    │
│  │   - Google, Facebook, Twitter                                      │
│  │   - Custom OpenID Connect                                          │
│  └── Custom JWT validation                                            │
│                                                                         │
│  SECRETS MANAGEMENT:                                                   │
│  ───────────────────                                                   │
│  ├── Container Apps secrets (stored encrypted)                        │
│  ├── Key Vault references                                             │
│  └── Managed Identity for access                                      │
│                                                                         │
│  NETWORK SECURITY:                                                      │
│  ─────────────────                                                      │
│  ├── VNet integration (workload profiles)                            │
│  ├── Private endpoints for Azure services                            │
│  ├── IP restrictions                                                  │
│  └── mTLS between apps (with Dapr)                                   │
│                                                                         │
│  IDENTITY:                                                              │
│  ─────────                                                              │
│  ├── System-assigned Managed Identity                                │
│  ├── User-assigned Managed Identity                                  │
│  └── Access Azure resources without secrets                          │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Managed Identity Example

```bash
# Enable managed identity
az containerapp identity assign \
    --name my-api \
    --resource-group rg-container-apps \
    --system-assigned

# Grant access to Key Vault
az keyvault set-policy \
    --name my-keyvault \
    --object-id <managed-identity-object-id> \
    --secret-permissions get list

# Grant access to Storage
az role assignment create \
    --role "Storage Blob Data Contributor" \
    --assignee <managed-identity-object-id> \
    --scope /subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Storage/storageAccounts/{account}
```

```python
# Using Managed Identity in code
from azure.identity import DefaultAzureCredential
from azure.keyvault.secrets import SecretClient
from azure.storage.blob import BlobServiceClient

# Automatically uses Managed Identity in Azure
credential = DefaultAzureCredential()

# Access Key Vault
secret_client = SecretClient(
    vault_url="https://my-keyvault.vault.azure.net",
    credential=credential
)
secret = secret_client.get_secret("my-secret")

# Access Storage
blob_client = BlobServiceClient(
    account_url="https://mystorageaccount.blob.core.windows.net",
    credential=credential
)
```

---

## ⚖️ Comparaison Services

### Container Apps vs Alternatives

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    CONTAINER SERVICES COMPARISON                         │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  Feature          Container Apps   AKS          Functions    App Service│
│  ───────          ──────────────   ───          ─────────    ───────────│
│                                                                         │
│  Management       Serverless       Full K8s     Serverless   PaaS       │
│  Complexity       Low              High         Very Low     Medium     │
│                                                                         │
│  Scale to Zero    Yes              Manual       Yes*         No         │
│  Cold Start       Yes              No           Yes*         No         │
│                                                                         │
│  Container        Yes              Yes          Limited      Yes        │
│  Support          Any              Any          Runtime-     Any        │
│                                                 specific               │
│                                                                         │
│  Long-running     Yes              Yes          Limited**    Yes        │
│  Processes                                      (10-60 min)            │
│                                                                         │
│  Microservices    Excellent        Excellent    Limited      Good       │
│  Dapr             Built-in         Add-on       No           No         │
│                                                                         │
│  Event-driven     KEDA built-in    KEDA add-on  Native       Limited    │
│  Scaling                                        triggers               │
│                                                                         │
│  Pricing          Per vCPU-s       Per node     Per exec     Per hour   │
│                   + memory                      + GB-s                  │
│                                                                         │
│  * Consumption plan only                                               │
│  ** Premium/Dedicated plans allow longer                               │
│                                                                         │
│  WHEN TO CHOOSE:                                                        │
│  ───────────────                                                        │
│  Container Apps: Microservices, event-driven, scale-to-zero needed    │
│  AKS: Full K8s control, complex networking, custom operators          │
│  Functions: Small code units, many triggers, short-lived              │
│  App Service: Traditional web apps, minimal changes                   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## ✅ Bonnes Pratiques

### Design Guidelines

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    CONTAINER APPS BEST PRACTICES                         │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  CONTAINER DESIGN                                                       │
│  ────────────────                                                       │
│  ✅ Keep containers small and focused                                  │
│  ✅ Use multi-stage builds for smaller images                         │
│  ✅ Don't run as root                                                  │
│  ✅ Use health probes (liveness, readiness)                           │
│  ✅ Handle SIGTERM for graceful shutdown                              │
│  ❌ Don't store state in container filesystem                         │
│                                                                         │
│  SCALING                                                                │
│  ───────                                                                │
│  ✅ Set appropriate min/max replicas                                  │
│  ✅ Use scale-to-zero for sporadic workloads                         │
│  ✅ Right-size CPU/memory requests                                    │
│  ✅ Use event-driven scaling for queues                              │
│  ❌ Don't over-provision resources                                    │
│                                                                         │
│  MICROSERVICES                                                          │
│  ─────────────                                                          │
│  ✅ Use Dapr for service-to-service communication                    │
│  ✅ Use Dapr for state management                                    │
│  ✅ Implement retry and circuit breaker patterns                     │
│  ✅ Keep services loosely coupled                                    │
│                                                                         │
│  SECURITY                                                               │
│  ────────                                                               │
│  ✅ Use Managed Identity for Azure access                            │
│  ✅ Store secrets in Key Vault                                       │
│  ✅ Use VNet integration for sensitive workloads                     │
│  ✅ Enable authentication for public APIs                            │
│  ❌ Never hardcode credentials                                        │
│                                                                         │
│  OPERATIONS                                                             │
│  ──────────                                                             │
│  ✅ Use revisions for safe deployments                               │
│  ✅ Implement traffic splitting for canary releases                  │
│  ✅ Set up alerts and monitoring                                     │
│  ✅ Use structured logging                                           │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📝 Checklist Entretien

```
┌─────────────────────────────────────────────────────────────────────────┐
│                 CHECKLIST ENTRETIEN CONTAINER APPS                       │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  CONCEPTS:                                                               │
│  □ Qu'est-ce qu'Azure Container Apps ?                                  │
│    → Serverless containers, auto-scale, KEDA, Dapr built-in           │
│  □ Différence avec AKS ?                                                │
│    → Container Apps=serverless abstraction, AKS=full K8s control      │
│  □ Différence avec Functions ?                                          │
│    → Container Apps=any container, Functions=code-focused FaaS        │
│                                                                          │
│  ARCHITECTURE:                                                           │
│  □ Environment vs App vs Revision ?                                     │
│    → Environment=boundary, App=your workload, Revision=version        │
│  □ Qu'est-ce qu'une Revision ?                                          │
│    → Immutable snapshot of app config, enables traffic splitting      │
│                                                                          │
│  SCALING:                                                                │
│  □ Comment fonctionne le scaling ?                                      │
│    → KEDA-based, event-driven (HTTP, Queue, Event Hub, Cron)         │
│  □ Scale to zero ?                                                      │
│    → Oui, min replicas=0, cold start on first request                │
│  □ Types de scale rules ?                                               │
│    → HTTP concurrent requests, Queue length, Event Hub lag, Custom   │
│                                                                          │
│  DAPR:                                                                   │
│  □ C'est quoi Dapr ?                                                    │
│    → Distributed Application Runtime, sidecar for microservices       │
│  □ Building blocks Dapr ?                                               │
│    → Service invoke, State, Pub/Sub, Bindings, Secrets, Config       │
│                                                                          │
│  JOBS:                                                                   │
│  □ Différence App vs Job ?                                              │
│    → App=always running, Job=run to completion                        │
│  □ Types de Jobs ?                                                      │
│    → Manual, Scheduled (Cron), Event-driven                          │
│                                                                          │
│  NETWORKING:                                                             │
│  □ Ingress modes ?                                                      │
│    → External (public), Internal (VNet only), None                   │
│  □ VNet integration ?                                                   │
│    → Workload profiles, inject into custom VNet                      │
│                                                                          │
│  BIG DATA:                                                               │
│  □ Use cases Big Data ?                                                 │
│    → Event stream processing, Queue workers, Scheduled ETL, APIs     │
│  □ Scaling for Event Hubs ?                                             │
│    → KEDA azure-eventhub scaler, scale with consumer lag             │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Ressources

| Ressource | Lien |
|-----------|------|
| Container Apps Documentation | [docs.microsoft.com/azure/container-apps](https://docs.microsoft.com/azure/container-apps/) |
| KEDA Scalers | [keda.sh/docs/scalers](https://keda.sh/docs/scalers/) |
| Dapr Documentation | [docs.dapr.io](https://docs.dapr.io/) |
| Pricing | [azure.microsoft.com/pricing/details/container-apps](https://azure.microsoft.com/pricing/details/container-apps/) |

---

<div align="center">

**Azure Container Apps = Serverless + Containers + KEDA + Dapr = Modern Microservices 🐳**

</div>