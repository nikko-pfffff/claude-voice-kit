#!/usr/bin/env bash
# Choisit le micro à utiliser (macOS). Parle en continu pendant le test : chaque entrée de chaque
# périphérique est mesurée séparément (3 s), tu choisis celle à mémoriser dans ~/.claude/voice/mic.conf.
# Pour revenir au micro par défaut de macOS : rm ~/.claude/voice/mic.conf
DIR="$HOME/.claude/voice"
[ "$(uname -s)" = "Darwin" ] || { echo "Réservé à macOS (sous Linux, PulseAudio choisit l'entrée)."; exit 1; }

devs="$(ffmpeg -f avfoundation -list_devices true -i "" 2>&1 | sed -n '/audio devices:/,$p' | grep -o '\[[0-9]*\] .*' | sed 's/  \[uid:.*//')"
[ -n "$devs" ] || { echo "Aucune entrée audio trouvée (micro non autorisé pour ce terminal ?)"; exit 1; }
echo "Entrées audio :"; echo "$devs"; echo
read -r -p "Parle sans t'arrêter pendant les mesures. Appuie sur Entrée pour commencer : " _

cands=()
while IFS= read -r line; do
  idx="${line%%]*}"; idx="${idx#[}"; name="${line#*] }"
  for ch in 1 2; do
    db="$(ffmpeg -nostdin -f avfoundation -i ":$idx" -t 3 -af "pan=mono|c0=c$((ch-1)),volumedetect" -f null - 2>&1 | sed -n 's/.*mean_volume: \(-*[0-9.]*\) dB.*/\1/p')"
    [ -z "$db" ] && continue
    # Entrée utilisable = plus forte que le bruit de fond (-60 dB) ; les entrées vides sont écartées.
    awk -v a="$db" 'BEGIN{exit !(a>-60)}' || continue
    cands+=("$idx $ch|$name, entrée $ch|$db")
  done
done <<< "$devs"

[ "${#cands[@]}" -gt 0 ] || { echo "Aucun micro n'a capté de voix."; exit 1; }
echo; echo "Micros ayant capté ta voix :"
i=1; for c in "${cands[@]}"; do IFS='|' read -r _ n d <<< "$c"; echo "  $i) $n ($d dB)"; i=$((i+1)); done
read -r -p "Lequel utiliser ? [1] : " pick; pick="${pick:-1}"
sel="${cands[$((pick-1))]}"; [ -n "$sel" ] || { echo "Choix invalide."; exit 1; }
IFS='|' read -r best bestname _ <<< "$sel"
echo ":${best% *} ${best#* }" > "$DIR/mic.conf"
echo; echo "Micro retenu : $bestname. Mémorisé dans $DIR/mic.conf"
echo "Si tu changes de casque ou de micro, relance ce script, ou supprime mic.conf pour suivre le micro par défaut de macOS."
