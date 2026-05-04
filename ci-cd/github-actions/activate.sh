#!/bin/bash
###############################################################################
# Activate GitHub Actions CI/CD — Azure
###############################################################################

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
TARGET_DIR="${REPO_ROOT}/.github/workflows"

echo "=== Activating GitHub Actions CI/CD (Azure) ==="
mkdir -p "${TARGET_DIR}"
cp "${SCRIPT_DIR}/workflows/"*.yml "${TARGET_DIR}/"

echo "Copied workflow files:"
ls -1 "${TARGET_DIR}/"
echo ""
echo "Next steps:"
echo "  1. Add GitHub secrets: AZURE_CLIENT_ID, AZURE_TENANT_ID, AZURE_SUBSCRIPTION_ID"
echo "  2. Create GitHub Environments: dev, qa, staging, prod"
echo "  3. Add required reviewers to staging and prod environments"
echo "  4. Commit and push .github/workflows/"
echo "  5. Verify OIDC federated credentials exist (run bootstrap if not)"
