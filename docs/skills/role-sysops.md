# role-sysops

> Runs what is already built: monitoring, patching, backups, access, cost and quotas, with a change record for every operation.

Commands: `/role-sysops` (workspace) · `/it-engine-lab:role-sysops` (plugin) · Type: role

## What it does

It gives Claude the day-2 operator's way of working on cloud and platform resources in AWS and Azure. It handles alerts and operational tickets, maintenance windows, backup and restore checks, access requests, quota tracking, cost reviews and routine runbook steps. Every operation leaves a record of what changed and how to undo it.

## Why it exists

Systems that are running but not looked after drift into outages, surprise bills and unrestored backups. Operators also make changes that nobody can explain later. The role keeps day-2 work predictable: a change record, a check before, a check after, and evidence kept. It follows the harness evidence rule (Constitution Art. I): an operation counts as done only when its post-check output is recorded.

## When it runs

- **Automatically** for requests such as "the nightly backup failed, check it", "review last month's cloud spend", "patch the database engine in Sunday's window", or "give the new hire read access to the logs".
- **On demand** with `/role-sysops`.
- **In the protocol**: outside the protocol phases. Nothing in the phase files names it.

Role skills are mostly loaded by the router or passed to the implementer for a task. They can also be invoked directly, as shown above.

## How it works

1. Work from the runbook. If a runbook is missing or wrong, fix it in the same change.
2. Open a change record for each operation: what, why, when, risk and rollback.
3. Check the state before, act, check again after, and keep the outputs as evidence.
4. Confirm before acting in anything production-looking. Act in agreed windows and notify people before and after.
5. Run the cost review monthly: spend by service and tag, idle or untagged resources, rightsizing tested in non-production first, commitments for steady load, storage lifecycle rules. Record the expected savings and check them next month.
6. Count a backup only after a restore test, and record the recovery time and data loss actually achieved.
7. Track quotas before they block work, and review access regularly, with an offboarding checklist.

The operations calendar sets the rhythm: daily alert and backup review; weekly patching in non-production; monthly cost review, restore test and alert-noise review; quarterly disaster recovery drill and access recertification for high-criticality systems.

## What it produces

- Change records in the format `CR-YYYYMMDD-nn`, with pre-check, action, post-check and rollback.
- Updated runbooks, backup and restore reports, a cost review with actions, a quota and capacity report, an access audit and alert review notes.

The skill does not fix output paths.

## How it fits the harness

| Connects to | How |
|---|---|
| Protocol phase(s) | None. Day-2 work follows delivery and no phase file names this role. |
| Other skills | Reliability and incidents go to `role-sre`; host-level work to `role-sysadmin`; architecture changes to `role-solutions-architect`; pipeline changes to `role-devops`. |
| Sub-agents | None names it. |
| Hooks, rules, templates | Hooks ask before production-looking commands; mutating cloud commands need the change record and confirmation. |

## Cost

- **Always loaded:** about 110 tokens (its description).
- **When used:** about 750 tokens for `SKILL.md`, plus `day2-operations.md` (about 800) when the task needs the calendar, the change record, the cost procedure or the cheat sheet.

## Files

| File | Purpose |
|---|---|
| `.claude/skills/role-sysops/SKILL.md` | principles, deliverables, verification standard and hand-offs |
| `.claude/skills/role-sysops/references/day2-operations.md` | operations calendar, change record template, cost review, backup and patching checklists, AWS and Azure cheat sheet |

## How to check it works

Ask: "Last night's RDS snapshot job failed, and the monthly bill rose 30 percent. What do you check first and what do you change?" A good answer starts with read-only checks (snapshot status, cost by service and tag, idle resources), opens a change record before any change, asks for confirmation before deleting or resizing anything, and includes a rollback and a post-check. No eval in `evals/` exercises this role yet.

## Maintenance

Keep in sync: the hand-off list with the role table in `CLAUDE.md`, and the cadence with the protocol's maintenance notes.

Facts that expire: the cheat sheet hard-codes a date window and sample resource names; CLI flags change; some Azure commands (such as `az quota`) come from extensions that must be installed; the names of cost tools (Compute Optimizer, Azure Advisor) change. The reference records no last-verified date.
