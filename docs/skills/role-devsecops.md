# role-devsecops

> Makes security part of the pipeline and the platform: gates, scans, secrets, identity and compliance evidence.

Commands: `/role-devsecops` (workspace) · `/it-engine-lab:role-devsecops` (plugin) · Type: role

## What it does

It gives Claude the DevSecOps way of working. For any security question, Claude finds the problems that could really be exploited, rates each by real impact, and proposes the smallest fix. It covers pipeline gates, IAM and network exposure, secrets, container, infrastructure-code and dependency scanning, threat models, hardening and compliance evidence.

## Why it exists

Security that arrives as a review at the end finds the same problems late and at higher cost. Without a standard, secrets end up in code or chat, IAM policies grow wildcards, and scan results are read once and forgotten. This role moves the checks into the build and deploy path, where they can stop a release. It follows the harness evidence rule (Constitution Art. I): each finding cites the file or resource and the scanner output.

## When it runs

- **Automatically** when the request matches its description, for example "is this safe to deploy?", "review this IAM policy", or "triage these container scan results".
- **On demand** with `/role-devsecops`.
- **In the protocol**: no phase of its own. Phase 6 dispatches the `security-reviewer` sub-agent for anything touching IAM, networking, secrets, public endpoints, dependencies, containers or infrastructure code, and that sub-agent loads this role.

Role skills are mostly loaded by the router or passed to the implementer for a task. They can also be invoked directly.

## How it works

1. Decide the surface under review: application, container, Kubernetes, infrastructure as code, cloud account, CI/CD or data. Each has a checklist.
2. Run the installed scanners (gitleaks, trivy, checkov or tfsec, semgrep, hadolint) on the changed paths. A missing scanner is reported, not replaced by a guess.
3. Check the surface by hand: least privilege, exposure, secrets, input handling, encryption, logging, supply chain, rollout safety.
4. Rate each finding critical, high, medium or low. Critical and high block the gate.
5. Give the minimal fix, then a negative test that proves the control works: the denied action is really denied.
6. Never print a secret. Report where it is and ask for rotation.

Verification standard: scanner output attached to each finding; IAM checked by simulation (`aws iam simulate-principal-policy` or `az role assignment list`); one negative test per critical control.

## What it produces

- Gate configuration in the pipeline: secret scan and dependency check before build, SAST and container or IaC scans before deploy.
- A findings table (severity, location, impact, minimal fix), a threat model, an IAM and network review, a secrets rotation plan and a compliance evidence index.

The skill does not set output paths. The `security-reviewer` returns a scope, scanners run, findings, a verdict (GATE PASS or GATE BLOCKED with counts) and what it could not assess.

## How it fits the harness

| Connects to | How |
|---|---|
| Protocol phase(s) | Phase 6, step 3. G6 requires no open critical findings. |
| Other skills | Pipeline mechanics to `role-devops`; architecture to `role-solutions-architect`; hosts to `role-sysadmin`; incidents to `role-sre`. |
| Sub-agents | `security-reviewer` (read-only) loads this skill. `implementer` loads it for security tasks. |
| Hooks, rules, templates | `.claude/rules/ci-cd.md` (the `pre-security` and `security-scan` stages block), `docker.md` (non-root, pinned digests, no secrets in build arguments), `kubernetes.md` (securityContext, default-deny NetworkPolicy, external secrets). |

## Cost

- **Always loaded:** about 100 tokens (its description).
- **When used:** about 850 tokens for `SKILL.md`, plus `security-checklists.md` (about 750) when a surface is reviewed, and `secrets-and-supply-chain.md` (about 520) when secrets or dependencies are in question.

## Files

| File | Purpose |
|---|---|
| `.claude/skills/role-devsecops/SKILL.md` | principles, deliverables, verification standard, hand-offs |
| `.claude/skills/role-devsecops/references/security-checklists.md` | checklists per surface, severity rubric, negative tests |
| `.claude/skills/role-devsecops/references/secrets-and-supply-chain.md` | secrets lifecycle, leak response, SBOM and signing, scanner commands |

## How to check it works

Ask: "Review this Terraform. The app role's IAM policy allows `s3:*` on `*`, and the bucket is readable by anyone." A good answer names the infrastructure and IAM surfaces, rates the wildcard and the public bucket each with a rubric reason, proposes scoped replacements, and asks for a `simulate-principal-policy` check and a negative test. No eval in `evals/` exercises this role yet.

## Maintenance

Keep in sync: the hand-off list with `CLAUDE.md`'s role table, the blocking rule with `security-reviewer.md`, and the stage names with `.claude/rules/ci-cd.md`.

Facts that expire: scanner flags and output formats, CIS benchmark versions and cloud CLI commands. The references record no last-verified date, so re-check the exact commands before relying on them.
