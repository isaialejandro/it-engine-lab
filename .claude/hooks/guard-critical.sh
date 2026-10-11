#!/usr/bin/env bash
# IT Harness — PreToolUse(Bash) guard for critical / irreversible actions (Constitution Art. III & IV).
# Reads harness/restrictions/critical-actions.txt: lines "deny ::: <ERE> ::: <reason>" or "ask ::: <ERE> ::: <reason>".
# deny  -> the command is cancelled and the reason is fed back to Claude.
# ask   -> the user sees the permission prompt even if an allow rule would have auto-approved it.
# Also detects production contexts (kubectl/aws/az/terraform) and inline secrets.
# Exit 0 with no output = no opinion (normal permission flow applies).
set -u
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

INPUT="$(cat)"
# Fail closed: without a JSON parser the command cannot be inspected, so it must not pass silently.
hk_have_json_parser || { hk_pretool_decision ask "$HK_NO_PARSER_MSG"; exit 0; }
CMD="$(hk_json_get "$INPUT" .tool_input.command)"
[ -n "$CMD" ] || exit 0
ONE_LINE="$(printf '%s' "$CMD" | tr '\n' ' ')"

DENY_REASONS=""
ASK_REASONS=""
add_deny() { DENY_REASONS="${DENY_REASONS}${DENY_REASONS:+; }$1"; }
add_ask()  { ASK_REASONS="${ASK_REASONS}${ASK_REASONS:+; }$1"; }

# 1) Policy file ------------------------------------------------------------------------------
if [ -f "$HK_RESTRICTIONS" ]; then
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in ''|'#'*) continue ;; esac
    case "$line" in *" ::: "*) ;; *) continue ;; esac
    decision="${line%% ::: *}"; rest="${line#* ::: }"; pattern="${rest% ::: *}"; reason="${rest##* ::: }"
    [ -n "$pattern" ] || continue
    if hk_matches "$ONE_LINE" "$pattern"; then
      case "$decision" in
        deny) add_deny "$reason" ;;
        ask)  add_ask "$reason" ;;
      esac
    fi
  done < "$HK_RESTRICTIONS"
fi

# 2) Production context detection -------------------------------------------------------------
PROD="${IT_HARNESS_PROD_PATTERNS:-prod|production|prd|live}"
if hk_matches "$ONE_LINE" '(^|[;&| ])(kubectl|helm|kustomize)([ ]|$)'; then
  if hk_matches "$ONE_LINE" "--(context|kube-context)[= ]+[^ ]*($PROD)"; then
    add_ask "command targets a production kube context"
  elif hk_matches "$ONE_LINE" '(apply|delete|rollout|scale|patch|replace|edit|install|upgrade|uninstall|exec|drain|cordon|taint)' \
       && hk_have kubectl; then
    CTX="$(kubectl config current-context 2>/dev/null || true)"
    if [ -n "$CTX" ] && hk_matches "$CTX" "$PROD"; then
      add_ask "current kube context '$CTX' looks like production"
    fi
  fi
fi
if hk_matches "$ONE_LINE" '(^|[;&| ])aws ' && hk_matches "$ONE_LINE" "--profile[= ]+[^ ]*($PROD)"; then
  add_ask "AWS profile looks like production"
fi
if hk_matches "$ONE_LINE" '(^|[;&| ])az ' && hk_matches "$ONE_LINE" "--subscription[= ]+[^ ]*($PROD)"; then
  add_ask "Azure subscription looks like production"
fi
if hk_matches "$ONE_LINE" '(^|[;&| ])terraform (apply|destroy|import|taint|state)'; then
  WS="$(terraform workspace show 2>/dev/null || true)"
  if { [ -n "$WS" ] && hk_matches "$WS" "$PROD"; } || hk_matches "$ONE_LINE" "(environments?|envs?|stacks?)/[^ ]*($PROD)"; then
    add_ask "terraform workspace/path looks like production"
  fi
  if hk_matches "$ONE_LINE" 'terraform apply' && ! hk_matches "$ONE_LINE" 'terraform apply( +-[^ ]+)* +[^- ][^ ]*'; then
    add_ask "terraform apply without a saved plan file (run 'terraform plan -out=tfplan' first, then apply the plan)"
  fi
fi

# 3) Secrets hygiene --------------------------------------------------------------------------
if hk_matches "$ONE_LINE" '(AWS_SECRET_ACCESS_KEY|AWS_SESSION_TOKEN|AZURE_CLIENT_SECRET|GITHUB_TOKEN|GH_TOKEN|GITLAB_TOKEN|NPM_TOKEN|PYPI_TOKEN|DATABASE_URL|DB_PASSWORD|[A-Z_]*(PASSWORD|PASSWD|SECRET|API_KEY|APIKEY|PRIVATE_KEY|ACCESS_TOKEN))=[^ $]{6,}'; then
  add_deny "inline secret literal in the command; put it in an env file / secret manager and reference it by name"
fi
if hk_matches "$ONE_LINE" '(^|[;&| ])(cat|less|more|head|tail|bat|strings|base64)[^;&|]*(\.env($|[^.a-z])|\.env\.(local|prod|production|staging|development)|secrets?/|\.pem|\.key($|[ ])|id_rsa|id_ed25519|\.aws/credentials|\.kube/config|kubeconfig|terraform\.tfstate|service-account[^ ]*\.json|credentials\.json)' \
   && ! hk_matches "$ONE_LINE" '\.env\.(example|sample|template)'; then
  add_deny "reading secret material through the shell is not allowed; use .env.example / secret names, or ask the user to provide values via the credentials phase"
fi
if hk_matches "$ONE_LINE" '(^|[;&| ])(printenv|env|set)([ ]*$|[ ]*\|)' ; then
  add_ask "dumping the whole environment may expose secrets"
fi

# 4) Decide -----------------------------------------------------------------------------------
[ -n "$DENY_REASONS$ASK_REASONS" ] && [ "${IT_HARNESS_AUDIT:-1}" = "1" ] && hk_ensure_state
if [ -n "$DENY_REASONS" ]; then
  [ "${IT_HARNESS_AUDIT:-1}" = "1" ] && printf '{"ts":"%s","event":"guard","decision":"deny","cmd":%s,"reason":%s}\n' \
    "$(hk_now)" "$(hk_json_escape "${ONE_LINE:0:300}")" "$(hk_json_escape "$DENY_REASONS")" >> "$HK_AUDIT" 2>/dev/null
  hk_pretool_decision deny "BLOCKED by IT Harness critical-actions policy: $DENY_REASONS. Propose a safe alternative (dry-run, plan, scoped target) and ask the user before anything irreversible."
  exit 0
fi
if [ -n "$ASK_REASONS" ]; then
  [ "${IT_HARNESS_AUDIT:-1}" = "1" ] && printf '{"ts":"%s","event":"guard","decision":"ask","cmd":%s,"reason":%s}\n' \
    "$(hk_now)" "$(hk_json_escape "${ONE_LINE:0:300}")" "$(hk_json_escape "$ASK_REASONS")" >> "$HK_AUDIT" 2>/dev/null
  hk_pretool_decision ask "IT Harness: critical action requires explicit confirmation — $ASK_REASONS"
  exit 0
fi
exit 0
