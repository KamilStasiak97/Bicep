#!/usr/bin/env pwsh

param(
    [Parameter(Mandatory=$true)]
    [string]$Environment,
    
    [Parameter(Mandatory=$false)]
    [string]$Location = "West Europe",
    
    [Parameter(Mandatory=$false)]
    [string]$ProjectName = "bicep-demo"
)

# Validate environment
if ($Environment -notin @("dev", "test", "prod")) {
    Write-Error "Environment must be one of: dev, test, prod"
    exit 1
}

# Set variables
$ResourceGroupName = "rg-$ProjectName-$Environment"
$DeploymentName = "deployment-$ProjectName-$Environment-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
$ParametersFile = "parameters.$Environment.json"

# Check if Azure CLI is installed
if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
    Write-Error "Azure CLI is not installed. Please install it from https://docs.microsoft.com/en-us/cli/azure/install-azure-cli"
    exit 1
}

# Check if Bicep CLI is installed
if (-not (Get-Command bicep -ErrorAction SilentlyContinue)) {
    Write-Error "Bicep CLI is not installed. Please install it from https://docs.microsoft.com/en-us/azure/azure-resource-manager/bicep/install"
    exit 1
}

# Login to Azure
Write-Host "Logging in to Azure..." -ForegroundColor Green
az login

# Set subscription (optional - uncomment and modify if needed)
# az account set --subscription "your-subscription-id"

# Create resource group if it doesn't exist
Write-Host "Creating resource group: $ResourceGroupName" -ForegroundColor Green
az group create --name $ResourceGroupName --location $Location

# Validate the Bicep template
Write-Host "Validating Bicep template..." -ForegroundColor Green
az deployment group validate `
    --resource-group $ResourceGroupName `
    --template-file main.bicep `
    --parameters $ParametersFile `
    --parameters location=$Location projectName=$ProjectName

if ($LASTEXITCODE -ne 0) {
    Write-Error "Bicep template validation failed"
    exit 1
}

# Deploy the infrastructure
Write-Host "Deploying infrastructure..." -ForegroundColor Green
az deployment group create `
    --resource-group $ResourceGroupName `
    --name $DeploymentName `
    --template-file main.bicep `
    --parameters $ParametersFile `
    --parameters location=$Location projectName=$ProjectName `
    --verbose

if ($LASTEXITCODE -eq 0) {
    Write-Host "Deployment completed successfully!" -ForegroundColor Green
    
    # Get deployment outputs
    Write-Host "`nDeployment outputs:" -ForegroundColor Yellow
    az deployment group show `
        --resource-group $ResourceGroupName `
        --name $DeploymentName `
        --query properties.outputs
} else {
    Write-Error "Deployment failed"
    exit 1
} 