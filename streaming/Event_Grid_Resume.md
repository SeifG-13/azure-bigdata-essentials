# 🔔 Azure Event Grid - Guide Complet

> **Service de routage d'événements pour architectures event-driven**

[![Azure](https://img.shields.io/badge/Azure-Event%20Grid-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/services/event-grid/)

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Concepts Clés](#-concepts-clés)
- [Architecture](#-architecture)
- [Event Grid vs Event Hubs vs Service Bus](#-event-grid-vs-event-hubs-vs-service-bus)
- [Topics et Subscriptions](#-topics-et-subscriptions)
- [Event Schema](#-event-schema)
- [Event Handlers](#-event-handlers)
- [Filtering](#-filtering)
- [Delivery et Retry](#-delivery-et-retry)
- [Sécurité](#-sécurité)
- [CLI et Commandes](#-cli-et-commandes)
- [Bonnes Pratiques](#-bonnes-pratiques)
- [Erreurs Courantes](#-erreurs-courantes)
- [Monitoring](#-monitoring)
- [Checklist Entretien](#-checklist-entretien)

---

## 🎯 Vue d'ensemble

### Qu'est-ce qu'Azure Event Grid ?

Azure Event Grid est un service de **routage d'événements** entièrement managé qui permet de construire des **architectures event-driven** avec une livraison fiable et une faible latence.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         AZURE EVENT GRID                                 │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│   EVENT SOURCES                 EVENT GRID               EVENT HANDLERS │
│   ─────────────                 ──────────               ────────────── │
│                                                                         │
│   ┌──────────────┐         ┌────────────────┐         ┌──────────────┐ │
│   │ Blob Storage │────────▶│                │────────▶│ Azure        │ │
│   │ (created)    │         │                │         │ Functions    │ │
│   └──────────────┘         │                │         └──────────────┘ │
│                            │                │                          │
│   ┌──────────────┐         │    TOPICS      │         ┌──────────────┐ │
│   │ Resource     │────────▶│       +        │────────▶│ Logic Apps   │ │
│   │ Groups       │         │ SUBSCRIPTIONS  │         └──────────────┘ │
│   └──────────────┘         │       +        │                          │
│                            │   FILTERING    │         ┌──────────────┐ │
│   ┌──────────────┐         │                │────────▶│ Webhooks     │ │
│   │ IoT Hub      │────────▶│                │         └──────────────┘ │
│   │ (telemetry)  │         │                │                          │
│   └──────────────┘         │                │         ┌──────────────┐ │
│                            │                │────────▶│ Event Hubs   │ │
│   ┌──────────────┐         │                │         └──────────────┘ │
│   │ Custom       │────────▶│                │                          │
│   │ Application  │         └────────────────┘         ┌──────────────┐ │
│   └──────────────┘                                    │ Service Bus  │ │
│                                                       └──────────────┘ │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Caractéristiques Principales

| Caractéristique | Description |
|-----------------|-------------|
| **Latence** | Sub-seconde (P99 < 1s) |
| **Throughput** | 10M events/seconde par topic |
| **Durabilité** | 24h retry avec exponential backoff |
| **Filtering** | Filtrage avancé sur subject, type, data |
| **Fan-out** | Un event → multiple handlers |
| **Dead-letter** | Stockage des events non livrés |
| **Schémas** | Event Grid, CloudEvents v1.0 |

### Cas d'Usage

| Cas d'Usage | Description | Exemple |
|-------------|-------------|---------|
| **Serverless Automation** | Réactions automatiques aux changements | Blob créé → Function traite |
| **Application Integration** | Découplage microservices | Order créé → Inventory notifié |
| **Ops Automation** | Réaction aux changements infra | VM créée → Config automatique |
| **Data Integration** | Pipelines data event-driven | File uploaded → ETL triggered |
| **IoT Scenarios** | Routing events IoT | Device alert → SMS notification |

---

## 🔑 Concepts Clés

### Terminologie

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    EVENT GRID TERMINOLOGY                                │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  EVENT SOURCE                                                           │
│  └── Service ou application qui génère des events                       │
│      (Blob Storage, Resource Manager, Custom App)                       │
│                                                                         │
│  EVENT                                                                  │
│  └── Le "quoi est arrivé" - unité de données                           │
│      {id, type, subject, data, time, ...}                              │
│                                                                         │
│  TOPIC                                                                  │
│  └── Endpoint pour recevoir les events                                  │
│      ├── System Topic: Créé automatiquement pour services Azure        │
│      └── Custom Topic: Créé manuellement pour apps custom              │
│                                                                         │
│  EVENT SUBSCRIPTION                                                     │
│  └── Configuration de routing: quel handler reçoit quels events        │
│      Inclut: endpoint, filtres, retry policy, dead-letter              │
│                                                                         │
│  EVENT HANDLER                                                          │
│  └── Destination qui traite l'event                                    │
│      (Function, Logic App, Webhook, Event Hub, Queue)                  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Types de Topics

| Type | Description | Création | Exemple |
|------|-------------|----------|---------|
| **System Topic** | Pour services Azure | Automatique | Blob Storage events |
| **Custom Topic** | Pour apps personnalisées | Manuelle | Application events |
| **Partner Topic** | Pour SaaS externes | Partenariat | Auth0, SAP |
| **Domain** | Groupement de topics | Manuelle | Multi-tenant scenarios |

### Hiérarchie

```
Azure Subscription
    └── Resource Group
            ├── System Topic (lié à une ressource Azure)
            │       └── Event Subscription(s)
            │
            ├── Custom Topic
            │       └── Event Subscription(s)
            │
            └── Event Grid Domain
                    ├── Domain Topic 1
                    │       └── Event Subscription(s)
                    └── Domain Topic 2
                            └── Event Subscription(s)
```

---

## 🏗️ Architecture

### Flux d'un Event

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         EVENT FLOW                                       │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  1. EVENT PUBLISHING                                                    │
│  ───────────────────                                                    │
│                                                                         │
│     Source                     Event Grid                               │
│     ┌─────────┐    HTTPS      ┌─────────────┐                          │
│     │ Blob    │───POST───────▶│   Topic     │                          │
│     │ Storage │   /events     │  Endpoint   │                          │
│     └─────────┘               └──────┬──────┘                          │
│                                      │                                  │
│  2. FILTERING & ROUTING                                                 │
│  ──────────────────────                                                 │
│                                      │                                  │
│                                      ▼                                  │
│     ┌────────────────────────────────────────────────────────┐         │
│     │              SUBSCRIPTION MATCHING                      │         │
│     │                                                         │         │
│     │   Sub 1: eventType == "BlobCreated"  ──── MATCH ✓      │         │
│     │   Sub 2: subject endsWith ".jpg"     ──── MATCH ✓      │         │
│     │   Sub 3: data.size > 1000            ──── NO MATCH ✗   │         │
│     │                                                         │         │
│     └────────────────────────────────────────────────────────┘         │
│                          │                 │                            │
│  3. EVENT DELIVERY       │                 │                            │
│  ─────────────────       │                 │                            │
│                          ▼                 ▼                            │
│                    ┌──────────┐      ┌──────────┐                      │
│                    │ Function │      │ Webhook  │                      │
│                    │  (HTTP)  │      │  (HTTP)  │                      │
│                    └──────────┘      └──────────┘                      │
│                          │                 │                            │
│                          ▼                 ▼                            │
│                    Response 200      Response 200                       │
│                    (Success)         (Success)                          │
│                                                                         │
│  4. RETRY / DEAD-LETTER (si échec)                                     │
│  ──────────────────────────────────                                    │
│                                                                         │
│     Échec →  Retry (exponential backoff, 24h max)                      │
│              │                                                          │
│              └── Si tous retries échouent → Dead-letter (Blob/Queue)   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Architecture Multi-Subscriber (Fan-out)

```
                         ┌─────────────┐
                         │    Event    │
                         │   Source    │
                         └──────┬──────┘
                                │
                                ▼
                         ┌─────────────┐
                         │    Topic    │
                         └──────┬──────┘
                                │
            ┌───────────────────┼───────────────────┐
            │                   │                   │
            ▼                   ▼                   ▼
     ┌────────────┐      ┌────────────┐      ┌────────────┐
     │   Sub 1    │      │   Sub 2    │      │   Sub 3    │
     │Filter: all │      │Filter: .jpg│      │Filter: .pdf│
     └─────┬──────┘      └─────┬──────┘      └─────┬──────┘
           │                   │                   │
           ▼                   ▼                   ▼
     ┌────────────┐      ┌────────────┐      ┌────────────┐
     │  Function  │      │  Logic App │      │  Webhook   │
     │  (Archive) │      │(Thumbnail) │      │  (Index)   │
     └────────────┘      └────────────┘      └────────────┘
```

---

## ⚖️ Event Grid vs Event Hubs vs Service Bus

### Tableau Comparatif

| Critère | Event Grid | Event Hubs | Service Bus |
|---------|------------|------------|-------------|
| **Pattern** | Event notification | Event streaming | Message queuing |
| **Use Case** | Réaction aux événements | Ingestion massive | Workflow fiable |
| **Throughput** | 10M/s par topic | Millions/s | Milliers/s |
| **Latence** | Sub-seconde | Millisecondes | Millisecondes |
| **Ordering** | Non garanti | Par partition | FIFO (sessions) |
| **Rétention** | 24h (retry) | 1-90 jours | Jusqu'à traitement |
| **Protocole** | HTTP/HTTPS | AMQP, Kafka, HTTP | AMQP, HTTP |
| **Modèle** | Push | Pull (avec push) | Pull |
| **Replay** | Non | Oui | Non |
| **Consumer Groups** | Subscriptions | Consumer Groups | Queues/Topics |
| **Pricing** | Per operation | Per TU | Per message |

### Quand Utiliser Quoi ?

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    DECISION TREE                                         │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│   Besoin de STREAM haute volume avec replay ?                          │
│       │                                                                 │
│       ├── OUI ──────────────────────────▶ EVENT HUBS                   │
│       │                                                                 │
│       └── NON                                                           │
│             │                                                           │
│             ▼                                                           │
│   Besoin de MESSAGING fiable avec acknowledgment ?                      │
│       │                                                                 │
│       ├── OUI ──────────────────────────▶ SERVICE BUS                  │
│       │                                                                 │
│       └── NON                                                           │
│             │                                                           │
│             ▼                                                           │
│   Réaction simple à des ÉVÉNEMENTS Azure/Custom ?                       │
│       │                                                                 │
│       └── OUI ──────────────────────────▶ EVENT GRID                   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Combinaisons Courantes

```
Scénario 1: IoT Data Pipeline
┌─────────────────────────────────────────────────────────────────┐
│ IoT Devices → IoT Hub → Event Grid → Function → Event Hubs    │
│                         (routing)    (transform) (streaming)   │
└─────────────────────────────────────────────────────────────────┘

Scénario 2: Order Processing
┌─────────────────────────────────────────────────────────────────┐
│ Web App → Event Grid → Service Bus → Multiple Consumers        │
│          (notification) (reliable)  (inventory, billing, etc.) │
└─────────────────────────────────────────────────────────────────┘

Scénario 3: File Processing
┌─────────────────────────────────────────────────────────────────┐
│ Blob Storage → Event Grid → Function → Results to DB           │
│ (file created)  (trigger)   (process)                          │
└─────────────────────────────────────────────────────────────────┘
```

---

## 📬 Topics et Subscriptions

### System Topics

Les **System Topics** sont créés automatiquement pour les services Azure qui émettent des events.

#### Services Supportés

| Service | Event Types |
|---------|-------------|
| **Blob Storage** | BlobCreated, BlobDeleted, BlobRenamed |
| **Container Registry** | ImagePushed, ImageDeleted, ChartPushed |
| **Event Hubs** | CaptureFileCreated |
| **IoT Hub** | DeviceCreated, DeviceDeleted, DeviceConnected |
| **Key Vault** | SecretNewVersionCreated, CertificateNearExpiry |
| **Resource Groups** | ResourceWriteSuccess, ResourceDeleteSuccess |
| **Service Bus** | ActiveMessagesAvailable, DeadletterMessages |
| **Azure Subscription** | Tous les events ARM |

#### Créer un System Topic

```bash
# Créer un system topic pour Blob Storage
az eventgrid system-topic create \
    --resource-group rg-bigdata \
    --name storage-topic \
    --location westeurope \
    --topic-type Microsoft.Storage.StorageAccounts \
    --source "/subscriptions/{sub}/resourceGroups/rg-bigdata/providers/Microsoft.Storage/storageAccounts/mystorageaccount"

# Lister les types supportés
az eventgrid topic-type list --output table
```

### Custom Topics

Les **Custom Topics** sont créés manuellement pour vos applications.

```bash
# Créer un custom topic
az eventgrid topic create \
    --resource-group rg-bigdata \
    --name orders-topic \
    --location westeurope \
    --input-schema eventgridschema

# Obtenir l'endpoint et la clé
az eventgrid topic show \
    --resource-group rg-bigdata \
    --name orders-topic \
    --query "endpoint" -o tsv

az eventgrid topic key list \
    --resource-group rg-bigdata \
    --name orders-topic \
    --query "key1" -o tsv
```

### Event Subscriptions

```bash
# Subscription vers Azure Function
az eventgrid event-subscription create \
    --name process-images \
    --source-resource-id "/subscriptions/{sub}/resourceGroups/rg-bigdata/providers/Microsoft.Storage/storageAccounts/mystorageaccount" \
    --endpoint "/subscriptions/{sub}/resourceGroups/rg-bigdata/providers/Microsoft.Web/sites/myfunc/functions/ProcessImage" \
    --endpoint-type azurefunction \
    --included-event-types Microsoft.Storage.BlobCreated \
    --subject-begins-with /blobServices/default/containers/images/ \
    --subject-ends-with .jpg

# Subscription vers Webhook
az eventgrid event-subscription create \
    --name webhook-handler \
    --source-resource-id "/subscriptions/{sub}/resourceGroups/rg-bigdata/providers/Microsoft.EventGrid/topics/orders-topic" \
    --endpoint "https://myapp.azurewebsites.net/api/events" \
    --endpoint-type webhook
```

### Event Grid Domains

Les **Domains** permettent de gérer des milliers de topics pour des scénarios multi-tenant.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         EVENT GRID DOMAIN                                │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  Domain Endpoint: https://my-domain.westeurope-1.eventgrid.azure.net    │
│                                                                         │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐         │
│  │  Domain Topic   │  │  Domain Topic   │  │  Domain Topic   │         │
│  │   "tenant-1"    │  │   "tenant-2"    │  │   "tenant-3"    │         │
│  └────────┬────────┘  └────────┬────────┘  └────────┬────────┘         │
│           │                    │                    │                   │
│           ▼                    ▼                    ▼                   │
│       Subscriptions        Subscriptions        Subscriptions           │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

```bash
# Créer un domain
az eventgrid domain create \
    --resource-group rg-bigdata \
    --name my-domain \
    --location westeurope

# Créer un domain topic
az eventgrid domain topic create \
    --resource-group rg-bigdata \
    --domain-name my-domain \
    --name tenant-1
```

---

## 📄 Event Schema

### Event Grid Schema (Default)

```json
{
    "id": "unique-event-id-12345",
    "topic": "/subscriptions/{sub}/resourceGroups/rg/providers/Microsoft.Storage/storageAccounts/storage",
    "subject": "/blobServices/default/containers/images/blobs/photo.jpg",
    "eventType": "Microsoft.Storage.BlobCreated",
    "eventTime": "2024-12-08T10:30:00.0000000Z",
    "data": {
        "api": "PutBlob",
        "clientRequestId": "guid",
        "requestId": "guid",
        "eTag": "0x8D...",
        "contentType": "image/jpeg",
        "contentLength": 524288,
        "blobType": "BlockBlob",
        "url": "https://storage.blob.core.windows.net/images/photo.jpg"
    },
    "dataVersion": "1",
    "metadataVersion": "1"
}
```

### CloudEvents Schema (v1.0)

```json
{
    "specversion": "1.0",
    "id": "unique-event-id-12345",
    "type": "Microsoft.Storage.BlobCreated",
    "source": "/subscriptions/{sub}/resourceGroups/rg/providers/Microsoft.Storage/storageAccounts/storage",
    "subject": "/blobServices/default/containers/images/blobs/photo.jpg",
    "time": "2024-12-08T10:30:00.0000000Z",
    "datacontenttype": "application/json",
    "data": {
        "api": "PutBlob",
        "contentType": "image/jpeg",
        "contentLength": 524288,
        "url": "https://storage.blob.core.windows.net/images/photo.jpg"
    }
}
```

### Custom Event Schema

```json
{
    "myCustomField": "value",
    "anotherField": 123,
    "nestedData": {
        "level1": {
            "level2": "data"
        }
    }
}
```

### Mapping entre Schemas

| Event Grid | CloudEvents |
|------------|-------------|
| `id` | `id` |
| `topic` | `source` |
| `subject` | `subject` |
| `eventType` | `type` |
| `eventTime` | `time` |
| `data` | `data` |
| `dataVersion` | N/A |

### Publier un Event (Python)

```python
from azure.eventgrid import EventGridPublisherClient, EventGridEvent
from azure.core.credentials import AzureKeyCredential
import datetime

# Configuration
endpoint = "https://my-topic.westeurope-1.eventgrid.azure.net/api/events"
key = "<access-key>"

client = EventGridPublisherClient(endpoint, AzureKeyCredential(key))

# Créer un event
event = EventGridEvent(
    id="order-12345",
    subject="/orders/new",
    event_type="Order.Created",
    data={
        "orderId": "12345",
        "customerId": "C001",
        "amount": 150.00,
        "items": ["item1", "item2"]
    },
    data_version="1.0",
    event_time=datetime.datetime.now(datetime.timezone.utc)
)

# Publier
client.send([event])
print("Event published!")
```

### Publier avec CloudEvents (Python)

```python
from azure.eventgrid import EventGridPublisherClient
from azure.core.messaging import CloudEvent
from azure.core.credentials import AzureKeyCredential

client = EventGridPublisherClient(
    endpoint,
    AzureKeyCredential(key)
)

event = CloudEvent(
    type="Order.Created",
    source="/myapp/orders",
    data={
        "orderId": "12345",
        "amount": 150.00
    }
)

client.send([event])
```

---

## 🎯 Event Handlers

### Handlers Supportés

| Handler | Type | Use Case |
|---------|------|----------|
| **Azure Functions** | Compute | Traitement serverless |
| **Logic Apps** | Workflow | Orchestration visuelle |
| **Webhooks** | HTTP | Apps externes |
| **Event Hubs** | Streaming | Ingestion haute volume |
| **Service Bus Queues** | Messaging | Traitement fiable |
| **Service Bus Topics** | Messaging | Pub/Sub |
| **Storage Queues** | Messaging | Traitement simple |
| **Hybrid Connections** | Network | On-premises |

### Azure Function Handler

```python
# function_app.py
import azure.functions as func
import logging
import json

app = func.FunctionApp()

@app.function_name(name="ProcessBlobEvent")
@app.event_grid_trigger(arg_name="event")
def process_blob_event(event: func.EventGridEvent):
    logging.info(f"Event ID: {event.id}")
    logging.info(f"Event Type: {event.event_type}")
    logging.info(f"Subject: {event.subject}")
    logging.info(f"Data: {event.get_json()}")
    
    # Process the event
    data = event.get_json()
    blob_url = data.get("url")
    
    # ... process blob ...
    
    return "OK"
```

### Webhook Handler

```python
# Flask webhook handler
from flask import Flask, request, jsonify

app = Flask(__name__)

@app.route('/api/events', methods=['POST', 'OPTIONS'])
def handle_event():
    # Validation handshake
    if request.method == 'OPTIONS':
        # Webhook validation
        validation_header = request.headers.get('Webhook-Request-Callback')
        if validation_header:
            return '', 200, {'Webhook-Allowed-Origin': '*'}
    
    # Handle validation event
    events = request.get_json()
    if events and events[0].get('eventType') == 'Microsoft.EventGrid.SubscriptionValidationEvent':
        validation_code = events[0]['data']['validationCode']
        return jsonify({"validationResponse": validation_code})
    
    # Process actual events
    for event in events:
        print(f"Received event: {event['eventType']}")
        print(f"Subject: {event['subject']}")
        print(f"Data: {event['data']}")
        
        # Process event...
    
    return '', 200

if __name__ == '__main__':
    app.run(port=5000)
```

### Logic App Handler

```json
{
    "definition": {
        "$schema": "https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#",
        "triggers": {
            "When_a_blob_is_created": {
                "type": "ApiConnectionWebhook",
                "inputs": {
                    "subscribe": {
                        "method": "POST",
                        "uri": "@{listCallbackUrl()}"
                    }
                }
            }
        },
        "actions": {
            "Process_Event": {
                "type": "Compose",
                "inputs": "@triggerBody()"
            }
        }
    }
}
```

---

## 🔍 Filtering

### Types de Filtres

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         FILTERING OPTIONS                                │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  1. EVENT TYPE FILTERING                                                │
│  ───────────────────────                                                │
│     Filtre sur le type d'événement                                      │
│     Ex: Microsoft.Storage.BlobCreated                                   │
│                                                                         │
│  2. SUBJECT FILTERING                                                   │
│  ────────────────────                                                   │
│     ├── Subject Begins With: /blobServices/default/containers/images/  │
│     └── Subject Ends With: .jpg                                         │
│                                                                         │
│  3. ADVANCED FILTERING                                                  │
│  ─────────────────────                                                  │
│     Filtrage sur les propriétés de data, subject, etc.                 │
│     Opérateurs: StringContains, NumberIn, IsNotNull, etc.              │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Event Type Filtering

```bash
# Filtrer uniquement BlobCreated
az eventgrid event-subscription create \
    --name blob-created-only \
    --source-resource-id "/subscriptions/.../storageAccounts/storage" \
    --endpoint "https://myfunction.azurewebsites.net/api/process" \
    --included-event-types Microsoft.Storage.BlobCreated
```

### Subject Filtering

```bash
# Filtrer par préfixe et suffixe de subject
az eventgrid event-subscription create \
    --name images-jpg-only \
    --source-resource-id "/subscriptions/.../storageAccounts/storage" \
    --endpoint "https://myfunction.azurewebsites.net/api/process" \
    --subject-begins-with /blobServices/default/containers/images/ \
    --subject-ends-with .jpg
```

### Advanced Filtering

| Opérateur | Description | Types Supportés |
|-----------|-------------|-----------------|
| `NumberIn` | Valeur dans la liste | Number |
| `NumberNotIn` | Valeur pas dans liste | Number |
| `NumberLessThan` | < valeur | Number |
| `NumberGreaterThan` | > valeur | Number |
| `NumberLessThanOrEquals` | <= valeur | Number |
| `NumberGreaterThanOrEquals` | >= valeur | Number |
| `BoolEquals` | == boolean | Boolean |
| `StringIn` | String dans liste | String |
| `StringNotIn` | String pas dans liste | String |
| `StringBeginsWith` | Commence par | String |
| `StringEndsWith` | Termine par | String |
| `StringContains` | Contient | String |
| `IsNullOrUndefined` | Est null/undefined | Any |
| `IsNotNull` | N'est pas null | Any |

### Exemples Advanced Filtering

```bash
# Filtrer via fichier JSON
cat > filter.json << 'EOF'
[
    {
        "operatorType": "StringContains",
        "key": "subject",
        "values": ["images", "photos"]
    },
    {
        "operatorType": "NumberGreaterThan",
        "key": "data.contentLength",
        "value": 10000
    },
    {
        "operatorType": "StringEndsWith",
        "key": "data.url",
        "values": [".jpg", ".png", ".gif"]
    }
]
EOF

az eventgrid event-subscription create \
    --name advanced-filter-sub \
    --source-resource-id "/subscriptions/.../storageAccounts/storage" \
    --endpoint "https://myfunction.azurewebsites.net/api/process" \
    --advanced-filter @filter.json
```

### Filtering sur Nested Data

```json
// Event data
{
    "data": {
        "order": {
            "amount": 150.00,
            "priority": "high",
            "customer": {
                "tier": "premium"
            }
        }
    }
}

// Filter
[
    {
        "operatorType": "NumberGreaterThan",
        "key": "data.order.amount",
        "value": 100
    },
    {
        "operatorType": "StringIn",
        "key": "data.order.customer.tier",
        "values": ["premium", "enterprise"]
    }
]
```

---

## 🔄 Delivery et Retry

### Retry Policy

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         RETRY POLICY                                     │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  Tentative    Délai                                                     │
│  ─────────    ─────                                                     │
│      1        Immédiat                                                  │
│      2        10 secondes                                               │
│      3        30 secondes                                               │
│      4        1 minute                                                  │
│      5        5 minutes                                                 │
│      6        10 minutes                                                │
│      7        30 minutes                                                │
│      8        1 heure                                                   │
│      ...      (exponential backoff)                                     │
│     Max       24 heures (configurable)                                  │
│                                                                         │
│  Après expiration → Dead-letter (si configuré)                          │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Configuration Retry

```bash
# Configurer retry policy
az eventgrid event-subscription create \
    --name my-subscription \
    --source-resource-id "..." \
    --endpoint "https://..." \
    --max-delivery-attempts 10 \
    --event-ttl 1440  # minutes (24h max)
```

### Dead-Letter

```bash
# Configurer dead-letter vers Blob Storage
az eventgrid event-subscription create \
    --name my-subscription \
    --source-resource-id "..." \
    --endpoint "https://..." \
    --deadletter-endpoint "/subscriptions/{sub}/resourceGroups/rg/providers/Microsoft.Storage/storageAccounts/storage/blobServices/default/containers/deadletter"
```

### Codes de Réponse

| Code | Signification | Action Event Grid |
|------|---------------|-------------------|
| `200-299` | Succès | Event marqué livré |
| `400` | Bad Request | Pas de retry |
| `401` | Unauthorized | Pas de retry |
| `403` | Forbidden | Pas de retry |
| `404` | Not Found | Retry |
| `408` | Timeout | Retry |
| `413` | Payload too large | Pas de retry |
| `429` | Too many requests | Retry |
| `500-599` | Server Error | Retry |

### Batching

```bash
# Configurer batching pour la livraison
az eventgrid event-subscription create \
    --name batched-subscription \
    --source-resource-id "..." \
    --endpoint "https://..." \
    --max-events-per-batch 50 \
    --preferred-batch-size-in-kilobytes 64
```

---

## 🔒 Sécurité

### Authentification des Sources

| Méthode | Description |
|---------|-------------|
| **Access Key** | Clé partagée (key1, key2) |
| **SAS Token** | Token avec expiration |
| **Azure AD** | Managed Identity ou Service Principal |

### Authentification des Handlers

| Méthode | Description |
|---------|-------------|
| **Webhook Validation** | Handshake de validation |
| **Azure AD** | Token dans header Authorization |
| **Access Key** | Clé dans query string ou header |

### Webhook Validation

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    WEBHOOK VALIDATION FLOW                               │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  1. Event Grid envoie un SubscriptionValidationEvent                    │
│                                                                         │
│     POST /api/events                                                    │
│     {                                                                   │
│       "eventType": "Microsoft.EventGrid.SubscriptionValidationEvent",  │
│       "data": {                                                        │
│         "validationCode": "abc123...",                                 │
│         "validationUrl": "https://..."                                 │
│       }                                                                │
│     }                                                                   │
│                                                                         │
│  2. Le webhook répond avec le code                                      │
│                                                                         │
│     Response 200:                                                       │
│     {                                                                   │
│       "validationResponse": "abc123..."                                │
│     }                                                                   │
│                                                                         │
│  3. Ou visite validationUrl (méthode alternative)                       │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### RBAC Roles

| Role | Description |
|------|-------------|
| `EventGrid Contributor` | Gérer topics et subscriptions |
| `EventGrid Data Sender` | Publier des events |
| `EventGrid EventSubscription Contributor` | Gérer subscriptions |
| `EventGrid EventSubscription Reader` | Lire subscriptions |

### Private Endpoints

```bash
# Créer un private endpoint pour Event Grid topic
az network private-endpoint create \
    --resource-group rg-bigdata \
    --name pe-eventgrid \
    --vnet-name my-vnet \
    --subnet private-endpoints \
    --private-connection-resource-id "/subscriptions/.../topics/my-topic" \
    --group-id topic \
    --connection-name pec-eventgrid
```

---

## 💻 CLI et Commandes

### Topics

```bash
# Créer un custom topic
az eventgrid topic create \
    --resource-group rg-bigdata \
    --name my-topic \
    --location westeurope

# Lister les topics
az eventgrid topic list --resource-group rg-bigdata -o table

# Obtenir les clés
az eventgrid topic key list \
    --resource-group rg-bigdata \
    --name my-topic

# Régénérer une clé
az eventgrid topic key regenerate \
    --resource-group rg-bigdata \
    --name my-topic \
    --key-name key1
```

### System Topics

```bash
# Créer un system topic
az eventgrid system-topic create \
    --resource-group rg-bigdata \
    --name storage-events \
    --location westeurope \
    --topic-type Microsoft.Storage.StorageAccounts \
    --source "/subscriptions/{sub}/resourceGroups/rg/providers/Microsoft.Storage/storageAccounts/storage"

# Lister les types de topics système disponibles
az eventgrid topic-type list -o table
```

### Event Subscriptions

```bash
# Créer une subscription
az eventgrid event-subscription create \
    --name my-subscription \
    --source-resource-id "/subscriptions/.../topics/my-topic" \
    --endpoint "https://myfunction.azurewebsites.net/api/events" \
    --endpoint-type webhook

# Lister les subscriptions
az eventgrid event-subscription list \
    --source-resource-id "/subscriptions/.../topics/my-topic" \
    -o table

# Voir les détails
az eventgrid event-subscription show \
    --name my-subscription \
    --source-resource-id "/subscriptions/.../topics/my-topic"

# Supprimer
az eventgrid event-subscription delete \
    --name my-subscription \
    --source-resource-id "/subscriptions/.../topics/my-topic"
```

### Domains

```bash
# Créer un domain
az eventgrid domain create \
    --resource-group rg-bigdata \
    --name my-domain \
    --location westeurope

# Créer un domain topic
az eventgrid domain topic create \
    --resource-group rg-bigdata \
    --domain-name my-domain \
    --name tenant-1

# Subscription sur domain topic
az eventgrid event-subscription create \
    --name tenant1-handler \
    --source-resource-id "/subscriptions/.../domains/my-domain/topics/tenant-1" \
    --endpoint "https://..."
```

---

## ✅ Bonnes Pratiques

### 1. Design de Topics

```
Topic Design Patterns:

┌─────────────────────────────────────────────────────────────────────────┐
│                                                                         │
│  1. SINGLE TOPIC PER EVENT SOURCE                                       │
│     └── Simple, direct, facile à gérer                                  │
│     └── Ex: Un topic pour Blob Storage, un pour IoT Hub                │
│                                                                         │
│  2. DOMAIN FOR MULTI-TENANT                                             │
│     └── Un domain topic par tenant                                      │
│     └── Milliers de topics possibles                                    │
│                                                                         │
│  3. TOPIC PER BOUNDED CONTEXT                                           │
│     └── DDD approach                                                    │
│     └── Ex: orders-topic, inventory-topic, shipping-topic              │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### 2. Idempotent Handlers

```python
# ✅ Handler idempotent
def handle_event(event):
    event_id = event['id']
    
    # Vérifier si déjà traité
    if event_already_processed(event_id):
        return "Already processed"
    
    # Traiter l'event
    process_event(event)
    
    # Marquer comme traité
    mark_event_processed(event_id)
    
    return "OK"

# ❌ Handler non-idempotent (problématique avec retries)
def handle_event(event):
    # Incrémente à chaque appel - duplications possibles!
    increment_counter(event['data']['item'])
    return "OK"
```

### 3. Error Handling

```python
def handle_event(event):
    try:
        # Traitement
        result = process_event(event)
        return result, 200
    
    except ValidationError as e:
        # Erreur de validation - pas de retry
        log.error(f"Validation error: {e}")
        return str(e), 400
    
    except TransientError as e:
        # Erreur temporaire - retry souhaité
        log.warning(f"Transient error: {e}")
        return str(e), 503
    
    except Exception as e:
        # Erreur inattendue
        log.error(f"Unexpected error: {e}")
        return "Internal error", 500
```

### 4. Monitoring et Dead-Letter

```bash
# Toujours configurer dead-letter pour debug
az eventgrid event-subscription create \
    --name my-subscription \
    --source-resource-id "..." \
    --endpoint "https://..." \
    --deadletter-endpoint "/subscriptions/.../containers/deadletter"
```

### 5. Security

```
Security Checklist:

□ Utiliser Azure AD au lieu des clés quand possible
□ Rotation régulière des clés d'accès
□ Private endpoints pour les topics sensibles
□ Webhook validation obligatoire
□ RBAC avec principe du moindre privilège
□ Chiffrement des données sensibles dans les events
```

---

## ❌ Erreurs Courantes

### 1. Webhook Validation Failed

```
Error: Webhook validation handshake failed.
```

**Solution:**
```python
# S'assurer que le handler répond correctement
@app.route('/api/events', methods=['POST', 'OPTIONS'])
def handle():
    events = request.get_json()
    
    # Gérer la validation
    if events[0].get('eventType') == 'Microsoft.EventGrid.SubscriptionValidationEvent':
        code = events[0]['data']['validationCode']
        return jsonify({"validationResponse": code})
    
    # ... reste du traitement
```

### 2. Event Delivery Failed

```
Error: EventGridEvent could not be delivered.
```

**Causes & Solutions:**
- **Endpoint indisponible**: Vérifier l'URL et la disponibilité
- **Timeout**: Augmenter le timeout du handler
- **Auth failed**: Vérifier les credentials

### 3. Topic Not Found

```
Error: The topic 'xxx' was not found.
```

**Solution:**
```bash
# Vérifier que le topic existe
az eventgrid topic show --name my-topic --resource-group rg

# Pour system topics, vérifier la source
az eventgrid system-topic list --resource-group rg
```

### 4. Filter Mismatch

```
Symptom: Events not being delivered despite matching filters
```

**Debug:**
```bash
# Vérifier les filtres configurés
az eventgrid event-subscription show \
    --name my-sub \
    --source-resource-id "..." \
    --query "filter"

# Comparer avec l'event réel
```

### 5. Rate Limiting

```
Error: Rate limit exceeded for the topic.
```

**Solutions:**
- Distribuer la charge sur plusieurs topics
- Utiliser Event Grid Domains
- Implémenter backoff côté publisher

---

## 📊 Monitoring

### Métriques Importantes

| Métrique | Description | Alerte Si |
|----------|-------------|-----------|
| `PublishSuccessCount` | Events publiés avec succès | Drop soudain |
| `PublishFailCount` | Échecs de publication | > 0 |
| `DeliverySuccessCount` | Livraisons réussies | Divergence avec publish |
| `DeliveryFailCount` | Échecs de livraison | > threshold |
| `DroppedEventCount` | Events supprimés | > 0 |
| `MatchedEventCount` | Events matchant les filtres | - |
| `DeadLetteredCount` | Events en dead-letter | > 0 |
| `DestinationProcessingDurationInMs` | Latence de traitement | > SLA |

### Alertes Recommandées

```bash
# Alerte sur échecs de livraison
az monitor metrics alert create \
    --name "eventgrid-delivery-failures" \
    --resource "/subscriptions/{sub}/resourceGroups/rg/providers/Microsoft.EventGrid/topics/my-topic" \
    --condition "total DeliveryFailCount > 0" \
    --window-size 5m \
    --action-group ag-alerts

# Alerte sur dead-letter
az monitor metrics alert create \
    --name "eventgrid-deadletter" \
    --resource "..." \
    --condition "total DeadLetteredCount > 0" \
    --window-size 15m \
    --action-group ag-alerts
```

### Diagnostic Logs

```bash
# Activer les logs de diagnostic
az monitor diagnostic-settings create \
    --resource "/subscriptions/{sub}/resourceGroups/rg/providers/Microsoft.EventGrid/topics/my-topic" \
    --name "eventgrid-diagnostics" \
    --logs '[
        {"category": "DeliveryFailures", "enabled": true},
        {"category": "PublishFailures", "enabled": true}
    ]' \
    --metrics '[{"category": "AllMetrics", "enabled": true}]' \
    --workspace "{workspace-id}"
```

---

## 📝 Checklist Entretien

```
┌─────────────────────────────────────────────────────────────────────────┐
│                 CHECKLIST ENTRETIEN EVENT GRID                           │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  CONCEPTS DE BASE:                                                       │
│  □ Qu'est-ce qu'Event Grid ?                                            │
│    → Service de routage d'événements pour architectures event-driven    │
│  □ Event Grid vs Event Hubs vs Service Bus ?                            │
│    → Grid = routing, Hubs = streaming, Bus = messaging                  │
│  □ System Topic vs Custom Topic ?                                       │
│    → System = services Azure, Custom = applications                     │
│                                                                          │
│  ARCHITECTURE:                                                           │
│  □ Composants principaux ?                                              │
│    → Topics, Subscriptions, Events, Handlers                            │
│  □ Qu'est-ce qu'un Domain ?                                             │
│    → Conteneur pour milliers de topics (multi-tenant)                   │
│  □ Pattern Fan-out ?                                                    │
│    → Un event → plusieurs subscriptions → plusieurs handlers            │
│                                                                          │
│  EVENTS:                                                                 │
│  □ Schemas supportés ?                                                  │
│    → Event Grid Schema, CloudEvents v1.0, Custom                        │
│  □ Propriétés obligatoires ?                                            │
│    → id, type, source/topic, subject, time, data                        │
│                                                                          │
│  FILTERING:                                                              │
│  □ Types de filtres ?                                                   │
│    → Event type, Subject (begins/ends), Advanced (operators)            │
│  □ Opérateurs Advanced Filter ?                                         │
│    → StringContains, NumberGreaterThan, IsNotNull, etc.                │
│                                                                          │
│  DELIVERY:                                                               │
│  □ Retry policy ?                                                       │
│    → Exponential backoff, max 24h, configurable                         │
│  □ Dead-letter ?                                                        │
│    → Stockage des events non livrés (Blob)                              │
│  □ Garanties de livraison ?                                             │
│    → At-least-once (handlers doivent être idempotents)                  │
│                                                                          │
│  HANDLERS:                                                               │
│  □ Types de handlers ?                                                  │
│    → Functions, Logic Apps, Webhooks, Event Hubs, Service Bus           │
│  □ Webhook validation ?                                                 │
│    → Handshake avec validationCode                                      │
│                                                                          │
│  SÉCURITÉ:                                                               │
│  □ Méthodes d'authentification ?                                        │
│    → Access Keys, SAS, Azure AD                                         │
│  □ Private Endpoints ?                                                  │
│    → Oui, pour accès privé                                              │
│                                                                          │
│  PRICING:                                                                │
│  □ Modèle de pricing ?                                                  │
│    → Per operation (premier million gratuit)                            │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Ressources

| Ressource | Lien |
|-----------|------|
| Documentation officielle | [docs.microsoft.com/azure/event-grid](https://docs.microsoft.com/azure/event-grid) |
| Event Types Reference | [docs.microsoft.com/event-grid/event-schema](https://docs.microsoft.com/azure/event-grid/event-schema) |
| CloudEvents Spec | [cloudevents.io](https://cloudevents.io/) |
| Pricing | [azure.microsoft.com/pricing/details/event-grid](https://azure.microsoft.com/pricing/details/event-grid/) |
| SDK Python | [pypi.org/project/azure-eventgrid](https://pypi.org/project/azure-eventgrid/) |

---

<div align="center">

**Event Grid = Le "glue" des architectures event-driven Azure 🔔**

</div>