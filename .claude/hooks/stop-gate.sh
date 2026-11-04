#!/usr/bin/env bash
# IT Engine Lab — Stop: "verify before done" gate (Constitution Art. V).
# If code/config files were edited this session and no verification command has run since,
# block the stop ONCE with an instruction to verify (or to state why verification is not applicable).
# The flag is cleared after the nudge so the gate can never trap the session in a loop; the
# stop_hook_active field is honoured for the same reason. Disable with IT_ENGINE_LAB_STOP_GATE=0 (IT_HARNESS_STOP_GATE still honoured).
set -u
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

INPUT="$(cat)"
[ "${IT_ENGINE_LAB_STOP_GATE:-${IT_HARNESS_STOP_GATE:-1}}" = "1" ] || exit 0
ACTIVE="$(hk_json_get "$INPUT" .stop_hook_active)"
[ "$ACTIVE" = "true" ] && exit 0
[ -s "$HK_UNVERIFIED" ] || exit 0

hk_clear_unverified
REASON="IT Engine Lab verify-before-done gate: files were edited in this session but no verification command (tests, lint, build, plan, dry-run) has run since. Run the relevant check now and report its output, or state explicitly why no check is applicable (for example: documentation-only change). Then finish and update harness/state/PROGRESS.md."
printf '{"decision":"block","reason":%s}\n' "$(hk_json_escape "$REASON")"
exit 0
