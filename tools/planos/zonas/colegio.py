# The College's own zone, the west half of the north coast: python tools/planos/zonas/colegio.py out.jpg (from the root).
# CLEAN=1 leaves it without numbers or frame, for the continent's sheet (tools/planos/mundo.py). 220 x 235 squares, as wide as El Alto, which is right below.
import sys,os,math,random
import numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); import colina
F=colina.F; q=int(os.environ.get('Q',8)); W,H=220*q,235*q; CLEAN=os.environ.get('CLEAN'); random.seed(8); R=random.uniform
HX,HY=170,140
n=np.random.default_rng(3).normal(size=(26,22)); n=np.asarray(Image.fromarray(((n+3)/6*255).clip(0,255).astype('uint8')).resize((W,H),Image.BICUBIC)).astype(float)/255-.5
yy=np.linspace(0,1,H)[:,None]; xx=np.linspace(0,1,W)[None]; g=np.stack([146+n*34+0*yy,162+n*22+0*yy,96+n*26+0*yy],-1)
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
    d.polygon([Z(-w/2,-h/2),Z(w/2,-h/2),Z(w/2,h/2),Z(-w/2,h/2)],fill=c,outline=(58,38,32),width=3); d.line([Z(-w/2,0),Z(w/2,0)],fill=(58,38,32),width=2)
# the sea: cliffs, and a cove with a beach where the harbour is
co=curve([(-6,11),(14,14),(40,20),(60,19),(76,21),(90,18),(104,20),(114,27),(122,36),(132,39),(142,35),(148,25),(162,17),(190,12),(226,8)])
A=lambda p,k=0:[(x*q,(y+k)*q) for x,y in p]
d.polygon(A(co,2.6)+[(W+50,-50),(-50,-50)],fill=(104,94,82)); beach=[p for p in co if 111<p[0]<150]
for i in range(0,len(co)-1,5): x,y=co[i]; d.line([(x*q,y*q),(x*q,(y+2.6)*q)],fill=(76,68,60),width=3)
thick([(x,y+1.2) for x,y in beach],(226,206,150),5)
for k,c in((0,(134,178,192)),(-3,(112,160,184)),(-7,(96,142,168))): d.polygon(A(co,k)+[(W+50,-90),(-50,-90)],fill=c)
# roads
S=(190,160,112); E=(150,118,78); main=curve([(136,239),(139,222),(147,200),(159,184),(170,176),(193,174),(208,181),(224,188)])
thin=[curve([(170,176),(170,167)]),curve([(170,108),(168,90),(154,66),(134,52),(128,45)]),curve([(134,50),(170,49),(226,44)]),curve([(154,66),(120,62),(84,54),(58,42),(47,31)]),curve([(84,54),(40,68),(-4,76)]),curve([(145,204),(122,186),(104,166)]),curve([(152,193),(168,204),(182,212),(196,214)])]
for c,k in((E,.7),(S,0)):
    for p in thin: thick(p,c,1.7+k)
    thick(main,c,3+k)
# trees: a wood in the east, clumps, and the split ones by the salt flats
no=[(HX,HY+2,34),(105,152,17),(166,217,13),(198,218,22),(130,50,20),(48,34,15),(208,180,14)]
def tree(x,y,r,c=None):
    if any(math.hypot(x-a,y-b)<z for a,b,z in no) or min(x,220-x,235-y)<0: return
    if any(math.hypot(x-a,y-b)<r+2.4 for p in [main]+thin for a,b in p[::12]): return
    if y<27+(14 if 105<x<152 else 0): return
    rnd(x,y,r,fill=c or random.choice([(74,104,58),(86,116,62),(66,96,56)]),outline=(42,62,38),width=2)
for i in range(330): tree(random.gauss(52,15),random.gauss(118,20),R(1.6,2.5))
for x,y in((26,186),(60,214),(100,92),(20,40),(200,78),(16,222),(98,208),(196,102)):
    for i in range(24): tree(random.gauss(x,8),random.gauss(y,7),R(1.4,2.2))
for x,y in((9,104),(15,112),(7,122),(17,94)):
    d.line([(x*q,(y+3)*q),(x*q,y*q),((x-2)*q,(y-3)*q)],fill=(48,40,38),width=9); d.line([(x*q,y*q),((x+2)*q,(y-2.6)*q)],fill=(48,40,38),width=7); rnd(x,y+3,1.4,fill=(70,60,50))
# the meadow where spells go wrong
for x,y,r,c in((98,148,4.6,(66,48,42)),(110,143,3.6,(206,232,240)),(115,154,4,(84,140,176)),(103,159,3.4,(218,190,120)),(93,158,2.8,(150,156,168)),(107,151.5,2.4,(74,130,58))):
    rnd(x,y,r+.7,fill=(120,112,76)); rnd(x,y,r,fill=c,outline=(60,50,44),width=2)
# the travellers' strip, the riverside gardens with their mills, the street, the harbour, the hanging houses
thick([(159,213),(166,219),(174,224)],(140,122,80),11); thick([(159,213),(166,219),(174,224)],(190,172,118),10)
for i in range(5): house(158+i*4.1,211+i*3.2,4,2.4,random.choice([(176,72,60),(70,110,130),(196,150,70)]),.65)
for x,y,c in((192,223,(110,150,70)),(201,223,(134,120,72)),(192,230.6,(134,120,72)),(201,230.6,(96,140,76))):
    d.rectangle([(x-4)*q,(y-3.6)*q,(x+4)*q,(y+3.6)*q],fill=c,outline=(84,96,54),width=4)
    for j in range(5): d.line([((x-3.4)*q,(y-2.6+j*1.3)*q),((x+3.4)*q,(y-2.6+j*1.3)*q)],fill=(70,98,48),width=3)
