# =============================================================================
# Production Environment Values — Azure
# =============================================================================

subscription_id      = "00000000-0000-0000-0000-000000000000"
location             = "eastus"
environment          = "prod"
project_name         = "azure-infra"
vnet_cidr            = "10.3.0.0/16"
public_subnet_cidrs  = ["10.3.1.0/24", "10.3.2.0/24", "10.3.3.0/24"]
private_subnet_cidrs = ["10.3.10.0/24", "10.3.11.0/24", "10.3.12.0/24"]
enable_nat_gateway   = true
vm_size              = "Standard_D4s_v5"
ssh_public_key       = "ssh-rsa AAAA..."
os_disk_size_gb      = 100
allowed_http_cidrs   = ["10.3.0.0/16"]
allowed_ssh_cidrs    = ["10.3.0.0/16"]
app_port             = 8080
