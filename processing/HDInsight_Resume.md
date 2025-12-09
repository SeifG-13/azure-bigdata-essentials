# 🐘 Azure HDInsight - Guide Complet

> **Service managé pour clusters Hadoop, Spark, Kafka et plus**

[![Azure](https://img.shields.io/badge/Azure-HDInsight-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/services/hdinsight/)

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Types de Clusters](#-types-de-clusters)
- [Architecture](#-architecture)
- [Cluster Spark](#-cluster-spark)
- [Cluster Hadoop](#-cluster-hadoop)
- [Cluster Kafka](#-cluster-kafka)
- [Cluster HBase](#-cluster-hbase)
- [Cluster Interactive Query (Hive LLAP)](#-cluster-interactive-query-hive-llap)
- [Stockage](#-stockage)
- [Sécurité](#-sécurité)
- [Scaling](#-scaling)
- [Monitoring](#-monitoring)
- [Comparaison avec Databricks/Synapse](#-comparaison-hdinsight-vs-databricks-vs-synapse)
- [Bonnes Pratiques](#-bonnes-pratiques)
- [Checklist Entretien](#-checklist-entretien)

---

## 🎯 Vue d'ensemble

### Qu'est-ce qu'Azure HDInsight ?

Azure HDInsight est un service **cloud managé** qui permet de déployer des clusters **open-source** (Hadoop, Spark, Kafka, HBase, Hive, Storm) sur Azure.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        AZURE HDINSIGHT                                   │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌────────────────────────────────────────────────────────────────────┐ │
│  │                    CLUSTER TYPES DISPONIBLES                        │ │
│  │                                                                     │ │
│  │   ┌─────────┐  ┌─────────┐  ┌─────────┐  ┌─────────┐  ┌─────────┐ │ │
│  │   │ Apache  │  │ Apache  │  │ Apache  │  │ Apache  │  │  Hive   │ │ │
│  │   │  Spark  │  │ Hadoop  │  │  Kafka  │  │  HBase  │  │  LLAP   │ │ │
│  │   │         │  │ (HDFS)  │  │         │  │         │  │         │ │ │
│  │   └─────────┘  └─────────┘  └─────────┘  └─────────┘  └─────────┘ │ │
│  │                                                                     │ │
│  └────────────────────────────────────────────────────────────────────┘ │
│                                    │                                    │
│                                    ▼                                    │
│  ┌────────────────────────────────────────────────────────────────────┐ │
│  │                    AZURE INFRASTRUCTURE                             │ │
│  │                                                                     │ │
│  │   ┌──────────────┐    ┌──────────────┐    ┌──────────────┐        │ │
│  │   │   Azure VM   │    │ Azure Storage│    │ Azure VNet   │        │ │
│  │   │   Scale Sets │    │ (WASB/ADLS)  │    │              │        │ │
│  │   └──────────────┘    └──────────────┘    └──────────────┘        │ │
│  │                                                                     │ │
│  │   ┌──────────────┐    ┌──────────────┐    ┌──────────────┐        │ │
│  │   │  Azure AD    │    │ Key Vault    │    │   Ambari     │        │ │
│  │   │  (Auth)      │    │ (Secrets)    │    │ (Management) │        │ │
│  │   └──────────────┘    └──────────────┘    └──────────────┘        │ │
│  │                                                                     │ │
│  └────────────────────────────────────────────────────────────────────┘ │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Caractéristiques Principales

| Caractéristique | Description |
|-----------------|-------------|
| **Open Source** | 100% compatible Apache (Spark, Hadoop, Kafka, HBase) |
| **Managed** | Azure gère l'infrastructure, patching, HA |
| **Scalable** | Scale up/down ou auto-scale |
| **Enterprise** | Azure AD, VNet, encryption, ESP |
| **Cost** | Pay per hour, support Spot VMs |
| **Versions** | Versions Apache maintenues par Microsoft |

### Cas d'Usage

| Cas d'Usage | Cluster Type | Description |
|-------------|--------------|-------------|
| **ETL/ELT** | Spark, Hadoop | Transformation de données |
| **Streaming** | Kafka, Spark Streaming | Real-time processing |
| **Data Lake** | Hadoop, Spark | Big Data storage & compute |
| **ML at Scale** | Spark MLlib | Machine Learning distribué |
| **Real-time DB** | HBase | NoSQL random access |
| **Interactive SQL** | LLAP | Requêtes Hive rapides |
| **IoT Analytics** | Kafka + Spark | Pipeline IoT |

---

## 🎨 Types de Clusters

### Comparaison des Types

| Type | Engine | Use Case | Latency |
|------|--------|----------|---------|
| **Apache Spark** | Spark 3.x | ETL, ML, Streaming | Seconds |
| **Apache Hadoop** | MapReduce, YARN | Batch processing | Minutes |
| **Apache Kafka** | Kafka 2.x | Event streaming | Milliseconds |
| **Apache HBase** | HBase | NoSQL database | Milliseconds |
| **Interactive Query** | Hive LLAP | SQL Analytics | Sub-second |
| **Apache Storm** | Storm | Stream processing | Milliseconds |

### Versions Supportées (2024)

| Component | Versions |
|-----------|----------|
| **Spark** | 3.1, 3.3 |
| **Hadoop** | 3.1 |
| **Kafka** | 2.4, 3.2 |
| **HBase** | 2.4 |
| **Hive** | 3.1 |
| **Zookeeper** | 3.6 |

---

## 🏗️ Architecture

### Architecture d'un Cluster HDInsight

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    HDINSIGHT CLUSTER ARCHITECTURE                        │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                        HEAD NODES (2x HA)                          │  │
│  │                                                                    │  │
│  │   ┌─────────────────┐           ┌─────────────────┐              │  │
│  │   │   Head Node 0   │           │   Head Node 1   │              │  │
│  │   │                 │           │                 │              │  │
│  │   │ - NameNode      │◄─────────▶│ - NameNode      │ (HA)        │  │
│  │   │ - ResourceMgr   │ Failover  │ - ResourceMgr   │              │  │
│  │   │ - HiveServer2   │           │ - HiveServer2   │              │  │
│  │   │ - Spark Master  │           │ - Spark Master  │              │  │
│  │   │ - Ambari Server │           │                 │              │  │
│  │   └─────────────────┘           └─────────────────┘              │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                              │                                          │
│                              ▼                                          │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                        WORKER NODES (N)                            │  │
│  │                                                                    │  │
│  │   ┌──────────────┐  ┌──────────────┐       ┌──────────────┐      │  │
│  │   │  Worker 0    │  │  Worker 1    │  ...  │  Worker N    │      │  │
│  │   │              │  │              │       │              │      │  │
│  │   │ - DataNode   │  │ - DataNode   │       │ - DataNode   │      │  │
│  │   │ - NodeManager│  │ - NodeManager│       │ - NodeManager│      │  │
│  │   │ - Executors  │  │ - Executors  │       │ - Executors  │      │  │
│  │   └──────────────┘  └──────────────┘       └──────────────┘      │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                              │                                          │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                    ZOOKEEPER NODES (3x)                            │  │
│  │   ┌──────────┐  ┌──────────┐  ┌──────────┐                       │  │
│  │   │   ZK 0   │  │   ZK 1   │  │   ZK 2   │                       │  │
│  │   └──────────┘  └──────────┘  └──────────┘                       │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                              │                                          │
│                              ▼                                          │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                    STORAGE LAYER                                   │  │
│  │                                                                    │  │
│  │   ┌───────────────────────┐    ┌───────────────────────┐         │  │
│  │   │   Azure Blob Storage  │ OR │   Azure Data Lake     │         │  │
│  │   │   (WASB)              │    │   Gen2 (ABFS)         │         │  │
│  │   └───────────────────────┘    └───────────────────────┘         │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Composants par Type de Cluster

| Cluster Type | Head Node Components | Worker Node Components |
|--------------|---------------------|------------------------|
| **Spark** | Spark Master, YARN RM, Livy, Jupyter | Spark Executors, YARN NM |
| **Hadoop** | NameNode, YARN RM, Hive | DataNode, YARN NM |
| **Kafka** | Kafka Controller, ZK | Kafka Brokers |
| **HBase** | HBase Master, ZK | HBase RegionServers |
| **LLAP** | HiveServer2, YARN RM | LLAP Daemons |

---

## ⚡ Cluster Spark

### Créer un Cluster Spark

```bash
# Via Azure CLI
az hdinsight create \
    --resource-group rg-bigdata \
    --name spark-cluster \
    --type Spark \
    --version 3.1 \
    --component-version Spark=3.1 \
    --http-credential admin:MyP@ssword123! \
    --ssh-credential sshuser:MySSHP@ss123! \
    --headnode-size Standard_D13_v2 \
    --workernode-size Standard_D13_v2 \
    --workernode-count 4 \
    --storage-account mystorageaccount \
    --storage-container spark-data \
    --location westeurope
```

### Configuration Spark

```json
{
    "spark-defaults": {
        "spark.executor.memory": "4g",
        "spark.executor.cores": "4",
        "spark.driver.memory": "4g",
        "spark.dynamicAllocation.enabled": "true",
        "spark.dynamicAllocation.minExecutors": "1",
        "spark.dynamicAllocation.maxExecutors": "20",
        "spark.sql.shuffle.partitions": "200",
        "spark.serializer": "org.apache.spark.serializer.KryoSerializer"
    },
    "spark-thrift-sparkconf": {
        "spark.sql.hive.thriftServer.singleSession": "true"
    }
}
```

### Soumettre un Job Spark

```bash
# Via spark-submit (SSH sur head node)
spark-submit \
    --master yarn \
    --deploy-mode cluster \
    --executor-memory 4g \
    --executor-cores 4 \
    --num-executors 10 \
    --class com.example.MySparkJob \
    wasbs://container@storage.blob.core.windows.net/jars/my-app.jar \
    arg1 arg2

# Via Livy REST API
curl -X POST \
    -H "Content-Type: application/json" \
    -u admin:password \
    -d '{
        "file": "wasbs://container@storage.blob.core.windows.net/jars/my-app.jar",
        "className": "com.example.MySparkJob",
        "args": ["arg1", "arg2"],
        "driverMemory": "4g",
        "executorMemory": "4g",
        "numExecutors": 10
    }' \
    https://spark-cluster.azurehdinsight.net/livy/batches
```

### Jupyter Notebooks (PySpark)

```python
# Accessible via https://<cluster-name>.azurehdinsight.net/jupyter

# PySpark Kernel - SparkContext et HiveContext disponibles automatiquement
# sc = SparkContext (pré-créé)
# sqlContext = HiveContext (pré-créé)

# Lire depuis Storage
df = spark.read.parquet("wasbs://data@storage.blob.core.windows.net/sales/")

# Transformation
result = df.groupBy("region").agg({"amount": "sum"})

# Écrire
result.write.mode("overwrite").parquet("wasbs://output@storage.blob.core.windows.net/result/")

# SQL
df.createOrReplaceTempView("sales")
spark.sql("SELECT region, SUM(amount) FROM sales GROUP BY region").show()
```

---

## 🐘 Cluster Hadoop

### Composants Hadoop

```
┌─────────────────────────────────────────────────────────────────────────┐
│                      HADOOP CLUSTER COMPONENTS                           │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌──────────────────────────────────────────────────────────────────┐   │
│  │                           YARN                                    │   │
│  │   (Yet Another Resource Negotiator)                              │   │
│  │                                                                   │   │
│  │   ┌─────────────────┐         ┌─────────────────┐               │   │
│  │   │ ResourceManager │         │  NodeManager    │               │   │
│  │   │  (Head Node)    │◄───────▶│  (Workers)      │               │   │
│  │   └─────────────────┘         └─────────────────┘               │   │
│  └──────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  ┌──────────────────────────────────────────────────────────────────┐   │
│  │                           HDFS                                    │   │
│  │   (Hadoop Distributed File System)                               │   │
│  │                                                                   │   │
│  │   ┌─────────────────┐         ┌─────────────────┐               │   │
│  │   │    NameNode     │         │    DataNode     │               │   │
│  │   │  (Metadata)     │◄───────▶│    (Data)       │               │   │
│  │   └─────────────────┘         └─────────────────┘               │   │
│  │                                                                   │   │
│  │   Note: En HDInsight, HDFS peut être remplacé par                │   │
│  │         Azure Blob Storage (WASB) ou ADLS Gen2 (ABFS)           │   │
│  └──────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  ┌──────────────────────────────────────────────────────────────────┐   │
│  │                      PROCESSING ENGINES                           │   │
│  │                                                                   │   │
│  │   ┌─────────┐  ┌─────────┐  ┌─────────┐  ┌─────────┐            │   │
│  │   │MapReduce│  │  Hive   │  │   Pig   │  │  Sqoop  │            │   │
│  │   └─────────┘  └─────────┘  └─────────┘  └─────────┘            │   │
│  │                                                                   │   │
│  └──────────────────────────────────────────────────────────────────┘   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### MapReduce Job

```bash
# Exécuter un job MapReduce
hadoop jar /usr/hdp/current/hadoop-mapreduce-client/hadoop-mapreduce-examples.jar \
    wordcount \
    wasbs://input@storage.blob.core.windows.net/text/ \
    wasbs://output@storage.blob.core.windows.net/wordcount/

# Vérifier le résultat
hdfs dfs -cat wasbs://output@storage.blob.core.windows.net/wordcount/part-r-00000
```

### Hive Queries

```sql
-- Via Beeline ou Hive CLI
beeline -u 'jdbc:hive2://headnodehost:10001/;transportMode=http' -n admin

-- Créer une table externe
CREATE EXTERNAL TABLE IF NOT EXISTS sales (
    order_id BIGINT,
    customer_id BIGINT,
    amount DECIMAL(10,2),
    order_date STRING
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE
LOCATION 'wasbs://data@storage.blob.core.windows.net/sales/';

-- Query
SELECT 
    customer_id,
    SUM(amount) as total
FROM sales
WHERE order_date >= '2024-01-01'
GROUP BY customer_id
ORDER BY total DESC
LIMIT 10;

-- Créer une table ORC partitionnée
CREATE TABLE sales_orc (
    order_id BIGINT,
    customer_id BIGINT,
    amount DECIMAL(10,2)
)
PARTITIONED BY (order_date STRING)
STORED AS ORC;

-- Insert avec partitioning dynamique
SET hive.exec.dynamic.partition=true;
SET hive.exec.dynamic.partition.mode=nonstrict;

INSERT INTO TABLE sales_orc PARTITION(order_date)
SELECT order_id, customer_id, amount, order_date
FROM sales;
```

---

## 📨 Cluster Kafka

### Architecture Kafka sur HDInsight

```
┌─────────────────────────────────────────────────────────────────────────┐
│                      KAFKA CLUSTER ON HDINSIGHT                          │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                      KAFKA BROKERS                                 │  │
│  │                                                                    │  │
│  │   ┌────────────┐  ┌────────────┐  ┌────────────┐  ┌────────────┐ │  │
│  │   │  Broker 0  │  │  Broker 1  │  │  Broker 2  │  │  Broker N  │ │  │
│  │   │            │  │            │  │            │  │            │ │  │
│  │   │ Partitions │  │ Partitions │  │ Partitions │  │ Partitions │ │  │
│  │   │  0,3,6...  │  │  1,4,7...  │  │  2,5,8...  │  │    ...     │ │  │
│  │   │            │  │            │  │            │  │            │ │  │
│  │   │   Managed  │  │   Managed  │  │   Managed  │  │   Managed  │ │  │
│  │   │   Disks    │  │   Disks    │  │   Disks    │  │   Disks    │ │  │
│  │   └────────────┘  └────────────┘  └────────────┘  └────────────┘ │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                              │                                          │
│                              ▼                                          │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                      ZOOKEEPER ENSEMBLE                            │  │
│  │                                                                    │  │
│  │   ┌──────────┐     ┌──────────┐     ┌──────────┐                 │  │
│  │   │  ZK-0    │◄───▶│  ZK-1    │◄───▶│  ZK-2    │                 │  │
│  │   │ (Leader) │     │(Follower)│     │(Follower)│                 │  │
│  │   └──────────┘     └──────────┘     └──────────┘                 │  │
│  │                                                                    │  │
│  │   Responsibilities:                                               │  │
│  │   - Broker registration                                           │  │
│  │   - Topic configuration                                           │  │
│  │   - Controller election                                           │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Créer un Cluster Kafka

```bash
az hdinsight create \
    --resource-group rg-bigdata \
    --name kafka-cluster \
    --type Kafka \
    --version 2.4 \
    --component-version Kafka=2.4 \
    --http-credential admin:MyP@ssword123! \
    --ssh-credential sshuser:MySSHP@ss123! \
    --headnode-size Standard_D3_v2 \
    --workernode-size Standard_D3_v2 \
    --workernode-count 4 \
    --workernode-data-disks-per-node 2 \
    --workernode-data-disk-size 1024 \
    --workernode-data-disk-storage-account-type Standard_LRS \
    --storage-account mystorageaccount \
    --location westeurope
```

### Administration Kafka

```bash
# SSH sur le cluster
ssh sshuser@kafka-cluster-ssh.azurehdinsight.net

# Variables
export KAFKA_ZOOKEEPER=$(cat /etc/kafka/conf/consumer.properties | grep zookeeper.connect | cut -d'=' -f2)
export KAFKA_BROKERS=$(cat /etc/kafka/conf/producer.properties | grep bootstrap.servers | cut -d'=' -f2)

# Créer un topic
/usr/hdp/current/kafka-broker/bin/kafka-topics.sh \
    --create \
    --zookeeper $KAFKA_ZOOKEEPER \
    --replication-factor 3 \
    --partitions 8 \
    --topic events

# Lister les topics
/usr/hdp/current/kafka-broker/bin/kafka-topics.sh \
    --list \
    --zookeeper $KAFKA_ZOOKEEPER

# Décrire un topic
/usr/hdp/current/kafka-broker/bin/kafka-topics.sh \
    --describe \
    --zookeeper $KAFKA_ZOOKEEPER \
    --topic events

# Producer
/usr/hdp/current/kafka-broker/bin/kafka-console-producer.sh \
    --broker-list $KAFKA_BROKERS \
    --topic events

# Consumer
/usr/hdp/current/kafka-broker/bin/kafka-console-consumer.sh \
    --bootstrap-server $KAFKA_BROKERS \
    --topic events \
    --from-beginning
```

### Kafka avec Python

```python
from kafka import KafkaProducer, KafkaConsumer
import json

# Configuration
BROKERS = "wn0-kafka.xxx.cx.internal.cloudapp.net:9092,wn1-kafka.xxx.cx.internal.cloudapp.net:9092"

# Producer
producer = KafkaProducer(
    bootstrap_servers=BROKERS,
    value_serializer=lambda v: json.dumps(v).encode('utf-8')
)

# Envoyer des messages
for i in range(100):
    producer.send('events', {'event_id': i, 'value': f'event_{i}'})
producer.flush()

# Consumer
consumer = KafkaConsumer(
    'events',
    bootstrap_servers=BROKERS,
    auto_offset_reset='earliest',
    value_deserializer=lambda m: json.loads(m.decode('utf-8'))
)

for message in consumer:
    print(f"Partition: {message.partition}, Offset: {message.offset}, Value: {message.value}")
```

---

## 🗃️ Cluster HBase

### Architecture HBase

```
┌─────────────────────────────────────────────────────────────────────────┐
│                      HBASE CLUSTER ON HDINSIGHT                          │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│   CLIENT                                                                │
│      │                                                                  │
│      ▼                                                                  │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                    HBASE MASTER (HA)                               │  │
│  │   - Region assignment                                              │  │
│  │   - DDL operations (create, delete tables)                        │  │
│  │   - Load balancing                                                 │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                              │                                          │
│              ┌───────────────┴───────────────┐                         │
│              ▼                               ▼                         │
│  ┌─────────────────────┐         ┌─────────────────────┐              │
│  │   REGION SERVER 1   │         │   REGION SERVER N   │              │
│  │                     │         │                     │              │
│  │   ┌─────────────┐   │         │   ┌─────────────┐   │              │
│  │   │  Region A   │   │         │   │  Region C   │   │              │
│  │   │  (table:row │   │         │   │             │   │              │
│  │   │   range)    │   │         │   └─────────────┘   │              │
│  │   └─────────────┘   │         │                     │              │
│  │   ┌─────────────┐   │         │   ┌─────────────┐   │              │
│  │   │  Region B   │   │         │   │  Region D   │   │              │
│  │   └─────────────┘   │         │   └─────────────┘   │              │
│  │                     │         │                     │              │
│  └─────────────────────┘         └─────────────────────┘              │
│              │                               │                         │
│              └───────────────┬───────────────┘                         │
│                              ▼                                          │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                    AZURE STORAGE (WASB/ADLS)                       │  │
│  │                         (HFiles)                                   │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Opérations HBase Shell

```bash
# Lancer HBase shell
hbase shell

# Créer une table
create 'users', 'info', 'metrics'

# Insérer des données
put 'users', 'user001', 'info:name', 'John Doe'
put 'users', 'user001', 'info:email', 'john@example.com'
put 'users', 'user001', 'metrics:visits', '100'

# Lire une row
get 'users', 'user001'

# Scanner la table
scan 'users'

# Scanner avec filtre
scan 'users', {FILTER => "ValueFilter(=, 'substring:John')"}

# Compter les rows
count 'users'

# Supprimer
delete 'users', 'user001', 'info:email'
deleteall 'users', 'user001'

# Désactiver et supprimer table
disable 'users'
drop 'users'
```

### HBase avec Java/Spark

```python
# Via Spark avec HBase Connector
from pyspark.sql import SparkSession

spark = SparkSession.builder \
    .appName("HBaseIntegration") \
    .config("spark.hadoop.hbase.zookeeper.quorum", "zk0-hbase.xxx.cx.internal.cloudapp.net") \
    .getOrCreate()

# Lire depuis HBase
df = spark.read \
    .format("org.apache.hadoop.hbase.spark") \
    .option("hbase.table", "users") \
    .option("hbase.columns.mapping", 
            "rowkey STRING :key, name STRING info:name, email STRING info:email") \
    .load()

df.show()
```

---

## 🔍 Cluster Interactive Query (Hive LLAP)

### Qu'est-ce que LLAP ?

**LLAP** (Live Long and Process) est un mode d'exécution Hive optimisé pour les requêtes interactives avec mise en cache.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    INTERACTIVE QUERY (LLAP)                              │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│   BI TOOLS (Power BI, Tableau, etc.)                                   │
│              │                                                          │
│              ▼                                                          │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                    HIVESERVER2                                     │  │
│  │                    (JDBC/ODBC)                                     │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│              │                                                          │
│              ▼                                                          │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                    LLAP DAEMONS                                    │  │
│  │                                                                    │  │
│  │   ┌──────────────────────────────────────────────────────────┐   │  │
│  │   │                    IN-MEMORY CACHE                        │   │  │
│  │   │              (Columnar, Compressed)                       │   │  │
│  │   └──────────────────────────────────────────────────────────┘   │  │
│  │                                                                    │  │
│  │   ┌────────────┐  ┌────────────┐  ┌────────────┐                │  │
│  │   │ LLAP Exec  │  │ LLAP Exec  │  │ LLAP Exec  │                │  │
│  │   │ (Worker)   │  │ (Worker)   │  │ (Worker)   │                │  │
│  │   │            │  │            │  │            │                │  │
│  │   │ - Query    │  │ - Query    │  │ - Query    │                │  │
│  │   │   Executor │  │   Executor │  │   Executor │                │  │
│  │   │ - I/O      │  │ - I/O      │  │ - I/O      │                │  │
│  │   │   threads  │  │   threads  │  │   threads  │                │  │
│  │   └────────────┘  └────────────┘  └────────────┘                │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│              │                                                          │
│              ▼                                                          │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │              AZURE STORAGE (ORC/Parquet Files)                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  BENEFITS:                                                              │
│  ├── Sub-second query latency                                          │
│  ├── In-memory caching                                                 │
│  ├── Vectorized query execution                                        │
│  └── Concurrent query support                                          │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Configuration LLAP

```sql
-- Optimisations pour LLAP
SET hive.llap.execution.mode=all;
SET hive.vectorized.execution.enabled=true;
SET hive.vectorized.execution.reduce.enabled=true;

-- Créer une table ORC optimisée pour LLAP
CREATE TABLE sales_llap (
    order_id BIGINT,
    customer_id BIGINT,
    amount DECIMAL(10,2),
    region STRING
)
PARTITIONED BY (order_date STRING)
STORED AS ORC
TBLPROPERTIES ("orc.compress"="ZLIB");

-- Les requêtes utilisent automatiquement le cache LLAP
SELECT 
    region,
    SUM(amount) as total_sales
FROM sales_llap
WHERE order_date >= '2024-01-01'
GROUP BY region;
```

---

## 💾 Stockage

### Options de Stockage

| Type | Protocol | URI Format | Use Case |
|------|----------|------------|----------|
| **Azure Blob** | WASB | `wasbs://container@account.blob.core.windows.net/` | General storage |
| **ADLS Gen2** | ABFS | `abfss://filesystem@account.dfs.core.windows.net/` | Data Lake (recommandé) |
| **ADLS Gen1** | ADL | `adl://account.azuredatalakestore.net/` | Legacy |

### Configuration Storage

```bash
# Blob Storage (WASB)
# core-site.xml
fs.azure.account.key.STORAGE_ACCOUNT.blob.core.windows.net=ACCESS_KEY

# ADLS Gen2 (ABFS) avec Service Principal
fs.azure.account.auth.type.STORAGE_ACCOUNT.dfs.core.windows.net=OAuth
fs.azure.account.oauth.provider.type.STORAGE_ACCOUNT.dfs.core.windows.net=org.apache.hadoop.fs.azurebfs.oauth2.ClientCredsTokenProvider
fs.azure.account.oauth2.client.id.STORAGE_ACCOUNT.dfs.core.windows.net=CLIENT_ID
fs.azure.account.oauth2.client.secret.STORAGE_ACCOUNT.dfs.core.windows.net=CLIENT_SECRET
fs.azure.account.oauth2.client.endpoint.STORAGE_ACCOUNT.dfs.core.windows.net=https://login.microsoftonline.com/TENANT_ID/oauth2/token
```

### Accès aux Données

```python
# PySpark - Blob Storage
df = spark.read.parquet("wasbs://data@mystorageaccount.blob.core.windows.net/sales/")

# PySpark - ADLS Gen2
df = spark.read.parquet("abfss://data@mydatalake.dfs.core.windows.net/sales/")

# Écriture
df.write.mode("overwrite").parquet("abfss://output@mydatalake.dfs.core.windows.net/result/")
```

---

## 🔒 Sécurité

### Enterprise Security Package (ESP)

```
┌─────────────────────────────────────────────────────────────────────────┐
│              ENTERPRISE SECURITY PACKAGE (ESP)                           │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                    AZURE ACTIVE DIRECTORY                        │   │
│  │                                                                  │   │
│  │   ┌───────────────┐    ┌───────────────┐                       │   │
│  │   │    Azure AD   │    │   Azure AD    │                       │   │
│  │   │    Users      │    │    Groups     │                       │   │
│  │   └───────────────┘    └───────────────┘                       │   │
│  │                                                                  │   │
│  │   ┌───────────────────────────────────────────────────────────┐│   │
│  │   │              Azure AD Domain Services                      ││   │
│  │   │              (AADDS) - Kerberos/LDAP                       ││   │
│  │   └───────────────────────────────────────────────────────────┘│   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                              │                                          │
│                              ▼                                          │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                    HDINSIGHT CLUSTER (ESP)                       │   │
│  │                                                                  │   │
│  │   ┌───────────────┐    ┌───────────────┐    ┌───────────────┐  │   │
│  │   │   Kerberos    │    │    Ranger     │    │    Atlas      │  │   │
│  │   │   Auth        │    │   (AuthZ)     │    │   (Catalog)   │  │   │
│  │   └───────────────┘    └───────────────┘    └───────────────┘  │   │
│  │                                                                  │   │
│  │   Features:                                                      │   │
│  │   ├── Kerberos authentication                                   │   │
│  │   ├── Apache Ranger for authorization                           │   │
│  │   ├── SSH with Azure AD credentials                             │   │
│  │   ├── LDAP-based user management                                │   │
│  │   └── Data encryption (at-rest and in-transit)                  │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Ranger Policies

```
# Apache Ranger pour l'autorisation fine-grained

Policy Example:
- Resource: /data/sales/*
- Users: data-engineers-group
- Permissions: read, write
- Conditions: row-level filtering, column masking
```

### Network Security

```bash
# Créer un cluster dans un VNet
az hdinsight create \
    --resource-group rg-bigdata \
    --name secure-cluster \
    --type Spark \
    --version 3.1 \
    --vnet-name my-vnet \
    --subnet default \
    --http-credential admin:password \
    --ssh-credential sshuser:password \
    --storage-account mystorageaccount
```

---

## 📈 Scaling

### Manual Scaling

```bash
# Scale up workers
az hdinsight resize \
    --resource-group rg-bigdata \
    --name my-cluster \
    --workernode-count 10
```

### Autoscale

```json
{
    "autoscale": {
        "capacity": {
            "minInstanceCount": 3,
            "maxInstanceCount": 20
        },
        "recurrence": {
            "schedule": [
                {
                    "days": ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday"],
                    "timeAndCapacity": {
                        "time": "09:00",
                        "minInstanceCount": 10,
                        "maxInstanceCount": 20
                    }
                },
                {
                    "days": ["Saturday", "Sunday"],
                    "timeAndCapacity": {
                        "time": "00:00",
                        "minInstanceCount": 3,
                        "maxInstanceCount": 5
                    }
                }
            ],
            "timeZone": "Central Standard Time"
        }
    }
}
```

### Load-based Autoscale

```bash
# Activer l'autoscale basé sur la charge
az hdinsight autoscale create \
    --resource-group rg-bigdata \
    --cluster-name my-cluster \
    --type Load \
    --min-workernode-count 3 \
    --max-workernode-count 20
```

---

## 📊 Monitoring

### Ambari Dashboard

```
URL: https://<cluster-name>.azurehdinsight.net

Features:
├── Cluster health overview
├── Service status (HDFS, YARN, Spark, etc.)
├── Alerts and notifications
├── Metrics and graphs
├── Configuration management
└── Host management
```

### Azure Monitor Integration

```bash
# Activer Azure Monitor
az hdinsight azure-monitor enable \
    --resource-group rg-bigdata \
    --name my-cluster \
    --workspace-id "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.OperationalInsights/workspaces/{workspace}"
```

### Métriques Importantes

| Service | Métriques Clés |
|---------|----------------|
| **YARN** | Memory Used, VCores Used, Pending Containers |
| **HDFS** | Capacity Used, Blocks, DataNodes Live |
| **Spark** | Active Jobs, Active Executors, Task Time |
| **Kafka** | Messages In/Out, Bytes In/Out, Under-replicated |
| **HBase** | Regions, RegionServers, Read/Write Requests |

---

## ⚖️ Comparaison HDInsight vs Databricks vs Synapse

| Aspect | HDInsight | Databricks | Synapse Spark |
|--------|-----------|------------|---------------|
| **Type** | IaaS (cluster-based) | PaaS (workspace) | PaaS (integrated) |
| **Open Source** | 100% Apache | Databricks Runtime | Synapse Runtime |
| **Spark Version** | Apache release | Optimized | Optimized |
| **Management** | Ambari | Databricks UI | Synapse Studio |
| **Kafka** | ✅ Native cluster | ❌ (Event Hubs) | ❌ (Event Hubs) |
| **HBase** | ✅ Native cluster | ❌ | ❌ |
| **Hadoop/Hive** | ✅ Native | Via Spark | Via Spark |
| **Delta Lake** | Manual setup | Native | Native |
| **MLflow** | Manual setup | Native | Supported |
| **Auto-scaling** | Limited | Advanced | Advanced |
| **Cost Model** | VM hours | DBUs | vCore hours |
| **Best For** | Kafka, HBase, Full Hadoop | Data Engineering, ML | Unified Analytics |

### Quand Choisir HDInsight ?

```
CHOISIR HDINSIGHT si:
├── Besoin de Kafka natif (vs Event Hubs)
├── Besoin de HBase pour NoSQL
├── Migration lift-and-shift depuis on-premise Hadoop
├── Contrôle total sur la configuration
├── Compatibilité 100% Apache requise
└── Budget serré (VMs vs DBUs peuvent être moins chers)
```

---

## ✅ Bonnes Pratiques

### 1. Choix du Cluster

```
Decision Matrix:
│
├── ETL/Data Processing
│   ├── Small scale → Synapse Spark
│   ├── Large scale, SQL focus → HDInsight Hadoop + Hive
│   └── Large scale, flexible → HDInsight Spark
│
├── Streaming
│   ├── Kafka natif requis → HDInsight Kafka
│   └── Azure-native OK → Event Hubs
│
├── NoSQL Database
│   └── → HDInsight HBase (ou Cosmos DB)
│
├── Interactive SQL
│   ├── Data Lake → Synapse Serverless
│   └── Low-latency Hive → HDInsight LLAP
│
└── Machine Learning
    ├── Collaborative → Databricks
    └── Simple → HDInsight Spark + MLlib
```

### 2. Storage Best Practices

```
✅ DO:
├── Utiliser ADLS Gen2 (ABFS) plutôt que Blob (WASB)
├── Organiser les données en partitions logiques
├── Utiliser des formats columnar (ORC, Parquet)
├── Compresser les données (Snappy, ZLIB)
└── Séparer compute et storage

❌ DON'T:
├── Stocker des petits fichiers (<128MB)
├── Utiliser HDFS local (perte de données possible)
└── Hardcoder les credentials
```

### 3. Cost Optimization

```
Cost Saving Strategies:
│
├── Utiliser des Spot VMs pour workloads fault-tolerant
├── Auto-scale basé sur la charge
├── Arrêter les clusters DEV/TEST hors heures
├── Choisir la bonne taille de VM
├── Utiliser des Reserved Instances pour PROD
└── Monitorer les coûts via Azure Cost Management
```

### 4. Security

```
Security Checklist:
□ Activer ESP pour authentication/authorization
□ Utiliser Azure AD pour la gestion des identités
□ Déployer dans un VNet privé
□ Activer le chiffrement at-rest et in-transit
□ Configurer les NSG pour restreindre l'accès
□ Utiliser Key Vault pour les secrets
□ Activer les logs d'audit
```

---

## 📝 Checklist Entretien

```
┌─────────────────────────────────────────────────────────────────────────┐
│                  CHECKLIST ENTRETIEN HDINSIGHT                           │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  CONCEPTS DE BASE:                                                       │
│  □ Qu'est-ce que HDInsight ?                                            │
│    → Service managé pour clusters Hadoop/Spark/Kafka/HBase              │
│  □ Différence avec Databricks ?                                         │
│    → HDInsight = Apache natif, IaaS | Databricks = optimisé, PaaS      │
│  □ Types de clusters disponibles ?                                      │
│    → Spark, Hadoop, Kafka, HBase, Interactive Query (LLAP), Storm      │
│                                                                          │
│  ARCHITECTURE:                                                           │
│  □ Composants d'un cluster ?                                            │
│    → Head nodes (2), Worker nodes (N), ZooKeeper (3)                   │
│  □ Ambari ?                                                             │
│    → Interface de management et monitoring des clusters                 │
│  □ Storage options ?                                                    │
│    → WASB (Blob), ABFS (ADLS Gen2)                                     │
│                                                                          │
│  SPARK:                                                                  │
│  □ Comment soumettre un job Spark ?                                     │
│    → spark-submit, Livy REST API, Jupyter                              │
│  □ Livy ?                                                               │
│    → REST API pour soumettre des jobs Spark                            │
│                                                                          │
│  HADOOP:                                                                 │
│  □ YARN ?                                                               │
│    → Resource manager pour les clusters                                 │
│  □ Hive ?                                                               │
│    → SQL-on-Hadoop pour requêtes analytiques                           │
│                                                                          │
│  KAFKA:                                                                  │
│  □ Pourquoi Kafka sur HDInsight vs Event Hubs ?                        │
│    → 100% compatible Kafka, contrôle total, migration facile           │
│  □ Nombre de brokers recommandé ?                                       │
│    → Minimum 3 pour production (réplication)                           │
│                                                                          │
│  HBASE:                                                                  │
│  □ Cas d'usage HBase ?                                                  │
│    → NoSQL avec accès random à grande échelle                          │
│  □ Row Key design ?                                                     │
│    → Critique pour performance (éviter hotspotting)                    │
│                                                                          │
│  LLAP:                                                                   │
│  □ Qu'est-ce que LLAP ?                                                 │
│    → Live Long and Process - Hive avec cache in-memory                 │
│  □ Use case ?                                                           │
│    → BI/Reporting avec requêtes interactives                           │
│                                                                          │
│  SÉCURITÉ:                                                               │
│  □ ESP ?                                                                │
│    → Enterprise Security Package (Azure AD, Ranger, Kerberos)          │
│  □ Apache Ranger ?                                                      │
│    → Authorization fine-grained sur les données                        │
│                                                                          │
│  SCALING:                                                                │
│  □ Types d'autoscale ?                                                  │
│    → Load-based, Schedule-based                                        │
│  □ Limitation ?                                                         │
│    → Head nodes et ZK ne scalent pas                                   │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Ressources

| Ressource | Lien |
|-----------|------|
| Documentation HDInsight | [docs.microsoft.com/azure/hdinsight](https://docs.microsoft.com/azure/hdinsight) |
| HDInsight Spark | [docs.microsoft.com/azure/hdinsight/spark](https://docs.microsoft.com/azure/hdinsight/spark/apache-spark-overview) |
| HDInsight Kafka | [docs.microsoft.com/azure/hdinsight/kafka](https://docs.microsoft.com/azure/hdinsight/kafka/apache-kafka-introduction) |
| HDInsight HBase | [docs.microsoft.com/azure/hdinsight/hbase](https://docs.microsoft.com/azure/hdinsight/hbase/apache-hbase-overview) |
| Pricing | [azure.microsoft.com/pricing/details/hdinsight](https://azure.microsoft.com/pricing/details/hdinsight/) |

---

<div align="center">

**HDInsight = Apache Open Source + Azure Managed = Best of Both Worlds 🐘**

</div>