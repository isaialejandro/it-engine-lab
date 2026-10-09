# Installation

## Requirements

- Claude Code (CLI, desktop app, or IDE extension). Features used: sub-agent frontmatter
  (`model`, `effort`, `skills`, `memory`), skills with `references/`, `.claude/rules/` with
  `paths:`, hooks (`PreToolUse`, `PostToolUse`, `UserPromptSubmit`, `SessionStart`, `PreCompact`,
  `Stop`), permission rules, `effortLevel`. Keep Claude Code current (`claude --version`;
  `claude update`); the harness was built against the docs as of October 2026.
- `bash`, `git`, and preferably `jq` (hooks fall back to `python3` without it).
- Optional linters picked up automatically by the post-edit hook: `ruff`, `shellcheck`,
  `yamllint`, `hadolint`, `terraform`, `gofmt`, `sqlfluff`, `node`.
- Optional security scanners for phase 6: `trivy`, `checkov`/`tfsec`, `semgrep`, `gitleaks`.

## Mode A — Workspace (recommended, what this folder is)

1. Open a terminal in the harness folder (`IT Harness Engineering/`).
2. Run `bash scripts/install.sh --check` → expect `0 fail`.
3. Run `bash scripts/test-hooks.sh` → expect `0 failed`.
4. Start Claude Code: `claude`. Trust the folder when asked (project settings and hooks only run
   in trusted folders). Run `/harness-doctor`, then `/context` to confirm `CLAUDE.md` and the
   skills are loaded.
5. Put project repositories under `workspace/<repo>/` (gitignored by you, or git submodules), or
   attach them with `/add-dir <path>` — their nested `CLAUDE.md` (from
   `templates/project-scaffold/`) loads when Claude works inside them.
6. Start a project: `/protocol start <slug> "<brief>"`.

Optional personal overrides: copy `.claude/settings.local.json.example` to
`.claude/settings.local.json`; personal notes in `CLAUDE.local.md`.

## Mode B — Embedded in a repository

```bash
bash scripts/install.sh --into /path/to/your/repo
cd /path/to/your/repo && claude
/harness-doctor
```
If the repo already has `CLAUDE.md` or `.claude/settings.json`, the installer writes
`CLAUDE.harness.md` / `settings.harness.json` beside them and tells you how to merge
(`@CLAUDE.harness.md` import; merge `permissions`, `hooks`, `env`).

## Mode C — Plugin (skills, agents and hooks in any project)

```bash
claude plugin validate "/path/to/IT Harness Engineering"
claude plugin marketplace add "/path/to/IT Harness Engineering"
claude plugin install it-harness@it-harness-marketplace
```
Plugins do not load `CLAUDE.md`/`CONSTITUTION.md`; copy the always-on rules you want into the
target repo's `CLAUDE.md` (or import the Constitution with `@`). Do not enable the plugin inside
the harness folder itself (hooks would run twice). Skills appear as `/it-harness:<name>`.

## Mode D — Claude desktop app / Cowork

Open the harness folder as the project. The same `.claude/` configuration applies. In Cowork
sessions, shell commands run through the workspace tool; deny rules for `Bash` still apply,
allow rules do not carry over, so expect a few more confirmation prompts.

## Mode E — Headless, CI and scheduled runs

```bash
# status without a UI
claude -p "/protocol status"
# unattended task with a spend cap and fail-closed permissions
claude -p "Run task T-012 from harness/specs/projects/<slug>/tasks.md with the implementer flow" \
  --permission-mode dontAsk --max-budget-usd 5 --output-format json
```
Hooks and permission rules apply identically; anything that would prompt is denied in `dontAsk`
mode, which is the safe default for automation. Add allow rules for exactly the commands the
job needs.

## Mode F — Agent SDK or other systems

The harness is plain files. Any runtime that honours Claude Code project settings (Agent SDK with
project setting sources, Claude Code on the web, Bedrock/Vertex/Foundry deployments of Claude
Code) picks it up. For other orchestrators, reuse the pieces: `CONSTITUTION.md` and `CLAUDE.md` as
system prompt material, `harness/protocol/` as the workflow, `routing.yaml` as the router table,
`critical-actions.txt` as a command policy, and the skills as knowledge documents.

## Upgrading the harness

Pull the new version, run `scripts/install.sh --check` and `scripts/test-hooks.sh`, read
`CHANGELOG.md`, and re-run `/harness-doctor` in a session. Local changes to `critical-actions.txt`
and `routing.yaml` are yours — merge them, don't overwrite.

## Uninstall

Remove `.claude/` (agents, skills, rules, hooks, settings), `harness/`, `CLAUDE.md`,
`CONSTITUTION.md` and the gitignore entries. Plugin mode: `claude plugin uninstall it-harness`.
