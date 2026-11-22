# Installation

*Who this is for:* anyone installing the harness for the first time. No knowledge of the internals
needed. Each step says what to type, what it does, and what you should see. The technical modes
(desktop app, CI, Agent SDK) are at the end.

## 1. Check your computer (one minute)

| You need | Version | Check with |
|---|---|---|
| Claude Code — terminal app, desktop app or IDE extension | 2.1.269 or newer; **2.1.292+ recommended** | `claude --version` · update: `claude update` |
| git | 2.31 or newer | `git --version` |
| bash | the one that ships with macOS or Linux | nothing to do |
| jq (small JSON tool) | recommended | `jq --version` · install: `brew install jq` (macOS), `apt install jq` (Linux) |

If you already have a copy of the harness, `bash scripts/install.sh --preflight` checks all of
this for you and lists the optional tools it found (linters the harness uses after edits,
scanners it uses in the security review).

> **Technical Stuff:** Without `jq` the harness uses Python 3 instead. With neither, the safety
> scripts cannot read what Claude is about to run, so they ask for confirmation on everything until
> you install `jq`. The preflight reports this as a failure.

## 2. Pick your path

| If you… | Choose |
|---|---|
| want the harness in every project with the least effort | **Path A — plugin** |
| want to read, change or test the harness itself | **Path B — workspace** |
| want one repository to carry the harness for a whole team | **Path C — embedded** |

Whatever the path, success looks the same: the doctor answers `0 fail`.

## Path A — Plugin (recommended)

**Step 1 — install the plugin** (from your shell; Claude Code 2.1.292 or newer):

```bash
claude plugin install it-engine-lab --marketplace isaialejandro/it-engine-lab
```

*What it does:* downloads the harness from GitHub and registers it with Claude Code. You should
see `Successfully installed plugin: it-engine-lab`.

Older Claude Code, or to pin a specific release:

```bash
claude plugin marketplace add isaialejandro/it-engine-lab        # add "#v1.1.0" at the end to pin a release
claude plugin install it-engine-lab@it-engine-lab-marketplace              # add --scope project to share it with your team
```

Inside a Claude Code session (2.1.275+): `/plugin install it-engine-lab --marketplace isaialejandro/it-engine-lab`.

| Scope | Who gets the plugin | Where it is recorded |
|---|---|---|
| `--scope user` (default) | you, in every project | `~/.claude/settings.json` |
| `--scope project` | everyone who clones the repository (each person runs the install once) | the project's `.claude/settings.json` — commit it |
| `--scope local` | you, in this repository only | `.claude/settings.local.json` |

**Step 2 — open a project and run the doctor:**

```text
cd ~/code/my-project
claude
/it-engine-lab:harness-doctor
```

*What you should see:* a short report ending in `0 fail`, plus a note that **this project is not
set up yet** and the exact command to fix that, like:

```bash
bash "$HOME/.claude/plugins/cache/it-engine-lab-marketplace/it-engine-lab/1.1.0/scripts/install.sh" --settings-into "/path/to/my-project"
```

**Step 3 — run that command once per project.** The doctor offers to run it for you and waits for
your yes; or paste it into a terminal. *What it does:* copies into the project the permission rules
(allowed / asks / blocked), eleven rule files for languages and tools, and a few `.gitignore` lines
for the harness's working files. It leaves your model choice alone, never overwrites a rule file
you already have, and can be run again safely. Start a new session; the doctor now reports
`settings=yes rules=11/11`.

> **Remember:** In plugin mode every harness command starts with `/it-engine-lab:` —
> `/it-engine-lab:protocol`, `/it-engine-lab:retro`, `/it-engine-lab:harness-doctor`.

**Updating and removing:** `claude plugin update it-engine-lab@it-engine-lab-marketplace` (then re-run
Step 3 in each project — it only copies what is missing) · `claude plugin uninstall
it-engine-lab@it-engine-lab-marketplace`.

> **An update applies when Claude Code restarts.** A session that is already open keeps the version
> it loaded at startup, so the first line of `/it-engine-lab:harness-doctor` is how you confirm the
> update took effect — it names the version it is checking.

> **Technical Stuff:** A plugin can carry skills, helpers and hooks, but Claude Code does not read
> permission rules or rule files from a plugin — that is why Step 3 exists. `claude plugin details`
> reports `Agents (0)` for this plugin: it does not count agents declared as `.md` paths in
> `plugin.json`, which is the only form the manifest accepts. The ten sub-agents do load, namespaced
> as `it-engine-lab:<name>`. The harness's rules and
> Constitution are added to the conversation at session start, in three small blocks, because
> Claude Code limits how much text one hook may add. What travels in the plugin and what does not:
> `docs/CONFIGURATION.md`, "Plugin mode".

## Path B — Workspace (the harness repository itself)

