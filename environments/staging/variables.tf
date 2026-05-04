variable "subscription_id" {
  type        = string
  description = "Azure Subscription ID"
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

variable "vnet_cidr" {
  type        = string
  description = "Address space for the VNet"
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for public subnets"
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for private subnets"
}

variable "enable_nat_gateway" {
  type        = bool
  description = "Enable NAT Gateway for private subnets"
  default     = false
}

variable "vm_size" {
  type        = string
  description = "Azure VM size"
}

variable "ssh_public_key" {
  type        = string
  description = "SSH public key for VM access"
}

variable "os_disk_size_gb" {
  type        = number
  description = "OS disk size in GB"
  default     = 30
}

variable "allowed_http_cidrs" {
  type        = list(string)
  description = "CIDRs allowed for HTTP/HTTPS"
  default     = []
}

variable "allowed_ssh_cidrs" {
  type        = list(string)
  description = "CIDRs allowed for SSH"
  default     = []
}

variable "app_port" {
  type        = number
  description = "Custom application port"
  default     = null
}
