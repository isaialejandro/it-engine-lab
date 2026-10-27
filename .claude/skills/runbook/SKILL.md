---
name: runbook
description: "Generate a step-by-step operations manual (runbook) or user manual from what was actually executed — PROGRESS.md, audit.jsonl commands, test results, configs — using the harness template; Markdown by default, HTML on request. Use when the user asks for a manual, runbook, how-to, installation guide or hand-over document."
argument-hint: <slug | system name> [--html]
---

# /runbook — manuals built from evidence

> Harness root (templates, phase files, `routing.yaml`, guardrail documents): `${CLAUDE_SKILL_DIR}/../../..` — the project itself in workspace/embedded mode, the plugin directory in plugin mode. Project artifacts (`harness/state/`, `harness/specs/projects/`, `harness/feedback/LESSONS.md`) always live in the project; `RETRO-TEMPLATE.md` and the other method files live at the harness root.


Arguments: `$ARGUMENTS`.

1. Gather evidence: the relevant repository paths, `harness/state/PROGRESS.md` log,
   `harness/state/audit.jsonl` (commands that ran: `jq -r 'select(.event=="bash") | .cmd'`),
   `test-plan.md` results, `DECISIONS.md`, existing READMEs.
2. Dispatch `doc-writer` with the evidence list, the template
   `harness/specs/TEMPLATE-runbook.md`, the audience (operators with less context) and the
   output path (`harness/specs/projects/<slug>/runbook.md`, or `docs/runbooks/<system>.md` in
   the repo; add `.html` conversion only with `--html`).
3. Review the result for the evidence rule: every step maps to a command that ran or is marked
   **(untested)**; secrets appear as names only; troubleshooting table present; rollback
   present for every mutating procedure.
4. Offer to publish to Confluence/wiki only as a copy; the repo stays the source of truth.

Output: the file path(s), the untested steps list, and the open TBD values.
