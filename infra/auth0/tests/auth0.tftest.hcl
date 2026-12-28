mock_provider "auth0" {}
mock_provider "azurerm" {}

variables {
  env_name            = "qa"
  auth0_domain        = "tenant.example.com"
  auth0_client_id     = "test"
  auth0_client_secret = "test"
}

run "default_api_identifier_follows_the_environment" {
  command = plan

  assert {
    condition     = auth0_resource_server.api.identifier == "https://api.qa.dilcore.com"
    error_message = "Unexpected API identifier."
  }

  assert {
    condition     = auth0_resource_server.api.signing_alg == "RS256"
    error_message = "API tokens must be signed with RS256."
  }
}

run "api_identifier_can_be_overridden" {
  command = plan

  variables {
    api_identifier = "https://api.example.com"
  }

  assert {
    condition     = output.api_audience == "https://api.example.com"
    error_message = "api_identifier must be used as it is."
  }
}
