import random,math
import numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
F=lambda z:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z)
S=11; X0,Y0=4,8; ZW,ZH=130,148; W,H=2230,(ZH+12)*S; im=Image.new('RGB',(W,H),(250,244,226)); T=lambda x,y:((x+X0)*S,(y+Y0)*S)
rng=np.random.default_rng(8); w,h=ZW*S,ZH*S; yy,xx=np.mgrid[0:h,0:w]
n=np.asarray(Image.fromarray((rng.random((13,11))*255).astype('uint8')).resize((w,h),Image.BICUBIC)).astype(float)/255-.5
m=np.clip((1-xx/w+n*.4-.25)/.6,0,1)[...,None]; c=np.array((110,146,76.))*(1-m)+np.array((172,154,72.))*m+n[...,None]*12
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
road=[(0,68.5),(25,64),(50,82),(85,76),(110,68),(130,68.5)]; bed=[(0,60),(12,57),(24,46),(50,58),(85,54),(110,52),(130,55)]
north=[(130,9),(110,16),(98,34),(92,54),(88,76)]; south=[(100,73),(92,98),(80,122),(72,148)]
grey,dark=(96,92,90),(60,56,58)
land([(10,0),(120,0),(112,10),(80,14),(58,24),(30,22),(13,40),(5,48),(0,52),(0,0)],grey,dark,20,1); land([(0,84),(18,90),(34,106),(30,130),(14,148),(0,148)],grey,dark,20,2)
grass,rim=(146,152,82),(222,214,190)
land([(30,24),(58,26),(66,30),(58,40),(38,41),(28,34)],grass,rim,12,3); land([(34,108),(52,104),(60,116),(54,132),(38,136),(31,128)],(138,150,82),rim,26,4)
land([(104,92),(122,90),(126,104),(114,112),(102,106)],(120,152,82),rim,12,5)
d=ImageDraw.Draw(im); g=random.Random(3); way=lambda p,k,c:d.line(sm(p),fill=c,width=int(k*S),joint='curve')
way(bed,7,(122,104,74)); way(bed,5,(176,158,122))
for x,y in [(q[0]+g.uniform(-22,22),q[1]+g.uniform(-20,20)) for q in sm(bed,2) for _ in range(9)]:
    if x>T(0,0)[0]+8 and x<T(ZW,0)[0]-8: r=g.uniform(3,8); d.ellipse([x-r,y-r*.8,x+r,y+r*.8],fill=(150,146,136),outline=(104,98,88))
sand=(150,116,80); way(north,1.8,sand); way(south,1.8,sand); way([(95,41),(82,40),(70,37),(60,33),(51,32)],1.6,sand); way([(50,82),(56,96),(66,106)],1.4,sand); way(road,3.8,sand)
keep=[q for r in (road,bed,north,south,[(95,41),(82,40),(70,37),(60,33),(51,32)]) for q in sm(r,2)]; pts=[(68,110,14),(48,33,12),(46,120,13),(114,104,14),(92,54,8),(24,58,6),(74,94,6)]
for x,y in [(g.uniform(3,127),g.uniform(3,145)) for _ in range(420)]:
    if im.getpixel(tuple(int(v) for v in T(x,y)))==grey or min(math.dist(T(x,y),q) for q in keep)<44 or any(math.dist((x,y),p[:2])<p[2] for p in pts): continue
    X,Y=T(x,y); r=g.uniform(11,19); gold=g.random()<(1-x/ZW)*.75; a,b=((204,160,52),(140,104,34)) if gold else ((60,102,58),(38,70,42))
    d.ellipse([X-r+8,Y-r+10,X+r+8,Y+r+10],fill=(82,92,50)); d.regular_polygon((X,Y,r),9,fill=a,outline=b); d.ellipse([X-3,Y-3,X+3,Y+3],fill=b)
def box(x,y,w_,h_,col,a=0):
    q=[(-w_/2,-h_/2),(w_/2,-h_/2),(w_/2,h_/2),(-w_/2,h_/2)]; a=math.radians(a); d.polygon([T(x+p*math.cos(a)-r*math.sin(a),y+p*math.sin(a)+r*math.cos(a)) for p,r in q],fill=col,outline=(52,40,30))
