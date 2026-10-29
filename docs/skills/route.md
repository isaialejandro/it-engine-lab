# route

> Shows or changes which model tier a task runs on, and records why.

Commands: `/route` (workspace) · `/it-engine-lab:route` (plugin) · Type: process

## What it does

It looks up the model tier and effort for a task, or for a kind of work described in words. It
prints the rule that matched and the reason, in one line. Tiers are T0 (haiku, the cheapest),
T1 (sonnet), T2 (opus) and T3 (fable, opt-in only). With an override, it changes the task's tier and
effort in `tasks.md` and writes the change to `DECISIONS.md`.

## Why it exists

The model tier is the largest cost lever in the harness. Without a visible rule, every task drifts
to the strongest model, or critical work drifts to the cheapest. This skill makes each choice
explainable and records every manual change, so the retro can spot routing drift. It serves
Constitution Art. X.

## When it runs

- **Automatically** when someone asks which model to use, says a task is too slow, expensive or
  weak, or wants to change the routing.
- **On demand** with `/route <task-id or "description"> [T0 to T3] [effort]`.
- **Outside the protocol** as a lookup. Its rules are applied in phase 3 by `sdd-tasks`, and it is
  used in phase 5 when a task needs escalation.

## How it works

1. Read `harness/models/routing.yaml`.
2. With a task id, read that task's block in the active `tasks.md`. With a description, classify it
   by type, size, criticality and touches.
3. Walk the rules in order. The first match gives the tier and the effort.
4. Print the rule id and the reason in one line.
5. For an override, update the task block and append a line to `DECISIONS.md`. The skill respects
   the escalation cap. T3 needs the user's explicit yes.
6. When relevant, remind the escalation ladder: two failed verifications raise the tier by one;
   three escalations in a project stop the project for a re-plan.
7. Session-level controls, such as the model and effort commands, are described to the user, never
   changed silently.

## What it produces

- A four-line answer: the work, the rule and tier, the override status and a note.
- For each override, a changed tier in `tasks.md` and a line in `DECISIONS.md`.

## How it fits the harness

| Connects to | How |
|---|---|
| Protocol phases | Phase 3 (rules applied by `sdd-tasks`) and phase 5 (escalation after failed checks). |
| Other skills | `sdd-tasks` (creates the tiers), `protocol` (the driver). |
| Sub-agents | Each sub-agent has a default tier in `routing.yaml`; `implementer` receives the tier as its model. |
| Hooks, rules, templates | `harness/models/routing.yaml`, `harness/models/MODEL-ROUTING.md` (the longer explanation), `harness/state/DECISIONS.md`. |

## Cost

- **Always loaded:** about 85 tokens (its description).
- **When used:** about 500 tokens for `SKILL.md`, plus about 750 for `routing.yaml`. The longer
  `MODEL-ROUTING.md` (about 1,200 tokens) is not read by the skill.

## Files

| File | Purpose |
|---|---|
| `.claude/skills/route/SKILL.md` | the lookup procedure and the output format |
| `harness/models/routing.yaml` | the tier rules (first match wins), tiers, escalation and sub-agent defaults |
| `harness/models/MODEL-ROUTING.md` | the human explanation of the tiers and the ladder (not read by the skill) |

## How to check it works

No eval calls `/route` itself. `evals/model-tier-routing` checks the rules it applies. For a direct
check, run `/route "production IAM policy change for the payments role"`. The answer should name the
rule `critical-work` and tier T2. Then run `/route <task-id> T1` on a task in `tasks.md`; the answer
should show an override and a new line in `DECISIONS.md`.

## Maintenance

This page holds facts that change: the model aliases (haiku, sonnet, opus, fable) and the session
commands. They are not checked against Claude Code documentation here. last-verified: 2026-10-25
for the harness files only. When Claude Code renames a model or a command, update the skill, the
routing file and `MODEL-ROUTING.md` together.
