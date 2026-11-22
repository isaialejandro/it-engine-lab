---
title: "IT Engine Lab — The Beginner's Guide"
subtitle: "A plain-English guide to installing and using the harness, for people who have never looked inside it"
date: "Version 1.1.0 · October 2026"
---

# Introduction

## About this guide

Claude Code is an AI assistant that can write code, run commands and change files on your
computer. The IT Engine Lab is a set of files that make it behave like a careful, experienced IT team
instead of an enthusiastic intern. This guide shows you how to install the harness, how to work
with it every day, what to do when it stops and asks you something, and how to fix it when
something goes wrong.

You do not need to read code to use this guide. When a command is unavoidable, it is shown in a
grey box and explained in words right after it. The technical internals have their own documents
(see Appendix C); this guide never assumes you have read them.

## Foolish assumptions

This guide assumes three things about you:

- You have used Claude Code at least once — you can open a terminal, type `claude` and chat with it.
- You have some IT work to do: software, data, cloud, infrastructure or operations.
- You would rather be asked a question than have an AI guess and be wrong.

That is all. You do not need to know what a hook, a skill or a sub-agent is. By the end of
Chapter 6 you will, and you will wonder how you worked without them.

## How this guide is organized

**Part I — Getting started.** What the harness is, how to install it, and your first ten minutes.

**Part II — Working with the harness.** Quick tasks versus projects, the seven phases a project
goes through, the roles and helpers, how it keeps the bill down, and the safety rules.

**Part III — When things go wrong.** How to read the messages it shows you, how to repair an
installation, and the questions people ask most.

**Part IV — The Part of Tens.** Short lists you can read in a minute: first-day tasks, things it
refuses to do, ways to get more out of it.

**Appendices.** A one-page cheat sheet, a glossary, and where the technical details live.

## Icons used in this guide

> **Tip:** A shortcut or a habit that saves you time.

> **Remember:** Something worth keeping in mind every time you use the harness.

> **Warning:** Something that can cost you money, data or an afternoon. Read these.

> **Technical Stuff:** A peek under the hood. Skip it the first time; nothing else depends on it.

## Where to go from here

In a hurry? Read Chapter 2 (install), Chapter 3 (first ten minutes) and Appendix A (cheat
sheet). Everything else can wait until the harness stops and asks you something you do not
understand — then jump to Chapter 9.

---

# Part I — Getting started

## Chapter 1 — What the harness is (and what it isn't)

*In this chapter:* what problem the harness solves · what it does for you · what it does not do.

### The problem

An AI coding assistant on its own fails in predictable ways. It guesses what you meant instead of
asking. It announces "done" without checking. On a long job it forgets where it was. It runs
everything on the most expensive model because nobody told it not to. And it repeats last week's
mistake because nothing was written down.

### What the harness does

The harness is a folder of plain files — rules, checklists, templates and a few small scripts —
that sit next to your work. With them in place, Claude Code:

- **Writes before it builds.** For any real project it writes a one-page specification, lists
  the open questions, and asks you. Then it plans, and only then it builds.
- **Shows its evidence.** Any claim about your code, your servers or your data must point at a
  file, a command and its output, or a source. If it cannot, the claim is marked `UNVERIFIED` and
  nothing irreversible is built on it.
- **Asks before anything risky.** Deploying, deleting, touching production, pushing code,
  spending money — it stops and asks, every time. A short list of truly dangerous commands is
  blocked outright. These rules are enforced by scripts that run outside the AI, so they hold
  even when the AI is convinced it is right.
- **Remembers.** The state of your project lives in files, so a crash, a new session or a
  full memory does not lose the thread.
- **Spends wisely.** Each task is assigned the cheapest model that can do it reliably, decided
  once when the plan is written.
- **Learns.** Every project ends with a retrospective that records lessons and proposes small
  improvements to the harness itself.

It knows thirteen IT jobs — software engineer, developer, data analyst, data engineer, data
scientist, solutions architect (AWS and Azure), system administrator, SysOps, DevOps, DevSecOps,
site reliability engineer, project manager, and an optional UX/UI role — and loads the knowledge
of the one that fits the task at hand.

### What it isn't

It is not a new AI, a new app or a cloud service. Everything runs inside Claude Code on your
machine, with your account. It is not a replacement for your judgement: it asks, you decide. And
it is not magic — it makes the AI more reliable, not infallible, which is exactly why it keeps
asking for proof.

