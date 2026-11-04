#!/usr/bin/env bash
# IT Engine Lab — PreToolUse(Bash) guard for critical / irreversible actions (Constitution Art. III & IV).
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
hk_json_valid "$INPUT" || { hk_pretool_decision ask "IT Engine Lab: the hook received malformed input and cannot inspect the command"; exit 0; }
CMD="$(hk_json_get "$INPUT" .tool_input.command)"
[ -n "$CMD" ] || exit 0
ONE_LINE="$(printf '%s' "$CMD" | tr '\n\t' '  ')"
# Wrappers must not hide a critical action: match the policy against the command and its unwrapped forms.
SCAN="$(hk_expand_cmd "$ONE_LINE")"

DENY_REASONS=""
ASK_REASONS=""
add_deny() { DENY_REASONS="${DENY_REASONS}${DENY_REASONS:+; }$1"; }
add_ask()  { ASK_REASONS="${ASK_REASONS}${ASK_REASONS:+; }$1"; }

# 1) Policy file ------------------------------------------------------------------------------
# Pre-filter: one grep over every pattern at once. Commands that match nothing (the common case) skip the
# per-rule loop, which costs one grep process per rule. Any match falls through to the exact loop below.
policy_may_match() {
  # patterns come from the file; the command comes through a pipe (grep -f - would steal stdin from the here-doc)
  printf '%s\n' "$SCAN" | grep -Eiqf <(sed -n 's/^\(ask\|deny\) ::: \(.*\) ::: .*$/\2/p' "$HK_RESTRICTIONS") 2>/dev/null && return 0
  # no process substitution (sh/bash 3.2 without it): fall back to a temp file
  _pf="${TMPDIR:-/tmp}/it-engine-lab-pats.$$"; sed -n 's/^\(ask\|deny\) ::: \(.*\) ::: .*$/\2/p' "$HK_RESTRICTIONS" > "$_pf" 2>/dev/null || return 0
  printf '%s\n' "$SCAN" | grep -Eiqf "$_pf"; _r=$?; rm -f "$_pf"; return $_r
}
if [ -f "$HK_RESTRICTIONS" ] && policy_may_match; then
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in ''|'#'*) continue ;; esac
    case "$line" in *" ::: "*) ;; *) continue ;; esac
    decision="${line%% ::: *}"; rest="${line#* ::: }"; pattern="${rest% ::: *}"; reason="${rest##* ::: }"
    [ -n "$pattern" ] || continue
    if hk_matches "$SCAN" "$pattern"; then
      # a server/client dry-run changes nothing: skip the generic cluster-mutation rule for it
      case "$reason" in "cluster mutation or pod access")
        # skip only when EVERY kubectl segment is an apply/diff/create with --dry-run=client|server in that same segment
        _all_dry=1
        while IFS= read -r _seg || [ -n "$_seg" ]; do
          hk_matches "$_seg" '(^|[ ])kubectl([ ]|$)' || continue
          hk_matches "$_seg" '(^|[ ])kubectl([ ]+(-n|--namespace|--context|--kubeconfig)([ =][^ ]+))*[ ]+(apply|diff|create|replace|patch)[^#]*[ ]--dry-run=(client|server)([ ]|$)' || { _all_dry=0; break; }
        done <<EOF_DRY
$(printf '%s' "$SCAN" | sed -E 's/\|\||&&/;/g' | tr ';|' '\n\n')
EOF_DRY
        [ "$_all_dry" -eq 1 ] && continue ;;
      esac
      case "$decision" in
        deny) add_deny "$reason" ;;
        ask)  add_ask "$reason" ;;
      esac
    fi
  done < "$HK_RESTRICTIONS"
fi

# 2) Production context detection -------------------------------------------------------------
PROD="${IT_ENGINE_LAB_PROD_PATTERNS:-${IT_HARNESS_PROD_PATTERNS:-prod|production|prd|live}}"
if hk_matches "$SCAN" '(^|[;&| ])(kubectl|helm|kustomize)([ ]|$)'; then
  if hk_matches "$SCAN" "--(context|kube-context)[= ]+([^ ]*[^a-z])?($PROD)([^a-z]|$)"; then
    add_ask "command targets a production kube context"
  elif hk_matches "$SCAN" '(apply|delete|rollout|scale|patch|replace|edit|install|upgrade|uninstall|exec|drain|cordon|taint)' \
       && hk_have kubectl; then
    CTX="$(kubectl config current-context 2>/dev/null || true)"
    if [ -n "$CTX" ] && hk_matches "$CTX" "(^|[^a-z])($PROD)([^a-z]|$)"; then
      add_ask "current kube context '$CTX' looks like production"
    fi
  fi
fi
if hk_matches "$SCAN" '(^|[;&| ])aws ' && hk_matches "$SCAN" "--profile[= ]+([^ ]*[^a-z])?($PROD)([^a-z]|$)"; then
  add_ask "AWS profile looks like production"
