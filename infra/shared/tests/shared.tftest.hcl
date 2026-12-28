mock_provider "azurerm" {
  mock_data "azurerm_client_config" {
    defaults = {
      object_id = "00000000-0000-0000-0000-000000000000"
    }
  }
}

variables {
  env_name = "Development"
  region   = "westeurope"
}

run "names_follow_the_convention" {
  command = plan

  assert {
    condition     = azurerm_app_configuration.app_configuration.name == "Development-appcs-shared-westeurope"
    error_message = "The environment store name changed: ${azurerm_app_configuration.app_configuration.name}"
  }

  assert {
    condition     = azurerm_resource_group.resourceGroup.name == "Development-shared-westeurope-rg" && azurerm_resource_group.resourceGroup.location == "West Europe"
    error_message = "Unexpected resource group name or location."
  }
}

run "only_the_known_key_goes_to_the_environment_store" {
  command = plan

  assert {
    condition     = azurerm_app_configuration_key.add_app_ai_connect_str.key == "General:TelemetryConfig:ApplicationInsightsConnectionString"
    error_message = "The known exception in AGENTS.md changed."
  }
}

run "rejects_a_short_region" {
  command = plan

  variables {
    region = "x"
  }

  expect_failures = [var.region]
}
