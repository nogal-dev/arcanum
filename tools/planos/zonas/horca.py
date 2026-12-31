import math,random
CLEAR=globals().get('CLEAR'); STAGE=globals().get('STAGE',0)
from PIL import Image,ImageDraw,ImageFont,ImageFilter
S=8; MW,MH=210,250; X0,Y0=40,80; W,H=X0+MW*S+780,Y0+MH*S+40
F=lambda z:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z)
T=lambda x,y:(X0+x*S,Y0+y*S); g=random.Random(5)
def sm(p,n=12):
    o=[]; q=[p[0]]+p+[p[-1]]
    for i in range(1,len(q)-2):
        for k in range(n):
            t=k/n; o.append(tuple(.5*(2*q[i][j]+(q[i+1][j]-q[i-1][j])*t+(2*q[i-1][j]-5*q[i][j]+4*q[i+1][j]-q[i+2][j])*t*t+(3*q[i][j]-q[i-1][j]-3*q[i+1][j]+q[i+2][j])*t**3) for j in(0,1)))
    return o+[p[-1]]
m=Image.new('RGB',(MW*S,MH*S),(116,98,66)); d=ImageDraw.Draw(m); P=lambda p:[(x*S,y*S) for x,y in p]
for _ in range(260):
    x,y=g.uniform(0,MW),g.uniform(0,MH); r=g.uniform(4,13); c=g.choice(((104,92,58),(126,104,70),(110,88,72),(98,94,62))); d.ellipse([(x-r)*S,(y-r)*S,(x+r)*S,(y+r)*S],fill=c)
m=m.filter(ImageFilter.GaussianBlur(22)); d=ImageDraw.Draw(m)
def way(p,w,c):
    for x,y in sm(p,40): d.ellipse([(x-w/2)*S,(y-w/2)*S,(x+w/2)*S,(y+w/2)*S],fill=c)
# reeds in the north west, as in the marsh
reeds=sm([(0,0),(28,0),(31,9),(24,17),(10,20),(0,24)]); d.polygon(P(reeds),fill=(140,130,62))
for _ in range(900):
    x,y=g.uniform(0,34),g.uniform(0,24)
    if m.getpixel((int(x*S),int(y*S)))==(140,130,62): d.line([x*S,y*S,x*S+g.uniform(-3,3),y*S-9],fill=g.choice(((168,154,78),(112,106,50))),width=2)
# sea and its cliff
coast=sm([(106,0),(114,10),(128,20),(134,34),(148,44),(160,52),(170,66),(186,78),(196,94),(210,104)])
d.polygon(P(coast+[(210,0)]),fill=(48,92,136)); d.line(P(coast),fill=(228,216,176),width=16); d.line(P(coast),fill=(80,66,52),width=6)
# Halla's hill, its back
hill=sm([(29,0),(35,8),(56,12),(76,13),(92,11),(106,1)]); d.polygon(P(hill+[(106,0),(29,0)]),fill=(108,132,72)); d.line(P(hill),fill=(76,66,56),width=16); d.line(P([(x,y-1) for x,y in hill]),fill=(214,214,160),width=4)
# mountain
mt=sm([(0,196),(10,200),(20,208),(34,214),(52,217),(70,224),(95,230),(130,230),(152,223),(166,214),(174,216),(180,228),(181,250)]); d.polygon(P(mt+[(0,250)]),fill=(84,80,76)); d.line(P(mt),fill=(52,48,46),width=9)
m3=sm([(0,140),(16,139),(34,141),(46,145),(47,151),(36,154),(18,152),(0,151)] if STAGE<3 else [(0,140),(14,139),(25,140),(29,144),(28,150),(23,154),(14,152),(0,151)]); d.polygon(P(m3),fill=(84,80,76)); d.line(P(m3),fill=(52,48,46),width=9)
m2=sm([(199,250),(198,236),(203,224),(210,218)]); d.polygon(P(m2+[(210,250)]),fill=(84,80,76)); d.line(P(m2),fill=(52,48,46),width=9)
# slope and crag
def terr(p,c,e):
    q=sm(p); d.polygon(P(q),fill=c); d.line(P(q),fill=(66,56,50),width=13); d.line(P([(x,y+.9) for x,y in q]),fill=e,width=3)
