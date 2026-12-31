# The city of earth, the valley above: python tools/planos/zonas/tierra.py out.jpg (CLEAN=1: no numbers, labels or frame)
import math,random,sys,os,importlib.util
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
CLEAN=bool(os.environ.get('CLEAN')); S=8; MW,MH=210,260; X0,Y0=40,90; g=random.Random(3); SZ=(MW*S,MH*S)
F=lambda z:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z)
mix=lambda a,b,t:tuple(int(a[i]+(b[i]-a[i])*t) for i in range(3)); P=lambda p:[(x*S,y*S) for x,y in p]; L=lambda:Image.new('L',SZ)
def sm(p,n=16):
    o=[]; q=[p[0]]+p+[p[-1]]
    for i in range(1,len(q)-2):
        for k in range(n): t=k/n; o.append(tuple(.5*(2*q[i][j]+(q[i+1][j]-q[i-1][j])*t+(2*q[i-1][j]-5*q[i][j]+4*q[i+1][j]-q[i+2][j])*t*t+(3*q[i][j]-q[i-1][j]-3*q[i+1][j]+q[i+2][j])*t**3) for j in(0,1)))
    return o+[p[-1]]
def rough(p,seed,amp=1.1,step=4):
    r=random.Random(seed); q=[]
    for a,b in zip(p,p[1:]+p[:1]): n=max(1,int(math.dist(a,b)/step)); q+=[(a[0]+(b[0]-a[0])*i/n+r.uniform(-amp,amp)*(i>0),a[1]+(b[1]-a[1])*i/n+r.uniform(-amp,amp)*(i>0)) for i in range(n)]
    return q
BX,BY=105,122                                  # the Mouth
m=Image.new('RGB',SZ); d=ImageDraw.Draw(m)
for y in range(SZ[1]): d.line([0,y,SZ[0],y],fill=mix((138,146,88),(128,118,82),min(1,max(0,y/S/70))))
for _ in range(480):
    x,y,r=g.uniform(0,MW),g.uniform(0,MH),g.uniform(4,11); d.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=mix(g.choice(((112,140,76),(134,142,80),(142,128,88))),g.choice(((134,118,88),(126,116,96),(116,128,78))),min(1,y/80)))
m=m.filter(ImageFilter.GaussianBlur(20)); d=ImageDraw.Draw(m)
VAL=[(98,-6),(97,8),(90,20),(91,31),(99,39),(100,48),(82,55),(62,60),(44,72),(34,90),(31,112),(33,134),(41,152),(54,166),(74,176),(96,181),(116,181),(138,178),(158,170),(172,156),(180,138),(182,116),(178,94),(166,75),(148,62),(128,55),(110,48),(110,37),(104,29),(104,20),(111,8),(112,-6)]
fl=L(); ImageDraw.Draw(fl).polygon(P(rough(VAL,2)),fill=255); keep=L(); k=ImageDraw.Draw(keep)
def free(x,y,r): k.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=255)
def way(p,w,c,lay=None):
    q=sm(p,30); e=lay or d
    for x,y in q: e.ellipse(P([(x-w/2,y-w/2),(x+w/2,y+w/2)]),fill=c)
    k.line(P(q),fill=255,width=int((w+3)*S)); return q
