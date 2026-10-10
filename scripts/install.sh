#!/usr/bin/env bash
# IT Harness installer.
#   scripts/install.sh --check                 validate this harness installation
#   scripts/install.sh --into <repo-dir>       embed the harness into another repository (embedded mode)
#   scripts/install.sh --scaffold <dir> <slug> create a new project folder from templates/project-scaffold
#   scripts/install.sh --plugin                print the commands to install the harness as a Claude Code plugin, and what plugin mode gives you
#   scripts/install.sh --settings-into <repo>  copy the harness permissions/env (settings.json) into a repo that uses the plugin
#   scripts/install.sh --repair [--from-git] [--test]  after moving/copying/cloning: verify the inventory, fix exec bits, state; never fabricates files
set -euo pipefail
HERE="$(cd "$(dirname "$0")/.." && pwd)"

usage() { sed -n '2,8p' "$0"; exit 1; }
[ $# -ge 1 ] || usage

# install_settings <target> [--no-hooks]: project settings carry the permission rules and env a plugin
# cannot ship. --no-hooks drops the hooks block (plugin mode: the plugin's hooks.json already runs them).
install_settings() {
  local T="$1" NOHOOKS="${2:-}" SRC="$HERE/.claude/settings.json" TMP=""
  mkdir -p "$T/.claude"
  if [ "$NOHOOKS" = "--no-hooks" ]; then
    TMP="$(mktemp)"
    if command -v jq >/dev/null 2>&1; then jq 'del(.hooks)' "$SRC" > "$TMP"
    elif command -v python3 >/dev/null 2>&1; then python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); d.pop("hooks",None); json.dump(d,open(sys.argv[2],"w"),indent=2)' "$SRC" "$TMP"
    else cp "$SRC" "$TMP"; echo "  (jq/python3 not found: remove the \"hooks\" block from the copied settings by hand)"; fi
    SRC="$TMP"
  fi
  local BLOCKS='"permissions" (allow/ask/deny), "env" and "hooks"' WROTE="permissions, env, hooks"
  if [ -n "$NOHOOKS" ]; then BLOCKS='"permissions" (allow/ask/deny) and "env"'; WROTE="permissions, env; hooks omitted — the plugin runs them"; fi
  if [ -f "$T/.claude/settings.json" ]; then
    cp "$SRC" "$T/.claude/settings.harness.json"
    echo "  .claude/settings.json exists — harness settings written to .claude/settings.harness.json;"
    echo "  merge its $BLOCKS blocks into your settings.json by hand (lists concatenate)."
  else
    cp "$SRC" "$T/.claude/settings.json"
    echo "  wrote .claude/settings.json ($WROTE)"
  fi
  cp "$HERE/.claude/settings.local.json.example" "$T/.claude/"
  [ -n "$TMP" ] && rm -f "$TMP"
  return 0
}

case "$1" in
  --check)
    if [ ! -s "$HERE/.claude/skills/harness-doctor/scripts/validate.sh" ]; then
      echo "FAIL validator missing: .claude/skills/harness-doctor/scripts/validate.sh — the .claude/ folder did not travel with the harness."
      echo "     Run: bash scripts/repair.sh   (it lists every missing file and how to restore it)"
      exit 1
    fi
    bash "$HERE/.claude/skills/harness-doctor/scripts/validate.sh" "$HERE"
    ;;
  --repair)
    shift; set +u   # bash 3.2 + set -u rejects an empty "$@"
    bash "$HERE/scripts/repair.sh" "$HERE" "$@"
    ;;
  --into)
    TARGET="${2:-}"; [ -n "$TARGET" ] && [ -d "$TARGET" ] || { echo "target directory required"; exit 1; }
    TARGET="$(cd "$TARGET" && pwd)"
    echo "Embedding IT Harness into $TARGET"
    mkdir -p "$TARGET/.claude" "$TARGET/harness"
    cp -R "$HERE/.claude/agents" "$HERE/.claude/skills" "$HERE/.claude/rules" "$HERE/.claude/hooks" "$TARGET/.claude/"
    cp "$HERE/scripts/inventory.txt" "$TARGET/.claude/skills/harness-doctor/scripts/inventory.txt"   # the doctor reads it from here when scripts/ is absent
    install_settings "$TARGET"
    for d in protocol specs restrictions guardrails context models loop feedback stack repos; do
      cp -R "$HERE/harness/$d" "$TARGET/harness/"
    done
    mkdir -p "$TARGET/harness/state"
    echo embedded > "$TARGET/harness/.install-mode"   # read by hooks and the doctor (inventory scope)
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
# 1) Validate both manifests (the marketplace, then the plugin itself):
claude plugin validate "$HERE"
claude plugin validate "$HERE/.claude-plugin/plugin.json"
#    Expected: both pass. The plugin.json warning "CLAUDE.md at the plugin root is not loaded as project
#    context" is by design: plugins never load CLAUDE.md, so the harness injects the router + Constitution
#    itself at SessionStart (hook session-context.sh) whenever the project does not load them already.
# 2) Register this folder as a local marketplace and install (loaded in place: edits here are live):
claude plugin marketplace add "$HERE"
claude plugin install it-harness@it-harness-marketplace
# 3) In any project: skills are /it-harness:<name> (e.g. /it-harness:protocol, /it-harness:harness-doctor),
#    sub-agents are it-harness:<name>. Hooks run everywhere the plugin is enabled; project artifacts
#    (harness/state, harness/specs/projects) are created in the project by /it-harness:protocol start.
# 4) What a plugin CANNOT carry: permission rules (allow/ask/deny) and env defaults. Copy them per project:
bash "$HERE/scripts/install.sh" --settings-into /path/to/your/repo
# Note: do not enable the plugin inside the harness repository itself (its hooks would run twice).
EOF
    ;;
  --settings-into)
    TARGET="${2:-}"; [ -n "$TARGET" ] && [ -d "$TARGET" ] || { echo "target directory required"; exit 1; }
    TARGET="$(cd "$TARGET" && pwd)"
    echo "Installing IT Harness settings (permissions, env) into $TARGET — hooks omitted because the plugin runs them"
    install_settings "$TARGET" --no-hooks
    ;;
  *) usage ;;
esac
