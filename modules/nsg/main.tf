###############################################################################
# Network Security Group Module
###############################################################################

resource "azurerm_network_security_group" "app" {
  name                = "${var.project_name}-${var.environment}-app-nsg"
  resource_group_name = var.resource_group_name
  location            = var.location

  # HTTP
  dynamic "security_rule" {
    for_each = length(var.allowed_http_cidrs) > 0 ? [1] : []
    content {
      name                       = "Allow-HTTP"
      priority                   = 100
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "80"
      source_address_prefixes    = var.allowed_http_cidrs
      destination_address_prefix = "*"
    }
  }

  # HTTPS
  dynamic "security_rule" {
    for_each = length(var.allowed_http_cidrs) > 0 ? [1] : []
    content {
      name                       = "Allow-HTTPS"
      priority                   = 110
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "443"
      source_address_prefixes    = var.allowed_http_cidrs
      destination_address_prefix = "*"
    }
  }

  # SSH (restricted)
  dynamic "security_rule" {
    for_each = length(var.allowed_ssh_cidrs) > 0 ? [1] : []
    content {
      name                       = "Allow-SSH"
      priority                   = 120
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "22"
      source_address_prefixes    = var.allowed_ssh_cidrs
      destination_address_prefix = "*"
    }
  }

  # Custom app port
  dynamic "security_rule" {
    for_each = var.app_port != null ? [1] : []
    content {
      name                       = "Allow-App-Port"
      priority                   = 130
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = tostring(var.app_port)
      source_address_prefixes    = var.allowed_http_cidrs
      destination_address_prefix = "*"
    }
  }

  tags = {
    Environment = var.environment
    Project     = var.project_name
  }
}
