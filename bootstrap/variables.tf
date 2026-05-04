variable "subscription_id" {
  type        = string
  description = "Azure Subscription ID"
}

variable "location" {
  type        = string
  description = "Azure region for state resources"
  default     = "eastus"
}

variable "project_name" {
  type        = string
  description = "Project name used for naming and tagging"
}

variable "state_resource_group_name" {
  type        = string
  description = "Resource group name for Terraform state resources"
  default     = "rg-terraform-state"
}

variable "state_storage_account_name" {
  type        = string
  description = "Globally unique storage account name for Terraform state (3-24 chars, lowercase alphanumeric only)"
}

variable "environments" {
  type        = list(string)
  description = "List of environments to create state containers for"
  default     = ["dev", "qa", "staging", "prod"]
}

variable "github_org" {
  type        = string
  description = "GitHub organization or username"
  default     = ""
}

variable "github_repo" {
  type        = string
  description = "GitHub repository name"
  default     = ""
}

variable "create_github_oidc" {
  type        = bool
  description = "Create OIDC federated credentials for GitHub Actions"
  default     = true
}

variable "create_bitbucket_oidc" {
  type        = bool
  description = "Create OIDC federated credentials for Bitbucket Pipelines"
  default     = false
}

variable "bitbucket_workspace" {
  type        = string
  description = "Bitbucket workspace UUID"
  default     = ""
}

variable "bitbucket_repo_uuid" {
  type        = string
  description = "Bitbucket repository UUID"
  default     = ""
}
