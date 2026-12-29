# Changelog

## [1.1.0] - 2026-12-29

### Changed

- Réécouter automatiquement après un silence, sans réveiller le modèle, et arrêter la boucle après environ 2 minutes sans parole ([`8b92a24`](https://github.com/nikko-pfffff/claude-voice-kit/commit/8b92a24))
- Réserver la boucle vocale à la session qui a lancé `/parle`, les autres sessions restent muettes ([`8b92a24`](https://github.com/nikko-pfffff/claude-voice-kit/commit/8b92a24))
- Porter le silence de fin de phrase à 2,2 s (réglable avec `VOICE_SILENCE_END_S`) et la durée maximale d'enregistrement à 45 s ([`8b92a24`](https://github.com/nikko-pfffff/claude-voice-kit/commit/8b92a24))
- Détecter les fins de phrase douces avec un seuil de silence abaissé une fois la parole commencée ([`8b92a24`](https://github.com/nikko-pfffff/claude-voice-kit/commit/8b92a24))

### Added

- Relire la dernière réponse à voix haute sur « répète », sans passer par le modèle ([`8b92a24`](https://github.com/nikko-pfffff/claude-voice-kit/commit/8b92a24))

### Removed

- Supprimer le mécanisme `.speak_next`, qui ne se déclenchait jamais ([`8b92a24`](https://github.com/nikko-pfffff/claude-voice-kit/commit/8b92a24))

## [1.0.0] - 2026-12-28

_Première version._

### Added

- Dialoguer à voix haute avec Claude Code : écoute au micro (faster-whisper), réponse lue par piper, boucle pilotée par le hook Stop ([`58c6ef6`](https://github.com/nikko-pfffff/claude-voice-kit/commit/58c6ef6))
