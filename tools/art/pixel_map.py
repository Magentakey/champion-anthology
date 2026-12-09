"""Aset peta pilih lawan bergaya piksel: latar medan, bingkai node, potret kepala boss, dekorasi tiap lawan, kastil.

    python tools/art/pixel_map.py [folder_keluaran]
Menulis ke assets/images/map/:
  bg_0.png, bg_1.png, bg_2.png (720x1080 masing-masing = kisi 240x360 x3; disusun vertikal menjadi peta 240x1080),
  node_frame.png dan node_frame_locked.png (40x40, tengahnya 32x32 transparan untuk potret),
  node_<id>.png (32x32, potret kepala boss) dan node_final.png (Grandmaster bertopeng),
  decor_<id>.png (48x48) dan decor_final.png (64x64 kastil).
Potret diambil dari sprite boss yang sudah ada (assets/images/<id>/boss_idle.png diturunkan 8x tanpa interpolasi),
jadi identik dengan karakter di level; jalankan pixel_bosses.py lebih dulu bila sprite boss berubah.
Latar hanya medan (rumput, pohon, kolam di tepi kiri dan kanan); jalur dan posisi node digambar Flutter dari
MapConfig sehingga koordinat hanya punya satu sumber. Tanpa aset luar: semuanya digambar dari kode.
"""
import random
import sys
from pathlib import Path

import numpy as np
from PIL import Image

import pixel_scenes as ps

C = ps.C
OUT = ps.OUT
ROOT = ps.ROOT
SCALE = 3
W, H = 240, 1080
TILES = 3

GRASS = C(92, 170, 84)
GRASS_D = C(76, 150, 72)
GRASS_L = C(112, 188, 98)
LEAF = C(50, 130, 64)
LEAF_L = C(72, 160, 80)
TRUNK = C(110, 70, 48)
WATER = C(90, 160, 220)
WATER_L = C(150, 205, 245)
WATER_D = C(40, 90, 150)
SHADOW = C(64, 140, 72)
CREAM = C(255, 244, 214)
WHITE = C(250, 250, 255)
RED = C(214, 56, 64)
RED_D = C(150, 34, 50)
WOOD = C(176, 120, 64)
WOOD_D = C(120, 76, 40)
WOOD_L = C(214, 160, 96)
STONE = C(150, 150, 172)
STONE_D = C(100, 100, 124)
STONE_L = C(190, 190, 208)
GOLD = C(255, 208, 48)
PURPLE = C(110, 76, 170)
PURPLE_D = C(70, 46, 112)
PURPLE_L = C(150, 118, 210)
PINK = C(222, 90, 134)
BLUE = C(70, 130, 220)
BLUE_D = C(40, 80, 160)
SAND = C(234, 217, 166)
BLACK = C(40, 36, 52)

IDS = ['fight', 'genius', 'maze', 'cooking', 'archery', 'gambler', 'rhythm', 'memory', 'runner']

PORTRAIT_BG = {
    'fight': C(236, 190, 50),
    'genius': C(70, 140, 220),
    'maze': C(40, 160, 120),
    'cooking': C(200, 140, 40),
    'archery': C(110, 170, 50),
    'gambler': C(210, 90, 130),
    'rhythm': C(60, 170, 200),
    'memory': C(110, 80, 170),
    'runner': C(240, 150, 60),
}


def outlined(sc):
    """Garis tepi gelap satu piksel di sekeliling bentuk yang sudah digambar."""
    filled = {(x, y) for y in range(sc.H) for x in range(sc.W) if sc.g[y][x]}
    for (x, y) in filled:
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if (x + dx, y + dy) not in filled:
                sc.set(x + dx, y + dy, OUT)
    return sc


def ground(sc, cx, cy, rx, ry):
    sc.ell(cx, cy, rx, ry, SHADOW)


# ---------------- latar medan ----------------
def tree(sc, x, y):
    sc.rect(x - 1, y + 5, x + 1, y + 10, TRUNK)
    sc.ell(x, y, 7, 7, LEAF)
    sc.ell(x - 2, y - 2, 4, 4, LEAF_L)
    for (dx, dy) in ((5, 0), (-5, 1), (0, 6)):
        sc.set(x + dx, y + dy, OUT)


def bush(sc, x, y):
    sc.ell(x, y, 5, 3.5, LEAF)
    sc.ell(x - 1, y - 1, 3, 2, LEAF_L)


