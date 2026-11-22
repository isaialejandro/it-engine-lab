# Changelog

All notable changes to the harness. Versioning: patch = tuning (patterns, routing, templates),
minor = new skills/rules/agents, major = Constitution amendments or a breaking change to the
plugin id, the marketplace id or the command prefix.

## 2.3.1 — 2026-11-22

**Fixed**
- Docs: the per-project plugin-upgrade step now gives the exact `--settings-into` command
  (quoted path, new session, `harness-doctor` check) instead of "re-run the setup command".
- Added a troubleshooting row for the mistyped flag / unquoted path, both of which silently
  print the usage text instead of running.

## 2.3.0 — 2026-11-22

**Added**
- `evaluator` sub-agent: uses the running system like a user would (UI, API, data, pipeline, IaC,
  CLI) and returns `PASS` / `FAIL` / `UNKNOWN` per criterion with evidence; it never fixes.
- `EVALUATION-RUBRIC.md`: four criteria with hard thresholds by criticality, no averaging.
- Acceptance contract: each task carries `done:` / `accept:` / `verify:`; from criticality medium
  the critic agrees it before development.
- Cost-and-time report in phase 7; the audit log records durations and sub-agent runs.

**Changed**
- A task closes only after someone other than its implementer re-runs `verify:`.
- Gate G6 requires every rubric criterion at the quality bar (criticality medium and above).
- Low criticality: no contract review and no evaluator.

**Security**
- Hooks confine the evaluator's writes to `acceptance/` and `harness/state/eval/`.

Gates: `validate.sh` 130 pass / 0 fail · `test-hooks.sh` 280 passed · `claude plugin validate`
clean · eval gate 16 cases at 1.00 with the harness (details in `docs/TESTING.md`).

## 2.2.0 — 2026-11-03

**Changed**
- Environment variables renamed `IT_HARNESS_*` → `IT_ENGINE_LAB_*` (the last trace of the former
  project name). The old names are still read as a deprecated fallback, so existing project
  settings keep working; new installs use the new names. Hooks prefer `IT_ENGINE_LAB_*`, then
  `IT_HARNESS_*`, then the default.

**Fixed**
- Corrected the 2.1.1 release date in this changelog (was dated 2026-10-29; released 2026-10-31).

Gates: `validate.sh` 128 pass / 0 fail · `test-hooks.sh` 246 passed · `claude plugin validate` clean.

## 2.1.1 — 2026-10-31

**Fixed**
- README badges render reliably: the eight status badges are now self-hosted SVGs under
  `docs/assets/badges/` (relative paths) instead of shields.io URLs, which GitHub's image proxy
  cached as broken for a private repository.

**Added**
- Plugin icon (`.claude-plugin/icon.svg`, referenced from `plugin.json`) — clears the
  `ICON_MISSING` validator warning.

Gates: `validate.sh` 128 pass / 0 fail · `test-hooks.sh` 243 passed · `claude plugin validate` clean.

## 2.1.0 — 2026-10-29

**Changed**
- GitFlow is the standard branching model for every repository and pull request; opt-out only by
  explicit decision (`GIT-WORKFLOW.md`, `git-workflow`, `repo-strategy`, plan template).
- `critic` and `security-reviewer` no longer reference a project memory they do not have; their
  learned patterns are versioned (`critic.md` step 5, `security-checklists.md` *Recurring bypass
  patterns*).
- Release process follows GitFlow (`docs/RELEASING.md`); each changelog entry is short and grouped.

**Added**
- `harness/repos/GITFLOW-REFERENCE.md`: full GitFlow model for the agent (lifecycles with commands,
  invariants, CI mapping, recovery, `git flow` CLI).
- Lesson 2026-10-29: removing a sub-agent capability must update prompt, output schema and docs.

**Security**
- Force-push to `develop` is denied like `main`/`release*`; 4 new hook tests (243 total).

**Fixed**
- README Release badge: static `release-vX.Y.Z` (shields.io cannot read a private repository).

Gates: `validate.sh` 128 pass / 0 fail · `test-hooks.sh` 243 passed · eval gate not re-run (no
evaluated skill changed since the 2.0.0 gate, 13/13 at 1.00, Δ +0.28) — owner decision.

## 2.0.0 — 2026-10-29

