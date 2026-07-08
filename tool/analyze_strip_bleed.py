"""Analyze sprite strip frame bleed / overlap."""
from __future__ import annotations

import json
from pathlib import Path

from PIL import Image

BASE = Path(__file__).resolve().parent.parent / "assets" / "corgi"
layout = json.loads((BASE / "corgi2" / "cell_layout.json").read_text())


def bbox(frame: Image.Image) -> tuple[int, int, int, int] | None:
    alpha = frame.split()[-1]
    return alpha.getbbox()


def analyze(name: str, variant: str = "with_tail") -> None:
    cells = layout["cells"][f"{variant}/{name}"]
    strip_path = BASE / "corgi2" / variant / f"corgi_{name}.png"
    strip = Image.open(strip_path).convert("RGBA")
    fw = layout["animations"][f"{variant}/{name}"]["frameWidth"]

    print(f"\n=== {variant}/{name} (strip {strip.size}, fw={fw}) ===")
    print("cell gaps:", end=" ")
    for i, c in enumerate(cells):
        gap = cells[i + 1]["cellX"] - c["cellX"] if i + 1 < len(cells) else None
        print(f"{gap}", end=" ")
    print()

    for i in range(len(cells)):
        frame = strip.crop((i * fw, 0, (i + 1) * fw, 48))
        box = bbox(frame)
        if not box:
            print(f"  frame {i}: empty")
            continue
        left, top, right, bottom = box
        # Pixels in left margin (before main body cluster)
        px = frame.load()
        left_margin = 0
        for x in range(0, min(16, left + 1)):
            if any(px[x, y][3] > 20 for y in range(48)):
                left_margin += 1
        print(
            f"  frame {i}: bbox=({left},{top})-({right},{bottom}) "
            f"w={right-left+1} left_margin_cols={left_margin}"
        )


for anim in ["run", "sniff_walk", "walk", "sniff"]:
    analyze(anim)
