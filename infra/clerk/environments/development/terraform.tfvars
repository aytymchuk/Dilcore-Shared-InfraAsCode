env_name = "development"
web_spa_bff_redirect_uris = [
  "$(PLATFORM_WEB_SPA_BFF_BASE_URL)/signin-oidc",
  "$(PLATFORM_WEB_SPA_BFF_BASE_URL)/signout-callback-oidc",
  "https://localhost:7200/signin-oidc",
  "https://localhost:7200/signout-callback-oidc",
]

api_doc_redirect_uris = ["$(PLATFORM_API_BASE_URL)/api-doc/", "https://localhost:7191/api-doc/", "https://dev.api.dilcore.com/api-doc/", "http://127.0.0.1:8000/scalar/", "http://localhost:8000/scalar/", "$(PLATFORM_AI_CORE_BASE_URL)/scalar/"]
