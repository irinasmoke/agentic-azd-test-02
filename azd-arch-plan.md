# AZD Application Discovery Report

## File System Inventory

```
CHANGELOG.md
CONTRIBUTING.md
LICENSE
README.md
azd-agent-2025-09-02.log
diagram.png
src/
  ├── app.py
  └── requirements.txt
```

## Component Classification

| Type           | Technology | Location         | Purpose                                 |
|----------------|------------|------------------|-----------------------------------------|
| API Service    | FastAPI    | src/app.py       | Web API endpoint, returns Python version |
| Web Server     | Uvicorn    | src/app.py       | ASGI server for FastAPI app              |
| Dependency Mgmt| pip        | src/requirements.txt | Python dependencies for app          |

## Dependency Map

- **Internal:**
  - app.py imports FastAPI, Uvicorn, sys
  - requirements.txt lists gunicorn, uvicorn, fastapi
- **External:**
  - No direct Azure SDKs or cloud dependencies detected
  - No database, messaging, or external API calls found

## Communication Patterns

- Synchronous HTTP GET endpoint at `/`
- No asynchronous messaging, database, or file system access detected

## External Dependencies & Environment Variables

- No external services or required environment variables detected

---
_Discovery report generated for AZD migration. Ready for architecture planning phase._

---

# Azure Architecture Planning

## Azure Service Mapping Table

| Component      | Current Tech | Azure Service         | Rationale                                                                 |
|----------------|-------------|----------------------|--------------------------------------------------------------------------|
| API Service    | FastAPI     | Azure Container Apps | Best fit for containerized Python APIs, auto-scaling, managed environment |
| Web Server     | Uvicorn     | Azure Container Apps | Bundled with API, runs in same container                                 |
| Dependency Mgmt| pip         | Azure Container Registry | Store and version container images for deployment                    |

## Hosting Strategy Summary
- Deploy FastAPI app (with Uvicorn) as a single container to Azure Container Apps.
- Use Azure Container Registry to store built container images.
- No database, messaging, or external dependencies required.
- No Key Vault needed (no secrets detected).
- Resource group will contain Container Apps environment and Container Registry.
- Networking: Public HTTP endpoint exposed via Container Apps ingress.

## Containerization Plan
- Build a Docker image for the FastAPI/Uvicorn service.
- Push image to Azure Container Registry.
- Deploy image to Azure Container Apps.

## Infrastructure Architecture Design
- Single resource group for all resources.
- Azure Container Apps environment for hosting the API.
- Azure Container Registry for storing container images.
- Log Analytics workspace for monitoring.
- No VNet or private networking required for this simple public API.

## Integration Patterns
- Direct HTTP access to API endpoint.
- No integration with other Azure services at this stage.

## Infrastructure as Code File Checklist

Based on the selected Azure services, the following Bicep files need to be generated:

### Core Files (Always Required)
- [ ] ./infra/main.bicep - Primary deployment template
- [ ] ./infra/main.parameters.json - Parameter defaults
- [ ] ./infra/modules/monitoring.bicep - Observability stack

### Service-Specific Modules
- [ ] ./infra/modules/container-apps.bicep - For FastAPI API hosting
- [ ] ./infra/modules/container-registry.bicep - For container image storage

Total files to generate: 5

## Docker File Generation Checklist

Based on the containerization strategy, the following Docker files need to be generated:

### Service Dockerfiles
- [ ] ./src/Dockerfile - For FastAPI/Uvicorn API service (Container Apps)
- [ ] ./src/.dockerignore - Exclude unnecessary files from API container

Total Docker files to generate: 2

---
_Architecture planning complete. Ready for infrastructure generation phase._
---

# AZD Configuration File Generation

- **azure.yaml generated in project root**
- Service configuration:
  - Name: api
  - Project path: ./src
  - Language: python
  - Host: containerapp
  - Dockerfile path: ../Dockerfile (relative to ./src)
- azure.yaml validated against AZD schema: ✅

_See azure.yaml in the project root for full configuration details._
