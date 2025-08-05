# Bicep Usage Examples 🎯

## Basic Commands

### 1. Template Validation
```bash
# Validate Bicep file
bicep build main.bicep

# Validate with Azure
az deployment group validate \
  --resource-group rg-bicep-demo-dev \
  --template-file main.bicep \
  --parameters parameters.dev.json
```

### 2. Compile to ARM
```bash
# Compile Bicep to JSON
bicep build main.bicep --outfile main.json

# Compile with parameters
bicep build main.bicep --outfile main.json --parameters parameters.dev.json
```

### 3. Deployment
```bash
# Deploy with parameter file
az deployment group create \
  --resource-group rg-bicep-demo-dev \
  --template-file main.bicep \
  --parameters parameters.dev.json

# Deploy with inline parameters
az deployment group create \
  --resource-group rg-bicep-demo-dev \
  --template-file main.bicep \
  --parameters environment=dev location="West Europe"
```

## Advanced Features

### 1. Loops and Conditions
```bicep
// Loop for multiple resources
resource storageAccounts 'Microsoft.Storage/storageAccounts@2023-01-01' = [for (name, i) in ['data', 'logs', 'backup']: {
  name: '${resourcePrefix}${name}${i}'
  location: location
  sku: {
    name: 'Standard_LRS'
  }
  kind: 'StorageV2'
}]

// Conditional resource creation
resource monitoring 'Microsoft.Insights/components@2020-02-02' = if (environment == 'prod') {
  name: '${resourcePrefix}-appinsights'
  location: location
  kind: 'web'
  properties: {
    Application_Type: 'web'
  }
}
```

### 2. Functions and Expressions
```bicep
// Using functions
var uniqueName = uniqueString(resourceGroup().id, 'storage')
var concatName = concat(projectName, '-', environment)

// Conditional expressions
var skuName = environment == 'prod' ? 'Standard_GRS' : 'Standard_LRS'
var appServicePlanSku = environment == 'prod' ? 'S1' : 'B1'
```

### 3. Resource References
```bicep
// Reference to another resource
resource webApp 'Microsoft.Web/sites@2023-01-01' = {
  name: '${resourcePrefix}-webapp'
  location: location
  properties: {
    serverFarmId: appServicePlan.id  // Reference to App Service Plan
    siteConfig: {
      appSettings: [
        {
          name: 'StorageConnectionString'
          value: storageAccount.properties.primaryEndpoints.blob
        }
      ]
    }
  }
}
```

## Modules

### 1. Creating a Module
```bicep
// modules/network.bicep
param vnetName string
param location string
param addressPrefix string = '10.0.0.0/16'

resource vnet 'Microsoft.Network/virtualNetworks@2023-09-01' = {
  name: vnetName
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: [addressPrefix]
    }
    subnets: [
      {
        name: 'default'
        properties: {
          addressPrefix: '10.0.1.0/24'
        }
      }
    ]
  }
}

output vnetId string = vnet.id
output vnetName string = vnet.name
```

### 2. Using a Module
```bicep
// main.bicep
module network 'modules/network.bicep' = {
  name: 'network-deployment'
  params: {
    vnetName: '${resourcePrefix}-vnet'
    location: location
    addressPrefix: '10.0.0.0/16'
  }
}

// Using module outputs
resource subnet 'Microsoft.Network/virtualNetworks/subnets@2023-09-01' = {
  parent: network.outputs.vnetName
  name: 'app-service'
  properties: {
    addressPrefix: '10.0.2.0/24'
  }
}
```

## Parameters and Variables

### 1. Different Parameter Types
```bicep
// Parameters with validation
@description('Project name')
@minLength(3)
@maxLength(50)
param projectName string

// Parameters with allowed values
@description('Environment')
@allowed(['dev', 'test', 'prod'])
param environment string

// Secure parameters (for passwords)
@description('Administrator password')
@secure()
param adminPassword string

// Parameters with default values
@description('Location')
param location string = resourceGroup().location

// Object parameters
@description('Tags')
param tags object = {
  Environment: 'dev'
  Project: 'demo'
}
```

