#!/usr/bin/env bash
# Destroy everything for Project 2
set -euo pipefail
cd "$(dirname "$0")/.."
terraform -chdir=infra/app init -input=false >/dev/null
terraform -chdir=infra/app destroy
for k in $(aws iam list-access-keys --user-name jenkins-legacy --query 'AccessKeyMetadata[].AccessKeyId' --output text 2>/dev/null | tr -d '\r'); do
  aws iam delete-access-key --user-name jenkins-legacy --access-key-id "$k" && echo "Deleted key $k"
done
terraform -chdir=infra/bootstrap destroy
docker rm -f jenkins 2>/dev/null || true
docker volume rm jenkins_home 2>/dev/null || true
rm -f jenkins-access-key.txt
echo "Done."
