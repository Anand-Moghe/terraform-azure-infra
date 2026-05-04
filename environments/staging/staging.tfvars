# =============================================================================
# Staging Environment Values — Azure
# =============================================================================

subscription_id      = "00000000-0000-0000-0000-000000000000"
location             = "eastus"
environment          = "staging"
project_name         = "azure-infra"
vnet_cidr            = "10.2.0.0/16"
public_subnet_cidrs  = ["10.2.1.0/24", "10.2.2.0/24"]
private_subnet_cidrs = ["10.2.10.0/24", "10.2.11.0/24"]
enable_nat_gateway   = true
vm_size              = "Standard_D2s_v5"
ssh_public_key       = "ssh-rsa AAAA..."
os_disk_size_gb      = 50
allowed_http_cidrs   = ["10.2.0.0/16"]
allowed_ssh_cidrs    = ["10.2.0.0/16"]
app_port             = 8080
