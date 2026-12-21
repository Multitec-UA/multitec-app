"""Design round D (v2) mockup generator. Plain HTML + CSS; one script tag sets the theme.

Run: python3 _build/gen.py && sh _build/render.sh && python3 -I _build/sheets.py
"Today" in every mockup is 29 nov 2026. Each Claude account is billed on the day of ITS
workspace (claude-seats `workspaces.charge_day`): MultitecUA on the 28th (constant),
Multitecua-Teams on the day of its mirror's `next_charge_at` (2026-12-26 when read on
2026-11-29, so the 26th). First charges are claude-seats' `first_charge_plan` for that day:
main 28th: Premium 43,50 EUR, Estándar 9,67 EUR; second 26th: Premium 40,50 EUR, Estándar 9,00 EUR.
All people and card numbers are invented.
"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "..", "mockups", "_build"))
from lib import ICONS, qr  # noqa: E402  (v1 icon paths and the fake QR)

OUT = os.path.join(HERE, "..")
ICONS = dict(ICONS)
ICONS.update({
 "spark": "M12 1.5l1.6 6.1 5.5-3.1-3.1 5.5 6.1 1.6-6.1 1.6 3.1 5.5-5.5-3.1L12 22.5l-1.6-6.1-5.5 3.1 3.1-5.5L1.9 12.4 8 10.8 4.9 5.3l5.5 3.1z",
 "chat": "M4 3h16a2 2 0 0 1 2 2v11a2 2 0 0 1-2 2H8l-5 4V5a2 2 0 0 1 1-2zm3 6v2h10V9zm0 4v2h7v-2z",
 "contacts": "M19 3H5a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V5a2 2 0 0 0-2-2zm-7 3a3 3 0 1 1 0 6 3 3 0 0 1 0-6zm6 12H6v-1c0-2 4-3.1 6-3.1s6 1.1 6 3.1z",
 "drive": "M8.2 3h7.6l6.2 10.7-3.8 6.6H5.8L2 13.7zm.9 2-4.8 8.4h4.4L13.5 5zm6.2 1-4.8 8.4h9.6zM7.6 15.4l-2 3.4h12.6l2-3.4z",
 "game": "M7 6h10a5 5 0 0 1 5 5v2a5 5 0 0 1-9 3h-2a5 5 0 0 1-9-3v-2a5 5 0 0 1 5-5zm-1 3v2H4v2h2v2h2v-2h2v-2H8V9zm9.5 1a1.5 1.5 0 1 0 0 3 1.5 1.5 0 0 0 0-3zm3 0a1.5 1.5 0 1 0 0 3 1.5 1.5 0 0 0 0-3z",
 "doc": "M6 2h8l6 6v12a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2zm7 1.5V9h5.5zM8 13v2h8v-2zm0 4v2h6v-2z",
 "edit": "M3 17.2V21h3.8L17.8 9.9l-3.8-3.8zM20.7 7c.4-.4.4-1 0-1.4l-2.3-2.3a1 1 0 0 0-1.4 0l-1.8 1.8 3.8 3.8z",
 "portal": "M3 4h18v16H3zm2 2v12h14V6zm2 2h4v4H7zm6 0h4v2h-4zm0 4h4v2h-4zm-6 2h4v2H7z",
 "euro": "M15 4c-3.4 0-6.3 2.1-7.4 5H5v2h2.1a8 8 0 0 0 0 2H5v2h2.6c1.1 2.9 4 5 7.4 5 1.6 0 3.1-.5 4.4-1.3l-1.1-1.7A5.9 5.9 0 0 1 15 18c-2.2 0-4.1-1.2-5.2-3H15v-2H9.1a6 6 0 0 1 0-2H15V9H9.8C10.9 7.2 12.8 6 15 6c1.2 0 2.3.3 3.3 1l1.1-1.7A8 8 0 0 0 15 4z",
 "receipt": "M5 2h14v20l-2.3-1.5L14.3 22 12 20.5 9.7 22l-2.4-1.5L5 22zm3 5v2h8V7zm0 4v2h8v-2zm0 4v2h5v-2z",
 "palette": "M12 2a10 10 0 0 0 0 20c1.1 0 2-.9 2-2 0-.5-.2-1-.5-1.3-.3-.4-.5-.8-.5-1.3 0-1.1.9-2 2-2h2.4A5.6 5.6 0 0 0 23 9.8C23 5.5 18.1 2 12 2zM6.5 12a1.5 1.5 0 1 1 0-3 1.5 1.5 0 0 1 0 3zm3-4a1.5 1.5 0 1 1 0-3 1.5 1.5 0 0 1 0 3zm5 0a1.5 1.5 0 1 1 0-3 1.5 1.5 0 0 1 0 3zm3 4a1.5 1.5 0 1 1 0-3 1.5 1.5 0 0 1 0 3z",
 "help": "M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20zm1 17h-2v-2h2zm2.1-7.8-.9.9c-.7.8-1.2 1.4-1.2 2.9h-2v-.5c0-1.1.5-2.1 1.2-2.8l1.2-1.3A2 2 0 0 0 12 7a2 2 0 0 0-2 2H8a4 4 0 1 1 7.1 2.2z",
 "camera": "M9 3 7.2 5H4a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2V7a2 2 0 0 0-2-2h-3.2L15 3zm3 5a5 5 0 1 1 0 10 5 5 0 0 1 0-10zm0 2a3 3 0 1 0 0 6 3 3 0 0 0 0-6z",
 "person": "M12 12.5a5 5 0 1 0 0-10 5 5 0 0 0 0 10zm0 2c-4.4 0-9 2.2-9 5.5V23h18v-3c0-3.3-4.6-5.5-9-5.5z",
 "hourglass": "M6 2h12v5l-4 5 4 5v5H6v-5l4-5-4-5zm2 2v2.3l4 5 4-5V4zm4 8.7-4 5V20h8v-2.3z",
})

def ic(name, cls="ic"):
    return f'<svg class="{cls}" viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="{ICONS[name]}"/></svg>'

HEXMARK = '<svg viewBox="0 0 32 32" aria-hidden="true"><path d="M16 1 31 8.5 31 23.5 16 31 1 23.5 1 8.5Z"/></svg>'
STATUS = '<div class="status"><span>9:41</span><span>5G ▮▮▮</span></div>'
TABS = [("planes", "Planes", "hexhome"), ("agenda", "Agenda", "cal"), ("serv", "Servicios", "grid"), ("yo", "Yo", "user")]

def tabbar(active, junta=True):
    tabs = TABS + ([("junta", "Junta", "people")] if junta else [])
    return '<nav class="tabbar" aria-label="Navegación principal">' + "".join(
        f'<a href="#" class="{"on" if k == active else ""}"{" aria-current=page" if k == active else ""}>{ic(i)}<span>{l}</span></a>'
        for k, l, i in tabs) + '</nav>'

# ------------------------------------------------------------------ avatar (S-10)
def avatar(state="photo", size="sm", label="Tu perfil: Laura Gómez"):
    """photo = the member's Google photo; none = person silhouette; loading = skeleton."""
    inner = {"photo": "", "none": ic("person"), "loading": ""}[state]
    return f'<a class="av {size} {state}" href="#" aria-label="{label}">{inner}</a>'

