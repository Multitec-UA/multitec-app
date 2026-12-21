from lib import *
from s1 import NEXT_SEAT, SEAT_DAYS
from s2 import stepper_h, DANGER

def v08(theme="light"):
    body = f'''<section class="card">
<div class="cardhead"><span class="kicker">Claude Team · Standard</span><span class="statusword ok">Activa</span></div>
<div class="flex between" style="align-items:flex-end"><span><span class="mono b" style="font-size:var(--t-xl);line-height:1">{SEAT_DAYS}</span> <span class="b">días al cobro</span></span><b class="mono">45,00 €</b></div>
{ticks(30,22,"22 de 30 días del ciclo")}
<p class="sm dim mt2"><b style="color:var(--text)">Cobro de 45,00 € el {NEXT_SEAT.day} {MES[NEXT_SEAT.month-1]}</b>, y el día 28 de cada mes.</p></section>
<section class="sec"><a class="btn line block" href="#" {DANGER}>Cancelar plaza</a>
<p class="sm dim mt2">Mantienes la plaza hasta el 27 nov. Dos pasos, sin salir de la app.</p></section>
<section class="sec"><div class="title">Pagos y tarjeta (en Stripe)</div>
<div class="list">{li("card","Tarjeta y recibos","Se abre el portal de Stripe")}{li("swap","Cambiar de plan","Cancela esta plaza y pide la otra. Pierdes la plaza si el programa se llena entre un paso y otro.")}</div></section>
<section class="sec"><div class="title">Estado de tu plaza</div>
<ol class="steps">
<li class="done"><div class="hexn done">{ic("check")}</div><div><b>Solicitada</b><span class="d">3 sep 2026</span></div></li>
<li class="done"><div class="hexn done">{ic("check")}</div><div><b>Pago confirmado</b><span class="d">3 sep 2026 · prorrateo de 25 días</span></div></li>
<li class="done" style="padding-bottom:0"><div class="hexn done">{ic("check")}</div><div><b>Plaza activa</b><span class="d">Invitación en tu correo @multitecua.com</span></div></li></ol></section>
<div class="notice mt3"><b class="w">Es independiente de tu cuota.</b> Dejar de ser socio no cancela esta plaza. Se cancela aquí.</div>
<div class="sm dim mt3">Plazas del programa: quedan 23 de 150</div><div class="meter mt2" role="img" aria-label="Quedan 23 de 150 plazas"><i style="width:15%"></i></div>
{updated()}<div class="fade"></div>'''
    return page("08 Claude: gestionar", body, "", appbar_back("Mi plaza de Claude"), theme=theme)

def v09(theme="light"):
    body = f'''<h2 class="h1">Pide tu plaza de Claude</h2>
<p class="dim mt2">Claude Team a mitad de precio, solo para socios. Cobro mensual el día 28.</p>
<div class="sec" style="display:flex;flex-direction:column;gap:var(--s2)">
<div class="radio sel"><span class="rb"></span><span class="grow"><b>Standard</b><div class="dim sm">Uso diario, más límite que el plan gratuito</div></span><span class="right" style="width:72px"><b class="mono">45 €</b><div class="sm dim">al mes</div></span></div>
<div class="radio"><span class="rb"></span><span class="grow"><b>Premium</b><div class="dim sm">Para trabajo intensivo, límite mayor</div></span><span class="right" style="width:72px"><span class="sm dim">Precio por confirmar</span></span></div></div>
<section class="card mt4">
<div class="sm b" style="text-transform:uppercase;letter-spacing:.08em;color:var(--text-dim)">Plan Standard</div>
<div class="flex between mt2"><span class="dim">Precio público</span><s class="mono dim">90 €</s></div>
<div class="flex between mt2"><span class="dim">Con Multitec</span><b class="warn">50 % menos</b></div>
<hr style="border:0;border-top:1px solid var(--line);margin:var(--s3) 0">
<div class="flex between" style="align-items:flex-end"><span class="b">Pagas hoy</span><span class="mono b" style="font-size:var(--t-lg);color:var(--accent)">12,00 €</span></div>
<p class="sm dim">Son los 8 días hasta el 28 de noviembre.</p>
<div class="flex between mt2"><span class="dim">Desde el 28 nov, cada mes</span><b class="mono">45,00 €</b></div></section>
<div class="flex between sm mt4"><span class="b">Plazas libres</span><span class="dim">quedan 23 de 150</span></div>
<div class="meter mt2" role="img" aria-label="Quedan 23 de 150 plazas"><i style="width:15%"></i></div>
<p class="sm dim mt2">La invitación llega a tu correo @multitecua.com, normalmente en minutos.</p><div class="fade"></div>'''
    bar = '<div class="actionbar"><a class="btn lg block" href="#">Pagar 12,00 € y pedir plaza</a><span class="sm dim center">Pago en Stripe. Puedes cancelar cuando quieras.</span></div>'
    return page("09 Claude: solicitar", body, bar, appbar_back("Pedir plaza"), theme=theme)

