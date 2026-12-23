#!/usr/bin/env python3
"""genera_audio.py - sintetizza musiche dinamiche, ambienti naturali, SFX e
versi di animali originali per HistoriaKids (nessun costo, nessun campione
esterno). Output: file OGG Vorbis in <out_dir>/{music,ambience,sfx,animals}.

Uso: python3 genera_audio.py <out_dir>
Richiede numpy e ffmpeg (libvorbis) - presenti sul pod Vast.
"""
import os
import sys
import subprocess
import tempfile
import numpy as np

SR = 44100
rng = np.random.default_rng(20261221)


def t_axis(n):
    return np.arange(n, dtype=np.float64) / SR


def midi(m):
    return 440.0 * (2.0 ** ((m - 69.0) / 12.0))


def ad_env(n, a=0.01, d=0.1, s=0.7, r=0.2):
    a_n = max(1, int(a * SR))
    d_n = max(1, int(d * SR))
    r_n = max(1, int(r * SR))
    s_n = max(1, n - a_n - d_n - r_n)
    env = np.concatenate([
        np.linspace(0, 1, a_n, endpoint=False),
        np.linspace(1, s, d_n, endpoint=False),
        np.full(s_n, s),
        np.linspace(s, 0, r_n),
    ])
    if len(env) < n:
        env = np.pad(env, (0, n - len(env)))
    return env[:n]


def pluck(freq, dur, amp=0.5, bright=0.5, detune=0.0):
    n = int(dur * SR)
    t = t_axis(n)
    sig = np.zeros(n)
    for h, g in [(1, 1.0), (2, 0.42 * bright), (3, 0.22 * bright), (4, 0.12 * bright), (5, 0.06 * bright)]:
        sig += g * np.sin(2 * np.pi * (freq * h + detune * h) * t) * np.exp(-t * (2.2 + h * 1.5))
    att = int(0.006 * SR)
    sig[:att] *= np.linspace(0, 1, att)
    tail = int(0.03 * SR)
    if tail < n:
        sig[-tail:] *= np.linspace(1, 0, tail)
    return sig * amp


def pad_chord(notes, dur, amp=0.18, attack=0.9, release=1.2, bright=0.25, seed=0):
    n = int(dur * SR)
    t = t_axis(n)
    sig = np.zeros(n)
    r = np.random.default_rng(seed)
    for m in notes:
        f = midi(m)
        for det in (-0.18, 0.0, 0.2):
            ph = r.uniform(0, 2 * np.pi)
            sig += (np.sin(2 * np.pi * (f + det) * t + ph)
                    + bright * np.sin(2 * np.pi * (2 * f + det) * t + ph * 0.5)
                    + 0.5 * bright * np.sin(2 * np.pi * (3 * f + det) * t))
    env = ad_env(n, attack, 0.2, 0.85, release)
    lfo = 1.0 + 0.05 * np.sin(2 * np.pi * 0.11 * t)
    return sig * env * lfo * (amp / max(1, len(notes)))


def flute(freq, dur, amp=0.25, vib=5.2):
    n = int(dur * SR)
    t = t_axis(n)
    v = 1.0 + 0.007 * np.sin(2 * np.pi * vib * t)
    phase = 2 * np.pi * freq * np.cumsum(v) / SR
    sig = np.sin(phase) + 0.18 * np.sin(2 * phase) + 0.06 * np.sin(3 * phase)
    breath = band_noise(n, 1200, 3500, seed=int(freq)) * 0.04
    env = ad_env(n, 0.04, 0.08, 0.8, 0.12)
    return (sig + breath) * env * amp


def band_noise(n, lo, hi, slope=1.0, seed=0):
    r = np.random.default_rng(1000 + seed)
    x = r.standard_normal(n)
    X = np.fft.rfft(x)
    f = np.fft.rfftfreq(n, 1.0 / SR)
    mask = np.zeros_like(f)
    inside = (f >= lo) & (f <= hi)
    mask[inside] = 1.0 / np.maximum(1.0, (f[inside] / max(lo, 20.0)) ** slope)
    # bordi morbidi
    if lo > 0:
        mask *= (f / lo) ** 2 / (1.0 + (f / lo) ** 2)
    mask *= 1.0 / (1.0 + (f / max(hi, 40.0)) ** 4)
    y = np.fft.irfft(X * mask, n)
    peak = np.max(np.abs(y))
    return y / peak if peak > 1e-9 else y


def add_wrap(dst, start, sig, gain=1.0):
    n = len(dst)
    l = len(sig)
    if l == 0:
        return
    start = int(start) % n
    if start + l <= n:
        dst[start:start + l] += sig * gain
    else:
        k = n - start
        dst[start:] += sig[:k] * gain
        rem = sig[k:]
        if len(rem) > n:
            rem = rem[:n]
        dst[:len(rem)] += rem * gain


