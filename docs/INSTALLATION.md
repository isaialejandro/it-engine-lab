# Installation

## Requirements

- Claude Code (CLI, desktop app, or IDE extension). Features used: sub-agent frontmatter
  (`model`, `effort`, `skills`, `memory`), skills with `references/`, `.claude/rules/` with
  `paths:`, hooks (`PreToolUse`, `PostToolUse`, `UserPromptSubmit`, `SessionStart`, `PreCompact`,
  `Stop`), permission rules, `effortLevel`. Keep Claude Code current (`claude --version`;
  `claude update`); the harness was built against the docs as of October 2026.
- `bash`, `git`, and preferably `jq` (hooks fall back to `python3` without it).
- Optional linters picked up automatically by the post-edit hook: `ruff`, `shellcheck`,
  `yamllint`, `hadolint`, `terraform`, `gofmt`, `sqlfluff`, `node`. No YAML library is needed at
  runtime (`routing.yaml` is read by Claude, not parsed by code); YAML *syntax* checks use
  `yamllint`, PyYAML or the Ruby that ships with macOS, whichever exists, and are skipped with an
  "optional" note otherwise. To enable them explicitly: `brew install yamllint`.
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
(`@CLAUDE.harness.md` import; merge `permissions`, `hooks`, `env`). The installer records
`harness/.install-mode = embedded` so the doctor checks the embedded inventory, and the doctor FAILS
until `CLAUDE.md` contains the `@CLAUDE.harness.md` line — without it no always-on rule loads.

## Mode C — Plugin (skills, agents, hooks and governance in any project)

```bash
# validate both manifests (the marketplace file, then the plugin itself)
claude plugin validate "/path/to/IT-Harness-Doctor"
claude plugin validate "/path/to/IT-Harness-Doctor/.claude-plugin/plugin.json"
# register this folder as a local marketplace and install — the plugin is loaded in place, so
# edits in the folder are live
claude plugin marketplace add "/path/to/IT-Harness-Doctor"
claude plugin install it-harness@it-harness-marketplace
```
`scripts/install.sh --plugin` prints the same commands with the notes below.

What plugin mode gives you, in every project where the plugin is enabled:

| Component | Plugin mode | Notes |
|---|---|---|
| 26 skills | `/it-harness:<name>` (`/it-harness:protocol`, `/it-harness:harness-doctor`, …) | namespaced by Claude Code |
| 9 sub-agents | `it-harness:<name>` (`it-harness:planner`, `it-harness:critic`, …) | the bare name also resolves when unambiguous |
| 9 hooks | run from the plugin (`hooks.json`) | the critical-action policy is read from the plugin's `harness/restrictions/critical-actions.txt`; a project may override it with its own copy |
| Router + Constitution | injected by `session-context.sh` at `SessionStart` (startup, resume, compact, clear) | plugins never load `CLAUDE.md`, so the hook injects the same ~3K tokens a workspace session gets as project context; skipped when the project's own `CLAUDE.md` already carries the router |
| Project artifacts | `harness/state/`, `harness/specs/projects/<slug>/`, `harness/feedback/LESSONS.md` **in the project**, created by `/it-harness:protocol start` | until then hook state (unverified flag, audit, snapshots) is kept under `CLAUDE_PLUGIN_DATA`, never inside your repository |
| Permission rules and `env` | **not** carried by a plugin (Claude Code only applies `agent`/`subagentStatusLine` from plugin settings) | copy them per project: `bash /path/to/IT-Harness-Doctor/scripts/install.sh --settings-into /path/to/your/repo` (hooks block omitted — the plugin runs them) |

Expected validator output: the marketplace passes; `plugin.json` passes with one warning,
`CLAUDE.md at the plugin root is not loaded as project context`. That warning is by design — it is
exactly the gap `session-context.sh` closes — and `/it-harness:harness-doctor` reports it as such.

Do not enable the plugin inside the harness repository itself (its hooks would run twice through
`settings.json` and `hooks.json`); use workspace mode there.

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

## Moving, copying, cloning or unzipping the harness

Nothing in the harness depends on where the folder lives: hooks resolve `"$CLAUDE_PROJECT_DIR"`
(set by Claude Code for the trusted folder), scripts resolve their own location
(`$(dirname "$0")/..`), and every other path is relative to the root. Spaces in the path are fine
because every hook command quotes the variable. What *does* break a move is leaving part of the
tree behind — above all the hidden directories `.claude/` (settings, hooks, skills, agents, rules)
and `.claude-plugin/`, which Finder, `cp *`, some zip tools and some sync clients skip.

**Automated (2 minutes):**

```bash
cd "/new/location/IT-Harness-Doctor"
bash scripts/install.sh --repair --test     # or: bash scripts/repair.sh --test
```
The repair verifies the inventory in `scripts/inventory.txt` (every file present *and non-empty*),
fixes executable bits, clears the macOS quarantine attribute, converts CRLF endings, recreates
`harness/state/` and runs the validator and the 58 hook tests. It never fabricates harness files:
if anything is missing it tells you which files and how to restore them (`--from-git` restores
tracked files automatically).

**Manual (5 minutes) — the same steps by hand:**

1. Confirm you copied the *whole* tree, hidden folders included:
   `ls -la` must show `.claude`, `.claude-plugin`, `.gitignore`, `CLAUDE.md`, `CONSTITUTION.md`,
   `harness`, `scripts`, `docs`, `templates`. On macOS press ⌘⇧. in Finder to see hidden files;
   when copying with the shell use `cp -R "/old/IT-Harness-Doctor" "/new/"` (the folder itself,
   not `*`).
2. If `.claude/` or `.claude-plugin/` is missing, restore it — do not recreate it by hand:
   - tracked in git → `git checkout HEAD -- .claude .claude-plugin`
   - another complete copy → `cp -R "/complete/harness/.claude" "/complete/harness/.claude-plugin" .`
   - release bundle → `tar -xzf it-harness-<version>.tgz -C .`
3. Executable bits (lost by some zip/sync tools):
   `chmod +x .claude/hooks/*.sh .claude/skills/harness-doctor/scripts/validate.sh scripts/*.sh`
4. Downloaded as a zip on macOS → `xattr -dr com.apple.quarantine .claude scripts`
5. Checked out on Windows with autocrlf → convert hooks and scripts to LF.
6. Runtime state: `mkdir -p harness/state && ls harness/state/PROGRESS.md` (recreate from the
   frontmatter shown in `harness/protocol/PROTOCOL.md` if it is gone).
7. Verify: `bash scripts/install.sh --check` (expect `0 fail`) and `bash scripts/test-hooks.sh`
   (expect `0 failed`, needs `jq`).
8. Open Claude Code in the folder, trust it when asked, run `/harness-doctor`.

Finally, keep `.claude/` and `.claude-plugin/` committed — they are the harness. Check with
`git ls-files .claude | wc -l` (expect ~80); if it prints 0, run
`git add .claude .claude-plugin && git commit -m "chore: track harness configuration"`.

## Upgrading the harness

Pull the new version, run `scripts/install.sh --check` and `scripts/test-hooks.sh`, read
`CHANGELOG.md`, and re-run `/harness-doctor` in a session. Local changes to `critical-actions.txt`
and `routing.yaml` are yours — merge them, don't overwrite.

## Uninstall

Remove `.claude/` (agents, skills, rules, hooks, settings), `harness/`, `CLAUDE.md`,
`CONSTITUTION.md` and the gitignore entries. Plugin mode: `claude plugin uninstall it-harness`.
