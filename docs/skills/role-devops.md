# role-devops

> DevOps role: CI/CD pipelines, containers, infrastructure as code and release automation, so every change ships the same way and can be reversed.

Commands: `/role-devops` (workspace) · `/it-engine-lab:role-devops` (plugin) · Type: role

## What it does

It makes delivery repeatable: every change flows through the same pipeline and gates, infrastructure is
code, and deploys can be reversed. It covers CI/CD (GitHub Actions, GitLab CI, Azure Pipelines),
containers, Terraform, CloudFormation, Bicep, Helm and GitOps.

## Why it exists

Most "it worked on staging" incidents come from manual deploys, environment drift and credentials in the
wrong place. The role applies Constitution Art. III (human gate on irreversible actions: production is a
manual gate) and Art. IV (least privilege and secrets hygiene: no keys in code or CI variables).

## When it runs

- **Automatically** for requests such as "write a GitHub Actions pipeline that builds once and deploys by
  digest", "fix the Terraform plan in CI", or "write a Dockerfile for this FastAPI app".
- **On demand** with the command above.
- **In the protocol**: phase 5 (development), when a task in `tasks.md` names this role. The path rules
  for CI files, Dockerfiles, Terraform, Kubernetes and CloudFormation load on their own when those files
  are opened. Role skills are mostly loaded by the router or passed to the implementer for a task, and can
  also be invoked directly.

## How it works

1. The pipeline is the only path to production, in the reference order given in `references/ci-cd.md`
   (security scans, build, tests, dev, qa, staging, a manual production gate, production, post-deployment).
2. Infrastructure is code: small modules, remote locked state, a reviewed plan before apply, destructive
   changes listed.
3. Containers are multi-stage, non-root, pinned, scanned and built once, then promoted by digest.
4. Environments differ only in configuration. Secrets come from the CI store or OIDC federation.
5. Deploys are reversible: tagged artifacts, a rollback job and smoke checks; the platform, delivery
   mechanism and release strategy come from `deploy-advisor` (`deployment.md`); migrations are ordered
   expand, then contract.
6. Keep feedback fast: cache dependencies, parallelize, fail early on security and tests.

Evidence rule: a pipeline works when its run shows green stages (with the URL recorded); a module works
when its `validate` and `plan` output is shown.

Verification standard: `hadolint`, `docker build` and `trivy` for images; `terraform fmt`, `validate`,
`tflint`, `checkov` and `plan`; `helm lint` and `kubectl` server-side dry runs; one green run on a
non-production environment; one rollback exercised.

## What it produces

- Pipeline definitions with stage gates, Dockerfiles and `.dockerignore` files.
- Infrastructure modules with documented variables, Helm or Kustomize values per environment.
- The release process (versions, tags, changelog) and deployment and rollback runbook entries.

## How it fits the harness

| Connects to | How |
|---|---|
| Protocol phase(s) | Phase 5 when a task names this role; `REPO-STRATEGY.md` points here for CI stages |
| Other skills | Platform and release strategy from `deploy-advisor`; architecture to `role-solutions-architect`; security gate content to `role-devsecops`; runtime operations to `role-sysops` or `role-sre`; application code to `role-developer` |
| Sub-agents | `implementer` loads it per task; per its rules it never runs mutating cloud, infrastructure or remote git commands, and reports them as OPEN |
| Hooks, rules, templates | `.claude/rules/ci-cd.md`, `docker.md`, `iac-terraform.md`, `iac-cloudformation.md` and `kubernetes.md` load by path |

## Cost

- **Always loaded:** about 110 tokens (its description; measured as characters ÷ 4).
- **When used:** about 850 tokens for `SKILL.md`, plus `references/ci-cd.md` (about 780 tokens) for pipelines
  and `references/iac-and-containers.md` (about 680 tokens) for Terraform, Dockerfiles and Helm.

## Files

| File | Purpose |
|---|---|
| `.claude/skills/role-devops/SKILL.md` | principles, deliverables, verification standard, hand-offs |
| `.claude/skills/role-devops/references/ci-cd.md` | stage table, pipeline rules, GitHub Actions skeleton, GitOps, rollback |
| `.claude/skills/role-devops/references/iac-and-containers.md` | Terraform layout, CloudFormation, CDK and Bicep, Dockerfile template, registry promotion, Kubernetes packaging |

## How to check it works

Use `docs/USE-CASES.md` as the pattern. Ask: "Write a GitHub Actions workflow: test, scan the image with
trivy, deploy to dev on merge to main, and require approval before production." A good answer shows a
`Skill` call for `role-devops`, the stage order, one image built once and tagged with the commit SHA, OIDC
for cloud access, a protected production environment, and no cloud keys in secrets. The actual deploy is
reported as OPEN until someone confirms it. No eval in `evals/` exercises this role.

## Maintenance

The skeleton pins action and image versions (`actions/checkout@v4`, `gitleaks/gitleaks-action@v2`,
`python:3.12-slim`) and names scanners. These expire and were not checked against current releases; re-check
them when a tool ships a major version. `ci-cd.md` calls its pipeline "10-stage" but its table lists eleven
stages; the table is the reference. Keep the stage list in step with `REPO-STRATEGY.md`.
