# deploy-advisor

> Decides where each part of a project runs, how new versions reach it and how users get them safely.

Commands: `/deploy-advisor` (workspace) · `/it-engine-lab:deploy-advisor` (plugin) · Type: process

## What it does

For every deployable component of a project — an API, a worker, a frontend, a mobile app, a data
pipeline, a model, the infrastructure itself — it recommends three things together: the **platform**
(serverless, managed containers, Kubernetes, VMs, PaaS, edge, app stores), the **delivery mechanism**
(pipeline push, GitOps, immutable images, configuration management) and the **release strategy**
(recreate, rolling, blue/green, canary, rings, A/B, shadow, feature flags). It adds the data-migration
plan, how to roll back and how fast, the checks that promote or abort a release, and the runbook steps.

## Why it exists

Before this skill the harness knew how to build pipelines but not how to choose a deployment: one line
said "blue/green or canary for high criticality". Real choices depend on many facts — whether two
versions can run at once, traffic volume, data changes, downtime tolerance, cost, the team and what the
platform supports — and each project is different. The skill makes the decision explicit, evidence-based
(Constitution Art. I), as simple as the spec allows (Art. VIII) and reversible, with a human gate on every
production change (Art. III).

## When it runs

- **Automatically** for requests such as "how should we deploy this?", "ECS or EKS?", "AKS, Container
  Apps or App Service?", "blue-green or canary?", "we need zero-downtime releases", or after a release
  went wrong.
- **On demand**: `/deploy-advisor design <slug>` for a new project, `/deploy-advisor assess <brief>` to
  review how an existing system deploys today.
- **In the protocol**: phase 3 (structuring), before `stack-advisor` and `repo-strategy`, whenever the
  project has something to deploy and the spec does not already fix how. Phase 1 collects two inputs it
  reuses (downtime tolerance, time to revert a bad release); phases 4–7 consume its output.

## How it works

1. **Discovery** — reads the spec, plan, decisions, the repository and (after phase 4) the live
   infrastructure with read-only commands, and fills a fact sheet. It then asks only the questions whose
   answer would change the decision: at most four per round and three rounds, each with a recommended
   option and an "I don't know" that applies a safe default and is recorded as an assumption.
2. **Profile** — classifies each component (API, worker, job, SPA, mobile, ML model, pipeline,
   infrastructure, database).
3. **Filter** — ten hard rules remove options that cannot work (for example: low traffic rules out a
   percentage canary with automated analysis; versions that cannot coexist rule out rolling updates).
4. **Verify** — facts that change over time (tiers, limits, regions, prices, preview vs GA) are checked
   against official documentation by `researcher`, with links.
5. **Score** — the remaining options are scored on blast radius, rollback speed, cost, complexity,
   native support, team familiarity and compliance, weighted by the project's criticality; on a tie the
   option the team already runs wins.
6. **Design and confirm** — per component and environment: data plan, rollback target, promotion and
   abort gates, prerequisites and extra cost; one recommendation plus one alternative and a confidence
   level; the user confirms, and contested or high-criticality choices get a decision record (ADR).

## What it produces

- `harness/specs/projects/<slug>/deployment.md` (from `harness/specs/TEMPLATE-deployment.md`): fact
  sheet with sources, assumptions, decisions per component, environments, gates, data plan, rollback,
  prerequisites, cost, critical actions, deployment identities and "re-evaluate when" triggers.
- The "Compute / hosting" row of `plan.md` §3 and the deployment summary in §7.
- Everything downstream is written into `deployment.md` and imported by the phase that creates each
  file: its prerequisite tasks into `tasks.md` (planner, phase 3), identities into `credentials.md`
  (phase 4), the abort test and rollback drill into `test-plan.md` (phase 6), and the deploy /
  promote / abort / rollback steps into the runbook (phase 7). With no active project it prints the
  design instead of writing files.

## How it fits the harness

| Connects to | How |
|---|---|
| Protocol phase(s) | 1 (two NFR rows) · 3 (runs here) · 4 (deployment identities into `credentials.md`) · 5 (rollout tasks) · 6 (abort test and rollback drill) · 7 (runbook, re-evaluation in the retro) |
| Other skills | owns the hosting decision that `stack-advisor` used to make; `sdd-plan` loads it; `role-devops` implements its design; `role-sre` owns the release gates and rollback targets; `role-solutions-architect`, `role-data-scientist` and `role-data-engineer` hand deployment questions to it |
| Sub-agents | `researcher` (verified facts, large repository inventories); `planner` (loads it while writing the plan); `critic` (reviews it in phase 6) |
| Hooks, rules, templates | `TEMPLATE-deployment.md`, `TEMPLATE-plan.md` §3/§7, `TEMPLATE-runbook.md` §2.1a, `TEMPLATE-test-plan.md` rows 7–8; the critical-action hook asks before production deploys, traffic switches, promotions and rollbacks (slot swaps, Argo Rollouts, Argo CD, Flux, CodeDeploy, Vercel, Nomad and others); `routing.yaml` types `deployment-design` (T2) and `rollout-config` (T1) |

## Cost

- **Always loaded:** about 180 tokens (its description).
- **When used:** about 900 tokens for `SKILL.md`, about 1,300 for the discovery guide and about 1,000 for
  the decision matrix, plus only the references the project needs — typically one platform file
  (about 1,500), one to three strategies (about 1,000 each) and the data guide (about 750). A typical
  run loads 5,000–8,000 tokens, in phase 3 only.

## Files

| File | Purpose |
|---|---|
| `.claude/skills/deploy-advisor/SKILL.md` | the procedure and the output format |
| `references/discovery.md` | rules for asking, the fact sheet, defaults when something is unknown |
| `references/decision-matrix.md` | hard filters F1–F10, scoring weights, starting points, evolution path, strategy × platform support |
| `references/workloads.md` | what each kind of component needs from a deployment |
| `references/mechanisms.md` | pipeline push, GitOps, immutable images, configuration management, store releases |
| `references/data-and-state.md` | schema changes, sessions, queues, caches; rollback or roll forward |
| `references/strategies/*.md` | one file per strategy: recreate, rolling, blue-green, canary, rings-waves, ab-testing, shadow, feature-flags |
| `references/platforms/INDEX.md` | choosing the platform family |
| `references/platforms/*.md` | Kubernetes, AWS, Azure, GCP, PaaS/edge, VMs/on-prem (incl. app stores): primitives, support, commands, limits |
| `references/platforms/SOURCES.md` | the official documentation pages behind the platform files (118 links) |
| `harness/specs/TEMPLATE-deployment.md` | the per-project deployment design |

## How to check it works

Run the evals tagged `deploy` (`claude plugin eval . --tag deploy`): a critical high-traffic API with a
schema change must get a progressive, reversible release; a low-traffic portal whose versions cannot
coexist must get an atomic switch, not a percentage canary; a vague request must lead to questions or
explicit assumptions; a mobile app must get a staged store rollout with a compatible backend. Two cases also check evidence discipline (explicit assumptions and confidence; platform limits not asserted without a source) — the part a plain model tends to skip. The eval
`stack-advice-by-criteria` (AKS vs Container Apps vs App Service) must also fire this skill.

## Maintenance

The platform files hold facts that change. Each carries `last-verified: YYYY-MM-DD`, and its sources are
listed in `SOURCES.md`; the doctor warns when a date is older than 180 days — then re-verify against the vendor
documentation and update the date. Keep `SKILL.md`, the discovery fact sheet, the decision matrix and
`TEMPLATE-deployment.md` consistent, and add a policy rule plus a hook test whenever a platform gains a
new command that changes production.
