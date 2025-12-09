# 🚀 Azure DevOps - Guide Complet

> **CI/CD et collaboration pour les plateformes Big Data Azure**

[![Azure](https://img.shields.io/badge/Azure-DevOps-0078D4?style=for-the-badge&logo=azure-devops&logoColor=white)](https://azure.microsoft.com/services/devops/)

---

## 📋 Table des Matières

- [Vue d'ensemble](#-vue-densemble)
- [Azure Repos](#-azure-repos)
- [Azure Pipelines](#-azure-pipelines)
- [YAML Pipelines](#-yaml-pipelines)
- [CI/CD Patterns](#-cicd-patterns)
- [Azure Artifacts](#-azure-artifacts)
- [Azure Boards](#-azure-boards)
- [Big Data CI/CD](#-big-data-cicd)
- [Security & Governance](#-security--governance)
- [Bonnes Pratiques](#-bonnes-pratiques)
- [Checklist Entretien](#-checklist-entretien)

---

## 🎯 Vue d'ensemble

### Qu'est-ce qu'Azure DevOps ?

**Azure DevOps** est une suite de services pour le développement logiciel collaboratif, incluant la gestion de code, le CI/CD, la gestion de packages et le suivi de projet.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE DEVOPS OVERVIEW                                 │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  AZURE DEVOPS = Complete DevOps Platform                               │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                                                                    │  │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐              │  │
│  │  │   AZURE     │  │   AZURE     │  │   AZURE     │              │  │
│  │  │   BOARDS    │  │   REPOS     │  │  PIPELINES  │              │  │
│  │  │             │  │             │  │             │              │  │
│  │  │  Work Items │  │  Git Repos  │  │  CI/CD      │              │  │
│  │  │  Sprints    │  │  Pull Reqs  │  │  Build      │              │  │
│  │  │  Backlogs   │  │  Branches   │  │  Release    │              │  │
│  │  │  Dashboards │  │  Code Review│  │  YAML/Classic│             │  │
│  │  └─────────────┘  └─────────────┘  └─────────────┘              │  │
│  │                                                                    │  │
│  │  ┌─────────────┐  ┌─────────────┐                               │  │
│  │  │   AZURE     │  │   AZURE     │                               │  │
│  │  │  ARTIFACTS  │  │ TEST PLANS  │                               │  │
│  │  │             │  │             │                               │  │
│  │  │  Packages   │  │  Manual     │                               │  │
│  │  │  npm/NuGet  │  │  Automated  │                               │  │
│  │  │  Maven/Pip  │  │  Exploratory│                               │  │
│  │  │  Universal  │  │             │                               │  │
│  │  └─────────────┘  └─────────────┘                               │  │
│  │                                                                    │  │
│  └───────────────────────────────────────────────────────────────────┘  │
│                                                                         │
│  DEPLOYMENT OPTIONS:                                                    │
│  ├── Azure DevOps Services (Cloud - SaaS)                             │
│  └── Azure DevOps Server (On-premises)                                │
│                                                                         │
│  PRICING:                                                               │
│  ├── Free: 5 users, 1 parallel job, 1800 min/month                   │
│  ├── Basic: $6/user/month                                             │
│  └── Additional parallel jobs: $40/month each                        │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Azure DevOps vs GitHub

| Feature | Azure DevOps | GitHub |
|---------|--------------|--------|
| **Repos** | Azure Repos (Git/TFVC) | GitHub Repos (Git) |
| **CI/CD** | Azure Pipelines | GitHub Actions |
| **Packages** | Azure Artifacts | GitHub Packages |
| **Boards** | Azure Boards | GitHub Projects |
| **Enterprise** | Strong enterprise features | Growing enterprise features |
| **Integration** | Deep Azure integration | Broader ecosystem |

---

## 📁 Azure Repos

### Git Repository Management

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE REPOS                                           │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  AZURE REPOS = Git repositories with enterprise features               │
│                                                                         │
│  FEATURES:                                                              │
│  ─────────                                                              │
│  ├── Unlimited private repos                                          │
│  ├── Branch policies                                                  │
│  ├── Pull request workflows                                           │
│  ├── Code review                                                      │
│  ├── Branch protection                                                │
│  └── Integration with Pipelines                                       │
│                                                                         │
│  BRANCHING STRATEGIES:                                                  │
│  ─────────────────────                                                  │
│                                                                         │
│  GITFLOW:                                                              │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │  main ─────●─────────────────●─────────────────●──────────────▶ │   │
│  │            │                 ↑                 ↑                 │   │
│  │  develop ──┴──●──●──●──●────┴────●──●──●─────┴──●──●──────────▶ │   │
│  │               │     │            │     │                        │   │
│  │  feature/*    └──●──┘            │     │                        │   │
│  │                                  │     │                        │   │
│  │  release/*                       └──●──┘                        │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  TRUNK-BASED:                                                          │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │  main ─────●──●──●──●──●──●──●──●──●──●──●──●──●──────────────▶ │   │
│  │            │     │        │        │                            │   │
│  │  feature/* └──●──┘        └──●──●──┘ (short-lived)             │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  BRANCH POLICIES:                                                       │
│  ────────────────                                                       │
│  ├── Require minimum reviewers                                        │
│  ├── Check for linked work items                                     │
│  ├── Check for comment resolution                                    │
│  ├── Require build validation                                        │
│  ├── Require status checks                                           │
│  └── Automatically include reviewers                                 │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Configure Branch Policies

```bash
# Azure CLI - Set branch policy
az repos policy approver-count create \
    --blocking true \
    --branch main \
    --enabled true \
    --minimum-approver-count 2 \
    --creator-vote-counts false \
    --repository-id {repo-id} \
    --project "MyProject"

# Require build validation
az repos policy build create \
    --blocking true \
    --branch main \
    --build-definition-id {build-id} \
    --display-name "Build Validation" \
    --enabled true \
    --manual-queue-only false \
    --queue-on-source-update-only true \
    --valid-duration 720 \
    --repository-id {repo-id} \
    --project "MyProject"

# Require work item linking
az repos policy work-item-linking create \
    --blocking true \
    --branch main \
    --enabled true \
    --repository-id {repo-id} \
    --project "MyProject"
```

---

## 🔄 Azure Pipelines

### Pipeline Concepts

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE PIPELINES CONCEPTS                              │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  PIPELINE TYPES:                                                        │
│  ───────────────                                                        │
│  YAML Pipelines (Recommended)                                          │
│  ├── Pipeline as code                                                 │
│  ├── Version controlled                                               │
│  ├── Code review for pipeline changes                                 │
│  └── Multi-stage (CI + CD)                                           │
│                                                                         │
│  Classic Pipelines (Legacy)                                            │
│  ├── Visual designer                                                  │
│  ├── Separate Build and Release                                       │
│  └── Good for simple scenarios                                        │
│                                                                         │
│  PIPELINE HIERARCHY:                                                    │
│  ───────────────────                                                    │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │  PIPELINE                                                        │   │
│  │  ├── Stage (e.g., Build, Test, Deploy-Dev, Deploy-Prod)        │   │
│  │  │   ├── Job (runs on an agent)                                │   │
│  │  │   │   ├── Step (task or script)                            │   │
│  │  │   │   ├── Step                                              │   │
│  │  │   │   └── Step                                              │   │
│  │  │   └── Job                                                    │   │
│  │  ├── Stage                                                      │   │
│  │  └── Stage                                                      │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  AGENTS:                                                                │
│  ───────                                                                │
│  Microsoft-hosted                                                      │
│  ├── Pre-configured VMs                                               │
│  ├── Windows, Ubuntu, macOS                                          │
│  ├── Fresh VM each job                                               │
│  └── Limited free minutes                                            │
│                                                                         │
│  Self-hosted                                                           │
│  ├── Your own VMs/containers                                         │
│  ├── Persistent environment                                          │
│  ├── Access to private resources                                     │
│  └── Unlimited minutes                                               │
│                                                                         │
│  TRIGGERS:                                                              │
│  ─────────                                                              │
│  ├── CI: On push to branch                                           │
│  ├── PR: On pull request                                             │
│  ├── Scheduled: Cron expression                                      │
│  ├── Pipeline: After another pipeline                                │
│  └── Manual: Run on demand                                           │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📝 YAML Pipelines

### Basic YAML Pipeline Structure

```yaml
# azure-pipelines.yml

# Trigger on main branch
trigger:
  branches:
    include:
      - main
      - develop
  paths:
    include:
      - src/*
    exclude:
      - docs/*

# PR trigger
pr:
  branches:
    include:
      - main

# Variables
variables:
  - name: buildConfiguration
    value: 'Release'
  - group: 'my-variable-group'  # Reference variable group

# Agent pool
pool:
  vmImage: 'ubuntu-latest'

# Stages
stages:
  - stage: Build
    displayName: 'Build Stage'
    jobs:
      - job: BuildJob
        displayName: 'Build Application'
        steps:
          - task: UseDotNet@2
            inputs:
              version: '8.x'
          
          - script: |
              dotnet build --configuration $(buildConfiguration)
            displayName: 'Build'
          
          - script: |
              dotnet test --configuration $(buildConfiguration)
            displayName: 'Test'
          
          - task: PublishBuildArtifacts@1
            inputs:
              pathToPublish: '$(Build.ArtifactStagingDirectory)'
              artifactName: 'drop'

  - stage: Deploy_Dev
    displayName: 'Deploy to Dev'
    dependsOn: Build
    condition: succeeded()
    jobs:
      - deployment: DeployDev
        displayName: 'Deploy to Development'
        environment: 'dev'
        strategy:
          runOnce:
            deploy:
              steps:
                - script: echo "Deploying to Dev"
```

### Multi-Stage Pipeline with Approvals

```yaml
# azure-pipelines.yml - Multi-environment deployment

trigger:
  - main

variables:
  - template: variables/common.yml

stages:
  # Build Stage
  - stage: Build
    displayName: 'Build'
    jobs:
      - job: Build
        pool:
          vmImage: 'ubuntu-latest'
        steps:
          - template: templates/build-steps.yml
            parameters:
              buildConfiguration: 'Release'

  # Deploy to Dev (automatic)
  - stage: Deploy_Dev
    displayName: 'Deploy to Dev'
    dependsOn: Build
    jobs:
      - deployment: Deploy
        environment: 'data-platform-dev'
        strategy:
          runOnce:
            deploy:
              steps:
                - template: templates/deploy-steps.yml
                  parameters:
                    environment: 'dev'
                    resourceGroup: 'rg-data-dev'

  # Deploy to Staging (automatic after Dev)
  - stage: Deploy_Staging
    displayName: 'Deploy to Staging'
    dependsOn: Deploy_Dev
    jobs:
      - deployment: Deploy
        environment: 'data-platform-staging'
        strategy:
          runOnce:
            deploy:
              steps:
                - template: templates/deploy-steps.yml
                  parameters:
                    environment: 'staging'
                    resourceGroup: 'rg-data-staging'

  # Deploy to Production (requires approval)
  - stage: Deploy_Prod
    displayName: 'Deploy to Production'
    dependsOn: Deploy_Staging
    jobs:
      - deployment: Deploy
        environment: 'data-platform-prod'  # Has approval gate configured
        strategy:
          runOnce:
            deploy:
              steps:
                - template: templates/deploy-steps.yml
                  parameters:
                    environment: 'prod'
                    resourceGroup: 'rg-data-prod'
```

### Template Examples

```yaml
# templates/build-steps.yml
parameters:
  - name: buildConfiguration
    type: string
    default: 'Release'

steps:
  - task: UsePythonVersion@0
    inputs:
      versionSpec: '3.10'
    displayName: 'Use Python 3.10'

  - script: |
      python -m pip install --upgrade pip
      pip install -r requirements.txt
    displayName: 'Install dependencies'

  - script: |
      python -m pytest tests/ --junitxml=test-results.xml
    displayName: 'Run tests'

  - task: PublishTestResults@2
    inputs:
      testResultsFormat: 'JUnit'
      testResultsFiles: 'test-results.xml'
    condition: always()

  - script: |
      pip install build
      python -m build
    displayName: 'Build package'

  - task: PublishPipelineArtifact@1
    inputs:
      targetPath: 'dist/'
      artifact: 'python-package'
```

```yaml
# templates/deploy-steps.yml
parameters:
  - name: environment
    type: string
  - name: resourceGroup
    type: string

steps:
  - task: DownloadPipelineArtifact@2
    inputs:
      artifact: 'python-package'
      path: '$(Pipeline.Workspace)/package'

  - task: AzureCLI@2
    displayName: 'Deploy to Azure'
    inputs:
      azureSubscription: 'azure-service-connection'
      scriptType: 'bash'
      scriptLocation: 'inlineScript'
      inlineScript: |
        echo "Deploying to ${{ parameters.environment }}"
        az group show --name ${{ parameters.resourceGroup }}
        # Add deployment commands here
```

### Variables and Secrets

```yaml
# Variable definitions
variables:
  # Inline variable
  - name: vmImageName
    value: 'ubuntu-latest'
  
  # Variable group (from Library)
  - group: 'data-platform-secrets'
  
  # Template variable file
  - template: variables/${{ parameters.environment }}.yml

# Using variables
steps:
  - script: |
      echo "Image: $(vmImageName)"
      echo "Secret: $(mySecret)"  # From variable group
    displayName: 'Use variables'

  # Reference Key Vault secrets
  - task: AzureKeyVault@2
    inputs:
      azureSubscription: 'azure-connection'
      keyVaultName: 'kv-data-prod'
      secretsFilter: 'storage-connection,sql-password'
      runAsPreJob: true

  - script: |
      echo "Using secret from Key Vault"
      # $(storage-connection) is now available
    displayName: 'Use Key Vault secrets'
```

---

## 🔄 CI/CD Patterns

### CI/CD Flow

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    CI/CD PIPELINE FLOW                                   │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                                                                  │   │
│  │   CODE          BUILD           TEST           DEPLOY           │   │
│  │                                                                  │   │
│  │   ┌─────┐      ┌─────┐       ┌─────┐       ┌─────────────────┐ │   │
│  │   │     │      │     │       │     │       │                 │ │   │
│  │   │ Git │─────▶│Build│──────▶│Test │──────▶│ Dev │ Stg │ Prod│ │   │
│  │   │Push │      │     │       │     │       │     │     │     │ │   │
│  │   │     │      │     │       │     │       │ ──▶ │ ──▶ │     │ │   │
│  │   └─────┘      └─────┘       └─────┘       └─────────────────┘ │   │
│  │                                                                  │   │
│  │   Trigger      Compile       Unit tests    Progressive          │   │
│  │   CI           Package       Integration   deployment           │   │
│  │               Artifact       Code quality  with approvals       │   │
│  │                                                                  │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  DEPLOYMENT STRATEGIES:                                                 │
│  ──────────────────────                                                 │
│                                                                         │
│  Rolling Deployment                                                    │
│  ├── Replace instances gradually                                      │
│  └── Zero downtime                                                    │
│                                                                         │
│  Blue-Green Deployment                                                 │
│  ├── Two identical environments                                       │
│  ├── Switch traffic instantly                                        │
│  └── Easy rollback                                                   │
│                                                                         │
│  Canary Deployment                                                     │
│  ├── Deploy to subset of users                                       │
│  ├── Monitor metrics                                                 │
│  └── Gradually increase traffic                                      │
│                                                                         │
│  Feature Flags                                                         │
│  ├── Deploy code disabled                                            │
│  ├── Enable features progressively                                   │
│  └── A/B testing                                                     │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Environment Configuration

```yaml
# Configure environments in Azure DevOps
# Project Settings > Environments

# Environment with approval
# - data-platform-prod
#   - Approvals: Required (specific users/groups)
#   - Checks: Azure Policy compliance
#   - Exclusive lock: Only one deployment at a time

# Pipeline using environments
stages:
  - stage: Deploy_Prod
    jobs:
      - deployment: DeployProd
        environment: 'data-platform-prod'  # Triggers approval
        strategy:
          runOnce:
            deploy:
              steps:
                - script: echo "Deploying to production"
```

---

## 📦 Azure Artifacts

### Package Management

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE ARTIFACTS                                       │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  AZURE ARTIFACTS = Universal package manager                           │
│                                                                         │
│  SUPPORTED PACKAGE TYPES:                                              │
│  ────────────────────────                                              │
│  ├── NuGet (.NET)                                                     │
│  ├── npm (Node.js)                                                    │
│  ├── Maven (Java)                                                     │
│  ├── Python (pip)                                                     │
│  ├── Universal Packages (any file)                                    │
│  └── Cargo (Rust)                                                     │
│                                                                         │
│  FEEDS:                                                                 │
│  ──────                                                                 │
│  Project-scoped                                                        │
│  ├── Visible to project members                                       │
│  └── Default for new feeds                                            │
│                                                                         │
│  Organization-scoped                                                   │
│  ├── Shared across projects                                           │
│  └── Better for shared libraries                                      │
│                                                                         │
│  UPSTREAM SOURCES:                                                      │
│  ─────────────────                                                      │
│  ├── Cache packages from public registries                            │
│  ├── npmjs.org, nuget.org, pypi.org                                  │
│  └── Improves reliability and performance                             │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Publish Python Package

```yaml
# Publish Python package to Azure Artifacts
steps:
  - task: UsePythonVersion@0
    inputs:
      versionSpec: '3.10'

  - script: |
      pip install build twine
      python -m build
    displayName: 'Build package'

  - task: TwineAuthenticate@1
    inputs:
      artifactFeed: 'my-organization/my-feed'

  - script: |
      python -m twine upload -r my-feed --config-file $(PYPIRC_PATH) dist/*
    displayName: 'Publish to Azure Artifacts'
```

### Consume Packages

```yaml
# pip.conf for Azure Artifacts
# ~/.pip/pip.conf

[global]
index-url = https://pkgs.dev.azure.com/my-org/_packaging/my-feed/pypi/simple/

# In pipeline
steps:
  - task: PipAuthenticate@1
    inputs:
      artifactFeeds: 'my-organization/my-feed'

  - script: |
      pip install my-internal-package
    displayName: 'Install from Azure Artifacts'
```

---

## 📊 Azure Boards

### Work Item Tracking

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE BOARDS                                          │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  AZURE BOARDS = Agile planning and tracking                            │
│                                                                         │
│  WORK ITEM TYPES (Agile process):                                      │
│  ─────────────────────────────────                                      │
│  ├── Epic: Large body of work                                         │
│  ├── Feature: Shippable functionality                                 │
│  ├── User Story: User-focused requirement                             │
│  ├── Task: Work to complete a story                                   │
│  └── Bug: Defect to fix                                               │
│                                                                         │
│  HIERARCHY:                                                             │
│  ──────────                                                             │
│  Epic                                                                  │
│  └── Feature                                                          │
│      └── User Story                                                   │
│          ├── Task                                                     │
│          └── Task                                                     │
│                                                                         │
│  BOARDS:                                                                │
│  ───────                                                                │
│  ├── Kanban board: Visualize flow                                     │
│  ├── Sprint board: Sprint planning                                    │
│  ├── Backlog: Prioritized list                                        │
│  └── Queries: Custom work item queries                                │
│                                                                         │
│  INTEGRATION WITH PIPELINES:                                           │
│  ────────────────────────────                                          │
│  ├── Link commits to work items (#123)                               │
│  ├── Auto-complete work items on merge                               │
│  ├── Deployment status on work items                                 │
│  └── Release notes generation                                         │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔬 Big Data CI/CD

### Data Factory CI/CD

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    DATA FACTORY CI/CD                                    │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ADF CI/CD WORKFLOW:                                                   │
│  ───────────────────                                                   │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐ │
│  │                                                                    │ │
│  │  Development                                                       │ │
│  │  ┌─────────────────┐                                              │ │
│  │  │  ADF Dev        │                                              │ │
│  │  │  (Live mode)    │                                              │ │
│  │  │       │         │                                              │ │
│  │  │       ▼         │                                              │ │
│  │  │  Publish to     │                                              │ │
│  │  │  adf_publish    │                                              │ │
│  │  │  branch         │                                              │ │
│  │  └────────┬────────┘                                              │ │
│  │           │                                                        │ │
│  │           ▼                                                        │ │
│  │  ┌─────────────────┐    ┌─────────────────┐                      │ │
│  │  │  Azure Repos    │───▶│  Azure Pipeline │                      │ │
│  │  │  (ARM templates)│    │  (Deploy)       │                      │ │
│  │  └─────────────────┘    └────────┬────────┘                      │ │
│  │                                  │                                 │ │
│  │           ┌──────────────────────┼──────────────────────┐        │ │
│  │           │                      │                      │        │ │
│  │           ▼                      ▼                      ▼        │ │
│  │  ┌─────────────────┐    ┌─────────────────┐    ┌─────────────┐  │ │
│  │  │  ADF Staging    │    │  ADF Staging    │    │  ADF Prod   │  │ │
│  │  │  (Parameterized)│    │                 │    │             │  │ │
│  │  └─────────────────┘    └─────────────────┘    └─────────────┘  │ │
│  │                                                                    │ │
│  └───────────────────────────────────────────────────────────────────┘ │
│                                                                         │
│  KEY CONCEPTS:                                                          │
│  ├── adf_publish branch: Contains ARM templates                       │
│  ├── Global parameters: Environment-specific values                   │
│  ├── Linked service parameters: Connection strings                    │
│  └── Pre/Post deployment scripts: Stop/start triggers                │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Data Factory Deployment Pipeline

```yaml
# azure-pipelines-adf.yml
trigger:
  branches:
    include:
      - adf_publish

variables:
  - name: subscriptionId
    value: 'your-subscription-id'

stages:
  - stage: Deploy_Dev
    displayName: 'Deploy to Dev'
    jobs:
      - deployment: DeployADF
        environment: 'adf-dev'
        strategy:
          runOnce:
            deploy:
              steps:
                - task: AzureResourceManagerTemplateDeployment@3
                  displayName: 'Deploy ADF ARM Template'
                  inputs:
                    deploymentScope: 'Resource Group'
                    azureResourceManagerConnection: 'azure-connection'
                    subscriptionId: '$(subscriptionId)'
                    action: 'Create Or Update Resource Group'
                    resourceGroupName: 'rg-adf-dev'
                    location: 'West Europe'
                    templateLocation: 'Linked artifact'
                    csmFile: '$(Pipeline.Workspace)/adf-arm-templates/ARMTemplateForFactory.json'
                    csmParametersFile: '$(Pipeline.Workspace)/adf-arm-templates/ARMTemplateParametersForFactory.json'
                    overrideParameters: >
                      -factoryName "adf-myproject-dev"
                      -ls_adls_properties_typeProperties_url "https://adlsdev.dfs.core.windows.net"
                      -ls_keyvault_properties_typeProperties_baseUrl "https://kv-dev.vault.azure.net"
                    deploymentMode: 'Incremental'
```

### Databricks CI/CD

```yaml
# azure-pipelines-databricks.yml
trigger:
  branches:
    include:
      - main
  paths:
    include:
      - databricks/*

variables:
  - group: 'databricks-secrets'

stages:
  - stage: Build
    jobs:
      - job: BuildNotebooks
        pool:
          vmImage: 'ubuntu-latest'
        steps:
          - task: UsePythonVersion@0
            inputs:
              versionSpec: '3.10'

          - script: |
              pip install databricks-cli pytest
            displayName: 'Install dependencies'

          - script: |
              python -m pytest databricks/tests/ -v
            displayName: 'Run unit tests'

          - task: PublishPipelineArtifact@1
            inputs:
              targetPath: 'databricks/notebooks'
              artifact: 'notebooks'

  - stage: Deploy_Dev
    dependsOn: Build
    jobs:
      - deployment: DeployNotebooks
        environment: 'databricks-dev'
        strategy:
          runOnce:
            deploy:
              steps:
                - task: DownloadPipelineArtifact@2
                  inputs:
                    artifact: 'notebooks'
                    path: '$(Pipeline.Workspace)/notebooks'

                - script: |
                    # Configure Databricks CLI
                    echo "[DEFAULT]" > ~/.databrickscfg
                    echo "host = $(DATABRICKS_HOST)" >> ~/.databrickscfg
                    echo "token = $(DATABRICKS_TOKEN)" >> ~/.databrickscfg
                    
                    # Deploy notebooks
                    databricks workspace import_dir \
                      $(Pipeline.Workspace)/notebooks \
                      /Shared/project-notebooks \
                      --overwrite
                  displayName: 'Deploy notebooks to Databricks'
                  env:
                    DATABRICKS_HOST: $(DATABRICKS_HOST)
                    DATABRICKS_TOKEN: $(DATABRICKS_TOKEN)
```

### Synapse CI/CD

```yaml
# azure-pipelines-synapse.yml
trigger:
  branches:
    include:
      - workspace_publish

stages:
  - stage: Deploy_Dev
    jobs:
      - deployment: DeploySynapse
        environment: 'synapse-dev'
        strategy:
          runOnce:
            deploy:
              steps:
                - task: Synapse workspace deployment@2
                  inputs:
                    operation: 'deploy'
                    ArtifactFolder: '$(Pipeline.Workspace)/synapse-artifacts'
                    azureSubscription: 'azure-connection'
                    ResourceGroupName: 'rg-synapse-dev'
                    TargetWorkspaceName: 'synapse-dev'
                    Environment: 'dev'
                    OverrideArmParameters: >
                      -workspaceName "synapse-dev"
                      -ls_adls_properties_typeProperties_url "https://adlsdev.dfs.core.windows.net"
```

### Infrastructure CI/CD (Bicep/ARM)

```yaml
# azure-pipelines-infra.yml
trigger:
  branches:
    include:
      - main
  paths:
    include:
      - infrastructure/*

stages:
  - stage: Validate
    jobs:
      - job: ValidateTemplates
        pool:
          vmImage: 'ubuntu-latest'
        steps:
          - task: AzureCLI@2
            displayName: 'Validate Bicep templates'
            inputs:
              azureSubscription: 'azure-connection'
              scriptType: 'bash'
              scriptLocation: 'inlineScript'
              inlineScript: |
                az bicep build --file infrastructure/main.bicep
                az deployment sub validate \
                  --location westeurope \
                  --template-file infrastructure/main.bicep \
                  --parameters infrastructure/parameters/dev.json

  - stage: Deploy_Dev
    dependsOn: Validate
    jobs:
      - deployment: DeployInfra
        environment: 'infrastructure-dev'
        strategy:
          runOnce:
            deploy:
              steps:
                - task: AzureCLI@2
                  displayName: 'Deploy Bicep templates'
                  inputs:
                    azureSubscription: 'azure-connection'
                    scriptType: 'bash'
                    scriptLocation: 'inlineScript'
                    inlineScript: |
                      az deployment sub create \
                        --location westeurope \
                        --template-file infrastructure/main.bicep \
                        --parameters infrastructure/parameters/dev.json
```

---

## 🔒 Security & Governance

### Security Best Practices

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE DEVOPS SECURITY                                 │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  SERVICE CONNECTIONS:                                                   │
│  ────────────────────                                                   │
│  ├── Use Workload Identity Federation (OIDC) - no secrets!           │
│  ├── Or Service Principal with managed certificates                   │
│  ├── Scope to specific resource groups                                │
│  └── Regular access reviews                                           │
│                                                                         │
│  VARIABLE GROUPS & SECRETS:                                            │
│  ──────────────────────────                                            │
│  ├── Link to Azure Key Vault                                          │
│  ├── Never store secrets in YAML files                               │
│  ├── Use secret variables (masked in logs)                           │
│  └── Limit access to variable groups                                  │
│                                                                         │
│  PIPELINE SECURITY:                                                     │
│  ──────────────────                                                     │
│  ├── Require PR review for pipeline changes                          │
│  ├── Use environments with approvals                                  │
│  ├── Limit who can run pipelines                                     │
│  └── Enable pipeline decorators for security scanning                │
│                                                                         │
│  BRANCH POLICIES:                                                       │
│  ────────────────                                                       │
│  ├── Require minimum reviewers                                        │
│  ├── Require build validation                                        │
│  ├── Require linked work items                                       │
│  └── No direct pushes to main                                        │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Workload Identity Federation

```yaml
# Service connection using Workload Identity (recommended)
# No secrets needed - uses OIDC

# In pipeline - automatically authenticated
- task: AzureCLI@2
  inputs:
    azureSubscription: 'my-workload-identity-connection'
    scriptType: 'bash'
    scriptLocation: 'inlineScript'
    inlineScript: |
      # Already authenticated via OIDC
      az account show
      az storage account list
```

---

## ✅ Bonnes Pratiques

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AZURE DEVOPS BEST PRACTICES                           │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  PIPELINES                                                              │
│  ─────────                                                              │
│  ✅ Use YAML pipelines (version controlled)                           │
│  ✅ Use templates for reusability                                      │
│  ✅ Use environments with approvals                                    │
│  ✅ Use variable groups for secrets                                    │
│  ✅ Link Key Vault for sensitive values                               │
│  ❌ Don't hardcode secrets in YAML                                    │
│  ❌ Don't use Classic pipelines for new projects                      │
│                                                                         │
│  REPOS                                                                  │
│  ─────                                                                  │
│  ✅ Enable branch policies on main                                     │
│  ✅ Require PR reviews                                                 │
│  ✅ Require build validation                                           │
│  ✅ Link commits to work items                                         │
│  ✅ Use trunk-based development or GitFlow                            │
│                                                                         │
│  SECURITY                                                               │
│  ────────                                                               │
│  ✅ Use Workload Identity Federation                                   │
│  ✅ Scope service connections narrowly                                 │
│  ✅ Regular access reviews                                             │
│  ✅ Enable audit logging                                               │
│                                                                         │
│  ORGANIZATION                                                           │
│  ────────────                                                           │
│  ✅ Standardize pipeline templates                                     │
│  ✅ Document pipeline patterns                                         │
│  ✅ Use consistent naming conventions                                  │
│  ✅ Create shared variable groups                                      │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 📝 Checklist Entretien

```
┌─────────────────────────────────────────────────────────────────────────┐
│                 CHECKLIST ENTRETIEN AZURE DEVOPS                         │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  CONCEPTS:                                                               │
│  □ Azure DevOps services ?                                              │
│    → Repos, Pipelines, Boards, Artifacts, Test Plans                  │
│  □ YAML vs Classic pipelines ?                                          │
│    → YAML=code/versioned, Classic=visual/legacy                       │
│                                                                          │
│  PIPELINES:                                                              │
│  □ Pipeline hierarchy ?                                                 │
│    → Pipeline > Stage > Job > Step                                    │
│  □ Triggers types ?                                                     │
│    → CI (push), PR, Scheduled, Pipeline, Manual                       │
│  □ Agents ?                                                             │
│    → Microsoft-hosted (fresh VM), Self-hosted (your VMs)             │
│  □ Environments ?                                                       │
│    → Deployment targets with approvals and checks                     │
│                                                                          │
│  CI/CD:                                                                  │
│  □ Deployment strategies ?                                              │
│    → Rolling, Blue-Green, Canary, Feature Flags                       │
│  □ Comment gérer les secrets ?                                          │
│    → Variable groups, Key Vault integration, secret variables         │
│  □ Service connections ?                                                │
│    → Workload Identity (OIDC) ou Service Principal                   │
│                                                                          │
│  BIG DATA:                                                               │
│  □ Data Factory CI/CD ?                                                 │
│    → adf_publish branch, ARM templates, parameterization             │
│  □ Databricks CI/CD ?                                                   │
│    → Notebooks deployment, dbx/databricks-cli                        │
│  □ Infrastructure CI/CD ?                                               │
│    → Bicep/ARM templates, validate then deploy                       │
│                                                                          │
│  SECURITY:                                                               │
│  □ Branch policies ?                                                    │
│    → Reviewers, build validation, work item linking                  │
│  □ Pipeline security ?                                                  │
│    → Environments, approvals, scoped service connections             │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Ressources

| Ressource | Lien |
|-----------|------|
| Azure DevOps Documentation | [docs.microsoft.com/azure/devops](https://docs.microsoft.com/azure/devops/) |
| YAML Schema | [docs.microsoft.com/azure/devops/pipelines/yaml-schema](https://docs.microsoft.com/azure/devops/pipelines/yaml-schema/) |
| ADF CI/CD | [docs.microsoft.com/azure/data-factory/continuous-integration-delivery](https://docs.microsoft.com/azure/data-factory/continuous-integration-delivery) |
| Pricing | [azure.microsoft.com/pricing/details/devops](https://azure.microsoft.com/pricing/details/devops/) |

---

<div align="center">

**Azure DevOps = Repos + Pipelines + Artifacts + Boards = Complete DevOps 🚀**

</div>