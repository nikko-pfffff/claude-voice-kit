#!/usr/bin/env python
"""Enregistre au micro (Pulse) : attend la parole, s'arrête après un silence, écrit un wav 16 kHz mono.

Usage : record_vad.py sortie.wav
Codes de sortie : 0 = parole enregistrée, 1 = aucune parole détectée.
"""
import os
import subprocess
import sys
import wave
from collections import deque

import numpy as np

RATE = 16000
CHUNK = RATE * 30 // 1000          # 30 ms
CHUNK_BYTES = CHUNK * 2
SILENCE_END_S = float(os.environ.get("VOICE_SILENCE_END_S", "2.2"))  # silence qui clôt la phrase (pauses de réflexion tolérées)
NOISE_WINDOW = 100                 # chunks (~3 s) de bruit de fond récents utilisés pour suivre le bruit ambiant
NOISE_MARGIN = 2.0                 # fin de phrase : « silence » = bruit de fond × cette marge (ventilateur, ambiance)
MIN_RELEASE = 150                  # RMS int16 : plancher du seuil de fin de phrase dans une pièce très calme
WAIT_SPEECH_S = float(os.environ.get("VOICE_WAIT_SPEECH_S", "15"))  # attente max avant la première parole (par tentative)
MAX_S = float(os.environ.get("VOICE_MAX_S", "45"))  # durée max d'enregistrement
CALIBRATION_S = 0.3
MIN_THRESHOLD = 250                # RMS int16 (~ -42 dBFS)
MAX_THRESHOLD = 1200               # RMS int16 (~ -31 dBFS)
MIN_SPEECH_CHUNKS = 5              # ~150 ms de parole pour valider


CONF = os.path.expanduser("~/.claude/voice/mic.conf")


def configured_mic():
    """Micro choisi par mic_setup.sh : « :INDEX [ENTREE] », ex. ':1 1'. Absent = micro par défaut de macOS."""
    try:
        parts = open(CONF).read().split()
    except OSError:
        return None
    return (parts[0], parts[1] if len(parts) > 1 else None) if parts else None


def mic_choice():
    """(entrée avfoundation, numéro de canal ou None) : mic.conf (choix de mic_setup.sh, plus récent qu'une variable
    héritée de l'environnement), sinon variables d'environnement, sinon défaut."""
    conf = configured_mic()
    if conf:
        return conf
    if os.environ.get("VOICE_MIC_INPUT"):
        return os.environ["VOICE_MIC_INPUT"], os.environ.get("VOICE_MIC_CHANNEL")
    return ":default", None


def capture_command():
    """Commande qui écrit du PCM s16le 16 kHz mono sur stdout."""
    if sys.platform == "darwin":
        # VOICE_MIC_INPUT permet de choisir le micro (liste : ffmpeg -f avfoundation -list_devices true -i "").
        mic, chan = mic_choice()
        # VOICE_MIC_CHANNEL=N garde la seule entrée N (ex. interface audio avec un micro sur l'entrée 1)
        # au lieu de mélanger toutes les entrées en mono, ce qui diviserait le niveau.
        mono = ["-af", f"pan=mono|c0=c{int(chan) - 1}"] if chan else ["-ac", "1"]
        return ["ffmpeg", "-loglevel", "error", "-f", "avfoundation", "-i", mic,
                *mono, "-ar", str(RATE), "-f", "s16le", "-"]
    return ["parecord", "--raw", "--format=s16le", f"--rate={RATE}", "--channels=1", "--latency-msec=30"]


def rms(buf):
    samples = np.frombuffer(buf, np.int16).astype(np.float32)
    return float(np.sqrt(np.mean(samples ** 2))) if samples.size else 0.0


def main(out_path):
    proc = subprocess.Popen(capture_command(), stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
    frames, noise, threshold = [], [], None
    quiet = deque(maxlen=NOISE_WINDOW)  # chunks non vocaux récents : suivi du bruit de fond
    floor = release = 0.0
    speech_chunks = silent_run = total = 0
    peak = 0.0
    started = False
    silence_limit = int(SILENCE_END_S * 1000 / 30)
    try:
        while True:
            buf = proc.stdout.read(CHUNK_BYTES)
            if len(buf) < CHUNK_BYTES:
                break
            total += 1
            level = rms(buf)
            if threshold is None:
                noise.append(level)
                if len(noise) * 0.03 >= CALIBRATION_S:
                    # Niveau le plus calme de la fenêtre (on peut déjà parler) ; seuil plafonné pour rester sous une voix normale.
                    floor = float(np.percentile(noise, 20))
                    threshold = min(MAX_THRESHOLD, max(MIN_THRESHOLD, 3 * floor))
                    quiet.extend(noise)
                    release = max(MIN_RELEASE, NOISE_MARGIN * floor)
                continue
            peak = max(peak, level)
            if level > threshold:
                speech_chunks += 1
                silent_run = 0
                if speech_chunks >= MIN_SPEECH_CHUNKS:
                    started = True
            elif started and level > release:
                silent_run = 0  # voix qui faiblit mais reste au-dessus du bruit de fond : toujours de la parole
            else:
                silent_run += 1
            if not started and level <= threshold:
                # Bruit de fond suivi en continu : le ventilateur ou l'ambiance qui change ne fausse plus la fin de phrase.
                quiet.append(level)
                floor = float(np.percentile(quiet, 20))
                release = max(MIN_RELEASE, NOISE_MARGIN * floor)
            if started or speech_chunks:
                frames.append(buf)
            elif len(frames) < 10:
                frames.append(buf)  # petit préambule avant la parole
            else:
                frames = frames[-9:] + [buf]
            if started and silent_run >= silence_limit:
                break
            if not started and total * 0.03 > WAIT_SPEECH_S:
                break
            if total * 0.03 > MAX_S:
                break
    finally:
        proc.terminate()
        proc.wait()

    if not started:
        print(f"[voice] aucune parole : micro {' entrée '.join(filter(None, mic_choice()))}, pic {peak:.0f} pour un seuil de {threshold or 0:.0f}. "
              "Lancer ~/.claude/voice/mic_setup.sh si le niveau est trop bas "
              "(si le pic est à 0 : micro mal choisi, ou accès au micro refusé au terminal dans les réglages macOS).", file=sys.stderr)
        return 1
    with wave.open(out_path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b"".join(frames))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
