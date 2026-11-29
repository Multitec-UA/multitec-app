"""Contact sheets png/_sheet-N.png: 6 labelled renders each (3 x 2), from manifest.txt.
Phone screens use the 390x844 render; desktop screens get a sheet of their own (2 x 2)."""
import os
from PIL import Image, ImageDraw, ImageFont
D = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
import importlib.util
spec = importlib.util.spec_from_file_location("gen", os.path.join(D, "_build", "gen.py"))
TITLES = {}
for line in open(os.path.join(D, "_build", "gen.py"), encoding="utf-8"):
    line = line.strip()
    if line.startswith('("') and '", "' in line:
        parts = line.split('"')
        TITLES[parts[1]] = parts[3]
rows = [l.split() for l in open(os.path.join(D, "_build", "manifest.txt"))]
font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 22)
BG, FG = (60, 64, 64), (246, 246, 246)
def label(n, t): return f"{n.split('-')[0]} {TITLES.get(n, n)} ({'claro' if t == 'light' else 'oscuro'})"
phone = [(n, t) for n, t, k in rows if k == "phone"]
desk = [(n, t, "") for n, t, k in rows if k == "desk"] + [(n, t, "-1024") for n, t, k in rows if k == "desk1024"]
count = 0
W, H, PAD, CH = 540, 1169, 30, 50
for i in range(0, len(phone), 6):
    chunk = phone[i:i+6]
    sheet = Image.new("RGB", (3*W+4*PAD, 2*(H+CH)+3*PAD), BG); d = ImageDraw.Draw(sheet)
    for j, (n, t) in enumerate(chunk):
        im = Image.open(os.path.join(D, "png", f"{n}-{t}.png")).convert("RGB").resize((W, H), Image.LANCZOS)
        x = PAD + (j % 3)*(W+PAD); y = PAD + (j // 3)*(H+CH+PAD)
        d.text((x, y+8), label(n, t), fill=FG, font=font); sheet.paste(im, (x, y+CH))
    count += 1; sheet.save(os.path.join(D, "png", f"_sheet-{count}.png"))
W2, H2 = 960, 600
for i in range(0, len(desk), 4):
    sheet = Image.new("RGB", (2*W2+3*PAD, 2*(H2+CH)+3*PAD), BG); d = ImageDraw.Draw(sheet)
    for j, (n, t, suf) in enumerate(desk[i:i+4]):
        im = Image.open(os.path.join(D, "png", f"{n}-{t}{suf}.png")).convert("RGB")
        im = im.resize((W2, int(im.height*W2/im.width)), Image.LANCZOS).crop((0, 0, W2, H2))
        x = PAD + (j % 2)*(W2+PAD); y = PAD + (j // 2)*(H2+CH+PAD)
        d.text((x, y+8), label(n, t) + (" 1024 px" if suf else " 1280 px"), fill=FG, font=font); sheet.paste(im, (x, y+CH))
    count += 1; sheet.save(os.path.join(D, "png", f"_sheet-{count}.png"))
print("sheets", count)