def appbar_home(dot=True, av="photo"):
    return (f'<header class="appbar"><div class="brand">{HEXMARK}<span>Multitec</span></div>'
            f'<a class="act" href="#" aria-label="Avisos">{ic("bell")}{"<span class=dot></span>" if dot else ""}</a>'
            f'{avatar(av)}</header>')

def appbar_back(title):
    return f'<header class="appbar"><a class="back" href="#" aria-label="Volver">{ic("back")}</a><h1>{title}</h1></header>'

HEAD = '''<!doctype html>
<html lang="es" data-theme="light">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>{title} | Multitec v2 (mockup)</title>
<link rel="stylesheet" href="../mockups/tokens.css">
<link rel="stylesheet" href="v2.css">
<script>var q=new URLSearchParams(location.search);if(q.get("theme"))document.documentElement.setAttribute("data-theme",q.get("theme"));if(q.has("full"))document.documentElement.classList.add("full");addEventListener("load",function(){{var f=document.querySelector(".phone,.desk");document.body.setAttribute("data-h",f.offsetHeight)}});</script>
</head>
<body>
'''

def phone(title, body, appbar, bar="", tab=None, overlay=""):
    nav = tabbar(tab) if tab else ""
    return HEAD.format(title=title) + f'<div class="phone">\n{STATUS}\n{appbar}\n<main class="content">\n{body}\n</main>\n{bar}{nav}{overlay}\n</div>\n</body>\n</html>\n'

def sectitle(t, more=""):
    m = f'<a class="more" href="#">{more}</a>' if more else ""
    return f'<div class="sectitle"><h2>{t}</h2>{m}</div>'

def st(word, kind=""):
    return f'<span class="st {kind}">{word}</span>'

DECO = '<div class="deco" aria-hidden="true"><i></i><i></i><i></i></div>'

# ------------------------------------------------------------------ data (invented people, real rules)
# A seat: tier p/e, state requested|active|cancelling|past_due, its workspace and that workspace's day.
MAIN = dict(ws="MultitecUA", day=28)
TEAMS = dict(ws="Multitecua-Teams", day=26)
PREM = dict(t="p", name="Claude Premium", cents=4500, state="active", card="4242", **MAIN)
STD = dict(t="e", name="Claude Estándar", cents=1000, state="active", card="4242", **TEAMS)
PREM2 = dict(PREM, **TEAMS)      # a second Premium, in the second workspace

def eur(cents):
    s = f"{cents/100:,.2f}".replace(",", "X").replace(".", ",").replace("X", ".")
    return s + " €"

def price(s):
    return f'{s["cents"]//100} €'

def nxt(s):
    return f'{s["day"]} dic'

def ends(s):           # ADR 0037: the account goes the day before its workspace's charge
    return f'{s["day"]-1} dic'

def seat_row(s):
    state = s["state"]
    if state == "active":
        right = st("Activa") + f'<span class="amt">{price(s)}/mes</span>'
        sub = f'{s["ws"]} · cobro el {nxt(s)}'
    elif state == "requested":
        right = st("Solicitada") + f'<span class="amt">{price(s)}/mes</span>'
        sub = f'{s["ws"]} · alta a mano en menos de 24 h'
    elif state == "cancelling":
        right = st(f"Termina {ends(s)}", "off") + '<span class="amt w">sin cobros</span>'
        sub = f'{s["ws"]} · activa hasta el {ends(s)}'
    else:
        right = st("Cobro fallido", "warn") + f'<span class="amt">{price(s)}/mes</span>'
        sub = f'{s["ws"]} · falló el {s["day"]} nov'
    letter = "P" if s["t"] == "p" else "E"
    return (f'<li class="seat {state}"><span class="tier {s["t"]}" aria-hidden="true"><span>{letter}</span></span>'
            f'<span><div class="name">{s["name"]}</div><div class="sub">{sub}</div></span>'
            f'<span class="right">{right}</span></li>')

def charging(seats):
    return sorted([s for s in seats if s["state"] != "cancelling"], key=lambda s: s["day"])

def month_total(seats):
    return sum(s["cents"] for s in charging(seats))

def next_line(seats):
    ch = charging(seats)
    parts = [f'{nxt(s)}, {eur(s["cents"])}' for s in ch]
    out = ("Próximo cobro: " if len(parts) == 1 else "Próximos cobros: ") + " y ".join(parts) + "."
    gone = [s for s in seats if s["state"] == "cancelling"]
    if gone:
        out += f' La {gone[0]["name"].split()[-1]} no se cobra más.'
    return out

