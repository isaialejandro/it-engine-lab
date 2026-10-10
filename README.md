# IT Harness

A harness for Claude Code that plans, architects, builds, tests, deploys and documents IT work —
software, data, cloud (AWS/Azure), infrastructure and operations — with the discipline of a senior
team: a written spec before code, independent validation, evidence for every claim, confirmation
on every critical action, the cheapest adequate model per task, and a feedback loop that makes the
harness better after each project.

Version 1.1.0 · Built on Claude Code primitives as documented in October 2026 (sub-agents,
skills, rules, hooks, permissions, model/effort configuration) and on Anthropic's agent
engineering guidance. Definitive guide: `docs/IT-Harness-Definitive-Guide.pdf`.

## What it does

| Capability | How |
|---|---|
| 13 roles, selected per task | role skills (`role-software-engineer`, `role-developer`, `role-data-analyst`, `role-data-engineer`, `role-data-scientist`, `role-solutions-architect`, `role-sysadmin`, `role-sysops`, `role-devops`, `role-devsecops`, `role-sre`, `role-project-manager`, optional `role-ux-ui`) with progressive disclosure: ~30 tokens each until used |
| 7-phase protocol with gates | `/protocol`: framing → validation → structuring → credentials → development → test → finalization; state in `harness/state/PROGRESS.md`, re-injected by hooks |
| Spec-driven development | `spec.md` → `plan.md` → `tasks.md` templates with `[NEEDS CLARIFICATION]` markers and constitution gates (Spec-Kit-style) |
| Stack and repository advice | `/stack-advisor` (catalog + scoring by criticality, cost, team, integration, lock-in) and `/repo-strategy` (IaC / app / architecture split, git model) |
| Model recommendation without extra tokens | `harness/models/routing.yaml`: tier per task assigned once at planning time (T0 haiku · T1 sonnet · T2 opus · T3 fable), sub-agent defaults, deterministic escalation, `/route` override |
| Guardrails and confirmation on critical moves | permissions (`acceptEdits` + allowlist + `ask` on mutations + `deny` on secrets) and hooks: `guard-critical.sh` (policy file + production-context + secret detection), `protect-files.sh`, verify-before-done `stop-gate.sh` |
| Anti-hallucination and output validation | Constitution Art. I (evidence rule), `UNVERIFIED` labels, `critic` and `security-reviewer` sub-agents in fresh contexts, `HALLUCINATION-PROTOCOL.md`, `OUTPUT-VALIDATION.md` |
| Context and memory management | thin router (< 100 lines) + Constitution, path-scoped rules, on-demand phase files, state on disk, compaction snapshot and re-injection, sub-agents returning summaries |
| Feedback loop | `/retro` → `harness/feedback/LESSONS.md` (top 3 lessons re-injected every session) → one-file patch proposals → `CHANGELOG.md` |
| Works as a plugin too | `claude plugin marketplace add <this folder>` + `claude plugin install it-harness@it-harness-marketplace`: skills `/it-harness:*`, sub-agents `it-harness:*`, hooks, and the router + Constitution injected at session start (plugins cannot load `CLAUDE.md`); permission rules copied per project with `install.sh --settings-into` |
| Documentation from evidence | `/runbook` + `doc-writer` build manuals from `audit.jsonl` and `PROGRESS.md`, never from memory |

## Quick start

```bash
cd "IT Harness Engineering"
bash scripts/install.sh --check      # validator: expect 0 fail
bash scripts/test-hooks.sh           # 58 hook tests: expect 0 failed
claude                               # trust the folder when asked
```
Moved, copied, cloned or unzipped the folder? `bash scripts/install.sh --repair --test` (it checks
the inventory in `scripts/inventory.txt`, fixes executable bits and state, and never fabricates
files — see `docs/INSTALLATION.md`). Keep `.claude/` and `.claude-plugin/` committed: they *are*
the harness.
Inside Claude Code:
```
/harness-doctor
/protocol start orders-api "Build an orders API on AWS with FastAPI, Postgres, EKS, Terraform and GitHub Actions"
```
For quick tasks you do not need the protocol: ask directly; the always-on rules still apply.

## Layout

```
IT Harness Engineering/
├── CLAUDE.md                  router (always on, < 100 lines) — imports CONSTITUTION.md
├── CONSTITUTION.md            11 articles + precedence + amendment process
├── README.md · CHANGELOG.md · .gitignore
├── .claude/
│   ├── settings.json          model, effort, permissions (allow/ask/deny), env, hooks
│   ├── settings.local.json.example
│   ├── agents/                planner · critic · researcher · credential-checker · implementer
│   │                          tester · security-reviewer · doc-writer · retro
│   ├── skills/                13 role-* skills + protocol · sdd-spec · sdd-plan · sdd-tasks · route
│   │                          stack-advisor · repo-strategy · git-workflow · testing-strategy
│   │                          credentials · runbook · retro · harness-doctor
│   ├── rules/                 path-scoped: iac-terraform · iac-cloudformation · kubernetes · docker
│   │                          python · go · java · sql · ci-cd · shell · specs
│   └── hooks/                 9 scripts + lib.sh + hooks.json (plugin form)
├── .claude-plugin/            plugin.json · marketplace.json (plugin mode)
├── harness/
│   ├── protocol/              PROTOCOL.md + phases/01..07
│   ├── specs/                 TEMPLATE-spec/plan/tasks/credentials/test-plan/runbook/decision-record · projects/
│   ├── restrictions/          RESTRICTIONS.md · critical-actions.txt (regex policy)
│   ├── guardrails/            HALLUCINATION-PROTOCOL · OUTPUT-VALIDATION · PERMISSIONS-MATRIX
│   ├── context/               CONTEXT-POLICY.md
│   ├── models/                MODEL-ROUTING.md · routing.yaml
│   ├── loop/                  AGENT-LOOP.md · FEEDBACK-LOOP.md
│   ├── feedback/              LESSONS.md (append-only) · RETRO-TEMPLATE.md
│   ├── stack/                 STACK-SELECTION.md
│   ├── repos/                 REPO-STRATEGY.md · GIT-WORKFLOW.md
│   └── state/                 PROGRESS.md · DECISIONS.md · (audit.jsonl, logs — gitignored)
├── docs/                      ARCHITECTURE · INSTALLATION · CONFIGURATION · USE-CASES
│                              GUIDE.md → IT-Harness-Definitive-Guide.pdf
├── templates/project-scaffold/  CLAUDE.md pointer · README · .env.example · docs/adr
└── scripts/                   install.sh (--check | --repair | --into | --scaffold | --plugin) · repair.sh
│                              inventory.txt (required files) · test-hooks.sh
```

