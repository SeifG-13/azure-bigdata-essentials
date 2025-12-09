#!/bin/bash

#===============================================================================
# Azure First Pipeline - Deployment Script
#===============================================================================
# This script deploys the infrastructure for your first Azure data pipeline:
# - Resource Group
# - ADLS Gen2 Storage Account with containers
# - Azure Data Factory with Managed Identity
# - Azure Key Vault
# - RBAC role assignments
#
# Usage: ./deploy.sh [environment]
# Example: ./deploy.sh dev
#===============================================================================

set -e  # Exit on error

#-------------------------------------------------------------------------------
# Configuration
#-------------------------------------------------------------------------------

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default values
ENVIRONMENT="${1:-dev}"
LOCATION="${LOCATION:-westeurope}"
PROJECT_NAME="firstpipeline"
RESOURCE_GROUP="${RESOURCE_GROUP:-rg-first-pipeline-${ENVIRONMENT}}"

# Generate unique suffix
UNIQUE_SUFFIX=$(echo "${RESOURCE_GROUP}${LOCATION}" | md5sum | cut -c1-6)

# Resource names
STORAGE_ACCOUNT_NAME="st${PROJECT_NAME}${UNIQUE_SUFFIX}"
DATA_FACTORY_NAME="adf-${PROJECT_NAME}-${ENVIRONMENT}"
KEY_VAULT_NAME="kv-${PROJECT_NAME}-${UNIQUE_SUFFIX}"

#-------------------------------------------------------------------------------
# Helper Functions
#-------------------------------------------------------------------------------

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

check_prerequisites() {
    log_info "Checking prerequisites..."
    
    # Check Azure CLI
    if ! command -v az &> /dev/null; then
        log_error "Azure CLI is not installed. Please install it first."
        exit 1
    fi
    
    # Check if logged in
    if ! az account show &> /dev/null; then
        log_error "Not logged in to Azure. Please run 'az login' first."
        exit 1
    fi
    
    log_success "Prerequisites check passed!"
}

print_banner() {
    echo ""
    echo "╔════════════════════════════════════════════════════════════════════╗"
    echo "║           Azure First Pipeline - Infrastructure Deployment          ║"
    echo "╠════════════════════════════════════════════════════════════════════╣"
    echo "║  Environment:      ${ENVIRONMENT}                                          ║"
    echo "║  Location:         ${LOCATION}                                    ║"
    echo "║  Resource Group:   ${RESOURCE_GROUP}                    ║"
    echo "║  Storage Account:  ${STORAGE_ACCOUNT_NAME}                           ║"
    echo "║  Data Factory:     ${DATA_FACTORY_NAME}                   ║"
    echo "║  Key Vault:        ${KEY_VAULT_NAME}                           ║"
    echo "╚════════════════════════════════════════════════════════════════════╝"
    echo ""
}

#-------------------------------------------------------------------------------
# Deployment Functions
#-------------------------------------------------------------------------------

create_resource_group() {
    log_info "Creating Resource Group: ${RESOURCE_GROUP}..."
    
    if az group show --name "${RESOURCE_GROUP}" &> /dev/null; then
        log_warning "Resource Group already exists. Skipping creation."
    else
        az group create \
            --name "${RESOURCE_GROUP}" \
            --location "${LOCATION}" \
            --tags \
                environment="${ENVIRONMENT}" \
                project="${PROJECT_NAME}" \
                deployedBy="deploy.sh" \
                deployedAt="$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
            --output none
        
        log_success "Resource Group created!"
    fi
}

