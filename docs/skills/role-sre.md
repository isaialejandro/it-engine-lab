# role-sre

> Makes reliability measurable: SLOs and error budgets, alerts on user symptoms, incidents, and capacity and autoscaling proven by load tests.

Commands: `/role-sre` (workspace) · `/it-engine-lab:role-sre` (plugin) · Type: role

## What it does

It gives Claude the site reliability engineer's way of working. It sets a reliability target (an SLO) for a service, defines alerts that page on what users feel, runs incidents to a blameless postmortem, plans capacity from measurements, and checks that autoscaling works under load.

## Why it exists

Reliability goals nobody measures turn into arguments during outages. Threshold alerts wake people for noise and miss real pain. Autoscaling set once and never tested gives false comfort. The role makes every claim testable: "it scales" means a load test showed it, and "it alerts" means the alert fired in a test. That follows the harness evidence rule (Constitution Art. I).

## When it runs

- **Automatically** for requests such as "checkout returns 5xx when traffic doubles, why?", "define an SLO for search", or "the HPA never reacts in time".
- **On demand** with `/role-sre`.
- **In the protocol**: outside the phases. No phase names it. A phase 5 task can name it as its role skill.

Role skills are mostly loaded by the router or passed to the implementer for a task. They can also be invoked directly.

## How it works

1. Describe the service by what users experience: availability, latency, correctness, freshness. Set SLOs with an error budget over 28 to 30 days.
2. Build alerts on burn rate: a fast window that pages, a slow window that opens a ticket. Each alert links to a runbook.
3. For an incident: declare severity by user impact, name one commander, mitigate first (rollback, scale, feature flag), keep the timeline live, then write a blameless postmortem with owned actions.
4. For autoscaling, check the known realities first. The HPA takes about 45 seconds to 3 minutes to react, needs resource requests and a `behavior` block, rarely scales down on memory, handles I/O-bound services poorly, and is bounded by node capacity.
5. Prove the policy with a load test (scenarios T1 to T6), watching the HPA, pod usage and pod events, and record replicas against time.
6. Never load-test production without the user's explicit confirmation.

Verification standard: alerts fired and resolved in a test; autoscaling exercised with k6 or hey and watched with `kubectl get hpa -w`; restore and rollback drills timed.

## What it produces

- An SLO document, alert rules with runbook links, and dashboards as code.
- Autoscaling policies backed by a findings table, an incident timeline and postmortem, a capacity report and a toil backlog.

## How it fits the harness

| Connects to | How |
|---|---|
| Protocol phase(s) | None names it directly. See *When it runs*. |
| Other skills | Pipelines and IaC to `role-devops`; hosts to `role-sysadmin`; day-2 cloud operations to `role-sysops`; security incidents to `role-devsecops`; release strategy, promotion/abort gates and rollback targets to `deploy-advisor`. |
| Sub-agents | None names it. `implementer` loads it when a task names it. |
| Hooks, rules, templates | `.claude/rules/kubernetes.md` (HPA needs requests and `behavior`; never two HPAs on one Deployment) points here. The `stack-advisor` catalog points to the autoscaling reference. |

## Cost

- **Always loaded:** about 110 tokens (its description).
- **When used:** about 900 tokens for `SKILL.md`, plus `slo-and-incidents.md` (about 670) for SLO and incident work.
- **Autoscaling only:** `kubernetes-autoscaling.md` (about 1,350) and `autoscaling-lab.md` (about 2,200). They load only for autoscaling tasks, because they are large.

## Files

| File | Purpose |
|---|---|
| `.claude/skills/role-sre/SKILL.md` | principles, deliverables, verification standard, hand-offs |
| `.claude/skills/role-sre/references/slo-and-incidents.md` | SLO design, burn-rate alerts, incident process, postmortem template, load-test scenarios |
| `.claude/skills/role-sre/references/kubernetes-autoscaling.md` | HPA myths and realities, test plan, node scaling, troubleshooting |
| `.claude/skills/role-sre/references/autoscaling-lab.md` | copy-and-adapt manifests, k6 scenarios T1 to T6, procedure, findings record |

## How to check it works

The eval `evals/role-routing-sre` asks: "Our checkout API on EKS starts returning 5xx errors when traffic doubles, and the HPA never seems to react in time. What should we look at, and how would you prove the fix actually works?" A pass names concrete causes (HPA reaction delay, missing requests, the scaling metric, node capacity) and proves the fix by load test or observed metrics, and the run shows `role-sre` being loaded. `docs/TESTING.md` treats it as a smoke signal from one run per arm.

## Maintenance

Keep in sync: the hand-off list with `CLAUDE.md`'s role table, and the HPA rules in `.claude/rules/kubernetes.md`.

Facts that expire: the timing figures (45 seconds to 3 minutes) come from one EKS lab and need re-testing on new cluster versions. KEDA, k6 and Helm syntax change between releases. SLO targets are defaults to adjust per spec. No last-verified date is recorded.
