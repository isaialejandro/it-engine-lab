#!/usr/bin/env bash
# IT Harness — PreToolUse(Edit|Write|MultiEdit|NotebookEdit) file protection (Constitution Art. IV, IX).
# deny: secrets, key material, state files, generated lockfiles, VCS internals.
# ask : Constitution, settings, hooks, policy files and the lessons log (changes to the harness itself).
# Permission rules cover Read/Edit paths; this hook also covers Write, which path rules do not consult.
set -u
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

INPUT="$(cat)"
# Fail closed: without a JSON parser the path cannot be inspected, so the edit must not pass silently.
hk_have_json_parser || { hk_pretool_decision ask "$HK_NO_PARSER_MSG"; exit 0; }
FILE="$(hk_json_get "$INPUT" .tool_input.file_path)"
[ -n "$FILE" ] || FILE="$(hk_json_get "$INPUT" .tool_input.notebook_path)"
[ -n "$FILE" ] || exit 0
FILE="${FILE//\\//}"
LOWER="$(hk_lower "$FILE")"
BASE="$(basename "$LOWER")"

# ---- deny -----------------------------------------------------------------------------------
case "$BASE" in
  .env|.env.local|.env.development|.env.staging|.env.production|.env.prod|.env.test)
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
