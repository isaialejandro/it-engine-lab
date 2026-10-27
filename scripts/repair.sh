#!/usr/bin/env bash
# IT Harness — repair after moving, copying, cloning or unzipping the harness.
#
#   bash scripts/repair.sh [harness-root] [--from-git] [--test]
#   bash scripts/install.sh --repair [--from-git] [--test]        (same thing)
#
# What it does (all safe, idempotent, path-independent), in this order so that ONE run fixes
# everything that can be fixed and only the manual restores remain:
#   1. Restores executable bits on hooks and scripts, strips the macOS quarantine attribute
#      (zip downloads), converts CRLF line endings that break shebangs.
#   2. Verifies the inventory (scripts/inventory.txt, or the copy inside the harness-doctor skill in
#      embedded mode): every file must exist and be non-empty; "[ws]" entries apply outside embedded mode.
#   3. If files are missing or empty it does NOT fabricate them (an empty hook is a hook that
#      protects nothing). It restores them from git when --from-git is given and the file is
#      tracked; otherwise it prints exactly how to restore them and exits 2.
#   4. Recreates runtime state files (harness/state/) when absent — these are regenerated, not content.
#   5. Runs the validator; with --test also the hook test suite.
#
# Portable: bash 3.2 (macOS) and bash 4/5 (Linux). Needs git only for --from-git.
set -u

ROOT=""; FROM_GIT=0; RUN_TESTS=0
for arg in "$@"; do
  case "$arg" in
    --from-git) FROM_GIT=1 ;;
    --test)     RUN_TESTS=1 ;;
    -h|--help)  sed -n '2,18p' "$0"; exit 0 ;;
    -*)         echo "unknown option: $arg"; sed -n '3,4p' "$0"; exit 1 ;;
    *)          ROOT="$arg" ;;
  esac
done
[ -n "$ROOT" ] || ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" 2>/dev/null || { echo "FAIL cannot cd to $ROOT"; exit 1; }
ROOT="$(pwd)"

say()  { printf '%s\n' "$*"; }
ok()   { say "PASS $*"; }
warn() { say "WARN $*"; }
bad()  { say "FAIL $*"; }
have() { command -v "$1" >/dev/null 2>&1; }

say "== IT Harness repair @ $ROOT =="

# ---------------------------------------------------------------- 0. is this a harness root?
for f in CLAUDE.md CONSTITUTION.md; do
  if [ ! -s "$f" ]; then
    bad "$f not found: $ROOT is not a harness root."
    say "     Run this from the folder that contains CLAUDE.md and CONSTITUTION.md, or pass the path as the first argument."
    exit 1
  fi
done
MODE="$(head -1 harness/.install-mode 2>/dev/null || true)"; [ -n "$MODE" ] || MODE=workspace
INV=scripts/inventory.txt; [ -s "$INV" ] || INV=.claude/skills/harness-doctor/scripts/inventory.txt
if [ ! -s "$INV" ]; then
  bad "no inventory file (scripts/inventory.txt or .claude/skills/harness-doctor/scripts/inventory.txt): the harness tree is incomplete"
  [ -d .claude ] || say "     .claude/ is missing entirely — the hidden directories did not travel with the folder."
  say "     Restore from a complete copy: git checkout HEAD -- .claude .claude-plugin scripts/inventory.txt   |   or the release archive from github.com/isaialejandro/IT-Harness-Doctor/releases"
  exit 2
fi
say "mode: $MODE · inventory: $INV"

