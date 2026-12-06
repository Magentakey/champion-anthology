"""Aset Level 9 (Dash the Sprinter) bergaya piksel: stadion senja, ubin lintasan, pelari tampak atas, rintangan, finis.

    python tools/art/pixel_runner.py [folder_keluaran]
Menulis ke assets/images/runner/:
  stage.png (720x1278 = kisi 240x426 x3, latar boss dan tepi lintasan),
  track_tile.png (60x60 = kisi 20x20 x3, ubin aspal yang digulirkan),
  player_run.png (240x60 = empat bingkai 20x20 x3 berdampingan), player_jump.png, player_slide.png, player_hit.png (60x60),
  obstacle_fence.png dan obstacle_bar.png (60x36 = kisi 20x12 x3), obstacle_crate.png (60x60),
  finish.png (720x36 = kisi 240x12 x3), heart_on.png dan heart_off.png (24x24, sama dengan Level 8).
Bos Dash (4 ekspresi) dibuat oleh pixel_bosses.py. Tanpa aset luar: semuanya digambar dari kode.
"""
import random
import sys
from pathlib import Path

import pixel_memory as pm
import pixel_scenes as ps

C = ps.C
OUT = ps.OUT
ROOT = ps.ROOT
SCALE = 3
W, H = 240, 426

CREAM = C(255, 244, 214)
GOLD = C(255, 200, 40)
SKIN = C(250, 205, 160)
SKIN_D = C(226, 168, 120)
HAIR = C(236, 124, 40)
HAIR_D = C(190, 90, 24)
JACKET = C(40, 170, 170)
JACKET_D = C(24, 120, 130)
SHORTS = C(30, 50, 110)
SHOE = C(240, 90, 40)
WHITE = C(250, 250, 255)
WOOD = C(176, 120, 64)
WOOD_D = C(120, 76, 40)
WOOD_L = C(214, 160, 96)
RED = C(224, 56, 64)
YELLOW = C(255, 208, 48)
BLACK = C(40, 36, 52)


def outlined(sc):
    """Menambahkan garis tepi gelap satu piksel di sekeliling bentuk yang sudah digambar."""
    filled = {(x, y) for y in range(sc.H) for x in range(sc.W) if sc.g[y][x]}
    for (x, y) in filled:
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if (x + dx, y + dy) not in filled:
                sc.set(x + dx, y + dy, OUT)
    return sc


