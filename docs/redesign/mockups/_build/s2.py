from lib import *
from s1 import PAID_UNTIL, LEFT, FRAC
import datetime
DANGER = 'style="color:var(--warn);border-color:var(--warn)"'

def stepper_h(n, labels):
    out = ""
    for i, l in enumerate(labels, 1):
        cls = "done" if i < n else ("now" if i == n else "todo")
        mark = ic("check") if i < n else f"<span>{i}</span>"
        out += f'<div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:4px;text-align:center"><div class="hexn {cls}">{mark}</div><span class="sm {"b" if i==n else "dim"}">{l}</span></div>'
    return f'<div class="flex" style="align-items:flex-start;gap:0;margin-bottom:var(--s4)">{out}</div>'

def v03(theme="light"):
    months = "".join(f'<i class="{"o" if i<5 else ("now" if i==5 else "")}"></i>' for i in range(12))
    body = f'''<section class="card">
<div class="cardhead"><span class="kicker">Cuota de socio</span><span class="statusword ok">Pagada</span></div>
<div class="flex" style="gap:var(--s4)">{ring(FRAC,112,LEFT,"días de cuota",numsize=32)}
<p class="grow"><b>Pagada hasta el {fd(PAID_UNTIL)}.</b><br><span class="sm dim">Renovación automática activa: se cobran 12,00 € ese día.</span></p></div>
<div class="timeline mt4" role="img" aria-label="Cinco de doce meses consumidos, hoy en el sexto">{months}</div>
<div class="flex between sm dim mt2"><span>jun 26</span><span>hoy (hexágono marcado)</span><span>jun 27</span></div></section>
<section class="sec"><a class="btn line block danger" href="#" {DANGER}>Cancelar cuota</a>
<p class="sm dim mt2">Conservas el año pagado. Dos pasos, sin salir de la app.</p></section>
<section class="sec"><div class="title">Tarjeta y recibos (en Stripe)</div>
<div class="list"><div><span class="hexicon out">{ic("card")}</span><span class="grow"><b>Visa terminada en 4242</b><div class="sub">Caduca 08/2028 · se usa en el próximo cobro</div></span></div></div>
<a class="btn ghost block mt2" href="#">Cambiar tarjeta {ic("ext")}</a>
<p class="sm dim mt2">Cambiar la tarjeta y ver los recibos abre el portal de Stripe en el navegador.</p></section>
<section class="sec"><div class="title">Pagos</div>
<div class="list">
<div><span class="grow"><b>25 jun 2026</b><div class="sub">Cuota anual</div></span><b class="mono">12,00 €</b><span class="hexicon out" style="width:44px;height:48px">{ic("dl")}</span></div>
<div><span class="grow"><b>24 jun 2025</b><div class="sub">Cuota anual</div></span><b class="mono">12,00 €</b><span class="hexicon out" style="width:44px;height:48px">{ic("dl")}</span></div>
<div><span class="grow"><b>26 jun 2024</b><div class="sub">Cuota anual</div></span><b class="mono">12,00 €</b><span class="hexicon out" style="width:44px;height:48px">{ic("dl")}</span></div></div></section>
{updated()}<div class="fade"></div>'''
    return page("03 Cuota: gestionar", body, "", appbar_back("Mi cuota"), theme=theme)

def v04(theme="light"):
    old = datetime.date(2026, 12, 8); new = datetime.date(2027, 12, 8)
    body = f'''{stepper_h(1, ["Revisa","Paga","Listo"])}
<h2 class="h1">Renueva tu cuota</h2>
<p class="dim mt2">Tu cuota caduca en 18 días y no tiene renovación automática. Renovar ahora no pierde ningún día.</p>
<section class="card mt4">
<div class="flex between"><span class="dim">Hoy te quedan</span><b class="mono">18 días</b></div>
<div class="flex between mt2"><span class="dim">Caduca el</span><b>{fd(old)}</b></div>
<div class="flex between mt2"><span class="dim">Pagas hoy</span><b class="mono">12,00 €</b></div>
<hr style="border:0;border-top:1px solid var(--line);margin:var(--s3) 0">
<div class="b sm" style="text-transform:uppercase;letter-spacing:.08em;color:var(--accent)">No pierdes días</div>
<div class="flex between mt2" style="align-items:flex-end"><span class="b">Tu nueva fecha será</span><span class="mono b" style="font-size:var(--t-md);color:var(--accent)">{fd(new)}</span></div>
<p class="sm dim mt2">La cuota nueva empieza el {fd(old)}, cuando acaba la actual.</p></section>
<div class="notice mt4"><b class="w">Sin sorpresas.</b> Pagas 12,00 € una vez en Stripe. Después, la renovación automática queda activa y se cobra el {fd(new)}. Puedes cancelarla cuando quieras.</div>'''
    bar = '<div class="actionbar"><a class="btn lg block" href="#">Continuar al pago · 12,00 €</a><a class="btn line block" href="#">Ahora no</a></div>'
    return page("04 Renovar", body, bar, appbar_back("Renovar"), theme=theme)

