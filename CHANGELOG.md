# Changelog

## [1.3.0] - 2026-12-31

### Added

- Rendre réglables par variable d'environnement trois durées jusque-là codées en dur ([`fdb18a6`](https://github.com/nikko-pfffff/claude-voice-kit/commit/fdb18a6)) :
  - `VOICE_WAIT_SPEECH_S` (défaut 15 s) : attente de la première parole à chaque tentative d'écoute, avant relance silencieuse ;
  - `VOICE_MAX_S` (défaut 45 s) : durée maximale d'une phrase enregistrée ;
  - `VOICE_IDLE_STOP_S` (défaut 90 s) : silence total après lequel le hook Stop arrête la boucle vocale. Rester sous le timeout de 240 s du hook (valeur + ~45 s).
- Compléter le tableau des réglages de `INSTALL.md` avec ces trois variables ([`fdb18a6`](https://github.com/nikko-pfffff/claude-voice-kit/commit/fdb18a6)).

### Fixed

- Corriger les durées annoncées dans `INSTALL.md` : arrêt de la boucle après 90 s de silence (et non « ~2 minutes »), nouveau bip toutes les ~45 s ([`fdb18a6`](https://github.com/nikko-pfffff/claude-voice-kit/commit/fdb18a6)).

## [1.2.3] - 2026-12-31

### Fixed

- Ne plus afficher la ligne 🔊 (version condensée) quand le mode vocal n'est pas actif : la règle du skill `/parle` restait en contexte après l'arrêt de la boucle et n'est désormais appliquée que tant que le mode vocal est actif ([`09da03c`](https://github.com/nikko-pfffff/claude-voice-kit/commit/09da03c))

## [1.2.2] - 2026-12-30

### Fixed

- Corriger `install.sh`, qui échouait à l'étape 3 quand `voice/` contenait un sous-dossier (par exemple `__pycache__/`) : seuls les fichiers sont désormais copiés vers `~/.claude/voice` ([`3bd0699`](https://github.com/nikko-pfffff/claude-voice-kit/commit/3bd0699))

## [1.2.1] - 2026-12-30

### Changed

- Fixer le seuil de lecture intégrale à 800 caractères (environ 40 s de lecture), sans critère de nombre de phrases : une réponse plus courte est lue en entier, même avec une courte liste, et le skill ne demande la ligne 🔊 qu'au-delà ([`1ebbf1a`](https://github.com/nikko-pfffff/claude-voice-kit/commit/1ebbf1a), [`f916fec`](https://github.com/nikko-pfffff/claude-voice-kit/commit/f916fec))

## [1.2.0] - 2026-12-30

### Changed

- Ne plus imposer Haiku au skill `/parle` : la session garde le modèle choisi par l'utilisateur ([`2e4f1c0`](https://github.com/nikko-pfffff/claude-voice-kit/commit/2e4f1c0))
- Caler la détection de fin de phrase sur le bruit de fond, mesuré en continu pendant l'écoute et non plus une seule fois au départ : la phrase se termine quand le niveau retombe à environ deux fois le bruit ambiant ([`9efb753`](https://github.com/nikko-pfffff/claude-voice-kit/commit/9efb753))
- Documenter l'usage vocal (déroulé d'un échange, commande « répète », arrêt, réglages) et le silence de fin de phrase de 2,2 s ([`5b2da98`](https://github.com/nikko-pfffff/claude-voice-kit/commit/5b2da98))
- Alléger le skill `/parle` et placer la règle de la ligne 🔊 en tête, pour qu'elle ne soit plus oubliée ([`8e049e9`](https://github.com/nikko-pfffff/claude-voice-kit/commit/8e049e9))

### Added

- Lire seulement le début d'une réponse longue sans ligne 🔊 (deux phrases, plus la question finale), puis « La suite est à l'écran », au lieu de plusieurs minutes de lecture ([`8e049e9`](https://github.com/nikko-pfffff/claude-voice-kit/commit/8e049e9))

### Removed

- Supprimer `reply_listen.sh`, utilisé par l'ancienne boucle ([`8e049e9`](https://github.com/nikko-pfffff/claude-voice-kit/commit/8e049e9))

### Fixed

- Terminer l'enregistrement à la fin de la phrase en présence de bruit de fond (ventilateur, musique), au lieu de continuer jusqu'à 45 s et de rater la demande ([`9efb753`](https://github.com/nikko-pfffff/claude-voice-kit/commit/9efb753))
- Corriger la description du hook `Stop` dans la documentation ([`5b2da98`](https://github.com/nikko-pfffff/claude-voice-kit/commit/5b2da98))
- Reconnaître « répète » et « stop » seulement dans une phrase courte : une demande qui contient ces mots n'est plus perdue ([`3b384ea`](https://github.com/nikko-pfffff/claude-voice-kit/commit/3b384ea))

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
