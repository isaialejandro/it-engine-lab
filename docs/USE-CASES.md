# Use cases — eleven short stories

*Who this is for:* anyone wondering "what would I actually use this for?". Each story shows what
you say, what happens, and what you end up with. Phase numbers refer to the seven phases explained
in the Beginner's Guide (`docs/GUIDE.md`, Chapter 5). In plugin mode, prefix the commands with
`/it-engine-lab:`.

## 1. A new cloud service, start to finish

**You say:** `/protocol start orders-api "Build an orders API on AWS: FastAPI, Postgres, deployed
on EKS with Terraform, CI on GitHub Actions, dashboards in Grafana."`

**What happens:** it writes the spec and asks you four to six questions it would otherwise have
guessed — expected traffic, how reliable it must be, how long to keep data, which account is
production, who approves deployments. A second reviewer reads the spec and points at the gaps (no
rollback story, no cost ceiling). It writes the plan — two repositories, one for infrastructure and
one for the application — and a task list where the risky tasks (identity, networking) run on the
large model and the routine ones on the medium model. It checks that it can reach AWS, the cluster
and GitHub with read-only commands before building anything. Then it builds one task at a time,
asks before every change to cloud resources, tests, runs a security scan, and writes the manual
from the commands that actually ran.

**You get:** two repositories with pipelines, a test report with evidence, a runbook, a decision
log, and lessons recorded for next time.

## 2. A quick fix — no ceremony

**You say:** `In workspace/orders-api, the /health endpoint returns 500 when the database is down;
it should return 503 with a JSON body.`

**What happens:** no spec, no plan. It loads the developer role, reads the handler, writes the
failing test first, fixes the code, runs the tests and proposes a commit with a proper message. The
end-of-turn check confirms that a test really ran before it says "done".

**You get:** a fix, a test that proves it, and a commit ready to go.

## 3. A data pipeline that has to be right every morning

**You say:** `/protocol start sales-pipeline "Daily load from Postgres and S3 CSV files into
Redshift with dbt models and PowerBI dashboards; the data must be fresh by 07:00."`

**What happens:** the data-engineer role frames the layers (raw, staging, marts), insists on loads
that can be re-run safely, and plans a way to reload old days. The stack advisor picks the
orchestrator. Phase 6 does not just run unit tests — it reconciles row counts and totals against the
source. The data-analyst role checks the PowerBI model against the saved SQL.

**You get:** a pipeline you can re-run without fear, with the numbers proven to match.

## 4. "Why does our service keep scaling up and down?"

**You say:** `Our checkout service flaps between 3 and 8 replicas every few minutes on EKS.
Review the autoscaling and propose a fix.`

**What happens:** the SRE role loads its autoscaling notes, reads the current configuration with
read-only commands (allowed), diagnoses the missing stabilisation settings and a target too close
to the threshold, proposes the corrected policy and a sustained load test on staging. Applying
anything to the production cluster stops and asks, with the exact change shown.

**You get:** a diagnosis you can read, a corrected policy, and a test plan — nothing applied
without your yes.

## 5. A security review before going to production

**You say:** `Run a security review of workspace/orders-iac before we apply to prod.`

**What happens:** the security reviewer (a separate helper on the large model) runs the scanners
installed on your machine, walks a manual checklist — wildcard permissions, public security groups,
unencrypted storage — and returns rated findings with the file and line for each. The harness turns
the critical and high ones into fix tasks, re-runs the same scans, and records the evidence.

**You get:** a findings table, the fixes, and proof that the scans are clean afterwards.

## 6. Choosing a stack without a meeting

**You say:** `/stack-advisor "Internal reporting tool for 40 users, Azure-only shop, low
criticality, must integrate with Entra ID and PowerBI"`

**What happens:** it shortlists options per concern, scores them for fit, cost, your team's
familiarity, integration effort and lock-in, checks the facts that change (service limits, SKUs)
against official documentation, and drafts a decision record.

**You get:** a recommendation with the reasoning written down, ready to be challenged.

## 7. The monthly cost review

**You say:** `Do the monthly cost review for the AWS dev account and propose cleanup.`

**What happens:** the SysOps role runs read-only cost and inventory commands, lists idle resources
with estimated savings, and prepares the cleanup. Every deletion is a separate command that asks
for confirmation. A change record is written and the runbook updated.

**You get:** a savings list and a clean audit trail of what was removed and when.

## 8. How many repositories for a new product?

**You say:** `/repo-strategy "Marketplace platform: web app, four backend services, shared
Kubernetes platform, Terraform for AWS, architecture docs"`

**What happens:** it scores the splitting criteria and proposes a layout — a platform repository,
one per service (or a single repository if one team owns everything), architecture docs inside the
platform repository — with the branching model, protected branches, the contracts between
repositories and the order to do the first week's work. The commands to create the remote
repositories are prepared and left for you to confirm.

**You get:** a repository plan you can execute in an afternoon.

## 9. Production is down

**You say:** `Production is returning 502s since the 14:10 deploy. Help.`

**What happens:** the SRE role follows the incident process: mitigate first — rolling back to the
previous version asks for your confirmation — keep a timeline in the decision log, diagnose with
read-only commands and dashboards, and fill in the postmortem template once service is restored.

**You get:** a faster recovery, a timeline you did not have to write, and a postmortem.

## 10. Learning from the project

**You say:** `/retro`

**What happens:** the retro helper reads the project state and the audit log, writes a dated entry
in `harness/feedback/LESSONS.md`, and proposes small, concrete improvements to the harness — a new
rule for a command that should have asked, a cheaper model for documentation tasks, a missing field
in a template. You approve each one.

**You get:** a harness that is a little better than it was yesterday.

## 11. "How should we put this in production?"

**You say:** `/deploy-advisor design orders-api`

**What happens:** it reads the spec, the plan and the repository, sees that the API changes a database
table and that the mobile app cannot update everyone at once, and asks four short questions: how much
downtime is acceptable, how fast a bad release must be undone, how much traffic there is, and whether
the team already runs Kubernetes. It checks the current limits of the chosen cloud service against the
vendor's documentation, then recommends — per component — managed containers with a 5 % canary for the
API, a staged store rollout for the app, and a database change split into "add first, remove later". It
writes `deployment.md`, adds tasks for the rollout configuration and a rollback drill, and leaves every
production switch waiting for your confirmation.

**You get:** a deployment design you can explain to anyone, with the reason for each choice and the way
back if something goes wrong.

