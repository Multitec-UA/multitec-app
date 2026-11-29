"""Desktop layout system (DK1) mockup generator. Plain HTML + CSS, same tokens as round D (v2).

Run: python3 _build/gen.py && sh _build/render.sh
Reuses the v2 pieces (../../mockups-v2/_build/gen.py) so a card looks the same on phone and desktop;
only the layout around them changes. "Today" is 29 nov 2026. People, numbers and cards are invented.
"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "..", "mockups-v2", "_build"))
import gen as v2  # noqa: E402
from gen import ic, st, sectitle, avatar, HEXMARK, PREM, STD, eur  # noqa: E402

OUT = os.path.join(HERE, "..")

HEAD = '''<!doctype html>
<html lang="es" data-theme="light">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>{title} | Multitec escritorio (mockup)</title>
<link rel="stylesheet" href="../mockups/tokens.css">
<link rel="stylesheet" href="../mockups-v2/v2.css">
<link rel="stylesheet" href="desktop.css">
<script>var q=new URLSearchParams(location.search);if(q.get("theme"))document.documentElement.setAttribute("data-theme",q.get("theme"));if(q.has("full"))document.documentElement.classList.add("full");addEventListener("load",function(){{var f=document.querySelector(".dk");document.body.setAttribute("data-h",f.offsetHeight)}});</script>
</head>
<body>
'''

NAV = [("planes", "Planes", "hexhome"), ("agenda", "Agenda", "cal"), ("serv", "Servicios", "grid"),
       ("yo", "Yo", "user"), ("junta", "Junta", "people"), ("avisos", "Avisos", "bell")]


DOT = '<span class="dot" aria-label="1 aviso nuevo"></span>'


def rail(active):
    nav = "".join(
        f'<a class="nv{" on" if k == active else ""}" href="#"{" aria-current=page" if k == active else ""}>{ic(i)}{l}'
        f'{DOT if k == "avisos" else ""}</a>'
        for k, l, i in NAV)
    return (f'<nav class="rail" aria-label="Navegación principal"><div class="brand">{HEXMARK}<span>Multitec</span></div>{nav}'
            f'<div class="me">{avatar("photo")}<span><div class="b sm">Laura Gómez</div><div class="sm dim">Socia nº 0427</div></span></div></nav>')


def shell(title, active, body, overlay=""):
    return (HEAD.format(title=title) + f'<div class="dk">{rail(active)}<main class="area">{body}</main></div>{overlay}\n'
            '</body>\n</html>\n')


def phead(title, lede="", acts="", kicker="", crumb=""):
    k = f'<span class="kicker">{kicker}</span>' if kicker else ""
    lede = f'<p class="lede">{lede}</p>' if lede else ""
    acts = f'<div class="acts">{acts}</div>' if acts else ""
    return f'<header class="phead"><div>{crumb}{k}<h1>{title}</h1>{lede}</div>{acts}</header>'


def crumb(*parts):
    items = f'{ic("back")}' + f'<span class="sep">/</span>'.join(
        f'<b>{p}</b>' if i == len(parts) - 1 else p for i, p in enumerate(parts))
    return f'<a class="crumb" href="#">{items}</a>'


def first(html, cls="sectitle"):
    return html.replace(f'class="{cls}"', f'class="{cls} first"', 1)


UPDATED = '<p class="updated">Actualizado hace 2 min</p>'


# ------------------------------------------------------------------ 01 Planes: 2-column dashboard
def fee_card():
    return v2.fee_card().replace('class="card"', 'class="card feecard"', 1)


def planes_body(grid=False):
    seats = [PREM, STD]
    left = (sectitle("Tus planes").replace('class="sectitle"', 'class="sectitle first"') + fee_card()
            + '<div style="height:24px"></div>' + v2.claude_band(seats, can_add=False))
    right = first(v2.next_charges(seats)) + v2.next_event() + v2.last_notice()
    inner = (phead("Planes", "Lo que pagas en Multitec y cuándo.")
             + f'<div class="g12"><div class="c7 sp">{left}</div><div class="c5 sp">{right}</div></div>' + UPDATED)
    if grid:
        inner = f'<div class="ovl">{inner}</div>'
    return f'<div class="col">{inner}</div>'


def planes(title):
    return shell(title, "planes", planes_body())


# ------------------------------------------------------------------ 00 grid: Planes with the grid drawn on it
def grid_sheet(title):
    tags = ('<span class="tagm" style="left:8px;top:8px">rail 248</span>'
            '<span class="tagm g" style="left:256px;top:8px">padding 48 (32 bajo 1280)</span>'
            '<span class="tagm" style="right:8px;top:8px">12 columnas · gutter 24 · máx. 1128, centrado</span>')
    return shell(title, "planes", planes_body(grid=True), overlay=f'<div style="position:fixed;inset:0;pointer-events:none">{tags}</div>')


# ------------------------------------------------------------------ 02 Servicios: subscriptions row + group grid
def servicios(title):
    seats = [PREM, STD]
    _, mt, gw, com, junta = v2.services_groups(seats, can_add=False)
    band = (f'<section class="cband wide" aria-label="Tus cuentas de Claude">{v2.DECO}<span class="kicker">Claude para socios</span>'
            f'<h3>Tus cuentas de Claude<span class="count" aria-label="2 cuentas">2</span></h3>'
            f'<ul class="seats seatgrid">{v2.seat_row(PREM)}{v2.seat_row(STD)}</ul>'
            f'<div class="total"><span class="l">Total al mes</span><span class="v">55,00 €</span></div>'
            f'<div class="btns mt3"><a class="btn on-band" href="#">Gestionar</a></div>'
            f'<p class="note mt2">Tienes una cuenta en cada espacio de Claude, el máximo por socio.</p></section>')
    fee = (f'<section class="card feemini" aria-label="Cuota de socio"><div><div class="cardhead"><span class="kicker">Cuota de socio</span>{st("Activa")}</div>'
           '<div class="big mt3">Pagada hasta el 24 jun 2027</div><div class="sm dim mt1">Se renueva sola por 12 €.</div></div>'
           '<div class="btns"><a class="btn line" href="#">Gestionar cuota</a></div></section>')
    subs = ('<div class="gh first"><h2>Tus suscripciones</h2></div>'
            f'<div class="g12 stretch"><div class="c8">{band}</div><div class="c4" style="display:flex">{fee}</div></div>')
    g = lambda h: h.replace('class="gh"', 'class="gh first"', 1)  # noqa: E731
    three = f'<div class="svc svc3"><div>{g(mt)}</div><div>{g(gw)}</div><div>{g(com)}{junta}</div></div>'
    two = f'<div class="svc svc2"><div>{g(mt)}{com}</div><div>{g(gw)}{junta}</div></div>'
    chips = ('<div class="chips dkchips"><a class="chip on" href="#">Todo <span class="n">13</span></a><a class="chip" href="#">Multitec <span class="n">4</span></a>'
             '<a class="chip" href="#">Google <span class="n">5</span></a><a class="chip" href="#">Comunidad <span class="n">2</span></a>'
             '<a class="chip" href="#">Junta <span class="n">2</span></a></div>')
    search = f'<div class="search">{ic("search")}<span>Buscar en 13 servicios</span></div>'
    body = (f'<div class="col">{phead("Servicios", "Todo lo que tienes por ser socio, en un sitio.", search)}{chips}'
            f'{subs}<div style="height:32px"></div>{three}{two}{UPDATED}</div>')
    return shell(title, "serv", body)


# ------------------------------------------------------------------ 03 Agenda: list + detail
EVENTS = [
    ("13", "dic", "Game Jam de invierno", "Sáb 13 dic · 10:00 · Parque Científico", "GameJam", "act-gamejam"),
    ("17", "dic", "Taller de impresión 3D", "Mié 17 dic · 18:00 · Politécnica IV", "Taller", "act-talleres"),
    ("19", "dic", "Cena de Navidad", "Vie 19 dic · 21:00 · Centro", "Social", "act-comunidad"),
    ("15", "ene", "Charla: Flutter en producción", "Jue 15 ene · 19:00 · Online", "Charla", "act-gdg"),
    ("24", "ene", "Lanzamiento de cohetes de agua", "Sáb 24 ene · 11:00 · Campus UA", "Cohetes", "act-cohetes"),
]
PAST = [("29", "nov", "Feria de asociaciones UA", "Sáb 29 nov · Campus UA", "Charla"),
        ("15", "nov", "Hackathon de accesibilidad", "Sáb 15 nov · Parque Científico", "GameJam")]


def evrow(d, m, t, s, tag, sel=False, past=False):
    return (f'<a class="evrow{" sel" if sel else ""}{" past" if past else ""}" href="#"{" aria-current=true" if sel else ""}>'
            f'<span class="datebox"><b>{d}</b><span>{m}</span></span>'
            f'<span><div class="t">{t}</div><div class="s">{s}</div></span><span class="tag">{tag}</span></a>')


def agenda(title):
    rows = "".join(evrow(d, m, t, s, tag, sel=(i == 0)) for i, (d, m, t, s, tag, _) in enumerate(EVENTS))
    past = "".join(evrow(d, m, t, s, tag, past=True) for d, m, t, s, tag in PAST)
    lst = (f'<div class="gh first"><h2>Próximos</h2><span>{len(EVENTS)}</span></div><div class="group evlist">{rows}</div>'
           f'<div class="gh"><h2>Ya pasaron</h2><span>{len(PAST)}</span></div><div class="group evlist">{past}</div>')
    d = EVENTS[0]
    detail = (f'<article class="card evdetail sticky" aria-label="{d[2]}"><div class="ph" style="background-image:url(../mockups/assets/img/{d[5]}.webp)" role="img" aria-label="Foto de una game jam anterior"></div>'
              f'<div class="bd"><span class="kicker">GameJam</span><h2>{d[2]}</h2>'
              '<div class="facts2"><div><div class="k">Cuándo</div><div class="v">Sábado 13 dic, 10:00 a 22:00</div></div>'
              '<div><div class="k">Dónde</div><div class="v">Parque Científico de Alicante</div></div>'
              '<div><div class="k">Precio</div><div class="v">Gratis para socios</div></div>'
              '<div><div class="k">Apuntados</div><div class="v"><span class="mono">34</span> de <span class="mono">60</span> plazas</div></div></div>'
              '<p>Doce horas para hacer un juego en equipo, con un tema que se anuncia al empezar. Hay comida, mentores y premios '
              'para los tres mejores juegos. Puedes venir sin equipo: se forman equipos a las 10:30.</p>'
              f'<div class="btns mt5"><a class="btn" href="#">{ic("check")}Me apunto</a><a class="btn line" href="#">Ver en multitecua.com {ic("ext")}</a></div></div></article>')
    chips = ('<div class="chips"><a class="chip on" href="#">Todo</a><a class="chip" href="#">GameJam</a><a class="chip" href="#">Charlas</a>'
             '<a class="chip" href="#">Talleres</a><a class="chip" href="#">Cohetes</a><a class="chip" href="#">Social</a></div>')
    body = (f'<div class="col">{phead("Agenda", "Eventos, talleres y quedadas de Multitec.", chips)}'
            f'<div class="g12"><div class="c5">{lst}</div><div class="c7">{detail}</div></div>{UPDATED}</div>')
    return shell(title, "agenda", body)


# ------------------------------------------------------------------ 04 Yo: settings layout
def seg(opts, two=False):
    return (f'<div class="seg{" two" if two else ""}" role="radiogroup">' + "".join(
        f'<a href="#"{" class=on aria-checked=true" if i == 0 else ""}>{ic(icn) if icn else ""}{t}</a>'
        for i, (t, icn) in enumerate(opts)) + '</div>')


def yo(title, dialog=False):
    left = (v2.memcard() + '<p class="note memnote">Enseña el QR en la puerta de los eventos. Tu foto viene de tu cuenta de Google.</p>')
    right = (first(sectitle("Avisos")) + '<div class="group">'
             + v2.setrow("Cobros y renovación", "Antes de cada cobro y si un pago falla.")
             + v2.setrow("Eventos nuevos", "Cuando se publica un evento en la agenda.")
             + v2.setrow("Avisos de Claude", "Altas, bajas y cambios de tus cuentas.", on=False) + '</div>'
             + sectitle("Apariencia e idioma") + '<div class="group">'
             + f'<div class="setrow"><span class="grow"><div class="t">Tema</div><div class="s">Sistema sigue el modo de tu ordenador.</div></span>'
             + seg([("Sistema", "palette"), ("Claro", "sun"), ("Oscuro", "moon")]) + '</div>'
             + f'<div class="setrow"><span class="grow"><div class="t">Idioma</div><div class="s">El de la app, no el del navegador.</div></span>'
             + seg([("Español", None), ("English", None)], two=True) + '</div></div>'
             + sectitle("Tu cuenta") + '<div class="group">'
             + v2.lrow("camera", "Cambiar foto", "Se abre tu cuenta de Google")
             + v2.lrow("receipt", "Mis pagos", "Cuota y Claude, con sus recibos", "arrow")
             + v2.lrow("doc", "Mi solicitud", "Aprobada el 3 mar 2024", "arrow")
             + v2.lrow("help", "Ayuda y sugerencias", "Avisa de un fallo o propón una idea", "arrow")
             + v2.lrow("logout", "Cerrar sesión", "Sales de la app en este navegador", "arrow") + '</div>'
             + sectitle("Salir de Multitec")
             + '<div class="danger-zone"><div><div class="b">Dejar de ser socia</div><div class="sm dim">Te lleva a Cancelar cuota. Conservas los días ya pagados.</div></div>'
             + '<a class="btn danger" href="#">Salir de Multitec</a></div>')
    body = (f'<div class="col yo">{phead("Yo", "Tu carné, tus avisos y tu cuenta.")}'
            f'<div class="g12"><div class="c4 sp2 sticky">{left}</div><div class="c8 sp2">{right}</div></div></div>')
    overlay = photo_dialog() if dialog else ""
    return shell(title, "yo", body, overlay)


# ------------------------------------------------------------------ 05 Junta
def junta(title):
    kpis = ('<div class="g12"><div class="c4 kpi"><div class="n">312</div><div class="l">socios activos</div></div>'
            '<div class="c4 kpi"><div class="n">9</div><div class="l">renuevan en los próximos 30 días</div></div>'
            '<div class="c4 kpi"><div class="n">48<span class="dim" style="font-size:20px"> / 150</span></div><div class="l">cuentas de Claude en uso</div>'
            '<div class="bar"><i style="width:32%"></i></div></div></div>')
    pend = (first(sectitle("Altas por aprobar")) + '<div class="group"><div class="empty">'
            f'<span class="hexic">{ic("check")}</span>No hay altas pendientes. Cuando llegue una, la revisas aquí.</div></div>')
    svc = (sectitle("Servicios de la asociación") + '<div class="group">'
           f'<div class="statrow"><span class="t">Minecraft</span>{st("Al día")}</div>'
           f'<div class="statrow"><span class="t">Biblioteca</span>{st("Al día")}</div>'
           f'<div class="statrow"><span class="t">Copias de seguridad</span>{st("Con fallo", "warn")}</div></div>')
    links = (first(sectitle("Enlaces de la junta")) + '<div class="group">'
             + v2.lrow("board", "Claude: vista de junta", "Cuentas libres y solicitudes")
             + v2.lrow("edit", "Gestor de la web", "Contenidos de multitecua.com") + '</div>')
    body = (f'<div class="col">{phead("Cómo va la asociación", kicker="Junta")}{kpis}<div style="height:32px"></div>'
            f'<div class="g12"><div class="c7 sp">{pend}{svc}</div><div class="c5 sp">{links}</div></div>{UPDATED}</div>')
    return shell(title, "junta", body)


# ------------------------------------------------------------------ 06 detail: Mi cuota (inside the shell)
def cuota(title):
    pay = ('<div class="group"><div class="ladder">'
           '<div><span>24 jun 2026 · Cuota de socio</span><b>12,00 €</b></div>'
           '<div><span>24 jun 2025 · Cuota de socio</span><b>12,00 €</b></div>'
           '<div><span>3 mar 2024 · Alta y primera cuota</span><b>12,00 €</b></div></div></div>')
    body = ('<div class="col"><div class="reading">'
            + phead("Mi cuota", crumb=crumb("Planes", "Mi cuota"))
            + fee_card().replace('<div class="btns mt4"><a class="btn line" href="#">Gestionar cuota</a></div>', '')
            + '<div class="g12" style="margin-top:32px"><div class="c6">'
            + first(sectitle("Tarjeta y recibos")) + '<div class="group">' + v2.lrow("card", "Cambiar tarjeta", "Se abre Stripe en otra pestaña") + '</div>'
            + '<p class="note mt2">Los recibos están en el portal de Stripe.</p></div>'
            + '<div class="c6">' + first(sectitle("Pagos")) + pay + '</div></div>'
            + sectitle("Cancelar")
            + '<div class="danger-zone"><div><div class="b">Cancelar la renovación</div><div class="sm dim">Conservas el año pagado. Dos pasos, sin salir de la app.</div></div>'
            + '<a class="btn danger" href="#">Cancelar cuota</a></div>'
            + UPDATED + '</div></div>')
    return shell(title, "planes", body)


# ------------------------------------------------------------------ 07 detail: Claude, choose (checkout layout)
def claude_choose(title):
    tiers = v2.tier_cards("p")
    summary = ('<aside class="summary sticky"><div class="gh first"><h2>Qué pagas</h2></div><div class="ladder">'
               '<div class="big"><span>Hoy, del 29 nov al 27 dic</span><b>43,50 €</b></div>'
               '<div><span class="dim">Después, cada día 28</span><b>45,00 €</b></div>'
               '<div><span class="dim">Espacio</span><b class="w">MultitecUA</b></div>'
               '<div><span class="dim">Cancelar</span><b class="w">Cuando quieras</b></div></div>'
               '<a class="btn lg mt4" href="#">Pagar 43,50 € y pedir Premium</a>'
               '<p class="note mt2">Se abre Stripe para el pago seguro. Alta a mano en menos de 24 horas. Quedan 23 cuentas libres.</p></aside>')
    body = ('<div class="col">'
            + phead("Elige tu cuenta", "Las dos incluyen Claude y Claude Code con tu correo de Multitec. Solo cambia cuánto puedes usarlo.",
                    kicker="Claude para socios", crumb=crumb("Planes", "Claude"))
            + f'<div class="g12"><div class="c7"><div class="gh first"><h2>Tipo de cuenta</h2></div><div class="tiers2">{tiers}</div>'
            + '<div class="info mt4"><b>Una cuenta por espacio.</b> Si luego quieres otra, se añade en el otro espacio con su propio cobro.</div></div>'
            + f'<div class="c5">{summary}</div></div></div>')
    return shell(title, "planes", body)


# ------------------------------------------------------------------ 08 dialogs
def photo_dialog():
    return ('<div class="dscrim" aria-hidden="true"></div>'
            '<section class="dialog" role="dialog" aria-modal="true" aria-labelledby="dlg-t">'
            f'<div class="dh"><div class="row-flex">{avatar("photo", "lg", "Tu foto")}<h2 id="dlg-t">Foto de perfil</h2></div>'
            f'<a class="x" href="#" aria-label="Cerrar">{ic("x")}</a></div>'
            '<p class="bd">La app usa la foto de tu cuenta de Google @multitecua.com. Cuando la cambies allí, aparece aquí sola.</p>'
            f'<div class="acts"><a class="btn line" href="#">Cerrar</a><a class="btn" href="#">{ic("camera")}Cambiar foto en Google {ic("ext")}</a></div>'
            '</section>')


def cancel_dialog():
    return ('<div class="dscrim" aria-hidden="true"></div>'
            '<section class="dialog" role="alertdialog" aria-modal="true" aria-labelledby="dlg-c">'
            f'<div class="dh"><h2 id="dlg-c">¿Cancelar tu Claude Estándar?</h2><a class="x" href="#" aria-label="Cerrar">{ic("x")}</a></div>'
            '<p class="bd">Sigue activa hasta el 25 dic y no se cobra más. Tu Claude Premium no cambia.</p>'
            '<div class="acts"><a class="btn line" href="#">Mantener</a><a class="btn danger" href="#">Cancelar esta cuenta</a></div>'
            '</section>')


def dialog_photo(title):
    return yo(title, dialog=True)


def dialog_cancel(title):
    return shell(title, "planes", planes_body(), overlay=cancel_dialog())


SCREENS = [
    ("00-rejilla", "Rejilla de escritorio sobre Planes", grid_sheet),
    ("01-planes", "Planes, panel en dos columnas", planes),
    ("02-servicios", "Servicios, suscripciones y grupos", servicios),
    ("03-agenda", "Agenda, lista y detalle", agenda),
    ("04-yo", "Yo, ajustes en dos columnas", yo),
    ("05-junta", "Junta, cifras y estado", junta),
    ("06-cuota", "Mi cuota, pantalla de detalle con el rail", cuota),
    ("07-claude-elegir", "Claude, elegir cuenta (pago)", claude_choose),
    ("08-dialogo-foto", "Diálogo centrado: foto de perfil", dialog_photo),
    ("09-dialogo-cancelar", "Diálogo centrado: cancelar una cuenta", dialog_cancel),
]

if __name__ == "__main__":
    for f in os.listdir(OUT):
        if f.endswith(".html"):
            os.remove(os.path.join(OUT, f))
    with open(os.path.join(HERE, "manifest.txt"), "w") as m:
        for name, title, fn in SCREENS:
            open(os.path.join(OUT, name + ".html"), "w").write(fn(title))
            for w in (1280, 1920):
                for theme in ("light", "dark"):
                    m.write(f"{name} {theme} {w}\n")
    print(len(SCREENS), "html files")
