from lib import *
from s1 import PAID_UNTIL, LEFT, FRAC
import datetime

def v03(theme="light"):
    months = "".join(f'<i class="{"o" if i<5 else ("now" if i==5 else "")}"></i>' for i in range(12))
    labels = '<div class="flex between sm dim mt2"><span>jun 26</span><span>dic 26</span><span>jun 27</span></div>'
    body = f'''<section class="card">
<div class="cardhead"><span class="kicker">Cuota de socio</span><span class="statusword ok">Pagada</span></div>
<div class="flex" style="gap:var(--s4)">{ring(FRAC,112,LEFT,"días")}
<div class="grow"><div class="fact"><dt class="sm dim">Pagada hasta</dt><dd class="b">{fd(PAID_UNTIL)}</dd></div>
<div class="fact mt2"><dt class="sm dim">Próximo cobro</dt><dd class="b">{fd(PAID_UNTIL)} · 12,00 €</dd></div></div></div>
<p class="sm dim mt4">Tu cuota se renueva sola. Puedes renovar antes sin perder días o cancelar la renovación.</p></section>
<section class="sec"><div class="title">Tu año de socio</div>
<div class="timeline" role="img" aria-label="Cinco de doce meses consumidos">{months}</div>{labels}</section>
<section class="sec"><div class="title">Tarjeta</div>
<div class="list"><div><span class="hexicon out">{ic("card")}</span><span class="grow"><b>Visa terminada en 4242</b><div class="sub">Caduca 08/2028 · se usará en el próximo cobro</div></span></div></div>
<div class="btns mt2"><a class="btn ghost" href="#">Cambiar tarjeta</a><a class="btn ghost" href="#">Renovar ya</a></div></section>
<section class="sec"><div class="title">Pagos y recibos</div>
<div class="list">
<div><span class="grow"><b>25 jun 2026</b><div class="sub">Cuota anual</div></span><b class="mono">12,00 €</b><span class="hexicon out" style="width:32px;height:36px">{ic("dl")}</span></div>
<div><span class="grow"><b>24 jun 2025</b><div class="sub">Cuota anual</div></span><b class="mono">12,00 €</b><span class="hexicon out" style="width:32px;height:36px">{ic("dl")}</span></div>
<div><span class="grow"><b>26 jun 2024</b><div class="sub">Cuota anual</div></span><b class="mono">12,00 €</b><span class="hexicon out" style="width:32px;height:36px">{ic("dl")}</span></div></div></section>
<section class="sec"><a class="btn line block" href="#" style="color:var(--warn);border-color:var(--warn)">Cancelar mi suscripción</a></section><div class="fade"></div>'''
    return page("03 Cuota: gestionar", body, "", appbar_back("Mi cuota"), theme=theme)

def stepper_h(n, labels):
    out = ""
    for i, l in enumerate(labels, 1):
        cls = "done" if i < n else ("now" if i == n else "todo")
        mark = ic("check") if i < n else f"<span>{i}</span>"
        out += f'<div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:4px;text-align:center"><div class="hexn {cls}">{mark}</div><span class="sm {"b" if i==n else "dim"}">{l}</span></div>'
    return f'<div class="flex" style="align-items:flex-start;gap:0;margin-bottom:var(--s4)">{out}</div>'

def v04(theme="light"):
    newd = datetime.date(2028, 6, 24)
    body = f'''{stepper_h(1, ["Revisa","Paga","Listo"])}
<h2 class="h1">Renueva tu cuota</h2>
<p class="dim mt2">Puedes renovar cuando quieras. La cuota nueva se suma al final de la que ya tienes.</p>
<section class="card mt4">
<div class="flex between"><span class="dim">Hoy te quedan</span><b class="mono">{LEFT} días</b></div>
<div class="flex between mt2"><span class="dim">Caducaba el</span><b>{fd(PAID_UNTIL)}</b></div>
<div class="flex between mt2"><span class="dim">Cuota anual</span><b class="mono">+ 12,00 €</b></div>
<hr style="border:0;border-top:1px solid var(--line);margin:var(--s3) 0">
<div class="b sm" style="text-transform:uppercase;letter-spacing:.08em;color:var(--accent)">No pierdes días</div>
<div class="flex between mt2" style="align-items:flex-end"><span class="b">Tu nueva fecha será</span><span class="mono b" style="font-size:var(--t-md);color:var(--accent)">{fd(newd)}</span></div>
<p class="sm dim mt2">{LEFT} días que ya pagaste + 365 de la cuota nueva.</p></section>
<div class="notice mt4"><b class="w">Sin sorpresas.</b> Pagas una vez, 12,00 €. Después, la renovación automática sigue activa y se cobrará el {fd(newd)}.</div>'''
    bar = '<div class="actionbar"><a class="btn lg block" href="#">Continuar al pago · 12,00 €</a><a class="btn line block" href="#">Ahora no</a></div>'
    return page("04 Renovar", body, bar, appbar_back("Renovar"), theme=theme)

