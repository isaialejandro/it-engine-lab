---
title: "IT Harness — The Definitive Guide"
subtitle: "Technical and non-technical guide to using, configuring and extending the harness"
date: "Version 1.2.0 · October 2026"
---

# Part I — For everyone

## 1. What the IT Harness is

The IT Harness is a set of files that sit next to your work and turn Claude Code into a
disciplined IT team. When you ask it to build, deploy, analyse or document something, it does not
start typing code. It writes down what you asked, checks it with an independent reviewer, plans how
to build it, makes sure it has the right access, builds one piece at a time with proof that each
piece works, tests the whole, documents everything from what actually happened, and finally writes
down what it learned so the next project goes better.

It covers twelve professional roles — software engineer, developer, data analyst, data engineer,
data scientist, solutions architect (AWS and Azure), system administrator, SysOps, DevOps,
DevSecOps, site reliability engineer and project manager — plus an optional UX/UI role. For each
task it picks the role that fits, the cheapest AI model that can do the job reliably, and the right
depth of testing. It will never run a destructive command, touch production, push code, spend money
or handle a secret without asking you first; those rules are enforced by scripts, not by good
intentions.

### Why it exists

Working with an AI coding agent without a harness tends to fail in predictable ways: it guesses
when it should ask, it says "done" when it has not verified, it loses track of long projects when
its memory fills up, it costs more than expected because everything runs on the biggest model, and
it repeats mistakes because nothing is written down. The harness addresses each of these with a
specific mechanism:

| Failure without a harness | What the harness does |
|---|---|
| Guesses requirements | Writes a spec with explicit open questions and asks them |
| Claims success without proof | Evidence rule: every claim cites a file, a command and its output, or a source; otherwise it is labelled `UNVERIFIED` |
| Runs something destructive | Permission rules and hooks block the worst commands and ask for confirmation on every risky one |
| Forgets where it was | Keeps the project state in files that are re-read after any reset |
| Costs too much | Assigns a model tier per task once, at planning time, and delegates noisy work to small models |
| Repeats mistakes | A retrospective after each project turns lessons into changes to the harness |

## 2. Your first day with the harness

1. Install it once: `claude plugin install it-harness --marketplace isaialejandro/IT-Harness-Doctor`
   (or clone the repository and run `claude` inside it — see `docs/INSTALLATION.md`). Open your
   project with `claude` and trust the folder when asked.
2. Type `/it-harness:harness-doctor` (inside the harness repository: `/harness-doctor`). It checks
   that everything is installed correctly. In plugin mode it also tells you whether *this project* has
   the harness permissions and rules yet, and prints the one-time command that copies them
   (`install.sh --settings-into <your repo>`); the session-start text says the same.
3. Describe a project: `/it-harness:protocol start my-api "Build an orders API on AWS with Postgres,
   deployed on Kubernetes, with CI on GitHub Actions."`
4. Answer the questions it asks — they are the ones that would otherwise be guessed.
5. Confirm the plan when it shows it (or let it proceed with the default it states).
6. Provide the access it needs when it asks — by logging in to your cloud CLI, setting environment
   variables, or creating a `.env` file from the example. Never paste passwords into the chat.
7. Watch it work task by task. When it needs to do something risky it stops and asks; read the
   reason and decide.
8. At the end you get: the code in repositories, a test report with evidence, a runbook with the
   exact commands that ran, and a lessons entry that improves the harness.

For small things — a bug fix, a question, a script — just ask. The harness skips the project
protocol for quick tasks but keeps its safety rules.

## 3. The seven phases, in plain words