box(92,54,5,11,(168,162,150),8); box(92,54,3.4,11,(196,190,176),8)
for x,y in ((99,52),(103,54),(85,56)): d.polygon([T(x,y-2),T(x+2.2,y+1.4),T(x-2.2,y+1.4)],fill=(150,90,66),outline=(60,40,30))
X,Y=T(67,109); d.ellipse([X-46,Y-40,X+46,Y+40],fill=(70,58,48),outline=(40,32,26),width=4); d.ellipse([X-12,Y-11,X+12,Y+11],fill=(210,110,50)); box(76,113,4.4,3.6,(120,84,52),12)
box(48,31,5.4,4,(150,96,60),-6)
post=[(34,30),(40,38),(50,39),(60,34),(56,28)]; d.line([T(*p) for p in post],fill=(236,226,196),width=4)
for p in post: X,Y=T(*p); d.ellipse([X-8,Y-8,X+8,Y+8],fill=(110,76,46),outline='black')
X,Y=T(46,120); d.ellipse([X-30,Y-26,X+30,Y+26],fill=(140,136,126),outline=(80,74,66),width=5); d.ellipse([X-15,Y-13,X+15,Y+13],fill=(100,96,90))
for i in range(4): box(61.5+i*.5,122+i*1.3,3.2,1,(170,164,150),14)
X,Y=T(114,113.4); d.ellipse([X-28,Y-20,X+28,Y+20],fill=(46,38,34),outline=(96,88,76),width=6)
box(24,53,3.4,2.6,(150,146,136),20)
for x,y in ((14,76),(20,80),(9,80)): X,Y=T(x,y); d.ellipse([X-13,Y-13,X+13,Y+13],fill=(140,60,46),outline='white',width=3)
d.rectangle([*T(0,0),*T(ZW,ZH)],outline=(82,60,42),width=6)
box(118,97,4,1.4,(120,84,52),-14); box(113,95,2,1.5,(96,66,40),8)
def N(x,y,t): X,Y=T(x,y); d.ellipse([X-24,Y-24,X+24,Y+24],fill=(166,30,34),outline='white',width=4); d.text((X,Y-2),t,font=F(28),fill='white',anchor='mm')
for q in ((99,46,'1'),(44,35.5,'2'),(67,117,'3'),(120,114,'4'),(52,111,'5'),(24,47.5,'6'),(25,76,'7'),(75,7,'8')): N(*q)
def B(x,y,t,a='mm'): X,Y=T(x,y); k=d.textbbox((X,Y),t,font=F(27),anchor=a); d.rectangle([k[0]-9,k[1]-7,k[2]+9,k[3]+9],fill=(250,244,226),outline=(92,70,48),width=2); d.text((X,Y),t,font=F(27),fill=(50,38,28),anchor=a)
B(2,61,'Al Risco','lm'); B(128,75,'A Hollowmere','rm'); B(128,4,'A Las peñas','rm'); B(75,145,'Al valle del río','lm')
d.text((44,16),'Las cuestas, entre Hollowmere y el Risco',font=F(46),fill=(50,38,28))
L=['El puente de piedra, sobre el\narroyo seco. Debajo, bandidos','El vendedor de nudos: su cabaña\ny los cinco postes de la cuerda','La carbonera de Sten','La cueva de los lobos. Arriba,\nun puesto de caza abandonado','La torre de vigía, con la escalera\ncaída (más adelante)','La poza seca y su compuerta','Primeras criaturas de viento\n(puntos rojos)','Montaña que no se sube\nnunca (oscura)']
for i,t in enumerate(L):
    x,y=T(ZW,0)[0]+70,190+i*150; d.ellipse([x-24,y-24,x+24,y+24],fill=(166,30,34),outline='white',width=3); d.text((x,y-2),str(i+1),font=F(28),fill='white',anchor='mm'); d.multiline_text((x+44,y),t,font=F(33),fill=(50,38,28),anchor='lm',spacing=8)
im.save('docs/zonas/cuestas-plano.png'); print(im.size)