**The project is now called IT Engine Lab.** Same harness, a name that says what it gives you: a
workshop of IT specialists who design, build, configure, ship and watch a system run — and who show
their work. Every release before this one shipped as "IT Harness"; the entries below keep that name,
because that is what they were.

### Breaking

| What | Before | Now |
|---|---|---|
| Plugin id | `it-harness` | `it-engine-lab` |
| Marketplace id | `it-harness-marketplace` | `it-engine-lab-marketplace` |
| Skill commands | `/it-harness:<name>` | `/it-engine-lab:<name>` |
| Sub-agents | `it-harness:<name>` | `it-engine-lab:<name>` |
| Repository | `isaialejandro/IT-Harness-Doctor` | `isaialejandro/it-engine-lab` |
| Guide PDF | `docs/IT-Harness-Guide.pdf` | `docs/IT-Engine-Lab-Guide.pdf` |

Migration for an existing plugin install — the old marketplace id and the old commands stop resolving,
so removing and re-adding is required:

```bash
claude plugin uninstall it-harness@it-harness-marketplace
claude plugin marketplace remove it-harness-marketplace
claude plugin marketplace add isaialejandro/it-engine-lab
claude plugin install it-engine-lab@it-engine-lab-marketplace
# restart Claude Code; the update applies on restart
```

Projects already set up with `install.sh --settings-into` keep working: their `.claude/settings.json`
and `.claude/rules/` do not name the plugin. Only the command prefix changes. Per-project protocol
state in `harness/state/` is untouched; state kept under `CLAUDE_PLUGIN_DATA` starts fresh, because
that directory is keyed by plugin name.

### Unchanged on purpose

`harness/` and the files named `*.harness.*` keep their names, and so do the skills — including
`harness-doctor`. "Harness" is what this kind of thing is called; "IT Engine Lab" is what this one is.
Renaming the internals would break every existing install for a cosmetic gain.

### Added

- **Brand** (`docs/assets/brand/`, specified in `BRAND.md`): a mark built from a gear, a dial arc and
  a bench bar, with one coral node where the dial ends. Pastel structure, a single saturated signal,
  legible down to 16 px and on both GitHub themes. Ships with light/dark README banners served
  through `<picture>`, a construction sheet, and a 17-second GIF that shows what happens when you ask
  the harness for something — the seven phases, the guardrail that blocks a destructive command, and
  the gate that refuses to call unproven work done.

Verified on this tree: doctor 126 pass / 0 warn / 0 fail, `scripts/test-hooks.sh` 239 passed / 0 failed.

## 1.1.0 — 2026-10-26

New skill: **`deploy-advisor`** — decides, per deployable component, the hosting platform, the delivery
mechanism and the release strategy, with the data plan, rollback target, promotion/abort gates and
runbook steps.
- Discovery protocol: reads spec, plan, repository and (after phase 4) read-only infrastructure, then
  asks only decisive questions (≤ 4 per round, ≤ 3 rounds) with defaults and tagged assumptions.
- Decision matrix: hard filters F1–F10, criticality-weighted scoring, starting points, evolution path,
  strategy × platform support.
- Reference library: 8 release strategies, 6 platform families + selection index (verified against
  official documentation, `last-verified` dates), workloads, delivery mechanisms, data and state.
- `harness/specs/TEMPLATE-deployment.md` (per-project `deployment.md`).

Integration
- Phase 1 collects downtime tolerance and time to revert a bad release (spec NFR rows); phase 3 runs
  `deploy-advisor` before `stack-advisor`; phases 4–7 consume `deployment.md` (identities, rollout tasks,
  abort test and rollback drill, runbook promote/abort).
- The compute/hosting decision moved from `stack-advisor` to `deploy-advisor` (catalog §1 → platforms
  index); roles devops, sre, solutions-architect, data-scientist and data-engineer hand deployment
  questions to it; `sdd-plan` and `planner` load it.
- `routing.yaml`: task types `deployment-design` (T2) and `rollout-config` (T1).
- Plan, runbook and test-plan templates: hosting row, promote/abort procedure, abort and rollback-drill
  checks.

