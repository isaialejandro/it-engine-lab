# Phase 7 — Finalization

Goal: hand over a finished, documented, released piece of work and make the harness better for
the next project (Constitution Art. IX).

## Sub-steps (run the ones that apply; state which were skipped and why)

1. **Documentation** — dispatch `doc-writer`: README(s) updated (setup, run, test, deploy),
   `runbook.md` from `TEMPLATE-runbook.md` (step-by-step operations: deploy, promote/abort, rollback,
   scale, restore, troubleshoot — built from what was actually executed and logged, not from memory),
   architecture notes/diagrams in the architecture repo or `docs/`, ADRs consolidated.
2. **Release** — `git-workflow` skill: version bump (semver), `CHANGELOG`, tag, release notes,
   protected-branch merge through PR. Pushing, tagging and publishing are critical actions:
   confirm each one.
3. **Deployment hand-off** (if in scope) — deploy with the runbook and the strategy in
   `deployment.md`, in the environment order the plan defines (dev → staging → prod), each step confirmed, each step verified (health checks,
   smoke tests, dashboards). Production deploys are never auto-approved.
4. **Integration check** — event-driven links, webhooks, schedules, alerts and dashboards are
   exercised end-to-end once and the evidence is recorded in `test-plan.md`.
5. **Clean environment** — temporary resources destroyed (with confirmation), test data removed,
   feature flags documented, cost estimate vs. actual noted.
6. **Retrospective** — run `/retro`: what the harness got wrong, what cost tokens or time, which
   rule/skill/hook would have prevented it, and whether a `deployment.md` "re-evaluate when" trigger
   fired. Append to `harness/feedback/LESSONS.md`; propose
   concrete patches (CLAUDE.md line, skill reference, hook pattern, routing rule). Patches to the
   harness are applied only with the user's confirmation.
7. Close `PROGRESS.md`: `phase: 7, phase_status: done`, final log entry, then `/protocol close`
   once the user acknowledges the hand-over (absent user: state the default and close).

## Gate G7

- Docs and runbook exist and were generated from evidence; release artifacts exist (tag, notes);
  `LESSONS.md` has a dated entry for this project; the final log line is in `PROGRESS.md` (`close`
  then resets it to idle).
