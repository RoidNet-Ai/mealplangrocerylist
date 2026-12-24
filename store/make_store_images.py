#!/usr/bin/env python3
"""Generate saturated, high-contrast store images for Meal Plan & Grocery List.

Inputs : fastlane/screenshots/{en-US,ar-SA}/raw/01..10.png (1080x2290)
Outputs: Apple designed 1320x2868 + 1179x2556, header 3840x1646,
         search 3840x2560, Play phoneScreenshots 1080x1920 (01..08),
         featureGraphic 1024x500.  EN + AR.

Arabic shaping relies on libraqm (PIL features.check('raqm')) with
direction='rtl'.  No commit/push is done here; files are written in place.
"""
import os
from PIL import Image, ImageDraw, ImageFilter, ImageFont, features

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
assert features.check("raqm"), "libraqm required for correct Arabic shaping"

# ---------------------------------------------------------------- fonts
def pick_font(candidates):
    for c in candidates:
        if os.path.exists(c):
            return c
    raise FileNotFoundError(candidates)

# Both faces live in the repo. They used to fall back to /usr/share/fonts, which
# made the frames reproducible only on a machine that had Noto installed.
EN_BOLD = pick_font([f"{ROOT}/assets/fonts/NotoSans-Bold.ttf",
                     f"{ROOT}/assets/fonts/NotoSans-Regular.ttf"])
EN_REG = pick_font([f"{ROOT}/assets/fonts/NotoSans-Regular.ttf"])
AR_BOLD = f"{ROOT}/assets/fonts/Almarai-Bold.ttf"
AR_REG = f"{ROOT}/assets/fonts/Almarai-Regular.ttf"

def font(lang, size, bold=True):
    if lang == "ar":
        return ImageFont.truetype(AR_BOLD if bold else AR_REG, size)
    return ImageFont.truetype(EN_BOLD if bold else EN_REG, size)

# ---------------------------------------------------------------- palette
# (bg_top, bg_bottom, accent) -- rich saturated, alternating. Cream text.
CREAM = (255, 248, 236)
PALETTES = [
    ((13, 74, 40),  (22, 112, 58),  (245, 176, 65)),    # deep green / amber accent
    ((164, 24, 22), (203, 42, 32),  (255, 205, 92)),    # tomato red / gold accent
    ((176, 74, 4),  (222, 108, 8),  (255, 240, 200)),   # burnt amber-orange
    ((52, 64, 14),  (86, 102, 24),  (245, 176, 65)),    # dark olive
]

# ------------------------------------------------------------- headlines
# (lines, subtitle) per raw slot; honest claims only.
EN = [
    (["Your whole week", "of dinners, planned"], "105 recipes, each with its cost"),
    (["Dinners sized", "for your family"], "Servings and times at a glance"),
    (["One grocery list", "for the whole week"], "Grouped by aisle, pantry first"),
    (["Shop only", "what's missing"], "Pantry packs check what you have"),
    (["Your plans stay", "on your phone"], "The last 10 weeks, saved on-device"),
    (["Quantities scale", "to your table"], "Every amount follows your headcount"),
    (["Chicken, fish or", "vegetarian — your call"], "Cook once, eat twice if you like"),
    (["105 recipes.", "Every one costed."], "Works fully offline"),
    (["Don't like it?", "Shuffle it."], "Swap any dinner in one tap"),
    (["Share the list", "in one tap"], "Copy it or send it to the shopper"),
]
AR = [
    (["عشاء أسبوعك", "مخطّط بالكامل"], "١٠٥ وصفة، كل واحدة بتكلفتها"),
    (["وجبات على مقاس", "عائلتك"], "الحصص والأوقات بنظرة واحدة"),
    (["قائمة تسوّق واحدة", "للأسبوع كله"], "مرتّبة حسب القسم، والمؤونة أولًا"),
    (["يعمل دون إنترنت", "بالكامل"], "خططك محفوظة على جهازك"),
    (["١٠٥ وصفة", "جاهزة لأسبوعك"], "مصنّفة حسب النوع والوقت"),
    (["الكميات على عدد", "أفراد عائلتك"], "كل مقدار يتبع عدد الأشخاص"),
    (["دجاج، سمك، أو نباتي", "— اختيارك أنت"], "اطبخ مرة وكُل مرتين إن أردت"),
    (["عربي وإنجليزي", "في تطبيق واحد"], "بدّل اللغة في أي وقت"),
    (["ما عجبتك الوجبة؟", "بدّلها"], "استبدل أي عشاء بضغطة واحدة"),
    (["شارك القائمة", "بضغطة واحدة"], "انسخها أو أرسلها لمن يتسوّق"),
]
BRAND = {"en": "MEAL PLAN & GROCERY LIST", "ar": "خطة الوجبات وقائمة التسوق"}

