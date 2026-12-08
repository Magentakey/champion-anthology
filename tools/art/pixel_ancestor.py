"""Aset Ancestor (mode tanpa batas): juara-juara terdahulu, jubah hitam menutupi seluruh tubuh, satu desain untuk semua game.

    python tools/art/pixel_ancestor.py [folder_keluaran]
Keluaran bawaan assets/images/ancestor/:
  boss_idle|shock|laugh|defeat.png  512x512, menggantikan boss tiap level (AssetLoader menukarnya saat AncestorMode aktif)
  ancestor_sheet.png                lembar sprite petarung Level Fight (urutan bingkai sama dengan rock_sheet.png)
  portrait_ancestor.png             potret HUD 256x256 untuk Level Fight
"""
import math
import sys
from pathlib import Path

from PIL import Image

import pixel_fighters as pf
import pixel_kit as k
import pixel_scenes as ps
from pixel_ending import BLACK, CLOAK, CLOAK_D, CLOAK_L, ancestor
from pixel_scenes import C

ROOT = Path(__file__).resolve().parents[2]
GLINT = C(255, 232, 150)
CLOAK_P = k.pal((26, 22, 38))

ANCESTOR = dict(
    spec=pf.ROCK['spec'], torso=CLOAK_P, stripe=None, shorts=CLOAK_P, shoe=CLOAK_P,
    skin=k.pal((34, 28, 52)), sleeve=None, limb=5.0, torso_w=15.0, fist=k.pal((34, 28, 52)), pants=CLOAK_P,
    faces={'idle': 'angry', 'block': 'angry', 'attack': 'angry_shout', 'taunt': 'angry_shout',
           'hurt': 'shock', 'ko': 'defeat', 'win': 'laugh'},
    belt=None,
)


def ancestor_head(face):
    """Kepala Ancestor: tudung hitam, wajah hanya kegelapan, dua kilau mata. Koordinat relatif pusat kepala."""
    pts = {}

    def put(x, y, col):
        pts[(x, y)] = col

    def ell(cx, cy, rx, ry, col):
        for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
            for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
                if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1.0:
                    put(x, y, col)

    ell(0, 0, 11, 11, k.OUT)
    ell(0, 0, 10, 10, CLOAK_D)
    ell(0, 0, 8.6, 9, CLOAK)
    for x in range(-7, -2):
        put(x, -7, CLOAK_L)
    ell(2, 1.5, 6.6, 7.6, BLACK)
    if face == 'defeat':
        for x in (0, 1):
            put(x, 0, CLOAK_L)
        for x in (5, 6):
            put(x, 0, CLOAK_L)
    elif face in ('shock', 'angry_shout'):
        for ex in (-1, 5):
            for y in (-2, -1, 0):
                for x in (ex, ex + 1):
                    put(x, y, GLINT)
    elif face == 'laugh':
        for ex in (-1, 5):
            for x in (ex, ex + 1, ex + 2):
                put(x, -1, GLINT)
            put(ex, 0, GLINT)
            put(ex + 2, 0, GLINT)
    else:
        for ex in (-1, 5):
            put(ex, -1, GLINT)
            put(ex + 1, -1, GLINT)
    return [(x, y, col) for (x, y), col in pts.items()]


def _head_pixels(ch, face_state, direction):
    out = ancestor_head(ch['faces'][face_state])
    ang = math.degrees(math.atan2(direction[0], -direction[1]))
    if abs(ang) > 45:
        quarter = 1 if ang > 0 else -1
        out = [((-dy, dx, col) if quarter > 0 else (dy, -dx, col)) for dx, dy, col in out]
    return out


def boss(expression):
    sc = ps.Scene(64, 64)
    cx, base = 32, 58
    if expression == 'idle':
        ancestor(sc, cx, base)
    elif expression == 'shock':
        ancestor(sc, cx, base)
        for dx in (-3, 2):
            sc.rect(cx + dx, base - 36, cx + dx + 2, base - 32, GLINT)
        ps.star4(sc, cx + 20, base - 40, C(255, 248, 190))
        ps.star4(sc, cx - 20, base - 36, C(255, 248, 190))
    elif expression == 'laugh':
        ancestor(sc, cx, base - 1)
        for dx in (-4, 2):
            sc.rect(cx + dx, base - 34, cx + dx + 3, base - 33, GLINT)
            sc.set(cx + dx, base - 33, GLINT)
            sc.set(cx + dx + 2, base - 33, GLINT)
    else:
        ancestor(sc, cx, base + 1, s=0.95, glint=False)
        ps.star4(sc, cx - 18, base - 46, C(255, 244, 214))
        ps.star4(sc, cx + 17, base - 42, C(255, 244, 214))
    return sc.image(8)


def main():
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / 'assets' / 'images' / 'ancestor'
    out.mkdir(parents=True, exist_ok=True)
    for e in ('idle', 'shock', 'laugh', 'defeat'):
        boss(e).save(out / f'boss_{e}.png', optimize=True)
    pf.head_pixels = _head_pixels
    order, poses = pf.load_poses()
    pf.sheet(order, poses, ANCESTOR).save(out / 'ancestor_sheet.png', optimize=True)
    pts = [p for p in ancestor_head('angry')]
    xs, ys = [p[0] for p in pts], [p[1] for p in pts]
    cx, cy = (min(xs) + max(xs) + 1) // 2, (min(ys) + max(ys) + 1) // 2
    sc = 256 // 24
    im = Image.new('RGBA', (256, 256), (0, 0, 0, 0))
    for x, y, col in pts:
        im.paste(Image.new('RGBA', (sc, sc), col), (round(128 + (x - cx) * sc), round(128 + (y - cy) * sc)))
    im.save(out / 'portrait_ancestor.png', optimize=True)
    print('aset Ancestor ditulis ke', out, '| bingkai:', len(order))


if __name__ == '__main__':
    main()
