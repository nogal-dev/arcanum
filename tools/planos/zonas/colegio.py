# The College's own zone, the west half of the north coast: python tools/planos/zonas/colegio.py out.jpg (from the root).
# CLEAN=1 leaves it without numbers or frame, for the continent's sheet (tools/planos/mundo.py), at 8 px a square (FULL=1, at 16).
# 356 x 235 squares, less its south-east corner (x over 220, y over 163), which is the capital's plan. El Alto is right below its first 220.
import sys,os,math,random,subprocess,tempfile
import numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); import colina
F=colina.F; q=16; ZW,ZH=356,235; W,H=ZW*q,ZH*q; CLEAN=os.environ.get('CLEAN'); random.seed(8); R=random.uniform; HX,HY=colina.CX,colina.CY
mine=lambda x,y: 0<x<ZW and 0<y<ZH and not(x>220 and y>163)
n=np.random.default_rng(3).normal(size=(26,40)); n=np.asarray(Image.fromarray(((n+3)/6*255).clip(0,255).astype('uint8')).resize((W,H),Image.BICUBIC)).astype(np.float32)/255-.5
xx=np.linspace(0,ZW/220,W,dtype=np.float32)[None]; g=np.stack([146+n*34,162+n*22,96+n*26],-1)
dry=np.clip(1-xx*7,0,1)[...,None]; g=g*(1-dry*.6)+np.array([206,196,140])*dry*.6; im=Image.fromarray(g.clip(0,255).astype('uint8')); d=ImageDraw.Draw(im)
def curve(p):
    o=[]; p=[p[0]]+p+[p[-1]]
    for i in range(1,len(p)-2):
        for t in range(60): t/=60; o.append(tuple(.5*(2*p[i][j]+(p[i+1][j]-p[i-1][j])*t+(2*p[i-1][j]-5*p[i][j]+4*p[i+1][j]-p[i+2][j])*t*t+(3*p[i][j]-p[i-1][j]-3*p[i+1][j]+p[i+2][j])*t**3) for j in(0,1)))
    return o+[p[-1]]
def thick(p,c,w):
    for (x,y),(u,v) in zip(p,p[1:]):
        k=int(math.hypot(u-x,v-y)*3)+1
        for i in range(k): a,b=(x+(u-x)*i/k)*q,(y+(v-y)*i/k)*q; d.ellipse([a-w*q/2,b-w*q/2,a+w*q/2,b+w*q/2],fill=c)
def rnd(x,y,r,**k): d.ellipse([(x-r)*q,(y-r)*q,(x+r)*q,(y+r)*q],**k)
def house(x,y,w,h,c=(150,84,58),a=0):
    ca,sa=math.cos(a),math.sin(a); Z=lambda u,v:((x+u*ca-v*sa)*q,(y+u*sa+v*ca)*q)
    d.polygon([Z(-w/2,-h/2),Z(w/2,-h/2),Z(w/2,h/2),Z(-w/2,h/2)],fill=c,outline=(58,38,32),width=5); d.line([Z(-w/2,0),Z(w/2,0)],fill=(58,38,32),width=4)
# the sea: cliffs, and a cove with a beach where the harbour is
co=curve([(-6,11),(14,14),(40,20),(60,19),(76,21),(90,18),(104,20),(114,27),(122,36),(132,39),(142,35),(148,25),(162,17),(190,12),(226,11),(262,14),(292,12),(312,15),(326,12),(362,8)])
A=lambda p,k=0:[(x*q,(y+k)*q) for x,y in p]
d.polygon(A(co,2.6)+[(W+50,-50),(-50,-50)],fill=(104,94,82)); beach=[p for p in co if 111<p[0]<150]
for i in range(0,len(co)-1,5): x,y=co[i]; d.line([(x*q,y*q),(x*q,(y+2.6)*q)],fill=(76,68,60),width=5)
thick([(x,y+1.2) for x,y in beach],(226,206,150),5)
for k,c in((0,(134,178,192)),(-3,(112,160,184)),(-7,(96,142,168))): d.polygon(A(co,k)+[(W+50,-90),(-50,-90)],fill=c)
# roads: from El Alto to the capital's bridge, up to the College, the students' street, and those of the coast
S=(190,160,112); E=(150,118,78); main=curve([(136,239),(139,222),(147,200),(159,186),(176,180),(198,182),(224,188)]); street=curve([(249,168),(247,156),(238,146),(226,141),(215,138),(215,134)])
thin=[curve([(190,181),(198,166),(207,150),(215,138)]),curve([(190,36.6),(172,38),(152,46),(140,48),(130,45)]),curve([(172,38),(188,28),(214,24),(248,28),(296,33),(362,37)]),curve([(148,47),(120,60),(84,54),(58,42),(47,31)]),
 curve([(84,54),(40,68),(-4,76)]),curve([(145,204),(122,186),(104,166)]),curve([(150,91),(136,104),(122,124),(114,136)]),curve([(152,195),(168,204),(182,212),(196,214)]),curve([(278,96),(288,101.4),(306,104)]),curve([(296,86),(300,72),(301,62),(300,33)]),curve([(314,33),(318,25),(319,20)])]