### 2. Variables and Expressions
```bicep
// Basic variables
var resourcePrefix = '${projectName}-${environment}'
var timestamp = utcNow('yyyyMMdd-HHmmss')

// Objects with tags
var commonTags = {
  Environment: environment
  Project: projectName
  ManagedBy: 'Bicep'
  DeployedAt: timestamp
}

// Conditional expressions
var skuConfig = {
  dev: {
    appServicePlan: 'B1'
    storageAccount: 'Standard_LRS'
    sqlDatabase: 'Basic'
  }
  prod: {
    appServicePlan: 'S1'
    storageAccount: 'Standard_GRS'
    sqlDatabase: 'S0'
  }
}
```

## Debugging and Testing

### 1. Deployment Simulation
```bash
# What-if analysis
az deployment group what-if \
  --resource-group rg-bicep-demo-dev \
  --template-file main.bicep \
  --parameters parameters.dev.json
```

### 2. Template Export
```bash
# Export existing resource group
az group export --name rg-bicep-demo-dev > exported-template.json
```

### 3. Syntax Checking
```bash
# Check Bicep syntax
bicep build main.bicep --no-restore

# Linting
bicep lint main.bicep
```

## Best Practices

### 1. Code Organization
```bicep
// 1. Parameters at the top
param projectName string
param environment string

// 2. Variables
var resourcePrefix = '${projectName}-${environment}'

// 3. Resources in logical order
// - Network resources first
// - Storage resources
// - Compute resources
// - Security resources

// 4. Outputs at the end
output webAppUrl string = webApp.properties.defaultHostName
```

### 2. Naming Conventions
```bicep
// Use prefixes for easy identification
var naming = {
  vnet: '${resourcePrefix}-vnet'
  storage: '${resourcePrefix}st${uniqueString(resourceGroup().id)}'
  webapp: '${resourcePrefix}-webapp'
  keyvault: '${resourcePrefix}-kv'
}
```

### 3. Tagging Strategy
```bicep
// Consistent tagging for all resources
var tags = {
  Environment: environment
  Project: projectName
  ManagedBy: 'Bicep'
  Owner: 'DevOps Team'
  CostCenter: 'IT-001'
}
```

## CI/CD Integration

### GitHub Actions
```yaml
name: Deploy Bicep
on:
  push:
    branches: [ main ]
jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v2
    
    - name: Azure Login
      uses: azure/login@v1
      with:
        creds: ${{ secrets.AZURE_CREDENTIALS }}
    
    - name: Deploy to Dev
      run: |
        az deployment group create \
          --resource-group rg-bicep-demo-dev \
          --template-file main.bicep \
          --parameters parameters.dev.json
```

### Azure DevOps
```yaml
trigger:
- main

pool:
  vmImage: 'ubuntu-latest'

steps:
- task: AzureCLI@2
  inputs:
    azureSubscription: 'Azure Subscription'
    scriptType: 'bash'
    scriptLocation: 'inlineScript'
    inlineScript: |
      az deployment group create \
        --resource-group rg-bicep-demo-prod \
        --template-file main.bicep \
        --parameters parameters.prod.json
```

## Troubleshooting

### 1. Compilation Errors
```bash
# Check syntax
bicep build main.bicep --verbose

# Check API versions
bicep restore
```

### 2. Deployment Errors
```bash
# Check deployment logs
az deployment group show \
  --resource-group rg-bicep-demo-dev \
  --name deployment-name

# Check resource status
az resource list --resource-group rg-bicep-demo-dev --output table
```

### 3. Permission Issues
```bash
# Check permissions
az role assignment list --assignee your-email@domain.com

# Check resource group permissions
az role assignment list --resource-group rg-bicep-demo-dev
``` 