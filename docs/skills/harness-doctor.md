# harness-doctor

> Checks that the harness is installed, complete and working, and reports what to fix.

Commands: `/harness-doctor` (workspace) · `/it-engine-lab:harness-doctor` (plugin) · Type: process

## What it does

It runs a self-check of the installation. The validator covers the settings file, the hook scripts
(syntax, the executable bit, and simulated inputs), the skill and agent frontmatter, the size of
`CLAUDE.md` and of each skill, the routing file, the state files, and, in plugin mode, whether the
project has the harness permissions. It also checks that every skill has a page in `docs/skills/` with
all ten sections. The report shows only the FAIL and WARN lines, then a verdict. The skill explains
each failure with its fix.

## Why it exists

A harness can break without a sign: a folder copied without its hidden `.claude` directory, a hook
missing its executable bit, or a skill description too long to load. Without a check, Claude works with
missing rules and nobody notices. The doctor is the safety net for everything `CLAUDE.md` assumes.

## When it runs

- **On demand only.** Claude never starts it by itself. Use `/harness-doctor`, or `/harness-doctor --fix`
  to let it apply fixes to governance files too.
- **Outside the protocol.** Run it after an install, a copy, an upgrade or a repair. The session hook
  also points to it when the router or the Constitution is missing.

## How it works

1. The validator script runs when the skill loads. It is pre-approved, so no prompt appears, and it
   always exits cleanly, so the skill is never aborted.
2. Each FAIL gets its cause and fix in one line. Non-governance files are fixed directly. Governance
   files are fixed only with `--fix`, and the hook still asks.
3. In plugin mode, when the project lacks the harness permissions, the skill shows the install command
   and waits for a yes before it writes anything.
4. When inventory files are missing or empty, it runs the repair script rather than recreating files by
   hand, because the repair script knows where to restore them from.
5. For the full list of passing checks, or an exit code for continuous integration, use the install
   script's check option.
6. The skill does not measure budgets itself. It reports the validator's verdict.

## What it produces

- A report in chat: the FAIL and WARN lines, a fix for each, and a final line. A clean run ends with
  `OK: no failures`; otherwise the line says how many failures there are.
- Nothing is changed unless `--fix` is given or the user says yes to a step.

## How it fits the harness

| Connects to | How |
|---|---|
| Protocol phases | Outside the protocol. |
| Other skills | `retro` (its patches must come with a skill page, which this checks). |
| Sub-agents | None. |
| Hooks, rules, templates | `.claude/skills/harness-doctor/scripts/validate.sh`; `scripts/repair.sh`; `scripts/install.sh --check`; `scripts/inventory.txt` (the files an install must have); the pages in `docs/skills/` (checked in workspace and plugin mode only). |

## Cost

- **Always loaded:** about 85 tokens (its description).
- **When used:** about 700 tokens for `SKILL.md`. The validator script (about 5,900 tokens if read) is
  run, not read into context; only its FAIL and WARN lines enter the chat.

## Files

| File | Purpose |
|---|---|
| `.claude/skills/harness-doctor/SKILL.md` | the procedure and the rules for applying fixes |
| `.claude/skills/harness-doctor/scripts/validate.sh` | the checks; prints the report |
| `scripts/repair.sh` | restores executable bits, state files and missing inventory items |
| `scripts/install.sh` | the full listing with `--check`, and the install into a project |
| `scripts/inventory.txt` | the list of files an installation must contain |

## How to check it works

Run `bash .claude/skills/harness-doctor/scripts/validate.sh` in the repository root. The expected result
is zero failures: no FAIL lines, and the last line reads `OK: no failures`. Warnings can appear; review
each one. In plugin mode, run `/it-engine-lab:harness-doctor` in the project.

## Maintenance

The validator's limits (the description length, the SKILL.md line count, the CLAUDE.md size) and the ten
section names come from the validator and `docs/skills/TEMPLATE.md`; keep them equal. The description
limit of 1,536 characters is a Claude Code listing limit, not a harness rule. last-verified: not checked
against Claude Code documentation when this page was written (2026-10-25). The command injected at the
top of `SKILL.md` must match its pre-approved rule in `allowed-tools`.