# ------------------------------------------------------------------ Planes pieces
def fee_card():
    p = 207 / 365 * 100
    ring = (f'<div class="ring" style="width:96px;height:84px"><svg viewBox="0 0 120 104" aria-hidden="true">'
            f'<path class="track" d="M30 6H90L114 52 90 98H30L6 52Z" pathLength="100"/>'
            f'<path class="prog" d="M30 6H90L114 52 90 98H30L6 52Z" pathLength="100" stroke-dasharray="{p:.1f} 100"/></svg>'
            f'<div class="mid"><span class="num">207</span><span class="unit">días de cuota</span></div></div>')
    return (f'<section class="card" aria-label="Cuota de socio"><div class="cardhead"><span class="kicker">Cuota de socio</span>{st("Activa")}</div>'
            f'<div class="fee">{ring}<div><div class="b">Pagada hasta el 24 jun 2027</div>'
            f'<div class="sm dim mt1">Se renueva sola ese día por 12 €. No tienes que hacer nada.</div></div></div>'
            f'<div class="btns mt4"><a class="btn line" href="#">Gestionar cuota</a></div></section>')

def sell_rows():
    return ('<ul class="seats">'
            '<li class="seat"><span class="tier e"><span>E</span></span><span><div class="name">Claude Estándar</div><div class="sub">1,25 veces el uso de Claude Pro</div></span><span class="right"><span class="amt big">10 €</span><span class="sub">al mes</span></span></li>'
            '<li class="seat"><span class="tier p"><span>P</span></span><span><div class="name">Claude Premium</div><div class="sub">6,25 veces el uso de Claude Pro</div></span><span class="right"><span class="amt big">45 €</span><span class="sub">al mes</span></span></li>'
            '</ul>')

def claude_band(seats, can_add=True, why="all_taken"):
    if not seats:
        return (f'<section class="cband" aria-label="Claude para socios">{DECO}<span class="kicker">Claude para socios</span>'
                f'<h3>Claude y Claude Code, con precio de socio</h3>{sell_rows()}'
                f'<a class="btn on-band block lg mt3" href="#">Elegir mi cuenta de Claude</a>'
                f'<p class="note mt2">Un cobro al mes, siempre el mismo día. Cancelas cuando quieras. Quedan 23 cuentas libres.</p></section>')
    n = len(seats)
    cnt = "" if n == 1 else f'<span class="count" aria-label="{n} cuentas">{n}</span>'
    head = f'<span class="kicker">Claude para socios</span><h3>{"Tu cuenta" if n == 1 else "Tus cuentas"} de Claude{cnt}</h3>'
    rows = "".join(seat_row(s) for s in seats)
    tot = (f'<div class="total"><span class="l">Total al mes</span><span class="v">{eur(month_total(seats))}</span></div>'
           f'<p class="note">{next_line(seats)}</p>')
    if can_add:
        btns = '<div class="btns mt4"><a class="btn on-band" href="#">Gestionar</a><a class="btn outline" href="#">' + ic("plus") + 'Añadir cuenta</a></div>'
    else:
        btns = '<div class="btns mt4"><a class="btn on-band" href="#">Gestionar</a></div>' + add_blocked_note(seats, why)
    return f'<section class="cband" aria-label="Tus cuentas de Claude">{DECO}{head}<ul class="seats">{rows}</ul>{tot}{btns}</section>'

def add_blocked_note(seats, why):
    gone = [s for s in seats if s["state"] == "cancelling"]
    if why == "all_taken" and gone:
        return f'<p class="note mt2">Tienes una cuenta en cada espacio. Cuando la {gone[0]["name"].split()[-1]} termine el {ends(gone[0])}, podrás añadir otra.</p>'
    if why == "all_taken":
        return '<p class="note mt2">Tienes una cuenta en cada espacio de Claude, el máximo por socio.</p>'
    return ''

def next_charges(seats, failed=None):
    rows = ""
    if failed:
        rows += (f'<div class="charge due"><span class="datebox"><b>{failed["day"]}</b><span>nov</span></span>'
                 f'<span><b>{failed["name"]}, pendiente</b><div class="sm dim">Falló. Stripe lo reintenta en los próximos días.</div></span>'
                 f'<span class="amt">{eur(failed["cents"])}</span></div>')
    for s in charging(seats):
        rows += (f'<div class="charge"><span class="datebox"><b>{s["day"]}</b><span>dic</span></span>'
                 f'<span><b>{s["name"]}</b><div class="sm dim">{s["ws"]}, luego cada día {s["day"]}</div></span>'
                 f'<span class="amt">{eur(s["cents"])}</span></div>')
    rows += '<div class="charge"><span class="datebox"><b>24</b><span>jun</span></span><span><b>Cuota de socio</b><div class="sm dim">Renovación automática, 2027</div></span><span class="amt">12,00 €</span></div>'
    return sectitle("Próximos cobros") + f'<div class="group">{rows}</div>'

def next_event():
    return (sectitle("Próximo evento", "Agenda") +
            '<a class="event" href="#"><span class="ph" style="background-image:url(../mockups/assets/img/act-gamejam.webp)" role="img" aria-label="Foto de una game jam"></span>'
            '<span class="bd"><span class="when">Sáb 13 dic · 10:00</span><span class="tt">Game Jam de invierno</span><span class="wh">Parque Científico de Alicante</span>'
            '<span class="sm b mt1" style="color:var(--accent)">Ver el evento</span></span></a>')

def last_notice():
    return (sectitle("Último aviso", "Todos") +
            f'<div class="group"><a class="lrow" href="#"><span class="hexic">{ic("bell")}</span><span class="grow"><div class="t">Asamblea general el 18 dic</div>'
            f'<div class="s">La junta convoca a todos los socios. Hace 2 días.</div></span><span class="trail">{ic("arrow")}</span></a></div>')

def alarm_failed():
    return (f'<section class="alarm" role="alert"><div class="lead">{ic("alert")}Cobro fallido</div>'
            '<p>No se pudo cobrar tu cuenta <b>Claude Estándar</b> (10,00 €) el 26 nov. Cambia la tarjeta y Stripe lo vuelve a intentar.</p>'
            '<a class="btn block" href="#">Cambiar tarjeta</a></section>')

def planes(title, seats, can_add=True, alarm=False, av="photo"):
    failed = next((s for s in seats if s["state"] == "past_due"), None)
    body = (f'<h1 class="pagetitle">Planes</h1><p class="lede">Lo que pagas en Multitec y cuándo.</p><div class="mt4"></div>'
            + (alarm_failed() if alarm else "") + fee_card() + '<div class="gap3"></div>' + claude_band(seats, can_add)
            + next_charges(seats, failed) + next_event() + last_notice())
    return phone(title, body, appbar_home(av=av), tab="planes")

