#!/usr/bin/env bash
# IT Harness installer.
#   scripts/install.sh --check                 validate this harness installation
#   scripts/install.sh --into <repo-dir>       embed the harness into another repository (embedded mode)
#   scripts/install.sh --scaffold <dir> <slug> create a new project folder from templates/project-scaffold
#   scripts/install.sh --plugin                print the commands to install the harness as a Claude Code plugin
set -euo pipefail
HERE="$(cd "$(dirname "$0")/.." && pwd)"

usage() { sed -n '2,6p' "$0"; exit 1; }
[ $# -ge 1 ] || usage

case "$1" in
  --check)
    bash "$HERE/.claude/skills/harness-doctor/scripts/validate.sh" "$HERE"
    ;;
  --into)
    TARGET="${2:-}"; [ -n "$TARGET" ] && [ -d "$TARGET" ] || { echo "target directory required"; exit 1; }
    TARGET="$(cd "$TARGET" && pwd)"
    echo "Embedding IT Harness into $TARGET"
    mkdir -p "$TARGET/.claude" "$TARGET/harness"
    cp -R "$HERE/.claude/agents" "$HERE/.claude/skills" "$HERE/.claude/rules" "$HERE/.claude/hooks" "$TARGET/.claude/"
    if [ -f "$TARGET/.claude/settings.json" ]; then
      echo "  .claude/settings.json exists — written as settings.harness.json; merge the permissions/hooks/env blocks by hand"
      cp "$HERE/.claude/settings.json" "$TARGET/.claude/settings.harness.json"
    else
      cp "$HERE/.claude/settings.json" "$TARGET/.claude/settings.json"
    fi
    cp "$HERE/.claude/settings.local.json.example" "$TARGET/.claude/"
    for d in protocol specs restrictions guardrails context models loop feedback stack repos; do
      cp -R "$HERE/harness/$d" "$TARGET/harness/"
    done
    mkdir -p "$TARGET/harness/state"
    cp "$HERE/harness/README.md" "$TARGET/harness/README.md"
    [ -f "$TARGET/harness/state/PROGRESS.md" ] || cp "$HERE/harness/state/PROGRESS.md" "$TARGET/harness/state/"
    [ -f "$TARGET/harness/state/DECISIONS.md" ] || printf '# Decisions (ADR-lite log)\n' > "$TARGET/harness/state/DECISIONS.md"
    cp "$HERE/CONSTITUTION.md" "$TARGET/CONSTITUTION.md"
    if [ -f "$TARGET/CLAUDE.md" ]; then
      echo "  CLAUDE.md exists — harness router written as CLAUDE.harness.md; add '@CLAUDE.harness.md' to your CLAUDE.md"
      cp "$HERE/CLAUDE.md" "$TARGET/CLAUDE.harness.md"
    else
      cp "$HERE/CLAUDE.md" "$TARGET/CLAUDE.md"
    fi
    # gitignore entries
    touch "$TARGET/.gitignore"
    for line in "CLAUDE.local.md" ".claude/settings.local.json" "harness/state/audit.jsonl" "harness/state/last-test-output.log" "harness/state/compact-snapshot.md" "harness/state/.unverified" ".claude/agent-memory/*/"; do
      grep -qxF "$line" "$TARGET/.gitignore" || echo "$line" >> "$TARGET/.gitignore"
    done
    chmod +x "$TARGET"/.claude/hooks/*.sh "$TARGET"/.claude/skills/harness-doctor/scripts/validate.sh
    echo "Done. Open Claude Code in $TARGET and run /harness-doctor, then /protocol start <slug> \"<brief>\"."
    ;;
  --scaffold)
    DIR="${2:-}"; SLUG="${3:-}"; [ -n "$DIR" ] && [ -n "$SLUG" ] || usage
    mkdir -p "$DIR"
    cp -R "$HERE/templates/project-scaffold/." "$DIR/"
    sed -i.bak "s/<slug>/$SLUG/g; s/<project-name>/$SLUG/g" "$DIR/CLAUDE.md" "$DIR/README.md" && rm -f "$DIR"/*.bak
    mkdir -p "$HERE/harness/specs/projects/$SLUG"
    echo "Scaffolded $DIR (slug $SLUG). Specs folder: harness/specs/projects/$SLUG/"
    ;;
  --plugin)
    cat <<EOF
# Install as a plugin (skills, agents and hooks only; CLAUDE.md/CONSTITUTION are not loaded from plugins):
claude plugin marketplace add "$HERE"
claude plugin install it-harness@it-harness-marketplace
# Validate the manifest:
claude plugin validate "$HERE"
# Note: do not enable the plugin inside the harness repository itself (hooks would fire twice).
EOF
    ;;
  *) usage ;;
esac
