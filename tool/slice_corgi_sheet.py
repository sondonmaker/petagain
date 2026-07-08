"""Slice Pixelcave Welsh Corgi sprite sheets into per-animation strips.

Supports the purchased 800x512 grid sheets (corgi-asset.png etc.).
Frame cells: ~64px pitch, 32x28px sprite centered in each cell.
Black background is keyed to transparent in output strips.

Official row order: jump, idle1, idle2, sit, walk, run, sniff, sniff_walk
https://pixelcave.itch.io/animated-corgi-sprite
"""

from __future__ import annotations

from pathlib import Path

from PIL import Image

FRAME_W = 32
FRAME_H = 28
ROW_H = 64
SPRITE_OX = 16  # (64 - 32) / 2 within each frame cell
SPRITE_OY = 18  # (64 - 28) / 2 within each row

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

# Purchased asset filenames in assets/corgi/
SOURCE_MAP: dict[str, str] = {
    "with_tail": "corgi-asset.png",
    "no_tail": "corgi-asset(notail).png",
    "tricolor/with_tail": "tricolorcorgi-asset(tail).png",
    "tricolor/no_tail": "tricolorcorgi-asset(notail).png",
}


def _is_visible(pixel: tuple[int, int, int, int]) -> bool:
    r, g, b, a = pixel
    if a < 20:
        return False
    return r > 25 or g > 25 or b > 25


def detect_frame_starts(img: Image.Image, row_index: int, expected: int) -> list[int]:
    """Find the x-position of each animation frame in a row."""
    arr = img.convert("RGBA")
    w, _ = arr.size
    y0 = row_index * ROW_H
    y1 = y0 + ROW_H
    row = arr.crop((0, y0, w, y1))

    active: list[bool] = []
    for x in range(w):
        col_has = any(_is_visible(row.getpixel((x, y))) for y in range(ROW_H))
        active.append(col_has)

    starts: list[int] = []
    in_frame = False
    for x, on in enumerate(active):
        if on and not in_frame:
            starts.append(x)
            in_frame = True
        elif not on and in_frame:
            in_frame = False

    if len(starts) == expected:
        return starts

    # Fallback: fixed 64px pitch from first detected or default margin
    origin = starts[0] if starts else 112
    return [origin + i * 64 for i in range(expected)]


def key_black_to_transparent(img: Image.Image, threshold: int = 28) -> Image.Image:
    """Turn near-black pixels transparent."""
    rgba = img.convert("RGBA")
    pixels = rgba.load()
    w, h = rgba.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = pixels[x, y]
            if a > 0 and r <= threshold and g <= threshold and b <= threshold:
                pixels[x, y] = (0, 0, 0, 0)
    return rgba


def extract_frame(sheet: Image.Image, row_index: int, frame_start: int) -> Image.Image:
    sx = frame_start + SPRITE_OX
    sy = row_index * ROW_H + SPRITE_OY
    frame = sheet.crop((sx, sy, sx + FRAME_W, sy + FRAME_H))
    return key_black_to_transparent(frame)


def slice_sheet(sheet_path: Path, out_dir: Path) -> None:
    sheet = Image.open(sheet_path).convert("RGBA")
    out_dir.mkdir(parents=True, exist_ok=True)

    for row_index, (name, frame_count) in enumerate(ROW_ANIMATIONS):
        starts = detect_frame_starts(sheet, row_index, frame_count)
        strip = Image.new("RGBA", (frame_count * FRAME_W, FRAME_H), (0, 0, 0, 0))

        for i, x0 in enumerate(starts):
            frame = extract_frame(sheet, row_index, x0)
            strip.paste(frame, (i * FRAME_W, 0))

        out_path = out_dir / f"corgi_{name}.png"
        strip.save(out_path)
        print(f"  {out_path.relative_to(out_dir.parent.parent)}: {frame_count}f @ starts {starts[:3]}…")


def main() -> None:
    base = Path(__file__).resolve().parent.parent / "assets" / "corgi"

    for variant, filename in SOURCE_MAP.items():
        sheet = base / filename
        if not sheet.exists():
            print(f"Skip {variant}: missing {sheet.name}")
            continue
        print(f"Slicing {variant} from {sheet.name} ({sheet.stat().st_size // 1024}KB)")
        slice_sheet(sheet, base / variant)

    print("\nDone. Run `flutter run` to preview animations.")


if __name__ == "__main__":
    main()
