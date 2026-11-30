
# PostgreSQL Private DNS Zone ID
output "postgres_private_dns_zone_id" {
  value = azurerm_private_dns_zone.postgres.id
}

# PostgreSQL Private DNS Zone Name
output "postgres_private_dns_zone_name" {
  value = azurerm_private_dns_zone.postgres.name
}

# PostgreSQL Virtual Network Link ID
output "postgres_vnet_link_id" {
  value = azurerm_private_dns_zone_virtual_network_link.postgres.id
}

# PostgreSQL Server Hostname
output "postgres_fqdn" {
  description = "Fully qualified domain name of PostgreSQL server"
  value       = try(azurerm_postgresql_flexible_server.postgres[0].fqdn, null)
}
# Storage Account ID
output "storage_account_id" {
  description = "ID of the Storage Account"
  value       = azurerm_storage_account.storage.id
}

# Storage Account name
output "storage_account_name" {
  description = "Name of the Storage Account"
  value       = azurerm_storage_account.storage.name
}