def v04b(theme="light"):
    body = f'''<h2 class="h1">Tu cuota se renueva sola</h2>
<p class="dim mt2">No tienes que hacer nada. El {fd(PAID_UNTIL)} se cobran 12,00 € a tu Visa terminada en 4242 y sigues como socio.</p>
<section class="card mt4"><dl class="rows"><div><dt>Pagada hasta</dt><dd><b>{fd(PAID_UNTIL)}</b></dd></div><div><dt>Próximo cobro</dt><dd>{fd(PAID_UNTIL)} · 12,00 €</dd></div><div><dt>Nueva fecha tras el cobro</dt><dd>24 jun 2028</dd></div></dl></section>
<div class="notice mt4"><b class="w">Pagar por adelantado.</b> No se ofrece mientras la renovación esté activa: pagar dos veces no suma días. Si el backend lo permite en el futuro, aparecerá aquí como botón; hasta entonces no se muestra.</div>
<section class="sec"><div class="list">{li("card","Cambiar tarjeta","Se abre Stripe")}{li("x","Cancelar la renovación","Conservas el año pagado")}</div></section>'''
    return page("04b Renovación automática", body, "", appbar_back("Renovar"), theme=theme)

def v05(theme="light"):
    body = f'''<h2 class="h1">Tarjeta y recibos</h2>
<p class="dim mt2">Se gestionan en la página segura de Stripe. Multitec nunca ve el número de tu tarjeta.</p>
<section class="card mt4">
<div class="title" style="margin-bottom:var(--s3)">Qué va a pasar</div>
<ul class="perks">
<li><span class="hx">{ic("check")}</span><span>Pulsas <b>Abrir Stripe</b> y se abre el navegador con tu cuenta identificada.</span></li>
<li><span class="hx">{ic("check")}</span><span>Allí cambias la tarjeta o descargas recibos.</span></li>
<li><span class="hx">{ic("check")}</span><span>Vuelves a la app. El cambio puede tardar unos minutos en verse: abajo siempre verás la hora del último dato.</span></li></ul></section>
<section class="sec"><div class="title">Tarjeta actual</div>
<div class="list"><div><span class="hexicon out">{ic("card")}</span><span class="grow"><b>Visa terminada en 4242</b><div class="sub">Caduca 08/2028</div></span></div></div></section>
<div class="notice mt2"><span class="flex" style="gap:var(--s2);align-items:flex-start">{ic("lock")}<span>Conexión cifrada. Si cierras Stripe sin guardar, no cambia nada. Cancelar la cuota se hace en la app, no en Stripe.</span></span></div>{updated()}'''
    bar = f'<div class="actionbar"><a class="btn lg block" href="#">Abrir Stripe {ic("ext")}</a><a class="btn line block" href="#">Ahora no</a></div>'
    return page("05 Tarjeta y recibos", body, bar, appbar_back("Tarjeta y recibos"), theme=theme)

def v06(theme="light"):
    items = [
     ("check","Sigues siendo socio hasta el 24 jun 2027.","Tu año ya está pagado y lo conservas entero."),
     ("x","No habrá más cobros ni devolución.","La cuota pagada no se reembolsa."),
     ("lock","Ese día se cierra tu cuenta @multitecua.com.","Correo, Drive de 1 TB y grupos privados. Copia lo que quieras antes."),
     ("claude","Tu plaza de Claude no se cancela sola.","Se cancela aparte, desde Claude Team."),
     ("swap","Puedes volver cuando quieras.","Pagas la cuota y vuelves como readmisión."),
    ]
    rows = "".join(f'<div style="align-items:flex-start"><span class="hexicon out" style="margin-top:2px">{ic(i)}</span><span class="grow"><b>{t}</b><div class="sub">{s}</div></span></div>' for i,t,s in items)
    body = f'''{stepper_h(1, ["Qué pasa","Confirmar"])}
<h2 class="h1">¿Cancelar tu cuota?</h2>
<p class="dim mt2">Cancelar solo desactiva la renovación. Esto es lo que ocurre.</p>
<div class="list mt2">{rows}</div>'''
    bar = f'<div class="actionbar"><a class="btn lg block" href="#">Mantener mi cuota</a><a class="btn line block" href="#" {DANGER}>Seguir con la cancelación</a></div>'
    return page("06 Cancelar cuota (paso 1)", body, bar, appbar_back("Cancelar cuota"), theme=theme)

