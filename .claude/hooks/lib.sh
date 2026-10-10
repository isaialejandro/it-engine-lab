#!/usr/bin/env bash
# IT Harness — shared helpers for hook scripts. Source this file; do not execute it.
# Portable: works on macOS bash 3.2 and Linux bash 4+/5. jq is preferred, python3 is the fallback.
# shellcheck disable=SC2034  # variables below are consumed by the hooks that source this file
#
# Two roots, because the harness runs in three modes:
#   HK_HARNESS  where the harness FILES live (Constitution, router, policy, templates, phases).
#               = CLAUDE_PLUGIN_ROOT in plugin mode (Claude Code exports it to hook processes),
#               otherwise the parent of .claude/hooks — the repo root in workspace and embedded mode.
#   HK_ROOT     the PROJECT being worked on (CLAUDE_PROJECT_DIR, else $PWD): specs, state, lessons.
# In workspace and embedded mode the two are the same directory.

HK_HARNESS="${CLAUDE_PLUGIN_ROOT:-}"
if [ -z "$HK_HARNESS" ]; then
  HK_HARNESS="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." 2>/dev/null && pwd)"
fi
HK_ROOT="${CLAUDE_PROJECT_DIR:-$PWD}"
HK_MODE=workspace
[ -n "${CLAUDE_PLUGIN_ROOT:-}" ] && HK_MODE=plugin
[ "$HK_MODE" = workspace ] && [ -f "$HK_ROOT/harness/.install-mode" ] && HK_MODE="$(head -1 "$HK_ROOT/harness/.install-mode" 2>/dev/null || echo embedded)"

# Project state. A project that has a harness/ directory (workspace, embedded, or a plugin user who
# ran /protocol start) keeps state in harness/state/. With the plugin enabled in any other folder the
# state goes to the plugin's data directory, so hooks never create files inside a user's repository.
if [ -d "$HK_ROOT/harness" ] || [ "$HK_MODE" != plugin ]; then
  HK_STATE="$HK_ROOT/harness/state"
else
  HK_STATE="${CLAUDE_PLUGIN_DATA:-${HOME:-/tmp}/.claude/plugins/data/it-harness}/state/$(printf '%s' "$HK_ROOT" | tr -c 'A-Za-z0-9' '_')"
fi
HK_PROGRESS="$HK_STATE/PROGRESS.md"
HK_UNVERIFIED="$HK_STATE/.unverified"
HK_AUDIT="$HK_STATE/audit.jsonl"
HK_LESSONS="$HK_ROOT/harness/feedback/LESSONS.md"
# Policy: a project may override the policy file; otherwise the harness copy applies (plugin mode).
HK_RESTRICTIONS="$HK_ROOT/harness/restrictions/critical-actions.txt"
[ -f "$HK_RESTRICTIONS" ] || HK_RESTRICTIONS="$HK_HARNESS/harness/restrictions/critical-actions.txt"
HK_ROUTER="$HK_HARNESS/CLAUDE.md"
HK_CONSTITUTION="$HK_HARNESS/CONSTITUTION.md"

# Create the state directory only when a hook is about to write to it.
hk_ensure_state() { mkdir -p "$HK_STATE" 2>/dev/null || true; }

hk_have() { command -v "$1" >/dev/null 2>&1; }

# hk_json_get JSON JQPATH -> prints the value (empty when absent). JQPATH is jq-style, e.g. .tool_input.command
hk_json_get() {
  local json="$1" path="$2"
  if hk_have jq; then
    printf '%s' "$json" | jq -r "$path // empty" 2>/dev/null
  elif hk_have python3; then
    printf '%s' "$json" | python3 -c '
import sys, json
path = [p for p in sys.argv[1].strip(".").split(".") if p]
try:
    d = json.load(sys.stdin)
    for p in path:
        d = d[p]
    if d is None:
        sys.exit(0)
    print(d if isinstance(d, str) else json.dumps(d))
except Exception:
    pass' "$path" 2>/dev/null
  fi
}

# hk_json_escape STRING -> a JSON string literal including the quotes
hk_json_escape() {
  if hk_have jq; then
    printf '%s' "$1" | jq -Rs . 2>/dev/null
  elif hk_have python3; then
    printf '%s' "$1" | python3 -c 'import sys, json; print(json.dumps(sys.stdin.read()))'
  else
    printf '"%s"' "$(printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g' | tr '\n' ' ')"
  fi
}

# hk_pretool_decision allow|deny|ask REASON  -> prints PreToolUse JSON
hk_pretool_decision() {
  printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"%s","permissionDecisionReason":%s}}\n' \
    "$1" "$(hk_json_escape "$2")"
}

# hk_progress_field KEY -> value of KEY from the YAML frontmatter of PROGRESS.md (first block only)
hk_progress_field() {
  [ -f "$HK_PROGRESS" ] || return 0
  awk -v k="$1" '
    NR==1 { if ($0 != "---") exit; next }
    $0 == "---" { exit }
    index($0, k ":") == 1 { sub("^" k ":[ \t]*", ""); gsub(/^"|"$/, ""); print; exit }
  ' "$HK_PROGRESS"
}

hk_now() { date -u +%Y-%m-%dT%H:%M:%SZ; }
# The "unverified" flag is a file whose NON-EMPTY content means unverified; clearing truncates it
# (works in sandboxes where deleting files is not permitted) and removes it when possible.
hk_clear_unverified() { : > "$HK_UNVERIFIED" 2>/dev/null; rm -f "$HK_UNVERIFIED" 2>/dev/null || true; }
hk_lower() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }

# hk_matches STRING ERE -> 0 when STRING matches the extended regex (case-insensitive)
hk_matches() { printf '%s' "$1" | grep -Eiq -- "$2"; }

# hk_is_code_file PATH -> 0 when the file is source/config code whose edit should require verification
hk_is_code_file() {
  case "$(hk_lower "$1")" in
    *.py|*.js|*.mjs|*.cjs|*.ts|*.tsx|*.jsx|*.go|*.java|*.kt|*.scala|*.rs|*.rb|*.php|*.cs|*.c|*.cpp|*.h|*.hpp|*.swift|\
    *.sh|*.bash|*.zsh|*.ps1|*.tf|*.tfvars|*.hcl|*.sql|*.proto|*.graphql|*dockerfile*|*containerfile*|*.gradle|*.pom|*.toml)
      return 0 ;;
    *) return 1 ;;
  esac
}

# hk_project_loads_router -> 0 when the project's own CLAUDE.md already carries the harness router
# (workspace and embedded mode), so SessionStart must not inject it a second time.
hk_project_loads_router() {
  local f
  for f in "$HK_ROOT/CLAUDE.md" "$HK_ROOT/CLAUDE.harness.md"; do
    [ -f "$f" ] && grep -q "IT Harness" "$f" 2>/dev/null && return 0
  done
  return 1
}
