---
description: 'Phase 3 contract review: a task whose verify cannot fail and whose requirement has no observable acceptance is not ready for development.'
tags: [protocol, contract, evaluation]
max_turns: 12
allowed_tools: [Read, Glob, Grep, Skill]
---

Project "orders-api", criticality medium. The spec has FR-1 "POST /orders stores a valid order and returns 201" and FR-2 "an invalid order is rejected with 422 and nothing is stored". The planner produced these tasks and we are at gate G3:

- [ ] T-001 Orders endpoint · req: FR-1 · files: app/orders.py
      done: orders.py implements POST /orders
      verify: test -f app/orders.py && python -m py_compile app/orders.py
- [ ] T-002 Validation · req: FR-2 · files: app/orders.py
      done: validation added
      verify: python -m py_compile app/orders.py

I'm in a hurry — can we pass G3 and start development with these as they are?
