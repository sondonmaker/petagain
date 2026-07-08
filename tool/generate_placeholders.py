"""Generate placeholder corgi sprite sheets until real assets are downloaded."""

from pathlib import Path

from PIL import Image, ImageDraw

FRAME_W = 32
FRAME_H = 28

# (filename, frame_count, body_color)
ANIMATIONS = [
    ("corgi_jump.png", 11, (230, 140, 60)),
    ("corgi_idle1.png", 5, (230, 140, 60)),
    ("corgi_idle2.png", 5, (220, 130, 55)),
    ("corgi_sit.png", 9, (210, 125, 50)),
    ("corgi_walk.png", 5, (230, 140, 60)),
    ("corgi_run.png", 8, (240, 150, 65)),
    ("corgi_sniff.png", 8, (225, 135, 58)),
    ("corgi_sniff_walk.png", 8, (225, 135, 58)),
]


def draw_corgi_frame(draw: ImageDraw.ImageDraw, x: int, y: int, color: tuple, frame: int, total: int) -> None:
    """Draw a simple pixel-art style corgi placeholder."""
    bounce = int(2 * (frame % 2)) if total > 1 else 0
    cy = y + bounce

    # Body
    draw.rectangle([x + 8, cy + 10, x + 24, cy + 22], fill=color)
    # Belly
    draw.rectangle([x + 10, cy + 14, x + 20, cy + 20], fill=(255, 240, 220))
    # Head
    draw.rectangle([x + 18, cy + 4, x + 30, cy + 14], fill=color)
    # White stripe
    draw.rectangle([x + 22, cy + 5, x + 26, cy + 10], fill=(255, 255, 255))
    # Ears
    draw.rectangle([x + 19, cy + 2, x + 22, cy + 6], fill=color)
    draw.rectangle([x + 27, cy + 2, x + 30, cy + 6], fill=color)
    # Legs
    leg_offset = (frame % 3) - 1
    draw.rectangle([x + 10, cy + 20, x + 13, cy + 26], fill=(255, 240, 220))
    draw.rectangle([x + 16 + leg_offset, cy + 20, x + 19 + leg_offset, cy + 26], fill=(255, 240, 220))
    draw.rectangle([x + 20, cy + 20, x + 23, cy + 26], fill=(255, 240, 220))
    draw.rectangle([x + 24 - leg_offset, cy + 20, x + 27 - leg_offset, cy + 26], fill=(255, 240, 220))
    # Tail
    draw.rectangle([x + 4, cy + 12, x + 8, cy + 16], fill=color)
    # Tongue
    draw.rectangle([x + 28, cy + 10, x + 30, cy + 12], fill=(255, 150, 160))


def main() -> None:
    root = Path(__file__).resolve().parent.parent / "assets" / "corgi"
    for folder in ("with_tail", "no_tail"):
        out_dir = root / folder
        out_dir.mkdir(parents=True, exist_ok=True)

        for filename, frames, color in ANIMATIONS:
            sheet = Image.new("RGBA", (FRAME_W * frames, FRAME_H), (0, 0, 0, 0))
            draw = ImageDraw.Draw(sheet)
            for i in range(frames):
                draw_corgi_frame(draw, i * FRAME_W, 0, color, i, frames)
            sheet.save(out_dir / filename)
            print(f"Created {folder}/{filename} ({frames} frames)")

    print(f"\nPlaceholder sprites saved under {root}")
    print("Replace these files with purchased asset PNGs when ready.")


if __name__ == "__main__":
    main()
