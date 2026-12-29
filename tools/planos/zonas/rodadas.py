import math,random,sys
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
CLEAN=globals().get('CLEAN',False); FIN=globals().get('FIN',''); SC='tools/planos/zonas'
S=8; MW,MH=210,280; X0,Y0=40,90; W,H=X0+MW*S+900,Y0+MH*S+40; g=random.Random(11)
F=lambda z:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z)
mix=lambda a,b,t:tuple(int(a[i]+(b[i]-a[i])*t) for i in range(3))
def sm(p,n=14):
    o=[]; q=[p[0]]+p+[p[-1]]
    for i in range(1,len(q)-2):
        for k in range(n):
            t=k/n; o.append(tuple(.5*(2*q[i][j]+(q[i+1][j]-q[i-1][j])*t+(2*q[i-1][j]-5*q[i][j]+4*q[i+1][j]-q[i+2][j])*t*t+(3*q[i][j]-q[i-1][j]-3*q[i+1][j]+q[i+2][j])*t**3) for j in(0,1)))
    return o+[p[-1]]
MX_=MY_=0
P=lambda p:[((x+MX_)*S,(y+MY_)*S) for x,y in p]
SZ=(MW*S,MH*S); L=lambda:Image.new('L',SZ)
# ground: the quarry's grass, greener toward the wood, bare in the middle of the valley
m=Image.new('RGB',SZ); d=ImageDraw.Draw(m)
for y in range(SZ[1]): d.line([0,y,SZ[0],y],fill=mix((146,130,78),(110,146,76),min(1,max(0,(y/S-200)/50))))
for _ in range(420):
    x,y=g.uniform(0,MW),g.uniform(0,MH); r=g.uniform(4,12); t=min(1,max(0,(y-195)/50)); gy=max(0,min(1,(x-60)/50))
    c=mix(g.choice(((150,128,82),(134,140,72),(158,136,88),(128,138,70))),mix((138,130,112),(126,124,112),g.random()),gy*.75); c=mix(c,g.choice(((108,146,76),(122,148,84))),t if x<80 else 0); d.ellipse([(x-r)*S,(y-r)*S,(x+r)*S,(y+r)*S],fill=c)
m=m.filter(ImageFilter.GaussianBlur(22)); d=ImageDraw.Draw(m)
keep=L(); k=ImageDraw.Draw(keep)
def rough(p,seed,amp=1.1,step=4):
    r=random.Random(seed); q=[]
    for a,b in zip(p,p[1:]+p[:1]):
        n=max(1,int(math.dist(a,b)/step)); q+=[(a[0]+(b[0]-a[0])*i/n+r.uniform(-amp,amp)*(i>0),a[1]+(b[1]-a[1])*i/n+r.uniform(-amp,amp)*(i>0)) for i in range(n)]
    return q
FLOOR=[(-6,6),(12,8),(20,14),(20,7),(30,7),(30,20),(35,20),(35,13),(45,13),(45,29),(50,29),(50,22),(58,22),(58,62),(110,62),(110,58),(118,55),(124,48),(126,40),(174,40),(176,54),(186,72),(192,98),(188,126),(194,150),(198,172),(198,188),(198,242),(196,254),(176,263),(140,264),(110,258),(88,249),(73,253),(63,265),(56,290),(-6,290),(-6,249),(14,238),(27,220),(33,200),(26,184),(10,176),(-6,171)]
fl=L(); ImageDraw.Draw(fl).polygon(P(rough(FLOOR,3)),fill=255)
def ruts(p,w,base,groove,hole,seed,al=255,OF=(-.36,-.2,.2,.36),gw=1.7):
    q=sm(p); a=L(); da=ImageDraw.Draw(a)
    for x,y in q: da.ellipse([(x-w/2)*S,(y-w/2)*S,(x+w/2)*S,(y+w/2)*S],fill=al)
    m.paste(base,(0,0),a.filter(ImageFilter.GaussianBlur(10)))
    dd=ImageDraw.Draw(m); r=random.Random(seed)
    for o in OF:
        l=[]
        for i,(x,y) in enumerate(q):
            u=q[min(i+1,len(q)-1)]; v=q[max(i-1,0)]; n=math.dist(u,v) or 1; l.append((x-(u[1]-v[1])/n*o*w,y+(u[0]-v[0])/n*o*w))
        dd.line(P(l),fill=groove,width=int(gw*S),joint='curve'); dd.line(P([(x+.5,y+.5) for x,y in l]),fill=hole,width=int(.7*S),joint='curve')
        acc=0
        for a_,b_ in zip(l,l[1:]):
            acc+=math.dist(a_,b_)
            if acc>1.7: acc=0; dd.line(P([(a_[0]-.8,a_[1]-.5),(a_[0]+.8,a_[1]+.5)]),fill=mix(base,groove,.45),width=5)
    return q
