"""Synthesizes original, royalty-free sound effects and an ambient music loop.

Run from project root: python tool/build_audio.py
Outputs 16-bit PCM mono WAV files into assets/audio/.
"""
import math
import os
import random
import struct
import wave

SR = 44100
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SFX_DIR = os.path.join(ROOT, "assets", "audio", "sfx")
MUSIC_DIR = os.path.join(ROOT, "assets", "audio", "music")
os.makedirs(SFX_DIR, exist_ok=True)
os.makedirs(MUSIC_DIR, exist_ok=True)


def save_wav(path: str, samples: list[float], gain: float = 0.85) -> None:
    peak = max((abs(s) for s in samples), default=1.0)
    norm = (gain / peak) if peak > 0 else 1.0
    with wave.open(path, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        frames = bytearray()
        for s in samples:
            v = max(-1.0, min(1.0, s * norm))
            frames += struct.pack("<h", int(v * 32767))
        wf.writeframes(frames)


def env_exp(t: float, attack: float, decay: float) -> float:
    if t < 0:
        return 0.0
    a = 1.0 if attack <= 0 else min(1.0, t / attack)
    return a * math.exp(-t / decay)


def bell(t: float, freq: float, decay: float = 0.35) -> float:
    return env_exp(t, 0.004, decay) * (
        math.sin(2 * math.pi * freq * t) * 0.8
        + math.sin(2 * math.pi * freq * 2.0 * t) * 0.18 * math.exp(-t / 0.12)
        + math.sin(2 * math.pi * freq * 3.01 * t) * 0.08 * math.exp(-t / 0.06)
    )


def mix_note(buf: list[float], start_s: float, dur_s: float, fn) -> None:
    start = int(start_s * SR)
    n = int(dur_s * SR)
    for i in range(n):
        idx = start + i
        if 0 <= idx < len(buf):
            buf[idx] += fn(i / SR)


def make_tap() -> None:
    n = int(0.06 * SR)
    buf = []
    for i in range(n):
        t = i / SR
        f = 760 - 250 * (t / 0.06)
        buf.append(math.sin(2 * math.pi * f * t) * env_exp(t, 0.002, 0.018) * 0.7)
    save_wav(os.path.join(SFX_DIR, "tap.wav"), buf, 0.45)


def make_pop() -> None:
    n = int(0.13 * SR)
    buf = []
    phase = 0.0
    for i in range(n):
        t = i / SR
        f = 380 + 720 * (t / 0.13) ** 0.6
        phase += 2 * math.pi * f / SR
        buf.append(math.sin(phase) * env_exp(t, 0.004, 0.035))
    save_wav(os.path.join(SFX_DIR, "pop.wav"), buf, 0.65)


def make_correct() -> None:
    dur = 0.55
    buf = [0.0] * int(dur * SR)
    for offset, f in [(0.0, 523.25), (0.055, 659.25), (0.11, 783.99), (0.165, 1046.5)]:
        mix_note(buf, offset, 0.4, lambda t, f=f: bell(t, f, 0.22))
    save_wav(os.path.join(SFX_DIR, "correct.wav"), buf, 0.65)


def make_wrong() -> None:
    n = int(0.32 * SR)
    buf = []
    for i in range(n):
        t = i / SR
        f = 220 - 70 * (t / 0.32)
        s = math.sin(2 * math.pi * f * t) * 0.7 + math.sin(2 * math.pi * (f * 1.06) * t) * 0.4
        # Soften edges so it never sounds harsh
        fade = min(1.0, (0.32 - t) / 0.05) * min(1.0, t / 0.01)
        buf.append(math.tanh(s * 1.2) * env_exp(t, 0.008, 0.12) * fade)
    save_wav(os.path.join(SFX_DIR, "wrong.wav"), buf, 0.45)


def make_coin() -> None:
    dur = 0.32
    buf = [0.0] * int(dur * SR)
    mix_note(buf, 0.0, 0.12, lambda t: bell(t, 987.77, 0.06))
    mix_note(buf, 0.075, 0.25, lambda t: bell(t, 1318.51, 0.14))
    save_wav(os.path.join(SFX_DIR, "coin.wav"), buf, 0.55)


def make_level_up() -> None:
    dur = 0.85
    buf = [0.0] * int(dur * SR)
    notes = [(0.0, 523.25), (0.09, 659.25), (0.18, 783.99), (0.27, 1046.5), (0.38, 1318.5)]
    for off, f in notes:
        mix_note(buf, off, 0.45, lambda t, f=f: bell(t, f, 0.24))
    save_wav(os.path.join(SFX_DIR, "level_up.wav"), buf, 0.65)


def make_spell_cast() -> None:
    n = int(0.42 * SR)
    buf = []
    phase = 0.0
    random.seed(42)
    lp = 0.0
    for i in range(n):
        t = i / SR
        f = 240 + 1400 * (t / 0.42) ** 1.8
        phase += 2 * math.pi * f / SR
        noise = random.uniform(-1, 1)
        lp = lp * 0.85 + noise * 0.15
        whoosh = math.sin(phase) * 0.5 + lp * 1.8
        buf.append(whoosh * env_exp(t, 0.06, 0.16) * (0.4 + 0.6 * t / 0.42))
    save_wav(os.path.join(SFX_DIR, "spell_cast.wav"), buf, 0.55)


def make_boss_hit() -> None:
    n = int(0.32 * SR)
    buf = []
    random.seed(7)
    phase = 0.0
    for i in range(n):
        t = i / SR
        f = 130 - 65 * (t / 0.32)
        phase += 2 * math.pi * f / SR
        thud = math.sin(phase) * env_exp(t, 0.002, 0.09)
        crunch = random.uniform(-1, 1) * env_exp(t, 0.001, 0.035) * 0.6
        ring = math.sin(2 * math.pi * 420 * t) * env_exp(t, 0.002, 0.08) * 0.25
        buf.append(thud + crunch + ring)
    save_wav(os.path.join(SFX_DIR, "boss_hit.wav"), buf, 0.7)


def make_forge() -> None:
    n = int(0.5 * SR)
    buf = []
    for i in range(n):
        t = i / SR
        s = (
            math.sin(2 * math.pi * 784 * t) * 0.55
            + math.sin(2 * math.pi * 1568 * t) * 0.3 * math.exp(-t / 0.08)
            + math.sin(2 * math.pi * 2280 * t) * 0.2 * math.exp(-t / 0.05)
        )
        buf.append(s * env_exp(t, 0.002, 0.2))
    save_wav(os.path.join(SFX_DIR, "forge.wav"), buf, 0.55)


def make_bridge() -> None:
    dur = 0.35
    buf = [0.0] * int(dur * SR)
    mix_note(buf, 0.0, 0.12, lambda t: bell(t, 330, 0.05))
    mix_note(buf, 0.06, 0.3, lambda t: bell(t, 660, 0.12) + 0.5 * bell(t, 990, 0.1))
    save_wav(os.path.join(SFX_DIR, "bridge.wav"), buf, 0.55)


def make_victory() -> None:
    dur = 1.9
    buf = [0.0] * int(dur * SR)
    # Triumphant C major fanfare
    melody = [(0.0, 523.25, 0.16), (0.16, 523.25, 0.12), (0.32, 523.25, 0.16), (0.5, 659.25, 0.38),
              (0.92, 587.33, 0.2), (1.14, 659.25, 0.18), (1.34, 783.99, 0.55)]
    for off, f, d in melody:
        mix_note(buf, off, d + 0.25, lambda t, f=f, d=d: bell(t, f, d * 0.8) * min(1.0, (d - t) / 0.06 if t < d else 0))
        mix_note(buf, off, d + 0.25, lambda t, f=f: 0.5 * bell(t, f * 0.5, 0.25))
    mix_note(buf, 1.34, 0.55, lambda t: bell(t, 1046.5, 0.45) * 0.6)
    save_wav(os.path.join(SFX_DIR, "victory.wav"), buf, 0.65)


def make_defeat() -> None:
    dur = 1.2
    buf = [0.0] * int(dur * SR)
    for off, f in [(0.0, 392.0), (0.22, 349.23), (0.44, 311.13), (0.66, 261.63)]:
        mix_note(buf, off, 0.5, lambda t, f=f: bell(t, f, 0.3) + 0.4 * bell(t, f * 1.5, 0.2))
    save_wav(os.path.join(SFX_DIR, "defeat.wav"), buf, 0.5)


def make_ambient_loop() -> None:
    """16-second cozy fantasy ambient loop at 75 BPM (5 bars of 3.2s)."""
    duration = 16.0
    n = int(duration * SR)
    buf = [0.0] * n
    # (root chord notes) Am - F - C - G - Em(add9)
    chords = [
        [220.0, 261.63, 329.63, 440.0],
        [174.61, 220.0, 261.63, 349.23],
        [130.81 * 2, 164.81, 196.0, 329.63],
        [196.0, 246.94, 293.66, 392.0],
        [164.81, 196.0, 246.94, 329.63],
    ]
    bar = duration / len(chords)
    for bar_idx, chord in enumerate(chords):
        start = bar_idx * bar
        for freq in chord:
            # Seamless pad: fade in/out within bar with overlapping crossfade
            mix_note(
                buf,
                start - 0.25,
                bar + 0.5,
                lambda t, f=freq: (
                    math.sin(2 * math.pi * f * t) * 0.35
                    + math.sin(2 * math.pi * f * 1.003 * t) * 0.2
                    + math.sin(2 * math.pi * f * 2.0 * t) * 0.06
                )
                * max(0.0, min(1.0, (t + 0.25) / 0.8)) ** 2
                * max(0.0, min(1.0, (bar + 0.25 - t) / 0.8)) ** 2,
            )
        # Gentle music-box arpeggio (8th notes, 0.4s spacing)
        arp_order = [0, 1, 2, 3, 2, 1, 3, 2]
        for step, cidx in enumerate(arp_order):
            off = start + step * 0.4
            if off >= duration:
                continue
            f = chord[cidx] * 2
            mix_note(buf, off, 1.4, lambda t, f=f: bell(t, f, 0.55) * 0.22)

    # Crossfade tail into head for a click-free loop
    fade_n = int(0.5 * SR)
    for i in range(fade_n):
        alpha = i / fade_n
        buf[i] = buf[i] * alpha + buf[n - fade_n + i] * (1 - alpha) * 0.6
    # Soft normalize without destroying ambient dynamics
    peak = max(abs(s) for s in buf) or 1.0
    buf = [math.tanh(s / peak * 1.2) * 0.42 for s in buf]
    save_wav(os.path.join(MUSIC_DIR, "ambient_loop.wav"), buf, 0.42)


if __name__ == "__main__":
    make_tap()
    make_pop()
    make_correct()
    make_wrong()
    make_coin()
    make_level_up()
    make_spell_cast()
    make_boss_hit()
    make_forge()
    make_bridge()
    make_victory()
    make_defeat()
    make_ambient_loop()
    print("Generated 12 SFX files and ambient_loop.wav successfully.")
