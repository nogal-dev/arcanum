"""The fair where the walking city and the island of wind cross: python tools/planos/zonas/feria.py <plan.jpg> [states.jpg]   (CLEAN=1: empty, no numbers, labels or frame)
The island's shadow is the city of wind's own outline, at its size and turned as it arrives: its hole over the square, and its jump over the net."""
import sys,os,math,random,importlib.util
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
CLEAN=os.environ.get('CLEAN'); S=8; MW,MH=200,175; SZ=(MW*S,MH*S); X0,Y0=40,90; HERE='tools/planos/zonas/'; INK=(44,34,30)
F=lambda z:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z); mix=lambda a,b,t:tuple(int(a[i]+(b[i]-a[i])*t) for i in range(3)); P=lambda p:[(x*S,y*S) for x,y in p]; L=lambda:Image.new('L',SZ)
def mod(n):
    a=sys.argv; c=os.environ.pop('CLEAN',None); sys.argv=[a[0],os.devnull]; sp=importlib.util.spec_from_file_location(n,HERE+n+'.py'); m=importlib.util.module_from_spec(sp); sp.loader.exec_module(m); sys.argv=a
    if c: os.environ['CLEAN']=c
    return m
def sm(p,n=60):
    o=[]; q=[p[0]]+list(p)+[p[-1]]
    for a,b,c,d in zip(q,q[1:],q[2:],q[3:]):
        for k in range(n): t=k/n; o.append(tuple(.5*(2*b[i]+(c[i]-a[i])*t+(2*a[i]-5*b[i]+4*c[i]-d[i])*t*t+(3*b[i]-a[i]-3*c[i]+d[i])*t**3) for i in(0,1)))
    return o+[p[-1]]
def rough(p,seed,amp=1.1,step=4):
    r=random.Random(seed); q=[]
    for a,b in zip(p,p[1:]+p[:1]): n=max(1,int(math.dist(a,b)/step)); q+=[(a[0]+(b[0]-a[0])*i/n+r.uniform(-amp,amp)*(i>0),a[1]+(b[1]-a[1])*i/n+r.uniform(-amp,amp)*(i>0)) for i in range(n)]
    return q
ROUTE=[(84,-20),(84,40),(84,90),(74,113),(46,124),(-12,127)]
SQ=(123,68); NET=(168,62); DUNE=(181,60); TOWER=(174,91); WELL=(151,27); SHOP=(28,52)
MASTS=[(118,38),(145,42),(152,78),(141,101),(117,104)]
ROADS=[([(40,179),(44,164),(62,158),(92,158),(114,146),(123,128),(123,104),(123,68),(123,38),(132,22),(148,10),(156,-4)],2.4),([(123,128),(142,138),(170,141),(204,143)],2.4),([(123,68),(140,66),(158,65)],1.8),([(-4,36),(14,40),(30,46),(56,40),(90,36),(122,38)],1.5)]
PATH=[(168,70),(171,82),(177,96),(188,106),(204,112)]                     # the one nobody names: from the net to the tower, and away toward the exiles
RED,TEAL,OCH,LIME,PUR,BLU=(190,70,54),(58,136,134),(222,160,58),(238,228,204),(124,80,128),(78,112,156)
def stalls():
    g=random.Random(6); o=[]
    for y in list(range(26,55,7))+list(range(84,125,7)):                   # the long street, a row on each side
        for sx in(-1,1): o.append((123+sx*5.2,y+g.uniform(-.6,.6),4.6,5,0,sx))
    for x in range(138,157,7):                                             # the short one, that ends at the net
        for sy in(-1,1): o.append((x+g.uniform(-.5,.5),65.6+sy*5.2,5,4.6,0,sy*2))
    for y in list(range(44,55,7))+list(range(84,98,7)): o.append((134.5+g.uniform(-.4,.4),y,4.6,5,0,-1))
    return [(x,y,w,h,g.choice((RED,TEAL,OCH,LIME,PUR,BLU)),g.random(),side) for x,y,w,h,_,side in o if min(math.dist((x,y),m) for m in MASTS)>4.4]
