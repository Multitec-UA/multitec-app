from lib import *
import datetime
PAID_UNTIL = datetime.date(2027, 6, 24)
LEFT = days(PAID_UNTIL)            # 216
FRAC = LEFT/365
NEXT_SEAT = datetime.date(2026, 11, 28)
SEAT_DAYS = days(NEXT_SEAT)        # 8
SEAT_LINE = f"Cobro de 45,00 € el {NEXT_SEAT.day} {MES[NEXT_SEAT.month-1]}"

def next_strip():
    return f'''<section class="sec"><div class="title">Lo siguiente</div>
<div class="stripnext" style="border-top:0;padding-top:0"><div class="datebox"><span>nov</span><b>27</b></div><div class="grow"><b>Taller de Flutter para principiantes</b><div class="sm dim">18:00 · Aula 0.04 EPS · Gratis para socios</div></div>{ic("arrow","ic chev")}</div>
<div class="stripnext"><span class="hexicon out">{ic("bell")}</span><div class="grow"><b>Asamblea ordinaria el 12 de diciembre</b><div class="sm dim">Aviso de la junta · hace 2 días</div></div>{ic("arrow","ic chev")}</div></section>'''

# rule for all variants: the fee counts "días de cuota" (validity left, ring empties);
# the Claude seat counts "días al cobro" (countdown, drawn as ticks, never as a ring).
def fee_card_A():
    return f'''<section class="card" aria-label="Cuota de socio">
<div class="cardhead"><span class="kicker">Cuota de socio</span><span class="statusword ok">Pagada</span></div>
<div class="flex" style="gap:var(--s4)">
{ring(FRAC,112,LEFT,"días de cuota",numsize=32)}
<p class="grow"><b>Pagada hasta el {fd(PAID_UNTIL)}.</b><br><span class="sm dim">Se renueva sola ese día por 12,00 €.</span></p></div>
<div class="btns mt4"><a class="btn" href="#">Gestionar cuota</a><a class="btn ghost" href="#">Pagos y tarjeta</a></div></section>'''

def claude_card_A():
    return f'''<section class="card" aria-label="Claude Team">
<div class="cardhead"><span class="kicker">Claude Team · Standard</span><span class="statusword ok">Activa</span></div>
<div class="flex between" style="align-items:flex-end"><span><span class="mono b" style="font-size:var(--t-xl);line-height:1">{SEAT_DAYS}</span> <span class="b">días al cobro</span></span><b class="mono">45,00 €</b></div>
{ticks(30,22,"22 de 30 días del ciclo")}
<p class="sm dim mt2"><b style="color:var(--text)">{SEAT_LINE}.</b> Quedan 23 plazas de 150.</p>
<div class="btns mt3"><a class="btn" href="#">Gestionar plaza</a><a class="btn ghost" href="#">Pagos</a></div></section>'''

def v01A(theme="light"):
    body = f'''<div class="kicker">Hola, Lucía</div><h2 class="h1" style="margin-bottom:var(--s3)">Tus suscripciones</h2>
{fee_card_A()}{claude_card_A()}{next_strip()}{updated()}<div class="fade"></div>'''
    return page("01A Planes", body, tabbar("sus"), appbar_home(), theme=theme)

def v01B(theme="light"):
    hero = f'''<section class="band" aria-label="Cuota de socio" style="padding:var(--s4) var(--s4) var(--s4)">
<div class="cardhead" style="margin-bottom:0"><span class="kicker">Cuota de socio</span><span class="statusword">Pagada</span></div>
<div style="display:flex;justify-content:center;margin:var(--s2) 0">{ring(FRAC,196,LEFT,"días de cuota",numsize=56)}</div>
<p class="center b">Tu cuota está pagada hasta el {fd(PAID_UNTIL)}.</p>
<p class="center sm dim">Se renueva sola ese día por 12,00 €. Para cancelar: Gestionar, Cancelar cuota.</p>
<div class="btns mt4"><a class="btn" href="#">Gestionar cuota</a><a class="btn ghost" href="#">Pagos y tarjeta</a></div></section>'''
    cl = f'''<section class="card" aria-label="Claude Team" style="margin-top:var(--s3)">
<div class="cardhead" style="margin-bottom:var(--s2)"><span class="kicker">Claude Team · Standard</span><span class="statusword ok">Activa</span></div>
<div class="flex between"><b>{SEAT_LINE}</b><span class="dim sm">{SEAT_DAYS} días al cobro</span></div>
{ticks(30,22,"22 de 30 días del ciclo")}
<div class="btns mt3"><a class="btn" href="#">Gestionar plaza</a><a class="btn ghost" href="#">Pagos</a></div></section>'''
    nx = f'''<section class="sec"><div class="title">Lo siguiente</div>
<div class="grid2"><div class="door"><div class="datebox" style="text-align:left"><span>27 nov</span></div><b>Taller de Flutter</b><span class="sub">18:00 · EPS</span></div>
<div class="door"><span class="statusword" style="font-size:var(--t-sm)">Aviso</span><b>Asamblea 12 dic</b><span class="sub">hace 2 días</span></div></div></section>'''
    return page("01B Planes", f'{hero}{cl}{nx}{updated()}<div class="fade"></div>', tabbar("sus"), appbar_home(), theme=theme)

