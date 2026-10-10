#!/usr/bin/env bash
# IT Harness — UserPromptSubmit: inject one line of project state so the orchestrator never
# has to re-read PROGRESS.md to know where it is. Silent when no project is active (~0 tokens).
set -u
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"
cat >/dev/null  # consume stdin

[ -f "$HK_PROGRESS" ] || exit 0
PROJECT="$(hk_progress_field project)"
PHASE="$(hk_progress_field phase)"
STATUS="$(hk_progress_field phase_status)"
NEXT="$(hk_progress_field next)"
[ -n "$PROJECT" ] && [ "$PROJECT" != "none" ] || exit 0

LINE="[it-harness] project=$PROJECT phase=${PHASE:-?}/7 status=${STATUS:-unknown}"
[ -n "$NEXT" ] && LINE="$LINE next=\"$NEXT\""
[ -s "$HK_UNVERIFIED" ] && LINE="$LINE unverified-edits=yes"
printf '{"hookSpecificOutput":{"hookEventName":"UserPromptSubmit","additionalContext":%s}}\n' "$(hk_json_escape "$LINE")"
exit 0
