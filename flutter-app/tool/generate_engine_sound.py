#!/usr/bin/env python3
"""Generate assets/sounds/engine.wav — a synthetic engine sound for the
splash screen, matched to the drive animation timeline:

  t=0.0-2.6s  car drives in (easeOutCubic): RPM rises from idle with the
              initial launch flare, peaks mid-drive, then settles as the
              car decelerates into place.
  t=2.6-3.5s  settle: RPM decays back to a calm idle, volume fades out.

Engine model: 4-stroke V6-ish pulse train. Fundamental = RPM/60 * 3
(firing frequency for 6 cylinders), rich in harmonics + broadband noise.
Amplitude follows the same ease-out profile as the car motion so the
sound and picture stay in sync. A very short fade-in avoids clicks.
"""
import math
import wave

import numpy as np

SR = 44100
DUR = 3.5
N = int(SR * DUR)
rng = np.random.default_rng(7)

t = np.arange(N) / SR

# --- RPM curve -----------------------------------------------------------
# easeOutCubic over the 2.6s drive, like the car: fast rise, gentle settle.
def ease_out_cubic(x):
    x = np.clip(x, 0.0, 1.0)
    return 1.0 - (1.0 - x) ** 3

drive = ease_out_cubic(t / 2.6)  # 0 -> 1 during drive, then stays 1
# Idle 750 rpm; launch flare to ~4200 mid-drive; decay back to idle in settle.
rpm = 750 + 3450 * np.sin(np.clip(drive, 0, 1) * math.pi * 0.62) ** 1.15
settle = np.clip((t - 2.6) / 0.9, 0, 1)
rpm = rpm * (1 - settle) + 750 * settle

freq = rpm / 60.0 * 3.0  # firing frequency (6-cyl, 4-stroke)

# --- Phase accumulation (frequency varies over time) ---------------------
phase = np.cumsum(freq) / SR * 2 * math.pi

# --- Harmonic stack (sawtooth-ish engine growl) --------------------------
sig = np.zeros(N)
for k, amp in [(1, 1.0), (2, 0.62), (3, 0.45), (4, 0.30), (5, 0.20),
               (6, 0.13), (7, 0.08), (8, 0.05)]:
    sig += amp * np.sin(k * phase)
sig /= 2.6

# --- Pulse character: soften with slight waveshaping ---------------------
sig = np.tanh(sig * 1.6) * 0.85

# --- Broadband mechanical/exhaust noise, louder at high RPM --------------
noise = rng.standard_normal(N)
# Simple one-pole lowpass for the noise bed.
lp = np.zeros(N)
a = 0.12
acc = 0.0
for i in range(N):
    acc += a * (noise[i] - acc)
    lp[i] = acc
noise_mix = 0.10 + 0.22 * (rpm - 750) / 3450.0
sig = sig + lp * noise_mix * 1.6

# --- Volume envelope: follow motion, fade out at the end -----------------
vol = 0.35 + 0.65 * np.sin(np.clip(drive, 0, 1) * math.pi * 0.5)
fade_out = np.clip((3.5 - t) / 0.7, 0, 1) ** 1.5
fade_in = np.clip(t / 0.04, 0, 1)
sig *= vol * fade_out * fade_in

# Normalize to -3 dBFS peak, convert to 16-bit PCM mono.
peak = np.max(np.abs(sig))
sig = sig / peak * 0.707
pcm = (sig * 32767).astype(np.int16)

out = "/home/ubuntu/automarket/flutter-app/assets/sounds/engine.wav"
with wave.open(out, "wb") as w:
    w.setnchannels(1)
    w.setsampwidth(2)
    w.setframerate(SR)
    w.writeframes(pcm.tobytes())
print(f"wrote {out}: {DUR}s, peak={peak:.3f}, rpm range {rpm.min():.0f}-{rpm.max():.0f}")