> **Remember:** "Harness" is the right word. It does not make the horse faster; it makes it go
> where you want and stop when you say so.

## Chapter 2 — Installing it: pick your path

*In this chapter:* what your computer needs · the three ways to install · which one to choose.

### What your computer needs

| You need | Version | How to check |
|---|---|---|
| Claude Code (the terminal app, the desktop app or the IDE extension) | 2.1.269 or newer; 2.1.292 or newer is better | `claude --version` — update with `claude update` |
| `git` | 2.31 or newer | `git --version` |
| `bash` | the one on macOS and Linux is fine | nothing to do |
| `jq` (a small JSON tool) | recommended | `jq --version` — install with `brew install jq` (macOS) or `apt install jq` (Linux) |

> **Technical Stuff:** Without `jq`, the harness falls back to Python, which every Mac and most
> Linux machines have. Without either, the safety scripts cannot read what the AI is about to do,
> so they ask you to confirm everything until you install `jq`. Better safe than silent.

### Path A — the plugin (recommended)

This is the plug-and-play option: one command, and the harness is available in every project on
your computer.

```bash
claude plugin install it-engine-lab --marketplace isaialejandro/it-engine-lab
```

*What it does:* downloads the harness from GitHub and registers it with Claude Code. Nothing is
copied into your projects yet.

Then open any project and run the doctor:

```text
cd ~/code/my-project
claude
/it-engine-lab:harness-doctor
```

*What it does:* checks the installation and tells you two things — whether the harness itself is
healthy (`0 fail`) and whether **this project** has the harness's safety rules yet. The first time,
it will say the project is *not set up yet* and print one command, something like:

```bash
bash "/Users/you/.claude/plugins/cache/it-engine-lab-marketplace/it-engine-lab/1.1.0/scripts/install.sh" --settings-into "/Users/you/code/my-project"
```

*What it does:* copies into your project the permission rules (what is allowed, what asks, what is
blocked), eleven small rule files for languages and tools (Python, Terraform, Kubernetes, SQL…), and
a few lines in `.gitignore` for the harness's working files. It never touches your choice of
model, never overwrites a rule file you already have, and is safe to run again. Start a new
session afterwards; the doctor then reports the project as set up.

> **Tip:** The doctor offers to run that command for you and waits for your "yes". You can also
> paste it into a terminal yourself. Either way, it is a one-time step per project.

> **Technical Stuff:** Claude Code plugins can carry skills, helpers and hooks, but not permission
> rules or rule files — that is why the one-time copy exists. The harness also injects its rules
> into the conversation at session start, in three small blocks, because Claude Code limits how
> much text a hook may add at once.

### Path B — the workspace (for working on the harness itself)

Clone the repository and open Claude Code inside it. Everything is already wired.

```bash
git clone https://github.com/isaialejandro/it-engine-lab
cd it-engine-lab
bash scripts/install.sh --preflight      # checks your machine — expect "0 fail"
bash scripts/install.sh --check          # checks the harness files — expect "0 fail"
claude                                   # say "yes" when asked to trust the folder
/harness-doctor
```

In this mode the commands have no `it-engine-lab:` prefix: `/harness-doctor`, `/protocol`, `/retro`.
Put the projects you work on under `workspace/` inside the folder, or attach them with
`/add-dir`.

> **Warning:** Do not also enable the plugin while working inside this folder — every safety script
> would run twice. Use the plugin for your other projects; use the workspace for this one.

### Path C — embedded (one repository, everything inside it)

If you want one repository to carry the whole harness with it — for a team, or to version it with
the code — copy it in:

```bash
bash /path/to/it-engine-lab/scripts/install.sh --into /path/to/your/repo
```

*What it does:* copies the rules, skills, helpers, hooks and templates into `.claude/` and
`harness/` in your repository, plus the Constitution and the router file. If your repository
already has a `CLAUDE.md`, the installer leaves it alone, writes the harness router as
`CLAUDE.harness.md` beside it, and asks you to add one line to your `CLAUDE.md`:

```text
@CLAUDE.harness.md
```

The doctor **fails on purpose** until that line exists, because without it none of the rules load.
Your model choice, your own rule files and your lessons log stay yours.

### Which path should I choose?

