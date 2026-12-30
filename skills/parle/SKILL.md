---
name: parle
model: claude-haiku-5-5
description: Conversation vocale locale. Écoute l'utilisateur au micro (faster-whisper), traite la transcription comme son message, et répond brièvement (le hook Stop lit la réponse à voix haute avec piper). À utiliser quand l'utilisateur tape /parle ou veut dialoguer à voix haute.
---

# Parle — dialogue vocal

## Boucle

1. Début : `touch ~/.claude/voice/.loop`, puis lance `~/.claude/voice/listen.sh` avec Bash (timeout 90000 ms). Le script bipe, enregistre jusqu'à ~2,2 s de silence, puis imprime la transcription française sur stdout. Sortie vide : relance l'écoute (3 silences d'affilée = arrêt, dis-le et `rm ~/.claude/voice/.loop`).
2. Traite la transcription comme le message de l'utilisateur (outils autorisés si la demande l'exige).
3. **Chaque réponse est un message normal, affiché à l'écran, qui se termine par une dernière ligne `🔊 <version parlée>` (1 à 3 phrases) seulement si le texte écrit dépasse ~3 phrases ou contient du contenu à montrer (tableau, code, liste).** Si la réponse écrite est déjà courte (1 à 3 phrases), n'ajoute pas de ligne 🔊 : le hook lit alors tout le texte, sans tokens en plus. Ne lance aucun script pour répondre : termine simplement ton tour. Le hook Stop lit la ligne 🔊, écoute l'utilisateur, puis te renvoie sa transcription comme « Message vocal de l'utilisateur : … » (traite-la comme son message, retour à l'étape 2). Les silences sont gérés par le hook (il réécoute seul, ~2 min, puis arrête la boucle) : le modèle n'est jamais réveillé pour « rien entendu ». Une demande « répète » fait relire la dernière ligne 🔊 par le hook, sans réveiller le modèle.
4. Le texte à l'écran peut être complet et détaillé. La ligne 🔊 est la version condensée mais fidèle : toutes les informations essentielles (résultat, décision, question posée), 2 à 4 phrases naturelles, jamais télégraphique.

5. **Moment du `/clear`** : seulement entre deux sujets (tâche terminée, changement de thème), jamais au milieu d'une décision. Après un `/clear`, relance aussitôt `/parle` pour retrouver ces règles, puis continue la boucle.

## Arrêt

La boucle s'arrête d'elle-même (le hook supprime `.loop`) si la transcription contient « stop », « on arrête », « c'est bon pour aujourd'hui » ou équivalent, ou si l'utilisateur tape un message au clavier.

## Style de réponse (elle sera lue à voix haute)

- Ligne 🔊 : phrases naturelles en français, 2 à 4 phrases, sans emoji ni mise en forme.
- Pas de tableaux, de listes, de code ni d'URL dans la ligne 🔊. Si un résultat technique doit être montré, dis-le en une phrase et affiche-le à l'écran.
- La transcription peut contenir des erreurs de reconnaissance : en cas de doute sur une demande destructive, redemande confirmation à voix haute avant d'agir.

## Coupure du son

`touch ~/.claude/voice/.mute` coupe la voix, `rm ~/.claude/voice/.mute` la rétablit.

## Coût

- L'écoute et la voix sont locales : le modèle ne sert qu'à rédiger les réponses. Le coût vient surtout de la relecture du contexte à chaque requête (mesuré : 13 % de surcoût propre au vocal, surtout des relances d'écoute après un silence).
- Pour des questions simples, proposer une session courte (`/clear`) sur un modèle léger (`/model`, Haiku). Garder le modèle courant pour les décisions critiques (sécurité, architecture).
- Quand le contexte devient très long, suggérer `/clear` ou une nouvelle session avant de continuer en vocal.
- `listen.sh` réessaie en silence pendant ~60 s avant de rendre la main (`VOICE_LISTEN_START_S`, défaut 45) : un silence n'est pas à relancer à chaque fois.
