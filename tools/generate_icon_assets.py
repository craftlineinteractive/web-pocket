"""Generate the app icon assets and a preview sheet for Web Pocket.

This script is a development tool only and is not shipped in the app.
It reads assets/icon/app_icon.png and writes:
  - assets/icon/app_icon_foreground.png (adaptive foreground, 62% artwork)
  - docs/icon_preview/icon_preview.png (masked preview sheet)

The source has a solid cream background (#FBF8ED, sampled from the edges),
so the adaptive background uses that color and the scaled artwork blends in.
"""

import math
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "assets" / "icon" / "app_icon.png"
FOREGROUND = ROOT / "assets" / "icon" / "app_icon_foreground.png"
PREVIEW = ROOT / "docs" / "icon_preview" / "icon_preview.png"

CANVAS = 1024
ARTWORK_RATIO = 0.62
BACKGROUND = (251, 248, 237, 255)  # sampled edge color #FBF8ED
PREVIEW_SIZES = [48, 192]
PREVIEW_SHAPES = ["circle", "squircle", "rounded"]


def make_foreground() -> Image.Image:
    source = Image.open(SOURCE).convert("RGBA")
    size = round(CANVAS * ARTWORK_RATIO)
    artwork = source.resize((size, size), Image.LANCZOS)
    canvas = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    offset = (CANVAS - size) // 2
    canvas.paste(artwork, (offset, offset))
    canvas.save(FOREGROUND)
    return canvas


def masked(foreground: Image.Image, size: int, shape: str) -> Image.Image:
    layer = Image.new("RGBA", (CANVAS, CANVAS), BACKGROUND)
    layer.alpha_composite(foreground)
    layer = layer.resize((size, size), Image.LANCZOS)
    mask = Image.new("L", (size, size), 0)
    draw = ImageDraw.Draw(mask)
    if shape == "circle":
        draw.ellipse((0, 0, size - 1, size - 1), fill=255)
    elif shape == "squircle":
        # Superellipse mask close to the Android adaptive squircle.
        step = size * 4
        points = []
        centre = (size - 1) / 2
        for i in range(step):
            angle = 2 * math.pi * i / step
            cos_a = abs(math.cos(angle)) ** (2 / 5)
            sin_a = abs(math.sin(angle)) ** (2 / 5)
            x = centre + centre * (1 if math.cos(angle) >= 0 else -1) * cos_a
            y = centre + centre * (1 if math.sin(angle) >= 0 else -1) * sin_a
            points.append((x, y))
        draw.polygon(points, fill=255)
    else:
        radius = round(size * 0.22)
        draw.rounded_rectangle(
            (0, 0, size - 1, size - 1), radius=radius, fill=255
        )
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    out.paste(layer, (0, 0), mask)
    return out


def make_preview(foreground: Image.Image) -> None:
    margin = 24
    cell = 192 + 32
    label_height = 24
    row_height = label_height + 192 + 12
    width = margin * 2 + cell * len(PREVIEW_SHAPES)
    height = margin * 2 + row_height * len(PREVIEW_SIZES)
    sheet = Image.new("RGB", (width, height), (235, 235, 235))
    draw = ImageDraw.Draw(sheet)
    y = margin
    for size in PREVIEW_SIZES:
        draw.text((margin, y), f"{size}px", fill=(30, 30, 30))
        icon_top = y + label_height
        for index, shape in enumerate(PREVIEW_SHAPES):
            icon = masked(foreground, size, shape)
            cell_left = margin + index * cell
            x = cell_left + (cell - size) // 2
            top = icon_top + (192 - size) // 2
            sheet.paste(icon, (x, top), icon)
        y += row_height
    PREVIEW.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(PREVIEW)


def main() -> None:
    foreground = make_foreground()
    make_preview(foreground)
    print("wrote", FOREGROUND.relative_to(ROOT))
    print("wrote", PREVIEW.relative_to(ROOT))


if __name__ == "__main__":
    main()