WIDE=(-.45,-.37,-.29,.29,.37,.45)
ONE=[(204,206),(170,180),(130,166),(100,160)]; ruts(ONE,46,(134,130,92),(118,114,80),(124,120,84),6,120,WIDE,2.4)
ROUTE=[(212,215),(180,215),(148,209),(117,192),(96,160),(86,126),(84,96),(84,58)]
rt=ruts(ROUTE,48,*(((130,138,86),(114,122,72),(122,130,78)) if FIN=='lejos' else ((130,115,94),(96,82,68),(74,62,54))),7,255,WIDE,2.8)
YARD=[(106,70),(124,72),(134,84),(136,106),(132,130),(118,146),(104,152)]
ruts(YARD,15,*(((130,115,94),(96,82,68),(74,62,54)) if FIN=='medias' else ((130,138,86),(114,122,72),(122,130,78)) if FIN=='lejos' else ((134,130,98),(118,114,84),(124,122,86))),5,150); k.line(P(rt),fill=255,width=50*S); k.line(P(sm(YARD)),fill=255,width=8*S)
d=ImageDraw.Draw(m)
for i in(20,34,52,66):
    x,y=rt[i]; d.ellipse(P([(x+15,y-3),(x+18.4,y+3)]),fill=(84,122,136),outline=(66,82,84),width=4)
def way(p,w,c):
    q=sm(p,30)
    for x,y in q: d.ellipse([(x-w/2)*S,(y-w/2)*S,(x+w/2)*S,(y+w/2)*S],fill=c)
    k.line(P(q),fill=255,width=int((w+4)*S))
SAND=(152,122,84)
way([(-2,85.5),(16,84),(34,90),(46,100)],2,SAND); way([(40,96),(45,116),(47,146),(50,176),(50,200),(46,224),(36,248),(26,264),(20,284)],1.8,SAND)
way([(50,198),(72,222),(104,240),(140,250),(176,250),(186,246)],1.5,(146,120,88)); way([(47,152),(84,152),(118,140),(146,118)],1.2,(140,118,88)); way([(150,112),(160,104)],1.3,(146,130,92))
def free(x,y,r): k.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=255)
def box(x,y,w,h,a,c,o=(44,32,26),lw=3):
    x+=MX_; y+=MY_
    a=math.radians(a); q=[((x+p*math.cos(a)-r*math.sin(a))*S,(y+p*math.sin(a)+r*math.cos(a))*S) for p,r in((-w/2,-h/2),(w/2,-h/2),(w/2,h/2),(-w/2,h/2))]
    if c: d.polygon(q,fill=c)
    d.line(q+q[:2],fill=o,width=lw)
def cog(x,y,r,c=(112,104,98),teeth=12,hub=.45):
    for i in range(teeth):
        a=i*2*math.pi/teeth; box(x+math.cos(a)*r,y+math.sin(a)*r,r*.34,r*.3,math.degrees(a),c,(54,48,46),2)
    d.ellipse(P([(x-r+.3,y-r+.7),(x+r+.3,y+r+.7)]),fill=(60,52,44)); d.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=c,outline=(54,48,46),width=4)
    d.ellipse(P([(x-r*hub,y-r*hub),(x+r*hub,y+r*hub)]),fill=(134,122,96),outline=(54,48,46),width=3)
    for i in range(3): a=i*math.pi/3; d.line(P([(x-math.cos(a)*r*.9,y-math.sin(a)*r*.9),(x+math.cos(a)*r*.9,y+math.sin(a)*r*.9)]),fill=(74,66,62),width=6)
# the loading platform, with its crane
box(54,104,9,16,4,(158,152,138),(72,66,62),5); box(54,104,6.6,13,4,(172,166,150),(130,122,110),2); box(49,112.6,4,4,4,(150,140,120)); free(54,104,11)
d.line(P([(53,100),(64,97)]),fill=(110,72,44),width=9); box(53,100,2.6,2.6,0,(126,86,54))
for x,y in((52,107),(55.6,108)): box(x,y,2.4,1.8,6,(206,200,184))
# the farm that was flattened: all of it in the ground, a finger high
def _blk():
    pass
