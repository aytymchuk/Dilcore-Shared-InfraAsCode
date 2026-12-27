resource "azurerm_container_app" "web_spa_bff" {
  name                         = local.web_spa_bff_app_name
  container_app_environment_id = var.container_app_env_id
  resource_group_name          = azurerm_resource_group.resourceGroup.name
  revision_mode                = var.revision_mode

  identity {
    type = var.app_identity_type
  }

  template {
    container {
      name   = var.web_spa_bff_name
      image  = var.image_name # Placeholder, usually updated via CI/CD
      cpu    = var.web_spa_bff_container_cpu
      memory = var.web_spa_bff_container_memory

      env {
        name  = "AppConfigEndpoint"
        value = var.app_config_endpoint
      }
      # "Development" makes the BFF forward every page to a local Vite dev server.
      env {
        name  = "ASPNETCORE_ENVIRONMENT"
        value = coalesce(var.web_spa_bff_dotnet_env_name, var.dotnet_env_name)
      }
      env {
        name  = "ASPNETCORE_HTTP_PORTS"
        value = "8080"
      }
      # TLS ends at the ingress, so the app needs X-Forwarded-Proto to send HSTS.
      env {
        name  = "ASPNETCORE_FORWARDEDHEADERS_ENABLED"
        value = "true"
      }

      liveness_probe {
        transport = "HTTP"
        port      = 8080
        path      = "/health"
      }

      readiness_probe {
        transport = "HTTP"
        port      = 8080
        path      = "/health"
      }
    }

    min_replicas = 0
    max_replicas = 1
  }

  ingress {
    target_port      = 8080
    external_enabled = true
    traffic_weight {
      percentage      = 100
      label           = "blue"
      latest_revision = true
    }
  }

  lifecycle {
    ignore_changes = [
      template[0].container[0].image
    ]
  }

  tags = var.tags
}

resource "azurerm_role_assignment" "web_spa_bff_appconfig_access" {
  scope                = var.app_config_id
  role_definition_name = "App Configuration Data Reader"
  principal_id         = azurerm_container_app.web_spa_bff.identity[0].principal_id

  depends_on = [
    azurerm_container_app.web_spa_bff
  ]
}
