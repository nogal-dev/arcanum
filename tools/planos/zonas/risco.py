# The Risco de la Horca, behind the mountain of the hanging wood: python tools/planos/zonas/risco.py out.png  (CLEAN=1: no numbers or frame)
import math,random,os,sys
from PIL import Image,ImageDraw,ImageFont,ImageFilter
S=8; MW,MH=240,115; X0,Y0=40,80; g=random.Random(7); CLEAN=os.environ.get('CLEAN'); INK=(44,32,26)
F=lambda z:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z)
def sm(p,n=12):
    o=[]; q=[p[0]]+p+[p[-1]]
    for i in range(1,len(q)-2):
        for k in range(n):
            t=k/n; o.append(tuple(.5*(2*q[i][j]+(q[i+1][j]-q[i-1][j])*t+(2*q[i-1][j]-5*q[i][j]+4*q[i+1][j]-q[i+2][j])*t*t+(3*q[i][j]-q[i-1][j]-3*q[i+1][j]+q[i+2][j])*t**3) for j in(0,1)))
    return o+[p[-1]]
P=lambda p:[(x*S,y*S) for x,y in p]
m=Image.new('RGB',(MW*S,MH*S),(112,96,70)); d=ImageDraw.Draw(m)
for _ in range(200):
    x,y=g.uniform(0,MW),g.uniform(0,MH); r=g.uniform(4,13); c=g.choice(((104,92,66),(120,102,74),(106,90,78),(100,94,72))); d.ellipse([(x-r)*S,(y-r)*S,(x+r)*S,(y+r)*S],fill=c)
m=m.filter(ImageFilter.GaussianBlur(22)); d=ImageDraw.Draw(m)
def way(p,w,c):
    for x,y in sm(p,40): d.ellipse([(x-w/2)*S,(y-w/2)*S,(x+w/2)*S,(y+w/2)*S],fill=c)
# the sea, all along the south, with its cliff; the river's mouth and its beach in the corner; the cave's inlet
coast=sm([(0,98),(14,99),(26,97),(36,92),(56,90),(80,89),(104,88),(126,86),(148,84),(160,82),(166,78),(174,77),(178,80),(190,78),(210,75),(226,74),(240,71)])
d.polygon(P(coast+[(MW,MH),(0,MH)]),fill=(48,92,136)); d.line(P(coast),fill=(228,216,176),width=16); d.line(P(coast[50:]),fill=(66,56,48),width=11); d.line(P(coast[:50]),fill=(224,206,160),width=26)
way([(0,84),(5,90),(9,98),(12,106)],5.6,(58,100,136)); way([(0,84),(5,90),(9,98),(12,107)],4.4,(74,126,164)); d.ellipse([5*S,103*S,20*S,112*S],fill=(48,92,136))
# the mountain and its spur, as they leave the wood
for q,e in(([(0,30),(28,27),(58,22),(92,20),(130,18),(158,17),(174,11),(181,0)],[(0,0)]),([(199,0),(201,11),(209,21),(224,27),(240,30)],[(240,0)])): q=sm(q); d.polygon(P(q+e),fill=(84,80,76)); d.line(P(q),fill=(52,48,46),width=9)
def terr(p,c,e): q=sm(p+[p[0]]); d.polygon(P(q),fill=c); d.line(P(q),fill=(66,56,50),width=13); d.line(P([(x,y+.9) for x,y in q]),fill=e,width=3)
terr([(60,52),(66,36),(84,29),(108,28),(130,33),(141,46),(139,60),(124,71),(98,75),(74,70)],(128,112,86),(206,190,150)); terr([(76,51),(82,40),(98,36),(114,39),(122,49),(117,61),(100,66),(84,62)],(142,126,100),(212,198,160)); terr([(205,46),(212,39),(222,41),(227,49),(222,57),(210,56)],(128,112,86),(206,190,150))
R1,R2=(160,134,96),(146,124,92)
way([(189,0),(189,14),(183,28),(168,40),(152,47),(140,50),(124,50),(114,51)],2.4,R1); way([(183,28),(196,36),(206,46),(215,48)],1.6,R2)
way([(158,44),(156,56),(158,66),(163,72),(169,75)],1.5,R2); way([(100,58),(100,68),(99,76),(98,82)],1.4,R2); way([(80,54),(64,58),(50,62),(38,74),(28,86),(23,93)],1.6,R2); way([(98,40),(93,31),(90,23)],1.2,R2)
for x,y,v in((140,50,1),(120,50,1),(100,66,0),(99,74,0),(79,54,1),(62,58,1),(97,37,0),(94,30,0),(205,46,1)): w,h=(2.4,2) if v else (2,2.4); d.rectangle([(x-w)*S,(y-h)*S,(x+w)*S,(y+h)*S],fill=(176,150,112),outline=(90,74,58),width=2)
def box(x,y,w,h,a,c,o=INK,k=3):
    a=math.radians(a); q=[((x+p*math.cos(a)-r*math.sin(a))*S,(y+p*math.sin(a)+r*math.cos(a))*S) for p,r in((-w/2,-h/2),(w/2,-h/2),(w/2,h/2),(-w/2,h/2))]; d.polygon(q,fill=c,outline=o); d.line(q+[q[0]],fill=o,width=k)
