import random,math
import numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
F=lambda z:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z)
S=11; X0,Y0=4,8; ZW,ZH=130,138; W,H=2230,(ZH+12)*S; im=Image.new('RGB',(W,H),(250,244,226)); T=lambda x,y:((x+X0)*S,(y+Y0)*S)
rng=np.random.default_rng(12); w,h=ZW*S,ZH*S; yy,xx=np.mgrid[0:h,0:w]
n=np.asarray(Image.fromarray((rng.random((13,11))*255).astype('uint8')).resize((w,h),Image.BICUBIC)).astype(float)/255-.5
m=np.clip((xx/w+n*.4-.25)/.6,0,1)[...,None]; c=np.array((110,146,76.))*(1-m)+np.array((128,140,92.))*m+n[...,None]*12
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
road=[(0,70),(35,68),(70,80),(100,64),(130,70)]; nw=[(0,4),(14,20),(20,44),(34,68)]
grey,dark=(96,92,90),(60,56,58); grass,rim=(134,150,88),(222,214,190)
d=ImageDraw.Draw(im); d.line([T(*p) for p in ((86,16),(84,50),(88,90),(84,124))],fill=(166,158,104),width=11*S,joint='curve')
land([(56,0),(130,0),(130,34),(116,30),(100,18),(78,14)],grey,dark,20,1); land([(130,98),(114,102),(100,116),(76,122),(60,138),(130,138)],grey,dark,20,2)
land([(98,20),(114,31),(125,36),(126,47),(112,46),(100,38),(95,28)],(150,148,120),rim,22,3)
d=ImageDraw.Draw(im); g=random.Random(5); way=lambda p,k,c:d.line(sm(p),fill=c,width=int(k*S),joint='curve')
sand=(150,116,80); bod=[(85,71),(82,60),(80,52)]; cav=[(108,65),(112,58),(114,52)]; clr=[(35,68),(35,90),(31,112),(16,138)]; sen=[(20,0),(18,8),(16,16),(17,30)]; up=[(126,68),(123,56),(122,47),(119,41)]
for p in (nw,sen,bod,cav,clr,up): way(p,1.6,sand)
way(road,3.8,sand)
keep=[q for r in (road,nw,sen,bod,cav,clr,up) for q in sm(r,2)]; pts=[(23,93,9),(78,50,7),(114,50,6),(67,122,9),(48,36,5),(106,34,13),(112,40,13),(123,42,9)]
def brk(x,y): return abs(x-np.interp(y,[16,50,90,124],[86,84,88,84]))<7
for x,y in [(g.uniform(3,127),g.uniform(3,135)) for _ in range(760)]:
    if im.getpixel(tuple(int(v) for v in T(x,y)))==grey or brk(x,y) or min(math.dist(T(x,y),q) for q in keep)<40 or any(math.dist((x,y),p[:2])<p[2] for p in pts): continue
    X,Y=T(x,y); r=g.uniform(13,23); a,b=((86,134,66),(52,88,44)) if g.random()<.5 else ((66,114,60),(40,76,42))
    d.ellipse([X-r+8,Y-r+10,X+r+8,Y+r+10],fill=(70,84,46)); d.regular_polygon((X,Y,r),11,rotation=g.uniform(0,30),fill=a,outline=b)
    if x>92 and g.random()<.6: d.arc([X-r*.7,Y-r*.7,X+r*.7,Y+r*.7],-70,60,fill=(196,194,184),width=4)
def box(x,y,w_,h_,col,a=0):
    q=[(-w_/2,-h_/2),(w_/2,-h_/2),(w_/2,h_/2),(-w_/2,h_/2)]; a=math.radians(a); d.polygon([T(x+p*math.cos(a)-r*math.sin(a),y+p*math.sin(a)+r*math.cos(a)) for p,r in q],fill=col,outline=(52,40,30))
X,Y=T(23,93); d.ellipse([X-74,Y-62,X+74,Y+62],fill=(150,146,104)); d.ellipse([X-15,Y-13,X+15,Y+13],fill=(70,62,56),outline=(130,124,112),width=5); d.ellipse([X-5,Y-5,X+5,Y+5],fill=(240,130,40))
for a in range(0,360,45): p=math.radians(a); box(23+4.2*math.cos(p),93+3.6*math.sin(p),1.4,1,(110,78,48),a)
box(78,49,4.6,4.6,(140,96,60)); box(78,49,2.6,2.6,(176,128,84))
X,Y=T(114,50); d.ellipse([X-30,Y-22,X+30,Y+22],fill=(46,38,34),outline=(96,88,76),width=6)
for i in (-14,0,14): d.arc([X+i-9,Y-58,X+i+9,Y-30],0,220,fill=(238,238,232),width=5)
X,Y=T(70.5,127); d.ellipse([X-26,Y-20,X+26,Y+20],fill=(46,38,34),outline=(96,88,76),width=6)
for x,y in ((62,122),(70,117)): d.polygon([T(x,y-2),T(x+2.2,y+1.4),T(x-2.2,y+1.4)],fill=(150,90,66),outline=(60,40,30))
X,Y=T(48,36); d.ellipse([X-36,Y-34,X+36,Y+34],fill=(150,164,74),outline=(84,96,40),width=4); d.ellipse([X-6,Y-6,X+6,Y+6],fill=(60,70,34))
for x,y in ((106,33),(112,38),(121,41)): X,Y=T(x,y); d.ellipse([X-13,Y-13,X+13,Y+13],fill=(140,60,46),outline='white',width=3)
d.rectangle([*T(0,0),*T(ZW,ZH)],outline=(82,60,42),width=6)
def N(x,y,t): X,Y=T(x,y); d.ellipse([X-24,Y-24,X+24,Y+24],fill=(166,30,34),outline='white',width=4); d.text((X,Y-2),t,font=F(28),fill='white',anchor='mm')
for q in ((14,86,'1'),(89,40,'2'),(74,55,'3'),(107,54,'4'),(77,117,'5'),(54,36,'6'),(116,36,'7'),(116,12,'8')): N(*q)
def B(x,y,t,a='mm'): X,Y=T(x,y); k=d.textbbox((X,Y),t,font=F(27),anchor=a); d.rectangle([k[0]-9,k[1]-7,k[2]+9,k[3]+9],fill=(250,244,226),outline=(92,70,48),width=2); d.text((X,Y),t,font=F(27),fill=(50,38,28),anchor=a)
B(2,76,'A Hollowmere','lm'); B(128,76,'A la ceniza (granja de Wenna)','rm'); B(2,11,'A Las peñas','lm'); B(24,3,'A las rodadas','lm'); B(20,135,'A los prados bajos','lm')
d.text((44,16),'El último bosque, entre Hollowmere y la ceniza',font=F(46),fill=(50,38,28))
L=['El claro donde duermen los\nceniceros, y su hoguera','El cortafuegos: una franja\nsin árboles, de lado a lado','La torre de Bodil, que cuida\nel cortafuegos','La osera, que echa vapor','La cueva de los bandidos','El haya con una fuente grabada','La ladera pelada: primeras criaturas\nde fuego (puntos rojos)','Montaña que no se sube\nnunca (oscura)']
for i,t in enumerate(L):
    x,y=T(ZW,0)[0]+70,190+i*150; d.ellipse([x-24,y-24,x+24,y+24],fill=(166,30,34),outline='white',width=3); d.text((x,y-2),str(i+1),font=F(28),fill='white',anchor='mm'); d.multiline_text((x+44,y),t,font=F(33),fill=(50,38,28),anchor='lm',spacing=8)
im.save('docs/zonas/bosque-plano.png'); print(im.size)
