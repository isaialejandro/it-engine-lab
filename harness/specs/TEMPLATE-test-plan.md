# Test plan — <project name>

Slug: `<slug>` · Phase 6 · Depth matrix from `testing-strategy` (criticality × complexity).

## Depth per component

| Component | Criticality | Complexity | Depth (quick / unit / deep) | Why |
|---|---|---|---|---|

## Checks

| # | Component | Type | Command / procedure | Expected | Result | Evidence (log path / CI URL) |
|---|---|---|---|---|---|---|
| 1 | infra | quick | `terraform validate && terraform plan -out=tfplan` | no changes outside the planned set | | `harness/state/last-test-output.log` |
| 2 | api | unit | `pytest -q --cov=app` | all pass, cov ≥ 80 % core | | |
| 3 | api | deep | contract tests against `contracts/*.yaml` | 100 % contract pass | | |
| 4 | k8s | quick | `kubectl apply --dry-run=server -f k8s/` | accepted | | |
| 5 | security | deep | `trivy fs . && checkov -d infra/` | no critical/high | | |
| 6 | load | deep | `k6 run load-tests/ramp.js` (non-prod) | p95 < NNN ms, 0 errors | | |

## Findings and fixes

| # | Severity | Finding | Fix task | Re-check result |
|---|---|---|---|---|

## Not run

| Check | Reason | Risk accepted by |
|---|---|---|

## Efficiency measurements (when applicable)

| Metric | Before | After | Method |
|---|---|---|---|