# ------------------------------------------------------------------ Claude manage (N accounts)
def facts(rows):
    return '<div class="ladder mt3">' + "".join(
        f'<div><span class="dim">{a}</span><b{"" if money else " class=w"}>{b}</b></div>' for a, b, money in rows) + '</div>'

def seat_card(s):
    letter = "P" if s["t"] == "p" else "E"
    if s["state"] == "cancelling":
        status = st(f"Termina el {ends(s)}", "off")
        rows = [("Precio al mes", eur(s["cents"]), True), ("Último día", f"{ends(s)} 2026", False), ("Próximo cobro", "Ninguno", False)]
        acts = '<div class="btns mt3"><a class="btn" href="#">Reactivar</a><a class="btn line" href="#">Recibos ' + ic("ext") + '</a></div>'
    elif s["state"] == "past_due":
        status = st("Cobro fallido", "warn")
        rows = [("Precio al mes", eur(s["cents"]), True), ("Pendiente desde el 26 nov", eur(s["cents"]), True), ("Tarjeta", "•••• 0019, rechazada", False)]
        acts = '<div class="btns mt3"><a class="btn" href="#">Cambiar tarjeta ' + ic("ext") + '</a></div><div class="btns mt2"><a class="btn ghost" href="#">Cancelar esta cuenta</a></div>'
    elif s["state"] == "requested":
        status = st("Solicitada")
        rows = [("Precio al mes", eur(s["cents"]), True), ("Pagado hoy, hasta el 27 dic", "43,50 €", True), ("Alta", "A mano, en menos de 24 h", False)]
        acts = ('<div class="info mt3"><b>Te llega una invitación a tu correo @multitecua.com.</b> Al unirte, elige «Keep both accounts».</div>'
                '<div class="btns mt3"><a class="btn line" href="#">Tarjeta y recibos ' + ic("ext") + '</a></div>')
    else:
        status = st("Activa")
        rows = [("Precio al mes", eur(s["cents"]), True), ("Próximo cobro", f"{nxt(s)} 2026", False), ("Tarjeta", f'•••• {s["card"]}', False)]
        acts = '<div class="btns mt3"><a class="btn line" href="#">Tarjeta y recibos ' + ic("ext") + '</a></div><div class="btns mt2"><a class="btn ghost" href="#">Cancelar esta cuenta</a></div>'
    return (f'<section class="card"><div class="row-flex"><span class="tier {s["t"]}"><span>{letter}</span></span>'
            f'<span class="grow"><div class="b">{s["name"]}</div><div class="sm dim">Espacio {s["ws"]}, cobra el día {s["day"]}</div><div class="mt1">{status}</div></span></div>'
            f'{facts(rows)}{acts}</section>')

def states_line(seats):
    words = {"active": ("activa", "activas"), "requested": ("solicitada", "solicitadas"), "past_due": ("con cobro fallido", "con cobro fallido")}
    out = []
    for k, (one, many) in words.items():
        c = sum(1 for x in seats if x["state"] == k)
        if c:
            out.append(f"{c} {one if c == 1 else many}")
    for g in (x for x in seats if x["state"] == "cancelling"):
        out.append(f"1 termina el {ends(g)}")
    return ", ".join(out) + "."

def claude_manage(title, seats):
    n = len(seats)
    summary = (f'<section class="cband">{DECO}<span class="kicker">Claude para socios</span>'
               f'<h3>{"Tu cuenta de Claude" if n == 1 else f"{n} cuentas de Claude"}</h3><p class="note mt1">{states_line(seats)}</p>'
               f'<div class="total mt3"><span class="l">Total al mes</span><span class="v">{eur(month_total(seats))}</span></div>'
               f'<p class="note">{"Un cobro al mes, el día de su espacio." if n == 1 else "Un cobro por cuenta, cada una el día de su espacio."} {next_line(seats)}</p></section>')
    cards = "".join(seat_card(s) for s in seats)
    full = n >= 2  # one account per Claude workspace, two workspaces today (claude-seats)
    if full:
        gone = [s for s in seats if s["state"] == "cancelling"]
        when = f'Cuando la {gone[0]["name"].split()[-1]} termine el {ends(gone[0])}, podrás añadir otra.' if gone else "Es el máximo por socio."
        add = (f'<div class="card row-flex dashed"><span class="tier add">{ic("plus")}</span>'
               f'<span class="grow"><div class="b dim">Añadir otra cuenta</div><div class="sm dim">Ya tienes una en cada espacio. {when}</div></span></div>')
    else:
        add = (f'<a class="card row-flex dashed" href="#"><span class="tier add">{ic("plus")}</span>'
               '<span class="grow"><div class="b">Añadir otra cuenta</div><div class="sm dim">Estándar 10 € o Premium 45 € al mes, con su propio cobro.</div></span>'
               f'<span class="dim">{ic("arrow")}</span></a>')
    body = (summary + sectitle(f"Tus cuentas ({n})" if n > 1 else "Tu cuenta") + cards + add +
            '<div class="info mt4"><b>Cada cuenta es una suscripción distinta.</b> Puedes cambiar la tarjeta, ver los recibos o cancelar una sin tocar la otra.</div>'
            '<div class="info mt2"><b>Para pasar de Estándar a Premium:</b> cancela la Estándar. Cuando termine, añade una Premium. Es otra cuenta, sin los chats de la anterior.</div>')
    return phone(title, body, appbar_back("Claude"))

