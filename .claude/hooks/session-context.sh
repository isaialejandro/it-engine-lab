#!/usr/bin/env bash
# IT Engine Lab — SessionStart(startup|resume|compact|clear): re-inject the minimum state a fresh or
# compacted context needs (Constitution Art. VI). Plain stdout is added to Claude's context.
#
#   session-context.sh [governance|constitution|state]      (default: state)
#
# Workspace / embedded mode: only the `state` part prints (~25 short lines, 150-300 tokens); CLAUDE.md
# and the Constitution are already loaded by Claude Code as project context.
# Plugin mode: a plugin cannot ship CLAUDE.md, so when the project does not load the harness router
# itself the hook also injects the router and the Constitution (the same always-on content a workspace
# session gets) plus the plugin-specific name and path mapping.
#
# Why three parts: Claude Code caps each hook's stdout at 10,000 characters; anything longer is saved to
# a file and the model only sees a 2 KB preview — which silently dropped the whole Constitution. The
# plugin registers this script three times in hooks.json (governance ≈ 8K chars, constitution ≈ 5K,
# state < 1K); each part stays under the cap and all three reach the model. scripts/test-hooks.sh and
# the doctor fail when a part grows past 9,500 characters.
set -u
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"
INPUT="$(cat)"
SOURCE="$(hk_json_get "$INPUT" .source)"
PART="${1:-state}"

# ---------------------------------------------------------------- governance (plugin mode only)
if [ "$PART" = governance ]; then
  { [ "$HK_MODE" = plugin ] && ! hk_project_loads_router; } || exit 0
  SETUP="$(hk_project_setup_status)"
  echo "# IT Engine Lab — governance (plugin mode)"
  echo
  echo "The IT Engine Lab is enabled as the Claude Code plugin \`it-engine-lab\`. Its router (below) and Constitution"
  echo "(next session-start block) are binding exactly as in a workspace installation. Plugin-mode mapping:"
  echo "- Skills are invoked as \`/it-engine-lab:<name>\` (e.g. \`/it-engine-lab:protocol start <slug> \"<brief>\"\`,"
  echo "  \`/it-engine-lab:harness-doctor\`); sub-agents are \`it-engine-lab:<name>\` (e.g. \`it-engine-lab:planner\`)."
  echo "- Harness files (phase files, templates, routing.yaml, guardrail documents, policy) live at:"
  echo "  $HK_HARNESS"
  echo "  Paths written as \`harness/...\` in skills resolve there, EXCEPT project artifacts."
  echo "- Project artifacts live in this project ($HK_ROOT): \`harness/state/PROGRESS.md\`, \`harness/state/DECISIONS.md\`,"
  echo "  \`harness/specs/projects/<slug>/\`, \`harness/feedback/LESSONS.md\`. \`/it-engine-lab:protocol start\` creates them"
  echo "  from the harness templates when they do not exist yet; until then hook state is kept in $HK_STATE."
  echo "- A plugin cannot carry permission rules (allow/ask/deny), env defaults or path-scoped rules"
  echo "  (.claude/rules/*.md for Python, Terraform, Kubernetes, SQL, ...); only the hooks enforce the Constitution"
  echo "  until they are copied into the project. Status of this project: $SETUP."
  case "$SETUP" in
    settings=yes\ rules=*) echo "  Project set up: the harness permissions and rules are in place (re-run the command below after a plugin update)." ;;
    *) echo "  NOT set up yet — run once (copies permissions, env, rules and .gitignore entries; your model choice is untouched):" ;;
  esac
  echo "  \`bash \"$HK_HARNESS/scripts/install.sh\" --settings-into \"$HK_ROOT\"\`"
  echo
  if [ -f "$HK_ROUTER" ]; then
    # The router imports the Constitution with an @ line; the Constitution is injected as its own block.
    while IFS= read -r line || [ -n "$line" ]; do
      if [ "$line" = "@CONSTITUTION.md" ]; then
        echo "(The Constitution — 11 articles — is injected as its own session-start block; it is binding here.)"
      else
        printf '%s\n' "$line"
      fi
    done < "$HK_ROUTER"
  else
    echo "- WARNING: $HK_ROUTER not found — the harness plugin installation is incomplete; run /it-engine-lab:harness-doctor."
  fi
  echo
  exit 0
fi

# ---------------------------------------------------------------- constitution (plugin mode only)
if [ "$PART" = constitution ]; then
  { [ "$HK_MODE" = plugin ] && ! hk_project_loads_router; } || exit 0
  if [ -f "$HK_CONSTITUTION" ]; then cat "$HK_CONSTITUTION"; echo
  else echo "- WARNING: $HK_CONSTITUTION not found — the harness plugin installation is incomplete; run /it-engine-lab:harness-doctor."; fi
  exit 0
fi
[ "$PART" = state ] || exit 0

# ---------------------------------------------------------------- session state (all modes)
echo "## IT Engine Lab session context (${SOURCE:-startup})"
hk_have_json_parser || echo "- WARNING: neither jq nor python3 is installed — the guardrail hooks run fail-closed (every command and edit asks). Install jq: brew install jq | apt install jq"
if [ -f "$HK_PROGRESS" ]; then
  PROJECT="$(hk_progress_field project)"; PHASE="$(hk_progress_field phase)"
  STATUS="$(hk_progress_field phase_status)"; NEXT="$(hk_progress_field next)"; SLUG="$(hk_progress_field slug)"
  if [ -n "$PROJECT" ] && [ "$PROJECT" != "none" ]; then
    echo "- Active project: $PROJECT (slug: ${SLUG:-$PROJECT}) — phase ${PHASE:-?}/7, status ${STATUS:-unknown}"
    [ -n "$NEXT" ] && echo "- Next action: $NEXT"
    TASKS="$HK_ROOT/harness/specs/projects/${SLUG:-$PROJECT}/tasks.md"
    if [ -f "$TASKS" ]; then
      OPEN="$(grep -E '^- \[ \]' "$TASKS" | head -3)"
      [ -n "$OPEN" ] && { echo "- Open tasks (first 3):"; printf '%s\n' "$OPEN" | sed 's/^/  /'; }
    fi
    echo "- Details: harness/state/PROGRESS.md · specs: harness/specs/projects/${SLUG:-$PROJECT}/"
  else
    echo "- No active project. Start one with /protocol start <slug> \"<brief>\" or work on a quick task."
  fi
else
  echo "- No PROGRESS.md yet. Run /protocol start <slug> \"<brief>\" to begin a project."
fi

if [ "$SOURCE" = "compact" ] && [ -f "$HK_STATE/compact-snapshot.md" ]; then
  echo "- Snapshot taken before compaction:"
  head -20 "$HK_STATE/compact-snapshot.md" | sed 's/^/  /'
fi

if [ -f "$HK_LESSONS" ]; then
  RECENT="$(grep -E '^- ' "$HK_LESSONS" | tail -3)"
  [ -n "$RECENT" ] && { echo "- Most recent lessons (harness/feedback/LESSONS.md):"; printf '%s\n' "$RECENT" | cut -c1-160 | sed 's/^/  /'; }
fi
[ -s "$HK_UNVERIFIED" ] && echo "- Edits from a previous turn are still unverified: run the relevant checks before finishing."
echo "- Reminder: evidence rule, one task at a time, confirm critical actions, update PROGRESS.md."
exit 0