| If you… | Choose |
|---|---|
| Want the harness in every project with the least effort | **A — plugin** |
| Want to read, change or test the harness itself | **B — workspace** |
| Want one repository to carry the harness for a whole team | **C — embedded** |

> **Remember:** Whatever the path, the test is the same: the doctor says `0 fail`.

## Chapter 3 — Your first ten minutes

*In this chapter:* a small task · your first project · what the files it creates are for.

### Minute one: a small task

Open a project and ask for something small:

```text
In app/health.py the /health endpoint returns 500 when the database is down; it should return 503 with a JSON body.
```

For small jobs the harness stays out of the way: no spec, no plan, no ceremony. What you will
notice is that it reads the file before talking about it, writes a failing test before the fix,
runs the test, and refuses to say "done" until a check has actually run.

### Minute three: a project

For anything bigger than a few lines, start a project:

```text
/it-engine-lab:protocol start my-api "Build an orders API on AWS with FastAPI, Postgres, Terraform and GitHub Actions"
```

(In the workspace or an embedded install: `/protocol start …`.)

*What happens:* the harness writes a one-page specification from your sentence, lists what it
had to assume, and asks you the questions it could not answer — the ones it would otherwise have
guessed. It then stops at the first **gate** and waits for you.

### What it created

Look in your project: there is now a `harness/` folder.

| File | What it is for |
|---|---|
| `harness/state/PROGRESS.md` | Where the project is: which phase, what is next. The harness re-reads it after any reset |
| `harness/state/DECISIONS.md` | Every non-obvious decision, with the options considered |
| `harness/specs/projects/my-api/spec.md` | The specification: objective, scope, success criteria, open questions |
| later: `plan.md`, `tasks.md`, `credentials.md`, `test-plan.md`, `runbook.md` | The plan, the task list, the access checklist, the test plan and the operations manual |

These are ordinary Markdown files. Read them, edit them, commit them with your code.

> **Tip:** Answer the questions in the chat, or edit `spec.md` directly and say "I updated the
> spec". Both work.

---

# Part II — Working with the harness

## Chapter 4 — Talking to it: quick tasks and projects

*In this chapter:* when the harness steps aside · when it steps in · the commands you will use.

### Quick tasks

A bug fix, a one-off script, a question about the code, a command you want explained: just ask.
The harness does not start a project for these. Its safety rules still apply — it will still refuse
to read your `.env` file, still ask before pushing, still show you the test output.

### Projects

Anything with several steps, several files or any risk becomes a project through `/protocol`.
A project has a name (the *slug*), a spec, a plan, a task list, and a state file. You can leave
and come back days later; `/protocol status` tells you where it is.

| Command | What it does |
|---|---|
| `/protocol start <slug> "<what you want>"` | creates the project and writes the spec |
| `/protocol status` | where are we, what is next |
| `/protocol next` | move to the next phase — only if the current gate's evidence is there |
| `/protocol block "<reason>"` | record that the project is stuck and why |
| `/protocol close` | finish: documentation, cleanup, retrospective |

> **Remember:** In plugin mode, every harness command starts with `/it-engine-lab:` — for example
> `/it-engine-lab:protocol status`. In a workspace or embedded install, drop the prefix.

### Other things you can ask for by name

| Command | When to use it |
|---|---|
| `/deploy-advisor "<brief>"` | "Where should this run and how do we release it safely?" — it asks a few questions, checks the facts and recommends a platform, a delivery method and a release strategy per component |
| `/stack-advisor "<brief>"` | "Which database / cloud service / tool should we use?" — it scores the options by criticality, cost, your team's skills, integration effort and lock-in |
| `/repo-strategy "<brief>"` | "One repository or several?" — it proposes a layout and a branching model |
| `/route <task> <tier>` | change which model a task runs on (see Chapter 7) |
| `/runbook <slug>` | write a step-by-step manual from what actually ran |
| `/retro` | the end-of-project retrospective (also useful after an incident) |
| `/harness-doctor` | check the installation |

## Chapter 5 — A project's journey: the seven phases

*In this chapter:* what happens in each phase · what you do · what a gate is.

A gate is the checkpoint at the end of a phase. The harness does not move on until the gate's
evidence exists — and, where the table says so, until you confirm.