# ------------------------------------------------------------------ choose / add
def tier_cards(selected="p", flag=True, today=None):
    t = today or {}
    def hoy(k):
        return f'<li class="hoy">Hoy pagas <span class="mono">{t[k]}</span></li>' if k in t else ""
    e = ('<label class="tieropt{}"><div class="top"><span class="rb"></span><span class="tn">Claude Estándar</span><span class="pr"><b>10 €</b><span>al mes</span></span></div>'
         '<ul><li>1,25 veces el uso de Claude Pro por sesión</li><li>Claude Code incluido</li><li>Para uso diario y moderado</li>{}</ul></label>').format(" sel" if selected == "e" else "", hoy("e"))
    p = ('<label class="tieropt{}">{}<div class="top"><span class="rb"></span><span class="tn">Claude Premium</span><span class="pr"><b>45 €</b><span>al mes</span></span></div>'
         '<ul><li>6,25 veces el uso de Claude Pro por sesión</li><li>Claude Code incluido</li><li>90 € si lo compraras por tu cuenta: pagas un 50 % menos</li>{}</ul></label>').format(
        " sel" if selected == "p" else "", '<span class="flag">Más uso</span>' if flag else "", hoy("p"))
    return e + p

def claude_choose(title):
    body = ('<span class="kicker">Claude para socios</span><h1 class="pagetitle mt1">Elige tu cuenta</h1>'
            '<p class="lede">Las dos incluyen Claude y Claude Code con tu correo de Multitec. Solo cambia cuánto puedes usarlo.</p>'
            '<div class="mt5"></div>' + tier_cards("p") +
            sectitle("Qué pagas") +
            '<div class="group"><div class="ladder">'
            '<div class="big"><span>Hoy, del 29 nov al 27 dic</span><b>43,50 €</b></div>'
            '<div><span class="dim">Después, cada día 28 (el día de tu espacio, MultitecUA)</span><b>45,00 €</b></div>'
            '<div><span class="dim">Cancelar</span><b class="w">Cuando quieras</b></div></div></div>'
            '<p class="note mt3">La cuenta se da de alta a mano en menos de 24 horas. Quedan 23 cuentas libres.</p>')
    bar = ('<div class="actionbar"><a class="btn lg block" href="#">Pagar 43,50 € y pedir Premium</a>'
           '<p class="note" style="text-align:center">Se abre Stripe para el pago seguro.</p></div>')
    return phone(title, body, appbar_back("Claude"), bar=bar)

def claude_add(title):
    body = ('<span class="kicker">Claude para socios</span><h1 class="pagetitle mt1">Añadir otra cuenta</h1>'
            '<p class="lede">Ya tienes una. La nueva va al espacio Multitecua-Teams, que cobra el día 26, con su propio cobro.</p>'
            '<div class="group mt4"><ul class="seats flush">' + seat_row(PREM) + '</ul></div>'
            + sectitle("Tipo de la cuenta nueva") + tier_cards("e", flag=False, today={"e": "9,00 €", "p": "40,50 €"}) +
            sectitle("Tu total al mes") +
            '<div class="group"><div class="ladder">'
            '<div><span class="dim">Ahora, el día 28</span><b>45,00 €</b></div>'
            '<div class="big"><span>Con la cuenta nueva</span><b>55,00 €</b></div>'
            '<div><span class="dim">Hoy pagas solo la nueva, del 29 nov al 25 dic</span><b>9,00 €</b></div>'
            '<div><span class="dim">Después, la nueva cada día 26</span><b>10,00 €</b></div></div></div>'
            + sectitle("Antes de añadirla") +
            '<div class="group"><ul class="list">'
            f'<li class="lrow"><span class="hexic">{ic("mail")}</span><span class="grow"><div class="t">Mismo correo, cuentas distintas</div><div class="s">Cambias de espacio desde el menú de tu cuenta en Claude.</div></span></li>'
            f'<li class="lrow"><span class="hexic">{ic("alert")}</span><span class="grow"><div class="t">Al unirte, elige «Keep both accounts»</div><div class="s">La otra opción borra tu cuenta personal de Claude.</div></span></li>'
            f'<li class="lrow"><span class="hexic">{ic("swap")}</span><span class="grow"><div class="t">Chats y proyectos separados</div><div class="s">Lo que hagas en una cuenta no aparece en la otra.</div></span></li>'
            '</ul></div>')
    bar = ('<div class="actionbar"><a class="btn lg block" href="#">Pagar 9,00 € y añadir Estándar</a>'
           '<p class="note" style="text-align:center">Se abre Stripe. Tu cuenta Premium no cambia.</p></div>')
    return phone(title, body, appbar_back("Claude"), bar=bar)

# ------------------------------------------------------------------ Servicios (S-5)
def lrow(icon, t, s, trail="ext", red=False, extra=""):
    tr = {"ext": ic("ext"), "arrow": ic("arrow")}.get(trail, trail)
    return (f'<a class="lrow" href="#"><span class="hexic{" red" if red else ""}">{ic(icon)}</span>'
            f'<span class="grow"><div class="t">{t}</div><div class="s">{s}</div></span><span class="trail">{extra}{tr}</span></a>')

def services_claude(seats, can_add):
    """Compact Claude band of Servicios: same states and same can_add rule as Planes."""
    logo = f'<span class="hexic red logo">{ic("spark")}</span>'
    if not seats:
        return (f'<section class="cband" aria-label="Claude para socios">{DECO}<div class="row-flex">{logo}'
                '<span class="grow"><div class="b">Claude</div><div class="sm dim">Claude y Claude Code con precio de socio</div></span></div>'
                f'{sell_rows()}<a class="btn on-band block mt3" href="#">Elegir mi cuenta de Claude</a></section>')
    failed = [s for s in seats if s["state"] == "past_due"]
    tiers = " y ".join(s["name"].split()[-1] for s in seats)
    status = st("Cobro fallido", "warn") if failed else st(states_line(seats).rstrip(".").replace("1 termina", "termina"))
    btns = '<div class="btns mt3"><a class="btn on-band" href="#">Gestionar</a>'
    btns += ('<a class="btn outline" href="#">' + ic("plus") + 'Añadir cuenta</a></div>') if can_add else '</div>' + add_blocked_note(seats, "all_taken")
    return (f'<section class="cband" aria-label="Tus cuentas de Claude">{DECO}<div class="row-flex">{logo}'
            f'<span class="grow"><div class="b">Claude</div><div class="sm dim">{tiers} · {eur(month_total(seats))} al mes</div><div class="mt1">{status}</div></span></div>{btns}</section>')

