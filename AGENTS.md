# Repository rules

These rules apply to everyone who changes this repository or its Azure resources: people, coding agents and scripts.

## App Configuration

There are two kinds of App Configuration store. Never call either one just "App Configuration" when you say where a key goes.

| | Settings store | Environment store |
|---|---|---|
| Name | `we-common-dilcore` | `{Environment}-appcs-shared-{region}`, such as `Development-appcs-shared-westeurope` |
| Purpose | Values for the pipelines | Settings that applications read at runtime |
| Keys | Flat `UPPER_SNAKE_CASE` keys, such as `CLERK_AUTHORITY` | One JSON key for each top-level object in `configurations/`, such as `Shared` or `WebApi`, and feature flags |
| Label | Environment name | Environment name |
| Pipeline reference | `AZURE_APP_CONFIG_NAME` secret | `SHARED_APP_CONFIGURATION_ID` and `SHARED_APP_CONFIGURATION_ENDPOINT` values |
| Written by | Infrastructure pipeline (Terraform outputs), or by hand | Terraform in this repository |

### Rules

1. **Placeholder values live only in the settings store.** Every `$(NAME)` in a `.tf`, `.tfvars` or `.json` file is read from the settings store. Never create `NAME` in an environment store.
2. **A new separate key goes to the settings store.** This includes Terraform outputs, third-party client ids and secrets, and API keys.
3. **Never add a key to an environment store by hand**, with the portal or with `az appconfig kv set`.
4. **An application setting goes into a JSON object in `configurations/`.** Put a setting of one host under the key named after that host, and a setting of every host under `Shared`. If its value differs by deployment or is secret, write a `$(NAME)` placeholder and create `NAME` in the settings store.
5. **`AZURE_APP_CONFIG_NAME` must name the settings store**, never an environment store.
6. **Name the store in instructions.** Pull request descriptions, READMEs and runbooks that ask for a key must say "settings store (`we-common-dilcore`)" and give the label.

### Automated check

The [App Configuration Store Check](.github/workflows/appconfig-check.yml) workflow fails when the Development or QA environment store holds an `UPPER_SNAKE_CASE` key. It runs on pull requests, on `main`, daily and on demand. It does not find other keys added by hand.

### Known exception

`infra/shared` writes `General:TelemetryConfig:ApplicationInsightsConnectionString`, without a label, to the environment store. Do not copy this pattern.

### Before you finish a change

- Each new `$(NAME)` has a source: a Terraform output, or a key that you asked to be created in the settings store.
- No new resource or script writes a flat key to an environment store.
- To check an environment store, list its keys. Apart from the known exception, only the JSON keys of `configurations/` belong there:

```bash
az appconfig kv list --name <environment-store> --all --fields key label --output table
```

## Terraform tests

Each Terraform module has tests in its `tests/` folder. They use mock providers, so they need no credentials. The [Terraform Tests](.github/workflows/terraform-test.yml) workflow runs them on pull requests and on `main`.

```bash
cd configurations
terraform init -backend=false
terraform test
```

- Change the tests together with the module. A new key, component or environment in `configurations/` changes the expected keys in `configurations/tests/`.
- Run the tests before placeholder replacement. They read the files as they are in the repository.
