from lib import *
import datetime
PAID_UNTIL = datetime.date(2027, 6, 24)
LEFT = days(PAID_UNTIL)            # 216
FRAC = LEFT/365
NEXT_SEAT = datetime.date(2026, 11, 28)

def next_strip(compact=False):
    return f'''<section class="sec"><div class="title">Lo siguiente</div>
<div class="stripnext" style="border-top:0;padding-top:0"><div class="datebox"><span>nov</span><b>27</b></div><div class="grow"><b>Taller de Flutter para principiantes</b><div class="sm dim">18:00 · Aula 0.04 EPS · Gratis para socios</div></div>{ic("arrow","ic chev")}</div>
<div class="stripnext"><span class="hexicon out">{ic("bell")}</span><div class="grow"><b>Asamblea ordinaria el 12 de diciembre</b><div class="sm dim">Aviso de la junta · hace 2 días</div></div>{ic("arrow","ic chev")}</div></section>'''

def fee_card_A():
    return f'''<section class="card" aria-label="Cuota de socio">
<div class="cardhead"><span class="kicker">Cuota de socio</span><span class="statusword ok">Pagada</span></div>
<div class="flex" style="gap:var(--s4)">
{ring(FRAC,124,LEFT,"días")}
<dl class="grow"><div class="fact"><dt>Pagada hasta</dt><dd>{fd(PAID_UNTIL)}</dd></div>
<div class="fact mt2"><dt>Próximo cobro automático</dt><dd>{fd(PAID_UNTIL)} · 12,00 €</dd></div></dl></div>
<div class="btns mt4"><a class="btn" href="#">Gestionar cuota</a><a class="btn ghost" href="#">Recibos</a></div></section>'''

def claude_card_A():
    return f'''<section class="card" aria-label="Claude Team">
<div class="cardhead"><span class="kicker">Claude Team · Standard</span><span class="statusword ok">Activo</span></div>
<div class="flex" style="gap:var(--s4)">
{ring(8/30,124,days(NEXT_SEAT),"días","ok")}
<dl class="grow"><div class="fact"><dt>Próximo cobro</dt><dd>{fd(NEXT_SEAT)} · 45,00 €</dd></div>
<div class="fact mt2"><dt>Plazas libres del programa</dt><dd>23 de 150</dd></div></dl></div>
<div class="btns mt4"><a class="btn" href="#">Gestionar plaza</a><a class="btn ghost" href="#">Cambiar plan</a></div></section>'''

def v01A(theme="light"):
    body = f'''<div class="kicker">Hola, Lucía</div><h2 class="h1" style="margin-bottom:var(--s3)">Tus suscripciones</h2>
{fee_card_A()}{claude_card_A()}{next_strip()}<div class="fade"></div>'''
    return page("01A Suscripciones", body, tabbar("sus"), appbar_home(), theme=theme)

def v01B(theme="light"):
    hero = f'''<section class="band" aria-label="Cuota de socio" style="padding:var(--s4) var(--s4) var(--s4)">
<div class="cardhead" style="margin-bottom:0"><span class="kicker">Cuota de socio</span><span class="statusword">Pagada</span></div>
<div style="display:flex;justify-content:center;margin:var(--s2) 0">{ring(FRAC,196,LEFT,"días restantes",numsize=56)}</div>
<p class="center b">Tu cuota está pagada hasta el {fd(PAID_UNTIL)}.</p>
<p class="center sm dim">Se renueva sola ese día por 12,00 €. Puedes cancelar cuando quieras.</p>
<div class="btns mt4"><a class="btn" href="#">Gestionar</a><a class="btn ghost" href="#">Renovar ya</a></div></section>'''
    cl = f'''<section class="card" aria-label="Claude Team" style="margin-top:var(--s3)">
<div class="cardhead" style="margin-bottom:var(--s2)"><span class="kicker">Claude Team · Standard</span><span class="statusword ok">Activo</span></div>
<div class="flex between"><b>Cobro de 45,00 € el {NEXT_SEAT.day} {MES[NEXT_SEAT.month-1]}</b><span class="dim sm">en {days(NEXT_SEAT)} días</span></div>
<div class="meter mt2" role="img" aria-label="22 de 30 días del ciclo"><i style="width:73%"></i></div>
<div class="flex between mt2"><span class="sm dim">Quedan 23 plazas de 150</span><a class="b sm" href="#" style="color:var(--accent)">Gestionar</a></div></section>'''
    nx = f'''<section class="sec"><div class="title">Lo siguiente</div>
<div class="grid2"><div class="door"><div class="datebox" style="text-align:left"><span>27 nov</span></div><b>Taller de Flutter</b><span class="sub">18:00 · EPS</span></div>
<div class="door"><span class="statusword" style="font-size:var(--t-sm)">Aviso</span><b>Asamblea 12 dic</b><span class="sub">hace 2 días</span></div></div></section>'''
    return page("01B Suscripciones", f'{hero}{cl}{nx}<div class="fade"></div>', tabbar("sus"), appbar_home(), theme=theme)

