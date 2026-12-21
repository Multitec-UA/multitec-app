"""Shared pieces for the mockup generator. Output is plain HTML + CSS (one script tag sets the theme)."""
import datetime, random

TODAY = datetime.date(2026, 11, 20)
MES = ["ene","feb","mar","abr","may","jun","jul","ago","sep","oct","nov","dic"]
def fd(d): return f"{d.day} {MES[d.month-1]} {d.year}"
def days(d): return (d - TODAY).days

ICONS = {
 "check":"M9 16.2 4.8 12l-1.4 1.4L9 19 21 7l-1.4-1.4z",
 "arrow":"M12 4l-1.4 1.4L16.2 11H4v2h12.2l-5.6 5.6L12 20l8-8z",
 "back":"M20 11H7.8l5.6-5.6L12 4l-8 8 8 8 1.4-1.4L7.8 13H20z",
 "card":"M20 4H4a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2V6a2 2 0 0 0-2-2zm0 14H4v-6h16zm0-10H4V6h16z",
 "user":"M12 12a5 5 0 1 0 0-10 5 5 0 0 0 0 10zm0 2c-4 0-8 2-8 5v3h16v-3c0-3-4-5-8-5z",
 "cal":"M19 4h-1V2h-2v2H8V2H6v2H5a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6a2 2 0 0 0-2-2zm0 16H5V9h14zM7 11h4v4H7z",
 "grid":"M3 3h8v8H3zm10 0h8v8h-8zM3 13h8v8H3zm10 0h8v8h-8z",
 "hexhome":"M12 2l9 5v10l-9 5-9-5V7zm0 5.2-4.7 2.6v4.4L12 16.8l4.7-2.6V9.8z",
 "bell":"M12 22a2 2 0 0 0 2-2h-4a2 2 0 0 0 2 2zm6-6V11c0-3.1-1.6-5.6-5-6.3V4a1 1 0 0 0-2 0v.7C7.6 5.4 6 7.9 6 11v5l-2 2v1h16v-1z",
 "shield":"M12 1 3 5v6c0 5.5 3.8 10.7 9 12 5.2-1.3 9-6.5 9-12V5z",
 "dl":"M5 20h14v-2H5zM19 9h-4V3H9v6H5l7 7z",
 "x":"M19 6.4 17.6 5 12 10.6 6.4 5 5 6.4 10.6 12 5 17.6 6.4 19l5.6-5.6 5.6 5.6 1.4-1.4-5.6-5.6z",
 "info":"M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20zm1 15h-2v-6h2zm0-8h-2V7h2z",
 "lock":"M18 8h-1V6a5 5 0 0 0-10 0v2H6a2 2 0 0 0-2 2v10a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V10a2 2 0 0 0-2-2zM9 6a3 3 0 0 1 6 0v2H9z",
 "search":"M15.5 14h-.8l-.3-.3A6.5 6.5 0 1 0 14 15.5l.3.3v.8l5 5 1.5-1.5zm-6 0a4.5 4.5 0 1 1 0-9 4.5 4.5 0 0 1 0 9z",
 "star":"M12 17.3 18.2 21l-1.6-7L22 9.2l-7.2-.6L12 2 9.2 8.6 2 9.2 7.5 14 5.8 21z",
 "sun":"M12 7a5 5 0 1 0 0 10 5 5 0 0 0 0-10zM11 1h2v3h-2zm0 19h2v3h-2zM1 11h3v2H1zm19 0h3v2h-3zM4.2 5.6 5.6 4.2l2.1 2.1-1.4 1.4zm12.1 12.1 1.4-1.4 2.1 2.1-1.4 1.4zM5.6 19.8 4.2 18.4l2.1-2.1 1.4 1.4zM18.4 4.2l1.4 1.4-2.1 2.1-1.4-1.4z",
 "moon":"M12.3 2a10 10 0 1 0 9.7 12.3A8 8 0 0 1 12.3 2z",
 "globe":"M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20zm6.9 6h-3a15 15 0 0 0-1.4-3.6A8 8 0 0 1 18.9 8zM12 4c.8 1.2 1.5 2.5 1.9 4h-3.8c.4-1.5 1.1-2.8 1.9-4zM4.3 14a8 8 0 0 1 0-4h3.4a16 16 0 0 0 0 4zm.8 2h3a15 15 0 0 0 1.4 3.6A8 8 0 0 1 5.1 16zm3-8h-3a8 8 0 0 1 4.4-3.6A15 15 0 0 0 8.1 8zM12 20c-.8-1.2-1.5-2.5-1.9-4h3.8c-.4 1.5-1.100 2.800-1.900 4zm2.300-6H9.700a14 14 0 0 1 0-4h4.600a14 14 0 0 1 0 4zm.2 5.600A15 15 0 0 0 15.900 16h3a8 8 0 0 1-4.400 3.600zM16.300 14a16 16 0 0 0 0-4h3.400a8 8 0 0 1 0 4z",
 "ext":"M14 3v2h3.600l-9.800 9.800 1.400 1.400L19 6.400V10h2V3zM19 19H5V5h7V3H5a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7h-2z",
 "cloud":"M19.4 10a7.500 7.500 0 0 0-14.300 2A5 5 0 0 0 6 22h13a4.500 4.500 0 0 0 .4-12z",
 "cube":"M12 2 3 7v10l9 5 9-5V7zm0 2.300 5.800 3.200L12 10.700 6.200 7.500zM5 9.200l6 3.300v7L5 16.200zm8 10.300v-7l6-3.300v7z",
 "book":"M18 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V4a2 2 0 0 0-2-2zM6 4h5v8l-2.500-1.500L6 12z",
 "info2":"M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20zm-1 5h2v2h-2zm0 4h2v6h-2z",
 "claude":"M12 2l2.200 6.300L21 9l-5 4.500L17.500 21 12 17.300 6.500 21 8 13.500 3 9l6.800-.7z",
 "people":"M16 11a3 3 0 1 0 0-6 3 3 0 0 0 0 6zm-8 0a3 3 0 1 0 0-6 3 3 0 0 0 0 6zm0 2c-2.300 0-7 1.200-7 3.500V19h14v-2.500C15 14.200 10.300 13 8 13zm8 0c-.3 0-.6 0-1 .1 1.200.9 2 2 2 3.400V19h6v-2.500c0-2.300-4.700-3.500-7-3.500z",
 "board":"M3 3h18v4H3zm0 6h8v12H3zm10 0h8v5h-8zm0 7h8v5h-8z",
 "wifi":"M12 3C7.800 3 4 4.700 1 7.400L12 21 23 7.400C20 4.700 16.200 3 12 3z",
 "pin":"M12 2a7 7 0 0 0-7 7c0 5.300 7 13 7 13s7-7.700 7-13a7 7 0 0 0-7-7zm0 9.500A2.500 2.500 0 1 1 12 6.500a2.500 2.500 0 0 1 0 5z",
 "clock":"M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20zm1 11h-5v-2h3V6h2z",
 "swap":"M6.990 11 3 15l3.990 4v-3H14v-2H6.990zM21 9l-3.990-4v3H10v2h7.010v3z",
 "flag":"M14.400 6 14 4H5v17h2v-7h5.600l.4 2h7V6z",
 "plus":"M19 13h-6v6h-2v-6H5v-2h6V5h2v6h6z",
 "home":"M12 3 2 12h3v8h6v-6h2v6h6v-8h3z",
 "mail":"M20 4H4a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2V6a2 2 0 0 0-2-2zm0 4-8 5-8-5V6l8 5 8-5z",
 "door":"M5 3h14v18h-3V5H8v16H5zm6 8h2v2h-2zM3 21h18v-2H3z",
 "copy":"M16 1H4a2 2 0 0 0-2 2v14h2V3h12zm3 4H8a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h11a2 2 0 0 0 2-2V7a2 2 0 0 0-2-2zm0 16H8V7h11z",
 "alert":"M12 2 1 21h22zm1 15h-2v-2h2zm0-4h-2V9h2z",
 "off":"M2.8 4.2 4.2 2.8 21.200 19.800l-1.400 1.400-3.100-3.100A9 9 0 0 0 12 17c-1.500 0-3 .4-4.200 1L12 21l2-2.500zM12 3C8.700 3 5.600 4.200 3.200 6.200l1.500 1.800A12 12 0 0 1 12 5.500c2 0 4 .5 5.800 1.400l1.500-1.900A14 14 0 0 0 12 3z",
 "logout":"M10 17v-3H3v-4h7V7l5 5zm4-14h6a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-6v-2h6V5h-6z",
}
def ic(name, cls="ic"):
    return f'<svg class="{cls}" viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="{ICONS[name]}"/></svg>'

