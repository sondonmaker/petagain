"""Deep audit of corgi2 sprite strips vs Dart config expectations."""
from __future__ import annotations

import json
from collections import deque
from pathlib import Path

from PIL import Image

BASE = Path(__file__).resolve().parent.parent / "assets" / "corgi" / "corgi2"
layout = json.loads((BASE / "cell_layout.json").read_text(encoding="utf-8"))

# Dart config mirror (must stay in sync with corgi_animation_config.dart)
DART = {
    "jump": {"frames": 4, "fw": 32, "fh": 48, "widths": [32, 32, 32, 25]},
    "idle1": {"frames": 5, "fw": 32, "fh": 48, "widths": None},
    "idle2": {"frames": 5, "fw": 32, "fh": 48, "widths": None},
    "sit": {
        "frames": 9,
        "fw": 32,
        "fh": 48,
        "widths": [32, 32, 31, 30, 30, 30, 30, 30, 30],
    },
    "walk": {
        "frames": 5,
        "fw": 35,
        "fh": 48,
        "widths": [35, 32, 32, 32, 32],
    },
    "run": {
        "frames": 8,
        "fw": 34,
        "fh": 48,
        "widths": [34, 33, 32, 32, 32, 32, 32, 33],
    },
    "sniff": {
        "frames": 8,
        "fw": 38,
        "fh": 48,
        "widths": [38, 37, 37, 38, 37, 37, 38, 38],
    },
    "sniff_walk": {
        "frames": 8,
        "fw": 38,
        "fh": 48,
        "widths": [38, 37, 37, 38, 37, 37, 38, 38],
    },
}


def components(frame: Image.Image, thresh: int = 20):
    px = frame.load()
    w, h = frame.size
    seen: set[tuple[int, int]] = set()
    out = []
    for sy in range(h):
        for sx in range(w):
            if px[sx, sy][3] <= thresh or (sx, sy) in seen:
                continue
            q = deque([(sx, sy)])
            seen.add((sx, sy))
            n = 0
            b = [sx, sx, sy, sy]
            while q:
                x, y = q.popleft()
                n += 1
                b[0] = min(b[0], x)
                b[1] = max(b[1], x)
                b[2] = min(b[2], y)
                b[3] = max(b[3], y)
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = x + dx, y + dy
                    if (
                        0 <= nx < w
                        and 0 <= ny < h
                        and (nx, ny) not in seen
                        and px[nx, ny][3] > thresh
                    ):
                        seen.add((nx, ny))
                        q.append((nx, ny))
            out.append(
                {
                    "n": n,
                    "l": b[0],
                    "r": b[1],
                    "t": b[2],
                    "b": b[3],
                    "w": b[1] - b[0] + 1,
                }
            )
    return out


def facing_mass(frame: Image.Image) -> str:
    px = frame.load()
    w, h = frame.size
    third = max(w // 3, 1)
    left = right = 0
    for y in range(h):
        for x in range(third):
            if px[x, y][3] > 20:
                left += 1
        for x in range(w - third, w):
            if px[x, y][3] > 20:
                right += 1
    if left > right * 1.2:
        return "LEFT"
    if right > left * 1.2:
        return "RIGHT"
    return "MID"


def analyze(variant: str, name: str) -> list[str]:
    key = f"{variant}/{name}"
    meta = layout["animations"][key]
    widths = meta["frameWidths"]
    path = BASE / variant / f"corgi_{name}.png"
    strip = Image.open(path).convert("RGBA")
    dart = DART[name]
    findings: list[str] = []

    print(f"\n=== {key} strip={strip.size} layout_widths={widths} ===")

    # Config sync
    if dart["frames"] != meta["frames"]:
        findings.append(
            f"CONFIG frames dart={dart['frames']} layout={meta['frames']}"
        )
    expected_w = dart["widths"] or [dart["fw"]] * dart["frames"]
    if expected_w != widths:
        findings.append(f"CONFIG widths dart={expected_w} layout={widths}")
    if strip.size[0] != sum(widths):
        findings.append(
            f"STRIP_WIDTH {strip.size[0]} != sum(widths) {sum(widths)}"
        )
    if strip.size[1] != dart["fh"]:
        findings.append(f"STRIP_HEIGHT {strip.size[1]} != dart fh {dart['fh']}")

    x = 0
    facings = []
    for i, fw in enumerate(widths):
        frame = strip.crop((x, 0, x + fw, strip.size[1]))
        comps = components(frame)
        bbox = frame.getbbox()
        face = facing_mass(frame)
        facings.append(face)

        right_shards = [c for c in comps if c["l"] >= fw - 5 and c["n"] < 50]
        left_shards = [c for c in comps if c["r"] <= 4 and c["n"] < 50]
        big_comps = [c for c in comps if c["n"] >= 50]
        split_gap = None
        if len(big_comps) >= 2:
            sorted_c = sorted(big_comps, key=lambda c: c["l"])
            for a, b in zip(sorted_c, sorted_c[1:]):
                g = b["l"] - a["r"] - 1
                if g > 6:
                    split_gap = g

        flags = []
        if split_gap is not None:
            flags.append(f"BODY_SPLIT gap={split_gap}px comps={big_comps}")
        if right_shards:
            flags.append(f"RIGHT_SHARD {right_shards}")
        if left_shards:
            flags.append(f"LEFT_SHARD {left_shards}")
        if len(comps) > 1 and not flags:
            flags.append(f"MULTI {[(c['n'], c['l'], c['r']) for c in comps]}")

        # Content wider than expected body - empty right margin with shard
        if bbox and bbox[2] - bbox[0] > fw * 0.85 and right_shards:
            flags.append("WIDE_WITH_SHARD")

        # Empty left/right padding asymmetry (visual jump when flipping)
        if bbox:
            left_pad = bbox[0]
            right_pad = fw - bbox[2]
            if abs(left_pad - right_pad) > 20:
                flags.append(f"PAD_ASYM L={left_pad} R={right_pad}")

        if flags:
            msg = f"f{i} w={fw} face={face} bbox={bbox} | " + " | ".join(flags)
            print(" ", msg)
            findings.append(f"{name}[{i}]: " + " | ".join(flags))
        x += fw

    face_set = set(facings)
    print(f"  facing: {facings}")
    if "LEFT" in face_set and "RIGHT" in face_set:
        findings.append(f"{name}: MIXED_FACING {facings}")
        print("  !! MIXED facing within strip")

    if not findings:
        print("  OK")
    return findings


def main() -> None:
    all_findings: list[str] = []
    for variant in ("with_tail", "no_tail"):
        for name in DART:
            all_findings.extend(analyze(variant, name))

    print("\n" + "=" * 60)
    print(f"TOTAL ISSUES: {len(all_findings)}")
    for f in all_findings:
        print(" -", f)


if __name__ == "__main__":
    main()
