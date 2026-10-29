# role-solutions-architect

> Solutions architect role for AWS and Azure: target architectures, service choices, reliability and cost trade-offs, and the decisions written down.

Commands: `/role-solutions-architect` (workspace) · `/it-engine-lab:role-solutions-architect` (plugin) · Type: role

## What it does

It designs cloud systems that meet the criticality and budget in the spec, at the lowest responsible
cost: landing zones, networking, identity, services, high availability and disaster recovery, migration,
cost estimates and decision records (ADRs). It also reviews designs against the Well-Architected pillars.

## Why it exists

Cloud designs often copy the last project or pick the most complex service, leading to over-built
multi-region setups, unintended public networking or an unexplained bill. The role derives each choice
from the spec and from checked facts. It serves Constitution Art. I (evidence over assertion).

## When it runs

- **Automatically** for requests such as "where should this FastAPI service and Postgres run on AWS?",
  "design a landing zone for three environments on Azure", "what does this design cost per month?", or
  "review our architecture against the Well-Architected pillars".
- **On demand** with the command above.
- **In the protocol**: phase 1 (framing) loads it when it is the one role needed to frame the project;
  phase 3 (structuring) loads it through `sdd-plan` for cloud work. Role skills are mostly loaded by the
  router or passed to the implementer for a task, and can also be invoked directly.

## How it works

1. Derive each service choice from the spec's requirements and criticality, not from habit.
2. Prefer managed services; serverless for bursty load, containers for steady ones, Kubernetes only
   with a platform reason.
3. Design security in: federated identity with no static keys, least-privilege roles, private networking,
   encryption, central logging and secrets in the platform store.
4. Size reliability to criticality: multi-zone from medium criticality up, tested backups with stated
   recovery objectives, multi-region only where the spec justifies it.
5. Estimate cost from official pricing with stated assumptions, then add savings options, tags and budgets.
6. Design operations in: metrics, logs, traces, runbooks and infrastructure as code.
7. Prefer open interfaces (PostgreSQL, the S3 API, OpenTelemetry) and record the exit cost in the ADR.

Evidence rule: service limits, regional availability, SLAs and prices are checked in the official docs
and cited. Anything that cannot be checked is marked `UNVERIFIED`.

Verification standard: the `critic` reviews the design; costs and limits match the docs; the infrastructure
plan matches the diagram; IAM and network design are reviewed before production.

## What it produces

- Diagrams, a component table, network and identity design, and data flow with trust boundaries.
- An HA and DR plan, a cost estimate, a Well-Architected table, ADRs and a migration plan when relevant.

## How it fits the harness

| Connects to | How |
|---|---|
| Protocol phase(s) | Phase 1 (framing) and phase 3 (structuring) through `sdd-plan` |
| Other skills | IaC implementation to `role-devops`; operations to `role-sysops` or `role-sre`; security controls to `role-devsecops`; application design to `role-software-engineer`; service criteria from `stack-advisor`; hosting platform and release strategy per component to `deploy-advisor` |
| Sub-agents | `planner` loads it for cloud plans; `critic` reviews the design; `researcher` gathers pricing from official docs |
| Hooks, rules, templates | `references/well-architected.md` for reviews; the IaC rules load when IaC files are opened |

## Cost

- **Always loaded:** about 110 tokens (its description; measured as characters ÷ 4).
- **When used:** about 900 tokens for `SKILL.md`, plus `references/cloud-patterns.md` (about 915 tokens)
  when choosing services or patterns, and `references/well-architected.md` (about 455 tokens) for a review.

## Files

| File | Purpose |
|---|---|
| `.claude/skills/role-solutions-architect/SKILL.md` | principles, deliverables, verification standard, hand-offs |
| `.claude/skills/role-solutions-architect/references/cloud-patterns.md` | landing zones, networking, identity, compute, data, messaging, DR, migration, cost template |
| `.claude/skills/role-solutions-architect/references/well-architected.md` | pillar questions, typical controls, review table, criticality minimums |

## How to check it works

The eval `evals/stack-advice-by-criteria` is the closest case: one recommendation among AKS, Container Apps
and App Service for a small Python team. Its indicator accepts either `stack-advisor` or this role; in the
recorded runs it fired 1 time in 3, although all three answers were correct (`docs/TESTING.md`). For the
role itself, ask for a Well-Architected review of a described design and check for a `Skill` call and a
pillar table.

## Maintenance

`cloud-patterns.md` names services and tiers, which change; they were not checked against current AWS or
Azure documentation for this page, so verify them before a real design. Prices and limits are never stored
here. Keep the hand-off lines in step with `role-devops` and `role-sysops`.
