#!/usr/bin/env bash
# Hook Stop, boucle /parle (drapeau .loop) : lit la ligne « 🔊 » de la réponse, écoute l'utilisateur, puis relance
# la conversation avec la transcription (decision=block). Le texte complet reste affiché à l'écran.
# Si l'utilisateur demande de répéter, la dernière lecture (.last_speech) est redite sans réveiller le modèle.
# Fin de boucle : mot d'arrêt, ou ~2 min de silence (le hook réécoute seul, sans réveiller le modèle).
# Ne doit jamais bloquer ni échouer bruyamment.
DIR="$HOME/.claude/voice"
. "$DIR/audio.sh"

input="$(cat)"
speak_last() {
  local text
  text="$(printf '%s' "$input" | python3 -I "$DIR/extract_speech.py" 2>/dev/null)"
  [ -z "$text" ] && return 0
  printf '%s' "$text" > "$DIR/.last_speech"
  [ -e "$DIR/.mute" ] && return 0
  printf '%s' "$text" | "$DIR/speak.sh" >/dev/null 2>&1
}
speak_again() {
  [ -e "$DIR/.mute" ] && return 0
  [ -s "$DIR/.last_speech" ] && "$DIR/speak.sh" < "$DIR/.last_speech" >/dev/null 2>&1
}

# Le drapeau .loop appartient à la session qui a lancé /parle : il contient son session_id. Posé par `touch`
# (vide), il est réclamé par la première session dont la transcription mentionne ce drapeau ; les autres
# sessions Claude ouvertes en parallèle restent muettes.
mine=
if [ -e "$DIR/.loop" ]; then
  sid="$(printf '%s' "$input" | python3 -I -c 'import json,sys; print(json.load(sys.stdin).get("session_id",""))' 2>/dev/null)"
  tp="$(printf '%s' "$input" | python3 -I -c 'import json,sys; print(json.load(sys.stdin).get("transcript_path",""))' 2>/dev/null)"
  owner="$(cat "$DIR/.loop" 2>/dev/null)"
  if [ -n "$sid" ] && [ "${#owner}" -lt 10 ]; then
    if [ -n "$tp" ] && grep -q 'voice/\.loop' "$tp" 2>/dev/null; then
      printf '%s' "$sid" > "$DIR/.loop"
      mine=1
    fi
  elif [ "$owner" = "$sid" ]; then
    mine=1
  fi
fi

if [ -n "$mine" ]; then
  speak_last
  # Silence : on réécoute ici, sans réveiller le modèle (aucun token). Une nouvelle écoute ne démarre que
  # dans les VOICE_IDLE_STOP_S premières secondes (défaut 90, pire cas ~135 s, sous le timeout de 240 s du hook) ; ensuite la boucle s'arrête.
  debut="$(date +%s)"
  while :; do
    texte="$("$DIR/listen.sh" 2>/dev/null)"
    # « répète » seulement en phrase courte : « peux-tu répéter la commande en l'adaptant » va au modèle.
    if [ $(( $(printf '%s' "$texte" | wc -w) )) -le 5 ] && printf '%s' "$texte" | grep -qiE '\br[éèe]p[éèe]t(e|er|ez)\b'; then
      speak_again
      debut="$(date +%s)"
      continue
    fi
    [ -n "$(printf '%s' "$texte" | tr -d '[:space:]')" ] && break
    if [ $(( $(date +%s) - debut )) -gt "${VOICE_IDLE_STOP_S:-90}" ]; then rm -f "$DIR/.loop"; exit 0; fi
  done
  printf '%s' "$texte" | python3 -I -c '
import json, re, sys
t = sys.stdin.read().strip()
# Arrêt seulement sur une phrase courte : « le bouton stop ne marche pas » va au modèle.
if len(t.split()) <= 6 and re.search(r"\b(stop|on arrête|c.est bon pour aujourd.hui)\b", t, re.I):
    sys.exit(3)
print(json.dumps({"decision": "block", "reason": "Message vocal de l utilisateur : " + t}))
'
  [ "${PIPESTATUS[1]}" = 3 ] && rm -f "$DIR/.loop"
  exit 0
fi
exit 0