def services_groups(seats=(PREM, STD), can_add=False):
    subs = ('<div class="gh"><h2>Tus suscripciones</h2></div>' + services_claude(list(seats), can_add)
            + '<div class="group mt3">' + lrow("euro", "Cuota de socio", "Activa hasta el 24 jun 2027", "arrow", extra=st("Activa")) + '</div>')
    mt = ('<div class="gh"><h2>Servicios Multitec</h2><span>4</span></div><div class="group">'
          + lrow("cube", "Minecraft", '<span class="live">En línea, 0 jugadores</span>', "arrow")
          + lrow("book", "Biblioteca", "1.329 libros para leer")
          + lrow("doc", "Info de Multitec", "Guías y documentación para socios")
          + lrow("portal", "Portal de socios", "El panel de socios de siempre")
          + '</div>')
    gw = ('<div class="gh"><h2>Google Workspace</h2><span>5</span></div><div class="group">'
          + lrow("mail", "Correo", "Tu cuenta @multitecua.com")
          + lrow("cal", "Calendario", "Eventos y reuniones")
          + lrow("drive", "Drive de Multitec", "Documentación de la asociación")
          + lrow("chat", "Google Chat", "El chat de la asociación")
          + lrow("contacts", "Directorio de socios", "Quién es quién en Multitec")
          + '</div>')
    com = ('<div class="gh"><h2>Comunidad</h2><span>2</span></div><div class="group">'
           + lrow("game", "Discord", '<span class="live">14 conectados</span> · voz y canales')
           + lrow("globe", "multitecua.com", "La web pública y la agenda")
           + '</div>')
    junta = ('<div class="gh"><h2>Junta</h2><span>2</span></div><div class="group">'
             + lrow("board", "Claude: vista de junta", "Cuentas libres y solicitudes")
             + lrow("edit", "Gestor de la web", "Contenidos de multitecua.com")
             + '</div>')
    return subs, mt, gw, com, junta

def servicios(title, seats=(PREM, STD), can_add=False):
    subs, mt, gw, com, junta = services_groups(seats, can_add)
    chips = ('<div class="chips mt3"><a class="chip on" href="#">Todo</a><a class="chip" href="#">Multitec</a>'
             '<a class="chip" href="#">Google</a><a class="chip" href="#">Comunidad</a></div>')
    body = (f'<h1 class="pagetitle">Servicios</h1><div class="search">{ic("search")}<span>Buscar en 13 servicios</span></div>' + chips
            + subs + mt + gw + com + junta)
    return phone(title, body, appbar_home(), tab="serv")

# ------------------------------------------------------------------ Yo (S-4, S-10)
def sw(on=True, dis=False):
    return f'<span class="swhit"><span class="sw{" on" if on else ""}{" dis" if dis else ""}" role="switch" aria-checked="{"true" if on else "false"}"></span></span>'

def setrow(t, s, on=True):
    return f'<label class="setrow"><span class="grow"><div class="t">{t}</div><div class="s">{s}</div></span>{sw(on)}</label>'

def memcard(av="photo"):
    return (f'<section class="memcard"><div class="who">{avatar(av, "lg", "Cambiar foto de perfil")}'
            f'<a class="idn" href="#"><div class="k">Socia de Multitec</div><div class="nm">Laura Gómez</div>'
            f'<div class="chg">{ic("camera")}Cambiar foto</div></a></div>'
            f'<div class="low"><div><div class="meta">Nº de socio <b>0427</b></div><div class="meta">Válido hasta <b>24 jun 2027</b></div></div>'
            + qr(11) + '</div></section>')

def photo_sheet():
    return ('<div class="scrim" aria-hidden="true"></div>'
            '<section class="sheet" role="dialog" aria-label="Foto de perfil"><span class="grab" aria-hidden="true"></span>'
            f'<div class="row-flex">{avatar("none", "lg", "Sin foto")}<span class="grow"><div class="b">Sin foto de perfil</div>'
            '<div class="sm dim">La app usa la foto de tu cuenta de Google @multitecua.com. Cuando la cambies allí, aparece aquí sola.</div></span></div>'
            f'<a class="btn lg block mt4" href="#">{ic("camera")}Cambiar foto en Google {ic("ext")}</a>'
            '<p class="note mt2" style="text-align:center">Se abre myaccount.google.com, fuera de la app.</p>'
            '<a class="btn line block mt3" href="#">Cerrar</a></section>')

def yo(title, av="photo", sheet=False):
    body = (memcard(av) +
            sectitle("Avisos") + '<div class="group">'
            + setrow("Cobros y renovación", "Antes de cada cobro y si un pago falla.")
            + setrow("Eventos nuevos", "Cuando se publica un evento en la agenda.")
            + setrow("Avisos de Claude", "Altas, bajas y cambios de tus cuentas.", on=False)
            + '</div>'
            + sectitle("Apariencia") +
            f'<div class="seg" role="radiogroup" aria-label="Tema"><a href="#" class="on" aria-checked="true">{ic("palette")}Sistema</a><a href="#">{ic("sun")}Claro</a><a href="#">{ic("moon")}Oscuro</a></div>'
            + sectitle("Idioma") +
            '<div class="seg" role="radiogroup" aria-label="Idioma"><a href="#" class="on" aria-checked="true">Español</a><a href="#">English</a></div>'
            + sectitle("Tu cuenta") + '<div class="group">'
            + lrow("camera", "Cambiar foto", "Se abre tu cuenta de Google")
            + lrow("receipt", "Mis pagos", "Cuota y Claude, con sus recibos", "arrow")
            + lrow("doc", "Mi solicitud", "Aprobada el 3 mar 2024", "arrow")
            + lrow("help", "Ayuda y sugerencias", "Avisa de un fallo o propón una idea", "arrow")
            + lrow("logout", "Cerrar sesión", "Sales de la app en este dispositivo", "arrow")
            + '</div>'
            + '<div class="mt5"><a class="btn danger block" href="#">Salir de Multitec</a>'
            + '<p class="note mt2">Te lleva a Cancelar cuota. Conservas los días ya pagados.</p></div>')
    return phone(title, body, appbar_home(av=av), tab="yo", overlay=photo_sheet() if sheet else "")

