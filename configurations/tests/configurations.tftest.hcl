mock_provider "azurerm" {}

variables {
  region        = "westeurope"
  app_config_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.AppConfiguration/configurationStores/store"
}

run "shared_development" {
  command = plan

  variables {
    env_name      = "Development"
    componentName = "shared"
  }

  assert {
    condition     = toset(keys(azurerm_app_configuration_key.config)) == toset(["Shared"])
    error_message = "Unexpected keys: ${join(", ", keys(azurerm_app_configuration_key.config))}"
  }

  assert {
    condition     = alltrue([for k in keys(azurerm_app_configuration_key.config) : !can(regex("^[A-Z0-9]+(_[A-Z0-9]+)+$", k))])
    error_message = "A flat key would be published to the environment store. It belongs in the settings store."
  }

  assert {
    condition = alltrue([
      for k in azurerm_app_configuration_key.config :
      k.label == "Development" && k.content_type == "application/json" && can(keys(jsondecode(k.value)))
    ])
    error_message = "Every key must hold a JSON object and carry the environment label."
  }

  assert {
    condition     = alltrue([for f in azurerm_app_configuration_feature.feature : f.label == "Development" && !strcontains(f.name, ":")])
    error_message = "Feature flags must carry the environment label and have no colon in the name."
  }
}

run "shared_qa" {
  command = plan

  variables {
    env_name      = "QA"
    componentName = "shared"
  }

  assert {
    condition     = toset(keys(azurerm_app_configuration_key.config)) == toset(["Shared"])
    error_message = "Unexpected keys: ${join(", ", keys(azurerm_app_configuration_key.config))}"
  }

  assert {
    condition     = alltrue([for k in keys(azurerm_app_configuration_key.config) : !can(regex("^[A-Z0-9]+(_[A-Z0-9]+)+$", k))])
    error_message = "A flat key would be published to the environment store. It belongs in the settings store."
  }

  assert {
    condition = alltrue([
      for k in azurerm_app_configuration_key.config :
      k.label == "QA" && k.content_type == "application/json" && can(keys(jsondecode(k.value)))
    ])
    error_message = "Every key must hold a JSON object and carry the environment label."
  }

  assert {
    condition     = alltrue([for f in azurerm_app_configuration_feature.feature : f.label == "QA" && !strcontains(f.name, ":")])
    error_message = "Feature flags must carry the environment label and have no colon in the name."
  }
}

run "shared_staging" {
  command = plan

  variables {
    env_name      = "Staging"
    componentName = "shared"
  }

  assert {
    condition     = toset(keys(azurerm_app_configuration_key.config)) == toset(["Shared"])
    error_message = "Unexpected keys: ${join(", ", keys(azurerm_app_configuration_key.config))}"
  }

  assert {
    condition     = alltrue([for k in keys(azurerm_app_configuration_key.config) : !can(regex("^[A-Z0-9]+(_[A-Z0-9]+)+$", k))])
    error_message = "A flat key would be published to the environment store. It belongs in the settings store."
  }

  assert {
    condition = alltrue([
      for k in azurerm_app_configuration_key.config :
      k.label == "Staging" && k.content_type == "application/json" && can(keys(jsondecode(k.value)))
    ])
    error_message = "Every key must hold a JSON object and carry the environment label."
  }

  assert {
    condition     = alltrue([for f in azurerm_app_configuration_feature.feature : f.label == "Staging" && !strcontains(f.name, ":")])
    error_message = "Feature flags must carry the environment label and have no colon in the name."
  }
}

run "shared_production" {
  command = plan

  variables {
    env_name      = "Production"
    componentName = "shared"
  }

  assert {
    condition     = toset(keys(azurerm_app_configuration_key.config)) == toset(["Shared"])
    error_message = "Unexpected keys: ${join(", ", keys(azurerm_app_configuration_key.config))}"
  }

  assert {
    condition     = alltrue([for k in keys(azurerm_app_configuration_key.config) : !can(regex("^[A-Z0-9]+(_[A-Z0-9]+)+$", k))])
    error_message = "A flat key would be published to the environment store. It belongs in the settings store."
  }

  assert {
    condition = alltrue([
      for k in azurerm_app_configuration_key.config :
      k.label == "Production" && k.content_type == "application/json" && can(keys(jsondecode(k.value)))
    ])
    error_message = "Every key must hold a JSON object and carry the environment label."
  }

  assert {
    condition     = alltrue([for f in azurerm_app_configuration_feature.feature : f.label == "Production" && !strcontains(f.name, ":")])
    error_message = "Feature flags must carry the environment label and have no colon in the name."
  }
}

