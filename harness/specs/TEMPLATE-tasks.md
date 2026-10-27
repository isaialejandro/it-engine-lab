# Tasks — <project name>

Slug: `<slug>` · Plan version: vN · Legend: `[ ]` todo · `[~]` in progress (WIP = 1) · `[x]` done
· `[!]` blocked · `[P]` parallelizable (disjoint files)

Tier (from `harness/models/routing.yaml`): T0 haiku · T1 sonnet · T2 opus · T3 fable.
Effort: low | medium | high | xhigh. Size: S (≤ 1 h) · M (≤ half day) · L (must be split).

## Definition of Ready (a task enters the list only if)

1. Mapped to a plan deliverable and a spec requirement (FR-n / SC-n)
2. Done criteria are verifiable and a verification command is named
3. Size ≤ M (L tasks are split first)
4. Dependencies listed and resolvable or mockable
5. Data/model impact declared (migration? backfill? index? IAM?)

## Definition of Done (a task is `[x]` only if)

1. Done criteria have evidence (command output, test result, diff)
2. Verification command passed and its output was read
3. Lint/format/type checks for the touched language pass
4. Committed with a conventional message; no secrets, no generated files edited by hand
5. `PROGRESS.md` log line written; non-obvious decisions in `DECISIONS.md`

## Task list

```
- [ ] T-001 [P] <imperative title>
      role: role-devops · tier: T1 · effort: medium · size: S · depends: — · req: FR-1 · repo: <name>-iac
      files: infra/modules/vpc/*
      done: VPC module validates and plans cleanly with the dev tfvars
      verify: terraform -chdir=infra/environments/dev validate && terraform -chdir=infra/environments/dev plan -out=tfplan
- [ ] T-002 <imperative title>
      role: role-developer · tier: T1 · effort: medium · size: M · depends: T-001 · req: FR-2
      files: app/src/orders/*
      done: POST /orders creates an order and returns 201 with the schema in contracts/orders.yaml
      verify: pytest app/tests/test_orders.py -q
```

## Carried over / blocked

| Task | Reason | Unblocked by |
|---|---|---|