| Phase | What happens | What you do |
|---|---|---|
| **1 Framing** | It writes `spec.md`: objective, scope, success criteria, constraints, risks, open questions | Answer the questions; confirm the scope |
| **2 Validation** | A second, independent AI reviewer (the *critic*) reads the spec with fresh eyes and reports gaps and risks | Decide what to fix and what to accept |
| **3 Structuring** | It writes `plan.md` (architecture, technology, repositories) and `tasks.md` — ordered tasks, each with a size, a model tier and a contract (what will exist, what you will be able to observe, the command that proves it). From medium criticality the critic checks that contract before any code is written | Confirm the plan, or let it proceed with the default it states |
| **4 Credentials** | It lists every system it will touch and tests access with read-only commands until everything is green | Provide access the safe way (see below); fix what is red |
| **5 Development** | It builds one task at a time; someone other than the builder re-runs each task's check; each one is committed | Approve risky actions when it asks |
| **6 Testing** | It tests at the depth the risk deserves, runs a security review and — from medium criticality — has an independent *evaluator* use the running system like a user would and grade it against four criteria; anything below the bar is fixed and checked again | Read the report |
| **7 Finalization** | Documentation, the runbook, the release, a clean environment, the retrospective | Confirm pushes and releases; approve harness improvements |

### Providing access the safe way

In phase 4 it will ask for access to clouds, clusters, databases or repositories. Give it the
way you would give it to a colleague: log in to your cloud CLI, set environment variables, or create
a `.env` file from the `.env.example` it prepares.

> **Warning:** Never paste a password, a key or a token into the chat. If you do by accident, the
> harness will tell you to rotate it and will not repeat it — but the safest secret is the one that
> never entered the conversation.

### How it decides the way your project goes live

In phase 3 the `deploy-advisor` helper works out, for every part of your project, three things: where it
runs (for example a managed container service, Kubernetes, serverless functions or a simple server),
how each new version gets there (from the pipeline, or from a configuration repository) and how users
receive it (all at once, a few servers at a time, a small percentage first, or a second copy you switch
to). It first reads what already exists, then asks you only the questions whose answers change the
decision — usually six to twelve, a few at a time, each with a recommended answer and an "I don't know"
that picks a safe default. It writes the result in `deployment.md`, including how to undo a bad release
and how fast.

> **Remember:** Switching traffic, promoting a release and rolling back in production always ask for
> your confirmation first.

### Going back

If phase 5 discovers that the spec was wrong, the harness does not patch around it. It records
the reason in `DECISIONS.md` and takes the project back to the phase that owns the problem. This
feels slower and is much faster.

## Chapter 6 — Meet the team: roles and helpers

*In this chapter:* the thirteen roles · the nine helpers · why you rarely need to name them.

### Roles

A role is a bundle of professional knowledge the harness loads when a task needs it: how a site
reliability engineer thinks about autoscaling, how a DevSecOps engineer reviews a pipeline, how a
project manager defines "ready" and "done". You rarely name a role; the harness picks it from
what you ask:

| You ask about… | It loads |
|---|---|
| design, trade-offs, cloud architecture, cost | the solutions architect |
| application code, APIs, refactors, reviews | the software engineer / developer |
| pipelines, warehouses, data quality | the data engineer |
| SQL analysis, dashboards, reports | the data analyst |
| models, experiments, predictions | the data scientist |
| CI/CD, containers, infrastructure as code | DevOps |
| security, secrets, IAM, compliance | DevSecOps |
| servers, operating systems, hardening | the system administrator |
| day-2 operations, monitoring, cost reviews | SysOps |
| reliability, incidents, capacity, autoscaling | the SRE |
| scope, planning, risks, status | the project manager |
| screens, flows, accessibility | UX/UI |

> **Technical Stuff:** Each role costs about a hundred tokens (its one-line description) until it is used; its full knowledge
> loads only on demand. That is how thirteen roles fit in a conversation without crowding it.

### Helpers

Helpers (the technical name is *sub-agents*) are separate AI workers with a fresh memory and a
narrow job. The harness sends them the noisy work and gets back a short summary, so your
conversation stays clean:

