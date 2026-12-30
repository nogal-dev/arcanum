# The College's own zone, the west half of the north coast: python tools/planos/zonas/colegio.py out.jpg (from the root).
# CLEAN=1 leaves it without numbers or frame, for the continent's sheet (tools/planos/mundo.py). 208 x 250 squares.
import sys,os,math,random
import numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); import colina
F=colina.F; q=int(os.environ.get('Q',8)); W,H=208*q,250*q; CLEAN=os.environ.get('CLEAN'); random.seed(8); R=random.uniform
HX,HY=100,134; KX,KY,KR=265.4,315.4,136          # the hill, and the capital's round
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
co=curve([(-6,18),(20,19),(40,21),(60,19),(84,22),(104,18),(124,20),(134,27),(142,36),(152,39),(162,35),(168,25),(182,17),(214,11)])
A=lambda p,k=0:[(x*q,(y+k)*q) for x,y in p]
d.polygon(A(co,2.6)+[(W+50,-50),(-50,-50)],fill=(104,94,82)); beach=[p for p in co if 131<p[0]<170]
for i in range(0,len(co)-1,5): x,y=co[i]; d.line([(x*q,y*q),(x*q,(y+2.6)*q)],fill=(76,68,60),width=3)
thick([(x,y+1.2) for x,y in beach],(226,206,150),5)
for k,c in((0,(134,178,192)),(-3,(112,160,184)),(-7,(96,142,168))): d.polygon(A(co,k)+[(W+50,-90),(-50,-90)],fill=c)
# the river along the capital's wall
def disc(r,c): d.ellipse([(KX-r)*q,(KY-r)*q,(KX+r)*q,(KY+r)*q],fill=c)
disc(KR+13.4,(58,96,124)); disc(KR+12.6,(92,142,176)); disc(KR+1.5,(58,96,124)); disc(KR+.6,(80,66,58)); disc(KR-1.6,(176,160,140)); disc(KR-3.6,(150,150,120))
for r,a in[(KR-v,t/10) for v in(10,19,33,42,56) for t in range(1980,2600,int(4400/(KR-v)))]:
    a=math.radians(a); x,y=KX+r*math.cos(a),KY+r*math.sin(a)
    if x<212 and y<254: house(x,y,6,5,random.choice([(72,120,112),(150,96,60),(176,150,80),(120,84,112)]),a+math.pi/2)
pol=lambda r,a:(KX+r*math.cos(math.radians(a)),KY+r*math.sin(math.radians(a))); GA=232
# roads
S=(190,160,112); E=(150,118,78); main=curve([(45,254),(50,236),(60,214),(74,194),(90,178),(100,170),(123,168),(148,178),pol(KR+16,GA)])
thin=[curve([(100,170),(100,161)]),curve([(100,102),(100,82),(112,62),(134,50),(148,45)]),curve([(134,50),(170,48),(214,44)]),curve([(100,82),(80,60),(58,42),(47,31)]),curve([(80,60),(40,72),(-4,78)]),curve([(74,194),(52,178),(40,160)]),curve([(77,190),(98,206),(108,219),(114,226)])]
for c,k in((E,.7),(S,0)):
    for p in thin: thick(p,c,1.7+k)
    thick(main,c,3+k)
a0,b0=pol(KR-2,GA),pol(KR+15,GA); thick([a0,b0],(70,50,36),4.6); thick([a0,b0],(158,120,78),3.8)
g0=pol(KR-1,GA); house(g0[0],g0[1],9,5,(120,108,98),math.radians(GA+90))
# trees: a wood in the east, clumps, and the split ones by the salt flats
no=[(HX,HY+2,36),(45,150,17),(80,216,17),(116,224,20),(150,46,22),(48,34,15),(146,176,15)]
def tree(x,y,r,c=None):
    if any(math.hypot(x-a,y-b)<z for a,b,z in no) or math.hypot(x-KX,y-KY)<KR+17: return
    if any(math.hypot(x-a,y-b)<r+2.4 for p in [main]+thin for a,b in p[::12]): return
    if y<27+(14 if 125<x<172 else 0): return
    rnd(x,y,r,fill=c or random.choice([(74,104,58),(86,116,62),(66,96,56)]),outline=(42,62,38),width=2)
