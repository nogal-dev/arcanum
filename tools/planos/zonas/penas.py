import random,math
import numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
F=lambda z:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z)
S=10; X0,Y0=4,9; W,H=1880,1200+560; im=Image.new('RGB',(W,H),(250,244,226)); T=lambda x,y:((x+X0)*S,(y+Y0)*S)
rng=np.random.default_rng(5); w,h=1800,1100; yy,xx=np.mgrid[0:h,0:w]
n=np.asarray(Image.fromarray((rng.random((9,13))*255).astype('uint8')).resize((w,h),Image.BICUBIC)).astype(float)/255-.5
m=np.clip((1-yy/h+n*.4-.25)/.6,0,1)[...,None]; c=np.array((112,146,76.))*(1-m)+np.array((156,142,92.))*m+n[...,None]*12
im.paste(Image.fromarray(c.astype('uint8')),tuple(int(v) for v in T(0,0)))
def sm(p,k=3):
    for _ in range(k):
        q=[p[0]]
        for a,b in zip(p,p[1:]): q+=[(a[0]*.75+b[0]*.25,a[1]*.75+b[1]*.25),(a[0]*.25+b[0]*.75,a[1]*.25+b[1]*.75)]
        p=q+[p[-1]]
    return [T(*a) for a in p]
def land(p,col,rim,drop=10,seed=1,limit=0):
    g=random.Random(seed); q=[]
    for a,b in zip(p,p[1:]+p[:1]):
        k=max(1,int(math.dist(a,b)/5)); q+=[(a[0]+(b[0]-a[0])*i/k+g.uniform(-.8,.8)*(i>0),a[1]+(b[1]-a[1])*i/k+g.uniform(-.8,.8)*(i>0)) for i in range(k)]
    l=Image.new('L',(W,H)); ImageDraw.Draw(l).polygon([T(*a) for a in q],fill=255)
    im.paste((40,44,28),(0,0),ImageChops.offset(l,10,drop+8).filter(ImageFilter.GaussianBlur(6)).point(lambda v:v*120//255)); face=ImageChops.lighter(l,ImageChops.offset(l,0,drop))
    im.paste((92,84,72),(0,0),face); im.paste(col,(0,0),l); im.paste(rim,(0,0),ImageChops.subtract(l,l.filter(ImageFilter.MinFilter(7))))
# the limits: high and dark. Then the ground that is one step up (north), and the ledges
land([(0,0),(20,0),(15,12),(22,26),(12,40),(16,58),(6,78),(0,84)],(96,92,90),(60,56,58),18,1); land([(180,0),(152,0),(158,16),(150,32),(166,46),(170,70),(180,78)],(96,92,90),(60,56,58),18,2)
land([(22,3),(44,5),(47,18),(38,27),(24,25),(17,14)],(132,146,88),(222,214,190),24,3)

d=ImageDraw.Draw(im); g=random.Random(3)
sand=(170,138,98); road=[(118,0),(114,16),(122,32),(110,48),(98,58),(100,74),(92,90),(92,110)]
sl=sm([(60,44),(80,50),(98,46),(112,52),(126,47)])
way=lambda p,k,c:d.line(sm(p),fill=c,width=int(k*S),joint='curve')
way([(110,48),(86,44),(66,34),(52,36)],1.6,sand); way([(66,34),(40,48),(24,66),(10,92),(0,100)],1.6,sand); way([(100,74),(130,78),(158,92),(180,104)],1.6,sand); way([(117,1),(123,4),(124,11),(116,18)],3.4,sand); way(road,4.4,sand)
for x,y,r in [(g.uniform(10,170),g.uniform(4,106),g.uniform(.7,1.9)) for _ in range(150)]:
    if min(math.dist(T(x,y),q) for q in sm(road,2))<48 or 20<x<50 and y<32 or 113<x<138 and 0<y<48: continue
    X,Y=T(x,y); r*=S*(1.5-y/110)
    if g.random()<.62-y/220: d.polygon([(X+math.cos(t)*r*g.uniform(.8,1.1),Y+math.sin(t)*r*.8) for t in (0,.9,1.8,2.8,3.7,4.6,5.5)],fill=(150,146,136),outline=(88,84,78))
    else: d.ellipse([X-13+7,Y-13+9,X+13+7,Y+13+9],fill=(84,104,56)); d.ellipse([X-13,Y-13,X+13,Y+13],fill=(72,112,60),outline=(48,80,44))
def box(x,y,w_,h_,col,a=0):
    q=[(-w_/2,-h_/2),(w_/2,-h_/2),(w_/2,h_/2),(-w_/2,h_/2)]; a=math.radians(a); d.polygon([T(x+p*math.cos(a)-r*math.sin(a),y+p*math.sin(a)+r*math.cos(a)) for p,r in q],fill=col,outline=(52,40,30))
for x,y,a in ((114,22,60),(117.5,31,82),(113,40,125)): box(x+5,y,7,4,(120,84,52),a); box(x+5,y,5,3,(196,192,180),a)
X,Y=T(98.6,60); d.ellipse([X-24,Y-20,X+24,Y+20],fill=(158,152,140),outline=(70,66,60),width=4)
for x,y in ((84,55),(81,60),(87,62)): d.polygon([T(x,y-2),T(x+2.4,y+1.6),T(x-2.4,y+1.6)],fill=(176,150,104),outline=(60,46,32))
box(33,12,6,4.4,(150,96,60),4); d.line([T(37.5,16),T(45,18)],fill=(240,236,220),width=3)
for i,k in enumerate(((188,70,60),(70,110,160),(232,220,190),(120,150,90))): box(39+i*1.7,17.4+i*.45,1,1.6,k)
box(123,8,4.6,6.4,(150,146,136),4); box(123,8,3,4.8,(112,96,74),4); box(129,8,3.6,3.6,(140,136,126),4); d.ellipse([*T(62,84),*T(76,92)],fill=(120,108,70)); d.ellipse([*T(66,86),*T(72,90)],fill=(92,78,52))
box(121,72,2.2,3.4,(170,166,154)); 
g=random.Random(9)
for x,y in ((60,20),(66,14),(138,20),(143,28)): X,Y=T(x,y); d.ellipse([X-13,Y-13,X+13,Y+13],fill=(140,60,46),outline='white',width=3)
d.polygon([T(*q) for q in ((117.5,41),(120,39),(124,40),(125,44),(121,46.5),(118,45))],fill=(150,146,136),outline=(70,66,60)); d.line([T(118,41.6),T(121,43)],fill=(30,26,24),width=9)
def N(x,y,t): X,Y=T(x,y); d.ellipse([X-23,Y-23,X+23,Y+23],fill=(166,30,34),outline='white',width=4); d.text((X,Y-2),t,font=F(27),fill='white',anchor='mm')
for q in ((104,63,'1'),(88,51,'2'),(129,31,'3'),(33,20,'4'),(134.5,8,'5'),(69,81,'6'),(121,67,'7'),(60,14,'8'),(8,30,'9')): N(*q)
def B(x,y,t,a='mm'): X,Y=T(x,y); k=d.textbbox((X,Y),t,font=F(27),anchor=a); d.rectangle([k[0]-9,k[1]-7,k[2]+9,k[3]+9],fill=(250,244,226),outline=(92,70,48),width=2); d.text((X,Y),t,font=F(27),fill=(50,38,28),anchor=a)
B(103,3,'A la cantera'); B(92,107,'A Hollowmere'); B(1.5,103,'A Las cuestas','lm'); B(178.5,107,'Al último bosque','rm')
d.rectangle([*T(0,0),*T(180,110)],outline=(82,60,42),width=6); d.rectangle([0,0,W,86],fill=(250,244,226)); d.text((40,18),'Las peñas, entre Hollowmere y la cantera',font=F(46),fill=(50,38,28))
d.rectangle([0,T(0,110)[1]+4,W,H],fill=(250,244,226))
L=['La piedra del camino','El campamento de los tres hermanos','Los tres carros abandonados','La repisa con ropa tendida (no hay camino)','La báscula de los carros, en ruinas',"El revolcadero de los jabalíes","La señal: «A la capital», tachado",'Criaturas de la cantera, sueltas (puntos rojos)','Montaña que no se sube nunca (oscura)']
for i,t in enumerate(L):
    x,y=64+(i//5)*940,T(0,114)[1]+40+(i%5)*76; d.ellipse([x-23,y-23,x+23,y+23],fill=(166,30,34),outline='white',width=3); d.text((x,y-2),str(i+1),font=F(27),fill='white',anchor='mm'); d.text((x+40,y),t,font=F(29),fill=(50,38,28),anchor='lm')
im=im.crop((0,0,W,T(0,114)[1]+40+5*76-10)); im.save('docs/zonas/penas-plano.png'); print(im.size)
