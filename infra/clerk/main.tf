locals {
  api_audience = var.api_audience != "" ? var.api_audience : "https://api.${var.env_name}.dilcore.com"
  oauth_scopes = "openid profile email offline_access"

  development_instance_id = "ins_3O1ZDyZEcFZjvXoOiEo7InBg5BL"
}

resource "clerk_instance_oauth_application_settings" "this" {
  oauth_jwt_access_tokens             = true
  aud_claim_enabled                   = true
  aud_claim_refresh_backfill_enabled  = true
  pkce_required                       = true
  refresh_token_rotation_grace_period = 30

  revoke_oauth_grants_on_session_end     = true
  revoke_oauth_grants_on_password_change = false

  dynamic_oauth_client_registration                              = false
  client_id_metadata_documents_advertised                        = false
  client_id_metadata_documents_only_allow_pre_registered_clients = false
  client_id_metadata_documents_block_implicitly_allowed_clients  = false

  lifecycle {
    # Fails the plan, and so every change, when CLERK_SECRET_KEY belongs to the wrong instance.
    postcondition {
      condition     = (lower(var.env_name) == "development") == (self.id == local.development_instance_id)
      error_message = "CLERK_SECRET_KEY of ${var.env_name} points at instance ${self.id}. Only Development uses ${local.development_instance_id}."
    }
  }
}

resource "clerk_instance_organization_settings" "this" {
  enabled                      = false
  max_allowed_memberships      = 5
  admin_delete_enabled         = true
  force_organization_selection = false
  slug_disabled                = true
  domains_enabled              = false
  domains_enrollment_modes     = []
}

resource "clerk_jwt_template" "default" {
  name               = "Dilcore_Default_${var.env_name}"
  lifetime           = 60
  allowed_clock_skew = 5
  signing_algorithm  = "RS256"
  custom_signing_key = false

  claims = jsonencode({
    email            = "{{user.primary_email_address}}"
    user_id          = "{{user.id}}"
    given_name       = "{{user.first_name}}"
    family_name      = "{{user.last_name}}"
    external_user_id = "{{user.external_id}}"
  })
}

resource "clerk_oauth_application" "client" {
  name                               = "Dilcore client ${var.env_name}"
  public                             = false
  pkce_required                      = true
  consent_screen_enabled             = true
  device_authorization_grant_enabled = false
  scopes                             = local.oauth_scopes
  redirect_uris                      = var.client_redirect_uris
}

resource "clerk_oauth_application" "api_doc" {
  name                               = "Dilcore API docs ${var.env_name}"
  public                             = true
  pkce_required                      = true
  consent_screen_enabled             = true
  device_authorization_grant_enabled = false
  scopes                             = local.oauth_scopes
  redirect_uris                      = var.api_doc_redirect_uris
}
