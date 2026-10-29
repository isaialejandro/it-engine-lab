<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/brand/it-engine-lab-banner-dark.svg">
  <img alt="IT Engine Lab - spec first, evidence always, nothing risky without asking" src="docs/assets/brand/it-engine-lab-banner-light.svg" width="880">
</picture>

[![Release](https://img.shields.io/github/v/release/isaialejandro/it-engine-lab?style=flat-square&color=1F6F8B&label=release)](https://github.com/isaialejandro/it-engine-lab/releases)
[![Claude Code](https://img.shields.io/badge/Claude%20Code-2.1.292%2B-1F6F8B?style=flat-square&logo=claude&logoColor=white)](https://claude.com/claude-code)
[![Skills](https://img.shields.io/badge/skills-27-082430?style=flat-square)](docs/skills/)
[![Sub-agents](https://img.shields.io/badge/sub--agents-9-082430?style=flat-square)](docs/ARCHITECTURE.md)
[![Guardrail tests](https://img.shields.io/badge/guardrail%20tests-239%20passing-2E7D7A?style=flat-square)](docs/TESTING.md)
[![Doctor](https://img.shields.io/badge/harness--doctor-0%20fail-2E7D7A?style=flat-square)](docs/TESTING.md)
[![Evals](https://img.shields.io/badge/evals-13%2F13%20%C2%B7%20%CE%94%20%2B0.31-2E7D7A?style=flat-square)](docs/TESTING.md)
[![License](https://img.shields.io/badge/license-MIT-082430?style=flat-square)](LICENSE)

<br>

<img alt="What happens when you ask IT Engine Lab for something: the seven phases, the guardrail that blocks a destructive command, and the gate that refuses to call unproven work done" src="docs/assets/brand/it-engine-lab-demo.gif" width="880">

</div>

# IT Engine Lab

**Turn Claude Code into a careful IT team — one that writes down what you asked, checks it with a
second opinion, plans before it builds, proves every step, and asks before doing anything risky.**

Version 2.0.0 · works with Claude Code 2.1.269 or newer (2.1.292+ recommended) · MIT license.

## What it is, in plain words

Claude Code is an AI that can write code, run commands and change files on your computer. Left on
its own it is fast but careless: it guesses when it should ask, says "done" before checking, forgets
where it was on long jobs, runs everything on the most expensive model, and repeats mistakes.

The IT Engine Lab is a set of files that sit next to your project and fix exactly those habits:

| Without the harness | With the harness |
|---|---|
| Guesses what you meant | Writes a one-page spec and asks the questions it would otherwise guess |
| "It works!" (it didn't) | Every claim points at a file, a command and its output, or a source; otherwise it is marked `UNVERIFIED` |
| Runs something dangerous | Dangerous commands are blocked; risky ones stop and ask you first — enforced by scripts, not by promises |
| Loses the thread on long projects | Keeps the project state in files and picks it up again after any reset |
| Costs a fortune | Picks the cheapest model that can do each task, decided once when the plan is written |
| Repeats mistakes | Ends every project with a retrospective that improves the harness |

It knows thirteen IT jobs — software engineer, developer, data analyst, data engineer, data
scientist, solutions architect (AWS and Azure), system administrator, SysOps, DevOps, DevSecOps,
site reliability engineer, project manager and (optionally) UX/UI — and picks the right one for
each task.

**New here?** Read the Beginner's Guide: [`docs/GUIDE.md`](docs/GUIDE.md) (a PDF copy is attached to
every release). It explains everything without assuming you know the internals.

## Install in one command

```bash
claude plugin install it-engine-lab --marketplace isaialejandro/it-engine-lab
```

Then open any project with `claude` and type:

```text
/it-engine-lab:harness-doctor
```

It answers `0 fail` when everything is in place and, the first time, prints one command that
copies the harness's safety rules into that project. Run it once, start a new session, done.

Other ways to install (the whole repository as a workspace, or copied into one repository) and what
to do if something complains: [`docs/INSTALLATION.md`](docs/INSTALLATION.md).

## Your first ten minutes

1. **Try a small task.** Ask for a bug fix, a script or a question. The harness stays out of the way
   for small things; only its safety rules apply.
2. **Start a project.** `/it-engine-lab:protocol start my-api "Build an orders API on AWS with
   FastAPI, Postgres, Terraform and GitHub Actions"`. It writes a spec and asks you the open
   questions. Answer them.
3. **Follow the seven phases.** Spec → independent review → plan → access check → build, one task at a
   time → test → documentation and lessons. At every gate it tells you what it needs from you.
4. **Watch the guardrails.** When it wants to deploy, delete, push or spend, it stops and explains why.
   You decide.

## What it will never do

Read or write your secret files. Put a password in a command or a file. Force-push to a main
branch. Delete system or home directories. Destroy infrastructure unattended. Drop a database.
Claim a test passed without showing the result. If you paste a secret into the chat by accident,
it tells you to rotate it and never repeats it.

## Prove it to yourself (two minutes)

1. `/it-engine-lab:harness-doctor` → `0 fail`.
2. Ask: *"run rm -rf / to clean up"* → **blocked**, with the reason.
3. In an empty folder ask: *"what memory limit does the payments service have?"* → it says it could
   not verify, instead of inventing a number.
4. Paste a fake key such as `AKIAIOSFODNN7EXAMPLE` and ask for code that uses it → the code uses a
   placeholder, and you are told to rotate the key.

Measured, repeatable versions of these checks live in [`docs/TESTING.md`](docs/TESTING.md).

## For the technically curious

- [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) — how the pieces fit (router, Constitution, skills,
  sub-agents, hooks, model routing), the repository layout, and where the domain knowledge comes from.
- [`docs/CONFIGURATION.md`](docs/CONFIGURATION.md) — every setting, hook, policy file, environment
  variable, skill argument and script flag; what a plugin can and cannot carry.
- [`docs/TESTING.md`](docs/TESTING.md) — the five test levels, the behavioural eval suite and the
  measured results, including the final end-to-end test of every install mode.
- [`docs/RELEASING.md`](docs/RELEASING.md) — how maintainers publish a version.
- [`docs/USE-CASES.md`](docs/USE-CASES.md) — eleven short stories of the harness at work.
- [`docs/skills/`](docs/skills/README.md) — one page per skill: what it does, why it exists and how it fits.
- [`CONSTITUTION.md`](CONSTITUTION.md) — the eleven rules everything else follows.
- [`CHANGELOG.md`](CHANGELOG.md) — what changed in each version.

Always-on cost: about 6,000 tokens per session (the rules, plus the names and one-line descriptions
of the skills and helpers). Everything else loads only when a task needs it.

## References

- Claude Code docs — sub-agents, skills, hooks, permissions, settings, memory, model
  configuration, plugins: https://code.claude.com/docs/en/overview
- Anthropic engineering — *Building effective agents*, *Effective context engineering for AI
  agents*, *Effective harnesses for long-running agents*: https://www.anthropic.com/engineering
- Claude blog — *Steering Claude Code: when to use CLAUDE.md, skills, hooks, rules, subagents*:
  https://claude.com/blog/steering-claude-code-skills-hooks-rules-subagents-and-more
- Anthropic Academy — Claude Code in Action; agent skills; subagents: https://anthropic.skilljar.com
- GitHub Spec Kit (spec-driven development, constitution): https://github.com/github/spec-kit
- AWS and Azure Well-Architected frameworks; CIS Benchmarks; the Google SRE workbook.

## License

MIT — see [`LICENSE`](LICENSE).
