# CI/CD setup (GitHub Actions)

Workflows: `ci.yml` (validate + plan on PR), `deploy.yml` (plan then apply), `destroy.yml` (confirmed teardown), `security.yml` (Trivy + Gitleaks)

## 1. Repository secrets (Settings -> Secrets and variables -> Actions)

| Secret | Value |
|---|---|
| `DB_PASSWORD` | the RDS admin password (12+ chars, no `/ @ " ` or space) |
| `AWS_ACCESS_KEY_ID` | AWS Academy *AWS Details* value |
| `AWS_SECRET_ACCESS_KEY` | idem |
| `AWS_SESSION_TOKEN` | idem |

AWS Academy keys expire when the lab stops (about every 4 hours): **update the three AWS secrets before each pipeline run.**

### Better: federated identity (no stored key) - for a real AWS account

1. Create the GitHub OIDC identity provider in IAM and a role trusted by `repo:<owner>/<repo>:*`.
2. Give the role only what Terraform needs (and access to the state bucket).
3. Add the repository **variable** (not secret) `AWS_ROLE_ARN`. The workflow then uses OIDC automatically and ignores the AWS secrets.

## 2. Environments with manual approval

Settings -> Environments -> **New environment** `dev`, `test`, `prod`.
For `test` and `prod`: tick **Required reviewers** (yourself / your partner) and, for `prod`, restrict **Deployment branches** to `main`.
Each `apply`/`destroy` job pauses until a reviewer approves.

## 3. Protect `main`

Settings -> Branches -> Add rule for `main`: require a pull request, require the status checks
`fmt + validate (dev|test|prod)` and `plan (dev|test|prod)`, no direct pushes.
This guarantees that prod is never deployed from an unreviewed branch.

## 4. Daily usage

| I want to... | Do |
|---|---|
| Check my change | open a Pull Request -> workflow **1 - CI** -> read the plan comment |
| Deploy dev | merge to `main` -> Actions -> **2 - Deploy** -> Run workflow -> `dev` |
| Deploy test/prod | same, choose the environment; a reviewer approves the `apply` job |
| Only look at a plan | **2 - Deploy** -> tick `plan_only` |
| Tear down | Actions -> **3 - Destroy** -> environment + retype its name -> reviewer approves |

## 5. What the pipeline proves (for the evidence screenshots)

`fmt -check` OK -> `validate` OK -> `plan` readable in the PR comment and as `plan-<env>` artifact -> `apply` blocked until approval.
