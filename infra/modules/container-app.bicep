targetScope = 'resourceGroup'

@description('Base name for the Container App')
param name string
@description('Location for the Container App')
param location string = resourceGroup().location
@description('Tags to apply to the Container App')
param tags object = {}
@description('Resource ID of the Container Apps Environment')
param containerEnvId string
@description('Login server URL of the Azure Container Registry')
param acrLoginServer string

// Generate unique suffix for resource names
var resourceSuffix = take(uniqueString(subscription().id, resourceGroup().name, name), 6)
var appName = '${name}-${resourceSuffix}'

resource containerApp 'Microsoft.App/containerApps@2023-05-01' = {
  name: appName
  location: location
  tags: union(tags, {
    'azd-service-name': name
  })
  properties: {
    managedEnvironmentId: containerEnvId
    configuration: {
      ingress: {
        external: true
        targetPort: 8000
        transport: 'auto'
      }
      registries: [
        {
          server: acrLoginServer
        }
      ]
    }
    template: {
      containers: [
        {
          name: name
          image: '${acrLoginServer}/${name}:latest'
          resources: {
            cpu: json('0.25')
            memory: '0.5Gi'
          }
        }
      ]
      scale: {
        minReplicas: 1
        maxReplicas: 3
      }
    }
  }
}
