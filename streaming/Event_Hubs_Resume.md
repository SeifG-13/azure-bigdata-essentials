# 📨 Azure Event Hubs - Guide Complet

> **Service de streaming de données en temps réel à l'échelle du cloud**

[![Azure](https://img.shields.io/badge/Azure-Event%20Hubs-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/services/event-hubs/)

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Concepts Clés](#-concepts-clés)
- [Architecture](#-architecture)
- [Kafka vs Event Hubs](#-kafka-vs-event-hubs)
- [Partitionnement](#-partitionnement)
- [Consumer Groups](#-consumer-groups)
- [Capture](#-capture)
- [Protocoles et SDK](#-protocoles-et-sdk)
- [Tiers et Pricing](#-tiers-et-pricing)
- [CLI et Commandes](#-cli-et-commandes)
- [Bonnes Pratiques](#-bonnes-pratiques)
- [Erreurs Courantes](#-erreurs-courantes)
- [Monitoring](#-monitoring)
- [Checklist Entretien](#-checklist-entretien)

---

## 🎯 Vue d'ensemble

### Qu'est-ce qu'Azure Event Hubs ?

Azure Event Hubs est un **service de streaming Big Data** et d'**ingestion d'événements** entièrement managé. Il peut recevoir et traiter des **millions d'événements par seconde** avec une faible latence.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         AZURE EVENT HUBS                                │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│   ┌──────────┐    ┌──────────────────────┐    ┌──────────────────┐     │
│   │ IoT      │───▶│                      │───▶│ Stream Analytics │     │
│   │ Devices  │    │                      │    └──────────────────┘     │
│   └──────────┘    │                      │                              │
│                   │    EVENT HUB         │    ┌──────────────────┐     │
│   ┌──────────┐    │    ┌──┬──┬──┬──┐    │───▶│ Azure Functions  │     │
│   │ Apps     │───▶│    │P0│P1│P2│P3│    │    └──────────────────┘     │
│   │          │    │    └──┴──┴──┴──┘    │                              │
│   └──────────┘    │    (Partitions)      │    ┌──────────────────┐     │
│                   │                      │───▶│ Databricks/Spark │     │
│   ┌──────────┐    │                      │    └──────────────────┘     │
│   │ Services │───▶│                      │                              │
│   │          │    └──────────────────────┘    ┌──────────────────┐     │
│   └──────────┘              │                 │ Capture → Storage│     │
│                             └────────────────▶│ (ADLS/Blob)      │     │
│                                               └──────────────────┘     │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Cas d'Usage

| Cas d'Usage | Description |
|-------------|-------------|
| **Télémétrie IoT** | Collecte de données de millions de capteurs |
| **Logs Applicatifs** | Centralisation des logs en temps réel |
| **Clickstream** | Analyse du comportement utilisateur |
| **Transactions** | Traitement de flux de transactions financières |
| **Gaming** | Events de jeux en temps réel |
| **Anomaly Detection** | Détection de fraude en streaming |

### Caractéristiques Principales

| Caractéristique | Valeur |
|-----------------|--------|
| **Throughput** | Millions d'events/seconde |
| **Latence** | < 10ms (P99) |
| **Rétention** | 1-90 jours (Standard), illimitée (Dedicated) |
| **Partitions** | 1-32 (Standard), jusqu'à 2000 (Dedicated) |
| **Taille Message** | 1 MB (Standard), 1 MB (Premium/Dedicated) |
| **Protocoles** | AMQP, Kafka, HTTPS |

---

## 🔑 Concepts Clés

### Hiérarchie des Ressources

```
Subscription
    └── Resource Group
            └── Event Hubs Namespace          ← Conteneur logique
                    ├── Event Hub 1           ← Équivalent Topic Kafka
                    │       ├── Partition 0
                    │       ├── Partition 1
                    │       └── Partition N
                    ├── Event Hub 2
                    └── Event Hub N
```

### Terminologie

| Terme Event Hubs | Équivalent Kafka | Description |
|------------------|------------------|-------------|
| **Namespace** | Cluster | Conteneur pour plusieurs Event Hubs |
| **Event Hub** | Topic | Flux d'événements nommé |
| **Partition** | Partition | Sous-ensemble ordonné d'événements |
| **Consumer Group** | Consumer Group | Vue isolée du flux |
| **Event** | Message/Record | Unité de données |
| **Partition Key** | Message Key | Clé de routage vers partition |
| **Offset** | Offset | Position dans la partition |

### Anatomie d'un Event

```json
{
  "body": "Payload des données (bytes)",
  "properties": {
    "custom-property-1": "value1",
    "custom-property-2": "value2"
  },
  "systemProperties": {
    "x-opt-sequence-number": 12345,
    "x-opt-offset": "98765",
    "x-opt-enqueued-time": "2024-12-08T10:30:00Z",
    "x-opt-partition-key": "device-001"
  }
}
```

### Propriétés Système Importantes

| Propriété | Description |
|-----------|-------------|
| `SequenceNumber` | Numéro séquentiel unique par partition |
| `Offset` | Position en bytes dans la partition |
| `EnqueuedTime` | Timestamp d'arrivée dans Event Hub |
| `PartitionKey` | Clé utilisée pour le routage |

---

## 🏗️ Architecture

### Architecture Interne

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                        EVENT HUBS NAMESPACE                                  │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                              │
│  ┌─────────────────────────────────────────────────────────────────────┐    │
│  │                         EVENT HUB "orders"                           │    │
│  ├─────────────────────────────────────────────────────────────────────┤    │
│  │                                                                      │    │
│  │   Partition 0    Partition 1    Partition 2    Partition 3          │    │
│  │   ┌─────────┐    ┌─────────┐    ┌─────────┐    ┌─────────┐         │    │
│  │   │ ████████│    │ ██████  │    │ █████   │    │ ███████ │         │    │
│  │   │ ████████│    │ ██████  │    │ █████   │    │ ███████ │         │    │
│  │   │ ████████│    │ ██████  │    │ █████   │    │ ███████ │         │    │
│  │   │    ↓    │    │    ↓    │    │    ↓    │    │    ↓    │         │    │
│  │   │  HEAD   │    │  HEAD   │    │  HEAD   │    │  HEAD   │         │    │
│  │   └─────────┘    └─────────┘    └─────────┘    └─────────┘         │    │
│  │                                                                      │    │
│  │   ◄──────────────── Retention Period (1-90 days) ──────────────►    │    │
│  │                                                                      │    │
│  └─────────────────────────────────────────────────────────────────────┘    │
│                                                                              │
│  ┌────────────────────────┐    ┌────────────────────────┐                   │
│  │  Consumer Group: $Default│    │  Consumer Group: analytics│               │
│  │  ┌──┐ ┌──┐ ┌──┐ ┌──┐   │    │  ┌──┐ ┌──┐ ┌──┐ ┌──┐   │               │
│  │  │C1│ │C2│ │C3│ │C4│   │    │  │A1│ │A2│ │A3│ │A4│   │               │
│  │  └──┘ └──┘ └──┘ └──┘   │    │  └──┘ └──┘ └──┘ └──┘   │               │
│  └────────────────────────┘    └────────────────────────┘                   │
│                                                                              │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Flux de Données

```
                    PRODUCERS                          CONSUMERS
                    ─────────                          ─────────
                         │                                  │
            ┌────────────┼────────────┐                    │
            │            │            │                    │
            ▼            ▼            ▼                    │
       ┌─────────┐  ┌─────────┐  ┌─────────┐              │
       │Producer1│  │Producer2│  │Producer3│              │
       └────┬────┘  └────┬────┘  └────┬────┘              │
            │            │            │                    │
            │   Partition Key Routing │                    │
            │            │            │                    │
            ▼            ▼            ▼                    │
    ┌───────────────────────────────────────┐             │
    │           GATEWAY / INGRESS           │             │
    │     (Load Balancing & Auth)           │             │
    └───────────────────┬───────────────────┘             │
                        │                                  │
    ┌───────────────────▼───────────────────┐             │
    │              BROKER NODES              │             │
    │   ┌─────┐  ┌─────┐  ┌─────┐  ┌─────┐  │             │
    │   │ P0  │  │ P1  │  │ P2  │  │ P3  │  │             │
    │   └──┬──┘  └──┬──┘  └──┬──┘  └──┬──┘  │             │
    └──────┼────────┼────────┼────────┼─────┘             │
           │        │        │        │                    │
           └────────┴────────┴────────┘                    │
                        │                                  │
                        ▼                                  │
           ┌────────────────────────┐                     │
           │   Consumer Group       │◄────────────────────┘
           │   (Offset Management)  │
           └────────────────────────┘
```

---

## 🔄 Kafka vs Event Hubs

### Tableau Comparatif

| Aspect | Apache Kafka | Azure Event Hubs |
|--------|--------------|------------------|
| **Type** | Open Source, Self-managed | PaaS, Fully managed |
| **Protocole** | Kafka Protocol | AMQP, Kafka, HTTPS |
| **Partitions** | Illimité | 32 (Standard), 2000 (Dedicated) |
| **Rétention** | Configurable | 1-90 jours |
| **Réplication** | Configurable (RF) | Automatique (3 copies) |
| **Consumer Groups** | Illimité | 20 (Standard), illimité (Premium) |
| **Transactions** | Oui | Non natif |
| **Compaction** | Oui | Non |
| **Schema Registry** | Confluent SR | Azure Schema Registry |
| **Maintenance** | Manual | Azure managed |

### Compatibilité Kafka

Event Hubs expose un **endpoint Kafka** permettant d'utiliser les clients Kafka existants :

```python
# Configuration Kafka client pour Event Hubs
kafka_config = {
    'bootstrap.servers': '<namespace>.servicebus.windows.net:9093',
    'security.protocol': 'SASL_SSL',
    'sasl.mechanism': 'PLAIN',
    'sasl.username': '$ConnectionString',
    'sasl.password': '<connection-string>',
    'client.id': 'my-app'
}
```

### Limitations Kafka sur Event Hubs

| Feature Kafka | Support Event Hubs |
|---------------|-------------------|
| Produce/Consume | ✅ Supporté |
| Consumer Groups | ✅ Supporté |
| Compression | ✅ GZIP, Snappy, LZ4 |
| Transactions | ❌ Non supporté |
| Log Compaction | ❌ Non supporté |
| Exactly-Once | ⚠️ Partiel (idempotent producer) |
| Admin API | ⚠️ Limité |

---

## 📊 Partitionnement

### Concepts de Partitionnement

```
                          EVENT HUB
                              │
              ┌───────────────┼───────────────┐
              │               │               │
              ▼               ▼               ▼
         ┌─────────┐    ┌─────────┐    ┌─────────┐
         │Partition│    │Partition│    │Partition│
         │    0    │    │    1    │    │    2    │
         └─────────┘    └─────────┘    └─────────┘
              │               │               │
              ▼               ▼               ▼
         Events avec    Events avec    Events avec
         PK hash % 3    PK hash % 3    PK hash % 3
            = 0            = 1            = 2
```

### Stratégies de Partition Key

| Stratégie | Cas d'Usage | Exemple |
|-----------|-------------|---------|
| **Par Device/User** | IoT, User Activity | `device-id`, `user-id` |
| **Par Région** | Données géographiques | `region-eu`, `region-us` |
| **Par Tenant** | Multi-tenant apps | `tenant-123` |
| **Round Robin** | Distribution égale | Pas de partition key |
| **Par Time Bucket** | Time-series | `2024-12-08-10` |

### Code Exemple - Envoi avec Partition Key

```python
from azure.eventhub import EventHubProducerClient, EventData

producer = EventHubProducerClient.from_connection_string(
    conn_str="<connection-string>",
    eventhub_name="orders"
)

# Avec Partition Key (même clé → même partition)
event_data_batch = producer.create_batch(partition_key="customer-123")
event_data_batch.add(EventData('{"order_id": 1, "amount": 100}'))
producer.send_batch(event_data_batch)

# Vers une partition spécifique
event_data_batch = producer.create_batch(partition_id="0")
event_data_batch.add(EventData('{"order_id": 2, "amount": 200}'))
producer.send_batch(event_data_batch)

# Round-robin (pas de clé)
event_data_batch = producer.create_batch()
event_data_batch.add(EventData('{"order_id": 3, "amount": 300}'))
producer.send_batch(event_data_batch)
```

### Recommandations Nombre de Partitions

| Volume d'Events | Partitions Recommandées |
|-----------------|-------------------------|
| < 1 MB/s | 2-4 |
| 1-10 MB/s | 4-8 |
| 10-100 MB/s | 8-16 |
| > 100 MB/s | 16-32 (ou Premium/Dedicated) |

---

## 👥 Consumer Groups

### Concept

Un **Consumer Group** est une vue du flux d'événements. Chaque consumer group maintient ses propres offsets.

```
                    EVENT HUB (4 partitions)
                    ┌──┬──┬──┬──┐
                    │P0│P1│P2│P3│
                    └┬─┴┬─┴┬─┴┬─┘
                     │  │  │  │
         ┌───────────┴──┴──┴──┴───────────┐
         │                                 │
         ▼                                 ▼
┌─────────────────────┐         ┌─────────────────────┐
│ Consumer Group:     │         │ Consumer Group:     │
│ "$Default"          │         │ "analytics"         │
├─────────────────────┤         ├─────────────────────┤
│ Offset P0: 1000     │         │ Offset P0: 500      │
│ Offset P1: 2500     │         │ Offset P1: 2500     │
│ Offset P2: 1800     │         │ Offset P2: 1000     │
│ Offset P3: 3200     │         │ Offset P3: 2000     │
└─────────────────────┘         └─────────────────────┘
         │                                 │
    ┌────┴────┐                      ┌────┴────┐
    │         │                      │         │
    ▼         ▼                      ▼         ▼
┌───────┐ ┌───────┐              ┌───────┐ ┌───────┐
│App 1  │ │App 2  │              │Spark  │ │Spark  │
│Instance│ │Instance│             │Worker1│ │Worker2│
└───────┘ └───────┘              └───────┘ └───────┘
```

### Limites par Tier

| Tier | Consumer Groups Max |
|------|---------------------|
| Basic | 1 ($Default uniquement) |
| Standard | 20 |
| Premium | 100 |
| Dedicated | Illimité |

### Checkpointing

Le **checkpointing** sauvegarde la position (offset) du consumer :

```python
from azure.eventhub import EventHubConsumerClient
from azure.eventhub.extensions.checkpointstoreblob import BlobCheckpointStore

# Checkpoint Store dans Blob Storage
checkpoint_store = BlobCheckpointStore.from_connection_string(
    "<storage-connection-string>",
    container_name="checkpoints"
)

consumer = EventHubConsumerClient.from_connection_string(
    conn_str="<eventhub-connection-string>",
    consumer_group="analytics",
    eventhub_name="orders",
    checkpoint_store=checkpoint_store
)

async def on_event(partition_context, event):
    print(f"Received: {event.body_as_str()}")
    # Checkpoint après traitement
    await partition_context.update_checkpoint(event)

consumer.receive(on_event=on_event)
```

---

## 💾 Capture

### Qu'est-ce que Capture ?

**Event Hubs Capture** permet de sauvegarder automatiquement les events vers Azure Blob Storage ou Data Lake Gen2 au format **Avro**.

```
                    EVENT HUB
                        │
            ┌───────────┴───────────┐
            │                       │
            ▼                       ▼
    ┌───────────────┐       ┌───────────────┐
    │   Real-time   │       │   Capture     │
    │   Consumers   │       │   (Automatic) │
    └───────────────┘       └───────┬───────┘
                                    │
                                    ▼
                    ┌───────────────────────────┐
                    │  Azure Blob / ADLS Gen2   │
                    │                           │
                    │  /{namespace}/{eventhub}/ │
                    │  {partition}/{year}/      │
                    │  {month}/{day}/{hour}/    │
                    │  {minute}/{second}.avro   │
                    └───────────────────────────┘
```

### Configuration Capture

| Paramètre | Description | Valeurs |
|-----------|-------------|---------|
| **Time Window** | Intervalle de capture | 60-900 secondes |
| **Size Window** | Taille avant capture | 10-524288 MB |
| **Format** | Format de sortie | Avro uniquement |
| **Destination** | Stockage cible | Blob Storage, ADLS Gen2 |

### Naming Convention

```
{Namespace}/{EventHub}/{PartitionId}/{Year}/{Month}/{Day}/{Hour}/{Minute}/{Second}
```

Exemple :
```
eh-crypto-ns/crypto-prices/0/2024/12/08/10/30/45.avro
```

### Activation via CLI

```bash
# Activer Capture vers Blob Storage
az eventhubs eventhub update \
    --resource-group rg-bigdata \
    --namespace-name eh-namespace \
    --name my-eventhub \
    --enable-capture true \
    --capture-interval 300 \
    --capture-size-limit 314572800 \
    --destination-name EventHubArchive.AzureBlockBlob \
    --storage-account mystorageaccount \
    --blob-container capture-container \
    --archive-name-format "{Namespace}/{EventHub}/{PartitionId}/{Year}/{Month}/{Day}/{Hour}/{Minute}/{Second}"
```

---

## 🔌 Protocoles et SDK

### Protocoles Supportés

| Protocole | Port | Cas d'Usage |
|-----------|------|-------------|
| **AMQP** | 5671 (TLS) | SDK natif Azure, performance optimale |
| **AMQP WebSocket** | 443 | Traversée firewall |
| **Kafka** | 9093 | Migration depuis Kafka |
| **HTTPS** | 443 | REST API, debugging |

### SDK Disponibles

| Langage | Package |
|---------|---------|
| Python | `azure-eventhub` |
| .NET | `Azure.Messaging.EventHubs` |
| Java | `azure-messaging-eventhubs` |
| JavaScript | `@azure/event-hubs` |
| Go | `github.com/Azure/azure-event-hubs-go` |

### Exemple Python - Producer

```python
import asyncio
from azure.eventhub.aio import EventHubProducerClient
from azure.eventhub import EventData
import json

async def send_events():
    producer = EventHubProducerClient.from_connection_string(
        conn_str="Endpoint=sb://<namespace>.servicebus.windows.net/;SharedAccessKeyName=send;SharedAccessKey=<key>",
        eventhub_name="orders"
    )
    
    async with producer:
        # Créer un batch
        event_data_batch = await producer.create_batch()
        
        # Ajouter des events
        for i in range(100):
            event = EventData(json.dumps({
                "order_id": i,
                "amount": 100.50,
                "timestamp": "2024-12-08T10:30:00Z"
            }))
            event.properties = {"type": "order", "priority": "high"}
            event_data_batch.add(event)
        
        # Envoyer le batch
        await producer.send_batch(event_data_batch)
        print("Batch sent!")

asyncio.run(send_events())
```

### Exemple Python - Consumer

```python
import asyncio
from azure.eventhub.aio import EventHubConsumerClient

async def on_event(partition_context, event):
    print(f"Partition: {partition_context.partition_id}")
    print(f"Offset: {event.offset}")
    print(f"Sequence: {event.sequence_number}")
    print(f"Data: {event.body_as_str()}")
    print("---")

async def receive_events():
    consumer = EventHubConsumerClient.from_connection_string(
        conn_str="<connection-string>",
        consumer_group="$Default",
        eventhub_name="orders"
    )
    
    async with consumer:
        await consumer.receive(
            on_event=on_event,
            starting_position="-1",  # Début du stream
            # starting_position="@latest",  # Nouveaux events uniquement
        )

asyncio.run(receive_events())
```

---

## 💰 Tiers et Pricing

### Comparaison des Tiers

| Feature | Basic | Standard | Premium | Dedicated |
|---------|-------|----------|---------|-----------|
| **Throughput Units** | 1 | 1-40 | 1-16 PU | CU based |
| **Partitions/Hub** | 32 | 32 | 100 | 2000 |
| **Consumer Groups** | 1 | 20 | 100 | Illimité |
| **Message Size** | 256 KB | 1 MB | 1 MB | 1 MB |
| **Retention** | 1 jour | 7 jours max | 90 jours | 90 jours |
| **Capture** | ❌ | ✅ | ✅ | ✅ |
| **Kafka Support** | ❌ | ✅ | ✅ | ✅ |
| **Private Link** | ❌ | ❌ | ✅ | ✅ |
| **Zone Redundant** | ❌ | ❌ | ✅ | ✅ |
| **BYOK** | ❌ | ❌ | ✅ | ✅ |

### Throughput Units (TU)

| Métrique | Par TU |
|----------|--------|
| **Ingress** | 1 MB/s ou 1000 events/s |
| **Egress** | 2 MB/s ou 4096 events/s |

### Auto-Inflate

```bash
# Activer Auto-Inflate (scale automatique des TUs)
az eventhubs namespace update \
    --resource-group rg-bigdata \
    --name eh-namespace \
    --enable-auto-inflate true \
    --maximum-throughput-units 20
```

### Estimation Coûts

| Tier | Prix Base (~) | TU/PU Price |
|------|---------------|-------------|
| Basic | $11/mois | N/A |
| Standard | $22/mois | ~$22/TU/mois |
| Premium | $1000+/mois | ~$1000/PU/mois |
| Dedicated | $5000+/mois | Par CU |

---

## 💻 CLI et Commandes

### Gestion du Namespace

```bash
# Créer un namespace
az eventhubs namespace create \
    --resource-group rg-bigdata \
    --name eh-namespace \
    --location westeurope \
    --sku Standard \
    --capacity 2

# Lister les namespaces
az eventhubs namespace list --resource-group rg-bigdata -o table

# Obtenir les détails
az eventhubs namespace show \
    --resource-group rg-bigdata \
    --name eh-namespace

# Mettre à jour (ajouter TUs)
az eventhubs namespace update \
    --resource-group rg-bigdata \
    --name eh-namespace \
    --capacity 4
```

### Gestion des Event Hubs

```bash
# Créer un Event Hub
az eventhubs eventhub create \
    --resource-group rg-bigdata \
    --namespace-name eh-namespace \
    --name orders \
    --partition-count 4 \
    --message-retention 7

# Lister les Event Hubs
az eventhubs eventhub list \
    --resource-group rg-bigdata \
    --namespace-name eh-namespace \
    -o table

# Obtenir les détails
az eventhubs eventhub show \
    --resource-group rg-bigdata \
    --namespace-name eh-namespace \
    --name orders

# Supprimer
az eventhubs eventhub delete \
    --resource-group rg-bigdata \
    --namespace-name eh-namespace \
    --name orders
```

### Gestion des Consumer Groups

```bash
# Créer un consumer group
az eventhubs eventhub consumer-group create \
    --resource-group rg-bigdata \
    --namespace-name eh-namespace \
    --eventhub-name orders \
    --name analytics

# Lister
az eventhubs eventhub consumer-group list \
    --resource-group rg-bigdata \
    --namespace-name eh-namespace \
    --eventhub-name orders \
    -o table
```

### Gestion des Authorization Rules

```bash
# Créer une règle d'autorisation (SAS Policy)
az eventhubs eventhub authorization-rule create \
    --resource-group rg-bigdata \
    --namespace-name eh-namespace \
    --eventhub-name orders \
    --name send-policy \
    --rights Send

# Obtenir les clés
az eventhubs eventhub authorization-rule keys list \
    --resource-group rg-bigdata \
    --namespace-name eh-namespace \
    --eventhub-name orders \
    --name send-policy

# Régénérer une clé
az eventhubs eventhub authorization-rule keys renew \
    --resource-group rg-bigdata \
    --namespace-name eh-namespace \
    --eventhub-name orders \
    --name send-policy \
    --key PrimaryKey
```

---

## ✅ Bonnes Pratiques

### 1. Design des Partitions

```
✅ DO:
├── Choisir une partition key avec haute cardinalité
├── Éviter les hot partitions
├── Planifier le nombre de partitions selon le throughput
└── Utiliser des clés qui groupent logiquement les events

❌ DON'T:
├── Utiliser des partition keys avec faible cardinalité
├── Changer le nombre de partitions en production
└── Envoyer tous les events vers une seule partition
```

### 2. Gestion des Erreurs

```python
from azure.eventhub import EventHubProducerClient
from azure.eventhub.exceptions import EventHubError
import time

def send_with_retry(producer, events, max_retries=3):
    for attempt in range(max_retries):
        try:
            batch = producer.create_batch()
            for event in events:
                batch.add(event)
            producer.send_batch(batch)
            return True
        except EventHubError as e:
            if attempt < max_retries - 1:
                wait_time = 2 ** attempt  # Exponential backoff
                print(f"Retry {attempt + 1} après {wait_time}s: {e}")
                time.sleep(wait_time)
            else:
                raise
    return False
```

### 3. Batching Efficace

```python
# ✅ Bon - Utiliser des batches
batch = producer.create_batch()
for event in events:
    try:
        batch.add(event)
    except ValueError:  # Batch plein
        producer.send_batch(batch)
        batch = producer.create_batch()
        batch.add(event)
producer.send_batch(batch)

# ❌ Mauvais - Envoyer un par un
for event in events:
    producer.send(event)  # Très lent!
```

### 4. Checkpointing Approprié

```
Checkpoint Strategies:

┌─────────────────────────────────────────────────────────────┐
│                                                             │
│  1. After Each Event (At-least-once, safe but slow)        │
│     └── event → process → checkpoint                        │
│                                                             │
│  2. After N Events (Better performance)                     │
│     └── 100 events → process all → checkpoint               │
│                                                             │
│  3. Time-based (Balance)                                    │
│     └── process events → checkpoint every 30s               │
│                                                             │
│  4. After Batch (Performance focused)                       │
│     └── batch → process all → checkpoint                    │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

### 5. Sécurité

```bash
# Utiliser des SAS Policies avec droits minimaux
# Producer: Send only
az eventhubs eventhub authorization-rule create \
    --rights Send \
    --name producer-policy

# Consumer: Listen only
az eventhubs eventhub authorization-rule create \
    --rights Listen \
    --name consumer-policy

# Admin: Manage (si nécessaire)
az eventhubs eventhub authorization-rule create \
    --rights Manage Send Listen \
    --name admin-policy
```

---

## ❌ Erreurs Courantes

### 1. QuotaExceeded

```
Error: The messaging entity 'eh-namespace:eventhub:orders' 
has reached its quota limit.
```

**Causes:**
- Dépassement du nombre de TUs
- Trop de messages en attente

**Solutions:**
```bash
# Augmenter les TUs
az eventhubs namespace update \
    --name eh-namespace \
    --capacity 4

# Activer Auto-Inflate
az eventhubs namespace update \
    --name eh-namespace \
    --enable-auto-inflate true \
    --maximum-throughput-units 20
```

### 2. ServerBusy

```
Error: The server is busy. Please retry after some time.
```

**Solutions:**
- Implémenter exponential backoff
- Réduire le taux d'envoi
- Passer au tier Premium/Dedicated

### 3. ReceiverDisconnected

```
Error: New receiver with higher epoch connected.
```

**Cause:** Deux consumers avec le même consumer group/partition

**Solution:** 
```python
# Utiliser EventProcessorClient pour le load balancing automatique
from azure.eventhub import EventHubConsumerClient

client = EventHubConsumerClient.from_connection_string(
    conn_str="...",
    consumer_group="mygroup",
    eventhub_name="orders"
)
# Le client gère automatiquement la distribution des partitions
```

### 4. Authorization Failed

```
Error: 401 Unauthorized
```

**Solutions:**
```bash
# Vérifier les droits de la policy
az eventhubs eventhub authorization-rule show \
    --resource-group rg-bigdata \
    --namespace-name eh-namespace \
    --eventhub-name orders \
    --name my-policy

# Régénérer les clés si compromises
az eventhubs eventhub authorization-rule keys renew \
    --key PrimaryKey
```

---

## 📊 Monitoring

### Métriques Importantes

| Métrique | Description | Alerte Si |
|----------|-------------|-----------|
| `IncomingMessages` | Messages reçus | - |
| `OutgoingMessages` | Messages envoyés | - |
| `IncomingBytes` | Bytes reçus | > 80% TU capacity |
| `OutgoingBytes` | Bytes envoyés | > 80% TU capacity |
| `ThrottledRequests` | Requêtes limitées | > 0 |
| `ServerErrors` | Erreurs serveur | > 0 |
| `UserErrors` | Erreurs client | Trend montante |
| `CaptureBacklog` | Retard capture | > 1 hour |

### Diagnostic Logs

```bash
# Activer les logs de diagnostic
az monitor diagnostic-settings create \
    --resource "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.EventHub/namespaces/{ns}" \
    --name "eh-diagnostics" \
    --logs '[{"category": "OperationalLogs", "enabled": true}]' \
    --metrics '[{"category": "AllMetrics", "enabled": true}]' \
    --workspace "{log-analytics-workspace-id}"
```

### Alertes Recommandées

```bash
# Alerte sur throttling
az monitor metrics alert create \
    --name "eventhub-throttling" \
    --resource-group rg-bigdata \
    --scopes "/subscriptions/{sub}/resourceGroups/rg-bigdata/providers/Microsoft.EventHub/namespaces/eh-namespace" \
    --condition "total ThrottledRequests > 0" \
    --window-size 5m \
    --evaluation-frequency 1m \
    --action-group ag-alerts
```

---

## 📝 Checklist Entretien

### Questions Types

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    CHECKLIST ENTRETIEN EVENT HUBS                        │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  CONCEPTS DE BASE:                                                       │
│  □ Qu'est-ce qu'Event Hubs ?                                            │
│    → Service de streaming Big Data managé                                │
│  □ Différence avec Service Bus ?                                        │
│    → Event Hubs = streaming, Service Bus = messaging                    │
│  □ Qu'est-ce qu'un namespace ?                                          │
│    → Conteneur logique pour plusieurs Event Hubs                        │
│                                                                          │
│  ARCHITECTURE:                                                           │
│  □ Qu'est-ce qu'une partition ?                                         │
│    → Sous-ensemble ordonné d'events pour parallélisme                   │
│  □ Qu'est-ce qu'un consumer group ?                                     │
│    → Vue isolée du flux avec ses propres offsets                        │
│  □ Comment fonctionne le partitionnement ?                              │
│    → Hash de partition key % nombre de partitions                       │
│                                                                          │
│  KAFKA COMPATIBILITY:                                                    │
│  □ Event Hubs supporte-t-il Kafka ?                                     │
│    → Oui, endpoint Kafka natif (port 9093)                              │
│  □ Limitations vs Kafka natif ?                                         │
│    → Pas de transactions, pas de compaction                             │
│                                                                          │
│  PERFORMANCE:                                                            │
│  □ Qu'est-ce qu'un Throughput Unit ?                                    │
│    → 1 TU = 1 MB/s ingress, 2 MB/s egress                              │
│  □ Comment optimiser le throughput ?                                    │
│    → Batching, compression, bon nombre de partitions                    │
│                                                                          │
│  FIABILITÉ:                                                              │
│  □ Garanties de livraison ?                                             │
│    → At-least-once par défaut                                           │
│  □ Qu'est-ce que Capture ?                                              │
│    → Sauvegarde automatique vers Blob/ADLS en Avro                     │
│  □ Comment gérer les offsets ?                                          │
│    → Checkpointing vers Blob Storage                                    │
│                                                                          │
│  SÉCURITÉ:                                                               │
│  □ Mécanismes d'authentification ?                                      │
│    → SAS, Azure AD (RBAC)                                               │
│  □ Droits possibles sur une policy ?                                    │
│    → Send, Listen, Manage                                               │
│                                                                          │
│  MONITORING:                                                             │
│  □ Métriques clés à surveiller ?                                        │
│    → ThrottledRequests, IncomingBytes, ServerErrors                     │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

### Scénarios Pratiques

| Scénario | Solution |
|----------|----------|
| Migration depuis Kafka | Utiliser endpoint Kafka (port 9093) |
| Besoin de rétention longue | Activer Capture vers ADLS |
| Hot partition | Revoir la partition key strategy |
| Throttling fréquent | Augmenter TUs ou passer Premium |
| Multi-consumer indépendants | Créer plusieurs consumer groups |

---

## 🔗 Ressources

| Ressource | Lien |
|-----------|------|
| Documentation officielle | [docs.microsoft.com/azure/event-hubs](https://docs.microsoft.com/azure/event-hubs) |
| Pricing Calculator | [azure.microsoft.com/pricing/calculator](https://azure.microsoft.com/pricing/calculator/) |
| SDK Python | [github.com/Azure/azure-sdk-for-python](https://github.com/Azure/azure-sdk-for-python) |
| Kafka Migration Guide | [docs.microsoft.com/azure/event-hubs/event-hubs-for-kafka-ecosystem-overview](https://docs.microsoft.com/azure/event-hubs/event-hubs-for-kafka-ecosystem-overview) |

---

<div align="center">

**Event Hubs = Kafka Managé sur Azure 🚀**

</div>