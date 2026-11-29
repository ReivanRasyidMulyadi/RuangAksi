import os
from PIL import Image, ImageDraw

ROOT = r"e:\RuangAksi"
LOGO_PATH = os.path.join(ROOT, "assets", "images", "logo_ruangaksi.png")

def make_icon(size: int, padding_ratio: float = 0.14, bg_color=(255, 255, 255, 255), rounded=True):
    logo = Image.open(LOGO_PATH).convert("RGBA")
    canvas = Image.new("RGBA", (size, size), bg_color)
    inner = int(size * (1 - 2 * padding_ratio))
    logo_resized = logo.resize((inner, inner), Image.Resampling.LANCZOS)
    offset = ((size - inner) // 2, (size - inner) // 2)
    canvas.paste(logo_resized, offset, logo_resized)

    if rounded:
        mask = Image.new("L", (size, size), 0)
        draw = ImageDraw.Draw(mask)
        radius = int(size * 0.22)
        draw.rounded_rectangle([(0, 0), (size, size)], radius=radius, fill=255)
        out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        out.paste(canvas, (0, 0), mask)
        return out
    return canvas

def main():
    # Web icons
    make_icon(32, padding_ratio=0.08, rounded=True).save(os.path.join(ROOT, "web", "favicon.png"))
    make_icon(192, padding_ratio=0.12, rounded=True).save(os.path.join(ROOT, "web", "icons", "Icon-192.png"))
    make_icon(512, padding_ratio=0.12, rounded=True).save(os.path.join(ROOT, "web", "icons", "Icon-512.png"))
    make_icon(192, padding_ratio=0.22, bg_color=(53, 106, 61, 255), rounded=False).save(
        os.path.join(ROOT, "web", "icons", "Icon-maskable-192.png")
    )
    make_icon(512, padding_ratio=0.22, bg_color=(53, 106, 61, 255), rounded=False).save(
        os.path.join(ROOT, "web", "icons", "Icon-maskable-512.png")
    )

    # Android mipmap launcher icons
    android_sizes = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }
    res_dir = os.path.join(ROOT, "android", "app", "src", "main", "res")
    for folder, sz in android_sizes.items():
        out_dir = os.path.join(res_dir, folder)
        if os.path.isdir(out_dir):
            make_icon(sz, padding_ratio=0.12, rounded=True).save(os.path.join(out_dir, "ic_launcher.png"))

    print("Generated web & Android launcher icons from logo_ruangaksi.png")

if __name__ == "__main__":
    main()