# ---------------------------------------------------------------- helpers
def gradient(w, h, top, bottom):
    img = Image.new("RGB", (1, h))
    for y in range(h):
        t = y / max(h - 1, 1)
        img.putpixel((0, y), tuple(int(top[i] + (bottom[i] - top[i]) * t)
                                    for i in range(3)))
    return img.resize((w, h))

def decorate(img, accent, seed):
    """Large soft translucent circles + a thin ring + dot grid. Subtle."""
    w, h = img.size
    layer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    s = w / 1320.0
    # big circle bleeding off a corner (alternates by seed)
    cx = w * (1.02 if seed % 2 == 0 else -0.02)
    cy = h * (0.06 if seed % 3 else 0.94)
    r = w * 0.62
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(255, 255, 255, 26))
    r2 = w * 0.40
    cx2 = w * (-0.05 if seed % 2 == 0 else 1.05)
    cy2 = h * (0.97 if seed % 3 else 0.03)
    d.ellipse([cx2 - r2, cy2 - r2, cx2 + r2, cy2 + r2], fill=(0, 0, 0, 30))
    # accent ring
    rx, ry, rr = w * (0.90 if seed % 2 else 0.10), h * 0.30, 90 * s
    d.ellipse([rx - rr, ry - rr, rx + rr, ry + rr],
              outline=accent + (110,), width=max(3, int(7 * s)))
    # dot grid
    gx = w * (0.06 if seed % 2 == 0 else 0.86)
    gy = h * 0.155
    step, dr = 44 * s, 6 * s
    for i in range(4):
        for j in range(3):
            x, y = gx + i * step, gy + j * step
            d.ellipse([x - dr, y - dr, x + dr, y + dr], fill=(255, 255, 255, 70))
    img.paste(Image.alpha_composite(img.convert("RGBA"), layer).convert("RGB"),
              (0, 0))
    return img

def rounded(im, radius):
    mask = Image.new("L", im.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, im.size[0] - 1, im.size[1] - 1],
                                           radius=radius, fill=255)
    out = Image.new("RGBA", im.size, (0, 0, 0, 0))
    out.paste(im, (0, 0), mask)
    return out

def phone(shot_path, width):
    """Screenshot inside a clean dark bezel with rounded corners."""
    shot = Image.open(shot_path).convert("RGB")
    bez = max(10, int(width * 0.016))
    inner_w = width - 2 * bez
    inner_h = int(inner_w * shot.height / shot.width)
    shot = shot.resize((inner_w, inner_h), Image.LANCZOS)
    h = inner_h + 2 * bez
    frame = Image.new("RGBA", (width, h), (16, 16, 18, 255))
    frame.paste(rounded(shot, int(width * 0.055)), (bez, bez),
                rounded(shot, int(width * 0.055)))
    frame = rounded(frame, int(width * 0.075))
    # subtle top glint line on bezel
    d = ImageDraw.Draw(frame)
    d.rounded_rectangle([1, 1, width - 2, h - 2], radius=int(width * 0.075),
                        outline=(255, 255, 255, 46), width=2)
    return frame

def paste_shadow(base, img, x, y, blur=42, alpha=150, dy=26):
    sh = Image.new("RGBA", img.size, (0, 0, 0, 0))
    sh.paste((0, 0, 0, alpha), (0, 0), img.split()[3])
    sh = sh.filter(ImageFilter.GaussianBlur(blur))
    base.paste(sh, (x, y + dy), sh)
    base.paste(img, (x, y), img)

def text_w(draw, s, fnt, lang):
    kw = {"direction": "rtl", "language": "ar"} if lang == "ar" else {}
    box = draw.textbbox((0, 0), s, font=fnt, **kw)
    return box[2] - box[0]

def draw_text(draw, xy, s, fnt, lang, fill=CREAM, anchor="mm"):
    kw = {"direction": "rtl", "language": "ar"} if lang == "ar" else {}
    draw.text(xy, s, font=fnt, fill=fill, anchor=anchor, **kw)

def fit_font(draw, lines, lang, start, max_w, bold=True):
    size = start
    while size > 20:
        fnt = font(lang, size, bold)
        if all(text_w(draw, ln, fnt, lang) <= max_w for ln in lines):
            return fnt, size
        size -= 4
    return font(lang, size, bold), size

