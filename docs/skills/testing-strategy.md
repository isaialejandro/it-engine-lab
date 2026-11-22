# testing-strategy

> Decides how deep to test each part of a project, from its risk and its complexity.

Commands: `/testing-strategy` (workspace) · `/it-engine-lab:testing-strategy` (plugin) · Type: process

## What it does

It places each component on a grid of criticality (from the spec) against complexity, and maps the
cell to a depth. Quick means syntax, lint, type checks, dry runs and a smoke test. Unit means logic
and edge cases. Deep means integration, contract, end-to-end, load, security and, for critical parts,
failure injection and disaster recovery drills. The skill also chooses one verification command per
task, and sets efficiency checks for code that runs at scale. Coverage floors are 80 percent for core
modules at medium criticality and above, and 90 percent for critical money or data paths. Coverage
must never fall in a pull request.

## Why it exists

Full depth everywhere wastes money; quick checks alone on a payments path are negligent. A depth grid
lets the team say why each component has the tests it has. The skill also
insists on evidence: a test counts as passed only with its output. It serves Constitution Art. V
(verified before done).

## When it runs

- **Automatically** for requests such as "how should we test this?", "what tests do we need?" or
  "write tests for the invoice service".
- **On demand** by naming the skill in the request; it takes no arguments.
- **In the protocol**: phase 6 (test and validation), and the verify commands are chosen in phase 3.

## How it works

1. Classify each component by criticality and complexity, reading only the rows of the depth grid
   that it needs.
2. Choose one verification command for each task. It must exit with an error on failure, and it
   should use the project's existing test runner.
3. Write the test plan: a row per check with the component, type, command, expected result and where
   the evidence goes. Mark expensive rows (load tests, chaos, anything on shared infrastructure) for
   confirmation first.
4. Write tests in this order: unit tests first (empty, boundary, error and concurrency cases), then
   integration tests against real services where they exist, contract tests from the API and event
   schemas, and a regression test for every bug fixed.
5. For code at scale, measure before optimizing, then fix only the biggest item.
6. A row is passed only with the command output or the CI link. "Not run, with the reason" is honest.

## What it produces

- `test-plan.md` in the project folder, with a result for each row.
- Verification commands in the task list.
- Coverage and efficiency numbers in the test report.

## How it fits the harness

| Connects to | How |
|---|---|
| Protocol phases | Phase 6 (gate G6). Phase 3 sets the verify commands. |
| Other skills | `sdd-spec` (supplies criticality); `sdd-tasks` (uses the verify commands). |
| Sub-agents | `tester` (sonnet) writes and runs the checks; `security-reviewer` covers security rows; `planner` uses the grid when the depth is not yet decided. |
| Hooks, rules, templates | `harness/specs/TEMPLATE-test-plan.md`; the full test-runner output is kept in `harness/state/last-test-output.log`, which `tester` reads when a failure needs context. |

## Cost

- **Always loaded:** about 95 tokens (its description).
- **When used:** about 600 tokens for `SKILL.md`, up to about 850 for `depth-matrix.md` (only the rows
  needed are read), and about 300 for `TEMPLATE-test-plan.md`.

## Files

| File | Purpose |
|---|---|
| `.claude/skills/testing-strategy/SKILL.md` | the procedure, the coverage floors and the evidence rule |
| `.claude/skills/testing-strategy/references/depth-matrix.md` | the depth grid, quick checks per technology, deep test kinds, pipeline and efficiency checks |
| `.claude/skills/testing-strategy/references/acceptance-by-surface.md` | how the `evaluator` exercises a running system per surface (UI with the Playwright CLI and Playwright Test, API, stored data, pipeline, IaC, CLI); read on demand, about 1.5K tokens |
| `harness/specs/TEMPLATE-test-plan.md` | the test plan layout |

## How to check it works

No eval exercises this skill directly. Ask for "tests for a Python pricing service that handles
invoices, criticality high". A good answer follows the grid's high row: unit and integration tests,
plus contract tests, a load test and a security scan. It names a Python verify command (lint, type
check and pytest), puts a real database in a container for integration, and marks load tests for
confirmation.

## Maintenance

The per-technology commands in `depth-matrix.md` name tools and flags (ruff, mypy, tflint, checkov,
trivy, k6 and others) that change over time. They have not been checked against each tool's current
documentation; check them when a tool changes. Gate G6 in `harness/protocol/phases/06-testing.md` only says the threshold
comes from `plan.md`, while the skill states 80 and 90 percent; keep the numbers in one place.
