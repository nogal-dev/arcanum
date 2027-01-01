"""The ley lines over the continent, and the way the islands of wind go: python tools/planos/ley.py <out.jpg>   (needs docs/mundo-con-dibujos.jpg, by mundo.py)"""
import sys,math
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
W=2400; K=W/1600; F=lambda s:ImageFont.truetype('C:/Windows/Fonts/seguisb.ttf',s) if s<40 else ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',s); INK=(40,34,30)
def sm(p,n=24,shut=False):
    o=[]; q=[p[-1]]+list(p)+[p[0],p[1]] if shut else [p[0]]+list(p)+[p[-1]]
    for a,b,c,d in zip(q,q[1:],q[2:],q[3:]):
        for k in range(n): t=k/n; o.append(tuple(.5*(2*b[i]+(c[i]-a[i])*t+(2*a[i]-5*b[i]+4*c[i]-d[i])*t*t+(3*b[i]-a[i]-3*c[i]+d[i])*t**3) for i in(0,1)))
    return o+([p[0]] if shut else [p[-1]])
RAYO,PLANTA,EXILE,FAIR,GALLOWS,ICE,EARTH=(285,212),(1083,285),(1432,768),(1116,838),(535,1548),(128,640),(847,807)
STRONG=[[(40,120),(150,178),RAYO,(640,175),PLANTA,(1420,365),(1590,400)],[(960,30),(1000,150),PLANTA,(1275,540),EXILE,(1592,968)],[(1592,690),EXILE,(1320,852),FAIR,(980,800),EARTH],
    [(1130,600),(1150,720),FAIR,(1010,1085),(800,1350),GALLOWS,(440,1597)],[(565,1597),GALLOWS,(447,1120),(388,690),RAYO,(222,30)]]   # each goes from one end of the land to the other; the third ends where the dwarves' runes drink it
WAY=[(0,RAYO,PLANTA),(1,PLANTA,EXILE),(2,EXILE,FAIR),(3,FAIR,GALLOWS),(4,GALLOWS,RAYO)]   # the islands: along a strong one until another crosses it, and on by that one
SURE=[[(1290,60),PLANTA,(980,560),EARTH,(700,1080),(585,1240),GALLOWS,(510,1600)],[(560,40),(650,210),(764,402),EARTH,(905,975),(1000,1262),(1050,1420)]]      # the two of the city of earth; the first reaches the great tree
MAYBE=[[ICE,(330,700),(509,765),(680,905),(960,900),FAIR],[(40,930),(268,905),(509,1000),(862,990),(1092,1010),(1375,962),(1590,930)],[(1330,1270),(1333,1190),(1375,962),(1310,866),(1262,700),(1250,540)],[(30,1500),(200,1462),GALLOWS,(760,1590)],[RAYO,(300,520),(268,905),(195,1068),(200,1462)]]
LOST=[(165,183),(1195,310),(1535,705),(1215,850),(625,1500)]   # a group of wild islands by each stop, never over a town: their shadow would never leave it
LOST=[min([p for q in STRONG for p in sm(q)],key=lambda a:math.dist(a,p)) for p in LOST]; STOP=[('Rayo',RAYO),('Planta',PLANTA),('Los desterrados',EXILE),('La feria, junto al desierto',FAIR),('El Risco de la Horca',GALLOWS)]
im=Image.open('docs/mundo-con-dibujos.jpg').resize((W,W),Image.LANCZOS); ImageDraw.Draw(im).rectangle([int(1028*K),int(1402*K),int(1480*K),int(1578*K)],fill=im.getpixel((int(1540*K),int(1500*K)))); im=Image.blend(im,Image.new('RGB',im.size,(18,22,48)),.58); gl=Image.new('RGB',im.size); g=ImageDraw.Draw(gl); d=ImageDraw.Draw(im); P=lambda q:[(x*K,y*K) for x,y in q]
for q in MAYBE:
    s=sm(q); run=0; g.line(P(s),fill=(16,40,52),width=22,joint='curve')
    for a,b in zip(s,s[1:]):
        run+=math.dist(a,b)
        if run%22<13: d.line(P([a,b]),fill=(112,176,196),width=5)
for q in SURE: s=sm(q); g.line(P(s),fill=(30,92,110),width=30,joint='curve'); d.line(P(s),fill=(150,240,248),width=9,joint='curve')
R=[sm(q) for q in STRONG]
for r in R: g.line(P(r),fill=(130,104,40),width=56,joint='curve')
im=ImageChops.screen(im,gl.filter(ImageFilter.GaussianBlur(16))); d=ImageDraw.Draw(im)
for r in R: d.line(P(r),fill=(255,222,130),width=18,joint='curve'); d.line(P(r),fill=(255,250,226),width=6,joint='curve')
for k,a,b in WAY:
    r=R[k]; i,j=r.index(a),r.index(b); w=r[i:j+1]; d.line(P(w),fill=(214,92,30),width=9,joint='curve'); run=0
    for u,v in zip(w,w[1:]):
        run+=math.dist(u,v)
        if run>120 and math.dist(u,b)>60: run=0; t=math.atan2(v[1]-u[1],v[0]-u[0]); x,y=u[0]*K,u[1]*K; d.polygon([(x+30*math.cos(t),y+30*math.sin(t)),(x+25*math.cos(t+2.3),y+25*math.sin(t+2.3)),(x+25*math.cos(t-2.3),y+25*math.sin(t-2.3))],fill=(214,92,30),outline=(255,250,226),width=3)