for i in range(330): tree(random.gauss(176,16),random.gauss(108,19),R(1.6,2.5))
for x,y in((26,116),(22,206),(72,92),(20,46),(124,86),(16,176),(84,232)):
    for i in range(24): tree(random.gauss(x,8),random.gauss(y,7),R(1.4,2.2))
for x,y in((9,104),(15,112),(7,122),(17,94)):
    d.line([(x*q,(y+3)*q),(x*q,y*q),((x-2)*q,(y-3)*q)],fill=(48,40,38),width=9); d.line([(x*q,y*q),((x+2)*q,(y-2.6)*q)],fill=(48,40,38),width=7); rnd(x,y+3,1.4,fill=(70,60,50))
# the meadow where spells go wrong
for x,y,r,c in((38,146,4.6,(66,48,42)),(50,141,3.6,(206,232,240)),(55,152,4,(84,140,176)),(43,157,3.4,(218,190,120)),(33,156,2.8,(150,156,168)),(47,149.5,2.4,(74,130,58))):
    rnd(x,y,r+.7,fill=(120,112,76)); rnd(x,y,r,fill=c,outline=(60,50,44),width=2)
# the travellers' strip, the riverside gardens with their mills, the street, the harbour, the hanging houses
thick([(73,211),(79,217),(86,222)],(140,122,80),11); thick([(73,211),(79,217),(86,222)],(190,172,118),10)
for i in range(5): house(72+i*4.1,209.5+i*3.2,4,2.4,random.choice([(176,72,60),(70,110,130),(196,150,70)]),.65)
for x,y,c in((100,232,(110,150,70)),(109,232,(134,120,72)),(100,241,(134,120,72)),(109,241,(96,140,76))):
    d.rectangle([(x-4)*q,(y-3.6)*q,(x+4)*q,(y+3.6)*q],fill=c,outline=(84,96,54),width=4)
    for j in range(5): d.line([((x-3.4)*q,(y-2.6+j*1.3)*q),((x+3.4)*q,(y-2.6+j*1.3)*q)],fill=(70,98,48),width=3)
for x,y,a in((119,232,.2),(121,221,-.1),(114,215,0),(119,242,.1)): house(x,y,6,5,a=a)
for y in(228,238):
    x=KX-math.sqrt((KR+12.4)**2-(KY-y)**2); house(x-1,y,5,4.4,(118,98,86)); rnd(x+3,y,2.2,outline=(84,58,40),width=5)
x=KX-math.sqrt((KR+12.4)**2-(KY-216)**2); d.rectangle([(x-2)*q,215*q,(x+6)*q,217.6*q],fill=(150,112,72),outline=(70,50,36),width=3)
for x,y,a in((136,168,.35),(143,171,.35),(151,175,.5),(134,178,.35),(141,181,.4),(149,186,.6)): house(x,y,6,4.6,random.choice([(150,84,58),(72,96,140),(150,110,66)]),a)
for x,y,a in((136,43,.6),(143,57,.1),(152,56,0),(161,55,-.1),(166,42,-.8),(156,63,0),(146,64,0)): house(x,y,6,5,(108,116,126),a)
for x in(147,157): d.rectangle([(x-1)*q,24*q,(x+1)*q,38*q],fill=(150,112,72),outline=(70,50,36),width=3)
for x,y in((143,29),(151.5,27),(161,30)): d.ellipse([(x-1.3)*q,(y-3)*q,(x+1.3)*q,(y+3)*q],fill=(140,92,58),outline=(60,40,30),width=3)
for x in(41,48,55):
    house(x,22.6,5,5,(150,96,62)); d.line([((x+1)*q,19.6*q),((x+1)*q,12*q)],fill=(230,214,170),width=3); d.rectangle([(x+.2)*q,11.6*q,(x+1.8)*q,13*q],fill=(180,140,84),outline=(70,50,36),width=2)