# ------------------------------------------------------------------ component sheet
def components(title):
    b = []
    b.append('<div class="cs"><span class="kicker">Ronda D · componentes</span><h1 class="pagetitle mt1">Componentes</h1>'
             '<p class="lede">Cada pieza con su medida y sus estados. Los mismos tokens en claro y oscuro.</p>')
    b.append('<h2 class="k">Botones</h2><div class="demo"><a class="btn" href="#">Principal</a><a class="btn line" href="#">Secundario</a><a class="btn outline" href="#">Contorno</a></div>'
             '<div class="demo mt2"><a class="btn ghost" href="#">Texto</a><a class="btn danger" href="#">Peligro</a><span class="btn disabled">Desactivado</span></div>'
             '<a class="btn lg block mt2" href="#">Grande, acción final</a>'
             '<p class="spec">alto 44 (grande 52) · radio 5 · borde 2 · padding 0 24 · Ubuntu 500 16 (grande 700) · icono 18</p>')
    b.append('<h2 class="k">Foto de perfil (S-10)</h2><div class="demo">'
             + avatar("photo") + avatar("none") + avatar("loading") + avatar("photo", "lg") + avatar("none", "lg") + avatar("loading", "lg") + '</div>'
             '<p class="spec">hexágono 40×44 (cabecera, barra lateral) y 64×70 (tarjeta de Yo) · foto de Google recortada · sin foto: silueta de persona sobre Gris 2 (oscuro Gris 4), nunca una inicial · cargando: hexágono Gris 2 · tocar abre «Cambiar foto»</p>')
    b.append('<h2 class="k">Interruptor (S-4)</h2><div class="before"><div><div class="old"><i></i></div><div class="cap">Antes: pista redonda, cuadrado de 24 que llega al borde</div></div>'
             f'<div class="demo">{sw(True)}{sw(False)}{sw(False, True)}</div></div>'
             '<p class="spec">pista 52×32 radio 5 · off: borde 2 Gris 3, sin relleno · on: relleno acento · pulgar hexágono 24×22, 5 px libres por todos los lados · on: Blanco (oscuro Gris 1) · zona táctil 60×48 · 160 ms</p>'
             '<div class="group mt2">' + setrow("Eventos nuevos", "Cuando se publica un evento.") + '</div>')
    b.append(f'<h2 class="k">Control segmentado</h2><div class="seg"><a href="#" class="on">{ic("palette")}Sistema</a><a href="#">{ic("sun")}Claro</a><a href="#">{ic("moon")}Oscuro</a></div>'
             '<p class="spec">contenedor borde 1 radio 5 padding 3 · opción 38 alto (44 con el padding) radio 3 · activa: acento, texto 700</p>')
    b.append('<h2 class="k">Filtros</h2><div class="chips"><a class="chip on" href="#">Todo</a><a class="chip" href="#">Talleres <span class="n">3</span></a><a class="chip" href="#">Charlas <span class="n">5</span></a></div>'
             '<p class="spec">36 visibles, 44 táctiles · radio 5, nunca píldora · activo: relleno texto, no rojo (el rojo es para acción)</p>')
    b.append('<h2 class="k">Estado</h2><div class="demo">' + st("Activa") + st("Solicitada") + st("Termina 25 dic", "off") + st("Cobro fallido", "warn") + '</div>'
             '<p class="spec">13 · 700 · mayúsculas +0.06em · hexágono 10 gris (bien), hueco (apagado), rojo solo si hay que actuar</p>')
    b.append('<h2 class="k">Filas de lista</h2><div class="group">' + lrow("book", "Biblioteca", "Se abre fuera de la app") + lrow("cube", "Minecraft", "Pantalla de la app", "arrow") + '</div>'
             '<p class="spec">mín 60 alto · hexágono 40×44 sobre Gris 2 (oscuro Gris 4) · título 700 16 · sub 13 · flecha = dentro, cuadro con flecha = fuera (abre la app nativa, S-9) · sin raya tras la última fila</p>')
    b.append('<h2 class="k">Cuentas de Claude: todos los estados</h2><div class="cband"><ul class="seats flush">'
             + seat_row(dict(PREM, state="requested")) + seat_row(PREM) + seat_row(PREM2) + seat_row(dict(STD, state="cancelling")) + seat_row(dict(STD, state="past_due")) + '</ul>'
             '<div class="total"><span class="l">Total al mes</span><span class="v">55,00 €</span></div></div>'
             '<p class="spec">fila 64 · insignia 40×44: Premium relleno «P», Estándar contorno 3 «E» · nombre completo siempre · sub: espacio · su día · importes en Martian Mono, palabras en Ubuntu · dos Premium se distinguen por el espacio y el día</p>')
    b.append('<h2 class="k">Banda Claude: sin sitio</h2>'
             f'<div class="cband">{DECO}<span class="kicker">Claude para socios</span><h3>Ahora no quedan cuentas libres</h3>'
             '<p class="note mt2">Las 150 cuentas del programa están en uso. Recibes un aviso cuando quede una.</p>'
             + '<a class="btn on-band block mt3" href="#">Avisarme</a></div>'
             f'<div class="cband mt3">{DECO}<span class="kicker">Claude para socios</span><h3>Ahora mismo no se puede añadir una cuenta</h3>'
             '<p class="note mt2">El espacio de trabajo todavía no está listo. No se te ha cobrado nada. Prueba más tarde.</p></div>'
             '<p class="spec">programme_full: «Avisarme» (lista de espera) · no_workspace: solo el texto de claude-seats, sin botón</p>')
    b.append('<h2 class="k">Cargando y vacío</h2>' + sectitle("Próximo evento", "Agenda") +
             '<div class="event skel"><span class="ph"></span><span class="bd"><i style="width:40%"></i><i style="width:80%"></i><i style="width:60%"></i></span></div>'
             + sectitle("Último aviso", "Todos") +
             f'<div class="group"><div class="lrow"><span class="hexic">{ic("bell")}</span><span class="grow"><div class="t">Sin avisos nuevos</div><div class="s">Aquí verás lo que publique la junta.</div></span></div></div>'
             '<p class="spec">esqueleto: bloques Gris 2 (oscuro Gris 4), mismo tamaño que la tarjeta, sin animación con movimiento reducido · vacío: frase, nunca un título solo</p>')
    b.append('<h2 class="k">Elegir tipo</h2>' + tier_cards("p", today={"e": "9,67 €", "p": "43,50 €"}) +
             '<p class="spec">radio 8 · borde 1, elegido 2 acento · radio hexágono 24×26 · precio Mono 26 acento · «Hoy pagas» según el día del espacio de destino</p>')
    b.append('<h2 class="k">Aviso de acción</h2>' + alarm_failed() +
             '<div class="info">Información neutra: <b>borde 1</b>, sin color.</div>'
             '<p class="spec">alarma: borde 2 rojo en todo el contorno, nunca solo a la izquierda · palabra primero</p>')
    b.append('<h2 class="k">Tarjetas</h2>' + fee_card() +
             '<p class="spec">radio 14 · borde 1 · padding 16 · sin sombra · nunca tarjeta dentro de tarjeta · banda Claude: Gris 5 en claro, Rojo 5 con borde Rojo 4 en oscuro</p></div>')
    return phone(title, "".join(b), appbar_back("Componentes"))