def v05(theme="light"):
    body = f'''{stepper_h(2, ["Revisa","Paga","Listo"])}
<h2 class="h1">Pagar y cambiar tarjeta</h2>
<p class="dim mt2">El pago y la tarjeta se gestionan en la página segura de Stripe. Multitec nunca ve el número de tu tarjeta.</p>
<section class="card mt4">
<div class="title" style="margin-bottom:var(--s3)">Qué va a pasar</div>
<ol class="steps">
<li class="done"><div class="hexn done">{ic("check")}</div><div><b>Pulsas "Abrir Stripe"</b><span class="d">Se abre el navegador con tu cuenta ya identificada.</span></div></li>
<li><div class="hexn now">2</div><div><b>Cambias o pagas allí</b><span class="d">Tarjeta, recibos y cancelación están en esa página.</span></div></li>
<li style="padding-bottom:0"><div class="hexn todo"><span>3</span></div><div><b>Vuelves a la app</b><span class="d">El estado se actualiza en menos de un minuto.</span></div></li></ol></section>
<section class="sec"><div class="title">Tarjeta actual</div>
<div class="list"><div><span class="hexicon out">{ic("card")}</span><span class="grow"><b>Visa terminada en 4242</b><div class="sub">Caduca 08/2028</div></span></div></div></section>
<div class="notice mt2"><span class="flex" style="gap:var(--s2);align-items:flex-start">{ic("lock")}<span>Conexión cifrada. Si cierras Stripe sin guardar, no cambia nada.</span></span></div>'''
    bar = f'<div class="actionbar"><a class="btn lg block" href="#">Abrir Stripe {ic("ext")}</a><a class="btn line block" href="#">Ahora no</a></div>'
    return page("05 Pagar con tarjeta", body, bar, appbar_back("Pago y tarjeta"), theme=theme)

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
    bar = '<div class="actionbar"><a class="btn lg block" href="#">Mantener mi suscripción</a><a class="btn line block" href="#" style="color:var(--warn);border-color:var(--warn)">Seguir con la cancelación</a></div>'
    return page("06 Cancelar (paso 1)", body, bar, appbar_back("Cancelar cuota"), theme=theme)

def v06b(theme="light"):
    body = f'''{stepper_h(2, ["Qué pasa","Confirmar"])}
<h2 class="h1">Confirma la cancelación</h2>
<section class="card mt4">
<dl class="rows"><div><dt>Cuota</dt><dd>Socio Multitec · 12 €/año</dd></div>
<div><dt>Sigues como socio hasta</dt><dd><b>{fd(PAID_UNTIL)}</b></dd></div>
<div><dt>Último cobro</dt><dd>25 jun 2026</dd></div>
<div><dt>Cobros futuros</dt><dd><b>Ninguno</b></dd></div></dl></section>
<div class="sec"><div class="title">Un motivo (opcional)</div>
<div class="list mt2" style="display:flex;flex-direction:column;gap:var(--s2);border:0">
<div class="radio sel" style="border-bottom:2px solid var(--accent)"><span class="rb"></span><span>Termino mis estudios</span></div>
<div class="radio"><span class="rb"></span><span>No uso los servicios</span></div>
<div class="radio"><span class="rb"></span><span>Prefiero no decirlo</span></div></div></div>
<div class="notice mt4"><b class="w">Aviso.</b> Te enviaremos... </div>'''
    body = body.replace('<div class="notice mt4"><b class="w">Aviso.</b> Te enviaremos... </div>','<div class="notice mt4"><b class="w">Aviso.</b> Recibirás un correo con la fecha exacta y cómo volver, si cambias de idea.</div>')
    bar = '<div class="actionbar"><a class="btn lg block" href="#">Mejor me quedo</a><a class="btn line block" href="#" style="color:var(--warn);border-color:var(--warn)">Cancelar renovación</a></div>'
    return page("06 Cancelar (paso 2)", body, bar, appbar_back("Cancelar cuota"), theme=theme)

def v07(theme="light"):
    perks = ["Cuenta @multitecua.com con 1 TB de Drive","Claude a mitad de precio","Multicasa: coworking, 3D, electrónica","Servidor de Minecraft solo para socios","Voz y voto en asambleas"]
    pk = "".join(f'<li><span class="hx">{ic("check")}</span><span>{p}</span></li>' for p in perks)
    body = f'''<div class="kicker">Cuota de socio</div>
<h2 class="h1" style="margin-top:var(--s1)">Únete a Multitec</h2>
<section class="card mt4">
<div class="pricebig"><b>12 €</b><span>al año</span></div>
<p class="sm dim mt2">Una cuota al año y estás dentro. Puedes cancelar tu suscripción en cualquier momento.</p></section>
<ol class="steps mt4">
<li><div class="hexn now">1</div><div><b>Paga la cuota</b><span class="d">Con tarjeta, en Stripe. Un minuto.</span></div></li>
<li><div class="hexn todo"><span>2</span></div><div><b>La junta aprueba tu alta</b><span class="d">Paso manual, hasta 48 horas.</span></div></li>
<li style="padding-bottom:0"><div class="hexn todo"><span>3</span></div><div><b>Recibe la bienvenida</b><span class="d">Tu cuenta, los grupos y el pack de bienvenida.</span></div></li></ol>
<div class="approval mt4"><h3>Si no se aprueba, se devuelve</h3><p class="sm dim">El dinero vuelve a tu tarjeta de forma automática.</p></div>
<section class="sec"><div class="title">Qué incluye</div><ul class="perks">{pk}</ul></section><div class="fade"></div>'''
    bar = '<div class="actionbar"><a class="btn lg block" href="#">Pagar 12 € y unirme</a><span class="sm dim center">Pago seguro con Stripe.</span></div>'
    return page("07 Unirse", body, bar, appbar_back("Únete"), theme=theme)
