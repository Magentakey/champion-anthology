"""Panel akhir cerita (setelah menamatkan Remix Grandmaster): empat panel, tata letak sama dengan intro.

    python tools/art/pixel_ending.py [folder_keluaran]
Keluaran bawaan: assets/images/story/ending_1..4.png (skala 3x, sama dengan panel intro).
Identitas Grandmaster sengaja tidak diperlihatkan: topengnya retak dan wajahnya tetap tertutup bayangan tudung.
"""
import math
import random
import sys
from pathlib import Path

import pixel_kit as k
import pixel_scenes as ps
from pixel_scenes import C, OUT, Scene, hero, shadow, star4

ROOT = Path(__file__).resolve().parents[2]

ROBE, ROBE_D, ROBE_L = C(70, 46, 112), C(46, 30, 78), C(110, 76, 170)
MASK, MASK_D = C(246, 240, 226), C(206, 198, 184)
GOLD, GOLD_L, GOLD_D = C(255, 200, 40), C(255, 238, 140), C(200, 140, 20)
RED = C(224, 72, 90)
BLACK = C(24, 20, 36)


def crown(sc, cx, y, w=14, h=6):
    """Mahkota emas kecil: alas di y, lima ujung ke atas."""
    sc.rect(cx - w // 2, y, cx + w // 2 + 1, y + 3, GOLD)
    sc.rect(cx - w // 2, y, cx + w // 2 + 1, y + 1, GOLD_L)
    sc.rect(cx - w // 2, y + 2, cx + w // 2 + 1, y + 3, GOLD_D)
    for i, dx in enumerate((-w // 2, -w // 4, 0, w // 4, w // 2)):
        top = y - (h if i % 2 == 0 else h - 2)
        sc.rect(cx + dx - 1, top, cx + dx + 1, y, GOLD)
        sc.set(cx + dx - 1, top, GOLD_L)
    sc.set(cx, y + 1, RED)
    sc.set(cx - w // 4, y + 1, C(80, 160, 255))
    sc.set(cx + w // 4, y + 1, C(80, 160, 255))


def grandmaster(sc, cx, base, s=1.0, mask='on', arms='cross', crown_on=True, face_right=False):
    """Grandmaster bergaya chibi: jubah ungu, tudung, topeng putih bercelah mata, mahkota emas.
    mask: 'on' | 'cracked' | 'off' (wajah tetap gelap di balik tudung)."""
    def r(v):
        return int(round(v * s))
    def box(x0, y0, x1, y1, col):
        sc.rect(cx + r(x0), base + r(y0), cx + r(x1), base + r(y1), col)
    def dot(x, y, col):
        sc.rect(cx + r(x), base + r(y), cx + r(x) + max(1, r(1)), base + r(y) + max(1, r(1)), col)

    shadow(sc, cx, base + 1, r(14), C(0, 0, 0) if False else C(60, 40, 90))
    # jubah (trapesium) dan lipatan
    sc.poly([(cx - r(15), base), (cx - r(10), base - r(26)), (cx + r(10), base - r(26)), (cx + r(15), base)], ROBE)
    box(-15, -3, 15, 0, ROBE_D)
    box(-2, -26, 2, 0, ROBE_L)
    box(-10, -26, 10, -24, ROBE_L)
    # lengan
    if arms == 'cross':
        box(-11, -20, 11, -14, ROBE_D)
        box(-11, -20, 11, -18, ROBE_L)
        for dx in (-9, 8):
            box(dx, -19, dx + 2, -16, MASK_D)
    elif arms == 'offer':  # satu tangan terulur membawa mahkota
        sign = 1 if not face_right else -1
        box(-9 * sign if sign < 0 else 8, -22, (-9 * sign + 1) if sign < 0 else 9, -18, ROBE)
        ax = 10 * sign
        sc.rect(cx + min(ax, ax + 18 * sign), base - r(21), cx + max(ax, ax + 18 * sign), base - r(17), ROBE_D)
        hx = cx + ax + 18 * sign
        sc.rect(hx - 2, base - r(22), hx + 2, base - r(18), MASK_D)
        crown(sc, hx, base - r(24), w=8, h=4)
    # kepala: tudung
    sc.ell(cx, base - r(34), r(12), r(12), ROBE_D)
    sc.ell(cx, base - r(34), r(10), r(11), ROBE)
    sc.rect(cx - r(8), base - r(40), cx - r(3), base - r(38), ROBE_L)
    if mask == 'off':
        sc.ell(cx, base - r(33), r(8), r(9), BLACK)
        for dx in (-4, 3):
            sc.rect(cx + r(dx), base - r(35), cx + r(dx) + 2, base - r(34), C(255, 232, 150))
    else:
        sc.ell(cx, base - r(33), r(8), r(9), MASK)
        sc.rect(cx - r(8), base - r(28), cx + r(8), base - r(26), MASK)
        sc.rect(cx - r(5), base - r(36), cx - r(1), base - r(34), BLACK)
        sc.rect(cx + r(2), base - r(36), cx + r(6), base - r(34), BLACK)
        sc.set(cx - r(4), base - r(36), RED)
        sc.set(cx + r(3), base - r(36), RED)
        sc.rect(cx - 1, base - r(33), cx + 1, base - r(30), MASK_D)
        sc.rect(cx - r(4), base - r(27), cx + r(4), base - r(26), MASK_D)
        if mask == 'cracked':
            pts = [(0, -43), (-1, -40), (1, -37), (-1, -34), (2, -31), (0, -28)]
            for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
                sc.line((cx + r(x0), base + r(y0)), (cx + r(x1), base + r(y1)), BLACK)
            for (x0, y0), (x1, y1) in (((1, -37), (6, -39)), ((-1, -34), (-6, -33)), ((2, -31), (7, -30))):
                sc.line((cx + r(x0), base + r(y0)), (cx + r(x1), base + r(y1)), BLACK)
    if crown_on:
        crown(sc, cx, base - r(43), w=max(8, r(12)), h=max(3, r(5)))


CLOAK, CLOAK_D, CLOAK_L = C(26, 22, 38), C(14, 12, 24), C(52, 46, 74)


def ancestor(sc, cx, base, s=1.0, glint=True):
    """Ancestor: juara-juara terdahulu, jubah hitam menutupi seluruh tubuh, wajah hanya kegelapan dengan dua kilau mata."""
    def r(v):
        return max(1, int(round(v * s)))
    shadow(sc, cx, base + 1, r(12), C(30, 24, 52))
    sc.poly([(cx - r(14), base), (cx - r(9), base - r(26)), (cx + r(9), base - r(26)), (cx + r(14), base)], CLOAK)
    sc.rect(cx - r(14), base - r(2), cx + r(14), base, CLOAK_D)
    sc.rect(cx - r(1), base - r(26), cx + r(1), base - r(2), CLOAK_L)
    sc.rect(cx - r(9), base - r(26), cx + r(9), base - r(25), CLOAK_L)
    sc.ell(cx, base - r(33), r(11), r(11), CLOAK_D)
    sc.ell(cx, base - r(33), r(9), r(10), CLOAK)
    sc.ell(cx, base - r(32), r(6), r(7), CLOAK_D)
    if glint:
        sc.set(cx - r(3), base - r(33), C(255, 232, 150))
        sc.set(cx + r(2), base - r(33), C(255, 232, 150))


def mask_piece(sc, x, y, w=5, h=4, tilt=0):
    for j in range(h):
        for i in range(w):
            if (i + j * tilt) % (w + 2) < w - 1:
                sc.set(x + i, y + j, MASK if (i + j) % 3 else MASK_D)
    sc.rect(x + 1, y + 1, x + 2, y + 2, BLACK)


def panel1(w=216, h=87):
    """Pemain berhadapan dengan Grandmaster di arena saat senja."""
    sc = Scene(w, h)
    sc.vgrad(0, 0, w, 62, [C(44, 28, 96), C(88, 46, 132), C(150, 70, 140), C(222, 104, 124), C(255, 168, 110)])
    rnd = random.Random(31)
    for _ in range(14):
        sc.set(rnd.randint(2, w - 3), rnd.randint(2, 30), C(255, 244, 214))
    sc.ell(108, 62, 34, 34, C(255, 200, 126))
    sc.ell(108, 62, 26, 26, C(255, 226, 150))
    gy = 62
    sc.rect(0, gy, w, h, C(86, 62, 120))
    sc.rect(0, gy, w, gy + 1, OUT)
    for x in range(0, w, 12):
        sc.rect(x, gy + 8, x + 6, gy + 9, C(110, 84, 148))
    shadow(sc, 52, gy + 3, 16, C(54, 38, 84))
    sc.blit(hero('stand_fist'), 54, gy + 2)
    grandmaster(sc, 160, gy + 2, s=0.95, mask='on', arms='cross')
    star4(sc, 20, 18, C(255, 248, 190))
    star4(sc, 192, 26, C(255, 248, 190))
    return sc


def panel2(w=216, h=100):
    """Topeng retak dan jatuh; wajah tetap gelap di bawah tudung."""
    sc = Scene(w, h)
    cx, cy = 108, 52
    cols = (C(40, 28, 78), C(58, 40, 104))
    for y in range(h):
        for x in range(w):
            ang = math.atan2(y - cy, x - cx)
            sc.set(x, y, cols[int((ang + math.pi) / (2 * math.pi) * 20) % 2])
    rnd = random.Random(8)
    for _ in range(12):
        star4(sc, rnd.randint(6, w - 7), rnd.randint(6, 44), C(255, 244, 214))
    sc.rect(0, 84, w, h, C(30, 22, 58))
    sc.rect(0, 84, w, 85, OUT)
    grandmaster(sc, 108, 90, s=1.75, mask='off', arms='cross', crown_on=True)
    for x, y, t in ((70, 36, 1), (60, 52, 2), (150, 40, 1), (160, 58, 2), (84, 74, 1), (138, 78, 2)):
        mask_piece(sc, x, y, 9, 7, t)
    for x, y in ((88, 24), (128, 22), (72, 66), (146, 68)):
        star4(sc, x, y, C(255, 250, 210))
    return sc


def panel3(w=106, h=137):
    """Grandmaster menyerahkan mahkota; pemain menjangkaunya."""
    sc = Scene(w, h)
    sc.vgrad(0, 0, w, 94, [C(196, 176, 232), C(212, 196, 240), C(228, 216, 246), C(240, 232, 250)])
    rnd = random.Random(14)
    for _ in range(14):
        star4(sc, rnd.randint(4, w - 5), rnd.randint(4, 60), C(255, 255, 255))
    gy = 94
    sc.rect(0, gy, w, h, C(160, 150, 190))
    sc.rect(0, gy, w, gy + 1, OUT)
    shadow(sc, 26, gy + 3, 14, C(120, 110, 150))
    sc.blit(hero('reach', legs='stride'), 28, gy + 2, flip=True)
    grandmaster(sc, 80, gy + 2, s=1.0, mask='off', arms='offer', crown_on=True, face_right=True)
    star4(sc, 56, 58, C(255, 250, 210))
    return sc


def panel4(w=106, h=137):
    """Close-up pemain bermahkota dengan sinar matahari."""
    sc = ps.panel4(w, h)
    crown(sc, 59, 38, w=22, h=8)
    star4(sc, 28, 20, C(255, 250, 210))
    star4(sc, 88, 30, C(255, 250, 210))
    return sc


def panel5(w=216, h=100):
    """Pemain di depan barisan Ancestor yang memanjang ke cakrawala tanpa akhir."""
    sc = Scene(w, h)
    sc.vgrad(0, 0, w, 60, [C(20, 14, 44), C(40, 24, 84), C(84, 44, 120), C(150, 70, 132), C(230, 120, 120)])
    rnd = random.Random(5)
    for _ in range(18):
        star4(sc, rnd.randint(4, w - 5), rnd.randint(3, 34), C(255, 244, 214)) if rnd.random() < 0.3 else sc.set(rnd.randint(2, w - 3), rnd.randint(2, 40), C(255, 244, 214))
    hy = 60
    sc.ell(150, hy, 22, 16, C(255, 190, 120))
    sc.rect(0, hy, w, h, C(44, 30, 74))
    sc.rect(0, hy, w, hy + 1, OUT)
    # jalan menyempit ke cakrawala
    sc.poly([(88, hy), (128, hy), (w - 4, h), (30, h)], C(66, 46, 104))
    # barisan Ancestor mengecil menuju cakrawala
    spots = [(120, 96, 1.0), (126, 82, 0.8), (130, 72, 0.62), (133, 66, 0.48), (135, 63, 0.36), (136, 61, 0.28)]
    for x, y, sc_ in spots:
        ancestor(sc, x, y, s=sc_ * 0.9, glint=sc_ > 0.3)
    for x, y, sc_ in [(100, 90, 0.9), (106, 78, 0.72), (111, 69, 0.55), (115, 64, 0.42), (118, 62, 0.32)]:
        ancestor(sc, x, y, s=sc_ * 0.9, glint=sc_ > 0.3)
    shadow(sc, 40, 96, 14, C(54, 38, 84))
    sc.blit(hero('stand_fist'), 42, 94)
    star4(sc, 20, 16, C(255, 248, 190))
    return sc


PANELS = (panel1, panel2, panel3, panel4, panel5)


def main():
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / 'assets' / 'images' / 'story'
    out.mkdir(parents=True, exist_ok=True)
    for i, fn in enumerate(PANELS, 1):
        fn().image(3).convert('RGB').save(out / f'ending_{i}.png')
    print('selesai ->', out)


if __name__ == '__main__':
    main()
