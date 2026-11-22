#!/usr/bin/env bash
# IT Engine Lab installer.
#   scripts/install.sh --preflight             check this machine's prerequisites (Claude Code, bash, git, jq, ...)
#   scripts/install.sh --check                 validate this harness installation
#   scripts/install.sh --into <repo-dir>       embed the harness into another repository (embedded mode; your model choice is untouched)
#   scripts/install.sh --scaffold <dir> <slug> create a new project folder from templates/project-scaffold
#   scripts/install.sh --plugin                print the commands to install the harness as a Claude Code plugin, and what plugin mode gives you
#   scripts/install.sh --settings-into <repo>  plugin mode, once per project: copy the permissions/env (settings.json), the path-scoped rules and the .gitignore entries a plugin cannot carry
#   scripts/install.sh --repair [--from-git] [--test]  after moving/copying/cloning: verify the inventory, fix exec bits, state; never fabricates files
set -euo pipefail
HERE="$(cd "$(dirname "$0")/.." && pwd)"

usage() { sed -n '2,9p' "$0"; exit 1; }
[ $# -ge 1 ] || usage

# install_settings <target> [--no-hooks]: project settings carry the permission rules and env a plugin
# cannot ship. The harness's own model/effortLevel are never copied into another repository (the
# user's choice stays untouched); --no-hooks also drops the hooks block (plugin mode: hooks.json runs them).
install_settings() {
  local T="$1" NOHOOKS="${2:-}" SRC="$HERE/.claude/settings.json" TMP="" DROP="model,effortLevel"
  mkdir -p "$T/.claude"
  [ "$NOHOOKS" = "--no-hooks" ] && DROP="hooks,$DROP"
  TMP="$(mktemp)"
  # The harness's own permission mode (acceptEdits) is a workspace choice: a host repository keeps its own.
  if command -v jq >/dev/null 2>&1; then jq --arg d "$DROP" 'delpaths($d | split(",") | map([.])) | del(.permissions.defaultMode)' "$SRC" > "$TMP"
  elif command -v python3 >/dev/null 2>&1; then python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); [d.pop(k,None) for k in sys.argv[3].split(",")]; d.get("permissions",{}).pop("defaultMode",None); json.dump(d,open(sys.argv[2],"w"),indent=2)' "$SRC" "$TMP" "$DROP"
  else cp "$SRC" "$TMP"; echo "  (jq/python3 not found: remove the model/effortLevel${NOHOOKS:+ and hooks} keys from the copied settings by hand)"; fi
  SRC="$TMP"
  local BLOCKS='"permissions" (allow/ask/deny), "env" and "hooks"' WROTE="permissions, env, hooks; model/effort left to you"
  if [ -n "$NOHOOKS" ]; then BLOCKS='"permissions" (allow/ask/deny) and "env"'; WROTE="permissions, env; hooks omitted (the plugin runs them), model/effort left to you"; fi
  if [ -f "$T/.claude/settings.json" ] && grep -qE '"IT_(ENGINE_LAB|HARNESS)_' "$T/.claude/settings.json"; then
    echo "  .claude/settings.json already carries the harness permissions — left as is (to refresh after a harness update: move it away and re-run)"
  elif [ -f "$T/.claude/settings.json" ]; then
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

# install_rules <target>: copy the path-scoped rules (.claude/rules/*.md). A plugin cannot ship them, so
# plugin users need this copy too. Never overwrites a rule file the project already has.
install_rules() {
  local T="$1" r n copied=0 kept=0
  mkdir -p "$T/.claude/rules"
  for r in "$HERE"/.claude/rules/*.md; do
    [ -f "$r" ] || continue
    n="$(basename "$r")"
    if [ -e "$T/.claude/rules/$n" ]; then kept=$((kept+1)); else cp "$r" "$T/.claude/rules/$n"; copied=$((copied+1)); fi
  done
  if [ "$kept" -gt 0 ]; then echo "  .claude/rules/: $copied path-scoped rules copied, $kept already present (kept yours)"
  else echo "  .claude/rules/: $copied path-scoped rules copied"; fi
}

# install_gitignore <target>: the runtime files the hooks and /protocol write inside a project.
install_gitignore() {
  local T="$1" line
  touch "$T/.gitignore"
  for line in "CLAUDE.local.md" ".claude/settings.local.json" "harness/state/audit.jsonl" "harness/state/last-test-output.log" "harness/state/compact-snapshot.md" "harness/state/eval/" "harness/state/.unverified" ".claude/agent-memory/*/"; do
    grep -qxF "$line" "$T/.gitignore" || echo "$line" >> "$T/.gitignore"
  done
  echo "  .gitignore: harness runtime files ignored"
}

# ver_ge A B -> 0 when version A >= version B (dotted numerics; works on macOS and Linux)
ver_ge() { [ "$(printf '%s\n%s\n' "$2" "$1" | sort -t. -k1,1n -k2,2n -k3,3n | head -1)" = "$2" ]; }

preflight() {
  # Every probe is non-fatal: this script runs with set -euo pipefail, and a failing probe (a
  # restricted 'claude' wrapper, an odd 'git --version') must be reported, never abort the check.
  local fail=0 warn=0 v
  pf_ok()   { echo "  OK    $1"; }
  pf_warn() { echo "  WARN  $1"; warn=$((warn+1)); }
  pf_fail() { echo "  FAIL  $1"; fail=$((fail+1)); }
  echo "== IT Engine Lab preflight =="
  echo "-- required"
  if command -v claude >/dev/null 2>&1; then
    v="$( { claude --version 2>/dev/null || true; } | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1 || true)"
    if [ -z "$v" ]; then pf_warn "claude found at $(command -v claude) but 'claude --version' gave no version (restricted wrapper?) — check it manually"
    elif ver_ge "$v" "2.1.292"; then pf_ok "Claude Code $v (one-command GitHub install, plugin evals)"
    elif ver_ge "$v" "2.1.269"; then pf_warn "Claude Code $v works; >= 2.1.292 adds 'claude plugin install --marketplace' (run: claude update)"
    else pf_fail "Claude Code $v is older than 2.1.269 (plugin evals, current hook/skill fields) — run: claude update"; fi
  else
    pf_fail "Claude Code not found — install: https://code.claude.com/docs/en/overview"
  fi
  if [ -n "${BASH_VERSION:-}" ]; then pf_ok "bash $BASH_VERSION (3.2+ supported)"; else pf_fail "bash not detected"; fi
  if command -v git >/dev/null 2>&1; then
    v="$( { git --version 2>/dev/null || true; } | grep -oE '[0-9]+\.[0-9]+(\.[0-9]+)?' | head -1 || true)"
    [ -n "$v" ] && ver_ge "$v" "2.31" && pf_ok "git $v" || pf_warn "git $v is older than 2.31: 'claude plugin eval' refuses to run (upgrade git)"
  else pf_fail "git not found"; fi
  if command -v jq >/dev/null 2>&1; then pf_ok "jq $(jq --version 2>/dev/null || true)"
  elif command -v python3 >/dev/null 2>&1; then pf_warn "jq not found — hooks fall back to python3 (slower); scripts/test-hooks.sh needs jq: brew install jq | apt install jq"
  else pf_fail "neither jq nor python3 found — hooks cannot parse their JSON input: brew install jq | apt install jq"; fi
  echo "-- optional (picked up automatically when present)"
  local t found=""
  for t in shellcheck ruff yamllint hadolint terraform tflint gofmt sqlfluff node; do command -v "$t" >/dev/null 2>&1 && found="$found $t"; done
  [ -n "$found" ] && pf_ok "post-edit linters:$found" || echo "  INFO  no optional linters found (post-edit checks fall back to bash -n / python3 / ruby)"
  found=""
  for t in trivy checkov tfsec semgrep gitleaks; do command -v "$t" >/dev/null 2>&1 && found="$found $t"; done
  [ -n "$found" ] && pf_ok "security scanners:$found" || echo "  INFO  no security scanners found (security-reviewer uses its manual checklist)"
  if [ "$(uname -s)" = Linux ]; then
    { command -v bwrap >/dev/null 2>&1 && command -v socat >/dev/null 2>&1; } && pf_ok "bubblewrap + socat (sandbox for evals that grant Bash)" \
      || echo "  INFO  bubblewrap/socat missing: only needed for 'claude plugin eval --allow-tools Bash...' on Linux"
  fi
  echo "== preflight: $fail fail, $warn warn =="
  [ "$fail" -eq 0 ]
}

case "$1" in
  --preflight)
    preflight
    ;;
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
    echo "Embedding IT Engine Lab into $TARGET"
    mkdir -p "$TARGET/.claude" "$TARGET/harness"
    # copy_tree <src-dir> <dst-dir>: harness-owned files are replaced; a differing existing file is kept as <file>.bak first,
    # so nothing of the user's is lost silently. Files the harness does not ship are never touched.
    BAK=0
    copy_tree() {
      local S="$1" D="$2" f rel
      mkdir -p "$D"
      while IFS= read -r f || [ -n "$f" ]; do
        rel="${f#"$S"/}"; mkdir -p "$D/$(dirname "$rel")"
        if [ -f "$D/$rel" ] && ! cmp -s "$f" "$D/$rel"; then cp "$D/$rel" "$D/$rel.bak"; BAK=$((BAK+1)); fi
        cp "$f" "$D/$rel"
      done <<EOF_FILES
$(find "$S" -type f | grep -v '/\.DS_Store$')
EOF_FILES
    }
    copy_tree "$HERE/.claude/agents" "$TARGET/.claude/agents"
    copy_tree "$HERE/.claude/skills" "$TARGET/.claude/skills"
    copy_tree "$HERE/.claude/hooks"  "$TARGET/.claude/hooks"
    install_rules "$TARGET"
    cp "$HERE/scripts/inventory.txt" "$TARGET/.claude/skills/harness-doctor/scripts/inventory.txt"   # the doctor reads it from here when scripts/ is absent
    install_settings "$TARGET"
    for d in protocol guardrails context loop stack repos; do copy_tree "$HERE/harness/$d" "$TARGET/harness/$d"; done
    # Files a project customizes are never overwritten: a newer harness copy lands next to them as .harness.new
    for f in restrictions/critical-actions.txt restrictions/RESTRICTIONS.md models/routing.yaml models/MODEL-ROUTING.md; do
      mkdir -p "$TARGET/harness/$(dirname "$f")"
      if [ -f "$TARGET/harness/$f" ] && ! cmp -s "$HERE/harness/$f" "$TARGET/harness/$f"; then
        cp "$HERE/harness/$f" "$TARGET/harness/$f.harness.new"; echo "  kept your harness/$f — the new version is beside it as $f.harness.new (merge, then delete it)"
      else cp "$HERE/harness/$f" "$TARGET/harness/$f"; fi
    done
    # Templates only (never the workspace's own project specs); the lessons log belongs to the project.
    mkdir -p "$TARGET/harness/specs/projects" "$TARGET/harness/feedback"
    cp "$HERE"/harness/specs/TEMPLATE-*.md "$TARGET/harness/specs/"
    [ -f "$TARGET/harness/specs/projects/README.md" ] || cp "$HERE/harness/specs/projects/README.md" "$TARGET/harness/specs/projects/"
    cp "$HERE/harness/feedback/RETRO-TEMPLATE.md" "$TARGET/harness/feedback/"
    [ -f "$TARGET/harness/feedback/LESSONS.md" ] || sed -n '1,/^## /p' "$HERE/harness/feedback/LESSONS.md" | sed '$d' > "$TARGET/harness/feedback/LESSONS.md"
    mkdir -p "$TARGET/harness/state"
    echo embedded > "$TARGET/harness/.install-mode"   # read by hooks and the doctor (inventory scope)
    cp "$HERE/harness/README.md" "$TARGET/harness/README.md"
    [ -f "$TARGET/harness/state/PROGRESS.md" ] || cp "$HERE/harness/state/PROGRESS.md" "$TARGET/harness/state/"
    [ -f "$TARGET/harness/state/DECISIONS.md" ] || printf '# Decisions (ADR-lite log)\n' > "$TARGET/harness/state/DECISIONS.md"
    if [ -f "$TARGET/CONSTITUTION.md" ] && ! cmp -s "$HERE/CONSTITUTION.md" "$TARGET/CONSTITUTION.md"; then
      cp "$TARGET/CONSTITUTION.md" "$TARGET/CONSTITUTION.md.bak"; BAK=$((BAK+1)); fi
    cp "$HERE/CONSTITUTION.md" "$TARGET/CONSTITUTION.md"
    # Router: a CLAUDE.md that already is the harness router (imports the Constitution) is updated in place — re-running
    # --into is how embedded installs upgrade. Any other CLAUDE.md is the project's own: the router goes beside it.
    backup_router() { [ -f "$1" ] && ! cmp -s "$HERE/CLAUDE.md" "$1" && { cp "$1" "$1.bak"; BAK=$((BAK+1)); }; cp "$HERE/CLAUDE.md" "$1"; }   # an edited router is kept as .bak
    if [ -f "$TARGET/CLAUDE.md" ] && ! grep -q '^@CONSTITUTION.md' "$TARGET/CLAUDE.md"; then
      backup_router "$TARGET/CLAUDE.harness.md"
      grep -q '^@CLAUDE.harness.md' "$TARGET/CLAUDE.md" && echo "  CLAUDE.md exists and imports CLAUDE.harness.md — router updated" \
        || echo "  CLAUDE.md exists — harness router written as CLAUDE.harness.md; add the line '@CLAUDE.harness.md' to your CLAUDE.md"
    else
      if [ -f "$TARGET/CLAUDE.harness.md" ]; then backup_router "$TARGET/CLAUDE.harness.md"; else backup_router "$TARGET/CLAUDE.md"; fi
    fi
    [ "$BAK" -gt 0 ] && echo "  $BAK file(s) you had changed were saved as *.bak before being updated (diff, merge, then delete the .bak files)"
    install_gitignore "$TARGET"
    chmod +x "$TARGET"/.claude/hooks/*.sh "$TARGET"/.claude/skills/harness-doctor/scripts/validate.sh
    echo "Done. Open Claude Code in $TARGET and run /harness-doctor, then /protocol start <slug> \"<brief>\". Your permission mode was left unchanged."
    ;;
  --scaffold)
    DIR="${2:-}"; SLUG="${3:-}"
    [ -n "$DIR" ] || { echo "--scaffold needs a target directory and a project slug: scripts/install.sh --scaffold <dir> <slug>"; exit 1; }
    [ -n "$SLUG" ] || { echo "--scaffold: project slug missing (e.g. orders-api): scripts/install.sh --scaffold \"$DIR\" <slug>"; exit 1; }
    case "$SLUG" in *[!A-Za-z0-9._-]*|.*) echo "--scaffold: slug '$SLUG' may only contain letters, digits, '.', '_' and '-' and must not start with '.'"; exit 1 ;; esac
    mkdir -p "$DIR"
    [ -z "$(ls -A "$DIR" 2>/dev/null)" ] || { echo "--scaffold: $DIR is not empty — the scaffold only writes into a new or empty directory (it would overwrite README.md, CLAUDE.md, .gitignore)"; exit 1; }
    cp -R "$HERE/templates/project-scaffold/." "$DIR/"
    sed -i.bak "s/<slug>/$SLUG/g; s/<project-name>/$SLUG/g" "$DIR/CLAUDE.md" "$DIR/README.md" && rm -f "$DIR/CLAUDE.md.bak" "$DIR/README.md.bak"
    [ -n "${CLAUDE_PLUGIN_ROOT:-}" ] || mkdir -p "$HERE/harness/specs/projects/$SLUG"   # not inside a plugin cache
    echo "Scaffolded $DIR (slug $SLUG): CLAUDE.md pointer, README.md, .env.example, .gitignore, docs/adr/."
    echo "Specs: workspace mode writes them to $HERE/harness/specs/projects/$SLUG/;"
    echo "       plugin or embedded mode creates $DIR/harness/specs/projects/$SLUG/ on /protocol start."
    ;;
  --plugin)
    cat <<EOF
# 0) From GitHub — no clone needed (Claude Code 2.1.292+; pin a release with #v1.1.0 on marketplace add):
claude plugin install it-engine-lab --marketplace isaialejandro/it-engine-lab
#    or: claude plugin marketplace add isaialejandro/it-engine-lab && claude plugin install it-engine-lab@it-engine-lab-marketplace
#
# From THIS local copy (development; loaded in place, edits are live):
# 1) Validate both manifests (the marketplace, then the plugin itself):
claude plugin validate "$HERE"
claude plugin validate "$HERE/.claude-plugin/plugin.json"
#    Expected: both pass. The plugin.json warning "CLAUDE.md at the plugin root is not loaded as project
#    context" is by design: plugins never load CLAUDE.md, so the harness injects the router + Constitution
#    itself at SessionStart (hook session-context.sh) whenever the project does not load them already.
# 2) Register this folder as a local marketplace and install (loaded in place: edits here are live):
claude plugin marketplace add "$HERE"
claude plugin install it-engine-lab@it-engine-lab-marketplace
# 3) In any project: skills are /it-engine-lab:<name> (e.g. /it-engine-lab:protocol, /it-engine-lab:harness-doctor),
#    sub-agents are it-engine-lab:<name>. Hooks run everywhere the plugin is enabled; project artifacts
#    (harness/state, harness/specs/projects) are created in the project by /it-engine-lab:protocol start.
# 4) What a plugin CANNOT carry: permission rules (allow/ask/deny), env defaults and the path-scoped rules
#    (.claude/rules/*.md). Copy them once per project (also adds the .gitignore entries; your model choice is untouched):
bash "$HERE/scripts/install.sh" --settings-into /path/to/your/repo
# Note: do not enable the plugin inside the harness repository itself (its hooks would run twice).
EOF
    ;;
  --settings-into)
    TARGET="${2:-}"; [ -n "$TARGET" ] && [ -d "$TARGET" ] || { echo "target directory required"; exit 1; }
    TARGET="$(cd "$TARGET" && pwd)"
    echo "Setting up $TARGET for the IT Engine Lab plugin (permissions, env, path-scoped rules, .gitignore) — hooks omitted because the plugin runs them"
    install_settings "$TARGET" --no-hooks
    install_rules "$TARGET"
    install_gitignore "$TARGET"
    echo "Done. Start a new Claude Code session in $TARGET; /it-engine-lab:harness-doctor should report the project as set up."
    ;;
  *) usage ;;
esac
