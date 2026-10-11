# Releasing (maintainers)

Users install from the repository's **default branch** (`claude plugin marketplace add
isaialejandro/IT-Harness-Doctor`) or from a tag (`…#v1.2.0`). A release is therefore a merge to the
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

One-time step for the 1.2.0 release only: the rendered PDF guide was tracked until 1.1.0 and is now a
gitignored build output. `.gitignore` does not untrack a file, so remove it from the index once (the
file stays on disk):

```bash
git rm --cached docs/IT-Harness-Definitive-Guide.pdf     # expect: rm 'docs/IT-Harness-Definitive-Guide.pdf'
git status --short docs/                                 # expect: D  docs/IT-Harness-Definitive-Guide.pdf
```

## Checklist

1. **Version** — bump `version` in `.claude-plugin/plugin.json` (users are pinned to it) and
   `.claude-plugin/marketplace.json`; add the `CHANGELOG.md` entry; `README.md` "Version" line.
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
   --max-cost-usd 6`; no case below 0.8 and no negative `Δ`. Paste the summary table into the PR.
   Update the baseline table in `docs/TESTING.md` when numbers move.
4. **Docs** — `README.md`, `docs/INSTALLATION.md` and `docs/GUIDE.md` mention the current version and
   counts (skills, hooks, tests); `git grep -n "1\.2\.0"` shows every place to bump.
5. **Merge, tag, release** (the PDF guide is a build output, gitignored — it ships as a release asset):
   ```bash
   git switch main && git merge --ff-only develop     # or merge the release PR
   git tag -a v1.2.0 -m "IT Harness 1.2.0"
   git push origin main v1.2.0
   bash docs/build-guide.sh                           # pandoc + xelatex → docs/IT-Harness-Definitive-Guide.pdf
   gh release create v1.2.0 docs/IT-Harness-Definitive-Guide.pdf --title "IT Harness 1.2.0" \
     --notes "See CHANGELOG.md"                        # or paste the CHANGELOG entry
   ```
6. **Smoke-test the published install** from a clean shell (not inside the repo):
   ```bash
   claude plugin install it-harness --marketplace isaialejandro/IT-Harness-Doctor
   claude plugin details it-harness          # version matches; 26 skills; 6 hook events
   ```
   then `/it-harness:harness-doctor` in any folder → `0 fail`.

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