# ---------------------------------------------------------------- layouts
def portrait(W, H, lang, idx, shot):
    top, bottom, accent = PALETTES[idx % len(PALETTES)]
    img = decorate(gradient(W, H, top, bottom), accent, idx)
    d = ImageDraw.Draw(img)
    lines, sub = (EN if lang == "en" else AR)[idx]
    u = W / 1320.0
    # brand kicker
    bf = font(lang, int(40 * u), bold=True)
    draw_text(d, (W / 2, 92 * u), BRAND[lang], bf, lang, fill=accent)
    # headline
    hf, hs = fit_font(d, lines, lang, int(118 * u), W * 0.90)
    lh = hs * 1.22
    y = 168 * u + lh / 2
    for ln in lines:
        draw_text(d, (W / 2, y), ln, hf, lang)
        y += lh
    # accent bar + subtitle
    bar_y = y + 6 * u
    bw = 150 * u
    d.rounded_rectangle([W / 2 - bw / 2, bar_y, W / 2 + bw / 2, bar_y + 13 * u],
                        radius=6 * u, fill=accent)
    sf = font(lang, int(47 * u), bold=False)
    draw_text(d, (W / 2, bar_y + 62 * u), sub, sf, lang,
              fill=(255, 248, 236))
    # phone, fully visible
    head_bottom = bar_y + 118 * u
    avail_h = H - head_bottom - 64 * u
    pw = int(W * 0.72)
    ph = phone(shot, pw)
    if ph.height > avail_h:
        pw = int(pw * avail_h / ph.height)
        ph = phone(shot, pw)
    paste_shadow(img, ph, (W - pw) // 2, int(head_bottom),
                 blur=int(40 * u), dy=int(24 * u))
    return img

def chips(d, lang, items, x, y, u, accent, align="left"):
    fnt = font(lang, int(44 * u), bold=True)
    pad, gap, hgt = 34 * u, 22 * u, 84 * u
    widths = [text_w(d, t, fnt, lang) + 2 * pad for t in items]
    total = sum(widths) + gap * (len(items) - 1)
    cx = x if align == "left" else x - total
    for t, wdt in zip(items, widths):
        d.rounded_rectangle([cx, y, cx + wdt, y + hgt], radius=hgt / 2,
                            fill=(255, 255, 255), )
        draw_text(d, (cx + wdt / 2, y + hgt / 2), t, fnt, lang,
                  fill=(20, 60, 35))
        cx += wdt + gap
    return total

def header(lang, shots):
    W, H = 3840, 1646
    top, bottom, accent = PALETTES[0]
    img = decorate(gradient(W, H, top, bottom), accent, 0)
    d = ImageDraw.Draw(img)
    u = 2.0
    rtl = lang == "ar"
    tx = W - 260 if rtl else 260
    anchor = "rm" if rtl else "lm"
    title = (["Meal Plan &", "Grocery List"] if lang == "en"
             else ["خطة الوجبات", "وقائمة التسوق"])
    sub = ("Plan the week's dinners. Shop one list." if lang == "en"
           else "خطّط عشاء الأسبوع، وتسوّق بقائمة واحدة")
    hf, hs = fit_font(d, title, lang, 250, 1850)
    y = 300
    for ln in title:
        draw_text(d, (tx, y), ln, hf, lang, anchor=anchor)
        y += hs * 1.18
    d.rounded_rectangle([tx - (150 if rtl else 0), y - 40,
                         tx + (0 if rtl else 150), y - 40 + 16],
                        radius=8, fill=accent)
    sf = font(lang, 72, bold=False)
    draw_text(d, (tx, y + 90), sub, sf, lang, anchor=anchor)
    items = (["105 recipes", "4 dinners a week", "Offline"] if lang == "en"
             else ["١٠٥ وصفة", "٤ عشاءات أسبوعيًا", "دون إنترنت"])
    chips(d, lang, items, tx, y + 210, 1.55, accent,
          align="right" if rtl else "left")
    # two phones on the opposite side, slight tilt, mostly visible
    p1 = phone(shots[1], 700).rotate(3, expand=True, resample=Image.BICUBIC)
    p2 = phone(shots[2], 700).rotate(-3, expand=True, resample=Image.BICUBIC)
    if rtl:
        paste_shadow(img, p2, 180, 190, blur=36, dy=20)
        paste_shadow(img, p1, 760, 120, blur=36, dy=20)
    else:
        paste_shadow(img, p2, W - 880, 190, blur=36, dy=20)
        paste_shadow(img, p1, W - 1460, 120, blur=36, dy=20)
    return img

