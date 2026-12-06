#!/bin/sh
# Reminds the agent to load the ender-ui-quality skill (and reports missing required skills). UserPromptSubmit: when the prompt talks about UI.
# PreToolUse (Edit|Write|MultiEdit): when the file being edited is UI. Prints nothing otherwise.
input=$(cat)
msg='UI work detected: invoke the ender-ui-quality skill with the Skill tool now (if not already loaded for this task/phase), then every skill its Decision Gates table lists for this task, before editing or reviewing.'
event=$(printf '%s' "$input" | jq -r '.hook_event_name // empty')
# Required skills present? Fast filesystem check, no network. Missing ones go into the reminder.
gaps=$("$HOME/.claude/skills/ender-ui-quality/scripts/ensure-skills.sh" --check 2>/dev/null)
[ -n "$gaps" ] && msg="$msg Missing required skills: $(printf '%s' "$gaps" | tr '\n' ';') Run ~/.claude/skills/ender-ui-quality/scripts/ensure-skills.sh first: it installs the pinned ones; ask the user before installing any it reports as 'ask'."

case "$event" in
  UserPromptSubmit)
    printf '%s' "$input" | jq -r '.prompt // empty' | grep -qiE '\b(ui|ux|diseñ|design|interfaz|componente|pantalla|bot[oó]n|layout|animaci|css|estilo|frontend|accesibil|revisi[oó]n|mejora|reproductor|tarjeta|hero|men[uú])' || exit 0
    jq -n --arg m "$msg" '{hookSpecificOutput:{hookEventName:"UserPromptSubmit",additionalContext:$m}}' ;;
  PreToolUse)
    printf '%s' "$input" | jq -r '.tool_input.file_path // empty' | grep -qiE '\.(tsx|jsx|css|scss|html|vue|svelte|astro)$' || exit 0
    jq -n --arg m "$msg" '{hookSpecificOutput:{hookEventName:"PreToolUse",additionalContext:$m}}' ;;
esac
