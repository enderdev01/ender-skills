---
name: ender-ui-quality
description: "Trigger: UI, design, interface, component, screen, button, layout, animation, UI review, visual polish, frontend, diseño, interfaz. Loads every design skill the task needs."
license: Apache-2.0
metadata:
  author: "enderdev01"
  version: "1.2"
---

## Activation Contract

Load before writing, changing or reviewing any user interface: components, pages, CSS, motion, accessibility, UI plans and UI reviews. Load again at the start of each new phase or PR.

## Hard Rules

- First run `scripts/ensure-skills.sh` (this skill's folder). It installs missing pinned skills on its own (reviewed commit or plugin marketplace); for any it reports as "ask", stop and ask the user before installing. Never install a skill from an unpinned or unreviewed source.
- Invoke every skill in the matching row with the Skill tool BEFORE editing or reviewing. Reading this file is not enough.
- Never skip a row skill to save time or tokens; if one cannot run, say which and why.
- `hallmark` and `design-taste-frontend` build new pages and sites; on existing UI use them only when the user names them.
- A review without measurement is incomplete: run the impeccable detector and axe-core.
- List the skills used in every PR body under "Skills used".
- Skills this collection owns are named with the `ender-` prefix.

## Decision Gates

| Task | Invoke (all of them) |
|---|---|
| New page, site or surface | `frontend-design:frontend-design`, `design-taste-frontend`, `hallmark`, `impeccable`, `modern-web-guidance:modern-web-guidance` |
| Change or improve existing UI | `impeccable`, `emil-design-eng`, `make-interfaces-feel-better`, `frontend-design:frontend-design`, `modern-web-guidance:modern-web-guidance` |
| Review or audit | `impeccable` (critique + detector), `emil-design-eng`, `make-interfaces-feel-better` (full review), `web-design-guidelines`, `design:accessibility-review`, `modern-web-guidance:modern-web-guidance` |
| Motion or interaction | add `emil-design-eng`, `review-animations` |
| Forms, dialogs, menus, tables | `modern-web-guidance` must `retrieve` the matching guide |

## Execution Steps

1. Run `scripts/ensure-skills.sh`; resolve anything it reports. Then classify the task with the table and invoke each listed skill.
2. For `modern-web-guidance`, run `npx -y modern-web-guidance@latest search "<query>"` then `retrieve` (if a command proxy rewrites `npx`, run it unproxied).
3. Build or review following the loaded skills.
4. Measure: `node ~/.claude/skills/impeccable/scripts/detect.mjs --json <changed UI files>`; axe-core (WCAG 2.2 AA) via Playwright on changed pages at 1440 and 390 px, signed in when the app has auth.
5. Fix findings, re-measure, then report.

## Output Contract

- Findings as a Before/After/Why table (emil format) plus axe and detector counts before and after.
- PR body section "Skills used" naming each invoked skill and what it changed.

## References

- `references/sources.md` — where each skill comes from and, for third-party ones, the reviewed commit.
- `scripts/ensure-skills.sh` — required-skill check and pinned installer (`--check` for a no-network check).
