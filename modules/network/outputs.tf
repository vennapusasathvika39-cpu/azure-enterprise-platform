
output "vnet_id" {
  description = "Virtual network resource ID"
  value       = azurerm_virtual_network.this.id
}

output "vnet_name" {
  description = "Virtual network name"
  value       = azurerm_virtual_network.this.name
}

output "subnet_ids" {
  description = "Map of subnet names and IDs"
  value = {
    for name, subnet in azurerm_subnet.this :
    name => subnet.id
  }
}

output "nsg_ids" {
  description = "Network security group IDs"
  value = {
    web = azurerm_network_security_group.web.id
    app = azurerm_network_security_group.app.id
    db  = azurerm_network_security_group.db.id
  }
}
