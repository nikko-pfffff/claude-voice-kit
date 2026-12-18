#!/usr/bin/env bash
# Usage : reply_listen.sh "réponse à dire"
# Lit la réponse à voix haute (bloquant, pour ne pas capter ma propre voix), puis écoute et imprime la transcription.
DIR="$HOME/.claude/voice"
if [ -n "$1" ] && [ ! -e "$DIR/.mute" ]; then
  printf '%s' "$1" | "$DIR/speak.sh"
fi
exec "$DIR/listen.sh"
