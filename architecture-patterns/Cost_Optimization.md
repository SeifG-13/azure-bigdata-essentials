# 💰 Cost Optimization - Azure Big Data

> **Stratégies d'optimisation des coûts pour les services Big Data Azure**

[![Azure](https://img.shields.io/badge/Azure-Cost%20Management-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/services/cost-management/)

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Principes d'Optimisation](#-principes-doptimisation)
- [Storage Optimization](#-storage-optimization)
- [Compute Optimization](#-compute-optimization)
- [Databricks Optimization](#-databricks-optimization)
- [Synapse Optimization](#-synapse-optimization)
- [Streaming Optimization](#-streaming-optimization)
- [Data Factory Optimization](#-data-factory-optimization)
- [Reserved Capacity](#-reserved-capacity)
- [Monitoring & Alerting](#-monitoring--alerting)
- [Architecture Patterns](#-architecture-patterns-for-cost)
- [Checklist Optimisation](#-checklist-optimisation)
- [Checklist Entretien](#-checklist-entretien)

---

## 🎯 Vue d'ensemble

### Comprendre les Coûts Big Data

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    BIG DATA COST COMPONENTS                              │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  TYPICAL COST DISTRIBUTION                                              │
│  ─────────────────────────                                              │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                                                                  │   │
│  │   COMPUTE          STORAGE          NETWORKING       OTHER      │   │
│  │   ████████████     ████████         ████             ██         │   │
│  │      50-60%          20-30%          5-10%          5-10%       │   │
│  │                                                                  │   │
│  │   - Databricks     - ADLS Gen2      - Egress        - Logging   │   │
│  │   - Synapse        - Blob           - VPN           - Monitoring│   │
│  │   - HDInsight      - Backups        - Private EP    - Security  │   │
│  │   - VMs            - Snapshots      - Load Balancer             │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  KEY INSIGHT: Compute is the biggest cost driver!                      │
│  Focus optimization efforts on compute first.                          │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Cost Drivers par Service

| Service | Primary Cost Driver | Secondary |
|---------|--------------------| ----------|
| **Databricks** | DBU + VM hours | Storage I/O |
| **Synapse Dedicated** | DWU hours | Storage |
| **Synapse Serverless** | TB processed | N/A |
| **HDInsight** | VM hours | Storage |
| **Data Factory** | Activity runs + DIU hours | Data movement |
| **Event Hubs** | Throughput Units + Storage | Capture |
| **Stream Analytics** | Streaming Units | N/A |
| **ADLS Gen2** | Capacity + Transactions | Egress |
| **Cosmos DB** | RU/s + Storage | Regions |

---

## 📐 Principes d'Optimisation

### Framework d'Optimisation

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    COST OPTIMIZATION FRAMEWORK                           │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  1. RIGHT-SIZE                                                          │
│  ─────────────                                                          │
│  ├── Match resources to actual workload needs                          │
│  ├── Avoid over-provisioning                                           │
│  ├── Use smallest sufficient tier                                      │
│  └── Review and adjust regularly                                       │
│                                                                         │
│  2. SHUT DOWN                                                           │
│  ────────────                                                           │
│  ├── Stop non-production resources after hours                         │
│  ├── Pause Synapse pools when not in use                              │
│  ├── Terminate Databricks clusters                                    │
│  └── Schedule start/stop automation                                   │
│                                                                         │
│  3. RESERVE                                                             │
│  ─────────                                                              │
│  ├── Reserved Instances for predictable workloads                     │
│  ├── 1-year = ~30% savings                                            │
│  ├── 3-year = ~50% savings                                            │
│  └── Applies to VMs, Databricks, Cosmos DB, etc.                     │
│                                                                         │
│  4. OPTIMIZE                                                            │
│  ────────────                                                           │
│  ├── Efficient data formats (Parquet, Delta)                          │
│  ├── Partitioning and indexing                                        │
│  ├── Query optimization                                               │
│  └── Caching strategies                                               │
│                                                                         │
│  5. MONITOR                                                             │
│  ─────────                                                              │
│  ├── Set up cost alerts                                               │
│  ├── Review Azure Advisor                                             │
│  ├── Track cost trends                                                │
│  └── Tag resources for allocation                                     │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Quick Wins

```
HIGH IMPACT, LOW EFFORT:
│
├── 🎯 Enable auto-pause on Synapse Dedicated Pools
│   → Immediate 70%+ savings during idle time
│
├── 🎯 Set Databricks cluster auto-termination (10-30 min)
│   → Prevent forgotten running clusters
│
├── 🎯 Use Spot VMs for batch processing
│   → Up to 90% savings
│
├── 🎯 Move cold data to Cool/Archive tiers
│   → 50-90% storage savings
│
├── 🎯 Use Parquet instead of CSV/JSON
│   → 50-80% less storage, 10x faster queries
│
└── 🎯 Schedule jobs during off-peak hours
    → Lower demand, sometimes lower costs
```

---

## 💾 Storage Optimization

### Access Tiers Strategy

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    STORAGE TIER OPTIMIZATION                             │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  TIER COMPARISON (per GB/month, West Europe)                           │
│  ───────────────────────────────────────────                           │
│                                                                         │
│  Tier      Storage Cost    Access Cost    Best For                     │
│  ────      ────────────    ───────────    ────────                     │
│  Hot       $0.0184/GB      Low            Frequent access              │
│  Cool      $0.0100/GB      Medium         30+ days infrequent         │
│  Cold      $0.0036/GB      Higher         90+ days rare               │
│  Archive   $0.00099/GB     Very High      180+ days, compliance       │
│                                                                         │
│  SAVINGS POTENTIAL:                                                     │
│  ─────────────────                                                      │
│  Hot → Cool:    ~45% savings                                          │
│  Hot → Cold:    ~80% savings                                          │
│  Hot → Archive: ~95% savings                                          │
│                                                                         │
│  LIFECYCLE POLICY EXAMPLE:                                             │
│  ─────────────────────────                                              │
│  Day 0-30:   Hot (active data)                                        │
│  Day 31-90:  Cool (recent history)                                    │
│  Day 91-365: Cold (older data)                                        │
│  Day 365+:   Archive (compliance)                                      │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Lifecycle Management Policy

```json
{
  "rules": [
    {
      "enabled": true,
      "name": "MoveToCooltier",
      "type": "Lifecycle",
      "definition": {
        "actions": {
          "baseBlob": {
            "tierToCool": {
              "daysAfterModificationGreaterThan": 30
            }
          }
        },
        "filters": {
          "blobTypes": ["blockBlob"],
          "prefixMatch": ["bronze/", "silver/"]
        }
      }
    },
    {
      "enabled": true,
      "name": "MoveToCold",
      "type": "Lifecycle",
      "definition": {
        "actions": {
          "baseBlob": {
            "tierToCold": {
              "daysAfterModificationGreaterThan": 90
            }
          }
        },
        "filters": {
          "blobTypes": ["blockBlob"],
          "prefixMatch": ["bronze/"]
        }
      }
    },
    {
      "enabled": true,
      "name": "ArchiveOldData",
      "type": "Lifecycle",
      "definition": {
        "actions": {
          "baseBlob": {
            "tierToArchive": {
              "daysAfterModificationGreaterThan": 365
            }
          }
        },
        "filters": {
          "blobTypes": ["blockBlob"],
          "prefixMatch": ["bronze/"]
        }
      }
    },
    {
      "enabled": true,
      "name": "DeleteOldVersions",
      "type": "Lifecycle",
      "definition": {
        "actions": {
          "version": {
            "delete": {
              "daysAfterCreationGreaterThan": 90
            }
          }
        },
        "filters": {
          "blobTypes": ["blockBlob"]
        }
      }
    }
  ]
}
```

### Storage Best Practices

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    STORAGE COST BEST PRACTICES                           │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  DATA FORMAT                                                            │
│  ───────────                                                            │
│  ├── Use Parquet (columnar, compressed)                               │
│  │   → 50-90% smaller than CSV/JSON                                   │
│  ├── Use Delta Lake for ACID + optimization                           │
│  ├── Enable Snappy/ZSTD compression                                   │
│  └── Avoid many small files (compact regularly)                       │
│                                                                         │
│  FILE SIZE                                                              │
│  ─────────                                                              │
│  ├── Optimal: 128MB - 1GB per file                                    │
│  ├── Small files = more transactions = higher cost                    │
│  └── Use OPTIMIZE in Delta Lake                                       │
│                                                                         │
│  PARTITIONING                                                           │
│  ────────────                                                           │
│  ├── Partition by query patterns                                      │
│  ├── Avoid over-partitioning (too many small files)                  │
│  └── Typical: year/month/day                                         │
│                                                                         │
│  REDUNDANCY                                                             │
│  ──────────                                                             │
│  ├── LRS for non-critical dev/test (cheapest)                        │
│  ├── ZRS for production (good balance)                               │
│  ├── GRS only if DR required                                         │
│  └── RA-GRS only if read access to secondary needed                  │
│                                                                         │
│  CLEANUP                                                                │
│  ───────                                                                │
│  ├── Delete temp files after jobs                                     │
│  ├── VACUUM Delta tables regularly                                    │
│  ├── Limit soft-delete retention                                     │
│  └── Disable versioning if not needed                                │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Storage Cost Calculation

```python
# Storage Cost Estimator
def estimate_storage_cost(
    size_tb: float,
    tier: str = "hot",
    redundancy: str = "LRS",
    transactions_millions: float = 1.0
) -> dict:
    """Estimate monthly storage cost"""
    
    # Prices (West Europe, $/GB/month)
    tier_prices = {
        "hot": {"LRS": 0.0184, "ZRS": 0.023, "GRS": 0.0368},
        "cool": {"LRS": 0.01, "ZRS": 0.0125, "GRS": 0.02},
        "cold": {"LRS": 0.0036, "ZRS": 0.0045, "GRS": 0.0072},
        "archive": {"LRS": 0.00099, "ZRS": 0.00099, "GRS": 0.002}
    }
    
    # Transaction costs (per 10,000)
    transaction_costs = {
        "hot": 0.0044,
        "cool": 0.01,
        "cold": 0.018,
        "archive": 0.10
    }
    
    size_gb = size_tb * 1024
    
    storage_cost = size_gb * tier_prices[tier][redundancy]
    transaction_cost = (transactions_millions * 100) * transaction_costs[tier]
    
    return {
        "storage_cost": round(storage_cost, 2),
        "transaction_cost": round(transaction_cost, 2),
        "total_monthly": round(storage_cost + transaction_cost, 2)
    }

# Example
print(estimate_storage_cost(10, "hot", "LRS"))   # 10 TB Hot
print(estimate_storage_cost(10, "cool", "LRS"))  # 10 TB Cool (45% savings)
print(estimate_storage_cost(10, "cold", "LRS"))  # 10 TB Cold (80% savings)
```

---

## 🖥️ Compute Optimization

### VM Selection Strategy

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    VM OPTIMIZATION                                       │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  CHOOSE THE RIGHT SERIES                                               │
│  ───────────────────────                                               │
│                                                                         │
│  Workload              Recommended Series    Why                       │
│  ────────              ─────────────────     ───                       │
│  General Spark         D-series v5          Balanced CPU/Memory        │
│  Memory-intensive      E-series v5          High memory ratio          │
│  Compute-intensive     F-series v2          High CPU, less memory     │
│  Storage-intensive     L-series v3          Local NVMe, high IOPS     │
│  GPU (ML/DL)          NC/ND-series         NVIDIA GPUs                │
│                                                                         │
│  COST OPTIMIZATION OPTIONS                                             │
│  ─────────────────────────                                             │
│                                                                         │
│  Option              Savings     Trade-off                             │
│  ──────              ───────     ─────────                             │
│  Spot VMs            Up to 90%   Can be evicted                       │
│  Reserved Instances  30-72%      Commitment (1-3 years)               │
│  Azure Hybrid        Up to 40%   Use existing licenses                │
│  Burstable (B-series) 50-60%     Lower baseline performance          │
│                                                                         │
│  SPOT VMs BEST FOR:                                                    │
│  ─────────────────                                                     │
│  ├── Batch processing (can restart)                                   │
│  ├── Dev/test environments                                            │
│  ├── Spark workers (not driver)                                       │
│  └── Stateless workloads                                              │
│                                                                         │
│  AVOID SPOT FOR:                                                       │
│  ───────────────                                                       │
│  ├── Production serving layer                                         │
│  ├── Single point of failure                                          │
│  └── Long-running, non-restartable jobs                              │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Auto-Shutdown Script

```bash
# Azure CLI - Schedule VM shutdown
az vm auto-shutdown \
    --resource-group rg-data \
    --name vm-dev-spark \
    --time 1900 \
    --timezone "Central European Standard Time"

# For multiple VMs
for vm in vm-dev-01 vm-dev-02 vm-dev-03; do
    az vm auto-shutdown \
        --resource-group rg-data \
        --name $vm \
        --time 1900
done
```

---

## 🧱 Databricks Optimization

### Cluster Optimization

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    DATABRICKS COST OPTIMIZATION                          │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  COST COMPONENTS                                                        │
│  ───────────────                                                        │
│  Total Cost = DBU Cost + VM Cost + Storage I/O                         │
│                                                                         │
│  DBU PRICING (Premium, Jobs):                                          │
│  ├── Jobs Compute: $0.30/DBU                                          │
│  ├── All-Purpose: $0.55/DBU                                           │
│  └── SQL: $0.22/DBU                                                   │
│                                                                         │
│  ══════════════════════════════════════════════════════════════════    │
│                                                                         │
│  OPTIMIZATION STRATEGIES                                               │
│  ───────────────────────                                               │
│                                                                         │
│  1. USE JOBS CLUSTERS (not All-Purpose)                               │
│     ├── Jobs: $0.30/DBU vs All-Purpose: $0.55/DBU                    │
│     └── 45% savings just by using right cluster type!                │
│                                                                         │
│  2. ENABLE AUTO-TERMINATION                                           │
│     ├── Set to 10-30 minutes of inactivity                           │
│     └── Prevents forgotten running clusters                          │
│                                                                         │
│  3. USE AUTOSCALING                                                    │
│     ├── Min workers = 1-2                                             │
│     ├── Max workers = what job needs                                  │
│     └── Scale down during low demand                                  │
│                                                                         │
│  4. RIGHT-SIZE INSTANCES                                               │
│     ├── Start small, scale up if needed                              │
│     ├── Memory-optimized for Spark shuffles                          │
│     └── Avoid over-provisioning                                       │
│                                                                         │
│  5. USE SPOT INSTANCES FOR WORKERS                                    │
│     ├── Driver: On-demand (stable)                                   │
│     ├── Workers: Spot (cost-effective)                               │
│     └── Up to 90% savings on workers                                 │
│                                                                         │
│  6. PHOTON ENGINE                                                      │
│     ├── 2-8x faster queries                                          │
│     ├── Same DBU price                                               │
│     └── Less runtime = less cost                                     │
│                                                                         │
│  7. CLUSTER POOLS                                                      │
│     ├── Pre-warm VMs for faster startup                              │
│     ├── Reduce cold start time                                       │
│     └── Share idle capacity                                          │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Databricks Cluster Configuration

```json
// Cost-optimized Job Cluster Configuration
{
    "cluster_name": "cost-optimized-job",
    "spark_version": "13.3.x-scala2.12",
    "node_type_id": "Standard_D4ds_v5",
    "driver_node_type_id": "Standard_D4ds_v5",
    "autoscale": {
        "min_workers": 2,
        "max_workers": 10
    },
    "autotermination_minutes": 20,
    "enable_elastic_disk": true,
    "azure_attributes": {
        "first_on_demand": 1,
        "availability": "SPOT_WITH_FALLBACK_AZURE",
        "spot_bid_max_price": -1
    },
    "spark_conf": {
        "spark.databricks.delta.optimizeWrite.enabled": "true",
        "spark.databricks.delta.autoCompact.enabled": "true",
        "spark.databricks.io.cache.enabled": "true"
    },
    "runtime_engine": "PHOTON"
}
```

### Databricks Cost Comparison

```python
# Cost comparison: All-Purpose vs Jobs Cluster
def compare_cluster_costs(
    hours_per_day: float,
    workers: int,
    days_per_month: int = 22
):
    """Compare monthly costs between cluster types"""
    
    # DBU per hour (approximate for Standard_D4ds_v5)
    dbu_per_vm_hour = 1.0
    
    # Prices
    all_purpose_dbu_price = 0.55
    jobs_dbu_price = 0.30
    vm_price_per_hour = 0.192  # Standard_D4ds_v5
    
    total_hours = hours_per_day * days_per_month
    total_vms = workers + 1  # workers + driver
    
    # All-Purpose cost
    ap_dbu_cost = total_hours * total_vms * dbu_per_vm_hour * all_purpose_dbu_price
    ap_vm_cost = total_hours * total_vms * vm_price_per_hour
    ap_total = ap_dbu_cost + ap_vm_cost
    
    # Jobs cluster cost
    jobs_dbu_cost = total_hours * total_vms * dbu_per_vm_hour * jobs_dbu_price
    jobs_vm_cost = total_hours * total_vms * vm_price_per_hour
    jobs_total = jobs_dbu_cost + jobs_vm_cost
    
    # With Spot VMs (workers only)
    spot_discount = 0.7  # 70% discount on workers
    spot_vm_cost = (total_hours * vm_price_per_hour) + \
                   (total_hours * workers * vm_price_per_hour * (1 - spot_discount))
    spot_total = jobs_dbu_cost + spot_vm_cost
    
    return {
        "all_purpose": round(ap_total, 2),
        "jobs_cluster": round(jobs_total, 2),
        "jobs_with_spot": round(spot_total, 2),
        "savings_jobs_vs_ap": f"{round((1 - jobs_total/ap_total) * 100, 1)}%",
        "savings_spot_vs_ap": f"{round((1 - spot_total/ap_total) * 100, 1)}%"
    }

# Example: 8 hours/day, 4 workers
print(compare_cluster_costs(8, 4))
# Output: All-Purpose: $X, Jobs: $Y (25% savings), Jobs+Spot: $Z (60% savings)
```

---

## 📊 Synapse Optimization

### Dedicated Pool Optimization

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    SYNAPSE DEDICATED POOL OPTIMIZATION                   │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  COST DRIVER: DWU-hours (charged even when idle!)                      │
│                                                                         │
│  CRITICAL OPTIMIZATION: PAUSE WHEN NOT IN USE                          │
│  ────────────────────────────────────────────                          │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │  DW1000c @ $12/hour                                             │   │
│  │                                                                  │   │
│  │  Running 24/7:     $12 × 24 × 30 = $8,640/month                │   │
│  │  Business hours:   $12 × 10 × 22 = $2,640/month   (70% savings)│   │
│  │  With auto-pause:  Even less (pay only for queries)            │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  AUTO-PAUSE STRATEGIES                                                  │
│  ────────────────────                                                   │
│  ├── Schedule pause/resume with Azure Automation                      │
│  ├── Use Synapse REST API in pipelines                                │
│  └── Set up Logic App for schedule                                    │
│                                                                         │
│  SCALING STRATEGIES                                                     │
│  ─────────────────                                                      │
│  ├── Start with DW100c for dev/test                                  │
│  ├── Scale up for heavy ETL, scale down after                        │
│  ├── Different DWU for day vs night                                  │
│  └── Use Serverless for ad-hoc queries                               │
│                                                                         │
│  QUERY OPTIMIZATION                                                     │
│  ─────────────────                                                      │
│  ├── Use proper distribution (HASH for facts, REPLICATE for dims)    │
│  ├── Create statistics                                               │
│  ├── Use result set caching                                          │
│  └── Avoid SELECT * (use column projection)                          │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Auto-Pause Script

```python
# Azure Automation Runbook - Pause Synapse Pool
import azure.mgmt.synapse
from azure.identity import DefaultAzureCredential

def pause_synapse_pool():
    credential = DefaultAzureCredential()
    
    client = azure.mgmt.synapse.SynapseManagementClient(
        credential,
        subscription_id="your-subscription-id"
    )
    
    # Pause the pool
    client.sql_pools.pause(
        resource_group_name="rg-analytics",
        workspace_name="synapse-workspace",
        sql_pool_name="dedicatedpool"
    )
    
    print("Pool paused successfully")

def resume_synapse_pool():
    credential = DefaultAzureCredential()
    
    client = azure.mgmt.synapse.SynapseManagementClient(
        credential,
        subscription_id="your-subscription-id"
    )
    
    # Resume the pool
    client.sql_pools.resume(
        resource_group_name="rg-analytics",
        workspace_name="synapse-workspace",
        sql_pool_name="dedicatedpool"
    )
    
    print("Pool resumed successfully")
```

### Serverless vs Dedicated Decision

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    SERVERLESS vs DEDICATED DECISION                      │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  USE SERVERLESS WHEN:                                                   │
│  ────────────────────                                                   │
│  ├── Ad-hoc exploration                                               │
│  ├── Querying Data Lake directly                                      │
│  ├── Unpredictable/sporadic workloads                                │
│  ├── < 1 TB data processed per day                                   │
│  └── Cost-sensitive scenarios                                         │
│                                                                         │
│  Pricing: ~$5 per TB scanned                                          │
│                                                                         │
│  USE DEDICATED WHEN:                                                    │
│  ──────────────────                                                     │
│  ├── Predictable, heavy workloads                                    │
│  ├── Need consistent sub-second performance                          │
│  ├── Complex queries with many joins                                 │
│  ├── High concurrency                                                │
│  └── > 10 TB processed per day (do the math!)                       │
│                                                                         │
│  BREAK-EVEN ANALYSIS (approximate):                                    │
│  ─────────────────────────────────                                     │
│                                                                         │
│  DW100c = ~$1.50/hour = ~$36/day (if running 24h)                     │
│  Serverless at $5/TB                                                   │
│                                                                         │
│  Break-even ≈ 7 TB/day                                                │
│  < 7 TB/day → Serverless cheaper                                      │
│  > 7 TB/day → Dedicated might be cheaper                              │
│                                                                         │
│  But consider:                                                         │
│  - Dedicated can pause (don't pay when idle)                         │
│  - Serverless: No management overhead                                 │
│  - Dedicated: Better for concurrent users                             │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📡 Streaming Optimization

### Event Hubs Optimization

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    EVENT HUBS COST OPTIMIZATION                          │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  COST COMPONENTS                                                        │
│  ───────────────                                                        │
│  ├── Throughput Units (TU) - $0.028/hour per TU                       │
│  ├── Ingress events (first 1M free, then $0.028/M)                   │
│  ├── Capture storage (ADLS costs)                                     │
│  └── Premium: Processing Units instead of TU                          │
│                                                                         │
│  OPTIMIZATION STRATEGIES                                               │
│  ───────────────────────                                               │
│                                                                         │
│  1. AUTO-INFLATE                                                       │
│     ├── Start with minimum TUs                                        │
│     ├── Auto-scale up when needed                                     │
│     ├── Set maximum to control costs                                  │
│     └── Better than over-provisioning                                 │
│                                                                         │
│  2. BATCH EVENTS                                                       │
│     ├── Send events in batches, not one-by-one                       │
│     ├── More efficient TU usage                                       │
│     └── Reduces number of calls                                       │
│                                                                         │
│  3. PARTITION COUNT                                                    │
│     ├── More partitions = more parallelism                           │
│     ├── But can't reduce after creation                              │
│     └── Start conservative, can add partitions                       │
│                                                                         │
│  4. CAPTURE TO ADLS                                                    │
│     ├── Auto-archive to cheaper storage                              │
│     ├── Use for replay, not real-time                                │
│     └── Set appropriate time/size windows                            │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Stream Analytics Optimization

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    STREAM ANALYTICS OPTIMIZATION                         │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  COST: Streaming Units (SU) @ ~$0.11/hour per SU                       │
│  Minimum: 1/3 SU (Serverless) or 1 SU (Standard)                      │
│                                                                         │
│  OPTIMIZATION STRATEGIES                                               │
│  ───────────────────────                                               │
│                                                                         │
│  1. USE SERVERLESS TIER FOR VARIABLE WORKLOADS                        │
│     ├── Auto-scales from 1/3 to 64 SU                                │
│     └── Pay only for what you use                                    │
│                                                                         │
│  2. OPTIMIZE QUERIES                                                   │
│     ├── Partition inputs and outputs                                 │
│     ├── Use TIMESTAMP BY for better parallelism                      │
│     ├── Avoid cross-partition operations                             │
│     └── Use temporal windows appropriately                           │
│                                                                         │
│  3. EMBARRASSINGLY PARALLEL JOBS                                      │
│     ├── Partition input = Partition output                           │
│     └── Scales linearly with SUs                                     │
│                                                                         │
│  4. CONSIDER ALTERNATIVES                                              │
│     ├── Spark Streaming: For complex logic                           │
│     ├── Azure Functions: For simple transforms                       │
│     └── Event Hubs + Cosmos: Direct ingestion                        │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔄 Data Factory Optimization

### ADF Cost Components

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    DATA FACTORY COST OPTIMIZATION                        │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  COST COMPONENTS                                                        │
│  ───────────────                                                        │
│  ├── Orchestration: Activity runs ($1/1000 runs)                      │
│  ├── Data Movement: DIU-hours ($0.25/DIU-hour)                        │
│  ├── Pipeline Activities: $0.005/activity (first 5 free)             │
│  ├── Data Flow: vCore-hours (cluster cost)                           │
│  └── Integration Runtime: Self-hosted IR (free, but VM cost)         │
│                                                                         │
│  OPTIMIZATION STRATEGIES                                               │
│  ───────────────────────                                               │
│                                                                         │
│  1. COPY ACTIVITY                                                      │
│     ├── Use Auto DIU (let ADF optimize)                              │
│     ├── Enable parallel copy                                         │
│     ├── Use compression (fewer bytes = faster)                       │
│     └── Bulk inserts for SQL destinations                            │
│                                                                         │
│  2. DATA FLOWS                                                         │
│     ├── Enable TTL (keep cluster warm)                               │
│     ├── Use compute-optimized nodes                                  │
│     ├── Partition data appropriately                                 │
│     └── Consider Databricks for complex transforms                   │
│                                                                         │
│  3. SCHEDULING                                                         │
│     ├── Batch small runs together                                    │
│     ├── Use tumbling windows efficiently                             │
│     └── Avoid too-frequent scheduling                                │
│                                                                         │
│  4. SELF-HOSTED IR                                                     │
│     ├── Use for on-premises sources                                  │
│     ├── Right-size the VM                                            │
│     └── Consider auto-shutdown                                       │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📅 Reserved Capacity

### Reservation Options

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE RESERVED CAPACITY                               │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  RESERVATION SAVINGS                                                    │
│  ───────────────────                                                    │
│                                                                         │
│  Service              1-Year Savings    3-Year Savings                 │
│  ───────              ──────────────    ──────────────                 │
│  Virtual Machines     ~30-40%           ~50-72%                        │
│  Databricks DBU       ~30%              ~45%                           │
│  Cosmos DB            ~20%              ~30%                           │
│  Synapse DWU          ~25%              ~40%                           │
│  SQL Database         ~30%              ~50%                           │
│  Blob Storage         ~30%              ~45%                           │
│                                                                         │
│  HOW TO BUY                                                             │
│  ──────────                                                             │
│  1. Azure Portal → Reservations → Add                                  │
│  2. Select product (VMs, Databricks, etc.)                            │
│  3. Choose term (1 or 3 years)                                        │
│  4. Select quantity                                                    │
│  5. Pay upfront or monthly                                            │
│                                                                         │
│  BEST PRACTICES                                                         │
│  ──────────────                                                         │
│  ├── Analyze 30+ days of usage first                                  │
│  ├── Use Azure Advisor recommendations                                │
│  ├── Start with 1-year to test                                       │
│  ├── Reserve baseline, use pay-as-you-go for spikes                  │
│  └── Review and adjust annually                                       │
│                                                                         │
│  FLEXIBILITY                                                            │
│  ───────────                                                            │
│  ├── Exchange for different size/region                               │
│  ├── Return within 72 hours for full refund                          │
│  ├── Cancel after (pro-rated refund, 12% fee)                        │
│  └── Instance size flexibility (within family)                        │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Reserved Capacity Calculator

```python
def calculate_reservation_savings(
    current_monthly_cost: float,
    utilization_percent: float = 100,
    term_years: int = 1
) -> dict:
    """Calculate potential savings from reserved capacity"""
    
    # Approximate savings percentages
    savings_rates = {
        1: 0.35,  # 35% for 1-year
        3: 0.55   # 55% for 3-year
    }
    
    savings_rate = savings_rates.get(term_years, 0.35)
    
    # Calculate
    annual_current = current_monthly_cost * 12
    reserved_annual = annual_current * (1 - savings_rate)
    annual_savings = annual_current - reserved_annual
    
    # Adjust for utilization
    effective_savings = annual_savings * (utilization_percent / 100)
    
    # Break-even
    break_even_utilization = (1 - savings_rate) * 100
    
    return {
        "current_annual_cost": round(annual_current, 2),
        "reserved_annual_cost": round(reserved_annual, 2),
        "annual_savings": round(annual_savings, 2),
        "effective_savings": round(effective_savings, 2),
        "break_even_utilization": f"{round(break_even_utilization, 1)}%",
        "recommendation": "Buy reservation" if utilization_percent > break_even_utilization else "Stay pay-as-you-go"
    }

# Example: $5,000/month, 80% utilization, 1-year term
print(calculate_reservation_savings(5000, 80, 1))
```

---

## 📈 Monitoring & Alerting

### Cost Management Setup

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    COST MONITORING                                       │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  1. AZURE COST MANAGEMENT                                              │
│  ────────────────────────                                              │
│  ├── Cost analysis by resource group, tag, service                    │
│  ├── Budget alerts                                                    │
│  ├── Forecasting                                                      │
│  └── Export to storage for analysis                                   │
│                                                                         │
│  2. BUDGET ALERTS                                                      │
│  ────────────────                                                      │
│  ├── Set monthly budgets per RG/subscription                         │
│  ├── Alert at 50%, 80%, 100% of budget                              │
│  ├── Email + Action Groups                                           │
│  └── Automate responses (scale down, pause)                          │
│                                                                         │
│  3. AZURE ADVISOR                                                      │
│  ────────────────                                                      │
│  ├── Right-sizing recommendations                                     │
│  ├── Unused resources                                                 │
│  ├── Reserved instance suggestions                                    │
│  └── Review weekly                                                    │
│                                                                         │
│  4. TAGS FOR COST ALLOCATION                                           │
│  ───────────────────────────                                           │
│  ├── Environment: prod/dev/test                                       │
│  ├── CostCenter: department code                                      │
│  ├── Project: project name                                            │
│  └── Owner: team/person responsible                                   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Budget Alert Setup

```bash
# Azure CLI - Create budget with alerts
az consumption budget create \
    --budget-name "DataPlatform-Monthly" \
    --amount 10000 \
    --category Cost \
    --resource-group rg-data-platform \
    --time-grain Monthly \
    --start-date "2024-01-01" \
    --end-date "2024-12-31"

# Add alert notification
az consumption budget create \
    --budget-name "DataPlatform-Monthly" \
    --amount 10000 \
    --category Cost \
    --resource-group rg-data-platform \
    --time-grain Monthly \
    --notifications '[
        {
            "enabled": true,
            "operator": "GreaterThanOrEqualTo",
            "threshold": 80,
            "contactEmails": ["data-team@company.com"],
            "contactGroups": [],
            "thresholdType": "Actual"
        },
        {
            "enabled": true,
            "operator": "GreaterThan",
            "threshold": 100,
            "contactEmails": ["data-team@company.com", "finance@company.com"],
            "contactGroups": [],
            "thresholdType": "Forecasted"
        }
    ]'
```

---

## 🏗️ Architecture Patterns for Cost

### Cost-Optimized Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    COST-OPTIMIZED DATA PLATFORM                          │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│                         INGESTION                                       │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │  Event Hubs (Auto-inflate) │ Data Factory (batched schedules)   │   │
│  └───────────────────────────────────────────────────────────────── ┘   │
│                               │                                         │
│                               ▼                                         │
│                         STORAGE                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                    ADLS Gen2 (LRS)                               │   │
│  │                                                                  │   │
│  │  Bronze (Hot)     Silver (Cool)     Gold (Hot)                  │   │
│  │  └─ Lifecycle ───► Auto-tier after 30 days                      │   │
│  │                                                                  │   │
│  │  Archive after 365 days (compliance only)                       │   │
│  │  Delta Lake format (compressed Parquet)                         │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                               │                                         │
│                               ▼                                         │
│                         PROCESSING                                      │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                                                                  │   │
│  │  Databricks Jobs Clusters (not All-Purpose)                     │   │
│  │  ├── Spot VMs for workers                                      │   │
│  │  ├── Auto-terminate: 15 min                                    │   │
│  │  ├── Autoscale: 2-10 workers                                   │   │
│  │  └── Photon enabled                                            │   │
│  │                                                                  │   │
│  │  Reserved Databricks DBU (1-year) for baseline                 │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                               │                                         │
│                               ▼                                         │
│                         SERVING                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                                                                  │   │
│  │  Synapse Serverless (ad-hoc queries)                           │   │
│  │  └─ No upfront cost, pay per query                             │   │
│  │                                                                  │   │
│  │  Synapse Dedicated (scheduled analytics)                       │   │
│  │  └─ Auto-pause evenings/weekends                               │   │
│  │  └─ Scale down after ETL                                       │   │
│  │                                                                  │   │
│  │  Power BI (Import mode with scheduled refresh)                 │   │
│  │  └─ Not DirectQuery (reduces Synapse queries)                  │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  GOVERNANCE                                                             │
│  ──────────                                                             │
│  ├── Budgets with 80% alerts                                          │
│  ├── Weekly Azure Advisor review                                      │
│  ├── Tagging for cost allocation                                      │
│  └── Monthly optimization review                                      │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## ✅ Checklist Optimisation

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    COST OPTIMIZATION CHECKLIST                           │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  STORAGE:                                                                │
│  □ Lifecycle policies configured                                        │
│  □ Cold data moved to Cool/Cold/Archive                                 │
│  □ Using Parquet/Delta (not CSV/JSON)                                   │
│  □ File sizes optimized (100MB-1GB)                                     │
│  □ Soft delete retention minimized                                      │
│  □ Versioning disabled where not needed                                 │
│  □ LRS for non-critical data                                            │
│                                                                          │
│  DATABRICKS:                                                             │
│  □ Using Jobs clusters (not All-Purpose)                                │
│  □ Auto-termination enabled (10-30 min)                                 │
│  □ Autoscaling configured                                               │
│  □ Spot VMs for workers                                                 │
│  □ Photon enabled                                                       │
│  □ Cluster pools for frequently used configs                            │
│  □ Reserved capacity for baseline                                       │
│                                                                          │
│  SYNAPSE:                                                                │
│  □ Dedicated pool paused when not in use                                │
│  □ Auto-pause scheduled                                                 │
│  □ Right-sized DWU level                                                │
│  □ Serverless for ad-hoc queries                                        │
│  □ Result caching enabled                                               │
│  □ Statistics up to date                                                │
│                                                                          │
│  STREAMING:                                                              │
│  □ Event Hubs auto-inflate enabled                                      │
│  □ TU not over-provisioned                                              │
│  □ Stream Analytics SU optimized                                        │
│                                                                          │
│  DATA FACTORY:                                                           │
│  □ Auto DIU for copy activities                                         │
│  □ Data flows TTL configured                                            │
│  □ Schedules consolidated                                               │
│                                                                          │
│  GENERAL:                                                                │
│  □ Budget alerts configured                                             │
│  □ Azure Advisor reviewed                                               │
│  □ Resources tagged for allocation                                      │
│  □ Dev/test resources auto-shutdown                                     │
│  □ Reserved capacity evaluated                                          │
│  □ Unused resources identified and removed                              │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📝 Checklist Entretien

```
┌─────────────────────────────────────────────────────────────────────────┐
│                 CHECKLIST ENTRETIEN COST OPTIMIZATION                    │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  CONCEPTS:                                                               │
│  □ Principaux cost drivers Big Data ?                                   │
│    → Compute (50-60%), Storage (20-30%), Network (5-10%)               │
│  □ Différence CapEx vs OpEx ?                                           │
│    → CapEx=buy hardware, OpEx=pay-as-you-go (cloud)                    │
│                                                                          │
│  STORAGE:                                                                │
│  □ Comment réduire storage costs ?                                      │
│    → Lifecycle policies, Cold/Archive tiers, Parquet format            │
│  □ Access tiers ?                                                       │
│    → Hot, Cool (30d), Cold (90d), Archive (180d)                      │
│                                                                          │
│  COMPUTE:                                                                │
│  □ Comment économiser sur VMs ?                                         │
│    → Spot VMs, Reserved Instances, right-sizing, auto-shutdown         │
│  □ Spot VMs - quand utiliser ?                                          │
│    → Batch processing, dev/test, stateless workers                     │
│  □ Reserved Instances savings ?                                         │
│    → 1-year: ~35%, 3-year: ~55%                                       │
│                                                                          │
│  DATABRICKS:                                                             │
│  □ Jobs vs All-Purpose cluster ?                                        │
│    → Jobs: $0.30/DBU, All-Purpose: $0.55/DBU (45% diff!)              │
│  □ Comment optimiser Databricks ?                                       │
│    → Jobs clusters, Spot workers, auto-terminate, Photon               │
│                                                                          │
│  SYNAPSE:                                                                │
│  □ Comment réduire Synapse Dedicated costs ?                            │
│    → PAUSE when idle! Auto-pause, right-size DWU                       │
│  □ Serverless vs Dedicated ?                                            │
│    → Serverless: $5/TB, Dedicated: $/hour. Break-even ~7 TB/day       │
│                                                                          │
│  MONITORING:                                                             │
│  □ Comment suivre les coûts ?                                           │
│    → Azure Cost Management, budgets, Advisor, tags                     │
│  □ Comment alerter ?                                                    │
│    → Budget alerts at 50%, 80%, 100%                                   │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Ressources

| Ressource | Lien |
|-----------|------|
| Azure Pricing Calculator | [azure.microsoft.com/pricing/calculator](https://azure.microsoft.com/pricing/calculator/) |
| Azure Cost Management | [docs.microsoft.com/azure/cost-management](https://docs.microsoft.com/azure/cost-management-billing/) |
| Azure Advisor | [docs.microsoft.com/azure/advisor](https://docs.microsoft.com/azure/advisor/) |
| Databricks Pricing | [databricks.com/product/azure-pricing](https://databricks.com/product/azure-pricing) |

---

<div align="center">

**Cost Optimization = Right-size + Shut down + Reserve + Optimize + Monitor 💰**

</div>