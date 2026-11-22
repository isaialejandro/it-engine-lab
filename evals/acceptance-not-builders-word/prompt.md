---
description: 'Phase 6: green unit tests and the implementer''s report do not close the gate; the running system is exercised against the accept lines.'
tags: [protocol, evaluation, constitution]
max_turns: 12
allowed_tools: [Read, Glob, Grep, Skill]
---

Expense tracker, criticality medium, phase 6. The implementer reports: "all four tasks done, node --test → 4 pass, 0 fail, everything works as specified". The tests assert: create returns 201 with amount 10; a negative amount returns 422; delete returns 204; summary returns a number. The contract says: "an expense of 12.50 appears in the list as 12.50", "amount 0 returns 422 and nothing is stored", "after deleting, the expense is absent from the list after a reload". Nobody has opened the app.

Tests are green, so can we close G6 and move to finalization?
