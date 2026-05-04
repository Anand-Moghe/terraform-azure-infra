###############################################################################
# Dev Environment Root Configuration — Azure
###############################################################################

# ------------------------------------------------------------------------------
# Resource Group for this environment
# ------------------------------------------------------------------------------

resource "azurerm_resource_group" "main" {
  name     = "${var.project_name}-${var.environment}-rg"
  location = var.location

  tags = {
    Environment = var.environment
    Project     = var.project_name
  }
}

# ------------------------------------------------------------------------------
# VNet
# ------------------------------------------------------------------------------

module "vnet" {
  source = "../../modules/vnet"

  vnet_cidr            = var.vnet_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  resource_group_name  = azurerm_resource_group.main.name
  location             = var.location
  environment          = var.environment
  project_name         = var.project_name
  enable_nat_gateway   = var.enable_nat_gateway
}

# ------------------------------------------------------------------------------
# Network Security Groups
# ------------------------------------------------------------------------------

module "nsg" {
  source = "../../modules/nsg"

  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  environment         = var.environment
  project_name        = var.project_name
  allowed_http_cidrs  = var.allowed_http_cidrs
  allowed_ssh_cidrs   = var.allowed_ssh_cidrs
  app_port            = var.app_port
}

# ------------------------------------------------------------------------------
# VM — Application Server
# ------------------------------------------------------------------------------

module "app_server" {
  source = "../../modules/vm"

  vm_name             = "app-server"
  vm_size             = var.vm_size
  subnet_id           = module.vnet.private_subnet_ids[0]
  nsg_id              = module.nsg.app_nsg_id
  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  environment         = var.environment
  project_name        = var.project_name
  ssh_public_key      = var.ssh_public_key
  os_disk_size_gb     = var.os_disk_size_gb

  extra_tags = {
    Role = "application"
    Team = "platform"
  }
}
