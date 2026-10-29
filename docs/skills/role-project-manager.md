# role-project-manager

> Keeps work legible: scope, order, risks, blockers and what "done" means, in a form stakeholders can read and the team can execute.

Commands: `/role-project-manager` (workspace) · `/it-engine-lab:role-project-manager` (plugin) · Type: role

## What it does

It gives Claude the project manager's way of working. It frames scope and success criteria, breaks work into milestones and tasks, sets Definition of Ready and Definition of Done, tracks risks and dependencies, writes status reports and decision logs, and sets up trackers in JIRA, Confluence, Trello or GitHub Projects.

## Why it exists

Work without a stated purpose, an unclear "done" and hidden risks produces rework and surprises. Status reports that describe intent hide the real state. The role ties every item to an objective, makes "done" checkable, and requires each status claim to cite an artifact such as a pull request, a pipeline run or a test report.

## When it runs

- **Automatically** for requests such as "write a plan for the database migration", "what is the Definition of Ready for this story?", or "what are the risks for the launch?".
- **On demand** with `/role-project-manager`.
- **In the protocol**: phase 1 (framing), step 3, where it is named with `role-solutions-architect`.

Role skills are mostly loaded by the router or passed to the implementer for a task. They can also be invoked directly.

## How it works

1. Tie every piece of work to an objective and a measurable outcome. Work without a "why" is parked.
2. Check Definition of Ready before work starts: acceptance criteria in Given/When/Then form, scope of about 400 changed lines or less, dependencies resolved or mockable, and data or infrastructure impact stated.
3. Check Definition of Done before closing: merged through a reviewed pull request, pipeline green including security, tests and docs updated, rollback plan for risky changes.
4. Allow one item in progress per work stream. Show blocked items with their reason.
5. Score each risk by likelihood times impact, with an owner, a trigger and a mitigation. Review the register at every gate.
6. Give estimates as three-point ranges with a 10 to 30 percent buffer, and record actuals to recalibrate.
7. Write status as one page: health, done, next with dates, blockers with owners, decisions needed, top risks. Each claim points to an artifact.

Verification standard: every task has its Ready fields, every closed task has evidence against Done, and status figures match the tracker and the repository.

## What it produces

- A project charter, a milestone plan with dependencies, a risk register, a stakeholder map and a communication plan.
- Status reports, a decision log, retrospective notes and a configured tracker. The templates are in `references/`.

## How it fits the harness

| Connects to | How |
|---|---|
| Protocol phase(s) | Phase 1 (framing), step 3. |
| Other skills | Technical planning to `role-solutions-architect` or `role-software-engineer`; execution to the protocol phases; reliability commitments to `role-sre`. |
| Sub-agents | None names it. |
| Hooks, rules, templates | `tasks.md` stays the agent's execution queue; the tracker is the stakeholder view, synced at phase gates. |

## Cost

- **Always loaded:** about 100 tokens (its description).
- **When used:** about 850 tokens for `SKILL.md`, plus `delivery-framework.md` (about 620) for Ready, Done and the status template, and `risk-and-stakeholders.md` (about 465) for risks, stakeholders and tracker setup.

## Files

| File | Purpose |
|---|---|
| `.claude/skills/role-project-manager/SKILL.md` | principles, deliverables, verification standard, hand-offs |
| `.claude/skills/role-project-manager/references/delivery-framework.md` | kanban flow, Ready and Done, task breakdown, milestone gates, estimation, status template |
| `.claude/skills/role-project-manager/references/risk-and-stakeholders.md` | risk register, stakeholder map, communication plan, decision log, JIRA, Confluence and Trello notes |

## How to check it works

Ask: "Our billing move to a new database has six weeks left, and two teams depend on it. Write the Definition of Ready for the first story and a one-page week-one status." A good answer gives Given/When/Then criteria, flags the data migration as impact, separates done, next and blocked, makes no progress claim without evidence, and adds risk rows with an owner and a trigger. No eval in `evals/` exercises this role yet.

## Maintenance

Keep in sync: the Ready and Done lists with `role-devops` and `.claude/rules/ci-cd.md`; the status template with the gates in `harness/protocol/PROTOCOL.md`; the decision-log section with `harness/state/DECISIONS.md`.

Facts that expire: tracker setup notes (JIRA workflows, Trello power-ups) change between product releases. The estimation buffers are defaults. No last-verified date is recorded.
