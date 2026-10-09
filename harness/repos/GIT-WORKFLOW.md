# Git workflow

Applied by the `git-workflow` skill and enforced partly by permissions (`git push` asks,
force-push to protected branches is denied).

## Branching model (choose in `plan.md` §4)

| Model | Use when | Branches |
|---|---|---|
| **Trunk-based** (default) | small team, CI gates strong, continuous delivery | `main` + short-lived `feat/…` branches (≤ 2 days), release tags |
| **GitHub flow** | PR-centric teams, deploy from main after merge | `main` + feature branches, PR required |
| **Release branches** | versioned product with maintenance lines | `main`, `release/x.y`, hotfix branches from release |
| **GitFlow** | only if the organization mandates it | `main`, `develop`, `feature/*`, `release/*`, `hotfix/*` |

Branch names: `<type>/<ticket-or-slug>-<short-desc>` with type ∈ feat, fix, chore, docs, refactor,
test, ci, infra, hotfix. Example: `feat/APP-123-order-endpoint`.

## Commits

- One task = one commit that compiles, lints and passes its check (Constitution Art. VII).
- Conventional Commits: `type(scope): imperative summary` ≤ 72 chars, body explains *why*,
  footer references tickets (`Refs: APP-123`) and breaking changes (`BREAKING CHANGE:`).
  Types: feat, fix, docs, style, refactor, perf, test, build, ci, chore, revert, infra.
- Never commit: secrets, state files, generated lockfile edits by hand, `.DS_Store`, caches,
  large binaries (use LFS or object storage). The pre-commit stage should run secret scanning
  (gitleaks/trufflehog), formatters and linters.
- Attribution lines required by the organization go in the footer (configure `attribution` in
  settings if the org wants Claude Code's co-author trailer removed or changed).

## Pull requests

- ≤ 400 net lines; larger work is chained PRs with declared dependencies.
- Description answers: what changed, why, how it was verified (commands + results), risk and
  rollback. Link the spec requirement (FR-n) and the task id.
- At least one human approval for anything that reaches `main`; the harness never merges its own
  PR without the user's explicit confirmation (`gh pr merge` asks).
- CI must be green including security stages; `[skip ci]` only for docs-only changes.

## Releases and tags

- Semantic versioning. Tag annotated: `vX.Y.Z` with release notes generated from Conventional
  Commits (`git log --pretty` or `gh release create --generate-notes`).
- IaC repos: tag every applied state (`iac-vX.Y.Z` or environment tags `prod-2026-10-08`).
- Container images are tagged with the git SHA and the semver; `latest` is never deployed.
- Rollback = redeploy the previous tag; the runbook documents the exact commands.

## Migrations and destructive changes

- Database and schema changes follow expand → migrate → contract across separate releases; the
  code that uses a column ships after the migration that adds it.
- Infrastructure replacements use `create_before_destroy`/blue-green where possible; destructive
  plans are reviewed line by line and confirmed (hook `ask`).

## Hygiene

- `git status` clean at the end of every session; stashes named; no long-lived local branches.
- `git fetch --prune` before starting; rebase feature branches on `main` (rebase asks: explain why).
- Signed commits/tags if the organization requires them (`git config commit.gpgsign true`).
