#!/usr/bin/env bash
# IT Harness — compatibility wrapper. The repair logic lives in scripts/repair.sh (which survives a
# move even when .claude/ did not). Usage is identical: bash .claude/skills/harness-doctor/repair-harness.sh [root] [--from-git] [--test]
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
exec bash "$ROOT/scripts/repair.sh" "$@"