# ------------------------------------------------------------------ desktop
def rail(active):
    items = [("planes", "Planes", "hexhome"), ("agenda", "Agenda", "cal"), ("serv", "Servicios", "grid"), ("yo", "Yo", "user"), ("junta", "Junta", "people"), ("avisos", "Avisos", "bell")]
    nav = "".join(f'<a class="nv{" on" if k == active else ""}" href="#">{ic(i)}{l}</a>' for k, l, i in items)
    return (f'<nav class="rail" aria-label="Navegación principal"><div class="brand">{HEXMARK}<span>Multitec</span></div>{nav}'
            f'<div class="me">{avatar("photo")}<span><div class="b sm">Laura Gómez</div><div class="sm dim">Socia nº 0427</div></span></div></nav>')

def desk(title, body, active):
    return HEAD.format(title=title) + f'<div class="desk">{rail(active)}<main class="dmain">{body}</main></div>\n</body>\n</html>\n'

def desktop_planes(title):
    seats = [PREM, STD]
    left = fee_card() + '<div style="height:24px"></div>' + claude_band(seats, can_add=False)
    right = next_charges(seats).replace('class="sectitle"', 'class="sectitle" style="margin-top:0"', 1) + next_event() + last_notice()
    body = (f'<div class="dtop"><div><h1 class="pagetitle">Planes</h1><p class="lede">Lo que pagas en Multitec y cuándo.</p></div></div>'
            f'<div class="dgrid"><div>{left}</div><div>{right}</div></div>')
    return desk(title, body, "planes")

def desktop_servicios(title):
    subs, mt, gw, com, junta = services_groups()
    first = lambda html: html.replace('class="gh"', 'class="gh" style="margin-top:0"', 1)
    body = (f'<div class="dtop"><div><h1 class="pagetitle">Servicios</h1><p class="lede">Todo lo que tienes por ser socio, en un sitio.</p></div>'
            f'<div class="search">{ic("search")}<span>Buscar en 13 servicios</span></div></div>'
            f'<div class="dgrid3 mt5"><div>{first(subs)}</div><div>{first(mt)}{com}</div><div>{first(gw)}{junta}</div></div>')
    return desk(title, body, "serv")

# ------------------------------------------------------------------ manifest
SCREENS = [
 ("01-planes-sin-claude", "Planes, sin cuenta de Claude", lambda t: planes(t, [], av="none")),
 ("02-planes-estandar", "Planes, una cuenta Estándar", lambda t: planes(t, [STD])),
 ("03-planes-premium", "Planes, una cuenta Premium", lambda t: planes(t, [PREM])),
 ("04-planes-dos-cuentas", "Planes, Premium y Estándar", lambda t: planes(t, [PREM, STD], can_add=False)),
 ("04b-planes-dos-premium", "Planes, dos cuentas Premium", lambda t: planes(t, [PREM, PREM2], can_add=False)),
 ("05-planes-una-termina", "Planes, una cuenta termina", lambda t: planes(t, [PREM, dict(STD, state="cancelling")], can_add=False)),
 ("06-planes-cobro-fallido", "Planes, cobro fallido", lambda t: planes(t, [PREM, dict(STD, state="past_due")], can_add=False, alarm=True)),
 ("07-claude-gestionar", "Claude, gestionar N cuentas", lambda t: claude_manage(t, [PREM, dict(STD, state="cancelling")])),
 ("07b-claude-una-solicitada", "Claude, una cuenta recién pedida", lambda t: claude_manage(t, [dict(PREM, state="requested")])),
 ("08-claude-elegir", "Claude, elegir Estándar o Premium", claude_choose),
 ("09-claude-anadir", "Claude, añadir otra cuenta", claude_add),
 ("10-servicios", "Servicios, dos cuentas", lambda t: servicios(t)),
 ("10b-servicios-sin-claude", "Servicios, sin cuenta de Claude", lambda t: servicios(t, (), True)),
 ("10c-servicios-cobro-fallido", "Servicios, cobro fallido", lambda t: servicios(t, (PREM, dict(STD, state="past_due")), False)),
 ("11-yo", "Yo, foto e interruptores", lambda t: yo(t)),
 ("11b-yo-sin-foto", "Yo, sin foto: Cambiar foto", lambda t: yo(t, av="none", sheet=True)),
 ("12-componentes", "Hoja de componentes", components),
 ("13-escritorio-planes", "Escritorio, Planes", desktop_planes),
 ("14-escritorio-servicios", "Escritorio, Servicios", desktop_servicios),
]

if __name__ == "__main__":
    for f in os.listdir(OUT):
        if f.endswith(".html"):
            os.remove(os.path.join(OUT, f))
    with open(os.path.join(HERE, "manifest.txt"), "w") as m:
        for name, title, fn in SCREENS:
            open(os.path.join(OUT, name + ".html"), "w").write(fn(title))
            kinds = ["desk", "desk1024"] if name.startswith(("13", "14")) else ["phone"]
            for kind in kinds:
                for theme in ("light", "dark"):
                    m.write(f"{name} {theme} {kind}\n")
    print(len(SCREENS), "html files")
