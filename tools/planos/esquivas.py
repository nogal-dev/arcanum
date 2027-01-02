"""The twelve dodges, seen from above, and the castle of sand: python tools/planos/esquivas.py <out.png>"""
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from laminas import *
A,B=(34,148),(122,92)                                                       # where you were, and where you end
def go(c,k=(230,230,236)): c.arrow([(56,134),(100,106)],k)
def rocks(c,x,y,s=1): [c.poly([(x+a*s,y+b*s) for a,b in q],k,(214,184,140),1.8) for q,k in(([(-20,10),(-24,-6),(-12,-18),(0,-12),(-2,10)],(122,92,62)),([(-4,12),(-2,-16),(10,-22),(20,-8),(18,10)],(148,112,76)))]
def ring2(c,x,y,r,k=(150,206,255)): c.circ(x,y,r,(40,70,110,120),k,2.2); c.circ(x,y,r*.74,None,k,1.4); c.poly([(x+r*.74*math.cos(i*2.0944-1.57),y+r*.74*math.sin(i*2.0944-1.57)) for i in range(3)],None,k,1.3)
def puff(c,x,y,r,a=170): [c.circ(x+u*r,y+v*r,r*w,(226,230,236,a)) for u,v,w in((-.7,.1,.55),(0,-.4,.62),(.7,0,.55),(.2,.45,.55),(-.35,.45,.5))]
def leaf(c,x,y,t,k=(150,214,120),s=1): q=lambda u,v:(x+(u*math.cos(t)-v*math.sin(t))*s,y+(u*math.sin(t)+v*math.cos(t))*s); c.poly([q(-9,0),q(-3,-5),q(4,-4),q(10,0),q(4,4),q(-3,5)],k); c.line([q(-12,0),q(8,0)],(70,120,60),1.2)
def f1(c): c.star(36,146,16,27,9,(245,130,50),(255,220,130)); c.me(*A,True); c.arrow(c.curve((50,126),(66,70),(104,84)),(255,190,110)); c.me(*B)
def f2(c): c.star(222,128,34,54,12,(245,130,50),(255,220,130)); c.star(222,128,16,28,10,(255,226,140)); [(c.foe(x,y),c.arrow(q,HIT)) for x,y,q in((186,80,[(178,68),(170,58)]),(184,172,[(174,180),(166,188)]))]; c.arrow(c.curve((262,100),(282,70),(304,82)),(255,190,110)); c.me(324,90)
def a1(c): c.line(c.curve(A,(84,142),(122,92)),(74,146,224),20); c.line(c.curve(A,(84,142),(122,92)),(150,200,250),3); c.foe(64,98); c.foe(106,154); c.oval(*B,23,20,(74,146,224),(190,224,255)); c.me(*B)
def a2(c): c.poly([(176,104),(266,92),(290,122),(266,154),(176,142),(196,123)],(74,146,224),(190,224,255)); [c.line([(186,y),(246,y-2)],(170,212,252),2) for y in(114,132)]; c.me(238,123); c.foe(278,123); c.poly([(308,66),(332,66),(332,180),(308,180)],(98,100,112),(150,152,162)); c.pow(298,123,10,HIT,7,8)
def t1(c): rocks(c,44,138,1); c.line([(14,178),(24,166)],SHOT,2.5); c.circ(27,162,5,SHOT,HIT,1.5); c.arrow([(66,126),(102,104)],(230,230,236)); c.me(*B)
def t2(c): rocks(c,212,160,.9); c.me(326,150); c.arrow([(240,156),(300,151)],(230,230,236)); c.oval(212,182,20,5,(20,20,24,150)); c.foe(212,84); c.arrow([(212,124),(212,104)],HIT); c.pow(212,84,17,(214,184,140),6,6)
def v1(c):                                                                  # a stick beside each stretch says how you steer it
    c.me(28,150,True); c.arrow(c.curve((44,150),(104,154),(106,92)),COL['Viento'],3); c.me(108,72); leaf(c,62,172,-.3,(206,176,90),.8); leaf(c,84,108,-.9)
    for x,y,a,b in((62,126,6,0),(136,124,0,-6)): c.circ(x,y,11,(70,74,88),(150,154,168),1.6); c.circ(x+a,y+b,6.5,(226,230,240))
def v2(c):
    c.foe(186,84); c.foe(190,172); c.arrow([(202,92),(246,112)],SHOT); c.arrow([(206,166),(268,146)],SHOT); c.me(236,122,True); c.me(280,138,True) ; c.line(c.curve((238,120),(262,96),(284,134)),COL['Viento'],2); c.arrow(c.curve((288,128),(300,92),(318,90)),COL['Viento'],2.5); c.me(332,84); leaf(c,262,90,.4); leaf(c,310,118,-.7,(206,176,90)); leaf(c,300,170,.9,COL['Planta'],.8)