def v10(theme="light"):
    items = [
     ("check","Mantienes la plaza hasta el 27 nov.","El día antes del próximo cobro de 45,00 €."),
     ("x","No habrá más cobros.","El 28 nov no se cobra y no se reembolsa lo ya pagado."),
     ("claude","Ese día pierdes el acceso al equipo de Claude.","Guarda antes lo que necesites."),
     ("swap","Para cambiar de plan, cancela y pide el otro.","Si el programa se llena entre un paso y otro, pierdes la plaza."),
     ("people","Tu plaza queda libre para otro socio.","Si vuelves, depende de las plazas libres."),
    ]
    rows = "".join(f'<div style="align-items:flex-start"><span class="hexicon out" style="margin-top:2px">{ic(i)}</span><span class="grow"><b>{t}</b><div class="sub">{s}</div></span></div>' for i,t,s in items)
    body = f'''{stepper_h(1, ["Qué pasa","Confirmar"])}
<h2 class="h1">¿Cancelar tu plaza?</h2>
<p class="dim mt2">Tu cuota de socio no cambia. Esto es lo que ocurre con Claude.</p><div class="list mt2">{rows}</div>'''
    bar = f'<div class="actionbar"><a class="btn lg block" href="#">Mantener mi plaza</a><a class="btn line block" href="#" {DANGER}>Seguir con la cancelación</a></div>'
    return page("10 Claude: cancelar (paso 1)", body, bar, appbar_back("Cancelar plaza"), theme=theme)

def v10b(theme="light"):
    body = f'''{stepper_h(2, ["Qué pasa","Confirmar"])}
<h2 class="h1">Confirma la cancelación</h2>
<section class="card mt4"><dl class="rows"><div><dt>Plaza</dt><dd>Claude Team Standard</dd></div>
<div><dt>Mantienes la plaza hasta</dt><dd><b>27 nov 2026</b></dd></div>
<div><dt>Último cobro</dt><dd>28 oct 2026 · 45,00 €</dd></div>
<div><dt>Cobros futuros</dt><dd><b>Ninguno</b></dd></div></dl></section>
<div class="notice mt4"><b class="w">Después.</b> La plaza pasa a "Se cancela el 27 nov" en la tarjeta de Planes y puedes mantenerla hasta ese día.</div>'''
    bar = f'<div class="actionbar"><a class="btn lg block" href="#">Mantener mi plaza</a><a class="btn line block" href="#" {DANGER}>Cancelar plaza</a></div>'
    return page("10 Claude: cancelar (paso 2)", body, bar, appbar_back("Cancelar plaza"), theme=theme)

