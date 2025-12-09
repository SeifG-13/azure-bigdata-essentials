# 🌐 Azure Network Security - Guide Complet

> **Sécurisation du réseau pour les plateformes Big Data Azure**

[![Azure](https://img.shields.io/badge/Azure-Network%20Security-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/services/virtual-network/)

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Virtual Network (VNet)](#-virtual-network-vnet)
- [Network Security Groups (NSG)](#-network-security-groups-nsg)
- [Private Endpoints](#-private-endpoints)
- [Service Endpoints](#-service-endpoints)
- [Azure Firewall](#-azure-firewall)
- [Application Gateway & WAF](#-application-gateway--waf)
- [VNet Peering](#-vnet-peering)
- [VPN & ExpressRoute](#-vpn--expressroute)
- [Big Data Network Architecture](#-big-data-network-architecture)
- [Bonnes Pratiques](#-bonnes-pratiques)
- [Checklist Entretien](#-checklist-entretien)

---

## 🎯 Vue d'ensemble

### Azure Network Security Layers

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE NETWORK SECURITY LAYERS                         │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  DEFENSE IN DEPTH - NETWORK                                            │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                                                                    │  │
│  │   INTERNET                                                        │  │
│  │   ────────                                                        │  │
│  │       │                                                           │  │
│  │       ▼                                                           │  │
│  │   ┌──────────────────────────────────────────────────────────┐   │  │
│  │   │  DDoS PROTECTION                                          │   │  │
│  │   │  (Volumetric attack mitigation)                          │   │  │
│  │   └──────────────────────────────────────────────────────────┘   │  │
│  │       │                                                           │  │
│  │       ▼                                                           │  │
│  │   ┌──────────────────────────────────────────────────────────┐   │  │
│  │   │  AZURE FIREWALL / WAF                                     │   │  │
│  │   │  (L3-L7 filtering, FQDN rules, threat intelligence)      │   │  │
│  │   └──────────────────────────────────────────────────────────┘   │  │
│  │       │                                                           │  │
│  │       ▼                                                           │  │
│  │   ┌──────────────────────────────────────────────────────────┐   │  │
│  │   │  VIRTUAL NETWORK                                          │   │  │
│  │   │  (Network isolation, segmentation)                        │   │  │
│  │   │                                                           │   │  │
│  │   │   ┌────────────────────────────────────────────────────┐ │   │  │
│  │   │   │  NSG (Network Security Groups)                      │ │   │  │
│  │   │   │  (L4 stateful firewall per subnet/NIC)             │ │   │  │
│  │   │   │                                                     │ │   │  │
│  │   │   │   ┌──────────────────────────────────────────────┐ │ │   │  │
│  │   │   │   │  SUBNET                                       │ │ │   │  │
│  │   │   │   │                                               │ │ │   │  │
│  │   │   │   │   ┌────────────────────────────────────────┐ │ │ │   │  │
│  │   │   │   │   │  RESOURCE (VM, Private Endpoint, etc.)│ │ │ │   │  │
│  │   │   │   │   └────────────────────────────────────────┘ │ │ │   │  │
│  │   │   │   │                                               │ │ │   │  │
│  │   │   │   └──────────────────────────────────────────────┘ │ │   │  │
│  │   │   │                                                     │ │   │  │
│  │   │   └────────────────────────────────────────────────────┘ │   │  │
│  │   │                                                           │   │  │
│  │   └──────────────────────────────────────────────────────────┘   │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  NETWORK SERVICES COMPARISON:                                          │
│  ├── DDoS Protection: Volumetric attacks at edge                      │
│  ├── Azure Firewall: Central L3-L7 filtering, FQDN                   │
│  ├── WAF: HTTP/HTTPS inspection, OWASP rules                         │
│  ├── NSG: Stateful L4 rules per subnet/NIC                           │
│  └── Private Endpoints: Private access to PaaS                       │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Network Services Overview

| Service | Layer | Purpose | Scope |
|---------|-------|---------|-------|
| **DDoS Protection** | L3-L4 | Volumetric attack mitigation | VNet/Public IPs |
| **Azure Firewall** | L3-L7 | Central network filtering | Hub VNet |
| **WAF** | L7 | HTTP/HTTPS protection | App Gateway/Front Door |
| **NSG** | L4 | Stateful traffic rules | Subnet/NIC |
| **ASG** | L4 | Application grouping | VMs/NICs |
| **Private Endpoint** | L3 | Private PaaS access | Subnet |
| **Service Endpoint** | L3 | Optimized PaaS routing | Subnet |
| **VNet Peering** | L3 | VNet-to-VNet connectivity | Regional/Global |

---

## 🏢 Virtual Network (VNet)

### VNet Concepts

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    VIRTUAL NETWORK (VNet)                                │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  VNet = Private network in Azure (isolated by default)                 │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │  VNet: vnet-data-platform                                          │  │
│  │  Address Space: 10.0.0.0/16 (65,536 addresses)                    │  │
│  │                                                                    │  │
│  │  ┌─────────────────────────────────────────────────────────────┐  │  │
│  │  │  Subnet: subnet-frontend     10.0.1.0/24 (256 addresses)   │  │  │
│  │  │  ├── NSG: nsg-frontend                                      │  │  │
│  │  │  ├── VM: vm-web-01                                          │  │  │
│  │  │  └── VM: vm-web-02                                          │  │  │
│  │  └─────────────────────────────────────────────────────────────┘  │  │
│  │                                                                    │  │
│  │  ┌─────────────────────────────────────────────────────────────┐  │  │
│  │  │  Subnet: subnet-backend      10.0.2.0/24                    │  │  │
│  │  │  ├── NSG: nsg-backend                                       │  │  │
│  │  │  ├── VM: vm-api-01                                          │  │  │
│  │  │  └── Service Endpoint: Microsoft.Storage                    │  │  │
│  │  └─────────────────────────────────────────────────────────────┘  │  │
│  │                                                                    │  │
│  │  ┌─────────────────────────────────────────────────────────────┐  │  │
│  │  │  Subnet: subnet-data         10.0.3.0/24                    │  │  │
│  │  │  ├── NSG: nsg-data                                          │  │  │
│  │  │  ├── Private Endpoint: pe-storage                          │  │  │
│  │  │  ├── Private Endpoint: pe-keyvault                         │  │  │
│  │  │  └── Private Endpoint: pe-sql                              │  │  │
│  │  └─────────────────────────────────────────────────────────────┘  │  │
│  │                                                                    │  │
│  │  ┌─────────────────────────────────────────────────────────────┐  │  │
│  │  │  Subnet: AzureBastionSubnet  10.0.255.0/26 (Required name) │  │  │
│  │  │  └── Bastion: bastion-data                                 │  │  │
│  │  └─────────────────────────────────────────────────────────────┘  │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  RESERVED ADDRESSES (per subnet):                                      │
│  ├── .0 = Network address                                             │
│  ├── .1 = Default gateway                                             │
│  ├── .2, .3 = Azure DNS                                               │
│  └── .255 = Broadcast (for /24)                                       │
│  Available in /24: 256 - 5 = 251 addresses                            │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Create VNet

```bash
# Create VNet
az network vnet create \
    --name "vnet-data-platform" \
    --resource-group "rg-network" \
    --location "westeurope" \
    --address-prefixes "10.0.0.0/16"

# Create subnets
az network vnet subnet create \
    --name "subnet-frontend" \
    --resource-group "rg-network" \
    --vnet-name "vnet-data-platform" \
    --address-prefixes "10.0.1.0/24"

az network vnet subnet create \
    --name "subnet-backend" \
    --resource-group "rg-network" \
    --vnet-name "vnet-data-platform" \
    --address-prefixes "10.0.2.0/24" \
    --service-endpoints "Microsoft.Storage" "Microsoft.Sql" "Microsoft.KeyVault"

az network vnet subnet create \
    --name "subnet-privateendpoints" \
    --resource-group "rg-network" \
    --vnet-name "vnet-data-platform" \
    --address-prefixes "10.0.3.0/24" \
    --disable-private-endpoint-network-policies true

# Create Bastion subnet (required name)
az network vnet subnet create \
    --name "AzureBastionSubnet" \
    --resource-group "rg-network" \
    --vnet-name "vnet-data-platform" \
    --address-prefixes "10.0.255.0/26"
```

---

## 🛡️ Network Security Groups (NSG)

### NSG Concepts

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    NETWORK SECURITY GROUPS (NSG)                         │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  NSG = Stateful L4 firewall (IP, Port, Protocol)                       │
│                                                                         │
│  RULE PROPERTIES:                                                       │
│  ────────────────                                                       │
│  ├── Priority: 100-4096 (lower = higher priority)                     │
│  ├── Source: IP, CIDR, Service Tag, ASG                               │
│  ├── Source Port: *, range, or specific                               │
│  ├── Destination: IP, CIDR, Service Tag, ASG                          │
│  ├── Destination Port: *, range, or specific                          │
│  ├── Protocol: TCP, UDP, ICMP, Any                                    │
│  └── Action: Allow or Deny                                            │
│                                                                         │
│  SERVICE TAGS (built-in):                                               │
│  ─────────────────────────                                              │
│  Internet         = All public internet                                │
│  VirtualNetwork   = VNet + peered VNets                               │
│  AzureLoadBalancer = Azure health probes                              │
│  AzureCloud       = All Azure public IPs                              │
│  Storage          = Azure Storage                                      │
│  Sql              = Azure SQL                                          │
│  AzureKeyVault    = Key Vault                                         │
│  EventHub         = Event Hubs                                        │
│  DataFactory      = Data Factory                                      │
│                                                                         │
│  DEFAULT RULES (cannot be deleted):                                    │
│  ──────────────────────────────────                                    │
│                                                                         │
│  INBOUND:                                                              │
│  ├── 65000: Allow VNet → VNet                                        │
│  ├── 65001: Allow AzureLoadBalancer → Any                            │
│  └── 65500: Deny Any → Any                                           │
│                                                                         │
│  OUTBOUND:                                                             │
│  ├── 65000: Allow VNet → VNet                                        │
│  ├── 65001: Allow Any → Internet                                     │
│  └── 65500: Deny Any → Any                                           │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### NSG Rules Example

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    NSG: nsg-backend                                      │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  INBOUND RULES:                                                         │
│  ──────────────                                                         │
│  ┌────────┬─────────────────┬────────┬─────────────────┬────────────┐  │
│  │Priority│ Source          │ Port   │ Destination     │ Action     │  │
│  ├────────┼─────────────────┼────────┼─────────────────┼────────────┤  │
│  │ 100    │ subnet-frontend │ 443    │ subnet-backend  │ Allow      │  │
│  │ 110    │ subnet-frontend │ 80     │ subnet-backend  │ Allow      │  │
│  │ 200    │ AzureLoadBalancer│ *     │ Any             │ Allow      │  │
│  │ 4096   │ Any             │ *      │ Any             │ Deny       │  │
│  └────────┴─────────────────┴────────┴─────────────────┴────────────┘  │
│                                                                         │
│  OUTBOUND RULES:                                                        │
│  ───────────────                                                        │
│  ┌────────┬─────────────────┬────────┬─────────────────┬────────────┐  │
│  │Priority│ Source          │ Port   │ Destination     │ Action     │  │
│  ├────────┼─────────────────┼────────┼─────────────────┼────────────┤  │
│  │ 100    │ subnet-backend  │ 443    │ Storage         │ Allow      │  │
│  │ 110    │ subnet-backend  │ 443    │ AzureKeyVault   │ Allow      │  │
│  │ 120    │ subnet-backend  │ 1433   │ Sql             │ Allow      │  │
│  │ 130    │ subnet-backend  │ 443    │ AzureMonitor    │ Allow      │  │
│  │ 4096   │ Any             │ *      │ Internet        │ Deny       │  │
│  └────────┴─────────────────┴────────┴─────────────────┴────────────┘  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Create and Assign NSG

```bash
# Create NSG
az network nsg create \
    --name "nsg-backend" \
    --resource-group "rg-network" \
    --location "westeurope"

# Add inbound rule - Allow HTTPS from frontend
az network nsg rule create \
    --nsg-name "nsg-backend" \
    --resource-group "rg-network" \
    --name "Allow-HTTPS-Frontend" \
    --priority 100 \
    --direction Inbound \
    --access Allow \
    --protocol Tcp \
    --source-address-prefixes "10.0.1.0/24" \
    --source-port-ranges "*" \
    --destination-address-prefixes "10.0.2.0/24" \
    --destination-port-ranges 443

# Add outbound rule - Allow Storage
az network nsg rule create \
    --nsg-name "nsg-backend" \
    --resource-group "rg-network" \
    --name "Allow-Storage" \
    --priority 100 \
    --direction Outbound \
    --access Allow \
    --protocol Tcp \
    --source-address-prefixes "*" \
    --source-port-ranges "*" \
    --destination-address-prefixes "Storage" \
    --destination-port-ranges 443

# Deny all outbound internet
az network nsg rule create \
    --nsg-name "nsg-backend" \
    --resource-group "rg-network" \
    --name "Deny-Internet" \
    --priority 4096 \
    --direction Outbound \
    --access Deny \
    --protocol "*" \
    --source-address-prefixes "*" \
    --source-port-ranges "*" \
    --destination-address-prefixes "Internet" \
    --destination-port-ranges "*"

# Associate NSG with subnet
az network vnet subnet update \
    --name "subnet-backend" \
    --resource-group "rg-network" \
    --vnet-name "vnet-data-platform" \
    --network-security-group "nsg-backend"
```

### Application Security Groups (ASG)

```bash
# Create ASG
az network asg create \
    --name "asg-webservers" \
    --resource-group "rg-network"

az network asg create \
    --name "asg-apiserver" \
    --resource-group "rg-network"

# Associate NIC with ASG
az network nic ip-config update \
    --name "ipconfig1" \
    --nic-name "vm-web-01-nic" \
    --resource-group "rg-network" \
    --application-security-groups "asg-webservers"

# NSG rule using ASG
az network nsg rule create \
    --nsg-name "nsg-backend" \
    --resource-group "rg-network" \
    --name "Allow-Web-to-API" \
    --priority 100 \
    --direction Inbound \
    --access Allow \
    --protocol Tcp \
    --source-asgs "asg-webservers" \
    --destination-asgs "asg-apiserver" \
    --destination-port-ranges 443
```

---

## 🔒 Private Endpoints

### Private Endpoint Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    PRIVATE ENDPOINTS                                     │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  PRIVATE ENDPOINT = Private IP for PaaS service in your VNet          │
│                                                                         │
│  WITHOUT PRIVATE ENDPOINT:                                             │
│  ─────────────────────────                                             │
│                                                                         │
│  ┌─────────────┐                    ┌─────────────────────────────┐   │
│  │     VM      │──── Internet ─────▶│  Storage Account            │   │
│  │  10.0.1.5   │    (Public IP)     │  mystorageaccount.blob...   │   │
│  └─────────────┘                    │  (Public endpoint)          │   │
│                                     └─────────────────────────────┘   │
│                                                                         │
│  WITH PRIVATE ENDPOINT:                                                │
│  ──────────────────────                                                │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐ │
│  │  Virtual Network (10.0.0.0/16)                                    │ │
│  │                                                                    │ │
│  │  ┌─────────────┐        ┌─────────────────────────────────────┐  │ │
│  │  │     VM      │        │  Private Endpoint                    │  │ │
│  │  │  10.0.1.5   │───────▶│  10.0.3.10                          │  │ │
│  │  └─────────────┘        │       │                              │  │ │
│  │                         │       │ Private Link                 │  │ │
│  │                         │       ▼                              │  │ │
│  │                         │  ┌──────────────────────────────┐   │  │ │
│  │                         │  │  Storage Account             │   │  │ │
│  │                         │  │  (accessed via private IP)   │   │  │ │
│  │                         │  └──────────────────────────────┘   │  │ │
│  │                         └─────────────────────────────────────┘  │ │
│  │                                                                    │ │
│  └───────────────────────────────────────────────────────────────────┘ │
│                                                                         │
│  DNS: mystorageaccount.blob.core.windows.net → 10.0.3.10             │
│  (via Private DNS Zone: privatelink.blob.core.windows.net)            │
│                                                                         │
│  SUPPORTED SERVICES:                                                    │
│  ├── Storage (blob, file, table, queue, dfs)                         │
│  ├── Azure SQL, Cosmos DB, PostgreSQL, MySQL                         │
│  ├── Key Vault                                                        │
│  ├── Event Hubs, Service Bus                                         │
│  ├── Synapse, Databricks (some features)                             │
│  ├── Data Factory (Managed VNet IR)                                  │
│  └── Many more Azure services                                        │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Create Private Endpoint

```bash
# Create private endpoint for Storage
az network private-endpoint create \
    --name "pe-storage-data" \
    --resource-group "rg-network" \
    --vnet-name "vnet-data-platform" \
    --subnet "subnet-privateendpoints" \
    --private-connection-resource-id "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Storage/storageAccounts/mystorageaccount" \
    --group-id blob \
    --connection-name "storage-connection"

# Create private DNS zone
az network private-dns zone create \
    --resource-group "rg-network" \
    --name "privatelink.blob.core.windows.net"

# Link DNS zone to VNet
az network private-dns link vnet create \
    --resource-group "rg-network" \
    --zone-name "privatelink.blob.core.windows.net" \
    --name "dns-link-storage" \
    --virtual-network "vnet-data-platform" \
    --registration-enabled false

# Create DNS zone group (auto-creates A record)
az network private-endpoint dns-zone-group create \
    --resource-group "rg-network" \
    --endpoint-name "pe-storage-data" \
    --name "storage-dns-group" \
    --private-dns-zone "privatelink.blob.core.windows.net" \
    --zone-name "blob"

# Disable public access on storage account
az storage account update \
    --name "mystorageaccount" \
    --resource-group "rg-data" \
    --public-network-access Disabled
```

### Private DNS Zones

| Service | Private DNS Zone |
|---------|------------------|
| Blob Storage | `privatelink.blob.core.windows.net` |
| ADLS Gen2 | `privatelink.dfs.core.windows.net` |
| File Storage | `privatelink.file.core.windows.net` |
| Queue Storage | `privatelink.queue.core.windows.net` |
| Table Storage | `privatelink.table.core.windows.net` |
| Azure SQL | `privatelink.database.windows.net` |
| Cosmos DB | `privatelink.documents.azure.com` |
| Key Vault | `privatelink.vaultcore.azure.net` |
| Event Hubs | `privatelink.servicebus.windows.net` |
| Synapse | `privatelink.sql.azuresynapse.net` |

---

## 🔗 Service Endpoints

### Service Endpoints vs Private Endpoints

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    SERVICE ENDPOINTS vs PRIVATE ENDPOINTS                │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  SERVICE ENDPOINTS                    PRIVATE ENDPOINTS                │
│  ─────────────────                    ─────────────────                │
│                                                                         │
│  ┌─────────────┐                     ┌─────────────┐                  │
│  │     VM      │                     │     VM      │                  │
│  │  10.0.1.5   │                     │  10.0.1.5   │                  │
│  └──────┬──────┘                     └──────┬──────┘                  │
│         │                                   │                          │
│         │ Optimized route                   │ Private IP               │
│         │ (still public IP)                 ▼                          │
│         │                            ┌─────────────┐                  │
│         │                            │   Private   │                  │
│         │                            │  Endpoint   │                  │
│         │                            │  10.0.3.10  │                  │
│         │                            └──────┬──────┘                  │
│         │                                   │ Private Link             │
│         ▼                                   ▼                          │
│  ┌─────────────────────┐           ┌─────────────────────┐           │
│  │  Storage Account    │           │  Storage Account    │           │
│  │  (Public endpoint)  │           │  (Private access)   │           │
│  │  52.x.x.x           │           │  via 10.0.3.10      │           │
│  └─────────────────────┘           └─────────────────────┘           │
│                                                                         │
│  COMPARISON:                                                            │
│  ───────────                                                            │
│  │ Feature          │ Service Endpoint │ Private Endpoint │           │
│  ├──────────────────┼──────────────────┼──────────────────┤           │
│  │ Traffic path     │ Azure backbone   │ Private IP       │           │
│  │ Source IP        │ Private IP       │ Private IP       │           │
│  │ Destination IP   │ Public IP        │ Private IP       │           │
│  │ DNS              │ Public           │ Private zone     │           │
│  │ On-premises      │ ❌ No            │ ✅ Yes (via VPN) │           │
│  │ Cross-region     │ ❌ Limited       │ ✅ Yes           │           │
│  │ Cost             │ Free             │ Per hour + data  │           │
│  │ NSG support      │ ✅ Service tags  │ ✅ Full          │           │
│  └──────────────────┴──────────────────┴──────────────────┘           │
│                                                                         │
│  RECOMMENDATION:                                                        │
│  ├── Private Endpoints: Preferred for production, security-critical   │
│  └── Service Endpoints: Simpler setup, cost-sensitive scenarios       │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Configure Service Endpoints

```bash
# Enable service endpoint on subnet
az network vnet subnet update \
    --name "subnet-backend" \
    --resource-group "rg-network" \
    --vnet-name "vnet-data-platform" \
    --service-endpoints "Microsoft.Storage" "Microsoft.KeyVault" "Microsoft.Sql"

# Configure storage firewall to allow subnet
az storage account network-rule add \
    --account-name "mystorageaccount" \
    --resource-group "rg-data" \
    --vnet-name "vnet-data-platform" \
    --subnet "subnet-backend"

# Deny public access (allow only VNet)
az storage account update \
    --name "mystorageaccount" \
    --resource-group "rg-data" \
    --default-action Deny
```

---

## 🔥 Azure Firewall

### Azure Firewall Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE FIREWALL                                        │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  AZURE FIREWALL = Managed, cloud-native network firewall               │
│                                                                         │
│  FEATURES:                                                              │
│  ─────────                                                              │
│  ├── L3-L7 filtering                                                  │
│  ├── FQDN filtering (domain-based rules)                             │
│  ├── Threat intelligence                                              │
│  ├── TLS inspection (Premium)                                        │
│  ├── URL filtering (Premium)                                         │
│  ├── IDS/IPS (Premium)                                               │
│  └── High availability (99.95% SLA)                                  │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐ │
│  │                      HUB-SPOKE ARCHITECTURE                        │ │
│  │                                                                    │ │
│  │                    ┌─────────────────────┐                        │ │
│  │                    │    Hub VNet         │                        │ │
│  │                    │                     │                        │ │
│  │  Internet ─────────┤  ┌───────────────┐  │                        │ │
│  │                    │  │Azure Firewall │  │                        │ │
│  │                    │  │  10.0.0.4     │  │                        │ │
│  │                    │  └───────┬───────┘  │                        │ │
│  │                    │          │          │                        │ │
│  │                    └──────────┼──────────┘                        │ │
│  │                               │                                    │ │
│  │              ┌────────────────┼────────────────┐                  │ │
│  │              │                │                │                  │ │
│  │              ▼                ▼                ▼                  │ │
│  │  ┌───────────────┐  ┌───────────────┐  ┌───────────────┐        │ │
│  │  │  Spoke VNet 1 │  │  Spoke VNet 2 │  │  Spoke VNet 3 │        │ │
│  │  │  (Data)       │  │  (App)        │  │  (Dev)        │        │ │
│  │  │  10.1.0.0/16  │  │  10.2.0.0/16  │  │  10.3.0.0/16  │        │ │
│  │  └───────────────┘  └───────────────┘  └───────────────┘        │ │
│  │                                                                    │ │
│  └───────────────────────────────────────────────────────────────────┘ │
│                                                                         │
│  RULE TYPES:                                                            │
│  ───────────                                                            │
│  NAT Rules:         DNAT inbound traffic                              │
│  Network Rules:     L4 filtering (IP, port, protocol)                 │
│  Application Rules: L7 filtering (FQDN, URL)                          │
│                                                                         │
│  PROCESSING ORDER: NAT → Network → Application                        │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Firewall Rules

```bash
# Create firewall
az network firewall create \
    --name "fw-hub" \
    --resource-group "rg-network" \
    --location "westeurope" \
    --sku AZFW_VNet \
    --tier Standard

# Create public IP
az network public-ip create \
    --name "pip-fw-hub" \
    --resource-group "rg-network" \
    --sku Standard \
    --allocation-method Static

# Configure firewall IP
az network firewall ip-config create \
    --firewall-name "fw-hub" \
    --name "fw-config" \
    --resource-group "rg-network" \
    --public-ip-address "pip-fw-hub" \
    --vnet-name "vnet-hub"

# Create application rule (FQDN)
az network firewall application-rule create \
    --firewall-name "fw-hub" \
    --resource-group "rg-network" \
    --collection-name "Allow-Azure-Services" \
    --name "Allow-Storage" \
    --source-addresses "10.0.0.0/8" \
    --protocols "Https=443" \
    --target-fqdns "*.blob.core.windows.net" "*.dfs.core.windows.net" \
    --action Allow \
    --priority 100

# Create network rule
az network firewall network-rule create \
    --firewall-name "fw-hub" \
    --resource-group "rg-network" \
    --collection-name "Allow-SQL" \
    --name "Allow-AzureSQL" \
    --source-addresses "10.0.0.0/8" \
    --destination-addresses "Sql" \
    --destination-ports 1433 \
    --protocols TCP \
    --action Allow \
    --priority 200
```

---

## 🌍 Application Gateway & WAF

### Web Application Firewall

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    APPLICATION GATEWAY + WAF                             │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  APPLICATION GATEWAY = L7 Load Balancer                                │
│  WAF = Web Application Firewall (OWASP rules)                         │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐ │
│  │                                                                    │ │
│  │   Internet                                                        │ │
│  │       │                                                           │ │
│  │       ▼                                                           │ │
│  │   ┌──────────────────────────────────────────────────────────┐   │ │
│  │   │  Application Gateway + WAF                                │   │ │
│  │   │                                                           │   │ │
│  │   │  Features:                                                │   │ │
│  │   │  ├── SSL termination                                     │   │ │
│  │   │  ├── URL-based routing                                   │   │ │
│  │   │  ├── Cookie-based affinity                               │   │ │
│  │   │  ├── WAF (OWASP 3.2, Bot protection)                    │   │ │
│  │   │  └── Auto-scaling                                        │   │ │
│  │   │                                                           │   │ │
│  │   │  WAF Protection:                                          │   │ │
│  │   │  ├── SQL injection                                       │   │ │
│  │   │  ├── Cross-site scripting (XSS)                         │   │ │
│  │   │  ├── Command injection                                   │   │ │
│  │   │  ├── HTTP protocol violations                            │   │ │
│  │   │  └── Bot mitigation                                      │   │ │
│  │   │                                                           │   │ │
│  │   └──────────────────────────────────────────────────────────┘   │ │
│  │       │                                                           │ │
│  │       │ Backend pools                                            │ │
│  │       ▼                                                           │ │
│  │   ┌─────────────┐  ┌─────────────┐  ┌─────────────┐             │ │
│  │   │  VM Pool    │  │  App Service│  │  Container  │             │ │
│  │   │             │  │             │  │    Apps     │             │ │
│  │   └─────────────┘  └─────────────┘  └─────────────┘             │ │
│  │                                                                    │ │
│  └───────────────────────────────────────────────────────────────────┘ │
│                                                                         │
│  WAF MODES:                                                             │
│  ──────────                                                             │
│  Detection: Log violations (no blocking)                               │
│  Prevention: Block malicious requests                                  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 VNet Peering

### VNet Peering Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    VNet PEERING                                          │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  VNet PEERING = Connect VNets (non-transitive, low latency)           │
│                                                                         │
│  TYPES:                                                                 │
│  ──────                                                                 │
│  Regional Peering:  Same region (free data transfer)                  │
│  Global Peering:    Cross-region (data transfer charges)              │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐ │
│  │                                                                    │ │
│  │   ┌─────────────────┐          ┌─────────────────┐               │ │
│  │   │  VNet-Hub       │          │  VNet-Spoke-1   │               │ │
│  │   │  10.0.0.0/16    │◀────────▶│  10.1.0.0/16    │               │ │
│  │   │                 │  Peering │                 │               │ │
│  │   │  ┌───────────┐  │          │  ┌───────────┐  │               │ │
│  │   │  │  Firewall │  │          │  │  Data VMs │  │               │ │
│  │   │  └───────────┘  │          │  └───────────┘  │               │ │
│  │   └────────┬────────┘          └─────────────────┘               │ │
│  │            │                                                       │ │
│  │            │ Peering                                              │ │
│  │            ▼                                                       │ │
│  │   ┌─────────────────┐          ┌─────────────────┐               │ │
│  │   │  VNet-Spoke-2   │          │  VNet-Spoke-3   │               │ │
│  │   │  10.2.0.0/16    │          │  10.3.0.0/16    │               │ │
│  │   │                 │          │ (NOT connected  │               │ │
│  │   │  ┌───────────┐  │          │  to Spoke-1)    │               │ │
│  │   │  │  App VMs  │  │          │                 │               │ │
│  │   │  └───────────┘  │          └─────────────────┘               │ │
│  │   └─────────────────┘                                             │ │
│  │                                                                    │ │
│  │   ⚠️  Peering is NON-TRANSITIVE:                                  │ │
│  │   Spoke-1 ↔ Hub ↔ Spoke-2 does NOT mean Spoke-1 ↔ Spoke-2       │ │
│  │   Solution: Route through Hub firewall or use VNet Gateway       │ │
│  │                                                                    │ │
│  └───────────────────────────────────────────────────────────────────┘ │
│                                                                         │
│  PEERING SETTINGS:                                                      │
│  ─────────────────                                                      │
│  ├── Allow forwarded traffic                                          │
│  ├── Allow gateway transit (use remote gateway)                       │
│  └── Use remote gateway (for VPN/ExpressRoute)                        │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Create VNet Peering

```bash
# Create peering from Hub to Spoke
az network vnet peering create \
    --name "hub-to-spoke1" \
    --resource-group "rg-network" \
    --vnet-name "vnet-hub" \
    --remote-vnet "/subscriptions/{sub}/resourceGroups/rg-spoke/providers/Microsoft.Network/virtualNetworks/vnet-spoke1" \
    --allow-vnet-access true \
    --allow-forwarded-traffic true \
    --allow-gateway-transit true

# Create peering from Spoke to Hub
az network vnet peering create \
    --name "spoke1-to-hub" \
    --resource-group "rg-spoke" \
    --vnet-name "vnet-spoke1" \
    --remote-vnet "/subscriptions/{sub}/resourceGroups/rg-network/providers/Microsoft.Network/virtualNetworks/vnet-hub" \
    --allow-vnet-access true \
    --allow-forwarded-traffic true \
    --use-remote-gateways false
```

---

## 🔌 VPN & ExpressRoute

### Hybrid Connectivity

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    HYBRID CONNECTIVITY                                   │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  VPN GATEWAY                              EXPRESSROUTE                 │
│  ───────────                              ────────────                 │
│                                                                         │
│  ┌─────────────────────┐               ┌─────────────────────┐        │
│  │   On-Premises       │               │   On-Premises       │        │
│  │   ┌───────────────┐ │               │   ┌───────────────┐ │        │
│  │   │ VPN Device    │ │               │   │ Router        │ │        │
│  │   └───────┬───────┘ │               │   └───────┬───────┘ │        │
│  │           │         │               │           │         │        │
│  └───────────┼─────────┘               └───────────┼─────────┘        │
│              │                                     │                   │
│              │ IPsec/IKE                          │ Private           │
│              │ over Internet                       │ Connection        │
│              │                                     │                   │
│              ▼                                     ▼                   │
│  ┌─────────────────────┐               ┌─────────────────────┐        │
│  │   VPN Gateway       │               │  ExpressRoute       │        │
│  │   (in Gateway       │               │  Gateway            │        │
│  │    Subnet)          │               │                     │        │
│  └─────────────────────┘               └─────────────────────┘        │
│                                                                         │
│  COMPARISON:                                                            │
│  ───────────                                                            │
│  │ Feature        │ VPN Gateway        │ ExpressRoute        │        │
│  ├────────────────┼────────────────────┼─────────────────────┤        │
│  │ Connection     │ Internet (IPsec)   │ Private (provider)  │        │
│  │ Bandwidth      │ Up to 10 Gbps      │ Up to 100 Gbps      │        │
│  │ Latency        │ Variable           │ Predictable         │        │
│  │ SLA            │ 99.9%              │ 99.95%              │        │
│  │ Cost           │ Lower              │ Higher              │        │
│  │ Setup          │ Minutes            │ Days/Weeks          │        │
│  └────────────────┴────────────────────┴─────────────────────┘        │
│                                                                         │
│  USE CASES:                                                             │
│  VPN: Dev/test, backup, small office                                  │
│  ExpressRoute: Production, large data, compliance, low latency        │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔬 Big Data Network Architecture

### Secure Data Platform

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    BIG DATA NETWORK ARCHITECTURE                         │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐ │
│  │                           HUB VNet                                 │ │
│  │                         10.0.0.0/16                                │ │
│  │                                                                    │ │
│  │   ┌─────────────┐   ┌─────────────┐   ┌─────────────────────┐    │ │
│  │   │   Azure     │   │    VPN      │   │    Bastion          │    │ │
│  │   │  Firewall   │   │   Gateway   │   │   (secure access)   │    │ │
│  │   └──────┬──────┘   └──────┬──────┘   └─────────────────────┘    │ │
│  │          │                 │                                       │ │
│  └──────────┼─────────────────┼───────────────────────────────────────┘ │
│             │                 │                                         │
│             │ Peering         │ VPN to on-premises                     │
│             │                 │                                         │
│  ┌──────────┴─────────────────┴───────────────────────────────────────┐ │
│  │                        DATA PLATFORM VNet                          │ │
│  │                         10.1.0.0/16                                │ │
│  │                                                                    │ │
│  │  ┌───────────────────────────────────────────────────────────────┐│ │
│  │  │  subnet-compute (10.1.1.0/24)                                 ││ │
│  │  │  ├── Databricks VNet Injection                               ││ │
│  │  │  ├── HDInsight clusters                                      ││ │
│  │  │  └── Synapse Managed VNet                                    ││ │
│  │  │  NSG: Allow internal, deny internet outbound                 ││ │
│  │  └───────────────────────────────────────────────────────────────┘│ │
│  │                                                                    │ │
│  │  ┌───────────────────────────────────────────────────────────────┐│ │
│  │  │  subnet-privateendpoints (10.1.2.0/24)                        ││ │
│  │  │  ├── PE: Storage Account (ADLS Gen2)                         ││ │
│  │  │  ├── PE: Key Vault                                           ││ │
│  │  │  ├── PE: SQL Database                                        ││ │
│  │  │  ├── PE: Cosmos DB                                           ││ │
│  │  │  ├── PE: Event Hubs                                          ││ │
│  │  │  └── PE: Synapse                                             ││ │
│  │  └───────────────────────────────────────────────────────────────┘│ │
│  │                                                                    │ │
│  │  ┌───────────────────────────────────────────────────────────────┐│ │
│  │  │  subnet-integration (10.1.3.0/24)                             ││ │
│  │  │  ├── Self-hosted Integration Runtime VMs                     ││ │
│  │  │  └── Data Gateway VMs                                        ││ │
│  │  └───────────────────────────────────────────────────────────────┘│ │
│  │                                                                    │ │
│  │  Private DNS Zones:                                               │ │
│  │  ├── privatelink.blob.core.windows.net                          │ │
│  │  ├── privatelink.dfs.core.windows.net                           │ │
│  │  ├── privatelink.vaultcore.azure.net                            │ │
│  │  ├── privatelink.database.windows.net                           │ │
│  │  └── privatelink.servicebus.windows.net                         │ │
│  │                                                                    │ │
│  └───────────────────────────────────────────────────────────────────┘ │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Service-Specific Network Security

| Service | Network Security Options |
|---------|-------------------------|
| **ADLS Gen2** | Private Endpoints, Firewall (IP/VNet), Service Endpoints |
| **Databricks** | VNet Injection, Private Link, NSG restrictions |
| **Synapse** | Managed VNet, Private Endpoints, Firewall |
| **Data Factory** | Managed VNet, Self-hosted IR in VNet |
| **Event Hubs** | Private Endpoints, IP filtering, VNet service endpoints |
| **HDInsight** | VNet deployment, NSG, private clusters |
| **SQL Database** | Private Endpoints, VNet rules, Firewall |
| **Cosmos DB** | Private Endpoints, VNet service endpoints, IP firewall |

---

## ✅ Bonnes Pratiques

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    NETWORK SECURITY BEST PRACTICES                       │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ARCHITECTURE                                                           │
│  ────────────                                                           │
│  ✅ Use Hub-Spoke topology                                             │
│  ✅ Segment workloads with subnets                                     │
│  ✅ Use Private Endpoints for PaaS services                           │
│  ✅ Centralize egress through Azure Firewall                          │
│  ❌ Don't put all resources in one subnet                             │
│                                                                         │
│  NSGs                                                                   │
│  ────                                                                   │
│  ✅ Apply NSGs to every subnet                                         │
│  ✅ Use Service Tags instead of IP ranges                             │
│  ✅ Use ASGs for application-based rules                              │
│  ✅ Log NSG flow to diagnose issues                                   │
│  ❌ Don't create overly permissive rules                              │
│                                                                         │
│  PRIVATE CONNECTIVITY                                                   │
│  ────────────────────                                                   │
│  ✅ Use Private Endpoints over Service Endpoints                      │
│  ✅ Configure Private DNS zones properly                              │
│  ✅ Disable public access on storage/databases                        │
│  ✅ Test DNS resolution from within VNet                              │
│                                                                         │
│  MONITORING                                                             │
│  ──────────                                                             │
│  ✅ Enable NSG Flow Logs                                               │
│  ✅ Use Network Watcher for diagnostics                               │
│  ✅ Enable DDoS Protection for public endpoints                       │
│  ✅ Set up alerts for network anomalies                               │
│                                                                         │
│  BIG DATA SPECIFIC                                                      │
│  ────────────────                                                       │
│  ✅ Use Managed VNet for Synapse/ADF when possible                    │
│  ✅ VNet inject Databricks for isolation                              │
│  ✅ Use Self-hosted IR in VNet for on-prem connectivity              │
│  ✅ Plan IP address space carefully (Databricks needs /26 per subnet) │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📝 Checklist Entretien

```
┌─────────────────────────────────────────────────────────────────────────┐
│                 CHECKLIST ENTRETIEN NETWORK SECURITY                     │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  VNet:                                                                   │
│  □ Qu'est-ce qu'un VNet ?                                               │
│    → Réseau privé isolé dans Azure                                     │
│  □ Subnet reserved addresses ?                                          │
│    → 5 addresses (.0, .1, .2, .3, .255)                               │
│                                                                          │
│  NSG:                                                                    │
│  □ Qu'est-ce qu'un NSG ?                                                │
│    → Stateful L4 firewall (IP, port, protocol)                        │
│  □ Service Tags ?                                                       │
│    → Built-in tags: Storage, Sql, AzureCloud, Internet, etc.          │
│  □ Processing order ?                                                   │
│    → Lower priority number = higher priority                          │
│                                                                          │
│  PRIVATE ENDPOINTS:                                                      │
│  □ Private Endpoint vs Service Endpoint ?                               │
│    → PE=private IP in VNet, SE=optimized routing to public IP        │
│  □ Avantage Private Endpoint ?                                          │
│    → True private access, works with on-prem, cross-region           │
│  □ Private DNS Zone ?                                                   │
│    → Required for name resolution to private IP                       │
│                                                                          │
│  FIREWALL:                                                               │
│  □ Azure Firewall vs NSG ?                                              │
│    → Firewall=L7/FQDN/centralized, NSG=L4/distributed                │
│  □ Rule processing order ?                                              │
│    → NAT → Network → Application                                      │
│                                                                          │
│  CONNECTIVITY:                                                           │
│  □ VNet Peering ?                                                       │
│    → Connect VNets, non-transitive, low latency                      │
│  □ VPN vs ExpressRoute ?                                                │
│    → VPN=internet/IPsec, ExpressRoute=private/high bandwidth         │
│                                                                          │
│  BIG DATA:                                                               │
│  □ Databricks VNet Injection ?                                          │
│    → Deploy Databricks clusters in your VNet                         │
│  □ Synapse Managed VNet ?                                               │
│    → Isolated VNet managed by Synapse, private endpoints             │
│  □ Data Factory network options ?                                       │
│    → Managed VNet IR, Self-hosted IR in VNet                         │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Ressources

| Ressource | Lien |
|-----------|------|
| VNet Documentation | [docs.microsoft.com/azure/virtual-network](https://docs.microsoft.com/azure/virtual-network/) |
| Private Link | [docs.microsoft.com/azure/private-link](https://docs.microsoft.com/azure/private-link/) |
| Azure Firewall | [docs.microsoft.com/azure/firewall](https://docs.microsoft.com/azure/firewall/) |
| Network Security | [docs.microsoft.com/azure/security/fundamentals/network-overview](https://docs.microsoft.com/azure/security/fundamentals/network-overview) |

---

<div align="center">

**Network Security = VNet + NSG + Private Endpoints + Firewall = Defense in Depth 🌐**

</div>