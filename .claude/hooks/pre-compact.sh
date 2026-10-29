#!/usr/bin/env bash
# IT Engine Lab — PreCompact: snapshot what must survive compaction (Constitution Art. VI).
# session-context.sh re-injects the first lines of this file when SessionStart fires with source=compact.
set -u
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"
cat >/dev/null

hk_ensure_state
SNAP="$HK_STATE/compact-snapshot.md"
{
  echo "snapshot: $(hk_now)"
  if [ -f "$HK_PROGRESS" ]; then
    echo "project: $(hk_progress_field project) | phase: $(hk_progress_field phase) | status: $(hk_progress_field phase_status)"
    echo "next: $(hk_progress_field next)"
  fi
  [ -s "$HK_UNVERIFIED" ] && echo "unverified edits: yes"
  if hk_have git && git -C "$HK_ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "git branch: $(git -C "$HK_ROOT" rev-parse --abbrev-ref HEAD 2>/dev/null)"
    echo "modified files:"
    git -C "$HK_ROOT" status --short 2>/dev/null | head -15 | sed 's/^/  /'
  fi
  [ -f "$HK_STATE/last-test-output.log" ] && echo "last test log: harness/state/last-test-output.log ($(tail -1 "$HK_STATE/last-test-output.log" | cut -c1-120))"
} > "$SNAP" 2>/dev/null
exit 0
