
resource "azurerm_log_analytics_workspace" "this" {
  name                = "law-order-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = 30

  tags = {
    Environment = var.environment
    Project     = "Order-Telemetry-Platform"
    ManagedBy   = "Terraform"
  }
}

data "azurerm_monitor_diagnostic_categories" "app_gateway" {
  resource_id = var.application_gateway_id
}

resource "azurerm_monitor_diagnostic_setting" "app_gateway" {
  name                       = "diag-agw-${var.environment}"
  target_resource_id         = var.application_gateway_id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id

  dynamic "enabled_log" {
    for_each = toset(data.azurerm_monitor_diagnostic_categories.app_gateway.log_category_types)

    content {
      category = enabled_log.value
    }
  }

  dynamic "enabled_metric" {
    for_each = toset(data.azurerm_monitor_diagnostic_categories.app_gateway.metrics)

    content {
      category = enabled_metric.value
    }
  }
}