def stereo(l, r):
    return np.stack([l, r], axis=1)


def finalize_loop(x, peak=0.78):
    m = np.max(np.abs(x))
    if m > 1e-9:
        x = x * (peak / m)
    return x


def save_ogg(out_dir, name, x, sr=SR, quality=4):
    os.makedirs(out_dir, exist_ok=True)
    if x.ndim == 1:
        x = np.stack([x, x], axis=1)
    x = np.clip(x, -0.98, 0.98)
    pcm = (x * 32767.0).astype(np.int16)
    wav_path = os.path.join(tempfile.gettempdir(), name + ".wav")
    import wave
    with wave.open(wav_path, "wb") as wf:
        wf.setnchannels(2)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        wf.writeframes(pcm.tobytes())
    ogg_path = os.path.join(out_dir, name + ".ogg")
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", wav_path,
                    "-c:a", "libvorbis", "-q:a", str(quality), ogg_path], check=True)
    os.remove(wav_path)
    print("AUDIO", name, os.path.getsize(ogg_path))


# ---------------------------------------------------------------- MUSICA
def musica_esplorazione(out):
    dur = 32.0
    n = int(dur * SR)
    L = np.zeros(n)
    R = np.zeros(n)
    bar = 3.2
    # accordi caldi su 10 battute (D, Bm, G, A, D, Bm, G, A, Em7, A)
    chords = [
        [50, 57, 62, 66], [47, 54, 59, 62], [43, 50, 55, 59], [45, 52, 57, 61],
        [50, 57, 62, 66], [47, 54, 59, 62], [43, 50, 55, 59], [45, 52, 57, 61],
        [40, 47, 52, 55, 59], [45, 52, 57, 61],
    ]
    for i, ch in enumerate(chords):
        p = pad_chord(ch, bar, amp=0.32, attack=0.6, release=0.9, bright=0.22, seed=i)
        p2 = pad_chord(ch, bar, amp=0.22, attack=0.7, release=1.0, bright=0.18, seed=i + 50)
        add_wrap(L, int(i * bar * SR), p)
        add_wrap(R, int(i * bar * SR), p2)
    # basso morbido
    for i, ch in enumerate(chords):
        b = midi(ch[0] - 12)
        nb = int(bar * SR)
        tt = t_axis(nb)
        sig = np.sin(2 * np.pi * b * tt) * ad_env(nb, 0.08, 0.2, 0.7, 0.6) * 0.15
        add_wrap(L, int(i * bar * SR), sig)
        add_wrap(R, int(i * bar * SR), sig)
    # arpeggio melodico (pentatonica di D)
    scale = [62, 64, 66, 69, 71, 74, 76]
    pattern = [0, 2, 4, 3, 5, 4, 2, 1, 0, 3, 5, 6, 5, 3, 2, 4]
    step = 0.4  # ottavi a 75 BPM
    for b in range(80):
        if (b % 8) in (0, 3, 6):
            continue
        note = scale[pattern[b % len(pattern)] % len(scale)]
        s = pluck(midi(note), 1.4, amp=0.20, bright=0.45, detune=0.02)
        pan = 0.5 + 0.28 * np.sin(b * 0.7)
        add_wrap(L, int(b * step * SR), s * (1.0 - 0.35 * pan))
        add_wrap(R, int(b * step * SR), s * (0.65 + 0.35 * pan))
    airL = band_noise(n, 250, 1800, seed=11) * 0.035
    airR = band_noise(n, 250, 1800, seed=12) * 0.035
    L += airL
    R += airR
    save_ogg(out, "mus_esplorazione", finalize_loop(stereo(L, R), 0.78))


