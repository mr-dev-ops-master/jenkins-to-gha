#!/usr/bin/env bash
# ONE-TIME: deploy policy, GitHub OIDC provider + role, legacy Jenkins user + access key
set -euo pipefail
cd "$(dirname "$0")/.."
terraform -chdir=infra/bootstrap init -input=false
terraform -chdir=infra/bootstrap plan -out=tfplan
terraform -chdir=infra/bootstrap apply tfplan
echo
echo "GitHub role ARN (add as repo secret AWS_ROLE_ARN):"
terraform -chdir=infra/bootstrap output -raw github_role_arn; echo
echo
echo "Creating LEGACY access key for Jenkins (this is the risk we are migrating away from)..."
aws iam create-access-key --user-name jenkins-legacy \
  --query 'AccessKey.[AccessKeyId,SecretAccessKey]' --output text | tr -d '\r' > jenkins-access-key.txt
echo "Saved to jenkins-access-key.txt (git-ignored). Paste into Jenkins credential 'aws-keys', then DELETE the file."