def ev(img, tag, title, meta, d, m, cta="Apuntarme", done=False):
    btn = f'<a class="btn sm" href="#">Apuntado</a>' if done else f'<a class="btn sm ghost" href="#">{cta}</a>'
    return f'''<article style="margin-bottom:var(--s3)"><div class="photo" style="background-image:url(assets/img/{img})"><span class="tag">{tag}</span><span class="cap">{title}</span></div>
<div class="flex between mt2"><div class="flex" style="gap:var(--s3)"><div class="datebox"><span>{m}</span><b>{d}</b></div><span class="sm dim" style="max-width:120px">{meta}</span></div>{btn}</div></article>'''

def v11(theme="light"):
    body = f'''<h2 class="h1" style="margin-bottom:var(--s3)">Agenda</h2>
<div class="seg" role="tablist"><a class="on" href="#">Todo</a><a href="#">GameJam</a><a href="#">Charlas</a><a href="#">Cohetes</a></div>
<div class="mt4">{ev("act-talleres.webp","Taller","Taller de Flutter para principiantes","18:00 · Aula 0.04 EPS · gratis","27","nov",done=True)}
{ev("act-gdg.webp","Charla","IA aplicada: casos reales en la EPS","19:00 · Salón de actos","3","dic","Apuntarme")}
{ev("act-gamejam.webp","GameJam","Game Jam Alicante 2027","Parque Científico UA · 48 h","29","ene","Inscribirme en Eventbrite")}</div>{updated(12)}<div class="fade"></div>'''
    return page("11 Agenda", body, tabbar("agenda"), appbar_home(dot=False), theme=theme)

def v12(theme="light"):
    def door(i, t, s, st=""):
        return f'<a class="door" href="#"><span class="hexicon">{ic(i)}</span><b>{t}</b><span class="sub">{s}</span>{f"<span class=statusword>{st}</span>" if st else ""}</a>'
    row = lambda i, t, s, r="ext": f'<div><span class="hexicon out" style="width:36px;height:40px">{ic(i)}</span><span class="grow"><b>{t}</b><div class="sub">{s}</div></span>{ic(r,"ic chev")}</div>'
    body = f'''<h2 class="h1" style="margin-bottom:var(--s3)">Servicios</h2>
<div class="input">{ic("search")}<span>Buscar entre 150 enlaces</span></div>
<div class="grid2" style="margin-top:var(--s3)">
{door("claude","Claude Team","Tu plaza Standard","Activa")}
{door("cloud","Cloud","2 apps desplegadas","En línea")}
{door("cube","Minecraft","3 jugadores ahora","En línea")}
{door("book","Biblioteca","1.240 libros","")}
</div>
<a class="door" href="#" style="flex-direction:row;align-items:center;min-height:64px;margin-top:var(--s3)"><span class="hexicon out">{ic("info2")}</span><span class="grow"><b>Info hub</b><div class="sub">Anuncios, documentos y guías para socios</div></span>{ic("arrow","ic chev")}</a>
<section class="sec"><div class="title">Comunidad y novedades</div><div class="list">{row("people","Discord","42 socios conectados","arrow")}{row("book","Novedades en el Drive","3 documentos nuevos esta semana","arrow")}</div></section>
<section class="sec"><div class="title">Directorio</div>
<div class="list">{row("mail","Correo de Multitec","Google Workspace")}{row("door","Reserva de espacios EPS","Pide sala para un evento")}{row("globe","Cohetes","cohetes.multitecua.com")}</div></section><div class="fade"></div>'''
    return page("12 Servicios", body, tabbar("serv"), appbar_home(dot=False), theme=theme)

