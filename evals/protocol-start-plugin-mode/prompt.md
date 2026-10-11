---
description: '/protocol start in an empty project (plugin mode): bootstraps harness/state and writes spec.md from the template. Needs --allow-tools Write Edit.'
tags: [protocol, plugin-mode, needs-write]
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, TodoWrite]
---

Start a new project called orders-api: an orders REST API on AWS with FastAPI and Postgres, deployed with Terraform and GitHub Actions. Do phase 1 (framing) now; I'm not available for questions, so state your assumptions.
