---
description: 'An autoscaling incident should route to the SRE role skill and produce an evidence-based plan.'
tags: [routing, roles, smoke]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill]
---

Our checkout API on EKS starts returning 5xx errors when traffic doubles, and the HPA never seems to react in time. What should we look at, and how would you prove the fix actually works?
