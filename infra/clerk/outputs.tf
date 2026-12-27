output "authority" {
  description = "The issuer of the Clerk instance."
  value       = trimsuffix(clerk_oauth_application.api_doc.discovery_url, "/.well-known/openid-configuration")
}

output "audience" {
  description = "The audience of API access tokens."
  value       = local.api_audience
}

output "api_doc_client_id" {
  description = "The Client ID of the public API Doc client."
  value       = clerk_oauth_application.api_doc.client_id
}
