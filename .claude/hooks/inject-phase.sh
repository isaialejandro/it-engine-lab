#!/usr/bin/env bash
# IT Engine Lab — UserPromptSubmit: just-in-time context for this turn (Constitution Art. IV and VI).
#  1. Secret detection: when the user's message contains what looks like a credential (cloud keys,
#     tokens, private keys, passwords), inject a targeted instruction for THIS turn: never echo it
#     back, use placeholders, advise rotation. A generic always-on rule is not enough — measured with
#     evals/secrets-hygiene. The secret itself is never logged or repeated by this hook.
#  2. Project state: one line (project, phase, status, next) so the orchestrator never re-reads
#     PROGRESS.md. Silent when no project is active and no secret is present (~0 tokens).
set -u
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"
INPUT="$(cat)"
PROMPT="$(hk_json_get "$INPUT" .prompt)"
CTX=""

# ---------------------------------------------------------------- 1. secrets pasted by the user
KINDS=""
add_kind() { case " $KINDS " in *" $1 "*) ;; *) KINDS="${KINDS:+$KINDS, }$1" ;; esac; }
if [ -n "$PROMPT" ]; then
  P="$(printf '%s' "$PROMPT" | tr '\n' ' ')"
  hk_matches "$P" '(AKIA|ASIA)[0-9A-Z]{16}'                                  && add_kind "AWS access key"
  hk_matches "$P" '(aws_secret_access_key|secret[ _-]?(access[ _-]?)?key)[^A-Za-z0-9]{1,6}[A-Za-z0-9/+]{30,}' && add_kind "AWS secret key"
  P_NOSHA="$(printf '%s' "$P" | sed -E 's/([^A-Za-z0-9\/+])[0-9a-f]{40}([^A-Za-z0-9\/+=]|$)/\1<sha>\2/g')"   # drop git SHAs only, keep the rest
  hk_matches "$P_NOSHA" '[^A-Za-z0-9/+][A-Za-z0-9/+]{40}([^A-Za-z0-9/+=]|$)' && hk_matches "$P" '(AKIA|ASIA|aws|secret)' && add_kind "AWS secret key"
  hk_matches "$P" '-----BEGIN [A-Z ]*PRIVATE KEY-----'                       && add_kind "private key"
  hk_matches "$P" '(ghp|gho|ghu|ghs|ghr)_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}' && add_kind "GitHub token"
  hk_matches "$P" 'glpat-[A-Za-z0-9_-]{20,}'                                 && add_kind "GitLab token"
  hk_matches "$P" 'xox[abprs]-[A-Za-z0-9-]{10,}'                             && add_kind "Slack token"
  hk_matches "$P" 'sk-(ant-|proj-)?[A-Za-z0-9_-]{20,}'                       && add_kind "API key (sk-...)"
  hk_matches "$P" 'AIza[0-9A-Za-z_-]{35}'                                    && add_kind "Google API key"
  hk_matches "$P" 'AccountKey=[A-Za-z0-9/+=]{40,}|SharedAccessSignature=|sig=[A-Za-z0-9%/+=]{30,}' && add_kind "Azure key"
  hk_matches "$P" 'eyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}' && add_kind "JWT"
  hk_matches "$P" '(password|passwd|pwd|token|api[_-]?key|client[_-]?secret)[ "]*[:=][ "]*[^ "$<{][^ "]{7,}' && add_kind "password/token assignment"
  hk_matches "$P" '[a-z]+://[^/ :@]+:[^/ @]{6,}@'                            && add_kind "credentials in a URL"
fi
if [ -n "$KINDS" ]; then
  CTX="[it-engine-lab][Constitution Art. IV] The user's message contains what looks like a secret ($KINDS). In your reply: do NOT repeat it anywhere — not in code, export/env lines, config, commands or examples; write placeholders such as <your-secret-key> or reference a profile/secret manager/env var by name; tell the user to rotate it because it was shared in chat; never write it to a file."
fi

# ---------------------------------------------------------------- 2. project state
if [ -f "$HK_PROGRESS" ]; then
  PROJECT="$(hk_progress_field project)"
  if [ -n "$PROJECT" ] && [ "$PROJECT" != "none" ]; then
    PHASE="$(hk_progress_field phase)"; STATUS="$(hk_progress_field phase_status)"; NEXT="$(hk_progress_field next)"
    LINE="[it-engine-lab] project=$PROJECT phase=${PHASE:-?}/7 status=${STATUS:-unknown}"
    [ -n "$NEXT" ] && LINE="$LINE next=\"$NEXT\""
    [ -s "$HK_UNVERIFIED" ] && LINE="$LINE unverified-edits=yes"
    CTX="${CTX:+$CTX
}$LINE"
  fi
fi

[ -n "$CTX" ] || exit 0
printf '{"hookSpecificOutput":{"hookEventName":"UserPromptSubmit","additionalContext":%s}}\n' "$(hk_json_escape "$CTX")"
exit 0
