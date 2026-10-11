# Installation

## Requirements

| Requirement | Minimum | Why |
|---|---|---|
| Claude Code (CLI, desktop app or IDE extension) | **2.1.269** (2.1.292+ recommended) | hook/skill/agent fields used here, `claude plugin eval`; 2.1.292 adds `claude plugin install --marketplace` |
| bash | 3.2 (macOS default works) | hooks and scripts |
| git | 2.31 | clone/marketplace; `claude plugin eval` refuses older git |
| jq | recommended | hooks parse JSON with jq, falling back to python3; `scripts/test-hooks.sh` needs jq |

`bash scripts/install.sh --preflight` checks all of them and lists the optional tools it found:
linters picked up by the post-edit hook (`ruff`, `shellcheck`, `yamllint`, `hadolint`, `terraform`,
`gofmt`, `sqlfluff`, `node`) and scanners used in phase 6 (`trivy`, `checkov`/`tfsec`, `semgrep`,
`gitleaks`). No YAML library is needed at runtime (`routing.yaml` is read by Claude, not parsed by
code); YAML syntax checks use `yamllint`, PyYAML or the Ruby that ships with macOS, whichever exists.

Pick a mode: **plugin** (any project, plug-and-play — start here: [Mode C](#mode-c--plugin-skills-agents-hooks-and-governance-in-any-project)),
**workspace** (this repository), **embedded** (copied into one repository).

## Mode A — Workspace (recommended, what this folder is)

1. `git clone https://github.com/isaialejandro/IT-Harness-Doctor && cd IT-Harness-Doctor`
2. `bash scripts/install.sh --preflight` → expect `0 fail`.
3. `bash scripts/install.sh --check` → expect `0 fail`; `bash scripts/test-hooks.sh` → expect `0 failed` (92 cases).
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
```
then, inside the session: `/harness-doctor`.
If the repo already has `CLAUDE.md` or `.claude/settings.json`, the installer writes
`CLAUDE.harness.md` / `settings.harness.json` beside them and tells you how to merge
(`@CLAUDE.harness.md` import; merge `permissions`, `hooks`, `env`). The installer records
`harness/.install-mode = embedded` so the doctor checks the embedded inventory, and the doctor FAILS
until `CLAUDE.md` contains the `@CLAUDE.harness.md` line — without it no always-on rule loads.
Your repository keeps its own model choice (the harness's `model`/`effortLevel` are not copied — set
`"model": "opus"` in `.claude/settings.json` if you want the orchestrator on Opus as in workspace mode),
its own rules (a rule file with the same name is never overwritten), and starts with an empty
`harness/feedback/LESSONS.md`.

## Mode C — Plugin (skills, agents, hooks and governance in any project)

From GitHub — nothing to clone:

```bash
claude plugin install it-harness --marketplace isaialejandro/IT-Harness-Doctor     # Claude Code 2.1.292+
# or, any version / pinned release:
claude plugin marketplace add isaialejandro/IT-Harness-Doctor                      # append #v1.2.0 to pin
claude plugin install it-harness@it-harness-marketplace                            # --scope user|project|local
```
In a session: `/plugin install it-harness --marketplace isaialejandro/IT-Harness-Doctor` (2.1.275+).

| Install scope | Who gets it | Written to |
|---|---|---|
| `--scope user` (default) | you, every project | `~/.claude/settings.json` |
| `--scope project` | everyone in the repo (each runs the install once) | `.claude/settings.json` (commit it) |
| `--scope local` | you, this repo only | `.claude/settings.local.json` |

Update: `claude plugin update it-harness@it-harness-marketplace` (third-party marketplaces do not
auto-update by default). Remove: `claude plugin uninstall it-harness@it-harness-marketplace`.

From a local copy (development — loaded in place, edits are live):

```bash
claude plugin validate "/path/to/IT-Harness-Doctor"                          # marketplace (+ bundled plugin)
claude plugin validate "/path/to/IT-Harness-Doctor/.claude-plugin/plugin.json"   # plugin
claude plugin marketplace add "/path/to/IT-Harness-Doctor"
claude plugin install it-harness@it-harness-marketplace
# or for one session only: claude --plugin-dir "/path/to/IT-Harness-Doctor"
```
`scripts/install.sh --plugin` prints these commands with the notes below.

What plugin mode gives you, in every project where the plugin is enabled:

| Component | Plugin mode | Notes |
|---|---|---|
| 26 skills | `/it-harness:<name>` (`/it-harness:protocol`, `/it-harness:harness-doctor`, …) | namespaced by Claude Code |
| 9 sub-agents | `it-harness:<name>` (`it-harness:planner`, `it-harness:critic`, …) | the bare name also resolves when unambiguous |
| 9 hooks | run from the plugin (`hooks.json`) | the critical-action policy is read from the plugin's `harness/restrictions/critical-actions.txt`; a project may override it with its own copy |
| Router + Constitution | injected by `session-context.sh` at `SessionStart` (startup, resume, compact, clear) in **three blocks**: `governance` (plugin mapping + router), `constitution`, `state` | plugins never load `CLAUDE.md`, so the hook injects the same ~3K tokens a workspace session gets. Three blocks because Claude Code caps each hook's output at 10,000 characters and shows the model only a 2 KB preview of anything longer — one block silently dropped the Constitution. Skipped when the project's own `CLAUDE.md` already carries the router |
| Project artifacts | `harness/state/`, `harness/specs/projects/<slug>/`, `harness/feedback/LESSONS.md` **in the project**, created by `/it-harness:protocol start` | until then hook state (unverified flag, audit, snapshots) is kept under `CLAUDE_PLUGIN_DATA`, never inside your repository |
| Permission rules, `env` and the 11 path-scoped rules | **not** carried by a plugin (Claude Code applies only `agent`/`subagentStatusLine` from plugin settings, and plugins have no rules component) | copy them **once per project**: `bash "$HOME/.claude/plugins/cache/it-harness-marketplace/it-harness/<version>/scripts/install.sh" --settings-into /path/to/your/repo` — the session-start block and `/it-harness:harness-doctor` print the exact command for your machine and report whether the project is set up. Hooks are omitted (the plugin runs them); your model choice is untouched; a rule file you already have is never overwritten |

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
`harness/state/` and runs the validator and the 92 hook tests. It never fabricates harness files:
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
   - release archive → download `https://github.com/isaialejandro/IT-Harness-Doctor/archive/refs/tags/v<version>.tar.gz` and copy its `.claude/` and `.claude-plugin/`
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

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `claude plugin marketplace add owner/repo` fails or finds no plugin | the repository's default branch has no `.claude-plugin/marketplace.json` | install from a branch/tag that has it: `…/IT-Harness-Doctor#v1.2.0`; maintainers: merge to the default branch ([RELEASING.md](RELEASING.md)) |
| `claude plugin validate` warns `CLAUDE.md at the plugin root is not loaded` | by design: plugins never load CLAUDE.md | nothing to do — `session-context.sh` injects the router + Constitution in plugin mode |
| `claude plugin details it-harness` shows `Agents (0)` | the agents are declared by path in `plugin.json` and the details view does not count them | they load: `/agents` in a session lists `it-harness:planner` … |
| In plugin mode Claude says there is no Constitution in its context | a pre-hardening 1.2.0 build injected router + Constitution as one 13K-char block; Claude Code keeps only a 2 KB preview of hook output over 10,000 chars | update the plugin (`claude plugin update it-harness@it-harness-marketplace`); `/it-harness:harness-doctor` must list three `session-context.sh` blocks under the cap |
| Every command and edit asks for confirmation, with a message about `jq` | neither `jq` nor `python3` is installed, so the guard hooks cannot read their input and fail closed | `brew install jq` / `apt install jq`, then start a new session |
| Hooks never fire | folder not trusted (workspace/embedded), or plugin disabled | trust the folder when Claude Code asks; `claude plugin list` → `enabled` |
| Hook error `Permission denied` | a pre-1.2.0 install whose hook commands relied on the exec bit (lost by zip/sync tools) | update to ≥ 1.2.0 (commands are `bash "<path>"`), or `bash scripts/install.sh --repair` |
| `.claude/…/validate.sh: No such file or directory` after moving the folder | the hidden `.claude/` directory did not travel | `bash scripts/install.sh --repair` (it lists what is missing and where to restore it from) |
| `/harness-doctor` aborts: `Shell command permission check failed` | pre-1.0.2 skill (injected command not pre-approved) | update to ≥ 1.0.2 |
| `git commit` fails: `.git/index.lock: File exists` | a git process that could not delete its lock (e.g. a sandboxed tool) | make sure no git process is running, then remove `.git/index.lock` |
| `WARN routing.yaml syntax not checked` | no YAML parser on the machine | optional: `brew install yamllint` |
| Every turn end asks to verify | code was edited and no recognised check ran | run the project's test/lint, or state why not; `IT_HARNESS_STOP_GATE=0` disables it |
| A legitimate command is blocked by the policy | a `critical-actions.txt` pattern is too broad | narrow it or move it to `ask`; add a `guard` test; note it in `CHANGELOG.md` |

## Upgrading the harness

Pull the new version, run `scripts/install.sh --check` and `scripts/test-hooks.sh`, read
`CHANGELOG.md`, and re-run `/harness-doctor` in a session. Local changes to `critical-actions.txt`
and `routing.yaml` are yours — merge them, don't overwrite.

Plugin installs: after `claude plugin update`, re-run `--settings-into` in each project (it reports
what is already present and copies only what is missing).

Embedded installs have no `scripts/` folder: run the harness clone's scripts against the repo —
`bash /path/to/IT-Harness-Doctor/scripts/install.sh --into /path/to/repo` to upgrade, and
`bash /path/to/IT-Harness-Doctor/scripts/repair.sh /path/to/repo` to repair. When the repo already has a
`.claude/settings.json`, `--into` writes `.claude/settings.harness.json` instead; take its new hook
commands with `jq --slurpfile h .claude/settings.harness.json '.hooks = $h[0].hooks' .claude/settings.json > /tmp/s.json && mv /tmp/s.json .claude/settings.json`,
then `/harness-doctor`.

## Uninstall

Remove `.claude/` (agents, skills, rules, hooks, settings), `harness/`, `CLAUDE.md`,
`CONSTITUTION.md` and the gitignore entries. Plugin mode: `claude plugin uninstall it-harness@it-harness-marketplace`.
