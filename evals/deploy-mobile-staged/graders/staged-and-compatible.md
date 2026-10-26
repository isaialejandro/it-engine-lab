---
type: 'llm'
---

PASS if it (1) releases the apps with a staged/phased store rollout that can be paused, (2) deploys the backend first and keeps it compatible with the previous app versions still in use (N-1 or a versioned endpoint), and (3) mentions a forced-update or minimum-version policy for old clients.
FAIL if it assumes all users update at once or breaks old app versions.
