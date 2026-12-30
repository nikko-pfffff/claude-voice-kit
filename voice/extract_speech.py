#!/usr/bin/env python3
"""Lit le JSON d'un hook Stop sur stdin et écrit sur stdout le texte à prononcer
(dernier message assistant, nettoyé du markdown/code/URL/emojis, tronqué)."""
import json
import re
import sys

MAX_CHARS = 4000
LONG_CHARS = 500      # sans ligne 🔊, au-delà de cette longueur (ou de LONG_SENTENCES phrases), seul le début est lu
LONG_SENTENCES = 4
HEAD_SENTENCES = 2


def last_assistant_text(path):
    last = ""
    with open(path, encoding="utf-8") as f:
        for line in f:
            try:
                entry = json.loads(line)
            except ValueError:
                continue
            if entry.get("type") != "assistant":
                continue
            content = entry.get("message", {}).get("content", [])
            if isinstance(content, str):
                text = content
            else:
                text = "\n".join(b.get("text", "") for b in content if b.get("type") == "text")
            if text.strip():
                last = text
    return last


def clean(text):
    text = re.sub(r"```.*?```", " ", text, flags=re.S)           # blocs de code
    # Code inline : lu s'il est court (noms de fichiers, commandes), supprimé s'il est long.
    text = re.sub(r"`([^`\n]*)`", lambda m: m.group(1) if len(m.group(1)) <= 40 else " ", text)
    text = re.sub(r"(?<=\w)_(?=\w)", " ", text)                   # on_stop.sh -> on stop.sh
    text = re.sub(r"!?\[([^\]]*)\]\([^)]*\)", r"\1", text)        # liens markdown
    text = re.sub(r"https?://\S+", " ", text)                     # URL
    text = re.sub(r"^\s*\|.*\|\s*$", " ", text, flags=re.M)       # tableaux
    text = re.sub(r"^\s*[-*]{3,}\s*$", " ", text, flags=re.M)     # séparateurs
    text = re.sub(r"^\s*#+\s*", "", text, flags=re.M)             # titres
    text = re.sub(r"^\s*[-*+]\s+", "", text, flags=re.M)          # puces
    text = text.replace("%", " pour cent").replace("$", " dollars")  # lus au lieu d'être ignorés
    text = re.sub(r"[*_~>]+", "", text)                           # emphase / citations
    text = re.sub(r"[^\w\s.,;:!?'’()\-éèêëàâäîïôöùûüçœÉÈÀÇ]", " ", text)  # emojis, symboles
    # Les paragraphes restent séparés par une ligne vide : speak.sh y insère une pause.
    paragraphs = (re.sub(r"\s+", " ", p).strip() for p in re.split(r"\n\s*\n", text))
    return "\n\n".join(p for p in paragraphs if p)


def truncate(text):
    if len(text) <= MAX_CHARS:
        return text
    cut = text[:MAX_CHARS]
    ends = [m.end() for m in re.finditer(r"[.!?](?=\s)", cut)]
    if ends and ends[-1] > 80:
        return cut[: ends[-1]].rstrip()
    return cut.rsplit(" ", 1)[0] + "."


def condense(text):
    """Filet de sécurité si la réponse longue n'a pas de ligne 🔊 : les premières phrases, plus la dernière si
    c'est une question (souvent la question posée à l'utilisateur), puis un renvoi vers l'écran."""
    sentences = [s for s in re.split(r"(?<=[.!?])\s+", text) if s.strip()]
    if len(text) <= LONG_CHARS and len(sentences) <= LONG_SENTENCES:
        return text
    spoken = " ".join(s.strip() for s in sentences[:HEAD_SENTENCES]) + "\n\nLa suite est à l'écran."
    if sentences[-1].rstrip().endswith("?") and len(sentences) > HEAD_SENTENCES:
        spoken += "\n\n" + sentences[-1].strip()  # on finit sur la question posée
    return spoken


def main():
    data = json.load(sys.stdin)
    # Le champ du hook est fiable ; la transcription peut ne pas contenir encore le dernier message.
    text = data.get("last_assistant_message")
    if not text and data.get("transcript_path"):
        text = last_assistant_text(data["transcript_path"])
    # Si la réponse se termine par une ligne « 🔊 ... » (éventuellement dans un commentaire HTML <!-- -->, masqué à l'écran), seule cette version condensée est lue.
    m = re.search(r"^\s*(?:<!--\s*)?🔊\s*(.+?)\s*(?:-->)?\s*$", text or "", flags=re.M)
    if m:
        print(truncate(clean(m.group(1))))
    else:
        print(truncate(condense(clean(text or ""))))


if __name__ == "__main__":
    main()