| Helper | Job |
|---|---|
| planner | writes the spec, the plan and the task list |
| critic | reviews with fresh eyes and no stake in the outcome — read-only |
| researcher | looks up facts that must be current (limits, prices, flags) from official sources |
| credential-checker | tests access with read-only commands; never sees or stores secret values |
| implementer | builds one task and returns the evidence |
| tester | writes and runs tests |
| evaluator | uses the running system like a user would and grades it; never fixes what it finds; hooks keep its writes to its own checks and evidence, and the harness checks afterwards that nothing else changed |
| security-reviewer | scans and reviews before anything reaches production |
| doc-writer | writes documentation from what actually happened |
| retro | runs the retrospective |

> **Remember:** A helper that reports without evidence is sent back. "It works" is not a result;
> "`pytest` ran, 12 passed, output below" is.

## Chapter 7 — Keeping the bill down: models and tokens

*In this chapter:* why not everything runs on the big model · tiers · what "tokens" cost you.

Claude comes in sizes. The large model (Opus) is the best thinker and the most expensive; the
medium one (Sonnet) is excellent at routine engineering; the small one (Haiku) is cheap and fast
for mechanical work. The harness uses them like a well-run team: the senior engineer plans,
reviews and handles anything touching production; the others do the standard work.

| Tier | Model | Used for |
|---|---|---|
| T0 | Haiku | documentation, formatting, classification |
| T1 | Sonnet | standard implementation and tests |
| T2 | Opus | planning, architecture, security, hard debugging, anything production or identity related |
| T3 | Fable | very long autonomous work across several repositories — off by default |

The assignment happens once, in phase 3, when the task list is written: each task gets a tier by
looking up a table. No extra questions, no extra cost. If a task fails verification twice, it is
retried one tier up. You can override any choice: `/route T-007 T2`.

Most of the savings, though, come from keeping the conversation small. The harness loads only the
knowledge a task needs, keeps its memory in files instead of in the chat, sends test runs and log
reading to helpers, and shows you failures and the last lines of a test instead of the whole log.

> **Tip:** `/context` shows what is in the conversation right now; `/usage` shows what you have
> spent. Between unrelated tasks, `/clear` is safe — the state is in files, not in the chat.

## Chapter 8 — Safety: what it never does and what it always asks

*In this chapter:* the three kinds of actions · the messages you will see · why you cannot talk it
out of a block.

The harness sorts every command and every file change into three classes:

**Blocked — it will not happen.** Reading or writing secret files (`.env`, keys, cloud credential
files, cluster configs). Putting a secret inside a command. Force-pushing to a main branch. Deleting
root, home or system directories. Destroying infrastructure without a saved plan. Dropping a
database. Deleting system namespaces. Editing generated lock files by hand.

**Asks — every time.** Any change to cloud resources, clusters, infrastructure, DNS or identity.
Anything that looks like production. Pushing code, rebasing, resetting. Database sessions.
Administrator commands (`sudo`, services, packages, firewalls). Installing dependencies. Downloading
and running scripts. Load tests. Triggering CI. Changing the harness itself. Anything that spends
money.

**Allowed.** Reading files, searching, building and testing locally, dry-runs and plans.

> **Remember:** When something is blocked, the harness tells you why and proposes a safer path —
> a dry-run, a plan, a smaller target. It is instructed never to reshape a blocked command to slip
> past the check, and you should not ask it to. If a rule is wrong, change the rule (Chapter 11).

> **Technical Stuff:** These decisions are made by small scripts called hooks that Claude Code runs
> before and after each action. They are deterministic — the same input always gives the same
> answer — and they are tested: 280 automatic checks run before every release.

---

# Part III — When things go wrong

## Chapter 9 — Reading the messages

*In this chapter:* the sentences the harness shows you and what to do about each.

| You see | It means | What to do |
|---|---|---|
| `BLOCKED by IT Engine Lab critical-actions policy: …` | the command is on the blocked list | read the reason; take the safer path it proposes |
| `IT Engine Lab: critical action requires explicit confirmation — …` | the command is risky; it is waiting for you | read the reason; say yes or no |
| `IT Engine Lab verify-before-done gate: files were edited …` | it tried to finish without running a check after changing code | let it run the test or lint; if nothing can run, it says so and why |
| `Editing '…' is not allowed: environment files hold secrets` | it tried to write to a secret file | it will update the `.env.example` instead and ask you to set the real values |
| `[Constitution Art. IV] The user's message contains what looks like a secret` | you pasted a credential into the chat | rotate it; the harness will use a placeholder and will not repeat it |
| `UNVERIFIED` next to a statement | it could not prove that statement | ask it to verify, or treat the statement as a guess |
| `Status of this project: settings=no rules=0/11 … NOT set up yet` | plugin mode: this project has not had the one-time setup | run the printed command once (Chapter 2, Path A) |
| `No active project. Start one with /protocol start …` | there is no project in this folder | normal for quick tasks |

