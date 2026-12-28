mock_provider "clerk" {}

# The module imports the instance settings, and mock providers cannot import.
override_resource {
  target = clerk_instance_oauth_application_settings.this
  values = {
    id = "ins_3O1ZDyZEcFZjvXoOiEo7InBg5BL"
  }
}

override_resource {
  target = clerk_instance_organization_settings.this
}

variables {
  env_name              = "development"
  client_redirect_uris  = ["https://bff.example.com/signin-oidc"]
  api_doc_redirect_uris = ["https://api.example.com/api-doc/"]
}

run "bff_client_is_confidential_and_docs_client_is_public" {
  command = apply

  assert {
    condition     = clerk_oauth_application.client.public == false && clerk_oauth_application.client.pkce_required
    error_message = "The BFF client must be confidential and use PKCE."
  }

  assert {
    condition     = clerk_oauth_application.api_doc.public && clerk_oauth_application.api_doc.pkce_required
    error_message = "The API docs client must be public and use PKCE."
  }

  assert {
    condition     = output.audience == "https://api.development.dilcore.com"
    error_message = "Unexpected default audience: ${output.audience}"
  }
}

run "audience_can_be_overridden" {
  command = plan

  variables {
    api_audience = "https://dev.api.dilcore.com/"
  }

  assert {
    condition     = output.audience == "https://dev.api.dilcore.com/"
    error_message = "api_audience must be used as it is."
  }
}

run "qa_must_not_use_the_development_instance" {
  command = plan

  variables {
    env_name = "qa"
  }

  expect_failures = [clerk_instance_oauth_application_settings.this]
}
