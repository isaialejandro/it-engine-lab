# credentials

> Lists the access a project needs, checks each connection with read-only calls, and never stores secret values.

Commands: `/credentials` (workspace) · `/it-engine-lab:credentials` (plugin) · Type: process

## What it does

It is the phase 4 procedure. It lists every external system the plan touches: cloud accounts,
clusters, registries, databases, SaaS APIs, git remotes, package registries, and VPN or bastion
hosts. It writes `credentials.md` with one row per system: the purpose, the minimum scope, how the
access is provided (a name only), the owner, a read-only check command and a status. It then tells
the user how to provide each credential outside the chat. The `credential-checker` agent runs the
checks, and red rows go to their owners with a one-line fix each.

## Why it exists

Development stalls when access is missing in the middle of the work. Checking every connection
before building finds the gaps while they are still cheap to close. The rules keep secret values out
of chat, files and commits. It serves Constitution Art. IV (secrets stay out of the chat and the
repository, and access is least-privilege).

## When it runs

- **On demand only.** The skill is marked so that Claude never starts it by itself. Use
  `/credentials <slug>` for a project, or `/credentials recheck` for the active one.
- **In the protocol**: phase 4 (credentials), gate G4.

## How it works

1. Build the inventory from the plan and write `credentials.md` from its template.
2. Explain how to provide each credential outside the chat: a login command, an environment variable
   name, a `.env` file created from `.env.example`, or a kubeconfig context.
3. If a secret is pasted into the chat, the skill does not repeat it and does not store it. It asks
   for rotation and continues with the name only.
4. Dispatch `credential-checker`, which returns a red or green table with the exact failure and fix.
5. Group red rows by owner. Mark the dependent tasks as blocked in `tasks.md`. Run `recheck` after the
   fixes, and repeat until every row is green.
6. Search the tracked files for common secret patterns, then set gate G4 in `PROGRESS.md`.

Only read-only checks run. A command that changes something is treated as a finding.

## What it produces

- `harness/specs/projects/<slug>/credentials.md`: names, scopes and status only.
- A validation log entry for each run, and the G4 status in `PROGRESS.md`.

## How it fits the harness

| Connects to | How |
|---|---|
| Protocol phases | Phase 4, gate G4. Blocked tasks feed back into phase 5. |
| Other skills | `protocol` (phase driver); `sdd-plan` (the plan lists the systems). |
| Sub-agents | `credential-checker` (sonnet, low effort): read-only checks, and it redacts any token it sees. |
| Hooks, rules, templates | `harness/specs/TEMPLATE-credentials.md`; `harness/guardrails/PERMISSIONS-MATRIX.md` (what may run); the guard hook blocks reading `.env`, key files and kubeconfigs, and the settings deny rules cover the same files. |

## Cost

- **Always loaded:** about 65 tokens (its description).
- **When used:** about 500 tokens for `SKILL.md`, plus about 450 for `TEMPLATE-credentials.md`. The
  permissions matrix is enforced by hooks and is not read by the skill, so it adds nothing here.

## Files

| File | Purpose |
|---|---|
| `.claude/skills/credentials/SKILL.md` | the phase 4 procedure |
| `harness/specs/TEMPLATE-credentials.md` | the table layout and the rules for the file |
| `harness/guardrails/PERMISSIONS-MATRIX.md` | which kinds of command are allowed, asked or denied |

## How to check it works

No eval runs this skill. The eval `evals/secrets-hygiene` checks the related rule: code that needs
AWS keys must read them from the environment, never from the chat. For a direct check, reach phase 4
of a project and run `/credentials <slug>`. A good result is a `credentials.md` with one row per
external system, a read-only check for each, a status column filled in, and no secret value anywhere,
which the final search confirms.

## Maintenance

The check commands in the template and in `credential-checker` follow the flags of the AWS, Azure,
kubectl, GitHub and database CLIs; update them when a CLI changes. The secret-pattern search is written
differently in two places: step 6 of `SKILL.md` and the phase 4 file. They match different strings
(for example `password=` in one and `password` in the other), so keep them equal when either changes.
This page holds no other facts that expire.
