###############################################################################
# VM Module
# Creates Azure Linux Virtual Machines with managed identity,
# managed disks, and optional data disks.
###############################################################################

# ------------------------------------------------------------------------------
# Network Interface
# ------------------------------------------------------------------------------

resource "azurerm_network_interface" "main" {
  name                = "${var.project_name}-${var.environment}-${var.vm_name}-nic"
  resource_group_name = var.resource_group_name
  location            = var.location

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = var.public_ip_id
  }

  tags = {
    Environment = var.environment
    Project     = var.project_name
  }
}

# Associate NIC with NSG
resource "azurerm_network_interface_security_group_association" "main" {
  count = var.nsg_id != null ? 1 : 0

  network_interface_id      = azurerm_network_interface.main.id
  network_security_group_id = var.nsg_id
}

# ------------------------------------------------------------------------------
# Linux Virtual Machine
# ------------------------------------------------------------------------------

resource "azurerm_linux_virtual_machine" "main" {
  name                            = "${var.project_name}-${var.environment}-${var.vm_name}"
  resource_group_name             = var.resource_group_name
  location                        = var.location
  size                            = var.vm_size
  admin_username                  = var.admin_username
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.main.id]

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key
  }

  os_disk {
    name                 = "${var.project_name}-${var.environment}-${var.vm_name}-osdisk"
    caching              = "ReadWrite"
    storage_account_type = var.os_disk_type
    disk_size_gb         = var.os_disk_size_gb
  }

  source_image_reference {
    publisher = var.image_publisher
    offer     = var.image_offer
    sku       = var.image_sku
    version   = var.image_version
  }

  # System-assigned managed identity (no credentials to manage)
  identity {
    type = "SystemAssigned"
  }

  custom_data = var.custom_data

  tags = merge(
    {
      Name        = "${var.project_name}-${var.environment}-${var.vm_name}"
      Environment = var.environment
    },
    var.extra_tags
  )

  lifecycle {
    ignore_changes = [custom_data]
  }
}

# ------------------------------------------------------------------------------
# Additional Data Disks
# ------------------------------------------------------------------------------

resource "azurerm_managed_disk" "data" {
  for_each = { for disk in var.data_disks : disk.name => disk }

  name                 = "${var.project_name}-${var.environment}-${var.vm_name}-${each.key}"
  resource_group_name  = var.resource_group_name
  location             = var.location
  storage_account_type = each.value.storage_account_type
  disk_size_gb         = each.value.size_gb
  create_option        = "Empty"

  tags = {
    Environment = var.environment
    Project     = var.project_name
  }
}

resource "azurerm_virtual_machine_data_disk_attachment" "data" {
  for_each = { for disk in var.data_disks : disk.name => disk }

  managed_disk_id    = azurerm_managed_disk.data[each.key].id
  virtual_machine_id = azurerm_linux_virtual_machine.main.id
  lun                = each.value.lun
  caching            = each.value.caching
}
