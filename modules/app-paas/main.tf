
resource "azurerm_service_plan" "this" {
  name                = var.service_plan_name
  resource_group_name = var.resource_group_name
  location            = var.location

  os_type  = "Linux"
  sku_name = var.sku_name

  tags = {
    ENVIRONMENT = var.environment
    Project     = "Order-Telemetry-Platform"
  }
}

resource "azurerm_linux_web_app" "this" {
  name                = var.app_name
  resource_group_name = var.resource_group_name
  location            = var.location
  service_plan_id     = azurerm_service_plan.this.id

  https_only = true
  identity {
    type = "SystemAssigned"
  }

  virtual_network_subnet_id = var.integration_subnet_id

  site_config {
    minimum_tls_version = "1.2"
    ftps_state          = "Disabled"
    app_command_line    = "gunicorn --bind=0.0.0.0:8000 app:app"

    application_stack {
      python_version = "3.12"
    }
  }

  logs {
    detailed_error_messages = true
    failed_request_tracing  = true

    application_logs {
      file_system_level = "Information"
    }
  }



  app_settings = merge(
    {
      "ENVIRONMENT"                  = var.environment
      ENABLE_ORYX_BUILD              = "true"
      SCM_DO_BUILD_DURING_DEPLOYMENT = "true"
      STORAGE_ACCOUNT_NAME           = var.storage_account_name

      "WEBSITE_SKIP_RUNNING_KUDUAGENT" = "false"
      "KEY_VAULT_URL"                  = replace(var.key_vault_secret_uri, "/secrets/.*$", "")
    },
    var.db_host != null ? {
      "DB_HOST"     = var.db_host
      "DB_PORT"     = var.db_port
      "DB_NAME"     = var.db_name
      "DB_USER"     = var.db_user
      "DB_PASSWORD" = "@Microsoft.KeyVault(SecretUri=${var.key_vault_secret_uri})"
    } : {}
  )

  tags = {
    Environment = var.environment
    Project     = "Order-Telemetry-Platform"
  }
  lifecycle {
    ignore_changes = [app_settings]
  }
}