def search(lang, shots):
    W, H = 3840, 2560
    top, bottom, accent = PALETTES[1]  # tomato: loud in search results
    img = decorate(gradient(W, H, top, bottom), accent, 1)
    d = ImageDraw.Draw(img)
    title = ("Dinner planned. List ready." if lang == "en"
             else "العشاء مخطّط… والقائمة جاهزة")
    sub = ("105 recipes · one list · works offline" if lang == "en"
           else "١٠٥ وصفة · قائمة واحدة · يعمل دون إنترنت")
    bf = font(lang, 64, bold=True)
    draw_text(d, (W / 2, 170), BRAND[lang], bf, lang, fill=(255, 205, 92))
    hf, hs = fit_font(d, [title], lang, 215, W * 0.92)
    draw_text(d, (W / 2, 400), title, hf, lang)
    sf = font(lang, 76, bold=False)
    draw_text(d, (W / 2, 585), sub, sf, lang)
    # three phones
    picks = [shots[0], shots[1], shots[2]]
    pw = 1020
    phones = [phone(s, pw) for s in picks]
    gap = 90
    total = pw * 3 + gap * 2
    x = (W - total) // 2
    for i, ph in enumerate(phones):
        y = 760 if i == 1 else 850
        paste_shadow(img, ph, x, y, blur=44, dy=26)
        x += pw + gap
    return img

def feature(lang, shot):
    W, H = 1024, 500
    top, bottom, accent = PALETTES[0]
    img = decorate(gradient(W, H, top, bottom), accent, 2)
    d = ImageDraw.Draw(img)
    rtl = lang == "ar"
    tx = W - 56 if rtl else 56
    anchor = "rm" if rtl else "lm"
    title = (["Meal Plan &", "Grocery List"] if lang == "en"
             else ["خطة الوجبات", "وقائمة التسوق"])
    hf, hs = fit_font(d, title, lang, 74, 600)
    y = 128
    for ln in title:
        draw_text(d, (tx, y), ln, hf, lang, anchor=anchor)
        y += hs * 1.2
    d.rounded_rectangle([tx - (84 if rtl else 0), y - 14,
                         tx + (0 if rtl else 84), y - 14 + 9],
                        radius=4, fill=accent)
    sub = ("105 recipes · one list · offline" if lang == "en"
           else "١٠٥ وصفة · قائمة واحدة · دون إنترنت")
    sf, _ = fit_font(d, [sub], lang, 35, 610, bold=False)
    draw_text(d, (tx, y + 52), sub, sf, lang, anchor=anchor)
    ph = phone(shot, 262).rotate(-4 if rtl else 4, expand=True,
                                 resample=Image.BICUBIC)
    paste_shadow(img, ph, 44 if rtl else W - 330, 34, blur=18, dy=12)
    return img

# ---------------------------------------------------------------- main
def save(img, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.convert("RGB").save(path, "PNG", optimize=True)
    print(f"{path.replace(ROOT + '/', '')}  {img.width}x{img.height}")

def main():
    for lang, loc, play_loc in [("en", "en-US", "en-US"), ("ar", "ar-SA", "ar")]:
        raw = [f"{ROOT}/fastlane/screenshots/{loc}/raw/{i:02d}.png"
               for i in range(1, 11)]
        for i, shot in enumerate(raw):
            save(portrait(1320, 2868, lang, i, shot),
                 f"{ROOT}/fastlane/screenshots/{loc}/designed/{i+1:02d}.png")
            save(portrait(1179, 2556, lang, i, shot),
                 f"{ROOT}/fastlane/screenshots/{loc}/designed-1179x2556/{i+1:02d}.png")
            if i < 8:
                save(portrait(1080, 1920, lang, i, shot),
                     f"{ROOT}/fastlane/metadata/android/{play_loc}/images/"
                     f"phoneScreenshots/designed/{i+1:02d}.png")
        save(header(lang, raw),
             f"{ROOT}/fastlane/screenshots/{loc}/designed/header-3840x1646.png")
        save(search(lang, raw),
             f"{ROOT}/fastlane/screenshots/{loc}/designed/search-3840x2560.png")
        save(feature(lang, raw[0]),
             f"{ROOT}/fastlane/metadata/android/{play_loc}/images/featureGraphic.png")

if __name__ == "__main__":
    main()