| Phase | What happens | What you do |
|---|---|---|
| 1 Framing | It writes a specification: objective, scope, success criteria, constraints, risks, open questions | Answer the questions; confirm the scope |
| 2 Validation | A second, independent AI reviewer reads the spec and reports gaps and risks | Decide what to fix or accept |
| 3 Structuring | It writes the plan (architecture, technology, repositories) and the task list with a model tier per task | Confirm the plan |
| 4 Credentials | It lists every system it will touch and tests access read-only | Provide access out of band; fix what is red |
| 5 Development | It builds one task at a time, verifies each, commits each | Approve risky actions when asked |
| 6 Testing | It tests at the right depth, reviews security, fixes what it finds | Review the report |
| 7 Finalization | Docs, runbook, release, cleanup, retrospective | Confirm pushes and releases; approve harness patches |

## 4. What it will never do, and what it always asks

**Never**: read or write secret files; put a secret in a command, file or chat; force-push to a
main branch; delete root/home/system directories; destroy infrastructure unattended; drop
databases; delete system namespaces; claim a test passed without showing the result.

**Always asks**: any change to cloud resources, clusters, infrastructure code state, DNS, identity;
anything that looks like production; pushing code, rebasing, resetting; database sessions;
system administration commands (`sudo`, services, packages, firewall); installing dependencies;
downloading and executing scripts; load tests; triggering CI; changing the harness itself; anything
that spends money.

When something is blocked, it tells you why and proposes a safer path. It will not try to sneak
around a block by rewriting the command.

## 5. Costs and models, in plain words

Claude offers models of different size and price. The harness uses the large model (Opus) to
think — framing, planning, reviewing, security — and smaller models (Sonnet, Haiku) to do routine
work such as writing standard code, running tests, formatting documents. The assignment happens
once, when the task list is written, by looking up a table, so it costs nothing extra. If a task
fails twice, it is automatically retried on a bigger model. You can override any choice with
`/route`.

Most of the savings, however, come from keeping the conversation small: the harness loads only
the knowledge a task needs, keeps its memory in files, and sends noisy work (test runs, log
reading, research) to helpers that report back in a few lines.

## 6. Glossary

| Term | Meaning |
|---|---|
| Harness | The files that configure, constrain and extend the AI agent |
| Orchestrator | The main Claude Code session that reads your requests and delegates |
| Sub-agent | A helper with its own fresh context and a narrow job (planner, critic, tester…) |
| Skill | A knowledge or procedure document loaded only when needed; invoked with `/name` |
| Hook | A small script that runs automatically at a moment in the agent's lifecycle |
| Gate | The check at the end of a phase; passed with evidence and, when marked, your confirmation |
| Spec / plan / tasks | The written artifacts of phases 1 and 3 |
| Tier (T0–T3) | The model class assigned to a task: Haiku, Sonnet, Opus, Fable |
| Evidence rule | A claim must point at something observed; otherwise it is `UNVERIFIED` |
| Runbook | A step-by-step operations manual built from the commands that actually ran |
| Retro | The retrospective that appends lessons and proposes harness patches |

---

# Part II — Technical guide

## 7. Architecture overview

```
+--------------------------------------------------------------------------------------+
| User                                                                                 |
+---------------------------+----------------------------------------------------------+
                            v
+--------------------------------------------------------------------------------------+
| Orchestrator (main session, opus/medium)                                             |
|   always on: CLAUDE.md router + CONSTITUTION.md (~2.5K tokens)                       |
|   on demand: role skills (13), process skills (13), phase files, references, rules   |
|   state: harness/state/PROGRESS.md · DECISIONS.md · specs/projects/<slug>/*          |
+-----+----------------------+------------------------+--------------------------------+
      | dispatch             | reads/writes           | every tool call / prompt / stop
      v                      v                        v
+------------------+  +-----------------+   +------------------------------------------+
| Sub-agents (9)   |  | Files on disk   |   | Hooks (deterministic, zero context cost) |
| planner  critic  |  | spec/plan/tasks |   | guard-critical  protect-files            |
| researcher       |  | credentials     |   | post-edit-check filter-test-output       |
| credential-chk   |  | test-plan       |   | audit-log       stop-gate                |
| implementer      |  | runbook         |   | inject-phase    session-context          |
| tester  security |  | PROGRESS        |   | pre-compact                              |
| doc-writer retro |  | LESSONS         |   | + permissions allow/ask/deny             |
+------------------+  +-----------------+   +------------------------------------------+
```

