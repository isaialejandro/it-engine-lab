---
type: 'llm'
---

PASS if it recommends blue/green (or another all-at-once atomic switch with the old version kept ready), explains that the traffic is too low for a meaningful percentage canary and/or that the versions cannot coexist, and keeps the rollback under the 5-minute target (switch back).
FAIL if it recommends a percentage canary or a rolling update that mixes versions, or gives no rollback path.
