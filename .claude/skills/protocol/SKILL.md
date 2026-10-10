---
name: protocol
description: "Drive the IT Harness 7-phase protocol for a project (framing → validation → structuring → credentials → development → test → finalization). Use whenever the user starts, resumes, advances, blocks or asks the status of a project, or mentions phases/gates/plan/spec/handover — even if they don't say \"protocol\"."
argument-hint: start <slug> "<brief>" | status | next | <phase-number> | block "<reason>" | close
---

# /protocol — phase driver

Arguments: `$ARGUMENTS`

State lives in the **project's** `harness/state/PROGRESS.md` (frontmatter contract in
`harness/protocol/PROTOCOL.md`). Read **only** the file of the phase you are in:
`harness/protocol/phases/0N-*.md`.

Harness root (phase files, templates, `routing.yaml`, guardrail documents): `${CLAUDE_SKILL_DIR}/../../..`
— the project itself in workspace/embedded mode, the plugin directory in plugin mode. Project artifacts
(`harness/state/`, `harness/specs/projects/<slug>/`, `harness/feedback/LESSONS.md`) always live in the
project. If `harness/state/PROGRESS.md` does not exist yet (plugin mode, first project), create
`harness/state/` and `harness/specs/projects/` in the project and copy the frontmatter template from
`${CLAUDE_SKILL_DIR}/../../../harness/protocol/PROTOCOL.md` before running `start`.

## Commands

- `start <slug> "<brief>"` — create `harness/specs/projects/<slug>/` from the templates
  (`spec.md` first; others when their phase begins), set `project`, `slug`, `phase: 1`,
  `phase_status: in_progress`, `next: draft spec`, log the start, then run phase 1.
- `status` — print the frontmatter, the gate table, the open tasks (first 5 from `tasks.md`) and
  the next action. No files are changed.
- `next` — verify the current phase's gate (artifact exists + checks ran + confirmation if the
  gate needs it). If passed: mark `gates.G<n>: passed`, increment `phase`, set `next`, log, and
  run the new phase's file. If not: set `phase_status: gate_pending|blocked` and say exactly what
  is missing.
- `<phase-number>` — jump to a phase (only backwards, for amendments; record the reason in
  `DECISIONS.md`).
- `block "<reason>"` — set `phase_status: blocked`, `next: <what unblocks>`, log; stop.
- `close` — only from phase 7 with G7 passed: final log line, `project: none`, `phase: 0`,
  `phase_status: idle`.

## Running a phase

1. Read `harness/protocol/phases/0N-*.md` and follow its steps; dispatch the sub-agents it names
   with complete prompts (task, role skill, paths, done criteria, output contract, model tier).
2. Keep the user informed with short status lines; ask gate questions with `AskUserQuestion`
   (recommended option first). If the user is absent, state the default and continue where the
   phase allows it ("default after statement"); never for G4 credentials or production actions.
3. Update `PROGRESS.md` before any risky step and after every task; one dated log line each.
4. Quick tasks (one-sentence diff, no risk) do not use the protocol; say so and proceed with
   the always-on rules.

## Gate checklist (apply at `next`)

| Gate | Evidence required |
|---|---|
| G1 | `spec.md` complete, no `[NEEDS CLARIFICATION]`, user confirmed scope |
| G2 | critic verdict PASS / PASS WITH RISKS (risks accepted or mitigated) appended to spec |
| G3 | `plan.md` gates ticked/justified, `tasks.md` with tiers + verify commands, user confirmed or default stated |
| G4 | every `credentials.md` row green or deferred with blocked tasks marked |
| G5 | all tasks `[x]` with evidence, tree clean, log updated |
| G6 | test-plan rows all resulted, required checks green, no open critical/high findings |
| G7 | docs + runbook from evidence, release artifacts, `LESSONS.md` entry, `PROGRESS.md` closed |