for c,k in((E,.7),(S,0)):
    for p in thin: thick(p,c,1.7+k)
    thick(main,c,3+k); thick(street,c,3+k)
# trees: a wood in the west, clumps, and the split ones by the salt flats
no=[(105,152,17),(166,217,13),(198,218,22),(130,50,22),(48,34,15),(318,104,33),(303,56,15),(244,148,16),(319,18,8)]
def tree(x,y,r,c=None):
    if any(math.hypot(x-a,y-b)<z for a,b,z in no) or not mine(x,y) or ((x-HX)/70)**2+((y-HY)/52)**2<1: return
    if any(math.hypot(x-a,y-b)<r+2.4 for p in [main,street]+thin for a,b in p[::8]): return
    if y<27+(14 if 105<x<152 else 0)-(6 if x>200 else 0): return
    rnd(x,y,r,fill=c or random.choice([(74,104,58),(86,116,62),(66,96,56)]),outline=(42,62,38),width=4)
for i in range(330): tree(random.gauss(52,15),random.gauss(118,20),R(1.6,2.5))
for x,y,k in((26,186,24),(60,214,24),(100,92,24),(20,40,24),(16,222,24),(98,208,24),(120,78,16),(172,152,20),(334,60,26),(268,150,16),(340,148,26),(262,50,14),(228,152,8)):
    for i in range(k): tree(random.gauss(x,8),random.gauss(y,7),R(1.4,2.2))
for x,y in((9,104),(15,112),(7,122),(17,94)):
    d.line([(x*q,(y+3)*q),(x*q,y*q),((x-2)*q,(y-3)*q)],fill=(48,40,38),width=18); d.line([(x*q,y*q),((x+2)*q,(y-2.6)*q)],fill=(48,40,38),width=14); rnd(x,y+3,1.4,fill=(70,60,50))
# the meadow where spells go wrong
for x,y,r,c in((98,148,4.6,(66,48,42)),(110,143,3.6,(206,232,240)),(115,154,4,(84,140,176)),(103,159,3.4,(218,190,120)),(93,158,2.8,(150,156,168)),(107,151.5,2.4,(74,130,58))):
    rnd(x,y,r+.7,fill=(120,112,76)); rnd(x,y,r,fill=c,outline=(60,50,44),width=4)
# the travellers' strip, the riverside gardens with their mills, the harbour, the hanging houses
thick([(159,213),(166,219),(174,224)],(140,122,80),11); thick([(159,213),(166,219),(174,224)],(190,172,118),10)
for i in range(5): house(158+i*4.1,211+i*3.2,4,2.4,random.choice([(176,72,60),(70,110,130),(196,150,70)]),.65)
for x,y,c in((192,223,(110,150,70)),(201,223,(134,120,72)),(192,230.6,(134,120,72)),(201,230.6,(96,140,76))):
    d.rectangle([(x-4)*q,(y-3.6)*q,(x+4)*q,(y+3.6)*q],fill=c,outline=(84,96,54),width=8)
    for j in range(5): d.line([((x-3.4)*q,(y-2.6+j*1.3)*q),((x+3.4)*q,(y-2.6+j*1.3)*q)],fill=(70,98,48),width=6)
