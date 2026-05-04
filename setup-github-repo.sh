#!/bin/bash
set -euo pipefail
REPO_NAME="terraform-azure-infra"
DESCRIPTION="Production-ready Terraform Azure scaffold with multi-backend support and dual CI/CD (GitHub Actions + Bitbucket Pipelines)"

echo "=== Creating GitHub Repository: ${REPO_NAME} ==="
if ! command -v gh &> /dev/null; then
  echo "GitHub CLI (gh) not found. Create the repo manually, then run:"
  echo "  git remote add origin https://github.com/YOUR_USERNAME/${REPO_NAME}.git"
  echo "  git push -u origin main"
  exit 1
fi

gh repo create "${REPO_NAME}" --public --description "${DESCRIPTION}" --source=. --remote=origin --push
echo "=== Repository created and pushed ==="
