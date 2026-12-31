# Skills ender-ui-quality relies on

Each skill below belongs to its authors; this collection only decides when to use them. The pinned
ones were read before being pinned: `ensure-skills.sh` installs exactly that commit, never a moving branch.

| Skill | Author | Source | Pinned commit | What it runs |
|---|---|---|---|---|
| `design-taste-frontend` (Taste) | Leonxlnx | [Leonxlnx/taste-skill](https://github.com/Leonxlnx/taste-skill) `skills/taste-skill` | `952435f` | Node scripts: headless Chrome with a temporary profile, ffmpeg, its own scripts; deletes only its temp/output files; fetches localhost (DevTools), jsdelivr, Google Fonts, Wikimedia Commons |
| `make-interfaces-feel-better` | Jakub Krehel | [jakubkrehel/make-interfaces-feel-better](https://github.com/jakubkrehel/make-interfaces-feel-better) | `120bddc` | Markdown only |
| `web-design-guidelines` | Vercel | [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills) `skills/web-design-guidelines` | `5a37a63` | Fetches its guideline file pinned to a fixed commit |
| `frontend-design` | Anthropic | plugin `frontend-design@claude-plugins-official` ([anthropics/skills](https://github.com/anthropics/skills)) | plugin | Markdown |
| `modern-web-guidance` | Google Chrome | plugin `modern-web-guidance@googlechrome` ([GoogleChrome/modern-web-guidance](https://github.com/GoogleChrome/modern-web-guidance)) | plugin | `npx modern-web-guidance` search/retrieve |
| `impeccable` | Paul Bakaus | [pbakaus/impeccable](https://github.com/pbakaus/impeccable) · [impeccable.style](https://impeccable.style) | ask | Its own scripts (context, detector) |
| 12 web skills: `emil-design-eng`, `improve-animations`, `choreograph`, `animation-vocabulary`, `gestures`, `apple-design`, `break-ui`, `fix-layout-shift`, `mobile-native`, `pick-ui-library`, `ask-sonner`, `prototype` | Emil Kowalski | [emilkowalski/skills](https://github.com/emilkowalski/skills) `skills/<name>` | `3ee2f06` | Markdown only. `fix-layout-shift` has the agent install `playwright-core` in the project and write its own harness. `animate-expo`, `write-swift`, `ask-emil`, `learn-taste` and `ui-research` are not used here |
| `transitions-ds`, `transitions-dev` | Jakub Antalik | [Jakubantalik/transitions.dev](https://github.com/Jakubantalik/transitions.dev) `skills/<name>` | `cc33d35` | Markdown and CSS only. Free for personal and commercial use, but the collection may not be republished: install it from its repo. Its Pro recipes and the `npx transitions-*` commands are not used here |
| `hallmark` | Hallmark contributors | [Nutlope/hallmark](https://github.com/Nutlope/hallmark) | ask | See its repo |
| `design:accessibility-review` | Anthropic | `design` plugin ([anthropics/knowledge-work-plugins](https://github.com/anthropics/knowledge-work-plugins)) | ask | Markdown |

"plugin" means the skill is installed with `claude plugin install` at the version its marketplace serves: it
is not tied to a commit.

"ask" means `ensure-skills.sh` reports the skill and its source instead of installing it: install it from the
source above once you have read it, then add a pinned entry to the script if you want it forced.

To move a pin: clone the repo into an empty folder, read the diff since the pinned commit, update the SHA in
`ensure-skills.sh` and this table. The script only installs what is missing: on a machine that has the older
copy, move that skill's folder away and run it again.
