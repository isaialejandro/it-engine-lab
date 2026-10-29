# role-data-scientist

> Data scientist role: frames predictive and statistical problems, beats a simple baseline honestly, and prepares models and experiments to be monitored.

Commands: `/role-data-scientist` (workspace) · `/it-engine-lab:role-data-scientist` (plugin) · Type: role

## What it does

It turns a business question into a measurable modelling problem: forecasting, classification,
scoring, experiments, features and evaluation, plus the basics of production. It prefers a simple,
understood model over a complex one.

## Why it exists

Most model failures are not algorithm failures. They come from leakage (the model sees the answer),
test data from the future, or a model that does not beat "use last week's value". The role makes the
baseline and validation explicit. It serves Constitution Art. I: a metric is quoted only when a run
produced it.

## When it runs

- **Automatically** for requests such as "can we predict which trial users will convert?", "forecast
  weekly demand for twelve weeks", "set up an A/B test for the new onboarding", or "our churn model's
  drift is rising".
- **On demand** with the command above.
- **In the protocol**: phase 5 (development), when a task in `tasks.md` names this role. Outside the
  protocol it answers modelling questions directly. Role skills are mostly loaded by the router or
  passed to the implementer for a task, and can also be invoked directly.

## How it works

1. Frame before modelling: the target and its horizon, the unit being predicted, the decision it
   drives, the cost of a false positive against a false negative, and whether the data exists at
   prediction time.
2. Build a baseline first: a rule, a mean, last value, or logistic regression. A model that does not
   beat the baseline on held-out data is not shipped.
3. Validate to match the data: time-based splits for temporal data, grouped splits per customer or
   device, no features derived from the target, and only features available at prediction time.
4. Keep runs reproducible: fixed seeds, pinned environments, data versions, experiment tracking, and
   code in the repository rather than in notebooks.
5. Evaluate beyond one number: calibration, slices, error analysis, cost-weighted metrics, fold variance.
6. For experiments: a written hypothesis, sample size, guardrail metrics, and an analysis script
   committed before launch.
7. For production: batch or online by decision latency; the same feature code for training and serving;
   monitoring of drift and outcomes; rollback to the previous model.

Verification standard: a held-out evaluation that can be reproduced from the repository; unit tests on
feature code; a backtest or shadow run before go-live; monitoring live before the model makes decisions.

## What it produces

- A problem statement with its metric, a data audit and a feature specification.
- The training pipeline with tests, an evaluation report, a model card and a deployment plan.

## How it fits the harness

| Connects to | How |
|---|---|
| Protocol phase(s) | Phase 5 when a task names this role |
| Other skills | Feature pipelines at scale to `role-data-engineer`; serving infrastructure to `role-devops`; dashboards to `role-data-analyst`; model releases (shadow, canary, champion/challenger) to `deploy-advisor` |
| Sub-agents | `implementer` loads it when a task names it |
| Hooks, rules, templates | `.claude/rules/python.md` and `sql.md` load by path when those files are opened |

## Cost

- **Always loaded:** about 100 tokens (its description; measured as characters ÷ 4).
- **When used:** about 750 tokens for `SKILL.md`, plus `references/ml-lifecycle.md` (about 580 tokens)
  when framing a problem, choosing a validation scheme or writing an evaluation report.

## Files

| File | Purpose |
|---|---|
| `.claude/skills/role-data-scientist/SKILL.md` | principles, deliverables, verification standard, hand-offs |
| `.claude/skills/role-data-scientist/references/ml-lifecycle.md` | framing checklist, validation schemes, feature rules, evaluation report, MLOps minimums |

## How to check it works

No eval in `evals/` exercises this role. Ask a project session: "We want to predict which trial users
convert within 14 days from their first three days of activity. Frame it, propose a baseline and list
the leakage risks." A good answer shows a `Skill` call for `role-data-scientist`, defines the target and
horizon, names users as the unit, proposes a rule-based baseline, uses a time-based split, flags any
feature that uses events after day three, and reports PR-AUC and cost at a threshold rather than accuracy.

## Maintenance

Most of the content is method, which changes slowly. The tool names (MLflow and others) and the
MLOps minimums describe current practice and were not checked against current tool documentation;
update them when a tool is replaced. Keep the hand-off lines in step with `role-data-engineer`,
`role-devops` and `role-data-analyst`.
