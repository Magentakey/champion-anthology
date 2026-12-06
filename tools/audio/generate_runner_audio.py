"""Musik dan SFX Level 9 (Dash the Sprinter), sintetis tanpa file eksternal, tanpa sampel atau lagu luar.

Pakai:  python tools/audio/generate_runner_audio.py   (butuh numpy)
Hasil di assets/audio/:
  runner_bgm.wav     musik latar berulang (132 BPM, 16 bar = 29,09 dtk; drum, bas, dan melodi pentatonik A minor);
                     panjangnya persis bar x 4 ketukan sehingga pengulangan mulus, mono 22,05 kHz 16-bit
  runner_jump.wav, runner_slide.wav, runner_lane.wav   bunyi gerakan (lompat naik, merunduk meluncur, geser jalur)
  runner_hit.wav     tabrakan (dentuman rendah)
  runner_count.wav   hitung mundur 3-2-1
  runner_clear.wav   step selesai, runner_win.wav step terakhir selesai, runner_lose.wav step gagal
Hanya 9 file ini yang ditulis, suara lain tidak berubah.
"""
import numpy as np

import generate_fight_audio as fa
import generate_rhythm_audio as ra
from generate_fight_audio import env_exp, normalize, save

SR = 22050
RNG = np.random.default_rng(909)

# tempo dan panjang lagu: harus sama dengan nilai yang dipakai dokumentasi (lihat docs/PANDUAN_PENGEMBANGAN.md)
BPM = 132
BARS = 16


def noise(n):
    return RNG.uniform(-1, 1, n)


def t_axis(dur, sr=SR):
    return np.arange(int(dur * sr)) / sr


def tone(freq, dur, decay=6.0, harmonics=(1.0, 0.25, 0.08)):
    n = int(dur * SR)
    t = t_axis(dur)
    wave = np.zeros(n)
    for k, amp in enumerate(harmonics, start=1):
        wave += amp * np.sin(2 * np.pi * freq * k * t)
    return wave * env_exp(n, decay, attack=0.004, sr=SR)


def lead_note(freq, dur):
    """Nada melodi: gelombang segi empat lunak, pendek, agar tidak menutupi bunyi gerakan."""
    n = int(dur * SR)
    t = t_axis(dur)
    x = np.sign(np.sin(2 * np.pi * freq * t)) * 0.35 + np.sin(2 * np.pi * freq * t) * 0.65
    env = np.minimum(1, t / 0.004) * np.clip((dur - t) / 0.03, 0, 1) * np.exp(-t * 5)
    return x * env * 0.5


