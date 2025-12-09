# 🔑 Azure Key Vault - Guide Complet

> **Gestion centralisée des secrets, clés et certificats**

[![Azure](https://img.shields.io/badge/Azure-Key%20Vault-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/services/key-vault/)

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Architecture](#-architecture)
- [Secrets](#-secrets)
- [Keys](#-keys)
- [Certificates](#-certificates)
- [Access Control](#-access-control)
- [Networking](#-networking)
- [Integration Patterns](#-integration-patterns)
- [Big Data Integration](#-big-data-integration)
- [Monitoring](#-monitoring)
- [Bonnes Pratiques](#-bonnes-pratiques)
- [Checklist Entretien](#-checklist-entretien)

---

## 🎯 Vue d'ensemble

### Qu'est-ce qu'Azure Key Vault ?

**Azure Key Vault** est un service cloud pour stocker et accéder de manière sécurisée aux **secrets**, **clés de chiffrement** et **certificats**. Il centralise la gestion des secrets et élimine le besoin de les stocker dans le code ou les fichiers de configuration.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE KEY VAULT OVERVIEW                              │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  KEY VAULT = Centralized Secrets Management                            │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                                                                    │  │
│  │                      AZURE KEY VAULT                              │  │
│  │   ┌─────────────────────────────────────────────────────────────┐ │  │
│  │   │                                                              │ │  │
│  │   │  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐ │ │  │
│  │   │  │   SECRETS   │  │    KEYS     │  │   CERTIFICATES      │ │ │  │
│  │   │  │             │  │             │  │                     │ │ │  │
│  │   │  │ Passwords   │  │ Encryption  │  │ SSL/TLS             │ │ │  │
│  │   │  │ Conn strings│  │ Signing     │  │ Client auth         │ │ │  │
│  │   │  │ API keys    │  │ Wrapping    │  │ Code signing        │ │ │  │
│  │   │  │ Tokens      │  │             │  │                     │ │ │  │
│  │   │  └─────────────┘  └─────────────┘  └─────────────────────┘ │ │  │
│  │   │                                                              │ │  │
│  │   │  ┌─────────────────────────────────────────────────────────┐│ │  │
│  │   │  │              SECURITY FEATURES                          ││ │  │
│  │   │  │  ├── HSM-backed (FIPS 140-2 Level 2/3)                 ││ │  │
│  │   │  │  ├── Access policies / RBAC                            ││ │  │
│  │   │  │  ├── Audit logging                                     ││ │  │
│  │   │  │  ├── Soft delete & purge protection                    ││ │  │
│  │   │  │  └── Private endpoints                                 ││ │  │
│  │   │  └─────────────────────────────────────────────────────────┘│ │  │
│  │   │                                                              │ │  │
│  │   └─────────────────────────────────────────────────────────────┘ │  │
│  │                              │                                     │  │
│  │              ┌───────────────┼───────────────┐                    │  │
│  │              │               │               │                    │  │
│  │              ▼               ▼               ▼                    │  │
│  │         ┌────────┐     ┌────────┐     ┌────────┐                 │  │
│  │         │  Apps  │     │  VMs   │     │  Data  │                 │  │
│  │         │Functions│    │Containers│   │Services│                 │  │
│  │         │  ADF   │     │  AKS   │     │Databricks│                │  │
│  │         └────────┘     └────────┘     └────────┘                 │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  WHY KEY VAULT:                                                         │
│  ├── No secrets in code or config files                               │
│  ├── Centralized management and rotation                              │
│  ├── Access control and auditing                                      │
│  ├── HSM-backed security                                              │
│  └── Native Azure service integration                                 │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Key Vault SKUs

| Feature | Standard | Premium |
|---------|----------|---------|
| **Secrets** | ✅ Software-protected | ✅ Software-protected |
| **Keys** | ✅ Software-protected | ✅ HSM-protected (FIPS 140-2 L2) |
| **Certificates** | ✅ | ✅ |
| **Managed HSM** | ❌ | ✅ (separate service, FIPS 140-2 L3) |
| **Price** | ~$0.03/10K operations | ~$1/key/month + operations |

---

## 🏗️ Architecture

### Key Vault Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    KEY VAULT ARCHITECTURE                                │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                        MANAGEMENT PLANE                            │  │
│  │                    (Azure Resource Manager)                        │  │
│  │                                                                    │  │
│  │  Operations: Create vault, Configure access, Set policies         │  │
│  │  Auth: Azure RBAC (Owner, Contributor, Key Vault Contributor)    │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                              │                                          │
│                              ▼                                          │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                         DATA PLANE                                 │  │
│  │                   (Key Vault REST API)                            │  │
│  │                                                                    │  │
│  │  Operations: Get/Set secrets, Encrypt/Decrypt, Sign/Verify       │  │
│  │  Auth: Access Policies OR Azure RBAC (data plane roles)          │  │
│  │                                                                    │  │
│  │  ┌─────────────────────────────────────────────────────────────┐  │  │
│  │  │                                                              │  │  │
│  │  │  ┌───────────┐    ┌───────────┐    ┌───────────────────┐  │  │  │
│  │  │  │  Secrets  │    │   Keys    │    │   Certificates    │  │  │  │
│  │  │  │           │    │           │    │                   │  │  │  │
│  │  │  │ get, set  │    │ encrypt   │    │ get, import      │  │  │  │
│  │  │  │ list      │    │ decrypt   │    │ create, delete   │  │  │  │
│  │  │  │ delete    │    │ sign      │    │ get policy       │  │  │  │
│  │  │  │ backup    │    │ verify    │    │ set contacts     │  │  │  │
│  │  │  │ restore   │    │ wrap/unwrap│   │                   │  │  │  │
│  │  │  └───────────┘    └───────────┘    └───────────────────┘  │  │  │
│  │  │                                                              │  │  │
│  │  └─────────────────────────────────────────────────────────────┘  │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  URL FORMAT:                                                            │
│  https://{vault-name}.vault.azure.net/{object-type}/{object-name}/{version}
│                                                                         │
│  Examples:                                                              │
│  https://kv-prod.vault.azure.net/secrets/db-password                  │
│  https://kv-prod.vault.azure.net/keys/encryption-key/abc123           │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Create Key Vault

```bash
# Create Key Vault
az keyvault create \
    --name "kv-data-prod" \
    --resource-group "rg-data-platform" \
    --location "westeurope" \
    --sku "standard" \
    --enable-soft-delete true \
    --soft-delete-retention-days 90 \
    --enable-purge-protection true \
    --enable-rbac-authorization true

# Create with private endpoint
az keyvault create \
    --name "kv-data-prod" \
    --resource-group "rg-data-platform" \
    --location "westeurope" \
    --enable-rbac-authorization true \
    --public-network-access Disabled
```

---

## 🔐 Secrets

### Secret Management

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    KEY VAULT SECRETS                                     │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  SECRETS = Any sensitive string value                                  │
│                                                                         │
│  COMMON USE CASES:                                                      │
│  ─────────────────                                                      │
│  ├── Database connection strings                                       │
│  ├── Storage account keys                                             │
│  ├── API keys and tokens                                              │
│  ├── Passwords                                                        │
│  ├── Certificates (stored as secrets)                                 │
│  └── Configuration values                                             │
│                                                                         │
│  SECRET PROPERTIES:                                                     │
│  ──────────────────                                                     │
│  ├── Name: Alphanumeric + hyphens (1-127 chars)                       │
│  ├── Value: Any UTF-8 string (max 25KB)                               │
│  ├── Content-Type: Optional (application/json, text/plain)            │
│  ├── Activation date: When secret becomes valid                       │
│  ├── Expiration date: When secret expires                             │
│  ├── Enabled: Enable/disable without deleting                         │
│  ├── Tags: Key-value metadata                                         │
│  └── Version: Auto-generated GUID per update                          │
│                                                                         │
│  VERSIONING:                                                            │
│  ───────────                                                            │
│                                                                         │
│  kv-prod/secrets/db-password                                           │
│  ├── v1 (abc123) ← old version                                        │
│  ├── v2 (def456) ← old version                                        │
│  └── v3 (ghi789) ← current (no version = latest)                      │
│                                                                         │
│  Get latest:   /secrets/db-password                                   │
│  Get specific: /secrets/db-password/abc123                            │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Secret Operations

```bash
# Set a secret
az keyvault secret set \
    --vault-name "kv-data-prod" \
    --name "sql-connection-string" \
    --value "Server=tcp:myserver.database.windows.net;Database=mydb;..."

# Set secret with expiration
az keyvault secret set \
    --vault-name "kv-data-prod" \
    --name "api-key" \
    --value "sk-12345abcdef" \
    --expires "2025-12-31T23:59:59Z"

# Set secret from file
az keyvault secret set \
    --vault-name "kv-data-prod" \
    --name "service-account-json" \
    --file "./service-account.json" \
    --encoding utf-8

# Get secret value
az keyvault secret show \
    --vault-name "kv-data-prod" \
    --name "sql-connection-string" \
    --query "value" -o tsv

# List secrets
az keyvault secret list \
    --vault-name "kv-data-prod" \
    --output table

# List secret versions
az keyvault secret list-versions \
    --vault-name "kv-data-prod" \
    --name "sql-connection-string"

# Delete secret (soft delete)
az keyvault secret delete \
    --vault-name "kv-data-prod" \
    --name "old-secret"

# Recover deleted secret
az keyvault secret recover \
    --vault-name "kv-data-prod" \
    --name "old-secret"

# Purge deleted secret (permanent, if purge protection disabled)
az keyvault secret purge \
    --vault-name "kv-data-prod" \
    --name "old-secret"
```

### Secret in Code

```python
# Python - Access secrets with Managed Identity
from azure.identity import DefaultAzureCredential
from azure.keyvault.secrets import SecretClient

# DefaultAzureCredential uses Managed Identity in Azure
credential = DefaultAzureCredential()
vault_url = "https://kv-data-prod.vault.azure.net"

client = SecretClient(vault_url=vault_url, credential=credential)

# Get secret
secret = client.get_secret("sql-connection-string")
connection_string = secret.value

# Set secret
client.set_secret("new-secret", "secret-value")

# List secrets
secrets = client.list_properties_of_secrets()
for secret_props in secrets:
    print(f"Secret: {secret_props.name}")
```

```csharp
// C# - Access secrets
using Azure.Identity;
using Azure.Security.KeyVault.Secrets;

var client = new SecretClient(
    new Uri("https://kv-data-prod.vault.azure.net"),
    new DefaultAzureCredential()
);

// Get secret
KeyVaultSecret secret = await client.GetSecretAsync("sql-connection-string");
string connectionString = secret.Value;

// Set secret
await client.SetSecretAsync("new-secret", "secret-value");
```

---

## 🔑 Keys

### Cryptographic Keys

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    KEY VAULT KEYS                                        │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  KEYS = Cryptographic keys for encryption, signing, wrapping           │
│                                                                         │
│  KEY TYPES:                                                             │
│  ──────────                                                             │
│                                                                         │
│  RSA Keys                                                              │
│  ├── RSA 2048, 3072, 4096 bits                                        │
│  ├── Encrypt/Decrypt, Sign/Verify, Wrap/Unwrap                        │
│  └── Software or HSM-protected                                        │
│                                                                         │
│  EC Keys (Elliptic Curve)                                              │
│  ├── P-256, P-384, P-521, P-256K (secp256k1)                         │
│  ├── Sign/Verify only                                                 │
│  └── Smaller, faster than RSA                                         │
│                                                                         │
│  Symmetric Keys (oct)                                                  │
│  ├── AES 128, 192, 256 bits                                          │
│  ├── Wrap/Unwrap only (Managed HSM)                                  │
│  └── HSM-protected only                                               │
│                                                                         │
│  KEY OPERATIONS:                                                        │
│  ───────────────                                                        │
│                                                                         │
│  Encrypt/Decrypt                                                       │
│  └── Encrypt data with public key, decrypt with private              │
│                                                                         │
│  Sign/Verify                                                           │
│  └── Sign hash with private key, verify with public                  │
│                                                                         │
│  Wrap/Unwrap                                                           │
│  └── Encrypt another key (key wrapping for CMK)                      │
│                                                                         │
│  KEY ROTATION:                                                          │
│  ─────────────                                                          │
│  ├── Create new version of key                                        │
│  ├── Old versions remain for decryption                               │
│  ├── Automatic rotation policy available                              │
│  └── Azure services auto-rotate with CMK                              │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Key Operations

```bash
# Create RSA key
az keyvault key create \
    --vault-name "kv-data-prod" \
    --name "data-encryption-key" \
    --kty RSA \
    --size 2048 \
    --ops encrypt decrypt wrapKey unwrapKey

# Create EC key for signing
az keyvault key create \
    --vault-name "kv-data-prod" \
    --name "signing-key" \
    --kty EC \
    --curve P-256 \
    --ops sign verify

# Import existing key
az keyvault key import \
    --vault-name "kv-data-prod" \
    --name "imported-key" \
    --pem-file "./private-key.pem"

# Get key
az keyvault key show \
    --vault-name "kv-data-prod" \
    --name "data-encryption-key"

# Rotate key (create new version)
az keyvault key rotate \
    --vault-name "kv-data-prod" \
    --name "data-encryption-key"

# Set rotation policy
az keyvault key rotation-policy update \
    --vault-name "kv-data-prod" \
    --name "data-encryption-key" \
    --value '{
        "lifetimeActions": [{
            "trigger": {"timeBeforeExpiry": "P30D"},
            "action": {"type": "Rotate"}
        }],
        "attributes": {"expiryTime": "P1Y"}
    }'
```

### Encryption with Keys

```python
# Python - Encrypt/Decrypt with Key Vault keys
from azure.identity import DefaultAzureCredential
from azure.keyvault.keys import KeyClient
from azure.keyvault.keys.crypto import CryptographyClient, EncryptionAlgorithm

credential = DefaultAzureCredential()
key_client = KeyClient(
    vault_url="https://kv-data-prod.vault.azure.net",
    credential=credential
)

# Get key
key = key_client.get_key("data-encryption-key")

# Create crypto client
crypto_client = CryptographyClient(key, credential)

# Encrypt
plaintext = b"sensitive data to encrypt"
result = crypto_client.encrypt(EncryptionAlgorithm.rsa_oaep, plaintext)
ciphertext = result.ciphertext

# Decrypt
result = crypto_client.decrypt(EncryptionAlgorithm.rsa_oaep, ciphertext)
decrypted = result.plaintext  # b"sensitive data to encrypt"
```

---

## 📜 Certificates

### Certificate Management

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    KEY VAULT CERTIFICATES                                │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  CERTIFICATES = X.509 certificates with lifecycle management           │
│                                                                         │
│  CERTIFICATE SOURCES:                                                   │
│  ────────────────────                                                   │
│                                                                         │
│  Self-signed                                                           │
│  ├── Generated by Key Vault                                           │
│  ├── Good for development/testing                                     │
│  └── Not trusted by browsers                                          │
│                                                                         │
│  CA-signed (Integrated CAs)                                            │
│  ├── DigiCert, GlobalSign                                             │
│  ├── Automatic issuance and renewal                                   │
│  └── Fully managed lifecycle                                          │
│                                                                         │
│  CA-signed (Non-integrated)                                            │
│  ├── Any CA (Let's Encrypt, etc.)                                    │
│  ├── Import certificate manually                                      │
│  └── Manual or automated renewal                                      │
│                                                                         │
│  CERTIFICATE COMPONENTS:                                                │
│  ────────────────────────                                               │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │  Certificate = Public Key + Metadata + Signature                │   │
│  │                                                                  │   │
│  │  In Key Vault:                                                  │   │
│  │  ├── Certificate (public) → /certificates/mycert               │   │
│  │  ├── Private Key → /keys/mycert                                │   │
│  │  └── Secret (PFX/PEM) → /secrets/mycert                        │   │
│  │                                                                  │   │
│  │  All three are created together and linked                      │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  AUTO-RENEWAL:                                                          │
│  ─────────────                                                          │
│  ├── Certificate policy defines renewal                               │
│  ├── Trigger at X% of lifetime or X days before expiry               │
│  ├── Integrated CAs: automatic renewal                               │
│  └── Non-integrated: generates CSR for manual renewal                │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Certificate Operations

```bash
# Create self-signed certificate
az keyvault certificate create \
    --vault-name "kv-data-prod" \
    --name "app-ssl-cert" \
    --policy '{
        "issuerParameters": {"name": "Self"},
        "keyProperties": {
            "exportable": true,
            "keyType": "RSA",
            "keySize": 2048,
            "reuseKey": false
        },
        "secretProperties": {"contentType": "application/x-pkcs12"},
        "x509CertificateProperties": {
            "subject": "CN=myapp.company.com",
            "subjectAlternativeNames": {
                "dnsNames": ["myapp.company.com", "*.myapp.company.com"]
            },
            "validityInMonths": 12
        },
        "lifetimeActions": [{
            "trigger": {"daysBeforeExpiry": 30},
            "action": {"actionType": "AutoRenew"}
        }]
    }'

# Import existing certificate
az keyvault certificate import \
    --vault-name "kv-data-prod" \
    --name "imported-cert" \
    --file "./certificate.pfx" \
    --password "pfx-password"

# Download certificate
az keyvault certificate download \
    --vault-name "kv-data-prod" \
    --name "app-ssl-cert" \
    --file "./downloaded-cert.pem" \
    --encoding PEM

# Get certificate details
az keyvault certificate show \
    --vault-name "kv-data-prod" \
    --name "app-ssl-cert"
```

---

## 🔒 Access Control

### Access Models

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    KEY VAULT ACCESS CONTROL                              │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  TWO ACCESS MODELS:                                                     │
│  ──────────────────                                                     │
│                                                                         │
│  ACCESS POLICIES (Legacy)                                              │
│  ────────────────────────                                              │
│  ├── Vault-level permissions                                          │
│  ├── Per-principal (user, group, SP)                                 │
│  ├── Separate permissions per object type                            │
│  ├── No support for conditions                                        │
│  └── Maximum ~1024 policies per vault                                │
│                                                                         │
│  AZURE RBAC (Recommended)                                              │
│  ────────────────────────                                              │
│  ├── Unified with Azure RBAC                                         │
│  ├── Scope at vault, type, or individual object                      │
│  ├── Supports conditions (ABAC)                                      │
│  ├── Inherits from management group/subscription                     │
│  └── Better for enterprise governance                                │
│                                                                         │
│  RBAC ROLES FOR KEY VAULT:                                             │
│  ─────────────────────────                                             │
│                                                                         │
│  Key Vault Administrator                                               │
│  └── Full access to all objects and policies                         │
│                                                                         │
│  Key Vault Secrets Officer                                             │
│  └── Manage secrets (CRUD)                                           │
│                                                                         │
│  Key Vault Secrets User                                                │
│  └── Read secrets only                                               │
│                                                                         │
│  Key Vault Crypto Officer                                              │
│  └── Manage keys (CRUD)                                              │
│                                                                         │
│  Key Vault Crypto User                                                 │
│  └── Perform crypto operations (encrypt, decrypt, sign)              │
│                                                                         │
│  Key Vault Certificates Officer                                        │
│  └── Manage certificates (CRUD)                                      │
│                                                                         │
│  Key Vault Reader                                                      │
│  └── Read metadata (not values)                                      │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Configure Access

```bash
# Enable RBAC authorization (recommended)
az keyvault update \
    --name "kv-data-prod" \
    --enable-rbac-authorization true

# Assign RBAC role (Secrets User to a managed identity)
az role assignment create \
    --role "Key Vault Secrets User" \
    --assignee-object-id "{managed-identity-principal-id}" \
    --assignee-principal-type ServicePrincipal \
    --scope "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.KeyVault/vaults/kv-data-prod"

# Assign role for specific secret only
az role assignment create \
    --role "Key Vault Secrets User" \
    --assignee-object-id "{principal-id}" \
    --assignee-principal-type ServicePrincipal \
    --scope "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.KeyVault/vaults/kv-data-prod/secrets/specific-secret"

# Legacy: Set access policy
az keyvault set-policy \
    --name "kv-data-prod" \
    --object-id "{principal-id}" \
    --secret-permissions get list \
    --key-permissions get list encrypt decrypt \
    --certificate-permissions get list
```

---

## 🌐 Networking

### Network Security

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    KEY VAULT NETWORKING                                  │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  NETWORK ACCESS OPTIONS:                                               │
│  ───────────────────────                                               │
│                                                                         │
│  1. Public Access (All networks)                                       │
│     └── Default, accessible from internet                             │
│                                                                         │
│  2. Public Access (Selected networks)                                  │
│     ├── Firewall with allowed IP ranges                               │
│     └── VNet Service Endpoints                                        │
│                                                                         │
│  3. Private Access Only                                                │
│     ├── Private Endpoints (recommended)                               │
│     └── No public access                                              │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │  PRIVATE ENDPOINT ARCHITECTURE                                   │   │
│  │                                                                  │   │
│  │  ┌─────────────┐        ┌─────────────────────────────────────┐│   │
│  │  │   Client    │        │           Virtual Network           ││   │
│  │  │   (App)     │        │                                     ││   │
│  │  │             │        │  ┌─────────────────────────────────┐││   │
│  │  │             │───────▶│  │  Private Endpoint               │││   │
│  │  │             │        │  │  10.0.1.5                        │││   │
│  │  │             │        │  │       │                         │││   │
│  │  │             │        │  │       │ Private Link            │││   │
│  │  │             │        │  │       ▼                         │││   │
│  │  │             │        │  │  ┌────────────────────────────┐ │││   │
│  │  │             │        │  │  │    Key Vault               │ │││   │
│  │  │             │        │  │  │    kv-data-prod            │ │││   │
│  │  │             │        │  │  └────────────────────────────┘ │││   │
│  │  │             │        │  └─────────────────────────────────┘││   │
│  │  └─────────────┘        └─────────────────────────────────────┘│   │
│  │                                                                  │   │
│  │  DNS: kv-data-prod.vault.azure.net → 10.0.1.5 (private IP)    │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Configure Private Endpoint

```bash
# Create private endpoint for Key Vault
az network private-endpoint create \
    --name "pe-kv-data-prod" \
    --resource-group "rg-data-platform" \
    --vnet-name "vnet-data" \
    --subnet "subnet-privateendpoints" \
    --private-connection-resource-id "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.KeyVault/vaults/kv-data-prod" \
    --group-id vault \
    --connection-name "kv-connection"

# Create private DNS zone
az network private-dns zone create \
    --resource-group "rg-data-platform" \
    --name "privatelink.vaultcore.azure.net"

# Link DNS zone to VNet
az network private-dns link vnet create \
    --resource-group "rg-data-platform" \
    --zone-name "privatelink.vaultcore.azure.net" \
    --name "dns-link-vnet-data" \
    --virtual-network "vnet-data" \
    --registration-enabled false

# Create DNS record
az network private-endpoint dns-zone-group create \
    --resource-group "rg-data-platform" \
    --endpoint-name "pe-kv-data-prod" \
    --name "kv-dns-zone-group" \
    --private-dns-zone "privatelink.vaultcore.azure.net" \
    --zone-name "vault"

# Disable public access
az keyvault update \
    --name "kv-data-prod" \
    --public-network-access Disabled
```

---

## 🔌 Integration Patterns

### Azure Service Integration

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    KEY VAULT INTEGRATION PATTERNS                        │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  APP SERVICE / FUNCTIONS                                               │
│  ───────────────────────                                               │
│  Key Vault References in App Settings:                                 │
│  @Microsoft.KeyVault(SecretUri=https://kv.vault.azure.net/secrets/x)  │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │  App Setting: DB_CONNECTION                                     │   │
│  │  Value: @Microsoft.KeyVault(VaultName=kv-prod;SecretName=conn) │   │
│  │                                                                  │   │
│  │  At runtime: App reads secret automatically                     │   │
│  │  Requires: Managed Identity + Key Vault access                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  AKS (Azure Kubernetes Service)                                        │
│  ──────────────────────────────                                        │
│  Secrets Store CSI Driver:                                             │
│  - Mount Key Vault secrets as volumes                                  │
│  - Sync to Kubernetes secrets                                          │
│                                                                         │
│  AZURE STORAGE (CMK)                                                   │
│  ───────────────────                                                   │
│  Customer-Managed Keys:                                                │
│  - Storage uses Key Vault key for encryption                          │
│  - Key Vault auto-unwraps data encryption key                         │
│                                                                         │
│  AZURE SQL / COSMOS DB (TDE)                                          │
│  ────────────────────────────                                          │
│  Transparent Data Encryption with CMK:                                │
│  - Database encrypted with key from Key Vault                         │
│                                                                         │
│  ARM/BICEP TEMPLATES                                                   │
│  ───────────────────                                                   │
│  Reference secrets at deployment:                                      │
│  reference(resourceId('Microsoft.KeyVault/vaults/secrets', ...))      │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### App Service Key Vault Reference

```bash
# Enable system-assigned managed identity
az webapp identity assign \
    --name "app-data-api" \
    --resource-group "rg-data-platform"

# Get principal ID
PRINCIPAL_ID=$(az webapp identity show \
    --name "app-data-api" \
    --resource-group "rg-data-platform" \
    --query principalId -o tsv)

# Grant access to Key Vault
az role assignment create \
    --role "Key Vault Secrets User" \
    --assignee-object-id "$PRINCIPAL_ID" \
    --assignee-principal-type ServicePrincipal \
    --scope "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.KeyVault/vaults/kv-data-prod"

# Set app setting with Key Vault reference
az webapp config appsettings set \
    --name "app-data-api" \
    --resource-group "rg-data-platform" \
    --settings "DatabaseConnection=@Microsoft.KeyVault(VaultName=kv-data-prod;SecretName=sql-connection-string)"
```

---

## 🔬 Big Data Integration

### Data Platform Secrets

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    BIG DATA KEY VAULT INTEGRATION                        │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  DATA FACTORY                                                          │
│  ────────────                                                          │
│  ├── Linked Service with Key Vault                                    │
│  ├── Store connection strings as secrets                              │
│  └── Use Managed Identity for access                                  │
│                                                                         │
│  DATABRICKS                                                            │
│  ──────────                                                            │
│  ├── Secret Scopes backed by Key Vault                               │
│  ├── dbutils.secrets.get(scope, key)                                 │
│  └── Premium: Azure Key Vault-backed scopes                          │
│                                                                         │
│  SYNAPSE                                                               │
│  ───────                                                               │
│  ├── Linked Services with Key Vault                                  │
│  ├── Managed Identity authentication                                  │
│  └── Spark: Key Vault-backed credentials                             │
│                                                                         │
│  EVENT HUBS                                                            │
│  ──────────                                                            │
│  ├── Store connection strings in Key Vault                           │
│  └── Apps retrieve via SDK                                           │
│                                                                         │
│  STORAGE (CMK)                                                         │
│  ─────────────                                                         │
│  ├── Customer-Managed Keys for encryption                            │
│  └── Key stored in Key Vault                                         │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Data Factory with Key Vault

```json
// ADF Linked Service - Key Vault
{
    "name": "ls_keyvault",
    "type": "Microsoft.DataFactory/factories/linkedservices",
    "properties": {
        "type": "AzureKeyVault",
        "typeProperties": {
            "baseUrl": "https://kv-data-prod.vault.azure.net"
        }
    }
}

// ADF Linked Service - SQL with Key Vault secret
{
    "name": "ls_sql_database",
    "type": "Microsoft.DataFactory/factories/linkedservices",
    "properties": {
        "type": "AzureSqlDatabase",
        "typeProperties": {
            "connectionString": {
                "type": "AzureKeyVaultSecret",
                "store": {
                    "referenceName": "ls_keyvault",
                    "type": "LinkedServiceReference"
                },
                "secretName": "sql-connection-string"
            }
        }
    }
}
```

### Databricks Secret Scope

```bash
# Create Azure Key Vault-backed secret scope (Databricks CLI)
databricks secrets create-scope \
    --scope "kv-scope" \
    --scope-backend-type "AZURE_KEYVAULT" \
    --resource-id "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.KeyVault/vaults/kv-data-prod" \
    --dns-name "https://kv-data-prod.vault.azure.net"

# In Databricks notebook
storage_key = dbutils.secrets.get(scope="kv-scope", key="storage-account-key")

spark.conf.set(
    "fs.azure.account.key.mystorageaccount.dfs.core.windows.net",
    storage_key
)
```

---

## 📊 Monitoring

### Key Vault Monitoring

```bash
# Enable diagnostic settings
az monitor diagnostic-settings create \
    --name "kv-diagnostics" \
    --resource "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.KeyVault/vaults/kv-data-prod" \
    --workspace "/subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.OperationalInsights/workspaces/{workspace}" \
    --logs '[
        {"category": "AuditEvent", "enabled": true},
        {"category": "AzurePolicyEvaluationDetails", "enabled": true}
    ]' \
    --metrics '[
        {"category": "AllMetrics", "enabled": true}
    ]'
```

### KQL Queries

```kusto
// All Key Vault operations
AzureDiagnostics
| where ResourceProvider == "MICROSOFT.KEYVAULT"
| project TimeGenerated, OperationName, ResultType, CallerIPAddress, identity_claim_upn_s
| order by TimeGenerated desc

// Failed operations
AzureDiagnostics
| where ResourceProvider == "MICROSOFT.KEYVAULT"
| where ResultType != "Success"
| summarize FailedCount = count() by OperationName, ResultType
| order by FailedCount desc

// Secret access audit
AzureDiagnostics
| where ResourceProvider == "MICROSOFT.KEYVAULT"
| where OperationName == "SecretGet"
| project TimeGenerated, id_s, CallerIPAddress, identity_claim_upn_s
| order by TimeGenerated desc

// Unauthorized access attempts
AzureDiagnostics
| where ResourceProvider == "MICROSOFT.KEYVAULT"
| where ResultType == "Forbidden" or ResultType == "Unauthorized"
| project TimeGenerated, OperationName, CallerIPAddress, identity_claim_upn_s
```

---

## ✅ Bonnes Pratiques

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    KEY VAULT BEST PRACTICES                              │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  SECURITY                                                               │
│  ────────                                                               │
│  ✅ Use Managed Identities for access (no credentials)                │
│  ✅ Enable RBAC authorization (not access policies)                   │
│  ✅ Use Private Endpoints (no public access)                          │
│  ✅ Enable soft delete and purge protection                           │
│  ✅ Set secret expiration dates                                       │
│  ❌ Don't store secrets in code or config files                       │
│  ❌ Don't share Key Vaults across trust boundaries                    │
│                                                                         │
│  ORGANIZATION                                                           │
│  ────────────                                                           │
│  ✅ Separate Key Vaults per environment (dev/staging/prod)            │
│  ✅ Use meaningful secret names                                        │
│  ✅ Tag secrets with metadata                                          │
│  ✅ Document secret ownership                                          │
│                                                                         │
│  OPERATIONS                                                             │
│  ──────────                                                             │
│  ✅ Enable diagnostic logging                                          │
│  ✅ Set up alerts for access anomalies                                 │
│  ✅ Implement secret rotation                                          │
│  ✅ Use Key Vault references (not hardcoded URIs)                      │
│  ✅ Backup secrets and keys regularly                                  │
│                                                                         │
│  KEYS                                                                   │
│  ────                                                                   │
│  ✅ Use HSM-backed keys for sensitive encryption                      │
│  ✅ Enable automatic key rotation                                      │
│  ✅ Use separate keys per purpose                                      │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📝 Checklist Entretien

```
┌─────────────────────────────────────────────────────────────────────────┐
│                 CHECKLIST ENTRETIEN KEY VAULT                            │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  CONCEPTS:                                                               │
│  □ Qu'est-ce que Key Vault ?                                            │
│    → Service centralisé pour secrets, keys, certificates               │
│  □ Types d'objets ?                                                     │
│    → Secrets (strings), Keys (crypto), Certificates (X.509)           │
│  □ Standard vs Premium ?                                                │
│    → Premium = HSM-backed keys (FIPS 140-2 Level 2)                   │
│                                                                          │
│  ACCESS:                                                                 │
│  □ Modèles d'accès ?                                                    │
│    → Access Policies (legacy) vs Azure RBAC (recommended)             │
│  □ Roles RBAC pour Key Vault ?                                          │
│    → Secrets User/Officer, Crypto User/Officer, Administrator         │
│  □ Comment accéder sans credentials ?                                   │
│    → Managed Identity + RBAC role                                     │
│                                                                          │
│  NETWORKING:                                                             │
│  □ Sécuriser l'accès réseau ?                                           │
│    → Private Endpoints (recommended), Firewall, Service Endpoints     │
│                                                                          │
│  KEYS:                                                                   │
│  □ Types de clés ?                                                      │
│    → RSA (encrypt/sign), EC (sign), Symmetric (wrap)                 │
│  □ Opérations de clés ?                                                 │
│    → Encrypt/Decrypt, Sign/Verify, Wrap/Unwrap                       │
│  □ CMK (Customer-Managed Keys) ?                                        │
│    → Key Vault stores key, Azure service uses for encryption         │
│                                                                          │
│  INTEGRATION:                                                            │
│  □ App Service integration ?                                            │
│    → Key Vault References: @Microsoft.KeyVault(...)                  │
│  □ Data Factory integration ?                                           │
│    → Key Vault Linked Service + secret references                    │
│  □ Databricks integration ?                                             │
│    → Secret Scopes backed by Key Vault                               │
│                                                                          │
│  RECOVERY:                                                               │
│  □ Soft delete ?                                                        │
│    → Deleted objects recoverable for retention period                 │
│  □ Purge protection ?                                                   │
│    → Prevents permanent deletion during retention                     │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Ressources

| Ressource | Lien |
|-----------|------|
| Key Vault Documentation | [docs.microsoft.com/azure/key-vault](https://docs.microsoft.com/azure/key-vault/) |
| Key Vault Best Practices | [docs.microsoft.com/azure/key-vault/general/best-practices](https://docs.microsoft.com/azure/key-vault/general/best-practices) |
| SDK Reference | [docs.microsoft.com/azure/key-vault/general/client-libraries](https://docs.microsoft.com/azure/key-vault/general/client-libraries) |
| Pricing | [azure.microsoft.com/pricing/details/key-vault](https://azure.microsoft.com/pricing/details/key-vault/) |

---

<div align="center">

**Key Vault = Secrets + Keys + Certificates = Centralized Security 🔑**

</div>