# IT Engine Lab — architecture

*Who this is for:* people who want to understand or change how the harness works — maintainers,
contributors, and curious users. If you only want to use it, start with the Beginner's Guide
(`docs/GUIDE.md`).

## 1. What the harness is

A Claude Code project (also installable as a plugin) that wraps the model with: a Constitution
and a thin router (`CLAUDE.md`), 13 role skills loaded on demand, 10 functional sub-agents with
fixed models and tool scopes, a 7-phase protocol with evidence-based gates, deterministic hooks
for guardrails and verification, a routing table for model tiers, state files that survive
compaction and sessions, and a feedback loop that turns every project into harness patches.

```mermaid
flowchart TB
  U[User] -->|brief / commands| O[Orchestrator — main session<br/>opus · medium effort]
  O -->|reads once| C[CLAUDE.md + CONSTITUTION.md]
  O -->|on demand| S[Role skills ×13<br/>process skills ×14]
  O -->|phase files| P[harness/protocol/phases]
  O -->|dispatch with task, role, tier| A[Sub-agents ×10<br/>planner · critic · researcher · credential-checker<br/>implementer · tester · evaluator · security-reviewer · doc-writer · retro]
  A -->|summaries only| O
  O <-->|state| ST[(harness/state<br/>PROGRESS · DECISIONS · audit.jsonl)]
  O <-->|artifacts| SP[(harness/specs/projects/slug<br/>spec · plan · tasks · credentials · test-plan · runbook)]
  H[Hooks<br/>guard-critical · protect-files · post-edit-check<br/>filter-test-output · audit-log · stop-gate<br/>inject-phase · session-context · pre-compact] -. every tool call / prompt / stop .-> O
  H -. deny / ask / feedback .-> O
  R[harness/feedback/LESSONS.md] -->|top 3 at session start| O
  O -->|/retro| R
```

## 2. Layers and what enforces them

| Layer | Files | Loaded | Enforced by |
|---|---|---|---|
| Constitution | `CONSTITUTION.md` | every session (import) | precedence rules; hooks for Art. III/IV/V |
| Router | `CLAUDE.md` | every session | — (guidance) |
| Path-scoped rules | `.claude/rules/*.md` | when matching files are read/edited | — (guidance) |
| Role and process skills | `.claude/skills/*/SKILL.md` + `references/` | descriptions always; bodies on invocation | — |
| Sub-agents | `.claude/agents/*.md` | on dispatch, isolated context | tool scopes, `disallowedTools`, `maxTurns` |
| Permissions | `.claude/settings.json` | always | Claude Code permission engine |
| Hooks | `.claude/hooks/*.sh` + `settings.json` | lifecycle events | deterministic scripts |
| Protocol | `harness/protocol/` | current phase only | `/protocol` skill + state contract + hooks |
| State | `harness/state/`, `harness/specs/projects/` | on demand; one line per prompt via hook | hooks read frontmatter |
| Knowledge base | `harness/*` docs, skill references | on demand | — |

## 3. The 7-phase protocol

```mermaid
flowchart LR
  P1[1 Framing<br/>spec.md] -->|G1 user| P2[2 Validation<br/>critic report]
  P2 -->|G2 critic| P3[3 Structuring<br/>plan.md + tasks.md tiers]
  P3 -->|G3 user/default| P4[4 Credentials<br/>credentials.md green]
  P4 -->|G4 checker| P5[5 Development<br/>task loop, commits]
  P5 -->|G5 evidence| P6[6 Test & validation<br/>test-plan.md, reviews]
  P6 -->|G6 green| P7[7 Finalization<br/>docs, release, /retro]
  P2 -. FAIL .-> P1
  P6 -. spec/plan error .-> P1
```

Each gate needs an artifact plus a check; some need the user's confirmation. `PROGRESS.md`
frontmatter carries `phase`, `phase_status`, `gates`, `next`; the prompt hook injects one line
per prompt and the session hook re-injects the state after `/clear`, resume or compaction.

## 4. The agent loop and the hooks around it

