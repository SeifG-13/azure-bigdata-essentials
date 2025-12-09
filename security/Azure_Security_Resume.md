# 🔐 Azure Security - Guide Complet

> **Sécurité cloud pour les plateformes Big Data Azure**

[![Azure](https://img.shields.io/badge/Azure-Security-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/services/security-center/)

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Identity & Access Management](#-identity--access-management)
- [Azure AD / Entra ID](#-azure-ad--entra-id)
- [RBAC](#-rbac-role-based-access-control)
- [Managed Identities](#-managed-identities)
- [Microsoft Defender for Cloud](#-microsoft-defender-for-cloud)
- [Azure Policy](#-azure-policy)
- [Data Protection](#-data-protection)
- [Compliance](#-compliance)
- [Security for Big Data](#-security-for-big-data)
- [Bonnes Pratiques](#-bonnes-pratiques)
- [Checklist Entretien](#-checklist-entretien)

---

## 🎯 Vue d'ensemble

### Azure Security Model

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE SECURITY MODEL                                  │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  DEFENSE IN DEPTH = Multiple security layers                           │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                                                                    │  │
│  │   ┌─────────────────────────────────────────────────────────────┐ │  │
│  │   │                     PHYSICAL SECURITY                        │ │  │
│  │   │              (Microsoft-managed datacenters)                 │ │  │
│  │   │  ┌─────────────────────────────────────────────────────────┐│ │  │
│  │   │  │                  IDENTITY & ACCESS                       ││ │  │
│  │   │  │            (Azure AD, RBAC, MFA, Conditional)           ││ │  │
│  │   │  │  ┌─────────────────────────────────────────────────────┐││ │  │
│  │   │  │  │                   PERIMETER                          │││ │  │
│  │   │  │  │          (DDoS, Firewall, WAF)                      │││ │  │
│  │   │  │  │  ┌─────────────────────────────────────────────────┐│││ │  │
│  │   │  │  │  │                  NETWORK                         ││││ │  │
│  │   │  │  │  │       (NSG, Private Link, VNet)                 ││││ │  │
│  │   │  │  │  │  ┌─────────────────────────────────────────────┐││││ │  │
│  │   │  │  │  │  │               COMPUTE                        │││││ │  │
│  │   │  │  │  │  │      (VM hardening, patching)               │││││ │  │
│  │   │  │  │  │  │  ┌─────────────────────────────────────────┐│││││ │  │
│  │   │  │  │  │  │  │            APPLICATION                   ││││││ │  │
│  │   │  │  │  │  │  │     (Code security, secrets)            ││││││ │  │
│  │   │  │  │  │  │  │  ┌─────────────────────────────────────┐│││││││  │
│  │   │  │  │  │  │  │  │              DATA                    ││││││││  │
│  │   │  │  │  │  │  │  │  (Encryption at rest & in transit) ││││││││  │
│  │   │  │  │  │  │  │  └─────────────────────────────────────┘│││││││  │
│  │   │  │  │  │  │  └─────────────────────────────────────────┘││││││  │
│  │   │  │  │  │  └─────────────────────────────────────────────┘│││││  │
│  │   │  │  │  └─────────────────────────────────────────────────┘││││  │
│  │   │  │  └─────────────────────────────────────────────────────┘│││  │
│  │   │  └─────────────────────────────────────────────────────────┘││  │
│  │   └─────────────────────────────────────────────────────────────┘│  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  SHARED RESPONSIBILITY MODEL:                                          │
│  ├── Microsoft: Physical, Network infra, Hypervisor                   │
│  ├── Shared: Identity, Network controls, OS (PaaS)                    │
│  └── Customer: Data, Endpoints, Accounts, Access mgmt                 │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Security Services Overview

| Service | Purpose | Use Case |
|---------|---------|----------|
| **Azure AD / Entra ID** | Identity provider | Authentication, SSO, MFA |
| **RBAC** | Authorization | Resource access control |
| **Key Vault** | Secrets management | Keys, secrets, certificates |
| **Defender for Cloud** | Security posture | Threat detection, recommendations |
| **Azure Policy** | Governance | Compliance, standards enforcement |
| **Azure Firewall** | Network security | Traffic filtering, FQDN rules |
| **DDoS Protection** | Attack mitigation | Volumetric attack protection |
| **Private Link** | Private connectivity | PaaS over private network |
| **Microsoft Sentinel** | SIEM/SOAR | Security analytics, automation |

---

## 👤 Identity & Access Management

### IAM Concepts

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    IDENTITY & ACCESS MANAGEMENT                          │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  AUTHENTICATION (AuthN) = "Who are you?"                               │
│  ────────────────────────────────────────                               │
│  ├── Username/Password                                                 │
│  ├── Multi-Factor Authentication (MFA)                                │
│  ├── Passwordless (FIDO2, Windows Hello)                              │
│  ├── Certificate-based                                                │
│  └── Federated (SAML, OAuth, OIDC)                                   │
│                                                                         │
│  AUTHORIZATION (AuthZ) = "What can you do?"                           │
│  ──────────────────────────────────────────                            │
│  ├── Role-Based Access Control (RBAC)                                 │
│  ├── Attribute-Based Access Control (ABAC)                           │
│  ├── Conditional Access                                               │
│  └── Data plane permissions                                           │
│                                                                         │
│  IDENTITY TYPES:                                                        │
│  ───────────────                                                        │
│                                                                         │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  │
│  │    USER     │  │   GROUP     │  │  SERVICE    │  │  MANAGED    │  │
│  │             │  │             │  │  PRINCIPAL  │  │  IDENTITY   │  │
│  │  Human      │  │  Collection │  │  App/Service│  │  Azure      │  │
│  │  Interactive│  │  of users   │  │  Non-human  │  │  Resource   │  │
│  │             │  │             │  │  App ID +   │  │  Auto-mgmt  │  │
│  │             │  │             │  │  Secret/Cert│  │  No creds   │  │
│  └─────────────┘  └─────────────┘  └─────────────┘  └─────────────┘  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔷 Azure AD / Entra ID

### Azure AD Features

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE AD (ENTRA ID)                                   │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  AZURE AD = Cloud-based identity and access management                 │
│  (Renamed to Microsoft Entra ID)                                       │
│                                                                         │
│  CORE FEATURES:                                                         │
│  ──────────────                                                         │
│                                                                         │
│  Single Sign-On (SSO)                                                  │
│  ├── One identity for all apps                                        │
│  ├── 3000+ pre-integrated SaaS apps                                   │
│  └── Custom app integration (SAML, OIDC)                              │
│                                                                         │
│  Multi-Factor Authentication (MFA)                                     │
│  ├── Something you know (password)                                    │
│  ├── Something you have (phone, token)                                │
│  └── Something you are (biometrics)                                   │
│                                                                         │
│  Conditional Access                                                    │
│  ├── IF (condition) THEN (action)                                     │
│  ├── Conditions: user, location, device, risk                        │
│  └── Actions: allow, block, require MFA                              │
│                                                                         │
│  Identity Protection                                                   │
│  ├── Risk-based policies                                              │
│  ├── Sign-in risk detection                                           │
│  └── User risk detection                                              │
│                                                                         │
│  Privileged Identity Management (PIM)                                 │
│  ├── Just-in-time access                                              │
│  ├── Time-bound assignments                                           │
│  └── Approval workflows                                               │
│                                                                         │
│  TIERS:                                                                 │
│  ──────                                                                 │
│  ├── Free: Basic identity, SSO (10 apps)                             │
│  ├── P1: Conditional Access, Groups, Self-service                    │
│  └── P2: Identity Protection, PIM, Access Reviews                    │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Conditional Access Example

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    CONDITIONAL ACCESS POLICY                             │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  POLICY: "Require MFA for Azure Portal from outside corporate"        │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                                                                  │   │
│  │  ASSIGNMENTS (WHO/WHAT):                                        │   │
│  │  ├── Users: All users                                          │   │
│  │  ├── Exclude: Break-glass accounts                             │   │
│  │  └── Apps: Microsoft Azure Management                          │   │
│  │                                                                  │   │
│  │  CONDITIONS (WHEN):                                             │   │
│  │  ├── Locations: NOT corporate IPs                              │   │
│  │  ├── Device platforms: All                                     │   │
│  │  └── Client apps: Browser, Mobile apps                         │   │
│  │                                                                  │   │
│  │  ACCESS CONTROLS (THEN):                                        │   │
│  │  ├── Grant: Require MFA                                        │   │
│  │  └── Session: Sign-in frequency 8 hours                        │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  COMMON POLICIES:                                                       │
│  ├── Require MFA for admins                                           │
│  ├── Block legacy authentication                                      │
│  ├── Require compliant devices                                        │
│  ├── Block access from risky locations                               │
│  └── Require MFA for risky sign-ins                                  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🎭 RBAC (Role-Based Access Control)

### RBAC Concepts

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE RBAC                                            │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  RBAC = WHO can do WHAT on WHICH resources                             │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                                                                  │   │
│  │   SECURITY          ROLE              SCOPE                     │   │
│  │   PRINCIPAL    +   DEFINITION    +   (WHERE)                   │   │
│  │   (WHO)            (WHAT)                                       │   │
│  │                                                                  │   │
│  │   ┌─────────┐     ┌─────────┐     ┌─────────────────────────┐  │   │
│  │   │  User   │     │  Owner  │     │  Management Group       │  │   │
│  │   │  Group  │  +  │Contribut│  +  │  └── Subscription       │  │   │
│  │   │  SP     │     │  Reader │     │      └── Resource Group │  │   │
│  │   │  MI     │     │ Custom  │     │          └── Resource   │  │   │
│  │   └─────────┘     └─────────┘     └─────────────────────────┘  │   │
│  │                                                                  │   │
│  │   = ROLE ASSIGNMENT                                             │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  SCOPE INHERITANCE:                                                     │
│  ──────────────────                                                     │
│  ├── Permissions granted at parent apply to children                  │
│  ├── Management Group → Subscription → RG → Resource                 │
│  └── More specific scope = more restrictive                          │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Built-in Roles

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    BUILT-IN RBAC ROLES                                   │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  GENERAL ROLES:                                                         │
│  ──────────────                                                         │
│  Owner              Full access + assign roles                         │
│  Contributor        Full access (no role assignment)                   │
│  Reader             View only                                          │
│  User Access Admin  Manage user access to resources                    │
│                                                                         │
│  DATA PLANE ROLES:                                                      │
│  ─────────────────                                                      │
│  Storage Blob Data Owner        Full access to blob data               │
│  Storage Blob Data Contributor  Read/write blob data                   │
│  Storage Blob Data Reader       Read blob data                         │
│                                                                         │
│  Cosmos DB Data Contributor     Read/write Cosmos data                │
│  Cosmos DB Data Reader          Read Cosmos data                      │
│                                                                         │
│  Key Vault Secrets Officer      Manage secrets                        │
│  Key Vault Secrets User         Read secrets                          │
│  Key Vault Crypto Officer       Manage keys                           │
│                                                                         │
│  BIG DATA ROLES:                                                        │
│  ───────────────                                                        │
│  Data Factory Contributor       Manage ADF resources                  │
│  HDInsight Cluster Operator     Manage HDInsight clusters             │
│  Azure Event Hubs Data Receiver Receive from Event Hubs               │
│  Azure Event Hubs Data Sender   Send to Event Hubs                    │
│                                                                         │
│  CONTROL PLANE vs DATA PLANE:                                          │
│  ────────────────────────────                                          │
│  Control Plane: Manage resources (create, delete, configure)          │
│  Data Plane: Access data within resources (read/write data)           │
│                                                                         │
│  Example: Contributor can create storage account but can't read blobs │
│           Storage Blob Data Reader can read blobs but can't create SA │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### RBAC Commands

```bash
# List role assignments for a resource group
az role assignment list \
    --resource-group rg-data-platform \
    --output table

# Assign role to user
az role assignment create \
    --assignee "user@company.com" \
    --role "Contributor" \
    --scope "/subscriptions/{sub}/resourceGroups/rg-data-platform"

# Assign role to managed identity
az role assignment create \
    --assignee-object-id "{managed-identity-principal-id}" \
    --assignee-principal-type ServicePrincipal \
    --role "Storage Blob Data Contributor" \
    --scope "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Storage/storageAccounts/{account}"

# Assign data plane role
az role assignment create \
    --assignee "user@company.com" \
    --role "Storage Blob Data Reader" \
    --scope "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Storage/storageAccounts/{account}/blobServices/default/containers/{container}"

# List available roles
az role definition list --output table

# Create custom role
az role definition create --role-definition '{
    "Name": "Data Engineer",
    "Description": "Custom role for data engineers",
    "Actions": [
        "Microsoft.Storage/storageAccounts/read",
        "Microsoft.Storage/storageAccounts/blobServices/containers/read",
        "Microsoft.DataFactory/factories/*",
        "Microsoft.Databricks/workspaces/read"
    ],
    "DataActions": [
        "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/*"
    ],
    "AssignableScopes": [
        "/subscriptions/{sub}/resourceGroups/rg-data-platform"
    ]
}'
```

---

## 🤖 Managed Identities

### Managed Identity Types

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    MANAGED IDENTITIES                                    │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  MANAGED IDENTITY = Azure-managed service principal                    │
│  No credentials to manage, rotate, or secure!                          │
│                                                                         │
│  TYPES:                                                                 │
│  ──────                                                                 │
│                                                                         │
│  SYSTEM-ASSIGNED                    USER-ASSIGNED                       │
│  ─────────────────                  ─────────────────                   │
│  ├── Created with resource         ├── Created independently          │
│  ├── 1:1 with resource             ├── Can be shared (1:many)         │
│  ├── Deleted with resource         ├── Independent lifecycle          │
│  ├── Cannot be shared              ├── Manage separately              │
│  └── Simpler management            └── More flexible                  │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                                                                  │   │
│  │   SYSTEM-ASSIGNED:                                              │   │
│  │                                                                  │   │
│  │   ┌──────────┐                    ┌──────────┐                 │   │
│  │   │   VM     │ ──── has ────────▶ │ Identity │                 │   │
│  │   └──────────┘   (1:1)            │ (auto)   │                 │   │
│  │                                    └──────────┘                 │   │
│  │                                                                  │   │
│  │   USER-ASSIGNED:                                                │   │
│  │                                                                  │   │
│  │   ┌──────────┐                    ┌──────────┐                 │   │
│  │   │   VM 1   │ ──── uses ───────▶ │          │                 │   │
│  │   └──────────┘                    │ Identity │                 │   │
│  │   ┌──────────┐                    │ (shared) │                 │   │
│  │   │   VM 2   │ ──── uses ───────▶ │          │                 │   │
│  │   └──────────┘   (many:1)         └──────────┘                 │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  SUPPORTED SERVICES:                                                    │
│  ├── Virtual Machines, VMSS                                           │
│  ├── App Service, Functions                                           │
│  ├── Container Apps, AKS                                              │
│  ├── Data Factory, Synapse                                           │
│  ├── Logic Apps, Automation                                          │
│  └── Many more Azure services                                        │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Using Managed Identity

```bash
# Enable system-assigned identity on VM
az vm identity assign \
    --resource-group rg-data \
    --name vm-spark-driver

# Create user-assigned identity
az identity create \
    --resource-group rg-data \
    --name mi-data-pipeline

# Assign user-assigned identity to resource
az vm identity assign \
    --resource-group rg-data \
    --name vm-spark-driver \
    --identities "/subscriptions/{sub}/resourceGroups/rg-data/providers/Microsoft.ManagedIdentity/userAssignedIdentities/mi-data-pipeline"

# Grant managed identity access to Key Vault
az keyvault set-policy \
    --name kv-data-prod \
    --object-id "{managed-identity-principal-id}" \
    --secret-permissions get list

# Grant managed identity access to Storage (RBAC)
az role assignment create \
    --assignee-object-id "{managed-identity-principal-id}" \
    --assignee-principal-type ServicePrincipal \
    --role "Storage Blob Data Contributor" \
    --scope "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Storage/storageAccounts/{account}"
```

### Managed Identity in Code

```python
# Python - Using Managed Identity
from azure.identity import DefaultAzureCredential
from azure.storage.blob import BlobServiceClient
from azure.keyvault.secrets import SecretClient

# DefaultAzureCredential automatically uses Managed Identity in Azure
credential = DefaultAzureCredential()

# Access Storage
blob_client = BlobServiceClient(
    account_url="https://mystorageaccount.blob.core.windows.net",
    credential=credential  # No keys needed!
)

# Access Key Vault
secret_client = SecretClient(
    vault_url="https://mykeyvault.vault.azure.net",
    credential=credential  # No keys needed!
)

secret = secret_client.get_secret("database-connection-string")
```

---

## 🛡️ Microsoft Defender for Cloud

### Defender Features

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    MICROSOFT DEFENDER FOR CLOUD                          │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  DEFENDER = CSPM + CWPP                                                │
│  (Cloud Security Posture Management + Cloud Workload Protection)       │
│                                                                         │
│  CSPM (Free tier):                                                     │
│  ─────────────────                                                     │
│  ├── Security recommendations                                          │
│  ├── Secure Score                                                      │
│  ├── Asset inventory                                                   │
│  ├── Compliance assessment                                             │
│  └── Security policies                                                 │
│                                                                         │
│  CWPP (Paid plans):                                                    │
│  ──────────────────                                                    │
│  ├── Defender for Servers (VM protection)                             │
│  ├── Defender for Storage (threat detection)                          │
│  ├── Defender for SQL (database protection)                           │
│  ├── Defender for Containers (AKS security)                           │
│  ├── Defender for Key Vault (anomaly detection)                       │
│  ├── Defender for ARM (control plane threats)                         │
│  └── Defender for DNS (malicious domains)                             │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │  SECURE SCORE                                                    │   │
│  │                                                                  │   │
│  │  Current Score: 72/100                                          │   │
│  │  ████████████████████████████░░░░░░░░░░                        │   │
│  │                                                                  │   │
│  │  Recommendations:                                               │   │
│  │  ├── Enable MFA for accounts with owner permissions (+8%)      │   │
│  │  ├── Enable encryption at rest for storage accounts (+5%)      │   │
│  │  ├── Enable diagnostic logs (+3%)                              │   │
│  │  └── Install endpoint protection on VMs (+6%)                  │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📜 Azure Policy

### Policy Concepts

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE POLICY                                          │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  AZURE POLICY = Enforce organizational standards and compliance        │
│                                                                         │
│  POLICY EFFECTS:                                                        │
│  ───────────────                                                        │
│  Deny            Block non-compliant resource creation                 │
│  Audit           Log non-compliance (no blocking)                      │
│  Append          Add properties to resources                           │
│  Modify          Change properties on resources                        │
│  DeployIfNotExists  Deploy resources if missing                       │
│  AuditIfNotExists   Audit if related resource missing                 │
│  Disabled        Policy not enforced                                   │
│                                                                         │
│  BUILT-IN POLICY EXAMPLES:                                             │
│  ─────────────────────────                                             │
│  ├── Allowed locations (restrict regions)                             │
│  ├── Allowed VM SKUs                                                  │
│  ├── Require tag on resources                                         │
│  ├── Inherit tag from resource group                                  │
│  ├── Storage accounts should use private link                        │
│  ├── Kubernetes should use Azure Policy add-on                       │
│  └── SQL should have TDE enabled                                     │
│                                                                         │
│  POLICY INITIATIVE (Set):                                              │
│  ─────────────────────────                                             │
│  Collection of related policies for a compliance standard             │
│  Examples: CIS Benchmark, HIPAA, PCI DSS, Azure Security Benchmark   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Policy Examples

```bash
# List policy definitions
az policy definition list --query "[?contains(displayName, 'storage')]" --output table

# Assign built-in policy
az policy assignment create \
    --name "require-storage-https" \
    --display-name "Require HTTPS for Storage" \
    --policy "/providers/Microsoft.Authorization/policyDefinitions/404c3081-a854-4457-ae30-26a93ef643f9" \
    --scope "/subscriptions/{sub}/resourceGroups/rg-data"

# Create custom policy definition
az policy definition create \
    --name "require-datalake-encryption" \
    --display-name "Require encryption for Data Lake" \
    --description "ADLS Gen2 accounts must have encryption enabled" \
    --rules '{
        "if": {
            "allOf": [
                {
                    "field": "type",
                    "equals": "Microsoft.Storage/storageAccounts"
                },
                {
                    "field": "Microsoft.Storage/storageAccounts/encryption.services.blob.enabled",
                    "notEquals": true
                }
            ]
        },
        "then": {
            "effect": "deny"
        }
    }' \
    --mode Indexed
```

---

## 🔒 Data Protection

### Encryption Overview

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    DATA PROTECTION                                       │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ENCRYPTION AT REST:                                                   │
│  ───────────────────                                                   │
│                                                                         │
│  Service-Managed Keys (Default)                                        │
│  ├── Microsoft manages keys                                           │
│  ├── Automatic rotation                                               │
│  └── No configuration needed                                          │
│                                                                         │
│  Customer-Managed Keys (CMK)                                           │
│  ├── Keys stored in Key Vault                                         │
│  ├── Customer controls rotation                                       │
│  ├── Required for some compliance                                     │
│  └── Supported by Storage, SQL, Cosmos DB, etc.                      │
│                                                                         │
│  Customer-Provided Keys (CPK)                                          │
│  ├── Key provided per-request (Storage only)                         │
│  └── Key never stored in Azure                                       │
│                                                                         │
│  ENCRYPTION IN TRANSIT:                                                │
│  ──────────────────────                                                │
│  ├── TLS 1.2+ for all connections                                    │
│  ├── HTTPS enforced (require secure transfer)                        │
│  ├── SSL/TLS for database connections                                │
│  └── IPsec for VPN tunnels                                           │
│                                                                         │
│  DATA MASKING:                                                          │
│  ─────────────                                                          │
│  ├── Dynamic data masking (SQL)                                       │
│  ├── Masks sensitive data to non-privileged users                    │
│  └── Masking rules: Default, Email, Random, Custom                   │
│                                                                         │
│  DATA CLASSIFICATION:                                                   │
│  ────────────────────                                                   │
│  ├── Microsoft Purview (data catalog)                                │
│  ├── Sensitivity labels                                               │
│  └── Auto-discovery of sensitive data                                │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## ✅ Compliance

### Compliance Offerings

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE COMPLIANCE                                      │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  COMPLIANCE CERTIFICATIONS:                                            │
│  ──────────────────────────                                            │
│                                                                         │
│  Global                                                                │
│  ├── ISO 27001, 27017, 27018, 27701                                  │
│  ├── SOC 1, 2, 3                                                      │
│  └── CSA STAR                                                         │
│                                                                         │
│  Industry                                                              │
│  ├── HIPAA/HITECH (Healthcare)                                       │
│  ├── PCI DSS (Payment cards)                                         │
│  ├── FedRAMP (US Government)                                         │
│  └── GDPR (EU Data Protection)                                       │
│                                                                         │
│  Regional                                                              │
│  ├── EU Model Clauses                                                │
│  ├── UK G-Cloud                                                      │
│  └── Country-specific certifications                                 │
│                                                                         │
│  AZURE COMPLIANCE TOOLS:                                               │
│  ────────────────────────                                              │
│  ├── Compliance Manager: Track compliance posture                    │
│  ├── Azure Policy: Enforce standards                                 │
│  ├── Azure Blueprints: Deploy compliant environments                │
│  ├── Regulatory Compliance Dashboard: In Defender                   │
│  └── Audit logs: Activity logging                                    │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔬 Security for Big Data

### Big Data Security Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    BIG DATA SECURITY ARCHITECTURE                        │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                         IDENTITY LAYER                             │  │
│  │                                                                    │  │
│  │  Azure AD ──► Service Principals ──► Managed Identities          │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                              │                                          │
│                              ▼                                          │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                        NETWORK LAYER                               │  │
│  │                                                                    │  │
│  │  ┌─────────────┐   ┌─────────────┐   ┌─────────────┐            │  │
│  │  │    VNet     │   │   Private   │   │    NSG      │            │  │
│  │  │  Isolation  │   │  Endpoints  │   │   Rules     │            │  │
│  │  └─────────────┘   └─────────────┘   └─────────────┘            │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                              │                                          │
│                              ▼                                          │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                      APPLICATION LAYER                             │  │
│  │                                                                    │  │
│  │  ┌──────────────────────────────────────────────────────────────┐ │  │
│  │  │                                                               │ │  │
│  │  │  ┌───────────┐  ┌───────────┐  ┌───────────┐  ┌───────────┐│ │  │
│  │  │  │  Event    │  │ Databricks│  │  Synapse  │  │ Data      ││ │  │
│  │  │  │   Hubs    │  │           │  │           │  │ Factory   ││ │  │
│  │  │  │           │  │           │  │           │  │           ││ │  │
│  │  │  │ SAS/Keys  │  │ Unity Cat │  │ Workspace │  │ Managed   ││ │  │
│  │  │  │ AAD Auth  │  │ ACLs      │  │ MI Auth   │  │ Identity  ││ │  │
│  │  │  └───────────┘  └───────────┘  └───────────┘  └───────────┘│ │  │
│  │  │                                                               │ │  │
│  │  └──────────────────────────────────────────────────────────────┘ │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                              │                                          │
│                              ▼                                          │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                         DATA LAYER                                 │  │
│  │                                                                    │  │
│  │  ┌─────────────┐   ┌─────────────┐   ┌─────────────┐            │  │
│  │  │  ADLS Gen2  │   │  Cosmos DB  │   │    SQL      │            │  │
│  │  │             │   │             │   │             │            │  │
│  │  │ ACLs (POSIX)│   │ RBAC       │   │ Row-level   │            │  │
│  │  │ Encryption  │   │ Encryption  │   │ Security    │            │  │
│  │  └─────────────┘   └─────────────┘   └─────────────┘            │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                              │                                          │
│                              ▼                                          │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                        SECRETS LAYER                               │  │
│  │                                                                    │  │
│  │            Azure Key Vault (Keys, Secrets, Certificates)          │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Service-Specific Security

| Service | Security Features |
|---------|-------------------|
| **ADLS Gen2** | POSIX ACLs, AAD RBAC, Encryption, Private Endpoints, Firewall |
| **Databricks** | Unity Catalog, Workspace ACLs, Cluster policies, Secret scopes |
| **Synapse** | Managed VNet, Private Endpoints, AAD Auth, Dynamic Masking |
| **Event Hubs** | SAS tokens, AAD RBAC, Private Endpoints, IP filtering |
| **Data Factory** | Managed Identity, Self-hosted IR, Private Endpoints |
| **Cosmos DB** | AAD RBAC, Resource tokens, IP firewall, VNet integration |

---

## ✅ Bonnes Pratiques

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE SECURITY BEST PRACTICES                         │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  IDENTITY                                                               │
│  ────────                                                               │
│  ✅ Enable MFA for all users (especially admins)                      │
│  ✅ Use Conditional Access policies                                   │
│  ✅ Use Managed Identities (no credentials to manage)                 │
│  ✅ Implement least privilege (minimum required access)               │
│  ✅ Review access regularly (Access Reviews)                          │
│  ❌ Don't use shared accounts                                         │
│                                                                         │
│  NETWORK                                                                │
│  ───────                                                                │
│  ✅ Use Private Endpoints for PaaS services                          │
│  ✅ Implement NSG rules (deny by default)                            │
│  ✅ Use VNet integration where available                             │
│  ✅ Enable DDoS Protection for public endpoints                      │
│  ❌ Don't expose services to public internet unnecessarily           │
│                                                                         │
│  DATA                                                                   │
│  ────                                                                   │
│  ✅ Enable encryption at rest (CMK for sensitive data)               │
│  ✅ Enforce TLS 1.2+ for data in transit                            │
│  ✅ Use Key Vault for secrets and keys                               │
│  ✅ Classify and label sensitive data                                │
│  ✅ Enable soft delete and purge protection                          │
│                                                                         │
│  MONITORING                                                             │
│  ──────────                                                             │
│  ✅ Enable Azure Defender                                             │
│  ✅ Send logs to Log Analytics                                        │
│  ✅ Set up alerts for security events                                 │
│  ✅ Review Secure Score regularly                                     │
│                                                                         │
│  GOVERNANCE                                                             │
│  ──────────                                                             │
│  ✅ Use Azure Policy to enforce standards                            │
│  ✅ Implement resource locks for critical resources                  │
│  ✅ Use management groups for policy inheritance                     │
│  ✅ Tag resources for accountability                                 │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📝 Checklist Entretien

```
┌─────────────────────────────────────────────────────────────────────────┐
│                 CHECKLIST ENTRETIEN AZURE SECURITY                       │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  IDENTITY:                                                               │
│  □ Azure AD vs traditional AD ?                                         │
│    → Azure AD=cloud identity, AD=on-premises directory                 │
│  □ Authentication vs Authorization ?                                    │
│    → AuthN=who you are, AuthZ=what you can do                         │
│  □ Conditional Access ?                                                 │
│    → Policies: IF (conditions) THEN (controls)                        │
│                                                                          │
│  RBAC:                                                                   │
│  □ RBAC formula ?                                                       │
│    → WHO (principal) + WHAT (role) + WHERE (scope)                    │
│  □ Built-in roles ?                                                     │
│    → Owner, Contributor, Reader, User Access Admin                    │
│  □ Control plane vs Data plane ?                                        │
│    → Control=manage resources, Data=access data                       │
│                                                                          │
│  MANAGED IDENTITY:                                                       │
│  □ System vs User-assigned ?                                            │
│    → System=1:1 with resource, User=shareable, independent           │
│  □ Avantage ?                                                           │
│    → No credentials to manage, automatic rotation                     │
│                                                                          │
│  DATA PROTECTION:                                                        │
│  □ Encryption at rest ?                                                 │
│    → Service-managed keys (default) ou Customer-managed (CMK)         │
│  □ Encryption in transit ?                                              │
│    → TLS 1.2+, HTTPS enforced                                         │
│                                                                          │
│  COMPLIANCE:                                                             │
│  □ Outils de compliance Azure ?                                         │
│    → Azure Policy, Blueprints, Compliance Manager, Defender           │
│                                                                          │
│  BIG DATA SECURITY:                                                      │
│  □ Sécuriser ADLS Gen2 ?                                                │
│    → RBAC, ACLs, Private Endpoints, Firewall, Encryption             │
│  □ Sécuriser Data Factory ?                                             │
│    → Managed Identity, Private Endpoints, Self-hosted IR             │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Ressources

| Ressource | Lien |
|-----------|------|
| Azure Security Documentation | [docs.microsoft.com/azure/security](https://docs.microsoft.com/azure/security/) |
| Azure RBAC | [docs.microsoft.com/azure/role-based-access-control](https://docs.microsoft.com/azure/role-based-access-control/) |
| Microsoft Defender | [docs.microsoft.com/azure/defender-for-cloud](https://docs.microsoft.com/azure/defender-for-cloud/) |
| Azure Compliance | [docs.microsoft.com/azure/compliance](https://docs.microsoft.com/azure/compliance/) |

---

<div align="center">

**Azure Security = Identity + Network + Data + Governance = Defense in Depth 🔐**

</div>