ST=stalls()
def draw(st):
    # st: nobody, steel (the walking city), isle (only the shadow), both, after (the convoys, with the island)
    steel,isle=st in('steel','both'),st in('isle','both','after'); g=random.Random(12); m=Image.new('RGB',SZ); d=ImageDraw.Draw(m)
    G=((136,138,104),(150,144,108),(176,158,114),(208,182,128),(222,196,142),(228,204,150))
    for x in range(SZ[0]): t=min(4.99,x/SZ[0]*5); d.line([x,0,x,SZ[1]],fill=mix(G[int(t)],G[int(t)+1],t%1))
    for _ in range(460):
        x,y,r=g.uniform(0,MW),g.uniform(0,MH),g.uniform(4,11); c=m.getpixel((int(x*S)%SZ[0],int(y*S)%SZ[1])); d.ellipse(P([(x-r,y-r*.7),(x+r,y+r*.7)]),fill=mix(c,g.choice(((116,118,92),(240,220,170),(176,146,98))),.24 if x<120 else .15))
    f=L(); fd=ImageDraw.Draw(f); [fd.line([0,y,SZ[0],y],fill=int(255*max(0,(y/S-140)/35))) for y in range(SZ[1])]; h=Image.new('RGB',SZ); hd=ImageDraw.Draw(h); [hd.line([x,0,x,SZ[1]],fill=mix((190,152,106),(222,194,140),min(1,x/S/110))) for x in range(SZ[0])]; m.paste(h,(0,0),f)   # toward the city of fire it takes that map's ground
    m=m.filter(ImageFilter.GaussianBlur(18)); d=ImageDraw.Draw(m); keep=L(); k=ImageDraw.Draw(keep)
    for _ in range(430):
        x,y=g.uniform(96,MW),g.uniform(0,MH)
        if g.random()<(x-96)/80: w=g.uniform(2.5,5); d.arc(P([(x-w,y-1.3),(x+w,y+1.3)]),195,345,fill=(198,168,114),width=3)
    # the ruts
    q=sm(ROUTE,40); a=L(); ad=ImageDraw.Draw(a); [ad.ellipse(P([(x-24,y-24),(x+24,y+24)]),fill=255) for x,y in q]; k.line(P(q),fill=255,width=50*S,joint='curve')
    m.paste((140,122,94),(0,0),a.filter(ImageFilter.GaussianBlur(10)).point(lambda v:v*225//255)); d=ImageDraw.Draw(m)
    for o in(-.45,-.37,-.29,.29,.37,.45):
        l=[]
        for i,(x,y) in enumerate(q): u,v=q[min(i+1,len(q)-1)],q[max(i-1,0)]; n=math.dist(u,v) or 1; l.append((x-(u[1]-v[1])/n*o*48,y+(u[0]-v[0])/n*o*48))
        d.line(P(l),fill=(104,88,70),width=int(2.8*S),joint='curve'); d.line(P([(x+.5,y+.5) for x,y in l]),fill=(82,68,56),width=int(.7*S),joint='curve'); acc=0
        for u,v in zip(l,l[1:]):
            acc+=math.dist(u,v)
            if acc>1.7: acc=0; n=math.dist(u,v) or 1; a_,b_=(v[1]-u[1])/n*1.1,-(v[0]-u[0])/n*1.1; d.line(P([(u[0]-a_,u[1]-b_),(u[0]+a_,u[1]+b_)]),fill=(122,106,82),width=5)
    def box(x,y,w,h,a,c,o=(54,40,32),lw=3,sh=0):
        t=math.radians(a); z=[(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t)) for u,v in((-w/2,-h/2),(w/2,-h/2),(w/2,h/2),(-w/2,h/2))]
        if sh: d.polygon(P([(u+sh,v+sh*1.2) for u,v in z]),fill=mix(m.getpixel((min(SZ[0]-1,max(0,int(x*S))),min(SZ[1]-1,max(0,int(y*S))))),(70,54,44),.45))
        d.polygon(P(z),fill=c); o and d.line(P(z+z[:2]),fill=o,width=lw)
    dot=lambda x,y,r,c,o=(54,40,32),w=3:d.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=c,outline=o,width=w if o else 0)
    # trodden ground, and the roads over it
    a=L(); ad=ImageDraw.Draw(a); ad.rounded_rectangle(P([(111,20),(135,128)]),40,fill=255); ad.rounded_rectangle(P([(113,40),(160,104)]),80,fill=255); ad.polygon(P(rough([(138,146),(188,148),(188,160),(138,158)],9,.6)),fill=255)
    m.paste((214,190,144),(0,0),a.filter(ImageFilter.GaussianBlur(14)).point(lambda v:v*215//255)); d=ImageDraw.Draw(m); k.bitmap((0,0),a,fill=255)
    for p,w in ROADS:
        for x,y in sm(p): d.ellipse(P([(x-w/2,y-w/2),(x+w/2,y+w/2)]),fill=(226,204,158))
        k.line(P(sm(p)),fill=255,width=int((w+4)*S))
    # the dune under the islands, and what falls on it
    k.ellipse(P([(154,36),(200,88)]),fill=255)
    for i in range(9):
        t=i/8; r=27*(1-t)+2; d.polygon(P(rough([(DUNE[0]-t*2+r*1.0*math.cos(u*.42),DUNE[1]-t*3+r*.86*math.sin(u*.42)) for u in range(15)],i+40,.5,4)),fill=mix((204,168,108),(250,232,182),t))
    for i in range(60): u,r=g.uniform(0,6.3),g.uniform(6,24); x,y=DUNE[0]+r*math.cos(u),DUNE[1]+r*.84*math.sin(u); d.arc(P([(x-3,y-1),(x+3,y+1)]),195,345,fill=(206,172,112),width=3)
    # the tower that fell, mouth down
    k.ellipse(P([(TOWER[0]-9,TOWER[1]-9),(TOWER[0]+9,TOWER[1]+9)]),fill=255); d.regular_polygon((TOWER[0]*S,TOWER[1]*S,6.2*S),8,fill=(206,202,196),outline=(64,56,60),width=5); d.regular_polygon((TOWER[0]*S,TOWER[1]*S,4.6*S),8,fill=(112,140,176),outline=(64,56,60),width=3)
    a=L(); ImageDraw.Draw(a).polygon(P(sm([(TOWER[0]-9,TOWER[1]-3),(TOWER[0]-5,TOWER[1]-8),(TOWER[0]+2,TOWER[1]-8.5),(TOWER[0]+9,TOWER[1]-5),(TOWER[0]+7,TOWER[1]-1),(TOWER[0]+2,TOWER[1]+2),(TOWER[0]-3,TOWER[1]-1),(TOWER[0]-9,TOWER[1]-3)])),fill=255); m.paste((226,196,138),(0,0),a.filter(ImageFilter.GaussianBlur(3))); d=ImageDraw.Draw(m); box(TOWER[0]+3,TOWER[1]+5,2.6,1.6,-24,(70,52,44))
    q=[p for p in sm(PATH) if p[1]>97]; run=0; s=1                         # footprints, from its door to the east
    for u,v in zip(q,q[1:]):
        run+=math.dist(u,v)
        if run>1.5: run=0; s=-s; n=math.dist(u,v) or 1; x,y=u[0]-(v[1]-u[1])/n*s*.7,u[1]+(v[0]-u[0])/n*s*.7; d.ellipse(P([(x-.62,y-.45),(x+.62,y+.45)]),fill=(112,78,46))
    k.line(P(q),fill=255,width=5*S)
    # the blind well, and its palms
    k.ellipse(P([(WELL[0]-12,WELL[1]-10),(WELL[0]+12,WELL[1]+10)]),fill=255); dot(*WELL,3,(186,166,134),w=5); dot(*WELL,1.9,(206,178,126))
    for x,y in((-7,-4),(6,-6),(8,4),(-5,6)):
        x+=WELL[0]; y+=WELL[1]
        for i in range(7): u=i*.9+x; d.line(P([(x,y),(x+2.1*math.cos(u),y+2.1*math.sin(u))]),fill=(136,108,66),width=6)
        dot(x,y,.4,(96,70,46),None)
    # where the city changes its tracks
    k.ellipse(P([(SHOP[0]-24,SHOP[1]-22),(SHOP[0]+20,SHOP[1]+26)]),fill=255)
    for x,y,a,n in((16,62,8,22),(18,70,-6,18),(36,64,84,14)):
        t=math.radians(a); box(x,y,n,4,a,(74,68,68),w_:=(40,36,38),4)
        for i in range(int(n/1.5)): u=-n/2+.9+i*1.5; box(x+u*math.cos(t),y+u*math.sin(t),.5,4,a,(112,104,100),None)
    box(25,50,13,8,-4,(128,92,70),sh=1.4); box(25,50,13,1,-4,(92,66,52)); box(38,50,4,4,10,(104,112,120)); d.line(P([(38,50),(46,58)]),fill=(70,60,56),width=12); dot(46,58,.9,(60,54,54))
    for x,y in((10,46),(13,44),(41,42)): dot(x,y,2.1,(118,110,106),w=5); dot(x,y,.9,(84,76,74))
    # stones, bushes and scrap
    kp=keep.load()
    for _ in range(460):
        x,y=g.uniform(1,MW-1),g.uniform(1,MH-1)
        if kp[int(x*S),int(y*S)]: continue
        r=g.uniform(.4,1.2)
        if x<64 and g.random()<.4: box(x,y,r*2.4,r*1.2,g.uniform(0,180),g.choice(((128,96,76),(112,108,106),(144,104,74))),(66,56,52),2)
        elif g.random()<.5: d.regular_polygon((x*S,y*S,r*S),6,rotation=g.uniform(0,60),fill=g.choice(((150,140,122),(172,152,118))),outline=(100,88,74))
        else: d.regular_polygon((x*S,y*S,r*1.2*S),9,fill=g.choice(((138,136,80),(156,144,86),(120,126,78))),outline=(92,88,54))
    # the square, with the ring where the baskets come down
    dot(*SQ,9.5,(232,212,168),(170,144,104),5); dot(*SQ,5,(216,192,146),(150,122,86),5)
    # the stalls: shut, they are boards; open, an awning with its stripes and something on the counter
    opened=lambda s:{'nobody':0,'steel':s[0]<121 or s[0]<131 and s[5]<.5,'isle':s[5]<.12,'both':1,'after':s[5]<.72}[st]
    for s in ST:
        x,y,w,h_,c,_,side=s; on=opened(s); dx,dy=(-side,0) if abs(side)==1 else (0,-side/2)
        if on:
            box(x+dx*2.6,y+dy*2.6,1.3 if dx else w-.8,h_-.8 if dx else 1.3,0,(168,124,80),lw=2); [dot(x+dx*2.6+(0 if dx else i*1.1),y+dy*2.6+(i*1.1 if dx else 0),.34,g.choice((RED,TEAL,OCH,PUR,LIME)),None) for i in(-1,0,1)]
            box(x,y,w,h_,0,c,sh=.9)
            for i in range(1,5,2):
                if dx: box(x,y-h_/2+(i+.5)*h_/5,w-.3,h_/5,0,mix(c,(255,248,226),.62),None)
                else: box(x-w/2+(i+.5)*w/5,y,w/5,h_-.3,0,mix(c,(255,248,226),.62),None)
        else: box(x,y,w,h_,0,(146,116,84),sh=.7); [d.line(P([(x-w/2+.3,y-h_/2+i*h_/4),(x+w/2-.3,y-h_/2+i*h_/4)]),fill=(108,82,60),width=3) for i in(1,2,3)]
    # the net: an awning far too big and far too tight, at the end of the short street
    X,Y=NET; z=[(X-9,Y-7),(X-1,Y-9.4),(X+8,Y-7.6),(X+9.4,Y+1),(X+7,Y+8.6),(X-2,Y+9),(X-9,Y+6.6),(X-9.8,Y)]; d.polygon(P([(a_+1.6,b_+2.2) for a_,b_ in z]),fill=(158,126,80)); d.polygon(P(z),fill=(216,196,158),outline=(84,60,44),width=5); r=random.Random(3)
    for i in range(30): u,v=(i%6)*2.6-6.8+r.uniform(-.7,.7),(i//6)*2.7-5+r.uniform(-.7,.7); r.random()<.72 and box(X+u,Y+v,r.uniform(1.6,3.4),r.uniform(1.4,2.8),r.uniform(-16,16),r.choice((RED,TEAL,OCH,LIME,PUR,BLU,(190,160,118))),(96,74,56),2)
    for a_,b_ in z: u=math.atan2(b_-Y,a_-X); e=(a_+3.2*math.cos(u),b_+3.2*math.sin(u)); d.line(P([(a_,b_),e]),fill=(84,60,44),width=5); dot(*e,.6,(120,84,54))
    box(X-10,Y+13.5,5,4.4,0,(150,112,78),sh=.9); box(X-10,Y+13.5,5,.6,0,(104,76,54))
    # the travellers' field
    camp=st in('both','after')
    for i in range(5):
        x=146+i*8
        if camp: box(x,149.6,6.4,3.2,0,(RED,OCH,TEAL,PUR,LIME)[i],sh=.8); box(x,149.6,6.4,.5,0,(86,62,48),None)
        else: box(x,149.6,6.2,3,0,(204,178,130),None)
    if camp: box(178,156,8,5,0,(150,104,68),sh=.8); box(178,153.8,8,.8,0,RED); [dot(178+u*1.1,160.4+(u%2)*.8,.5,(RED,TEAL,BLU,OCH)[u%4]) for u in range(-4,5)]
    dot(156,156.4,1.1,(238,142,54) if camp else (96,88,82),(92,78,66),5)
    # who stands there
    if steel:
        fo=mod('fort').fort(S).rotate(180); m.paste((40,32,28),(int((84-27+2)*S),int((60-42+3)*S)),fo.getchannel('A').point(lambda v:v*110//255)); m.paste(fo,((84-27)*S,(60-42)*S),fo); d=ImageDraw.Draw(m); box(113.4,68,8,4,0,(150,112,74)); [d.line(P([(110+i*1.3,66.2),(110+i*1.3,69.8)]),fill=(96,70,50),width=3) for i in range(6)]
    if st=='after': co=mod('convoy'); c=co.camp(24).resize((co.W*S,co.H*S),Image.LANCZOS); m.paste(c,(70*S,42*S),c); d=ImageDraw.Draw(m)
    n={'nobody':0,'steel':60,'isle':8,'both':230,'after':110}[st]; r=random.Random(5)
    for _ in range(n):
        x,y=r.choice(((123+r.uniform(-2,2),r.uniform(24,124)),(r.uniform(123,160),65.6+r.uniform(-2,2)),(SQ[0]+r.gauss(0,5),SQ[1]+r.gauss(0,5))))
        dot(x,y,.5,r.choice((RED,TEAL,OCH,PUR,BLU,(108,92,76))),(60,44,36),2); dot(x,y,.22,(96,66,48),None)
    # the shadows: the wild islands', that never leave, and the city's when it is overhead
    sh=L(); sd=ImageDraw.Draw(sh)
    for p in([(176,8),(190,4),(202,12),(202,34),(188,36),(178,24)],[(190,100),(204,92),(204,126),(194,122),(184,112)],[(197,44),(204,42),(204,72),(196,66)]): sd.polygon(P(rough(p,int(p[0][1]),1.4,5)),fill=120)
    if isle:
        for nm,(e,_,_) in WIND.IS.items(): sd.polygon(P([(SQ[0]-(x-WIND.HOLE[0]),SQ[1]-(y-WIND.HOLE[1])) for x,y in e]),fill=92)
        u,v=SQ; sd.ellipse(P([(u-11,v-11),(u+11,v+11)]),fill=0)
    m.paste((40,46,66),(0,0),sh.filter(ImageFilter.GaussianBlur(9)))
    # sand coming down from the edges of those islands
    fall=L(); e=ImageDraw.Draw(fall); r=random.Random(8)
    for x,y,w,h_ in((186,14,5,40),(193,26,4,36),(179,30,3,26),(197,84,4,30)):
        for i in range(int(w*5)): u=x+r.uniform(-w/2,w/2); v=y+r.uniform(0,5); e.line(P([(u,v),(u+r.uniform(-.5,.5),v+h_*r.uniform(.6,1))]),fill=r.randint(120,230),width=3)
    m.paste((255,240,198),(0,0),fall.filter(ImageFilter.GaussianBlur(2))); d=ImageDraw.Draw(m)
    # lanterns, lit as soon as the shadow comes over
    if st in('both','after'):
        gl=Image.new('RGB',SZ); e=ImageDraw.Draw(gl); Q=[(123+s*2.4,y) for y in range(24,126,7) for s in(-1,1)]+[(x,65.6+s*2.4) for x in range(136,160,7) for s in(-1,1)]
        for x,y in Q: e.ellipse(P([(x-3.4,y-3.4),(x+3.4,y+3.4)]),fill=(112,74,24))
        m=ImageChops.screen(m,gl.filter(ImageFilter.GaussianBlur(18))); d=ImageDraw.Draw(m); [dot(x,y,.4,(255,226,140),(150,96,40),2) for x,y in Q]
    # masts last: nothing stands higher. With the island, their ropes go up to the hole
    for x,y in MASTS:
        if isle: u=math.atan2(y-SQ[1],x-SQ[0]); d.line(P([(x,y),(SQ[0]+11*math.cos(u),SQ[1]+11*math.sin(u))]),fill=(70,52,40),width=7); d.line(P([(x,y),(SQ[0]+11*math.cos(u),SQ[1]+11*math.sin(u))]),fill=(226,206,160),width=3)
        d.line(P([(x,y),(x+6,y+7)]),fill=mix(m.getpixel((int((x+4)*S),int((y+5)*S))),(60,46,40),.4),width=9); dot(x,y,1.7,(132,92,60),w=4); dot(x,y,.8,(206,170,112),None); [d.line(P([(x+1.7*math.cos(v),y+1.7*math.sin(v)),(x+3*math.cos(v),y+3*math.sin(v))]),fill=(84,60,44),width=5) for v in(.8,2.4,3.9,5.5)]
    if isle:
        for i in range(4): u=i*1.57+.6; x,y=SQ[0]+5.4*math.cos(u),SQ[1]+5.4*math.sin(u); d.line(P([(x,y),(SQ[0]+10.6*math.cos(u),SQ[1]+10.6*math.sin(u))]),fill=(226,206,160),width=3); dot(x,y,1.7,(196,146,88),w=4); [d.line(P([(x-1.3,y+v),(x+1.3,y+v)]),fill=(138,96,58),width=3) for v in(-.6,0,.6)]
    return m
def wind():                                                                # only its outline: the file draws as it is read, so stop it there
    src=open(HERE+'viento.py',encoding='utf-8').read().split('\ndef towers()')[0]; n={}; exec(src,n); return type('W',(),{'IS':n['IS'],'HOLE':n['HOLE']})
WIND=wind()
if __name__=='__main__':
    m=draw('nobody')
    if CLEAN: m.save(sys.argv[1]); sys.exit()
    d=ImageDraw.Draw(m)
    for x,y in((12,90),(54,16),(22,160),(100,128),(136,118),(186,128),(166,20),(130,58),(192,168)): d.ellipse(P([(x-1.3,y-1.3),(x+1.3,y+1.3)]),fill=(140,40,40),outline='white',width=3)
    im=Image.new('RGB',(X0+SZ[0]+900,Y0+SZ[1]+40),(252,244,228)); im.paste(m,(X0,Y0)); d=ImageDraw.Draw(im); d.rectangle([X0,Y0,X0+SZ[0],Y0+SZ[1]],outline=(66,48,38),width=6); d.text((X0,16),'La feria, un día cualquiera: sin nadie',font=F(50),fill=INK)
    def N(x,y,t): X,Y=X0+x*S,Y0+y*S; d.ellipse([X-25,Y-25,X+25,Y+25],fill=(166,28,34),outline='white',width=4); d.text((X,Y-2),t,font=F(30),fill='white',anchor='mm')
    for q in((84,62,'1'),(123,76,'2'),(151,36.5,'3'),(108,84,'4'),(166,49,'5'),(186,80,'6'),(165,97,'7'),(193,102,'8'),(163,29,'9'),(28,40,'10'),(166,158,'11')): N(*q)
    def B(x,y,t,a='mm'): X,Y=X0+x*S,Y0+y*S; b=d.textbbox((X,Y),t,font=F(27),anchor=a); d.rectangle([b[0]-10,b[1]-8,b[2]+10,b[3]+10],fill=(252,246,228),outline=(92,70,48),width=2); d.text((X,Y),t,font=F(27),fill=INK,anchor=a)
    B(46,170,'A la ciudad del fuego','lm'); B(197,136,'A la ciudad de la arena','rm'); B(150,5,'A la costa de los pozos','rm'); B(3,30,'A las tierras del acero','lm'); B(3,127,'Por aquí se va, al túnel','lm'); B(197,119,'A los desterrados','rm')
    X=X0+SZ[0]+70; Y=Y0+10
    for i,(a,b) in enumerate((('Las rodadas','Aquí se para la ciudad de acero. Cabe justa'),('La plaza de las cestas','El hueco de la isla queda justo encima'),('Los postes','Cinco. Al más alto se sube: vista de frente'),('La calle larga','Los puestos, cerrados con tablas'),('El toldo','Enorme, remendado y demasiado tenso'),('La lluvia de arena','Cae sin parar, y ha hecho la duna'),('La torre caída','Cayó de arriba. Boca abajo, medio enterrada'),('Las pisadas','Por aquí se los lleva, de noche'),('El pozo ciego','Lo cegó el peso de la ciudad de acero'),('El taller de las orugas','Aquí las cambia: las viejas se quedan'),('El campo de los viajeros','Odo y los del teatro, los días de feria'))):
        d.ellipse([X-27,Y,X+27,Y+54],fill=(166,28,34),outline='white',width=3); d.text((X,Y+25),str(i+1),font=F(29),fill='white',anchor='mm'); d.text((X+48,Y-8),a,font=F(35),fill=INK); d.text((X+48,Y+38),b,font=F(28),fill=(96,80,66)); Y+=108
    d.ellipse([X-11,Y+12,X+11,Y+34],fill=(140,40,40),outline='white',width=3); d.text((X+48,Y),'Criaturas. Los días de feria se apartan',font=F(30),fill=INK)
    im.save(sys.argv[1],quality=90); print(im.size)
    if len(sys.argv)>2:
        w,h=SZ; G=50; im=Image.new('RGB',(2*w+3*G,2*(h+150)+110),(252,244,228)); d=ImageDraw.Draw(im); d.text((G,16),'La feria, según quién haya llegado',font=F(64),fill=INK)
        for i,(st,a,b) in enumerate((('steel','Solo la ciudad de acero','Media feria: herramientas, vapor y los puestos de su lado'),('isle','Solo la isla','Todo a la sombra. Bajan las cuerdas, y casi nadie más'),('both','Las dos: la feria','Abre todo. Las cestas suben y bajan, y acampan Odo y los del teatro'),('after','Si la ciudad de acero deja de andar','Vienen sus carros en su lugar. Más pequeña, pero sigue'))):
            x,y=G+(i%2)*(w+G),120+(i//2)*(h+150); im.paste(draw(st),(x,y)); d.rectangle([x,y,x+w,y+h],outline=(66,48,38),width=6); d.text((x,y+h+8),a,font=F(50),fill=INK); d.text((x,y+h+70),b,font=F(38),fill=(96,80,66))
        im.save(sys.argv[2],quality=86); print(im.size)