def v01C(theme="light"):
    months = "".join(f'<i class="{"o" if i<5 else ""}"></i>' for i in range(12))
    fee = f'''<section class="card" aria-label="Cuota de socio">
<div class="cardhead"><span class="kicker">Cuota de socio</span><span class="statusword ok">Pagada</span></div>
<div class="flex" style="align-items:flex-end;gap:var(--s3)"><span class="mono" style="font-size:52px;font-weight:700;line-height:1;color:var(--accent)">{LEFT}</span><span class="b" style="padding-bottom:6px">días de socio<br><span class="dim sm" style="font-weight:400">hasta el {fd(PAID_UNTIL)}</span></span></div>
<div class="timeline mt4" role="img" aria-label="Siete de doce meses restantes">{months}</div>
<div class="flex between sm dim mt2"><span>pagada jun 2026</span><span>caduca jun 2027</span></div>
<div class="grid2 mt4" style="grid-template-columns:repeat(3,1fr);gap:var(--s2)">
<a class="door" href="#" style="align-items:center;min-height:84px;text-align:center"><span class="hexicon">{ic("swap")}</span><b class="sm">Renovar</b></a>
<a class="door" href="#" style="align-items:center;min-height:84px;text-align:center"><span class="hexicon">{ic("card")}</span><b class="sm">Tarjeta</b></a>
<a class="door" href="#" style="align-items:center;min-height:84px;text-align:center"><span class="hexicon">{ic("dl")}</span><b class="sm">Recibos</b></a></div></section>'''
    ticks = "".join(f'<i class="{"o" if i<22 else ""}"></i>' for i in range(30))
    cl = f'''<section class="card" aria-label="Claude Team">
<div class="cardhead"><span class="kicker">Claude Team · Standard</span><span class="statusword ok">Activo</span></div>
<div class="flex between"><span><span class="mono b" style="font-size:var(--t-lg)">{days(NEXT_SEAT)}</span> <span class="b">días al cobro</span></span><span class="b">45,00 €</span></div>
<div class="ticks mt2" role="img" aria-label="22 de 30 días del ciclo">{ticks}</div>
<div class="flex between sm dim mt2"><span>Cobro el {NEXT_SEAT.day} {MES[NEXT_SEAT.month-1]}</span><span>23 plazas libres de 150</span></div></section>'''
    nx = f'''<div class="stripnext" style="margin-top:var(--s3)"><div class="datebox"><span>nov</span><b>27</b></div><div class="grow"><b>Taller de Flutter</b><div class="sm dim">18:00 · EPS · lo siguiente</div></div>{ic("arrow","ic chev")}</div>'''
    return page("01C Suscripciones", f'<div class="kicker">Hola, Lucía</div><h2 class="h1" style="margin-bottom:var(--s3)">Tus suscripciones</h2>{fee}{cl}{nx}<div class="fade"></div>', tabbar("sus"), appbar_home(), theme=theme)

# ---- 02 states grid
def v02_grid(theme="light"):
    """Real grid: 2 columns x 3 rows of compact cards."""
    R = 84
    spec = [
     ("Activa","Pagada","ok",ring(FRAC,R,LEFT,"días",numsize=24),f'Hasta {fd(PAID_UNTIL)}',"Gestionar","ghost"),
     ("Caduca pronto","18 días","act",ring(18/365,R,18,"días","ok",24),'Hasta 8 dic 2026',"Renovar",""),
     ("Caducada","Caducada","act",ring(0,R,"0","días","off",24),'Caducó el 3 nov 2026',"Reactivar",""),
     ("Pendiente","Junta, hasta 48 h","hollow off",ring(0,R,"48 h","máx.","off",20,dash=True),'Pago recibido',"Ver estado","ghost"),
     ("Sin renovación","Pagada","ok",ring(40/365,R,40,"días","ok",24),'Hasta 30 dic 2026. Sin cobro',"Reactivar cobro",""),
     ("Visitante","Sin cuota","off",ring(0,R,"12 €","año","off",20,dash=True),'No eres socio',"Únete",""),
    ]
    cells = ""
    for name,word,wc,r,fact,cta,cc in spec:
        cells += f'''<section class="card" style="padding:var(--s3);margin:0;display:flex;flex-direction:column;align-items:center;gap:var(--s2);text-align:center">
<span class="kicker" style="font-size:11px;letter-spacing:.1em">{name}</span>{r}<span class="statusword {wc}" style="font-size:11px">{word}</span><span class="sm dim" style="line-height:1.25">{fact}</span><a class="btn sm block {cc}" href="#">{cta}</a></section>'''
    body = f'<div class="kicker">Tarjeta de cuota</div><h2 class="h1" style="margin-bottom:var(--s3)">Los seis estados</h2><div class="grid2">{cells}</div><p class="sm dim mt">El estado siempre se dice con una palabra; el color solo refuerza. Rojo = hay que hacer algo.</p>'
    return page("02 Estados de la tarjeta de cuota", body, "", appbar_back("Estados de la cuota"), theme=theme)
