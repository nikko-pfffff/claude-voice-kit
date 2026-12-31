# claude-voice-kit

Dialogue vocal **100 % local** pour [Claude Code](https://claude.com/claude-code) : tu parles au micro, Claude répond à voix haute.

- **Écoute** : `faster-whisper` (modèle `small`, CPU).
- **Voix** : `piper` (voix française `fr_FR-siwis-medium`).
- **Intégration** : skill `/parle` (lance la conversation) + hook `Stop` (lit la réponse, écoute la suite, relance Claude).
- **Plateformes** : macOS et Linux/WSL2. Installation détaillée : [INSTALL.md](INSTALL.md).

## Démarrage rapide

```bash
./install.sh     # une fois
```

Puis, dans Claude Code : `/hooks` (ou redémarrer) pour charger le hook, et `/parle` pour démarrer.

## Utilisation

1. Tape `/parle`. Un bip signale que le micro écoute.
2. Parle, puis fais une pause : l'enregistrement s'arrête après environ 2 secondes de silence.
3. Claude répond **à l'écran** ; une version parlée est lue à voix haute, puis le micro se rouvre après un bip.
4. Continue la conversation de la même façon.

### Commandes vocales

| Tu dis | Effet |
|---|---|
| « **répète** » (phrase courte) | Relit la dernière réponse parlée. Le modèle n'est pas sollicité : aucun coût, réponse immédiate, répétable autant de fois que nécessaire. |
| « **stop** », « on arrête », « c'est bon pour aujourd'hui » (phrase courte) | Termine la conversation vocale. |

Ces commandes ne sont reconnues que dites seules, en quelques mots : « le bouton stop ne marche pas » ou « peux-tu répéter la commande en l'adaptant » sont transmis à Claude comme une demande normale.

La conversation s'arrête aussi si tu tapes un message au clavier, ou après environ 2 minutes sans parole.

### Bon à savoir

- **Une seule session écoute.** Seule la session qui a lancé `/parle` parle et écoute ; les autres sessions Claude Code ouvertes restent muettes.
- **Termine par « stop ».** C'est ce qui libère le drapeau de la boucle vocale ; sinon les prochaines sessions restent muettes (remède dans la section Dépannage de [INSTALL.md](INSTALL.md)).
- **Couper la voix** : `touch ~/.claude/voice/.mute` (rétablir : `rm ~/.claude/voice/.mute`).
- **Réglages, dépannage, coût** : voir [INSTALL.md](INSTALL.md).

## À savoir avant d'utiliser

- **Risque d'injection par la voix.** Pendant `/parle`, ce que le micro entend est traité comme tes instructions, outils compris. Une vidéo qui joue, un collègue ou la télé peuvent donc dicter une commande à Claude. Garde les permissions d'outils de Claude Code strictes, ne l'utilise pas dans un lieu bruyant ou partagé, et ne l'utilise pas avec un casque ouvert sur des appels.
- **Confidentialité.** L'audio reste sur ta machine (enregistrement et transcription locaux, socket Unix en droits 0600). En revanche, **le texte transcrit est envoyé à Claude** comme n'importe quel message.
- **Téléchargements.** `install.sh` récupère `uv` (astral.sh), `piper-tts`, la voix Piper et le modèle whisper (Hugging Face). Lis le script avant de le lancer.
- Le script modifie `~/.claude/settings.json` (ajout du hook `Stop`, sans toucher au reste) et copie des fichiers dans `~/.claude/voice` et `~/.claude/skills/parle`.

## Licences des composants téléchargés

Ce dépôt ne contient aucun modèle. Chaque composant garde sa licence : [piper](https://github.com/rhasspy/piper), les [voix Piper](https://huggingface.co/rhasspy/piper-voices) (la voix `siwis` a sa propre licence : à vérifier avant tout usage commercial), [faster-whisper](https://github.com/SYSTRAN/faster-whisper) et le modèle [Systran/faster-whisper-small](https://huggingface.co/Systran/faster-whisper-small).

## Licence

[MIT](LICENSE).
