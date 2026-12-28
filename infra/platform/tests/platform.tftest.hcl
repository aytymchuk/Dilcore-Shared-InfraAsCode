mock_provider "azurerm" {}

variables {
  env_name             = "Development"
  region               = "westeurope"
  componentName        = "platform"
  container_app_env_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.App/managedEnvironments/cae"
  app_config_id        = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.AppConfiguration/configurationStores/store"
  app_config_endpoint  = "https://store.azconfig.io"
}

run "names_follow_the_convention" {
  command = plan

  assert {
    condition = [
      azurerm_container_app.api.name,
      azurerm_container_app.ai_core.name,
      azurerm_container_app.web_app.name,
      azurerm_container_app.web_spa_bff.name,
    ] == ["dev-api", "dev-ai-core", "dev-web-app", "dev-web-spa-bff"]
    error_message = "Unexpected container app names."
  }

  assert {
    condition     = azurerm_storage_account.grain_storage_account.name == "devapigrainstorage"
    error_message = "Unexpected storage account name."
  }
}

run "apps_only_read_the_environment_store" {
  command = plan

  assert {
    condition = alltrue([
      for r in [
        azurerm_role_assignment.appconfig_access,
        azurerm_role_assignment.ai_core_appconfig_access,
        azurerm_role_assignment.web_app_appconfig_access,
        azurerm_role_assignment.web_spa_bff_appconfig_access,
      ] : r.role_definition_name == "App Configuration Data Reader" && r.scope == var.app_config_id
    ])
    error_message = "Every app needs read access, and only read access, to the environment store."
  }
}

run "bff_reads_the_label_of_its_environment" {
  command = plan

  variables {
    env_name        = "QA"
    dotnet_env_name = "QA"
  }

  assert {
    condition     = one([for e in azurerm_container_app.web_spa_bff.template[0].container[0].env : e.value if e.name == "ASPNETCORE_ENVIRONMENT"]) == "QA"
    error_message = "The BFF must run as dotnet_env_name, which is also the label it reads."
  }
}

run "rejects_a_long_api_name" {
  command = plan

  variables {
    api_name = "much-too-long"
  }

  expect_failures = [var.api_name]
}