def v01C(theme="light"):
    months = "".join(f'<i class="{"o" if i<5 else ""}"></i>' for i in range(12))
    fee = f'''<section class="card" aria-label="Cuota de socio">
<div class="cardhead"><span class="kicker">Cuota de socio</span><span class="statusword ok">Pagada</span></div>
<div class="flex" style="align-items:flex-end;gap:var(--s3)"><span class="mono" style="font-size:52px;font-weight:700;line-height:1;color:var(--accent)">{LEFT}</span><span class="b" style="padding-bottom:6px">días de cuota<br><span class="dim sm" style="font-weight:400">pagada hasta el {fd(PAID_UNTIL)}</span></span></div>
<div class="timeline mt4" role="img" aria-label="Siete de doce meses restantes">{months}</div>
<div class="flex between sm dim mt2"><span>pagada jun 2026</span><span>caduca jun 2027</span></div>
<div class="grid2 mt4" style="grid-template-columns:repeat(3,1fr);gap:var(--s2)">
<a class="door" href="#" style="align-items:center;min-height:84px;text-align:center"><span class="hexicon">{ic("swap")}</span><b class="sm">Gestionar</b></a>
<a class="door" href="#" style="align-items:center;min-height:84px;text-align:center"><span class="hexicon">{ic("card")}</span><b class="sm">Tarjeta</b></a>
<a class="door" href="#" style="align-items:center;min-height:84px;text-align:center"><span class="hexicon">{ic("dl")}</span><b class="sm">Recibos</b></a></div></section>'''
    cl = f'''<section class="card" aria-label="Claude Team">
<div class="cardhead"><span class="kicker">Claude Team · Standard</span><span class="statusword ok">Activa</span></div>
<div class="flex between"><span><span class="mono b" style="font-size:var(--t-lg)">{SEAT_DAYS}</span> <span class="b">días al cobro</span></span><span class="b">45,00 €</span></div>
{ticks(30,22,"22 de 30 días del ciclo")}
<div class="flex between sm dim mt2"><span>{SEAT_LINE}</span><span>23 plazas libres</span></div>
<div class="btns mt3"><a class="btn" href="#">Gestionar plaza</a><a class="btn ghost" href="#">Pagos</a></div></section>'''
    nx = f'''<div class="stripnext" style="margin-top:var(--s3)"><div class="datebox"><span>nov</span><b>27</b></div><div class="grow"><b>Taller de Flutter</b><div class="sm dim">18:00 · EPS · lo siguiente</div></div>{ic("arrow","ic chev")}</div>'''
    return page("01C Planes", f'<div class="kicker">Hola, Lucía</div><h2 class="h1" style="margin-bottom:var(--s3)">Tus suscripciones</h2>{fee}{cl}{nx}{updated()}<div class="fade"></div>', tabbar("sus"), appbar_home(), theme=theme)

# ---- 02 states
def cell(name, word, wc, r, fact, cta, cc=""):
    return f'''<section class="card" style="padding:var(--s3);margin:0;display:flex;flex-direction:column;align-items:center;gap:var(--s2);text-align:center">
<span class="kicker" style="font-size:13px;letter-spacing:.08em">{name}</span>{r}<span class="statusword {wc}" style="font-size:13px">{word}</span><span class="sm dim" style="line-height:1.25">{fact}</span><a class="btn sm block {cc}" href="#">{cta}</a></section>'''

