#!/bin/bash
set -euo pipefail
ENV="${1:?Usage: $0 <environment> (dev|qa|staging|prod)}"
ENV_DIR="environments/${ENV}"
[ ! -d "${ENV_DIR}" ] && echo "ERROR: '${ENV_DIR}' not found." && exit 1

echo "=== Terraform Plan: ${ENV} (Azure) ==="
cd "${ENV_DIR}"
terraform init -input=false
terraform fmt -check
terraform validate
terraform plan -var-file="${ENV}.tfvars" -input=false
echo "=== Plan complete for ${ENV} ==="