run "platform_development" {
  command = plan

  variables {
    env_name      = "Development"
    componentName = "platform"
  }

  assert {
    condition     = toset(keys(azurerm_app_configuration_key.config)) == toset(["AIAgent", "WebApi", "WebApp", "WebApp.Bff"])
    error_message = "Unexpected keys: ${join(", ", keys(azurerm_app_configuration_key.config))}"
  }

  assert {
    condition     = alltrue([for k in keys(azurerm_app_configuration_key.config) : !can(regex("^[A-Z0-9]+(_[A-Z0-9]+)+$", k))])
    error_message = "A flat key would be published to the environment store. It belongs in the settings store."
  }

  assert {
    condition = alltrue([
      for k in azurerm_app_configuration_key.config :
      k.label == "Development" && k.content_type == "application/json" && can(keys(jsondecode(k.value)))
    ])
    error_message = "Every key must hold a JSON object and carry the environment label."
  }

  assert {
    condition     = alltrue([for f in azurerm_app_configuration_feature.feature : f.label == "Development" && !strcontains(f.name, ":")])
    error_message = "Feature flags must carry the environment label and have no colon in the name."
  }
}

run "platform_qa" {
  command = plan

  variables {
    env_name      = "QA"
    componentName = "platform"
  }

  assert {
    condition     = toset(keys(azurerm_app_configuration_key.config)) == toset(["AIAgent", "WebApi", "WebApp", "WebApp.Bff"])
    error_message = "Unexpected keys: ${join(", ", keys(azurerm_app_configuration_key.config))}"
  }

  assert {
    condition     = alltrue([for k in keys(azurerm_app_configuration_key.config) : !can(regex("^[A-Z0-9]+(_[A-Z0-9]+)+$", k))])
    error_message = "A flat key would be published to the environment store. It belongs in the settings store."
  }

  assert {
    condition = alltrue([
      for k in azurerm_app_configuration_key.config :
      k.label == "QA" && k.content_type == "application/json" && can(keys(jsondecode(k.value)))
    ])
    error_message = "Every key must hold a JSON object and carry the environment label."
  }

  assert {
    condition     = alltrue([for f in azurerm_app_configuration_feature.feature : f.label == "QA" && !strcontains(f.name, ":")])
    error_message = "Feature flags must carry the environment label and have no colon in the name."
  }
}

run "platform_staging" {
  command = plan

  variables {
    env_name      = "Staging"
    componentName = "platform"
  }

  assert {
    condition     = toset(keys(azurerm_app_configuration_key.config)) == toset(["WebApi"])
    error_message = "Unexpected keys: ${join(", ", keys(azurerm_app_configuration_key.config))}"
  }

  assert {
    condition     = alltrue([for k in keys(azurerm_app_configuration_key.config) : !can(regex("^[A-Z0-9]+(_[A-Z0-9]+)+$", k))])
    error_message = "A flat key would be published to the environment store. It belongs in the settings store."
  }

  assert {
    condition = alltrue([
      for k in azurerm_app_configuration_key.config :
      k.label == "Staging" && k.content_type == "application/json" && can(keys(jsondecode(k.value)))
    ])
    error_message = "Every key must hold a JSON object and carry the environment label."
  }

  assert {
    condition     = alltrue([for f in azurerm_app_configuration_feature.feature : f.label == "Staging" && !strcontains(f.name, ":")])
    error_message = "Feature flags must carry the environment label and have no colon in the name."
  }
}

run "platform_production" {
  command = plan

  variables {
    env_name      = "Production"
    componentName = "platform"
  }

  assert {
    condition     = toset(keys(azurerm_app_configuration_key.config)) == toset(["WebApi"])
    error_message = "Unexpected keys: ${join(", ", keys(azurerm_app_configuration_key.config))}"
  }

  assert {
    condition     = alltrue([for k in keys(azurerm_app_configuration_key.config) : !can(regex("^[A-Z0-9]+(_[A-Z0-9]+)+$", k))])
    error_message = "A flat key would be published to the environment store. It belongs in the settings store."
  }

  assert {
    condition = alltrue([
      for k in azurerm_app_configuration_key.config :
      k.label == "Production" && k.content_type == "application/json" && can(keys(jsondecode(k.value)))
    ])
    error_message = "Every key must hold a JSON object and carry the environment label."
  }

  assert {
    condition     = alltrue([for f in azurerm_app_configuration_feature.feature : f.label == "Production" && !strcontains(f.name, ":")])
    error_message = "Feature flags must carry the environment label and have no colon in the name."
  }
}