def ring(p,r_,c,o,w=6): x,y=p[0]*K,p[1]*K; d.ellipse([x-r_,y-r_,x+r_,y+r_],fill=c,outline=o,width=w)
def isle(x,y,s): d.polygon([(x-26*s,y),(x+26*s,y),(x+12*s,y+18*s),(x+2*s,y+30*s),(x-12*s,y+14*s)],fill=(140,116,104),outline='white',width=3); d.polygon([(x-28*s,y+2),(x-16*s,y-7*s),(x+18*s,y-7*s),(x+28*s,y+2)],fill=(150,196,116),outline='white',width=3)
def tag(p,t,dx,dy,c=(252,246,228),a='mm',s=32): x,y=p[0]*K+dx,p[1]*K+dy; b=d.textbbox((x,y),t,font=F(s),anchor=a); d.rectangle([b[0]-12,b[1]-8,b[2]+12,b[3]+10],fill=c,outline=(92,70,48),width=3); d.text((x,y),t,font=F(s),fill=INK,anchor=a)
for x,y,u,v in((1338,690,1505,842),(1082,772,1249,914)):                       # room for a zone of some 200 squares
    for a in range(int(x*K),int(u*K),26): d.line([a,y*K,a+14,y*K],fill='white',width=5); d.line([a,v*K,a+14,v*K],fill='white',width=5)
    for b in range(int(y*K),int(v*K),26): d.line([x*K,b,x*K,b+14],fill='white',width=5); d.line([u*K,b,u*K,b+14],fill='white',width=5)
for i,(t,p) in enumerate(STOP): ring(p,34,(190,60,40),'white',7); d.text((p[0]*K,p[1]*K-3),str(i+1),font=F(39),fill='white',anchor='mm')
tag(RAYO,'Rayo',0,66); tag(PLANTA,'Planta, el gran árbol',0,68); tag(EXILE,'Los desterrados',-6,-150); tag(FAIR,'La feria',90,-62); tag(GALLOWS,'El Risco de la Horca',0,-62)
for p in LOST: ring(p,15,(120,220,230),'white',4); isle(p[0]*K+4,p[1]*K-50,1.5)
ring(EARTH,30,(120,220,230),'white',7); tag(EARTH,'La ciudad de la tierra',0,64)
X,Y=int(1040*K),int(1290*K); d.rectangle([X,Y,X+800,Y+424],fill=(252,246,228),outline=(92,70,48),width=5)
def row(k,t,f): y=Y+44+k*57; f(X+62,y); d.text((X+128,y-2),t,font=F(32),fill=INK,anchor='lm')
row(0,'Líneas fuertes',lambda x,y:(d.line([x-44,y,x+44,y],fill=(226,160,50),width=20),d.line([x-44,y,x+44,y],fill=(255,244,206),width=7))); row(1,'El camino de la isla, de una fuerte a otra',lambda x,y:(d.line([x-44,y,x+44,y],fill=(214,92,30),width=10),d.polygon([(x+24,y),(x-12,y-18),(x-12,y+18)],fill=(214,92,30)))); row(2,'Cruce de fuertes: se para y cambia',lambda x,y:d.ellipse([x-22,y-22,x+22,y+22],fill=(190,60,40),outline=(92,70,48),width=3)); row(3,'Medianas: las dos de la ciudad de la tierra',lambda x,y:d.line([x-44,y,x+44,y],fill=(40,160,180),width=10)); row(4,'Débiles, sin decidir',lambda x,y:[d.line([x-44+i*32,y,x-24+i*32,y],fill=(90,140,160),width=6) for i in range(3)]); row(5,'Islas salvajes: no se mueven',lambda x,y:isle(x,y-8,1.1)); d.text((X+18,Y+388),'Recuadro blanco: sitio para una zona',font=F(27),fill=(96,80,66),anchor='lm')
out=Image.new('RGB',(W+88,W+150),(252,246,228)); out.paste(im,(44,106)); e=ImageDraw.Draw(out); e.rectangle([44,106,44+W,106+W],outline=(66,48,38),width=6); e.text((44,20),'Las primeras líneas ley, y el camino de la isla del viento',font=F(56),fill=INK); out.save(sys.argv[1],quality=90); print(out.size)
