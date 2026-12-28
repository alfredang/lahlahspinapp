#!/usr/bin/env python3
"""Generate the app's sound effects as 16-bit PCM WAV files (no deps).

  tick.wav   - one wooden click, played each time a peg passes the pointer.
  whoosh.wav - a one second seamless loop of soft air, faded with the wheel's speed.
  stop.wav   - a soft knock and a small bell, played when the wheel comes to rest.
  win.wav    - a cheerful celebration jingle (ascending arpeggio + final chord).

The apps mix tick.wav and whoosh.wav into one track per spin (SpinTrack), so the clicks
slow down exactly with the wheel. Both apps use the same four files.
"""
import math
import random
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


def make_tick(path):
    """A 50 ms woodblock click: three damped partials and a tiny burst of noise."""
    rng = random.Random(7)
    samples = []
    for i in range(int(SR * 0.05)):
        t = i / SR
        s = 0.60 * math.sin(2 * math.pi * 920 * t) * math.exp(-t / 0.014)
        s += 0.30 * math.sin(2 * math.pi * 2310 * t) * math.exp(-t / 0.006)
        s += 0.12 * math.sin(2 * math.pi * 4150 * t) * math.exp(-t / 0.002)
        s += 0.18 * rng.uniform(-1, 1) * math.exp(-t / 0.0012)
        samples.append(s * min(1.0, t / 0.0004))
    write_wav(path, samples)


def make_whoosh(path):
    """Band-limited noise built from whole-number frequencies, so one second loops seamlessly."""
    rng = random.Random(11)
    n = SR
    samples = [0.0] * n
    for _ in range(160):
        f = int(rng.triangular(120, 1400, 320))
        phase = rng.uniform(0, 2 * math.pi)
        step = 2 * math.pi * f / SR
        level = 1.0 / math.sqrt(f)
        for i in range(n):
            samples[i] += level * math.sin(step * i + phase)
    peak = max(abs(x) for x in samples)
    write_wav(path, [0.8 * x / peak for x in samples])


def make_stop(path):
    """The wheel settling: a low wooden knock, then a small bell a fifth apart."""
    buf = [0.0] * int(SR * 0.9)
    for i in range(int(SR * 0.16)):
        t = i / SR
        buf[i] += 0.55 * math.sin(2 * math.pi * 210 * t) * math.exp(-t / 0.030) * min(1.0, t / 0.001)
        buf[i] += 0.25 * math.sin(2 * math.pi * 640 * t) * math.exp(-t / 0.012)
    mix_into(buf, int(0.03 * SR), tone(1046.50, 0.8, vol=0.22, decay=0.22))
    mix_into(buf, int(0.09 * SR), tone(1567.98, 0.8, vol=0.18, decay=0.24))
    fade = int(SR * 0.05)
    buf = buf[:int(SR * 0.9)]
    for i in range(fade):
        buf[-1 - i] *= i / fade
    peak = max(abs(x) for x in buf)
    write_wav(path, [0.92 * x / peak for x in buf])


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
    make_tick(os.path.join(outdir, 'tick.wav'))
    make_whoosh(os.path.join(outdir, 'whoosh.wav'))
    make_stop(os.path.join(outdir, 'stop.wav'))
    make_win(os.path.join(outdir, 'win.wav'))