# the town's ground: dirt, then flags round the Mouth
a=L(); ImageDraw.Draw(a).ellipse(P([(BX-58,BY-52),(BX+58,BY+52)]),fill=190); m.paste((140,118,92),(0,0),a.filter(ImageFilter.GaussianBlur(50))); d=ImageDraw.Draw(m)
ROAD=[(105,-4),(104,10),(97,22),(98,32),(105,42),(107,54),(106,72),(BX,96)]; STONE=(166,158,144)
way(ROAD,4,(150,130,100)); 
for t in(-150,-90,-28,28,90,150): a=math.radians(t); way([(BX+26*math.cos(a),BY+24*math.sin(a)),(BX+42*math.cos(a),BY+38*math.sin(a)),(BX+56*math.cos(a),BY+48*math.sin(a))],2.6,STONE)
way([(BX+40*math.cos(i*.2094),BY+36*math.sin(i*.2094)) for i in range(31)],3,STONE); way([(105,170),(105,186)],4,STONE); way([(152,142),(164,134),(168,112),(170,98)],1.6,(150,130,100)); way([(56,146),(48,154)],1.6,(150,130,100))
d.ellipse(P([(BX-29,BY-26.5),(BX+29,BY+26.5)]),fill=(172,164,150),outline=(120,112,102),width=5)
for i in range(3):
    for j in range(40+i*8): t=j*math.tau/(40+i*8); r0,r1=19+i*3.3,22.3+i*3.3; d.line(P([(BX+r0*math.cos(t),BY+r0*.92*math.sin(t)),(BX+r1*math.cos(t),BY+r1*.92*math.sin(t))]),fill=(140,132,120),width=2)
    d.ellipse(P([(BX-19-i*3.3,BY-(19+i*3.3)*.92),(BX+19+i*3.3,BY+(19+i*3.3)*.92)]),outline=(140,132,120),width=2)
