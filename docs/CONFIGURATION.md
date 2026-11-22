# Configuration

*Who this is for:* people who want to tune, extend or audit the harness. Every knob is listed here.
If you only want to use it, the Beginner's Guide (`docs/GUIDE.md`) is enough.

## Plugin mode — what travels in the plugin and what does not

| Component | Plugin mode | Notes |
|---|---|---|
| 27 skills | `/it-engine-lab:<name>` (`/it-engine-lab:protocol`, `/it-engine-lab:harness-doctor`, …) | namespaced by Claude Code |
| 10 sub-agents | `it-engine-lab:<name>` (`it-engine-lab:planner`, `it-engine-lab:critic`, …) | the bare name also resolves when unambiguous; `claude plugin details` shows "Agents (0)" (declared by path) but `/agents` lists them |
| 9 hooks | run from the plugin (`hooks.json`) | the critical-action policy is read from the plugin's `harness/restrictions/critical-actions.txt`; a project may override it with its own copy |
| Router + Constitution | injected by `session-context.sh` at `SessionStart` (startup, resume, compact, clear) in **three blocks**: `governance` (plugin mapping + router, ≈ 7.7K chars), `constitution` (≈ 5.2K), `state` (< 1K) | plugins never load `CLAUDE.md`; Claude Code caps each hook's output at 10,000 characters and shows the model only a 2 KB preview of anything longer — one block silently dropped the Constitution. Skipped when the project's own `CLAUDE.md` already carries the router. The governance block also reports `Status of this project: settings=… rules=…` |
| Project artifacts | `harness/state/`, `harness/specs/projects/<slug>/`, `harness/feedback/LESSONS.md` **in the project**, created by `/it-engine-lab:protocol start` | until then hook state (unverified flag, audit, snapshots) is kept under `CLAUDE_PLUGIN_DATA`, never inside the repository |
| Permission rules, `env` and the 11 path-scoped rules | **not** carried by a plugin (Claude Code applies only `agent`/`subagentStatusLine` from plugin settings; plugins have no rules component) | copied **once per project** by `bash "<plugin root>/scripts/install.sh" --settings-into <repo>` (the session-start block and `/it-engine-lab:harness-doctor` print the exact command and report whether the project is set up); hooks omitted (the plugin runs them); model untouched; existing rule files never overwritten; `.gitignore` entries added |

Do not enable the plugin inside the harness repository or an embedded install (hooks would run
twice through `settings.json` and `hooks.json`).

## `.claude/settings.json` (shared)

| Key | Value shipped | Why / how to change |
|---|---|---|
| `model` | `opus` | the orchestrator reasons and dispatches; cheaper days: `/model opusplan` or `sonnet` |
| `effortLevel` | `medium` | balanced default for the orchestrator; `/effort high` for hard planning sessions, `low` for routine edits. `CLAUDE_CODE_EFFORT_LEVEL` overrides it |
| `permissions.defaultMode` | `acceptEdits` | edits in the project proceed; commands follow rules. `plan` for exploration; `auto` for unattended low-risk runs; `dontAsk` for CI |
| `permissions.allow` | read-only inspection, local build/test/lint, official docs domains | add your own safe commands (`Bash(make e2e *)`) |
| `permissions.ask` | every mutation of shared/remote state | tighten by moving items to `deny`; loosen only with a reason in `DECISIONS.md` |
| `permissions.deny` | secrets, state, key material, force-push, host destruction | never loosen; add more secret paths if your stack has them |
| `env.IT_ENGINE_LAB_STOP_GATE` | `1` | `0` disables the verify-before-done nudge |
| `env.IT_ENGINE_LAB_LINT_ON_EDIT` | `1` | `0` disables syntax checks after edits (keeps the unverified flag) |
| `env.IT_ENGINE_LAB_AUDIT` | `1` | `0` stops writing `audit.jsonl` (the retro loses its best input) |
| `env.IT_ENGINE_LAB_PROD_PATTERNS` | `prod\|production\|prd\|live` | regex that marks kube contexts, AWS profiles, Azure subscriptions and Terraform workspaces as production |
| `hooks` | 9 hooks (see table below), each `bash "$CLAUDE_PROJECT_DIR/.claude/hooks/<name>.sh"` | edit only with a reason; run `scripts/test-hooks.sh` after. Keep the `bash "…"` form: it needs no exec bit and survives paths with spaces |

Settings precedence: managed → CLI flags → `settings.local.json` → `settings.json` → user.
Lists (`allow`/`ask`/`deny`) merge across scopes; scalars (`model`) take the most specific.

## Hooks

