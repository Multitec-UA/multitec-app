"""Builds png/_contact-sheet-N.png (3 x 2 screens each, 540 px per screen) from manifest.txt."""
import os
from PIL import Image, ImageDraw, ImageFont
D = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
CAP = {
 "01A":"01A Planes A: recomendada","01B":"01B Planes B: héroe","01C":"01C Planes C: doce meses",
 "02":"02 Ocho estados de cuota","02b":"02b Seis estados de Claude","03":"03 Cuota: gestionar","04":"04 Renovar","04b":"04b Renovación automática","05":"05 Tarjeta y recibos",
 "06":"06 Cancelar cuota 1","06b":"06 Cancelar cuota 2","06c":"06c Cuota cancelada","07":"07 Unirse","08":"08 Claude: gestionar",
 "09":"09 Claude: pedir","10":"10 Cancelar plaza 1","10b":"10 Cancelar plaza 2","11":"11 Agenda","12":"12 Servicios","13":"13 Minecraft",
 "14":"14 Yo","15":"15 Junta","16":"16 Barra inferior","17":"17 Avisos","18":"18 Sin conexión y error","19":"19 Mi solicitud"}
items = []
for line in open(os.path.join(D, "_build", "manifest.txt")):
    name, theme = line.split()
    items.append((name, theme))
items.sort(key=lambda x: (x[1] == "dark", x[0]))   # light first, dark after
font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 21)
W, H, PAD, CH = 540, 1125, 30, 56
per = 6
for si in range(0, len(items), per):
    chunk = items[si:si+per]
    sheet = Image.new("RGB", (3*W+4*PAD, 2*(H+CH)+3*PAD), (60, 64, 64))
    d = ImageDraw.Draw(sheet)
    for i, (name, theme) in enumerate(chunk):
        im = Image.open(os.path.join(D, "png", f"{name}-{theme}.png")).convert("RGB").resize((W, H), Image.LANCZOS)
        x = PAD + (i % 3)*(W+PAD); y = PAD + (i // 3)*(H+CH+PAD)
        key = name.split("-")[0]
        d.text((x, y), f"{CAP[key]} ({'claro' if theme=='light' else 'oscuro'})", fill=(246, 246, 246), font=font)
        sheet.paste(im, (x, y+CH))
    sheet.save(os.path.join(D, "png", f"_contact-sheet-{si//per+1}.png"))
print("sheets", (len(items)+per-1)//per)
