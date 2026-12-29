env_name     = "development"
api_audience = "https://dev.api.dilcore.com/"
client_redirect_uris = [
  "https://localhost:7200/signin-oidc",
  "https://localhost:7200/signout-callback-oidc",
  "$(PLATFORM_WEB_SPA_BFF_BASE_URL)/signin-oidc",
  "$(PLATFORM_WEB_SPA_BFF_BASE_URL)/signout-callback-oidc",
]

api_doc_redirect_uris = [
  "$(PLATFORM_API_BASE_URL)/api-doc/",
  "https://api.Development.dilcore.com/api-doc/",
  "https://dev.api.dilcore.com/api-doc/",
  "https://localhost:7191/api-doc",
  "https://localhost:7191/api-doc/",
  "$(PLATFORM_AI_CORE_BASE_URL)/scalar",
  "http://localhost:8080/scalar",
]
