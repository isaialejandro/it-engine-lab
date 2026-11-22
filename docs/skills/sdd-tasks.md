# sdd-tasks

> Breaks the plan into small tasks, each with a model tier and a check that proves it is done.

Commands: `/sdd-tasks` (workspace) · `/it-engine-lab:sdd-tasks` (plugin) · Type: process

## What it does

It turns the plan's components and delivery order into `tasks.md`. Each task has an id, an
imperative title, a role skill, a model tier (T0 to T3), an effort hint, a size (S or M; an L task
must be split), its dependencies, the requirement it serves, the files it touches, its done
criteria, the behaviour to accept and one verification command. Tasks that touch disjoint files are marked `[P]`, meaning
they can run in parallel. A task that fails the Definition of Ready goes to a *Carried over* table.

## Why it exists

A task without a check cannot be closed honestly, and a task that is too big hides failure. The
tier is fixed at planning time by one lookup table, so the cost of the whole project is known
before any work starts, and no classification call is needed for each task later. It serves
Constitution Art. X (the cheapest adequate model) and Art. V (verified before done).

## When it runs

- **Automatically** for requests such as "break this plan into tasks", "work breakdown please" or
  "re-plan the remaining work".
- **On demand** with `/sdd-tasks <slug>`.
- **In the protocol**: phase 3 (structuring), step 4, after the plan and before gate G3.

## How it works

1. Read the plan's components (section 2) and delivery order (section 5), and the routing table.
2. Create `tasks.md` from its template.
3. Write tasks in this order: infrastructure, contracts, producers, consumers, dashboards. A
   database change goes expand first, then contract.
4. Give each task its tier and effort by walking the routing rules in order; the first match wins.
   Anything that touches production, identity, secrets or networking is at least T2. Standard
   engineering of size S or M is T1. Documentation is T0. Anything else is T1.
5. Run sanity checks: every task has a verify command and an `accept:` line, no task is L, ids are unique and in order,
   dependencies form no loop, and T2 is a small share of routine work. If most tasks are T2, the
   plan is too vague and goes back to planning.
6. Apply the Definition of Ready to each task.
7. Print the first five tasks and the tier counts, then ask for confirmation or state the default.

## What it produces

- `harness/specs/projects/<slug>/tasks.md`.
- In chat: the first five tasks and the tier counts.
- In phase 5, each task's tier is passed as the model of the `implementer` agent.

## How it fits the harness

| Connects to | How |
|---|---|
| Protocol phases | Phase 3, gate G3. Phase 5 works through the task blocks one at a time. |
| Other skills | `sdd-plan` (its input); `route` (changes one task's tier later); the role skill named in each task. |
| Sub-agents | `implementer` receives one task block per dispatch, with the tier as its model. |
| Hooks, rules, templates | `harness/models/routing.yaml` (the rules and tiers); `harness/specs/TEMPLATE-tasks.md`; `.claude/rules/specs.md` (every task keeps its tier, verify and done lines). |

## Cost

- **Always loaded:** about 80 tokens (its description).
- **When used:** about 550 tokens for `SKILL.md`, about 450 for `TEMPLATE-tasks.md`, and about 750
  for `routing.yaml`.

## Files

| File | Purpose |
|---|---|
| `.claude/skills/sdd-tasks/SKILL.md` | the procedure, the task block and the sanity checks |
| `harness/specs/TEMPLATE-tasks.md` | the layout of the task list, with the Definition of Ready and Done |
| `harness/models/routing.yaml` | the tier rules, the tiers and the escalation settings |

## How to check it works

No eval calls this skill by name. The eval `evals/model-tier-routing` checks the same rules: a
README must get T0, an endpoint with unit tests T1, and a production IAM change T2 or higher. For a
direct check, run `/sdd-tasks <slug>` on a validated plan. A good result has a verify command on
every task, no L task, the production IAM and networking tasks at T2 or above, and documentation
tasks at T0.

## Maintenance

The rules in step 4 are a copy of the rules in `routing.yaml`, not a link. When the routing file
changes, change step 4 in the same commit. The skill splits L tasks, while `routing.yaml` still has
a T2 rule for an L task that is kept; keep that difference in mind when editing. This page holds no
facts that expire.
