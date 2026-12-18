#!/usr/bin/env python
"""Serveur de transcription local : garde faster-whisper chargé, écoute sur un socket unix.

Protocole : le client envoie le chemin d'un fichier audio suivi de '\n', le serveur répond le texte puis ferme.
S'arrête seul après IDLE_S secondes sans requête.
"""
import os
import socket
import subprocess
import sys

import numpy as np
from faster_whisper import WhisperModel

DIR = os.path.expanduser("~/.claude/voice")
SOCK = os.path.join(DIR, "whisper.sock")
MODEL_DIR = os.path.expanduser("~/.local/share/whisper/faster-whisper-small")
IDLE_S = 30 * 60


def load_audio(path):
    raw = subprocess.run(
        ["ffmpeg", "-loglevel", "error", "-i", path, "-f", "s16le", "-ac", "1", "-ar", "16000", "-"],
        capture_output=True, check=True,
    ).stdout
    return np.frombuffer(raw, np.int16).astype(np.float32) / 32768.0


def transcribe(model, path):
    segments, _ = model.transcribe(load_audio(path), language="fr", vad_filter=True, beam_size=1)
    return " ".join(s.text.strip() for s in segments).strip()


def main():
    model = WhisperModel(MODEL_DIR, device="cpu", compute_type="int8")
    if os.path.exists(SOCK):
        os.unlink(SOCK)
    os.umask(0o077)  # socket privé dès sa création
    srv = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
    srv.bind(SOCK)
    os.chmod(SOCK, 0o600)
    srv.listen(4)
    srv.settimeout(IDLE_S)
    try:
        while True:
            try:
                conn, _ = srv.accept()
            except socket.timeout:
                break
            with conn:
                try:
                    path = conn.makefile("r").readline().strip()
                    conn.sendall((transcribe(model, path) if path else "").encode("utf-8"))
                except Exception:
                    pass
    finally:
        srv.close()
        if os.path.exists(SOCK):
            os.unlink(SOCK)


if __name__ == "__main__":
    sys.exit(main())
