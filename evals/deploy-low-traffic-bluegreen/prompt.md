---
description: 'Low traffic plus versions that cannot coexist leads to an atomic switch, not a percentage canary.'
tags: [deploy]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill]
---

B2B invoicing portal on AWS ECS Fargate, about 40 requests per minute, criticality high, rollback must take under 5 minutes. The new version changes the API contract with our own frontend, so old and new backend versions must not serve traffic at the same time. What release strategy should we use?
