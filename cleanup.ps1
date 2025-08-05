#!/usr/bin/env pwsh

param(
    [Parameter(Mandatory=$true)]
    [string]$Environment,
    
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

# Check if Azure CLI is installed
if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
    Write-Error "Azure CLI is not installed. Please install it from https://docs.microsoft.com/en-us/cli/azure/install-azure-cli"
    exit 1
}

# Login to Azure
Write-Host "Logging in to Azure..." -ForegroundColor Green
az login

# Confirm deletion
Write-Host "This will delete the resource group: $ResourceGroupName" -ForegroundColor Red
Write-Host "This action cannot be undone!" -ForegroundColor Red
$confirmation = Read-Host "Are you sure you want to continue? (y/N)"

if ($confirmation -ne "y" -and $confirmation -ne "Y") {
    Write-Host "Operation cancelled." -ForegroundColor Yellow
    exit 0
}

# Delete the resource group
Write-Host "Deleting resource group: $ResourceGroupName" -ForegroundColor Green
az group delete --name $ResourceGroupName --yes --verbose

if ($LASTEXITCODE -eq 0) {
    Write-Host "Resource group deleted successfully!" -ForegroundColor Green
} else {
    Write-Error "Failed to delete resource group"
    exit 1
} 