# trees: many and coloured by the pass, fewer, bare and grey the nearer the castle
busy=[(100,51,27),(48,63,13),(156,60,10),(215,48,11),(169,76,9),(98,84,8),(22,92,9),(189,8,7),(62,38,5),(90,24,6)]
ROAD=sm([(189,0),(189,14),(183,28),(168,40),(152,47),(140,50)])+sm([(183,28),(196,36),(206,46)])+sm([(158,44),(156,56),(158,66),(163,72)])+sm([(64,58),(50,62),(38,74),(28,86)]); T=[]
def water(x,y): c=m.getpixel((int(x*S)%(MW*S),min(MH*S-1,int(y*S)))); return c[2]>c[0] or max(c)-min(c)<14
for _ in range(9000):
    x,y=g.uniform(1,239),g.uniform(1,97)
    if any(math.hypot(x-a,y-b)<r for a,b,r in busy) or any(math.hypot(x-a,y-b)<2.8 for a,b in ROAD) or any(water(x+a,y+b) for a,b in((0,0),(2.4,0),(-2.4,0),(0,2.8),(0,-2.4)) if 0<x+a<MW and 0<y+b<MH): continue
    if any(math.hypot(x-a,y-b)<2.7 for a,b in T): continue
    if g.random()>min(1,.12+max(abs(x-100)-34,0)/85): continue
    T.append((x,y))
for x,y in sorted(T,key=lambda t:t[1]):
    X,Y=x*S,y*S; bare=g.random()>(abs(x-100)-24)/80
    if bare:
        for a in(.3,1.3,2.4,3.6,4.6,5.6): a+=g.uniform(-.2,.2); r=g.uniform(9,15); d.line([X,Y,X+r*math.cos(a),Y+r*math.sin(a)],fill=(70,62,60),width=4)
        continue
    r=g.uniform(9,16); c=g.choice(((98,66,92),(122,74,50),(142,96,48),(84,62,76),(112,84,48))); d.ellipse([X-r+5,Y-r+6,X+r+5,Y+r+6],fill=(62,52,42)); d.regular_polygon((X,Y,r),9,rotation=g.uniform(0,40),fill=c,outline=tuple(v-30 for v in c))