T1=[(50,216),(46,196),(48,174),(56,154),(76,140),(102,134),(130,136),(154,146),(168,164),(170,188),(166,213),(152,223),(130,230),(95,230),(70,224),(52,217)]
T2=[(70,223),(66,200),(74,178),(96,167),(122,166),(142,176),(150,196),(149,223)]
T3=[(86,227),(86,211),(97,201),(117,200),(131,209),(133,228)]
terr(T1,(134,112,76),(206,188,142)); terr(T2+[(130,230),(95,230)],(143,121,84),(210,192,146)); terr(T3,(150,128,90),(214,198,152))
way([(17,0),(20,12),(34,28),(60,42),(88,56)],3.4,(170,136,92))
way([(88,56),(60,64),(34,70),(0,78)],3,(156,130,92)); way([(88,56),(120,58),(146,62),(158,62)],3,(166,134,92))
way([(88,56),(92,80),(98,110),(104,134),(110,150),(105,167),(108,184),(107,200),(107,206)],3.4,(170,136,92))
way([(158,62),(167,84),(179,110),(188,140),(189,176),(189,200),(189,225),(189,250)],1.8,(150,126,88)); way([(189,176),(180,184),(169,187),(156,188)],1.8,(150,126,88))
way([(21,211),(20,198),(14,182),(6,172),(0,168)],5.6,(58,100,136)); way([(21,211),(20,198),(14,182),(6,172),(0,168)],4.4,(74,126,164)); d.ellipse([15.5*S,207*S,26.5*S,214*S],fill=(28,26,30))
way([(26,98),(40,118),(48,138),(51,152),(42,164),(32,176)],1.6,(150,126,88)); way([(60,64),(48,58),(42,50)],1.8,(170,140,98)); way([(92,80),(70,86),(62,88)],1.8,(160,132,92)); way([(120,58),(128,76),(134,84)],1.8,(160,132,92)); way([(34,70),(30,88),(26,98)],1.6,(150,126,88))
for x,y in((104,134),(105,167),(107,200),(168,187)): d.rectangle([(x-3)*S,(y-2)*S,(x+3)*S,(y+3)*S],fill=(176,146,104),outline=(90,74,58),width=2)
busy=[(88,56,11),(42,49,10),(149,60,13),(63,88,12),(108,211,13),(30,178,15),(50,151,6),(20,196,8),(136,86,8),(26,100,8),(17,8,7),(160,64,7),(112,112,8),(189,240,7),(189,220,4),(189,205,4),(189,190,4),(189,176,4),(188,160,4),(188,140,4),(184,125,4),(179,110,4),(173,97,4),(167,84,4)]+[(x,y,4) for x,y in((78,60),(66,63),(54,66),(42,69),(30,71),(18,74),(6,77))]
n=0
for _ in range(16000):
    x,y=g.uniform(1,209),g.uniform(1,248); 
    if any(math.hypot(x-a,y-b)<r for a,b,r in busy): continue
    c=m.getpixel((int(x*S),int(y*S)))
    if c[2]>c[0] or max(c)-min(c)<22 or (c[0]>c[2]+62 and c[0]>146) or c[1]>c[0]: continue
    if any(math.hypot(x-a,y-b)<r for a,b,r in [(t[0],t[1],2.6) for t in trees[-900:]] ) if (trees:=globals().setdefault('trees',[])) else False: continue
    ok=all((lambda q:not(q[2]>q[0]) and not(q[0]>146 and q[0]>q[2]+62))(m.getpixel((min(MW*S-1,max(0,int(x*S+ox))),min(MH*S-1,max(0,int(y*S+oy)))))) for ox,oy in((14,0),(-14,0),(0,14),(0,-14)))
    if not ok: continue
    if g.random()<(.45 if y<100 else .7): continue
    trees.append((x,y)); n+=1
    if n>1000: break
