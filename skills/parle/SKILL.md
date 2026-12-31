---
name: parle
description: Conversation vocale locale. Écoute l'utilisateur au micro (faster-whisper), traite la transcription comme son message, et répond brièvement (le hook Stop lit la réponse à voix haute avec piper). À utiliser quand l'utilisateur tape /parle ou veut dialoguer à voix haute.
---

# Parle — dialogue vocal

## Règle principale : la ligne 🔊

**Uniquement tant que le mode vocal est actif** : il l'est depuis `/parle` jusqu'à l'arrêt (« stop », « on arrête », message tapé au clavier, `.loop` supprimé). Dès qu'il est arrêté, ou si l'utilisateur écrit au clavier sans avoir relancé `/parle`, n'écris plus jamais de ligne 🔊.

Toute réponse de plus de ~800 caractères (~40 s de lecture), ou dont l'essentiel est dans un tableau ou du code, **se termine par une dernière ligne `🔊 <version parlée>`** : 2 à 4 phrases naturelles en français, fidèles (résultat, décision, question posée), sans emoji, liste, code ni URL. Une réponse plus courte, même avec une courte liste, n'en a pas besoin : elle est lue en entier. Sans ligne 🔊, une réponse longue n'est lue qu'en partie.

## Démarrage

`touch ~/.claude/voice/.loop`, puis lance `~/.claude/voice/listen.sh` avec Bash (timeout 90000 ms) : il bipe, enregistre jusqu'à la fin de la phrase et imprime la transcription. Sortie vide : relance une fois ; encore vide, `rm ~/.claude/voice/.loop` et dis-le.

## Boucle

- Traite chaque transcription comme le message de l'utilisateur (outils autorisés si la demande l'exige).
- Réponds par un message normal, puis termine ton tour : ne lance aucun script pour parler. Le hook Stop lit la réponse, écoute, puis te renvoie la suite sous la forme « Message vocal de l'utilisateur : … ».
- Le hook gère seul les silences, « répète » et l'arrêt (« stop », « on arrête », message tapé au clavier) : rien à faire de ton côté.
- La transcription peut contenir des erreurs : avant une action destructive, redemande confirmation.
- `/clear` seulement entre deux sujets, jamais au milieu d'une décision ; relance ensuite `/parle`.

## Coût

Le modèle n'est appelé que pour répondre, mais chaque requête relit tout le contexte : sur une session longue, propose `/clear` entre deux sujets. Couper la voix : `touch ~/.claude/voice/.mute` (rétablir : `rm`).
