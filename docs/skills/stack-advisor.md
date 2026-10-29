# stack-advisor

> Recommends the tools and services for a project, scored against its real needs.

Commands: `/stack-advisor` (workspace) · `/it-engine-lab:stack-advisor` (plugin) · Type: process

## What it does

It picks the tools for a project or one of its components: container tooling, infrastructure as
code, cloud services, languages, data stores, CI/CD, observability and project tracking. It only
considers the concerns the spec raises. For each one it shortlists two or three options from its
catalog, scores each from 1 to 5 on six criteria, and recommends one. On close scores, the option
the team already runs wins.

## Why it exists

Choices made by habit or by the newest article create lock-in and unplanned running costs. The skill
records the criteria, the scores and the assumptions, so the choice can be challenged. It serves Constitution Art. VIII (simplicity): recommend the smallest set of tools
that meets the spec, never a tool "for later".

## When it runs

- **Automatically** for questions such as "which tool should we use?", "Terraform or Bicep?" or
  "Postgres or DynamoDB?". Where a component runs (Kubernetes, serverless, PaaS, VMs) and how it is
  released belong to `deploy-advisor`.
- **On demand** with `/stack-advisor "<project or component brief>"`.
- **In the protocol**: phase 3 (structuring), only when the spec or the existing code does not fix
  the stack. It is called through `sdd-plan`.

## How it works

1. Extract the inputs: criticality, cost ceiling, team skills, integrations, compliance, load shape
   and deadline. Ask at most three questions for what is missing, or state the assumption.
2. List only the concerns the spec raises.
3. For each concern, shortlist two or three options from the catalog that meet the hard constraints.
   Read only the relevant catalog section.
4. Score 1 to 5 on fit to criticality, cost at the stated scale, team familiarity, integration
   effort, operational burden, and lock-in or exit cost.
5. Facts about the present (limits, regions, prices, versions) go to the `researcher` agent to check
   against official documentation. They are never recalled from memory.
6. Choose. Write the decision table into the plan's section 3, and an ADR for each contentious choice.
7. Output the table with concern, recommendation, alternatives, score summary and reason, followed by
   assumptions, facts to verify and ADRs needed.

## What it produces

- The decision table in chat, in a fixed format.
- When a project is active, the same table in `plan.md` section 3, and ADR files for contentious choices.

## How it fits the harness

| Connects to | How |
|---|---|
| Protocol phases | Phase 3, step 1, through `sdd-plan`. |
| Other skills | `deploy-advisor` (decides the hosting platform first; this skill stays consistent with it); `sdd-plan` (calls it for open stack questions); `repo-strategy` (repository layout); `role-solutions-architect` (points to it for stack questions). |
| Sub-agents | `researcher` (sonnet, low effort) verifies volatile facts; `planner` is told to use it only when the stack is open. |
| Hooks, rules, templates | `harness/stack/STACK-SELECTION.md` (the method and the standing defaults); `references/catalog.md` (options and decision matrices); section 3 of `TEMPLATE-plan.md`. |

## Cost

- **Always loaded:** about 175 tokens. The description is longer than most, because it lists the
  example questions that make the skill fire.
- **When used:** about 600 tokens for `SKILL.md`, about 1,050 for `STACK-SELECTION.md`, plus one
  catalog section (about 100 to 460 tokens). Reading the whole catalog costs about 2,450 tokens, which
  the skill avoids.

## Files

| File | Purpose |
|---|---|
| `.claude/skills/stack-advisor/SKILL.md` | the procedure and the output format |
| `.claude/skills/stack-advisor/references/catalog.md` | options, when each fits, when to avoid it, cost shape, criticality profiles |
| `harness/stack/STACK-SELECTION.md` | the inputs, the decision procedure and the standing defaults |

## How to check it works

Ask a tool question with clear constraints, for example "Azure-only shop, three people, small
reporting database: PostgreSQL Flexible Server or Cosmos DB?". A good answer shows the scoring table,
picks one option for the team's size, cost and operating burden, and lists any fact it handed to
`researcher` for verification. (The eval `evals/stack-advice-by-criteria`, about AKS vs Container Apps
vs App Service, is now answered through `deploy-advisor`; its grader requires that skill.)

## Maintenance

This skill holds facts that expire: service names and limits, licensing notes (for example for Docker
Desktop and for Terraform or OpenTofu), pricing shapes and vendor products. The catalog has no dates
and no source links. Treat each such fact as unverified until the researcher has checked official
documentation. last-verified: not checked against vendor documentation when this page was written
(2026-10-25). When a fact is checked, add its source link and date to the catalog row.