# what leads to the Punta Verde, to the east: the stag's flowers and the hunters' path
FLOW=sm([(190,137),(197,141),(204,146),(210,148)]); HUNT=sm([(189,194),(198,197),(210,198)])
way([(189,194),(198,197),(210,198)],1.5,(150,126,88))
for x,y in sorted(trees,key=lambda t:t[1]):
    r=g.uniform(9,16); X,Y=x*S,y*S; c=g.choice(((98,66,92),(122,74,50),(142,96,48),(84,62,76),(112,84,48))); ro=g.uniform(0,40)
    if CLEAR and CLEAR.getpixel((int(x),int(y))): continue
    if any(math.hypot(x-a,y-b)<2.6 for a,b in FLOW+HUNT): continue
    d.ellipse([X-r+5,Y-r+6,X+r+5,Y+r+6],fill=(62,52,42)); d.regular_polygon((X,Y,r),9,rotation=ro,fill=c,outline=tuple(v-30 for v in c))
gf=random.Random(3)
for x,y in FLOW:
    for _ in range(3): a,b=x+gf.gauss(0,.8),y+gf.gauss(0,.8); d.ellipse([a*S-3,b*S-3,a*S+3,b*S+3],fill=gf.choice(((226,110,130),(240,214,110),(240,240,244),(150,120,210),(236,150,80))))
def box(x,y,w,h,a,c,o=(44,32,26)):
    a=math.radians(a); q=[((x+p*math.cos(a)-r*math.sin(a))*S,(y+p*math.sin(a)+r*math.cos(a))*S) for p,r in((-w/2,-h/2),(w/2,-h/2),(w/2,h/2),(-w/2,h/2))]; d.polygon(q,fill=c,outline=o); d.line(q+[q[0]],fill=o,width=3)
# gallows
box(88,52,13,1.3,0,(74,48,32)); box(82,54,1.3,5,0,(74,48,32)); box(94,54,1.3,5,0,(74,48,32))
for x in(84,87,90,93): d.line([x*S,52*S,x*S,54.6*S],fill=(224,204,160),width=3)
# Averil's
d.ellipse([33*S,42*S,51*S,57*S],fill=(118,134,72)); box(41,46,7,5,-6,(128,62,48))
for _ in range(90):
    x,y=g.uniform(35,49),g.uniform(50.5,55.5)
    if ((x-42)/9)**2+((y-49.5)/7.5)**2<.9: d.ellipse([x*S-4,y*S-4,x*S+4,y*S+4],fill=g.choice(((226,110,130),(240,214,110),(236,236,240),(150,120,210))))
box(149,57,11,7,4,(104,78,60)); box(141,62,5,4,10,(118,92,66))       # inn
box(163,58,2,6,-55,(120,84,52)); box(166,55,3,7,35,(96,64,44))        # cove: quay and barge
# numbers
for i in range(9):
    for j in range(5):
        if g.random()<.78: box(54+i*2.4,81+j*3.1,.5,1.5,g.uniform(-14,14),(196,180,146),(70,58,46))
for i in range(3): box(56+i*3,97.5,2.4,1.2,0,(70,50,36))
# castle
box(108,211,20,11,0,(120,112,106)); box(108,211.6,15,7,0,(88,76,70)); box(108,205.4,5,1.6,0,(60,46,40))
if STAGE<3: box(115,208,5,4,18,(128,104,72)); d.line([96*S,216*S,101*S,213*S,99*S,209*S],fill=(60,50,46),width=5)
if STAGE<2:
    for x,y in((26,170),(37,170),(28,186),(39,184),(36,196)): d.polygon([(x*S,(y-2.6)*S),((x+3)*S,(y+2)*S),((x-3)*S,(y+2)*S)],fill=(214,204,176),outline=(70,56,44),width=2)
d.ellipse([131*S,81*S,142*S,92*S],fill=(112,72,44),outline=(60,40,28),width=4); d.ellipse([135*S,85*S,138*S,88*S],fill=(30,24,22))
box(26,100,6,5,0,(92,58,86)); d.ellipse([24.8*S,104*S,27.2*S,106.4*S],fill=(240,190,80),outline=(60,40,30),width=2)
for x,y in((78,60),(66,63),(54,66),(42,69),(30,71),(18,74),(6,77)): d.rectangle([x*S-6,(y-3)*S-6,x*S+6,(y-3)*S+6],fill=(150,146,140),outline=(40,34,32),width=3)
for _ in range(46):
    x,y=g.uniform(182,197),g.uniform(232,242); r=g.uniform(8,20); v=g.randint(112,150); d.regular_polygon((x*S,y*S,r),6,rotation=g.uniform(0,60),fill=(v,v-6,v-12),outline=(58,52,48))
