"""Musik latar menu/peta dan mode Ancestor, sintetis tanpa file eksternal, tanpa sampel atau lagu luar.

Pakai:  python tools/audio/generate_menu_audio.py   (butuh numpy), lalu python tools/audio/convert_music.py
Hasil di assets/audio/ (WAV sementara, diubah ke OGG oleh convert_music.py):
  menu_bgm.wav      menu utama dan peta: tenang dan hangat (84 BPM, 16 bar; pad, petikan arpeggio, bas lembut)
  ancestor_bgm.wav  mode Ancestor: gelap dan pelan (96 BPM, 16 bar; dengung rendah, detak jantung, melodi sunyi)
Panjang tiap lagu persis kelipatan bar sehingga pengulangan mulus. Mono 22,05 kHz.
"""
import numpy as np

import generate_fight_audio as fa
import generate_rhythm_audio as ra
from generate_fight_audio import env_exp, normalize, save

SR = 22050
RNG = np.random.default_rng(2026)


def t_axis(dur):
    return np.arange(int(dur * SR)) / SR


def pad_chord(notes, dur, level=0.18):
    """Akor panjang: sinus bertumpuk dengan naik dan turun pelan agar tepi bar tidak berbunyi 'klik'."""
    t = t_axis(dur)
    x = np.zeros(len(t))
    for i, n in enumerate(notes):
        f = ra.midi(n)
        detune = 1 + (i - 1) * 0.0018
        x += np.sin(2 * np.pi * f * detune * t) + 0.3 * np.sin(2 * np.pi * 2 * f * t)
    swell = np.clip(t / (dur * 0.35), 0, 1) * np.clip((dur - t) / (dur * 0.35), 0, 1)
    return x / len(notes) * swell * level


def pluck(freq, dur=0.5, decay=7.0):
    n = int(dur * SR)
    t = t_axis(dur)
    x = np.sin(2 * np.pi * freq * t) + 0.35 * np.sin(2 * np.pi * 2 * freq * t) + 0.12 * np.sin(2 * np.pi * 3 * freq * t)
    return x * env_exp(n, decay, attack=0.003, sr=SR) * 0.3


def soft_kick():
    n = int(0.25 * SR)
    return fa.sweep(110, 42, 0.25, sr=SR) * env_exp(n, 14, sr=SR) * 0.8


def eerie(freq, dur, level=0.3):
    """Nada melodi sunyi: sinus bervibrato dengan naik pelan."""
    t = t_axis(dur)
    vib = 1 + 0.006 * np.sin(2 * np.pi * 5.0 * t) * np.clip(t / 0.4, 0, 1)
    x = np.sin(2 * np.pi * freq * vib * t) + 0.25 * np.sin(2 * np.pi * 2 * freq * vib * t)
    env = np.clip(t / (dur * 0.3), 0, 1) * np.clip((dur - t) / (dur * 0.5), 0, 1)
    return x * env * level


def menu_song(bpm=84, bars=16):
    beat = 60.0 / bpm
    tr = ra.Track(bars * 4 * beat)
    h = ra.hat() * 0.45
    # C - Am - F - G (tiap dua bar), akor tengah dan akar bas
    chords = [[60, 64, 67], [57, 60, 64], [53, 57, 60], [55, 59, 62]]
    roots = [36, 33, 29, 31]
    arp = [0, 1, 2, 1, 2, 1, 0, 1]
    for bar in range(bars):
        b0 = bar * 4 * beat
        ci = (bar // 2) % 4
        tr.put(pad_chord(chords[ci], 4 * beat), b0)
        tr.put(ra.bass_note(ra.midi(roots[ci]), beat * 1.8) * 0.9, b0)
        tr.put(ra.bass_note(ra.midi(roots[ci]), beat * 1.6) * 0.7, b0 + 2 * beat)
        for q in range(8):
            note = chords[ci][arp[q]] + 12 + (12 if bar >= 8 and q % 4 == 3 else 0)
            tr.put(pluck(ra.midi(note), beat * 0.9) * (0.5 if q % 2 else 0.8), b0 + q * beat / 2)
        if bar >= 4:
            for beat_i in range(4):
                tr.put(h, b0 + beat_i * beat + beat / 2)
    out = ra.lowpass(tr.mix, 7000)
    return normalize(out, 0.65)


def ancestor_song(bpm=96, bars=16):
    beat = 60.0 / bpm
    tr = ra.Track(bars * 4 * beat)
    # Dm - Bb - Gm - A (tiap dua bar): suram, berakhir menggantung di dominan
    roots = [38, 34, 31, 33]
    chords = [[50, 53, 57], [46, 50, 53], [43, 46, 50], [45, 49, 52]]
    melody = [74, 72, 70, 69, 67, 69, 70, 72]   # D minor alami, dibunyikan jarang
    for bar in range(bars):
        b0 = bar * 4 * beat
        ci = (bar // 2) % 4
        tr.put(pad_chord(chords[ci], 4 * beat, level=0.2), b0)
        tr.put(ra.bass_note(ra.midi(roots[ci]), beat * 3.6) * 1.0, b0)   # dengung rendah
        tr.put(soft_kick(), b0)                                          # detak jantung: ketukan 1 dan 2,5
        tr.put(soft_kick() * 0.7, b0 + 1.5 * beat)
        if bar % 2 == 1:
            tr.put(ra.snare() * 0.35, b0 + 3 * beat)
        if bar >= 4 and bar % 2 == 0:
            tr.put(eerie(ra.midi(melody[(bar // 2) % len(melody)]), beat * 3.5), b0 + beat * 0.5)
    out = ra.lowpass(tr.mix, 6000)
    return normalize(out, 0.65)


def main():
    save('menu_bgm.wav', menu_song(), sr=SR, fade_ms=0)
    save('ancestor_bgm.wav', ancestor_song(), sr=SR, fade_ms=0)


if __name__ == '__main__':
    main()