def pond(sc, x, y):
    sc.ell(x, y, 15, 10, WATER_D)
    sc.ell(x, y, 14, 9, WATER)
    sc.rect(x - 8, y - 3, x - 2, y - 2, WATER_L)
    sc.rect(x + 2, y + 2, x + 8, y + 3, WATER_L)


def terrain():
    rnd = random.Random(2026)
    sc = ps.Scene(W, H)
    sc.rect(0, 0, W, H, GRASS)
    for _ in range(900):
        x, y = rnd.randrange(W - 3), rnd.randrange(H)
        sc.rect(x, y, x + 3, y + 1, GRASS_D)
    for _ in range(500):
        x, y = rnd.randrange(W - 2), rnd.randrange(H)
        sc.rect(x, y, x + 2, y + 1, GRASS_L)
    for _ in range(90):
        x, y = rnd.randrange(W), rnd.randrange(H)
        sc.set(x, y, rnd.choice((CREAM, GOLD, C(240, 110, 150))))
    # tepi kiri (x 4..40) dan kanan (x 200..236) tidak dipakai node maupun dekorasi
    left = (22, 20)
    for i, y in enumerate(range(24, H - 40, 56)):
        side = i % 2
        jitter = rnd.randrange(-6, 7)
        x = (left[0] if side == 0 else W - left[0]) + jitter
        tree(sc, x, y + rnd.randrange(-6, 7))
    for y in (150, 640):
        pond(sc, 24, y)
    for y in (420, 910):
        pond(sc, W - 24, y)
    for _ in range(14):
        side = rnd.randrange(2)
        x = rnd.randrange(8, 36) if side == 0 else rnd.randrange(W - 36, W - 8)
        bush(sc, x, rnd.randrange(20, H - 20))
    return sc


def background(out):
    full = terrain().image(1).convert('RGB').resize((W * SCALE, H * SCALE), Image.NEAREST)
    th = H * SCALE // TILES
    for i in range(TILES):
        full.crop((0, i * th, W * SCALE, (i + 1) * th)).save(out / f'bg_{i}.png', optimize=True)
    # tepi tiap bagian harus menyambung: bagian atas bg_n+1 = lanjutan bawah bg_n (diperiksa dari satu gambar utuh)
    return full


# ---------------- bingkai node ----------------
def frame(locked=False):
    sc = ps.Scene(40, 40)
    if locked:
        layers = [OUT, C(150, 148, 160), OUT, C(90, 88, 104)]
    else:
        layers = [OUT, CREAM, OUT, C(190, 180, 220)]
    for i, col in enumerate(layers):
        sc.rect(i, i, 40 - i, 40 - i, col)
    sc.rect(4, 4, 36, 36, None)
    for (x, y) in ((0, 0), (39, 0), (0, 39), (39, 39)):
        sc.set(x, y, None)
    return sc


# ---------------- potret ----------------
# Slot peta yang gambar bosnya ada di folder lain (id 'fight' dipertahankan; bosnya kini Tika di folder 'reflex').
SPRITE_FOLDER = {'fight': 'reflex'}


def native_sprite(boss_id):
    folder = SPRITE_FOLDER.get(boss_id, boss_id)
    a = np.array(Image.open(ROOT / f'assets/images/{folder}/boss_idle.png').convert('RGBA'))
    return a[8::8, 4::8]


# Geser vertikal jendela potret (relatif terhadap puncak sprite): topi tinggi memakan ruang sehingga wajah perlu
# jendela yang lebih rendah. Nilai default -3 (sedikit ruang di atas kepala).
PORTRAIT_DY = {'cooking': 5, 'archery': 4, 'gambler': 5, 'memory': 5, 'rhythm': 1, 'runner': 1}


