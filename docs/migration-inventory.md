# Jenkins → GitHub Actions migration inventory

| Jenkins item | Current behaviour | GitHub Actions equivalent | Status |
|---|---|---|---|
| Trigger | Manual "Build Now" | `on: pull_request` / `push: main` / `workflow_dispatch` | Done |
| Agent | `agent any` (Jenkins controller with tools baked in) | `runs-on: ubuntu-latest` + setup actions | Done |
| Stage: Lint & Test | venv + ruff + pytest | `test` job: setup-python (pip cache), ruff, pytest | Done |
| Stage: Terraform Plan | init/validate/plan with access keys | `plan` job: OIDC, fmt -check, validate, plan -out, artifact | Done |
| Stage: Approve | `input` step | `environment: prod` with required reviewers | Done |
| Stage: Apply | apply tfplan + invoke | `apply` job: download plan, apply, smoke test | Done |
| Credentials | `aws-keys` (IAM user, long-lived keys) | OIDC → `github-actions-deploy` role (short-lived) | Done – keys to be deleted |
| Plugins | aws-credentials, credentials-binding, git | Marketplace actions (pinned major versions) + Dependabot | Done |
| Shared logic | Jenkinsfile per repo | Reusable workflow `_deploy.yml` (`workflow_call`) | Done |
| Concurrency | One executor | `concurrency: deploy-prod` | Done |

## Decisions log
- OIDC instead of copying keys into GitHub secrets – removes long-lived credentials.
- Apply the saved plan artefact – what was reviewed is what is deployed.
- Repo is public for the lab so environment protection rules work on a free plan.

## Cutover
1. Run both pipelines on the same commit – results match (tests pass, same plan, Lambda returns 200).
2. Disable the Jenkins job.
3. Delete the Jenkins `aws-keys` credential and the IAM access key.
4. Decommission Jenkins.
