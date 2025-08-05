# Bicep Demo Project 🚀

A demonstration project showcasing the basics and advanced features of the Bicep language for deploying Azure infrastructure.

## 📋 What is Bicep?

Bicep is a declarative language for deploying Azure resources that compiles to ARM (Azure Resource Manager) templates. It offers:

- **Type safety** - type checking at compile time
- **IntelliSense** - autocompletion in VS Code
- **Modularity** - ability to split code into modules
- **Version control** - full change history in git
- **Infrastructure as Code** - managing infrastructure as code

## 🏗️ Project Architecture

This project deploys a complete Azure infrastructure containing:

### Network Resources
- **Virtual Network** with subnets
- **Network Security Group** with security rules
- Dedicated subnet for App Service

### Compute Resources
- **App Service Plan** (Basic B1)
- **Web App** with configuration
- **Storage Account** with secure settings

### Security Resources
- **Key Vault** for storing secrets
- **Log Analytics Workspace** for monitoring

### Database
- **SQL Server** with database
- Firewall rules for Azure Services

## 📁 Project Structure

```
├── main.bicep                 # Main Bicep file
├── modules/
│   └── database.bicep         # Database module
├── parameters.dev.json        # Parameters for dev environment
├── parameters.prod.json       # Parameters for prod environment
├── deploy.ps1                 # Deployment script
├── cleanup.ps1               # Resource cleanup script
└── README.md                 # This documentation
```

## 🛠️ Requirements

### Tools
- [Azure CLI](https://docs.microsoft.com/en-us/cli/azure/install-azure-cli)
- [Bicep CLI](https://docs.microsoft.com/en-us/azure/azure-resource-manager/bicep/install)
- [PowerShell](https://docs.microsoft.com/en-us/powershell/scripting/install/installing-powershell)

### Azure Permissions
- Azure subscription with permissions to create resources
- Permissions to create Resource Groups

## 🚀 Quick Start

### 1. Install Tools

```bash
# Install Azure CLI
# macOS
brew install azure-cli

# Install Bicep
az bicep install
```

### 2. Login to Azure

```bash
az login
```

### 3. Deploy Infrastructure

```powershell
# Deploy development environment
./deploy.ps1 -Environment dev

# Deploy production environment
./deploy.ps1 -Environment prod
```

### 4. Clean Up Resources (optional)

```powershell
# Remove development environment
./cleanup.ps1 -Environment dev
```

## 📚 Key Bicep Concepts

### 1. Parameters
```bicep
@description('Resource group name')
param resourceGroupName string

@description('Resource location')
param location string = resourceGroup().location
```

### 2. Variables
```bicep
var resourcePrefix = '${projectName}-${environment}'
var tags = {
  Environment: environment
  Project: projectName
  ManagedBy: 'Bicep'
}
```

### 3. Resources
```bicep
resource storageAccount 'Microsoft.Storage/storageAccounts@2023-01-01' = {
  name: '${resourcePrefix}-st'
  location: location
  tags: tags
  sku: {
    name: 'Standard_LRS'
  }
  // ... more properties
}
```

### 4. Modules
```bicep
module database 'modules/database.bicep' = {
  name: 'database-deployment'
  params: {
    serverName: '${resourcePrefix}-sql'
    location: location
    // ... more parameters
  }
}
```

### 5. Outputs
```bicep
output storageAccountName string = storageAccount.name
output webAppName string = webApp.name
```

## 🔧 Environment Configuration

### Development Environment (dev)
- App Service Plan: Basic B1
- SQL Database: Basic
- Storage Account: Standard LRS
- Log Analytics: PerGB2018

### Production Environment (prod)
- App Service Plan: Standard S1
- SQL Database: Standard S0
- Storage Account: Standard GRS
- Log Analytics: PerGB2018

## 🛡️ Security

The project implements the following security practices:

- **HTTPS only** for Storage Account
- **TLS 1.2** as minimum
- **RBAC** for Key Vault
- **Network Security Groups** with restricted access
- **Soft delete** for Key Vault
- **Private endpoints** (can be added)

## 📊 Monitoring

- **Log Analytics Workspace** for log collection
- **Application Insights** (can be added)
- **Azure Monitor** for metrics

## 🔄 CI/CD Integration

You can integrate this project with:

- **Azure DevOps Pipelines**
- **GitHub Actions**
- **Azure CLI in CI/CD**

GitHub Actions example:

```yaml
name: Deploy to Azure
on:
  push:
    branches: [ main ]
jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v2
    - uses: azure/login@v1
      with:
        creds: ${{ secrets.AZURE_CREDENTIALS }}
    - name: Deploy Bicep
      run: |
        az deployment group create \
          --resource-group rg-bicep-demo-prod \
          --template-file main.bicep \
          --parameters parameters.prod.json
```


## 📖 Useful Links

- [Bicep Documentation](https://docs.microsoft.com/en-us/azure/azure-resource-manager/bicep/)
- [Bicep Playground](https://aka.ms/bicepdemo)
- [Azure Quickstart Templates](https://github.com/Azure/azure-quickstart-templates)
- [Bicep Examples](https://github.com/Azure/bicep/tree/main/docs/examples)