_o=d.im if 0 else None
MX_,MY_=8,-28
box(155,190,14,10,38,(150,138,108),(96,86,70),7); box(152,187,5,6,38,(140,128,100),(96,86,70),4); box(164,199,6,5,38,(150,138,108),(96,86,70),5); free(156,192,12)
for i in range(6): box(146+i*1.6,200+i*1.2,.8,.8,0,(118,92,66),(80,60,44),1)
d.ellipse(P([(157,190),(159.4,191.6)]),fill=(70,68,70))
MX_,MY_=0,0
# scrap
def _blk():
    pass
_o=d.im if 0 else None
MX_,MY_=32,-6
free(136,100,15); cog(140,96,6.4); cog(128,104,3.2,(128,112,96),9); cog(146,107,2.4,(104,98,96),8)
for x,y,w,h,a in((133,92,6,2.4,30),(148,100,7,1.6,70),(134,109,5,3,-20),(124,97,4,2,60),(141,110,6,1.4,10),(130,113,3,3,20),(152,92,4,3,40)): box(x,y,w,h,a,g.choice(((126,96,74),(110,104,100),(142,104,72))),(56,48,44),3)
MX_,MY_=0,0
# the scrap man's camp
def _blk():
    pass
_o=d.im if 0 else None
MX_,MY_=34,-34
free(116,152,9); d.ellipse(P([(110.4,147),(122,157)]),fill=(152,138,98)); box(113,149,5,3.4,-20,(168,152,120)); box(119.6,150.6,3.2,2.2,40,(132,92,58)); d.ellipse(P([(115.4,153),(117.4,154.8)]),fill=(236,130,44),outline=(70,60,54),width=5); cog(121,155.4,1.1,teeth=7)
MX_,MY_=0,0
# those who watch the tunnel
# the winches that moved the engine
for x_,y_ in((140,68),(140,142)): box(x_,y_,8,6,0,(104,86,70),(52,42,38),4); cog(x_,y_,2.6,(120,104,92),10); free(x_,y_,8)
box(188,181,5,4.4,-6,(118,96,84),(48,38,34),4); box(188,248,5,4.4,8,(104,116,124),(40,44,50),4); free(188,181,6); free(188,248,6)
# trees, bushes, stones
def tree(x,y,r,p):
    a,b=p; d.ellipse(P([(x-r+.7,y-r+.9),(x+r+.7,y+r+.9)]),fill=(74,78,46)); d.regular_polygon((x*S,y*S,r*S),11,rotation=g.uniform(0,30),fill=a,outline=b)
GR=((86,134,66),(52,88,44)),((66,114,60),(40,76,42)),((104,142,66),(66,96,44))
fp=fl.load(); kp=keep.load()
def ok(x,y,b=1.5): return all(0<=(x+i)*S<SZ[0] and 0<=(y+j)*S<SZ[1] and fp[int((x+i)*S),int((y+j)*S)] for i in(-b,b) for j in(-b,b)) and not kp[int(x*S),int(y*S)]
n=0
while n<300:
    x,y=g.uniform(1,MW-2),g.uniform(1,MH-2)
    dens=.95 if y>222 and x<82 else .22 if x<54 else .035
    if ((x-124)/16)**2+((y-108)/40)**2<1: dens=.3
    n+=.12
    if g.random()<dens and ok(x,y): tree(x,y,g.uniform(1.2,2.2),g.choice(GR)); n+=.5
for _ in range(170):
    x,y=g.uniform(1,MW-2),g.uniform(1,MH-2)
    if ok(x,y,1): r=g.uniform(.4,1.2); d.regular_polygon((x*S,y*S,r*S),6,rotation=g.uniform(0,60),fill=g.choice(((150,146,136),(130,124,116))),outline=(92,86,80))
# mountains: what is never climbed. Toward the stone road the slope takes that map's colour
rock=Image.new('RGB',SZ); rd=ImageDraw.Draw(rock)
for y in range(SZ[1]): rd.line([0,y,SZ[0],y],fill=mix((120,116,84),(96,92,90),min(1,max(0,(y/S-4)/36))))
r2=random.Random(4)
for _ in range(260):
    x,y=r2.uniform(0,MW),r2.uniform(0,MH); r=r2.uniform(3,9); c=rock.getpixel((int(x*S)%SZ[0],int(y*S)%SZ[1])); rd.regular_polygon((x*S,y*S,r*S),6,rotation=r2.uniform(0,60),fill=mix(c,r2.choice(((70,66,66),(118,112,106))),.22))
