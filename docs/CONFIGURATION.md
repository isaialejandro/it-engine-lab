# Configuration

## `.claude/settings.json` (shared)

| Key | Value shipped | Why / how to change |
|---|---|---|
| `model` | `opus` | the orchestrator reasons and dispatches; cheaper days: `/model opusplan` or `sonnet` |
| `effortLevel` | `medium` | Opus 5.5 at medium matches Opus 5 at high on Anthropic's evals; raise with `/effort high` for hard planning |
| `permissions.defaultMode` | `acceptEdits` | edits in the project proceed; commands follow rules. `plan` for exploration; `auto` for unattended low-risk runs; `dontAsk` for CI |
| `permissions.allow` | read-only inspection, local build/test/lint, official docs domains | add your own safe commands (`Bash(make e2e *)`) |
| `permissions.ask` | every mutation of shared/remote state | tighten by moving items to `deny`; loosen only with a reason in `DECISIONS.md` |
| `permissions.deny` | secrets, state, key material, force-push, host destruction | never loosen; add more secret paths if your stack has them |
| `env.IT_HARNESS_STOP_GATE` | `1` | `0` disables the verify-before-done nudge |
| `env.IT_HARNESS_LINT_ON_EDIT` | `1` | `0` disables syntax checks after edits (keeps the unverified flag) |
| `env.IT_HARNESS_AUDIT` | `1` | `0` stops writing `audit.jsonl` (the retro loses its best input) |
| `env.IT_HARNESS_PROD_PATTERNS` | `prod\|production\|prd\|live` | regex that marks kube contexts, AWS profiles, Azure subscriptions and Terraform workspaces as production |
| `hooks` | 9 hooks (see table below) | edit only with a reason; run `scripts/test-hooks.sh` after |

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
| `SessionStart` (startup/resume/compact/clear) | `session-context.sh` | injects project phase, next action, open tasks, last 3 lessons (≤ 25 lines) |
| `UserPromptSubmit` | `inject-phase.sh` | one line of state per prompt when a project is active |
| `PreToolUse` Bash | `guard-critical.sh` | deny/ask from `critical-actions.txt` + prod-context + secret detection |
| `PreToolUse` Bash | `filter-test-output.sh` | rewrites test runners: full log to file, failures + tail to context |
| `PreToolUse` Edit/Write | `protect-files.sh` | deny secrets/state/lockfiles/VCS; ask on governance files |
| `PostToolUse` Edit/Write | `post-edit-check.sh` | syntax/lint on the edited file (errors only); sets the unverified flag |
| `PostToolUse` Bash | `audit-log.sh` | appends `audit.jsonl`; clears the flag after a verification command |
| `PreCompact` | `pre-compact.sh` | snapshot of phase/branch/modified files for re-injection |
| `Stop` | `stop-gate.sh` | blocks once when edits were not verified |

Disable a single hook by removing its entry from `settings.json`; disable all with
`"disableAllHooks": true` in a local settings file (not recommended).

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
   folder name with spaces (`IT Harness Doctor`) would otherwise split the path. Matching is
   literal text, so the rule must carry the same quotes as the command.
2. **One simple command.** `|`, `&&`, `;` and redirections split the text into parts that each need
   their own allow rule (`tail` was allowed, `bash … 2>&1` was not — hence the error). Make the
   script produce the right output itself (`validate.sh --report`).
3. **Exit 0 always.** A non-zero exit aborts the skill too, which for a doctor means it disappears
   exactly when it finds problems. `--report` prints FAIL/WARN + summary and exits 0; the exit code
   for CI stays in `scripts/install.sh --check`.

The validator flags any `SKILL.md` that injects commands without `allowed-tools`.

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

- Keep `CLAUDE.md` < 200 lines (`/doctor` proposes trims); move anything situational to a skill.
- Skill descriptions ≤ ~400 chars; `disable-model-invocation: true` for user-only skills removes
  their description from context (`credentials`, `harness-doctor` ship this way).
- `/context` shows what is loaded; `/usage` shows attribution by skill/sub-agent and cache hits.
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
