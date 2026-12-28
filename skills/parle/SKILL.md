---
name: parle
description: Conversation vocale locale. Écoute l'utilisateur au micro (faster-whisper), traite la transcription comme son message, et répond brièvement (le hook Stop lit la réponse à voix haute avec piper). À utiliser quand l'utilisateur tape /parle ou veut dialoguer à voix haute.
---

# Parle — dialogue vocal

## Boucle

1. Premier tour : lance `~/.claude/voice/listen.sh` avec Bash (timeout 90000 ms). Le script bipe, enregistre jusqu'à ~1,5 s de silence, puis imprime la transcription française sur stdout.
2. Sortie vide : relance l'écoute sans rien dire (3 silences d'affilée = arrêt de la boucle, dis-le).
3. Traite la transcription comme le message de l'utilisateur et prépare ta réponse (outils autorisés si la demande l'exige).
4. Tours suivants : **ne termine pas ton tour par du texte seul** (le hook Stop ne lit qu'en fin de boucle). Lance `~/.claude/voice/reply_listen.sh "<ta réponse parlée>"` : il lit la réponse à voix haute puis écoute la suite. **Règle d'affichage, à chaque tour sans exception : le message commence par la réponse écrite en texte normal (c'est la seule trace lisible à l'écran, l'appel du script est replié), PUIS l'appel du script avec le même texte.** Pas d'appel d'outil sans texte avant. Ne mets jamais la réponse uniquement dans l'argument du script, même pour une réponse très courte.
5. Reviens à l'étape 2.

À l'arrêt de la boucle, lance `touch ~/.claude/voice/.speak_next` puis termine par ta réponse finale : le hook Stop la lit une seule fois (hors `/parle`, rien n'est lu). Garde-la courte. Si l'arrêt vient d'un message tapé au clavier, ne crée pas le drapeau.

## Arrêt

Termine la boucle si la transcription contient « stop », « on arrête », « c'est bon pour aujourd'hui » ou équivalent, ou si l'utilisateur tape un message au clavier.

## Style de réponse (elle sera lue à voix haute)

- Phrases courtes et naturelles, 1 à 3 phrases, en français.
- Pas de tableaux, de listes, de code ni d'URL dans la partie parlée. Si un résultat technique doit être montré, dis-le en une phrase et affiche-le à l'écran.
- La transcription peut contenir des erreurs de reconnaissance : en cas de doute sur une demande destructive, redemande confirmation à voix haute avant d'agir.

## Coupure du son

`touch ~/.claude/voice/.mute` coupe la voix, `rm ~/.claude/voice/.mute` la rétablit.

## Coût

- L'écoute et la voix sont locales : le modèle ne sert qu'à rédiger les réponses. Le coût vient surtout de la relecture du contexte à chaque requête (mesuré : 13 % de surcoût propre au vocal, surtout des relances d'écoute après un silence).
- Pour des questions simples, proposer une session courte (`/clear`) sur un modèle léger (`/model`, Haiku). Garder le modèle courant pour les décisions critiques (sécurité, architecture).
- Quand le contexte devient très long, suggérer `/clear` ou une nouvelle session avant de continuer en vocal.
- `listen.sh` réessaie en silence pendant ~60 s avant de rendre la main (`VOICE_LISTEN_START_S`, défaut 45) : un silence n'est pas à relancer à chaque fois.
