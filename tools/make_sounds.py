#!/usr/bin/env python3
"""Generate the app's two sound effects as 16-bit PCM WAV files (no deps).

  spin.wav  — a seamless-looping mechanical "tick/whirr" for while the wheel turns.
  win.wav   — a cheerful celebration jingle (ascending arpeggio + final chord).
"""
import math
import struct
import wave
import sys
import os

SR = 44100


def write_wav(path, samples):
    # clamp + 16-bit
    frames = bytearray()
    for s in samples:
        v = max(-1.0, min(1.0, s))
        frames += struct.pack('<h', int(v * 32767))
    with wave.open(path, 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(bytes(frames))
    print('wrote', path, '(%.2fs)' % (len(samples) / SR))


def make_spin(path):
    """A 1.0s loop of evenly spaced ticks over a soft whirr; loops seamlessly."""
    dur = 1.0
    n = int(SR * dur)
    ticks = 14                      # clicks per loop
    samples = [0.0] * n
    for i in range(n):
        t = i / SR
        # soft low whirr
        whirr = 0.10 * math.sin(2 * math.pi * 180 * t)
        whirr += 0.06 * math.sin(2 * math.pi * 270 * t)
        samples[i] = whirr
    # add short percussive ticks
    spacing = n / ticks
    for k in range(ticks):
        start = int(k * spacing)
        click_len = int(0.012 * SR)
        for j in range(click_len):
            idx = (start + j) % n
            env = math.exp(-j / (0.0025 * SR))
            tone = math.sin(2 * math.pi * 1600 * (j / SR))
            samples[idx] += 0.5 * env * tone
    write_wav(path, samples)


def tone(freq, dur, vol=0.5, attack=0.005, decay=0.25):
    n = int(SR * dur)
    out = []
    for i in range(n):
        t = i / SR
        env = 1.0
        if t < attack:
            env = t / attack
        else:
            env = math.exp(-(t - attack) / decay)
        # slight overtone for a warm bell-ish timbre
        s = math.sin(2 * math.pi * freq * t) + 0.3 * math.sin(2 * math.pi * 2 * freq * t)
        out.append(vol * env * s / 1.3)
    return out


def mix_into(buf, start, samples):
    while len(buf) < start + len(samples):
        buf.append(0.0)
    for i, s in enumerate(samples):
        buf[start + i] += s


def make_win(path):
    """Ascending arpeggio C5 E5 G5 C6 then a bright major chord."""
    buf = []
    notes = [523.25, 659.25, 783.99, 1046.50]
    step = 0.12
    for k, f in enumerate(notes):
        mix_into(buf, int(k * step * SR), tone(f, 0.5, vol=0.5, decay=0.35))
    # final chord
    chord_start = int(len(notes) * step * SR)
    for f in [523.25, 659.25, 783.99, 1046.50]:
        mix_into(buf, chord_start, tone(f, 1.1, vol=0.34, decay=0.7))
    # normalize a touch
    peak = max((abs(x) for x in buf), default=1.0)
    if peak > 1.0:
        buf = [x / peak for x in buf]
    write_wav(path, buf)


if __name__ == '__main__':
    outdir = sys.argv[1] if len(sys.argv) > 1 else '.'
    make_spin(os.path.join(outdir, 'spin.wav'))
    make_win(os.path.join(outdir, 'win.wav'))
