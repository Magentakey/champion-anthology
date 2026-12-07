"""Aset Grandmaster untuk mode Remix: di Remix semua lawan tampil sebagai Grandmaster (bertopeng, tanpa nama).

    python tools/art/pixel_remix.py [folder_keluaran]
Keluaran bawaan assets/images/remix/:
  boss_idle|shock|laugh|defeat.png  512x512, menggantikan boss tiap level (game memuatnya lewat AssetLoader)
  master_sheet.png                  lembar sprite petarung (urutan bingkai sama dengan rock_sheet.png)
  portrait_master.png               potret HUD 256x256 untuk Level Fight
"""
import sys
from pathlib import Path

from PIL import Image

import pixel_fighters as pf
import pixel_kit as k
import pixel_scenes as ps
from pixel_ending import BLACK, GOLD, GOLD_D, GOLD_L, MASK, MASK_D, RED, ROBE, ROBE_D, ROBE_L, grandmaster
from pixel_scenes import C

ROOT = Path(__file__).resolve().parents[2]
EYE_GLOW = C(255, 232, 150)

MASTER = dict(
    spec=pf.ROCK['spec'], torso=k.pal((70, 46, 112)), stripe=None, shorts=k.pal((46, 30, 78)), shoe=k.pal((46, 30, 78)),
    skin=k.pal((206, 198, 184)), sleeve=None, limb=5.0, torso_w=15.0, fist=k.GOLD, pants=k.pal((58, 38, 96)),
    faces={'idle': 'angry', 'block': 'angry', 'attack': 'angry_shout', 'taunt': 'angry_shout',
           'hurt': 'shock', 'ko': 'defeat', 'win': 'laugh'},
    belt=k.GOLD,
)


def master_head(face):
    """Kepala Grandmaster (tudung + topeng + mahkota), koordinat relatif pusat kepala, menghadap kanan."""
    pts = {}

    def put(x, y, col):
        pts[(x, y)] = col

    def ell(cx, cy, rx, ry, col):
        for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
            for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
                if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1.0:
                    put(x, y, col)

    ell(0, 0, 11, 11, k.OUT)
    ell(0, 0, 10, 10, ROBE_D)
    ell(0, 0, 8.6, 9, ROBE)
    for x in range(-7, -2):
        put(x, -7, ROBE_L)
    ell(2, 1.5, 6.6, 7.6, MASK)
    for x in range(-4, 9):
        put(x, 7, MASK_D)
    eye_h = 3 if face in ('shock', 'angry_shout') else 2
    for ex in (-1, 5):
        for y in range(-1, -1 + eye_h):
            for x in range(ex, ex + 3):
                put(x, y, BLACK)
        put(ex, -1, RED)
    if face == 'defeat':
        for i, (x, y) in enumerate([(2, -8), (3, -5), (1, -2), (3, 1), (2, 4), (3, 7)]):
            put(x, y, BLACK)
            put(x + 1, y, BLACK)
    if face == 'laugh':
        for x in range(0, 7):
            put(x, 5, BLACK)
    for x in range(1, 4):
        put(x, 3, MASK_D)
    # mahkota di atas kepala
    for x in range(-5, 6):
        put(x, -10, GOLD)
        put(x, -11, GOLD_L) if x % 2 else None
    for x in (-5, -2, 1, 4):
        for y in (-12, -13):
            put(x, y, GOLD)
        put(x, -14, GOLD_L)
    put(0, -10, RED)
    return [(x, y, col) for (x, y), col in pts.items()]


def _head_pixels(ch, face_state, direction):
    import math
    out = master_head(ch['faces'][face_state])
    ang = math.degrees(math.atan2(direction[0], -direction[1]))
    if abs(ang) > 45:
        quarter = 1 if ang > 0 else -1
        out = [((-dy, dx, col) if quarter > 0 else (dy, -dx, col)) for dx, dy, col in out]
    return out


def boss(expression):
    """Boss 512x512 (kanvas 64x64 piksel x8), tiap ekspresi punya pose berbeda."""
    sc = ps.Scene(64, 64)
    cx, base = 32, 58
    if expression == 'idle':
        grandmaster(sc, cx, base, s=1.0, mask='on', arms='cross')
    elif expression == 'shock':
        grandmaster(sc, cx, base, s=1.0, mask='on', arms='cross')
        for dx in (-4, 3):                       # mata melebar
            sc.rect(cx + dx, base - 37, cx + dx + 3, base - 33, BLACK)
            sc.rect(cx + dx + 1, base - 36, cx + dx + 2, base - 34, EYE_GLOW)
        ps.star4(sc, cx + 20, base - 40, C(255, 248, 190))
        ps.star4(sc, cx - 20, base - 36, C(255, 248, 190))
    elif expression == 'laugh':
        grandmaster(sc, cx, base - 1, s=1.0, mask='on', arms='offer', face_right=True)
        sc.rect(cx - 3, base - 29, cx + 4, base - 28, BLACK)   # celah tawa di topeng
    else:  # defeat
        grandmaster(sc, cx, base + 1, s=0.95, mask='cracked', arms='cross')
        ps.star4(sc, cx - 18, base - 46, C(255, 244, 214))
        ps.star4(sc, cx + 17, base - 42, C(255, 244, 214))
    return sc.image(8)


def main():
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / 'assets' / 'images' / 'remix'
    out.mkdir(parents=True, exist_ok=True)
    for e in ('idle', 'shock', 'laugh', 'defeat'):
        boss(e).save(out / f'boss_{e}.png', optimize=True)
    pf.head_pixels = _head_pixels
    order, poses = pf.load_poses()
    pf.sheet(order, poses, MASTER).save(out / 'master_sheet.png', optimize=True)
    # potret HUD: kepala master diperbesar 8x
    pts = master_head('angry')
    pts = [p for p in pts if p[1] > -15]
    xs, ys = [p[0] for p in pts], [p[1] for p in pts]
    cx, cy = (min(xs) + max(xs) + 1) // 2, (min(ys) + max(ys) + 1) // 2
    sc = 256 // 26
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    for x, y, col in pts:
        im.paste(Image.new('RGBA', (sc, sc), col), (round(128 + (x - cx) * sc), round(128 + (y - cy) * sc)))
    im.save(out / 'portrait_master.png', optimize=True)
    print('aset Remix ditulis ke', out, '| bingkai:', len(order))


if __name__ == '__main__':
    main()
