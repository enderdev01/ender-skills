<div align="center">

# ender-skills

**Agent skills that make coding agents use every design skill they have — every time.**

[![License: Apache-2.0](https://img.shields.io/badge/license-Apache--2.0-0b0f19?style=flat-square)](LICENSE)
[![Skills](https://img.shields.io/badge/skills-1-3b82f6?style=flat-square)](#the-skill)
[![Built for Claude Code](https://img.shields.io/badge/built%20for-Claude%20Code-d97757?style=flat-square)](https://docs.claude.com/en/docs/claude-code)
[![Credits](https://img.shields.io/badge/stands%20on-25%20skills-8b5cf6?style=flat-square)](#credits)

</div>

---

Coding agents ship with great design skills installed and then forget to load them. One skill gets used at
the start of a task, the rest sit idle, and a review ends up being "it looks fine".

**`ender-ui-quality`** fixes that with three parts that work together:

| | Part | What it does |
|---|---|---|
| 1 | **The skill** | A table that maps each kind of UI task to *every* skill it needs, plus non-negotiable rules: measure before you claim, list the skills used in the PR. |
| 2 | **The installer** | `ensure-skills.sh --check` looks for the required skills once per task, with no network. Missing ones with a pinned, reviewed source are then installed on the spot; the rest are reported with their source so a person decides. |
| 3 | **The hook** | Fires when a prompt talks about UI or before an edit to a UI file, and reminds the agent to load the skill. It does not rely on the agent remembering. On edits it speaks at most once every 30 minutes per session. |

## How it works

```mermaid
flowchart LR
    A["Prompt about UI<br/>or edit to .tsx / .css / .html"] --> B{{"hook"}}
    B --> C["ensure-skills.sh<br/>installs pinned skills,<br/>asks for the rest"]
    C --> D["ender-ui-quality<br/>picks the row for the task"]
    D --> E["load every skill in the row"]
    E --> F["build or review"]
    F --> G["measure<br/>impeccable detector + axe-core"]
    G --> H["PR lists<br/>the skills used"]
```

## The skill

### `ender-ui-quality`

A task takes one row, the first that matches from the top, plus every add-on that applies.

| Task | Skills it loads — all of them |
|---|---|
| **1 · Tiny fix** (one file, 10 changed lines or fewer, nothing new) | `make-interfaces-feel-better` (quick review), plus the detector on the file |
| **2 · Review or audit** | `impeccable` (critique + detector) · `emil-design-eng` · `make-interfaces-feel-better` · `web-design-guidelines` · `design:accessibility-review` · `modern-web-guidance` |
| **3 · New page, site or surface** | `frontend-design` · `design-taste-frontend` · `hallmark` · `impeccable` · `modern-web-guidance` |
| **4 · Change or improve existing UI** | `impeccable` · `emil-design-eng` · `make-interfaces-feel-better` · `frontend-design` · `modern-web-guidance` |
| **Add-on · Motion or interaction** | `emil-design-eng` · `review-animations` · new animation `animate` · groups `choreograph` · jank `animation-performance` |
| **Add-on · A component changes state** (press, loading, error, open/close, tabs, rows, numbers) | the motion row, plus `transitions-ds`; `transitions-dev` when it has no recipe |
| **Add-on · Motion audit** | `improve-animations` · `find-animation-opportunities` · `remove-animations` |
| **Add-on · Drag, swipe, sheets, springs** | `gestures` · `apple-design` |
| **Add-on · User content, lists, counts** | `break-ui` |
| **Add-on · Content that loads late** | `fix-layout-shift` |
| **Add-on · Phone or installable web app** | `mobile-native` |
| **Add-on · Choosing a library / toasts** | `pick-ui-library` / `ask-sonner` |
| **Add-on · Several directions wanted** | `prototype` |
| **Add-on · A motion effect named vaguely** | `animation-vocabulary` |
| **Add-on · Forms, dialogs, menus, tables** | `modern-web-guidance` retrieves the matching guide |

**Rules the agent cannot skip**

- Check required skills once per task; never install from an unpinned or unreviewed source.
- Load every skill in the row with the Skill tool *before* editing or reviewing, once per task.
- No result without numbers: the `impeccable` detector, and from row 2 on axe-core (WCAG 2.2 AA) at 1440 px and 390 px, signed in when the app has auth. What could not be measured is reported as "not measured" with the reason.
- Every frontend change, even a tiny fix, ends with an exhaustive review: E2E on what changed, an impact % from the code to decide which other screens to check, real taps in Safari, no focus ring left after a tap, and a visible one with the keyboard.
- The report names the row and the skills invoked; findings come as a Before / After / Why table; the PR body lists the skills used.

## Install

**With the skills CLI**

```sh
npx skills add enderdev01/ender-skills
```

**By hand (Claude Code)**

```sh
git clone https://github.com/enderdev01/ender-skills.git
cp -R ender-skills/skills/ender-ui-quality ~/.claude/skills/
~/.claude/skills/ender-ui-quality/scripts/ensure-skills.sh   # installs the pinned skills, lists the rest
```

**The hook (recommended)** — copy it and register it in `~/.claude/settings.json`:

```sh
mkdir -p ~/.claude/hooks && cp ender-skills/hooks/ender-ui-quality-reminder.sh ~/.claude/hooks/
```

```json
{
  "hooks": {
    "UserPromptSubmit": [
      { "hooks": [{ "type": "command", "command": "~/.claude/hooks/ender-ui-quality-reminder.sh", "timeout": 5 }] }
    ],
    "PreToolUse": [
      { "matcher": "Edit|Write|MultiEdit", "hooks": [{ "type": "command", "command": "~/.claude/hooks/ender-ui-quality-reminder.sh", "timeout": 5 }] }
    ]
  }
}
```

Merge these entries into your existing `hooks` arrays rather than replacing them. The hook needs `jq` (without it,
it stays silent); its skill check is a filesystem lookup that runs only for UI prompts and files and takes
well under a second.

## What gets installed automatically

`ensure-skills.sh` only forces what it can pin. Everything else is reported with its source, so you read it
before it runs on your machine. A skill folder is fetched whole and then moved into place in one step, and the
fetched commit is compared with the pin. Exit code 0 means complete, 1 means something is missing.

| Skill | When missing | Pinned to |
|---|---|---|
| `design-taste-frontend` | installed | `Leonxlnx/taste-skill@952435f` |
| `make-interfaces-feel-better` | installed | `jakubkrehel/make-interfaces-feel-better@7e2fab5` |
| `web-design-guidelines` | installed | `vercel-labs/agent-skills@5a37a63` |
| `frontend-design` | installed | plugin `frontend-design@claude-plugins-official` (marketplace version, no commit pin) |
| `modern-web-guidance` | installed | plugin `modern-web-guidance@googlechrome` (marketplace version, no commit pin) |
| 17 skills by Emil Kowalski (`emil-design-eng`, `review-animations`, `animate`, `choreograph`, `gestures`, `break-ui`, `fix-layout-shift`…) | installed | `emilkowalski/skills@f2a50de` |
| `transitions-ds`, `transitions-dev` by Jakub Antalik | installed | `Jakubantalik/transitions.dev@cc33d35` |
| `impeccable`, `hallmark`, `design:accessibility-review` | **asks**, prints the source | — |

Each pinned commit was read before it was pinned: what it runs is written down in
[`references/sources.md`](skills/ender-ui-quality/references/sources.md).

## Credits

This collection writes none of the design knowledge it uses. It decides **when** to use it. All of it
belongs to these authors:

| Skill | By | Source |
|---|---|---|
| `impeccable` | Paul Bakaus | [pbakaus/impeccable](https://github.com/pbakaus/impeccable) · [impeccable.style](https://impeccable.style) |
| `emil-design-eng`, `review-animations`, `animate`, `choreograph`, `animation-performance`, `improve-animations`, `find-animation-opportunities`, `remove-animations`, `animation-vocabulary`, `gestures`, `apple-design`, `break-ui`, `fix-layout-shift`, `mobile-native`, `pick-ui-library`, `ask-sonner`, `prototype` | Emil Kowalski | [emilkowalski/skills](https://github.com/emilkowalski/skills) |
| `design-taste-frontend` | Leonxlnx | [Leonxlnx/taste-skill](https://github.com/Leonxlnx/taste-skill) |
| `make-interfaces-feel-better` | Jakub Krehel | [jakubkrehel/make-interfaces-feel-better](https://github.com/jakubkrehel/make-interfaces-feel-better) |
| `transitions-ds`, `transitions-dev` | Jakub Antalik | [Jakubantalik/transitions.dev](https://github.com/Jakubantalik/transitions.dev) · [transitions.dev](https://transitions.dev) |
| `hallmark` | Hallmark contributors | [Nutlope/hallmark](https://github.com/Nutlope/hallmark) |
| `web-design-guidelines` | Vercel | [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills) |
| `frontend-design` | Anthropic | [anthropics/skills](https://github.com/anthropics/skills) |
| `design:accessibility-review` | Anthropic | [anthropics/knowledge-work-plugins](https://github.com/anthropics/knowledge-work-plugins) |
| `modern-web-guidance` | Google Chrome | [GoogleChrome/modern-web-guidance](https://github.com/GoogleChrome/modern-web-guidance) |

## Contributing

Issues and pull requests are welcome. Skills owned by this collection use the `ender-` prefix. To pin a new
third-party skill, read its code, add it to `ensure-skills.sh` at a fixed commit, and document what it runs in
`references/sources.md`.

<details>
<summary><b>En español</b></summary>

<br/>

Los agentes de código traen buenas skills de diseño instaladas y se olvidan de cargarlas.
**`ender-ui-quality`** lo resuelve con tres piezas: una **skill** que asigna a cada tipo de tarea de UI todas
las skills que necesita, un **instalador** (`ensure-skills.sh`) que una vez por tarea instala las que tienen
un origen revisado y fijado y pregunta por las demás, y un **hook** que se lo recuerda al agente cuando un
mensaje habla de UI o antes de editar un archivo de interfaz.

Instalación: `npx skills add enderdev01/ender-skills`, o copia `skills/ender-ui-quality` a
`~/.claude/skills/` y corre `scripts/ensure-skills.sh`. Todo el conocimiento de diseño es de sus autores
(ver Créditos); esta colección solo decide cuándo usarlo.

</details>

---

<div align="center">
<sub>Apache-2.0 · made by <a href="https://github.com/enderdev01">Ender</a></sub>
</div>