Every hook sources `.claude/hooks/lib.sh`, which resolves two roots: `HK_HARNESS` (where the harness
files live — `CLAUDE_PLUGIN_ROOT` in plugin mode, otherwise the parent of `.claude/hooks`) and
`HK_ROOT` (the project — `CLAUDE_PROJECT_DIR`). The critical-action policy is read from the project's
`harness/restrictions/critical-actions.txt` when it exists, else from the harness copy; state goes to
the project's `harness/state/` when the project has a `harness/` directory, else (plugin enabled in an
ordinary repository) to `CLAUDE_PLUGIN_DATA/state/<project-path-slug>/`, so hooks never create files
inside a repository that did not opt in. `harness/.install-mode` (written by `install.sh --into`)
tells the hooks and the doctor an install is embedded.


| Event | Script | Effect |
|---|---|---|
| `SessionStart` (startup/resume/compact/clear) | `session-context.sh state` | injects project phase, next action, open tasks, the 3 most recent lessons (≤ 25 lines). Plugin mode registers two more parts — `governance` (plugin mapping + router, ≈ 7.5K chars) and `constitution` (≈ 5.2K chars) — when the project does not load the router itself; three blocks because Claude Code caps each hook's output at 10,000 characters (longer output reaches the model as a 2 KB preview) |
| `UserPromptSubmit` | `inject-phase.sh` | one line of state per prompt when a project is active; when the prompt contains a credential (cloud keys, tokens, private keys, passwords, credentials in URLs) a just-in-time Art. IV instruction for that turn — never logs or repeats the secret |
| `PreToolUse` Bash | `guard-critical.sh` | deny/ask from `critical-actions.txt` + prod-context + secret detection |
| `PreToolUse` Bash | `filter-test-output.sh` | rewrites test runners: full log to file, failures + tail to context |
| `PreToolUse` Edit/Write | `protect-files.sh` | deny secrets/state/lockfiles/VCS; ask on governance files |
| `PostToolUse` Edit/Write | `post-edit-check.sh` | syntax/lint on the edited file (errors only); sets the unverified flag |
| `PostToolUse` Bash, Agent | `audit-log.sh` | appends `audit.jsonl` (commands, durations, sub-agent runs); clears the flag after a verification command |
| `PreCompact` | `pre-compact.sh` | snapshot of phase/branch/modified files for re-injection |
| `Stop` | `stop-gate.sh` | blocks once when edits were not verified |

Disable a single hook by removing its entry from `settings.json` (workspace/embedded) or
`.claude/hooks/hooks.json` (plugin; keep both in sync — the doctor checks parity), or switch a
behaviour off with its env flag below; disable all with `"disableAllHooks": true` in a local
settings file (not recommended).

## Skills that inject shell output (`` !`command` ``)

A skill may embed `` !`command` `` so the command's output is inserted into the skill *before* Claude
reads it (`harness-doctor` does this with its validator). Three rules, learned the hard way:

1. **No prompt is possible at that moment.** Claude Code checks every subcommand against the
   permission rules and, if any part is not explicitly allowed, aborts the whole skill with
   `Shell command permission check failed for pattern "..."`. Pre-approve the command in the
   skill's own frontmatter and keep the two in sync:
   ```yaml
   allowed-tools: 'Bash(bash "${CLAUDE_SKILL_DIR}/scripts/validate.sh" *)'
   ```
   `${CLAUDE_SKILL_DIR}` is substituted in both the rule and the command; quote it, because a
   folder name with spaces (`IT Engine Lab Doctor`) would otherwise split the path. Matching is
   literal text, so the rule must carry the same quotes as the command.
2. **One simple command.** `|`, `&&`, `;` and redirections split the text into parts that each need
   their own allow rule (`tail` was allowed, `bash … 2>&1` was not — hence the error). Make the
   script produce the right output itself (`validate.sh --report`).
3. **Exit 0 always.** A non-zero exit aborts the skill too, which for a doctor means it disappears
   exactly when it finds problems. `--report` prints FAIL/WARN + summary and exits 0; the exit code
   for CI stays in `scripts/install.sh --check`.

The validator flags any `SKILL.md` that injects commands without `allowed-tools`.

## Parameter reference — everything you can set

### Environment variables read by the harness hooks

Set them in `settings.json` → `env` (shared), `settings.local.json` → `env` (personal) or your shell.