colina.hill(im,q,colina.CX-HX,colina.CY-HY); d=ImageDraw.Draw(im)
# the row of marked stones, the same round as in El Alto's plan (the ninth is the stone in the south of the clock)
for i in range(-10,16):
    a=math.radians(228.6+i*8.2*360/(math.tau*240)); x,y=259+240*math.cos(a),330+240*math.sin(a)
    if i and i%2==0 and 0<x<208 and 0<y<250 and math.hypot(x-HX,y-HY)>34: rnd(x,y,1.4,fill=(120,122,134),outline=(34,32,38),width=4)
if CLEAN: im.save(sys.argv[1],quality=92); sys.exit()
for x,y in((160,104),(163,107),(158,108),(186,98),(189,101),(36,138),(56,146),(30,150),(24,54),(28,57),(24,218),(27,221)): rnd(x,y,.85,fill=(206,40,36),outline='white',width=2)
N=[('El Colegio, en su colina','casi todos viven en la ciudad: suben de día y bajan al atardecer',122,118),
 ('La puerta de los pueblos','el barrio de fuera da aquí: un puente y ya estás',193,196),
 ('La calle de los alumnos','taberna, velas, papel y túnicas de segunda mano',158,167),
 ('Las huertas del río','y sus molinos: de aquí come el Colegio',91,237),
 ('El campo de los viajeros','junto al camino que sube de El Alto',72,224),
 ('El prado de los fallos','lo que sale mal se tira aquí, y atrae criaturas',62,140),
 ('El puerto','pequeño, entre el salar del rayo y el bosque',172,52),
 ('Las casas colgadas','bajan con cuerdas a por huevos. En una, el cartógrafo',62,30),
 ('La fila de piedras','la que viene de El Alto: pasa por debajo del Colegio',39,214),
 ('Los árboles partidos','la linde con el rayo: aquí ya cae alguno',22,104),
 ('El bosque del viento','torcido por el mar, con criaturas',178,120)]
f=F(30)
for i,(_,_,x,y) in enumerate(N): X,Y=x*q,y*q; d.ellipse([X-27,Y-27,X+27,Y+27],fill=(158,34,34),outline=(255,248,232),width=4); d.text((X,Y),str(i+1),font=F(32),fill='white',anchor='mm')
LG=len(N)*96+40; o=Image.new('RGB',(W+80,H+140+LG),(251,244,226)); o.paste(im,(40,110)); d=ImageDraw.Draw(o); ink=(48,36,34)
d.rectangle([37,107,43+W,113+H],outline=(90,72,58),width=5); d.text((40,18),'El Colegio del Cénit y su orilla',font=F(60),fill=ink)
def tag(t,x,y,an='mm'):
    p=(40+x*q,110+y*q); b=d.textbbox(p,t,font=F(32),anchor=an); d.rectangle([b[0]-10,b[1]-8,b[2]+10,b[3]+8],fill=(252,246,228),outline=(120,90,70),width=2); d.text(p,t,font=F(32),fill=ink,anchor=an)
tag('A El Alto',45,246); tag('La capital',190,236); tag('Al resto de la costa',206,52+8,'rm'); tag('Al salar del rayo',2.5,84,'lm'); tag('El mar',86,7)
for i,(t,s,_,_) in enumerate(N):
    y=H+140+i*96; d.ellipse([44,y,104,y+60],fill=(158,34,34)); d.text((74,y+30),str(i+1),font=F(34),fill='white',anchor='mm'); d.text((124,y-6),t,font=F(38),fill=ink); d.text((124,y+40),s,font=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',34),fill=(92,74,64))
o.save(sys.argv[1],quality=90); print(o.size)
