#!/usr/bin/env bash
# Hook Stop. Deux modes :
# - boucle /parle (drapeau .loop) : lit la ligne « 🔊 » de la réponse, écoute l'utilisateur, puis relance la
#   conversation avec la transcription (decision=block). Le texte complet reste affiché à l'écran.
#   Fin de boucle : mot d'arrêt, ou 3 silences d'affilée (compteur dans .loop).
# - sortie de /parle (drapeau .speak_next) : lit la réponse finale une seule fois.
# Ne doit jamais bloquer ni échouer bruyamment.
DIR="$HOME/.claude/voice"
. "$DIR/audio.sh"

input="$(cat)"
speak_last() {
  [ -e "$DIR/.mute" ] && return 0
  local text
  text="$(printf '%s' "$input" | python3 -I "$DIR/extract_speech.py" 2>/dev/null)"
  [ -z "$text" ] && return 0
  printf '%s' "$text" | "$DIR/speak.sh" >/dev/null 2>&1
}

if [ -e "$DIR/.loop" ]; then
  speak_last
  texte="$("$DIR/listen.sh" 2>/dev/null)"
  if [ -z "$(printf '%s' "$texte" | tr -d '[:space:]')" ]; then
    n=$(( $(cat "$DIR/.loop" 2>/dev/null || echo 0) + 1 ))
    if [ "$n" -ge 3 ]; then rm -f "$DIR/.loop"; exit 0; fi
    printf '%s' "$n" > "$DIR/.loop"
    texte="(silence)"
  else
    printf '0' > "$DIR/.loop"
  fi
  printf '%s' "$texte" | python3 -I -c '
import json, re, sys
t = sys.stdin.read().strip()
if re.search(r"\b(stop|on arrête|c.est bon pour aujourd.hui)\b", t, re.I):
    sys.exit(3)
print(json.dumps({"decision": "block", "reason": "Message vocal de l utilisateur : " + t}))
'
  [ "${PIPESTATUS[1]}" = 3 ] && rm -f "$DIR/.loop"
  exit 0
fi

[ -e "$DIR/.speak_next" ] || exit 0
rm -f "$DIR/.speak_next"
[ -e "$DIR/.mute" ] && exit 0
text="$(printf '%s' "$input" | python3 -I "$DIR/extract_speech.py" 2>/dev/null)"
[ -z "$text" ] && exit 0
pkill -f "$DIR/speak.sh" 2>/dev/null
stop_play
printf '%s' "$text" | detach "$DIR/speak.sh" >/dev/null 2>&1 &
exit 0
