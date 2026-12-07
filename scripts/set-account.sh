#!/usr/bin/env bash
# Put your AWS account ID and GitHub username into the Terraform files
set -euo pipefail
cd "$(dirname "$0")/.."
ACC=$(aws sts get-caller-identity --query Account --output text | tr -d '\r')
read -rp "GitHub username: " GHUSER
sed -i "s/<ACCOUNT_ID>/$ACC/g" infra/app/backend.tf infra/bootstrap/backend.tf
sed -i "s#<GITHUB_USER>#$GHUSER#g" infra/bootstrap/variables.tf
grep -h "bucket\|default     = \"" infra/app/backend.tf infra/bootstrap/backend.tf infra/bootstrap/variables.tf
echo "Account $ACC and GitHub user $GHUSER set."