| Variable | Default | Effect |
|---|---|---|
| `IT_ENGINE_LAB_STOP_GATE` | `1` | `0` turns off the verify-before-done gate (`stop-gate.sh`) |
| `IT_ENGINE_LAB_LINT_ON_EDIT` | `1` | `0` skips the syntax/lint check after edits (the unverified flag is still set) |
| `IT_ENGINE_LAB_AUDIT` | `1` | `0` stops writing `harness/state/audit.jsonl` (the runbook and retro lose their best input) |
| `IT_ENGINE_LAB_PROD_PATTERNS` | `prod\|production\|prd\|live` | extended regex marking kube contexts, AWS profiles, Azure subscriptions and Terraform workspaces/paths as production → those commands always ask |

> The former `IT_HARNESS_*` names are still read as a deprecated fallback, so existing project
> settings keep working; new installs use `IT_ENGINE_LAB_*`.

Plugin mode: `env` blocks are not carried by plugins; set these in the project's settings
(`install.sh --settings-into`) or your shell. Hooks also read `CLAUDE_PROJECT_DIR`, `CLAUDE_PLUGIN_ROOT`
and `CLAUDE_PLUGIN_DATA`, which Claude Code sets.

### Claude Code variables that matter for this harness

| Variable | Use |
|---|---|
| `CLAUDE_CODE_EFFORT_LEVEL` | session effort (`low`…`max`); overrides `effortLevel` |
| `ANTHROPIC_MODEL` | main model for the session (e.g. pin it in CI) |
| `CLAUDE_CODE_SUBAGENT_MODEL` | default model for sub-agents that set none — the harness agents set their own, so it applies only to built-ins; add `CLAUDE_CODE_SUBAGENT_MODEL_FORCE=1` (2.1.257+) to force one model on every sub-agent (cost-capped days) |
| `CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1` | clone the GitHub marketplace over HTTPS (CI, containers, no SSH key) |
| `BASH_DEFAULT_TIMEOUT_MS` | longer default timeout for slow test suites / plans |
| `CLAUDE_CODE_RETRY_WATCHDOG=1` | unattended runs (CI, evals) wait out rate limits instead of failing |

### `harness/models/routing.yaml`

| Key | Shipped | Meaning |
|---|---|---|
| `t3_enabled` | `false` | `true` allows assignment/escalation to the `fable` tier |
| `adhoc_classifier` | `false` | `true` adds a prompt-time tier classifier for work outside the protocol (costs tokens per prompt) |
| `tiers.T0…T3` | haiku/low · sonnet/medium · opus/high · fable/high | alias + effort per tier |
| `critical_touches` | prod, iam, secret, delete, network, dns, payment, pii, … | substrings that force a task to T2 |
| `rules` | 8 rules, first match wins | criticality/phase/type/size → tier + effort |
| `escalation.failed_verifications_per_tier` | `2` | failed checks before moving one tier up |
| `escalation.max_escalations_per_project` | `3` | then stop and ask the user to re-plan |
| `escalation.cap` | `T2` | highest automatic tier (T3 only if `t3_enabled`) |
| `subagent_defaults` | per agent | documentation of the agent frontmatter values |
| `session_defaults` | opus / medium / `opusplan` | main-session recommendation |

### `harness/restrictions/critical-actions.txt`

One rule per line: `deny ::: <extended regex> ::: <reason>` or `ask ::: <regex> ::: <reason>`
(case-insensitive, matched against the whole Bash command; separator is space-three-colons-space).
`deny` cancels and returns the reason to Claude; `ask` forces the confirmation prompt even when an
allow rule matches. 96 rules ship (20 deny, 76 ask). A project can override the file by keeping its own copy at the
same path (plugin mode reads the project copy first). Add a `guard` line to `scripts/test-hooks.sh`
for every new rule.

### Skills (slash commands) and their arguments

Workspace/embedded: `/<name>`. Plugin: `/it-engine-lab:<name>`.

| Command | Arguments | Notes |
|---|---|---|
| `/protocol` | `start <slug> "<brief>"` · `status` · `next` · `<phase>` · `block "<reason>"` · `close` | 7-phase driver |
| `/sdd-spec` | `<slug> "<brief or path>"` | standalone spec |
| `/sdd-plan` · `/sdd-tasks` | `<slug>` | plan; tiered tasks |
| `/route` | `<task-id \| "description"> [T0\|T1\|T2\|T3] [low\|medium\|high\|xhigh]` | show/override tier (recorded in DECISIONS.md) |
| `/stack-advisor` · `/repo-strategy` | `"<brief>"` | stack scoring; repo layout + git model |
| `/credentials` | `<slug> \| recheck` | phase 4, user-only |
| `/runbook` | `<slug \| system> [--html]` | manual from evidence |
| `/retro` | `[slug]` | lessons + harness patch proposals |
| `/harness-doctor` | `[--fix]` | self-check, user-only |
| 13 `role-*` skills | — | loaded automatically by task signals (see `CLAUDE.md`) |

