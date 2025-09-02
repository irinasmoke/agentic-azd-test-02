targetScope = 'resourceGroup'

@description('Base name for the Azure Container Registry')
param name string
@description('Location for the Azure Container Registry')
param location string = resourceGroup().location
@description('Tags to apply to the Azure Container Registry')
param tags object = {}

// Generate unique suffix for resource names
var resourceSuffix = take(uniqueString(subscription().id, resourceGroup().name, name), 6)
var acrName = '${name}${resourceSuffix}'

resource acr 'Microsoft.ContainerRegistry/registries@2023-01-01-preview' = {
  name: acrName
  location: location
  sku: {
    name: 'Basic'
  }
  tags: union(tags, {
    'azd-service-name': name
  })
  properties: {
    adminUserEnabled: false
    publicNetworkAccess: 'Enabled'
    policies: {
      quarantinePolicy: {
        status: 'disabled'
      }
      trustPolicy: {
        type: 'Notary'
        status: 'disabled'
      }
    }
  }
}

output loginServer string = acr.properties.loginServer