# ---------------- pelari (tampak atas, kepala di atas, lari ke atas layar) ----------------
def runner(phase, pose='run'):
    """Bingkai 20x20. phase 0..3 = siklus lari; pose: run, jump, slide, hit."""
    sc = ps.Scene(20, 20)
    swing = [-2, 0, 2, 0][phase % 4]

    if pose == 'slide':
        # berbaring memanjang: kaki di bawah, kepala di atas, lengan di sisi badan
        sc.ell(10, 11, 3.6, 7.2, JACKET)
        sc.rect(7, 8, 8, 14, JACKET_D)
        sc.rect(8, 15, 12, 18, SHORTS)
        sc.rect(8, 17, 10, 19, SHOE)
        sc.rect(10, 17, 12, 19, SHOE)
        sc.rect(5, 8, 7, 15, SKIN)
        sc.rect(13, 8, 15, 15, SKIN)
        sc.ell(10, 5, 3.6, 3.4, HAIR)
        sc.rect(7, 4, 14, 6, WHITE)
        return outlined(sc)

    if pose == 'jump':
        # lengan terangkat ke samping, kaki rapat
        sc.rect(6, 12, 9, 17, SKIN)
        sc.rect(11, 12, 14, 17, SKIN)
        sc.rect(6, 15, 9, 18, SHORTS)
        sc.rect(11, 15, 14, 18, SHORTS)
        sc.rect(6, 17, 10, 19, SHOE)
        sc.rect(10, 17, 14, 19, SHOE)
        sc.ell(10, 11, 4.6, 3.2, JACKET)
        sc.rect(2, 7, 5, 11, SKIN)
        sc.rect(15, 7, 18, 11, SKIN)
        sc.rect(4, 9, 7, 12, JACKET)
        sc.rect(13, 9, 16, 12, JACKET)
        sc.ell(10, 7, 3.4, 3.2, HAIR)
        sc.rect(7, 6, 14, 8, WHITE)
        sc.set(14, 8, WHITE)
        sc.set(15, 9, WHITE)
        return outlined(sc)

    # kaki bergantian (swing): kiri maju saat kanan mundur
    sc.rect(7, 13 + swing // 2, 10, 17 + swing // 2, SKIN)
    sc.rect(10, 13 - swing // 2, 13, 17 - swing // 2, SKIN)
    sc.rect(7, 13 + swing // 2, 10, 15 + swing // 2, SHORTS)
    sc.rect(10, 13 - swing // 2, 13, 15 - swing // 2, SHORTS)
    sc.rect(6, 17 + swing // 2, 10, 19 + swing // 2, SHOE)
    sc.rect(10, 17 - swing // 2, 14, 19 - swing // 2, SHOE)
    # badan dan lengan yang mengayun berlawanan dengan kaki
    sc.ell(10, 11, 4.4, 3.4, JACKET)
    sc.rect(6, 9, 14, 10, JACKET_D)
    sc.rect(4, 9 - swing // 2, 6, 14 - swing // 2, SKIN)
    sc.rect(14, 9 + swing // 2, 16, 14 + swing // 2, SKIN)
    sc.rect(5, 9 - swing // 2, 7, 11 - swing // 2, JACKET)
    sc.rect(13, 9 + swing // 2, 15, 11 + swing // 2, JACKET)
    # kepala berambut jingga dengan ikat kepala putih
    sc.ell(10, 7, 3.4, 3.2, HAIR)
    sc.rect(7, 6, 14, 8, WHITE)
    sc.set(14, 8 + (phase % 2), WHITE)
    sc.set(15, 9 + (phase % 2), WHITE)
    sc.rect(8, 4, 12, 5, HAIR_D)
    if pose == 'hit':
        # tersandung: bintang kecil di sekitar kepala
        for (x, y) in ((3, 3), (16, 3), (10, 1)):
            sc.set(x, y, YELLOW)
            sc.set(x - 1, y, YELLOW)
            sc.set(x + 1, y, YELLOW)
            sc.set(x, y - 1, YELLOW)
            sc.set(x, y + 1, YELLOW)
    return outlined(sc)


def player_run_strip():
    sc = ps.Scene(80, 20)
    for i in range(4):
        sc.paste(runner(i), i * 20, 0)
    return sc


# ---------------- rintangan ----------------
def fence():
    """Pagar rendah 20x12: papan merah-putih di atas dua tiang kayu (bisa dilompati)."""
    sc = ps.Scene(20, 12)
    sc.rect(2, 3, 5, 11, WOOD)
    sc.rect(15, 3, 18, 11, WOOD)
    sc.rect(2, 3, 3, 11, WOOD_L)
    sc.rect(15, 3, 16, 11, WOOD_L)
    sc.rect(1, 3, 19, 8, WHITE)
    for x in range(1, 19, 4):
        sc.rect(x, 3, x + 2, 8, RED)
    sc.rect(1, 7, 19, 8, C(190, 190, 205))
    sc.rect(2, 10, 18, 11, C(40, 32, 60))
    return outlined(sc)


def crate():
    """Peti kayu 20x20 dengan palang silang (tidak bisa dilompati)."""
    sc = ps.Scene(20, 20)
    sc.rect(1, 1, 19, 19, WOOD)
    sc.rect(1, 1, 19, 3, WOOD_L)
    sc.rect(1, 17, 19, 19, WOOD_D)
    sc.rect(1, 1, 3, 19, WOOD_L)
    sc.rect(17, 1, 19, 19, WOOD_D)
    for i in range(4, 16):
        sc.set(i, i, WOOD_D)
        sc.set(i + 1, i, WOOD_D)
        sc.set(20 - i - 1, i, WOOD_D)
        sc.set(20 - i, i, WOOD_D)
    sc.rect(5, 1, 6, 4, WOOD_D)
    sc.rect(14, 1, 15, 4, WOOD_D)
    return outlined(sc)


def bar():
    """Palang tinggi 20x12: balok kuning-hitam di atas dua tiang dengan bayangan di tanah (harus dirunduki)."""
    sc = ps.Scene(20, 12)
    sc.rect(1, 9, 19, 11, C(30, 24, 48))        # bayangan di tanah, bergeser dari balok
    sc.rect(1, 1, 4, 9, C(150, 150, 170))
    sc.rect(16, 1, 19, 9, C(150, 150, 170))
    sc.rect(1, 1, 2, 9, C(200, 200, 215))
    sc.rect(16, 1, 17, 9, C(200, 200, 215))
    sc.rect(0, 2, 20, 6, YELLOW)
    for x in range(0, 20, 4):
        sc.rect(x, 2, x + 2, 6, BLACK)
    sc.rect(0, 2, 20, 3, C(255, 236, 140))
    return outlined(sc)


def finish():
    """Garis finis 240x12: papan catur krem dan gelap, sel 4x4 piksel."""
    sc = ps.Scene(240, 12)
    for gy in range(3):
        for gx in range(60):
            col = CREAM if (gx + gy) % 2 == 0 else BLACK
            sc.rect(gx * 4, gy * 4, gx * 4 + 4, gy * 4 + 4, col)
    sc.rect(0, 0, 240, 1, OUT)
    sc.rect(0, 11, 240, 12, OUT)
    return sc


def track_tile():
    """Ubin aspal 20x20 dengan bintik acak (seed tetap) yang digulirkan ke bawah."""
    rnd = random.Random(909)
    sc = ps.Scene(20, 20)
    sc.rect(0, 0, 20, 20, C(52, 46, 76))
    for _ in range(46):
        x, y = rnd.randint(0, 19), rnd.randint(0, 19)
        sc.set(x, y, rnd.choice((C(64, 58, 92), C(44, 38, 66), C(74, 68, 102))))
    return sc


# ---------------- latar ----------------
def stage_bg():
    rnd = random.Random(2026)
    sc = ps.Scene(W, H)

    # langit senja
    sc.vgrad(0, 0, W, 112, [C(52, 28, 92), C(120, 52, 120), C(220, 96, 110), C(252, 160, 90), C(255, 206, 120)])
    sc.ell(60, 98, 22, 22, C(255, 236, 160))
    sc.ell(60, 98, 16, 16, C(255, 250, 210))

    # bintang dan awan tipis
    for _ in range(24):
        x, y = rnd.randint(2, W - 3), rnd.randint(2, 40)
        sc.set(x, y, CREAM)
    for (cx, cy, w) in ((150, 30, 36), (196, 58, 28), (30, 52, 24)):
        sc.rect(cx, cy, cx + w, cy + 3, C(230, 130, 130))
        sc.rect(cx + 3, cy - 2, cx + w - 5, cy, C(240, 150, 140))

    # garis langit kota
    x = 0
    while x < W:
        bw = rnd.randint(10, 22)
        bh = rnd.randint(18, 50)
        sc.rect(x, 112 - bh, x + bw, 114, C(40, 22, 70))
        for wy in range(112 - bh + 4, 108, 6):
            for wx in range(x + 2, x + bw - 2, 5):
                if rnd.random() < 0.45:
                    sc.rect(wx, wy, wx + 2, wy + 2, C(255, 214, 110))
        x += bw + rnd.randint(0, 3)

    # tribun belakang
    sc.rect(0, 112, W, 134, C(34, 20, 60))
    for row, y in enumerate(range(114, 132, 4)):
        for xx in range(0, W, 5):
            col = rnd.choice((C(224, 72, 90), C(80, 150, 230), C(255, 200, 48), C(90, 200, 130), C(240, 240, 250)))
            sc.rect(xx + (row % 2) * 2, y, xx + (row % 2) * 2 + 3, y + 3, col)
    sc.rect(0, 132, W, 134, OUT)

    # rumput di kiri dan kanan lintasan (lintasan digambar Flame di atasnya)
    sc.rect(0, 134, W, H, C(52, 132, 78))
    for y in range(134, H, 12):
        sc.rect(0, y, W, y + 6, C(60, 148, 88))
    # pagar tepi dan tonggak
    for x0 in (4, W - 8):
        sc.rect(x0, 134, x0 + 4, H, C(236, 236, 244))
        sc.rect(x0, 134, x0 + 1, H, C(255, 255, 255))
        for y in range(140, H, 24):
            sc.rect(x0 - 1, y, x0 + 5, y + 4, RED)

    # margin bawah
    sc.rect(0, 409, W, H, C(40, 36, 64))
    sc.rect(0, 409, W, 411, OUT)
    return sc


def save(sc, out, name, scale=SCALE, rgb=False):
    im = sc.image(scale)
    if rgb:
        im = im.convert('RGB')
    im.save(out / name, optimize=True)


def main():
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / 'assets/images/runner'
    out.mkdir(parents=True, exist_ok=True)
    save(stage_bg(), out, 'stage.png', rgb=True)
    save(track_tile(), out, 'track_tile.png')
    save(player_run_strip(), out, 'player_run.png')
    save(runner(0, 'jump'), out, 'player_jump.png')
    save(runner(0, 'slide'), out, 'player_slide.png')
    save(runner(1, 'hit'), out, 'player_hit.png')
    save(fence(), out, 'obstacle_fence.png')
    save(crate(), out, 'obstacle_crate.png')
    save(bar(), out, 'obstacle_bar.png')
    save(finish(), out, 'finish.png')
    save(pm.heart(True), out, 'heart_on.png')
    save(pm.heart(False), out, 'heart_off.png')
    print('aset Level 9 ditulis ke', out)


if __name__ == '__main__':
    main()