def v02_grid(theme="light"):
    R = 84
    spec = [
     ("Activa","Pagada","ok",ring(FRAC,R,LEFT,"días",numsize=24),f'Hasta {fd(PAID_UNTIL)}. Se renueva sola.',"Gestionar","ghost"),
     ("Caduca pronto","Caduca en 18 días","act",ring(18/365,R,18,"días","ok",24),'Hasta 8 dic 2026. Sin renovación automática.',"Renovar",""),
     ("Caducada","Caducada","act",ring(0,R,"0","días","off",24),'Cerró el 3 nov. Tu cuenta @multitecua.com se cierra tras el año pagado.',"Volver a ser socio",""),
     ("Pendiente","Pendiente","hollow off",ring(0,R,"junta","","off",16,dash=True),'Pago recibido. La junta aprueba en un máximo de 48 h.',"Ver mi solicitud","ghost"),
     ("Sin renovación","Pagada","ok",ring(40/365,R,40,"días","ok",24),'Hasta 30 dic 2026. No habrá cobro.',"Reactivar renovación",""),
     ("Visitante","Sin cuota","off",ring(0,R,"12 €","año","off",20,dash=True),'No eres socio. Una cuota al año.',"Únete a Multitec",""),
     ("Cobro fallido","Cobro fallido","act",ring(30/365,R,30,"días","ok",24),'El cobro del 24 jun no pasó. Conservas el acceso hasta el 24 jul.',"Actualizar tarjeta",""),
     ("Confirmando","Pago recibido","hollow off",ring(0,R,"...","","off",20,dash=True),'Puede tardar unos minutos en aparecer. Actualizado hace 1 min.',"Actualizar","ghost"),
    ]
    cells = "".join(cell(*s) for s in spec)
    body = f'<div class="kicker">Tarjeta de cuota</div><h2 class="h1" style="margin-bottom:var(--s3)">Los ocho estados</h2><div class="grid2">{cells}</div><p class="sm dim mt">La palabra dice el estado; solo "caduca pronto", "caducada" y "cobro fallido" llevan hexágono rojo. Sano = gris.</p><div class="fade"></div>'
    return page("02 Estados de la cuota", body, "", appbar_back("Estados de la cuota"), theme=theme)

def v02b(theme="light"):
    R = 84
    seat = lambda w, wc, mid, unit, fact, cta, cc="", ticks_html="": cell("", w, wc, mid, fact, cta, cc)
    def tk(n, e, big, label):
        return f'<div style="width:100%"><div class="b" style="font-size:var(--t-lg);line-height:1">{big}</div><div class="sm dim">{label}</div>{ticks(30,e,label)}</div>'
    spec = [
     ("Sin plaza","Sin plaza","off",'<div class="mono b" style="font-size:var(--t-xl)">23</div><div class="sm dim">plazas libres</div>','Mitad de precio, solo para socios.',"Pedir plaza",""),
     ("Solicitada","Pagada, falta la invitación","hollow off",'<div class="mono b" style="font-size:var(--t-xl)">...</div><div class="sm dim">en minutos</div>','Pago recibido. La invitación llega a tu correo @multitecua.com.',"Ver mi solicitud","ghost"),
     ("Activa","Activa","ok",tk(30,22,SEAT_DAYS,"días al cobro"),'Cobro de 45,00 € el 28 nov.',"Gestionar plaza","ghost"),
     ("Cobro fallido","Cobro fallido","act",tk(30,22,"3","días para pagar"),'El cobro no pasó. La plaza se retira el 27 nov si no se paga.',"Actualizar tarjeta",""),
     ("Se cancela","Se cancela el 27 nov","hollow off",tk(30,22,SEAT_DAYS-1,"días de plaza"),'Sin más cobros. Pierdes el acceso ese día.',"Mantener mi plaza",""),
     ("Programa completo","Completo","off",'<div class="mono b" style="font-size:var(--t-xl)">0</div><div class="sm dim">plazas libres</div>','Sin plazas ahora. Si una queda libre, te avisa.',"Avisarme","ghost"),
    ]
    cells = "".join(cell(*s) for s in spec)
    body = f'<div class="kicker">Tarjeta de Claude Team</div><h2 class="h1" style="margin-bottom:var(--s3)">Los seis estados</h2><div class="grid2">{cells}</div><p class="sm dim mt">Un visitante o no socio ve "Sin plaza" con la nota "Solo para socios" y el botón Únete a Multitec.</p><div class="fade"></div>'
    return page("02b Estados de Claude", body, "", appbar_back("Estados de Claude"), theme=theme)
