"""The ley lines over the continent, and the way the islands of wind go: python tools/planos/ley.py <out.jpg>   (needs docs/mundo-con-dibujos.jpg, by mundo.py)"""
import sys,math
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
W=2400; K=W/1600; F=lambda s:ImageFont.truetype('C:/Windows/Fonts/seguisb.ttf',s) if s<40 else ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',s); INK=(40,34,30)
def sm(p,n=24,shut=False):
    o=[]; q=[p[-1]]+list(p)+[p[0],p[1]] if shut else [p[0]]+list(p)+[p[-1]]
    for a,b,c,d in zip(q,q[1:],q[2:],q[3:]):
        for k in range(n): t=k/n; o.append(tuple(.5*(2*b[i]+(c[i]-a[i])*t+(2*a[i]-5*b[i]+4*c[i]-d[i])*t*t+(3*b[i]-a[i]-3*c[i]+d[i])*t**3) for i in(0,1)))
    return o+([p[0]] if shut else [p[-1]])
RAYO,PLANTA,EXILE,FAIR,GALLOWS,ICE,EARTH=(285,212),(1083,285),(1492,760),(1116,838),(535,1548),(128,640),(847,807)
RING=[RAYO,(640,150),PLANTA,(1330,470),EXILE,(1330,868),FAIR,(1092,1010),(1000,1262),(790,1470),GALLOWS,(270,1400),(140,1040),ICE]   # the thick one, which closes
SURE=[[(1290,60),PLANTA,(980,560),EARTH,(700,1080),(585,1240),GALLOWS,(510,1600)],[(560,40),(650,210),(764,402),EARTH,(905,975),(1000,1262),(1050,1420)],[(60,120),RAYO,(660,232),PLANTA,(1420,250),(1590,200)]]      # the two of the city of earth; the third of the great tree
MAYBE=[[ICE,(330,700),(509,765),(680,905),(960,900),FAIR],[(40,930),(268,905),(509,1000),(862,990),(1092,1010),(1375,962),(1590,930)],[(1330,1270),(1333,1190),(1375,962),(1310,866),(1262,700),(1250,540)],[(1592,830),EXILE,(1250,640),(980,560)],[(30,1500),(200,1462),GALLOWS,(760,1590)],[RAYO,(300,520),(268,905),(195,1068),(200,1462)]]
LOST=[(119,914),(1310,866),(1000,1262)]   # never over a town: their shadow would never leave it
LOST=[min(sm(RING,shut=True),key=lambda a:min(math.dist(a,b) for q in SURE+MAYBE for b in sm(q))+.3*math.dist(a,p)) for p in LOST]; STOP=[('Rayo',RAYO),('Planta',PLANTA),('Los desterrados',EXILE),('La feria, junto al desierto',FAIR),('El Risco de la Horca',GALLOWS)]
im=Image.open('docs/mundo-con-dibujos.jpg').resize((W,W),Image.LANCZOS); ImageDraw.Draw(im).rectangle([int(1028*K),int(1402*K),int(1480*K),int(1578*K)],fill=im.getpixel((int(1540*K),int(1500*K)))); im=Image.blend(im,Image.new('RGB',im.size,(18,22,48)),.58); gl=Image.new('RGB',im.size); g=ImageDraw.Draw(gl); d=ImageDraw.Draw(im); P=lambda q:[(x*K,y*K) for x,y in q]
for q in MAYBE:
    s=sm(q); run=0; g.line(P(s),fill=(16,40,52),width=22,joint='curve')
    for a,b in zip(s,s[1:]):
        run+=math.dist(a,b)
        if run%22<13: d.line(P([a,b]),fill=(112,176,196),width=5)
