# 🏗️ Terraform Azure Infrastructure Scaffold

> A production-ready, opinionated Terraform scaffold for deploying Azure infrastructure across multiple environments — with four state backend options and pluggable CI/CD for both GitHub Actions and Bitbucket Pipelines.

[![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.7-844FBA?logo=terraform)](https://www.terraform.io/)
[![Azure](https://img.shields.io/badge/Azure-VNet%20%7C%20VM%20%7C%20NSG-0078D4?logo=microsoftazure)](https://azure.microsoft.com/)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

---

## 🎯 What This Solves

Most teams starting with Terraform on Azure struggle with the same questions: How should I organize my files? How do I keep Dev from breaking Prod? How do multiple developers work on the same infrastructure without corrupting state? How does `terraform apply` actually run in CI/CD?

This scaffold answers all of that with working code — not theory. It gives you:

- **Directory-based environment isolation** (Dev, QA, Staging, Prod) with shared reusable modules
- **Four state backend options** compared side-by-side with exact `backend.tf` configs
- **Pluggable CI/CD** with ready-to-use pipelines for GitHub Actions and Bitbucket Pipelines
- **One-command bootstrap** that sets up Azure Storage Account, Service Principal, and OIDC federated credentials
- **Concurrency protection** via blob lease locking + CI pipeline guards so multiple developers never collide

---

## 📁 Directory Structure

```
terraform-azure-infra/
│
├── ci-cd/                              # CI/CD pipelines (pick one)
│   ├── github-actions/                 # GitHub Actions workflows
│   │   ├── activate.sh                 #   → sets up .github/workflows/
│   │   ├── README.md
│   │   └── workflows/
│   │       ├── terraform-pr.yml        #   PR: fmt → validate → plan
│   │       ├── terraform-apply-dev.yml
│   │       ├── terraform-apply-qa.yml
│   │       ├── terraform-apply-staging.yml
│   │       └── terraform-apply-prod.yml
│   └── bitbucket/                      # Bitbucket Pipelines
│       ├── activate.sh                 #   → copies pipeline file to repo root
│       ├── README.md
│       └── bitbucket-pipelines.yml
│
├── bootstrap/                          # One-time Azure setup (run manually first)
│   ├── main.tf                         #   Storage Account, Service Principal, OIDC
│   ├── variables.tf
│   ├── outputs.tf
│   └── bootstrap.tfvars
│
├── modules/                            # Reusable, environment-agnostic modules
│   ├── vnet/                           #   VNet, subnets, NAT Gateway
│   ├── vm/                             #   Linux VM, managed identity, data disks
│   └── nsg/                            #   Network Security Group rules
│
├── environments/                       # Per-environment root configurations
│   ├── dev/                            #   10.0.0.0/16 — Standard_B2s
│   ├── qa/                             #   10.1.0.0/16 — Standard_B2s
│   ├── staging/                        #   10.2.0.0/16 — Standard_D2s_v5, NAT
│   └── prod/                           #   10.3.0.0/16 — Standard_D4s_v5, NAT
│
├── global/                             # Shared infra (Azure AD, DNS, Key Vault)
├── scripts/                            # Local helper scripts
├── .gitignore
└── README.md
```

Each environment directory contains six files: `main.tf` (module calls), `variables.tf` (declarations), `<env>.tfvars` (actual values), `outputs.tf` (exports), `backend.tf` (remote state config), and `providers.tf` (AzureRM provider).

---

## 🚀 Quick Start

### Step 1 — Choose a State Backend

Pick one of the [four backend options](#-state-backend-options) below.

### Step 2 — Bootstrap Azure (if using Azure Storage backend)

```bash
cd bootstrap
vim bootstrap.tfvars                          # Set subscription ID, storage account name
terraform init
terraform plan -var-file=bootstrap.tfvars
terraform apply -var-file=bootstrap.tfvars    # Creates Storage Account, SP, OIDC
```

### Step 3 — Activate CI/CD

```bash
./ci-cd/github-actions/activate.sh      # → Creates .github/workflows/
./ci-cd/bitbucket/activate.sh           # → Copies bitbucket-pipelines.yml to repo root
```

### Step 4 — Develop

```bash
cd environments/dev
terraform init                                # Initialize providers + backend
terraform fmt                                 # Auto-format HCL files
terraform validate                            # Check syntax and internal consistency
terraform plan -var-file=dev.tfvars           # Preview changes
terraform apply -var-file=dev.tfvars          # Create/update resources
```

---

## 🔄 Developer Workflow & Branching Strategy

```
main ──────────────────────────────── prod deployments (manual approval)
  └── staging ─────────────────────── staging deployments (manual gate)
       └── dev ────────────────────── dev deployments (auto-apply on merge)
            ├── feature/EPIC-001 ──── developer A (VM module)
            ├── feature/EPIC-002 ──── developer B (App Service)
            └── feature/EPIC-003 ──── developer C (AKS cluster)
```

```
1. Create feature branch       git checkout -b feature/EPIC-001-vm-module dev
2. Develop & test locally      terraform fmt → validate → plan -var-file=dev.tfvars
3. Push & create PR            CI runs: fmt -check → validate → plan
4. Team reviews & merges       CI auto-applies to dev environment
5. Promote through envs        dev → qa → staging → main
```

---

## 💾 State Backend Options

### Backend Comparison at a Glance

| Feature | Azure Storage | Azure Storage (enhanced) | HCP Terraform | Consul |
|---------|--------------|-------------------------|---------------|--------|
| State storage | Azure Blob | Azure Blob | HCP managed | Consul KV |
| Locking | Blob lease (built-in) | Blob lease (built-in) | HCP managed | Session-based |
| Min Terraform | Any | Any | 1.1+ | Any |
| Azure resources | Storage Account | Storage Account | None | None (or VM/AKS) |
| Cost | ~$0.02/GB/mo | Same | Free ≤ 500 resources | Self-hosted or HCP |
| Web UI | No | No | ✅ Yes | No |
| Cloud-agnostic | No (Azure) | No (Azure) | ✅ Yes | ✅ Yes |

---

### Option 1: Azure Storage — Standard Approach

The AzureRM backend stores state in Azure Blob Storage. **Locking is built-in** via blob leases — no separate locking resource needed (unlike AWS where you need DynamoDB). This is the simplest and most common option for Azure.

**Requirements:** Azure Storage Account with a blob container per environment. Created by `bootstrap/main.tf`.

```hcl
# environments/dev/backend.tf
terraform {
  backend "azurerm" {
    resource_group_name  = "rg-terraform-state"
    storage_account_name = "mycompanytfstate"
    container_name       = "tfstate-dev"
    key                  = "terraform.tfstate"
  }
}
```

```hcl
# environments/prod/backend.tf
terraform {
  backend "azurerm" {
    resource_group_name  = "rg-terraform-state"
    storage_account_name = "mycompanytfstate"
    container_name       = "tfstate-prod"
    key                  = "terraform.tfstate"
  }
}
```

Isolation comes from separate `container_name` per environment. Same storage account, different containers.

**How locking works:** When Terraform runs `plan` or `apply`, it acquires a blob lease on the state blob. If another process tries to acquire the same lease, Azure rejects it. The lease is released when the operation completes.

**Authentication options:**

```bash
# Option A: Azure CLI (local dev)
az login
terraform init

# Option B: Service Principal (CI/CD)
export ARM_CLIENT_ID="..."
export ARM_CLIENT_SECRET="..."
export ARM_TENANT_ID="..."
export ARM_SUBSCRIPTION_ID="..."
terraform init

# Option C: OIDC / Workload Identity (recommended for CI/CD)
export ARM_USE_OIDC=true
export ARM_CLIENT_ID="..."
export ARM_TENANT_ID="..."
export ARM_SUBSCRIPTION_ID="..."
terraform init
```

**Best for:** Most Azure teams. Built-in locking, simple setup, battle-tested.

---

### Option 2: Azure Storage with Snapshot-on-Change

Same as Option 1, but with `snapshot = true` enabled. Terraform automatically creates a blob snapshot before each state write, giving you point-in-time recovery beyond versioning.

```hcl
# environments/dev/backend.tf
terraform {
  backend "azurerm" {
    resource_group_name  = "rg-terraform-state"
    storage_account_name = "mycompanytfstate"
    container_name       = "tfstate-dev"
    key                  = "terraform.tfstate"
    snapshot             = true    # Creates snapshot before each write
  }
}
```

**Best for:** Production environments where you want granular rollback beyond blob versioning.

---

### Option 3: HCP Terraform (Terraform Cloud) — Managed Backend

Eliminates the need for Azure Storage entirely. HashiCorp manages state, locking, run history, and provides a web UI.

Uses the **CLI-driven workflow** with **one HCP workspace per environment directory**.

**No bootstrap needed** for state — no Storage Account required.

```hcl
# environments/dev/backend.tf
terraform {
  cloud {
    organization = "mycompany"

    workspaces {
      name = "azure-infra-dev"
    }
  }
}
```

```hcl
# environments/prod/backend.tf
terraform {
  cloud {
    organization = "mycompany"

    workspaces {
      name = "azure-infra-prod"
    }
  }
}
```

**Setup:**

1. Create HCP Terraform organization at [app.terraform.io](https://app.terraform.io)
2. Create workspaces: `azure-infra-dev`, `azure-infra-qa`, `azure-infra-staging`, `azure-infra-prod`
3. Set Working Directory per workspace: `environments/dev`, etc.
4. Add Azure credentials as workspace variables
5. Generate API token for CI/CD (`TF_API_TOKEN`)

```bash
terraform login
cd environments/dev
terraform init
terraform plan -var-file=dev.tfvars
```

**Best for:** Teams wanting managed state, audit trails, web UI for plan review.

---

### Option 4: HashiCorp Consul — Distributed KV Backend

Uses Consul's key-value store for state and session-based locking.

#### Option 4a: Self-Hosted Consul (VM or AKS)

```bash
# AKS — via Helm chart
helm repo add hashicorp https://helm.releases.hashicorp.com
helm install consul hashicorp/consul --set server.replicas=3
```

```hcl
# environments/dev/backend.tf
terraform {
  backend "consul" {
    address = "consul.internal.mycompany.com:8500"
    scheme  = "https"
    path    = "terraform/environments/dev/terraform.tfstate"
    lock    = true
    # Auth: use CONSUL_HTTP_TOKEN env var
  }
}
```

#### Option 4b: HCP Consul (Managed)

```hcl
terraform {
  backend "consul" {
    address = "your-cluster.consul.hashicorp.cloud"
    scheme  = "https"
    path    = "terraform/environments/dev/terraform.tfstate"
    lock    = true
  }
}
```

**Best for:** Organizations already running Consul, cloud-agnostic requirements, hybrid environments.

---

## ⚙️ CI/CD Setup

### GitHub Actions

```bash
./ci-cd/github-actions/activate.sh
```

**Required secrets:** `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`

| Trigger | Workflow | What Happens |
|---------|----------|-------------|
| PR created | `terraform-pr.yml` | `fmt -check` → `validate` → `plan` (PR comment) |
| Merge to `dev` | `terraform-apply-dev.yml` | `init` → `plan` → `apply -auto-approve` |
| Merge to `qa` | `terraform-apply-qa.yml` | `init` → `plan` → `apply -auto-approve` |
| Merge to `staging` | `terraform-apply-staging.yml` | `init` → `plan` → `apply` (reviewer gate) |
| Merge to `main` | `terraform-apply-prod.yml` | `plan` → manual approval → `apply` |

**Auth:** Azure OIDC Workload Identity Federation — no static client secrets.

---

### Bitbucket Pipelines

```bash
./ci-cd/bitbucket/activate.sh
```

**Required variables:** `ARM_CLIENT_ID`, `ARM_CLIENT_SECRET`, `ARM_TENANT_ID`, `ARM_SUBSCRIPTION_ID`

| Trigger | Pipeline Section | What Happens |
|---------|-----------------|-------------|
| PR created | `pull-requests` | `fmt -check` → `validate` → `plan` |
| Merge to `dev` | `branches: dev` | `validate` → `plan` → auto `apply` |
| Merge to `staging` | `branches: staging` | `validate` → `plan` → manual `apply` |
| Merge to `main` | `branches: main` | `validate` → `plan` → manual `apply` |

**Custom pipelines:** `plan-environment`, `drift-detection` (on-demand from Bitbucket UI).

---

## 🧩 Adding New Modules

```
modules/app-service/
├── main.tf
├── variables.tf
└── outputs.tf
```

Call from any environment's `main.tf`:

```hcl
module "web_app" {
  source              = "../../modules/app-service"
  environment         = var.environment
  resource_group_name = azurerm_resource_group.main.name
  app_service_plan_sku = var.app_service_sku
}
```

---

## 🔒 Security

- **OIDC auth** — Workload Identity Federation for GitHub Actions, no static secrets
- **Managed identity** — VMs use system-assigned managed identity, no credential management
- **Encrypted state** — Azure Storage encryption at rest with Microsoft-managed or customer-managed keys
- **Blob lease locking** — Built-in to the AzureRM backend, no separate resource needed
- **SSH key auth** — Password authentication disabled on all VMs
- **NSG rules** — Explicit allow-list CIDRs, no open 0.0.0.0/0 rules
- **Secrets out of code** — Sensitive values via Azure Key Vault, never in `.tfvars`

---

## 📄 License

MIT — use it, fork it, adapt it for your team.
