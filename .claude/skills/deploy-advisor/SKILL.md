---
name: deploy-advisor
description: "Decide and design how each component is deployed and released: platform (serverless, managed containers, Kubernetes, VMs, PaaS/edge, app stores), delivery mechanism (CI push, GitOps, immutable images) and release strategy (rolling, blue/green, canary, rings, A/B, shadow, feature flags), with migrations and rollback. Interviews the user and researches the repo and docs, then scores options by criticality, downtime tolerance, traffic, data coupling, cost and team. Use when a plan needs a deploy approach or the user asks \"how should we deploy this\", \"ECS or EKS?\", \"AKS, Container Apps or App Service?\", \"blue-green or canary?\", zero-downtime, progressive rollout, or after a bad release."
argument-hint: "[design|assess] <slug or component brief>"
---

# /deploy-advisor — platform, mechanism and release strategy

> Harness root (templates, phase files, `routing.yaml`, guardrail documents): `${CLAUDE_SKILL_DIR}/../../..` — the project itself in workspace/embedded mode, the plugin directory in plugin mode. Project artifacts (`harness/state/`, `harness/specs/projects/`, `harness/feedback/`) always live in the project.

Modes: **design** (phase 3, default) · **assess** (an existing system: risks and evolution). Input:
`$ARGUMENTS` + the active spec/plan. Decide per deployable component.

1. **Discover** — `references/discovery.md`: fill the fact sheet from spec, plan, `DECISIONS.md`, the
   repository and (after phase 4) read-only infra commands; big inventories → `researcher`. Ask only
   decisive unknowns (≤ 4 per round, ≤ 3 rounds); the rest get the default, tagged `[assumed]`.
2. **Profile** each component — `references/workloads.md` (API, worker, job, SPA, mobile, ML model,
   data pipeline, infrastructure, database…).
3. **Filter** — `references/decision-matrix.md` §1 (F1–F10) per axis: platform (`platforms/INDEX.md`),
   mechanism (`mechanisms.md`), strategy (`strategies/*.md`, read only the candidates).
4. **Verify** — facts that change (service limits, tier/SKU needed for slots or traffic splitting,
   regions, prices, GA vs preview) → `researcher`, official docs, URLs. `[verify]` marks a starting
   point, not evidence.
5. **Score** the remaining options with the criticality weights (§2); "boring wins" on ties.
6. **Design** per component and environment: data and migration plan (`data-and-state.md`), rollback
   with a time target, promotion and abort gates with metrics, prerequisites, extra cost.
7. **Present** recommendation + one alternative, a trade-off paragraph and the confidence level; get
   confirmation; write an ADR when contested or criticality ≥ high.
8. **Write** `harness/specs/projects/<slug>/deployment.md` (from `TEMPLATE-deployment.md`), the
   "Compute / hosting" row of `plan.md` §3 and §7, tasks with tiers (rollout config, pipeline stages,
   rollback job, analysis, drills), `test-plan.md` rows (abort, rollback drill), runbook steps
   (deploy/promote/abort/rollback), deployment identities for `credentials.md`.

Output
```
| Component | Workload | Platform | Mechanism | Strategy (prod / non-prod) | Data plan | Rollback (target) | Why |
CONFIDENCE: high | medium | low — <decisive assumptions>
ASSUMPTIONS: …
VERIFIED FACTS: <fact — URL>
PREREQUISITES (tasks created): …
CRITICAL ACTIONS IN THIS DESIGN: <commands that will ask for confirmation>
ADR NEEDED FOR: …
RE-EVALUATE WHEN: …
```
Production deploys, traffic switches, promotions and rollbacks are critical actions: plan/diff first,
then confirmation. Simplest design that meets the spec (Art. VIII); no tool "for later".
