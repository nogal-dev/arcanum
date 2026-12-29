import random,math
import numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
F=lambda z:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z)
S=11; X0,Y0=4,8; ZW,ZH=210,100; W,H=(ZW+8)*S,(ZH+12)*S+330; im=Image.new('RGB',(W,H),(250,244,226)); T=lambda x,y:((x+X0)*S,(y+Y0)*S)
rng=np.random.default_rng(21); w,h=ZW*S,ZH*S; yy,xx=np.mgrid[0:h,0:w]
n=np.asarray(Image.fromarray((rng.random((13,11))*255).astype('uint8')).resize((w,h),Image.BICUBIC)).astype(float)/255-.5
m=np.clip((yy/h+n*.4-.3)/.6,0,1)[...,None]; c=np.array((110,146,76.))*(1-m)+np.array((114,142,82.))*m+n[...,None]*12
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
road=[(46,0),(50,22),(40,47),(52,77),(46,100)]; east=[(196,0),(188,20),(170,37),(130,41),(92,41),(43,42)]
rim=(206,214,168); d=ImageDraw.Draw(im)
land([(0,-3),(213,-3),(213,24),(186,27),(150,30),(120,29),(92,31),(60,29),(36,31),(22,36),(7,51),(-3,65)],(118,150,78),rim,16,1)
low=[(60,103),(60,86),(68,73),(78,69),(120,71),(168,69),(196,60),(213,54),(213,103)]
land([(0,-3),(213,-3),(213,24),(186,27),(150,30),(120,29),(92,31),(60,29),(36,31),(22,36),(7,51),(-3,65)],(118,150,78),rim,16,1)
g=random.Random(7); l=Image.new('L',(W,H)); ImageDraw.Draw(l).polygon(sm(low,2),fill=255); l=ImageChops.multiply(l,clip)
im.paste((84,80,62),(0,0),ImageChops.multiply(ImageChops.offset(l,0,-9),clip)); im.paste((136,132,100),(0,0),l)
d=ImageDraw.Draw(im); way=lambda p,k,c:d.line(sm(p),fill=c,width=int(k*S),joint='curve')
def blob(x,y,a,b,c,o=None): X,Y=T(x,y); d.ellipse([X-a*S,Y-b*S,X+a*S,Y+b*S],fill=c,outline=o,width=4)
for _ in range(26): blob(g.uniform(60,190),g.uniform(76,97),g.uniform(2,6),g.uniform(1,2.4),(176,168,140))
way([(84,-1),(92,32),(80,67)],3.4,(150,134,100)); sea=(92,140,156)
way([(80,67),(84,101)],3.4,sea); way([(80,68),(84,59),(87,52)],2.6,sea); [blob(*q,(170,176,140)) for q in ((94,60,4,1.8),(76,58,4,1.6),(99,66,5,1.5),(90,53,3,1.2),(112,67,4,1.1))]; blob(212,70,17,15,sea); way([(200,78),(176,84),(160,92)],2.6,sea); way([(84,88),(104,90),(116,84)],1.8,sea); way([(203,60),(192,52)],1.8,sea)
way([(59,88),(66,72),(78,68.5)],2.4,(120,102,66)); way([(84,68.5),(120,70),(168,68),(196,59)],2.4,(120,102,66))
land([(134,10),(156,8),(166,16),(160,26),(142,28),(130,20)],(136,164,86),rim,18,4); d=ImageDraw.Draw(im)
sand=(150,116,80); ham=[(125,40),(124,54)]; fri=[(158,37),(180,42),(184,46)]; up=[(130,41),(122,30),(124,20),(134,18)]
for p in (east,ham,fri,up): way(p,1.6,sand)
way(road,3.8,sand)
def box(x,y,w_,h_,col,a=0,o=(52,40,30)):
    q=[(-w_/2,-h_/2),(w_/2,-h_/2),(w_/2,h_/2),(-w_/2,h_/2)]; a=math.radians(a); d.polygon([T(x+p*math.cos(a)-r*math.sin(a),y+p*math.sin(a)+r*math.cos(a)) for p,r in q],fill=col,outline=o)
