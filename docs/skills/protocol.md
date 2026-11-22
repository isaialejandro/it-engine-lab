# protocol

> Runs a project through the seven phases, with a checkpoint after each one.

Commands: `/protocol` (workspace) · `/it-engine-lab:protocol` (plugin) · Type: process

## What it does

The protocol is the standard path for a project. It has seven phases: framing (write the spec),
validation (an independent reviewer checks the spec), structuring (plan and task list),
credentials (check every connection), development (build one task at a time), testing, and
finalization (documentation, release, lessons). Each phase ends at a gate. A gate is passed only
with evidence, and a status file records where the project is, so a long session can be resumed.

You start it with `/protocol start <slug> "<brief>"`. Then `status` shows where the project is,
`next` checks the current gate and moves on, `block "<reason>"` stops the project and says what
unblocks it, and `close` ends a finished project.

## Why it exists

Without a fixed order, work starts from a guess: code is written before the requirements are clear,
or a missing login is found two hours into a build. The gates put cheap checks first: a wrong
plan costs a whole development phase to redo. It serves Constitution Art. II (spec before code).

## When it runs

- **Automatically** when the request matches its description, for example "start a project for the
  orders API", "where are we on the payments project?" or "move to the next phase".
- **On demand** with the command above and one of its arguments.
- **In the protocol**: it is the protocol itself. Quick tasks (a one-sentence change with no risk)
  skip it.

## How it works

Safety rules of the commands: `start` never overwrites an active project (it asks first) or an existing
project folder (it reopens it); `close` is what resets the state after phase 7; a missing or unknown
argument behaves like `status`.

1. `start` creates the project folder under `harness/specs/projects/<slug>/`, sets the status to
   phase 1, and runs phase 1.
2. For each phase it reads only that phase's file, never all seven.
3. It gives the work to sub-agents with a complete prompt: task, role skill, files, done criteria,
   output format and model tier.
4. At a gate it asks the user, recommended option first. If there is no answer, it states its default
   and goes on, except for credentials and production actions, which always wait.
5. `next` checks the gate's evidence: the file exists, the checks ran, the confirmation is recorded.
   If the gate fails, the status becomes `blocked` or `gate_pending` and the missing item is named.
6. Before any risky step and after every task, the status file gets a dated log line.
7. Going back to an earlier phase is allowed only for an amendment, recorded in `DECISIONS.md`.

## What it produces

- `harness/state/PROGRESS.md`: the phase, gate results, next action and a dated log.
- The phase artifacts: `spec.md`, `plan.md`, `tasks.md`, `credentials.md`, `test-plan.md`,
  `runbook.md`, and a dated entry in `harness/feedback/LESSONS.md` at the end.

## How it fits the harness

| Connects to | How |
|---|---|
| Protocol phases | It drives all seven, reading one phase file at a time from `harness/protocol/phases/`. |
| Other skills | `sdd-spec` (phase 1), `sdd-plan`, `sdd-tasks` and `deploy-advisor` (phase 3), `credentials` (phase 4), `testing-strategy` (phase 6), `git-workflow` (phases 5 and 7), `runbook` and `retro` (phase 7). |
| Sub-agents | `planner` and `critic` (phases 2 and 3), `credential-checker`, `implementer`, `tester`, `evaluator`, `security-reviewer`, `doc-writer`, `retro`. |
| Hooks, rules, templates | `inject-phase.sh` and `session-context.sh` re-read the status file; `guard-critical.sh` asks before cloud, git and cluster changes; templates in `harness/specs/`. |

## Cost

- **Always loaded:** about 85 tokens (its description).
- **When used:** about 950 tokens for `SKILL.md`, about 700 for `PROTOCOL.md` (when the status file
  is created), plus about 500 for the one phase file being run.

## Files

| File | Purpose |
|---|---|
| `.claude/skills/protocol/SKILL.md` | the driver: commands, gate checklist, how to run a phase |
| `harness/protocol/PROTOCOL.md` | the phase table, gate rules and status-file contract |
| `harness/protocol/phases/01-framing.md` to `07-finalization.md` | one file per phase: steps, gate, anti-patterns |
| `harness/state/PROGRESS.md` | the live status: project, phase, gates, next action, log |

## How to check it works

Run the eval `evals/protocol-start-plugin-mode`. It starts `orders-api` in an empty folder and passes
when the Skill tool ran for `protocol`, `PROGRESS.md` names `orders-api`, and `spec.md` exists with
requirements, scope or assumptions. It needs write permission. For the negative case,
`evals/quick-task-skips-protocol` checks that a one-line question does not start the protocol.

## Maintenance

Keep these in step: the phase table in `PROTOCOL.md`, the gate checklist in `SKILL.md`, and each
phase file. The status-file keys are read by hooks, so they must not be renamed. When a gate
changes, change its phase file and the checklist together. This page holds no facts that expire.
