---
name: stack-advisor
description: "Recommend the best technology stack for a project or component (languages, containers, Kubernetes vs serverless vs VMs, Terraform vs CloudFormation vs Bicep, AWS vs Azure services, databases, CI/CD, observability like Grafana/Kibana/Datadog/Splunk/Site24x7, tracking like JIRA/Confluence/Trello) scored by criticality, cost, team skills, integration and lock-in. Use whenever the user asks \"which tool/stack/service should we use\" or picks between named options (e.g. \"AKS, Container Apps or App Service?\", \"ECS or EKS?\", \"Postgres or DynamoDB?\"), compares technologies, or a plan needs a stack decision — even when the answer seems obvious."
argument-hint: "<project or component brief>"
---

# /stack-advisor — stack selection

> Harness root (templates, phase files, `routing.yaml`, guardrail documents): `${CLAUDE_SKILL_DIR}/../../..` — the project itself in workspace/embedded mode, the plugin directory in plugin mode. Project artifacts (`harness/state/`, `harness/specs/projects/`, `harness/feedback/`) always live in the project.


Input: `$ARGUMENTS` plus the active spec if one exists. Method: `harness/stack/STACK-SELECTION.md`.

1. Extract the inputs: criticality, cost ceiling, team skills and current stack, integrations,
   compliance/residency, load shape, deadline. Missing inputs → ask (max 3 questions) or state
   the assumption.
2. List only the concerns the spec raises. For each, shortlist 2–3 options from
   `references/catalog.md` (read the relevant section only) that satisfy the hard constraints.
3. Score 1–5 on: fit to criticality · cost at stated scale · team familiarity · integration
   effort with the other choices · operational burden · lock-in/exit cost. Show the table.
4. Facts that depend on the world as it is now (service limits, regional availability, pricing,
   versions) are verified by `researcher` against official docs — never recalled.
5. Choose; "boring wins" on ties (what the team already operates). Write the decision table into
   `plan.md` §3 when a project is active, and an ADR for any contentious choice.

Output
```
| Concern | Recommendation | Alternatives | Score summary | Why |
ASSUMPTIONS: …
VERIFY WITH DOCS: <facts handed to researcher / already verified with URLs>
ADR NEEDED FOR: …
```
Keep the recommendation to the simplest set of tools that meets the spec (Constitution Art. VIII);
never add a tool "for later".
