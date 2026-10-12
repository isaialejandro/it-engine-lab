#!/usr/bin/env bash
# IT Harness — installation validator (also used by scripts/test-hooks.sh, scripts/repair.sh and CI).
# Usage: bash .claude/skills/harness-doctor/scripts/validate.sh [harness-root] [--report]
#   default   full PASS/WARN/FAIL listing; exit 1 when anything FAILs (for CI, install.sh --check, repair.sh)
#   --report  compact: FAIL and WARN lines plus the summary, and ALWAYS exit 0. This is the form the
#             /harness-doctor skill injects with !`…`: a non-zero exit there aborts the whole skill.
# Portable: bash 3.2+ (macOS) and Linux; jq preferred.
set -u
ROOT=""; REPORT=0
for arg in "$@"; do
  case "$arg" in --report) REPORT=1 ;; *) ROOT="$arg" ;; esac
done
# The harness root is where this script lives (.claude/skills/harness-doctor/scripts/ -> root). That is
# the repo in workspace mode, the plugin directory in plugin mode and the host repo in embedded mode;
# CLAUDE_PROJECT_DIR is deliberately not used — in plugin mode it is the user's project, not the harness.
[ -n "$ROOT" ] || ROOT="$(cd "$(dirname "$0")/../../../.." && pwd)"
PROJ="${CLAUDE_PROJECT_DIR:-$PWD}"   # plugin mode: the user's project (the skill runs in the session's cwd)
cd "$ROOT" || { echo "FAIL cannot cd to $ROOT"; exit $((1-REPORT)); }
# hook_scripts <json> -> the hook script basenames registered in a settings/hooks file (arguments stripped, deduplicated)
hook_scripts() { jq -r '.hooks | to_entries[] | .value[]? | .hooks[]? | select(.type == "command") | .command' "$1" 2>/dev/null | sed -E 's/.*\/([A-Za-z0-9_.-]+\.sh).*/\1/' | sort -u; }
PASS=0; FAIL=0; WARN=0
ok()   { PASS=$((PASS+1)); [ "$REPORT" -eq 1 ] || echo "PASS $1"; }
bad()  { FAIL=$((FAIL+1)); echo "FAIL $1"; }
warn() { WARN=$((WARN+1)); echo "WARN $1"; }
have() { command -v "$1" >/dev/null 2>&1; }
MODE="$(head -1 harness/.install-mode 2>/dev/null || true)"; [ -n "$MODE" ] || MODE=workspace
[ -n "${CLAUDE_PLUGIN_ROOT:-}" ] && MODE=plugin
# The /harness-doctor skill (--report) runs in the session's cwd; when that is not the harness root, the
# harness is loaded as a plugin into another project (skill shells do not receive CLAUDE_PLUGIN_ROOT).
[ "$REPORT" -eq 1 ] && [ "$PROJ" != "$ROOT" ] && [ ! -f "$PROJ/harness/.install-mode" ] && MODE=plugin

echo "== IT Harness doctor @ $ROOT (mode: $MODE) =="

# ---------------------------------------------------------------- inventory (exists AND non-empty)
# An empty hook exits 0 and blocks nothing; an empty SKILL.md gives the role no knowledge.
# Lines tagged "[ws] " are workspace/plugin-only files, skipped in embedded mode.
INV=scripts/inventory.txt; [ -s "$INV" ] || INV=.claude/skills/harness-doctor/scripts/inventory.txt
if [ -s "$INV" ]; then
  inv_total=0; inv_missing=0; inv_empty=0
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in ''|'#'*) continue ;; esac
    case "$line" in '[ws] '*) [ "$MODE" = embedded ] && continue; line="${line#\[ws\] }" ;; esac
    inv_total=$((inv_total+1))
    if [ ! -e "$line" ]; then inv_missing=$((inv_missing+1)); echo "FAIL missing $line"
    elif [ ! -s "$line" ]; then inv_empty=$((inv_empty+1)); echo "FAIL empty   $line"
    fi
  done < "$INV"
  FAIL=$((FAIL+inv_missing+inv_empty))
  if [ "$inv_missing" -eq 0 ] && [ "$inv_empty" -eq 0 ]; then ok "inventory: $inv_total/$inv_total required files present and non-empty"
  else echo "FAIL inventory: $inv_missing missing, $inv_empty empty of $inv_total — run: bash scripts/repair.sh (see its output for how to restore)"; fi
