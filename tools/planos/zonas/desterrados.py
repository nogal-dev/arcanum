"""The exiles' cliff, from above: python tools/planos/zonas/desterrados.py <plan.jpg>   (CLEAN=1: as you come to it, no numbers, labels or frame)
From above there is no village: it is cut into the wall of a cove, under the lip. Going down takes the lip away, as a house loses its roof."""
import sys,os,math,random
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
CLEAN=os.environ.get('CLEAN'); S=8; MW,MH=200,182; SZ=(MW*S,MH*S); X0,Y0=40,90; INK=(44,34,30)
F=lambda z:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z); mix=lambda a,b,t:tuple(int(a[i]+(b[i]-a[i])*t) for i in range(3)); P=lambda p:[(x*S,y*S) for x,y in p]; L=lambda:Image.new('L',SZ)
def sm(p,n=40):
    o=[]; q=[p[0]]+list(p)+[p[-1]]
    for a,b,c,d in zip(q,q[1:],q[2:],q[3:]):
        for k in range(n): t=k/n; o.append(tuple(.5*(2*b[i]+(c[i]-a[i])*t+(2*a[i]-5*b[i]+4*c[i]-d[i])*t*t+(3*b[i]-a[i]-3*c[i]+d[i])*t**3) for i in(0,1)))
    return o+[p[-1]]
def rough(p,seed,amp=1.1,step=4):
    r=random.Random(seed); q=[]
    for a,b in zip(p,p[1:]+p[:1]): n=max(1,int(math.dist(a,b)/step)); q+=[(a[0]+(b[0]-a[0])*i/n+r.uniform(-amp,amp)*(i>0),a[1]+(b[1]-a[1])*i/n+r.uniform(-amp,amp)*(i>0)) for i in range(n)]
    return q
