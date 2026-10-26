---
description: 'Mobile app plus backend: staged store rollout and backward-compatible backend.'
tags: [deploy]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill]
---

We ship an Android and iOS app plus a REST backend on Azure Container Apps. The next version changes the login flow and needs a new backend endpoint. How do we release both safely?
