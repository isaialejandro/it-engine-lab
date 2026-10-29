# <skill-name>

> One line: what this skill is, in plain words.

Commands: `/<skill-name>` (workspace) · `/it-engine-lab:<skill-name>` (plugin) · Type: role | process

## What it does

Two or three sentences a newcomer understands without knowing Claude Code internals.

## Why it exists

The problem it solves and what goes wrong without it. Name the Constitution article or harness rule it
serves when there is one.

## When it runs

- **Automatically** when the request matches its description — give two or three example requests.
- **On demand** with the command above.
- **In the protocol**: the phase(s) that load it, or "outside the protocol".

## How it works

The steps it follows, numbered, in plain words. No code.

## What it produces

Files and artifacts it writes or updates (paths), and what it prints back.

## How it fits the harness

| Connects to | How |
|---|---|
| Protocol phase(s) | |
| Other skills | |
| Sub-agents | |
| Hooks, rules, templates | |

## Cost

- **Always loaded:** about N tokens (its description; measured as characters ÷ 4).
- **When used:** about N tokens for `SKILL.md`, plus the references it reads (only the ones the task needs).

## Files

| File | Purpose |
|---|---|
| `.claude/skills/<skill-name>/SKILL.md` | the instructions Claude follows |

## How to check it works

The eval, test or command that proves it, and what a good result looks like.

## Maintenance

When to update it, what to keep in sync, and whether it holds facts that change over time
(then: `last-verified: YYYY-MM-DD` and the sources).
