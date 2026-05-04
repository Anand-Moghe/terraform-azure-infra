terraform {
  backend "azurerm" {
    resource_group_name  = "rg-terraform-state"
    storage_account_name = "mycompanytfstate"
    container_name       = "tfstate-qa"
    key                  = "terraform.tfstate"
  }
}
