variable "env_name" {
  description = "The environment name (e.g., development, qa, production)."
  type        = string
}

variable "api_audience" {
  description = "The audience of API access tokens: the Platform API URL that clients send as the OAuth resource."
  type        = string
  default     = "" # If empty, will be generated based on env_name
}

variable "client_redirect_uris" {
  description = "Redirect and post-logout URIs of the BFF client."
  type        = list(string)
}

variable "api_doc_redirect_uris" {
  description = "Redirect URIs of the public API Doc client."
  type        = list(string)
}

variable "region" {
  description = "The region (e.g. us-east-1). Passed by common CI/CD scripts but unused in this module."
  type        = string
  default     = ""
}

variable "componentName" {
  description = "The component name. Passed by common CI/CD scripts but unused in this module."
  type        = string
  default     = ""
}
