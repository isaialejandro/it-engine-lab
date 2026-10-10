#!/usr/bin/env bash
# IT Harness — SessionStart(startup|resume|compact|clear): re-inject the minimum state a fresh or
# compacted context needs (Constitution Art. VI). Plain stdout is added to Claude's context.
#
# Workspace / embedded mode: ~25 short lines (150-300 tokens); CLAUDE.md and the Constitution are
# already loaded by Claude Code as project context.
# Plugin mode: a plugin cannot ship CLAUDE.md, so when the project does not load the harness router
# itself this hook also injects the router and the Constitution (the same always-on content a
# workspace session gets, ~5K tokens) plus the plugin-specific name and path mapping.
set -u
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"
INPUT="$(cat)"
SOURCE="$(hk_json_get "$INPUT" .source)"

# ---------------------------------------------------------------- governance (plugin mode only)
if [ "$HK_MODE" = plugin ] && ! hk_project_loads_router; then
  echo "# IT Harness — governance (plugin mode)"
  echo
  echo "The IT Harness is enabled as the Claude Code plugin \`it-harness\`. Its router and Constitution"
  echo "follow verbatim; they are binding exactly as in a workspace installation. Plugin-mode mapping:"
  echo "- Skills are invoked as \`/it-harness:<name>\` (e.g. \`/it-harness:protocol start <slug> \"<brief>\"\`,"
  echo "  \`/it-harness:harness-doctor\`); sub-agents are \`it-harness:<name>\` (e.g. \`it-harness:planner\`)."
  echo "- Harness files (phase files, templates, routing.yaml, guardrail documents, policy) live at:"
  echo "  $HK_HARNESS"
  echo "  Paths written as \`harness/...\` in skills resolve there, EXCEPT project artifacts."
  echo "- Project artifacts live in this project ($HK_ROOT): \`harness/state/PROGRESS.md\`, \`harness/state/DECISIONS.md\`,"
  echo "  \`harness/specs/projects/<slug>/\`, \`harness/feedback/LESSONS.md\`. \`/it-harness:protocol start\` creates them"
  echo "  from the harness templates when they do not exist yet; until then hook state is kept in $HK_STATE."
  echo "- Permission rules (allow/ask/deny) and env defaults do NOT come with a plugin: only the hooks enforce the"
  echo "  Constitution here. For the full guardrails copy the harness permissions into this project:"
  echo "  \`bash \"$HK_HARNESS/scripts/install.sh\" --settings-into \"$HK_ROOT\"\`."
  echo
  if [ -f "$HK_ROUTER" ]; then
    # The router imports the Constitution with an @ line; inline the Constitution in its place.
    while IFS= read -r line || [ -n "$line" ]; do
      if [ "$line" = "@CONSTITUTION.md" ]; then
        [ -f "$HK_CONSTITUTION" ] && cat "$HK_CONSTITUTION"
      else
        printf '%s\n' "$line"
      fi
    done < "$HK_ROUTER"
  else
    echo "- WARNING: $HK_ROUTER not found — the harness plugin installation is incomplete; run /it-harness:harness-doctor."
  fi
  echo
fi

# ---------------------------------------------------------------- session state (all modes)
echo "## IT Harness session context (${SOURCE:-startup})"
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
