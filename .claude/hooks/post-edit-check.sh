#!/usr/bin/env bash
# IT Engine Lab — PostToolUse(Edit|Write|MultiEdit): cheap deterministic checks on the edited file
# (syntax / format) using whatever tool is installed, and mark the session as "unverified" so the
# Stop gate asks for a real verification run before the turn ends (Constitution Art. V).
# Only errors are returned to Claude (exit 2 + stderr); clean edits cost zero context.
set -u
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

INPUT="$(cat)"
FILE="$(hk_json_get "$INPUT" .tool_input.file_path)"
[ -n "$FILE" ] || exit 0
[ -f "$FILE" ] || exit 0

if hk_is_code_file "$FILE"; then
  hk_ensure_state
  hk_now > "$HK_UNVERIFIED"   # non-empty = unverified (truncation clears it; works where rm is restricted)
fi
[ "${IT_ENGINE_LAB_LINT_ON_EDIT:-${IT_HARNESS_LINT_ON_EDIT:-1}}" = "1" ] || exit 0

ERR=""
run_check() { # run_check <label> <cmd...> ; captures stderr+stdout, keeps first 25 lines on failure
  local label="$1"; shift
  local out
  if ! out="$("$@" 2>&1)"; then
    ERR="${ERR}[$label] $(printf '%s' "$out" | head -25)
"
  fi
}

LOWER="$(hk_lower "$FILE")"
case "$LOWER" in
  *.py)
    if hk_have ruff; then run_check "ruff (syntax/undefined names)" ruff check --quiet --no-fix --isolated --select E9,F63,F7,F821,F822,F823 "$FILE"
    elif hk_have python3; then run_check "py_compile" python3 -m py_compile "$FILE"; fi ;;
  *.sh|*.bash)
    run_check "bash -n" bash -n "$FILE"
    hk_have shellcheck && run_check "shellcheck" shellcheck -S warning "$FILE" ;;
  *.json)
    if hk_have jq; then run_check "jq" jq -e . "$FILE" >/dev/null
    elif hk_have python3; then run_check "json" python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$FILE"; fi ;;
  *.yaml|*.yml)
    # Syntax only (parse, do not construct): custom tags such as CloudFormation !Ref/!Sub must not fail.
    if hk_have yamllint; then run_check "yamllint" yamllint -d relaxed "$FILE"
    elif hk_have python3 && python3 -c 'import yaml' >/dev/null 2>&1; then run_check "yaml" python3 -c 'import sys, yaml; list(yaml.parse(open(sys.argv[1])))' "$FILE"
    elif hk_have ruby; then run_check "yaml (ruby)" ruby -ryaml -e 'YAML.parse_stream(File.read(ARGV[0]))' "$FILE"
    fi ;;   # no parser installed: the edit is not syntax-checked here (the test phase still covers it)
  *.tf|*.tfvars)
    hk_have terraform && run_check "terraform fmt" terraform fmt -check -diff "$FILE" ;;
  *.go)
    hk_have gofmt && { out="$(gofmt -l "$FILE" 2>&1)"; [ -n "$out" ] && ERR="${ERR}[gofmt] needs formatting: $out
"; } ;;
  *.js|*.mjs|*.cjs)
    hk_have node && run_check "node --check" node --check "$FILE" ;;
  *.ts|*.tsx)
    [ -f "$(dirname "$FILE")/tsconfig.json" ] || [ -f "$HK_ROOT/tsconfig.json" ] || : ;;  # project-level tsc runs in the test phase
  *dockerfile*|*containerfile*)
    hk_have hadolint && run_check "hadolint" hadolint "$FILE" ;;
  *.sql)
    hk_have sqlfluff && run_check "sqlfluff" sqlfluff lint "$FILE" ;;
  *.toml)
    hk_have python3 && run_check "toml" python3 -c 'import sys
try:
    import tomllib
except ImportError:
    sys.exit(0)
tomllib.load(open(sys.argv[1], "rb"))' "$FILE" ;;
esac

if [ -n "$ERR" ]; then
  printf 'IT Engine Lab post-edit check found problems in %s:\n%s' "$FILE" "$ERR" >&2
  exit 2
fi
exit 0
