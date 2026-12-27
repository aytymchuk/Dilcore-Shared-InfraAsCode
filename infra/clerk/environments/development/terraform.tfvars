env_name     = "development"
api_audience = "https://dev.api.dilcore.com/"
client_redirect_uris = [
  "https://localhost:7200/signin-oidc",
  "https://localhost:7200/bff/session",
  "$(PLATFORM_WEB_SPA_BFF_BASE_URL)/signin-oidc",
  "$(PLATFORM_WEB_SPA_BFF_BASE_URL)/bff/session",
]

api_doc_redirect_uris = [
  "$(PLATFORM_API_BASE_URL)/api-doc/",
  "https://api.Development.dilcore.com/api-doc/",
  "https://dev.api.dilcore.com/api-doc/",
  "https://localhost:7191/api-doc",
  "https://localhost:7191/api-doc/",
]

api_doc_oauth_application_id = "oa_3O2GNCINJ9IkC7b1PYKj5WAinZl"
jwt_template_id              = "jtmp_REPLACE_WITH_DILCORE_DEFAULT_ID"
