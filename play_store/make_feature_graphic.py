#!/usr/bin/env python3
"""BebeSepeti Play Store feature graphic (1024x500) üretici."""
from PIL import Image, ImageDraw, ImageFont, ImageFilter

W, H = 1024, 500
FONT_BOLD = "assets/fonts/DejaVuSans-Bold.ttf"
FONT_REG = "assets/fonts/DejaVuSans.ttf"
ICON = "play_store/ic_play_512.png"
OUT = "play_store/feature_graphic_1024x500.png"

# --- Renkler (ikon paletinden) ---
TOP = (196, 220, 238)      # yumuşak mavi
BOT = (247, 240, 227)      # krem
INK = (58, 74, 92)         # koyu mavi-gri (başlık)
SUB = (92, 108, 124)       # slogan
ACCENT = (224, 138, 74)    # leylek gagası turuncusu

# --- Diyagonal degrade arka plan ---
base = Image.new("RGB", (W, H), TOP)
grad = Image.new("L", (W, H))
gd = grad.load()
for y in range(H):
    for x in range(0, W, 2):
        t = (x / W * 0.55 + y / H * 0.45)
        v = int(max(0, min(255, t * 255)))
        gd[x, y] = v
        if x + 1 < W:
            gd[x + 1, y] = v
bot = Image.new("RGB", (W, H), BOT)
bg = Image.composite(bot, base, grad)

# hafif doku için yumuşak beyaz benekler
draw = ImageDraw.Draw(bg, "RGBA")
for (cx, cy, r, a) in [(160, 90, 220, 26), (880, 420, 260, 22), (520, 60, 160, 18)]:
    draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(255, 255, 255, a))
bg = bg.filter(ImageFilter.GaussianBlur(0.6))
draw = ImageDraw.Draw(bg, "RGBA")

# --- İkon (solda, yumuşak gölgeyle) ---
icon = Image.open(ICON).convert("RGBA")
isz = 360
icon = icon.resize((isz, isz), Image.LANCZOS)
ix, iy = 70, (H - isz) // 2
# gölge
shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
sd = ImageDraw.Draw(shadow)
sd.rounded_rectangle([ix + 10, iy + 16, ix + isz + 10, iy + isz + 16], radius=64, fill=(40, 60, 80, 70))
shadow = shadow.filter(ImageFilter.GaussianBlur(14))
bg = Image.alpha_composite(bg.convert("RGBA"), shadow)
bg.paste(icon, (ix, iy), icon)
draw = ImageDraw.Draw(bg, "RGBA")

# --- Metinler (sağ) ---
tx = 486
right_margin = 28
avail = W - tx - right_margin

# Başlığı sığacak en büyük punto ile seç
title = "BebeSepeti"
tsize = 88
while tsize > 40:
    title_f = ImageFont.truetype(FONT_BOLD, tsize)
    tb = draw.textbbox((0, 0), title, font=title_f)
    if tb[2] - tb[0] <= avail:
        break
    tsize -= 2
title_w = tb[2] - tb[0]

sub_f = ImageFont.truetype(FONT_REG, 31)
tag_f = ImageFont.truetype(FONT_BOLD, 25)

draw.text((tx, 150), title, font=title_f, fill=INK)
# accent alt çizgi (başlık genişliğinin ~yarısı)
uy = 150 + tsize + 22
draw.rounded_rectangle([tx + 2, uy, tx + int(title_w * 0.55), uy + 9], radius=5, fill=ACCENT)

draw.text((tx, uy + 34), "Bebek ürünlerini fotoğraflayın,", font=sub_f, fill=SUB)
draw.text((tx, uy + 72), "yapay zekâ güvenliğini söylesin.", font=sub_f, fill=SUB)

# küçük rozet
badge = "📷  ANINDA ANALİZ"
# emoji DejaVu'da olmayabilir; sade metin kullan
badge = "ANINDA GÜVENLİK ANALİZİ"
bb = draw.textbbox((0, 0), badge, font=tag_f)
bw, bh = bb[2] - bb[0], bb[3] - bb[1]
padx, pady = 18, 10
by = uy + 118
draw.rounded_rectangle([tx, by, tx + bw + padx * 2, by + bh + pady * 2 + 6],
                       radius=20, fill=(255, 255, 255, 190))
draw.text((tx + padx, by + pady), badge, font=tag_f, fill=ACCENT)

bg.convert("RGB").save(OUT, "PNG")
print("OK ->", OUT)
