#!/usr/bin/env python3
"""Draws the Contrast logo, from one geometry, into every file that carries it.

The mark is two half shapes on one vertical cut: a thick half ring on the
left, and a half disc on the right that fills the other half of its hole.
It sits on a 32-unit grid (radii 16 and 8, the cut at x = 20), so at 16, 32
and 48 px every straight edge lands on a whole pixel.

Writes:
  docs/brand/*.svg            the mark and the logo, in black and in white
  site/public/favicon.svg     the mark, following the browser's theme
  example/web/favicon.png     a tile, so it shows on light and dark tabs
  example/web/icons/*.png     app icons
  plugin/.claude-plugin/icon.png

The same paths are used by `ContrastMark` and `ContrastLogo` (site/
components/contrast/navigation.tsx) and `DemoMark` (example/lib/pages/
demo.dart). Change them here first, then there.

    python3 tool/generate_logo.py      # needs Pillow
"""

from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent

# 32-unit grid. The mark is 24 wide and 32 tall, centred in the square.
CUT, MID, OUTER, INNER = 20, 16, 16, 8
MARK = "M20 0a16 16 0 0 0 0 32V24a8 8 0 0 1 0-16ZM20 8a8 8 0 0 1 0 16Z"

# "contrast", always lowercase, in Inter Semibold (SIL Open Font License),
# tracked -3.5% and drawn as outlines. Its x-height is the half disc (16
# units, centred on it) and the gap before it is the disc's radius.
WORD = "M8.92 24.33C12.51 24.33 15.17 22.38 15.86 19.19L12.38 18.46C11.99 20.19 10.78 21.31 8.94 21.31C6.35 21.31 5.07 19.03 5.07 16.07C5.07 13.08 6.35 10.82 8.94 10.82C10.75 10.82 11.94 11.89 12.34 13.55L15.81 12.82C15.13 9.7 12.48 7.8 8.92 7.8C4.25 7.8 1.27 11.11 1.27 16.09C1.27 21.01 4.25 24.33 8.92 24.33ZM24.96 24.33C29.63 24.33 32.62 21.01 32.62 16.09C32.62 11.11 29.63 7.8 24.96 7.8C20.3 7.8 17.32 11.11 17.32 16.09C17.32 21.01 20.3 24.33 24.96 24.33ZM24.96 21.31C22.37 21.31 21.11 18.99 21.11 16.07C21.11 13.12 22.37 10.82 24.96 10.82C27.57 10.82 28.84 13.12 28.84 16.07C28.84 18.99 27.57 21.31 24.96 21.31ZM38.56 14.63C38.56 12.31 39.99 10.96 41.98 10.96C43.93 10.96 45.1 12.25 45.1 14.4V24H48.82V13.82C48.82 9.97 46.65 7.8 43.36 7.8C41.01 7.8 39.35 8.94 38.41 11.19L38.36 8H34.84V24H38.56ZM59.15 8H56.06V4.19H52.34V8H50.06V10.92H52.34V19.81C52.34 22.64 54.04 24.21 57.1 24.21C57.89 24.21 58.78 24.11 59.59 23.87L59 20.99C58.65 21.08 57.99 21.18 57.65 21.18C56.51 21.18 56.06 20.65 56.06 19.49V10.92H59.15ZM61.07 24H64.79V14.58C64.79 12.55 66.32 11.12 68.4 11.12C69.06 11.12 69.84 11.22 70.16 11.31V7.89C69.8 7.83 69.21 7.79 68.8 7.79C66.97 7.79 65.42 8.83 64.85 10.68H64.68V8H61.07ZM76.14 24.33C78.63 24.33 80.15 23.17 80.85 21.8H81V24H84.56V13.31C84.56 9.04 81.04 7.8 78.03 7.8C74.83 7.8 72.19 9.16 71.25 11.98L74.7 12.68C75.09 11.62 76.19 10.66 78.05 10.66C79.87 10.66 80.84 11.58 80.84 13.14V13.21C80.84 14.31 79.67 14.35 76.89 14.65C73.8 14.98 70.79 15.9 70.79 19.51C70.79 22.65 73.1 24.33 76.14 24.33ZM77.1 21.57C75.53 21.57 74.4 20.85 74.4 19.46C74.4 18 75.66 17.39 77.33 17.16C78.29 17.03 80.37 16.77 80.87 16.37V18.26C80.87 20.04 79.39 21.57 77.1 21.57ZM93.54 24.33C97.57 24.33 100.41 22.24 100.41 19.21C100.41 16.96 98.96 15.53 95.93 14.88L93.21 14.31C91.58 13.95 90.93 13.37 90.93 12.44C90.93 11.35 92.13 10.58 93.71 10.58C95.43 10.58 96.34 11.46 96.71 12.58L100.03 11.92C99.39 9.45 97.29 7.8 93.67 7.8C89.83 7.8 87.21 9.7 87.21 12.67C87.21 15.01 88.69 16.49 91.71 17.14L94.44 17.73C95.9 18.05 96.6 18.63 96.6 19.56C96.6 20.65 95.44 21.48 93.61 21.48C91.79 21.48 90.68 20.72 90.25 19.13L86.77 19.79C87.33 22.7 89.86 24.33 93.54 24.33ZM109.96 8H106.87V4.19H103.14V8H100.87V10.92H103.14V19.81C103.14 22.64 104.85 24.21 107.91 24.21C108.7 24.21 109.58 24.11 110.4 23.87L109.81 20.99C109.46 21.08 108.8 21.18 108.45 21.18C107.32 21.18 106.87 20.65 106.87 19.49V10.92H109.96Z"
WORD_LEFT, WORD_RIGHT = 1.27, 110.4
GAP = INNER


