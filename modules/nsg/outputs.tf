output "app_nsg_id" {
  description = "ID of the application NSG"
  value       = azurerm_network_security_group.app.id
}

output "app_nsg_name" {
  description = "Name of the application NSG"
  value       = azurerm_network_security_group.app.name
}
