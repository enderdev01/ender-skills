#!/bin/sh
# Checks every skill ender-ui-quality requires and installs the ones that are missing when their source is
# pinned: third-party skills from the commit that was reviewed (references/sources.md), plugins from their
# marketplace. Skills with no pinned source are only reported: install them after asking the user.
#
#   ensure-skills.sh          check, force-install what can be forced, report the rest
#   ensure-skills.sh --check  check only (fast, no network); prints missing skills, nothing when complete
# Exit 0 when every skill is present at the end, 1 when some still need the user.

SKILLS="$HOME/.claude/skills"
PLUGINS="$HOME/.claude/plugins"
check_only=0; [ "$1" = "--check" ] && check_only=1
missing_user=""
missing_auto=""

have_skill() { [ -f "$SKILLS/$1/SKILL.md" ]; }
have_plugin_skill() { find "$PLUGINS" -path "*/skills/$1/SKILL.md" -print -quit 2>/dev/null | grep -q .; }

# Third-party skill pinned to a reviewed commit: name repo commit path-in-repo
force_git() {
  name=$1 repo=$2 sha=$3 sub=$4
  have_skill "$name" && return 0
  if [ $check_only = 1 ]; then echo "missing (auto-install): $name"; missing_auto="$missing_auto $name"; return 1; fi
  tmp=$(mktemp -d)
  if git -C "$tmp" init -q && git -C "$tmp" fetch -q --depth 1 "https://github.com/$repo.git" "$sha" && git -C "$tmp" checkout -q FETCH_HEAD \
     && [ -f "$tmp/$sub/SKILL.md" ]; then
    cp -R "$tmp/$sub" "$SKILLS/$name" && echo "installed: $name ($repo@${sha%"${sha#???????}"})"
  else
    echo "FAILED: $name ($repo@$sha)"; missing_user="$missing_user $name"
  fi
  rm -rf "$tmp"
}

# Skill shipped by a plugin: skill-folder plugin@marketplace [marketplace-repo to add when it is not known yet]
force_plugin() {
  name=$1 plugin=$2 market=$3
  have_plugin_skill "$name" && return 0
  if [ $check_only = 1 ]; then echo "missing (auto-install): $name ($plugin)"; missing_auto="$missing_auto $name"; return 1; fi
  claude plugin install "$plugin" >/dev/null 2>&1 \
    || { [ -n "$market" ] && claude plugin marketplace add "$market" >/dev/null 2>&1 && claude plugin install "$plugin" >/dev/null 2>&1; } \
    && { echo "installed: $name ($plugin)"; return 0; }
  echo "FAILED: $name ($plugin)"; missing_user="$missing_user $name"
}

# No pinned source: never installed silently; the source is printed so it can be read first.
ask() {
  name=$1 where=$2 source=$3
  case "$where" in plugin) have_plugin_skill "$name" ;; *) have_skill "$name" ;; esac && return 0
  echo "missing (ask the user before installing): $name  <- $source"; missing_user="$missing_user $name"
}

force_git design-taste-frontend Leonxlnx/taste-skill 952435f63acece7d2fcb4b4d3c1786c1c43603e0 skills/taste-skill
force_git make-interfaces-feel-better jakubkrehel/make-interfaces-feel-better 7e2fab591128e6d41fa03e04f4a4926136c0b3cf skills/make-interfaces-feel-better
force_git web-design-guidelines vercel-labs/agent-skills 5a37a6329fbad3666c3207392a6a7c0110e92efb skills/web-design-guidelines
force_plugin frontend-design frontend-design@claude-plugins-official
force_plugin modern-web-guidance modern-web-guidance@googlechrome GoogleChrome/modern-web-guidance
ask impeccable skill https://github.com/pbakaus/impeccable
ask emil-design-eng skill https://github.com/emilkowalski/skills
ask hallmark skill https://github.com/Nutlope/hallmark
ask review-animations skill https://github.com/emilkowalski/skills
ask accessibility-review plugin "design plugin, https://github.com/anthropics/knowledge-work-plugins"

[ -z "$missing_user$missing_auto" ] || exit 1
