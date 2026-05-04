# GitHub Actions CI/CD — Azure

## Files

```
github-actions/
├── activate.sh
├── README.md
└── workflows/
    ├── terraform-pr.yml                # PR validation: fmt → validate → plan
    ├── terraform-apply-dev.yml         # Auto-apply on merge to dev
    ├── terraform-apply-qa.yml          # Apply on merge to qa
    ├── terraform-apply-staging.yml     # Apply on merge to staging
    └── terraform-apply-prod.yml        # Apply on merge to main (manual approval)
```

## Setup

1. Run `./ci-cd/github-actions/activate.sh`
2. Add repository secrets:
   - `AZURE_CLIENT_ID` — Service Principal / App Registration client ID
   - `AZURE_TENANT_ID` — Azure AD tenant ID
   - `AZURE_SUBSCRIPTION_ID` — Target Azure subscription
3. Create GitHub Environments: `dev`, `qa`, `staging`, `prod`
4. Add required reviewers to `prod` (and optionally `staging`)
5. Ensure bootstrap has been applied to create OIDC federated credentials

## Auth

Uses Azure OIDC Workload Identity Federation — no static client secrets. GitHub Actions presents a JWT to Azure AD, which validates it against the federated credential configured on the App Registration. The `ARM_USE_OIDC: true` environment variable tells the AzureRM provider to use this flow.

## Concurrency

Each environment has a `concurrency` group (`terraform-dev`, `terraform-prod`, etc.) ensuring only one `apply` runs at a time. Combined with Azure Storage blob lease locking, concurrent state modifications are impossible.