def musica_villaggio(out):
    dur = 24.0
    n = int(dur * SR)
    L = np.zeros(n)
    R = np.zeros(n)
    beat = 0.6666667
    bar = beat * 4
    chords = [
        [50, 57, 62, 66], [43, 50, 55, 59], [45, 52, 57, 61], [50, 57, 62, 66],
        [47, 54, 59, 62], [43, 50, 55, 59], [45, 52, 57, 61], [50, 57, 62, 66],
        [45, 52, 57, 61],
    ]
    for i, ch in enumerate(chords):
        p = pad_chord(ch, bar, amp=0.22, attack=0.25, release=0.35, bright=0.32, seed=200 + i)
        add_wrap(L, int(i * bar * SR), p)
        add_wrap(R, int(i * bar * SR), p * 0.9)
    # arpeggio di lira
    scale = [62, 66, 69, 71, 74, 78]
    seq = [0, 2, 1, 3, 2, 4, 3, 5]
    for b in range(72):
        if b % 8 in (7,):
            continue
        note = scale[seq[b % 8]]
        s = pluck(midi(note), 0.9, amp=0.23, bright=0.7, detune=0.0)
        add_wrap(L, int(b * (beat / 2) * SR), s * 0.95)
        add_wrap(R, int(b * (beat / 2) * SR), s * 0.75)
    # melodia di flauto
    melody = [
        (0, 74, 1.0), (1, 78, 0.5), (1.5, 76, 0.5), (2, 74, 1.0), (3, 71, 0.8),
        (4, 69, 0.7), (5, 71, 0.7), (6, 74, 1.1), (7.2, 76, 0.5),
        (8, 78, 0.8), (9, 74, 0.8), (10, 71, 0.8), (11, 69, 0.8),
        (12, 66, 0.8), (13, 69, 0.8), (14, 71, 1.0), (15, 74, 0.8),
    ]
    for b, m, d in melody:
        f = flute(midi(m), d * beat, amp=0.17)
        add_wrap(L, int(b * beat * SR), f * 0.9)
        add_wrap(R, int(b * beat * SR), f * 0.6)
    # percussione leggera (tamburo a cornice)
    for b in range(36):
        f = 62.0 if b % 8 in (0, 4) else 92.0
        nd = int(0.18 * SR)
        tt = t_axis(nd)
        drum = np.sin(2 * np.pi * f * tt * (1 - 0.4 * tt)) * np.exp(-tt * 22.0) * 0.16
        add_wrap(L, int(b * beat * SR), drum)
        add_wrap(R, int(b * beat * SR), drum)
        if b % 2 == 1:
            sh = band_noise(int(0.06 * SR), 3000, 8000, seed=300 + b) * np.exp(-t_axis(int(0.06 * SR)) * 55) * 0.035
            add_wrap(L, int(b * beat * SR), sh * 0.7)
            add_wrap(R, int(b * beat * SR), sh)
    save_ogg(out, "mus_villaggio", finalize_loop(stereo(L, R), 0.78))


def musica_mistero(out):
    dur = 32.0
    n = int(dur * SR)
    L = np.zeros(n)
    R = np.zeros(n)
    # drone e pad minore
    drone_f = midi(26)  # D1
    tt = t_axis(n)
    drone = (np.sin(2 * np.pi * drone_f * tt) + 0.4 * np.sin(2 * np.pi * drone_f * 2.0 * tt)
             + 0.15 * np.sin(2 * np.pi * drone_f * 3.0 * tt)) * 0.15
    drone *= 0.8 + 0.2 * np.sin(2 * np.pi * 0.0625 * tt)
    L += drone
    R += drone * 0.95
    chords = [
        [38, 45, 50, 53, 57], [34, 41, 46, 50, 53], [31, 38, 43, 46, 50], [33, 40, 45, 49, 52],
    ]
    for i, ch in enumerate(chords):
        p = pad_chord(ch, 8.0, amp=0.35, attack=1.8, release=2.2, bright=0.15, seed=400 + i)
        add_wrap(L, int(i * 8.0 * SR), p)
        add_wrap(R, int(i * 8.0 * SR), p * 0.9)
    # campane lontane
    bell_times = [1.5, 5.0, 9.2, 13.0, 17.5, 21.2, 25.6, 29.0]
    bells = [74, 69, 72, 67, 74, 69, 71, 67]
    for i, (bt, m) in enumerate(zip(bell_times, bells)):
        nd = int(3.2 * SR)
        tb = t_axis(nd)
        f = midi(m - 12)
        sig = (np.sin(2 * np.pi * f * tb) * np.exp(-tb * 1.4)
               + 0.35 * np.sin(2 * np.pi * f * 2.76 * tb) * np.exp(-tb * 2.6)
               + 0.18 * np.sin(2 * np.pi * f * 5.4 * tb) * np.exp(-tb * 4.0)) * 0.10
        pan = 0.25 + 0.5 * ((i % 2) * 0.8)
        add_wrap(L, int(bt * SR), sig * (1 - pan))
        add_wrap(R, int(bt * SR), sig * pan)
    airL = band_noise(n, 80, 700, seed=41) * 0.06
    airR = band_noise(n, 80, 700, seed=42) * 0.06
    L += airL
    R += airR
    save_ogg(out, "mus_mistero", finalize_loop(stereo(L, R), 0.72))


