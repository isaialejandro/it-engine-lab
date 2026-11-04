#!/usr/bin/env bash
# IT Engine Lab — PostToolUse(Bash): append a compact JSONL audit record (gitignored) and clear the
# "unverified" flag when a verification command (tests, build, lint, plan, dry-run) has just run.
# Zero context cost: the hook prints nothing.
set -u
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

INPUT="$(cat)"
CMD="$(hk_json_get "$INPUT" .tool_input.command)"
[ -n "$CMD" ] || exit 0
ONE_LINE="$(printf '%s' "$CMD" | tr '\n' ' ')"

if [ "${IT_ENGINE_LAB_AUDIT:-${IT_HARNESS_AUDIT:-1}}" = "1" ]; then
  hk_ensure_state
  INTERRUPTED="$(hk_json_get "$INPUT" .tool_response.interrupted)"
  printf '{"ts":"%s","event":"bash","session":%s,"cmd":%s,"interrupted":%s}\n' \
    "$(hk_now)" "$(hk_json_escape "$(hk_json_get "$INPUT" .session_id)")" \
    "$(hk_json_escape "${ONE_LINE:0:300}")" "${INTERRUPTED:-false}" >> "$HK_AUDIT" 2>/dev/null
fi

# Verification commands clear the flag set by post-edit-check.sh. The Stop gate then lets the turn end.
if hk_matches "$ONE_LINE" '(^|[;&|]|\()[ ]*(sudo[ ]+|time[ ]+|env[ ]+)?(pytest|python3? -m (pytest|unittest|py_compile)|npm (test|run (test|lint|build|typecheck))|pnpm (test|lint|build)|yarn (test|lint|build)|npx (tsc|eslint|jest|vitest|playwright)|go (test|build|vet)|golangci-lint|cargo (test|build|clippy)|mvn (test|verify|compile|package)|gradle (test|build|check)|\./gradlew|make (test|lint|check|build)|dotnet (test|build)|rspec|phpunit|tox|nox|ruff|black|mypy|flake8|pylint|shellcheck|bash -n|yamllint|hadolint|tflint|checkov|trivy|tfsec|terraform (validate|plan|fmt)|kubectl (apply --dry-run|diff)|helm (lint|template)|kustomize build|docker build|docker compose config|k6 run|bats|ctest|sqlfluff|aws cloudformation validate-template|az deployment group (validate|what-if))'; then
  hk_matches "$ONE_LINE" '(^|[ ])(--version|--help|-h|-V)([ ]|$)' || hk_clear_unverified   # a tool's --version/--help proves nothing
fi
exit 0