create_storage_account() {
    log_info "Creating Storage Account (ADLS Gen2): ${STORAGE_ACCOUNT_NAME}..."
    
    if az storage account show --name "${STORAGE_ACCOUNT_NAME}" --resource-group "${RESOURCE_GROUP}" &> /dev/null; then
        log_warning "Storage Account already exists. Skipping creation."
    else
        az storage account create \
            --name "${STORAGE_ACCOUNT_NAME}" \
            --resource-group "${RESOURCE_GROUP}" \
            --location "${LOCATION}" \
            --sku Standard_LRS \
            --kind StorageV2 \
            --hns true \
            --enable-hierarchical-namespace true \
            --https-only true \
            --min-tls-version TLS1_2 \
            --allow-blob-public-access false \
            --default-action Deny \
            --bypass AzureServices \
            --tags \
                environment="${ENVIRONMENT}" \
                project="${PROJECT_NAME}" \
            --output none
        
        log_success "Storage Account created!"
    fi
}

create_storage_containers() {
    log_info "Creating storage containers (bronze, silver, gold)..."
    
    # Get storage account key for container creation
    # Note: In production, use Managed Identity instead
    
    for CONTAINER in bronze silver gold; do
        if az storage fs show --name "${CONTAINER}" --account-name "${STORAGE_ACCOUNT_NAME}" --auth-mode login &> /dev/null 2>&1; then
            log_warning "Container '${CONTAINER}' already exists. Skipping."
        else
            az storage fs create \
                --name "${CONTAINER}" \
                --account-name "${STORAGE_ACCOUNT_NAME}" \
                --auth-mode login \
                --output none 2>/dev/null || \
            az storage container create \
                --name "${CONTAINER}" \
                --account-name "${STORAGE_ACCOUNT_NAME}" \
                --auth-mode login \
                --output none 2>/dev/null || \
            log_warning "Could not create container '${CONTAINER}'. You may need to create it manually or add your IP to firewall."
        fi
    done
    
    log_success "Container creation attempted!"
}

create_key_vault() {
    log_info "Creating Key Vault: ${KEY_VAULT_NAME}..."
    
    if az keyvault show --name "${KEY_VAULT_NAME}" --resource-group "${RESOURCE_GROUP}" &> /dev/null; then
        log_warning "Key Vault already exists. Skipping creation."
    else
        az keyvault create \
            --name "${KEY_VAULT_NAME}" \
            --resource-group "${RESOURCE_GROUP}" \
            --location "${LOCATION}" \
            --sku standard \
            --enable-rbac-authorization true \
            --enable-soft-delete true \
            --soft-delete-retention-days 7 \
            --tags \
                environment="${ENVIRONMENT}" \
                project="${PROJECT_NAME}" \
            --output none
        
        log_success "Key Vault created!"
    fi
}

create_data_factory() {
    log_info "Creating Data Factory: ${DATA_FACTORY_NAME}..."
    
    if az datafactory show --name "${DATA_FACTORY_NAME}" --resource-group "${RESOURCE_GROUP}" &> /dev/null; then
        log_warning "Data Factory already exists. Skipping creation."
    else
        az datafactory create \
            --name "${DATA_FACTORY_NAME}" \
            --resource-group "${RESOURCE_GROUP}" \
            --location "${LOCATION}" \
            --tags \
                environment="${ENVIRONMENT}" \
                project="${PROJECT_NAME}" \
            --output none
        
        log_success "Data Factory created!"
    fi
}

