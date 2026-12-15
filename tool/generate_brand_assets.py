"""Generate the approved D365OS logo variants from the supplied source image.

This is a one-time tooling script. It is not imported by the Flutter application.
It intentionally uses a fixed crop around the source symbol so the small source
sparkle remains outside the production assets.
"""

from pathlib import Path

from PIL import Image


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "docs" / "ui-reference" / "d365os_logo_source.png"
OUTPUT = ROOT / "assets" / "branding"

# The source is a 1024px square. Threshold inspection places the central symbol
# at approximately x=375..647, y=237..782; this margin is tight while excluding
# the separate bottom-right sparkle.
CROP = (357, 219, 666, 801)


def build_alpha(image: Image.Image) -> Image.Image:
    rgb = image.convert("RGB")
    luminance = rgb.convert("L")
    # Source background is near-black (0..4). Keep antialiased symbol edges while
    # making the background fully transparent.
    alpha = luminance.point(lambda value: max(0, min(255, (value - 6) * 6)))
    return alpha


def tinted(base: tuple[int, int, int], luminance: Image.Image, alpha: Image.Image) -> Image.Image:
    shade = luminance.point(lambda value: 0.62 + 0.38 * (value / 255))
    channels = []
    for component in base:
        channels.append(shade.point(lambda value, component=component: int(component * value)))
    result = Image.merge("RGB", tuple(channels)).convert("RGBA")
    result.putalpha(alpha)
    return result


def main() -> None:
    OUTPUT.mkdir(parents=True, exist_ok=True)
    source = Image.open(SOURCE).convert("RGB").crop(CROP)
    luminance = source.convert("L")
    alpha = build_alpha(source)

    variants = {
        "d365os_logo_silver.png": (220, 219, 215),
        "d365os_logo_ivory.png": (249, 246, 241),
        "d365os_logo_forest.png": (16, 46, 41),
    }
    for name, color in variants.items():
        tinted(color, luminance, alpha).save(OUTPUT / name, optimize=True)

    alpha_logo = Image.merge("RGBA", (luminance, luminance, luminance, alpha))
    alpha_logo.save(OUTPUT / "d365os_logo_alpha.png", optimize=True)


if __name__ == "__main__":
    main()
