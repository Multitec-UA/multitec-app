from lib import *
from s2 import DANGER

def v17(theme="light"):
    def n(icon, t, s, when, unread=False, act=False):
        return f'<div style="align-items:flex-start"><span class="hexicon{"" if act else " out"}">{ic(icon)}</span><span class="grow"><b>{t}</b><div class="sub">{s}</div></span><span class="sm dim" style="white-space:nowrap">{when}</span></div>'
    body = f'''<div class="flex between" style="margin-bottom:var(--s2)"><h2 class="h1">Avisos</h2><a class="btn sm line" href="#">Marcar leídos</a></div>
<div class="seg"><a class="on" href="#">Todos</a><a href="#">Cobros</a><a href="#">Eventos</a><a href="#">Junta</a></div>
<div class="list mt3">
{n("claude","Cobro de Claude en 8 días","45,00 € el 28 nov a tu Visa 4242","hoy",act=True)}
{n("cal","Taller de Flutter, mañana 18:00","Aula 0.04 EPS. Estás apuntado.","hoy",act=True)}
{n("board","Asamblea ordinaria el 12 de diciembre","Aviso de la junta. Orden del día en el Info hub.","hace 2 d")}
{n("card","Pago recibido: cuota anual","12,00 € · recibo disponible en Stripe","25 jun")}
{n("people","Tu solicitud fue aprobada","Bienvenida a Multitec","3 sep")}
</div>{updated(2)}<div class="fade"></div>'''
    return page("17 Avisos", body, "", appbar_back("Avisos"), theme=theme)

def v18(theme="light"):
    body = f'''<div class="offline">{ic("off")}<span>Sin conexión. Se muestran los últimos datos, de hace 38 min.</span></div>
<div class="kicker mt4">Hola, Lucía</div><h2 class="h1" style="margin-bottom:var(--s3)">Tus suscripciones</h2>
<section class="card"><div class="cardhead"><span class="kicker">Cuota de socio</span><span class="statusword ok">Pagada</span></div>
<p><b>Pagada hasta el 24 jun 2027.</b><br><span class="sm dim">Dato de hace 38 min. Los botones de pago necesitan conexión.</span></p>
<div class="btns mt3"><a class="btn" href="#" style="opacity:.5">Gestionar cuota</a><a class="btn ghost" href="#" style="opacity:.5">Pagos y tarjeta</a></div></section>
<section class="card" style="text-align:center;padding:var(--s5) var(--s4)"><div class="hexicon out" style="margin:0 auto var(--s3);width:56px;height:62px">{ic("alert")}</div>
<h3 class="h2">No se pudo cargar tu plaza de Claude</h3><p class="sm dim mt2">El servicio no responde. Tu plaza no ha cambiado. Inténtalo de nuevo en unos minutos.</p>
<a class="btn block mt4" href="#">Reintentar</a></section>
<p class="updated">Código de error: seat_unavailable</p>'''
    return page("18 Sin conexión y error", body, tabbar("sus"), appbar_home(dot=False), theme=theme)

def v19(theme="light"):
    steps = [("check","done","Pago recibido","3 sep 2026, 10:12"),("check","done","La junta revisa tu alta","Hasta 48 h"),("3","todo","Bienvenida","Tu cuenta @multitecua.com y los grupos")]
    def st(i, cls, t, d):
        mark = ic("check") if i == "check" else f"<span>{i}</span>"
        return f'<li class="{"done" if cls=="done" else ""}"><div class="hexn {cls}">{mark}</div><div><b>{t}</b><span class="d">{d}</span></div></li>'
    state = lambda w, wc, txt: f'<div class="card"><div class="cardhead"><span class="statusword {wc}">{w}</span></div><p class="sm">{txt}</p></div>'
    body = f'''<h2 class="h1">Mi solicitud</h2>
<section class="card mt3"><div class="cardhead"><span class="kicker">Alta de socio</span><span class="statusword hollow off">Pendiente de la junta</span></div>
<ol class="steps">{st("check","done","Pago recibido","3 sep 2026, 10:12")}{st("2","now","La junta revisa tu alta","Quedan unas 36 h")}<li style="padding-bottom:0"><div class="hexn todo"><span>3</span></div><div><b>Bienvenida</b><span class="d">Tu cuenta @multitecua.com y los grupos</span></div></li></ol></section>
<section class="sec"><div class="title">Otros resultados posibles</div>
<div style="display:flex;flex-direction:column;gap:var(--s2);margin-top:var(--s2)">
{state("Aprobada","ok","Ya eres socio. Tu cuenta está activa.")}
{state("Rechazada","act","La junta no ha aprobado el alta. El dinero se devuelve solo, en unos 3 días laborables.")}
{state("Reembolsada","ok","Devolución enviada a tu tarjeta. Puede tardar unos días en aparecer en tu banco.")}</div></section><div class="fade"></div>'''
    return page("19 Mi solicitud", body, "", appbar_back("Mi solicitud"), theme=theme)
