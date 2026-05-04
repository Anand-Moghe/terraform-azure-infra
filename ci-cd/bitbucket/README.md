# Bitbucket Pipelines CI/CD — Azure

## Files

```
bitbucket/
├── activate.sh
├── README.md
└── bitbucket-pipelines.yml
```

## Setup

1. Run `./ci-cd/bitbucket/activate.sh`
2. Enable Pipelines in repository settings
3. Add repository variables:
   - `ARM_CLIENT_ID` (secured)
   - `ARM_CLIENT_SECRET` (secured)
   - `ARM_TENANT_ID`
   - `ARM_SUBSCRIPTION_ID`
4. Create deployment environments: `dev`, `qa`, `staging`, `prod`
5. Add required reviewers for `staging` and `prod`

## Auth

Set Azure Service Principal credentials as secured Bitbucket repository variables. The AzureRM Terraform provider reads `ARM_CLIENT_ID`, `ARM_CLIENT_SECRET`, `ARM_TENANT_ID`, and `ARM_SUBSCRIPTION_ID` automatically from environment variables.

For OIDC (keyless auth), configure federated credentials on the Azure AD App Registration using `bootstrap/main.tf` with `create_bitbucket_oidc = true`.

## Concurrency

Bitbucket deployment environments natively enforce one deployment at a time. Combined with Azure Storage blob lease locking on state, concurrent `apply` operations are impossible.
