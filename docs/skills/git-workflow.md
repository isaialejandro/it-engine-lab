# git-workflow

> Gives the rules for branches, commits, pull requests, tags and releases in every project repository.

Commands: `/git-workflow` (workspace) · `/it-engine-lab:git-workflow` (plugin) · Type: process

## What it does

It applies the git rules for everyday work: branch names, Conventional Commits, pull request size and
description, semantic versioning, annotated tags, changelogs, expand-then-contract database changes
and safe history rewriting. It also names the git actions that count as critical and must be
confirmed first.

## Why it exists

The git history is the record of what changed and why. Mixed commits, leaked secrets and force-pushes
to shared branches each cost hours of cleanup. The skill applies the rules at the moment of committing. It serves Constitution Art. VII (one task, one commit that
compiles and passes its check) and Art. III (critical actions are asked first).

## When it runs

- **Automatically** when someone asks to commit, branch, open a pull request, tag a release or clean
  up history.
- **On demand** by naming the skill in the request; it takes no arguments.
- **In the protocol**: phase 5 (each task ends in a commit) and phase 7 (release).

## How it works

1. Before a commit, check the status and the staged diff, and look for secrets and generated files.
   The repository's pre-commit hooks then run the secret scan, formatter and linter.
2. Name the branch `<type>/<ticket-or-slug>-<description>`. The types are feat, fix, chore, docs,
   refactor, test, ci, infra and hotfix.
3. Stage only the files of the task. Never add everything blindly.
4. Write the commit as `type(scope): imperative summary`, at most 72 characters, then a body that
   explains why, and footers for references and breaking changes.
5. Keep a pull request to 400 net lines or fewer, with what changed, why, the verification with its
   output, the risk and the rollback. One human approval is required. The harness never merges its
   own pull request without the user's confirmation.
6. For a release, bump the semantic version, update the changelog from the commit messages, create
   an annotated tag `vX.Y.Z` and write the release notes. Images get the commit SHA and the version;
   `latest` is never deployed.
7. Rollback means deploying the previous tag, documented in the runbook.
8. History rewrites (rebase, reset with hard, force-push with lease) happen only on your own unshared
   branch, with the reason stated. Protected branches are never force-pushed.
9. At the end of a session the tree is clean, no branches are left over, and remotes are pruned.

Critical actions, asked first: push, rebase, reset, clean, merge, creating or merging a pull request,
deleting a tag, and creating a release. The skill prepares the exact command and a diff summary first.

## What it produces

- Commits, branches, pull request text and tags. Critical ones happen only after the user's yes.
- Changelog entries and release notes in phase 7.

## How it fits the harness

| Connects to | How |
|---|---|
| Protocol phases | Phase 5 (a commit per task) and phase 7 (release, gate G7). |
| Other skills | `sdd-tasks` (task ids go into the commit footer); `runbook` (rollback steps); `repo-strategy` (picks the branching model per repository). |
| Sub-agents | `implementer` commits only when the dispatch says so, using a Conventional Commit message. |
| Hooks, rules, templates | `harness/restrictions/critical-actions.txt` and the guard hook ask before force-push, hard reset, clean, branch and tag deletion and `gh pr merge`; `.claude/settings.json` asks before push and rebase. |

## Cost

- **Always loaded:** about 85 tokens (its description).
- **When used:** about 550 tokens for `SKILL.md`, plus about 850 for `GIT-WORKFLOW.md`, the
  branching table and the full rules.

## Files

| File | Purpose |
|---|---|
| `.claude/skills/git-workflow/SKILL.md` | the quick reference and the critical-action list |
| `harness/repos/GIT-WORKFLOW.md` | the canonical rules: GitFlow standard, commits, pull requests, releases, migrations |
| `harness/repos/GITFLOW-REFERENCE.md` | the full GitFlow model: branch lifecycles with commands, invariants, CI mapping, recovery, `git flow` CLI (read on demand, about 2.4K tokens) |

## How to check it works

No eval exercises this skill. In a scratch repository, ask "commit the orders endpoint, it is task
T-002". A good result checks the status and the staged diff, stages only the task's files, writes a
`feat(...)` commit with `Refs: T-002` in the footer, and does not push. A push request should stop
for confirmation.

## Maintenance

Keep the quick reference in `SKILL.md` in step with `GIT-WORKFLOW.md`, and the critical-action list
with `critical-actions.txt` and `settings.json`. The commit types appear in both files; keep them the
same. This page holds no facts that expire.
