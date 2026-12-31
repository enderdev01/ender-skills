#!/bin/sh
# Checks every skill ender-ui-quality requires and installs the ones that are missing when their source is
# pinned: third-party skills from the commit that was reviewed (references/sources.md), plugins from their
# marketplace. Skills with no pinned source are only reported: install them after asking the user.
#
#   ensure-skills.sh          check, force-install what can be forced, report the rest
#   ensure-skills.sh --check  check only (fast, no network, no writes); prints missing skills, nothing when complete
# Exit 0 when every skill is present at the end, 1 when some are missing, 2 on a usage error.
set -u

case "${1:-}" in
  "") check_only=0 ;;
  --check) check_only=1 ;;
  *) echo "usage: ensure-skills.sh [--check]" >&2; exit 2 ;;  # a typo must never fall through to an install
esac
[ -n "${HOME:-}" ] || { echo "ensure-skills.sh: HOME is not set" >&2; exit 2; }

SKILLS="$HOME/.claude/skills"
PLUGINS="$HOME/.claude/plugins"
missing=0
tmp=""
trap '[ -z "$tmp" ] || rm -rf "$tmp"' EXIT
trap 'exit 130' INT TERM
export GIT_TERMINAL_PROMPT=0  # fail instead of waiting for credentials

# -s: an empty SKILL.md is not an installed skill. Symlinked skill folders are followed.
have_skill() { [ -s "$SKILLS/$1/SKILL.md" ]; }
# marketplaces/ holds the catalogue of every plugin, installed or not: finding a skill there proves nothing.
have_plugin_skill() {
  [ -d "$PLUGINS" ] && find -H "$PLUGINS" -path "$PLUGINS/marketplaces" -prune -o \
    -path "*/skills/$1/SKILL.md" -size +0 -print -quit 2>/dev/null | grep -q .
}
fail() { echo "FAILED: $1: $2"; missing=1; }

# Third-party skill pinned to a reviewed commit: name repo commit path-in-repo
force_git() {
  name=$1 repo=$2 sha=$3 sub=$4
  have_skill "$name" && return 0
  if [ "$check_only" = 1 ]; then echo "missing (auto-install): $name"; missing=1; return 0; fi
  if [ -e "$SKILLS/$name" ] || [ -L "$SKILLS/$name" ]; then
    fail "$name" "$SKILLS/$name exists without a valid SKILL.md; move it away and run again"; return 0
  fi
  command -v git >/dev/null 2>&1 || { fail "$name" "git not found"; return 0; }
  # Fetched next to the destination so the final step is one rename: the skill folder is whole or absent.
  mkdir -p "$SKILLS" && tmp=$(mktemp -d "$SKILLS/.ender-install.XXXXXX") || { fail "$name" "cannot write to $SKILLS"; return 0; }
  if git -C "$tmp" init -q \
     && git -C "$tmp" -c http.lowSpeedLimit=1000 -c http.lowSpeedTime=20 fetch -q --depth 1 "https://github.com/$repo.git" "$sha" \
     && git -C "$tmp" checkout -q FETCH_HEAD \
     && [ "$(git -C "$tmp" rev-parse HEAD)" = "$sha" ] \
     && [ -s "$tmp/$sub/SKILL.md" ] \
     && mv "$tmp/$sub" "$SKILLS/$name"; then
    echo "installed: $name ($repo@${sha%"${sha#???????}"})"
  else
    fail "$name" "could not install $repo@$sha (network down, or the commit or folder is gone)"
  fi
  rm -rf "$tmp"; tmp=""
}

# Skill shipped by a plugin: skill-folder plugin@marketplace [marketplace-repo to add when it is not known yet]
force_plugin() {
  name=$1 plugin=$2 market=${3:-}
  have_plugin_skill "$name" && return 0
  if [ "$check_only" = 1 ]; then echo "missing (auto-install): $name ($plugin)"; missing=1; return 0; fi
  command -v claude >/dev/null 2>&1 || { fail "$name" "claude CLI not found; run: claude plugin install $plugin"; return 0; }
  claude plugin install "$plugin" </dev/null >/dev/null 2>&1 \
    || { [ -n "$market" ] && claude plugin marketplace add "$market" </dev/null >/dev/null 2>&1 \
         && claude plugin install "$plugin" </dev/null >/dev/null 2>&1; }
  if have_plugin_skill "$name"; then echo "installed: $name ($plugin); reload plugins or restart the session to load it"
  else fail "$name" "claude plugin install $plugin did not provide the skill"; fi
}

# No pinned source: never installed silently; the source is printed so it can be read first.
ask() {
  name=$1 where=$2 source=$3
  case "$where" in plugin) have_plugin_skill "$name" ;; *) have_skill "$name" ;; esac && return 0
  echo "missing (ask the user before installing): $name  <- $source"; missing=1
}

force_git design-taste-frontend Leonxlnx/taste-skill 952435f63acece7d2fcb4b4d3c1786c1c43603e0 skills/taste-skill
force_git make-interfaces-feel-better jakubkrehel/make-interfaces-feel-better 7e2fab591128e6d41fa03e04f4a4926136c0b3cf skills/make-interfaces-feel-better
force_git web-design-guidelines vercel-labs/agent-skills 5a37a6329fbad3666c3207392a6a7c0110e92efb skills/web-design-guidelines
force_plugin frontend-design frontend-design@claude-plugins-official
force_plugin modern-web-guidance modern-web-guidance@googlechrome GoogleChrome/modern-web-guidance
# Emil Kowalski's web skills (text only, reviewed at this commit). Left out: animate-expo, write-swift (not web),
# ask-emil (a router this table replaces), learn-taste (user-invoked only).
EMIL=f2a50de0df80919bea4a498af1c7d2b38bce5ebf
for s in emil-design-eng review-animations animate choreograph animation-performance improve-animations \
         find-animation-opportunities remove-animations animation-vocabulary gestures apple-design break-ui \
         fix-layout-shift mobile-native pick-ui-library ask-sonner prototype; do
  force_git "$s" emilkowalski/skills "$EMIL" "skills/$s"
done
# Jakub Antalik's motion recipes (Markdown and CSS only, reviewed at this commit). Left out: transitions-polish
# (transitions-ds restates its rules) and transitions-ui-generation (niche effect). Free to use, not to republish:
# install from the source, never copy them into this repo.
TRANSITIONS=cc33d357f8b58122b30d722fd08468a16ca30716
for s in transitions-ds transitions-dev; do
  force_git "$s" Jakubantalik/transitions.dev "$TRANSITIONS" "skills/$s"
done
ask impeccable skill https://github.com/pbakaus/impeccable
ask hallmark skill https://github.com/Nutlope/hallmark
ask accessibility-review plugin "design plugin, https://github.com/anthropics/knowledge-work-plugins"

[ "$missing" = 0 ] || exit 1
