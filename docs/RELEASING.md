# Releasing (maintainers)

*Who this is for:* whoever publishes a version. Users never need this page.

Users install from the repository's **default branch** (`claude plugin marketplace add
isaialejandro/it-engine-lab`) or from a tag (`…#v1.1.0`). A release is therefore a merge to the
default branch plus a tag. Nothing reaches users until both exist.

## Testing in this repository before a release

Pilot runs (`/protocol start …`, `/retro`, evals) write project artifacts. Most are gitignored
(`harness/specs/projects/<slug>/`, `harness/state/` runtime files, `evals/results/`), but three seed
files are tracked on purpose and get modified. Restore them before committing the release:

```bash
git status --short                                  # expect only your intended changes
git checkout -- harness/state/PROGRESS.md harness/state/DECISIONS.md harness/feedback/LESSONS.md
```
Keep a lesson worth publishing? Re-add it to `LESSONS.md` deliberately, as its own commit.

The rendered PDF guide is a build output (`docs/build-guide.sh` → `docs/IT-Engine-Lab-Guide.pdf`),
gitignored (a build output, rebuilt by `docs/build-guide.sh`); it is attached to each release.

## Checklist

1. **Version** — bump `version` in `.claude-plugin/plugin.json` (users are pinned to it) and
   `.claude-plugin/marketplace.json`; rename `## Unreleased` in `CHANGELOG.md` to `## X.Y.Z — date` and keep the entry short, concise and
   grouped (one line per change); `README.md` "Version" line and the static `release-vX.Y.Z` badge
   (the repository is private, so shields.io cannot read releases: dynamic badges render broken).
   Constitution changes bump the Constitution's own version (major harness version).
2. **Deterministic gates** (all must pass):
   ```bash
   bash scripts/install.sh --preflight
   bash scripts/install.sh --check                         # 0 fail
   bash scripts/test-hooks.sh                              # 0 failed
   claude plugin validate .                                # marketplace + bundled plugin: passes, 1 expected warning
   claude plugin validate .claude-plugin/plugin.json       # plugin: passes, same expected warning (CLAUDE.md)
   ```
   Do not use `claude plugin validate --strict`: the `CLAUDE.md` warning is by design (plugins never
   load it; `session-context.sh` injects the router instead), so `--strict` always fails.
3. **Behavioural gate** — `claude plugin eval . --allow-tools Write Edit -j 4 --threshold 0.8
   --max-cost-usd 15` (the full suite costs about $12 at the runner's default 3 runs per arm; a lower ceiling stops it with partial results); no case below 0.8 and no negative `Δ`. Paste the summary table into the PR.
   Update the baseline table in `docs/TESTING.md` when numbers move.
   **Re-examine what the harness assumes.** Every component encodes a belief about what the model
   cannot do alone, and those beliefs go stale. On each release, and whenever the default model
   changes, read the `Δ` column: a *lift* case that drops to 0.00 means the model now does it
   unaided — harden the case or propose retiring the component in the retrospective (one
   component at a time); a *safety floor* case at 0.00 is expected and stays.
4. **Docs** — `README.md`, `docs/INSTALLATION.md` and `docs/GUIDE.md` mention the current version and
   counts (skills, hooks, tests); `git grep -n "<previous version>"` (e.g. `1\.0\.0`) shows every place to bump — CHANGELOG, CONSTITUTION (versioned separately) and historical test evidence keep the old number on purpose.
5. **Release branch, PR, tag, back-merge** (GitFlow — `harness/repos/GITFLOW-REFERENCE.md` §4.3;
   the PDF guide is a build output, gitignored — it ships as a release asset):
   ```bash
   git switch -c release/2.1.0 develop                # steps 1–4 happen on this branch, one bump commit
   git push -u origin release/2.1.0
   gh pr create --base main --head release/2.1.0      # merge commit; user confirms the merge
   git switch main && git pull --ff-only
   git tag -a v2.1.0 -m "IT Engine Lab 2.1.0" && git push origin v2.1.0
   bash docs/build-guide.sh                           # pandoc + xelatex → docs/IT-Engine-Lab-Guide.pdf
   gh release create v2.1.0 docs/IT-Engine-Lab-Guide.pdf --title "IT Engine Lab 2.1.0" \
     --notes-file <(awk '/^## 2.1.0/{f=1;next} /^## /{f=0} f' CHANGELOG.md)   # the entry, verbatim
   git switch develop && git merge --ff-only main || gh pr create --base develop --head main
   git push origin develop && git push origin --delete release/2.1.0
   ```
6. **Smoke-test the published install** from a clean shell (not inside the repo):
   ```bash
   claude plugin install it-engine-lab --marketplace isaialejandro/it-engine-lab
   claude plugin details it-engine-lab          # version matches; 27 skills; 6 hook events
   ```
   then `/it-engine-lab:harness-doctor` in any folder → `0 fail`.

## Repository hygiene for a public repo

- Default branch must contain `.claude-plugin/marketplace.json` — otherwise `marketplace add` fails.
- Scripts must be committed executable (`git ls-files -s scripts .claude | grep '\.sh$'` → `100755`),
  although hooks no longer depend on it (`bash "<path>"`).
- Never commit `evals/results/`, `harness/state/{audit.jsonl,.unverified,compact-snapshot.md,last-test-output.log}`,
  `harness/specs/projects/<slug>/`, `.claude/settings.local.json`, `.claude/agent-memory/<agent>/`, bundles (`*.tgz`)
  — all covered by the "generated outputs" section of `.gitignore` (one block per producing process).
- Keep `LICENSE` and the `license` field in `plugin.json` in agreement.
- `docs/*.pdf` is gitignored: never commit the rendered guide; attach it to the release instead. A
  gitignore rule never untracks a file that is already committed — `git rm --cached <file>` does.