def portrait(boss_id):
    sm = native_sprite(boss_id)
    alpha = sm[..., 3] > 0
    ys, xs = np.where(alpha)
    top = int(ys.min())
    head = alpha[top:top + 24]
    hx = np.where(head.any(axis=0))[0]
    cx = int((hx.min() + hx.max()) // 2)
    sc = ps.Scene(32, 32)
    sc.rect(0, 0, 32, 32, PORTRAIT_BG[boss_id])
    # bayangan lembut di bawah agar kepala terbaca
    sc.rect(0, 28, 32, 32, tuple(max(0, v - 30) for v in PORTRAIT_BG[boss_id][:3]) + (255,))
    x0, y0 = cx - 16, top + PORTRAIT_DY.get(boss_id, -3)
    for y in range(32):
        for x in range(32):
            sx, sy = x0 + x, y0 + y
            if 0 <= sx < sm.shape[1] and 0 <= sy < sm.shape[0] and sm[sy, sx, 3] > 0:
                sc.set(x, y, tuple(int(v) for v in sm[sy, sx]))
    return sc


def final_portrait():
    """Grandmaster: sosok berjubah ungu tua dengan topeng putih bercelah mata dan mahkota emas."""
    sc = ps.Scene(32, 32)
    sc.rect(0, 0, 32, 32, C(40, 32, 70))
    for y in range(0, 32, 4):  # sorot samar di belakang kepala
        sc.rect(0, y, 32, y + 2, C(48, 38, 82))
    robe, robe_d, robe_l = C(70, 46, 112), C(46, 30, 78), C(110, 76, 170)
    sc.poly([(2, 32), (6, 22), (11, 19), (21, 19), (26, 22), (30, 32)], robe)  # bahu dan jubah
    sc.rect(2, 28, 30, 32, robe_d)
    sc.rect(14, 24, 18, 32, robe_l)  # lipatan tengah
    sc.ell(16, 13, 9, 10, robe_d)  # tudung
    sc.ell(16, 14, 7, 8, C(246, 240, 226))  # topeng
    sc.rect(9, 18, 23, 22, C(246, 240, 226))
    sc.rect(10, 12, 14, 14, BLACK)  # celah mata
    sc.rect(18, 12, 22, 14, BLACK)
    sc.set(11, 12, C(255, 80, 96))
    sc.set(19, 12, C(255, 80, 96))
    sc.rect(15, 15, 17, 18, C(206, 198, 184))  # batas hidung
    sc.rect(12, 19, 20, 20, C(206, 198, 184))  # garis mulut
    sc.rect(9, 7, 23, 9, GOLD)  # mahkota
    for x in (9, 13, 17, 21):
        sc.rect(x, 4, x + 3, 7, GOLD)
    sc.set(15, 8, RED)
    sc.set(10, 8, RED)
    sc.set(21, 8, RED)
    return sc


# ---------------- dekorasi ----------------
def decor_fight():
    """Mesin arkade Tapper (Level 1): badan biru, layar dengan target, tombol merah besar."""
    sc = ps.Scene(48, 48)
    ground(sc, 24, 43, 17, 4)
    sc.rect(14, 8, 34, 43, BLUE)
    sc.rect(14, 8, 17, 43, C(80, 140, 230))
    sc.rect(31, 8, 34, 43, BLUE_D)
    sc.rect(12, 6, 36, 10, GOLD)               # papan judul
    sc.rect(12, 6, 36, 7, C(255, 230, 120))
    sc.rect(18, 13, 30, 26, BLACK)             # layar
    sc.rect(19, 14, 29, 25, C(30, 60, 90))
    sc.ell(24, 19, 4, 4, RED)                  # target di layar
    sc.ell(24, 19, 2, 2, CREAM)
    sc.set(24, 19, RED)
    sc.rect(14, 28, 34, 33, BLUE_D)            # panel kontrol
    sc.ell(24, 31, 3, 2, RED)                  # tombol besar
    sc.rect(22, 30, 23, 30, C(255, 150, 150))
    sc.rect(18, 36, 30, 43, C(40, 70, 130))
    return outlined(sc)


def decor_genius():
    sc = ps.Scene(48, 48)
    ground(sc, 24, 43, 16, 4)
    sc.rect(15, 16, 33, 43, STONE)
    sc.rect(15, 16, 18, 43, STONE_L)
    sc.rect(30, 16, 33, 43, STONE_D)
    for y in (22, 30, 38):
        sc.rect(15, y, 33, y + 1, STONE_D)
    sc.rect(21, 24, 27, 32, BLUE_D)
    sc.rect(22, 25, 26, 31, C(150, 210, 250))
    sc.rect(20, 36, 28, 43, C(70, 46, 40))
    sc.poly([(11, 17), (37, 17), (24, 4)], BLUE)
    sc.poly([(13, 17), (24, 6), (24, 17)], C(110, 170, 240))
    sc.ell(24, 11, 3, 3, GOLD)
    return outlined(sc)


def decor_maze():
    sc = ps.Scene(48, 48)
    ground(sc, 24, 42, 21, 4)
    sc.rect(5, 8, 43, 42, C(34, 100, 52))
    sc.rect(5, 8, 43, 11, C(60, 150, 76))
    sc.rect(8, 12, 40, 39, SAND)
    walls = [(8, 20, 28, 22), (20, 28, 40, 30), (8, 12, 10, 28), (30, 12, 32, 22), (14, 30, 16, 39), (24, 12, 26, 20),
             (24, 33, 40, 35)]
    for (x0, y0, x1, y1) in walls:
        sc.rect(x0, y0, x1, y1, C(44, 120, 60))
    sc.rect(36, 36, 40, 39, GOLD)
    sc.rect(5, 24, 8, 27, SAND)
    return outlined(sc)


def decor_cooking():
    sc = ps.Scene(48, 48)
    ground(sc, 24, 43, 20, 4)
    sc.rect(7, 28, 41, 43, WOOD)
    sc.rect(7, 28, 41, 31, WOOD_L)
    sc.rect(7, 40, 41, 43, WOOD_D)
    sc.rect(10, 18, 12, 30, WOOD_D)
    sc.rect(36, 18, 38, 30, WOOD_D)
    for i in range(8):
        sc.rect(5 + i * 5, 16, 10 + i * 5, 25, RED if i % 2 == 0 else WHITE)
    sc.rect(5, 24, 45, 26, RED_D)
    sc.rect(15, 33, 33, 38, CREAM)
    sc.ell(20, 33, 3, 2, C(240, 90, 60))
    sc.ell(28, 33, 3, 2, GOLD)
    # topi koki di atas kedai
    sc.rect(19, 8, 29, 15, WHITE)
    sc.ell(19, 8, 4, 4, WHITE)
    sc.ell(24, 6, 5, 4, WHITE)
    sc.ell(29, 8, 4, 4, WHITE)
    sc.rect(19, 13, 29, 15, C(200, 200, 215))
    return outlined(sc)


def decor_archery():
    sc = ps.Scene(48, 48)
    ground(sc, 24, 44, 16, 3)
    sc.line((15, 32), (11, 44), WOOD_D, 2)
    sc.line((33, 32), (37, 44), WOOD_D, 2)
    sc.line((24, 32), (24, 44), WOOD, 2)
    sc.ell(24, 20, 15, 15, WHITE)
    sc.ell(24, 20, 12, 12, BLACK)
    sc.ell(24, 20, 10, 10, BLUE)
    sc.ell(24, 20, 8, 8, RED)
    sc.ell(24, 20, 5, 5, WHITE)
    sc.ell(24, 20, 3, 3, GOLD)
    sc.line((24, 20), (36, 8), WOOD_L, 1)
    sc.poly([(34, 6), (40, 6), (38, 12)], RED)
    return outlined(sc)


def decor_gambler():
    sc = ps.Scene(48, 48)
    ground(sc, 24, 43, 21, 4)
    sc.rect(8, 28, 40, 43, C(240, 230, 240))
    sc.rect(8, 28, 40, 30, C(200, 190, 210))
    for i in range(8):
        x0 = 4 + i * 5
        sc.poly([(24, 6), (x0, 28), (x0 + 5, 28)], PINK if i % 2 == 0 else WHITE)
    sc.rect(4, 27, 44, 30, C(170, 50, 100))
    sc.rect(20, 32, 28, 43, C(70, 30, 70))
    sc.rect(23, 1, 25, 8, WOOD_D)
    sc.poly([(25, 1), (33, 3), (25, 6)], GOLD)
    return outlined(sc)


def decor_rhythm():
    sc = ps.Scene(48, 48)
    ground(sc, 24, 43, 21, 4)
    sc.rect(4, 34, 44, 43, C(110, 70, 130))
    sc.rect(4, 34, 44, 36, C(160, 120, 190))
    sc.rect(10, 12, 38, 34, C(60, 40, 96))
    sc.rect(10, 12, 38, 14, C(110, 80, 160))
    for (x, col) in ((14, C(80, 220, 240)), (24, C(255, 120, 200)), (33, GOLD)):
        sc.rect(x, 14, x + 2, 24, col)
        sc.ell(x + 1, 25, 2, 2, col)
    for x in (3, 37):
        sc.rect(x, 18, x + 8, 36, BLACK)
        sc.ell(x + 4, 24, 3, 3, C(90, 90, 110))
        sc.ell(x + 4, 31, 2, 2, C(90, 90, 110))
    sc.ell(24, 33, 5, 3, RED)
    return outlined(sc)


def decor_memory():
    sc = ps.Scene(48, 48)
    ground(sc, 24, 43, 20, 4)
    sc.rect(8, 18, 40, 43, PURPLE)
    sc.rect(8, 18, 12, 43, PURPLE_L)
    sc.rect(36, 18, 40, 43, PURPLE_D)
    sc.poly([(5, 19), (43, 19), (24, 8)], PURPLE_D)
    sc.poly([(9, 19), (24, 10), (24, 19)], PURPLE_L)
    sc.rect(20, 29, 28, 43, C(60, 36, 90))
    sc.ell(24, 29, 4, 4, C(60, 36, 90))
    for x in (13, 31):
        sc.rect(x, 24, x + 5, 31, GOLD)
        sc.rect(x + 2, 24, x + 3, 31, PURPLE_D)
    # bulan sabit
    sc.ell(24, 5, 5, 5, GOLD)
    sc.ell(26, 4, 4, 4, None)
    return outlined(sc)


def decor_runner():
    sc = ps.Scene(48, 48)
    ground(sc, 24, 43, 21, 4)
    sc.rect(6, 14, 14, 43, WHITE)
    sc.rect(34, 14, 42, 43, WHITE)
    sc.rect(6, 14, 8, 43, C(210, 214, 230))
    sc.rect(34, 14, 36, 43, C(210, 214, 230))
    sc.rect(4, 8, 44, 17, RED)
    sc.rect(4, 8, 44, 10, C(240, 100, 96))
    for i in range(10):
        sc.rect(6 + i * 4, 17, 10 + i * 4, 20, BLACK if i % 2 == 0 else WHITE)
    for i in range(10):
        sc.rect(14 + i * 2, 39, 16 + i * 2, 41, BLACK if i % 2 == 0 else WHITE)
        sc.rect(14 + i * 2, 41, 16 + i * 2, 43, WHITE if i % 2 == 0 else BLACK)
    sc.rect(12, 11, 36, 14, GOLD)
    return outlined(sc)


def decor_final():
    sc = ps.Scene(64, 64)
    dark, light, mid = C(70, 60, 100), C(110, 98, 150), C(52, 44, 80)
    sc.ell(32, 59, 28, 4, SHADOW)
    sc.rect(20, 22, 44, 60, mid)
    sc.rect(20, 22, 24, 60, light)
    sc.rect(4, 30, 20, 60, dark)
    sc.rect(44, 30, 60, 60, dark)
    sc.rect(4, 30, 7, 60, light)
    sc.rect(44, 30, 47, 60, light)
    for x0 in (4, 12, 20, 28, 36, 44, 52):
        sc.rect(x0, 26 if x0 in (4, 12, 52) or x0 in (44,) else 18, x0 + 4, 30 if x0 in (4, 12, 44, 52) else 22, dark)
    sc.poly([(2, 31), (22, 31), (12, 18)], RED_D)
    sc.poly([(42, 31), (62, 31), (52, 18)], RED_D)
    sc.poly([(18, 23), (46, 23), (32, 6)], PURPLE_D)
    sc.rect(31, 0, 33, 8, WOOD_D)
    sc.poly([(33, 0), (43, 3), (33, 6)], RED)
    sc.rect(26, 42, 38, 60, BLACK)
    sc.ell(32, 42, 6, 6, BLACK)
    for x in (10, 52):
        sc.rect(x, 38, x + 3, 44, GOLD)
    sc.rect(29, 28, 35, 36, GOLD)
    return outlined(sc)


DECOR = {
    'fight': decor_fight,
    'genius': decor_genius,
    'maze': decor_maze,
    'cooking': decor_cooking,
    'archery': decor_archery,
    'gambler': decor_gambler,
    'rhythm': decor_rhythm,
    'memory': decor_memory,
    'runner': decor_runner,
    'final': decor_final,
}


def save(sc, out, name):
    sc.image(1).save(out / name, optimize=True)


def main():
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / 'assets/images/map'
    out.mkdir(parents=True, exist_ok=True)
    background(out)
    save(frame(False), out, 'node_frame.png')
    save(frame(True), out, 'node_frame_locked.png')
    for boss_id in IDS:
        save(portrait(boss_id), out, f'node_{boss_id}.png')
        save(DECOR[boss_id](), out, f'decor_{boss_id}.png')
    save(final_portrait(), out, 'node_final.png')
    save(DECOR['final'](), out, 'decor_final.png')
    print('Aset peta ditulis ke', out)


if __name__ == '__main__':
    main()
