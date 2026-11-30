
output "resource_group_name" {
  description = "Created resource group name"
  value       = azurerm_resource_group.main.name
}

output "resource_group_location" {
  description = "Azure region"
  value       = azurerm_resource_group.main.location
}

output "vnet_name" {
  value = module.network.vnet_name
}

output "vnet_id" {
  value = module.network.vnet_id
}

output "subnet_ids" {
  value = module.network.subnet_ids
}

output "app_service_url" {
  value = "https://${module.app_paas.default_hostname}"
}

output "app_service_name" {
  value = module.app_paas.app_service_name
}
