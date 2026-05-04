###############################################################################
# Bootstrap Configuration — Azure
# Run this ONCE manually to create the Storage Account for Terraform state,
# a Service Principal for CI/CD, and OIDC federated credentials for
# GitHub Actions and/or Bitbucket Pipelines.
#
# Usage:
#   cd bootstrap
#   terraform init
#   terraform plan -var-file="bootstrap.tfvars"
#   terraform apply -var-file="bootstrap.tfvars"
#
# IMPORTANT: This bootstrap state is stored LOCALLY. Keep the .tfstate
# file safe (or migrate it to the Azure backend after first apply).
###############################################################################

terraform {
  required_version = ">= 1.7.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

provider "azuread" {}

data "azurerm_client_config" "current" {}

# ------------------------------------------------------------------------------
# Resource Group for Terraform State
# ------------------------------------------------------------------------------

resource "azurerm_resource_group" "tfstate" {
  name     = var.state_resource_group_name
  location = var.location

  tags = {
    ManagedBy = "terraform-bootstrap"
    Project   = var.project_name
  }
}

# ------------------------------------------------------------------------------
# Storage Account for Terraform State
# ------------------------------------------------------------------------------

resource "azurerm_storage_account" "tfstate" {
  name                            = var.state_storage_account_name
  resource_group_name             = azurerm_resource_group.tfstate.name
  location                        = azurerm_resource_group.tfstate.location
  account_tier                    = "Standard"
  account_replication_type        = "GRS"
  min_tls_version                 = "TLS1_2"
  shared_access_key_enabled       = true
  allow_nested_items_to_be_public = false

  blob_properties {
    versioning_enabled = true

    delete_retention_policy {
      days = 90
    }

    container_delete_retention_policy {
      days = 30
    }
  }

  tags = {
    ManagedBy = "terraform-bootstrap"
    Project   = var.project_name
  }
}

# One container per environment for state isolation
resource "azurerm_storage_container" "tfstate" {
  for_each = toset(var.environments)

  name                  = "tfstate-${each.key}"
  storage_account_id    = azurerm_storage_account.tfstate.id
  container_access_type = "private"
}

# ------------------------------------------------------------------------------
# Azure AD Application & Service Principal for CI/CD
# ------------------------------------------------------------------------------

resource "azuread_application" "terraform_cicd" {
  display_name = "${var.project_name}-terraform-cicd"
}

resource "azuread_service_principal" "terraform_cicd" {
  client_id = azuread_application.terraform_cicd.client_id
}

# Assign Contributor role on the subscription
resource "azurerm_role_assignment" "terraform_contributor" {
  scope                = "/subscriptions/${var.subscription_id}"
  role_definition_name = "Contributor"
  principal_id         = azuread_service_principal.terraform_cicd.object_id
}

# Storage Blob Data Contributor for state access
resource "azurerm_role_assignment" "terraform_storage" {
  scope                = azurerm_storage_account.tfstate.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azuread_service_principal.terraform_cicd.object_id
}

# ------------------------------------------------------------------------------
# OIDC Federated Credentials for GitHub Actions
# ------------------------------------------------------------------------------

resource "azuread_application_federated_identity_credential" "github" {
  for_each = var.create_github_oidc ? toset(var.environments) : toset([])

  application_id = azuread_application.terraform_cicd.id
  display_name   = "github-${each.key}"
  description    = "GitHub Actions OIDC for ${each.key} environment"
  audiences      = ["api://AzureADTokenExchange"]
  issuer         = "https://token.actions.githubusercontent.com"
  subject        = "repo:${var.github_org}/${var.github_repo}:environment:${each.key}"
}

# PR validation credential (not tied to a specific environment)
resource "azuread_application_federated_identity_credential" "github_pr" {
  count = var.create_github_oidc ? 1 : 0

  application_id = azuread_application.terraform_cicd.id
  display_name   = "github-pull-request"
  description    = "GitHub Actions OIDC for PR validation"
  audiences      = ["api://AzureADTokenExchange"]
  issuer         = "https://token.actions.githubusercontent.com"
  subject        = "repo:${var.github_org}/${var.github_repo}:pull_request"
}

# ------------------------------------------------------------------------------
# OIDC Federated Credentials for Bitbucket Pipelines (optional)
# ------------------------------------------------------------------------------

resource "azuread_application_federated_identity_credential" "bitbucket" {
  for_each = var.create_bitbucket_oidc ? toset(var.environments) : toset([])

  application_id = azuread_application.terraform_cicd.id
  display_name   = "bitbucket-${each.key}"
  description    = "Bitbucket Pipelines OIDC for ${each.key} environment"
  audiences      = ["api://AzureADTokenExchange"]
  issuer         = "https://api.bitbucket.org/2.0/workspaces/${var.bitbucket_workspace}/pipelines-config/identity/oidc"
  subject        = "${var.bitbucket_repo_uuid}:*:${each.key}"
}