def v06b(theme="light"):
    body = f'''{stepper_h(2, ["Qué pasa","Confirmar"])}
<h2 class="h1">Confirma la cancelación</h2>
<section class="card mt4">
<dl class="rows"><div><dt>Cuota</dt><dd>Socio Multitec · 12 €/año</dd></div>
<div><dt>Sigues como socio hasta</dt><dd><b>{fd(PAID_UNTIL)}</b></dd></div>
<div><dt>Último cobro</dt><dd>25 jun 2026</dd></div>
<div><dt>Cobros futuros</dt><dd><b>Ninguno</b></dd></div></dl></section>
<div class="sec"><div class="title">Un motivo (opcional)</div>
<div style="display:flex;flex-direction:column;gap:var(--s2);margin-top:var(--s2)">
<div class="radio"><span class="rb"></span><span>Termino mis estudios</span></div>
<div class="radio"><span class="rb"></span><span>No uso los servicios</span></div>
<div class="radio"><span class="rb"></span><span>Otro motivo</span></div></div>
<p class="sm dim mt2">Sin elegir ninguno también vale. Se guarda sin tu nombre para mejorar la asociación.</p></div>'''
    bar = f'<div class="actionbar"><a class="btn lg block" href="#">Mantener mi cuota</a><a class="btn line block" href="#" {DANGER}>Cancelar cuota</a></div>'
    return page("06 Cancelar cuota (paso 2)", body, bar, appbar_back("Cancelar cuota"), theme=theme)

def v06c(theme="light"):
    body = f'''<section class="card"><div class="cardhead"><span class="kicker">Cuota de socio</span><span class="statusword act">Renovación cancelada</span></div>
<div class="flex" style="gap:var(--s4)">{ring(FRAC,112,LEFT,"días de cuota",numsize=32)}
<p class="grow"><b>Sigues como socio hasta el {fd(PAID_UNTIL)}.</b><br><span class="sm dim">No habrá más cobros. Ese día se cierra tu cuenta @multitecua.com.</span></p></div></section>
<div class="notice mt3"><b class="w">Hecho.</b> La cancelación puede tardar unos minutos en verse en todas partes. Tu año pagado no cambia.</div>
<section class="sec"><div class="list">{li("swap","Cambié de idea: reactivar la renovación","Vuelve el cobro automático del 24 jun 2027")}</div></section>'''
    bar = '<div class="actionbar"><a class="btn lg block" href="#">Reactivar la renovación</a><a class="btn line block" href="#">Volver a Planes</a></div>'
    return page("06c Cuota cancelada", body, bar, appbar_back("Mi cuota"), theme=theme)

def v07(theme="light"):
    perks = ["Cuenta @multitecua.com con 1 TB de Drive","Claude a mitad de precio","Multicasa: coworking, 3D, electrónica","Servidor de Minecraft solo para socios","Voz y voto en asambleas"]
    pk = "".join(f'<li><span class="hx">{ic("check")}</span><span>{p}</span></li>' for p in perks)
    body = f'''<div class="kicker">Cuota de socio</div>
<h2 class="h1" style="margin-top:var(--s1)">Únete a Multitec</h2>
<section class="card mt4">
<div class="pricebig"><b>12 €</b><span>al año</span></div>
<p class="sm dim mt2">Una cuota al año y estás dentro. Puedes cancelar cuando quieras y conservas el año pagado.</p></section>
<ol class="steps mt4">
<li><div class="hexn now">1</div><div><b>Paga la cuota</b><span class="d">Con tarjeta, en Stripe. Stripe te pide tu DNI y un correo personal.</span></div></li>
<li><div class="hexn todo"><span>2</span></div><div><b>La junta aprueba tu alta</b><span class="d">Paso manual, hasta 48 horas.</span></div></li>
<li style="padding-bottom:0"><div class="hexn todo"><span>3</span></div><div><b>Recibe la bienvenida</b><span class="d">Tu cuenta, los grupos y el pack de bienvenida.</span></div></li></ol>
<div class="approval mt4"><h3>Si no se aprueba, se devuelve</h3><p class="sm dim">El dinero vuelve a tu tarjeta solo, en unos 3 días laborables.</p></div>
<section class="sec"><div class="title">Qué incluye</div><ul class="perks">{pk}</ul></section><div class="fade"></div>'''
    bar = '<div class="actionbar"><a class="btn lg block" href="#">Pagar 12 € y unirme</a><span class="sm dim center">Pago seguro con Stripe.</span></div>'
    return page("07 Unirse", body, bar, appbar_back("Únete"), theme=theme)
