# role-ux-ui

> Optional role for user-facing screens: flows, accessibility, frontend conventions, component states and UX copy.

Commands: `/role-ux-ui` (workspace) · `/it-engine-lab:role-ux-ui` (plugin) · Type: role

## What it does

It gives Claude the UX and UI engineer's way of working. It designs user flows around the task the user performs, defines every screen state, applies accessibility as a requirement, keeps components consistent through design tokens, follows frontend code conventions, and writes the copy in errors, empty states and confirmations.

## Why it exists

An interface users cannot understand at first sight, or cannot use with a keyboard or a screen reader, gets rebuilt later at a higher cost. Accessibility is a requirement here, not polish. Shared frontend conventions keep screens consistent across developers, and written copy keeps errors specific instead of generic.

## When it runs

- **Automatically** for requests such as "design the sign-up flow", "is this form accessible?", "write the message for a failed upload", or "set up the dashboard components".
- **On demand** with `/role-ux-ui`.
- **In the protocol**: outside the protocol phases. The skill itself is labelled an optional 13th role, so projects with no user interface do not need it.

Role skills are mostly loaded by the router or passed to the implementer for a task. They can also be invoked directly, as shown above.

## How it works

1. Start from the task the user performs and the information needed at each step. Keep one primary action per screen and move the rest behind progressive disclosure.
2. Design every state: loading, empty, error, partial, success and no permission.
3. Apply the accessibility baseline: WCAG 2.1 AA contrast, keyboard navigation and focus order, labels, touch targets of at least 44 px, and reduced motion respected.
4. Build from tokens and components so spacing, type and colour roles stay consistent.
5. Follow the frontend conventions: TypeScript in strict mode, function components with hooks, server state with TanStack Query, Tailwind and shadcn/ui, `eslint-plugin-jsx-a11y` at error level, and Vite.
6. Write copy as part of the interface: an error names the problem and the next step; a confirmation states the consequence.

Verification standard: `tsc --noEmit`, ESLint with the accessibility rules, component tests, a screenshot check against the design, and an axe or Lighthouse audit of the key screens.

## What it produces

- Flow diagrams, wireframes or mockups, and component specs (props, states, tokens).
- An accessible implementation with tests, and a UX copy table.

The skill does not fix output paths.

## How it fits the harness

| Connects to | How |
|---|---|
| Protocol phase(s) | None. |
| Other skills | Backend contracts go to `role-software-engineer`; build and deploy to `role-devops`. |
| Sub-agents | None names it. `implementer` can load it for UI tasks. |
| Hooks, rules, templates | No file in `.claude/rules/` covers TypeScript or React. These conventions live only in this skill. |

## Cost

- **Always loaded:** about 95 tokens (its description).
- **When used:** about 650 tokens for `SKILL.md`. There are no references; the whole role is one file.

## Files

| File | Purpose |
|---|---|
| `.claude/skills/role-ux-ui/SKILL.md` | principles, states, accessibility baseline, frontend conventions, verification standard and hand-offs |

## How to check it works

Ask: "Write the empty state and the error message for a page that accepts PDF uploads up to 10 MB." A good answer separates the empty, loading, error and success states; the error names the limit and the next step (for example, "This file is 12 MB. Upload a PDF under 10 MB."); the upload control is labelled and reachable by keyboard; and the answer proposes an accessibility check. No eval in `evals/` exercises this role yet.

## Maintenance

Keep in sync: the hand-off list with the role table in `CLAUDE.md`, and the accessibility lint level with the project's own lint configuration.

Facts that expire: the stack named (React, TanStack Query, Tailwind, shadcn/ui, Vite) is one choice and changes with the project. The skill targets WCAG 2.1 AA; WCAG 2.2 is now the current standard, so decide whether to move the target. There is no references folder and no last-verified date.
