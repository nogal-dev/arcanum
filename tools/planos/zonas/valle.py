import random,math
import numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
F=lambda z:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z)
S=9; X0,Y0=4,8; ZW,ZH=182,190; W,H=(ZW+8)*S+800,(ZH+12)*S; im=Image.new('RGB',(W,H),(250,244,226)); T=lambda x,y:((x+X0)*S,(y+Y0)*S)
rng=np.random.default_rng(21); w,h=ZW*S,ZH*S; yy,xx=np.mgrid[0:h,0:w]
n=np.asarray(Image.fromarray((rng.random((13,11))*255).astype('uint8')).resize((w,h),Image.BICUBIC)).astype(float)/255-.5
m=np.clip((xx/w*.5+yy/h*.5+n*.3-.3)/.6,0,1)[...,None]; c=np.array((104,138,78.))*(1-m)+np.array((124,152,92.))*m+n[...,None]*12
im.paste(Image.fromarray(c.astype('uint8')),tuple(int(v) for v in T(0,0)))
def sm(p,k=3):
    for _ in range(k):
        q=[p[0]]
        for a,b in zip(p,p[1:]): q+=[(a[0]*.75+b[0]*.25,a[1]*.75+b[1]*.25),(a[0]*.25+b[0]*.75,a[1]*.25+b[1]*.75)]
        p=q+[p[-1]]
    return [T(*a) for a in p]