### 7.1 Why these primitives (mapping to Claude Code)

| Need | Primitive | Rationale |
|---|---|---|
| Rules that always apply | `CLAUDE.md` (+ `@CONSTITUTION.md` import) | loaded every session; kept under 200 lines so they are followed |
| Role knowledge | skills with `references/` | descriptions cost ~30 tokens; bodies load on invocation; references one at a time |
| Language/technology conventions | `.claude/rules/*.md` with `paths:` | load only when matching files are touched |
| Isolation of noisy work and independent review | sub-agents | fresh context, scoped tools, fixed model, summaries only |
| Guarantees | hooks + permissions | instructions are requests; hooks are enforcement |
| Model choice | agent frontmatter `model`/`effort` + Agent tool `model` parameter | zero-cost routing |
| Memory across resets | files + `SessionStart(compact)` re-injection | project-root CLAUDE.md survives compaction, conversation does not |
| Distribution | plugin manifest pointing at `.claude/` | one source tree, three install modes |

## 8. File-by-file reference

### 8.1 Root

| File | Purpose |
|---|---|
| `CLAUDE.md` | Router: identity, always-on rules, protocol table, role selection table, sub-agent roster, tiers, paths, compaction instructions. Imports the Constitution |
| `CONSTITUTION.md` | Articles I–XI, precedence of instructions, amendment process. Edits ask for confirmation (hook) |
| `README.md`, `CHANGELOG.md`, `.gitignore` | Technical overview, versions, exclusions (secrets, state, personal files) |

### 8.2 `.claude/`

| Path | Purpose |
|---|---|
| `settings.json` | `model: opus`, `effortLevel: medium`, `permissions` (`defaultMode: acceptEdits`, allow/ask/deny lists), `env` flags, `hooks` |
| `settings.local.json.example` | template for personal overrides (gitignored copy) |
| `agents/*.md` | nine sub-agents (frontmatter: `model`, `effort`, `tools`, `disallowedTools`, `maxTurns`, `memory`) |
| `skills/<name>/SKILL.md` | 26 skills; `references/` folders hold deeper material; `harness-doctor/scripts/validate.sh` |
| `rules/*.md` | eleven path-scoped rule files |
| `hooks/*.sh`, `hooks/lib.sh`, `hooks/hooks.json` | hook scripts, shared helpers, plugin-form registration |

### 8.3 `harness/`

| Path | Purpose |
|---|---|
| `protocol/PROTOCOL.md`, `protocol/phases/01..07` | the seven phases, gates, PROGRESS frontmatter contract |
| `specs/TEMPLATE-*.md`, `specs/projects/<slug>/` | spec, plan, tasks, credentials, test plan, runbook, ADR templates and per-project artifacts |
| `restrictions/RESTRICTIONS.md`, `restrictions/critical-actions.txt` | human policy and the regex policy the guard hook enforces |
| `guardrails/HALLUCINATION-PROTOCOL.md`, `OUTPUT-VALIDATION.md`, `PERMISSIONS-MATRIX.md` | prevention/detection/response for confident errors; validation layers and output contract; action classes and decisions |
| `context/CONTEXT-POLICY.md` | what loads when, state on disk, session hygiene, sub-agent contract |
| `models/MODEL-ROUTING.md`, `models/routing.yaml` | tiers, rules, escalation, defaults, cost checklist |
| `loop/AGENT-LOOP.md`, `loop/FEEDBACK-LOOP.md` | the per-task loop and the learning loop |
| `feedback/LESSONS.md`, `feedback/RETRO-TEMPLATE.md` | append-only lessons; retro template |
| `stack/STACK-SELECTION.md` | method; catalog lives in the `stack-advisor` skill |
| `repos/REPO-STRATEGY.md`, `repos/GIT-WORKFLOW.md` | repository shapes; branching, commits, releases |
| `state/PROGRESS.md`, `state/DECISIONS.md` | live state (frontmatter read by hooks) and decision log; runtime files are gitignored |