```mermaid
sequenceDiagram
  participant U as User
  participant H as Hooks
  participant O as Orchestrator
  participant A as Sub-agent
  U->>H: prompt
  H->>O: + [it-engine-lab] phase line (UserPromptSubmit)
  O->>O: observe state, load role skill / phase file
  O->>A: dispatch (task block, role, tier as model, output contract)
  A->>H: Bash / Edit (PreToolUse: guard-critical, protect-files, filter-test-output)
  H-->>A: allow / ask (user) / deny (reason)
  A->>H: PostToolUse: post-edit-check (errors only), audit-log (flag handling)
  A-->>O: summary ≤ 40 lines with EVIDENCE
  O->>O: verify, record PROGRESS/DECISIONS, commit
  O->>H: Stop
  H-->>O: block once if edits unverified (stop-gate)
  O-->>U: result with evidence, next action
```

## 5. Model routing

```
tasks.md (phase 3) ── routing.yaml rules ──▶ tier per task ──▶ Agent(model: alias) at dispatch
sub-agent frontmatter defaults ──▶ used when no tier is passed
escalation: 2 failed verifications → +1 tier (cap T2 unless t3_enabled); 3 escalations → re-plan
```

Costs: routing is a lookup (0 tokens); sub-agent descriptions ≈ 0.6K tokens always on; skill
descriptions ≈ 2.6K; CLAUDE.md + Constitution ≈ 2.8K; session hook ≈ 0.2K; prompt hook ≈ 40 — about 6.0K in total.

## 6. Feedback loop

`audit.jsonl` + `PROGRESS.md` + `DECISIONS.md` + test results + user corrections → `/retro`
(sub-agent on haiku) → `LESSONS.md` entry (append-only; top 3 re-injected every session) →
one-file patch proposals → user approval → `CHANGELOG.md` version bump.

## 7. Modes of use

- **Workspace mode** (default): open Claude Code in the harness root; project repositories live
  under `workspace/` (or are added with `--add-dir`); nested `CLAUDE.md` pointers load on demand.
- **Embedded mode**: `scripts/install.sh --into <repo>` copies `.claude/`, `harness/`,
  `CLAUDE.md` and `CONSTITUTION.md` into a repository.
- **Plugin mode**: `claude plugin install it-engine-lab --marketplace isaialejandro/it-engine-lab`
  gives any project the skills, agents and hooks. Plugins never load `CLAUDE.md`, so
  `session-context.sh` injects the router and the Constitution at session start — in three blocks
  (`governance`, `constitution`, `state`), because Claude Code caps each hook's output at 10,000
  characters and hands the model only a 2 KB preview of anything longer. Permission rules, env and the
  path-scoped rules cannot travel in a plugin either: `install.sh --settings-into <repo>` copies them
  once per project, and the governance block tells the model whether that has been done.
- **Headless / CI**: `claude -p "/protocol status"` or `claude -p "<task>" --permission-mode
  dontAsk --max-budget-usd 5`; hooks and permissions apply the same way.
- **Agent SDK**: load project settings (`settingSources: ["project"]` or the equivalent in the
  SDK version in use) so `.claude/` agents, skills and hooks are honoured; verify the field name in
  the current SDK docs.

## 7b. Repository layout

```
it-engine-lab/
├── CLAUDE.md                  router (always on, < 100 lines) — imports CONSTITUTION.md
├── CONSTITUTION.md            11 articles + precedence + amendment process
├── README.md · CHANGELOG.md · LICENSE · .gitignore
├── .claude/
│   ├── settings.json          model, effort, permissions (allow/ask/deny), env, hooks (workspace mode)
│   ├── settings.local.json.example
│   ├── agents/                planner · critic · researcher · credential-checker · implementer
│   │                          tester · evaluator · security-reviewer · doc-writer · retro
│   ├── skills/                13 role-* skills + protocol · sdd-spec · sdd-plan · sdd-tasks · route
│   │                          deploy-advisor · stack-advisor · repo-strategy · git-workflow · testing-strategy
│   │                          credentials · runbook · retro · harness-doctor (with scripts/validate.sh)
│   ├── rules/                 path-scoped: iac-terraform · iac-cloudformation · kubernetes · docker
│   │                          python · go · java · sql · ci-cd · shell · specs
│   └── hooks/                 9 scripts + lib.sh + hooks.json (plugin registration)
├── .claude-plugin/            plugin.json · marketplace.json
├── harness/
│   ├── protocol/              PROTOCOL.md + phases/01..07
│   ├── specs/                 TEMPLATE-spec/deployment/plan/tasks/credentials/test-plan/runbook/decision-record · projects/
│   ├── restrictions/          RESTRICTIONS.md · critical-actions.txt (regex policy the guard hook enforces)
│   ├── guardrails/            HALLUCINATION-PROTOCOL · OUTPUT-VALIDATION · PERMISSIONS-MATRIX
│   ├── context/               CONTEXT-POLICY.md
│   ├── models/                MODEL-ROUTING.md · routing.yaml
│   ├── loop/                  AGENT-LOOP.md · FEEDBACK-LOOP.md
│   ├── feedback/              LESSONS.md (append-only) · RETRO-TEMPLATE.md
│   ├── stack/                 STACK-SELECTION.md
│   ├── repos/                 REPO-STRATEGY.md · GIT-WORKFLOW.md
│   └── state/                 PROGRESS.md · DECISIONS.md · (audit.jsonl, logs — gitignored)
├── docs/                      GUIDE (beginner's guide → PDF on releases) · INSTALLATION · CONFIGURATION
│                              TESTING · RELEASING · ARCHITECTURE · USE-CASES · build-guide.sh · guide-latex-header.tex
│                              skills/ — one page per skill (what it does, why, how it fits)
├── evals/                     13 behavioural cases for `claude plugin eval` (results/ gitignored)
├── templates/project-scaffold/  CLAUDE.md pointer · README · .env.example · docs/adr
└── scripts/                   install.sh (--preflight | --check | --repair | --into | --settings-into | --scaffold | --plugin)
                               repair.sh · inventory.txt (required files) · test-hooks.sh (239 tests)
```

