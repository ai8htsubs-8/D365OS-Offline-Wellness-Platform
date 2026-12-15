"""Generate D365OS Android launcher and splash assets from the approved symbol."""

from pathlib import Path

from PIL import Image


ROOT = Path(__file__).resolve().parents[1]
LOGO = ROOT / "assets" / "branding" / "d365os_logo_alpha.png"
RES = ROOT / "android" / "app" / "src" / "main" / "res"
FOREST = (16, 46, 41, 255)
IVORY = (255, 252, 247, 255)


def symbol(size: int, height: int, color: tuple[int, int, int, int]) -> Image.Image:
    source = Image.open(LOGO).convert("RGBA")
    ratio = height / source.height
    mark = source.resize((round(source.width * ratio), height), Image.Resampling.LANCZOS)
    tinted = Image.new("RGBA", mark.size, color)
    tinted.putalpha(mark.getchannel("A"))
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    canvas.alpha_composite(tinted, ((size - mark.width) // 2, (size - mark.height) // 2))
    return canvas


def legacy(size: int) -> Image.Image:
    canvas = Image.new("RGBA", (size, size), FOREST)
    mark = symbol(size, round(size * 0.62), IVORY)
    canvas.alpha_composite(mark)
    return canvas


def main() -> None:
    (RES / "drawable-nodpi").mkdir(parents=True, exist_ok=True)
    (RES / "drawable").mkdir(parents=True, exist_ok=True)
    (ROOT / "docs" / "ui-reference").mkdir(parents=True, exist_ok=True)

    # Adaptive foregrounds are transparent and keep the mark inside the 66dp safe zone.
    symbol(432, 250, IVORY).save(RES / "drawable-nodpi" / "ic_launcher_foreground.png", optimize=True)
    symbol(432, 250, (255, 255, 255, 255)).save(RES / "drawable-nodpi" / "ic_launcher_monochrome.png", optimize=True)
    symbol(512, 290, IVORY).save(RES / "drawable-nodpi" / "ic_launcher_splash.png", optimize=True)
    legacy(512).save(ROOT / "docs" / "ui-reference" / "d365os_launcher_icon_512.png", optimize=True)

    densities = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
    for density, size in densities.items():
        target = RES / f"mipmap-{density}"
        target.mkdir(parents=True, exist_ok=True)
        icon = legacy(size)
        icon.save(target / "ic_launcher.png", optimize=True)
        icon.save(target / "ic_launcher_round.png", optimize=True)


if __name__ == "__main__":
    main()
