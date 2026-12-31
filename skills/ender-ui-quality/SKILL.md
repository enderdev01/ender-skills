---
name: ender-ui-quality
description: "Trigger: UI, design, interface, component, screen, button, layout, animation, UI review, visual polish, frontend, diseño, interfaz. Routes each UI task to the design skills it needs and requires measurement."
license: Apache-2.0
metadata:
  author: "enderdev01"
  version: "1.6"
---

## Activation Contract

Load once per task, before writing, changing or reviewing user interface: components, pages, CSS, motion, accessibility, UI plans, UI reviews. Do not reload it, or a skill already invoked for this task, unless the task moves to another row or the context was compacted.

## Hard Rules

- Pick exactly one primary row: the first that matches, top to bottom. Add every add-on row that applies.
- Invoke every skill of the chosen rows with the Skill tool BEFORE editing or reviewing. Reading this file is not enough. Never skip one to save time or tokens.
- Never install a skill from an unpinned or unreviewed source. For each skill `ensure-skills.sh` reports as "ask", stop and ask the user.
- `hallmark` and `design-taste-frontend` build new pages and sites; on existing UI use them only when the user names them.
- Never report a result without the step 4 measurement.
- Every frontend change, row 1 included, ends with the exhaustive review of step 5, unasked. A change is not done, and is not offered for commit or deploy, before it.
- A tap never leaves a focus ring (text fields being edited excepted); the keyboard always shows one.
- Emil's skills decide whether something moves, its gestures and its duration limits; `transitions-ds` and `transitions-dev` supply the recipe. Before using a recipe read `references/transitions.md`: its corrections are mandatory.
- Skills this collection owns are named with the `ender-` prefix.

## Decision Gates

| # | Primary row (first match wins) | Invoke all |
|---|---|---|
| 1 | Tiny fix: one file, 10 changed lines or fewer, no new element, state or animation | `make-interfaces-feel-better` (quick review); no add-on rows. Step 5 still applies |
| 2 | Review or audit, with or without fixes | `impeccable` (critique + detector), `emil-design-eng`, `make-interfaces-feel-better` (full review), `web-design-guidelines`, `design:accessibility-review`, `modern-web-guidance:modern-web-guidance` |
| 3 | New page, site or surface | `frontend-design:frontend-design`, `design-taste-frontend`, `hallmark`, `impeccable`, `modern-web-guidance:modern-web-guidance` |
| 4 | Change or improve existing UI | `impeccable`, `emil-design-eng`, `make-interfaces-feel-better`, `frontend-design:frontend-design`, `modern-web-guidance:modern-web-guidance` |

| Add-on row | Add |
|---|---|
| Motion or interaction | `emil-design-eng` to build it, then `improve-animations` in `review` mode; several elements at once `choreograph`; jank: its `performance` mode; breaks when interrupted: its `interrupt` mode |
| A component changes state: press, loading, error, open/close, tabs, list rows, numbers, toasts | the Motion row, plus `transitions-ds`; `transitions-dev` only when `transitions-ds` has no recipe for it |
| Motion audit (row 2 on UI that animates) | `improve-animations`, in its `remove`, `audit` and `find` modes, in that order |
| Drag, swipe, sheets, springs | `gestures`, `apple-design` |
| User content, lists, counts | `break-ui` |
| Content that loads late (images, fonts, data) | `fix-layout-shift` |
| Phone or installable web app | `mobile-native` |
| Choosing a library / toasts | `pick-ui-library` / `ask-sonner` |
| Several directions wanted | `prototype` |
| Forms, dialogs, menus, tables | `modern-web-guidance:modern-web-guidance`, and `retrieve` the matching guide |
| A motion effect named vaguely | `animation-vocabulary` |

A row 1 fix that grows past its limits becomes row 4.

## Execution Steps

1. Once per task run `scripts/ensure-skills.sh --check` (this skill's folder; no network). Only if it exits 1, run it without flags to install the pinned skills, then ask the user about each skill it still lists.
2. Choose the rows and invoke their skills. Follow each skill's own commands (if a command proxy rewrites `npx`, run it unproxied).
3. On existing UI, measure before editing (step 4) to get the "before" counts. Then build or review following the loaded skills.
4. Measure: `node ~/.claude/skills/impeccable/scripts/detect.mjs --json <changed UI files>`. Rows 2–4 also: axe-core (WCAG 2.2 AA) via Playwright on each changed page at 1440 and 390 px, signed in when the app has auth.
5. Review exhaustively: read `references/exhaustive-review.md` and follow it: E2E on what changed, then the impact % of the code decides which other screens to review.
6. Fix findings, repeat steps 4 and 5 on what the fixes touch, then report.

## Output Contract

- The row number, add-on rows, and every skill invoked; any skill not run, with the reason.
- Findings as a Before/After/Why table (emil format).
- Detector and axe counts before and after, per width, or "not measured: <reason>".
- Exhaustive review: E2E flow before and after, impact table (screen, %, review done), widths, engine used for touch, and what was not verified.
- In a PR body: a "Skills used" section naming each invoked skill and what it changed.

## References

- `references/exhaustive-review.md` — the review every frontend change ends with: E2E on the change, impact %, touch in Safari, focus.
- `references/transitions.md` — how to use the Transitions recipes with Emil's rules: who decides what, and the corrections every recipe needs.
- `references/sources.md` — where each skill comes from and, for third-party ones, the reviewed commit.
- `scripts/ensure-skills.sh` — check and pinned installer (exit 0 complete, 1 missing).