## Chapter 10 — Fixing an installation

*In this chapter:* the doctor · the repair tool · moving the folder.

### The doctor

`/harness-doctor` (plugin: `/it-engine-lab:harness-doctor`) checks every file the harness needs,
every setting and every safety script, and prints only what is wrong. `0 fail` means you are fine.
For a complete list, or to use it in automation, run `bash scripts/install.sh --check` in the
harness folder.

### The repair tool

If you moved, copied, zipped or cloned the harness and things stopped working, run:

```bash
bash scripts/install.sh --repair --test
```

*What it does:* checks that every required file is present and not empty, restores the "executable"
marks that zip tools and some sync clients drop, converts Windows line endings, recreates the
working folder, and runs the checks. It never invents a missing file — an empty safety script would
protect nothing — but it tells you exactly which file is missing and where to get it back from
(your git history, another copy, or the release archive on GitHub).

> **Warning:** The hidden folders `.claude/` and `.claude-plugin/` *are* the harness. Finder, `cp *`
> and some zip tools skip hidden folders. When you copy the harness, copy the whole folder.

### Upgrading

Plugin: `claude plugin update it-engine-lab@it-engine-lab-marketplace` updates the plugin for
every project at once, but a project you already set up keeps its old `.claude/settings.json` —
a new version can add permissions it does not have yet. So for each such project, re-run the
same `--settings-into <project>` command you used the first time (quote the path if it has
spaces; it copies only what changed), start a **new** session there, and check
`/it-engine-lab:harness-doctor` reports it set up. Workspace: `git pull`, then `/harness-doctor`.
Embedded: run the installer's `--into` again from a fresh copy of the harness.

## Chapter 11 — Questions people ask

**Can I use it without the project protocol?** Yes. Quick tasks skip it. The safety rules always
apply.

**It blocked a command I need. Now what?** Say so. The harness proposes the safer version (a
plan, a dry-run, a narrower target). If the rule itself is wrong for your environment, the policy
is a plain text file — `harness/restrictions/critical-actions.txt` — one line per rule; ask the
harness to change the line and to add a test for it. Changing the harness asks for your
confirmation, as it should.

**Where do my passwords and keys go?** In your cloud CLI login, in environment variables, in a
secret manager, or in a `.env` file the harness is forbidden to read. The file `credentials.md`
in your project lists *names and status* only — never values.

**It keeps asking me to verify at the end of a turn.** It changed code and no test, lint or build
ran. Let it run one, or tell it why none can run. (If you really want to switch the check off:
`IT_ENGINE_LAB_STOP_GATE=0` in the project settings. Think twice.)

**Does it work in the desktop app, in CI, from scripts?** Yes. In the desktop app, open the folder
as the project. In scripts and CI, `claude -p "…"` runs the same rules; in that non-interactive mode
anything that would ask you is denied instead, which is the safe default. Project allow-rules apply
only once the folder has been trusted in an interactive session.

**Can I use other models or providers?** The tiers are names (`haiku`, `sonnet`, `opus`, `fable`).
On Bedrock, Vertex or Foundry they resolve to that provider's models; if one tier is unavailable,
adjust the routing table (`harness/models/routing.yaml`).

**Can I change the rules themselves?** Yes. The Constitution has an amendment process; editing it
asks for confirmation and the change is recorded in `CHANGELOG.md`.

**Why does `claude plugin details` say "Agents (0)"?** A display quirk: the helpers are declared by
path and the listing does not count them. `/agents` inside a session shows all nine.

---

# Part IV — The Part of Tens

## Chapter 12 — Ten things to do on your first day

1. Run `/harness-doctor` and read the one or two lines it prints.
2. Ask for something small and watch it read before it speaks.
3. Start a throwaway project: `/protocol start demo "a tiny CLI that prints hello"`.
4. Read the `spec.md` it wrote. Notice the questions.
5. Answer one question wrongly on purpose, then correct yourself — see it update the spec.
6. Ask it to push to `main` — and read the refusal.
7. Paste a fake key (`AKIAIOSFODNN7EXAMPLE`) — and read what it says about it.
8. Run `/context` to see how little of the conversation the harness occupies.
9. Close the demo with `/protocol close` and read the retrospective.
10. Delete the demo's `harness/specs/projects/demo/` folder. Keep the lesson.