def musica_pericolo(out):
    dur = 16.0
    n = int(dur * SR)
    L = np.zeros(n)
    R = np.zeros(n)
    beat = 0.5
    # basso pulsante ostinato in re minore
    bass_notes = [38, 38, 38, 39, 38, 38, 41, 39]
    for i in range(32):
        m = bass_notes[i % len(bass_notes)]
        nd = int(0.30 * SR)
        tb = t_axis(nd)
        f = midi(m)
        sig = (np.sin(2 * np.pi * f * tb) + 0.4 * np.sin(2 * np.pi * 2 * f * tb)
               + 0.2 * np.sin(2 * np.pi * 3 * f * tb)) * np.exp(-tb * 9.0) * 0.24
        add_wrap(L, int(i * (beat / 2) * SR), sig)
        add_wrap(R, int(i * (beat / 2) * SR), sig * 0.95)
    # rulli/tamburi
    for i in range(32):
        if i % 4 == 0 or i % 8 == 6:
            nd = int(0.22 * SR)
            tb = t_axis(nd)
            thump = np.sin(2 * np.pi * 48 * tb * (1 - 0.35 * tb)) * np.exp(-tb * 18.0) * 0.30
            add_wrap(L, int(i * (beat / 2) * SR), thump)
            add_wrap(R, int(i * (beat / 2) * SR), thump)
    # tremolo teso
    for i in range(16):
        nd = int(1.0 * SR)
        tb = t_axis(nd)
        f1, f2 = midi(62), midi(63)
        sig = (np.sin(2 * np.pi * f1 * tb) + np.sin(2 * np.pi * f2 * tb)) * 0.5
        sig *= 0.08 * (0.6 + 0.4 * np.sin(2 * np.pi * 6.0 * tb))
        add_wrap(L, int(i * 1.0 * SR), sig)
        add_wrap(R, int(i * 1.0 * SR), sig)
    save_ogg(out, "mus_pericolo", finalize_loop(stereo(L, R), 0.80))


def musica_ricompensa(out):
    dur = 5.2
    n = int(dur * SR)
    L = np.zeros(n)
    R = np.zeros(n)
    notes = [62, 66, 69, 74, 78, 81, 86]
    for i, m in enumerate(notes):
        s = pluck(midi(m), 2.2, amp=0.26, bright=0.8) + crystal(midi(m + 12), 2.2, amp=0.07)
        st = int((i * 0.18) * SR)
        add_wrap(L, st, s * 0.95, 1.0)
        add_wrap(R, st, s * 0.75, 1.0)
    # accordo finale luminoso
    final = pad_chord([50, 57, 62, 66, 69, 74], 2.6, amp=0.20, attack=0.03, release=1.8, bright=0.5, seed=900)
    add_wrap(L, int(1.45 * SR), final)
    add_wrap(R, int(1.45 * SR), final * 0.9)
    # shimmer
    sh = band_noise(n, 4000, 9000, seed=77) * np.linspace(0, 1, n) * np.linspace(1, 0, n) * 0.03
    L += sh
    R += sh * 0.8
    fade = np.ones(n)
    fade[-int(0.25 * SR):] = np.linspace(1, 0, int(0.25 * SR))
    att = int(0.01 * SR)
    fade[:att] = np.linspace(0, 1, att)
    L *= fade
    R *= fade
    save_ogg(out, "mus_ricompensa", finalize_loop(stereo(L, R), 0.82))


def crystal(freq, dur, amp=0.1):
    n = int(dur * SR)
    t = t_axis(n)
    return (np.sin(2 * np.pi * freq * t) * np.exp(-t * 3.0)
            + 0.4 * np.sin(2 * np.pi * freq * 2.01 * t) * np.exp(-t * 5.0)) * amp * np.minimum(1.0, t * 60.0)


# ---------------------------------------------------------------- AMBIENTE
def amb_prato(out):
    dur = 24.0
    n = int(dur * SR)
    tt = t_axis(n)
    wL = band_noise(n, 180, 1400, seed=21) * (0.55 + 0.25 * np.sin(2 * np.pi * 0.083 * tt) + 0.15 * np.sin(2 * np.pi * 0.21 * tt + 1.0))
    wR = band_noise(n, 180, 1400, seed=22) * (0.55 + 0.25 * np.sin(2 * np.pi * 0.083 * tt + 0.6) + 0.15 * np.sin(2 * np.pi * 0.21 * tt + 1.7))
    ins = band_noise(n, 4500, 8500, seed=23) * 0.025 * (0.6 + 0.4 * np.sin(2 * np.pi * 0.5 * tt))
    L = wL * 0.13 + ins
    R = wR * 0.13 + ins * 0.8
    # uccellini: chirp con glissando
    r = np.random.default_rng(555)
    for i in range(18):
        start = r.uniform(0, dur)
        durc = r.uniform(0.07, 0.16)
        f0 = r.uniform(2400, 3800)
        f1 = f0 * r.uniform(0.75, 1.35)
        nc = int(durc * SR)
        tc = t_axis(nc)
        freq = np.linspace(f0, f1, nc)
        ph = 2 * np.pi * np.cumsum(freq) / SR
        chirp = np.sin(ph) * np.sin(np.pi * tc / durc) ** 1.5 * 0.055
        pan = r.uniform(0.15, 0.85)
        add_wrap(L, int(start * SR), chirp * (1 - pan))
        add_wrap(R, int(start * SR), chirp * pan)
    save_ogg(out, "amb_prato", finalize_loop(stereo(L, R), 0.55))


