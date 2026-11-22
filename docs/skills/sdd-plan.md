# sdd-plan

> Writes the plan: architecture, stack, repositories, environments and the order of work.

Commands: `/sdd-plan` (workspace) · `/it-engine-lab:sdd-plan` (plugin) · Type: process

## What it does

It turns a validated spec into `plan.md`: the approach, the architecture (with a Mermaid diagram),
the stack decision table with alternatives and reasons, the repositories and the git model, the
delivery order, the testing summary, operations (deploy, rollback, monitoring, backups, cost),
the constitution gates with a complexity note for any gate that fails, risks and deferred items.
Contentious choices are written as decision records (ADRs) in an `adr/` folder beside the plan.

## Why it exists

The plan is where mistakes are cheapest to fix. Without one, the first task decides the
architecture by accident. The skill also makes the stack and repository questions go through their
own skills instead of habit, and it refuses to plan on a spec that still has open
`[NEEDS CLARIFICATION]` markers. It serves Constitution Art. VIII (simplicity), which the plan's
gate table checks.

## When it runs

- **Automatically** for requests such as "how should we build this?", "propose an architecture for
  the reporting service" or "which repositories should we have?".
- **On demand** with `/sdd-plan <slug>`.
- **In the protocol**: phase 3 (structuring), step 2, through the `protocol` skill.

## How it works

1. Read the spec and its validation report. Stop if any unresolved marker remains.
2. Check with search what is already fixed by existing code or a mandated stack. Load `stack-advisor`
   only for open stack questions, `repo-strategy` only for the repository layout, and one dominant
   role skill: the solutions architect for cloud, the data engineer for pipelines, the software
   engineer for applications.
3. For medium criticality or above, dispatch the `planner` agent, which writes the file and returns a
   summary. For small, low-risk work the skill writes the plan itself.
4. Fill every section of the plan template. The stack table must show alternatives and reasons.
5. Write each contentious choice as an ADR under `<slug>/adr/`.
6. Show a one-paragraph summary per contentious choice and the gate table, then ask for G3
   confirmation, or state the default.

## What it produces

- `harness/specs/projects/<slug>/plan.md`.
- One ADR file per contentious choice, under `harness/specs/projects/<slug>/adr/`.
- In chat: the gate status and the open decisions for the user.

## How it fits the harness

| Connects to | How |
|---|---|
| Protocol phases | Phase 3 (structuring), gate G3. `sdd-tasks` reads the plan next. |
| Other skills | `deploy-advisor` (platform and release strategy), `stack-advisor` (stack), `repo-strategy` (repositories), `testing-strategy` (test summary), the role skills named above. |
| Sub-agents | `planner` (opus, high effort) writes the files for medium criticality and above. `critic` reviews the spec in phase 2 and, from medium criticality, the task contract at the end of phase 3. |
| Hooks, rules, templates | `harness/specs/TEMPLATE-plan.md` and `TEMPLATE-decision-record.md`; the path rules in `.claude/rules/specs.md`. |

## Cost

- **Always loaded:** about 75 tokens (its description).
- **When used:** about 500 tokens for `SKILL.md`, about 650 for `TEMPLATE-plan.md`, and about 150 for
  each decision record. The skills it loads (`stack-advisor`, `repo-strategy`) add their own cost,
  only when the stack or the layout is open.

## Files

| File | Purpose |
|---|---|
| `.claude/skills/sdd-plan/SKILL.md` | the procedure and the summary format |
| `harness/specs/TEMPLATE-plan.md` | the section layout of the plan, with the constitution gates |
| `harness/specs/TEMPLATE-decision-record.md` | the layout of one ADR |

## How to check it works

No eval calls this skill by name. For a direct check, take a project whose spec is validated and run
`/sdd-plan <slug>`. A good result has every section of the template filled, a stack table with at
least two alternatives for each concern, a Mermaid diagram, a constitution gate table, and an ADR for
each contentious choice. If the spec still has a `[NEEDS CLARIFICATION]` marker, the skill must stop.

## Maintenance

Keep the section order of `TEMPLATE-plan.md` equal to step 4 of the skill. Stack choices belong to
`stack-advisor`, not here; if a stack rule appears in this skill, move it. This page holds no facts
that expire.