configure_rbac() {
    log_info "Configuring RBAC permissions..."
    
    # Get Data Factory Managed Identity
    ADF_PRINCIPAL_ID=$(az datafactory show \
        --name "${DATA_FACTORY_NAME}" \
        --resource-group "${RESOURCE_GROUP}" \
        --query "identity.principalId" -o tsv 2>/dev/null)
    
    if [ -z "${ADF_PRINCIPAL_ID}" ]; then
        log_warning "Could not get Data Factory principal ID. RBAC configuration skipped."
        return
    fi
    
    log_info "Data Factory Principal ID: ${ADF_PRINCIPAL_ID}"
    
    # Storage Account scope
    STORAGE_ID=$(az storage account show \
        --name "${STORAGE_ACCOUNT_NAME}" \
        --resource-group "${RESOURCE_GROUP}" \
        --query "id" -o tsv)
    
    # Key Vault scope
    KV_ID=$(az keyvault show \
        --name "${KEY_VAULT_NAME}" \
        --resource-group "${RESOURCE_GROUP}" \
        --query "id" -o tsv)
    
    # Assign Storage Blob Data Contributor to ADF
    log_info "Assigning Storage Blob Data Contributor role..."
    az role assignment create \
        --assignee "${ADF_PRINCIPAL_ID}" \
        --role "Storage Blob Data Contributor" \
        --scope "${STORAGE_ID}" \
        --output none 2>/dev/null || log_warning "Role may already be assigned or insufficient permissions."
    
    # Assign Key Vault Secrets User to ADF
    log_info "Assigning Key Vault Secrets User role..."
    az role assignment create \
        --assignee "${ADF_PRINCIPAL_ID}" \
        --role "Key Vault Secrets User" \
        --scope "${KV_ID}" \
        --output none 2>/dev/null || log_warning "Role may already be assigned or insufficient permissions."
    
    # Get current user and assign Storage Blob Data Contributor
    CURRENT_USER=$(az ad signed-in-user show --query "id" -o tsv 2>/dev/null)
    if [ -n "${CURRENT_USER}" ]; then
        log_info "Assigning Storage Blob Data Contributor to current user..."
        az role assignment create \
            --assignee "${CURRENT_USER}" \
            --role "Storage Blob Data Contributor" \
            --scope "${STORAGE_ID}" \
            --output none 2>/dev/null || log_warning "Role may already be assigned."
    fi
    
    log_success "RBAC configuration completed!"
}

print_outputs() {
    echo ""
    echo "╔════════════════════════════════════════════════════════════════════╗"
    echo "║                      Deployment Complete!                           ║"
    echo "╠════════════════════════════════════════════════════════════════════╣"
    echo "║                                                                    ║"
    echo "║  Resources Created:                                                ║"
    echo "║  ────────────────────────────────────────────────────────────────  ║"
    echo "║                                                                    ║"
    echo "║  Resource Group:   ${RESOURCE_GROUP}                    ║"
    echo "║  Storage Account:  ${STORAGE_ACCOUNT_NAME}                           ║"
    echo "║  Containers:       bronze, silver, gold                            ║"
    echo "║  Data Factory:     ${DATA_FACTORY_NAME}                   ║"
    echo "║  Key Vault:        ${KEY_VAULT_NAME}                           ║"
    echo "║                                                                    ║"
    echo "╠════════════════════════════════════════════════════════════════════╣"
    echo "║                                                                    ║"
    echo "║  Next Steps:                                                       ║"
    echo "║  ────────────────────────────────────────────────────────────────  ║"
    echo "║                                                                    ║"
    echo "║  1. Open Data Factory Studio:                                      ║"
    echo "║     https://adf.azure.com                                          ║"
    echo "║                                                                    ║"
    echo "║  2. Create Linked Services (see AZURE_PIPELINE_GUIDE.md)          ║"
    echo "║                                                                    ║"
    echo "║  3. Create Datasets and Pipelines                                  ║"
    echo "║                                                                    ║"
    echo "║  4. Run and monitor your pipeline!                                 ║"
    echo "║                                                                    ║"
    echo "╚════════════════════════════════════════════════════════════════════╝"
    echo ""
    
    # Export variables for use in other scripts
    echo "# Export these variables for future use:"
    echo "export RESOURCE_GROUP=\"${RESOURCE_GROUP}\""
    echo "export STORAGE_ACCOUNT_NAME=\"${STORAGE_ACCOUNT_NAME}\""
    echo "export DATA_FACTORY_NAME=\"${DATA_FACTORY_NAME}\""
    echo "export KEY_VAULT_NAME=\"${KEY_VAULT_NAME}\""
}

#-------------------------------------------------------------------------------
# Main Execution
#-------------------------------------------------------------------------------

main() {
    print_banner
    check_prerequisites
    
    log_info "Starting deployment..."
    echo ""
    
    create_resource_group
    create_storage_account
    create_storage_containers
    create_key_vault
    create_data_factory
    configure_rbac
    
    print_outputs
}

# Run main function
main "$@"