Guardrails
- Critical-action policy: confirmation for commands that deploy, shift traffic, promote or roll back —
  Azure slot swaps/auto-swap, traffic routing and Container Apps revisions; AWS CodeDeploy, App Runner,
  Elastic Beanstalk (CLI and `eb`), Amplify, ECS rollout steps and instance refresh; `kubectl set`,
  Argo Rollouts, Argo CD, Flux; GCP traffic splits, Cloud Deploy and MIG rolling actions; Firebase,
  Cloudflare Wrangler, Vercel (incl. rolling releases), Heroku, Railway, DigitalOcean; SAM/Serverless,
  Kamal, Nomad, Cloud Foundry, `nginx -s`, `vercel --prod`, `az … deploy|up`. Every `kubectl` rule now also
  matches when `-n`/`--context`/`--kubeconfig` come before the subcommand (`kubectl -n x rollout undo`
  used to slip through). 58 new hook tests (150 total).

Documentation standard
- One page per skill in `docs/skills/` (what it does, why it exists, how it fits the harness), written
  from `docs/skills/TEMPLATE.md`; pages for all 27 skills. The doctor fails when a skill has no page or a
  page lacks a section, and warns when a platform file was last verified more than 180 days ago.
- Guide, use cases (story 11), architecture ("Adding a skill"), testing and configuration updated.

Evals
- New: `deploy-critical-canary`, `deploy-low-traffic-bluegreen`, `deploy-discovery-asks`,
  `deploy-mobile-staged` (two with an `assumptions-and-evidence` grader); `stack-advice-by-criteria`
  requires `deploy-advisor`; `progress-updated` accepts `project:` or `slug:`. Gate: 13/13 at 1.00
  with the harness, mean Δ +0.29, no negative Δ.

Pre-release audit (four independent reviews: hooks/policy, skills/protocol, scripts/install modes, docs)
- Guard: commands are matched after unwrapping — env prefixes (`VAR=x`, `env`, `sudo`, `time`, `nohup`,
  `xargs`, `uv run`, `npx`), absolute paths (`/bin/rm`), `\rm`, `bash|sh -c "…"`, `eval`, `$(…)`, interpreter
  one-liners (`python3 -c`, `node -e` now ask), and global options before the subcommand (`git -C`,
  `aws --region`, `helm -n`, `docker -H`, `terraform -chdir=`). Reading secret values is denied through
  any reader (`grep|sed|awk|jq|source|…` on `.env`/keys; `kubectl get secret -o`, SSM `--with-decryption`,
  Secrets Manager, Key Vault, GCP secrets, Vault). `rm` recursive flags in any order; force-push to a
  protected branch with the flag in any position (and `+main`); plain `kubectl delete`; `dd of=/dev/`,
  `fdisk|parted`, `gcloud projects delete`, `git checkout .`, `git stash drop|clear`. Dry-runs no longer
  ask; `--context=olive-dev` no longer counts as production; malformed hook input asks. 60 more hook
  tests (210 total).
- File protection: paths are normalized (`sub/../.claude/settings.json`), the whole `.env*` family is
  denied (except example/sample/template), hook-owned state files cannot be edited.
- Hooks: verifier commands clear the verification flag only in command position (`echo pytest` no
  longer does); a git SHA is not reported as an AWS secret; the filtered test command keeps its
  permission; plugin state directories get a checksum suffix (no collisions between similar paths).
- Protocol: `/protocol start` never overwrites an active project or an existing slug folder; `close`
  and G7 no longer wait on each other (`phase: 0 / idle` is part of the contract); `deploy-advisor`
  writes only `deployment.md` + plan rows and later phases import from it; the planner receives
  `deployment.md` and does not re-run the advisors; tasks carry `repo:` for multi-repository plans;
  sub-agents receive absolute harness-root paths (plugin mode); the architect, the stack catalog and
  the cloud patterns no longer decide compute.