def song():
    beat = 60.0 / BPM
    seconds = BARS * 4 * beat
    tr = ra.Track(seconds)
    k, s, h, ho = ra.kick(), ra.snare(), ra.hat(), ra.hat(True)
    roots = [33, 29, 31, 33]               # A1, F1, G1, A1 (Am - F - G - Am)
    penta = [0, 3, 5, 7, 10, 12, 15, 17]    # A minor pentatonic dari A4
    arp = [0, 2, 4, 5, 4, 2, 3, 1]          # pola melodi tiap setengah ketukan

    for bar in range(BARS):
        b0 = bar * 4 * beat
        for beat_i in range(4):
            at = b0 + beat_i * beat
            tr.put(k * 0.95, at)                              # kick tiap ketukan (lari)
            if beat_i in (1, 3):
                tr.put(s, at)
            tr.put(h, at)
            tr.put(ho * 0.8 if beat_i % 2 == 1 else h * 0.7, at + beat / 2)
        root = roots[(bar // 2) % 4]
        for q in range(8):                                    # bas delapan-an
            note = root + 12 + (7 if q in (3, 6) else 0)
            tr.put(ra.bass_note(ra.midi(note), beat * 0.42), b0 + q * beat / 2)
        if bar >= 4:                                          # melodi masuk setelah empat bar pembuka
            for q in range(8):
                note = 69 + penta[arp[q] + (2 if (bar // 4) % 2 else 0)] - (12 if bar % 8 >= 4 else 0)
                tr.put(lead_note(ra.midi(note), beat * 0.4), b0 + q * beat / 2)
    for bar in range(0, BARS, 8):
        tr.put(ra.crash(), bar * 4 * beat)
    out = ra.lowpass(tr.mix, 9000)
    return normalize(out, 0.7)


# ---------------- SFX ----------------
def jump():
    dur = 0.22
    n = int(dur * SR)
    x = fa.sweep(330, 760, dur, sr=SR) * env_exp(n, 9, attack=0.004, sr=SR)
    return normalize(x, 0.6)


def slide():
    dur = 0.28
    n = int(dur * SR)
    x = ra.lowpass(noise(n), 3200) * env_exp(n, 7, attack=0.01, sr=SR)
    x += fa.sweep(520, 220, dur, sr=SR) * env_exp(n, 9, sr=SR) * 0.25
    return normalize(x, 0.5)


def lane():
    dur = 0.07
    n = int(dur * SR)
    t = t_axis(dur)
    x = np.sin(2 * np.pi * 620 * t) * env_exp(n, 45, attack=0.002, sr=SR) * 0.8
    x += ra.highpass(noise(n), 3000) * env_exp(n, 160, sr=SR) * 0.15
    return normalize(x, 0.35)


def hit():
    dur = 0.32
    n = int(dur * SR)
    body = fa.sweep(180, 50, dur, sr=SR) * env_exp(n, 12, attack=0.002, sr=SR)
    crack = ra.lowpass(noise(n), 2500) * env_exp(n, 40, sr=SR) * 0.4
    return normalize(body + crack, 0.7)


def count():
    dur = 0.12
    n = int(dur * SR)
    t = t_axis(dur)
    x = np.sin(2 * np.pi * 660 * t) * env_exp(n, 26, attack=0.003, sr=SR)
    return normalize(x, 0.5)


def clear():
    dur = 0.6
    out = np.zeros(int(dur * SR))
    for i, f in enumerate((523, 659, 784, 1047)):
        x = tone(f, 0.32, decay=7.5)
        start = int(i * 0.1 * SR)
        out[start:start + len(x)] += x[:len(out) - start]
    return normalize(out, 0.6)


def win():
    dur = 1.2
    out = np.zeros(int(dur * SR))
    for i, f in enumerate((523, 659, 784, 1047, 1319)):
        x = tone(f, 0.4, decay=6.0)
        start = int(i * 0.1 * SR)
        out[start:start + len(x)] += x[:len(out) - start]
    chord = int(0.55 * SR)
    for f in (523, 659, 784, 1047):
        x = tone(f, 0.65, decay=3.5) * 0.5
        out[chord:chord + len(x)] += x[:len(out) - chord]
    return normalize(out, 0.65)


def lose():
    dur = 0.95
    out = np.zeros(int(dur * SR))
    for i, f in enumerate((392, 330, 262)):
        x = tone(f, 0.5, decay=4.5, harmonics=(1.0, 0.4, 0.2))
        start = int(i * 0.2 * SR)
        out[start:start + len(x)] += x[:len(out) - start]
    return normalize(out, 0.6)


def main():
    save('runner_bgm.wav', song(), sr=SR, fade_ms=0)
    save('runner_jump.wav', jump(), sr=SR)
    save('runner_slide.wav', slide(), sr=SR)
    save('runner_lane.wav', lane(), sr=SR)
    save('runner_hit.wav', hit(), sr=SR)
    save('runner_count.wav', count(), sr=SR)
    save('runner_clear.wav', clear(), sr=SR)
    save('runner_win.wav', win(), sr=SR)
    save('runner_lose.wav', lose(), sr=SR)


if __name__ == '__main__':
    main()
