# ⚡ Azure Stream Analytics - Guide Complet

> **Service de traitement de flux en temps réel avec SQL**

[![Azure](https://img.shields.io/badge/Azure-Stream%20Analytics-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/services/stream-analytics/)

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Concepts Clés](#-concepts-clés)
- [Architecture](#-architecture)
- [Stream Analytics Query Language](#-stream-analytics-query-language-saql)
- [Windowing Functions](#-windowing-functions)
- [Inputs et Outputs](#-inputs-et-outputs)
- [Reference Data](#-reference-data)
- [Garanties et Ordering](#-garanties-et-ordering)
- [Scaling et Performance](#-scaling-et-performance)
- [Déploiement](#-déploiement)
- [Bonnes Pratiques](#-bonnes-pratiques)
- [Erreurs Courantes](#-erreurs-courantes)
- [Monitoring](#-monitoring)
- [Checklist Entretien](#-checklist-entretien)

---

## 🎯 Vue d'ensemble

### Qu'est-ce qu'Azure Stream Analytics ?

Azure Stream Analytics (ASA) est un **moteur de traitement d'événements en temps réel** entièrement managé. Il permet d'analyser et de transformer des flux de données avec un **langage SQL familier**.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                     AZURE STREAM ANALYTICS                              │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│   INPUTS                    PROCESSING                    OUTPUTS       │
│   ──────                    ──────────                    ───────       │
│                                                                         │
│   ┌──────────────┐    ┌─────────────────────┐    ┌──────────────┐      │
│   │ Event Hubs   │───▶│                     │───▶│ SQL Database │      │
│   └──────────────┘    │                     │    └──────────────┘      │
│                       │    SQL QUERY        │                          │
│   ┌──────────────┐    │                     │    ┌──────────────┐      │
│   │ IoT Hub      │───▶│  SELECT ...        │───▶│ Blob Storage │      │
│   └──────────────┘    │  FROM input        │    └──────────────┘      │
│                       │  WHERE ...         │                          │
│   ┌──────────────┐    │  GROUP BY          │    ┌──────────────┐      │
│   │ Blob Storage │───▶│  TumblingWindow()  │───▶│ Power BI     │      │
│   └──────────────┘    │                     │    └──────────────┘      │
│                       │                     │                          │
│   ┌──────────────┐    │                     │    ┌──────────────┐      │
│   │ Kafka        │───▶│                     │───▶│ Cosmos DB    │      │
│   └──────────────┘    └─────────────────────┘    └──────────────┘      │
│                              ▲                                         │
│                              │                                         │
│                    ┌─────────┴─────────┐                               │
│                    │  Reference Data   │                               │
│                    │  (Blob/SQL DB)    │                               │
│                    └───────────────────┘                               │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Cas d'Usage

| Cas d'Usage | Description | Exemple |
|-------------|-------------|---------|
| **IoT Analytics** | Analyse de données capteurs | Température moyenne par bâtiment |
| **Fraud Detection** | Détection d'anomalies | Transactions suspectes en temps réel |
| **Clickstream** | Analyse comportement web | Sessions utilisateurs actives |
| **Log Analytics** | Traitement de logs | Alertes sur erreurs critiques |
| **Social Monitoring** | Analyse réseaux sociaux | Trending topics Twitter |
| **Predictive Maintenance** | Maintenance prédictive | Alertes équipements défaillants |

### Caractéristiques Principales

| Caractéristique | Description |
|-----------------|-------------|
| **Langage** | SQL-like (T-SQL compatible) |
| **Latence** | Sub-seconde à quelques secondes |
| **Garantie** | At-least-once, Exactly-once (vers certaines sorties) |
| **Scaling** | 1-192 Streaming Units |
| **Intégration** | Event Hubs, IoT Hub, Blob, Cosmos DB, SQL, etc. |
| **ML Integration** | Azure Machine Learning, JavaScript UDF |

### Comparaison avec Autres Solutions

| Feature | Stream Analytics | Spark Streaming | Flink |
|---------|------------------|-----------------|-------|
| **Langage** | SQL | Scala/Python/Java | Java/Scala |
| **Gestion** | PaaS (Managé) | IaaS/PaaS | IaaS |
| **Latence** | ~1s | ~seconds | ~ms |
| **Complexité** | Faible | Moyenne | Élevée |
| **ML Support** | Azure ML | MLlib | FlinkML |
| **Prix** | Par SU | Par cluster | Par cluster |

---

## 🔑 Concepts Clés

### Anatomie d'un Job Stream Analytics

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    STREAM ANALYTICS JOB                                  │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                         JOB TOPOLOGY                               │  │
│  │                                                                    │  │
│  │   ┌─────────┐      ┌─────────────┐      ┌─────────┐              │  │
│  │   │  INPUT  │─────▶│    QUERY    │─────▶│  OUTPUT │              │  │
│  │   │(stream) │      │   (SQL)     │      │(sink)   │              │  │
│  │   └─────────┘      └─────────────┘      └─────────┘              │  │
│  │        │                  ▲                                       │  │
│  │        │           ┌──────┴──────┐                                │  │
│  │        │           │  REFERENCE  │                                │  │
│  │        │           │    DATA     │                                │  │
│  │        │           └─────────────┘                                │  │
│  │        │                                                          │  │
│  │        └──── Event Time vs Processing Time                        │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  JOB SETTINGS:                                                          │
│  ├── Streaming Units (SU): 1-192                                       │
│  ├── Output Error Policy: Stop/Drop/Retry                              │
│  ├── Event Ordering Policy: Adjust/Drop                                │
│  └── Late Arrival Tolerance: 0s - 21 days                              │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Terminologie

| Terme | Description |
|-------|-------------|
| **Job** | Unité de déploiement contenant inputs, query, outputs |
| **Streaming Unit (SU)** | Unité de compute/mémoire pour le traitement |
| **Input** | Source de données (Event Hub, IoT Hub, Blob) |
| **Output** | Destination des résultats |
| **Reference Data** | Données statiques pour enrichissement (lookup) |
| **Event Time** | Timestamp de l'événement à la source |
| **Processing Time** | Timestamp de traitement par ASA |
| **Watermark** | Progression du temps d'événement |
| **Late Event** | Événement arrivant après la fenêtre |

### Event Time vs Processing Time

```
                    Event Time (quand c'est arrivé dans la source)
                              │
    ──────────────────────────┼──────────────────────────────────►
    10:00    10:01    10:02   │  10:03    10:04    10:05
                              │
                              │
                              │      Processing Time (quand ASA traite)
                              │              │
    ──────────────────────────┼──────────────┼──────────────────►
                              │     10:03:05 │
                              │              │
                              │              │
                        Late Event!         Current
                        (arrivé 3:05        Processing
                         pour event         Position
                         de 10:02)
```

---

## 🏗️ Architecture

### Architecture Interne

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    STREAM ANALYTICS ARCHITECTURE                         │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│                         ┌─────────────────┐                             │
│                         │   INPUT ADAPTER │                             │
│                         │  ┌───────────┐  │                             │
│                         │  │Event Hub  │  │                             │
│                         │  │Deserialize│  │                             │
│                         │  └───────────┘  │                             │
│                         └────────┬────────┘                             │
│                                  │                                      │
│                                  ▼                                      │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                    STREAMING ENGINE                                │  │
│  │  ┌─────────────────────────────────────────────────────────────┐  │  │
│  │  │                    QUERY PLAN                                │  │  │
│  │  │                                                              │  │  │
│  │  │   ┌──────────┐    ┌──────────┐    ┌──────────┐             │  │  │
│  │  │   │  Source  │───▶│  Filter  │───▶│  Window  │             │  │  │
│  │  │   │  Scan    │    │  (WHERE) │    │  (GROUP) │             │  │  │
│  │  │   └──────────┘    └──────────┘    └────┬─────┘             │  │  │
│  │  │                                        │                    │  │  │
│  │  │                                        ▼                    │  │  │
│  │  │                               ┌──────────────┐              │  │  │
│  │  │                               │  Aggregate   │              │  │  │
│  │  │                               │  (SUM, AVG)  │              │  │  │
│  │  │                               └──────────────┘              │  │  │
│  │  │                                                              │  │  │
│  │  └─────────────────────────────────────────────────────────────┘  │  │
│  │                                                                    │  │
│  │  ┌────────────────┐    ┌────────────────┐    ┌────────────────┐  │  │
│  │  │ Watermark      │    │ State          │    │ Checkpoint     │  │  │
│  │  │ Manager        │    │ Store          │    │ Manager        │  │  │
│  │  └────────────────┘    └────────────────┘    └────────────────┘  │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                  │                                      │
│                                  ▼                                      │
│                         ┌─────────────────┐                             │
│                         │  OUTPUT ADAPTER │                             │
│                         │  ┌───────────┐  │                             │
│                         │  │ Serialize │  │                             │
│                         │  │ & Write   │  │                             │
│                         │  └───────────┘  │                             │
│                         └─────────────────┘                             │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Streaming Units (SU)

Les **Streaming Units** combinent CPU, mémoire et throughput :

| SU | CPU | Mémoire | Throughput Estimé |
|----|-----|---------|-------------------|
| 1 | Partagé | ~1.5 GB | ~1 MB/s |
| 3 | Partagé | ~4.5 GB | ~3 MB/s |
| 6 | 1 core | ~9 GB | ~6 MB/s |
| 12 | 2 cores | ~18 GB | ~12 MB/s |
| 24 | 4 cores | ~36 GB | ~24 MB/s |
| 48+ | Multi-node | - | Scale-out |

---

## 📝 Stream Analytics Query Language (SAQL)

### Syntaxe de Base

```sql
-- Structure générale
SELECT
    <colonnes>,
    <aggregations>,
    <fonctions>
FROM
    <input_stream>
    [TIMESTAMP BY <event_time_column>]
WHERE
    <conditions>
GROUP BY
    <partition_keys>,
    <window_function>
HAVING
    <aggregate_conditions>
INTO
    <output>
```

### Exemples de Queries

#### 1. Pass-through Simple

```sql
-- Tous les events sans transformation
SELECT
    *
INTO
    [output-blob]
FROM
    [input-eventhub]
```

#### 2. Filtrage et Projection

```sql
-- Filtrer et sélectionner des colonnes
SELECT
    deviceId,
    temperature,
    humidity,
    EventEnqueuedUtcTime as eventTime
INTO
    [output-sql]
FROM
    [input-iothub]
WHERE
    temperature > 30
    AND deviceType = 'sensor'
```

#### 3. Aggregation avec Window

```sql
-- Moyenne par minute
SELECT
    deviceId,
    AVG(temperature) as avgTemp,
    MAX(temperature) as maxTemp,
    MIN(temperature) as minTemp,
    COUNT(*) as eventCount,
    System.Timestamp() as windowEnd
INTO
    [output-powerbi]
FROM
    [input-eventhub]
TIMESTAMP BY eventTime
GROUP BY
    deviceId,
    TumblingWindow(minute, 1)
```

#### 4. JOIN avec Reference Data

```sql
-- Enrichissement avec données statiques
SELECT
    s.deviceId,
    s.temperature,
    r.deviceName,
    r.location,
    r.threshold
INTO
    [output-cosmosdb]
FROM
    [input-stream] s
    JOIN [reference-devices] r ON s.deviceId = r.deviceId
WHERE
    s.temperature > r.threshold
```

#### 5. JOIN entre Streams

```sql
-- Corrélation de deux flux
SELECT
    o.orderId,
    o.customerId,
    p.paymentId,
    p.amount,
    DATEDIFF(second, o, p) as processingTime
INTO
    [output-analytics]
FROM
    [orders-stream] o
    JOIN [payments-stream] p
    ON o.orderId = p.orderId
    AND DATEDIFF(minute, o, p) BETWEEN 0 AND 15
```

#### 6. Pattern Matching avec LAG

```sql
-- Détecter les changements de température
SELECT
    deviceId,
    temperature as currentTemp,
    LAG(temperature, 1) OVER (PARTITION BY deviceId LIMIT DURATION(minute, 5)) as previousTemp,
    temperature - LAG(temperature, 1) OVER (PARTITION BY deviceId LIMIT DURATION(minute, 5)) as tempChange
INTO
    [output-alerts]
FROM
    [input-sensors]
WHERE
    ABS(temperature - LAG(temperature, 1) OVER (PARTITION BY deviceId LIMIT DURATION(minute, 5))) > 10
```

### Fonctions Intégrées

| Catégorie | Fonctions |
|-----------|-----------|
| **Aggregate** | AVG, COUNT, SUM, MIN, MAX, STDEV, VAR, CollectTop |
| **Date/Time** | DATEADD, DATEDIFF, DATENAME, DATEPART, DAY, MONTH, YEAR |
| **String** | CONCAT, LEN, LOWER, UPPER, SUBSTRING, TRIM, REPLACE |
| **Conversion** | CAST, TRY_CAST, CONVERT |
| **Analytic** | LAG, LEAD, FIRST, LAST, ISFIRST, ISLAST |
| **Array** | GetArrayElement, GetArrayElements, GetArrayLength |
| **Record** | GetRecordPropertyValue, GetRecordProperties |
| **Geospatial** | CreatePoint, CreatePolygon, ST_DISTANCE, ST_WITHIN |
| **ML** | AnomalyDetection_SpikeAndDip, AnomalyDetection_ChangePoint |

---

## ⏱️ Windowing Functions

### Types de Windows

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         WINDOWING FUNCTIONS                              │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  1. TUMBLING WINDOW (Non-overlapping, Fixed size)                       │
│  ────────────────────────────────────────────────                       │
│                                                                         │
│     Events: ──●──●─●──────●●●─────●────●─●──────────────►              │
│                                                                         │
│     Windows: |═════════|═════════|═════════|═════════|                  │
│               Window 1   Window 2   Window 3   Window 4                 │
│               0-5min     5-10min    10-15min   15-20min                 │
│                                                                         │
│  2. HOPPING WINDOW (Overlapping, Fixed size + hop)                      │
│  ──────────────────────────────────────────────────                     │
│                                                                         │
│     Events: ──●──●─●──────●●●─────●────●─●──────────────►              │
│                                                                         │
│     Windows: |═══════════════|                                          │
│                  |═══════════════|                                      │
│                      |═══════════════|                                  │
│               Size: 10min, Hop: 5min                                    │
│                                                                         │
│  3. SLIDING WINDOW (Event-triggered, Fixed duration)                    │
│  ──────────────────────────────────────────────────                     │
│                                                                         │
│     Events: ──●──●─●──────●●●─────●────●─●──────────────►              │
│                  ↓                                                      │
│     Window:     |════════|  (5 minutes looking back)                    │
│                                                                         │
│  4. SESSION WINDOW (Gap-based, Dynamic size)                            │
│  ───────────────────────────────────────────                            │
│                                                                         │
│     Events: ──●●●────────────────●●───●──────────────●●─►              │
│                                                                         │
│     Windows: |════|              |═══════|           |══|               │
│               Session 1           Session 2          Session 3          │
│               (gap > 5min closes session)                               │
│                                                                         │
│  5. SNAPSHOT WINDOW (Point-in-time, System timestamp)                   │
│  ────────────────────────────────────────────────────                   │
│                                                                         │
│     Groups events with identical timestamps                             │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Syntaxe des Windows

#### Tumbling Window

```sql
-- Fenêtre fixe de 5 minutes, non-chevauchante
SELECT
    deviceId,
    AVG(temperature) as avgTemp,
    COUNT(*) as eventCount,
    System.Timestamp() as windowEndTime
FROM input
TIMESTAMP BY eventTime
GROUP BY
    deviceId,
    TumblingWindow(minute, 5)
```

#### Hopping Window

```sql
-- Fenêtre de 10 minutes, saut de 5 minutes (chevauchement)
SELECT
    deviceId,
    AVG(temperature) as avgTemp,
    System.Timestamp() as windowEndTime
FROM input
TIMESTAMP BY eventTime
GROUP BY
    deviceId,
    HoppingWindow(minute, 10, 5)
    -- HoppingWindow(unit, windowSize, hopSize)
```

#### Sliding Window

```sql
-- Fenêtre glissante déclenchée par chaque événement
SELECT
    deviceId,
    AVG(temperature) as avgTempLast5Min
FROM input
TIMESTAMP BY eventTime
GROUP BY
    deviceId,
    SlidingWindow(minute, 5)
HAVING
    COUNT(*) > 3  -- Au moins 3 events dans la fenêtre
```

#### Session Window

```sql
-- Sessions basées sur l'inactivité (gap de 5 minutes)
SELECT
    userId,
    COUNT(*) as pageViews,
    MIN(CAST(eventTime as datetime)) as sessionStart,
    MAX(CAST(eventTime as datetime)) as sessionEnd,
    DATEDIFF(minute, 
        MIN(CAST(eventTime as datetime)), 
        MAX(CAST(eventTime as datetime))) as sessionDurationMinutes
FROM clickstream
TIMESTAMP BY eventTime
GROUP BY
    userId,
    SessionWindow(minute, 5)
```

#### Snapshot Window

```sql
-- Grouper les events avec le même timestamp système
SELECT
    System.Timestamp() as snapshotTime,
    COUNT(*) as simultaneousEvents
FROM input
GROUP BY
    System.Timestamp()
```

### Comparaison des Windows

| Window Type | Use Case | Chevauchement | Taille |
|-------------|----------|---------------|--------|
| **Tumbling** | Rapports périodiques | Non | Fixe |
| **Hopping** | Moving averages | Oui | Fixe |
| **Sliding** | Alertes continues | Oui | Fixe |
| **Session** | User sessions, Bursts | Non | Variable |
| **Snapshot** | Point-in-time | Non | Instant |

---

## 📥 Inputs et Outputs

### Inputs Supportés

| Input | Type | Use Case |
|-------|------|----------|
| **Event Hubs** | Stream | High-volume streaming |
| **IoT Hub** | Stream | IoT device telemetry |
| **Blob Storage** | Stream/Reference | Files, Logs, Reference data |
| **Kafka** | Stream | Migration Kafka |
| **SQL Database** | Reference | Lookup tables |

### Configuration Input Event Hub

```json
{
    "name": "input-eventhub",
    "properties": {
        "type": "Stream",
        "datasource": {
            "type": "Microsoft.ServiceBus/EventHub",
            "properties": {
                "eventHubName": "orders",
                "serviceBusNamespace": "eh-namespace",
                "sharedAccessPolicyName": "listen-policy",
                "consumerGroupName": "$Default"
            }
        },
        "serialization": {
            "type": "Json",
            "properties": {
                "encoding": "UTF8"
            }
        }
    }
}
```

### Outputs Supportés

| Output | Type | Use Case | Garantie |
|--------|------|----------|----------|
| **Blob/ADLS** | Storage | Archive, Data Lake | At-least-once |
| **SQL Database** | Database | Analytics, Reporting | At-least-once |
| **Cosmos DB** | NoSQL | Real-time apps | At-least-once |
| **Event Hubs** | Stream | Chaining pipelines | At-least-once |
| **Power BI** | Visualization | Real-time dashboards | At-least-once |
| **Service Bus** | Messaging | Notifications | At-least-once |
| **Functions** | Compute | Custom logic | At-least-once |
| **Synapse** | Analytics | Data warehouse | At-least-once |

### Configuration Output Cosmos DB

```json
{
    "name": "output-cosmosdb",
    "properties": {
        "datasource": {
            "type": "Microsoft.Storage/DocumentDB",
            "properties": {
                "accountId": "cosmos-account",
                "accountKey": "<key>",
                "database": "iot-data",
                "collectionNamePattern": "telemetry-{date}"
            }
        },
        "serialization": {
            "type": "Json",
            "properties": {
                "format": "LineSeparated"
            }
        }
    }
}
```

---

## 🔗 Reference Data

### Qu'est-ce que Reference Data ?

Les **Reference Data** sont des données statiques ou peu changeantes utilisées pour enrichir les flux avec des **JOINs**.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         REFERENCE DATA JOIN                              │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│   STREAM INPUT                      REFERENCE DATA                      │
│   ────────────                      ──────────────                      │
│   {                                 {                                   │
│     "deviceId": "D001",               "deviceId": "D001",              │
│     "temperature": 32.5,      +       "location": "Building A",        │
│     "timestamp": "..."                "threshold": 30.0,               │
│   }                                   "owner": "Team Alpha"            │
│                                     }                                   │
│                   │                           │                         │
│                   └───────────────────────────┘                         │
│                               │                                         │
│                               ▼                                         │
│                          JOIN RESULT                                    │
│                          ───────────                                    │
│                          {                                              │
│                            "deviceId": "D001",                          │
│                            "temperature": 32.5,                         │
│                            "location": "Building A",                    │
│                            "threshold": 30.0,                           │
│                            "isOverThreshold": true                      │
│                          }                                              │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Sources de Reference Data

| Source | Refresh | Max Size | Use Case |
|--------|---------|----------|----------|
| **Blob Storage** | Manuel ou scheduled | 300 MB | Large lookups |
| **SQL Database** | Scheduled (snapshot) | Illimité | Dynamic lookups |

### Configuration Blob Reference Data

```sql
-- Input configuration
CREATE INPUT [devices-reference] WITH (
    DATA_SOURCE = 'BlobStorage',
    CONTAINER = 'reference-data',
    PATH_PATTERN = 'devices/{date}/{time}/devices.json',
    DATE_FORMAT = 'yyyy-MM-dd',
    TIME_FORMAT = 'HH-mm'
);

-- Usage dans la query
SELECT
    s.deviceId,
    s.temperature,
    r.deviceName,
    r.location
FROM [input-stream] s
JOIN [devices-reference] r ON s.deviceId = r.deviceId
```

### Refresh Pattern pour SQL Reference

```sql
-- Snapshot delta (SQL Database)
-- ASA prend un snapshot périodique

-- Query dans SQL DB pour reference data:
SELECT 
    deviceId,
    deviceName,
    location,
    threshold,
    updatedAt
FROM devices
WHERE isActive = 1
```

---

## ✅ Garanties et Ordering

### Garanties de Livraison

| Niveau | Description | Support ASA |
|--------|-------------|-------------|
| **At-most-once** | Peut perdre des events | ❌ |
| **At-least-once** | Peut dupliquer | ✅ Default |
| **Exactly-once** | Pas de perte ni duplication | ⚠️ Vers certains outputs |

### Exactly-Once vers Certains Outputs

```
Exactly-once supporté:
├── Cosmos DB (avec document ID)
├── Azure SQL (avec UPSERT)
├── PostgreSQL (avec UPSERT)
└── Data Lake Gen2 (avec Delta Lake)

At-least-once:
├── Event Hubs
├── Blob Storage (append mode)
├── Service Bus
└── Power BI
```

### Event Ordering

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         EVENT ORDERING                                   │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  LATE ARRIVAL TOLERANCE                                                 │
│  ──────────────────────                                                 │
│                                                                         │
│     Watermark    Late Tolerance                                         │
│         │        Window                                                 │
│         ▼        ◄────────►                                             │
│  ───────|────────|────────|────────────────────────────►                │
│      10:00    10:00:05  10:00:10                                        │
│                                                                         │
│  Events avec event_time < watermark - tolerance = DROPPED ou ADJUSTED   │
│                                                                         │
│  OUT-OF-ORDER TOLERANCE                                                 │
│  ──────────────────────                                                 │
│                                                                         │
│  Arrival Order:    E3(10:03)  E1(10:01)  E2(10:02)  E4(10:04)          │
│                        │          │          │          │               │
│                        │    ┌─────┴──────────┴──────────┘               │
│                        │    │                                           │
│  Reordered:        E1(10:01)  E2(10:02)  E3(10:03)  E4(10:04)          │
│                                                                         │
│  Events réordonnés dans la fenêtre de tolérance                         │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Configuration Ordering Policy

```json
{
    "eventsOutOfOrderPolicy": "Adjust",  // ou "Drop"
    "eventsOutOfOrderMaxDelayInSeconds": 5,
    "eventsLateArrivalMaxDelayInSeconds": 16,
    "outputErrorPolicy": "Stop"  // ou "Drop"
}
```

---

## 📈 Scaling et Performance

### Parallélisme

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    PARALLELISM IN STREAM ANALYTICS                       │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  EMBARRASSINGLY PARALLEL JOB                                            │
│  ────────────────────────────                                           │
│                                                                         │
│  Input                 ASA                    Output                    │
│  (4 partitions)        (4 SUs)               (4 partitions)            │
│                                                                         │
│  ┌──────┐         ┌──────────┐         ┌──────┐                        │
│  │ P0   │────────▶│   SU0    │────────▶│ P0   │                        │
│  └──────┘         └──────────┘         └──────┘                        │
│  ┌──────┐         ┌──────────┐         ┌──────┐                        │
│  │ P1   │────────▶│   SU1    │────────▶│ P1   │                        │
│  └──────┘         └──────────┘         └──────┘                        │
│  ┌──────┐         ┌──────────┐         ┌──────┐                        │
│  │ P2   │────────▶│   SU2    │────────▶│ P2   │                        │
│  └──────┘         └──────────┘         └──────┘                        │
│  ┌──────┐         ┌──────────┐         ┌──────┐                        │
│  │ P3   │────────▶│   SU3    │────────▶│ P3   │                        │
│  └──────┘         └──────────┘         └──────┘                        │
│                                                                         │
│  Conditions pour "Embarrassingly Parallel":                             │
│  1. Input et Output ont même nombre de partitions                       │
│  2. Query utilise PARTITION BY (compatible partitioning)                │
│  3. Pas de CROSS PARTITION operations                                   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Query Partition

```sql
-- Query parallélisable
SELECT
    deviceId,
    AVG(temperature) as avgTemp
INTO [output-eventhub]
FROM [input-eventhub] PARTITION BY PartitionId
GROUP BY
    deviceId,
    PartitionId,  -- Important!
    TumblingWindow(minute, 1)
```

### Recommandations SU

| Scénario | SU Recommandés |
|----------|----------------|
| Simple pass-through | 1-3 |
| Filtering + projection | 3-6 |
| Aggregations simples | 6-12 |
| JOINs complexes | 12-24 |
| ML/UDF | 24-48 |
| High throughput | 48+ |

### Calcul des SU Nécessaires

```
Throughput souhaité: X MB/s
SU base: ~1 MB/s par SU (query simple)

Facteurs de complexité:
- Query complexe: ×2
- Multiple outputs: ×1.5
- Reference data JOINs: ×1.5
- ML/UDF: ×3

Formule: SU = X × facteurs
Exemple: 10 MB/s avec JOINs = 10 × 1.5 = 15 SU
```

---

## 🚀 Déploiement

### Via Azure CLI

```bash
# Créer un job Stream Analytics
az stream-analytics job create \
    --resource-group rg-bigdata \
    --name asa-iot-analytics \
    --location westeurope \
    --sku Standard \
    --transformation-streaming-units 6 \
    --output-error-policy Drop \
    --events-late-arrival-max-delay 16 \
    --events-out-of-order-max-delay 5 \
    --events-out-of-order-policy Adjust

# Ajouter un input
az stream-analytics input create \
    --resource-group rg-bigdata \
    --job-name asa-iot-analytics \
    --name input-eventhub \
    --type Stream \
    --datasource @input-config.json \
    --serialization @serialization-config.json

# Ajouter un output
az stream-analytics output create \
    --resource-group rg-bigdata \
    --job-name asa-iot-analytics \
    --name output-cosmosdb \
    --datasource @output-config.json

# Démarrer le job
az stream-analytics job start \
    --resource-group rg-bigdata \
    --name asa-iot-analytics \
    --output-start-mode JobStartTime
```

### Via ARM Template

```json
{
    "$schema": "https://schema.management.azure.com/schemas/2019-04-01/deploymentTemplate.json#",
    "contentVersion": "1.0.0.0",
    "resources": [
        {
            "type": "Microsoft.StreamAnalytics/streamingjobs",
            "apiVersion": "2021-10-01-preview",
            "name": "asa-job",
            "location": "[resourceGroup().location]",
            "properties": {
                "sku": {
                    "name": "Standard"
                },
                "eventsOutOfOrderPolicy": "Adjust",
                "eventsOutOfOrderMaxDelayInSeconds": 5,
                "eventsLateArrivalMaxDelayInSeconds": 16,
                "outputErrorPolicy": "Drop",
                "transformation": {
                    "name": "transformation",
                    "properties": {
                        "streamingUnits": 6,
                        "query": "SELECT * INTO [output] FROM [input]"
                    }
                }
            }
        }
    ]
}
```

### CI/CD avec Azure DevOps

```yaml
# azure-pipelines.yml
trigger:
  branches:
    include:
      - main
  paths:
    include:
      - stream-analytics/*

stages:
  - stage: Deploy
    jobs:
      - job: DeployASA
        pool:
          vmImage: 'ubuntu-latest'
        steps:
          - task: AzureCLI@2
            inputs:
              azureSubscription: 'my-subscription'
              scriptType: 'bash'
              scriptLocation: 'inlineScript'
              inlineScript: |
                az stream-analytics job update \
                  --resource-group $(resourceGroup) \
                  --name $(jobName) \
                  --transformation-streaming-units $(streamingUnits)
                
                az stream-analytics job start \
                  --resource-group $(resourceGroup) \
                  --name $(jobName) \
                  --output-start-mode JobStartTime
```

---

## ✅ Bonnes Pratiques

### 1. Design de Query

```sql
-- ✅ BON: Filtrer tôt
SELECT deviceId, temperature
FROM input
WHERE temperature > 30  -- Filtre avant agrégation
GROUP BY deviceId, TumblingWindow(minute, 1)

-- ❌ MAUVAIS: Filtrer tard
SELECT deviceId, AVG(temperature) as avgTemp
FROM input
GROUP BY deviceId, TumblingWindow(minute, 1)
HAVING AVG(temperature) > 30  -- Plus coûteux
```

### 2. Partitionnement

```sql
-- ✅ BON: Utiliser PARTITION BY pour parallélisme
SELECT deviceId, AVG(temperature)
FROM input PARTITION BY PartitionId
GROUP BY deviceId, PartitionId, TumblingWindow(minute, 1)

-- ❌ MAUVAIS: Cross-partition operations
SELECT AVG(temperature)  -- Agrégation globale = pas parallèle
FROM input
GROUP BY TumblingWindow(minute, 1)
```

### 3. Gestion des Late Events

```
Stratégies pour Late Events:

┌─────────────────────────────────────────────────────────────┐
│                                                             │
│  1. ADJUST (Défaut)                                        │
│     └── Late events ajustés au watermark actuel            │
│     └── Données incluses mais avec timestamp modifié       │
│                                                             │
│  2. DROP                                                    │
│     └── Late events supprimés                              │
│     └── Meilleur pour SLAs stricts                         │
│                                                             │
│  3. Separate Late Stream                                    │
│     └── Envoyer late events vers un output séparé          │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

### 4. Testing

```bash
# Tester la query localement avec Visual Studio Code
# Extension: Azure Stream Analytics Tools

# Ou utiliser le portail Azure
# Job → Query → Test query (avec sample data)
```

### 5. Reference Data Best Practices

```
Reference Data Tips:

├── Taille: < 300 MB pour Blob
├── Refresh: Utiliser path patterns pour auto-refresh
│   └── /reference/{date}/{time}/data.json
├── Format: JSON ou CSV
├── Cache: Loaded in memory, plan SU accordingly
└── SQL DB: Pour données dynamiques fréquemment mises à jour
```

---

## ❌ Erreurs Courantes

### 1. Input Deserialization Error

```
Error: Could not deserialize the input event as JSON.
```

**Causes:**
- Format JSON invalide
- Encoding incorrect
- Schema mismatch

**Solution:**
```sql
-- Vérifier le format de l'input
-- Utiliser TRY_CAST pour gérer les erreurs
SELECT
    TRY_CAST(temperature as float) as temp,
    CASE WHEN TRY_CAST(temperature as float) IS NULL 
         THEN 'Invalid' 
         ELSE 'Valid' 
    END as dataQuality
FROM input
```

### 2. Output Write Error

```
Error: Failed to write to output 'output-sql'. 
The specified table does not exist.
```

**Solution:**
- Vérifier que la table/container existe
- Vérifier les permissions
- Vérifier la connexion string

### 3. Late Arrival Watermark Issues

```
Warning: Events are arriving late and being dropped.
```

**Solution:**
```bash
# Augmenter la tolérance
az stream-analytics job update \
    --name asa-job \
    --events-late-arrival-max-delay 60
```

### 4. Memory Exceeded

```
Error: Job exceeded memory limit.
```

**Causes:**
- Trop de state (grandes fenêtres)
- Reference data trop volumineuse
- Pas assez de SU

**Solutions:**
```bash
# Augmenter les SU
az stream-analytics job update \
    --name asa-job \
    --transformation-streaming-units 12

# Ou réduire la taille des fenêtres dans la query
```

### 5. Query Compilation Error

```sql
-- ❌ Erreur: Column non reconnue
SELECT deviceid  -- Case sensitive!
FROM input

-- ✅ Correct
SELECT deviceId
FROM input
```

---

## 📊 Monitoring

### Métriques Clés

| Métrique | Description | Alerte Si |
|----------|-------------|-----------|
| `InputEvents` | Events reçus | Drop soudain |
| `OutputEvents` | Events envoyés | Divergence avec input |
| `RuntimeErrors` | Erreurs d'exécution | > 0 |
| `DroppedOrAdjustedEvents` | Late events | Trend montante |
| `Watermark Delay` | Retard watermark | > threshold |
| `SU % Utilization` | Utilisation CPU/Mémoire | > 80% |
| `Backlogged Input Events` | Events en attente | Croissance |

### Alertes Recommandées

```bash
# Alerte sur erreurs runtime
az monitor metrics alert create \
    --name "asa-runtime-errors" \
    --resource "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.StreamAnalytics/streamingjobs/{job}" \
    --condition "total Errors > 0" \
    --window-size 5m

# Alerte sur SU utilization
az monitor metrics alert create \
    --name "asa-high-su-utilization" \
    --resource "..." \
    --condition "avg SUPercentage > 80" \
    --window-size 15m
```

### Diagnostic Logs

```bash
# Activer les diagnostics
az monitor diagnostic-settings create \
    --resource "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.StreamAnalytics/streamingjobs/{job}" \
    --name "asa-diagnostics" \
    --logs '[{"category": "Execution", "enabled": true}, {"category": "Authoring", "enabled": true}]' \
    --metrics '[{"category": "AllMetrics", "enabled": true}]' \
    --workspace "{workspace-id}"
```

---

## 📝 Checklist Entretien

```
┌─────────────────────────────────────────────────────────────────────────┐
│               CHECKLIST ENTRETIEN STREAM ANALYTICS                       │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  CONCEPTS DE BASE:                                                       │
│  □ Qu'est-ce que Stream Analytics ?                                     │
│    → Service de traitement de flux en temps réel avec SQL               │
│  □ Différence avec Spark Streaming ?                                    │
│    → ASA = SQL, managé, simple | Spark = code, flexible, complexe       │
│  □ Qu'est-ce qu'un Streaming Unit ?                                     │
│    → Unité de compute (CPU + mémoire + throughput)                      │
│                                                                          │
│  WINDOWING:                                                              │
│  □ Types de windows ?                                                   │
│    → Tumbling, Hopping, Sliding, Session, Snapshot                      │
│  □ Différence Tumbling vs Hopping ?                                     │
│    → Tumbling = non-chevauchant, Hopping = chevauchant                  │
│  □ Quand utiliser Session Window ?                                      │
│    → User sessions, détection d'inactivité                              │
│                                                                          │
│  QUERY:                                                                  │
│  □ Syntaxe de base ?                                                    │
│    → SELECT...FROM...WHERE...GROUP BY...window()                        │
│  □ Comment faire un JOIN avec reference data ?                          │
│    → JOIN [ref] r ON stream.key = r.key                                 │
│  □ TIMESTAMP BY ?                                                       │
│    → Spécifie la colonne event time pour windowing                      │
│                                                                          │
│  TIMING:                                                                 │
│  □ Event Time vs Processing Time ?                                      │
│    → Event time = quand créé, Processing = quand traité                 │
│  □ Late Events ?                                                        │
│    → Events arrivant après la fenêtre (watermark)                       │
│  □ Watermark ?                                                          │
│    → Marqueur de progression du event time                              │
│                                                                          │
│  GARANTIES:                                                              │
│  □ Garantie de livraison ?                                              │
│    → At-least-once (default), Exactly-once vers certains outputs        │
│  □ Comment gérer les duplications ?                                     │
│    → Idempotent outputs, deduplication dans la query                    │
│                                                                          │
│  SCALING:                                                                │
│  □ Comment scaler ?                                                     │
│    → Augmenter SU, paralléliser avec PARTITION BY                       │
│  □ Embarrassingly Parallel ?                                            │
│    → Input/output partitions alignés, query compatible                  │
│                                                                          │
│  INPUTS/OUTPUTS:                                                         │
│  □ Inputs supportés ?                                                   │
│    → Event Hubs, IoT Hub, Blob Storage, Kafka                           │
│  □ Outputs supportés ?                                                  │
│    → SQL, Cosmos DB, Blob, Power BI, Event Hubs, Functions              │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Ressources

| Ressource | Lien |
|-----------|------|
| Documentation officielle | [docs.microsoft.com/azure/stream-analytics](https://docs.microsoft.com/azure/stream-analytics) |
| Query Language Reference | [docs.microsoft.com/stream-analytics-query](https://docs.microsoft.com/stream-analytics-query/stream-analytics-query-language-reference) |
| Patterns & Solutions | [github.com/Azure/azure-stream-analytics](https://github.com/Azure/azure-stream-analytics) |
| VS Code Extension | [Azure Stream Analytics Tools](https://marketplace.visualstudio.com/items?itemName=ms-bigdatatools.vscode-asa) |

---

<div align="center">

**Stream Analytics = SQL + Real-Time = 🚀**

</div>