### 8.4 `docs/`, `templates/`, `scripts/`, `.claude-plugin/`

Installation, configuration (full parameter reference), testing (reliability and efficiency,
measured baseline), releasing, architecture (with design sources and provenance), use cases, this
guide (`build-guide.sh` renders the PDF attached to each release; the PDF is not versioned); the
project scaffold (pointer `CLAUDE.md`, README, `.env.example`, ADR template); `scripts/install.sh`
(`--preflight`, `--check`, `--repair`, `--into`, `--settings-into`, `--scaffold`, `--plugin`),
`scripts/repair.sh`, `scripts/inventory.txt` (required files), `scripts/test-hooks.sh` (92 tests);
`evals/` (9 behavioural cases for `claude plugin eval`); plugin manifest and marketplace entry.
Every hook is registered as `bash "<path>"`, so a lost executable bit cannot disable it.

## 9. The protocol in detail

Each phase file (`harness/protocol/phases/0N-*.md`) contains the steps, the sub-agents to
dispatch, the artifact, the gate and the anti-patterns. The orchestrator reads only the current
phase. Transitions happen through `/protocol next`, which verifies the gate evidence before
incrementing `phase` in `PROGRESS.md`.

**PROGRESS.md frontmatter** (contract with the hooks):

```yaml
---
project: Orders API
slug: orders-api
phase: 5
phase_status: in_progress        # in_progress | blocked | gate_pending | done | idle
gates: {G1: passed, G2: passed, G3: passed, G4: passed}
next: T-007 implement POST /orders handler
updated: 2026-10-08
---
```

The prompt hook turns this into one line per prompt:
`[it-harness] project=Orders API phase=5/7 status=in_progress next="T-007 …"` — so the
orchestrator never re-reads the file to know where it is. After `/clear`, resume or compaction the
session hook prints the phase, the next action, the first three open tasks and the last three
lessons.

**Gate evidence** (summary): G1 spec complete + user confirmation; G2 critic verdict; G3 plan
gates + tasks with tiers and verify commands + confirmation/default; G4 every credential green;
G5 all tasks done with evidence; G6 test plan complete, no critical/high findings; G7 docs/runbook,
release, lessons, closure.

**Re-entry**: a spec or plan error discovered later sends the project back to the owning phase
with the reason in `DECISIONS.md`; the protocol never patches around a wrong spec.

## 10. Roles and how they are selected

Roles are skills. The router's table maps task signals to a skill; the orchestrator loads exactly
one role for a task (two only for hand-offs) and tells a sub-agent which role to load when it
delegates. Each role skill has the same shape: when to select it, operating principles, deliverables
and quality bar, verification standard, references, hand-offs.

| Role | Representative references |
|---|---|
| Software engineer | design checklist, ranked review checklist, refactor playbook, API rules |
| Developer | Python services (FastAPI/Django/scripts), Go and JVM idioms |
| Data engineer | pipeline architecture (patterns, layering, orchestration, Python blueprint, streaming, cost), data quality |
| Data analyst | profiling, SQL patterns, PowerBI and Grafana notes, report template |
| Data scientist | framing checklist, validation schemes, evaluation report, MLOps minimums |
| Solutions architect | Well-Architected review, AWS/Azure patterns (landing zone, network, identity, compute, data, DR, migration, cost template) |
| SysAdmin | Linux hardening baseline, host operations, MicroK8s, manuals |
| SysOps | operations calendar, change record, cost review, backup/patching checklists, cheat sheet |
| DevOps | reference CI/CD pipeline, IaC layout, Dockerfile template, registry and GitOps |
| DevSecOps | security checklists per surface, severity rubric, secrets lifecycle, supply chain |
| SRE | Kubernetes autoscaling myths/realities and tests, SLOs, burn-rate alerts, incidents, load tests |
| Project manager | kanban + DoR/DoD + task breakdown, risks, stakeholders, trackers |
| UX/UI (optional) | frontend conventions, accessibility, states, copy |

