targetScope = 'resourceGroup'

@description('Base name for the Container Apps Environment')
param name string
@description('Location for the Container Apps Environment')
param location string = resourceGroup().location
@description('Tags to apply to the Container Apps Environment')
param tags object = {}
@description('Resource ID of the Log Analytics Workspace')
param logAnalyticsWorkspaceId string

// Generate unique suffix for resource names
var resourceSuffix = take(uniqueString(subscription().id, resourceGroup().name, name), 6)
var envName = '${name}-${resourceSuffix}'

resource containerEnv 'Microsoft.App/managedEnvironments@2023-05-01' = {
  name: envName
  location: location
  tags: union(tags, {
    'azd-service-name': name
  })
  properties: {
    appLogsConfiguration: {
      logAnalyticsConfiguration: {
        customerId: reference(logAnalyticsWorkspaceId, '2022-10-01').customerId
        sharedKey: listKeys(logAnalyticsWorkspaceId, '2022-10-01').primarySharedKey
      }
    }
  }
}

output environmentId string = containerEnv.id
