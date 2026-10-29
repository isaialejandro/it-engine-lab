# runbook

> Writes the operations manual from what was actually run, not from memory.

Commands: `/runbook` (workspace) · `/it-engine-lab:runbook` (plugin) · Type: process

## What it does

It writes a step-by-step operations manual (a runbook), or a user manual, for a system. The evidence
comes from the project log, the audit log of commands that ran, the test results and the decision log.
Every step either maps to a command that ran or is marked as untested. The standard sections are an
overview, prerequisites, procedures (deploy, rollback, scale, backup and restore, credential rotation,
maintenance), monitoring, a troubleshooting table and known limitations. The output is Markdown; an
HTML version is made only with `--html`.

## Why it exists

A manual written from memory describes what the team intended, not what runs. The on-call person at
three in the morning then follows steps that fail. Tying each step to a command that really ran is the
cure, and it serves Constitution Art. I (evidence before claims).

## When it runs

- **Automatically** for requests such as "write a runbook", "how-to for the operators" or "a hand-over
  document".
- **On demand** with `/runbook <slug or system name> [--html]`.
- **In the protocol**: phase 7 (finalization), step 1, before the retrospective.

## How it works

1. Collect the evidence: the repository paths, the project log, the audit log's command lines (read
   with a filter, never in full), the test results, the decisions and the existing READMEs.
2. Give the job to the `doc-writer` agent, with the evidence list, the template, the audience (operators
   with less context) and the output path.
3. Review the result against the evidence rule. Each step maps to a command that ran or is marked
   untested. Secrets appear as names only. A troubleshooting table exists. Every procedure that changes
   something has a rollback.
4. Offer to publish a copy to a wiki such as Confluence. The repository stays the source of truth.
5. Report the file paths, the untested steps and the values still marked TBD.

## What it produces

- `harness/specs/projects/<slug>/runbook.md`, or `docs/runbooks/<system>.md` inside the repository.
- With `--html`, an HTML copy of the same file.
- In chat: the file paths, the untested steps and the open TBD values.

## How it fits the harness

| Connects to | How |
|---|---|
| Protocol phases | Phase 7, step 1; its file is checked at gate G7. |
| Other skills | `retro` (runs next in phase 7); `git-workflow` (rollback is the previous tag); role skills such as `role-sre` and `role-sysadmin` also cover runbooks. |
| Sub-agents | `doc-writer` (haiku, medium effort) writes the file. |
| Hooks, rules, templates | `harness/specs/TEMPLATE-runbook.md`; `harness/state/audit.jsonl`, the gitignored log of commands (each line has `event` and `cmd` keys); `harness/state/PROGRESS.md`. |

## Cost

- **Always loaded:** about 85 tokens (its description).
- **When used:** about 450 tokens for `SKILL.md` and about 300 for `TEMPLATE-runbook.md`. The audit log
  is about 575 KB, so it is filtered with a query tool and never loaded whole.

## Files

| File | Purpose |
|---|---|
| `.claude/skills/runbook/SKILL.md` | the evidence gathering, the review rules and the output paths |
| `harness/specs/TEMPLATE-runbook.md` | the section layout of the manual |
| `harness/state/audit.jsonl` | the command evidence, read with a filter |

## How to check it works

No eval exercises this skill. After phase 5 of a project, run `/runbook <slug>`. A good result has each
numbered step traced to a command in the audit log (or marked untested), secrets shown as variable names
only, a troubleshooting table, and a rollback under the deploy procedure. The command-log filter is
`jq -r 'select(.event=="bash") | .cmd'` on the audit file.

## Maintenance

The evidence step depends on the audit log format written by the hooks. If the keys `event` or `cmd`
change, update the filter in step 1. Keep the procedure headings of the template in line with the review
rules in step 3. This page holds no facts that expire.