for q in SURE: s=sm(q); g.line(P(s),fill=(30,92,110),width=30,joint='curve'); d.line(P(s),fill=(150,240,248),width=9,joint='curve')
r=sm(RING,shut=True); g.line(P(r),fill=(130,104,40),width=70,joint='curve'); im=ImageChops.screen(im,gl.filter(ImageFilter.GaussianBlur(16))); d=ImageDraw.Draw(im); d.line(P(r),fill=(255,222,130),width=22,joint='curve'); d.line(P(r),fill=(255,250,226),width=8,joint='curve')
for i in range(30,len(r)-6,52):                                            # which way it goes
    a,b=r[i],r[i+2]; t=math.atan2(b[1]-a[1],b[0]-a[0]); x,y=a[0]*K,a[1]*K; d.polygon([(x+30*math.cos(t),y+30*math.sin(t)),(x+24*math.cos(t+2.3),y+24*math.sin(t+2.3)),(x+24*math.cos(t-2.3),y+24*math.sin(t-2.3))],fill=(190,112,30),outline=(255,250,226),width=3)
def ring(p,r_,c,o,w=6): x,y=p[0]*K,p[1]*K; d.ellipse([x-r_,y-r_,x+r_,y+r_],fill=c,outline=o,width=w)
def isle(x,y,s): d.polygon([(x-26*s,y),(x+26*s,y),(x+12*s,y+18*s),(x+2*s,y+30*s),(x-12*s,y+14*s)],fill=(140,116,104),outline='white',width=3); d.polygon([(x-28*s,y+2),(x-16*s,y-7*s),(x+18*s,y-7*s),(x+28*s,y+2)],fill=(150,196,116),outline='white',width=3)
def tag(p,t,dx,dy,c=(252,246,228),a='mm',s=32): x,y=p[0]*K+dx,p[1]*K+dy; b=d.textbbox((x,y),t,font=F(s),anchor=a); d.rectangle([b[0]-12,b[1]-8,b[2]+12,b[3]+10],fill=c,outline=(92,70,48),width=3); d.text((x,y),t,font=F(s),fill=INK,anchor=a)
for i,(t,p) in enumerate(STOP): ring(p,34,(190,60,40),'white',7); d.text((p[0]*K,p[1]*K-3),str(i+1),font=F(39),fill='white',anchor='mm')
tag(RAYO,'Rayo',0,66); tag(PLANTA,'Planta, el gran árbol',0,68); tag(EXILE,'Los desterrados',-170,-62); tag(FAIR,'La feria',112,42); tag(GALLOWS,'El Risco de la Horca',0,-62)
for p in LOST: ring(p,15,(120,220,230),'white',4); isle(p[0]*K+4,p[1]*K-50,1.5)
ring(EARTH,30,(120,220,230),'white',7); tag(EARTH,'La ciudad de la tierra',0,64)
X,Y=int(1040*K),int(1325*K); d.rectangle([X,Y,X+800,Y+372],fill=(252,246,228),outline=(92,70,48),width=5)
def row(k,t,f): y=Y+44+k*57; f(X+62,y); d.text((X+128,y-2),t,font=F(32),fill=INK,anchor='lm')
row(0,'La línea gorda: por aquí va la isla',lambda x,y:(d.line([x-44,y,x+44,y],fill=(226,160,50),width=20),d.line([x-44,y,x+44,y],fill=(255,244,206),width=7))); row(1,'Donde se para a recargar',lambda x,y:d.ellipse([x-22,y-22,x+22,y+22],fill=(190,60,40),outline=(92,70,48),width=3)); row(2,'Las que ya teníamos: Tierra y Planta',lambda x,y:d.line([x-44,y,x+44,y],fill=(40,160,180),width=10)); row(3,'Otras posibles, sin decidir',lambda x,y:[d.line([x-44+i*32,y,x-24+i*32,y],fill=(90,140,160),width=6) for i in range(3)]); row(4,'Islas perdidas: no se mueven',lambda x,y:isle(x,y-8,1.1)); d.text((X+18,Y+330),'Los recorridos son para verlos: se mueven fácil',font=F(27),fill=(96,80,66),anchor='lm')
out=Image.new('RGB',(W+88,W+150),(252,246,228)); out.paste(im,(44,106)); e=ImageDraw.Draw(out); e.rectangle([44,106,44+W,106+W],outline=(66,48,38),width=6); e.text((44,20),'Las primeras líneas ley, y el camino de la isla del viento',font=F(56),fill=INK); out.save(sys.argv[1],quality=90); print(out.size)