def svg(body: str, width: float, colour: str | None, label: str) -> str:
    fill = f' fill="{colour}"' if colour else ""
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {width:g} 32" '
        f'width="{width * 4:g}" height="128"{fill} role="img">'
        f"<title>{label}</title>{body}</svg>\n"
    )


def tile(size: int, mark: float, radius: float = 0) -> Image.Image:
    """A black square (or rounded tile) with the white mark, `mark` px tall."""
    k = 8 if size <= 192 else 4
    img = Image.new("RGBA", (size * k, size * k), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    end = size * k - 1
    d.rounded_rectangle((0, 0, end, end), radius * k, fill=(0, 0, 0, 255))
    u = mark * k / 32  # one grid unit
    left = (size * k - 24 * u) / 2
    top = (size * k - mark * k) / 2
    cut, mid = left + OUTER * u, top + MID * u

    def half(radius: float, side: str, fill: int) -> None:
        box = (cut - radius * u, mid - radius * u, cut + radius * u, mid + radius * u)
        start = 90 if side == "left" else 270
        d.pieslice(box, start, start + 180, fill=(fill, fill, fill, 255))

    half(OUTER, "left", 255)
    half(INNER, "left", 0)
    half(INNER, "right", 255)
    return img.resize((size, size), Image.Resampling.BOX)


def main() -> None:
    brand = ROOT / "docs/brand"
    brand.mkdir(parents=True, exist_ok=True)
    mark = f'<path d="{MARK}"/>'
    # The logo starts at the mark's own edge (x = 4 in the square).
    x = 24 + GAP - WORD_LEFT
    logo = f'<path transform="translate(-4)" d="{MARK}"/><path transform="translate({x:g})" d="{WORD}"/>'
    width = round(x + WORD_RIGHT, 1)
    for name, colour in (("", "#000"), ("-white", "#fff")):
        (brand / f"mark{name}.svg").write_text(svg(mark, 32, colour, "Contrast"))
        (brand / f"logo{name}.svg").write_text(svg(logo, width, colour, "Contrast"))

    (ROOT / "site/public/favicon.svg").write_text(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">'
        "<style>@media (prefers-color-scheme:dark){path{fill:#fff}}</style>"
        f"{mark}</svg>\n"
    )

    web = ROOT / "example/web"
    tile(32, 24, 7).save(web / "favicon.png", optimize=True)
    for size in (192, 512):
        tile(size, size * 0.5625, size * 0.22).save(
            web / f"icons/Icon-{size}.png", optimize=True
        )
        # Maskable: full bleed, the mark well inside the 80% safe circle.
        tile(size, size * 0.5).convert("RGB").save(
            web / f"icons/Icon-maskable-{size}.png", optimize=True
        )
    tile(1024, 576).convert("RGB").save(
        ROOT / "plugin/.claude-plugin/icon.png", optimize=True
    )
    print("logo: docs/brand, favicons, app icons and the plugin icon written")


if __name__ == "__main__":
    main()