rock=rock.filter(ImageFilter.GaussianBlur(3)); inv=ImageChops.invert(fl)
m.paste((40,38,30),(0,0),ImageChops.multiply(ImageChops.offset(inv,8,18),fl).filter(ImageFilter.GaussianBlur(7)).point(lambda v:v*120//255))
face=ImageChops.multiply(ImageChops.offset(inv,0,13),fl); m.paste((84,76,68),(0,0),face); m.paste(rock,(0,0),inv)
m.paste((58,54,54),(0,0),ImageChops.multiply(inv,ImageChops.invert(inv.filter(ImageFilter.MinFilter(9))))); d=ImageDraw.Draw(m)
# the quarry's own low hills, carried on
for q,s in (([(-6,-6),(10,-6),(16,4),(12,14),(0,17),(-6,17)],1),([(-6,34),(6,36),(13,45),(12,57),(4,65),(-6,66)],2),([(-6,105),(7,108),(14,118),(10,130),(0,133),(-6,133)],3),([(-6,141),(6,143),(9,152),(2,160),(-6,160)],4)):
    l=L(); ImageDraw.Draw(l).polygon(P(rough(q,s,.6)),fill=255)
    m.paste((52,46,36),(0,0),ImageChops.offset(l,6,14).filter(ImageFilter.GaussianBlur(5)).point(lambda v:v*130//255)); m.paste((108,100,86),(0,0),ImageChops.offset(l,0,9)); m.paste((116,122,72),(0,0),l); m.paste((206,198,180),(0,0),ImageChops.subtract(l,l.filter(ImageFilter.MinFilter(9))))
    d=ImageDraw.Draw(m)
    for _ in range(9):
        x,y=g.uniform(0,10),g.uniform(min(b for a,b in q)+4,max(b for a,b in q)-3)
        if l.getpixel((int(x*S),int(max(0,y)*S))): tree(x,y,1.3,GR[0])
# tunnels
def tun(p,w=52):
    q=sm(p,20); a=L(); da=ImageDraw.Draw(a); b=L(); db=ImageDraw.Draw(b)
    for x,y in q: da.ellipse(P([(x-w/2-1.4,y-w/2-1.4),(x+w/2+1.4,y+w/2+1.4)]),fill=255); db.ellipse(P([(x-w/2,y-w/2),(x+w/2,y+w/2)]),fill=255)
    m.paste((66,60,58),(0,0),ImageChops.multiply(a,inv)); m.paste((38,34,36),(0,0),ImageChops.multiply(b,inv)); global d; d=ImageDraw.Draw(m)
    acc=0; on=True
    for a,b in zip(q,q[1:]):
        acc+=math.dist(a,b)
        if acc>5: acc=0; on=not on
        if on and inv.getpixel((min(SZ[0]-1,max(0,int(a[0]*S))),min(SZ[1]-1,max(0,int(a[1]*S))))): d.line(P([a,b]),fill=(196,40,40),width=10)
def door(x,y,a,w=54):
    box(x,y,w,5,a,(122,116,112),(48,42,42),6); t=math.radians(a)
    for i in range(-9,10): box(x+i*2.8*math.cos(t),y+i*2.8*math.sin(t),.6,4,a,(84,76,74),(64,58,56),2)
tun([(84,72),(86,40),(98,4),(112,-20)]); door(84,61.5,0)
tun([(188,215),(204,215),(222,216)]); door(198.5,215,90)
# the blind bore, as wide as she is
d.pieslice(P([(126,10),(174,70)]),180,360,fill=(44,38,38)); d.rectangle(P([(126,39.5),(174,44)]),fill=(44,38,38))
for i in range(120): x,y=g.uniform(127,173),g.uniform(26,47); r=g.uniform(1,3); d.regular_polygon((x*S,y*S,r*S),6,rotation=g.uniform(0,60),fill=g.choice(((128,122,114),(108,102,96),(140,134,126))),outline=(70,64,60))
m0=m.copy()
if not CLEAN:
    # where it stands when it stops
    import importlib.util; sp=importlib.util.spec_from_file_location('fort',SC+'/fort.py'); fo=importlib.util.module_from_spec(sp); sp.loader.exec_module(fo)
    q=fo.fort(S); q.putalpha(q.getchannel('A').point(lambda v:v*205//255)); m.paste(q,(int((84-27)*S),int(64*S)),q); d=ImageDraw.Draw(m)
    ou=[(62+22*(1-math.cos(t*math.pi/12)),80-15.5*math.sin(t*math.pi/12)) for t in range(13)]; ou=[(58,80)]+ou+[(110,80),(110,146),(58,146),(58,80)]
    for a,b in zip(ou,ou[1:]):
        n=max(1,int(math.dist(a,b)/2))
        for i in range(0,n,2): d.line(P([(a[0]+(b[0]-a[0])*i/n,a[1]+(b[1]-a[1])*i/n),(a[0]+(b[0]-a[0])*(i+1)/n,a[1]+(b[1]-a[1])*(i+1)/n)]),fill=(255,244,170),width=8)
    for x,y in((26,60),(22,150),(120,100),(178,130),(110,250),(150,72),(150,254)): d.ellipse(P([(x-1.3,y-1.3),(x+1.3,y+1.3)]),fill=(140,40,40),outline='white',width=3)
    im=Image.new('RGB',(W,H),(252,244,228)); im.paste(m,(X0,Y0)); d=ImageDraw.Draw(im); d.rectangle([X0,Y0,X0+SZ[0],Y0+SZ[1]],outline=(66,48,38),width=6)
    T=lambda x,y:(X0+x*S,Y0+y*S)
    d.text((X0,16),'Las rodadas, entre la cantera y las montañas de Tierra',font=F(50),fill=(44,34,30))
    def N(x,y,t): X,Y=T(x,y); d.ellipse([X-25,Y-25,X+25,Y+25],fill=(166,28,34),outline='white',width=4); d.text((X,Y-2),t,font=F(30),fill='white',anchor='mm')
    for q in((102,170,'1'),(84,152,'2'),(42,106,'3'),(40,24,'4'),(70,67,'5'),(190,224,'6'),(150,54,'7'),(174,110,'8'),(133,120,'9'),(154,154,'10'),(40,238,'11')): N(*q)
    def B(x,y,t,a='mm'): X,Y=T(x,y); b=d.textbbox((X,Y),t,font=F(27),anchor=a); d.rectangle([b[0]-10,b[1]-8,b[2]+10,b[3]+10],fill=(252,246,228),outline=(92,70,48),width=2); d.text((X,Y),t,font=F(27),fill=(44,34,30),anchor=a)
    B(2,79,'A la cantera','lm'); B(26,275,'Al último bosque','lm'); B(112,6,'Al camino de la piedra','lm'); B(208,206,'A Tierra y al este','rm'); B(2,210,'Las peñas','lm')
    X=X0+SZ[0]+70; Y=Y0+20
    for i,(a,b) in enumerate((('Las rodadas','Los surcos de la ciudad. Aquí nada\nqueda en pie'),('Donde se para','Un día de cada cuatro está aquí. Mide\n52 casillas de ancho y 80 de largo'),('El muelle de carga','Hoy vacío. Si la cantera vuelve a\ntrabajar, se usa'),('Los bocados','Como nadie le vende piedra, la\narranca ella del monte'),('El túnel nuevo','De hace 20 años. Puerta de hierro'),('El túnel viejo','De hace 60. Dos guardas, uno de cada\nmitad de la ciudad, que no se hablan'),('El agujero ciego','Aquí taladró primero, y se le vino\nencima'),('La chatarra','Lo que la ciudad va soltando'),('El apartadero viejo','Por aquí pasaban el motor de una punta\na la otra. Ya crece hierba, y acampa\nel chatarrero'),('La granja aplastada','Lo que pisó la primera noche'),('La vaguada','Bajada entre árboles al último bosque'))):
        d.ellipse([X-27,Y,X+27,Y+54],fill=(166,28,34),outline='white',width=3); d.text((X,Y+25),str(i+1),font=F(29),fill='white',anchor='mm'); d.text((X+48,Y-6),a,font=F(35),fill=(44,34,30)); d.multiline_text((X+48,Y+40),b,font=F(28),fill=(96,80,66),spacing=6); Y+=112+36*b.count('\n')
    Y+=14; d.ellipse([X-11,Y+12,X+11,Y+34],fill=(140,40,40),outline='white',width=3); d.text((X+48,Y),'Criaturas',font=F(30),fill=(44,34,30)); Y+=64
    for i in(0,22): d.line([X-24+i*1.1,Y+22,X-8+i*1.1,Y+22],fill=(214,180,60),width=8)
    d.text((X+48,Y),'La ciudad, cuando está parada',font=F(30),fill=(44,34,30))
    im.save('docs/zonas/rodadas-plano.png'); print(im.size)