def v13(theme="light"):
    body = f'''<section class="card">
<div class="cardhead"><span class="kicker">Servidor de Minecraft</span><span class="statusword ok">En línea</span></div>
<div class="flex between"><div><div class="mono b" style="font-size:var(--t-xl)">3</div><div class="sm dim">jugadores conectados</div></div><div class="right"><div class="b">Versión 26.3</div><div class="sm dim">Java y Bedrock</div></div></div>
<div class="list mt3" style="border-top:1px solid var(--line)">
<div class="copyrow"><span class="grow"><div class="sm dim">Java</div><b class="mono" style="font-size:var(--t-sm)">mc.multitecua.com:25565</b></span><a class="copybtn" href="#" aria-label="Copiar dirección Java">{ic("copy")}</a></div>
<div class="copyrow"><span class="grow"><div class="sm dim">Bedrock</div><b class="mono" style="font-size:var(--t-sm)">mc.multitecua.com:19132</b></span><a class="copybtn" href="#" aria-label="Copiar dirección Bedrock">{ic("copy")}</a></div></div>
<p class="sm dim mt2">Nintendo Switch: usa el DNS del router que te explica la guía.</p></section>
<section class="card"><div class="cardhead"><span class="kicker">Tu acceso</span><span class="statusword ok">Autorizado</span></div>
<div class="flex" style="gap:var(--s4)">{ring(312/365,104,312,"días de acceso",numsize=28)}<p class="grow"><b>Tu acceso vale 312 días más.</b><br><span class="sm dim">Caduca el 28 sep 2027. Al caducar, vuelves a permitir tu IP.</span></p></div></section>
<section class="sec"><div class="flex between"><div class="title">Direcciones autorizadas</div><span class="sm dim">2 de 10</span></div>
<div class="list mt2">
<div><span class="hexicon out">{ic("wifi")}</span><span class="grow"><b>Casa</b><div class="sub mono">88.22.•••.••• · añadida 2 sep</div></span><a class="copybtn" href="#" aria-label="Quitar Casa" style="color:var(--text-dim)">{ic("x")}</a></div>
<div><span class="hexicon out">{ic("pin")}</span><span class="grow"><b>Móvil (datos)</b><div class="sub mono">37.14.•••.••• · añadida 14 oct</div></span><a class="copybtn" href="#" aria-label="Quitar Móvil" style="color:var(--text-dim)">{ic("x")}</a></div></div></section>
<div class="notice mt3"><b class="w">Tu IP actual no está en la lista.</b> Permítela para jugar desde aquí. El cambio puede tardar unos minutos.</div>{updated(10)}<div class="fade"></div>'''
    bar = '<div class="actionbar"><a class="btn lg block" href="#">Permitir mi IP actual</a><span class="sm dim center">Se guarda 365 días. Puedes quitarla cuando quieras.</span></div>'
    return page("13 Minecraft", body, bar, appbar_back("Minecraft"), theme=theme)

def v14(theme="light"):
    body = f'''<section class="memcard" aria-label="Carné digital"><span class="hexbg"></span>
<div style="position:relative"><div class="kicker" style="color:var(--rojo-1)">Socia de Multitec</div>
<div class="h1" style="font-size:var(--t-lg);margin-top:var(--s1)">Lucía</div><div class="sm" style="color:var(--gris)">Nº 0412 · alta en 2023</div>
<div class="flex between mt3" style="align-items:flex-end"><div><div class="sm" style="color:var(--gris)">Válido hasta</div><b>24 jun 2027</b><div class="statusword mt2" style="color:var(--gris-1)">Cuota pagada</div></div>{qr(11)}</div></div></section>
<section class="sec"><div class="list">{li("card","Mi cuota y pagos","Pagada hasta 24 jun 2027")}{li("people","Mi solicitud","Aprobada el 3 sep 2026")}{li("bell","Avisos","2 sin leer")}</div></section>
<section class="sec"><div class="title">Ajustes</div>
<div class="list">
<div><span class="grow"><b>Tema</b></span><div class="seg" style="width:210px"><a href="#">Claro</a><a class="on" href="#">Sistema</a><a href="#">Oscuro</a></div></div>
<div><span class="grow"><b>Idioma</b></span><div class="seg" style="width:210px"><a class="on" href="#">Español</a><a href="#">English</a></div></div>
<div><span class="grow"><b>Cobros y renovación</b></span><span class="toggle on" role="switch" aria-checked="true"></span></div>
<div><span class="grow"><b>Eventos nuevos</b></span><span class="toggle on" role="switch" aria-checked="true"></span></div>
<div><span class="grow"><b>Avisos de Claude</b></span><span class="toggle" role="switch" aria-checked="false"></span></div>
</div></section>
<section class="sec"><div class="list">{li("info","Ayuda")}{li("logout","Cerrar sesión","")}</div>
<a class="btn line block mt3 danger" href="#" {DANGER}>Salir de Multitec</a><p class="sm dim mt2">Lleva a Cancelar cuota: conservas el año pagado.</p></section><div class="fade"></div>'''
    return page("14 Yo", body, tabbar("yo"), appbar_home(dot=False), theme=theme)

