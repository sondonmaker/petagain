"""Slice corgi sprites into assets/corgi2/ — per-cell gap widths (no neighbor bleed)."""

from __future__ import annotations

import json
from pathlib import Path

from PIL import Image

ROW_ANIMATIONS: list[tuple[str, int]] = [
    ("jump", 11),
    ("idle1", 5),
    ("idle2", 5),
    ("sit", 9),
    ("walk", 5),
    ("run", 8),
    ("sniff", 8),
    ("sniff_walk", 8),
]

ROW_H = 64
ROW_FRAME_H = 48
ROW_MAX_W = [64, 32, 32, 32, 64, 64, 64, 64]

# 점프 시트 중간 프레임(2~9)은 원본에서 앞·뒤가 떨어져 그려짐 → 쓰다듬기 시 반토막처럼 보임
JUMP_EXPORT_INDICES = [0, 1, 1, 10]

SOURCE_MAP: dict[str, str] = {
    "with_tail": "corgi-asset.png",
    "no_tail": "corgi-asset(notail).png",
}


def is_orange(r: int, g: int, b: int, a: int) -> bool:
    return a > 100 and r > 120 and g > 60 and b < 120 and r > g > b


def find_cell_origins(cell: Image.Image, row: int) -> list[tuple[int, int]]:
    y0, y1 = row * ROW_H, (row + 1) * ROW_H
    w = cell.size[0]
    raw: list[tuple[int, int, int, int]] = []
    visited: set[tuple[int, int]] = set()

    for y in range(y0, y1):
        for x in range(w):
            if (x, y) in visited:
                continue
            if not is_orange(*cell.getpixel((x, y))):
                continue

            minx = maxx = x
            miny = maxy = y
            stack = [(x, y)]
            while stack:
                cx, cy = stack.pop()
                if (cx, cy) in visited:
                    continue
                if cx < 0 or cy < y0 or cx >= w or cy >= y1:
                    continue
                if not is_orange(*cell.getpixel((cx, cy))):
                    continue
                visited.add((cx, cy))
                minx = min(minx, cx)
                maxx = max(maxx, cx)
                miny = min(miny, cy)
                maxy = max(maxy, cy)
                stack.extend([(cx + 1, cy), (cx - 1, cy), (cx, cy + 1), (cx, cy - 1)])

            if maxx - minx + 1 >= 15 and maxy - miny + 1 >= 12:
                raw.append((minx, miny, maxx + 1, maxy + 1))

    raw.sort(key=lambda b: b[0])
    merged: list[tuple[int, int, int, int]] = []
    for box in raw:
        if not merged or box[0] - merged[-1][0] > 8:
            merged.append(box)

    return [(left - 1, row * ROW_H) for left, _t, _r, _b in merged]


def frame_widths_for_row(origins: list[tuple[int, int]], row_index: int) -> list[int]:
    """Width = gap to next orange box (no overlap with next frame)."""
    widths: list[int] = []
    max_w = ROW_MAX_W[row_index]
    for i, (cx, _cy) in enumerate(origins):
        if i + 1 < len(origins):
            w = origins[i + 1][0] - cx
        else:
            w = max_w
        widths.append(max(1, min(w, max_w)))
    return widths


def crop_frame(
    sheet: Image.Image, cell_x: int, cell_y: int, frame_w: int
) -> Image.Image:
    sw, sh = sheet.size
    x2 = min(cell_x + frame_w, sw)
    frame = sheet.crop((cell_x, cell_y, x2, cell_y + ROW_FRAME_H)).convert("RGBA")
    if frame.size[0] < frame_w or frame.size[1] < ROW_FRAME_H:
        padded = Image.new("RGBA", (frame_w, ROW_FRAME_H), (0, 0, 0, 0))
        padded.paste(frame, (0, 0))
        frame = padded
    return remove_bleed_shards(frame)


def _find_components(frame: Image.Image) -> list[set[tuple[int, int]]]:
    px = frame.load()
    w, h = frame.size
    seen: set[tuple[int, int]] = set()
    components: list[set[tuple[int, int]]] = []

    for sy in range(h):
        for sx in range(w):
            if px[sx, sy][3] <= 20 or (sx, sy) in seen:
                continue
            comp: set[tuple[int, int]] = set()
            stack = [(sx, sy)]
            while stack:
                x, y = stack.pop()
                if (x, y) in seen or (x, y) in comp:
                    continue
                if x < 0 or y < 0 or x >= w or y >= h:
                    continue
                if px[x, y][3] <= 20:
                    continue
                seen.add((x, y))
                comp.add((x, y))
                stack.extend([(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)])
            if comp:
                components.append(comp)
    return components


def _comp_bbox(comp: set[tuple[int, int]]) -> tuple[int, int, int, int]:
    xs = [p[0] for p in comp]
    ys = [p[1] for p in comp]
    return min(xs), min(ys), max(xs), max(ys)


def _bbox_gap(a: tuple[int, int, int, int], b: tuple[int, int, int, int]) -> int:
    """Horizontal gap between two bboxes (0 if overlapping/touching)."""
    if a[2] < b[0]:
        return b[0] - a[2] - 1
    if b[2] < a[0]:
        return a[0] - b[2] - 1
    return 0


