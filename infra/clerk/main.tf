resource "clerk_instance_oauth_application_settings" "this" {
  oauth_jwt_access_tokens             = true
  aud_claim_enabled                   = true
  pkce_required                       = true
  refresh_token_rotation_grace_period = 30
  revoke_oauth_grants_on_session_end  = true
}

resource "clerk_oauth_application" "web_spa_bff" {
  name          = "Dilcore Web SPA BFF ${var.env_name}"
  public        = false
  pkce_required = true
  scopes        = local.oauth_scopes
  redirect_uris = var.web_spa_bff_redirect_uris
}

resource "clerk_oauth_application" "api_doc" {
  name          = "Dilcore API Docs ${var.env_name}"
  public        = true
  pkce_required = true
  scopes        = local.oauth_scopes
  redirect_uris = var.api_doc_redirect_uris
}

locals {
  oauth_scopes = "openid profile email"
}
