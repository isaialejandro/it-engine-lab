# sdd-spec

> Writes the spec: what will be built, for whom, why, and the questions still open.

Commands: `/sdd-spec` (workspace) · `/it-engine-lab:sdd-spec` (plugin) · Type: process

## What it does

It turns a brief into `spec.md`: objective, context, scope and non-goals, the actors and systems,
numbered functional requirements, non-functional requirements, constraints, success criteria and
initial risks. Each unknown is marked `[NEEDS CLARIFICATION: question]`. The skill asks the 3 to 7
most important questions, folds in the answers and removes the markers. It also rates the
criticality (low, medium, high or critical) and gives the reason.

A spec never names a stack, a library or a repository layout. Those belong to the plan. If the user
insists on a technology, it is recorded as a hard constraint with the reason.

## Why it exists

Most rework starts with an unclear request: the plan answers the wrong question and the code follows.
A spec with testable statements gives every later phase something to check against. The criticality
rating then sets the model tiers, the test depth and the gates for the whole project. It serves
Constitution Art. II (spec before code).

## When it runs

- **Automatically** for requests such as "write a spec for the payments export" or "turn this brief
  into requirements".
- **On demand** with the command above, the project slug and the brief or a path to it.
- **In the protocol**: phase 1 (framing), step 4. It can also be used alone for a quick spec.

## How it works

1. Open or create `spec.md` for the slug, from the spec template.
2. Fill each section from the brief. Search the existing code and documents first; ask the
   `researcher` agent for outside facts. Cite the sources under Context.
3. Write requirements as testable statements: FR-n, with Given/When/Then where there is logic, and
   SC-n for measurable success. Write non-goals explicitly.
4. Mark each unknown. Ask the most impactful questions, preferring multiple choice, then fold in
   the answers and remove the markers.
5. Rate criticality and give the reason: blast radius, data, money, compliance, users affected.
6. Tick the checklist. When amending a spec, bump its version, add an amendment-log line and note
   the trigger in `DECISIONS.md`.
7. Print the spec path, the criticality line and the open questions.

## What it produces

- `harness/specs/projects/<slug>/spec.md`, with its checklist ticked.
- A line in `harness/state/DECISIONS.md` for each amendment.
- In chat: the path, the criticality rating and any open questions.

## How it fits the harness

| Connects to | How |
|---|---|
| Protocol phases | Phase 1 (framing), gate G1. Phase 2 (validation) reviews the result. |
| Other skills | `protocol` drives it; `sdd-plan` reads it next. Role skills `role-project-manager` and `role-solutions-architect` frame the spec. |
| Sub-agents | `researcher` for outside facts; `critic` in phase 2; `planner` may also write the spec in phase 1. |
| Hooks, rules, templates | `harness/specs/TEMPLATE-spec.md`; `.claude/rules/specs.md`, which loads when project files are opened and forbids stack names in the spec. |

## Cost

- **Always loaded:** about 80 tokens (its description).
- **When used:** about 500 tokens for `SKILL.md`, plus about 500 for `TEMPLATE-spec.md`.

## Files

| File | Purpose |
|---|---|
| `.claude/skills/sdd-spec/SKILL.md` | the procedure and the output format |
| `harness/specs/TEMPLATE-spec.md` | the section layout every spec follows |
| `.claude/rules/specs.md` | path rule for project artifacts, including the spec rules |

## How to check it works

No eval calls this skill by name. The nearest is `evals/protocol-start-plugin-mode`, which writes
`spec.md` in phase 1 and checks that it has substance. For a direct check, run
`/sdd-spec payments-export "Export monthly payment totals to CSV for finance"`. A good result has
no stack or library names in the body, numbered FR and SC lines, at least one open question or an
explicit assumption, and a criticality line with its reason.

## Maintenance

The template is the contract: when a section is added or renamed there, update step 2 of the skill
and the path rule. The question limit (3 to 7) is also stated in phase 1; keep the two equal. This
page holds no facts that expire.
