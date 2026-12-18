#!/usr/bin/env bash
# Enregistre au micro jusqu'à ~1,5 s de silence après la parole (max 30 s), puis transcrit en FR sur stdout.
# Un bip signale le début de l'écoute (une seule fois). Sortie vide = aucune parole détectée.
# Tant qu'aucune parole n'est entendue, l'écoute est relancée en silence (une tentative = 15 s d'attente) :
# aucune nouvelle tentative après VOICE_LISTEN_START_S secondes (défaut 45), pour rester sous le délai de 90 s
# de l'outil Bash (pire cas : tentative démarrée à 45 s + 30 s d'enregistrement + transcription).
# Le serveur whisper (modèle gardé en mémoire) démarre en tâche de fond pendant que l'utilisateur parle.
# Sauvegarde de la version précédente (une seule tentative) : listen.sh.bak
DIR="$HOME/.claude/voice"
. "$DIR/audio.sh"
TMPD="$(mktemp -d)"
WAV="$TMPD/rec.wav"
ERR="$TMPD/err"
trap 'rm -rf "$TMPD"' EXIT

if ! python3 -I "$DIR/transcribe_client.py" /dev/null >/dev/null 2>&1; then
  detach "$DIR/venv/bin/python" "$DIR/whisper_server.py" >/dev/null 2>&1 &
fi

# Transcrit $WAV : attend le serveur (chargement du modèle) jusqu'à ~30 s, sinon repli sans serveur.
transcrire() {
  local out
  for _ in $(seq 1 60); do
    if out="$(python3 -I "$DIR/transcribe_client.py" "$WAV" 2>/dev/null)"; then
      printf '%s' "$out"
      return 0
    fi
    sleep 0.5
  done
  "$DIR/venv/bin/python" "$DIR/transcribe.py" "$WAV" 2>/dev/null
}

DEBUT="$(date +%s)"
LIMITE_DEPART="${VOICE_LISTEN_START_S:-45}"
play "$DIR/beep.wav" >/dev/null 2>&1

while :; do
  if "$DIR/venv/bin/python" "$DIR/record_vad.py" "$WAV" 2>"$ERR"; then
    texte="$(transcrire)"
    if [ -n "$(printf '%s' "$texte" | tr -d '[:space:]')" ]; then
      printf '%s\n' "$texte"
      exit 0
    fi
  fi
  # Rien d'exploitable : nouvelle tentative si on est encore dans la fenêtre de départ.
  if [ $(( $(date +%s) - DEBUT )) -gt "$LIMITE_DEPART" ]; then
    break
  fi
done

# Aucune parole sur toute la fenêtre : diagnostic de la dernière tentative, sortie vide.
[ -s "$ERR" ] && cat "$ERR" >&2
exit 0