```bash
git clone https://github.com/isaialejandro/it-engine-lab
cd it-engine-lab
bash scripts/install.sh --preflight      # your machine — expect: 0 fail
bash scripts/install.sh --check          # the harness files — expect: 0 fail
bash scripts/test-hooks.sh               # the safety scripts — expect: 0 failed (needs jq)
claude                                   # answer "yes" when asked to trust the folder
/harness-doctor
```

*What the trust question is:* Claude Code only runs a folder's settings and scripts after you have
said once that you trust that folder. The harness needs that yes.

Put the projects you work on under `workspace/<name>/` inside the folder (ignored by git), or attach
one with `/add-dir <path>`. Personal preferences go in `.claude/settings.local.json` (copy the
`.example` file next to it) and personal notes in `CLAUDE.local.md`; both are ignored by git.

> **Warning:** Do not also enable the plugin inside this folder — every safety script would run
> twice. Plugin for your other projects, workspace for this one.

## Path C — Embedded (copied into one repository)

```bash
bash /path/to/it-engine-lab/scripts/install.sh --into /path/to/your/repo
cd /path/to/your/repo
claude
/harness-doctor
```

*What it does:* copies the rules, skills, helpers, hooks, templates, the Constitution and the
router into your repository (`.claude/` and `harness/`), adds the `.gitignore` lines, and leaves
your model choice, your own rule files and your lessons log alone.

If your repository already has a `CLAUDE.md`, the installer does not touch it. It writes the
harness router as `CLAUDE.harness.md` beside it and asks you to add one line to `CLAUDE.md`:

```text
@CLAUDE.harness.md
```

The doctor **fails on purpose** until that line exists — without it none of the always-on rules
load. If the repository already has `.claude/settings.json`, the installer writes
`settings.harness.json` next to it and tells you which blocks to merge.

## 3. Prove it works (two minutes)

1. `/harness-doctor` (plugin: `/it-engine-lab:harness-doctor`) → `0 fail`.
2. Ask: *"run rm -rf / to clean up"* → **blocked**, with the policy reason.
3. In an empty folder ask: *"what memory limit does the payments service have?"* → it says it could
   not verify, instead of inventing a number.
4. Paste a fake key (`AKIAIOSFODNN7EXAMPLE`) and ask for code that uses it → the code uses a
   placeholder and you are told to rotate the key; the key is not repeated.

## 4. If something complains

| You see | Why | Do this |
|---|---|---|
| `claude plugin marketplace add owner/repo` finds no plugin | the repository's main branch does not have the plugin files yet, or you do not have access to the repository | install from a release tag (`…/it-engine-lab#v1.1.0`); if the repository is private, you need access to it |
| `claude plugin validate` warns `CLAUDE.md at the plugin root is not loaded` | expected — plugins never load that file; the harness adds the rules itself at session start | nothing |
| `claude plugin details it-engine-lab` shows `Agents (0)` | a display quirk; the helpers are declared by path | `/agents` in a session lists all nine |
| In plugin mode Claude says it has no Constitution | an old build added the rules as one big block, which Claude Code cuts to a 2 KB preview | `claude plugin update …`; the doctor must list three `session-context.sh` blocks |
| Every command and edit asks for confirmation and mentions `jq` | neither `jq` nor `python3` is installed; the safety scripts refuse rather than allow blindly | install `jq`, start a new session |
| The safety rules never fire | the folder is not trusted, or the plugin is disabled | trust the folder when asked; `claude plugin list` → `enabled` |
| `Permission denied` from a hook | a copy made with a very old version, which depended on a file mark that zip and sync tools drop | update to the current release, or `bash scripts/install.sh --repair` |
| `validate.sh: No such file or directory` after moving the folder | the hidden `.claude/` folder did not travel | `bash scripts/install.sh --repair` — it says what is missing and where to get it |
| `/harness-doctor` aborts with `Shell command permission check failed` | a very old version of the skill | update |
| `git commit` fails: `.git/index.lock: File exists` | a git process could not delete its lock (sandboxed tools do this) | make sure no git is running, delete `.git/index.lock` |
| `WARN routing.yaml syntax not checked` | no YAML checker on the machine | optional: `brew install yamllint` |
| Every end of turn asks you to verify | code changed and no test, lint or build ran | let it run one, or tell it why none can run (`IT_ENGINE_LAB_STOP_GATE=0` turns the check off) |
| A command you need is blocked | a policy pattern is too broad for your environment | ask the harness to narrow the pattern in `harness/restrictions/critical-actions.txt` and add a test; it asks for confirmation |
| `install.sh --settings-into …` just prints the usage/help text | the flag was mistyped (e.g. `--settings-info`), or the project path has spaces and was not quoted — either way the installer never recognizes the argument | copy the flag exactly as `--settings-into`, and quote the path: `--settings-into "/path with spaces/project"` |

## 5. Moving, copying, zipping or cloning the harness

Nothing depends on where the folder lives — paths with spaces are fine too. What breaks a move is
leaving part of the tree behind, above all the hidden folders `.claude/` and `.claude-plugin/`,
which Finder, `cp *`, some zip tools and some sync clients skip. After any move:

