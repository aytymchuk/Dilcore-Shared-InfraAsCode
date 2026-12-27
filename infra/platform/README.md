# Platform Infrastructure

This directory contains the Terraform configuration for the platform-specific infrastructure, primarily focusing on the API Container App and its supporting storage.

## Resources Created

The following resources are provisioned by this module:

- **Resource Group**: A dedicated resource group for platform components.
- **Container App (API)**: The main API application running in the Container App Environment.
- **Container App (Web SPA BFF)**: Serves the React SPA and its backend for frontend. See [Web SPA BFF](#web-spa-bff).
- **Storage Account**: Used for grain storage and other data persistence needs.
- **Role Assignments**:
  - Grants the Container App access to read from App Configuration.
  - Grants the Container App "Storage Blob Data Contributor" access to the Storage Account.
- **App Configuration Keys**: Stores storage connection strings and API base URL in the shared App Configuration.

## Dependencies

This module relies on resources created in the `shared` module:
- **Container App Environment**: To host the Container App.
- **App Configuration**: To store and retrieve settings.

## Resource Visualization

```mermaid
graph TD
    subgraph Azure["Azure Cloud"]
        subgraph Shared["Shared Infrastructure (External)"]
            CAE["Container App Environment"]
            AppConfig["App Configuration"]
        end

        subgraph PlatformRG["Platform Resource Group"]
            ContainerApp["Container App (API)"]
            Storage["Storage Account"]
        end
    end

    ContainerApp -->|Hosted In| CAE
    ContainerApp -->|Reads Config| AppConfig
    ContainerApp -->|Read/Write| Storage
    Storage -.->|Connection String stored in| AppConfig
    ContainerApp -.->|Base URL stored in| AppConfig
```

## Web SPA BFF

The React app (`WebApp.Spa`) and its backend for frontend (`WebApp.Bff`) from [Dilcore-Platform](https://github.com/aytymchuk/Dilcore-Platform) ship as one image. `src/Web/WebApp.Bff/Dockerfile` puts the built SPA into the BFF, which serves both from the same address on port `8080` and reports health on `/health`.

It runs as the `web-spa-bff` Container App (`dev-web-spa-bff`, `qa-web-spa-bff`). It uses the same platform resource group and the same shared Container App Environment as the existing apps. The Blazor `web-app` is left unchanged.

### Deploying

1. Apply this module for the environment. A push to `main` under `infra/platform/**` does this. The first revision runs a placeholder image and does not become healthy until step 3. The apply writes the keys in [App Configuration keys the application workflow reads](#app-configuration-keys-the-application-workflow-reads).
2. No new configuration deployment is required for the current BFF. Shared configuration is already published for Development and QA. See [Configuration deployment](#configuration-deployment).
3. Run the [Web SPA BFF Deployment](../../.github/workflows/app-web-spa-bff-deploy.yml) workflow. `platform_ref` selects the Dilcore-Platform branch, tag or commit (default `main`). It builds the image once, pushes it to `ghcr.io/aytymchuk/dilcore-web-spa-bff:sha-<commit>`, then deploys it to Development and then QA.

A push to Dilcore-Platform does not start this workflow. On a pull request that changes it, the workflow only builds the image.

### Preconfigured settings

#### Must exist before the first deployment

| Item | Notes |
|------|-------|
| Shared infrastructure for the environment | Provides the Container App Environment, App Configuration and Application Insights |
| `SHARED_CONTAINER_APP_ENV_ID`, `SHARED_APP_CONFIGURATION_ENDPOINT`, `SHARED_APP_CONFIGURATION_ID` | App Configuration keys, labelled with the environment, that this module reads |
| Terraform state storage account | The backend used by every module |
| GitHub environments `Development` and `QA` in this repository | Hold the secrets below |
| Azure identity with a federated credential for those environments | The one the infrastructure workflows use. It must be able to update the Container App and read App Configuration keys |
| Public `dilcore-web-spa-bff` package on GHCR | Container Apps pulls without credentials. After the first push, set the package visibility to public, then re-run the failed jobs |

#### GitHub environment secrets

The application workflow needs no new secrets.

| Secret | Used by |
|--------|---------|
| `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID` | Azure login in both workflows |
| `AZURE_APP_CONFIG_NAME` | Both workflows, to read App Configuration |
| `TF_BACKEND_RESOURCE_GROUP`, `TF_BACKEND_STORAGE_ACCOUNT`, `TF_BACKEND_CONTAINER`, `TF_BACKEND_KEY`, `TF_BACKEND_SUBSCRIPTION_ID`, `TF_BACKEND_TENANT_ID` | Infrastructure workflow only |

#### App Configuration keys the application workflow reads

The infrastructure workflow writes them after an apply, labelled with the environment.

- `PLATFORM_RESOURCE_GROUP`
- `PLATFORM_CONTAINER_WEB_SPA_BFF_NAME`

#### Container settings

Terraform sets these.

| Setting | Development | QA |
|---------|-------------|----|
| `AppConfigEndpoint` | Shared App Configuration endpoint | Shared App Configuration endpoint |
| `ASPNETCORE_ENVIRONMENT` | `Production` | `QA` |
| `ASPNETCORE_HTTP_PORTS` | `8080` | `8080` |
| `ASPNETCORE_FORWARDEDHEADERS_ENABLED` | `true` | `true` |
| CPU and memory (`web_spa_bff_container_cpu`, `web_spa_bff_container_memory`) | 0.5 and 1.0Gi | 0.5 and 1.0Gi |

The BFF treats `Development` as a developer machine and forwards every page to a Vite dev server, so the Development environment sets `web_spa_bff_dotnet_env_name = "Production"`. `ASPNETCORE_ENVIRONMENT` is also the App Configuration label the app reads, and nothing is published under `Production` in the Development store. The Development BFF therefore gets no App Configuration settings and sends no telemetry to Application Insights. Remove the override once the BFF no longer relies on the environment name to find the dev server.

#### Configuration deployment

Infrastructure and configuration are separate deployments.

| Deployment | What it publishes | Needed for the current BFF |
|------------|-------------------|----------------------------|
| Shared infrastructure | Store, endpoint, and `SHARED_APPLICATION_INSIGHTS_CONNECTION_STRING` | Already exists |
| Shared configuration | The `Shared` key, including `TelemetrySettings:ApplicationInsightsConnectionString` | Already published for Development and QA. Do not redeploy it for this app |
| Platform infrastructure | `PLATFORM_RESOURCE_GROUP`, `PLATFORM_CONTAINER_WEB_SPA_BFF_NAME`, `PLATFORM_WEB_SPA_BFF_BASE_URL`, `PLATFORM_WEB_SPA_BFF_FQDN` | Required before the application workflow |
| Platform configuration | `WebApi`, `WebApp`, and `AIAgent` | Not read by this app. Do not add a `WebApp.Bff` key until the BFF reads settings |

The host loads the `Shared` key and then the `WebApp.Bff` key. The label is `ASPNETCORE_ENVIRONMENT`. A missing key is skipped, so the app starts without a `WebApp.Bff` key. The SPA has no runtime configuration. It calls `/api` on the same host.

QA runs as `QA` and reads the existing `Shared` key labelled `QA`. Development runs as `Production` and reads label `Production`, which is not published, so that app gets no shared settings and sends no telemetry.

When sign-in and the API proxy exist, add a `WebApp.Bff` object to [platform configuration](../../configurations/platform/) and deploy platform configuration. That object should follow `WebApp`: the identity client, and `ApiSettings:BaseUrl` set to `$(PLATFORM_API_BASE_URL)`.

### Not yet covered

Sign-in and the Platform API proxy are not built in the BFF, so `/api` returns 404. When they are, this setup needs an identity provider client with redirect URLs for the `web-spa-bff` address, its secret and the API base URL under the `WebApp.Bff` key, and a place to keep ASP.NET Core Data Protection keys.