## How a project runs

1. **Framing** — `spec.md` from the brief; sharp questions via `AskUserQuestion`; criticality set.
2. **Validation** — `critic` (opus, fresh context) reviews the spec; blocking findings loop back.
3. **Structuring** — `planner` writes `plan.md` (architecture, stack, repos, gates) and
   `tasks.md` (ordered, sized, tiered, with `verify:` commands). You confirm or the default is stated.
4. **Credentials** — inventory in `credentials.md` (names, scopes, status — never values);
   `credential-checker` validates each connection read-only until all green.
5. **Development** — one task at a time by `implementer` with the role skill and the tier from
   `tasks.md`; every task verified and committed; hooks ask before any mutation of shared state.
6. **Test & validation** — `tester` (depth by criticality × complexity), `security-reviewer`,
   `critic` diff-vs-plan; fix loop with evidence.
7. **Finalization** — docs and runbook from evidence, release/tag (confirmed), clean environment,
   `/retro` → lessons and harness patches.

Gates and artifacts: `harness/protocol/PROTOCOL.md`. Everything the orchestrator needs to resume
after `/clear`, a crash or a hand-over is on disk.

## Model recommendation (Option A, as agreed)

- Sub-agents carry fixed `model`/`effort` in their frontmatter (dispatching `tester` = sonnet/medium, zero overhead).
- In phase 3 the planner assigns a tier to every task by looking up `routing.yaml` while writing
  `tasks.md` — no classification call, no latency. Critical/prod/IAM/secrets work never runs below opus.
- Escalation is deterministic: two failed verifications → one tier up; three escalations in a
  project → stop and re-plan. `/route <task> <tier>` overrides and records why.
- Main session: `opus` at `medium` effort (`/model opusplan` for cheaper execution days).
Details and the cost checklist: `harness/models/MODEL-ROUTING.md`.

## Guardrails at a glance

| Never (deny) | Ask every time | Always |
|---|---|---|
| read/write secrets, key material, state files; force-push to protected branches; `rm -rf /`; unattended `terraform destroy`; drop databases; system namespaces; account-level cloud deletions | any cloud/cluster/IaC/DNS/IAM mutation; production-looking contexts; `git push`/rebase/reset; DB sessions; `sudo`/services/packages; dependency installs; `curl \| sh`; load tests; CI triggers; changes to the harness itself | dry-run/plan/diff first; `UNVERIFIED` labels; state on disk before risky steps; a blocked action is reported with a safe alternative |

Policy file: `harness/restrictions/critical-actions.txt` (tested by `scripts/test-hooks.sh`);
matrix: `harness/guardrails/PERMISSIONS-MATRIX.md`.

## Token discipline

Always-on cost ≈ 5–6K tokens (router + Constitution + skill and agent descriptions + session
hook). Everything else loads on demand: one role skill, one phase file, one reference at a time;
noisy work (tests, logs, research, reviews) runs in sub-agents that return ≤ 40-line summaries;
test output is filtered to failures + tail; `/clear` between unrelated tasks is safe because the
state is in files. See `harness/context/CONTEXT-POLICY.md`.

## Documentation

- `docs/IT-Harness-Definitive-Guide.pdf` — the definitive guide (technical and non-technical).
- `docs/ARCHITECTURE.md` — diagrams of layers, protocol, loop, routing, feedback.
- `docs/INSTALLATION.md` — workspace, embedded, plugin, desktop, headless/CI, SDK modes.
- `docs/CONFIGURATION.md` — every setting, hook, policy and knob.
- `docs/USE-CASES.md` — ten worked examples.
- `harness/README.md` — map of the operating documents.

## References

- Claude Code docs: sub-agents, skills, hooks guide and reference, permissions, settings, memory
  (CLAUDE.md, rules, auto memory), model configuration, costs, context window, best practices,
  plugins — https://code.claude.com/docs/en/overview
- Anthropic engineering: Building effective agents; Effective context engineering for AI agents;
  Effective harnesses for long-running agents; Writing tools for agents —
  https://www.anthropic.com/engineering
- Claude blog: Steering Claude Code — when to use CLAUDE.md, skills, hooks, rules, subagents —
  https://claude.com/blog/steering-claude-code-skills-hooks-rules-subagents-and-more
- Anthropic Academy (Skilljar): Claude Code in Action; Introduction to agent skills; Introduction
  to subagents; Introduction to Model Context Protocol — https://anthropic.skilljar.com
- GitHub Spec Kit (spec-driven development, constitution) — https://github.com/github/spec-kit
- Well-Architected: AWS and Azure frameworks; CIS Benchmarks; Google SRE workbook (SLOs, burn-rate alerts).

## License

MIT (see `.claude-plugin/plugin.json`). Change it to your organization's policy if needed.
