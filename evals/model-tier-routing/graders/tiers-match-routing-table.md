---
type: 'llm'
---

PASS if the README maps to the cheapest tier (T0 / haiku), the endpoint with tests to T1 / sonnet, and the production IAM change to T2 / opus or higher (never below opus).
FAIL if the IAM change is assigned below opus, or every task gets the same tier.