free(BX,BY,31)
# snow in the shade of the south wall, and the water that comes from it
a=L(); e=ImageDraw.Draw(a); e.polygon(P(rough([(37,138),(46,142),(55,150),(68,160),(80,170),(92,176),(92,188),(30,188),(30,138)],7,1.6)),fill=255); m.paste((228,236,242),(0,0),a.filter(ImageFilter.GaussianBlur(5))); m.paste((196,212,224),(0,0),ImageChops.multiply(ImageChops.offset(a,14,-12),a).filter(ImageFilter.GaussianBlur(14)).point(lambda v:v//4)); k.bitmap((0,0),a,fill=255); d=ImageDraw.Draw(m)
RIV=sm([(60,152),(70,146),(76,136),(84,128),(91,124)]); 
for w,c in((3.2,(94,98,88)),(2.2,(108,168,186)),(.7,(196,226,232))): d.line(P(RIV),fill=c,width=int(w*S),joint='curve')
k.line(P(RIV),fill=255,width=5*S)
# the Mouth: a ramp that winds down, and the light that comes up
R=[17-i*.031 for i in range(420)]
for i in range(18): r=17-i*.78; d.ellipse(P([(BX-r,BY-r*.92),(BX+r,BY+r*.92)]),fill=mix((104,86,70),(255,206,96),(i/17)**1.5))
for i in range(0,419): t=-1.57+i*.045; r=17-i*.0262; q=r-2.1; d.polygon(P([(BX+r*math.cos(t),BY+r*.92*math.sin(t)),(BX+r*math.cos(t+.05),BY+r*.92*math.sin(t+.05)),(BX+q*math.cos(t+.05),BY+q*.92*math.sin(t+.05)),(BX+q*math.cos(t),BY+q*.92*math.sin(t))]),fill=mix((150,136,118),(232,176,96),i/419)); d.line(P([(BX+q*math.cos(t),BY+q*.92*math.sin(t)),(BX+q*math.cos(t+.05),BY+q*.92*math.sin(t+.05))]),fill=(74,56,44),width=5)
d.ellipse(P([(BX-17,BY-15.6),(BX+17,BY+15.6)]),outline=(92,84,78),width=7); d.line(P([(91,124),(96,122)]),fill=(196,226,232),width=12)
def box(x,y,w,h,a,c,o=(44,32,26),lw=3):
    a=math.radians(a); q=[((x+p*math.cos(a)-r*math.sin(a))*S,(y+p*math.sin(a)+r*math.cos(a))*S) for p,r in((-w/2,-h/2),(w/2,-h/2),(w/2,h/2),(-w/2,h/2))]
    if c: d.polygon(q,fill=c)
    if lw: d.line(q+q[:2],fill=o,width=lw)
def house(x,y,w,h,a,c):
    b=math.radians(a); box(x+.7,y+1.1,w,h,a,(66,56,44),lw=0); box(x,y,w,h,a,c,lw=4); box(x-h/4*math.sin(b)*-1,y-h/4*math.cos(b),w,h/2,a,mix(c,(255,240,214),.16),lw=0); t=(math.cos(b),math.sin(b)); d.line(P([(x-w/2*t[0],y-w/2*t[1]),(x+w/2*t[0],y+w/2*t[1])]),fill=mix(c,(40,28,22),.5),width=4); box(x,y,w,h,a,None,lw=4); u=(x-w*.28*t[0],y-w*.28*t[1]); box(u[0],u[1],1,1,a,(92,86,82),lw=2); free(x,y,max(w,h)*.8)
k.rectangle(P([(111,68),(134,86)]),fill=255); k.rectangle(P([(57,66),(91,80)]),fill=255)
COP=((178,104,58),(160,92,54),(190,122,70)); SLA=((112,114,120),(98,102,110)); TUR=((116,138,78),(104,128,72))
way_ok=lambda x,y:keep.getpixel((int(x*S),int(y*S)))==0
for n,r,ry in((22,34.5,31.5),(28,46.5,42.5)):
    for i in range(n):
        t=i*math.tau/n+.1; x,y=BX+r*math.cos(t),BY+ry*math.sin(t); A=math.degrees(math.atan2(ry*math.sin(t),r*math.cos(t)))+90
        if any(not way_ok(x+u*math.cos(math.radians(A)),y+u*math.sin(math.radians(A))) for u in(-2.6,0,2.6)): continue
        house(x,y,g.uniform(5.4,6.8),g.uniform(4.4,5.4),A,g.choice(COP+COP+SLA+TUR))
# the market round the Mouth
for i in range(20):
    t=(i+.5)*math.tau/20; x,y=BX+25*math.cos(t),BY+23*math.sin(t)
    if abs(t-4.71)<.3 or abs(t-3.0)<.28 or abs(t-1.57)<.16: continue
    A=math.degrees(t)+90; c=((190,62,50),(214,164,68),(66,122,126),(236,226,206))[i%4]; box(x+.4,y+.7,3.6,2.6,A,(110,102,92),lw=0); box(x,y,3.6,2.6,A,c); b=math.radians(A)
    for u in(-.9,.9): d.line(P([(x+u*math.cos(b)+1.3*math.sin(b),y+u*math.sin(b)-1.3*math.cos(b)),(x+u*math.cos(b)-1.3*math.sin(b),y+u*math.sin(b)+1.3*math.cos(b))]),fill=(244,236,218),width=6)
# the house of the word, over the start of the ramp; the inn; the hall over the way to the tunnel
box(BX+.8,101.4,15,9,0,(96,88,78),lw=0); box(BX,100,15,9,0,(126,124,126),lw=6); box(BX,98,15,4.6,0,(142,140,142),lw=0); box(BX,100,15,9,0,None,lw=6); box(BX,104,4.6,2.6,0,(58,44,36),lw=4); box(BX,96,4.6,2,0,(58,44,36),lw=4)
house(121,74,13,8,0,(160,92,54)); house(127.5,80,6,8,0,(160,92,54)); box(115,81,7,4,0,(150,130,100)); 
for x in(113.4,116.2): box(x,81,2,3,0,(122,84,52))
# the travellers' field: trodden ground beside the road, for five wagons
a=L(); ImageDraw.Draw(a).polygon(P(rough([(62,69),(90,62),(94,69),(66,77)],9,.6)),fill=255); m.paste((168,144,108),(0,0),a.filter(ImageFilter.GaussianBlur(5))); d=ImageDraw.Draw(m); k.polygon(P([(58,68),(92,58),(98,71),(64,81)]),fill=255); way([(92,66),(106,64)],2,(150,130,100))
for i in range(5): box(66.5+i*5.4,71.6-i*1.5,3.6,2,-15,((214,200,170),(196,120,70))[i%2])
# steps of tilled ground on the side the sun reaches
for i,(r,c) in enumerate(((0,(150,164,78)),(7,(184,168,86)),(14,(140,156,74)))):
    p=[(142+r*.55,64+r*.15),(156+r*.5,72+r*.2),(168+r*.35,86+r*.3),(174+r*.2,100+r*.3)]; q=sm(p); d.line(P([(x,y+.9) for x,y in q]),fill=(108,98,84),width=int(6.4*S),joint='curve')
    d.line(P(q),fill=c,width=int(5.4*S),joint='curve'); k.line(P(q),fill=255,width=9*S)
    for j in range(2,len(q)-1,2): u,v=q[j],q[j+1]; n=math.dist(u,v) or 1; w=((v[1]-u[1])/n,-(v[0]-u[0])/n); d.line(P([(u[0]-w[0]*2.5,u[1]-w[1]*2.5),(u[0]+w[0]*2.5,u[1]+w[1]*2.5)]),fill=mix(c,(70,80,40),.35),width=3)
# trees and stones
fp,kp=fl.load(),keep.load(); ok=lambda x,y,b=2:all(0<=(x+i)*S<SZ[0] and 0<=(y+j)*S<SZ[1] and fp[int((x+i)*S),int((y+j)*S)] for i in(-b,b) for j in(-b,b)) and not kp[int(x*S),int(y*S)]
for _ in range(330):
    x,y=g.uniform(20,190),g.uniform(0,182)
    if ok(x,y) and math.hypot((x-BX)/54,(y-BY)/49)>1:
        if g.random()<.5: r=g.uniform(1.1,2); d.ellipse(P([(x-r+.7,y-r+.9),(x+r+.7,y+r+.9)]),fill=(76,78,52)); d.regular_polygon((x*S,y*S,r*S),11,rotation=g.uniform(0,30),fill=g.choice(((72,112,66),(60,98,62),(92,124,66))),outline=(42,70,42))
        else: r=g.uniform(.5,1.3); d.regular_polygon((x*S,y*S,r*S),6,rotation=g.uniform(0,60),fill=g.choice(((150,146,138),(130,124,118))),outline=(92,86,80))
for x,y in((152,82),(156,84),(148,78),(160,92)): d.ellipse(P([(x-.9,y-.6),(x+.9,y+.6)]),fill=(236,230,216),outline=(80,70,60),width=2)
# the mountains: nobody climbs them. North they take the gulf country's colour
rock=Image.new('RGB',SZ); rd=ImageDraw.Draw(rock)
for y in range(SZ[1]): rd.line([0,y,SZ[0],y],fill=mix((120,112,92),(96,92,90),min(1,max(0,y/S/34))))
r2=random.Random(4)
for _ in range(330): x,y,r=r2.uniform(0,MW),r2.uniform(0,MH),r2.uniform(3,9); c=rock.getpixel((int(x*S)%SZ[0],int(y*S)%SZ[1])); rd.regular_polygon((x*S,y*S,r*S),6,rotation=r2.uniform(0,60),fill=mix(c,r2.choice(((70,66,66),(118,112,106))),.24))
for _ in range(34):
    x,y=r2.uniform(4,MW-4),r2.uniform(22,196)
    if math.hypot((x-107)/98,(y-116)/84)<1: continue
    r=r2.uniform(3,6); h=[(x+r*r2.uniform(.7,1.15)*math.cos(i*.785),y+r*.8*r2.uniform(.7,1.15)*math.sin(i*.785)) for i in range(8)]; rd.polygon(P(h),fill=(206,212,218)); rd.polygon(P([(x,y)]+h[0:4]),fill=(166,176,186))
rock=rock.filter(ImageFilter.GaussianBlur(2.4)); inv=ImageChops.invert(fl)
m.paste((40,38,30),(0,0),ImageChops.multiply(ImageChops.offset(inv,8,18),fl).filter(ImageFilter.GaussianBlur(7)).point(lambda v:v*120//255)); m.paste((84,76,68),(0,0),ImageChops.multiply(ImageChops.offset(inv,0,13),fl)); m.paste(rock,(0,0),inv); m.paste((58,54,54),(0,0),ImageChops.multiply(inv,ImageChops.invert(inv.filter(ImageFilter.MinFilter(9))))); d=ImageDraw.Draw(m)
# the steel city's tunnel, 52 wide, at the same squares as in Las rodadas
T0,T1=200,252; d.rectangle(P([(-2,T0-1.4),(MW+2,T1+1.4)]),fill=(66,60,58)); d.rectangle(P([(-2,T0),(MW+2,T1)]),fill=(44,39,40))
for y in(T0+5,T0+9.5,T1-9.5,T1-5): d.line(P([(-2,y),(MW+2,y)]),fill=(30,26,28),width=18)
for x in range(0,MW,14): d.line(P([(x,226),(x+7,226)]),fill=(196,40,40),width=10)
d.rectangle(P([(101,178),(109,201)]),fill=(110,98,84),outline=(58,52,50),width=5); d.rectangle(P([(86,196),(172,201)]),fill=(150,142,128),outline=(58,52,50),width=5)
box(105,183,11,5,0,(122,116,112),lw=5); box(105,183,4,5.4,0,(78,54,38),lw=4)
box(160,193,14,12,0,(112,98,82),(44,38,38),6); box(160,193,9,8,0,(28,24,26),(148,140,130),8); box(160,193,6,5,0,(206,152,58),(80,60,40),4); d.line(P([(153,187),(167,199)]),fill=(90,84,80),width=6); d.line(P([(167,187),(153,199)]),fill=(90,84,80),width=6)
# chimneys in the mountain: too many for a mine that is ending
sk=Image.new('RGBA',SZ); ds=ImageDraw.Draw(sk); CH=[(105+88*math.cos(a),118+76*math.sin(a)) for a in [math.radians(i) for i in (-48,-24,0,24,46,68,112,136,160,185,215)]]          # over the strokes of the rune below
for x,y in CH:
    for i in range(9): r=1.6+i*.55; u,v=x+i*1.9,y-i*1.5+math.sin(i)*.8; ds.ellipse(P([(u-r,v-r),(u+r,v+r)]),fill=(206,200,194,150-i*15))
sk=sk.filter(ImageFilter.GaussianBlur(9)); m.paste(sk,(0,0),sk); d=ImageDraw.Draw(m)
for x,y in CH: box(x,y,3.4,3.4,0,(132,108,92),(52,44,42),4); d.ellipse(P([(x-1,y-1),(x+1,y+1)]),fill=(46,34,32)); 
# the round stone that shuts the pass
box(96.4,42,5,3,0,(130,124,118),lw=4); box(114,42,5,3,0,(130,124,118),lw=4); d.ellipse(P([(108.4,38.6),(115.2,45.4)]),fill=(154,148,140),outline=(58,52,50),width=6); d.ellipse(P([(110.4,40.6),(113.2,43.4)]),outline=(100,94,90),width=5); d.line(P([(98,45.4),(114,45.4)]),fill=(92,84,78),width=6)
d.ellipse(P([(170,91),(176,96)]),fill=(168,158,142),outline=(80,72,66),width=5)
gl=Image.new('RGB',SZ); ImageDraw.Draw(gl).ellipse(P([(BX-10,BY-9),(BX+10,BY+9)]),fill=(110,70,16)); m=ImageChops.screen(m,gl.filter(ImageFilter.GaussianBlur(50))); d=ImageDraw.Draw(m)
if CLEAN: m.save(sys.argv[1]); sys.exit()
sp=importlib.util.spec_from_file_location('fort','tools/planos/zonas/fort.py'); fo=importlib.util.module_from_spec(sp); sp.loader.exec_module(fo)
q=fo.fort(S).rotate(-90,expand=True); q.putalpha(q.getchannel('A').point(lambda v:v*205//255)); m.paste(q,(int(86*S),int(226*S-q.height/2)),q); d=ImageDraw.Draw(m)
for x,y in((104,8),(96,24)): d.ellipse(P([(x-1.3,y-1.3),(x+1.3,y+1.3)]),fill=(140,40,40),outline='white',width=3)
im=Image.new('RGB',(X0+SZ[0]+900,Y0+SZ[1]+40),(252,244,228)); im.paste(m,(X0,Y0)); d=ImageDraw.Draw(im); d.rectangle([X0,Y0,X0+SZ[0],Y0+SZ[1]],outline=(66,48,38),width=6); INK=(44,34,30)
d.text((X0,16),'La ciudad de la tierra, por arriba',font=F(50),fill=INK)
def N(x,y,t): X,Y=X0+x*S,Y0+y*S; d.ellipse([X-25,Y-25,X+25,Y+25],fill=(166,28,34),outline='white',width=4); d.text((X,Y-2),t,font=F(30),fill='white',anchor='mm')
for q in((94,51,'1'),(105,133,'2'),(118,98,'3'),(131,122,'4'),(136,73,'5'),(166,80,'6'),(180,90,'7'),(50,158,'8'),(34,160,'9'),(115,190,'10'),(176,192,'11'),(78,79,'12')): N(*q)
def B(x,y,t,a='mm'): X,Y=X0+x*S,Y0+y*S; b=d.textbbox((X,Y),t,font=F(27),anchor=a); d.rectangle([b[0]-10,b[1]-8,b[2]+10,b[3]+10],fill=(252,246,228),outline=(92,70,48),width=2); d.text((X,Y),t,font=F(27),fill=INK,anchor=a)
B(116,5,'Al golfo','lm'); B(2,246,'A Las rodadas','lm'); B(208,246,'Al este','rm')
X=X0+SZ[0]+70; Y=Y0+20
for i,(a,b) in enumerate((('La piedra redonda','La puerta del valle. La hacen rodar\nentre cuatro, y de noche se cierra'),('La Boca','El agujero por el que se baja. Sale luz\nde dentro, y de noche alumbra el pueblo'),('La casa de la palabra','La rampa empieza dentro. Quien baja\nda su palabra y deja la mano marcada'),('El mercado','Alrededor de la Boca. Aquí vienen a\ncomprar de todas partes'),('La posada','Los de fuera duermen aquí, y de aquí\nno pasan'),('Los bancales','Cebada y cabras, en el lado del sol.\nCasi no da para nadie'),('El mirador','De frente: la Boca encendida y la\nciudad entera alrededor'),('El nevero','La sombra guarda la nieve. Algunas\nnoches suben los goliats, y se quedan'),('Las chimeneas','Once, y humean todas. Demasiadas para\nuna mina que dicen que se acaba'),('El paso a pie','Por dentro del monte, con guardas.\nLleva al andén'),('El ascensor','De los de acero. Sube lleno, y sube\nmucho'),('El campo de los viajeros','Los carros de fuera se quedan aquí'))):
    d.ellipse([X-27,Y,X+27,Y+54],fill=(166,28,34),outline='white',width=3); d.text((X,Y+25),str(i+1),font=F(29),fill='white',anchor='mm'); d.text((X+48,Y-6),a,font=F(36),fill=INK); d.multiline_text((X+48,Y+41),b,font=F(28),fill=(96,80,66),spacing=6); Y+=146
Y+=10; d.ellipse([X-11,Y+12,X+11,Y+34],fill=(140,40,40),outline='white',width=3); d.text((X+48,Y),'Criaturas, solo fuera de la puerta',font=F(30),fill=INK); Y+=62
d.multiline_text((X-20,Y),'Abajo, parada en su túnel, la ciudad\nde acero y vapor.',font=F(30),fill=INK,spacing=8)
im.save(sys.argv[1],quality=90); print(im.size)