# ---------------------------------------------------------------- 1. executable bits (safe fixes first)
chmod +x .claude/hooks/*.sh scripts/*.sh 2>/dev/null || true
chmod +x .claude/skills/*/scripts/*.sh 2>/dev/null || true
[ -f docs/build-guide.sh ] && chmod +x docs/build-guide.sh 2>/dev/null
nx=0; for h in .claude/hooks/*.sh .claude/skills/harness-doctor/scripts/validate.sh scripts/*.sh; do [ -e "$h" ] || continue; [ -x "$h" ] || nx=$((nx+1)); done
[ "$nx" -eq 0 ] && ok "executable bits set on hooks and scripts" || bad "$nx scripts still not executable (read-only file system?)"

# ---------------------------------------------------------------- 2. macOS quarantine (zip downloads)
if have xattr; then
  xattr -dr com.apple.quarantine .claude .claude-plugin scripts harness 2>/dev/null || true
  ok "macOS quarantine attribute cleared (if any)"
fi

# ---------------------------------------------------------------- 3. CRLF line endings (Windows checkouts)
crlf=0
for s in .claude/hooks/*.sh scripts/*.sh .claude/skills/*/scripts/*.sh; do
  [ -f "$s" ] || continue
  if grep -q $'\r' "$s" 2>/dev/null; then
    tr -d '\r' < "$s" > "$s.lf" && cat "$s.lf" > "$s" && rm -f "$s.lf" 2>/dev/null
    crlf=$((crlf+1))
  fi
done
[ "$crlf" -eq 0 ] && ok "line endings are LF" || warn "$crlf scripts converted from CRLF to LF"

# ---------------------------------------------------------------- 4. inventory
MISSING=""; EMPTY=""; TOTAL=0
while IFS= read -r line || [ -n "$line" ]; do
  case "$line" in ''|'#'*) continue ;; esac
  case "$line" in '[ws] '*) [ "$MODE" = embedded ] && continue; line="${line#\[ws\] }" ;; esac
  TOTAL=$((TOTAL+1))
  if [ ! -e "$line" ]; then MISSING="$MISSING $line"
  elif [ ! -s "$line" ]; then EMPTY="$EMPTY $line"
  fi
done < "$INV"

n_missing=$(set -- $MISSING; echo $#); n_empty=$(set -- $EMPTY; echo $#)
if [ "$n_missing" -eq 0 ] && [ "$n_empty" -eq 0 ]; then
  ok "inventory: $TOTAL/$TOTAL required files present and non-empty"
else
  bad "inventory: $n_missing missing, $n_empty empty (of $TOTAL)"
  for p in $MISSING; do say "     missing: $p"; done
  for p in $EMPTY;   do say "     empty:   $p"; done

  RESTORED=0; LEFT=""
  if [ "$FROM_GIT" -eq 1 ]; then
    if have git && git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
      for p in $MISSING $EMPTY; do
        if git ls-files --error-unmatch -- "$p" >/dev/null 2>&1; then
          if git checkout -- "$p" 2>/dev/null && [ -s "$p" ]; then
            say "     restored from git: $p"; RESTORED=$((RESTORED+1))
          else LEFT="$LEFT $p"; fi
        else LEFT="$LEFT $p"; fi
      done
    else
      warn "--from-git given but $ROOT is not a git work tree (or git is missing)"; LEFT="$MISSING $EMPTY"
    fi
  else
    LEFT="$MISSING $EMPTY"
  fi

  if [ -n "$(echo $LEFT)" ]; then
    say ""
    say "These files cannot be regenerated here — restore them from a complete copy of the harness:"
    say "  a) tracked in git:        git checkout HEAD -- $(echo $LEFT)   (only the missing files; or: bash scripts/repair.sh --from-git)"
    say "  b) from another copy:     cp -R \"/path/to/complete/harness/.claude\" \"/path/to/complete/harness/.claude-plugin\" \"$ROOT/\""
    say "  c) from a release archive: https://github.com/isaialejandro/IT-Harness-Doctor/archive/refs/tags/v<version>.tar.gz"
    say "Then run again: bash scripts/repair.sh"
    say ""
    say "Why not create them? A hook with no body returns success and blocks nothing; a SKILL.md with no"
    say "content gives the role no knowledge. The validator would pass while the harness protects nothing."
    exit 2
  fi
  ok "inventory: all $RESTORED missing/empty files restored from git"
fi

# ---------------------------------------------------------------- 5. runtime state (regenerated, never content)
mkdir -p harness/state harness/specs/projects
if [ ! -s harness/state/PROGRESS.md ]; then
  cat > harness/state/PROGRESS.md <<EOF
---
project: none
slug: none
phase: 0
phase_status: idle
gates: {}
next: Start a project with /protocol start <slug> "<brief>", or run a quick task.
updated: $(date +%Y-%m-%d)
---

# Progress

The frontmatter above is read by the hooks (\`inject-phase.sh\`, \`session-context.sh\`): keep the
keys exactly as they are and update \`updated\` whenever you change it. The log below is append-only.

## Log

- $(date +%Y-%m-%d) · harness · state recreated by scripts/repair.sh. No active project.
EOF
  warn "harness/state/PROGRESS.md was missing — recreated with no active project"
fi
[ -s harness/state/DECISIONS.md ] || printf '# Decisions (ADR-lite log)\n' > harness/state/DECISIONS.md
touch harness/state/audit.jsonl 2>/dev/null || true
ok "runtime state present (harness/state/)"

# ---------------------------------------------------------------- 6. validate (+ hook tests)
say ""
if [ -x .claude/skills/harness-doctor/scripts/validate.sh ]; then
  bash .claude/skills/harness-doctor/scripts/validate.sh "$ROOT" | grep -E '^(FAIL|WARN)|^== '   # every FAIL/WARN, never cut
  vrc=${PIPESTATUS[0]}
else
  bad "validator missing: .claude/skills/harness-doctor/scripts/validate.sh"; vrc=1
fi
trc=0
if [ "$RUN_TESTS" -eq 1 ] && [ "$MODE" = embedded ]; then say "hook tests: not shipped in embedded installs (run them in the harness repository)"
elif [ "$RUN_TESTS" -eq 1 ]; then
  say ""
  if have jq; then bash scripts/test-hooks.sh | tail -n 5; trc=${PIPESTATUS[0]}
  else warn "jq not installed: scripts/test-hooks.sh needs it (brew install jq / apt install jq)"; fi
fi

say ""
if [ "$vrc" -eq 0 ] && [ "$trc" -eq 0 ]; then
  say "== repair complete: the harness is ready at $ROOT =="
  say "Next: open Claude Code here, trust the folder, run /harness-doctor, then /protocol start <slug> \"<brief>\"."
  [ "$RUN_TESTS" -eq 1 ] || say "Tip: bash scripts/test-hooks.sh runs the hook test suite (needs jq)."
  exit 0
else
  say "== repair finished with failures: read the FAIL lines above =="
  exit 1
fi
