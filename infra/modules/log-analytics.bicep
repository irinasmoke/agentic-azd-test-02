targetScope = 'resourceGroup'

@description('Base name for the Log Analytics Workspace')
param name string
@description('Location for the Log Analytics Workspace')
param location string = resourceGroup().location
@description('Tags to apply to the Log Analytics Workspace')
param tags object = {}

// Generate unique suffix for resource names
var resourceSuffix = take(uniqueString(subscription().id, resourceGroup().name, name), 6)
var workspaceName = '${name}-${resourceSuffix}'

resource workspace 'Microsoft.OperationalInsights/workspaces@2022-10-01' = {
  name: workspaceName
  location: location
  tags: union(tags, {
    'azd-service-name': name
  })
  properties: {
    retentionInDays: 30
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

output workspaceId string = workspace.id