# the castle: walls with gaps, a keep split open, the way down inside
W=(122,114,110)
for a in((84.5,43,2,9,0),(84.5,57,2,7,0),(92,38.6,13,2,0),(110,39,9,2,8),(91,62.6,10,2,0),(109,62.4,9,2,-6),(116,43.5,2,6,0),(116,58,2,6,0)): box(*a,W)
for x,y in((85,39),(115.5,39.5),(85,62),(115.5,62)): d.ellipse([(x-2.8)*S,(y-2.8)*S,(x+2.8)*S,(y+2.8)*S],fill=(134,126,122),outline=INK,width=3); d.ellipse([(x-1.5)*S,(y-1.5)*S,(x+1.5)*S,(y+1.5)*S],fill=(80,72,70))
box(98,49,14,11,0,(108,100,98)); box(98,49,10.6,7.6,0,(84,76,74)); [box(94.6+i*1.5,49,1.1,5,0,(60+i*-9,54-i*8,56-i*8),INK,1) for i in range(5)]
for _ in range(60): x,y=g.uniform(82,119),g.uniform(37,65); r=g.uniform(3,8); v=g.randint(104,140); d.regular_polygon((x*S,y*S,r),6,rotation=g.uniform(0,60),fill=(v,v-6,v-10),outline=(66,58,56))
# the watcher's broken tower, the servants' houses, the orchard
d.ellipse([94.6*S,80.6*S,101.4*S,87.4*S],fill=(134,126,122),outline=INK,width=3); d.ellipse([96.2*S,82.2*S,99.8*S,85.8*S],fill=(70,62,62)); d.pieslice([94*S,80*S,102*S,88*S],20,80,fill=(112,98,78))
for x,y,a in((150,57,8),(150,65,-4),(162,55,-6),(163,63.5,10),(152,73,4)): box(x,y,6.4,5,a,(112,104,98)); box(x,y,4.8,3.4,a,(92,82,68)); d.line([(x-2)*S,(y-1)*S,(x+1.6)*S,(y+1)*S],fill=(84,62,44),width=5)
box(48,63,21,16,-4,(116,124,76),(96,86,72),6)
for i in range(6):
    for j in range(4): x,y=48-8+i*3.3+j*.2,63-5.4+j*3.6-i*.2; X,Y=x*S,y*S; d.ellipse([X-10,Y-9,X+12,Y+13],fill=(78,76,48)); d.ellipse([X-11,Y-11,X+11,Y+11],fill=(112,142,66),outline=(64,84,40),width=2); [d.ellipse([X+a-3,Y+b-3,X+a+3,Y+b+3],fill=(206,64,48)) for a,b in((-4,-3),(4,1),(-1,6))]
