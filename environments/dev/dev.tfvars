# =============================================================================
# Dev Environment Values — Azure
# =============================================================================

subscription_id      = "00000000-0000-0000-0000-000000000000"
location             = "eastus"
environment          = "dev"
project_name         = "azure-infra"
vnet_cidr            = "10.0.0.0/16"
public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]
enable_nat_gateway   = false
vm_size              = "Standard_B2s"
ssh_public_key       = "ssh-rsa AAAA..."       # Replace with your public key
os_disk_size_gb      = 30
allowed_http_cidrs   = ["10.0.0.0/16"]
allowed_ssh_cidrs    = ["10.0.0.0/16"]
app_port             = 8080
