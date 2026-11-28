import os
D = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
exec(open(os.path.join(D, "_build", "sheets.py")).read().split("items = []")[0].split("from PIL")[0])  # nothing heavy
CAP = {"01A":"01A Home A: anillos","01B":"01B Home B: héroe + cinta","01C":"01C Home C: doce meses","02":"02 Seis estados de la cuota","03":"03 Cuota: gestionar","04":"04 Renovar","05":"05 Pagar y cambiar tarjeta","06":"06 Cancelar, paso 1","06b":"06 Cancelar, paso 2","07":"07 Unirse (visitante)","08":"08 Claude: gestionar","09":"09 Claude: solicitar","10":"10 Claude: cancelar","11":"11 Agenda","12":"12 Servicios","13":"13 Minecraft","14":"14 Yo","15":"15 Junta","16":"16 Barra inferior"}
rows = [l.split() for l in open(os.path.join(D, "_build", "manifest.txt"))]
names = []
for n, t in rows:
    if n not in names: names.append(n)
out = ['<!doctype html><html lang="es" data-theme="light"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Multitec app v2: mockups</title><link rel="stylesheet" href="tokens.css"><style>body{font-family:var(--font);background:var(--ink);color:var(--text);padding:var(--s4);margin:0}h1{text-transform:uppercase;font-size:var(--t-lg)}h2{font-size:var(--t-base);text-transform:uppercase;letter-spacing:.08em;margin:var(--s5) 0 var(--s3)}h2::after{content:"";display:block;width:40px;height:4px;background:var(--accent);margin-top:4px}.g{display:flex;flex-wrap:wrap;gap:var(--s4)}figure{margin:0;width:195px}figure img{width:195px;height:422px;border:1px solid var(--line);display:block}figcaption{font-size:var(--t-sm);margin-top:var(--s1)}a{color:var(--accent)}p{color:var(--text-dim)}</style></head><body><h1>Multitec app v2: mockups</h1><p>Datos inventados. Cada pantalla es un HTML de 390x844 (añade ?theme=dark para el modo oscuro). Pulsa una imagen para abrir el HTML.</p>']
groups = [("Suscripciones (el núcleo)", ["01A","01B","01C","02","03","04","05","06","06b","07"]), ("Claude Team", ["08","09","10"]), ("Resto de la app", ["11","12","13","14","15","16"])]
for title, keys in groups:
    out.append(f"<h2>{title}</h2><div class='g'>")
    for n in names:
        k = n.split("-")[0]
        if k not in keys: continue
        for nn, t in rows:
            if nn == n:
                out.append(f"<figure><a href='{n}.html?theme={t}'><img src='png/{n}-{t}.png' alt='{CAP[k]} ({t})' loading='lazy'></a><figcaption>{CAP[k]}<br>{'claro' if t=='light' else 'oscuro'}</figcaption></figure>")
    out.append("</div>")
out.append("<h2>Hojas de contacto</h2><div class='g'>" + "".join(f"<a href='png/_contact-sheet-{i}.png'>Hoja {i}</a>" for i in range(1, 5)) + "</div></body></html>")
open(os.path.join(D, "index.html"), "w").write("\n".join(out))
