# =============================================================================
# Remote State Backend — Azure Storage
# State is stored in Azure Blob Storage with native blob lease locking.
# The Storage Account is created by the bootstrap configuration.
# =============================================================================

terraform {
  backend "azurerm" {
    resource_group_name  = "rg-terraform-state"
    storage_account_name = "mycompanytfstate"
    container_name       = "tfstate-dev"
    key                  = "terraform.tfstate"
  }
}