for x,y,a in((212,224,.2),(204,214,-.1),(213,215,0),(211,231,.1)): house(x,y,6,5,a=a)
for x,y,a in((116,43,.6),(113,54,.1),(126,68,0),(106,45,.3),(146,40,-.8),(159,53,0),(140,56,0)): house(x,y,6,5,(108,116,126),a)
for x in(127,137): d.rectangle([(x-1)*q,24*q,(x+1)*q,38*q],fill=(150,112,72),outline=(70,50,36),width=5)
for x,y in((123,29),(131.5,27),(141,30)): d.ellipse([(x-1.3)*q,(y-3)*q,(x+1.3)*q,(y+3)*q],fill=(140,92,58),outline=(60,40,30),width=5)
for x in(41,48,55):
    house(x,22.6,5,5,(150,96,62)); d.line([((x+1)*q,19.6*q),((x+1)*q,12*q)],fill=(230,214,170),width=6); d.rectangle([(x+.2)*q,11.6*q,(x+1.8)*q,13*q],fill=(180,140,84),outline=(70,50,36),width=4)
# the students' street, with its little square and a well: it goes on beyond the edge, in the capital's plan
C3=[(150,84,58),(72,96,140),(150,110,66),(120,84,120),(176,120,64)]
rnd(238,146,5,fill=E); rnd(238,146,4.6,fill=S); rnd(238,146,1.3,fill=(92,142,176),outline=(58,38,32),width=5)
for i,(x,y,a) in enumerate(((225.6,146.6,.3),(231,151.6,.75),(238,155,1.25),(253.4,158,1.4),(252,150,.9),(240,139,.45),(249.6,136.6,.7),(256,144,.9))): house(x,y,6.6,5,C3[i%5],a)
# where they practise: the arena of the tournament, and a field for each element round it, far from the glass
rnd(318,104,11,fill=(140,122,80)); rnd(318,104,10,fill=(212,194,146),outline=(92,82,72),width=6); rnd(318,104,4,outline=(150,128,90),width=6)
for i,c in enumerate(colina.EL):
    a=math.radians(i*36-90); x,y=318+22.5*math.cos(a),104+22.5*math.sin(a); rnd(x,y,5.4,fill=(178,164,134),outline=(84,74,64),width=4); rnd(x,y,3.9,fill=c,outline=(60,50,44),width=4)
for i in range(3):          # the greenhouses, facing the sun, with a row of trees against the wind from the sea
    x=291+i*0; y=52+i*8
    house(x,y,13,5.6,(156,204,184)); [d.line([((x+k)*q,(y-2.8)*q),((x+k)*q,(y+2.8)*q)],fill=(96,140,124),width=4) for k in(-4,-1.5,1,3.5)]
for i in range(6): rnd(283+i*2.7,44.6,1.5,fill=(74,104,58),outline=(42,62,38),width=4)
# the cliff where the wind's pupils jump, with its net
d.polygon([((x)*q,(y)*q) for x,y in((313,15),(325,13.4),(323,6),(314.4,7))],outline=(236,226,196),width=6)
for k in range(1,6): d.line([((313+k*2+.2)*q,14.6*q),((314.4+k*1.45)*q,6.9*q)],fill=(236,226,196),width=3); 
for k in(8.6,10.6,12.6): d.line([((314-(k-7)*.16)*q,k*q),((323.4+(k-7)*.2)*q,(k-.7)*q)],fill=(236,226,196),width=3)
d.rectangle([318*q,12.6*q,320.4*q,19*q],fill=(158,120,78),outline=(70,50,36),width=5)
colina.hill(im,q); d=ImageDraw.Draw(im)
# the row of marked stones, the same round as in El Alto's plan (the one that is missing is the stone in the south, before the Aro)
for i in range(-30,30):
    a=math.radians(228.6+i*8.2*360/(math.tau*240)); x,y=350+240*math.cos(a),315+240*math.sin(a)
    if i%2==0 and mine(x,y) and ((x-HX)/70)**2+((y-HY)/52)**2>1 and math.hypot(x-318,y-104)>30: rnd(x,y,1.5,fill=(120,122,134),outline=(34,32,38),width=7)
