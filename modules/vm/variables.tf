variable "vm_name" {
  type        = string
  description = "Logical name for the VM (used in resource naming)"
}

variable "vm_size" {
  type        = string
  description = "Azure VM size (e.g., Standard_B2s, Standard_D4s_v5)"
  default     = "Standard_B2s"
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID to place the VM in"
}

variable "nsg_id" {
  type        = string
  description = "Network Security Group ID to associate with the NIC"
  default     = null
}

variable "public_ip_id" {
  type        = string
  description = "Public IP ID to attach (null for private-only)"
  default     = null
}

variable "resource_group_name" {
  type        = string
  description = "Resource group name"
}

variable "location" {
  type        = string
  description = "Azure region"
}

variable "environment" {
  type        = string
  description = "Environment name"
}

variable "project_name" {
  type        = string
  description = "Project name for resource naming"
}

variable "admin_username" {
  type        = string
  description = "Admin username for the VM"
  default     = "azureadmin"
}

variable "ssh_public_key" {
  type        = string
  description = "SSH public key for admin access"
}

variable "os_disk_size_gb" {
  type        = number
  description = "OS disk size in GB"
  default     = 30
}

variable "os_disk_type" {
  type        = string
  description = "OS disk storage type (Standard_LRS, Premium_LRS, StandardSSD_LRS)"
  default     = "StandardSSD_LRS"
}

variable "image_publisher" {
  type    = string
  default = "Canonical"
}

variable "image_offer" {
  type    = string
  default = "ubuntu-24_04-lts"
}

variable "image_sku" {
  type    = string
  default = "server"
}

variable "image_version" {
  type    = string
  default = "latest"
}

variable "custom_data" {
  type        = string
  description = "Base64-encoded custom data / cloud-init script"
  default     = null
}

variable "data_disks" {
  type = list(object({
    name                 = string
    size_gb              = number
    lun                  = number
    storage_account_type = string
    caching              = string
  }))
  description = "Additional data disks to attach"
  default     = []
}

variable "extra_tags" {
  type        = map(string)
  description = "Additional tags"
  default     = {}
}
