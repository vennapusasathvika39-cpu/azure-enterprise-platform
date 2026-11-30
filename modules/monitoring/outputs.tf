
output "workspace_id" {
  value = azurerm_log_analytics_workspace.this.id
}

output "workspace_name" {
  value = azurerm_log_analytics_workspace.this.name
}

output "diagnostic_setting_id" {
  value = azurerm_monitor_diagnostic_setting.app_gateway.id
}
