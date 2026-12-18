# Fonctions audio portables Linux (PulseAudio/WSLg) / macOS. À sourcer : . "$DIR/audio.sh"
case "$(uname -s)" in
  Darwin)
    play()      { afplay "$1"; }
    stop_play() { pkill -x afplay 2>/dev/null; }
    ;;
  *)
    play()      { paplay "$1"; }
    stop_play() { pkill -x paplay 2>/dev/null; }
    ;;
esac

# Lance une commande détachée du terminal (setsid n'existe pas sur macOS).
detach() {
  if command -v setsid >/dev/null 2>&1; then setsid nohup "$@"; else nohup "$@"; fi
}