EDGE=sm([(101,-8),(107,8),(122,18),(134,27),(130,36),(114,40),(103,49),(99,61),(101,74),(111,85),(127,88),(143,82),(157,79),(168,86),(180,101),(192,118),(206,142)],20)
ROCKS=[(140,18,3),(146,24,1.8),(150,62,2.6),(170,74,2),(188,96,2.8),(193,104,1.6)]
WELL,REAL,SWAP,FLOW,LOOK,RAMP=(88,67),(52,96),(84,132),(118,103),(150,82),(107.5,50)
CLEFT=sm([(99.5,60),(92,57),(84,59),(76,55),(67,57),(60,53)],14)
ROADS=[([(122,186),(118,168),(104,152),(86,142),(64,138),(44,124),(36,96),(38,60),(30,28),(34,-4)],2.2)]
STEPS=[(-4,150),(16,143),(34,128),(46,108),(62,92),(76,78),(86,70)]
def shift(a,x,y): o=Image.new('L',a.size); o.paste(a,(x,y)); return o   # ImageChops.offset comes back in at the other side
def draw(down=False):
    g=random.Random(21); sea=Image.new('RGB',SZ); d=ImageDraw.Draw(sea)
    for x in range(SZ[0]): d.line([x,0,x,SZ[1]],fill=mix((112,164,182),(74,126,162),min(1,max(0,(x/S-100)/90))))
    for _ in range(170): x,y,w=g.uniform(98,MW),g.uniform(0,MH),g.uniform(2,5); d.arc(P([(x-w,y-1),(x+w,y+1)]),200,340,fill=(156,198,208),width=3)
    land=L(); ld=ImageDraw.Draw(land); ld.polygon(P([(-9,-9)]+EDGE+[(206,200),(-9,200)]),fill=255)
    # the beach at the foot, and the surf
    b=L(); bd=ImageDraw.Draw(b); bd.polygon(P(sm([(112,40),(122,42),(125,52),(122,64),(124,76),(121,86),(100,80),(96,60),(104,46),(112,40)])),fill=255); sea.paste((226,238,236),(0,0),b.filter(ImageFilter.MaxFilter(21)).filter(ImageFilter.GaussianBlur(5))); sea.paste((226,210,166),(0,0),b)
    m=sea; d=ImageDraw.Draw(m); foam=land.filter(ImageFilter.MaxFilter(33)).filter(ImageFilter.GaussianBlur(5)).point(lambda v:v*120//255); m.paste((224,238,238),(0,0),ImageChops.subtract(foam,b.filter(ImageFilter.MaxFilter(41))))
    dot=lambda x,y,r,c,o=(60,46,38),w=3:d.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=c,outline=o,width=w if o else 0)
    def box(x,y,w,h,a,c,o=(60,46,38),lw=3,sh=0,shc=(120,110,80)):
        t=math.radians(a); z=[(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t)) for u,v in((-w/2,-h/2),(w/2,-h/2),(w/2,h/2),(-w/2,h/2))]
        if sh: d.polygon(P([(u+sh,v+sh*1.2) for u,v in z]),fill=shc)
        d.polygon(P(z),fill=c); o and d.line(P(z+z[:2]),fill=o,width=lw)
    for x,y,r in ROCKS: d.polygon(P(rough([(x+r*1.5*math.cos(i*.9),y+r*1.3*math.sin(i*.9)) for i in range(7)],int(x),.2,2)),fill=(220,234,234)); d.polygon(P(rough([(x+r*math.cos(i*.9),y+r*.9*math.sin(i*.9)) for i in range(7)],int(x),.3,2)),fill=(168,160,142),outline=(92,84,74))
    # what has come down from the island
    r=random.Random(4)
    for _ in range(46): x,y=r.uniform(107,121),r.uniform(46,80); box(x,y,r.uniform(.6,2.2),r.uniform(.5,1.1),r.uniform(0,180),r.choice(((118,132,176),(150,110,74),(214,206,188),(132,112,168),(96,150,152),(170,126,84))),(74,60,50),2)
    box(114,57,1.5,1.2,14,(206,60,54),(70,36,32),3); d.line(P([(113.3,56.9),(114.7,57.2)]),fill=(250,236,200),width=4)
    # the fall: sheer, nothing to climb. Its shadow lies on the water
    m.paste((34,62,82),(0,0),ImageChops.subtract(shift(land,40,34).filter(ImageFilter.GaussianBlur(16)).point(lambda v:v*95//255),land))
    for i in range(18,0,-1): m.paste(mix((214,202,172),(128,114,96),i/18),(0,0),shift(land,i,i+4))
    # the ground above
    G=((214,202,150),(206,202,150),(196,202,148)); gr=Image.new('RGB',SZ); d=ImageDraw.Draw(gr)
    for x in range(SZ[0]): t=min(1.99,x/SZ[0]*2); d.line([x,0,x,SZ[1]],fill=mix(G[int(t)],G[int(t)+1],t%1))
    for _ in range(430): x,y,q=g.uniform(0,MW),g.uniform(0,MH),g.uniform(4,10); c=gr.getpixel((int(x*S)%SZ[0],int(y*S)%SZ[1])); d.ellipse(P([(x-q,y-q*.7),(x+q,y+q*.7)]),fill=mix(c,g.choice(((168,184,118),(226,212,162),(184,186,128))),.28))
    f=L(); fd=ImageDraw.Draw(f); [fd.line([0,y,SZ[0],y],fill=int(210*max(0,(y/S-146)/36))) for y in range(SZ[1])]; gr.paste((230,208,156),(0,0),f)
    gr=gr.filter(ImageFilter.GaussianBlur(16)); d=ImageDraw.Draw(gr)
    for _ in range(1500): x,y=g.uniform(0,MW),g.uniform(0,MH); l=g.uniform(1.,2.1); d.line(P([(x,y),(x-l,y+l*.45)]),fill=g.choice(((166,176,110),(178,170,112),(222,214,166))),width=3)   # the grass lies away from the sea
    m.paste(gr,(0,0),land); m.paste((244,238,214),(0,0),ImageChops.subtract(land,land.filter(ImageFilter.MinFilter(9)))); d=ImageDraw.Draw(m); keep=L(); k=ImageDraw.Draw(keep)
    for p,w in ROADS:
        for x,y in sm(p): d.ellipse(P([(x-w/2,y-w/2),(x+w/2,y+w/2)]),fill=(232,216,170))
        k.line(P(sm(p)),fill=255,width=int((w+3)*S))
    # footprints, as far as the well
    q=sm(STEPS); run=0; s=1; k.line(P(q),fill=255,width=4*S)
    for u,v in zip(q,q[1:]):
        run+=math.dist(u,v)
        if run>1.6 : run=0; s=-s; n=math.dist(u,v) or 1; x,y=u[0]-(v[1]-u[1])/n*s*.7,u[1]+(v[0]-u[0])/n*s*.7; d.ellipse(P([(x-.5,y-.4),(x+.5,y+.4)]),fill=(138,118,78))
    # the travellers' field, and the flat stone where things are left
    a=L(); ImageDraw.Draw(a).polygon(P(rough([(40,148),(86,150),(86,161),(40,160)],9,.6)),fill=255); m.paste((226,206,156),(0,0),a.filter(ImageFilter.GaussianBlur(6))); d=ImageDraw.Draw(m); k.rectangle(P([(38,146),(88,163)]),fill=255)
    for i in range(5): box(46+i*8,151.6,6.2,3,0,(206,184,136),None)
    dot(50,157.6,1,(96,88,82),(92,78,66),5); k.ellipse(P([(SWAP[0]-6,SWAP[1]-5),(SWAP[0]+6,SWAP[1]+5)]),fill=255); d.polygon(P(rough([(SWAP[0]+4*math.cos(i*.9),SWAP[1]+2.8*math.sin(i*.9)) for i in range(7)],5,.3,2)),fill=(196,188,170),outline=(100,90,78)); [box(SWAP[0]+u,SWAP[1]+v,1.1,.9,w,c,lw=2) for u,v,w,c in((-1.6,-.4,10,(180,112,74)),(0,.5,-14,(92,140,140)),(1.7,-.3,30,(214,176,96)))]
    # two wells. Only one has water
    for (x,y),c in((WELL,(40,34,34)),(REAL,(74,136,160))): k.ellipse(P([(x-4,y-4),(x+4,y+4)]),fill=255); dot(x,y,2.4,(190,178,152),w=5); dot(x,y,1.5,c)
    box(REAL[0]+4,REAL[1],3.6,1.2,90,(150,112,76))
    # the flowers of the island, where the basket used to set them down
    k.ellipse(P([(FLOW[0]-11,FLOW[1]-9),(FLOW[0]+11,FLOW[1]+9)]),fill=255); r=random.Random(6)
    for _ in range(150): u,v=r.uniform(0,6.3),8.5*r.random()**.6; x,y=FLOW[0]+v*math.cos(u),FLOW[1]+v*.8*math.sin(u); dot(x,y,r.uniform(.3,.55),r.choice(((226,92,116),(246,214,104),(250,246,236),(150,120,196))),None)
    # the watcher's hut on the point: sunk in the ground, grass on its roof, its cord running round the lip to the bell below
    x,y=LOOK[0],LOOK[1]+4; k.ellipse(P([(x-7,y-6),(x+7,y+6)]),fill=255); d.line(P([(x-3,y-1)]+[(u,v+1.2) for u,v in reversed(EDGE) if u<146 and 58<v<90]),fill=(112,84,60),width=3)
    d.polygon(P(rough([(x+5.2*math.cos(i*.52),y+4.1*math.sin(i*.52)) for i in range(12)],8,.3,2)),fill=(150,158,104)); d.polygon(P(rough([(x+4.3*math.cos(i*.52),y+3.3*math.sin(i*.52)) for i in range(12)],3,.3,2)),fill=(150,178,102),outline=(92,104,62)); r=random.Random(3)
    for _ in range(34): u,v=r.uniform(-3.2,3.2),r.uniform(-2.2,2.2); d.line(P([(x+u,y+v),(x+u-1.1,y+v+.5)]),fill=r.choice(((112,144,76),(186,200,128))),width=3)
    box(x-2.6,y-2.7,2.6,.9,-18,(66,50,42),(44,34,30),3); box(x+3.6,y+2.2,1.9,1.5,38,(122,88,62),(60,44,36),3)
    # the cleft: three squares wide and as deep as the cliff, with the gardens at its bottom
    k.line(P(CLEFT),fill=255,width=7*S); d.line(P(CLEFT),fill=(244,238,214),width=int(4.2*S),joint='curve'); d.line(P(CLEFT),fill=(92,82,70),width=int(3.2*S),joint='curve'); d.line(P([(x+.5,y+.6) for x,y in CLEFT]),fill=(62,92,56),width=int(1.9*S),joint='curve')
    for x,y in CLEFT[4::5]: dot(x+.4,y+.5,.6,(112,160,82),None)
    kp=keep.load(); lp=land.filter(ImageFilter.MinFilter(25)).load()
    for _ in range(330):
        x,y=g.uniform(1,MW-1),g.uniform(1,MH-1)
        if kp[int(x*S),int(y*S)] or not lp[int(x*S),int(y*S)]: continue
        q=g.uniform(.5,1.4)
        if g.random()<.45: d.regular_polygon((x*S,y*S,q*S*.8),6,rotation=g.uniform(0,60),fill=g.choice(((196,188,166),(178,168,146))),outline=(118,106,90))
        else: d.ellipse(P([(x-q*1.3,y-q*.8),(x+q,y+q*.8)]),fill=g.choice(((138,152,92),(120,142,86),(158,156,96))),outline=(96,104,62),width=2)   # bushes too, leaning inland
    if down:                                                               # the lip taken away: three ledges, each further out than the one above
        near=[p for p in EDGE if p[0]<116 and 38<p[1]<87]; cut=L(); e=ImageDraw.Draw(cut); off=lambda w:[(x-w*max(.02,min(1,(y-38.5)/9,(86.5-y)/9)),y) for x,y in near]
        e.polygon(P(near+off(19)[::-1]),fill=255); m.paste((70,58,52),(0,0),cut.filter(ImageFilter.MaxFilter(9))); d=ImageDraw.Draw(m)
        for w,c in((18,(214,200,168)),(12.4,(198,182,150)),(6.6,(182,166,136))): a=L(); ImageDraw.Draw(a).polygon(P(near+off(w)[::-1]),fill=255); m.paste((74,62,54),(0,0),a); m.paste(c,(0,0),a.filter(ImageFilter.MinFilter(9))); d=ImageDraw.Draw(m)
        r=random.Random(9); COL=((196,104,76),(82,138,142),(214,170,84),(146,112,154),(118,148,98),(226,214,186))
        for w in(15.2,9.4):
            z=off(w); run=0
            for u,v in zip(z,z[1:]):
                run+=math.dist(u,v)
                if run>5.6 and 47<u[1]<77 and abs(u[1]-60)>2.4: run=0; c=r.choice(COL); t=math.degrees(math.atan2(v[1]-u[1],v[0]-u[0])); box(u[0]-.7,u[1],3.9,3,t,c,sh=.5,shc=(120,104,84)); box(u[0]-.7,u[1],3.9,.4,t,mix(c,(50,36,30),.35),None)
        z=off(3.4); box(z[len(z)//2][0],66,3.4,9,4,(150,112,76)); [box(z[len(z)//2][0],62.6+i*1.7,2.8,.5,4,(226,214,186),None) for i in range(5)]      # where the wings are made
        for y in(52,71,76): box(88.6 if y!=71 else 94,y,3.4,1,0,(134,96,64),lw=2); [box(87.4+i*.8+(5.4 if y==71 else 0),y,.25,1,0,(84,60,44),None) for i in range(4)]
        dot(*WELL,2,(40,34,34),(226,214,186),5); r=random.Random(2)
        for _ in range(26): w=r.choice((12.9,7.2,2)); p=r.choice(off(w)); 46<p[1]<80 and dot(p[0],p[1],.5,r.choice(COL),(60,44,36),2)
        x,y=RAMP; box(x,y,13,2.6,-6,(160,116,76),sh=.9,shc=(150,140,112)); [box(x-5.6+i*1.25,y+.6-i*.13,.25,2.6,-6,(104,74,50),None) for i in range(10)]; x+=13; y-=1.5; d.polygon(P([(x+1.4,y),(x-.2,y-5.4),(x-2.2,y-5),(x-1.6,y),(x-2.2,y+5),(x-.2,y+5.4)]),fill=(240,230,204),outline=(96,66,46),width=4); dot(x,y,.6,(196,104,76))
    else:                                                                  # only smoke, out of the ground
        q=Image.new('RGBA',SZ,(0,0,0,0)); e=ImageDraw.Draw(q)
        for x,y in((92,51),(90,73),(95,79)):
            dot(x,y,.6,(84,74,66),None)
            for i in range(9): z=.7+i*.42; u,v=x-i*1.7,y+i*.7+math.sin(i)*.5; e.ellipse(P([(u-z,v-z),(u+z,v+z)]),fill=(244,242,234,150-i*15))
        m.paste(q.filter(ImageFilter.GaussianBlur(4)),(0,0),q.filter(ImageFilter.GaussianBlur(4))); d=ImageDraw.Draw(m)
    sh=L(); ImageDraw.Draw(sh).polygon(P(rough([(178,4),(204,-4),(204,40),(192,44),(180,26)],5,1.6,5)),fill=110); m.paste((34,52,74),(0,0),sh.filter(ImageFilter.GaussianBlur(9)))      # the wild islands, over the sea
    return m
if __name__=='__main__':
    m=draw()
    if CLEAN: m.save(sys.argv[1]); sys.exit()
    d=ImageDraw.Draw(m)
    for x,y in((16,20),(70,18),(14,70),(20,112),(150,134),(176,146),(136,160),(66,36)): d.ellipse(P([(x-1.3,y-1.3),(x+1.3,y+1.3)]),fill=(140,40,40),outline='white',width=3)
    cw,ch=72,64; z=12; c0=(70,32); K=S; globals()['S']=z; big=None
    globals()['SZ']=(MW*z,MH*z); big=draw(True).crop((c0[0]*z,c0[1]*z,(c0[0]+cw)*z,(c0[1]+ch)*z)); globals()['S']=K; globals()['SZ']=(MW*K,MH*K)
    im=Image.new('RGB',(X0+SZ[0]+940,Y0+SZ[1]+60),(252,244,228)); im.paste(m,(X0,Y0)); d=ImageDraw.Draw(im); d.rectangle([X0,Y0,X0+SZ[0],Y0+SZ[1]],outline=(66,48,38),width=6); d.text((X0,16),'Los desterrados, al llegar: no hay ningún pueblo',font=F(50),fill=INK)
    def N(x,y,t): X,Y=X0+x*S,Y0+y*S; d.ellipse([X-25,Y-25,X+25,Y+25],fill=(166,28,34),outline='white',width=4); d.text((X,Y-2),t,font=F(30),fill='white',anchor='mm')
    for q in((88,61.6,'1'),(82,48,'2'),(68,50,'3'),(150,94.5,'4'),(118,66,'5'),(118,91.6,'6'),(84,125,'7'),(30,138,'8'),(64,164.6,'9')): N(*q)
    def B(x,y,t,a='mm'): X,Y=X0+x*S,Y0+y*S; b=d.textbbox((X,Y),t,font=F(27),anchor=a); d.rectangle([b[0]-10,b[1]-8,b[2]+10,b[3]+10],fill=(252,246,228),outline=(92,70,48),width=2); d.text((X,Y),t,font=F(27),fill=INK,anchor=a)
    B(40,5,'A la costa de los pozos','lm'); B(126,177,'A la ciudad de la arena','lm'); B(3,157,'A la feria','lm'); B(197,50,'Las islas salvajes','rm')
    X=X0+SZ[0]+50; im.paste(big,(X,Y0)); d.rectangle([X,Y0,X+big.width,Y0+big.height],outline=(66,48,38),width=6); d.text((X,26),'El mismo sitio, cuando bajas',font=F(38),fill=INK); X+=28; Y=Y0+big.height+26
    for i,(a,b) in enumerate((('El pozo seco','No es un pozo: por ahí se baja'),('Los humos','Salen del suelo. Son sus cocinas'),('La grieta','Estrecha y honda. Al fondo, sus huertos'),('La caseta del vigilante','En el mirador: de ahí se ve el pueblo de frente'),('La playa de lo que cae','Lo que tira la isla, y un paquete bien atado'),('Las flores','Son de la isla. Aquí los bajaban en cesta'),('La piedra del trueque','Dejan género y recogen el pago: nadie se ve'),('Las pisadas','Vienen de la feria y acaban en el pozo'),('El campo de los viajeros','Los de la ciudad de la arena'))): d.ellipse([X-22,Y,X+22,Y+44],fill=(166,28,34),outline='white',width=3); d.text((X,Y+20),str(i+1),font=F(25),fill='white',anchor='mm'); d.text((X+40,Y-7),a,font=F(28),fill=INK); d.text((X+40,Y+27),b,font=F(23),fill=(96,80,66)); Y+=66
    im.save(sys.argv[1],quality=90); print(im.size)