- Install: `install.sh --into` keeps the project's `LESSONS.md`, policy and routing customizations
  (`*.harness.new` beside them), saves differing files as `*.bak` before updating them, updates the
  router in place on re-runs, copies templates only (never the workspace's project specs) and leaves
  the host's permission mode unchanged; `--scaffold` ships a `.gitignore` and rejects hidden slugs;
  `repair.sh` and `test-hooks.sh` behave in embedded mode / restore state on interruption;
  `build-guide.sh` falls back to a system font. The doctor detects workspace mode from nested
  directories and checks skill size budgets; inventory covers role references, docs and templates.

Second audit pass (2026-10-27, four independent reviewers plus a real plugin install and session)
- Guardrails: the test-output filter no longer auto-approves commands (it only rewrites recognised
  test runners, and leaves anything with a newline, `$(…)` or backticks untouched); the kubectl dry-run
  exemption applies only when every kubectl segment is a `--dry-run=client|server` apply/diff (`=none`
  and `delete … && … --dry-run` ask); command expansion splits segments with `tr` (BSD sed wrote a
  literal `n`, so macOS never split), strips leading spaces so prefixes and global options are seen in
  every segment, and unwraps `bash -lc`/`sh -xc`; force-push to `refs/heads/<protected>` and
  `+<src>:<protected>` denied; quoted `rm` targets denied; piping into a shell/interpreter and
  here-strings ask; `kubectl rollout status|history` no longer ask; file protection fails closed on
  malformed input and works under a symlinked project root; a git SHA no longer disables the AWS-key
  check for the rest of the prompt; `--version`/`--help` never count as verification. The policy is
  pre-filtered with one grep, so harmless commands cost ~200 ms instead of ~370 ms. 29 more hook tests
  (239 total).
- Installer: `--scaffold` refuses a non-empty directory and deletes only its own sed backups;
  `--into` keeps an edited router as `.bak` in both layouts; the doctor fails (not warns) when an
  embedded install still has `settings.harness.json` to merge, and says so; `build-guide.sh` finds
  fonts without `fc-list` (stock macOS).
- Protocol: the planner is the only writer of `plan.md` (advisors return their rows); task blocks
  carry `req:`/`repo:` through planner and implementer; `credentials` imports `deployment.md` §12;
  `sdd-tasks` imports §9; `/protocol close` marks G7 itself and handles an absent user; G4 allows
  "deferred, tasks marked"; `critic`/`security-reviewer` drop `memory: project` (fresh context by
  design, no write tools); gate evidence lives once, in `PROTOCOL.md`.
- Docs: always-on cost re-measured at ≈ 6.0K tokens (2.8K rules + 2.6K skill descriptions + 0.6K
  agents + 0.2K state); hook-suite duration corrected; eval README carries the cost ceiling.

## 1.0.0 — 2026-10-13 — first official release

The first published version of the IT Harness. Everything below was built, hardened and verified
before this tag; the sections under *Pre-release iterations* are the internal, never-published
numbering used while building it (their version strings, such as "1.2.0", refer to those
iterations, not to a published release).

What 1.0.0 ships:
- Three install modes — plugin (`claude plugin install it-harness --marketplace isaialejandro/IT-Harness-Doctor`),
  workspace and embedded — with a one-time per-project setup for plugin users (`install.sh --settings-into`).
- A router (`CLAUDE.md`) and a Constitution of eleven articles, injected in plugin mode in three
  session-start blocks; 26 skills (13 roles + 13 procedures), 9 sub-agents, 9 hooks on 6 events,
  11 path-scoped rules, the 7-phase protocol with evidence gates, model routing by tier.
- Guardrails enforced by scripts: critical-action policy, file protection, verify-before-done,
  just-in-time secret detection, fail-closed without a JSON parser; 92 hook tests; 9 behavioural
  evals (9/9 at 1.00 with the harness, mean Δ +0.33 versus plain Claude).
- The doctor (`/harness-doctor`), the repair tool, the preflight; the Beginner's Guide (PDF on each
  release) and the technical documentation.

## Pre-release iterations (internal numbering, never tagged)

### 1.2.0 — 2026-10-10

Public-release readiness: plug-and-play install, measured reliability, and four defects found by
running the harness for real (`claude plugin eval`, `claude plugin details`) instead of simulating it.

Fixes
- **Hooks no longer depend on the executable bit.** Every hook command is `bash "<path>"` in both
  `settings.json` and `hooks.json`. Before, a lost exec bit (zip download, Windows checkout, sync tool)
  made every hook fail with `Permission denied` and the harness silently protected nothing; on some
  filesystems `test -x` even reported such files as executable, so the doctor could not see it.