def remove_bleed_shards(frame: Image.Image) -> Image.Image:
    """Keep only the main body cluster; drop separated neighbor-frame bleed."""
    components = _find_components(frame)
    if len(components) <= 1:
        return frame

    main = max(components, key=len)
    main_bb = _comp_bbox(main)
    keep = [main]
    for comp in components:
        if comp is main:
            continue
        # Keep only pieces that touch/near the main body (ears, tongue, etc.)
        if _bbox_gap(main_bb, _comp_bbox(comp)) <= 1 and len(comp) >= 8:
            keep.append(comp)

    out = Image.new("RGBA", frame.size, (0, 0, 0, 0))
    src_px = frame.load()
    dst_px = out.load()
    for comp in keep:
        for x, y in comp:
            dst_px[x, y] = src_px[x, y]
    return out


def trim_to_content(frame: Image.Image, pad: int = 0) -> Image.Image:
    """Crop transparent margins so flip centering does not jump."""
    bbox = frame.getbbox()
    if bbox is None:
        return frame
    left, top, right, bottom = bbox
    left = max(0, left - pad)
    top = 0  # keep full row height for foot alignment
    right = min(frame.size[0], right + pad)
    bottom = frame.size[1]
    return frame.crop((left, top, right, bottom))


def _component_count(frame: Image.Image) -> int:
    return len(_find_components(frame))


def pick_jump_frames(frames: list[Image.Image], widths: list[int]) -> tuple[list[Image.Image], list[int]]:
    """Keep only cohesive jump frames; build short hop sequence for petting."""
    cohesive = [i for i, f in enumerate(frames) if _component_count(f) == 1]
    if not cohesive:
        cohesive = [0]

    picked: list[int] = []
    for idx in JUMP_EXPORT_INDICES:
        if idx < len(frames):
            picked.append(idx)
        elif cohesive:
            picked.append(cohesive[-1])

    out_frames = [frames[i] for i in picked]
    out_widths = [widths[i] for i in picked]
    return out_frames, out_widths


def slice_to_corgi2(base: Path, cellsize_path: Path) -> None:
    cell = Image.open(cellsize_path).convert("RGBA")
    meta_frames: dict[str, list[dict[str, int]]] = {}
    meta_sizes: dict[str, dict] = {}

    for variant, filename in SOURCE_MAP.items():
        sheet_path = base / filename
        if not sheet_path.exists():
            print(f"Skip {variant}: missing {filename}")
            continue

        sheet = Image.open(sheet_path).convert("RGBA")
        out_dir = base / "corgi2" / variant
        out_dir.mkdir(parents=True, exist_ok=True)

        print(f"corgi2/{variant} <- gap widths + {filename}")

        for row_index, (name, expected) in enumerate(ROW_ANIMATIONS):
            origins = find_cell_origins(cell, row_index)
            if len(origins) < expected:
                print(f"  WARN {name}: need {expected} cells, found {len(origins)}")
            origins = origins[:expected]

            widths = frame_widths_for_row(origins, row_index)
            frames = [
                trim_to_content(crop_frame(sheet, cx, cy, fw))
                for (cx, cy), fw in zip(origins, widths)
            ]

            if name == "jump":
                frames, _ = pick_jump_frames(frames, widths)
                origins = [origins[i] for i in JUMP_EXPORT_INDICES if i < len(origins)]
                if len(origins) < len(frames):
                    origins = [
                        origins[min(i, len(origins) - 1)] for i in range(len(frames))
                    ]

            widths = [f.size[0] for f in frames]
            strip_w = sum(widths)
            strip = Image.new("RGBA", (strip_w, ROW_FRAME_H), (0, 0, 0, 0))
            x = 0
            for frame in frames:
                strip.paste(frame, (x, 0))
                x += frame.size[0]

            out_path = out_dir / f"corgi_{name}.png"
            strip.save(out_path)

            key = f"{variant}/{name}"
            meta_frames[key] = [
                {"cellX": cx, "cellY": cy, "frameWidth": frame.size[0]}
                for (cx, cy), frame in zip(origins, frames)
            ]
            layout_fw = max((f.size[0] for f in frames), default=ROW_MAX_W[row_index])
            meta_sizes[key] = {
                "frameWidth": layout_fw,
                "frameHeight": ROW_FRAME_H,
                "frames": len(frames),
                "stripWidth": strip_w,
                "frameWidths": [f.size[0] for f in frames],
            }

            print(
                f"  {out_path.relative_to(base)}: "
                f"{len(frames)} frames widths={[f.size[0] for f in frames]} strip {strip_w}px"
            )

    layout = {
        "source_grid": "corgi-asse_CellSize.png",
        "row_animations": ROW_ANIMATIONS,
        "row_frame_width": ROW_MAX_W,
        "row_frame_height": ROW_FRAME_H,
        "animations": meta_sizes,
        "cells": meta_frames,
    }
    layout_path = base / "corgi2" / "cell_layout.json"
    layout_path.write_text(json.dumps(layout, indent=2), encoding="utf-8")
    print(f"\nSaved {layout_path.relative_to(base)}")


def main() -> None:
    base = Path(__file__).resolve().parent.parent / "assets" / "corgi"
    cellsize = base / "corgi-asse_CellSize.png"
    if not cellsize.exists():
        raise SystemExit(f"Missing: {cellsize}")
    slice_to_corgi2(base, cellsize)
    print("Done -> assets/corgi/corgi2/")


if __name__ == "__main__":
    main()
