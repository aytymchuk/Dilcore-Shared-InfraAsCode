# Configuration As Code (CaC) - Deployment System

This folder contains the centralized Configuration As Code system used to deploy application settings and feature flags to Azure App Configuration.

## 🏛️ Architecture

The system uses a unified Terraform module located at the root of this folder to process configurations for all components (e.g., `platform`, `shared`).

```text
configurations/
├── main.tf                       # Centralized Terraform logic
├── variables.tf                  # Required variables (Env, Component, ID)
├── providers.tf                  # Azure Provider config
├── backend.tf                    # Remote State storage
│
├── shared/                       # Shared global configurations
│   └── environments/
│       └── development/
│           └── appsettings.json  # Regular settings
│
└── platform/                     # Component-specific configurations
    └── environments/
        └── development/
            ├── appsettings.json
            └── flags.json        # Official Azure Feature Flags
```

## 🗄️ Two Stores

Placeholder values are read from the settings store (`we-common-dilcore`). The JSON documents are published to the environment store (`{Environment}-appcs-shared-{region}`). Never create a placeholder key in an environment store. See the [App Configuration rules](../AGENTS.md#app-configuration).

## 🔧 How it Works

### 1. Unified Terraform Logic
The `main.tf` dynamically loads JSON files based on the `componentName` and `env_name` variables. It deploys each top-level object as one App Configuration key, named after the object, whose value is the JSON document.

### 2. Feature Flags vs. Application Settings
The system distinguishes resources by filename:
- **`flags.json`**: Any key defined here is deployed as an **official Azure Feature Flag**, visible in the "Feature Manager" section of the Azure Portal.
- **Other `.json` files**: Deployed as regular **Configuration Keys**.

### 3. Simplified JSON Structure
Feature flags no longer require a `FeatureManagement` wrapper. Define them directly:
```json
{
  "Dilcore.Platform.WebApi": {
    "NewDashboard": true
  }
}
```

## 📋 Configuration Format

### JSON Structure and Nesting

Each top-level property of an `appsettings.json` file becomes one App Configuration key, labeled with the environment. Its value is the JSON document below it. Settings are not split into colon-separated keys.

| Key | Source file | Read by |
|-----|-------------|---------|
| `Shared` | `shared/` | Every host, loaded first |
| `WebApi` | `platform/` | Platform API |
| `WebApp` | `platform/` | Blazor web app |
| `WebApp.Bff` | `platform/` | Backend for frontend of the React app (Development and QA) |
| `AIAgent` | `platform/` | AI agent |

A host key is named after the host application. Its settings win over `Shared` on the same setting.

**Example:**
```json
{
  "WebApp.Bff": {
    "ApplicationSettings": {
      "Name": "[DEV] Dilcore React App"
    },
    "AuthenticationSettings": {
      "Clerk": {
        "Authority": "$(CLERK_AUTHORITY)",
        "Audience": "$(CLERK_AUDIENCE)",
        "ClientId": "$(CLERK_CLIENT_ID)",
        "ClientSecret": "$(CLERK_CLIENT_SECRET)"
      }
    },
    "Logging": {
      "LogLevel": {
        "Default": "Information",
        "Microsoft": "Warning"
      }
    },
    "ApiSettings": {
      "BaseUrl": "$(PLATFORM_API_BASE_URL)"
    }
  }
}
```

This publishes the key `WebApp.Bff` with that object as its value.

### Variable Placeholder Syntax

Use `$(VARIABLE_NAME)` syntax to reference values that will be replaced during deployment:

```json
{
  "WebApi": {
    "MongoDbSettings": {
      "ConnectionString": "$(MONGODB_MONGODB_CONNECTION_STRING)"
    },
    "AuthenticationSettings": {
      "Auth0": {
        "Domain": "$(AUTH0_API_DOMAIN)",
        "ClientId": "$(AUTH0_API_DOC_CLIENT_ID)",
        "ClientSecret": "$(AUTH0_API_DOC_CLIENT_SECRET)",
        "Audience": "$(AUTH0_API_AUDIENCE)"
      },
      "Clerk": {
        "Authority": "$(CLERK_AUTHORITY)",
        "Audience": "$(CLERK_AUDIENCE)",
        "DocsClientId": "$(CLERK_API_DOC_CLIENT_ID)"
      }
    }
  }
}
```

Clerk identity values are shared. Put `Authority` and `Audience` in the Shared component so every host can read them after the Shared JSON is loaded. Put the API docs client id on WebApi only, and the client id and secret of the confidential client on WebApp.Bff only. WebApi and WebApp.Bff also repeat `Authority` and `Audience`, so their Clerk settings are complete on their own:

```json
{
  "Shared": {
    "AuthenticationSettings": {
      "Clerk": {
        "Authority": "$(CLERK_AUTHORITY)",
        "Audience": "$(CLERK_AUDIENCE)"
      }
    }
  }
}
```

Hosts load App Configuration as JSON: first the `Shared` key, then the host application name such as `WebApi`. Shared is loaded first. App-specific JSON wins on the same key. WebApi and WebApp.Bff carry the same Clerk `Authority` and `Audience` as Shared.

**Variable Sources:**
- Infrastructure Terraform outputs (stored in the settings store)
- Keys created by hand in the settings store

### File Types

| File Name | Purpose | Azure Resource Type |
|-----------|---------|---------------------|
| `appsettings.json` | Application configuration settings | Configuration Keys |
| `flags.json` | Feature toggles | Feature Flags (Feature Manager) |

## 🗂️ Component Structure

The configuration system organizes settings into two main components:

### Shared Component

**Path:** `configurations/shared/`

**Purpose:** Global configurations used across multiple services

**Typical Settings:**
- Telemetry and Application Insights connection strings
- CORS allowed origins
- Shared Clerk identity settings (`Authority`, `Audience`)
- Shared logging configurations
- Common feature flags

**Example:** [shared/environments/development/appsettings.json](file:///Users/arsen/Projects/Dilcore-InfraAsCode/configurations/shared/environments/development/appsettings.json)
```json
{
  "Shared": {
    "TelemetrySettings": {
      "ApplicationInsightsConnectionString": "$(SHARED_APPLICATION_INSIGHTS_CONNECTION_STRING)"
    },
    "Cors": {
      "AllowedOrigins": [
        "http://localhost:3000",
        "http://localhost:5000"
      ]
    },
    "AuthenticationSettings": {
      "Clerk": {
        "Authority": "$(CLERK_AUTHORITY)",
        "Audience": "$(CLERK_AUDIENCE)"
      }
    }
  }
}
```

### Platform Component

**Path:** `configurations/platform/`

**Purpose:** Platform API-specific configurations

**Typical Settings:**
- MongoDB connection strings
- Auth0 authentication settings
- Clerk API docs client id on WebApi
- Clerk client id and secret on WebApp.Bff
- Platform API base URL (`ApiSettings:BaseUrl`) on WebApp and WebApp.Bff
- Orleans Grains storage account
- API-specific logging levels
- Platform feature flags

**Example:** [platform/environments/development/appsettings.json](file:///Users/arsen/Projects/Dilcore-InfraAsCode/configurations/platform/environments/development/appsettings.json)
```json
{
  "WebApi": {
    "ApplicationSettings": {
      "Name": "[DEV] Platform API"
    },
    "MongoDbSettings": {
      "ConnectionString": "$(MONGODB_MONGODB_CONNECTION_STRING)"
    },
    "GrainsSettings": {
      "StorageAccountName": "$(PLATFORM_GRAIN_STORAGE_ACCOUNT_NAME)"
    },
    "AuthenticationSettings": {
      "Auth0": {
        "Domain": "$(AUTH0_API_DOMAIN)",
        "ClientId": "$(AUTH0_API_DOC_CLIENT_ID)",
        "ClientSecret": "$(AUTH0_API_DOC_CLIENT_SECRET)",
        "Audience": "$(AUTH0_API_AUDIENCE)"
      },
      "Clerk": {
        "Authority": "$(CLERK_AUTHORITY)",
        "Audience": "$(CLERK_AUDIENCE)",
        "DocsClientId": "$(CLERK_API_DOC_CLIENT_ID)"
      }
    }
  }
}
```

**Example Feature Flags:** [platform/environments/development/flags.json](file:///Users/arsen/Projects/Dilcore-InfraAsCode/configurations/platform/environments/development/flags.json)
```json
{
  "Dilcore.Platform.WebApi": {
    "EnableNewFeature": true,
    "EnableBetaEndpoints": false
  }
}
```

## 🚀 Deployment Pipeline

Deployment is handled via GitHub Actions using the `config-template.yml` workflow.

### Variable Replacement Process

The pipeline supports environment variable placeholders using the `$(VARIABLE_NAME)` syntax.

**Replacement Flow:**
1. Pipeline scans `.json`, `.tf`, and `.tfvars` files in the environment folder
2. Identifies all `$(VARIABLE_NAME)` placeholders
3. Retrieves values from the settings store, by the environment label
4. Replaces placeholders with actual values before Terraform deployment
5. Deploys configuration to the environment store

**Variable Naming Conventions:**
- Infrastructure outputs: `{MODULE}_{RESOURCE}_{OUTPUT_NAME}`
  - Example: `MONGODB_MONGODB_CONNECTION_STRING`
  - Example: `AUTH0_API_DOMAIN`
  - Example: `PLATFORM_GRAIN_STORAGE_ACCOUNT_NAME`
  - `PLATFORM_API_BASE_URL` — the platform output `api_base_url`, used by WebApp and WebApp.Bff
- Shared settings: `SHARED_{SETTING_NAME}`
  - Example: `SHARED_APPLICATION_INSIGHTS_CONNECTION_STRING`
- Clerk settings:
  - `CLERK_AUTHORITY` — Clerk issuer URL, stored in Shared, on WebApi and on WebApp.Bff
  - `CLERK_AUDIENCE` — Platform API URL, stored in Shared, on WebApi and on WebApp.Bff
  - `CLERK_API_DOC_CLIENT_ID` — public API docs OAuth client id, stored on WebApi
  - `CLERK_CLIENT_ID` — confidential OAuth client id (Clerk Terraform output), stored on WebApp.Bff
  - `CLERK_CLIENT_SECRET` — its secret (Clerk Terraform output), stored on WebApp.Bff

The config pipeline replaces `$(VAR)` from settings store keys of the same name. The deployment fails when `CLERK_AUTHORITY`, `CLERK_AUDIENCE`, `CLERK_CLIENT_ID`, `CLERK_CLIENT_SECRET` or `PLATFORM_API_BASE_URL` is missing. Any other missing key leaves its placeholder unchanged, and the host would read the literal text.

The [Clerk infrastructure module](../infra/clerk/README.md) creates these keys for Development and QA. Apply it before the next shared or platform config deploy. Staging and production files use the same placeholders for consistency. Those environments are not in the current config deploy matrix.

Deploy shared config together with platform config. If WebApi is deployed with only `DocsClientId`, the Clerk section exists without `Authority` and `Audience`, and API startup fails.

Clerk secret keys (`sk_`), publishable keys (`pk_`) and local user-secrets values stay out of App Configuration and these JSON files. The one OAuth client secret here is the BFF's, only as the `$(CLERK_CLIENT_SECRET)` placeholder, because the deployed host has no user-secrets store. The deployed value is readable by anyone who can read the store.

### Integration with Infrastructure

Configuration files reference infrastructure outputs through variable placeholders, creating a dependency flow:

```mermaid
graph LR
    subgraph Infrastructure["Infrastructure Modules"]
        MongoDB[MongoDB Module]
        Auth0[Auth0 Module]
        Platform[Platform Module]
        Shared[Shared Module]
    end
    
    subgraph Storage["Azure App Configuration"]
        Outputs[Infrastructure Outputs]
    end
    
    subgraph Config["Configuration Files"]
        PlatformConfig[platform/appsettings.json]
        SharedConfig[shared/appsettings.json]
    end
    
    subgraph Deployment["Deployed Configuration"]
        AzureAppConfig[Azure App Configuration]
    end
    
    MongoDB -->|Connection String| Outputs
    Auth0 -->|Domain, Client IDs| Outputs
    Platform -->|Storage Account| Outputs
    Shared -->|App Insights| Outputs
    
    Outputs -->|Variable Replacement| PlatformConfig
    Outputs -->|Variable Replacement| SharedConfig
    
    PlatformConfig -->|Terraform Deploy| AzureAppConfig
    SharedConfig -->|Terraform Deploy| AzureAppConfig
```

**Example Integration:**

1. **MongoDB Module** outputs connection string → Stored as `MONGODB_MONGODB_CONNECTION_STRING`
2. **Platform Configuration** references `$(MONGODB_MONGODB_CONNECTION_STRING)`
3. **CI/CD Pipeline** replaces placeholder with actual connection string
4. **Terraform** deploys the `WebApi` JSON document to Azure App Configuration
5. **Platform API** reads configuration from Azure App Configuration at runtime

## 🛠️ Adding a New Component

1. Create a new folder under `configurations/` (e.g., `configurations/my-new-service`).
2. Add an `environments/` directory.
3. Add environment folders (e.g., `development`, `production`).
4. Add your `appsettings.json` and `flags.json` files.
5. Create a GitHub Actions workflow that calls the `config-template.yml` with your new component name.

## ✅ Verification

To verify the Terraform configuration locally:
```bash
cd configurations
terraform init -backend=false
terraform validate
```
