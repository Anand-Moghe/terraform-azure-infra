#!/bin/bash
set -euo pipefail
ENV="${1:?Usage: $0 <environment> (dev|qa|staging|prod)}"
ENV_DIR="environments/${ENV}"
[ ! -d "${ENV_DIR}" ] && echo "ERROR: '${ENV_DIR}' not found." && exit 1

if [ "${ENV}" = "prod" ]; then
  echo "WARNING: You are about to apply to PRODUCTION."
  read -p "Type 'yes' to confirm: " CONFIRM
  [ "${CONFIRM}" != "yes" ] && echo "Aborted." && exit 1
fi

echo "=== Terraform Apply: ${ENV} (Azure) ==="
cd "${ENV_DIR}"
terraform init -input=false
terraform plan -var-file="${ENV}.tfvars" -input=false -out=tfplan
terraform apply -input=false tfplan
rm -f tfplan
echo "=== Apply complete for ${ENV} ==="