fi
if hk_matches "$SCAN" '(^|[;&| ])az ' && hk_matches "$SCAN" "--subscription[= ]+([^ ]*[^a-z])?($PROD)([^a-z]|$)"; then
  add_ask "Azure subscription looks like production"
fi
if hk_matches "$SCAN" '(^|[;&| ])terraform([ ]+-[a-z-]+(=[^ ]+)?)*[ ]+(apply|destroy|import|taint|state)'; then
  WS="$(terraform workspace show 2>/dev/null || true)"
  if { [ -n "$WS" ] && hk_matches "$WS" "(^|[^a-z])($PROD)([^a-z]|$)"; } || hk_matches "$SCAN" "(environments?|envs?|stacks?|-chdir=[^ ]*)/?[^ ]*(^|[^a-z])($PROD)([^a-z]|$)"; then
    add_ask "terraform workspace/path looks like production"
  fi
  if hk_matches "$SCAN" 'terraform([ ]+-[a-z-]+(=[^ ]+)?)*[ ]+apply' && ! hk_matches "$SCAN" 'terraform([ ]+-[a-z-]+(=[^ ]+)?)*[ ]+apply( +-[^ ]+)* +[^- ][^ ]*'; then
    add_ask "terraform apply without a saved plan file (run 'terraform plan -out=tfplan' first, then apply the plan)"
  fi
fi

# 3) Secrets hygiene --------------------------------------------------------------------------
if hk_matches "$SCAN" '(AWS_SECRET_ACCESS_KEY|AWS_SESSION_TOKEN|AZURE_CLIENT_SECRET|GITHUB_TOKEN|GH_TOKEN|GITLAB_TOKEN|NPM_TOKEN|PYPI_TOKEN|DATABASE_URL|DB_PASSWORD|[A-Z_]*(PASSWORD|PASSWD|SECRET|API_KEY|APIKEY|PRIVATE_KEY|ACCESS_TOKEN))=[^ $]{6,}'; then
  add_deny "inline secret literal in the command; put it in an env file / secret manager and reference it by name"
fi
if hk_matches "$SCAN" '(^|[;&| ])(cat|less|more|head|tail|bat|strings|base64|grep|egrep|fgrep|rg|ag|sed|awk|jq|yq|xxd|od|hexdump|cut|tee|cp|scp|rsync|openssl|source|\.|python3?|perl|ruby|node)[ ][^;&|]*(\.env($|[^.a-z])|\.env\.(local|prod|production|staging|development)|secrets?/|\.pem|\.key($|[ ])|id_rsa|id_ed25519|\.aws/credentials|\.kube/config|kubeconfig|terraform\.tfstate|service-account[^ ]*\.json|credentials\.json)' \
   && ! hk_matches "$SCAN" '\.env\.(example|sample|template)'; then
  add_deny "reading secret material through the shell is not allowed; use .env.example / secret names, or ask the user to provide values via the credentials phase"
fi
if hk_matches "$SCAN" '(^|[;&| ])(printenv|env|set)([ ]*$|[ ]*\|)' ; then
  add_ask "dumping the whole environment may expose secrets"
fi

# 4) Decide -----------------------------------------------------------------------------------
[ -n "$DENY_REASONS$ASK_REASONS" ] && [ "${IT_ENGINE_LAB_AUDIT:-${IT_HARNESS_AUDIT:-1}}" = "1" ] && hk_ensure_state
if [ -n "$DENY_REASONS" ]; then
  [ "${IT_ENGINE_LAB_AUDIT:-${IT_HARNESS_AUDIT:-1}}" = "1" ] && printf '{"ts":"%s","event":"guard","decision":"deny","cmd":%s,"reason":%s}\n' \
    "$(hk_now)" "$(hk_json_escape "${ONE_LINE:0:300}")" "$(hk_json_escape "$DENY_REASONS")" >> "$HK_AUDIT" 2>/dev/null
  hk_pretool_decision deny "BLOCKED by IT Engine Lab critical-actions policy: $DENY_REASONS. Propose a safe alternative (dry-run, plan, scoped target) and ask the user before anything irreversible."
  exit 0
fi
if [ -n "$ASK_REASONS" ]; then
  [ "${IT_ENGINE_LAB_AUDIT:-${IT_HARNESS_AUDIT:-1}}" = "1" ] && printf '{"ts":"%s","event":"guard","decision":"ask","cmd":%s,"reason":%s}\n' \
    "$(hk_now)" "$(hk_json_escape "${ONE_LINE:0:300}")" "$(hk_json_escape "$ASK_REASONS")" >> "$HK_AUDIT" 2>/dev/null
  hk_pretool_decision ask "IT Engine Lab: critical action requires explicit confirmation — $ASK_REASONS"
  exit 0
fi
exit 0