for x,y,a in ((92,41,0),): box(x-1,y,7,3,(134,98,62),a)
blob(20,52,8,5,(86,140,150),(70,96,70)); X,Y=T(21,52); d.ellipse([X-13,Y-13,X+13,Y+13],fill=(140,60,46),outline='white',width=3)
H7=[(110,50,8),(118,57,-10),(127,60,4),(136,57,12),(142,50,-6),(134,48,3),(117,47,-5)]
keep=[q for r in (road,east,ham,fri,up,[(84,0),(92,32),(80,67),(84,100)]) for q in sm(r,2)]; pts=[(20,52,11),(126,53,27),(66,17,10),(187,50,9),(148,18,18)]
for x,y in [(g.uniform(3,207),g.uniform(3,97)) for _ in range(330)]:
    k=.75 if x<30 else .42 if y<30 else (.4 if x<56 else .25 if y<66 else .05)
    if g.random()>k or x>188 and y>48 or min(math.dist(T(x,y),q) for q in keep)<38 or any(math.dist((x,y),p[:2])<p[2] for p in pts): continue
    X,Y=T(x,y); r=g.uniform(12,20); d.ellipse([X-r+7,Y-r+9,X+r+7,Y+r+9],fill=(76,92,52)); d.regular_polygon((X,Y,r),11,rotation=g.uniform(0,30),fill=(96,140,74),outline=(58,92,48))
for x,y,a in H7:
    box(x,y,6,4.4,(134,86,58),a); d.line([T(x-2.6,y),T(x+2.6,y)],fill=(86,54,38),width=4); X,Y=T(x+1.6,y-1)
    for i in range(3): r=6+i*4; d.ellipse([X+i*8-r,Y-16-i*17-r,X+i*8+r,Y-16-i*17+r],fill=(226,226,220))
for x,y in ((104,58),(108,64),(120,65),(131,66),(144,60),(148,54),(103,47),(150,46)):
    X,Y=T(x,y); d.line([X,Y-16,X,Y+16],fill=(74,50,30),width=5); d.line([X-13,Y-6,X+13,Y-6],fill=(168,60,50),width=7); d.ellipse([X-6,Y-24,X+6,Y-12],fill=(220,190,110))
box(66,17,10,7,(128,150,82),4,(96,66,40)); box(66,17,3,1.5,(236,230,216),20); box(187,49,6,4.4,(110,96,84),-8)
for x,y in ((145,16),(154,18)): d.polygon([T(x,y-2.4),T(x+2.6,y+1.6),T(x-2.6,y+1.6)],fill=(150,90,66),outline=(60,40,30))
box(81,68.5,5,3,(92,92,90)); box(88,19,8,3,(104,74,50),72)
for x,y in ((75,90),(104,82),(132,88),(148,80)): X,Y=T(x,y); d.ellipse([X-13,Y-13,X+13,Y+13],fill=(140,60,46),outline='white',width=3)
im.paste((250,244,226),(0,0),ImageChops.invert(clip)); d=ImageDraw.Draw(im)
d.rectangle([*T(0,0),*T(ZW,ZH)],outline=(82,60,42),width=6)
def N(x,y,t): X,Y=T(x,y); d.ellipse([X-24,Y-24,X+24,Y+24],fill=(166,30,34),outline='white',width=4); d.text((X,Y-2),t,font=F(28),fill='white',anchor='mm')
for q in ((75,14,'1'),(126,53,'2'),(158,13,'3'),(178,52,'4'),(100,73,'5'),(75,63,'6'),(96,18,'7'),(10,46,'8'),(120,86,'9')): N(*q)
def B(x,y,t,a='mm'): X,Y=T(x,y); k=d.textbbox((X,Y),t,font=F(27),anchor=a); d.rectangle([k[0]-9,k[1]-7,k[2]+9,k[3]+9],fill=(250,244,226),outline=(92,70,48),width=2); d.text((X,Y),t,font=F(27),fill=(50,38,28),anchor=a)
B(32,4,'A Hollowmere'); B(32,96,'A la marisma'); B(192,4,'Al último bosque','rm'); B(203,72,'La ría')
d.text((44,16),'Los prados bajos, entre Hollowmere y la marisma',font=F(46),fill=(50,38,28))
L=['El cercado de los dos tratantes','Las siete casas de Osma, y sus espantapájaros','La loma, y los bandidos que miran desde ella','La casa de Frida, junto a la ría','El dique viejo, de tierra','La compuerta de los monjes','La barcaza varada en el arroyo seco','La charca, y la primera criatura de agua','Prado salado: primera manada (puntos rojos)']
for i,t in enumerate(L):
    x,y=80+(i%3)*790,T(0,ZH)[1]+80+(i//3)*95; d.ellipse([x-24,y-24,x+24,y+24],fill=(166,30,34),outline='white',width=3); d.text((x,y-2),str(i+1),font=F(28),fill='white',anchor='mm'); d.text((x+40,y),t,font=F(29),fill=(50,38,28),anchor='lm')
im.save('docs/zonas/prados-plano.png'); print(im.size)