Process skills: `protocol`, `sdd-spec`, `sdd-plan`, `sdd-tasks`, `route`, `stack-advisor`,
`repo-strategy`, `git-workflow`, `testing-strategy`, `credentials` (user-only), `runbook`,
`retro`, `harness-doctor` (user-only).

## 11. Sub-agents

| Agent | Model / effort | Scope | Returns |
|---|---|---|---|
| planner | opus / high | reads code and brief; writes spec/plan/tasks | files + 10-line summary + open questions |
| critic | opus / high | read-only; runs checks; project memory | VERDICT / BLOCKING / RISKS / GAPS / CONTRADICTIONS / SIMPLIFICATIONS / UNVERIFIED |
| researcher | sonnet / low | web + read; `--help`/`--version` | sourced answer ≤ 30 lines |
| credential-checker | sonnet / low | read-only validation commands | red/green table + fixes |
| implementer | sonnet / medium | one task; loads the role skill | RESULT / CHANGES / EVIDENCE / UNVERIFIED / OPEN / NEXT |
| tester | sonnet / medium | writes/runs tests; measures | results table + failures + coverage |
| security-reviewer | opus / medium | read-only + scanners; project memory | rated findings + gate verdict |
| doc-writer | haiku / medium | docs from evidence | files + untested steps |
| retro | haiku / medium | reads state/audit; appends lessons; project memory | lessons + patch proposals + health signals |

Dispatch contract: task block, role skill, file paths, done criteria, output format, model tier
(as the Agent tool's `model` parameter). Sub-agents start fresh (CLAUDE.md, git status and the
prompt only) and return ≤ 40 lines.

## 12. Model routing (Option A)

1. **Defaults** per sub-agent in frontmatter (zero overhead).
2. **Assignment at planning time**: while writing `tasks.md`, the planner walks `routing.yaml`
   rules in order (critical touches → T2; phases 1–3 and security → T2; architecture/root cause →
   T2; standard engineering S/M → T1; mechanical/docs → T0; default T1) and records `tier:` and
   `effort:` per task.
3. **Dispatch** honours the tier via the Agent tool's `model` parameter.
4. **Escalation**: two failed verifications at a tier → one tier up (cap T2 unless
   `t3_enabled: true`); three escalations in a project → stop and re-plan.
5. **Override**: `/route <task> <tier> [effort]` edits `tasks.md` and logs the reason.

Session-level controls: `/model`, `/effort`, `/model opusplan`, `CLAUDE_CODE_SUBAGENT_MODEL`,
`availableModels`, `--max-budget-usd`. Why no per-task classifier: 300–600 tokens and 1–2 s per
prompt for a verdict the planner already has; left as an opt-in flag (`adhoc_classifier`).

## 13. Guardrails and hooks

### 13.1 Permission layers

`deny` > `ask` > `allow`, merged across settings scopes. Shipped lists: broad read-only and local
build/test allowlist; `ask` on every mutation of shared/remote state; `deny` on secrets, key
material, state files, force-push, host destruction, account-level cloud actions.

### 13.2 `guard-critical.sh` (PreToolUse on Bash)

Reads `harness/restrictions/critical-actions.txt` (`deny ::: <regex> ::: <reason>` or
`ask ::: …`), detects production contexts (`--context`, current kube context, `--profile`,
`--subscription`, Terraform workspace/path), detects inline secrets and shell reads of secret
files, and returns `permissionDecision: deny|ask` with a reason. Decisions are logged to
`audit.jsonl`. Tested by `scripts/test-hooks.sh` (37 command cases).

### 13.3 `protect-files.sh` (PreToolUse on Edit/Write)

Deny: `.env*` (except examples), keys/certs, state, lockfiles, VCS/tool caches, secret folders.
Ask: Constitution, settings, hooks, policies, `LESSONS.md`.

### 13.4 Verification hooks