else
  bad "inventory file missing ($INV) — cannot verify completeness; restore the harness from git or the release bundle"
fi

# ---------------------------------------------------------------- router (CLAUDE.md, or CLAUDE.harness.md when embedded beside an existing CLAUDE.md)
ROUTER=CLAUDE.md; [ -f CLAUDE.harness.md ] && ROUTER=CLAUDE.harness.md
if [ -f "$ROUTER" ]; then
  n=$(wc -l < "$ROUTER" | tr -d ' '); [ "$n" -le 200 ] && ok "$ROUTER is $n lines (<=200)" || warn "$ROUTER is $n lines (>200: adherence drops)"
  grep -q '^@CONSTITUTION.md' "$ROUTER" && ok "$ROUTER imports CONSTITUTION.md" || warn "$ROUTER does not import CONSTITUTION.md"
  if [ "$ROUTER" = CLAUDE.harness.md ]; then
    grep -q '^@CLAUDE.harness.md' CLAUDE.md 2>/dev/null && ok "CLAUDE.md imports CLAUDE.harness.md (router loads)" || bad "CLAUDE.md does not import the harness router — add a line '@CLAUDE.harness.md' to CLAUDE.md, otherwise none of the always-on rules load"
  fi
fi

# ---------------------------------------------------------------- settings.json: syntax, schema shape, hook wiring
KNOWN_EVENTS="SessionStart SessionEnd UserPromptSubmit PreToolUse PostToolUse PostToolUseFailure PermissionRequest PermissionDenied Notification Stop StopFailure SubagentStart SubagentStop PreCompact PostCompact Elicitation ElicitationResult ConfigChange WorktreeCreate WorktreeRemove InstructionsLoaded TaskCreated TaskCompleted Setup CwdChanged FileChanged TeammateIdle"
if [ -s .claude/settings.json ]; then
  if have jq; then
    if jq -e . .claude/settings.json >/dev/null 2>&1; then
      ok "settings.json is valid JSON"
      # Keys Claude Code does not read — silently ignored, so the harness would run unprotected.
      for pair in "permission_mode:permissions.defaultMode" "acceptEdits:permissions.defaultMode=acceptEdits" "effort:effortLevel" "environment:env" "allow:permissions.allow" "ask:permissions.ask" "deny:permissions.deny" "permissionMode:permissions.defaultMode"; do
        k="${pair%%:*}"; fix="${pair#*:}"
        jq -e --arg k "$k" 'has($k)' .claude/settings.json >/dev/null 2>&1 && bad "settings.json: top-level \"$k\" is not a Claude Code setting (ignored) — use $fix"
      done
      mode=$(jq -r '.permissions.defaultMode // empty' .claude/settings.json); [ -n "$mode" ] && ok "permissions.defaultMode=$mode" || warn "no permissions.defaultMode"
      for sec in allow ask deny; do
        cnt=$(jq -r --arg s "$sec" '.permissions[$s] // [] | length' .claude/settings.json)
        badrules=$(jq -r --arg s "$sec" '.permissions[$s] // [] | map(select(test("^[A-Za-z]+(\\(.*\\))?$") | not)) | length' .claude/settings.json)
        [ "$badrules" -eq 0 ] && ok "permissions.$sec: $cnt rules in Tool(pattern) syntax" || bad "permissions.$sec: $badrules rules are not in Tool(pattern) syntax (e.g. Read(./.env), Bash(git push *))"
      done
      # hooks: event -> [ { matcher?, hooks: [ { type, command } ] } ]
      if jq -e '.hooks' .claude/settings.json >/dev/null 2>&1; then
        SHAPE_FILTER='
          [ .hooks | to_entries[]
            | select(
                (.value | type) != "array"
                or ( [ .value[] | select( (. | type) != "object" or (.hooks | type) != "array"
                                          or ( [ .hooks[] | select(.type == null or (.type == "command" and .command == null)) ] | length ) > 0 ) ]
                     | length ) > 0 )
            | .key ] | join(" ")'
        if shape_bad=$(jq -r "$SHAPE_FILTER" .claude/settings.json 2>/dev/null); then
          [ -z "$shape_bad" ] && ok "hooks block has the Claude Code shape (event -> matchers -> hooks[{type,command}])" || bad "hooks block malformed for: $shape_bad — expected event -> [ {matcher, hooks:[{type:\"command\", command}]} ]"
        else
          bad "hooks block could not be inspected (jq error) — check .hooks is an object of event -> array"
        fi
        for ev in $(jq -r '.hooks | keys[]' .claude/settings.json); do
          case " $KNOWN_EVENTS " in *" $ev "*) ;; *) bad "hooks: \"$ev\" is not a hook event (would never fire); valid: $KNOWN_EVENTS" ;; esac
        done
        for h in $(hook_scripts .claude/settings.json); do
          if [ -s ".claude/hooks/$h" ]; then ok "hook wired and present: .claude/hooks/$h"
          else bad "hook wired but missing/empty: .claude/hooks/$h"; fi
        done
        nb=$(jq -r '.hooks | to_entries[] | .value[]? | .hooks[]? | select(.type == "command") | .command' .claude/settings.json | grep -vc '^bash "\$CLAUDE_PROJECT_DIR/')
        [ "$nb" -eq 0 ] && ok "settings.json hook commands are 'bash \"\$CLAUDE_PROJECT_DIR/...\"' (no exec bit needed; spaces safe)" \
          || bad "settings.json: $nb hook command(s) not in the form bash \"\$CLAUDE_PROJECT_DIR/.claude/hooks/<name>.sh\" — a lost exec bit or a path with spaces silently disables them"
      else
        warn "settings.json has no hooks block"
      fi
    else
      bad "settings.json is not valid JSON"
    fi
  elif have python3; then
    python3 -c 'import json; json.load(open(".claude/settings.json"))' 2>/dev/null && ok "settings.json is valid JSON (install jq for schema checks)" || bad "settings.json is not valid JSON"
  fi