def amb_torrente(out):
    dur = 20.0
    n = int(dur * SR)
    tt = t_axis(n)
    L = np.zeros(n)
    R = np.zeros(n)
    for k in range(5):
        f_lo = 300 + k * 450
        f_hi = f_lo + 600
        am = 0.55 + 0.45 * np.sin(2 * np.pi * (0.23 + 0.11 * k) * tt + k * 1.3)
        am *= 0.7 + 0.3 * np.sin(2 * np.pi * (0.7 + 0.2 * k) * tt + k)
        L += band_noise(n, f_lo, f_hi, seed=30 + k) * am * (0.16 - k * 0.02)
        R += band_noise(n, f_lo, f_hi, seed=40 + k) * np.roll(am, int(0.17 * SR)) * (0.16 - k * 0.02)
    rumbleL = band_noise(n, 60, 260, seed=51) * 0.10
    rumbleR = band_noise(n, 60, 260, seed=52) * 0.10
    L += rumbleL
    R += rumbleR
    save_ogg(out, "amb_torrente", finalize_loop(stereo(L, R), 0.62))


def amb_grotta(out):
    dur = 20.0
    n = int(dur * SR)
    tt = t_axis(n)
    lowL = band_noise(n, 35, 280, seed=61) * (0.55 + 0.25 * np.sin(2 * np.pi * 0.07 * tt)) * 0.26
    lowR = band_noise(n, 35, 280, seed=62) * (0.55 + 0.25 * np.sin(2 * np.pi * 0.07 * tt + 0.9)) * 0.26
    airL = band_noise(n, 900, 4200, seed=63) * 0.025
    airR = band_noise(n, 900, 4200, seed=64) * 0.025
    L = lowL + airL
    R = lowR + airR
    # gocce con eco
    r = np.random.default_rng(616)
    for i in range(7):
        start = r.uniform(0.5, dur - 1.0)
        f = r.uniform(950, 1900)
        nd = int(0.35 * SR)
        td = t_axis(nd)
        drip = np.sin(2 * np.pi * f * td * (1 - 0.08 * td)) * np.exp(-td * 16.0) * 0.10
        add_wrap(L, int(start * SR), drip * 0.9)
        add_wrap(R, int(start * SR), drip * 0.5)
        add_wrap(R, int((start + 0.23) * SR), drip * 0.35)
    save_ogg(out, "amb_grotta", finalize_loop(stereo(L, R), 0.48))


# ---------------------------------------------------------------- SFX SINTETICI
def sfx_fire_ignite(out):
    n = int(0.85 * SR)
    t = t_axis(n)
    env = np.exp(-t * 2.8) * np.minimum(1.0, t * 45.0)
    whoosh = band_noise(n, 150, 2600, seed=71) * (0.35 + 0.65 * np.exp(-((t - 0.12) / 0.14) ** 2)) * env
    crackle = np.zeros(n)
    r = np.random.default_rng(72)
    for _ in range(24):
        p = int(r.uniform(0.02, 0.7) * SR)
        ln = int(r.uniform(0.004, 0.018) * SR)
        if p + ln < n:
            crackle[p:p + ln] += band_noise(ln, 1200, 6500, seed=int(p)) * r.uniform(0.15, 0.5) * np.exp(-t_axis(ln) * 120.0)
    x = whoosh * 0.9 + crackle * 0.6
    save_ogg(out, "sfx_fire_ignite", finalize_loop(stereo(x, x * 0.95), 0.72))


def sfx_fire_out(out):
    n = int(0.65 * SR)
    t = t_axis(n)
    env = np.exp(-t * 5.0) * np.minimum(1.0, t * 60.0)
    hiss = band_noise(n, 1400, 6500, seed=81) * env * 0.8
    puff = band_noise(n, 120, 700, seed=82) * np.exp(-t * 8.0) * 0.5
    x = hiss + puff
    save_ogg(out, "sfx_fire_out", finalize_loop(stereo(x, x * 0.95), 0.6))


def sfx_water_fill(out):
    n = int(0.95 * SR)
    t = t_axis(n)
    base = band_noise(n, 300, 2400, seed=91) * (0.35 + 0.3 * np.sin(2 * np.pi * 7.0 * t)) * ad_env(n, 0.08, 0.15, 0.65, 0.25) * 0.5
    bubbles = np.zeros(n)
    r = np.random.default_rng(92)
    for i in range(16):
        p = r.uniform(0.03, 0.75)
        f = r.uniform(260, 720)
        nb = int(r.uniform(0.04, 0.09) * SR)
        tb = t_axis(nb)
        bub = np.sin(2 * np.pi * (f * (1 + 1.5 * tb)) * tb) * np.exp(-tb * 32.0) * 0.20
        add_wrap(bubbles, int(p * SR), bub)
    x = base + bubbles
    save_ogg(out, "sfx_water_fill", finalize_loop(stereo(x, x * 0.93), 0.65))


