# Mode vocal local pour Claude Code — mode opératoire

Dialogue vocal 100 % local et gratuit : tu parles au micro, Claude répond à voix haute.

- **Écoute** : `faster-whisper` (modèle `small`, CPU), gardé en mémoire par un petit serveur local.
- **Voix** : `piper` (voix française `fr_FR-siwis-medium`).
- **Intégration** : skill `/parle` (lance la conversation) + hook `Stop`. Pendant `/parle`, le hook lit la réponse à voix haute, écoute la suite et relance Claude avec la transcription. Hors `/parle`, les échanges restent écrits.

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

Puis dans Claude Code : `/parle`, parler après le bip et vérifier que la réponse est lue.

## Usage

### Déroulé d'un échange

1. `/parle` lance l'écoute (bip). Le script enregistre jusqu'à ~2,2 s de silence après la parole (45 s maximum par phrase, voir `VOICE_MAX_S`) et transcrit en local.
2. Claude répond à l'écran. Si sa réponse écrite dépasse environ 800 caractères (~40 s de lecture) ou si l'essentiel est dans du code ou un tableau, il termine par une ligne `🔊` qui en donne la version parlée ; sinon tout le texte est lu. Si une réponse longue n'a pas de ligne `🔊`, seules les deux premières phrases sont lues (plus la dernière si c'est une question), suivies de « La suite est à l'écran ».
3. Le hook `Stop` lit cette réponse, rouvre le micro (bip) et renvoie ta transcription à Claude comme « Message vocal de l'utilisateur ».
4. Les silences ne réveillent jamais le modèle : le hook réécoute seul (un nouveau bip toutes les ~45 s), puis arrête la boucle après 90 s de silence total (réglable : `VOICE_IDLE_STOP_S`).

### Commandes vocales

| Tu dis | Effet |
|---|---|
| « répète » (5 mots au plus) | Relit la dernière réponse parlée (mémorisée dans `~/.claude/voice/.last_speech`). Traité par le hook seul : le modèle n'est pas appelé, donc sans coût. Le compteur de silence repart à zéro. |
| « stop », « on arrête », « c'est bon pour aujourd'hui » (6 mots au plus) | Termine la boucle. |

La boucle s'arrête aussi à la frappe d'un message au clavier. Elle appartient à la session qui a lancé `/parle` : les autres sessions ouvertes restent muettes.

> **Termine toujours une session vocale en disant « stop ».** C'est ce qui libère le drapeau `~/.claude/voice/.loop`. Fermer la session autrement (fermeture du terminal, `/exit`, `Ctrl+C`) le laisse en place et la session vocale suivante restera muette : voir Dépannage.

### Actions

| Action | Commande |
|---|---|
| Conversation vocale | `/parle` |
| Couper la voix | `touch ~/.claude/voice/.mute` |
| Rétablir la voix | `rm ~/.claude/voice/.mute` |
| Changer de micro (macOS) | `~/.claude/voice/mic_setup.sh` |
| Arrêter le serveur whisper | `pkill -f whisper_server.py` (s'arrête seul après 30 min d'inactivité) |

### Réglages (variables d'environnement)

| Variable | Défaut | Rôle |
|---|---|---|
| `VOICE_SILENCE_END_S` | `2.2` | Silence (en secondes) qui clôt une phrase. À augmenter si tu es coupé pendant tes pauses de réflexion. |
| `VOICE_WAIT_SPEECH_S` | `15` | Attente maximale (en secondes) d'une première parole par tentative d'écoute, avant de relancer en silence. |
| `VOICE_MAX_S` | `45` | Durée maximale (en secondes) d'un enregistrement. À relever avec le délai de l'outil Bash si tu l'allonges. |
| `VOICE_LISTEN_START_S` | `45` | Aucune nouvelle tentative d'écoute après ce délai (en secondes) ; reste sous le délai de 90 s de l'outil Bash. |
| `VOICE_IDLE_STOP_S` | `90` | Silence total (en secondes) après lequel la boucle vocale s'arrête d'elle-même. Le hook Stop a un timeout de 240 s : garde cette valeur + ~45 s sous ce plafond. |
| `VOICE_PARA_PAUSE` | `0.7` | Pause (en secondes) entre deux paragraphes lus. |
| `VOICE_MIC_INPUT`, `VOICE_MIC_CHANNEL` | — | Choix du micro (macOS) ; voir Dépannage. |

## Coût d'usage

L'écoute (whisper) et la voix (piper) sont locales et gratuites : seul le modèle de Claude Code est facturé, et il ne rédige que les réponses. Le coût vient surtout de la relecture du contexte à chaque requête.

- **Silences et « répète »** : le hook réécoute lui-même après un silence et relit la dernière réponse sur « répète », sans appeler le modèle. Aucune requête n'est consommée tant que tu ne dis rien d'autre ; la boucle s'arrête après 90 s sans parole (`VOICE_IDLE_STOP_S`). `listen.sh` réessaie en silence (un seul bip, tentatives de `VOICE_WAIT_SPEECH_S` = 15 s) pendant ~45 s, puis le hook le relance : voir `VOICE_LISTEN_START_S`.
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
| Session muette : la voix ne parle plus alors que `/parle` est lancé | Une autre session (souvent fermée sans dire « stop ») détient encore le drapeau `~/.claude/voice/.loop`. Voir « Libérer une session mal fermée » ci-dessous. |

### Libérer une session mal fermée

Le drapeau `~/.claude/voice/.loop` contient l'identifiant de la session qui possède la boucle vocale : seule celle-ci parle et écoute. Une session fermée sans « stop » le garde, et les autres restent muettes.

1. Ferme les autres sessions vocales, ou dis « stop » dans celle qui est encore ouverte.
2. Libère le drapeau : `rm -f ~/.claude/voice/.loop`.
3. Relance `/parle` dans la session voulue : elle réclame le drapeau.

Si la session courante est déjà en mode vocal, `: > ~/.claude/voice/.loop` remet le drapeau à zéro sans le supprimer : la première session qui termine son tour le réclame. Ne lance pas `/parle` dans deux sessions à la fois.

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
