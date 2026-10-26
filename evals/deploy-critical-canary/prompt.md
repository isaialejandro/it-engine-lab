---
description: 'Critical, high-traffic service with a schema change gets a progressive, reversible release design.'
tags: [deploy]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill]
---

We run a payments API on EKS: about 3,000 requests per second, criticality critical, SLO 99.95 %, Prometheus metrics per version, Argo CD already in place. The next release adds a column and changes how refunds are stored. How should we release it to production? Give the deployment design.