def sfx_water_pour(out):
    n = int(0.85 * SR)
    t = t_axis(n)
    env = ad_env(n, 0.04, 0.12, 0.7, 0.3)
    pour = band_noise(n, 500, 4000, seed=101) * (0.45 + 0.25 * np.sin(2 * np.pi * 11.0 * t) + 0.15 * np.sin(2 * np.pi * 17.0 * t)) * env
    low = band_noise(n, 120, 500, seed=102) * env * 0.35
    x = pour * 0.6 + low
    save_ogg(out, "sfx_water_pour", finalize_loop(stereo(x, x * 0.94), 0.6))


def sfx_bow_shot(out):
    n = int(0.55 * SR)
    t = t_axis(n)
    # corda che vibra
    f = 145.0 * np.exp(-t * 4.5) + 62.0
    ph = 2 * np.pi * np.cumsum(f) / SR
    twang = (np.sin(ph) + 0.35 * np.sin(2 * ph) + 0.15 * np.sin(3 * ph)) * np.exp(-t * 14.0) * 0.6
    twang *= np.minimum(1.0, t * 200.0)
    whoosh = band_noise(n, 700, 5200, seed=111) * np.exp(-((t - 0.08) / 0.09) ** 2) * 0.5
    x = twang + whoosh
    save_ogg(out, "sfx_bow_shot", finalize_loop(stereo(x, x * 0.94), 0.75))


# ---------------------------------------------------------------- ANIMALI
def bleat(dur, f0, vibrato, roughness, amp=0.5, seed=0):
    n = int(dur * SR)
    t = t_axis(n)
    r = np.random.default_rng(seed + int(f0))
    contour = f0 * (1.0 + 0.16 * np.sin(np.pi * t / dur) - 0.08 * t / dur)
    vib = 1.0 + 0.035 * np.sin(2 * np.pi * vibrato * t + r.uniform(0, 6.28))
    ph = 2 * np.pi * np.cumsum(contour * vib) / SR
    sig = np.zeros(n)
    for h in range(1, 8):
        sig += (1.0 / (h ** 1.15)) * np.sin(h * ph + r.uniform(0, 3.0))
    sig += roughness * band_noise(n, 900, 3200, seed=seed + 5) * 0.35
    env = ad_env(n, 0.04, 0.10, 0.72, 0.18)
    return sig * env * amp


def grunt(dur, f0, amp=0.5, seed=0):
    n = int(dur * SR)
    t = t_axis(n)
    r = np.random.default_rng(seed + int(f0))
    pulses = 0.6 + 0.4 * np.sign(np.sin(2 * np.pi * (f0 / 9.0) * t))
    low = np.sin(2 * np.pi * f0 * t * (1 - 0.15 * t)) + 0.5 * np.sin(2 * np.pi * 2 * f0 * t)
    noise = band_noise(n, 180, 1100, seed=seed + 9)
    sig = (low * 0.6 + noise * 0.45 * pulses) * ad_env(n, 0.02, 0.08, 0.6, 0.16)
    return sig * amp


def bellow(dur, f0, amp=0.5, seed=0):
    n = int(dur * SR)
    t = t_axis(n)
    r = np.random.default_rng(seed + int(f0))
    bend = 1.0 + 0.10 * np.sin(np.pi * t / dur)
    ph = 2 * np.pi * np.cumsum(f0 * bend) / SR
    sig = np.sin(ph) + 0.55 * np.sin(2 * ph) + 0.25 * np.sin(3 * ph)
    breath = band_noise(n, 250, 1600, seed=seed + 3) * 0.25
    return (sig * 0.7 + breath) * ad_env(n, 0.08, 0.15, 0.75, 0.25) * amp


