# Changelog

All notable changes to the harness. Versioning: patch = tuning (patterns, routing, templates),
minor = new skills/rules/agents, major = Constitution amendments.

## 1.1.0 — 2026-10-09

Plugin mode made real. `claude plugin validate` warned that `CLAUDE.md` at the plugin root is never
loaded; worse, in plugin mode the hooks looked for the policy file, state and lessons in the *user's*
project, so the critical-action policy silently did nothing and `harness/state/` was created in every
folder where the plugin was enabled.

- `lib.sh`: two roots — `HK_HARNESS` (harness files: `CLAUDE_PLUGIN_ROOT`, else the hooks' parent) and
  `HK_ROOT` (the project). Policy resolves project-override → harness copy. State goes to the project's
  `harness/state/` when a `harness/` directory exists, otherwise to `CLAUDE_PLUGIN_DATA`; the state
  directory is created lazily, only when a hook writes. `harness/.install-mode` marks embedded installs.
- `session-context.sh`: in plugin mode, when the project does not load the router itself, injects the
  router with the Constitution inlined (~3K tokens) plus the plugin mapping (`/it-harness:<skill>`,
  `it-harness:<agent>`, harness path vs project path, how to get permission rules).
- `install.sh`: `--settings-into <repo>` copies permissions/env for plugin users (hooks block dropped);
  `--into` records the mode and carries the inventory into the skill; `--plugin` explains the expected
  validator warning and what a plugin can and cannot carry.
- `harness-doctor`: root resolved from the script (validates the harness, not the user's project, in
  plugin mode); mode-aware inventory (`[ws]` entries skipped when embedded); parity checks —
  `settings.json` ↔ `hooks.json` hook scripts and events, `plugin.json` agents ↔ `.claude/agents/`,
  every manifest path exists; embedded router check (`@CLAUDE.harness.md` import is a FAIL when
  missing); marketplace description/source checks; plugin-mode injection presence.
- Process skills: a "Harness root" note (`${CLAUDE_SKILL_DIR}/../../..`) so template and phase paths
  resolve in plugin mode; `protocol` bootstraps `harness/state/` in a fresh project.
- `test-hooks.sh`: 9 plugin-mode cases (policy from plugin root, injection, no double injection, no
  files in the user's repo, state under `CLAUDE_PLUGIN_DATA`, stop gate, file protection) — 67 total.
- `plugin.json` 1.1.0 with a fuller description; `marketplace.json` gains description, version,
  category and tags. shellcheck clean at warning level.

## 1.0.3 — 2026-10-09

No YAML library is required: `/harness-doctor` reported `WARN routing.yaml: PyYAML missing or parse
error` on a Mac without PyYAML, and the message could not tell the two cases apart.

- `validate.sh`: `routing.yaml` is checked structurally without a parser (required sections, tiers
  T0–T3, catch-all `default` rule); its syntax is checked with PyYAML if present, otherwise with the
  Ruby that ships with macOS, otherwise reported as an *optional* WARN that names the install options.
  A real syntax error is now a FAIL that names the parser used.
- `post-edit-check.sh`: YAML edits are syntax-checked with `yamllint` → PyYAML → Ruby (parse only,
  so CloudFormation `!Ref`/`!Sub` tags no longer count as errors); none installed → not checked.
- `docs/INSTALLATION.md`: requirements clarified (no YAML library needed at runtime).

## 1.0.2 — 2026-10-09

`/harness-doctor` aborted with `Shell command permission check failed` (skill-load injection).

- `harness-doctor/SKILL.md`: pre-approves its injected validator run with `allowed-tools`
  (`${CLAUDE_SKILL_DIR}` quoted — the path may contain spaces); the injection is now one plain
  command (`validate.sh --report`) instead of `bash … 2>&1 | tail -n 60`, whose pipe and
  redirection produced separately-checked parts, one of them unmatched by any allow rule.
- `validate.sh --report`: FAIL/WARN lines + summary, always exit 0 (a non-zero exit aborts the
  skill); `install.sh --check` keeps the exit code for CI. New check: a skill that injects
  commands without `allowed-tools` is a FAIL; compound injected commands are a WARN.
- `docs/CONFIGURATION.md`: "Skills that inject shell output" — the three rules.

## 1.0.1 — 2026-10-09

Relocation hardening (after a move left `.claude/` behind and a stub rebuild passed validation
while protecting nothing).

- `scripts/inventory.txt`: the required-file roster (hooks, skills, agents, rules, documents),
  checked for presence **and non-empty content**.
- `scripts/repair.sh` (also `scripts/install.sh --repair [--from-git] [--test]`): path-independent
  repair after moving/copying/cloning/unzipping — inventory check, executable bits, macOS
  quarantine, CRLF, runtime state, validator and hook tests. Never fabricates harness files;
  tells you where to restore them from.
- `harness-doctor` validator: inventory section; `settings.json` schema checks (rejects
  non-Claude-Code keys such as `permission_mode`/`effort`/`environment`/top-level `allow`,
  verifies the `hooks` shape and event names, that wired hooks exist, are non-empty and
  executable, and that commands quote `$CLAUDE_PROJECT_DIR`); empty skills/agents/rules and
  CRLF hooks are failures; the hook-wiring check now counts toward the exit code.
- `scripts/install.sh --check` explains what to do when the validator itself is missing.
- `docs/INSTALLATION.md`: "Moving, copying, cloning or unzipping the harness" — automated and
  manual procedure, plus the reminder to keep `.claude/` and `.claude-plugin/` committed.
- `.claude-plugin/plugin.json` version 1.0.1.

## 1.0.0 — 2026-10-08

Initial release.

- Constitution (11 articles, precedence, amendment process) and router `CLAUDE.md`.
- 13 role skills with references; 13 process skills (`protocol`, `sdd-*`, `route`,
  `stack-advisor`, `repo-strategy`, `git-workflow`, `testing-strategy`, `credentials`,
  `runbook`, `retro`, `harness-doctor`).
- 9 functional sub-agents with fixed model/effort/tool scopes.
- 11 path-scoped rules (IaC, Kubernetes, Docker, Python, Go, Java, SQL, CI/CD, shell, specs).
- Permissions (`acceptEdits` + allowlist + ask + deny) and 9 hooks with a 58-case test suite.
- 7-phase protocol with gates, SDD templates, guardrail documents, context policy, model routing
  table (Option A), agent and feedback loops, stack and repository strategy, state files.
- Documentation: README, architecture, installation, configuration, use cases, definitive guide (PDF).
