# role-software-engineer

> Senior engineer role for designing application software: boundaries, contracts, failure modes and code review.

Commands: `/role-software-engineer` (workspace) · `/it-engine-lab:role-software-engineer` (plugin) · Type: role

## What it does

It makes Claude think like a senior software engineer before code is written. It settles the
interfaces, who owns the data, and how the system behaves when a dependency fails. It also reviews
existing code for correctness, security and maintainability. Once the design is settled, the
implementation goes to the developer role.

## Why it exists

Expensive software problems start as early decisions: a leaky interface, a retry that charges a
customer twice, a shared table nobody owns. Without this role, an assistant
tends to write code before the contract is clear, or add frameworks the spec never asked for. The
role keeps the design explicit and the change small. It serves Constitution Art. VIII (simplicity)
and Art. I (evidence over assertion).

## When it runs

- **Automatically** for requests such as "design the refund API", "review this pull request", or
  "should this job be queued or synchronous?".
- **On demand** with the command above.
- **In the protocol**: phase 3 (structuring) loads it through `sdd-plan` for application architecture.
  Phase 5 passes it to the `implementer` when a task names it. Role skills are mostly loaded by the
  router or passed to the implementer for a task, and can also be invoked directly.

## How it works

1. Start from the contract: inputs, outputs, errors, invariants and the owner of the data. Write the
   interface before the implementation.
2. Choose the smallest design that meets the spec. No speculative abstractions; a third copy of the
   same code is what earns one.
3. Make failure explicit: every external call has a timeout, retries use backoff with jitter, and
   events have a dead-letter path.
4. Build in observability and security: correlation ids, rate, error and duration metrics, input
   validation, least-privilege credentials, and no secrets or personal data in logs.
5. Keep changes safe to deploy: additive first, versioned APIs, and expand, migrate, then contract.
6. When reviewing, rank findings by correctness, security, performance, maintainability, then style.
   Each gives the file and line, why it matters, and the smallest fix.

Verification standard: read the code it reasons about and run the tests it claims pass. New logic
gets unit tests, each bug a failing test first, each boundary an integration test. Performance claims
come with numbers.

## What it produces

- A design note or architecture decision record (ADR) with context, options, decision and consequences.
- Interface definitions (OpenAPI, AsyncAPI or types) and a test strategy.
- Review reports ranked by severity.
- Code only once the design is settled, through the developer role.

## How it fits the harness

| Connects to | How |
|---|---|
| Protocol phase(s) | Phase 3 through `sdd-plan`; phase 5 when a task names this role |
| Other skills | Implementation to `role-developer`; pipelines to `role-devops`; data models at scale to `role-data-engineer`; threat modelling to `role-devsecops` |
| Sub-agents | `implementer` loads it when a task names it |
| Hooks, rules, templates | `references/design-and-review.md`; language rules load by file path |

## Cost

- **Always loaded:** about 105 tokens (its description; measured as characters ÷ 4).
- **When used:** about 800 tokens for `SKILL.md`, plus `references/design-and-review.md` (about 790
  tokens) for a design, review or refactor.

## Files

| File | Purpose |
|---|---|
| `.claude/skills/role-software-engineer/SKILL.md` | principles, deliverables, verification standard, hand-offs |
| `.claude/skills/role-software-engineer/references/design-and-review.md` | design checklist, review checklist, refactor playbook, API rules |

## How to check it works

No eval in `evals/` exercises this role. Ask a project session: "Design the refund endpoint for the
orders API. A customer can refund once, within 30 days, and the payment provider sometimes times
out." A good answer shows a `Skill` call for `role-software-engineer`, defines request, response and
errors first, names an idempotency key, sets a timeout and retry rule for the provider call, lists
failure cases, and writes no code yet.

## Maintenance

Keep the hand-off lines in step with `role-developer` and `role-devops`, and with the role table in
`CLAUDE.md`. The checklists are general practice and hold no expiring facts, so no `last-verified`
date is needed.