for _ in range(0 if STAGE>2 else 60):
    x,y=g.uniform(48,55),g.uniform(147,155); a=g.uniform(0,3.1); d.line([x*S-13*math.cos(a),y*S-13*math.sin(a),x*S+13*math.cos(a),y*S+13*math.sin(a)],fill=g.choice(((58,74,40),(74,92,48),(48,58,36))),width=5)
def crow(x,y):
    X,Y=x*S,y*S; d.line([X-9,Y-5,X,Y,X+9,Y-5],fill=(20,18,22),width=4)
for a in range(7): crow(63+11*math.cos(a*.9),88+8*math.sin(a*.9))
for x,y in((80,45),(97,46),(90,42),(76,49)): crow(x,y)
for x,y in () if __import__('os').environ.get('CLEAN') else ((58,30),(118,80),(156,108),(30,56),(180,154),(120,34),(70,118)): d.ellipse([x*S-9,y*S-9,x*S+9,y*S+9],fill=(140,44,40),outline='white',width=3)
im=Image.new('RGB',(W,H),(252,244,228)); im.paste(m,(X0,Y0)); d=ImageDraw.Draw(im)
d.rectangle([X0-3,Y0-3,X0+MW*S+2,Y0+MH*S+2],outline=(70,52,40),width=5); d.text((X0,16),'El bosque de la horca',font=F(42),fill=(46,34,34))
def B(x,y,t,a='mm'):
    X,Y=T(x,y); k=d.textbbox((X,Y),t,font=F(24),anchor=a); d.rectangle([k[0]-8,k[1]-6,k[2]+8,k[3]+8],fill=(250,244,226),outline=(92,70,48),width=2); d.text((X,Y),t,font=F(24),fill=(50,38,28),anchor=a)
B(23,3,'A la marisma','lm'); B(2,83,'A la Estrella Hueca (cortado)','lm'); B(180,34,'El mar'); B(104,242,'Al otro lado, el castillo del Círculo'); B(189,246,'Al castillo'); B(208,157,'A la Punta Verde','rm'); B(2,162,'Al mar, río abajo','lm')
L=['El paso de los juncos','El cruce de la horca','La casa de Averil y su jardín','La posada','La cala, y la barcaza','El campo de los números','El tribunal, en ruinas','La hoya: aquí empieza tu pueblo','El roble del búho','La casa con guardián','El camino de los faroles','La espalda de la colina de Halla','Montaña que no se sube','El paso, cerrado por un derrumbe','La ladera: hasta aquí crecerá tu ciudad']
N=[(26,14),(101,51),(53,45),(157,53),(172,60),(80,84),(122,211),(33,177),(146,84),(33,96),(48,74),(72,6),(60,240),(176,237),(90,152)]
for i,(p,t) in enumerate(zip(N,L)):
    X,Y=T(*p); d.ellipse([X-22,Y-22,X+22,Y+22],fill=(166,30,34),outline='white',width=4); d.text((X,Y-2),str(i+1),font=F(24),fill='white',anchor='mm')
    X,Y=X0+MW*S+60,Y0+40+i*88; d.ellipse([X-24,Y-24,X+24,Y+24],fill=(166,30,34),outline='white',width=4); d.text((X,Y-2),str(i+1),font=F(26),fill='white',anchor='mm'); d.text((X+44,Y-2),t,font=F(32),fill=(46,34,34),anchor='lm')
Y=Y0+40+15*88; d.ellipse([X-10,Y-10,X+10,Y+10],fill=(140,44,40),outline='white',width=3); d.text((X+44,Y-2),'Criaturas',font=F(32),fill=(46,34,34),anchor='lm')

import os,sys
if len(sys.argv)>1 and os.environ.get('CLEAN'): m.save(sys.argv[1]); sys.exit()
if not globals().get('NOSAVE'): im.save('docs/zonas/horca-plano.png')
print(im.size,len(trees))
