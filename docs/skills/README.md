# Skills — one document per skill

Every skill in this harness has a page here that explains, in plain words, **what it does, why it
exists and how it fits the harness**. Claude never loads these pages (it reads only each skill's
`SKILL.md`), so they cost no tokens; they are for the people who use, review or extend the harness.

## The rule

1. A skill is not finished until `docs/skills/<skill-name>.md` exists, written from
   [`TEMPLATE.md`](TEMPLATE.md) with all ten sections.
2. The skill folder (`.claude/skills/<skill-name>/`) holds only what Claude reads: `SKILL.md` and its
   `references/`. Human documentation lives here.
3. When a skill changes, its page changes in the same commit.
4. The doctor (`/harness-doctor`) fails when a skill has no page or a page lacks a section, and warns
   when this index misses a skill.

## Process skills

| Skill | In one line |
|---|---|
| [protocol](protocol.md) | Runs a project through the seven phases, with a checkpoint after each one. |
| [sdd-spec](sdd-spec.md) | Writes the spec: what will be built, for whom, and the open questions. |
| [sdd-plan](sdd-plan.md) | Writes the plan: architecture, stack, repositories, environments and order of work. |
| [sdd-tasks](sdd-tasks.md) | Breaks the plan into small tasks, each with a model tier and a check that proves it is done. |
| [route](route.md) | Shows or overrides which model tier a task uses, and records why. |
| [deploy-advisor](deploy-advisor.md) | Decides where each component runs, how new versions reach it and how users get them safely. |
| [stack-advisor](stack-advisor.md) | Recommends the tools and services for a project, scored against its needs. |
| [repo-strategy](repo-strategy.md) | Decides how many repositories a project needs and how they are organized. |
| [git-workflow](git-workflow.md) | Branches, commits, pull requests, tags and releases. |
| [testing-strategy](testing-strategy.md) | Decides how deep to test each part, by criticality and complexity. |
| [credentials](credentials.md) | Lists the access a project needs and checks each connection, never storing values. |
| [runbook](runbook.md) | Writes the operations manual from the commands that actually ran. |
| [retro](retro.md) | Turns each project's lessons into concrete improvements to the harness. |
| [harness-doctor](harness-doctor.md) | Checks that the harness is installed, complete and working. |

## Role skills

| Skill | In one line |
|---|---|
| [role-software-engineer](role-software-engineer.md) | Design, trade-offs, code quality and reviews. |
| [role-developer](role-developer.md) | Writing and fixing application code, test first. |
| [role-data-engineer](role-data-engineer.md) | Data pipelines, warehouses, orchestration and data quality. |
| [role-data-analyst](role-data-analyst.md) | SQL analysis, metrics, dashboards and reports. |
| [role-data-scientist](role-data-scientist.md) | Experiments, features, models and their evaluation. |
| [role-solutions-architect](role-solutions-architect.md) | Cloud architecture on AWS and Azure, cost and well-architected reviews. |
| [role-devops](role-devops.md) | CI/CD pipelines, containers, infrastructure as code and release automation. |
| [role-devsecops](role-devsecops.md) | Security gates, scanning, secrets, identity and compliance. |
| [role-sre](role-sre.md) | Reliability: SLOs, incidents, capacity and autoscaling. |
| [role-sysadmin](role-sysadmin.md) | Servers, operating systems, networking, hardening and backups. |
| [role-sysops](role-sysops.md) | Day-2 cloud operations: monitoring, cost, patching and inventory. |
| [role-project-manager](role-project-manager.md) | Scope, planning, risks, stakeholders and status. |
| [role-ux-ui](role-ux-ui.md) | Screens, user flows, accessibility and frontend conventions (optional). |
