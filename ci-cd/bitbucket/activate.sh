#!/bin/bash
###############################################################################
# Activate Bitbucket Pipelines CI/CD — Azure
###############################################################################

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"

echo "=== Activating Bitbucket Pipelines CI/CD (Azure) ==="
cp "${SCRIPT_DIR}/bitbucket-pipelines.yml" "${REPO_ROOT}/bitbucket-pipelines.yml"

echo "Copied bitbucket-pipelines.yml to repo root."
echo ""
echo "Next steps:"
echo "  1. Enable Pipelines: Repository Settings → Pipelines → Settings"
echo "  2. Add repository variables:"
echo "     - ARM_CLIENT_ID        (secured)"
echo "     - ARM_CLIENT_SECRET    (secured)"
echo "     - ARM_TENANT_ID"
echo "     - ARM_SUBSCRIPTION_ID"
echo "  3. Create deployment environments: dev, qa, staging, prod"
echo "  4. Add required reviewers for staging and prod"
