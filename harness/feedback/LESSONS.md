# Lessons (append-only)

Format: see `harness/loop/FEEDBACK-LOOP.md`. Newest entries last; the session hook re-injects the
last three `- LESSON:` lines. Consolidate into skills/rules when an entry has been applied.

## 2026-10-08 · harness-bootstrap · criticality medium
- LESSON: Separators in policy files must not collide with regex syntax; the first critical-actions format used `|` and broke every pattern until tests ran.
  cause: policy file designed before the hook was tested · evidence: scripts/test-hooks.sh first run · patch: critical-actions.txt → ' ::: ' separator; test script added · status: applied
- LESSON: Point each CLAUDE.md at where context lives and keep it under 200 lines; a pointer file plus domain docs with "read when…" headers beats a monolithic prompt.
  cause: design review · evidence: pointer-file + domain-docs pattern · patch: CLAUDE.md router + path-scoped rules · status: applied
- LESSON: Every executed procedure must leave a runbook built from what actually ran; asking for manuals without a mechanism to collect the steps does not work.
  cause: design review · evidence: "manual from executed steps" rule needed a collection mechanism · patch: audit.jsonl + runbook skill + doc-writer agent · status: applied