# the warm crack, the Order's boat, the humming post, the cave, the door
d.line(P([(58,41),(60,39.4),(61.4,40),(63.4,37.2),(65.6,36.6)]),fill=(34,26,28),width=9); [d.ellipse([(62+k*1.4-1.3-k*.3)*S,(36-k*2.1-1.3-k*.3)*S,(62+k*1.4+1.3+k*.3)*S,(36-k*2.1+1.3+k*.3)*S],fill=(188-k*8,180-k*8,176-k*9)) for k in range(4)]
q=[(19,91.4),(25,90),(27.6,92.2),(25.4,94.4),(19.6,94.6)]; d.polygon(P(q),fill=(226,208,150)); d.line(P(q+[q[0]]),fill=(84,60,42),width=6); d.ellipse([21*S,91.2*S,23.8*S,94*S],fill=(238,178,60),outline=INK,width=2)
box(215,48,6.4,6.4,12,(122,104,84)); box(215,48,4.2,4.2,12,(72,60,54)); [d.arc([(215-r)*S,(48-r)*S,(215+r)*S,(48+r)*S],290,350,fill=(236,224,190),width=4) for r in(5,6.4,7.8)]
d.ellipse([163.5*S,72*S,176.5*S,82*S],fill=(30,28,36),outline=(62,54,52),width=8); d.ellipse([166*S,75*S,174*S,81.6*S],fill=(38,70,112)); [d.rectangle([(164.8+i*1.3)*S,72.8*S,(165.8+i*1.3)*S,73.8*S],fill=(160,154,146),outline=INK) for i in range(4)]
d.pieslice([87*S,18.6*S,93*S,24.6*S],180,360,fill=(24,20,24)); d.rectangle([87*S,21.6*S,93*S,23*S],fill=(24,20,24))
if not CLEAN:
    for x,y in((172,20),(196,60),(134,76),(24,62),(40,44),(226,36)): d.ellipse([x*S-9,y*S-9,x*S+9,y*S+9],fill=(140,44,40),outline='white',width=3)
    def dash(p,c,w):
        L=0
        for (x,y),(u,v) in zip(p,p[1:]):
            n=max(1,int(math.hypot(u-x,v-y)*4))
            for i in range(n):
                if (L//5)%2==0: d.line([(x+(u-x)*i/n)*S,(y+(v-y)*i/n)*S,(x+(u-x)*(i+1)/n)*S,(y+(v-y)*(i+1)/n)*S],fill=c,width=w)
                L+=1
    V=(236,170,255); cx,cy=100,51
    for h in(28,20,12): dash([(cx-h,cy-h),(cx+h,cy-h),(cx+h,cy+h),(cx-h,cy+h),(cx-h,cy-h)],V,5)
    dash(sm([(114,79),(126,82),(146,80),(162,77.4)]),(150,220,255),8)
m.save(sys.argv[1]) if CLEAN else None
if CLEAN: sys.exit()
im=Image.new('RGB',(X0+MW*S+900,Y0+1070),(252,244,228)); im.paste(m,(X0,Y0)); d=ImageDraw.Draw(im); d.rectangle([X0-3,Y0-3,X0+MW*S+2,Y0+MH*S+2],outline=(70,52,40),width=5); d.text((X0,14),'El Risco de la Horca, rehecho',font=F(44),fill=(46,34,34))
def B(x,y,t,a='mm',f=(250,244,226)): X,Y=X0+x*S,Y0+y*S; k=d.textbbox((X,Y),t,font=F(27),anchor=a); d.rectangle([k[0]-8,k[1]-6,k[2]+8,k[3]+8],fill=f,outline=(92,70,48),width=2); d.text((X,Y),t,font=F(27),fill=(50,38,28),anchor=a)
B(176,3,'Al bosque de la horca','rm'); B(60,10,'Montaña que no se sube'); B(120,105,'El mar'); B(238,66,'El cabo: bosque cerrado','rm'); B(3,78,'Río','lm')
L=[('El paso','el derrumbe queda a tu espalda'),('Las casas de los criados','vacías, y sin polvo'),('El castillo del juez','el Filo Arcano, en la puerta'),('La bajada a las catacumbas','la entrada andando'),('La torre rota','un vigía mira los barcos'),('El huerto','podado, y sin que viva nadie'),('La grieta caliente','sale humo, y huele a guiso'),('La barca con un sol','alguien de la Orden desembarcó'),('El puesto que zumba','el de ahora, en su peña'),('La cueva del charco','por aquí salen las barcas'),('La puerta del túnel','más adelante, desde tu pueblo')]
N=[(197,12),(143,63),(124,44),(98,56.5),(106,83),(35,57),(70,32),(33,95),(224,45),(181,72),(97.5,20)]
for i,(p,(t,s)) in enumerate(zip(N,L)):
    X,Y=X0+p[0]*S,Y0+p[1]*S; d.ellipse([X-24,Y-24,X+24,Y+24],fill=(166,30,34),outline='white',width=4); d.text((X,Y-2),str(i+1),font=F(27),fill='white',anchor='mm')
    X,Y=X0+MW*S+60,Y0+30+i*78; d.ellipse([X-25,Y-25,X+25,Y+25],fill=(166,30,34),outline='white',width=4); d.text((X,Y-2),str(i+1),font=F(28),fill='white',anchor='mm'); d.text((X+44,Y-17),t,font=F(33),fill=(46,34,34),anchor='lm'); d.text((X+44,Y+19),s,font=F(25),fill=(116,92,76),anchor='lm')
Y=Y0+30+11*78; d.ellipse([X-10,Y-10,X+10,Y+10],fill=(140,44,40),outline='white',width=3); d.text((X+44,Y),'Criaturas',font=F(30),fill=(46,34,34),anchor='lm')
d.rectangle([X-24,Y+40,X+24,Y+84],outline=(190,110,214),width=6); d.text((X+44,Y+60),'Debajo: los zigurats, a su tamaño',font=F(30),fill=(46,34,34),anchor='lm'); d.line([X-24,Y+118,X+24,Y+118],fill=(80,160,206),width=9); d.text((X+44,Y+116),'Debajo: el túnel inundado',font=F(30),fill=(46,34,34),anchor='lm')
im.save(sys.argv[1]); print(im.size,len(T))