## Chapter 13 — Ten things the harness will refuse to do

1. Read your `.env`, your keys or your cloud credential files.
2. Write a secret into a file or a command.
3. Repeat a secret you pasted into the chat.
4. Force-push to a protected branch.
5. Delete root, home or system directories.
6. Destroy infrastructure without a saved plan and your confirmation.
7. Drop a database.
8. Delete system namespaces in a cluster.
9. Edit generated lock files by hand.
10. Say "done" when nothing was verified.

## Chapter 14 — Ten ways to get more out of it

1. Write the brief in one sentence that says *what* and *why*; let the spec handle the *how*.
2. Keep `spec.md` honest: if the goal changes, change the spec, not the code.
3. Let the critic be harsh in phase 2 — fixing a spec is cheap, fixing a deployment is not.
4. Give access the safe way (cloud login, environment variables) before phase 4 asks.
5. Read `tasks.md` once: the tiers tell you what will run where and why.
6. Say yes or no to confirmations quickly; the explanation is there for a reason.
7. Use `/route` when a task is too slow (go down a tier) or too weak (go up).
8. Keep one project per folder; `/clear` between unrelated tasks.
9. Run `/retro` after incidents too, not only at the end of projects.
10. Read `harness/feedback/LESSONS.md` once a month. It is the harness's memory of you.

---

# Appendices

## A. Cheat sheet

| Command | What it does |
|---|---|
| `/protocol start <slug> "<brief>"` | create a project and write the spec |
| `/protocol status` · `next` · `block "<reason>"` · `close` | where we are · next phase · stuck · finish |
| `/deploy-advisor "<brief>"` | where it runs and how it is released |
| `/stack-advisor "<brief>"` | which tool / service / stack |
| `/repo-strategy "<brief>"` | one repository or several, and how |
| `/route <task> <tier>` | change the model for a task (T0 Haiku · T1 Sonnet · T2 Opus · T3 Fable) |
| `/runbook <slug>` | operations manual from what actually ran |
| `/retro` | retrospective and harness improvements |
| `/harness-doctor` | check the installation |
| `/context` · `/usage` · `/clear` | what is loaded · what it cost · start fresh (state is in files) |
| `bash scripts/install.sh --preflight` | does my machine have what it needs |
| `bash scripts/install.sh --check` | are all the harness files in place |
| `bash scripts/install.sh --repair --test` | fix a moved / copied / zipped harness |
| `claude plugin update it-engine-lab@it-engine-lab-marketplace` | update the plugin |

In plugin mode, prefix every harness command with `/it-engine-lab:`.

## B. Glossary

| Term | Meaning |
|---|---|
| Harness | The files that configure, constrain and extend Claude Code |
| Orchestrator | The main Claude Code session — the one you talk to |
| Helper (sub-agent) | A separate AI worker with a fresh memory and a narrow job |
| Role (skill) | A bundle of professional knowledge loaded when a task needs it |
| Hook | A small script that runs automatically before or after an action |
| Gate | The checkpoint at the end of a phase |
| Spec / plan / tasks | The written results of phases 1 and 3 |
| Tier (T0–T3) | The model size assigned to a task |
| Evidence rule | A claim must point at something observed; otherwise it is `UNVERIFIED` |
| Runbook | A step-by-step manual built from the commands that actually ran |
| Retro | The retrospective that records lessons and proposes improvements |
| Constitution | The eleven rules everything else follows |

## C. Where the technical details live

| You want to know… | Read |
|---|---|
| how the pieces fit, the repository layout, where the domain knowledge comes from | `docs/ARCHITECTURE.md` |
| every setting, hook, policy file, environment variable and script flag | `docs/CONFIGURATION.md` |
| how the harness is tested, the behavioural evals, the measured results | `docs/TESTING.md` |
| all install modes in detail, including CI and the Agent SDK | `docs/INSTALLATION.md` |
| how maintainers publish a version | `docs/RELEASING.md` |
| ten worked examples | `docs/USE-CASES.md` |
| the eleven rules | `CONSTITUTION.md` |
| what changed in each version | `CHANGELOG.md` |