fi

# ---------------------------------------------------------------- hook scripts
for h in .claude/hooks/*.sh; do
  [ -f "$h" ] || continue
  [ -s "$h" ] || { bad "empty hook $h"; continue; }
  bash -n "$h" 2>/dev/null && ok "syntax $h" || bad "syntax error $h"
  # mode bits, not test -x: as root or on some mounts test -x says yes for a 644 file
  [ -n "$(find "$h" -maxdepth 0 -perm -u+x 2>/dev/null)" ] && ok "executable $h" || warn "not executable (hooks still run via bash; scripts/repair.sh restores the bit): $h"
  grep -q $'\r' "$h" && bad "CRLF line endings in $h (breaks the shebang) — run scripts/repair.sh"
  have shellcheck && { shellcheck -S warning -x "$h" >/dev/null 2>&1 && ok "shellcheck $h" || warn "shellcheck warnings in $h"; }
done
if have jq; then :
elif have python3; then warn "jq not installed: hooks fall back to python3 (slower); scripts/test-hooks.sh needs jq"
else bad "neither jq nor python3 installed: the guard hooks cannot read their input and run FAIL-CLOSED (every command and edit asks) — install jq: brew install jq | apt install jq"; fi

# ---------------------------------------------------------------- skills
for s in .claude/skills/*/SKILL.md; do
  [ -f "$s" ] || continue
  name=$(basename "$(dirname "$s")")
  [ -s "$s" ] || { bad "skill $name: SKILL.md is empty"; continue; }
  head -1 "$s" | grep -q '^---$' || bad "no frontmatter: $s"
  grep -q '^description:' "$s" && ok "skill $name has description" || bad "skill $name lacks description"
  d=$(grep -m1 '^description:' "$s" | cut -c14- | wc -c | tr -d ' '); [ "$d" -le 1536 ] || warn "skill $name description >1536 chars (truncated in listing)"
  n=$(wc -l < "$s" | tr -d ' '); [ "$n" -le 500 ] || warn "skill $name SKILL.md is $n lines (>500)"
  # Dynamic context injection (!`cmd`) runs at skill load with NO permission prompt: every subcommand
  # must match an allow rule or the skill aborts ("Shell command permission check failed"). The skill
  # must pre-approve its own commands with allowed-tools, and the command must exit 0.
  if grep -qE '(^|[[:space:]])!`' "$s"; then
    if grep -q '^allowed-tools:' "$s"; then ok "skill $name pre-approves its !\`…\` injections (allowed-tools)"
    else bad "skill $name injects shell commands with !\`…\` but has no allowed-tools frontmatter — the skill aborts unless every subcommand matches a global allow rule"; fi
    grep -oE '!`[^`]*`' "$s" | grep -qE '\|\|? |&& |; ' && warn "skill $name: an injected command is compound (|, &&, ;) — every part needs its own allow rule"
  fi
