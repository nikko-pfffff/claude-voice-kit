# Mode vocal local pour Claude Code — mode opératoire

Dialogue vocal 100 % local et gratuit : tu parles au micro, Claude répond à voix haute.

- **Écoute** : `faster-whisper` (modèle `small`, CPU), gardé en mémoire par un petit serveur local.
- **Voix** : `piper` (voix française `fr_FR-siwis-medium`).
- **Intégration** : skill `/parle` (boucle de conversation) + hook `Stop` qui lit la réponse finale à la sortie de `/parle` uniquement ; hors `/parle`, les échanges restent écrits.

## Pré-requis

- **Linux / WSL2** (Windows 11 avec WSLg) : serveur audio PulseAudio. Sur WSL2, `PULSE_SERVER` doit pointer vers `/mnt/wslg/PulseServer`. Micro autorisé côté Windows (Paramètres > Confidentialité > Microphone). Droits `sudo` (une fois, pour `apt`).
- **macOS** : [Homebrew](https://brew.sh) installé. Lecture via `afplay`, enregistrement via `ffmpeg` (avfoundation). Au premier lancement, macOS demande l'accès au micro pour le terminal : accepter (Réglages Système > Confidentialité et sécurité > Microphone).
- ~1 Go d'espace disque, ~1,5 Go de RAM pendant l'usage, accès internet pour les téléchargements.
- Windows natif : non couvert (utiliser WSL2).

> **Plateformes testées :** Linux (WSL2 + WSLg) et macOS (Apple Silicon, micro intégré et interface USB). Windows natif n'est pas couvert.

## Installation (5 minutes + téléchargements)

1. Copier le kit sur l'autre machine et le décompresser :
   ```bash
   tar xzf claude-voice-kit.tar.gz
   cd claude-voice-kit
   ```
2. Lancer l'installation :
   ```bash
   ./install.sh
   ```
   Le script est relançable sans risque. Il :
   1. installe `pulseaudio-utils`, `ffmpeg`, `curl` (sudo) ;
   2. installe `uv` s'il manque ;
   3. copie les scripts dans `~/.claude/voice/` et le skill dans `~/.claude/skills/parle/` ;
   4. installe Piper et télécharge la voix française ;
   5. crée un venv avec `faster-whisper` et télécharge le modèle (~460 Mo) ;
   6. ajoute le hook `Stop` à `~/.claude/settings.json` sans toucher au reste.
3. Dans Claude Code, taper `/hooks` (ou redémarrer) pour charger le hook.

## Vérification

```bash
echo "Bonjour, ceci est un test" | ~/.claude/voice/speak.sh   # tu dois entendre la voix
~/.claude/voice/listen.sh                                     # bip, parle, le texte s'affiche
```

Puis dans Claude Code : poser une question au clavier (la réponse est lue), puis `/parle`.

## Usage

| Action | Commande |
|---|---|
| Conversation vocale | `/parle` (parle après le bip ; dire « on arrête » pour sortir) |
| Couper la voix | `touch ~/.claude/voice/.mute` |
| Rétablir la voix | `rm ~/.claude/voice/.mute` |
| Changer de micro (macOS) | `~/.claude/voice/mic_setup.sh` |
| Arrêter le serveur whisper | `pkill -f whisper_server.py` (s'arrête seul après 30 min d'inactivité) |

## Coût d'usage

L'écoute (whisper) et la voix (piper) sont locales et gratuites : seul le modèle de Claude Code est facturé, et il ne rédige que les réponses. Le coût vient surtout de la relecture du contexte à chaque requête.

- **Silences** : `listen.sh` réessaie en silence (un seul bip) tant qu'aucune parole n'est entendue, puis rend la main après environ une minute. Cela évite qu'une requête soit consommée à chaque silence de 15 s. Réglage : `VOICE_LISTEN_START_S` (défaut `45` : plus aucune tentative démarrée après ce délai en secondes ; le total reste sous le délai de 90 s de l'outil Bash).
- **Questions simples** : ouvrir une session courte (`/clear`) sur un modèle léger (`/model`, Haiku), et garder le modèle courant pour les décisions critiques.
- **Contexte long** : le coût de chaque requête croît avec la taille du contexte (et certains modèles légers passent à une grille plus chère au-delà de 100 000 tokens) ; suggérer `/clear` ou une nouvelle session avant de continuer en vocal.

## Dépannage

| Symptôme | Cause / solution |
|---|---|
| Pas de son (Linux/WSL2) | `echo $PULSE_SERVER` doit être défini ; `pactl list short sinks` ; volume Windows. |
| Micro muet (Linux/WSL2) | `pactl list short sources` ; autoriser le micro dans Windows puis `wsl --shutdown`. |
| Mauvais micro ou niveau trop bas (macOS) | Par défaut le kit suit l'entrée choisie dans Réglages Système > Son (casque compris). Pour en fixer une autre : `~/.claude/voice/mic_setup.sh` (teste chaque entrée, tu choisis, mémorisé dans `~/.claude/voice/mic.conf` ; supprimer ce fichier pour revenir au défaut de macOS). `mic.conf` prime sur les variables d'environnement. Sans assistant (et sans `mic.conf`) : `VOICE_MIC_INPUT=":1"` (index donné par `ffmpeg -f avfoundation -list_devices true -i ""`) et `VOICE_MIC_CHANNEL=1` pour garder une seule entrée d'une interface audio. |
| Message `[voice] aucune parole` | Il indique le micro utilisé, le pic mesuré et le seuil. Pic bien sous le seuil : mauvais micro ou volume d'entrée trop bas. |
| `piper` ne s'installe pas (macOS) | Essayer `uv tool install --python 3.12 piper-tts`, ou à défaut utiliser la commande `say -v Thomas` à la place de Piper dans `speak.sh`. |
| Rien de transcrit | Parler après le bip ; se rapprocher du micro ; vérifier le bruit ambiant. |
| `CERTIFICATE_VERIFY_FAILED` | Proxy d'entreprise : les modèles sont téléchargés avec `curl` par le script, ne pas laisser Python les télécharger. |
| Hook sans effet | Relancer `/hooks` ou Claude Code ; `python3 -c "import json;json.load(open('$HOME/.claude/settings.json'))"`. |
| Transcription lente | Premier appel = chargement du modèle (~5 s). Remplacer `small` par `base` dans `whisper_server.py` si la machine est faible. |

## Où sont les choses

| Élément | Chemin |
|---|---|
| Scripts | `~/.claude/voice/` |
| Skill | `~/.claude/skills/parle/SKILL.md` |
| Voix Piper | `~/.local/share/piper/` |
| Modèle whisper | `~/.local/share/whisper/faster-whisper-small/` |
| Hook | `~/.claude/settings.json` > `hooks.Stop` |

## Désinstallation

```bash
rm -rf ~/.claude/voice ~/.claude/skills/parle ~/.local/share/piper ~/.local/share/whisper
uv tool uninstall piper-tts
# puis retirer l'entrée hooks.Stop correspondante de ~/.claude/settings.json
```
