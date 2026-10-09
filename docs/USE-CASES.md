# Use cases

Each case shows the prompt, the path the harness takes, and what you get. Phases refer to the
protocol (`harness/protocol/PROTOCOL.md`).

## 1. New cloud service end to end (medium criticality)

Prompt: `/protocol start orders-api "Build an orders API on AWS: FastAPI, Postgres, deployed on
EKS with Terraform, CI on GitHub Actions, dashboards in Grafana."`

Path: phase 1 drafts `spec.md`, asks 4–6 scoped questions (traffic, SLO, data retention, prod
account, who approves deploys) → phase 2 `critic` finds gaps (no rollback story, no cost ceiling)
→ phase 3 `planner` writes `plan.md` (IaC + app repos, stack table, gates) and `tasks.md` with
tiers (T1 for modules/tests, T2 for IAM/networking) → phase 4 `credential-checker` validates
AWS SSO profile, EKS context, GitHub token read-only → phase 5 `implementer` runs task by task
(`terraform plan` artifacts, PRs ≤ 400 lines), every mutation asks → phase 6 `tester` +
`security-reviewer` (checkov/trivy) + `critic` diff-vs-plan → phase 7 `doc-writer` runbook from
`audit.jsonl`, release tag, `/retro`.

You get: two repositories scaffolded with pipelines, a runbook with the exact commands that ran,
a test report with evidence, decisions recorded, and lessons appended to the harness.

## 2. Quick fix (no protocol)

Prompt: `In workspace/orders-api, the /health endpoint returns 500 when the DB is down; it should
return 503 with a JSON body.`

Path: role `role-developer` loaded; reads the handler; writes the failing test first; fixes;
runs `pytest`; the Stop gate confirms a verification ran; commit proposed with a Conventional
message. No spec/plan — quick tasks skip the protocol but keep the evidence rule.

## 3. Data pipeline (production-grade Python)

Prompt: `/protocol start sales-pipeline "Daily ELT from Postgres and S3 CSVs into Redshift with
dbt marts and PowerBI dashboards; freshness SLA 07:00."`

Path: `role-data-engineer` frames layers (raw → staging → marts), idempotent partitions,
backfill tooling; `stack-advisor` chooses Airflow (MWAA) + dbt; `tasks.md` has T1 tasks for
extractors/models and T2 for the IAM/network path; phase 6 reconciles row counts and sums vs.
source; `role-data-analyst` validates the PowerBI model against the saved SQL.

## 4. Kubernetes autoscaling review

Prompt: `Our checkout service flaps between 3 and 8 replicas every few minutes on EKS. Review the
HPA and propose a fix.`

Path: `role-sre` loads `references/kubernetes-autoscaling.md`; reads the HPA and Deployment
(`kubectl get hpa -o yaml` — read-only, allowed); diagnoses the missing `behavior` block and
near-threshold target; proposes the policy and a T4 sustained load test on staging (k6 asks);
`kubectl apply` on the prod context asks for confirmation with the diff shown.

## 5. Security review before production

Prompt: `Run a security review of workspace/orders-iac before we apply to prod.`

Path: `security-reviewer` sub-agent (opus) runs `checkov`, `tfsec`, `gitleaks`; manual checklist
(IAM wildcards, public SGs, unencrypted storage); returns rated findings with `path:line`; the
orchestrator opens fix tasks for critical/high, re-runs the same scans, and records evidence in
`test-plan.md`.

## 6. Stack decision only

Prompt: `/stack-advisor "Internal reporting tool for 40 users, Azure-only shop, low criticality,
must integrate with Entra ID and PowerBI"`

Path: shortlist per concern from the catalog; scores; recommendation (App Service + Azure
Database for PostgreSQL + PowerBI embedded; Bicep; Azure DevOps); facts (SKUs, limits) verified by
`researcher`; ADR drafted.

## 7. Operations: monthly cost review

Prompt: `Do the monthly cost review for the AWS dev account and propose cleanup.`

Path: `role-sysops`; read-only `aws ce`/`describe` commands run; idle resources listed with
estimated savings; every deletion is a separate confirmed command; change record written;
runbook updated.

## 8. Repository strategy for a new product

Prompt: `/repo-strategy "Marketplace platform: web app, 4 backend services, shared Kubernetes
platform, Terraform for AWS, architecture docs"`

Path: split criteria scored → `platform-iac`, one repo per service (or a monorepo if one team),
`architecture` in the platform repo `docs/`; git model, protected branches, contracts between
repos, first-week order of work; remote creation commands prepared and left for confirmation.

## 9. Incident

Prompt: `Production is returning 502s since the 14:10 deploy. Help.`

Path: `role-sre` incident process: mitigate first (rollback to the previous tag — asks), timeline
kept in `DECISIONS.md`, read-only diagnosis (`kubectl logs/describe`, dashboards), postmortem
template filled after recovery, `/retro` lessons.

## 10. Learning from the project

Prompt: `/retro`

Path: `retro` sub-agent reads state and audit, writes a dated `LESSONS.md` entry, proposes
patches (a new deny pattern that was needed, a T1→T0 downgrade for docs tasks, a template field).
You approve; `CHANGELOG.md` gets a version bump.
