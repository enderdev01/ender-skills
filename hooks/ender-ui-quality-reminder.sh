#!/bin/sh
# Reminds the agent to load the ender-ui-quality skill (and reports missing required skills). UserPromptSubmit: when the prompt talks about UI.
# PreToolUse (Edit|Write|MultiEdit): when the file being edited is UI, at most once per session every 30 minutes.
# Prints nothing otherwise, and nothing at all without jq or on input that is not the hook JSON.
command -v jq >/dev/null 2>&1 || exit 0
input=$(cat)
j() { printf '%s' "$input" | jq -r "$1" 2>/dev/null; }
b='(^|[^[:alnum:]_])'  # word start that does not depend on the locale, unlike \b
event=$(j '.hook_event_name // empty')
sid=$(j '.session_id // "" | tostring | gsub("[^A-Za-z0-9_-]"; "")')
mark="${TMPDIR:-/tmp}/ender-ui-quality.$sid"

case "$event" in
  UserPromptSubmit)
    # Short words must match whole ("ui" is not "uid" or "build"); the rest are stems ("animaci" = animación, animaciones).
    j '.prompt // empty' | grep -qiE "$b(ui|ux|css|a11y|hero|men(u|ú)s?)([^[:alnum:]_]|\$)|$b(dise(ñ|n)|design|interfa(z|c)|component|pantalla|screen|bot(o|ó)n|button|layout|animaci|animat|estilo|styl|front-?end|accesibil|accessib|reproductor|tarjeta|responsive|tailwind)" || exit 0 ;;
  PreToolUse)
    j '.tool_input.file_path // empty' | grep -qiE '\.(tsx|jsx|css|scss|html|vue|svelte|astro)$' || exit 0
    # Already reminded in this session a moment ago: do not repeat it on every edit.
    [ -z "$sid" ] || [ -z "$(find "$mark" -mmin -30 2>/dev/null)" ] || exit 0 ;;
  *) exit 0 ;;
esac

msg='UI work detected: unless ender-ui-quality is already loaded for this task, invoke it with the Skill tool now and follow its Decision Gates before editing or reviewing.'
# Required skills present? Fast filesystem check, no network. Only reached for UI prompts and files.
gaps=$(sh "$HOME/.claude/skills/ender-ui-quality/scripts/ensure-skills.sh" --check 2>/dev/null)
[ -z "$gaps" ] || msg="$msg Missing required skills: $(printf '%s' "$gaps" | tr '\n' ';') Run ~/.claude/skills/ender-ui-quality/scripts/ensure-skills.sh first: it installs the pinned ones; ask the user before installing any it reports as 'ask'."
[ -z "$sid" ] || touch "$mark" 2>/dev/null
jq -n --arg e "$event" --arg m "$msg" '{hookSpecificOutput:{hookEventName:$e,additionalContext:$m}}'
