# Changelog

## [1.1.0] - 2026-12-29

### Changed

- Réécouter automatiquement après un silence, sans réveiller le modèle, et arrêter la boucle après environ 2 minutes sans parole ([`06733de`](https://github.com/nikko-pfffff/claude-voice-kit/commit/06733de))
- Réserver la boucle vocale à la session qui a lancé `/parle`, les autres sessions restent muettes ([`06733de`](https://github.com/nikko-pfffff/claude-voice-kit/commit/06733de))
- Porter le silence de fin de phrase à 2,2 s (réglable avec `VOICE_SILENCE_END_S`) et la durée maximale d'enregistrement à 45 s ([`06733de`](https://github.com/nikko-pfffff/claude-voice-kit/commit/06733de))
- Détecter les fins de phrase douces avec un seuil de silence abaissé une fois la parole commencée ([`06733de`](https://github.com/nikko-pfffff/claude-voice-kit/commit/06733de))

### Added

- Relire la dernière réponse à voix haute sur « répète », sans passer par le modèle ([`06733de`](https://github.com/nikko-pfffff/claude-voice-kit/commit/06733de))

### Removed

- Supprimer le mécanisme `.speak_next`, qui ne se déclenchait jamais ([`06733de`](https://github.com/nikko-pfffff/claude-voice-kit/commit/06733de))

## [1.0.0] - 2026-12-28

_Première version._

### Added

- Dialoguer à voix haute avec Claude Code : écoute au micro (faster-whisper), réponse lue par piper, boucle pilotée par le hook Stop ([`d4dfeb4`](https://github.com/nikko-pfffff/claude-voice-kit/commit/d4dfeb4))