def r1(c): c.me(*A,True); q=[(36,140),(70,150),(62,112),(98,122),(92,86),(122,90)]; c.line(q,(255,246,190),6); c.line(q,COL['Rayo'],3); c.me(126,86)
def r2(c): q=[(222,52),(206,88),(226,90),(208,126)]; c.line(q,(255,250,210),11); c.line(q,COL['Rayo'],6); c.foe(208,138); c.pow(208,138,19,COL['Rayo'],9,10); q=[(236,150),(262,160),(266,138),(300,140)]; c.line(q,COL['Rayo'],2.5); c.me(324,136)
S=(206,212,226)
def rider(c,x,y,k=1.,ghost=False):                                          # you from the side, standing on the blade, arms out
    a=100 if ghost else 255; u=lambda a_,b:(x+a_*k,y+b*k); c.oval(x+4*k,y+15*k,34*k,4*k,(18,18,22,130)); c.poly([u(-22,-3),u(32,-4),u(46,0),u(32,4),u(-22,3)],S+(a,),HIT+(a,),1.5); c.line([u(-22,-8),u(-22,8)],(214,176,92,a),3.6*k); c.line([u(-32,0),u(-24,0)],(120,84,54,a),4*k)
    c.poly([u(-12,-5),u(-7,-31),u(4,-33),u(11,-5)],ME+(a,),HIT+(a,),1.6); c.line([u(-4,-27),u(-17,-21)],ME+(a,),5*k); c.line([u(2,-28),u(16,-32)],ME+(a,),5*k); c.circ(*u(-1,-40),7.5*k,(244,206,170,a),HIT+(a,),1.5)
