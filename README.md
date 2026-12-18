# claude-voice-kit

Dialogue vocal **100 % local** pour [Claude Code](https://claude.com/claude-code) : tu parles au micro, Claude répond à voix haute.

- **Écoute** : `faster-whisper` (modèle `small`, CPU).
- **Voix** : `piper` (voix française `fr_FR-siwis-medium`).
- **Intégration** : skill `/parle` (boucle de conversation) + hook `Stop` (lit les réponses).
- **Plateformes** : macOS et Linux/WSL2. Installation : voir [INSTALL.md](INSTALL.md).

```bash
./install.sh     # puis, dans Claude Code : /hooks (ou redémarrer) et /parle
```

## À savoir avant d'utiliser

- **Risque d'injection par la voix.** Pendant `/parle`, ce que le micro entend est traité comme tes instructions, outils compris. Une vidéo qui joue, un collègue ou la télé peuvent donc dicter une commande à Claude. Garde les permissions d'outils de Claude Code strictes, ne l'utilise pas dans un lieu bruyant ou partagé, et ne l'utilise pas avec un casque ouvert sur des appels.
- **Confidentialité.** L'audio reste sur ta machine (enregistrement et transcription locaux, socket Unix en droits 0600). En revanche, **le texte transcrit est envoyé à Claude** comme n'importe quel message.
- **Téléchargements.** `install.sh` récupère `uv` (astral.sh), `piper-tts`, la voix Piper et le modèle whisper (Hugging Face). Lis le script avant de le lancer.
- Le script modifie `~/.claude/settings.json` (ajout du hook `Stop`, sans toucher au reste) et copie des fichiers dans `~/.claude/voice` et `~/.claude/skills/parle`.

## Licences des composants téléchargés

Ce dépôt ne contient aucun modèle. Chaque composant garde sa licence : [piper](https://github.com/rhasspy/piper), les [voix Piper](https://huggingface.co/rhasspy/piper-voices) (la voix `siwis` a sa propre licence : à vérifier avant tout usage commercial), [faster-whisper](https://github.com/SYSTRAN/faster-whisper) et le modèle [Systran/faster-whisper-small](https://huggingface.co/Systran/faster-whisper-small).

## Licence

[MIT](LICENSE).
