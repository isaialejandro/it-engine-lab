#!/usr/bin/env bash
# IT Harness — PreToolUse(Bash): keep verbose test-runner output out of the context window.
# Rewrites a recognised test command so the full output goes to harness/state/last-test-output.log
# while Claude receives: failure lines (first 60) + the last 40 lines (summary) + the exit status.
# The exit status of the original command is preserved. Commands that already pipe/redirect are left alone.
set -u
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

INPUT="$(cat)"
CMD="$(hk_json_get "$INPUT" .tool_input.command)"
[ -n "$CMD" ] || exit 0

# Only single, simple commands: no pipes, redirects, chains or background jobs.
case "$CMD" in *'|'*|*'>'*|*'&&'*|*';'*|*'&'*|*'<'*) exit 0 ;; esac

if hk_matches "$CMD" '^[ ]*(pytest|python3? -m pytest|npm test|npm run test|pnpm test|yarn test|go test|cargo test|mvn test|mvn verify|gradle test|./gradlew test|make test|dotnet test|rspec|bundle exec rspec|phpunit|vendor/bin/phpunit|tox|nox|ctest|bats)([ ]|$)'; then
  hk_ensure_state
  LOG="$HK_STATE/last-test-output.log"
  WRAPPED="( $CMD ) > \"$LOG\" 2>&1; __st=\$?; echo \"[it-harness] test run exit=\$__st — full output: $LOG\"; grep -nE 'FAIL|ERROR|Error|error:|failed|panic|Traceback|AssertionError|FAILED|✗' \"$LOG\" | head -60; echo '--- tail ---'; tail -n 40 \"$LOG\"; exit \$__st"
  if hk_have jq; then
    printf '%s' "$INPUT" | jq --arg c "$WRAPPED" '{hookSpecificOutput:{hookEventName:"PreToolUse",updatedInput:(.tool_input + {command:$c})}}'
  else
    printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","updatedInput":{"command":%s}}}\n' "$(hk_json_escape "$WRAPPED")"
  fi
fi
exit 0
