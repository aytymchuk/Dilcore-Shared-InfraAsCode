env_name = "qa"
client_redirect_uris = [
  "$(PLATFORM_WEB_SPA_BFF_BASE_URL)/signin-oidc",
  "$(PLATFORM_WEB_SPA_BFF_BASE_URL)/bff/session",
]

api_doc_redirect_uris = ["$(PLATFORM_API_BASE_URL)/api-doc/"]
