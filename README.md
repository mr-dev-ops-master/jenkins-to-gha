# Project 2 – Jenkins to GitHub Actions Migration

Legacy: Jenkins pipeline using stored AWS access keys.
Target: GitHub Actions reusable YAML workflows, OIDC to AWS (no keys), saved Terraform plans, prod approval.

## Layout
- app/                 Python Lambda (the thing being built and deployed)
- tests/               pytest unit tests
- infra/bootstrap/     ONE-TIME (run from your laptop): deploy policy, GitHub OIDC provider + role, legacy Jenkins IAM user
- infra/app/           the Lambda – deployed by Jenkins (before) and GitHub Actions (after)
- jenkins/             custom Jenkins image (python, terraform, aws cli) + Jenkinsfile docs
- Jenkinsfile          the legacy pipeline
- .github/workflows/   _deploy.yml (reusable) + ci.yml (caller) + lint.yml
- scripts/             helper scripts (Git Bash)
- docs/                migration inventory, runbook

## Order (see the DOCX guide, Project 2)
1. ./scripts/set-account.sh                 # put your account ID + GitHub user/repo into the files
2. ./scripts/test-local.sh                  # lint + tests locally
3. Create a PUBLIC GitHub repo "jenkins-to-gha" and push (no secrets in it)
4. ./scripts/bootstrap.sh                   # OIDC provider, GitHub role, Jenkins legacy user
5. ./scripts/jenkins-up.sh                  # legacy Jenkins on http://localhost:8080
6. Run the Jenkins pipeline (Plan -> Approve -> Apply)
7. Create GitHub environment "prod" with required reviewer; push -> Actions deploys
8. Compare, then decommission Jenkins + delete the access key
9. ./scripts/teardown.sh

Cost: Lambda/IAM/S3 are pennies or free tier.
