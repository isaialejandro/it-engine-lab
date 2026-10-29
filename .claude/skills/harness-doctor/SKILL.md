---
name: harness-doctor
description: "Self-check of the IT Engine Lab installation — settings JSON, hook scripts (syntax, executable bit, simulated inputs), skill and agent frontmatter, CLAUDE.md size, routing.yaml, state files, and in plugin mode whether this project has the harness permissions and rules — with a report of what to fix. User-invoked only."
disable-model-invocation: true
argument-hint: [--fix]
allowed-tools: 'Bash(bash "${CLAUDE_SKILL_DIR}/scripts/validate.sh" *), Bash(bash ${CLAUDE_SKILL_DIR}/scripts/validate.sh *)'
---

# /harness-doctor — installation self-check

Validator report (FAIL and WARN lines only; PASS lines are omitted to save context):

```
!`bash "${CLAUDE_SKILL_DIR}/scripts/validate.sh" --report`
```

Then:
1. For each `FAIL`, explain the cause and the fix in one line; apply fixes only to non-governance
   files unless `--fix` was passed (governance files ask for confirmation through the hook).
2. Plugin mode: when the report says the project lacks the harness permissions or path-scoped rules,
   show the user the exact `install.sh --settings-into` command the report prints and offer to run it
   (it writes `.claude/settings.json`, `.claude/rules/` and `.gitignore` entries into their repository,
   so wait for their yes). Suggest `claude plugin validate .` when working on the plugin itself, and
   `/doctor prompt-audit` for a model-driven audit of instruction files.
3. Always-on budget: the validator already checks it (it WARNs when `CLAUDE.md` > 200 lines, a
   `SKILL.md` > 500 lines or a skill description > 1,536 characters); report its verdict instead of
   re-measuring with ad-hoc shell commands, which need approval and clutter the session.
4. If the report shows `missing` or `empty` inventory lines (typical after moving, copying or
   unzipping the folder without its hidden `.claude/` directory), do not recreate those files by
   hand: run `bash scripts/repair.sh` (or `scripts/install.sh --repair --test`; in an embedded install, run
   `bash <harness-copy>/scripts/repair.sh "<this repo>"` from a complete copy of the harness) — it restores
   executable bits and state and says exactly where to restore the missing files from
   (`docs/INSTALLATION.md`, "Moving, copying, cloning or unzipping the harness").
5. For the full PASS listing or an exit code for CI: `bash scripts/install.sh --check` in the harness
   repository; `bash .claude/skills/harness-doctor/scripts/validate.sh` in an embedded install (it has
   no `scripts/` folder); `bash "<plugin root>/scripts/install.sh" --check` for the plugin.

Maintenance note: the injected command above runs when the skill loads, with no permission prompt.
It works only because `allowed-tools` pre-approves it and `--report` always exits 0 — a pipe, a
redirection or a non-zero exit would abort the skill with
`Shell command permission check failed`. Keep the command and the rule in sync.