for x,y,a in((212,224,.2),(204,214,-.1),(213,215,0),(211,231,.1)): house(x,y,6,5,a=a)
for x,y,a in((206,174,.35),(214,178,.4),(205,187,.35),(213,191.5,.35)): house(x,y,6,4.6,random.choice([(150,84,58),(72,96,140),(150,110,66)]),a)
for x,y,a in((116,43,.6),(113,54,.1),(124,69,0),(106,45,.3),(146,42,-.8),(159,57,0),(120,52,0)): house(x,y,6,5,(108,116,126),a)
for x in(127,137): d.rectangle([(x-1)*q,24*q,(x+1)*q,38*q],fill=(150,112,72),outline=(70,50,36),width=3)
for x,y in((123,29),(131.5,27),(141,30)): d.ellipse([(x-1.3)*q,(y-3)*q,(x+1.3)*q,(y+3)*q],fill=(140,92,58),outline=(60,40,30),width=3)
for x in(41,48,55):
    house(x,22.6,5,5,(150,96,62)); d.line([((x+1)*q,19.6*q),((x+1)*q,12*q)],fill=(230,214,170),width=3); d.rectangle([(x+.2)*q,11.6*q,(x+1.8)*q,13*q],fill=(180,140,84),outline=(70,50,36),width=2)
colina.hill(im,q,colina.CX-HX,colina.CY-HY); d=ImageDraw.Draw(im)
# the row of marked stones, the same round as in El Alto's plan (the ninth is the stone in the south of the clock)
for i in range(-10,16):
    a=math.radians(228.6+i*8.2*360/(math.tau*240)); x,y=350+240*math.cos(a),315+240*math.sin(a)
    if i and i%2==0 and 0<x<220 and 0<y<235 and math.hypot(x-HX,y-HY)>34: rnd(x,y,1.4,fill=(120,122,134),outline=(34,32,38),width=4)
if CLEAN: im.save(sys.argv[1],quality=92); sys.exit()
for x,y in((50,112),(53,115),(48,116),(66,128),(69,131),(96,138),(116,146),(90,150),(30,196),(33,199),(202,84),(205,87)): rnd(x,y,.85,fill=(206,40,36),outline='white',width=2)
N=[('El Colegio, en su colina','casi todos viven en la ciudad: suben de día y bajan al atardecer',194,122),
 ('A la puerta de los pueblos','el barrio de fuera da aquí: un puente y ya estás',215,199),
 ('La calle de los alumnos','taberna, velas, papel y túnicas de segunda mano',208,166),
 ('Las huertas del río','de aquí come el Colegio',184,227),
 ('El campo de los viajeros','junto al camino que sube de El Alto',160,223),
 ('El prado de los fallos','lo que sale mal se tira aquí, y atrae criaturas',118,138),
 ('El puerto','pequeño, entre el salar del rayo y el bosque',168,61),
 ('Las casas colgadas','bajan con cuerdas a por huevos. En una, el cartógrafo',62,30),
 ('La fila de piedras','la que viene de El Alto: pasa por debajo del Colegio',127,214),
 ('Los árboles partidos','la linde con el rayo: aquí ya cae alguno',22,104),
 ('El bosque del viento','torcido por el mar, con criaturas',52,124)]
f=F(30)
for i,(_,_,x,y) in enumerate(N): X,Y=x*q,y*q; d.ellipse([X-27,Y-27,X+27,Y+27],fill=(158,34,34),outline=(255,248,232),width=4); d.text((X,Y),str(i+1),font=F(32),fill='white',anchor='mm')
LG=len(N)*96+40; o=Image.new('RGB',(W+80,H+140+LG),(251,244,226)); o.paste(im,(40,110)); d=ImageDraw.Draw(o); ink=(48,36,34)
d.rectangle([37,107,43+W,113+H],outline=(90,72,58),width=5); d.text((40,18),'El Colegio del Cénit y su orilla',font=F(60),fill=ink)
def tag(t,x,y,an='mm'):
    p=(40+x*q,110+y*q); b=d.textbbox(p,t,font=F(32),anchor=an); d.rectangle([b[0]-10,b[1]-8,b[2]+10,b[3]+8],fill=(252,246,228),outline=(120,90,70),width=2); d.text(p,t,font=F(32),fill=ink,anchor=an)
tag('A El Alto',136,231.5); tag('A la capital',218,205.5,'rm'); tag('Al resto de la costa',218,37,'rm'); tag('Al salar del rayo',2.5,84,'lm'); tag('El mar',80,7)
for i,(t,s,_,_) in enumerate(N):
    y=H+140+i*96; d.ellipse([44,y,104,y+60],fill=(158,34,34)); d.text((74,y+30),str(i+1),font=F(34),fill='white',anchor='mm'); d.text((124,y-6),t,font=F(38),fill=ink); d.text((124,y+40),s,font=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',34),fill=(92,74,64))
o.save(sys.argv[1],quality=90); print(o.size)
