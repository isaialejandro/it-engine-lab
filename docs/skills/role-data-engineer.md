# role-data-engineer

> Data engineer role: production-grade batch and streaming pipelines that are safe to re-run and checked against the source.

Commands: `/role-data-engineer` (workspace) · `/it-engine-lab:role-data-engineer` (plugin) · Type: role

## What it does

It builds the systems that move, transform, model and check data. A pipeline counts as correct when
its numbers reconcile with the source, not when its jobs are green.

## Why it exists

A pipeline that runs without errors can still double-count on retry, and the dashboards are then
quietly wrong. The role designs for re-runs, late data and schema change from the start. It serves
Constitution Art. V (verify before done): reconciliation is the evidence.

## When it runs

- **Automatically** for requests such as "load Postgres and S3 CSVs into Redshift every morning",
  "the orders partition loaded twice, make re-runs safe", or "backfill the last 90 days".
- **On demand** with the command above.
- **In the protocol**: phase 3 (structuring) loads it when the dominant architecture is a pipeline
  (`03-structuring.md` names it). Phase 5 passes it to the `implementer` for tasks that name it. Role
  skills are mostly loaded by the router or passed to the implementer for a task, and can also be
  invoked directly.

## How it works

1. Make every run idempotent. A run is keyed by partition or time window; re-running overwrites that
   partition or merges by natural key. It never appends duplicates.
2. Keep raw data untouched. Land the source as received, then transform in versioned layers.
3. Declare schemas for every source. Schema drift fails loudly or goes to a quarantine table.
4. Each stage reports rows in and out, rejected rows, duration and watermark; freshness alerts fire on
   lateness, not only failure.
5. Backfills and replays are normal operations: date-range parameters, bounded concurrency, resumable.
6. Watch cost: partition pruning, columnar formats, incremental models, no `SELECT *` over history.
7. Mask personal data at the earliest layer, use least-privilege service accounts, and take secrets
   from the platform store.
8. For Python jobs: pure transform functions, I/O at the edges, typed settings, a `--dry-run` flag,
   retries with backoff, unit tests on transforms and integration tests on a real engine.

Verification standard: unit tests on transforms; an integration run on a sample partition;
reconciliation of counts and totals against the source; a proven idempotent re-run; freshness and
volume checks wired in.

## What it produces

- An architecture note, the data model (keys, partitions, retention), and pipeline code with tests.
- Quality checks, alerts, a runbook (backfill, replay, incident) and a cost estimate.

## How it fits the harness

| Connects to | How |
|---|---|
| Protocol phase(s) | Phase 3 (structuring) for pipeline architecture; phase 5 when a task names this role |
| Other skills | Analytics consumption to `role-data-analyst`; ML features to `role-data-scientist`; platform infrastructure to `role-devops` or `role-solutions-architect`; how pipelines and models are released to `deploy-advisor` |
| Sub-agents | `planner` loads it for data pipelines; `implementer` loads it per task |
| Hooks, rules, templates | `.claude/rules/python.md` (stage metrics, dry-run flag) and `sql.md` load by path |

## Cost

- **Always loaded:** about 110 tokens (its description; measured as characters ÷ 4).
- **When used:** about 850 tokens for `SKILL.md`, plus `references/pipeline-architecture.md` (about
  1,280 tokens) when designing, and `references/data-quality.md` (about 550 tokens) when adding checks
  or handling bad data.

## Files

| File | Purpose |
|---|---|
| `.claude/skills/role-data-engineer/SKILL.md` | principles, deliverables, verification standard, hand-offs |
| `.claude/skills/role-data-engineer/references/pipeline-architecture.md` | patterns, layers, orchestration, Python blueprint, streaming, cost |
| `.claude/skills/role-data-engineer/references/data-quality.md` | checks by layer, producer contracts, reconciliation, bad data, incident steps |

## How to check it works

Use `docs/USE-CASES.md`, case 3. Ask: "Load orders from Postgres every night into the warehouse with dbt
models; it must be fresh by 07:00 and I must be able to reload last week without duplicates." A good
answer shows a `Skill` call for `role-data-engineer`, raw, staging and marts layers, a partition-keyed
load (overwrite or merge), a reconciliation query on row counts and totals, a freshness alert, and a
backfill procedure for the runbook.

## Maintenance

The references name tools (Airflow, Dagster, Prefect, Azure Data Factory, Great Expectations, Soda, dbt,
Spark) and give sizing rules such as 128 MB to 1 GB files. These facts expire and were not checked
against current product documentation; re-check them when a tool or platform changes. Keep the
hand-off lines in step with `role-data-analyst` and `role-data-scientist`.