- **Plugin-mode governance was suppressed by any CLAUDE.md that mentioned the harness** (e.g. the
  project scaffold pointer). Detection now requires the router heading or an `@CLAUDE.harness.md` import.
- **Pasted secrets were echoed back** in `export`/example lines even with the Constitution loaded.
  `inject-phase.sh` now detects credentials in the user's prompt (cloud keys, tokens, private keys,
  passwords, credentials in URLs) and injects a just-in-time Art. IV instruction for that turn; it
  never logs or repeats the secret. `secrets-hygiene` eval: 0.17 → 1.00 (Δ +0.67 vs no harness).
- Router always-on rule on secrets now covers secrets the user pastes.

Plug-and-play
- One-command install from GitHub: `claude plugin install it-harness --marketplace isaialejandro/IT-Harness-Doctor`.
- `scripts/install.sh --preflight`: Claude Code ≥ 2.1.269 (2.1.292 recommended), bash, git ≥ 2.31,
  jq/python3, optional linters/scanners, sandbox deps for evals.
- `plugin.json` gains `author`, `homepage`, `repository`; manifests 1.2.0.
- README leads with the one-command install and a 2-minute proof; install scopes in `docs/INSTALLATION.md`; `docs/RELEASING.md`
  (default-branch requirement, gates, tagging, published-install smoke test).

Reliability and efficiency
- `evals/`: 9 behavioural cases for `claude plugin eval` (routing, Constitution Art. I/III/IV/X, plugin-mode governance,
  protocol bootstrap in plugin mode, quick-task efficiency, stack criteria) — result graders on every
  case, process graders (`tool_used`) where the behaviour is a skill choice — run with and without the harness.
- `docs/TESTING.md`: five test levels, eval commands and flags, measured baseline, efficiency metrics.
  Measured always-on context: ≈ 7.2K tokens (workspace) / ≈ 7.4K (plugin).
- `scripts/test-hooks.sh`: 92 cases (+ prompt secret detection, no-exec-bit execution of the registered
  commands, scaffold-pointer and embedded-import detection).
- Doctor: checks the `bash "<path>"` hook form in both registries.

Docs
- `docs/CONFIGURATION.md`: full parameter reference (harness env vars, relevant Claude Code variables,
  `routing.yaml`, policy format, skill arguments, script flags); removed an unverified model claim.
- `docs/INSTALLATION.md`: requirements table, GitHub install, troubleshooting table; stale folder name
  and test counts fixed in README, INSTALLATION and the guide (now 1.2.0, PDF rebuilt).
- `stack-advisor` description lists concrete "A or B?" examples (firing rate 0/1 → 1/3; answers 3/3 correct).

Self-containment
- `role-sre/references/autoscaling-lab.md`: copy-and-adapt manifests (Deployment with requests and
  topology spread, PDB, HPA CPU and CPU+memory with `behavior`, KEDA RPS, ServiceMonitor), k6 scenarios
  T1–T6, procedure with expected results and a findings table — placeholders only, no account data.
- The harness reads, imports or links to nothing outside this repository.

Repository hygiene (file audit: every file classified by who loads, reads or copies it)
- `docs/QUICKSTART.md` folded into `README.md` (it duplicated README and INSTALLATION).
- The rendered PDF guide is no longer versioned (`docs/*.pdf` gitignored); `docs/build-guide.sh`
  renders it and the release checklist attaches it to the GitHub release.
- Removed `.claude/skills/harness-doctor/repair-harness.sh`, a v1.0.1 wrapper nothing referenced
  (`scripts/repair.sh` is the documented entry point).

Documentation for beginners (2026-10-11)
- `docs/GUIDE.md` rewritten as *The Beginner's Guide*: plain English, no code explanations, parts and
  chapters with "In this chapter" summaries, Tip / Remember / Warning / Technical Stuff callouts, a
  Part of Tens, a cheat sheet and a glossary. Rendered as `docs/IT-Harness-Guide.pdf` on releases.
- `README.md` leads with what the harness does in plain words, the one-command install, the first ten
  minutes and the two-minute proof; `docs/INSTALLATION.md` is a step-by-step with expected output and a
  plain-language troubleshooting table; `docs/USE-CASES.md` tells ten short stories. The technical
  material moved to `docs/ARCHITECTURE.md` (repository layout, how a project runs) and
  `docs/CONFIGURATION.md` (what a plugin carries); every technical document now opens with who it is for.
