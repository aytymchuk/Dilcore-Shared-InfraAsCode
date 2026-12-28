mock_provider "openrouter" {}

variables {
  env_name      = "QA"
  region        = "westeurope"
  componentName = "open-router-models"
}

run "key_is_named_and_limited" {
  command = plan

  assert {
    condition     = openrouter_api_key.ai_core.name == "ai-core-qa" && openrouter_api_key.ai_core.limit == 5
    error_message = "Unexpected API key name or credit limit."
  }
}