HEXMARK = '<svg viewBox="0 0 32 32" aria-hidden="true"><path d="M16 1 31 8.5 31 23.5 16 31 1 23.5 1 8.5Z"/></svg>'

def ring(frac, size=112, num="", unit="", state="ok", numsize=None, dash=False):
    """Hexagon ring meter. frac 0..1 = share of the period still left."""
    p = max(0, min(100, round(frac*100, 1)))
    cls = "prog off" if state == "off" else "prog"
    track = "track dash" if dash else "track"
    prog = "" if dash or p <= 0 else f'<path class="{cls}" d="M30 6H90L114 52 90 98H30L6 52Z" pathLength="100" stroke-dasharray="{p} 100"/>'
    ns = f' style="font-size:{numsize}px"' if numsize else ""
    return (f'<div class="ring" style="width:{size}px;height:{round(size*0.866)}px">'
            f'<svg viewBox="0 0 120 104" aria-hidden="true"><path class="{track}" d="M30 6H90L114 52 90 98H30L6 52Z" pathLength="100"/>{prog}</svg>'
            f'<div class="mid"><span class="num"{ns}>{num}</span><span class="unit">{unit}</span></div></div>')

def qr(seed=7):
    rnd = random.Random(seed); cells = []
    def finder(r, c): return (r < 7 and c < 7) or (r < 7 and c > 13) or (r > 13 and c < 7)
    for r in range(21):
        for c in range(21):
            if finder(r, c):
                rr, cc = r % 14 if r > 13 else r, c % 14 if c > 13 else c
                rr = r if r < 7 else r - 14; cc = c if c < 7 else c - 14
                on = rr in (0, 6) or cc in (0, 6) or (2 <= rr <= 4 and 2 <= cc <= 4)
            else: on = rnd.random() < .48
            cells.append(f'<i class="{"" if on else "w"}"></i>')
    return '<div class="qr" role="img" aria-label="Código QR de ejemplo">' + "".join(cells) + '</div>'

