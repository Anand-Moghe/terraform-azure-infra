output "resource_group_name" {
  value = azurerm_resource_group.main.name
}

output "vnet_id" {
  value = module.vnet.vnet_id
}

output "public_subnet_ids" {
  value = module.vnet.public_subnet_ids
}

output "private_subnet_ids" {
  value = module.vnet.private_subnet_ids
}

output "app_server_private_ip" {
  value = module.app_server.private_ip
}

output "app_nsg_id" {
  value = module.nsg.app_nsg_id
}
