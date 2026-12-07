# Runbook – CI/CD (GitHub Actions)

- PR to main: test + plan (no apply). Review the plan in the job log.
- Merge to main: test + plan, then apply waits for approval in environment "prod".
- Approve: Actions → run → Review deployments → prod → Approve.
- Rollback: revert the commit on main → pipeline redeploys the previous version.
- Credentials: none stored. OIDC role github-actions-deploy (trust limited to this repo).
- AccessDenied in plan/apply: check trust policy `sub` (repo name), role permissions, region, secret AWS_ROLE_ARN.
- New repo onboarding: add a ci.yml calling _deploy.yml, add the repo to the role trust policy.
