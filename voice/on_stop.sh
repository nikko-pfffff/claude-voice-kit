#!/usr/bin/env bash
# Hook Stop : lit à voix haute la dernière réponse de l'assistant, uniquement à la sortie de /parle
# (le skill crée le drapeau .speak_next, consommé ici). Ne doit jamais bloquer ni échouer.
DIR="$HOME/.claude/voice"
. "$DIR/audio.sh"
[ -e "$DIR/.speak_next" ] || exit 0
rm -f "$DIR/.speak_next"
[ -e "$DIR/.mute" ] && exit 0

input="$(cat)"
text="$(printf '%s' "$input" | python3 -I "$DIR/extract_speech.py" 2>/dev/null)"
[ -z "$text" ] && exit 0

# Coupe une lecture encore en cours, puis lit en arrière-plan détaché.
pkill -f "$DIR/speak.sh" 2>/dev/null
stop_play
printf '%s' "$text" | detach "$DIR/speak.sh" >/dev/null 2>&1 &
exit 0
