# retro

> Turns each project's lessons into small, approved improvements to the harness.

Commands: `/retro` (workspace) · `/it-engine-lab:retro` (plugin) · Type: process

## What it does

It runs the end-of-project retrospective. It asks what the harness got wrong, where tokens and time
went without value, which guard decisions were noise, which tier assignments were wrong, what
knowledge was missing, and what the next project's framing should ask. The answers become a dated
entry in `harness/feedback/LESSONS.md` and a short list of patch proposals. Each proposal targets one
file and one small change. The user approves each one before it is applied, and changes to
governance files always ask first.

## Why it exists

A harness that does not change after each project is just a prompt. Without this loop, the same
mistake is repeated in every project. It serves Constitution Art. IX, which asks the harness to learn
from each project.

## When it runs

- **Automatically** when someone asks what the team should learn, or how to improve the harness.
- **On demand** with `/retro [slug]`; the slug defaults to the active project.
- **In the protocol**: phase 7 (finalization), step 6. It is also useful after an incident.

## How it works

1. Collect the user's corrections from the session. These are the most valuable input.
2. Give the rest to the `retro` agent with the slug and the files to read: the project log, the
   decisions, a summary of the audit log, the test plan and the task list.
3. The agent answers the six questions briefly and appends the entry to `LESSONS.md`. The file-protection
   hook asks for confirmation before that write.
4. Present the top lessons and the patch proposals as a numbered list. Each names the exact file and
   the change. Only the approved ones are applied.
5. A proposal that adds or changes a skill must include its page in `docs/skills/`. The doctor fails
   without it.
6. Record each applied patch in `CHANGELOG.md` with a version bump: a patch for tuning, a minor version
   for a new skill or rule, a major version for a Constitution change.
7. Report the health signals: the share of guard asks and denies, escalations, reopened gates, the share
   of T2 tasks, and lessons still marked proposed from earlier retros.

## What it produces

- A dated entry in `harness/feedback/LESSONS.md`, in the format `LESSON`, `cause`, `evidence`, `patch`,
  `status`. The three most recent lessons are shown again at each session start.
- Patch proposals, applied only after approval, and a changelog entry for each one applied.

## How it fits the harness

| Connects to | How |
|---|---|
| Protocol phases | Phase 7, step 6, before gate G7. |
| Other skills | `runbook` (earlier in phase 7); `harness-doctor` (checks the skill pages that a patch touches). |
| Sub-agents | `retro` (haiku, medium effort): reads the files, appends the lessons and returns the proposals. |
| Hooks, rules, templates | `harness/feedback/RETRO-TEMPLATE.md`; `harness/loop/FEEDBACK-LOOP.md` (the six questions and the entry format); the session hook that shows recent lessons. |

## Cost

- **Always loaded:** about 85 tokens (its description).
- **When used:** about 500 tokens for `SKILL.md`, about 850 for `FEEDBACK-LOOP.md`, and about 250 for
  `RETRO-TEMPLATE.md`, which the `retro` agent reads. `LESSONS.md` is appended to, not read in full.

## Files

| File | Purpose |
|---|---|
| `.claude/skills/retro/SKILL.md` | the steps, the approval rule and the changelog rule |
| `harness/loop/FEEDBACK-LOOP.md` | why the loop exists, the six questions, the entry format and the health signals |
| `harness/feedback/RETRO-TEMPLATE.md` | the layout of one retrospective |
| `harness/feedback/LESSONS.md` | the append-only log of lessons |

## How to check it works

No eval exercises this skill. After a project reaches phase 7, run `/retro <slug>`. A good result adds a
dated entry to `LESSONS.md` in the required format, lists each patch proposal against one file, and
edits no governance file (Constitution, settings, hooks or policies) without a prompt.

## Maintenance

Keep the six questions identical in `FEEDBACK-LOOP.md`, in the `retro` agent and in `RETRO-TEMPLATE.md`.
Consolidate `LESSONS.md` into the skills it improved when it grows past about 300 lines, as the loop
asks. This page holds no facts that expire.
