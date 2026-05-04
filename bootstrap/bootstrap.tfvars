# =============================================================================
# Bootstrap Configuration Values — Azure
# Update these values for your organization before running terraform apply
# =============================================================================

subscription_id            = "00000000-0000-0000-0000-000000000000"   # Your Azure subscription ID
location                   = "eastus"
project_name               = "azure-infra"
state_resource_group_name  = "rg-terraform-state"
state_storage_account_name = "mycompanytfstate"     # Must be globally unique, 3-24 chars, lowercase alphanumeric
environments               = ["dev", "qa", "staging", "prod"]

# GitHub Actions OIDC
create_github_oidc = true
github_org         = "your-github-org"
github_repo        = "terraform-azure-infra"

# Bitbucket OIDC (set to true and fill UUIDs if using Bitbucket)
create_bitbucket_oidc = false
bitbucket_workspace   = ""
bitbucket_repo_uuid   = ""