def fast(c,x,y,n=3,w=24): [c.line([(x-w+6*(i%2),y+i*9),(x,y+i*9)],(230,230,236,170),2) for i in range(n)]
def s1(c): fast(c,48,112); rider(c,90,132,1.05); c.arrow([(146,172),(108,152)],SHOT); c.arrow([(106,152),(84,178)],SHOT)
def s2(c): c.line([(178,128),(290,128)],(226,232,246,110),10); c.foe(224,126); c.line([(208,92),(242,160)],HIT,4.5); c.pow(224,126,20,HIT,8,8); rider(c,302,128,.95)
def p1(c): q=c.curve((40,146),(70,80),(130,76)); c.line(q,(86,150,66),5); [leaf(c,x,y,t,COL['Planta'],.8) for x,y,t in((66,98,-1),(92,86,.3))]; c.star(136,72,6,12,6,(244,166,200)); c.me(*A,True); c.me(116,104); c.arrow([(56,142),(92,118)],(230,230,236))
def p2(c): c.foe(214,124); [c.line(c.curve((214+22*math.cos(a),124+22*math.sin(a)),(214+30*math.cos(a+1),124+30*math.sin(a+1)),(214+17*math.cos(a+2.1),124+17*math.sin(a+2.1))),(86,150,66),5) for a in(0,1.57,3.14,4.71)]; [c.line([(214+22*math.cos(a),124+22*math.sin(a)),(214+46*math.cos(a+.3),124+46*math.sin(a+.3))],(86,150,66),4) for a in(.8,2.4,3.9,5.5)]; [leaf(c,214+40*math.cos(a),124+40*math.sin(a),a,COL['Planta'],.8) for a in(1.3,2.9,4.4,6)]; c.me(326,92); c.arrow([(264,116),(304,100)],(230,230,236))
def h1(c): q=c.curve((20,168),(60,160),(134,76)); c.line(q,(120,176,206),20); c.line(q,(226,246,255),2); c.me(24,166,True); c.me(132,78)
def h2(c): c.circ(276,124,17,(150,206,236),HIT,2.8); c.circ(276,124,6.5,HIT); c.line([(268,110),(275,121),(269,130),(277,139)],(70,120,160),1.8); [c.poly([(276+a,124+b),(276+a*1.5,124+b*1.5-5),(276+a*1.3+6,124+b*1.3+5)],ICE,HIT,1.4) for a,b in((-20,-16),(-22,12),(2,24))]; c.foe(214,124); c.poly([(192,108),(204,96),(228,98),(238,114),(234,142),(216,152),(196,142)],(196,236,255,130),HIT,2.4); c.me(332,92); c.arrow([(298,112),(314,102)],(230,230,236))
def spikes(c,x,y,n=14): [c.poly([(x+20*math.cos(a-.13),y+20*math.sin(a-.13)),(x+42*math.cos(a),y+42*math.sin(a)),(x+20*math.cos(a+.13),y+20*math.sin(a+.13))],COL['Arena'],(255,226,160),1) for a in(i*6.2832/n for i in range(n))]
def e1(c): c.oval(34,148,20,14,(150,116,62),COL['Arena']); c.oval(34,149,12,8,(70,52,34)); c.dash(c.curve((56,138),(80,120),(98,108)),COL['Arena'],4); c.oval(122,98,24,16,(200,158,86),COL['Arena']); c.me(122,90)
def e2(c): c.oval(180,160,13,9,(150,116,62),COL['Arena']); c.dash(c.curve((192,154),(250,200),(244,140))+c.curve((246,134),(252,100),(280,118)),COL['Arena'],4.5); c.foe(206,104); c.txt(220,70,'?',20,HIT,True); spikes(c,306,124); c.me(306,124); c.foe(342,80); c.arrow([(334,92),(346,64)],HIT)
def w1(c): c.me(*A,True); [puff(c,x,y,r,a) for x,y,r,a in((58,134,13,120),(80,118,18,170))]; c.foe(80,120); puff(c,80,122,17,120); c.me(*B); go(c,(255,255,255,110))
def w2(c): c.line(c.curve((180,156),(236,60),(326,140)),(226,230,236,120),26); [(c.foe(x,y),puff(c,x,y+2,17,120),c.pow(x,y,18,(255,150,110),6,7)) for x,y in((212,116),(276,108))]; puff(c,326,140,24,190); c.me(326,140)
def l1(c): c.line([A,B],(255,236,150,90),14); c.line([A,B],(255,250,220),4); c.me(*A,True); c.me(*B); c.pow(*B,18,COL['Luz'],10,5)
def l2(c): c.circ(238,132,34,(255,236,150,90)); c.flame(238,148,1.5); c.foe(194,120); [c.line([(x-3,115),(x+3,121)],HIT,1.8) or c.line([(x+3,115),(x-3,121)],HIT,1.8) for x in(189,199)]; c.pow(194,120,17,COL['Luz'],8,6); c.line([(262,120),(316,96)],(255,250,220),3); c.me(328,90)
SH=(18,12,28,230)
def o1(c): c.oval(34,152,24,13,SH,COL['Oscuridad'],1.6); c.me(34,146,True); c.dash(c.curve((58,144),(80,128),(98,112)),COL['Oscuridad'],3); c.oval(122,104,25,13,SH,COL['Oscuridad'],1.6); c.me(122,94)
def o2(c): c.oval(330,150,18,10,SH,COL['Oscuridad'],1.6); c.dash(c.curve((314,156),(260,190),(208,142)),COL['Oscuridad'],3); c.poly([(252,112),(252,134),(196,160),(180,140),(196,122)],SH,COL['Oscuridad'],1.6); c.foe(256,122); c.me(200,136); c.arrow([(216,132),(238,126)],COL['Oscuridad']); c.arrow([(274,122),(308,126)],SHOT); c.me(330,142,True)
def top():
    a=Card(HEAD); a.txt(16,13,'Es tu esquiva de siempre',16,(206,208,218),True); a.me(110,124,True); a.arrow([(134,124),(222,124)]); a.me(250,124); a.said(206,'Mismo botón, misma espera y sin maná. Cambia cómo te mueves, y no hace daño.')
    b=Card(HEAD); b.txt(16,13,'Si es perfecta, sale lo gordo',16,(206,208,218),True); b.foe(70,124); b.arrow([(90,124),(146,124)],SHOT); b.me(168,124,True); b.star(168,124,20,34,10,(196,160,255,110),LILAC); b.arrow([(206,112),(262,92)]); b.me(286,84); b.said(206,'Es la que haces justo cuando te iban a dar, como el bloqueo perfecto del escudo.')
    d=Card(HEAD); d.txt(16,13,'Llevas una, la que elijas',16,(206,208,218),True)
    for i,k in enumerate(COL): t=i*6.2832/12-1.57; d.circ(179+62*math.cos(t),118+62*math.sin(t),11,COL[k],HIT if i==7 else None,3)
    d.me(179,118); d.said(206,'Se elige en el libro. No se combina con nada, y te la enseña una persona.'); return [a,b,d]
W,D=(212,168,92),(150,112,58)
def wall(c,x,y,w,h,n,k=W):                                                  # from the front: a stretch of wet sand, with its battlements
    c.poly([(x-w/2,y),(x+w/2,y),(x+w/2,y-h),(x-w/2,y-h)],k,D,2); m=w/(2*n-1); [c.poly([(x-w/2+2*i*m,y-h-7),(x-w/2+(2*i+1)*m,y-h-7),(x-w/2+(2*i+1)*m,y-h+1),(x-w/2+2*i*m,y-h+1)],k,D,1.6) for i in range(n)]
