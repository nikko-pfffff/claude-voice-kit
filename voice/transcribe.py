#!/usr/bin/env python
"""Transcrit un fichier audio en français (faster-whisper, CPU int8) vers stdout."""
import os
import subprocess
import sys

import numpy as np
from faster_whisper import WhisperModel

MODEL_DIR = os.path.expanduser("~/.local/share/whisper/faster-whisper-small")


def load_audio(path):
    # Décodage via ffmpeg (le décodeur PyAV embarqué est incompatible ici).
    raw = subprocess.run(
        ["ffmpeg", "-loglevel", "error", "-i", path, "-f", "s16le", "-ac", "1", "-ar", "16000", "-"],
        capture_output=True, check=True,
    ).stdout
    return np.frombuffer(raw, np.int16).astype(np.float32) / 32768.0


model = WhisperModel(MODEL_DIR, device="cpu", compute_type="int8")
segments, _ = model.transcribe(load_audio(sys.argv[1]), language="fr", vad_filter=True, beam_size=1)
print(" ".join(s.text.strip() for s in segments).strip())
