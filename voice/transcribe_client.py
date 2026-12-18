#!/usr/bin/env python3
"""Envoie un fichier audio au serveur whisper et imprime la transcription.
Code de sortie 1 si le serveur est injoignable (le appelant se rabat sur transcribe.py)."""
import os
import socket
import sys

SOCK = os.path.expanduser("~/.claude/voice/whisper.sock")

try:
    s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
    s.settimeout(120)
    s.connect(SOCK)
    s.sendall((sys.argv[1] + "\n").encode())
    chunks = []
    while True:
        data = s.recv(4096)
        if not data:
            break
        chunks.append(data)
    print(b"".join(chunks).decode("utf-8"))
except OSError:
    sys.exit(1)
