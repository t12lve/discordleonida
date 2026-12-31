"""Génère les images de l'assistant Inno Setup (installeur/images) pour DiscordLeonida.
Palette Onyx & Blurple (#0C0D11 / #14161D / #5865F2) alignée sur l'UI mobile du mod."""
import math
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
ICON_SRC = ROOT / "scripts" / "phone_discord" / "icon.png"
OUT = ROOT / "installeur" / "images"
OUT.mkdir(parents=True, exist_ok=True)

ONYX_TOP = (12, 13, 17)
ONYX_BOT = (20, 22, 31)
BLURPLE = (88, 101, 242)


def make_bg(w: int, h: int, accents: bool = True) -> Image.Image:
    im = Image.new("RGBA", (w, h))
    px = im.load()
    for y in range(h):
        t = y / max(1, h - 1)
        br = ONYX_TOP[0] + (ONYX_BOT[0] - ONYX_TOP[0]) * t
        bg = ONYX_TOP[1] + (ONYX_BOT[1] - ONYX_TOP[1]) * t
        bb = ONYX_TOP[2] + (ONYX_BOT[2] - ONYX_TOP[2]) * t
        for x in range(w):
            dx = (x / max(1, w - 1)) - 0.50
            dy = t - 0.34
            glow = max(0.0, 1.0 - math.hypot(dx * 1.45, dy * 1.2) * 1.25)
            r = min(255, int(br + glow * 26))
            g = min(255, int(bg + glow * 30))
            b = min(255, int(bb + glow * 64))
            px[x, y] = (r, g, b, 255)
    if accents:
        sw, sh = w * 2, h * 2
        ov = Image.new("RGBA", (sw, sh), (0, 0, 0, 0))
        d = ImageDraw.Draw(ov, "RGBA")
        # Clean subtle Blurple accent bar & hairline (no flashy neon slop)
        d.rectangle((0, sh - 18, sw, sh), fill=(*BLURPLE, 235))
        d.rectangle((0, sh - 22, sw, sh - 18), fill=(255, 255, 255, 45))
        im.alpha_composite(ov.resize((w, h), Image.LANCZOS))
    return im


def load_font(size: int, bold: bool = True) -> ImageFont.ImageFont:
    candidates = (
        [r"C:\Windows\Fonts\segoeuib.ttf", r"C:\Windows\Fonts\arialbd.ttf"]
        if bold
        else [r"C:\Windows\Fonts\segoeui.ttf", r"C:\Windows\Fonts\arial.ttf"]
    )
    for fp in candidates:
        if Path(fp).is_file():
            try:
                return ImageFont.truetype(fp, size)
            except Exception:
                pass
    return ImageFont.load_default()


def main() -> None:
    icon = Image.open(ICON_SRC).convert("RGBA")

    # Side banner: 328x628 (@2x) and 164x314 (1x)
    cote = make_bg(328, 628, accents=True)
    ic_big = icon.resize((156, 156), Image.LANCZOS)
    cote.alpha_composite(ic_big, ((cote.width - ic_big.width) // 2, 136))

    draw = ImageDraw.Draw(cote, "RGBA")
    f_title = load_font(34, bold=True)
    f_sub = load_font(17, bold=False)
    f_tag = load_font(14, bold=False)

    t1, t2 = "Discord", "Leonida"
    w1 = draw.textlength(t1, font=f_title)
    w2 = draw.textlength(t2, font=f_title)
    x0 = (cote.width - (w1 + w2)) / 2
    draw.text((x0, 326), t1, font=f_title, fill=(242, 243, 245, 255))
    draw.text((x0 + w1, 326), t2, font=f_title, fill=(139, 149, 255, 255))

    sub = "Native 3D Phone App"
    ws = draw.textlength(sub, font=f_sub)
    draw.text(((cote.width - ws) / 2, 374), sub, font=f_sub, fill=(168, 174, 188, 255))

    tag = "GTA VI  •  VISE  •  WebView2"
    wt = draw.textlength(tag, font=f_tag)
    draw.text(((cote.width - wt) / 2, 558), tag, font=f_tag, fill=(132, 138, 152, 220))

    # Small header icon: 110x116 (@2x) and 55x58 (1x)
    petit = make_bg(110, 116, accents=False)
    ic_sm = icon.resize((84, 84), Image.LANCZOS)
    petit.alpha_composite(ic_sm, ((petit.width - ic_sm.width) // 2, (petit.height - ic_sm.height) // 2))

    for nom, im in (("cote", cote), ("petit", petit)):
        rgb = im.convert("RGB")
        rgb.save(OUT / f"{nom}@2x.bmp")
        rgb.resize((rgb.width // 2, rgb.height // 2), Image.LANCZOS).save(OUT / f"{nom}.bmp")

    ico_out = OUT / "DiscordLeonida.ico"
    icon.save(ico_out, format="ICO", sizes=[(256, 256), (128, 128), (64, 64), (48, 48), (32, 32), (16, 16)])
    print(f"ok {OUT}")


if __name__ == "__main__":
    main()
