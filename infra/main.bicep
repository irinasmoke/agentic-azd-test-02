targetScope = 'subscription'

@description('Name of the environment')
param environmentName string
@description('Location for all resources')
param location string
@description('Tags to apply to all resources')
param tags object = {}

// Generate unique suffix for resource names
var resourceSuffix = take(uniqueString(subscription().id, environmentName, location), 6)
var resourceGroupName = 'rg-${environmentName}-${resourceSuffix}'

// Create the resource group
resource resourceGroup 'Microsoft.Resources/resourceGroups@2021-04-01' = {
  name: resourceGroupName
  location: location
  tags: union(tags, {
    'azd-env-name': environmentName
  })
}

// Deploy Container Registry
module acr 'modules/acr.bicep' = {
  name: 'acr'
  scope: resourceGroup
  params: {
    name: 'acr'
    location: location
    tags: tags
  }
}

// Deploy Log Analytics Workspace
module logAnalytics 'modules/log-analytics.bicep' = {
  name: 'log-analytics'
  scope: resourceGroup
  params: {
    name: 'loganalytics'
    location: location
    tags: tags
  }
}

// Deploy Container Apps Environment
module containerEnv 'modules/container-env.bicep' = {
  name: 'container-env'
  scope: resourceGroup
  params: {
    name: 'cae'
    location: location
    tags: tags
    logAnalyticsWorkspaceId: logAnalytics.outputs.workspaceId
  }
}

// Deploy Container App (FastAPI)
module containerApp 'modules/container-app.bicep' = {
  name: 'container-app'
  scope: resourceGroup
  params: {
    name: 'fastapi'
    location: location
    tags: tags
    containerEnvId: containerEnv.outputs.environmentId
    acrLoginServer: acr.outputs.loginServer
  }
}
