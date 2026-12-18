#!/usr/bin/env bash
# Enregistre au micro jusqu'à ~1,5 s de silence après la parole (max 30 s), puis transcrit en FR sur stdout.
# Un bip signale le début de l'écoute. Sortie vide = aucune parole détectée.
# Le serveur whisper (modèle gardé en mémoire) démarre en tâche de fond pendant que l'utilisateur parle.
DIR="$HOME/.claude/voice"
. "$DIR/audio.sh"
TMPD="$(mktemp -d)"
WAV="$TMPD/rec.wav"
trap 'rm -rf "$TMPD"' EXIT

if ! python3 -I "$DIR/transcribe_client.py" /dev/null >/dev/null 2>&1; then
  detach "$DIR/venv/bin/python" "$DIR/whisper_server.py" >/dev/null 2>&1 &
fi

play "$DIR/beep.wav" >/dev/null 2>&1
"$DIR/venv/bin/python" "$DIR/record_vad.py" "$WAV" || exit 0

# Attend le serveur (chargement du modèle) jusqu'à ~30 s, sinon repli sur le mode sans serveur.
for _ in $(seq 1 60); do
  if out="$(python3 -I "$DIR/transcribe_client.py" "$WAV" 2>/dev/null)"; then
    printf '%s\n' "$out"
    exit 0
  fi
  sleep 0.5
done
"$DIR/venv/bin/python" "$DIR/transcribe.py" "$WAV" 2>/dev/null
