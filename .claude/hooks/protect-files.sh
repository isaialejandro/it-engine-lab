#!/usr/bin/env bash
# IT Engine Lab — PreToolUse(Edit|Write|MultiEdit|NotebookEdit) file protection (Constitution Art. IV, IX).
# deny: secrets, key material, state files, generated lockfiles, VCS internals.
# ask : Constitution, settings, hooks, policy files and the lessons log (changes to the harness itself).
# deny: any write by the `evaluator` sub-agent outside acceptance/ and harness/state/eval/.
# Permission rules cover Read/Edit paths; this hook also covers Write, which path rules do not consult.
set -u
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

INPUT="$(cat)"
hk_json_valid "$INPUT" || { hk_pretool_decision ask "IT Engine Lab: the hook received malformed input and cannot inspect the file path"; exit 0; }
# Fail closed: without a JSON parser the path cannot be inspected, so the edit must not pass silently.
hk_have_json_parser || { hk_pretool_decision ask "$HK_NO_PARSER_MSG"; exit 0; }
FILE="$(hk_json_get "$INPUT" .tool_input.file_path)"
[ -n "$FILE" ] || FILE="$(hk_json_get "$INPUT" .tool_input.notebook_path)"
[ -n "$FILE" ] || exit 0
FILE="${FILE//\\//}"
# Normalize: relative paths resolve against the project root; "..", "./" and symlinked directories are resolved
# so that "sub/../.claude/settings.json" is seen as ".claude/settings.json".
case "$FILE" in /*) ;; *) FILE="$HK_ROOT/$FILE" ;; esac
FILE="$(hk_normpath "$FILE")"
_d="$(cd "$(dirname "$FILE")" 2>/dev/null && pwd -P)" && FILE="$_d/$(basename "$FILE")"
HK_ROOT="$(cd "$HK_ROOT" 2>/dev/null && pwd -P || printf '%s' "$HK_ROOT")"   # same physical form as FILE (symlinked roots)
LOWER="$(hk_lower "$FILE")"
BASE="$(basename "$LOWER")"

# ---- deny -----------------------------------------------------------------------------------
case "$BASE" in
  .env.example|.env.sample|.env.template|.env.dist) ;;
  .env|.env.*|.envrc)
    hk_pretool_decision deny "Editing '$FILE' is not allowed: environment files hold secrets. Update .env.example and ask the user to set real values."; exit 0 ;;
  *.pem|*.key|*.p12|*.pfx|*.jks|*.keystore|id_rsa|id_rsa.pub|id_ed25519|id_ed25519.pub|credentials.json|kubeconfig|kubeconfig.yaml|.netrc|.npmrc|.pypirc)
    hk_pretool_decision deny "Editing '$FILE' is not allowed: key material / credential store."; exit 0 ;;
  terraform.tfstate|terraform.tfstate.backup|*.tfstate)
    hk_pretool_decision deny "Editing Terraform state by hand is not allowed. Use 'terraform state' commands (they prompt for confirmation)."; exit 0 ;;
  package-lock.json|pnpm-lock.yaml|yarn.lock|poetry.lock|uv.lock|pipfile.lock|go.sum|cargo.lock|composer.lock|gemfile.lock)
    hk_pretool_decision deny "'$BASE' is generated. Regenerate it with the package manager instead of editing it."; exit 0 ;;
esac
case "$LOWER" in
  */.git/*|*/.terraform/*|*/node_modules/*|*/.venv/*|*/venv/*|*/__pycache__/*|*/.ssh/*|*/.aws/*|*/.azure/*|*/.kube/*|*/.gnupg/*)
    hk_pretool_decision deny "Editing inside '$FILE' is not allowed (VCS internals, tool caches or credential directories)."; exit 0 ;;
  */secrets/*|*/secret/*|*service-account*.json)
    hk_pretool_decision deny "'$FILE' looks like secret material. Secrets never live in files the agent writes."; exit 0 ;;
  */harness/state/.unverified|*/harness/state/audit.jsonl|*/harness/state/last-test-output.log)
    hk_pretool_decision deny "'$FILE' is hook-owned state (verification flag / audit log); it is cleared by running a real check, not by editing."; exit 0 ;;
esac

# ---- evaluator: writes only its own checks and evidence -----------------------------------------
# Plugin sub-agents cannot carry their own hooks or permission mode, so the rule lives here: the
# hook input names the sub-agent (agent_type), and the judge never edits what it judges.
# The scope is anchored at the project root (or one repository under workspace/): a directory that
# merely happens to be called "acceptance" inside product code is not the evaluator's.
AGENT="$(hk_lower "$(hk_json_get "$INPUT" .agent_type)")"
case "$AGENT" in
  evaluator|*:evaluator)
    EV_REL="${LOWER#"$(hk_lower "$HK_ROOT")"/}"; EV_OK=no
    case "$EV_REL" in
      acceptance/*|harness/state/eval/*) EV_OK=yes ;;
      workspace/*) _r="${EV_REL#workspace/}"; _r="${_r#*/}"; case "$_r" in acceptance/*) EV_OK=yes ;; esac ;;
    esac
    case "$LOWER" in "$(hk_lower "$HK_STATE")"/eval/*) EV_OK=yes ;; esac
    [ -L "$FILE" ] && EV_OK=no     # a link inside acceptance/ must not reach a product file
    if [ "$EV_OK" != yes ]; then
      hk_pretool_decision deny "The evaluator writes only under acceptance/ (repeatable checks) and harness/state/eval/ (evidence) at the project root. '$FILE' is product or contract material: report the defect instead of changing it."; exit 0
    fi ;;
esac

# ---- ask (harness governance files) ------------------------------------------------------------
REL="${LOWER#"$(hk_lower "$HK_ROOT")"/}"
case "$REL" in
  constitution.md)
    hk_pretool_decision ask "Amending the Constitution requires explicit confirmation (see its amendment process). Record the change in CHANGELOG.md."; exit 0 ;;
  .claude/settings.json|.claude/settings.local.json|.claude/hooks/*|harness/restrictions/*|.claude-plugin/*)
    hk_pretool_decision ask "Changing guardrails, permissions or hooks requires explicit confirmation."; exit 0 ;;
  harness/feedback/lessons.md)
    hk_pretool_decision ask "LESSONS.md is append-only. Confirm this edit only adds entries at the end."; exit 0 ;;
esac
exit 0
