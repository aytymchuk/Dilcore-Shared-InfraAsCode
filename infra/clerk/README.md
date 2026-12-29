# Clerk Infrastructure Module

This module manages the Dilcore Clerk instance using Terraform, with the [`vanillauys/clerk`](https://registry.terraform.io/providers/vanillauys/clerk/0.11.0/docs) provider pinned to `0.11.0`. The provider is pre-1.0 and community maintained, so read its changelog before each update.

Each environment (Development, QA) has its own Clerk application and uses that application's development instance. Development is the `Dilcore` application (`app_3O1ZDyMsg9zNOXSo0i7Jnv0cBhA`).

## Resources

| Resource | Description |
|----------|-------------|
| `clerk_instance_oauth_application_settings.this` | JWT access tokens, audience claim and its refresh backfill, PKCE required, 30 second refresh grace period, grants revoked when the session ends, dynamic client registration and CIMD closed. |
| `clerk_instance_organization_settings.this` | Organizations disabled. |
| `clerk_jwt_template.default` | `Dilcore_Default_{environment}` with the profile claims. |
| `clerk_oauth_application.api_doc` | `Dilcore API docs {environment}`: public client with PKCE and consent. |
| `clerk_oauth_application.client` | `Dilcore client {environment}`: confidential client of the BFF with PKCE and consent. |

The JWT template and the OAuth applications are created new. Applications made by hand stay on the instance and are not managed. The two settings resources exist on every instance, so they are imported; destroying them keeps the settings.

The audience defaults to `https://api.{environment}.dilcore.com`. Development sets `api_audience` to `https://dev.api.dilcore.com/`. The audience is matched exactly, including the trailing slash.

Clerk returns the client secret only once, on create. The provider keeps it in the Terraform state, and the `client_secret` output publishes it from there. A client that is imported has no secret in state. Replacing the client creates a new secret and a new client ID.

## Outputs

The pipeline stores the outputs in the settings store (`we-common-dilcore`), labeled with the environment. Do not create these keys in an environment store; see the [App Configuration rules](../../AGENTS.md#app-configuration).

| Output | Settings store key |
|--------|-----------------------|
| `authority` | `CLERK_AUTHORITY` |
| `audience` | `CLERK_AUDIENCE` |
| `api_doc_client_id` | `CLERK_API_DOC_CLIENT_ID` |
| `client_id` | `CLERK_CLIENT_ID` |
| `client_secret` (sensitive) | `CLERK_CLIENT_SECRET` |

Terraform overwrites any value that was created by hand under these keys. The pipeline exports every output, sensitive ones included, as a plain App Configuration value. Add a secret as an output only when an application needs it from App Configuration, and always mark it `sensitive = true`, which keeps it out of the plan and apply logs.

## Before the First Apply

1. QA: create a separate Clerk application.
2. Add the secret key of each development instance (`sk_test_...`) as the `CLERK_SECRET_KEY` secret of the matching GitHub environment. The plan fails if QA gets the Development key.

## Not Managed by Terraform

The provider cannot express these. Development already has the listed values; set them by hand on QA.

### OIDC sign-out

`oidc_sign_out_enabled = true`, which the BFF needs to end the Clerk session:

```bash
clerk api --platform /v1/platform/applications/<application_id>/instances/development/oauth_application_settings \
  -X PATCH -d '{"oidc_sign_out_enabled": true}'
```

The discovery document at `{authority}/.well-known/openid-configuration` then lists `end_session_endpoint`.

### OAuth resource

Clerk puts the requested `resource` into `aud` once the audience claim is enabled, registered or not. Registering the Platform API URL lists it in the Dashboard:

```bash
clerk api --platform /v1/platform/applications/<application_id>/instances/development/oauth_resources \
  -d '{"uri": "<audience>", "name": "Dilcore Platform API"}'
```

### Organization settings

`max_allowed_domains = 10`, `initial_role_set_key = role_set:default` and the organization creation defaults (enabled, automatic creation off, detect from email domain, name template `{{user.first_name}}'s Organization`, fallback `My Organization`). The creator role stays at the default `org:admin`.

### OAuth applications

`token_exchange_enabled` stays at its default, `false`.

### Sessions

The session token has the same claims as the template and lives 60 seconds. The maximum session lifetime is 7 days and multi-session is off.

### Sign-in methods

- Email required, verified at sign-up with `email_code`; sign-in with `email_code`
- Password required, minimum length 15, HIBP enforced on sign-in
- Google OAuth, with email subaddresses blocked
- Username, phone, web3, passkey, authenticator app and backup codes off
- First and last name enabled, not required
- Public sign-up
- User lockout after 10 attempts for 60 minutes
- PII protection on; CAPTCHA, legal consent and billing off

To keep these in the repository as well, pull the instance configuration:

```bash
clerk config pull --app <application_id> --instance dev --output infra/clerk/environments/<environment>/clerk-config.json
```

## Deployment

The [infra-clerk-deploy.yml](../../.github/workflows/infra-clerk-deploy.yml) workflow plans on pull requests and applies on `main`. It needs the [Platform Infrastructure](../platform/README.md) to be deployed first, because the redirect URIs come from the `PLATFORM_*_BASE_URL` keys. The API docs client is used by the Platform API (`/api-doc/`) and by AI Core (`/scalar`).

After an apply, run the **Shared Configuration Deployment** and **Platform Configuration Deployment** workflows, so the configuration picks up the values.

## Local Development

```bash
cd infra/clerk
terraform init -backend=false
terraform validate
```

A local plan also needs `CLERK_SECRET_KEY` in the environment, and real values in place of the `$(...)` placeholders. The local API audience (`https://localhost:7191`) stays in dotnet user-secrets.
