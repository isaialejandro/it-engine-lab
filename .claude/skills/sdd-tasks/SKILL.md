---
name: sdd-tasks
description: "Break plan.md into tasks.md — ordered, sized (S/M, L split), dependency-aware tasks with role skill, model tier (routing.yaml), effort, files, done criteria and a verification command, marking parallelizable tasks [P]. Use after planning, when re-planning, or when the user asks for a work breakdown."
argument-hint: <slug>
---

# /sdd-tasks — task breakdown with model tiers

> Harness root (templates, phase files, `routing.yaml`, guardrail documents): `${CLAUDE_SKILL_DIR}/../../..` — the project itself in workspace/embedded mode, the plugin directory in plugin mode. Project artifacts (`harness/state/`, `harness/specs/projects/`, `harness/feedback/`) always live in the project.


Argument: `$ARGUMENTS` (slug).

1. Read `plan.md` §5 (delivery order) and §2 (components); read `harness/models/routing.yaml`.
2. Create `harness/specs/projects/<slug>/tasks.md` from `harness/specs/TEMPLATE-tasks.md`.
3. For each deliverable, write tasks in the order infrastructure → contracts → producers →
   consumers → dashboards; migrations expand → contract. Each task block:
   `id`, title (imperative), `role:` skill, `tier:` and `effort:` from the routing rules
   (first match wins: critical touches → T2; phase artifacts/security → T2; architecture/root
   cause → T2; standard engineering S/M → T1; mechanical/docs → T0; default T1), `size:` (S/M;
   split L), `depends:`, `req:` (FR-n/SC-n), `files:`, `done:` (verifiable), `verify:` (a
   command). Mark `[P]` only when files are disjoint.
4. Sanity checks: no task without `verify:`; no L; ids unique and sequential; dependencies form a
   DAG; the sum of S/M sizes is plausible for the plan's phases; tier distribution (T2 share
   should be small on routine work — if most tasks are T2, the plan is under-specified).
5. Apply the Definition of Ready to every task; move anything failing it to *Carried over*
   with what is missing.
6. Print the first five tasks and the tier counts; ask the user to confirm (or state the default).

Dispatch note: in phase 5 the orchestrator passes `tier` as the Agent `model` parameter
(`T0 haiku · T1 sonnet · T2 opus · T3 fable`) and the `effort` hint in the prompt.
