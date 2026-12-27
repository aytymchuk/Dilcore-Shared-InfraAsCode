output "authority" {
  description = "The Clerk issuer URL of the instance."
  value       = trimsuffix(clerk_oauth_application.api_doc.discovery_url, "/.well-known/openid-configuration")
}

output "audience" {
  description = "The audience of API access tokens."
  value       = var.api_audience
}

# Web SPA BFF Outputs
output "web_spa_bff_client_id" {
  description = "The Client ID of the Web SPA BFF."
  value       = clerk_oauth_application.web_spa_bff.client_id
}

output "web_spa_bff_client_secret" {
  description = "The Client Secret of the Web SPA BFF."
  value       = clerk_oauth_application.web_spa_bff.client_secret
  sensitive   = true
}

# API Doc Outputs
output "api_doc_client_id" {
  description = "The Client ID of the public API Doc client."
  value       = clerk_oauth_application.api_doc.client_id
}
