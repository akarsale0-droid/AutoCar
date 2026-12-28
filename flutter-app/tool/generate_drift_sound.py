#!/usr/bin/env python3
"""Generate assets/sounds/drift.wav — the full splash sound mix ported from
the provided HTML design (Web Audio synthesis rendered offline):

  engine : two detuned saws (52->165->88->195->58 Hz) through a resonant
           low-pass (320->1500->700->1800->300 Hz), gain envelope matched
           to the reference (.34/.26/.38, fading out by 4.3s).
  screech: band-passed noise (1250->760->1380->620 Hz, Q~9) + a wobbling
           sine tone (920->640->1040->520 Hz, 26 Hz vibrato), loudest
           mid-drift.
  wind   : low-passed noise sweep 300->2600->400 Hz for the first 1.8s.

Total 4.4s at 44.1kHz mono 16-bit, soft-clipped and normalized to -3 dBFS.
"""
import math
import wave

import numpy as np

SR = 44100
DUR = 4.4
N = int(SR * DUR)
rng = np.random.default_rng(11)
t = np.arange(N) / SR


def exp_ramp(points):
    """points: list of (time, value). Exponential between anchors."""
    out = np.empty(N)
    for i in range(N):
        ti = t[i]
        if ti <= points[0][0]:
            out[i] = points[0][1]
            continue
        done = False
        for j in range(len(points) - 1):
            t0, v0 = points[j]
            t1, v1 = points[j + 1]
            if t0 <= ti <= t1:
                frac = (ti - t0) / max(t1 - t0, 1e-9)
                out[i] = v0 * (v1 / v0) ** frac
                done = True
                break
        if not done:
            out[i] = points[-1][1]
    return out


def lin_ramp(points):
    out = np.empty(N)
    for i in range(N):
        ti = t[i]
        if ti <= points[0][0]:
            out[i] = points[0][1]
            continue
        done = False
        for j in range(len(points) - 1):
            t0, v0 = points[j]
            t1, v1 = points[j + 1]
            if t0 <= ti <= t1:
                frac = (ti - t0) / max(t1 - t0, 1e-9)
                out[i] = v0 + (v1 - v0) * frac
                done = True
                break
        if not done:
            out[i] = points[-1][1]
    return out


def biquad_lowpass(x, cutoff_hz, q=0.707):
    """One-pole lowpass whose coefficient tracks the cutoff sweep."""
    out = np.empty(N)
    a = 1.0 - np.exp(-2 * math.pi * np.asarray(cutoff_hz) / SR)
    acc = 0.0
    for i in range(N):
        acc += a[i] * (x[i] - acc)
        out[i] = acc
    return out


def biquad_bandpass(x, center_hz, q=9.0):
    """RBJ constant-0-dB-peak bandpass, coefficients updated in blocks."""
    out = np.zeros(N)
    block = 512
    b0 = b1 = b2 = a1 = a2 = 0.0
    x1 = x2 = y1 = y2 = 0.0
    for start in range(0, N, block):
        w = min(center_hz[start], SR * 0.45)
        alpha = math.sin(math.pi * w / SR) * math.sinh(
            math.log(2) / 2 * (w / SR) * q / math.log(2) * math.log(2)
        )
        # Simpler stable form: alpha from bandwidth.
        alpha = math.sin(math.pi * w / SR) * (q and (math.pi / q) * (w / SR) * 2)
        alpha = min(max(alpha, 1e-4), 0.9)
        b0 = alpha
        b1 = 0.0
        b2 = -alpha
        a0 = 1 + alpha
        a1 = -2 * math.cos(2 * math.pi * w / SR)
        a2 = 1 - alpha
        b0 /= a0; b1 /= a0; b2 /= a0; a1 /= a0; a2 /= a0
        end = min(start + block, N)
        for i in range(start, end):
            y = b0 * x[i] + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2
            out[i] = y
            x2, x1 = x1, x[i]
            y2, y1 = y1, y
    return out


# ── Engine ────────────────────────────────────────────────────────────────
freq = exp_ramp([(0, 52), (1.15, 165), (1.9, 88), (2.55, 195), (3.9, 58),
                 (4.4, 58)])
cutoff = exp_ramp([(0, 320), (1.1, 1500), (2.0, 700), (2.6, 1800),
                   (4.2, 300), (4.4, 300)])
eng_gain = lin_ramp([(0, 0), (0.25, 0.34), (1.6, 0.26), (2.3, 0.38),
                     (4.3, 0.001), (4.4, 0.001)])
eng_gain = np.where((t >= 3.3) & (t <= 4.3),
                    eng_gain * (0.001 ** ((t - 3.3) / 1.0)) / np.maximum(eng_gain, 1e-9) * eng_gain,
                    eng_gain)

phase = np.cumsum(freq) / SR * 2 * math.pi
engine = np.zeros(N)
for detune_cents in (0, 9):
    p = phase * (2 ** (detune_cents / 1200))
    # Sawtooth via harmonic sum (band-limited enough for a lowpassed engine).
    saw = np.zeros(N)
    for k in range(1, 16):
        saw += np.sin(k * p) / k
    engine += saw * (2 / math.pi)
engine /= 2.0
engine = biquad_lowpass(engine, cutoff, q=4.0)
engine *= eng_gain * 2.2  # makeup after lowpass loss

# ── Tire screech ──────────────────────────────────────────────────────────
noise = rng.standard_normal(N)
scr_center = exp_ramp([(0, 1250), (1.15, 1250), (1.9, 760), (2.6, 1380),
                       (3.5, 620), (4.4, 620)])
scr_gain = lin_ramp([(0, 0), (1.15, 0), (1.55, 0.50), (2.15, 0.42),
                     (2.6, 0.55), (3.55, 0.001), (4.4, 0.001)])
screech = biquad_bandpass(noise, scr_center, q=9.0) * scr_gain * 3.2

tone_freq = exp_ramp([(0, 920), (1.15, 920), (1.95, 640), (2.6, 1040),
                      (3.5, 520), (4.4, 520)])
tone_freq = tone_freq + 55 * np.sin(2 * math.pi * 26 * t)
tone_phase = np.cumsum(tone_freq) / SR * 2 * math.pi
tone_gain = lin_ramp([(0, 0), (1.2, 0), (1.6, 0.13), (3.5, 0.001),
                      (4.4, 0.001)])
tone = np.sin(tone_phase) * tone_gain

# ── Wind whoosh ───────────────────────────────────────────────────────────
wind_cut = exp_ramp([(0, 300), (0.9, 2600), (1.7, 400), (4.4, 400)])
wind_gain = lin_ramp([(0, 0), (0.8, 0.22), (1.7, 0.001), (4.4, 0.001)])
wind = biquad_lowpass(noise, wind_cut) * wind_gain * 2.4

# ── Mix, soft-clip, normalize ─────────────────────────────────────────────
mix = engine + screech + tone + wind
mix = np.tanh(mix * 1.15)
peak = np.max(np.abs(mix))
mix = mix / peak * 0.707

pcm = (mix * 32767).astype(np.int16)
out = "/home/ubuntu/automarket/flutter-app/assets/sounds/drift.wav"
with wave.open(out, "wb") as w:
    w.setnchannels(1)
    w.setsampwidth(2)
    w.setframerate(SR)
    w.writeframes(pcm.tobytes())
print(f"wrote {out}: {DUR}s peak_before_norm={peak:.3f}")
