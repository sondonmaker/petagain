"""Detect facing direction per run/sniff_walk frame."""
from __future__ import annotations

import json
from pathlib import Path

from PIL import Image

BASE = Path(__file__).resolve().parent.parent / "assets" / "corgi"
layout = json.loads((BASE / "corgi2" / "cell_layout.json").read_text())


def facing(frame: Image.Image) -> str:
    """Rough: compare opaque pixel mass on left vs right third."""
    px = frame.load()
    w, h = frame.size
    left_mass = right_mass = 0
    third = max(w // 3, 1)
    for y in range(h):
        for x in range(third):
            if px[x, y][3] > 20:
                left_mass += 1
        for x in range(w - third, w):
            if px[x, y][3] > 20:
                right_mass += 1
    if left_mass > right_mass * 1.15:
        return "LEFT-heavy (head left?)"
    if right_mass > left_mass * 1.15:
        return "RIGHT-heavy (head right?)"
    return f"balanced L={left_mass} R={right_mass}"


for name in ["run", "sniff_walk", "walk"]:
    strip = Image.open(BASE / "corgi2" / "with_tail" / f"corgi_{name}.png").convert("RGBA")
    fw = 64
    print(f"\n{name}:")
    for i in range(8 if name != "walk" else 5):
        frame = strip.crop((i * fw, 0, (i + 1) * fw, 48))
        print(f"  frame {i}: {facing(frame)}")