done

# ---------------------------------------------------------------- agents
for a in .claude/agents/*.md; do
  [ -f "$a" ] || continue
  name=$(basename "$a" .md)
  [ -s "$a" ] || { bad "agent $name: file is empty"; continue; }
  grep -q "^name: $name" "$a" && ok "agent $name name matches file" || warn "agent $name: frontmatter name differs from file name"
  grep -q '^description:' "$a" || bad "agent $name lacks description"
  grep -Eq '^model: (haiku|sonnet|opus|fable|inherit|claude-)' "$a" || warn "agent $name has no explicit model"
done

# ---------------------------------------------------------------- rules
for r in .claude/rules/*.md; do
  [ -f "$r" ] || continue
  [ -s "$r" ] || { bad "rule $(basename "$r") is empty"; continue; }
  head -1 "$r" | grep -q '^---$' && grep -q '^paths:' "$r" && ok "rule $(basename "$r") is path-scoped" || warn "rule $(basename "$r") is unscoped (loads every session)"
done

# ---------------------------------------------------------------- routing.yaml / PROGRESS.md frontmatter
# routing.yaml is read by Claude (planner, /route, sdd-tasks), not parsed by any harness code, so no
# YAML library is required at runtime. Structure is checked without a parser; syntax is checked with
# whichever parser exists (PyYAML, or the Ruby that ships with macOS) and otherwise reported as optional.
RY=harness/models/routing.yaml
if [ -s "$RY" ]; then
  miss=""
  for k in version tiers rules escalation subagent_defaults session_defaults; do grep -q "^$k:" "$RY" || miss="$miss $k"; done
  [ -z "$miss" ] && ok "routing.yaml has the required sections" || bad "routing.yaml missing sections:$miss"
  for t in T0 T1 T2 T3; do grep -qE "^  $t:" "$RY" || warn "routing.yaml: tier $t is not defined under tiers:"; done
  grep -qE '^  - id: default' "$RY" && ok "routing.yaml has a catch-all 'default' rule" || warn "routing.yaml: no rule with id 'default' (first match wins; add a catch-all last)"
  yaml_rc=2; yaml_tool=""
  if have python3 && python3 -c 'import yaml' >/dev/null 2>&1; then
    yaml_tool="python3 (PyYAML)"; python3 -c 'import sys, yaml; list(yaml.parse(open(sys.argv[1])))' "$RY" >/dev/null 2>&1; yaml_rc=$?
  elif have ruby; then
    yaml_tool="ruby (Psych)"; ruby -ryaml -e 'YAML.parse_stream(File.read(ARGV[0]))' "$RY" >/dev/null 2>&1; yaml_rc=$?
  fi
  case "$yaml_rc" in
    0) ok "routing.yaml YAML syntax OK ($yaml_tool)" ;;
    2) warn "routing.yaml syntax not checked: no YAML parser on this machine. Optional — the harness does not need one at runtime; to enable the check: brew install yamllint (recommended) or pipx/pip install pyyaml" ;;
    *) bad "routing.yaml has a YAML syntax error (checked with $yaml_tool) — open the file at the line the parser reports" ;;
  esac
else
  bad "harness/models/routing.yaml missing or empty"
fi
if [ -s harness/state/PROGRESS.md ]; then
  for k in project slug phase phase_status next updated; do
    grep -q "^$k:" harness/state/PROGRESS.md && ok "PROGRESS.md has $k" || bad "PROGRESS.md missing key $k"
  done
else
  bad "harness/state/PROGRESS.md missing or empty — run scripts/repair.sh"
fi

# ---------------------------------------------------------------- critical-actions.txt format and regex validity
if [ -s harness/restrictions/critical-actions.txt ]; then
  bad_lines=0
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in ''|'#'*) continue ;; esac
    case "$line" in *" ::: "*) ;; *) bad_lines=$((bad_lines+1)); continue ;; esac
    rest="${line#* ::: }"; pattern="${rest% ::: *}"
    printf '' | grep -Eiq -- "$pattern" 2>/dev/null; rc=$?; [ "$rc" -le 1 ] || bad_lines=$((bad_lines+1))
  done < harness/restrictions/critical-actions.txt
  [ "$bad_lines" -eq 0 ] && ok "critical-actions.txt: all lines parse" || bad "critical-actions.txt: $bad_lines malformed/invalid-regex lines"
fi

# ---------------------------------------------------------------- hooks wired identically in both modes
# .claude/settings.json wires the hooks for workspace/embedded mode; .claude/hooks/hooks.json for plugin
# mode. A hook present in one and not the other silently protects only one of the two.
if have jq && [ -s .claude/settings.json ] && [ -s .claude/hooks/hooks.json ]; then
  a=$(hook_scripts .claude/settings.json | tr '\n' ' ')
  b=$(hook_scripts .claude/hooks/hooks.json | tr '\n' ' ')
  [ "$a" = "$b" ] && ok "settings.json and hooks.json wire the same hook scripts" || bad "hook wiring differs — settings.json: [$a] hooks.json: [$b]"
  ea=$(jq -r '.hooks | keys | join(" ")' .claude/settings.json); eb=$(jq -r '.hooks | keys | join(" ")' .claude/hooks/hooks.json)
  [ "$ea" = "$eb" ] && ok "settings.json and hooks.json cover the same events" || warn "hook events differ — settings.json: [$ea] hooks.json: [$eb]"
  jq -r '.hooks | to_entries[] | .value[]? | .hooks[]? | .command' .claude/hooks/hooks.json | grep -vq '^bash "\${CLAUDE_PLUGIN_ROOT}/' \
    && bad "hooks.json: every command must be bash \"\${CLAUDE_PLUGIN_ROOT}/.claude/hooks/<name>.sh\" (no exec bit needed; spaces safe)" \
    || ok "hooks.json commands are 'bash \"\${CLAUDE_PLUGIN_ROOT}/...\"' (no exec bit needed; spaces safe)"
fi
# The plugin-mode SessionStart hooks must carry the router + Constitution (a plugin cannot load CLAUDE.md), in
# THREE registrations: Claude Code caps each hook's stdout at 10,000 characters and shows the model only a
# 2 KB preview of anything longer — one block silently dropped the whole Constitution.
if have jq && [ -s .claude/hooks/hooks.json ] && [ -s .claude/hooks/session-context.sh ]; then
  parts=$(jq -r '.hooks.SessionStart[]?.hooks[]?.command' .claude/hooks/hooks.json | grep 'session-context.sh' | sed -E 's/.*session-context\.sh" ?//' | sort | tr '\n' ' ')
  [ "$parts" = "constitution governance state " ] && ok "hooks.json registers session-context.sh three times (governance, constitution, state)" \
    || bad "hooks.json SessionStart must register session-context.sh with the arguments governance, constitution and state (got: [$parts]) — one block exceeds Claude Code's 10,000-char hook-output cap"
  sp=$(jq -r '.hooks.SessionStart[]?.hooks[]?.command' .claude/settings.json 2>/dev/null | grep -c 'session-context.sh" state')
  [ "$sp" -eq 1 ] && ok "settings.json registers the session-context.sh state part" || warn "settings.json should register 'session-context.sh\" state' once (workspace/embedded print only the state part)"
  # Measure the real output of each plugin-mode block against a project that does not load the router.
  SIM="$(mktemp -d 2>/dev/null || echo /tmp/it-harness-sim.$$)"; mkdir -p "$SIM/p" "$SIM/d"; printf '# some app\n' > "$SIM/p/CLAUDE.md"
  for part in governance constitution; do
    n=$(printf '{"source":"startup"}' | CLAUDE_PLUGIN_ROOT="$ROOT" CLAUDE_PROJECT_DIR="$SIM/p" CLAUDE_PLUGIN_DATA="$SIM/d" bash .claude/hooks/session-context.sh "$part" 2>/dev/null | wc -m | tr -d ' ')
    if [ "$n" -gt 9500 ]; then bad "plugin mode: session-context.sh $part prints $n chars — over 9,500 it risks Claude Code's 10,000-char cap (the model would see a 2 KB preview); shorten CLAUDE.md / CONSTITUTION.md or split further"
    elif [ "$n" -lt 500 ]; then bad "plugin mode: session-context.sh $part printed only $n chars — the router/Constitution are not being injected"
    else ok "plugin mode: session-context.sh $part prints $n chars (< 9,500 cap guard)"; fi
  done
  rm -rf "$SIM" 2>/dev/null || true
fi

# ---------------------------------------------------------------- plugin mode: is the PROJECT set up?
# A plugin carries skills, agents and hooks, never permission rules, env or path-scoped rules; those are
# copied once per project by install.sh --settings-into. Reported when the doctor runs inside a project.
if [ "$MODE" = plugin ] && [ -n "$PROJ" ] && [ "$PROJ" != "$ROOT" ]; then
  if grep -q '"IT_HARNESS_' "$PROJ/.claude/settings.json" 2>/dev/null; then ok "project $PROJ has the harness permissions/env (settings.json)"
  else warn "project $PROJ has no harness permissions yet — only the hooks enforce the Constitution. Run once: bash \"$ROOT/scripts/install.sh\" --settings-into \"$PROJ\""; fi
  rt=0; rp=0; for r in .claude/rules/*.md; do [ -f "$r" ] || continue; rt=$((rt+1)); [ -f "$PROJ/.claude/rules/$(basename "$r")" ] && rp=$((rp+1)); done
  [ "$rp" -eq "$rt" ] && ok "project has the $rt path-scoped rules" || warn "project has $rp of $rt path-scoped rules (language/IaC rules do not load from a plugin) — same command as above copies them"
fi

# ---------------------------------------------------------------- plugin manifests (workspace/plugin mode)
if [ "$MODE" != embedded ] && [ -s .claude-plugin/plugin.json ] && have jq; then
  if jq -e . .claude-plugin/plugin.json >/dev/null 2>&1; then
    ok "plugin.json valid JSON"
    [ -n "$(jq -r '.version // empty' .claude-plugin/plugin.json)" ] && ok "plugin.json has a version" || warn "plugin.json has no version (users are not pinned to a release)"
    for pth in $(jq -r '[.skills[]?, .agents[]?, (.hooks | if type=="string" then . else empty end)] | .[]' .claude-plugin/plugin.json); do
      [ -e "$pth" ] && ok "plugin.json path exists: $pth" || bad "plugin.json path missing: $pth"
    done
    ma=$(jq -r '.agents[]?' .claude-plugin/plugin.json | sed 's/.*\///; s/\.md$//' | sort | tr '\n' ' ')
    fa=$(ls .claude/agents/*.md 2>/dev/null | sed 's/.*\///; s/\.md$//' | sort | tr '\n' ' ')
    [ "$ma" = "$fa" ] && ok "plugin.json lists every agent in .claude/agents/" || bad "plugin.json agents [$ma] differ from .claude/agents/ [$fa]"
    [ -f CLAUDE.md ] && ok "note: 'CLAUDE.md at the plugin root is not loaded' from claude plugin validate is expected — the router is injected by session-context.sh in plugin mode"
  else
    bad "plugin.json invalid JSON"
  fi
  if [ -s .claude-plugin/marketplace.json ]; then
    jq -e . .claude-plugin/marketplace.json >/dev/null 2>&1 && ok "marketplace.json valid JSON" || bad "marketplace.json invalid JSON"
    [ -n "$(jq -r '.description // .metadata.description // empty' .claude-plugin/marketplace.json)" ] && ok "marketplace.json has a description" || warn "marketplace.json has no description (claude plugin validate warns)"
    src=$(jq -r '.plugins[0].source // empty' .claude-plugin/marketplace.json)
    case "$src" in ./*|.) ok "marketplace.json plugin source is a relative path ($src)" ;; *) warn "marketplace.json plugin source '$src' is not a relative path; local installs need ./" ;; esac
  fi
fi

echo "== summary: $PASS pass, $WARN warn, $FAIL fail =="
if [ "$REPORT" -eq 1 ]; then
  [ "$FAIL" -eq 0 ] && echo "OK: no failures. Full listing: bash scripts/install.sh --check" || echo "ACTION: $FAIL failure(s) above. Missing/empty files: bash scripts/repair.sh — other items: fix as described, then re-run /harness-doctor"
  exit 0
fi
[ "$FAIL" -eq 0 ]
