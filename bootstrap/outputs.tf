output "storage_account_name" {
  description = "Storage account name for Terraform state"
  value       = azurerm_storage_account.tfstate.name
}

output "resource_group_name" {
  description = "Resource group containing state resources"
  value       = azurerm_resource_group.tfstate.name
}

output "container_names" {
  description = "State container names per environment"
  value       = { for env, container in azurerm_storage_container.tfstate : env => container.name }
}

output "client_id" {
  description = "Application (client) ID for CI/CD"
  value       = azuread_application.terraform_cicd.client_id
}

output "tenant_id" {
  description = "Azure AD tenant ID"
  value       = data.azurerm_client_config.current.tenant_id
}

output "subscription_id" {
  description = "Azure subscription ID"
  value       = var.subscription_id
}
