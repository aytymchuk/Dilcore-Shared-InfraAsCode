# Clerk Infrastructure Module

This module manages the Clerk OAuth setup for the Dilcore platform using Terraform, with the [`vanillauys/clerk`](https://registry.terraform.io/providers/vanillauys/clerk/0.9.0/docs) provider pinned to `0.9.0`. The provider is pre-1.0 and community maintained, so read its changelog before each update.

Each environment (Development, QA) has its own Clerk application and uses that application's development instance.

## Resources Created

| Resource | Description |
|----------|-------------|
| `clerk_instance_oauth_application_settings.this` | JWT access tokens, audience claim, PKCE required, 30 second refresh grace period, grants revoked when the session ends. Destroying it keeps the settings on the instance. |
| `clerk_oauth_application.web_spa_bff` | `Dilcore Web SPA BFF {environment}`: confidential client with PKCE and consent screen. |
| `clerk_oauth_application.api_doc` | `Dilcore API Docs {environment}`: public client with PKCE and no secret. |

Both clients use the scopes `openid profile email`. Clerk always adds `offline_access`.

Clerk returns the BFF client secret only once, on create, and the Terraform state contains it. Replacing the resource creates a new secret and a new client ID.

## Outputs

The pipeline stores the outputs in Azure App Configuration, labeled with the environment.

| Output | App Configuration key | Sensitive |
|--------|-----------------------|-----------|
| `authority` | `CLERK_AUTHORITY` | No |
| `audience` | `CLERK_AUDIENCE` | No |
| `web_spa_bff_client_id` | `CLERK_WEB_SPA_BFF_CLIENT_ID` | No |
| `web_spa_bff_client_secret` | `CLERK_WEB_SPA_BFF_CLIENT_SECRET` | Yes |
| `api_doc_client_id` | `CLERK_API_DOC_CLIENT_ID` | No |

Terraform overwrites any value that was created by hand under these keys. The instance secret key is never stored in App Configuration.

## Manual Steps

Do these for Development and for QA.

1. Create a Clerk application for the environment.
2. Set the sign-in methods in the Clerk Dashboard: email, password, Google and others.
3. Add the secret key of its development instance (`sk_test_...`) as the `CLERK_SECRET_KEY` secret of the matching GitHub environment.
4. Turn on OIDC sign-out, which the BFF needs to end the Clerk session. The provider does not manage this setting:

```bash
curl -X PATCH https://api.clerk.com/v1/instance/oauth_application_settings \
  -H "Authorization: Bearer $CLERK_SECRET_KEY" \
  -H "Content-Type: application/json" \
  -d '{"oidc_sign_out_enabled": true}'
```

The discovery document at `{authority}/.well-known/openid-configuration` then lists `end_session_endpoint`.

5. Keep the instance configuration in the repository, so changes to it are reviewed:

```bash
clerk config pull --app <application_id> --instance dev --output infra/clerk/environments/<environment>/clerk-config.json
```

To change a setting, edit the file, preview it, then apply it:

```bash
clerk config patch --app <application_id> --instance dev --file infra/clerk/environments/<environment>/clerk-config.json --dry-run
clerk config patch --app <application_id> --instance dev --file infra/clerk/environments/<environment>/clerk-config.json
```

6. After the first apply of this module, run the **Shared Configuration Deployment** and **Platform Configuration Deployment** workflows, so the configuration picks up the new keys.

Request access to Clerk's Platform API (private beta). It can automate steps 1 and 2.

## Deployment

The [infra-clerk-deploy.yml](../../.github/workflows/infra-clerk-deploy.yml) workflow plans on pull requests and applies on `main`. It needs the [Platform Infrastructure](../platform/README.md) to be deployed first, because the redirect URLs and the audience come from the `PLATFORM_*_BASE_URL` keys.

## Local Development

```bash
cd infra/clerk
terraform init -backend=false
terraform validate
```

A local plan also needs `CLERK_SECRET_KEY` in the environment, and real values in place of the `$(...)` placeholders.
