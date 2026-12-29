env_name = "qa"
client_redirect_uris = [
  "$(PLATFORM_WEB_SPA_BFF_BASE_URL)/signin-oidc",
  "$(PLATFORM_WEB_SPA_BFF_BASE_URL)/signout-callback-oidc",
]

api_doc_redirect_uris = [
  "$(PLATFORM_API_BASE_URL)/api-doc/",
  "$(PLATFORM_AI_CORE_BASE_URL)/scalar",
]