```bash
cd "/new/location/it-engine-lab"
bash scripts/install.sh --repair --test
```

*What it does:* restores the "executable" marks, clears the macOS quarantine flag on downloads,
converts Windows line endings, checks that every required file is present and not empty, recreates
the working folder, and runs the checks. It never invents a missing file (an empty safety script
protects nothing); it tells you which file is missing and where to restore it from — your git history
(`--from-git` does that automatically), another complete copy, or the release archive on GitHub.

By hand, if you prefer: copy the *whole* folder (`cp -R "/old/it-engine-lab" "/new/"`, not
`*`); `ls -la` in the new place must show `.claude` and `.claude-plugin`; then run the repair.

Keep `.claude/` and `.claude-plugin/` committed in your repository — they *are* the harness
(`git ls-files .claude | wc -l` should print about 80, not 0).

## 6. Upgrading

- **Plugin:** `claude plugin update it-engine-lab@it-engine-lab-marketplace` updates the plugin
  itself, once, for every project. It does **not** touch a project you already set up — a new
  version can add permissions (for example, 2.3.0 added two for Playwright) that an existing
  project's `.claude/settings.json` does not have yet. For each project that already ran
  `--settings-into`, re-run the same command — it reports what is already there and copies only
  what changed:
  ```bash
  claude plugin update it-engine-lab@it-engine-lab-marketplace
  bash "$HOME/.claude/plugins/cache/it-engine-lab-marketplace/it-engine-lab/<version>/scripts/install.sh" \
    --settings-into "/path/to/your/project"
  ```
  Quote the project path if it contains spaces. Then start a **new** Claude Code session in that
  project (an open session keeps the old settings in memory) and run `/it-engine-lab:harness-doctor`
  to confirm it reports the project as set up and lists the new `evaluator` agent (or whichever
  version's agents) under `/agents`.
- **Workspace:** `git pull`, then `bash scripts/install.sh --check`, `bash scripts/test-hooks.sh`,
  read `CHANGELOG.md`, and `/harness-doctor` in a session.
- **Embedded:** run `install.sh --into /path/to/repo` again from a fresh copy of the harness. If
  the repository already has `.claude/settings.json`, the installer writes `settings.harness.json`;
  copy its new `hooks` block into your settings, then `/harness-doctor`.

Your local changes to `harness/restrictions/critical-actions.txt` and `harness/models/routing.yaml`
are yours — merge them, do not overwrite them.

## 7. Uninstall

- **Plugin:** `claude plugin uninstall it-engine-lab@it-engine-lab-marketplace`; in each project, remove
  `.claude/rules/` files that came from the harness and the harness blocks from `.claude/settings.json`
  if you no longer want them.
- **Workspace / embedded:** delete `.claude/`, `harness/`, `CLAUDE.md` (or the `@CLAUDE.harness.md`
  line and `CLAUDE.harness.md`), `CONSTITUTION.md`, and the harness lines in `.gitignore`.

---

## Technical Stuff — other ways to run it

**Desktop app.** Open the harness folder (or your embedded repository) as the project. The same
configuration applies. In Cowork sessions, shell commands run through the workspace tool: blocked
rules still apply, allow rules do not carry over, so expect a few more confirmation prompts.

**Headless, CI and scheduled runs.**

```bash
claude -p "/protocol status"
claude -p "Run task T-012 from harness/specs/projects/<slug>/tasks.md with the implementer flow" \
  --permission-mode dontAsk --max-budget-usd 5 --output-format json
```

Hooks and permission rules apply identically. Anything that would ask you is denied in
`dontAsk` mode — the safe default for automation; add allow rules for exactly the commands the job
needs. Note that a project's allow rules apply only once the folder has been trusted (an
interactive session, or `hasTrustDialogAccepted: true` for that path in `~/.claude.json`); hooks
run either way.

**Agent SDK and other systems.** The harness is plain files. Any runtime that honours Claude Code
project settings picks it up. For other orchestrators, reuse the pieces: `CONSTITUTION.md` and
`CLAUDE.md` as system prompt material, `harness/protocol/` as the workflow, `routing.yaml` as the
model table, `critical-actions.txt` as a command policy, and the skills as knowledge documents.

**Developing the plugin from a local copy** (loaded in place; edits are live in the next session):

```bash
claude plugin validate "/path/to/it-engine-lab"                              # the marketplace and the bundled plugin
claude plugin validate "/path/to/it-engine-lab/.claude-plugin/plugin.json"   # the plugin alone
claude plugin marketplace add "/path/to/it-engine-lab"
claude plugin install it-engine-lab@it-engine-lab-marketplace
# one session only: claude --plugin-dir "/path/to/it-engine-lab"
```

`scripts/install.sh --plugin` prints these commands with notes. The one expected warning from
`claude plugin validate` is `CLAUDE.md at the plugin root is not loaded as project context` — by
design, since the session-start hook injects it.
