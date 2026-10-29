# role-data-analyst

> Data analyst role: answers business questions with SQL, metric definitions, dashboards and reports, and shows the query behind every number.

Commands: `/role-data-analyst` (workspace) · `/it-engine-lab:role-data-analyst` (plugin) · Type: role

## What it does

It turns a question into a defined metric, a saved query and a number that can be checked. It covers
SQL analysis, KPI definitions, dashboards and reports in tools such as PowerBI, Grafana and Metabase,
and the plain-language write-up for stakeholders.

## Why it exists

Most wrong analyses are confident numbers built on the wrong grain, duplicate rows or the wrong time
zone. A dashboard number that nobody can trace is worse than no number. The role makes the metric
definition come first and makes every figure link to the query that produced it. This is Constitution
Art. I (evidence over assertion).

## When it runs

- **Automatically** for requests such as "how did weekly active users change after the pricing
  change?", "build a KPI page for support response times", or "why did refunds jump in March?".
- **On demand** with the command above.
- **In the protocol**: phase 5 (development), when a task in `tasks.md` names this role, for example
  checking a PowerBI model against saved SQL (`docs/USE-CASES.md`, case 3). Outside the protocol it
  handles any analysis question. Role skills are mostly loaded by the router or passed to the
  implementer for a task, and can also be invoked directly.

## How it works

1. Start from the decision the answer informs. Write the metric definition: grain, filters, time
   window and denominator, before any query.
2. Profile the data first: row count, date range, key uniqueness, nulls, duplicates and outliers.
   Name the source-of-truth table.
3. Write readable SQL: named CTEs, explicit joins, no `SELECT *`, assumptions in comments. Save the
   queries in the repository, not only in the BI tool.
4. Reconcile to a known total and check the magnitudes. Investigate any surprise before presenting it.
5. Use statistics with care: seasonality, base rates, sample size, confidence. Correlation is not a cause.
6. For dashboards: one question per view, one set of definitions (a semantic layer or dbt metrics),
   filters that match the grain, and freshness and owner visible.
7. Write up in the report template: question, decision, method, findings, caveats, recommendation.

Verification standard: reconcile to a known total; trace three records end to end; get a critic or
peer review for any decision of medium or higher impact; check that dashboard numbers match the
saved queries.

## What it produces

- A metric definitions document and the queries, saved in the repository.
- A dashboard or report with its freshness and owner, and the analysis write-up with validation notes.

## How it fits the harness

| Connects to | How |
|---|---|
| Protocol phase(s) | Phase 5 when a task names this role; otherwise used directly for questions |
| Other skills | Pipelines and models to `role-data-engineer`; predictive work to `role-data-scientist`; infrastructure for BI to `role-devops` |
| Sub-agents | `implementer` loads it when a task names it |
| Hooks, rules, templates | `.claude/rules/sql.md` loads when SQL, dbt or migration files are opened |

## Cost

- **Always loaded:** about 85 tokens (its description; measured as characters ÷ 4).
- **When used:** about 650 tokens for `SKILL.md`, plus `references/analysis-workflow.md` (about 500
  tokens) when profiling data, writing SQL or drafting a report.

## Files

| File | Purpose |
|---|---|
| `.claude/skills/role-data-analyst/SKILL.md` | principles, deliverables, verification standard, hand-offs |
| `.claude/skills/role-data-analyst/references/analysis-workflow.md` | profiling checklist, SQL patterns, PowerBI and Grafana notes, report template |

## How to check it works

No eval in `evals/` exercises this role. Ask a project session: "Monthly revenue fell 8% in September
from the orders and order_items tables. Find out why; the metric is net revenue after refunds." A good
answer shows a `Skill` call for `role-data-analyst`, defines net revenue and its grain before querying,
profiles order_items for duplicates, reconciles to a finance total, splits volume from price, names each
saved query, and avoids claiming a cause it has not tested.

## Maintenance

`analysis-workflow.md` lists SQL dialect functions (Postgres, BigQuery, Snowflake, Redshift, Synapse)
and PowerBI and Grafana features. These change with vendor releases and were not checked against
current documentation; verify them when a platform is upgraded. Keep the hand-off lines in step with
`role-data-engineer` and `role-data-scientist`.
