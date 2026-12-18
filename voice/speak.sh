#!/usr/bin/env bash
# Lit stdin à voix haute (piper local -> lecteur audio du système).
# Les paragraphes (séparés par une ligne vide) sont assemblés avec une pause de VOICE_PARA_PAUSE secondes.
DIR="$HOME/.claude/voice"
. "$DIR/audio.sh"
MODEL="$HOME/.local/share/piper/fr_FR-siwis-medium.onnx"
PAUSE="${VOICE_PARA_PAUSE:-0.7}"
TMPD="$(mktemp -d)"
trap 'rm -rf "$TMPD"' EXIT
text="$(cat)"
[ -z "${text//[[:space:]]/}" ] && exit 0

printf '%s\n' "$text" | awk -v d="$TMPD" 'BEGIN { RS="" } { f = sprintf("%s/p%03d.txt", d, NR); print $0 > f; close(f) }'

n=0
for f in "$TMPD"/p*.txt; do
  "$HOME/.local/bin/piper" -m "$MODEL" -f "${f%.txt}.wav" < "$f" >/dev/null 2>&1 || exit 0
  n=$((n + 1))
done

if [ "$n" -le 1 ]; then
  play "$TMPD/p001.wav"
  exit 0
fi

# Silence au même format que la sortie de piper (22050 Hz mono s16le), puis concaténation.
ffmpeg -hide_banner -loglevel error -f lavfi -i "anullsrc=r=22050:cl=mono" -t "$PAUSE" -c:a pcm_s16le "$TMPD/pause.wav" || exit 0
: > "$TMPD/list.txt"
i=0
for w in "$TMPD"/p*.wav; do
  [ "$i" -gt 0 ] && printf "file '%s'\n" "$TMPD/pause.wav" >> "$TMPD/list.txt"
  printf "file '%s'\n" "$w" >> "$TMPD/list.txt"
  i=$((i + 1))
done
ffmpeg -hide_banner -loglevel error -f concat -safe 0 -i "$TMPD/list.txt" -c copy "$TMPD/all.wav" || exit 0
play "$TMPD/all.wav"