clip=Image.new('L',(W,H)); ImageDraw.Draw(clip).rectangle([*T(0,0),*T(ZW,ZH)],fill=255)
def land(p,col,rim,drop=10,seed=1):
    g=random.Random(seed); q=[]
    for a,b in zip(p,p[1:]+p[:1]):
        k=max(1,int(math.dist(a,b)/5)); q+=[(a[0]+(b[0]-a[0])*i/k+g.uniform(-.8,.8)*(i>0),a[1]+(b[1]-a[1])*i/k+g.uniform(-.8,.8)*(i>0)) for i in range(k)]
    l=Image.new('L',(W,H)); ImageDraw.Draw(l).polygon([T(*a) for a in q],fill=255); C=lambda z:ImageChops.multiply(z,clip)
    im.paste((40,44,28),(0,0),C(ImageChops.offset(l,10,drop+8).filter(ImageFilter.GaussianBlur(6)).point(lambda v:v*120//255)))
    im.paste((92,84,72),(0,0),C(ImageChops.lighter(l,ImageChops.offset(l,0,drop)))); im.paste(col,(0,0),C(l)); im.paste(rim,(0,0),C(ImageChops.subtract(l,l.filter(ImageFilter.MinFilter(7)))))
road=[(0,12.6),(32,22),(62,58),(102,84),(142,138),(182,159)]; river=[(0,44),(32,50),(62,87),(112,112),(142,172),(182,186)]
cst=[(124,0),(122,32),(108,86)]; rim=(214,220,172); grey,dark=(96,92,90),(60,56,58)
land([(182+3,118),(166,130),(150,150),(134,164),(126,193),(-3,193),(-3,-3),(185,-3)],(112,148,82),rim,14,1)
land([(185,60),(160,70),(134,84),(112,100),(98,118),(84,160),(80,193),(-3,193),(-3,-3),(185,-3)],(112,146,80),rim,14,2)
land([(74,-3),(68,30),(60,60),(48,78),(36,100),(30,125),(-3,140),(-3,-3)],(106,140,82),rim,18,3)
land([(150,22),(166,18),(174,30),(168,44),(152,44),(144,34)],(136,164,88),rim,16,4)
land([(-3,-3),(66,-3),(54,13),(30,7),(12,-1),(-3,2)],grey,dark,20,5)
land([(-3,104),(22,116),(52,134),(86,162),(112,193),(-3,193)],grey,dark,20,6)
l=Image.new('L',(W,H)); ImageDraw.Draw(l).ellipse([*T(160,104),*T(204,134)],fill=255); l=ImageChops.multiply(l.filter(ImageFilter.GaussianBlur(30)),clip); im.paste((114,148,84),(0,0),l)
d=ImageDraw.Draw(im); g=random.Random(9); way=lambda p,k,c:d.line(sm(p),fill=c,width=int(k*S),joint='curve')
_q=sm(river,4); _n=len(_q); _r=random.Random(21)
for _i,(_x,_y) in enumerate(_q):
    _e=min(1,min(_i,_n-1-_i)/(_n*.12)); _w=S*(4.4+4.2*_e); d.ellipse([_x-_w,_y-_w,_x+_w,_y+_w],fill=(166,156,128))
for _a,_b in zip(_q,_q[1:]):
    for _ in range(9):
        _t=_r.random(); _o=_r.choice((-1,1))*_r.uniform(5,8)*S; _L=math.dist(_a,_b) or 1; _x=_a[0]+(_b[0]-_a[0])*_t-(_b[1]-_a[1])/_L*_o; _y=_a[1]+(_b[1]-_a[1])*_t+(_b[0]-_a[0])/_L*_o
        if im.getpixel((int(max(0,min(W-1,_x))),int(max(0,min(H-1,_y)))))==(166,156,128): _k=_r.uniform(3,7); d.ellipse([_x-_k,_y-_k*.8,_x+_k,_y+_k*.8],fill=(142,136,124),outline=(104,98,88))
sea=(70,122,160); way(river,9,(58,100,136)); way(river,7.6,sea)
R=sm(river,4)
def foam(x,y,n=16,r=5):
    for _ in range(n):
        a,b=x+g.uniform(-r,r),y+g.uniform(-r,r); q=min(R,key=lambda q:math.dist(T(a,b),q))
        if math.dist(T(a,b),q)<30: X,Y=T(a,b); d.line([X-9,Y-5,X+9,Y+5],fill=(232,242,246),width=5)
foam(9,45,40,7); foam(51,74,60,6); foam(104,108,46,6); foam(135,158,46,7)
sand=(150,116,80); gan=[(110,80),(118,81)]; fer=[(127,115),(116,121)]; sth=[(114,122),(108,132),(107,148)]; bell=[(125,14),(140,20),(147,32),(156,32)]
for p in (cst,gan,fer,sth,bell): way(p,1.6,sand)
way(road,3.8,sand)
def box(x,y,w_,h_,col,a=0,o=(52,40,30)):
    q=[(-w_/2,-h_/2),(w_/2,-h_/2),(w_/2,h_/2),(-w_/2,h_/2)]; a=math.radians(a); d.polygon([T(x+p*math.cos(a)-r*math.sin(a),y+p*math.sin(a)+r*math.cos(a)) for p,r in q],fill=col,outline=o)
keep=[q for r in (road,cst,gan,fer,sth,bell) for q in sm(r,2)]; pts=[(120,82,11),(100,137,9),(110,152,11),(158,32,9),(44,24,7),(107,133,9),(70,111,11)]
for x,y in [(g.uniform(3,179),g.uniform(3,187)) for _ in range(620)]:
    px=im.getpixel(tuple(int(v) for v in T(x,y)))
    if px==grey or min(math.dist(T(x,y),q) for q in keep)<34 or min(math.dist(T(x,y),q) for q in R)<62 or any(math.dist((x,y),p[:2])<p[2] for p in pts) or g.random()>(.8 if x+y<150 else .4): continue
    X,Y=T(x,y); r=g.uniform(10,17); d.ellipse([X-r+6,Y-r+8,X+r+6,Y+r+8],fill=(70,90,50))
    a,b=((58,108,74),(36,72,50)) if x+y<170 else ((112,152,78),(70,102,50)); d.regular_polygon((X,Y,r),8 if x+y<170 else 12,rotation=g.uniform(0,30),fill=a,outline=b)
for i in range(26): box(g.uniform(95,103),g.uniform(102,109),7,1.1,(142,98,58),g.uniform(-10,60))
for x,y in ((114,87),(121,85),(128,81)): d.polygon([T(x,y-2.4),T(x+2.8,y+1.8),T(x-2.8,y+1.8)],fill=(196,176,120),outline=(60,40,30))
for i in range(5): box(119+i*1.4,76,6,1,(142,98,58),90)
d.line([T(128,114),T(115,122)],fill=(236,224,190),width=4); box(121,118,4.4,3,(150,108,66),-32)
for x,y,a in ((103,133,8),(100,143,-8),(112,141,4)): box(x,y,6,4.6,(134,86,58),a); d.line([T(x-2.6,y),T(x+2.6,y)],fill=(86,54,38),width=4)
bx,by=112,154; d.polygon([T(bx-8,by-2.6),T(bx+5,by-3),T(bx+10,by),T(bx+5,by+3),T(bx-8,by+2.6)],fill=(120,78,48),outline=(50,34,24)); d.polygon([T(bx-6.6,by-1.4),T(bx+4.4,by-1.7),T(bx+7,by),T(bx+4.4,by+1.7),T(bx-6.6,by+1.4)],fill=(178,132,86))
box(159,31,3.6,3.6,(120,86,58)); X,Y=T(159,31); d.ellipse([X-8,Y-8,X+8,Y+8],fill=(214,176,80),outline=(80,60,20))
X,Y=T(43,12.6); d.ellipse([X-20,Y-14,X+20,Y+14],fill=(26,22,24),outline=(96,88,76),width=5)
for x,y in ((41,20),(48,26)): d.polygon([T(x,y-2.4),T(x+2.8,y+1.8),T(x-2.8,y+1.8)],fill=(150,90,66),outline=(60,40,30))
def dots(l,c):
    for x,y in l: X,Y=T(x,y); d.ellipse([X-12,Y-12,X+12,Y+12],fill=c,outline='white',width=3)
for x,y in ((62,110),(66,106),(74,105),(78,111),(69,118)): box(x,y,2.6,1.1,(120,84,58),g.uniform(-30,30)); box(x+1.6,y-.8,1.1,.7,(96,64,44),-20)
dots(((14,30),(22,34),(12,60),(26,64)),(140,60,46)); dots(((158,146),(164,170),(150,158),(172,176)),(140,60,46))
X,Y=T(50,69); d.ellipse([X-13,Y-9,X+13,Y+9],fill=(36,30,30))
im.paste((250,244,226),(0,0),ImageChops.invert(clip)); d=ImageDraw.Draw(im); d.rectangle([*T(0,0),*T(ZW,ZH)],outline=(82,60,42),width=6)
def N(x,y,t): X,Y=T(x,y); d.ellipse([X-24,Y-24,X+24,Y+24],fill=(166,30,34),outline='white',width=4); d.text((X,Y-2),t,font=F(26),fill='white',anchor='mm')
for q in ((22,42.5,'1'),(33,15,'2'),(58,68,'3'),(94,97,'4'),(131,76,'5'),(130,120,'6'),(118,134,'7'),(100,155,'8'),(168,30,'9'),(160,160,'10'),(40,150,'12'),(70,112,'11')): N(*q)
def B(x,y,t,a='mm'): X,Y=T(x,y); k=d.textbbox((X,Y),t,font=F(25),anchor=a); d.rectangle([k[0]-9,k[1]-7,k[2]+9,k[3]+9],fill=(250,244,226),outline=(92,70,48),width=2); d.text((X,Y),t,font=F(25),fill=(50,38,28),anchor=a)
B(2,20,'A Rimewater','lm'); B(131,5,'A Las cuestas','lm'); B(180,152,'A la marisma','rm')
d.text((38,14),'El valle del río, entre Rimewater y la marisma',font=F(42),fill=(50,38,28))
L=['El primer rápido, y las criaturas\nde escarcha','Los bandidos, y la boca\nde las cuevas de la sierra','La cascada, y lo que hay detrás','Los cuarenta troncos atascados','El campamento de los gancheros','La barca de cuerda de Asta','Las tres casas del otro lado','El barco de Kettil, en mitad\ndel prado','La campana de la crecida,\ny el mirador','El remanso, y las criaturas\nde agua','Los caballos sin dueño','Montaña que no se sube nunca\n(oscura)']
for i,t in enumerate(L):
    x,y=T(ZW,0)[0]+70,150+i*132; d.ellipse([x-24,y-24,x+24,y+24],fill=(166,30,34),outline='white',width=3); d.text((x,y-2),str(i+1),font=F(26),fill='white',anchor='mm'); d.multiline_text((x+42,y),t,font=F(33),fill=(50,38,28),anchor='lm',spacing=8)
im.save('docs/zonas/valle-plano.png'); print(im.size)