### Adding a skill

1. Create `.claude/skills/<skill-name>/SKILL.md` (frontmatter `name`, `description`) and, only if the
   skill needs them, `references/*.md` that `SKILL.md` points to. Keep `SKILL.md` short: the description
   is always loaded, the body only when the skill fires, references only when read.
2. Write its page `docs/skills/<skill-name>.md` from `docs/skills/TEMPLATE.md` (what it does, why it
   exists, how it fits the harness) and add a line to `docs/skills/README.md`.
3. Add the new files to `scripts/inventory.txt`, then run `/harness-doctor` (it fails when a skill has
   no page or a page lacks a section) and `bash scripts/test-hooks.sh`.
4. Record it in `CHANGELOG.md` (a new skill is a minor version).

## 7c. How a project runs (artifacts and gates)

1. **Framing** — `spec.md` from the brief; sharp questions via `AskUserQuestion`; criticality set.
2. **Validation** — `critic` (opus, fresh context) reviews the spec; blocking findings loop back.
3. **Structuring** — `planner` writes `plan.md` (architecture, stack, repos, gates) and
   `tasks.md` (ordered, sized, tiered, with `verify:` commands). The user confirms or the default is stated.
4. **Credentials** — inventory in `credentials.md` (names, scopes, status — never values);
   `credential-checker` validates each connection read-only until all green.
5. **Development** — one task at a time by `implementer` with the role skill and the tier from
   `tasks.md`; every task verified and committed; hooks ask before any mutation of shared state.
6. **Test & validation** — `tester` (depth by criticality × complexity), `security-reviewer`,
   `critic` diff-vs-plan; fix loop with evidence.
7. **Finalization** — docs and runbook from evidence, release/tag (confirmed), clean environment,
   `/retro` → lessons and harness patches.

Gates and artifacts: `harness/protocol/PROTOCOL.md`. Everything the orchestrator needs to resume
after `/clear`, a crash or a hand-over is on disk. Model routing: sub-agents carry fixed
`model`/`effort`; the planner assigns a tier per task from `routing.yaml` in phase 3 (no
classification call); two failed verifications → one tier up; three escalations → stop and re-plan;
`/route` overrides and records why (`harness/models/MODEL-ROUTING.md`).

## 8. Design sources

Anthropic documentation for Claude Code (sub-agents, skills, hooks, permissions, memory, model
configuration, costs, context window, best practices, plugins), the engineering posts *Building
effective agents*, *Effective context engineering for AI agents*, *Effective harnesses for
long-running agents*, the blog *Steering Claude Code: when to use CLAUDE.md, skills, hooks,
rules, subagents*, Anthropic Academy courses (Claude Code in Action, Introduction to agent skills,
Introduction to subagents), and GitHub's Spec Kit for the spec → plan → tasks structure and the
constitution concept. Links are collected in `README.md` § References.

### Self-containment

Nothing in the harness reads, imports or links to any folder outside this repository. Everything
needed to install, run or extend it lives here.
