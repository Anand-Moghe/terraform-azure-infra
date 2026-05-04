# =============================================================================
# QA Environment Values — Azure
# =============================================================================

subscription_id      = "00000000-0000-0000-0000-000000000000"
location             = "eastus"
environment          = "qa"
project_name         = "azure-infra"
vnet_cidr            = "10.1.0.0/16"
public_subnet_cidrs  = ["10.1.1.0/24", "10.1.2.0/24"]
private_subnet_cidrs = ["10.1.10.0/24", "10.1.11.0/24"]
enable_nat_gateway   = false
vm_size              = "Standard_B2s"
ssh_public_key       = "ssh-rsa AAAA..."
os_disk_size_gb      = 30
allowed_http_cidrs   = ["10.1.0.0/16"]
allowed_ssh_cidrs    = ["10.1.0.0/16"]
app_port             = 8080
