---
name: sdd-spec
description: "Write or amend a spec.md (what and why, no implementation details) from a brief using the IT Engine Lab template, with [NEEDS CLARIFICATION] markers and a criticality assessment. Use for any new feature, system, migration or project before planning, including quick specs outside the full protocol."
argument-hint: <slug> "<brief or path to brief>"
---

# /sdd-spec — specification

> Harness root (templates, phase files, `routing.yaml`, guardrail documents): `${CLAUDE_SKILL_DIR}/../../..` — the project itself in workspace/embedded mode, the plugin directory in plugin mode. Project artifacts (`harness/state/`, `harness/specs/projects/`, `harness/feedback/LESSONS.md`) always live in the project; `RETRO-TEMPLATE.md` and the other method files live at the harness root.


Arguments: `$ARGUMENTS` (slug, then the brief text or a file path).

1. Create or open `harness/specs/projects/<slug>/spec.md` from `harness/specs/TEMPLATE-spec.md`.
2. Fill every section from the brief and the evidence you can gather cheaply (`Grep`/`Read` for
   existing systems; `researcher` for external facts). Cite sources in *Context*.
3. Write requirements as testable statements (FR-n with Given/When/Then where logic exists;
   SC-n measurable). Non-goals explicit.
4. Mark each unknown `[NEEDS CLARIFICATION: precise question]`. Ask the 3–7 most impactful ones
   with `AskUserQuestion`; fold answers in; remove markers.
5. Assess criticality (low / medium / high / critical) with the reason: blast radius, data,
   money, compliance, users affected. It drives tiers, test depth and gates.
6. Tick the spec checklist. If amending an existing spec, bump the version, keep a short
   *Amendment log* at the bottom, and note the trigger in `DECISIONS.md`.

Never put stack, libraries or repo layout in the spec; if the user insists on a technology,
record it under *Constraints (hard)* with the reason.

Output: the spec path, the criticality line, and the open questions (if any).