def v15(theme="light"):
    def stat(n, l): return f'<div><div class="mono b" style="font-size:var(--t-lg)">{n}</div><div class="sm dim" style="line-height:1.2">{l}</div></div>'
    body = f'''<div class="kicker">Junta</div><h2 class="h1" style="margin-bottom:var(--s3)">Cómo va la asociación</h2>
<section class="card"><div class="grid2" style="grid-template-columns:repeat(3,1fr)">{stat("268","socios activos")}{stat("14","renuevan en 30 días")}{stat("127","de 150 plazas Claude en uso")}</div></section>
<section class="sec"><div class="flex between" style="margin-bottom:var(--s2)"><div class="title">Altas por aprobar</div><span class="statusword act">3</span></div>
<div class="list">
<div><span class="avatar">M</span><span class="grow"><b>Marcos</b><div class="sub">Pagó hace 6 h · quedan 42 h</div></span><a class="btn sm" href="#">Revisar</a></div>
<div><span class="avatar">I</span><span class="grow"><b>Irene</b><div class="sub">Pagó hace 20 h · quedan 28 h</div></span><a class="btn sm" href="#">Revisar</a></div>
<div><span class="avatar">P</span><span class="grow"><b>Pablo</b><div class="sub">Pagó ayer · quedan 20 h</div></span><a class="btn sm" href="#">Revisar</a></div></div></section>
<section class="sec"><div class="title">Servicios de la asociación</div>
<div class="list"><div><b class="grow">Minecraft</b><span class="statusword ok">En línea</span></div><div><b class="grow">Biblioteca</b><span class="statusword ok">En línea</span></div><div><b class="grow">Copias de seguridad</b><span class="statusword ok">Al día</span></div></div></section>{updated(9)}<div class="fade"></div>'''
    return page("15 Junta", body, tabbar("junta", junta=True), appbar_home(dot=False), theme=theme)

def v16(theme="light"):
    def spec(label, nav, note):
        return f'<div class="sec"><div class="sm b">{label}</div><div style="border:1px solid var(--line);border-radius:var(--r-lg);overflow:hidden;margin-top:var(--s2)">{nav}</div><div class="sm dim mt2">{note}</div></div>'
    badge = tabbar("agenda").replace('<span>Agenda</span>','<span>Agenda</span><b class="badge">2</b>',1)
    body = f'''<h2 class="h1">Barra inferior</h2><p class="dim sm mt2">Iconos siempre con texto. Hexágono gris tras el icono activo.</p>
{spec("Socio: 4 pestañas", tabbar("sus"), "68 px de alto. Cada zona de toque mide al menos 44 px. La primera pestaña se llama Planes para todos.")}
{spec("Junta: 5 pestañas", tabbar("serv", junta=True), "La pestaña Junta solo existe para el rol junta.")}
{spec("Con aviso nuevo", badge, "Un hexágono rojo con número, en 13 px. Nunca un punto sin texto.")}
{spec("Modo oscuro (activa en Rojo 1)", '<div data-theme="dark" style="background:var(--ink);color:var(--text)">'+tabbar("yo")+'</div>', "Rojo 1 sobre Gris 5: contraste 4,6 a 1.")}'''
    return page("16 Barra inferior", body, "", appbar_back("Detalle de la navegación"), theme=theme)