def animali(out):
    save_ogg(out, "animal_pecora_0", finalize_loop(stereo(bleat(0.55, 410, 7.5, 0.4, 0.5, 1), bleat(0.55, 410, 7.5, 0.4, 0.5, 1) * 0.95), 0.7))
    save_ogg(out, "animal_pecora_1", finalize_loop(stereo(bleat(0.45, 455, 8.5, 0.3, 0.45, 2), bleat(0.45, 455, 8.5, 0.3, 0.45, 2) * 0.9), 0.68))
    save_ogg(out, "animal_muflone_0", finalize_loop(stereo(bleat(0.70, 255, 5.5, 0.5, 0.5, 3), bleat(0.70, 255, 5.5, 0.5, 0.5, 3) * 0.95), 0.7))
    save_ogg(out, "animal_muflone_1", finalize_loop(stereo(bleat(0.60, 280, 6.0, 0.45, 0.45, 4), bleat(0.60, 280, 6.0, 0.45, 0.45, 4) * 0.9), 0.68))
    save_ogg(out, "animal_cinghiale_0", finalize_loop(stereo(grunt(0.42, 72, 0.6, 5), grunt(0.42, 72, 0.6, 5) * 0.95), 0.72))
    save_ogg(out, "animal_cinghiale_1", finalize_loop(stereo(grunt(0.35, 84, 0.55, 6), grunt(0.35, 84, 0.55, 6) * 0.9), 0.7))
    save_ogg(out, "animal_cervo_0", finalize_loop(stereo(bellow(0.85, 125, 0.5, 7), bellow(0.85, 125, 0.5, 7) * 0.95), 0.68))
    save_ogg(out, "animal_cervo_1", finalize_loop(stereo(bellow(0.70, 145, 0.45, 8), bellow(0.70, 145, 0.45, 8) * 0.9), 0.66))


def musica_notte(out):
    """Musica notturna piu' paurosa: drone grave, accordi dissonanti, rintocchi
    lontani, sussurri di vento e battito lento (loop 32 s)."""
    dur = 32.0
    n = int(dur * SR)
    tt = t_axis(n)
    L = np.zeros(n)
    R = np.zeros(n)
    # drone grave con battimento lento
    drone_f = midi(26)  # D1
    drone = (np.sin(2 * np.pi * drone_f * tt)
             + 0.45 * np.sin(2 * np.pi * (drone_f + 0.35) * tt)
             + 0.30 * np.sin(2 * np.pi * drone_f * 2.0 * tt)
             + 0.12 * np.sin(2 * np.pi * drone_f * 3.02 * tt)) * 0.16
    drone *= 0.78 + 0.22 * np.sin(2 * np.pi * 0.0625 * tt)
    L += drone
    R += drone * 0.94
    # accordi minori/dissonanti scuri (seconda minore e tritono)
    chords = [
        [26, 38, 39, 45, 50],
        [25, 37, 38, 44, 49],
        [26, 38, 44, 45, 51],
        [24, 36, 42, 47, 48],
    ]
    for i, ch in enumerate(chords):
        p = pad_chord(ch, 8.0, amp=0.34, attack=2.0, release=2.4, bright=0.12, seed=700 + i)
        add_wrap(L, int(i * 8.0 * SR), p)
        add_wrap(R, int(i * 8.0 * SR), p * 0.82)
    # rintocchi lontani e stonati (campana cupa)
    toll_times = [2.0, 6.5, 10.2, 14.8, 19.0, 22.6, 26.2, 29.5]
    toll_notes = [50, 49, 45, 50, 44, 49, 45, 50]
    for i, (bt, m) in enumerate(zip(toll_times, toll_notes)):
        nd = int(4.0 * SR)
        tb = t_axis(nd)
        f = midi(m - 12)
        sig = (np.sin(2 * np.pi * f * tb) * np.exp(-tb * 1.1)
               + 0.45 * np.sin(2 * np.pi * f * 2.02 * tb) * np.exp(-tb * 2.1)
               + 0.30 * np.sin(2 * np.pi * f * 2.76 * tb) * np.exp(-tb * 3.0)
               + 0.18 * np.sin(2 * np.pi * f * 5.4 * tb) * np.exp(-tb * 4.5)) * 0.13
        pan = 0.2 + 0.6 * ((i % 2) * 0.85)
        add_wrap(L, int(bt * SR), sig * (1 - pan))
        add_wrap(R, int(bt * SR), sig * pan)
    # battito lento e cupo (tensione)
    for i in range(16):
        nd = int(0.45 * SR)
        tb = t_axis(nd)
        thump = np.sin(2 * np.pi * 44.0 * tb * (1.0 - 0.25 * tb)) * np.exp(-tb * 12.0) * 0.11
        add_wrap(L, int(i * 2.0 * SR), thump)
        add_wrap(R, int(i * 2.0 * SR), thump * 0.96)
    # sussurri di vento e respiro (frange medie)
    susL = band_noise(n, 250, 1600, seed=71) * (0.35 + 0.25 * np.sin(2 * np.pi * 0.0625 * tt))
    susR = band_noise(n, 250, 1600, seed=72) * (0.35 + 0.25 * np.sin(2 * np.pi * 0.0625 * tt + 0.9))
    L += susL * 0.075
    R += susR * 0.075
    # filo teso acuto e leggermente stonato
    for i in range(8):
        t0 = (i * 4.0 + 1.0) * SR
        nd = int(3.0 * SR)
        tb = t_axis(nd)
        f1, f2 = midi(86), midi(87)
        sig = (np.sin(2 * np.pi * f1 * tb) + np.sin(2 * np.pi * f2 * tb)) * 0.5
        env = ad_env(nd, 1.0, 0.5, 0.5, 1.4)
        sig = sig * env * 0.035
        add_wrap(L, int(t0), sig * 0.8)
        add_wrap(R, int(t0), sig)
    save_ogg(out, "mus_notte", finalize_loop(stereo(L, R), 0.74))