if CLEAN:
    if not os.environ.get('FULL'): im=im.resize((ZW*8,ZH*8),Image.LANCZOS)
    im.save(sys.argv[1]); sys.exit()
for x,y in((50,112),(53,115),(48,116),(66,128),(69,131),(96,138),(116,146),(90,150),(30,196),(33,199)): rnd(x,y,.9,fill=(206,40,36),outline='white',width=4)
t=os.path.join(tempfile.gettempdir(),'cap.png'); subprocess.run([sys.executable,'tools/planos/zonas/capital.py',t,'whole'],env={**os.environ},check=True)
c=Image.open(t).convert('RGB'); k=c.width/288; c=c.crop((0,0,round(136*k),round(72*k))).resize((136*q,72*q),Image.LANCZOS); os.remove(t); im.paste(c,(220*q,163*q))
im=im.resize((ZW*8,ZH*8),Image.LANCZOS); q=8; W,H=im.size; d=ImageDraw.Draw(im); PLAN=(252,240,206); d.line([(220*q,H),(220*q,163*q),(W,163*q)],fill=PLAN,width=7)
N=[('El Aro','de pie en su colina, mirando a la capital',181,86),('La gradería y el patio','por aquí se entra; al sol, medio Colegio sentado',238,110),('La loma y la puerta de atrás','los carros del puerto entran por aquí',232,66),
 ('Las piedras de las horas','la luz del hueco del Aro dice qué hora es',188,51),('La calle de los alumnos','sigue hasta el puente: aquí viven casi todos',262,152),('Los campos de práctica','uno por elemento, y en medio el del torneo',318,104),
 ('Los invernaderos','las plantas de Alquimia',281,60),('El salto','los de viento se tiran con una red debajo',331,20),('El puerto','llegan alumnos de todo el continente',157,27),('Las casas colgadas','bajan con cuerdas a por huevos; en una, el cartógrafo',63,30),
 ('El prado de los fallos','lo que sale mal se tira aquí, y atrae criaturas',122,150),('El bosque del viento','torcido por el mar, con criaturas',52,122),('Los árboles partidos','la linde con el rayo: aquí ya cae alguno',23,104),
 ('La fila de piedras','la que viene de El Alto: pasa por debajo del Aro',150,170),('El campo de los viajeros','junto al camino que sube de El Alto',156,224),('Las huertas del río','de aquí come el Colegio',184,227)]
for i,(_,_,x,y) in enumerate(N): X,Y=x*q,y*q; d.ellipse([X-32,Y-32,X+32,Y+32],fill=(158,34,34),outline=(255,248,232),width=5); d.text((X,Y),str(i+1),font=F(38),fill='white',anchor='mm')
rows=8; o=Image.new('RGB',(W+80,H+150+rows*104+20),(251,244,226)); o.paste(im,(40,110)); d=ImageDraw.Draw(o); ink=(48,36,34)
d.rectangle([37,107,43+W,113+H],outline=(90,72,58),width=5); d.text((40,14),'El Colegio del Cénit y su orilla',font=F(64),fill=ink)
def tag(t,x,y,an='mm'):
    p=(40+x*q,110+y*q); b=d.textbbox(p,t,font=F(40),anchor=an); d.rectangle([b[0]-12,b[1]-10,b[2]+12,b[3]+10],fill=(252,246,228),outline=(120,90,70),width=3); d.text(p,t,font=F(40),fill=ink,anchor=an)
tag('A El Alto',118,230); tag('La capital',318,208); tag('Al resto de la costa',353,43,'rm'); tag('Al salar del rayo',3,85,'lm'); tag('El mar',84,7)
for i,(t,s,_,_) in enumerate(N):
    x,y=44+i//rows*1440,H+146+i%rows*104; d.ellipse([x,y,x+66,y+66],fill=(158,34,34)); d.text((x+33,y+33),str(i+1),font=F(38),fill='white',anchor='mm'); d.text((x+88,y-8),t,font=F(42),fill=ink); d.text((x+88,y+44),s,font=F(35,''),fill=(92,74,64))
o.save(sys.argv[1],quality=88); print(o.size)
