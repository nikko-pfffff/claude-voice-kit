#!/usr/bin/env bash
# Installe le mode vocal local de Claude Code (Piper = voix, faster-whisper = écoute).
# Usage : ./install.sh   (depuis le dossier du kit). Relançable sans risque.
set -euo pipefail
KIT="$(cd "$(dirname "$0")" && pwd)"
VOICE="$HOME/.claude/voice"
PIPER_DIR="$HOME/.local/share/piper"
WHISPER_DIR="$HOME/.local/share/whisper/faster-whisper-small"

echo "== 1/6 Paquets système"
if [ "$(uname -s)" = "Darwin" ]; then
  command -v brew >/dev/null || { echo "Homebrew requis : https://brew.sh"; exit 1; }
  command -v ffmpeg >/dev/null || brew install ffmpeg
  # python3 et curl sont fournis par macOS (Xcode Command Line Tools).
else
  if ! command -v paplay >/dev/null || ! command -v ffmpeg >/dev/null || ! command -v curl >/dev/null; then
    sudo apt install -y pulseaudio-utils ffmpeg curl
  fi
fi

echo "== 2/6 uv"
command -v uv >/dev/null || curl -LsSf https://astral.sh/uv/install.sh | sh
export PATH="$HOME/.local/bin:$PATH"

echo "== 3/6 Scripts du kit -> $VOICE"
mkdir -p "$VOICE" "$HOME/.claude/skills/parle"
find "$KIT/voice" -maxdepth 1 -type f -exec cp {} "$VOICE"/ \;
chmod +x "$VOICE"/*.sh
cp "$KIT"/skills/parle/SKILL.md "$HOME/.claude/skills/parle/"

echo "== 4/6 Piper (voix) + modèle français"
uv tool install piper-tts
mkdir -p "$PIPER_DIR"
B=https://huggingface.co/rhasspy/piper-voices/resolve/main/fr/fr_FR/siwis/medium
for f in fr_FR-siwis-medium.onnx fr_FR-siwis-medium.onnx.json; do
  [ -s "$PIPER_DIR/$f" ] || curl -sSL -o "$PIPER_DIR/$f" "$B/$f"
done

echo "== 5/6 faster-whisper (écoute) + modèle small (~460 Mo, via curl : Python refuse parfois le SSL du proxy)"
[ -d "$VOICE/venv" ] || uv venv -q "$VOICE/venv"
uv pip install -q --python "$VOICE/venv/bin/python" faster-whisper
mkdir -p "$WHISPER_DIR"
W=https://huggingface.co/Systran/faster-whisper-small/resolve/main
for f in config.json model.bin tokenizer.json vocabulary.txt; do
  [ -s "$WHISPER_DIR/$f" ] || curl -sSL -o "$WHISPER_DIR/$f" "$W/$f"
done

echo "== 6/6 Hook Stop dans ~/.claude/settings.json (fusion, sans écraser l'existant)"
python3 - "$HOME/.claude/settings.json" "$VOICE/on_stop.sh" <<'EOF'
import json, os, sys
path, cmd = sys.argv[1], sys.argv[2]
cfg = json.load(open(path)) if os.path.exists(path) else {}
stops = cfg.setdefault("hooks", {}).setdefault("Stop", [])
if not any(h.get("command") == cmd for e in stops for h in e.get("hooks", [])):
    stops.append({"hooks": [{"type": "command", "command": cmd, "timeout": 240}]})
    os.makedirs(os.path.dirname(path), exist_ok=True)
    json.dump(cfg, open(path, "w"), indent=2, ensure_ascii=False)
    print("hook ajouté")
else:
    print("hook déjà présent")
EOF

echo
echo "Installation terminée. Tests :"
echo "  echo 'Bonjour' | $VOICE/speak.sh     # voix"
echo "  $VOICE/listen.sh                     # bip, parle, la transcription s'affiche"
echo "Puis dans Claude Code : /hooks (ou redémarrer) et /parle."