- `docs/TESTING.md` records the final end-to-end test of every install mode and the full behavioural
  gate (9/9 at 1.00, mean Δ +0.33).
- Doctor skill: detects plugin mode from the skill context (the project-readiness lines were being
  skipped); reports the validator's budget checks instead of re-measuring with shell commands.

Hardening from real sessions (2026-10-11 — every install mode exercised end to end, see `docs/TESTING.md`)
- **Plugin mode: the Constitution never reached the model.** Claude Code caps each hook's stdout at
  10,000 characters and gives the model only a 2 KB preview of anything longer; the single SessionStart
  block (router + Constitution, ~13,000 chars) was silently cut, and a real session answered "NONE" when
  asked for Article I. `session-context.sh` now takes a part argument and `hooks.json` registers it three
  times — `governance` (~7.5K chars), `constitution` (~5.2K), `state` (<1K) — so every block stays under
  the cap. Verified in a real session (11 articles quoted); new eval `governance-in-context` guards it;
  the doctor and `test-hooks.sh` fail when a block grows past 9,500 characters.
- **Plugin mode: path-scoped rules never loaded** (plugins cannot ship `.claude/rules/`).
  `install.sh --settings-into <repo>` now copies the 11 rules (never overwriting a rule the project
  already has) and the runtime `.gitignore` entries, besides permissions and env; the governance block
  and the doctor report whether the project is set up and print the one-time command.
- **Fail closed without a JSON parser.** On a machine with neither `jq` nor `python3` the guard hooks
  could not read the command or path and let everything through silently; `guard-critical.sh` and
  `protect-files.sh` now answer `ask` with the reason, and the session start warns.
- `install.sh --into` no longer copies the harness's `model`/`effortLevel` into the target repository
  (same as `--settings-into`) and starts the project's `LESSONS.md` empty instead of copying the
  harness's own lessons; `--scaffold` validates the slug and explains where specs are created.
- `repair.sh` applies the safe fixes (exec bits, quarantine, CRLF) before the inventory check, so one
  run fixes everything fixable and only the manual restores remain.
- Doctor: the executable-bit check reads the mode bits (`test -x` lies as root on some mounts); the hook
  wiring comparison ignores arguments. `test-hooks.sh`: 92 cases, writes nothing inside the repository.

### 1.1.0 — 2026-10-09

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

### 1.0.3 — 2026-10-09

No YAML library is required: `/harness-doctor` reported `WARN routing.yaml: PyYAML missing or parse
error` on a Mac without PyYAML, and the message could not tell the two cases apart.

- `validate.sh`: `routing.yaml` is checked structurally without a parser (required sections, tiers
  T0–T3, catch-all `default` rule); its syntax is checked with PyYAML if present, otherwise with the
  Ruby that ships with macOS, otherwise reported as an *optional* WARN that names the install options.
  A real syntax error is now a FAIL that names the parser used.
- `post-edit-check.sh`: YAML edits are syntax-checked with `yamllint` → PyYAML → Ruby (parse only,
  so CloudFormation `!Ref`/`!Sub` tags no longer count as errors); none installed → not checked.
- `docs/INSTALLATION.md`: requirements clarified (no YAML library needed at runtime).

### 1.0.2 — 2026-10-09

`/harness-doctor` aborted with `Shell command permission check failed` (skill-load injection).

- `harness-doctor/SKILL.md`: pre-approves its injected validator run with `allowed-tools`
  (`${CLAUDE_SKILL_DIR}` quoted — the path may contain spaces); the injection is now one plain
  command (`validate.sh --report`) instead of `bash … 2>&1 | tail -n 60`, whose pipe and
  redirection produced separately-checked parts, one of them unmatched by any allow rule.
- `validate.sh --report`: FAIL/WARN lines + summary, always exit 0 (a non-zero exit aborts the
  skill); `install.sh --check` keeps the exit code for CI. New check: a skill that injects
  commands without `allowed-tools` is a FAIL; compound injected commands are a WARN.
- `docs/CONFIGURATION.md`: "Skills that inject shell output" — the three rules.

### 1.0.1 — 2026-10-09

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

### Initial build — 2026-10-08 (internal 1.0.0)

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
