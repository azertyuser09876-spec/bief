#!/usr/bin/env python3
"""Sprite du protagoniste, genere par code : contour + ombrage 3 tons.
Sortie : assets/sprites/player_sheet.png (32x32 par case)."""
import json
import os
from PIL import Image, ImageDraw

OUT = "/home/claude/bief/assets/sprites"
os.makedirs(OUT, exist_ok=True)

OUTLINE = (13, 20, 24, 255)
DARK = (45, 107, 82, 255)
MID = (79, 158, 120, 255)
LIGHT = (110, 190, 145, 255)
BELLY = (201, 223, 168, 255)
EYE = (242, 226, 163, 255)
PUPIL = (13, 20, 24, 255)

SIZE = 32
ANIMS = [
    ("idle", 4, 6, True), ("walk", 6, 10, True), ("run", 6, 14, True),
    ("jump", 3, 8, False), ("crawl", 4, 8, True), ("swim", 4, 10, True),
    ("fear", 2, 4, True), ("carry", 2, 4, True),
]


def creature(bob=0, stretch=0, leg=0, tail=0, crouch=0, swim=False, fear=False, carry=False):
    """Dessine une case 32x32 sur un calque de forme, puis ajoute le contour."""
    lay = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    base_y = 24 + bob + crouch
    bw = 15 + stretch
    bh = 9 - crouch // 2
    bx = 8
    by = base_y - bh

    for i in range(7):  # queue
        ty = by + 3 + int(tail * (i / 6.0))
        th = max(1, 3 - i // 2)
        d.rectangle([bx - 1 - i, ty, bx - i, ty + th], fill=DARK)

    if swim:  # pattes
        d.rectangle([bx + 2, base_y - 2 + leg, bx + 5, base_y + leg], fill=DARK)
        d.rectangle([bx + 9, base_y - 2 - leg, bx + 12, base_y - leg], fill=DARK)
    else:
        d.rectangle([bx + 2, base_y - 2 + leg, bx + 3, base_y + 2 + leg], fill=DARK)
        d.rectangle([bx + 4, base_y + 1 + leg, bx + 5, base_y + 2 + leg], fill=DARK)
        d.rectangle([bx + 10, base_y - 2 - leg, bx + 11, base_y + 2 - leg], fill=DARK)
        d.rectangle([bx + 11, base_y + 1 - leg, bx + 12, base_y + 2 - leg], fill=DARK)

    d.ellipse([bx, by, bx + bw, by + bh], fill=MID)                       # corps
    d.ellipse([bx + 1, by, bx + bw - 3, by + bh // 2], fill=LIGHT)        # dos eclaire
    d.ellipse([bx + 3, by + bh // 2, bx + bw - 3, by + bh], fill=BELLY)   # ventre

    hx, hy = bx + bw - 4, by - 4
    d.ellipse([hx, hy, hx + 8, hy + 8], fill=MID)                         # tete
    d.ellipse([hx + 1, hy, hx + 7, hy + 4], fill=LIGHT)
    d.rectangle([hx + 6, hy + 5, hx + 9, hy + 7], fill=MID)               # museau
    d.point((hx + 9, hy + 6), fill=DARK)
    d.rectangle([hx + 4, hy + 2, hx + 6, hy + 4], fill=EYE)               # oeil
    d.point((hx + 5, hy + 3), fill=PUPIL)

    if fear:
        for i in range(4):
            d.point((bx + 3 + i * 3, by - 1), fill=BELLY)
    if carry:
        d.ellipse([hx + 2, base_y - 2, hx + 8, base_y + 3], fill=(224, 96, 122, 255))

    # contour : tout pixel vide voisin d'un pixel plein
    px = lay.load()
    out = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    op = out.load()
    for y in range(SIZE):
        for x in range(SIZE):
            if px[x, y][3] > 0:
                op[x, y] = px[x, y]
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < SIZE and 0 <= ny < SIZE and px[nx, ny][3] > 0:
                    op[x, y] = OUTLINE
                    break
    return out


def build() -> None:
    cols = 6
    sheet = Image.new("RGBA", (cols * SIZE, len(ANIMS) * SIZE), (0, 0, 0, 0))
    for r, (name, n, _fps, _loop) in enumerate(ANIMS):
        for c in range(n):
            if name == "idle":
                im = creature(bob=(0, -1, 0, 1)[c], tail=1)
            elif name == "walk":
                im = creature(bob=(0, -1, 0, 0, 1, 0)[c], leg=(2, 1, -1, -2, -1, 1)[c], tail=1)
            elif name == "run":
                im = creature(bob=(-1, -2, 0, -1, -2, 0)[c], leg=(3, 1, -2, -3, -1, 2)[c],
                              stretch=(2, 1, 0, 2, 1, 0)[c], tail=2)
            elif name == "jump":
                im = creature(bob=(-2, -4, -1)[c], leg=(-2, 0, 2)[c],
                              stretch=(2, 0, -1)[c], tail=(2, 0, -2)[c])
            elif name == "crawl":
                im = creature(crouch=5, leg=(1, 0, -1, 0)[c], stretch=3)
            elif name == "swim":
                im = creature(bob=(0, -2, 0, 2)[c], leg=(2, 0, -2, 0)[c], stretch=1,
                              tail=(3, 1, -3, -1)[c], swim=True)
            elif name == "fear":
                im = creature(crouch=3, bob=(0, -1)[c], tail=-3, fear=True)
            else:
                im = creature(bob=(0, -1)[c], leg=(1, -1)[c], carry=True)
            sheet.paste(im, (c * SIZE, r * SIZE))
    sheet.save(os.path.join(OUT, "player_sheet.png"))
    meta = {"frame_size": [SIZE, SIZE], "columns": cols,
            "animations": {n: {"row": i, "frames": f, "fps": fps, "loop": lp}
                           for i, (n, f, fps, lp) in enumerate(ANIMS)}}
    with open(os.path.join(OUT, "player_sheet.json"), "w") as f:
        json.dump(meta, f, indent=2)
    sheet.resize((cols * SIZE * 4, len(ANIMS) * SIZE * 4), Image.Resampling.NEAREST).save(
        "/home/claude/apercu_player.png")
    print("sprite OK", sheet.size)


if __name__ == "__main__":
    build()