TABS = [("sus","Planes","hexhome"),("agenda","Agenda","cal"),("serv","Servicios","grid"),("yo","Yo","user")]
def tabbar(active, junta=False):
    tabs = TABS + ([("junta","Junta","board")] if junta else [])
    out = []
    for k, label, icon in tabs:
        cur = ' aria-current="page"' if k == active else ''
        out.append(f'<a href="#" class="{"on" if k==active else ""}"{cur}>{ic(icon)}<span>{label}</span></a>')
    return '<nav class="tabbar" aria-label="Navegación principal">' + "".join(out) + '</nav>'

def appbar_home(initial="L", dot=True):
    return (f'<header class="appbar"><div class="brand">{HEXMARK}<span>Multitec</span></div>'
            f'<a class="act" href="#" aria-label="Avisos">{ic("bell")}{"<span class=dot></span>" if dot else ""}</a><a class="avatar" href="#" aria-label="Mi perfil">{initial}</a></header>')

def appbar_back(title, right=""):
    return f'<header class="appbar"><a class="back" href="#" aria-label="Volver">{ic("back")}</a><h1>{title}</h1>{right}</header>'

STATUS = '<div class="status"><span>9:41</span><span class="sig"><span>5G</span><i></i></span></div>'

def page(fname_title, body, bar="", appbar="", fade=True, theme="light"):
    return f'''<!doctype html>
<html lang="es" data-theme="{theme}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>{fname_title} | Multitec app v2 (mockup)</title>
<link rel="stylesheet" href="tokens.css">
<link rel="stylesheet" href="mockup.css">
<script>var q=new URLSearchParams(location.search);if(q.get("theme"))document.documentElement.setAttribute("data-theme",q.get("theme"));if(q.has("full"))document.documentElement.classList.add("full");addEventListener("load",function(){{document.body.setAttribute("data-h",document.querySelector(".phone").offsetHeight)}});</script>
</head>
<body>
<a class="tt" href="?theme=dark">Oscuro</a>
<div class="phone">
{STATUS}
{appbar}
<main class="content">
{body}
</main>
{bar}
</div>
</body>
</html>
'''
def li(icon, title, sub="", right="", out=False):
    r = right or ic("arrow", "ic chev")
    return (f'<div><span class="hexicon{" out" if out else ""}">{ic(icon)}</span><span class="grow"><b>{title}</b>'
            f'{f"<div class=sub>{sub}</div>" if sub else ""}</span>{r}</div>')

def ticks(total, elapsed, label=""):
    t = "".join(f'<i class="{"o" if i < elapsed else ""}"></i>' for i in range(total))
    return f'<div class="ticks" role="img" aria-label="{label}">{t}</div>'
def updated(n=4):
    return f'<p class="updated">Actualizado hace {n} min</p>'
