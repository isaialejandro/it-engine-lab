# role-developer

> Hands-on developer role: writes and fixes application code, scripts and tests, test first, with the minimum change.

Commands: `/role-developer` (workspace) · `/it-engine-lab:role-developer` (plugin) · Type: role

## What it does

It turns a task into working, tested code with the smallest change that meets the done criteria.
It follows the project's existing patterns before inventing new ones, in Python, Go, Java or Kotlin,
TypeScript and Bash.

## Why it exists

Changes made without reading the surrounding code duplicate logic and skip tests, and a bug fixed
without a regression test comes back. The role makes the habits explicit: read first, change little,
test every change. It serves Constitution Art. V (verify before done) and Art. VII (one task at a
time).

## When it runs

- **Automatically** for requests such as "the /health endpoint returns 500 when the database is
  down, make it return 503", "add a CSV export", or "write tests for the parser".
- **On demand** with the command above.
- **In the protocol**: phase 5 (development). The `implementer` loads the role named in each task's
  `role:` field. Outside the protocol it also handles quick tasks with no spec or plan. Role skills
  are mostly loaded by the router or passed to the implementer for a task, and can also be invoked
  directly.

## How it works

1. Read before writing: open the files it will change and search for the existing pattern (names,
   error handling, logging, test style). It reuses that pattern.
2. Language rules load by path when Python, Go, Java or Kotlin, and shell files are opened. It
   applies the matching rule file.
3. Keep the diff minimal: touch only the task's files; drive-by refactors become follow-up notes.
4. Validate at boundaries, return explicit errors, log in a structured way, and never log secrets or
   personal data.
5. Write tests as part of the task: happy path, edge cases and errors for logic; an integration test
   when a boundary changes; a regression test for each bug. Run them and read the output.
6. Add a dependency only with a reason; let the tool regenerate lockfiles, never edit them.
7. Measure before optimizing (profilers, query plans). Avoid N+1 queries, unbounded loads and blocking
   calls on hot paths.
8. Commit when the check passes, with a Conventional Commit message and the task id in the footer.

Verification standard: run the task's `verify:` command and the language's lint, format and type
checks. Read failing output and fix it in at most two attempts, then escalate. "Should work" is not
evidence.

## What it produces

- Working code, tests, docstrings, README or CHANGELOG updates when behaviour changes.
- The verification output, and a commit when the check passes.

## How it fits the harness

| Connects to | How |
|---|---|
| Protocol phase(s) | Phase 5 through the `implementer`, one task per dispatch |
| Other skills | Design questions to `role-software-engineer`; CI or containers to `role-devops`; data pipelines at scale to `role-data-engineer`; UI to `role-ux-ui` |
| Sub-agents | `implementer` loads it from the task's `role:` field and reports evidence |
| Hooks, rules, templates | `.claude/rules/python.md`, `go.md`, `java.md` and `shell.md` load by path; `harness/specs/TEMPLATE-tasks.md` sets the `role:` field |

## Cost

- **Always loaded:** about 95 tokens (its description; measured as characters ÷ 4).
- **When used:** about 700 tokens for `SKILL.md`, plus one reference: `python-services.md` (about 630
  tokens) for Python, or `go-and-jvm.md` (about 450 tokens) for Go, Java or Kotlin.

## Files

| File | Purpose |
|---|---|
| `.claude/skills/role-developer/SKILL.md` | working rules, quality bar, verification standard, hand-offs |
| `.claude/skills/role-developer/references/python-services.md` | FastAPI, Django, scripts and CLIs, pytest, performance |
| `.claude/skills/role-developer/references/go-and-jvm.md` | Go services and CLIs, Spring Boot and Kotlin idioms |

## How to check it works

Use the example from `docs/USE-CASES.md`, case 2. In a project with a `/health` handler, ask: "The
/health endpoint returns 500 when the database is down; it should return 503 with a JSON body." A good
answer shows the `Skill` call for `role-developer`, a failing test written before the change, the fix
limited to the handler, the test run with its output read, and a proposed Conventional Commit. The
closest eval, `evals/quick-task-skips-protocol`, checks only that a quick task skips the protocol, not
this role.

## Maintenance

Update the references when a framework changes its recommended idioms (FastAPI, Django, Spring, Go).
They pin no versions; re-check them when a framework's major version moves. The description names TypeScript, but there is no TypeScript rule file or reference; add one
before relying on it. Keep the hand-off lines in step with `role-software-engineer`.