### Scripts

| Command | Purpose |
|---|---|
| `scripts/install.sh --preflight` | prerequisites (Claude Code ≥ 2.1.269, bash, git ≥ 2.31, jq/python3, optional tools) |
| `scripts/install.sh --check` | full validator with exit code (CI) |
| `scripts/install.sh --repair [--from-git] [--test]` | after a move/copy/clone: inventory, exec bits, quarantine, CRLF, state; never fabricates files |
| `scripts/install.sh --into <repo>` | embedded install (`.claude/`, `harness/`, router, Constitution, `.gitignore` entries); the harness's `model`/`effortLevel` are not copied; the project's `LESSONS.md` starts empty |
| `scripts/install.sh --settings-into <repo>` | plugin mode, once per project: permissions (incl. `defaultMode: acceptEdits`) + env, the 11 path-scoped rules (never overwriting yours) and the runtime `.gitignore` entries; leaves hooks to the plugin and model/effort to you; re-running is safe |
| `scripts/install.sh --scaffold <dir> <slug>` | new project folder from the template |
| `scripts/install.sh --plugin` | plugin install commands and notes |
| `scripts/test-hooks.sh` | 239 guardrail tests (needs jq) |
| `.claude/skills/harness-doctor/scripts/validate.sh [root] [--report]` | validator; `--report` = FAIL/WARN only, always exit 0 |
| `claude plugin eval .` | behavioural suite — flags in `docs/TESTING.md` |

### Agent frontmatter you may tune

`model`, `effort`, `maxTurns`, `tools`/`disallowedTools`, `memory`, `color` in `.claude/agents/<name>.md`
(table below). In plugin mode Claude Code ignores `permissionMode`, `hooks` and `mcpServers` on plugin
agents; the harness agents use none of them.

## Policies

- `harness/restrictions/critical-actions.txt` — `deny ::: <regex> ::: <reason>` /
  `ask ::: <regex> ::: <reason>`; first section explains the format; test with
  `scripts/test-hooks.sh` (add a `guard` line per new pattern).
- `harness/models/routing.yaml` — tiers, rules (first match wins), escalation, sub-agent
  defaults, `t3_enabled`, `adhoc_classifier`.

## Sub-agent defaults

| Agent | Model | Effort | Tools | Memory |
|---|---|---|---|---|
| planner | opus | high | read, inspect, write specs | — |
| critic | opus | high | read-only + Bash for checks | project |
| researcher | sonnet | low | web + read | — |
| credential-checker | sonnet | low | Bash read-only, edit status columns | — |
| implementer | sonnet | medium | full (no remote mutations) | — |
| tester | sonnet | medium | full test tooling | — |
| security-reviewer | opus | medium | read-only + scanners | project |
| doc-writer | haiku | medium | read + write docs | — |
| retro | haiku | medium | read + append lessons | project |

Change a default in the agent's frontmatter; per-dispatch overrides use the Agent tool's `model`
parameter (that is how `tasks.md` tiers are honoured). A session-wide cap:
`CLAUDE_CODE_SUBAGENT_MODEL=sonnet` (+ `_FORCE=1` to override frontmatter).

## Token budget knobs

- Keep `CLAUDE.md` < 200 lines; move anything situational to a skill. `claude plugin details it-engine-lab`
  shows the measured always-on and on-invoke cost of every skill.
- Skill descriptions ≤ ~400 chars; `disable-model-invocation: true` for user-only skills removes
  their description from context (`credentials`, `harness-doctor` ship this way).
- `/context` shows what is loaded in the current session; eval runs report cost per case (`docs/TESTING.md`).
- Compaction instructions live at the end of `CLAUDE.md`; `/compact <focus>` when needed;
  `/clear` between unrelated tasks (`PROGRESS.md` keeps the state).

## MCP servers (optional)

Prefer CLIs (`gh`, `aws`, `az`, `kubectl`, `terraform`) — zero per-tool context cost. Add MCP
servers only for systems without a CLI (ticketing/wiki, observability SaaS), in `.mcp.json` at the
project root; tool schemas are deferred until used. Allow their tools explicitly
(`mcp__<server>__<tool>`) and keep mutating tools under `ask`.

## Team conventions

- Commit `.claude/settings.json`, `.claude/agents`, `.claude/skills`, `.claude/rules`,
  `.claude/hooks`, `harness/` (except runtime files), `CLAUDE.md`, `CONSTITUTION.md`.
- Never commit `settings.local.json`, `CLAUDE.local.md`, `.env*`, `audit.jsonl`.
- Changes to governance files go through PR review like code; `CHANGELOG.md` records them.