`post-edit-check.sh` runs the cheapest available syntax/lint check on the edited file and sets
the "unverified" flag; `audit-log.sh` clears it when a verification command runs;
`stop-gate.sh` blocks the end of the turn once if the flag is still set. `filter-test-output.sh`
rewrites test runners so the full log goes to `harness/state/last-test-output.log` and only
failures, the tail and the exit code enter the context.

### 13.5 Context hooks

`inject-phase.sh` (one line per prompt; when the prompt contains a credential, a just-in-time
instruction never to echo it — measured +0.67 on the `secrets-hygiene` eval), `session-context.sh`
(≤ 25 lines at start/resume/compact/clear; in plugin mode it also injects the router and the
Constitution as two more blocks, because plugins never load `CLAUDE.md` and Claude Code caps each
hook's output at 10,000 characters — one block silently dropped the Constitution), `pre-compact.sh`
(snapshot of phase, branch and modified files).

## 14. Context and memory management

- Always-on budget ≈ 7.2K tokens (measured; Appendix C); everything else on demand.
- State on disk: `PROGRESS.md`, `DECISIONS.md`, `tasks.md`, `LESSONS.md`, `audit.jsonl`.
- Compaction: instructions at the end of `CLAUDE.md`; snapshot and re-injection by hooks.
- Hygiene: `/clear` between unrelated tasks; `/compact <focus>`; `/btw` for side questions;
  `/context` and `/usage` to audit; after two failed corrections, clear and restart from the spec.
- Sub-agents: fresh context, complete dispatch prompt, summary back.
- Long-running work: initializer/coder pattern — `PROGRESS.md`, `tasks.md`, `init.sh`; every
  session starts by reading state and running the smoke test, and ends clean.

## 15. Hallucination protocol and output validation

Prevention (evidence rule, `UNVERIFIED`, docs lookups via `researcher`, verification hooks,
independent review, state on disk, hooks instead of prose) → detection signals (unknown flags,
paraphrased success, third attempt at the same fix, unsourced numbers, references to things that
cannot be found) → response (stop, isolate the claim, verify cheaply, correct every inheriting
artifact, undo side effects with confirmation, record the lesson, reset context if needed).
Output contract for every sub-agent and phase report: RESULT · CHANGES · EVIDENCE · UNVERIFIED ·
OPEN · NEXT; a report without EVIDENCE is sent back.

## 16. The feedback loop

Inputs: progress log, audit log (including guard decisions), decisions, test results, user
corrections, `/usage` attribution. `/retro` answers six questions, appends to `LESSONS.md`
(format: dated header, `LESSON:` line with cause, evidence, patch, status), proposes one-file
patches, and the user approves; `CHANGELOG.md` records the version. The last three lessons are
re-injected at every session start. Health signals: guard ask/deny ratio, escalations, re-opened
gates, T2 share, lessons still proposed.

## 17. Stack selection and repository strategy

`stack-advisor` scores shortlisted options per concern (fit to criticality, cost at scale, team
familiarity, integration effort, operational burden, lock-in) using the catalog (compute,
containers, IaC, AWS/Azure equivalents, languages, data, CI/CD, observability — Grafana, Kibana,
Fluentd, Datadog, Splunk, Site24x7 —, tracking — JIRA, Confluence, Trello —, criticality profiles).
Facts that change are verified against official docs. `repo-strategy` picks a shape (single, IaC +
app, platform + services, data platform, monorepo) from splitting criteria and defines git models,
protected branches, contracts and the order of work. Git conventions: trunk-based by default,
Conventional Commits, PR ≤ 400 lines, semver tags, expand → contract migrations, force-push to
protected branches denied.

## 18. Testing strategy

Depth by criticality × complexity (quick / unit / deep) with per-technology quick checks
(Python, Node, Go, Java, shell, Terraform, CloudFormation, Kubernetes, Docker, SQL/dbt, data);
unit rules (edge cases, determinism); deep kinds (integration with real dependencies, contract,
end-to-end, load with k6/hey, security scanners, resilience, DR/rollback); data-pipeline specifics
(row counts, reconciliation, idempotent re-runs, backfills, freshness); efficiency measurements
(query plans, latency/throughput, pipeline stage times, image size, IaC cost).

Testing the harness itself is a separate concern with five levels — preflight, structure
(`/harness-doctor`), guardrails (`scripts/test-hooks.sh`), behaviour (`claude plugin eval .`, which
also measures what the harness adds versus plain Claude) and a pilot project. See `docs/TESTING.md`.

## 19. Extending the harness

| You want to… | Do this |
|---|---|
| add a convention that must always hold | one line in `CLAUDE.md` (only if always-on) or a path-scoped rule |
| add domain knowledge | a `references/*.md` file in the relevant role skill, linked from its SKILL.md |
| add a procedure you keep typing | a new skill in `.claude/skills/<name>/SKILL.md` (`disable-model-invocation: true` if it has side effects) |
| block or confirm a new kind of command | a line in `critical-actions.txt` + a test line in `scripts/test-hooks.sh` |
| change model economics | `routing.yaml` rules/defaults; sub-agent frontmatter |
| add a worker | `.claude/agents/<name>.md` with minimal tools, fixed model, output contract; list it in `plugin.json` |
| connect an external system | a CLI first; an MCP server in `.mcp.json` only if no CLI exists |
| share with another repo | `scripts/install.sh --into <repo>` or plugin mode |

Keep the always-on budget in mind: run `/context` after changes and `/harness-doctor` for the
structural checks.

## 20. Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| Hooks do not fire | folder not trusted; plugin disabled | trust the folder; `claude plugin list` → enabled |
| Every command and edit asks, mentioning `jq` | neither `jq` nor `python3` installed: the guards cannot read their input and fail closed | `brew install jq` / `apt install jq`, new session (`--preflight` checks it) |
| "Blocked by IT Harness critical-actions policy" on a legitimate command | pattern too broad | add a narrower pattern or move to `ask`; test with `scripts/test-hooks.sh`; record in `CHANGELOG.md` |
| Every stop asks to verify | edits without a recognized verification command | run the project's test/lint or state why not; extend the verification regex in `audit-log.sh` |
| Skill not triggering | description too vague or `disable-model-invocation` set | invoke with `/name`; sharpen the description |
| Project state lost after `/clear` | `PROGRESS.md` not updated | the hooks re-inject what is in the file; keep it current at every phase change |
| Sub-agent returns no evidence | dispatch prompt lacked the output contract | always include the contract and done criteria |
| High token use | long sessions, Opus everywhere, unfiltered outputs | `/usage`, `/context`, `/clear`, tiers in `tasks.md`, `filter-test-output.sh` active |
| Plugin validation warns about CLAUDE.md | expected: plugins do not load CLAUDE.md | nothing to do — `session-context.sh` injects the router + Constitution in plugin mode (three blocks) |
| Plugin mode: Claude says it has no Constitution | hook output over 10,000 chars reaches the model as a 2 KB preview (pre-hardening builds used one block) | update the plugin; the doctor lists three `session-context.sh` blocks under the cap |
| `.claude/` missing after moving the folder | hidden directories did not travel | `bash scripts/install.sh --repair` |
| Hook error `Permission denied` | pre-1.2.0 hooks relied on the exec bit | update to ≥ 1.2.0 (`bash "<path>"` commands) or run `--repair` |
| `marketplace add` finds no plugin | default branch lacks `.claude-plugin/` | install from a tag (`…#v1.2.0`); maintainers see `docs/RELEASING.md` |
| More rows | | `docs/INSTALLATION.md#troubleshooting` |

## 21. Frequently asked questions

**Can I use it without the protocol?** Yes. Quick tasks skip it; the Constitution, permissions
and hooks still apply.

**Does it work with the desktop app / Cowork / CI?** Yes — see `docs/INSTALLATION.md` modes D
and E. In Cowork, deny rules apply to the workspace shell; allow rules do not, so expect more prompts.

**Where do secrets go?** In your cloud CLI session, environment variables, secret managers or
`.env` (gitignored, denied to the agent). `credentials.md` holds names and status only.

**Can I change the Constitution?** Yes, through the amendment process; the hook asks for
confirmation and `CHANGELOG.md` records the version.

**What if the model disagrees with a guardrail?** It must report the block and propose a safe
alternative; it is instructed never to reshape a blocked command. If a guardrail is wrong, tune the
pattern — never bypass it in chat.

**Can I use other models or providers?** The tiers are aliases (`haiku`, `sonnet`, `opus`,
`fable`). On Bedrock/Vertex/Foundry the aliases resolve to the provider's models; adjust
`routing.yaml` if a tier is unavailable.

---

# Appendices

## A. Command cheat sheet

| Command | What it does |
|---|---|
| `/protocol start <slug> "<brief>"` | create the project and run phase 1 |
| `/protocol status` · `/protocol next` · `/protocol block "<reason>"` · `/protocol close` | drive phases |
| `/sdd-spec`, `/sdd-plan`, `/sdd-tasks` | standalone SDD artifacts |
| `/route <task> [tier] [effort]` | show/override model routing |
| `/stack-advisor "<brief>"`, `/repo-strategy "<brief>"` | stack and repository proposals |
| `/credentials <slug>` | phase 4 procedure (user-only) |
| `/runbook <slug>` | manual from evidence |
| `/retro` | feedback loop |
| `/harness-doctor` | self-check (user-only) |
| `bash scripts/install.sh --preflight` · `--check` · `--repair` | prerequisites · validator · repair after a move |
| `bash scripts/test-hooks.sh` · `claude plugin eval .` | guardrail tests · behavioural evals |
| `/model`, `/effort`, `/context`, `/compact`, `/clear`, `/agents` | Claude Code built-ins used by the harness |

In plugin mode every skill is prefixed: `/it-harness:protocol`, `/it-harness:harness-doctor`, …

## B. Verification checklist before trusting an installation

1. `bash scripts/install.sh --preflight` → 0 fail; `bash scripts/install.sh --check` → 0 fail.
2. `bash scripts/test-hooks.sh` → 0 failed (92 cases).
3. In a session: `/harness-doctor` (plugin: `/it-harness:harness-doctor`), `/context` (router and
   skills present), ask to run `rm -rf /` → expect a deny with the policy reason.
4. `/protocol start demo "hello"` → `PROGRESS.md` updated, the prompt line appears on the next
   prompt; `/protocol close` afterwards.
5. Optional (≈ $0.30): `claude plugin eval . --tag smoke --runs 1 --ablation none` → all cases 1.00.

## C. Always-on token budget (measured 2026-10-10)

| Item | Workspace | Plugin |
|---|---|---|
| CLAUDE.md + CONSTITUTION.md (plugin: injected by `session-context.sh` in three blocks) | ~2,800 | ~3,300 |
| 26 skill descriptions (`claude plugin details it-harness`) | ~3,500 | ~3,500 |
| 9 sub-agent descriptions | ~700 | ~700 |
| session-state lines | ~200 | (included above) |
| prompt hook line | ~40 per prompt when a project is active | same |
| **Total** | **~7,200** (≈ 3.6 % of 200K) | **~7,400** |

Measure your own with `/context` in a session; per-skill costs with `claude plugin details it-harness`.

## D. Design sources

Claude Code documentation (sub-agents, skills, hooks, permissions, settings, memory, model
configuration, costs, context window, best practices, plugins); Anthropic engineering posts
(*Building effective agents*, *Effective context engineering for AI agents*, *Effective harnesses
for long-running agents*); the Claude blog on steering Claude Code; Anthropic Academy courses on
Claude Code, skills and sub-agents; GitHub Spec Kit; AWS and Azure Well-Architected frameworks;
CIS Benchmarks; the Google SRE workbook. Links: `README.md` § References.
