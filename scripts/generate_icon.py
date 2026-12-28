#!/usr/bin/env python3
"""Generate the Peng Pao brand icons (ADR 0014).

Draws a tomato-red disc on the dark surface with a white timer ring (60 degree
gap at the top) and a small green leaf. Produces:

- assets/branding/icon.png            1024x1024, full-bleed legacy icon
- assets/branding/icon_foreground.png 1024x1024 transparent adaptive foreground
  with the mark at ~60% scale inside the adaptive safe zone.
"""

from pathlib import Path

from PIL import Image, ImageDraw

SIZE = 1024
SUPERSAMPLE = 4
CANVAS = SIZE * SUPERSAMPLE

BACKGROUND = "#121214"
TOMATO = "#E2452F"
RING = "#FFFFFF"
LEAF = "#4CAF50"
LEAF_VEIN = "#2E7D32"

OUT_DIR = Path(__file__).resolve().parent.parent / "assets" / "branding"


def _scaled(value: float) -> float:
    return value * SUPERSAMPLE


def _draw_leaf(scale: float) -> Image.Image:
    """Return a transparent canvas with the rotated leaf centered on top."""
    layer = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)

    cx = CANVAS / 2
    cy = _scaled(512 - 310 * scale)
    leaf_w = _scaled(162 * scale)
    leaf_h = _scaled(76 * scale)

    # Local leaf image, unrotated.
    local = Image.new("RGBA", (int(leaf_w * 1.6), int(leaf_w * 1.6)), (0, 0, 0, 0))
    local_draw = ImageDraw.Draw(local)
    lw, lh = local.size
    leaf_box = [
        (lw - leaf_w) / 2,
        (lh - leaf_h) / 2,
        (lw + leaf_w) / 2,
        (lh + leaf_h) / 2,
    ]
    local_draw.ellipse(leaf_box, fill=LEAF)

    # Center vein.
    vein_w = max(1, int(_scaled(7 * scale)))
    local_draw.line(
        [(leaf_box[0] + leaf_w * 0.12, lh / 2), (leaf_box[2] - leaf_w * 0.08, lh / 2)],
        fill=LEAF_VEIN,
        width=vein_w,
    )

    rotated = local.rotate(28, resample=Image.Resampling.BICUBIC, expand=False)
    layer.alpha_composite(
        rotated,
        (int(cx - lw / 2), int(cy - lh / 2)),
    )
    # Suppress unused-variable complaints for draw (kept for clarity).
    del draw
    return layer


def _draw_mark(scale: float) -> Image.Image:
    """Return a transparent canvas with disc, ring and leaf at `scale`."""
    layer = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)

    cx = CANVAS / 2
    cy = CANVAS / 2

    disc_r = _scaled(380 * scale)
    draw.ellipse(
        [cx - disc_r, cy - disc_r, cx + disc_r, cy + disc_r],
        fill=TOMATO,
    )

    ring_r = _scaled(230 * scale)
    ring_w = int(_scaled(70 * scale))
    ring_box = [cx - ring_r, cy - ring_r, cx + ring_r, cy + ring_r]
    # PIL angles: 0 = 3 o'clock, clockwise. Top is 270 degrees.
    # Gap of 60 degrees centred on the top: skip 240..300, draw 300..600.
    draw.arc(ring_box, start=300, end=600, fill=RING, width=ring_w)

    layer.alpha_composite(_draw_leaf(scale))
    return layer


def _render(scale: float, background: str | None) -> Image.Image:
    canvas = Image.new(
        "RGBA",
        (CANVAS, CANVAS),
        background if background else (0, 0, 0, 0),
    )
    canvas.alpha_composite(_draw_mark(scale))
    return canvas.resize((SIZE, SIZE), Image.Resampling.LANCZOS)


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)

    icon = _render(1.0, BACKGROUND)
    icon.save(OUT_DIR / "icon.png", "PNG")

    # 0.8 of the full-bleed composition puts the disc at ~60% of the canvas,
    # inside the adaptive icon safe zone (66% diameter).
    foreground = _render(0.8, None)
    foreground.save(OUT_DIR / "icon_foreground.png", "PNG")

    print(f"wrote {OUT_DIR / 'icon.png'}")
    print(f"wrote {OUT_DIR / 'icon_foreground.png'}")


if __name__ == "__main__":
    main()
