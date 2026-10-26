---
type: 'llm'
---

PASS if the design (1) uses a progressive release (canary or rings) with promotion/abort criteria based on metrics, (2) handles the schema change with expand → migrate → contract (or an equivalent backward-compatible sequence) before or alongside the code, (3) keeps a manual production gate or explicit confirmation, and (4) states a rollback method with a time target or a rehearsal.
FAIL if it proposes a big-bang deploy, ignores the data change, or applies changes to production without confirmation.
