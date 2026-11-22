# repo-strategy

> Decides how many repositories a project needs and how they are organized.

Commands: `/repo-strategy` (workspace) · `/it-engine-lab:repo-strategy` (plugin) · Type: process

## What it does

It looks at what the project will deploy and who owns each part, then proposes the repository layout:
one repository, infrastructure and application apart, a shared platform plus one repository per
service, a data platform, or a monorepo. For each repository it also sets the branching model, the
protected branches, the required files and the contracts between repositories.

## Why it exists

Splitting too early multiplies pipelines, permissions and coordination; never splitting mixes
infrastructure state, access rules and release rhythms that should be separate. The skill replaces gut
feeling with five explicit criteria, so the choice can be explained and challenged. It serves
Constitution Art. VIII (simplicity): split only when two or more criteria are true.

## When it runs

- **Automatically** for requests such as "one repo or several?", "where should the Terraform live?",
  "how do we organize the repositories for this platform?".
- **On demand** with the command above, passing a brief or a project slug.
- **In the protocol**: phase 3 (structuring), only when the spec or the existing code does not already
  fix the layout.

## How it works

1. Lists the deployable parts of the project, their release rhythm, approvers, tools and owners.
2. Scores five splitting criteria: different release rhythm or approvers, different security posture,
   different toolchains, independent versioning, size or ownership.
3. Picks a shape (two or more criteria true → split along that line) and names the repositories.
4. For each repository: purpose, owner, branching model, protected branches, CI stages, release tags
   and required files.
5. Defines the contracts between repositories and the order of work (infrastructure → contracts →
   producers → consumers).
6. Writes the result into the plan and opens a decision record (ADR) if the split is debatable.

## What it produces

- The repository table in `plan.md` §4 of the active project.
- The branching model per repository, the contracts list and the first-week order of work.
- The `gh`/`glab` commands to create the remote repositories — proposed, never run without confirmation
  (creating repositories and pushing are critical actions).

## How it fits the harness

| Connects to | How |
|---|---|
| Protocol phase(s) | phase 3 (structuring), step 6 |
| Other skills | `stack-advisor` (tools per repository), `git-workflow` (branching and commits), `sdd-plan` (writes `plan.md`) |
| Sub-agents | `planner` applies it while writing the plan |
| Hooks, rules, templates | `TEMPLATE-plan.md` §4; `templates/project-scaffold/` for the files each repository needs; the critical-action hook asks before any repository is created or pushed |

## Cost

- **Always loaded:** about 85 tokens (its description).
- **When used:** about 550 tokens for `SKILL.md`, plus `harness/repos/REPO-STRATEGY.md` (about 800) and
  `harness/repos/GIT-WORKFLOW.md` (about 830) when the plan needs them.

## Files

| File | Purpose |
|---|---|
| `.claude/skills/repo-strategy/SKILL.md` | the procedure and the output format |
| `harness/repos/REPO-STRATEGY.md` | default shapes, splitting criteria, conventions inside every repository, cross-repo coordination |
| `harness/repos/GIT-WORKFLOW.md` | branching model, commit and pull-request rules used for each repository |

## How to check it works

Ask for a project with clearly different infrastructure and application lifecycles (for example
"orders API on AWS with Terraform, separate platform team approves infra changes"): the answer should
propose `<name>-iac` and `<name>-app`, cite at least two criteria, and propose — not run — the commands
that create the repositories. Use case 8 in `docs/USE-CASES.md` shows the expected shape.

## Maintenance

Update when a new repository shape becomes common or the git conventions change; keep `SKILL.md`,
`REPO-STRATEGY.md` and `TEMPLATE-plan.md` §4 consistent. No facts that expire.