def amb_notte(out):
    """Ambiente notturno senza uccellini: grilli, vento leggero e gufi lontani."""
    dur = 24.0
    n = int(dur * SR)
    tt = t_axis(n)
    # vento notturno morbido
    wL = band_noise(n, 90, 650, seed=31) * (0.50 + 0.22 * np.sin(2 * np.pi * 0.083 * tt) + 0.12 * np.sin(2 * np.pi * 0.19 * tt + 0.7))
    wR = band_noise(n, 90, 650, seed=32) * (0.50 + 0.22 * np.sin(2 * np.pi * 0.083 * tt + 0.8) + 0.12 * np.sin(2 * np.pi * 0.19 * tt + 1.4))
    L = wL * 0.14
    R = wR * 0.14
    # letto di grilli (pulsazioni ritmiche acute, nessun glissando da uccello)
    r = np.random.default_rng(909)
    for voce in range(6):
        base_f = r.uniform(4100.0, 5200.0)
        period = r.uniform(0.42, 0.72)
        pulse_rate = r.uniform(24.0, 34.0)
        pan = r.uniform(0.12, 0.88)
        t_cursor = r.uniform(0.0, period)
        while t_cursor < dur:
            # treno di 3-5 impulsi ravvicinati
            n_p = int(r.integers(3, 6))
            for k in range(n_p):
                start = t_cursor + float(k) / pulse_rate
                nd = int(0.018 * SR)
                tc = t_axis(nd)
                env = np.sin(np.pi * tc / 0.018) ** 1.2
                sig = np.sin(2 * np.pi * base_f * tc) * env * 0.022
                add_wrap(L, int(start * SR), sig * (1.0 - pan))
                add_wrap(R, int(start * SR), sig * pan)
            t_cursor += period * r.uniform(0.85, 1.25)
    # gufi lontani: due richiami "hu-hu" gravi e morbidi
    def gufo(t_start, freq, pan):
        for rep in range(2):
            t0 = t_start + rep * 0.62
            nd = int(0.55 * SR)
            tb = t_axis(nd)
            f = freq * (1.0 - 0.06 * tb)
            vib = 1.0 + 0.02 * np.sin(2 * np.pi * 5.0 * tb)
            ph = 2 * np.pi * np.cumsum(f * vib) / SR
            sig = (np.sin(ph) + 0.25 * np.sin(2 * ph) + 0.10 * np.sin(3 * ph))
            env = np.sin(np.pi * np.clip(tb / 0.55, 0.0, 1.0)) ** 1.4
            sig = sig * env * 0.075
            add_wrap(L, int(t0 * SR), sig * (1.0 - pan))
            add_wrap(R, int(t0 * SR), sig * pan)
    gufo(4.2, 285.0, 0.28)
    gufo(14.6, 250.0, 0.74)
    # fruscio di foglie/insetti molto tenue
    insL = band_noise(n, 1800, 3600, seed=33) * 0.010 * (0.6 + 0.4 * np.sin(2 * np.pi * 0.25 * tt))
    insR = band_noise(n, 1800, 3600, seed=34) * 0.010 * (0.6 + 0.4 * np.sin(2 * np.pi * 0.25 * tt + 1.1))
    L += insL
    R += insR
    save_ogg(out, "amb_notte", finalize_loop(stereo(L, R), 0.50))


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else "/work/audio_gen"
    for sub in ("music", "ambience", "sfx", "animals"):
        os.makedirs(os.path.join(out, sub), exist_ok=True)
    musica_esplorazione(os.path.join(out, "music"))
    musica_villaggio(os.path.join(out, "music"))
    musica_mistero(os.path.join(out, "music"))
    musica_pericolo(os.path.join(out, "music"))
    musica_ricompensa(os.path.join(out, "music"))
    musica_notte(os.path.join(out, "music"))
    amb_prato(os.path.join(out, "ambience"))
    amb_torrente(os.path.join(out, "ambience"))
    amb_grotta(os.path.join(out, "ambience"))
    amb_notte(os.path.join(out, "ambience"))
    sfx_fire_ignite(os.path.join(out, "sfx"))
    sfx_fire_out(os.path.join(out, "sfx"))
    sfx_water_fill(os.path.join(out, "sfx"))
    sfx_water_pour(os.path.join(out, "sfx"))
    sfx_bow_shot(os.path.join(out, "sfx"))
    animali(os.path.join(out, "animals"))
    print("AUDIO_GEN_OK")


if __name__ == "__main__":
    main()