def tower(c,x,y,h): c.poly([(x-15,y),(x+15,y),(x+12,y-h),(x-12,y-h)],W,D,2); wall(c,x,y-h+2,32,9,3); c.oval(x,y-h*.6,3,5,(92,72,46)); c.line([(x-10,y-h*.3),(x+4,y-h*.3)],D,1.4)
def castle(c,x,y): c.oval(x,y+2,84,10,(20,18,16,110)); wall(c,x,y-34,58,40,4,(226,184,110)); wall(c,x,y,120,42,7); c.oval(x,y-52,16,17,(92,72,46),D,2); c.me(x,y-52); c.poly([(x-11,y),(x-11,y-16),(x-7,y-23),(x,y-26),(x+7,y-23),(x+11,y-16),(x+11,y)],(92,72,46),D,1.8)
def sunk(c,x,y): c.foe(x,y-9); c.oval(x,y+4,22,8,(176,134,70),D,1.6)
def sand():
    a=Card(); a.txt(16,13,'Te encierras',16,COL['Arena'],True); castle(a,179,180); a.arrow([(198,122),(286,88)],(245,150,70)); a.circ(294,85,6,(245,150,70),HIT); a.said(208,'Un castillo de arena mojada, tú dentro. Disparas desde ahí.')
    b=Card(); b.txt(16,13,'Una torre por golpe',16,COL['Arena'],True); castle(b,179,180); tower(b,106,182,92); tower(b,226,182,104); tower(b,254,182,92); sunk(b,58,180); sunk(b,302,180); b.foe(312,58); b.arrow([(298,66),(246,92)],SHOT); b.arrow([(74,160),(88,148)],SHOT); b.arrow([(286,160),(272,148)],SHOT)
    b.said(208,'Sale por donde le pegan, y quien pega se hunde hasta las rodillas.')
    d=Card(); d.txt(16,13,'Al abrirlo, caen',16,COL['Arena'],True); d.oval(179,176,92,15,(176,134,70),D,1.6); d.oval(179,170,52,11,W); d.me(179,152)
    for s in(-1,1):
        u=lambda x,y:(179+s*x,y); d.foe(*u(122,172)); q=[u(44,150),u(52,174),u(122,166),u(118,142)]; d.poly(q,W,D,2); d.poly([u(116,136),u(132,134),u(137,169),u(121,171)],W,D,2); [d.poly([u(132+k*1.4,136+k*9),u(140+k*1.4,135+k*9),u(141+k*1.4,141+k*9),u(133+k*1.4,142+k*9)],W,D,1.4) for k in range(4)]; d.arrow(d.curve(u(40,110),u(84,82),u(112,118)),COL['Arena']); d.pow(*u(134,158),22,HIT,7,6)
    d.arrow([(179,126),(179,92)],COL['Arena']); d.said(208,'La arena los barre a todos, y cada torre aplasta al que la levantó.'); return [a,b,d]
E=[element(*q) for q in(
 ('Fuego','Un estallido en los pies','Te lanza por los aires.','Revienta donde estabas.',f1,f2),('Agua','Te haces charco','Te cuelas entre ellos.','Te lo llevas y lo estampas.',a1,a2),('Tierra','La roca te empuja','Se queda, y para un disparo.','Otra sale debajo de él.',t1,t2),
 ('Viento','Como una hoja','Giras mientras vas.','Los dos siguientes te apartan.',v1,v2),('Rayo','En zigzag','Llegas una casilla más lejos.','Cae un rayo donde estabas.',r1,r2),('Acero','Surfeas una espada','La hoja desvía los disparos.','Lo cruzas, y el corte llega tarde.',s1,s2),
 ('Planta','Una liana','Tira de ti y te saca.','Otra lo deja atado.',p1,p2),('Hielo','Patinas','Llegas mucho más lejos.','Dejas una estatua que congela.',h1,h2),('Arena','Te hundes','Asomas más allá.','Buceas, y sales entre pinchos.',e1,e2),
 ('Vapor','Te haces nube','Los atraviesas.','Dura más, y los escalda.',w1,w2),('Luz','Recto y al instante','Estás allí antes que el golpe.','Lo ciegas, y dejas una llama.',l1,l2),('Oscuridad','Por tu sombra','Entras, y sales más allá.','Sales de la suya, detrás de él.',o1,o2))]
if __name__=='__main__': sheet(['Las esquivas: una por elemento',top(),'A la izquierda, la normal. A la derecha, la perfecta']+[E[i:i+3] for i in range(0,12,3)]+['La barrera de arena nueva: un castillo',sand()],sys.argv[1])
