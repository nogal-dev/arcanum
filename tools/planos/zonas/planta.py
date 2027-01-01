"""The city of plant, from above: python tools/planos/zonas/planta.py <out.jpg>   (CLEAN=1: no numbers, labels or frame, with its crown on)
One square is 1.5 m. The great tree is 75 m through the trunk and 400 across the crown, and ordinary trees grow under it.
It is city only round the trunk, on the near part of the limbs and along the limb to the port; the rest is wild forest, and where the lanterns end the wild begins."""
import sys,os,math,random
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
MW,MH,S=330,260,7; SZ=(MW*S,MH*S); CLEAN=os.environ.get('CLEAN')
F=lambda s:ImageFont.truetype('C:/Windows/Fonts/seguisb.ttf',s) if s<40 else ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',s)
INK=(40,34,30); mix=lambda a,b,t:tuple(int(x+(y-x)*t) for x,y in zip(a,b)); P=lambda q:[(x*S,y*S) for x,y in q]; L=lambda:Image.new('L',SZ)
def sm(p,n=14):                                                            # a smooth line through its points
    o=[]; q=[p[0]]+list(p)+[p[-1]]
    for a,b,c,d in zip(q,q[1:],q[2:],q[3:]):
        for k in range(n): t=k/n; o.append(tuple(.5*(2*b[i]+(c[i]-a[i])*t+(2*a[i]-5*b[i]+4*c[i]-d[i])*t*t+(3*b[i]-a[i]-3*c[i]+d[i])*t**3) for i in(0,1)))
    return o+[p[-1]]
def blob(x,y,r,g,n=18,k=.16): return [(x+r*(1+g.uniform(-k,k))*math.cos(a*2*math.pi/n),y+r*(1+g.uniform(-k,k))*math.sin(a*2*math.pi/n)) for a in range(n)]
def inside(x,y,q):
    c=False
    for (a,b),(e,f) in zip(q,q[1:]+q[:1]):
        if (b>y)!=(f>y) and x<(e-a)*(y-b)/(f-b)+a: c=not c
    return c
TREE=(180,118); COAST=[(-4,238),(30,241),(62,236),(96,240),(130,236),(160,239),(186,235),(214,238),(246,233),(280,238),(306,232),(334,236)]
# what the crown covers: nothing round about it, longest to the south-east and the west
CROWN=sm([(54,112),(66,82),(92,66),(112,34),(150,24),(186,34),(214,20),(250,30),(272,54),(306,72),(316,108),(300,138),(308,170),(280,204),(244,206),(222,226),(184,218),(158,228),(126,212),(112,188),(84,186),(62,158),(66,134),(54,112)],10)
# the low limbs, which rest on the tree's own children and are the avenues: points, width at the trunk and at the tip
MAIN=[([(184,136),(176,158),(190,182),(180,206),(188,231)],11,4),([(160,112),(138,124),(118,112),(96,128),(70,140)],10,4),([(196,104),(222,92),(236,68),(266,62)],9,3),([(200,126),(226,142),(252,134),(276,150),(302,140)],9,3)]
ROOTS=[([(166,104),(146,88),(126,90),(108,80),(92,84)],15),([(186,98),(192,76),(184,56),(196,40)],14),([(166,134),(150,152),(148,172),(132,190)],15),([(198,134),(212,152),(210,170),(226,186)],13),([(202,112),(230,112),(250,104),(276,106)],12)]
RIVER=[(199,140),(204,158),(200,178),(212,198),(206,216),(212,242)]; PATHS=[([(-4,150),(24,152),(48,147),(70,141),(96,146),(126,148),(150,138)],2.4),([(70,141),(62,118),(74,96),(96,62),(118,50)],1.7),([(126,148),(118,172),(108,182)],1.7),([(108,182),(136,206),(162,218),(184,230)],1.7),([(212,198),(232,200),(252,188)],1.7),([(252,188),(276,172),(300,142),(334,128)],2),([(300,142),(290,112),(262,88),(252,90)],1.7),([(118,50),(150,40),(158,62)],1.7),([(184,230),(206,222),(232,200)],1.7)]
# where the sun gets through, and so where anything can be grown to eat
TOWN=[(158,62,11),(218,62,9),(122,172,10),(238,174,11)]; WILD=[(100,200,11),(284,196,13),(90,104,7),(286,94,8)]; SUN=TOWN+WILD; LOST=(284,196)   # the city's own, and the wild's; LOST: what was once an orchard
FALLEN=[(88,44),(104,38),(124,42),(146,34)]; NURSERY=(132,68)
def dist(x,y,pts): return min(math.dist((x,y),p) for p in pts)
LIMB=[(sm(p),a,b) for p,a,b in MAIN]; RT=[(sm(p),w) for p,w in ROOTS]; RV=sm(RIVER); PT=[(sm(p),w) for p,w in PATHS]
def grow():                                                                # the limbs fork as they please, never evenly
    g=random.Random(11); tw=[]; nodes=[]; allp=[q for l,_,_ in LIMB for q in l]
    def put(x,y,r): nodes.append((x,y,r))
    for l,a,b in LIMB:
        side=g.choice((-1,1)); i=int(len(l)*.24)
        while i<len(l)*.9:
            x,y=l[i]; u,v=l[min(i+3,len(l)-1)]; t=math.atan2(v-y,u-x)
            for s in((side,) if g.random()<.4 else (side,-side)):
                for _ in range(24):
                    an=t+s*g.uniform(.6,1.25); ln=g.uniform(15,31); bend=g.uniform(-.5,.5); m=(x+ln*.5*math.cos(an),y+ln*.5*math.sin(an)); e=(m[0]+ln*.5*math.cos(an+bend),m[1]+ln*.5*math.sin(an+bend)); far=allp if ln>12 else []
                    if inside(*e,CROWN) and math.dist(e,(168,230))>18 and math.dist(e,TREE)>34 and min((math.dist(e,n[:2]) for n in nodes),default=99)>12 and min(math.dist(e,q) for q in allp)>8.5 and min((math.dist(m,q) for w_,_,_ in tw for q in w_),default=99)>4.5:
                        q=sm([(x,y),m,e],10); tw.append((q,b*.95,1.6)); put(*e,g.uniform(6,8.2))
                        if g.random()<.75:
                            a2=an+g.choice((-1,1))*g.uniform(.7,1.1); z=(m[0]+12*math.cos(a2),m[1]+12*math.sin(a2))
                            if inside(*z,CROWN) and math.dist(z,TREE)>34 and min(math.dist(z,n[:2]) for n in nodes)>12 and min(math.dist(z,q2) for q2 in allp)>7: tw.append((sm([m,((m[0]+z[0])/2+1,(m[1]+z[1])/2+1),z],8),2.2,1.3)); put(*z,g.uniform(5,6.6))
                        break
            side=-side; i+=g.randint(5,8)
    return tw,nodes
TWIG,NODES=grow()
def town(x,y):                                                             # is this still the city?
    a=math.atan2(y-TREE[1],x-TREE[0]); return math.dist((x,y),TREE)<66+8*math.sin(2*a+1)+5*math.sin(3*a) or y>150 and dist(x,y,LIMB[0][0])<30
def draw(st='mid'):
    # mid: as you see it from the avenues, with the crown taken off; low: from the ground, with the limbs gone too; top: with its crown on
    g=random.Random(3); m=Image.new('RGB',SZ,(112,140,74)); d=ImageDraw.Draw(m)
    for _ in range(1500): x,y,r=g.uniform(0,MW),g.uniform(0,MH),g.uniform(2,7); d.polygon(P(blob(x,y,r,g,9)),fill=mix((112,140,74),g.choice(((92,122,62),(134,156,84),(122,132,76))),.5))
    # the cleared land in the west, which was forest sixty years ago
    bare=[(-4,-4),(60,-4),(50,20),(56,48),(46,74),(54,100),(50,126),(58,146),(50,170),(56,196),(48,220),(54,262),(-4,262)]; bl=L(); ImageDraw.Draw(bl).polygon(P(sm(bare)),fill=255); bl=bl.filter(ImageFilter.GaussianBlur(14)); br=Image.new('RGB',SZ,(176,158,112)); bd=ImageDraw.Draw(br)
    for _ in range(420): x,y,r=g.uniform(0,64),g.uniform(0,MH),g.uniform(1,4); bd.polygon(P(blob(x,y,r,g,8)),fill=mix((176,158,112),g.choice(((150,146,96),(196,176,130),(158,136,94))),.55))
    m.paste(br,(0,0),bl); d=ImageDraw.Draw(m)
    for c,e,sg in((COAST,[(334,270),(-4,270)],1),):
        for o,col in((-3.4,(206,190,140)),(0,(120,170,176)),(3,(84,140,164)),(8,(62,114,150))): d.polygon(P([(x,y+o*sg) for x,y in sm(c)]+e),fill=col)
    for p,w in PT:
        for x,y in p: d.ellipse(P([(x-w/2-.3,y-w/2-.3),(x+w/2+.3,y+w/2+.3)]),fill=(138,112,70))
        for a,b in zip(p,p[1:]): d.line(P([a,b]),fill=(186,158,104),width=int(w*S))
    d.line(P(RV),fill=(72,96,70),width=int(5*S),joint='curve'); d.line(P(RV),fill=(98,160,170),width=int(3.8*S),joint='curve'); d.line(P(RV),fill=(150,200,200),width=6,joint='curve')
    for x,y in((203,165),(209,207)): d.polygon(P([(x-4,y-1.2),(x+4,y-1.2),(x+4,y+1.2),(x-4,y+1.2)]),fill=(150,112,70),outline=(70,48,30),width=3)
    shade=(18,38,44)
    # clearings: orchards in strips, never tidy, and round doors in little mounds
    homes=[]
    for k,(cx,cy,r) in enumerate(SUN):
        q=blob(cx,cy,r,g,22,.14); d.polygon(P(q),fill=(158,182,88)); t=g.uniform(-.6,.6)
        lost=(cx,cy)==LOST
        for _ in range(0 if k>=len(TOWN) and not lost else int(r*1.5)):
            x,y=cx+g.uniform(-.62,.62)*r,cy+g.uniform(-.62,.62)*r; w,h=g.uniform(3.4,5.4),g.uniform(2.2,3.2); col=(122,150,80) if lost else g.choice(((206,148,60),(150,60,70),(98,140,54),(214,190,90),(120,156,70)))
            if all(math.dist((x,y),z[:2])>5 for z in homes[-40:]) and math.dist((x,y),(cx,cy))<r*.72:
                homes.append((x,y,0)); rot=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t)); d.polygon(P([rot(-w/2,-h/2),rot(w/2,-h/2),rot(w/2,h/2),rot(-w/2,h/2)]),fill=(132,140,84) if lost else (112,80,52))
                for j in range(3): v=-h/2+(j+.5)*h/3; d.line(P([rot(-w/2+.3,v),rot(w/2-.3,v)]),fill=col,width=5)
        if lost: [d.polygon(P(blob(cx+u,cy+v,2,g,9,.3)),fill=(126,136,96),outline=(80,84,62),width=3) for u,v in((-9,-5),(8,6),(3,-10))]      # mounds that fell in
        n=int(r*.72) if k<len(TOWN) else 0
        for j in range(n):
            a=j/n*6.28+g.uniform(-.25,.25); x,y=cx+r*g.uniform(.86,1.04)*math.cos(a),cy+r*g.uniform(.86,1.04)*math.sin(a)
            if dist(x,y,RV)>4.5 and all(dist(x,y,p)>2.8 for p,_ in PT): homes.append((x,y,1))
    for _ in range(900):                                                   # and more of them among the roots
        x,y=g.uniform(110,250),g.uniform(50,180)
        if sum(1 for z in homes if z[2])<62 and town(x,y) and math.dist((x,y),TREE)>36 and dist(x,y,RV)>5 and all(dist(x,y,p)>3.4 for p,_ in PT) and all(dist(x,y,p)>w*.5+3 for p,w in RT) and all(math.dist((x,y),z[:2])>6 for z in homes): homes.append((x,y,1))
    def mound(x,y,s=1):
        r=2.3*s; d.ellipse(P([(x-r+.5,y-r*.8+.9),(x+r+.5,y+r*.8+.9)]),fill=(62,84,48)); d.ellipse(P([(x-r,y-r*.8),(x+r,y+r*.8)]),fill=(116,158,68),outline=(56,84,40),width=3); d.ellipse(P([(x-r*.6,y-r*.6),(x+r*.3,y)]),fill=(146,184,88)); c=random.Random(int(x*31+y)).choice(((196,66,54),(62,116,150),(220,158,54))); d.ellipse(P([(x-.75,y+r*.32),(x+.75,y+r*.32+1.5)]),fill=c,outline=(60,40,28),width=2); d.rectangle(P([(x+r*.35,y-r*.7),(x+r*.35+.7,y-r*.2)]),fill=(150,92,66),outline=(70,44,34))
    for x,y,k in homes: k and mound(x,y)
    # the roots: as big as hills, and lived in
    def limb(p,a,b,col,ed,line,path=None,sh=None):
        n=len(p); W_=lambda i:a+(b-a)*i/(n-1)
        for i,(x,y) in enumerate(p): w=W_(i)/2+.5; d.ellipse(P([(x-w,y-w),(x+w,y+w)]),fill=ed)
        for o,f in((0,1),(-.16,.62)):
            for (x,y),(u,v),i in zip(p,p[1:],range(n)):
                for s in(0,.33,.66): X,Y=x+(u-x)*s,y+(v-y)*s; w=W_(i+s)/2*f; z=o*W_(i); d.ellipse(P([(X-w+z,Y-w+z),(X+w+z,Y+w+z)]),fill=col if f==1 else mix(col,(255,232,190),.14))
        for o in(-.3,.05,.34): d.line(P([(x-o*W_(i)*math.sin(ang(p,i)),y+o*W_(i)*math.cos(ang(p,i))) for i,(x,y) in enumerate(p)]),fill=line,width=3,joint='curve')
        if path: [d.line(P([p[i],p[i+1]]),fill=path,width=max(8,int(W_(i)*S*.42)),joint='curve') for i in range(n-1)]; [d.ellipse(P([(x-W_(i)*.2,y-W_(i)*.2),(x+W_(i)*.2,y+W_(i)*.2)]),fill=path) for i,(x,y) in enumerate(p)]
    ang=lambda p,i:math.atan2(p[min(i+1,len(p)-1)][1]-p[max(i-1,0)][1],p[min(i+1,len(p)-1)][0]-p[max(i-1,0)][0])
    for p,w in RT: limb(p,w,2.2,(126,98,70),(62,48,38),(92,70,52))
    for p,w in RT:
        for i in range(9,len(p)-8,8):
            s=1 if i%16==9 else -1; a=ang(p,i); k=(w+(2.2-w)*i/len(p))*.36; x,y=p[i][0]-s*k*math.sin(a),p[i][1]+s*k*math.cos(a); c=((196,66,54),(62,116,150),(220,158,54))[i//8%3]; d.ellipse(P([(x-1,y-1),(x+1,y+1)]),fill=c,outline=(50,34,26),width=3); d.ellipse(P([(x+1.5,y-.5),(x+2.5,y+.5)]),fill=(255,222,130),outline=(50,34,26),width=2)
    fl=sm(FALLEN); d.polygon(P(blob(118,44,20,g,22,.1)),fill=mix((112,140,74),(158,182,88),.5)); limb(fl,9,7,(190,176,150),(84,74,64),(150,138,118),(140,118,92))
    for i in range(3,len(fl)-2,6): x,y=fl[i]; d.ellipse(P([(x-1,y+2.6),(x+1,y+4.4)]),fill=(240,196,100),outline=(60,46,36),width=3); d.ellipse(P([(x+1.4,y-4.6),(x+4,y-2.6)]),fill=(206,92,70),outline=(90,40,36),width=2)
    # the nursery: houses still growing
    nx,ny=NURSERY; d.polygon(P(blob(nx,ny,11,g,20,.1)),fill=(142,172,84))
    for j in range(17):
        x,y=nx+g.uniform(-8.5,8.5),ny+g.uniform(-8,8); r=g.uniform(.9,2.1); d.ellipse(P([(x-r+.4,y-r+.7),(x+r+.4,y+r+.7)]),fill=(74,98,50)); d.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=(178,204,104),outline=(70,104,46),width=3); d.ellipse(P([(x-r*.45,y-r*.45),(x+r*.45,y+r*.45)]),fill=(232,214,150))
    # forest: ordinary trees, fifteen to twenty-five metres tall
    def tree(x,y,r,c,f=1):
        q=blob(x,y,r,g,12,.13); d.polygon(P([(a+.7,b+1.2) for a,b in q]),fill=(34,52,40)); d.polygon(P(q),fill=c,outline=mix(c,(10,24,18),.45)); d.polygon(P(blob(x-r*.24,y-r*.28,r*.55,g,9,.15)),fill=mix(c,(214,228,140),.22))
    keep=[(x,y,r*1.12) for x,y,r in SUN]+[(118,42,19),(nx,ny,12),(*TREE,34),(188,232,12)]+[(x,y,3.4) for x,y,k_ in homes if k_]; T=[]
    for _ in range(9500):
        x,y=g.uniform(46,MW+2),g.uniform(-2,236); r=g.uniform(2,3.2)*(1.35 if x>316 else 1)
        if x<62 and not inside(x,y,CROWN) and g.random()<(62-x)/16: continue
        if any(math.dist((x,y),k[:2])<k[2]+r*.5 for k in keep) or dist(x,y,RV)<r+2: continue
        if any(dist(x,y,p)<w/2+r*.8 for p,w in PT) or any(dist(x,y,p)<w*.45+r*.5 for p,w in RT): continue
        if not(y<232) or any(abs(x-t[0])<9 and math.dist((x,y),t[:2])<(r+t[2])*.86 for t in T): continue
        T.append((x,y,r))
    for x,y,r in sorted(T,key=lambda t:t[1]): tree(x,y,r,mix((62,104,58),g.choice(((88,128,62),(46,84,58),(110,138,66))),g.random()*.8) if x<316 else mix((34,66,48),(52,84,46),g.random()))
    # stumps: grey and old far out, freshly cut beside the trees
    for _ in range(350):
        x,y=g.uniform(1,56),g.uniform(2,232)
        if inside(x,y,bare) and abs(y-150)>5 and math.dist((x,y),(23,190))>17 and not(4<x<42 and 130<y<146): t=max(0,min(1,(x-14)/36)); r=g.uniform(.8,1.25); d.ellipse(P([(x-r+.3,y-r+.5),(x+r+.3,y+r+.5)]),fill=(112,98,72)); d.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=mix((142,136,126),(226,172,104),t),outline=mix((92,88,82),(120,78,44),t),width=3); d.ellipse(P([(x-r*.4,y-r*.4),(x+r*.4,y+r*.4)]),outline=mix((110,104,98),(176,122,70),t),width=2)
    # the loggers, the travellers' field
    def hut(x,y,w,h,c,t=0): 
        q=[(-w/2,-h/2),(w/2,-h/2),(w/2,h/2),(-w/2,h/2)]; R_=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t)); d.polygon(P([(a+.7,b+1.2) for a,b in map(lambda z:R_(*z),q)]),fill=(104,90,66)); d.polygon(P([R_(*z) for z in q]),fill=mix(c,(30,20,16),.28),outline=(60,42,30),width=3); d.polygon(P([R_(-w/2+.2,0),R_(w/2-.2,0),R_(w/2-.2,h/2-.2),R_(-w/2+.2,h/2-.2)]),fill=c); d.line(P([R_(-w/2,0),R_(w/2,0)]),fill=(66,44,30),width=3)
    d.polygon(P(blob(23,190,14,g,20,.1)),fill=(190,164,116))
    for x,y,w,h,t in((14,180,6,5,.2),(25,177,6,5,-.1),(34,183,5,4.4,.5),(12,191,5.4,4.6,-.3),(13,201,6,5,.15),(24,203,6.4,5,0),(34,197,5.4,4.6,-.4),(36,206,5,4.2,.2)): hut(x,y,w,h,(156,108,66),t)
    hut(24,190,10,6.4,(132,96,70),.05)
    for x,y in((38,172),(41,176),(8,172),(42,190)): [d.rectangle(P([(x-2.6,y+j*.9),(x+2.6,y+j*.9+.8)]),fill=(212,162,98),outline=(104,68,40),width=2) for j in range(4)]
    d.polygon(P([(4,133),(40,131),(41,143),(5,145)]),fill=(200,178,128))
    for i in range(5): d.rectangle(P([(6+i*7,135),(10.6+i*7,138.4)]),fill=((214,200,170),(178,84,58),(70,126,122))[i%3],outline=(60,42,32),width=3)
    # the port: three jetties, and ships
    hull=lambda x,y,l,w,t:[(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t)) for u,v in((-l/2,0),(-l*.3,-w/2),(l*.2,-w/2),(l/2,0),(l*.2,w/2),(-l*.3,w/2))]
    for x in(176,190,204): d.rectangle(P([(x-.9,234),(x+.9,249)]),fill=(160,120,76),outline=(70,48,32),width=3)
    for x,y,l,t,c in((181.5,244,13,1.57,(226,214,170)),(196,246,15,1.57,(150,190,110)),(222,250,11,.3,(206,110,76))): d.polygon(P(hull(x,y,l,4.6,t)),fill=(132,92,58),outline=(58,38,28),width=4); d.polygon(P(hull(x,y,l*.5,6,t+1.57)),fill=c,outline=(90,76,60),width=3)
    d.rectangle(P([(29,232),(31,248)]),fill=(160,120,76),outline=(70,48,32),width=3); d.polygon(P(hull(36,244,13,5,1.57)),fill=(132,92,58),outline=(58,38,28),width=4); [d.rectangle(P([(34.4,239.6+j*1.5),(37.6,240.7+j*1.5)]),fill=(212,162,98),outline=(104,68,40),width=2) for j in range(6)]     # the timber goes out by sea
    for x,y,c in((170,230,(168,128,76)),(197,229,(150,112,72)),(204,231,(168,128,76)),(168,224,(140,104,70))): hut(x,y,6,4.6,c)
    d.polygon(P(blob(199,139,3.4,g,14,.1)),fill=(104,176,180),outline=(70,90,70),width=3)
    # the shade of the crown over all that is under it, and the sun in the clearings
    cm=L(); ImageDraw.Draw(cm).polygon(P(CROWN),fill=255); cm=cm.filter(ImageFilter.GaussianBlur(26)); sun=L(); sd=ImageDraw.Draw(sun)
    for x,y,r in SUN+[(nx,ny,10)]: sd.ellipse(P([(x-r*1.05,y-r*1.05),(x+r*1.05,y+r*1.05)]),fill=255)
    sun=sun.filter(ImageFilter.GaussianBlur(16)); dark=ImageChops.subtract(cm,sun); k=.5 if st=='low' else .58; m=Image.composite(Image.blend(m,Image.new('RGB',SZ,shade),k),m,dark); m=Image.composite(ImageChops.add(m,Image.new('RGB',SZ,(26,20,0))),m,ImageChops.multiply(sun,cm)); d=ImageDraw.Draw(m)
    if st=='low':                                                          # lanterns, where there is no sun
        gl=Image.new('RGB',SZ); gd=ImageDraw.Draw(gl); pts=[(x,y+1.6) for x,y,k_ in homes if k_]+[p[i] for p,w in RT for i in range(9,len(p)-8,8)]+[p[i] for p,_ in PT for i in range(0,len(p),9) if town(*p[i])]
        for x,y in pts: gd.ellipse(P([(x-3,y-3),(x+3,y+3)]),fill=(150,104,40))
        m=ImageChops.screen(m,gl.filter(ImageFilter.GaussianBlur(12))); d=ImageDraw.Draw(m)
    def trunk():
        d=ImageDraw.Draw(m)                                                # three trunks plaited into one
        x0,y0=TREE; e=L(); ed=ImageDraw.Draw(e); ed.ellipse(P([(x0-24,y0-20),(x0+32,y0+34)]),fill=150); m.paste((16,28,26),(0,0),e.filter(ImageFilter.GaussianBlur(22)))
        for a in(4.7,2.6,.5):                                              # bark that winds as it climbs, and the dark of the height in the middle: a living tree, not a stump
            x,y=x0+11.5*math.cos(a),y0+11.5*math.sin(a); rr=random.Random(int(a*9)); d.polygon(P(blob(x,y,14.8,rr,30,.05)),fill=(140,102,68),outline=(44,30,24),width=7); n=30
            for k in range(n):
                t0=k*6.283/n+rr.uniform(-.06,.06); q=[(x+u*math.cos(t0+(14-u)*.085),y+u*math.sin(t0+(14-u)*.085)) for u in(14,11.5,9,6.5,4,2)]; c=mix((132,96,66),rr.choice(((96,68,48),(168,126,84),(118,84,58))),.7)
                for w,(b_,c_) in enumerate(zip(q,q[1:])): d.line(P([b_,c_]),fill=mix(c,(52,40,34),w*.17),width=max(3,13-w*2))
            e=L(); ImageDraw.Draw(e).ellipse(P([(x-6,y-6),(x+6,y+6)]),fill=210); m.paste((40,32,30),(0,0),e.filter(ImageFilter.GaussianBlur(20))); d=ImageDraw.Draw(m)
    if st!='low':
        # shadows of what is up here fall on the forest below
        e=L(); ed=ImageDraw.Draw(e)
        for p,a,b in LIMB+TWIG: [ed.ellipse(P([(x-w+3.4,y-w+5.4),(x+w+3.4,y+w+5.4)]),fill=150) for i,(x,y) in enumerate(p) for w in((a+(b-a)*i/len(p))/2,)]
        for x,y,r in NODES: ed.ellipse(P([(x-r+3.4,y-r+5.4),(x+r+3.4,y+r+5.4)]),fill=150)
        m.paste((10,24,26),(0,0),e.filter(ImageFilter.GaussianBlur(9))); d=ImageDraw.Draw(m); g=random.Random(8); gl=Image.new('RGB',SZ); gd=ImageDraw.Draw(gl)
        for x,y,r in NODES: c=mix((96,146,70),(132,168,78),g.random()); d.polygon(P(blob(x,y,r,g,16,.14)),fill=c,outline=mix(c,(10,30,18),.5),width=4); [d.polygon(P(blob(x+g.uniform(-.5,.3)*r,y+g.uniform(-.5,.3)*r,r*.32,g,9,.2)),fill=mix(c,(220,232,140),.2)) for _ in range(4)]
        for p,a,b in TWIG: limb(p,a,b,(134,98,66),(56,38,28),(104,74,50),(190,154,106))
        for p,a,b in LIMB: limb(p,a,b,(134,98,66),(56,38,28),(104,74,50),(196,160,110))
        trunk(); d=ImageDraw.Draw(m)
        # the square on the trunk where the four avenues meet
        sq=sm([(160,136),(168,143),(184,145),(198,140),(207,128),(207,112),(202,101)],10); d.line(P(sq),fill=(56,38,28),width=int(7.4*S),joint='curve'); d.line(P(sq),fill=(196,160,110),width=int(6.4*S),joint='curve'); sq2=sm([(160,136),(153,126),(154,112)],10); d.line(P(sq2),fill=(56,38,28),width=int(6*S),joint='curve'); d.line(P(sq2),fill=(196,160,110),width=int(5*S),joint='curve')
        for i in range(4,len(sq)-3,6): x,y=sq[i]; c=((206,84,64),(232,190,84),(92,150,140))[i//6%3]; d.polygon(P(blob(x,y,1.7,g,8,.12)),fill=c,outline=(60,40,30),width=3)
        d.arc(P([(190,118),(204,132)]),190,350,fill=(240,200,90),width=12)
        # houses that were grown, not built: a bud, a folded leaf or a pod, hanging from its stem
        def pod(x,y,t,l,w,kind,c):
            R_=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t)); n=12
            q=[R_(l*k/n,w/2*math.sin(math.pi*(k/n)**(.72 if kind else .9))**.8) for k in range(n+1)]; q+=[R_(l*k/n,-w/2*math.sin(math.pi*(k/n)**(.72 if kind else .9))**.8) for k in range(n,-1,-1)]
            d.polygon(P([(a+.6,b+1) for a,b in q]),fill=(30,48,30)); d.polygon(P(q),fill=c,outline=mix(c,(20,30,16),.62),width=3)
            if kind==0: d.line(P([R_(0,0),R_(l,0)]),fill=mix(c,(255,255,220),.5),width=4); [d.line(P([R_(l*f,0),R_(l*(f+.14),s*w*.34)]),fill=mix(c,(255,255,220),.35),width=2) for f in(.2,.4,.6) for s in(-1,1)]
            elif kind==1: [d.line(P([R_(l*.06,0),R_(l*.5,s*w*.3),R_(l*.97,0)]),fill=mix(c,(70,40,40),.4),width=3,joint='curve') for s in(-1,1)]
            else: [d.ellipse(P([(a-.5,b-.5),(a+.5,b+.5)]),fill=(255,226,140)) for a,b in(R_(l*.3,0),R_(l*.52,0),R_(l*.72,0))]
            a,b=R_(l*.16,0); d.ellipse(P([(a-.62,b-.62),(a+.62,b+.62)]),fill=(255,220,128),outline=(70,46,28),width=2); gd.ellipse(P([(a-2.2,b-2.2),(a+2.2,b+2.2)]),fill=(110,80,26))
        # past the lanterns nobody lives: moss, saplings of its own, nests, and a house or two left empty
        def wild(x,y,r): d.polygon(P(blob(x,y,r,g,9,.28)),fill=mix((74,116,58),(112,142,66),g.random()),outline=(44,70,40),width=2)
        for p,a,b in LIMB+TWIG:
            for i in range(0,len(p),2):
                if not town(*p[i]) and g.random()<.62: w=(a+(b-a)*i/len(p))/2; wild(p[i][0]+g.uniform(-.7,.7)*w,p[i][1]+g.uniform(-.7,.7)*w,g.uniform(.7,1.7))
        far=[n_ for n_ in NODES if not town(*n_[:2])]; empty=sorted(far)[:1]+sorted(far)[-1:]
        for n_ in far:
            x,y,r=n_
            if n_ in empty: [pod(x+.9*math.cos(a),y+.9*math.sin(a),a,4.8,3,1,(150,146,126)) for a in(.6,2.9)]
            elif g.random()<.6: d.ellipse(P([(x-2.7,y-2.4),(x+2.7,y+2.6)]),fill=(112,82,54),outline=(54,38,28),width=5); d.ellipse(P([(x-1.6,y-1.4),(x+1.6,y+1.5)]),fill=(70,50,36)); [d.ellipse(P([(x+u-.6,y+v-.75),(x+u+.6,y+v+.75)]),fill=(226,232,214),outline=(96,104,96),width=2) for u,v in((-.6,0),(.6,-.1),(0,.7))]
            else: [wild(x+g.uniform(-3,3),y+g.uniform(-3,3),g.uniform(1,2)) for _ in range(5)]
        for p,_ in PT:
            for i in range(0,len(p),9):
                x,y=p[i]
                if town(x,y): gd.ellipse(P([(x-2,y-2),(x+2,y+2)]),fill=(80,54,16))
        COL=((196,208,120),(226,206,150),(214,150,120),(160,190,110),(232,222,186),(178,140,166)); near=[]
        for x,y,r in [n_ for n_ in NODES if town(*n_[:2])]:
            n=3 if r<6.4 else 4 if r<7.4 else 5; a0=g.uniform(0,6.28)
            for j in range(n): a=a0+j*6.28/n+g.uniform(-.2,.2); pod(x+.9*math.cos(a),y+.9*math.sin(a),a,g.uniform(4.2,5.6),g.uniform(2.7,3.5),g.randrange(3),g.choice(COL)); near.append((x,y))
        for p,a,b in LIMB:
            i=int(len(p)*.2)
            while i<len(p)-5:
                for s in(-1,1):
                    if town(*p[i]) and g.random()<.9:
                        t=ang(p,i)+s*1.57+g.uniform(-.3,.3); w=(a+(b-a)*i/len(p))/2; x,y=p[i][0]+w*math.cos(t),p[i][1]+w*math.sin(t); z=(x+5*math.cos(t),y+5*math.sin(t))
                        if all(min(math.dist(z,q) for q in t2[0])>3.4 for t2 in TWIG) and min(math.dist(z,n_[:2]) for n_ in NODES)>7 and math.dist(z,TREE)>33: pod(x,y,t,g.uniform(4.6,6.4),g.uniform(3,3.9),g.randrange(3),g.choice(COL))
                i+=g.randint(3,4)
        # the cartographer's, at the tip of the highest limb: a house that was growing by itself, finished with planks and sailcloth
        x,y=LIMB[2][0][-1]; d.polygon(P(blob(x+2,y,6.4,g,16,.14)),fill=(112,154,74),outline=(44,70,40),width=4); pod(x,y,-.05,9,6.6,0,(206,214,140)); hut(x+6,y+.4,3.6,4.6,(196,150,96),-.05); d.polygon(P([(x+2.4,y-3.4),(x+6,y-4.2),(x+6.4,y-1.4),(x+3,y-.8)]),fill=(236,226,198),outline=(96,80,60),width=3); d.line(P([(x+7,y-2.6),(x+10.6,y-5)]),fill=(214,170,80),width=8); gd.ellipse(P([(x-4,y-4),(x+9,y+5)]),fill=(120,86,30))
        for p,a,b in LIMB+TWIG:                                            # lantern fruit along the edges
            for i in [j for j in range(3,len(p)-1,3 if a>4 else 5) if town(*p[j])]: t=ang(p,i); w=(a+(b-a)*i/len(p))/2*(1 if i%2 else -1); x,y=p[i][0]-w*math.sin(t),p[i][1]+w*math.cos(t); d.ellipse(P([(x-.5,y-.5),(x+.5,y+.5)]),fill=(255,214,110),outline=(110,66,30),width=2); gd.ellipse(P([(x-2,y-2),(x+2,y+2)]),fill=(96,66,20))
        m=ImageChops.screen(m,gl.filter(ImageFilter.GaussianBlur(9))); d=ImageDraw.Draw(m)
    else:
        trunk(); d=ImageDraw.Draw(m); gh=m.copy(); hd=ImageDraw.Draw(gh)
        for p,a,b in LIMB+TWIG: [hd.ellipse(P([(x-w,y-w),(x+w,y+w)]),fill=(150,170,140)) for i,(x,y) in enumerate(p) for w in((a+(b-a)*i/len(p))/2,)]
        m=Image.blend(m,gh,.2); d=ImageDraw.Draw(m)
    if st=='top':                                                          # the crown itself: clumps as big as a square, and the nobles on top
        g=random.Random(21); e=L(); ImageDraw.Draw(e).polygon(P([(x+7,y+12) for x,y in CROWN]),fill=190); m.paste((14,32,32),(0,0),e.filter(ImageFilter.GaussianBlur(24))); d=ImageDraw.Draw(m); C=[]
        for _ in range(6000):
            x,y=g.uniform(50,320),g.uniform(18,230); r=g.uniform(8,15)
            if inside(x,y,CROWN) and all(math.dist((x,y),c[:2])>(r+c[2])*.47 for c in C) and all(math.dist((x,y),s[:2])>s[2]*.8+r*.72 for s in SUN): C.append((x,y,r))
        C.sort(key=lambda c:-math.dist(c[:2],(TREE[0]-6,TREE[1]-8)))
        for x,y,r in C:
            h=max(0,1-math.dist((x,y),TREE)/130); c=mix((44,98,62),(112,158,72),h*.8+g.uniform(0,.2)); q=blob(x,y,r,g,20,.1); d.polygon(P([(a+1.6,b+2.8) for a,b in q]),fill=(22,54,42)); d.polygon(P(q),fill=c,outline=mix(c,(10,34,24),.5),width=4)
            for _ in range(9): a=g.uniform(0,6.28); u=r*g.uniform(.1,.62); X,Y=x+u*math.cos(a)-r*.14,y+u*math.sin(a)-r*.16; d.polygon(P(blob(X,Y,r*g.uniform(.16,.26),g,9,.2)),fill=mix(c,(196,216,110),g.uniform(.12,.34)))
        for x,y,s in((176,106,1.5),(160,96,1),(196,96,1),(150,122,1),(206,124,1),(178,136,1),(226,104,.8),(128,108,.8),(204,76,.8),(146,74,.8),(238,138,.8),(196,162,.8)):
            for k in range(7): a=k*6.28/7; d.polygon(P([(x,y),(x+5.4*s*math.cos(a-.4),y+5.4*s*math.sin(a-.4)),(x+7*s*math.cos(a),y+7*s*math.sin(a)),(x+5.4*s*math.cos(a+.4),y+5.4*s*math.sin(a+.4))]),fill=(240,234,214) if k%2 else (222,212,188),outline=(120,110,86),width=3)
            d.ellipse(P([(x-2.4*s,y-2.4*s),(x+2.4*s,y+2.4*s)]),fill=(70,140,136),outline=(36,74,74),width=3); d.ellipse(P([(x-.8*s,y-.8*s),(x+.8*s,y+.8*s)]),fill=(244,206,100))
    return m
if CLEAN: draw('top').save(sys.argv[1]); sys.exit()
LIST=(('Eloreiddyn','Tres troncos trenzados, con casas dentro'),('La puerta de lo alto','La única subida a donde viven los nobles'),('La plaza del tronco','Aquí se cruzan todos, los de abajo y los de arriba'),('Las avenidas','Con casas solo cerca del tronco'),('Casas que crecieron','Nadie las construyó. Tardan años'),('El vivero','Casas aún pequeñas, con dueño esperando'),('Los huertos','Donde cae el sol. Arriba deciden qué se poda'),('Los montículos','Gnomos y medianos'),('Casas en las raíces','Cada raíz es una colina'),('La rama caída','Hueca: se cruza por dentro, y algo vive ahí'),('El manantial','Nace entre las raíces y no se seca'),('El puerto','Su rama es segura de punta a punta'),('La posada','Los de fuera no duermen arriba'),('La casa del cartógrafo','En la punta más alta, lo más cerca de la copa'),('Los leñadores','Su serrería, y el barco que se lleva la leña'),('Los tocones','Grises los viejos, claros los de ahora'),('El campo de los viajeros','Junto al camino'),('Hacia el bosque viejo','A la mazmorra, en la zona de al lado'),('Las puntas de las ramas','Sin farolillos ni casas: nidos, musgo y caza'),('El huerto abandonado','Antes la ciudad llegaba hasta aquí'))
if __name__=='__main__':
    m=draw('mid'); M=m.copy(); d=ImageDraw.Draw(m); cr=CROWN
    for i in range(0,len(cr)-1,2): d.line(P([cr[i],cr[i+1]]),fill=(244,240,206),width=6)
    X0,Y0=44,96; H2=680*MH//MW; im=Image.new('RGB',(X0+SZ[0]+790,Y0+SZ[1]+30+92+742*MH//MW+34),(252,246,228)); im.paste(m,(X0,Y0)); d=ImageDraw.Draw(im); d.rectangle([X0,Y0,X0+SZ[0],Y0+SZ[1]],outline=(66,48,38),width=6); d.text((X0,16),'La ciudad de Planta, a la altura de las avenidas',font=F(54),fill=INK)
    def Nn(x,y,t): X,Y=X0+x*S,Y0+y*S; d.ellipse([X-27,Y-27,X+27,Y+27],fill=(166,28,34),outline='white',width=4); d.text((X,Y-2),t,font=F(31),fill='white',anchor='mm')
    AT=((170,104),(206,119),(176,151),(122,122),(212,84),(132,68),(122,172),(150,76),(198,60),(118,52),(206,146),(190,252),(166,236),(283,60),(24,212),(30,60),(23,126),(318,124),(284,138),(284,196))
    for x,y in((76,30),(70,214),(310,40),(304,222),(262,24),(62,68),(100,82),(84,166),(108,204),(92,128),(252,58),(292,96),(262,112),(268,172),(296,147),(252,206),(128,216)): d.ellipse([X0+x*S-13,Y0+y*S-13,X0+x*S+13,Y0+y*S+13],fill=(170,40,40),outline='white',width=4)
    for i,(x,y) in enumerate(AT): Nn(x,y,str(i+1))
    def B(x,y,t,a='mm'): X,Y=X0+x*S,Y0+y*S; b=d.textbbox((X,Y),t,font=F(32),anchor=a); d.rectangle([b[0]-10,b[1]-8,b[2]+10,b[3]+10],fill=(252,246,228),outline=(92,70,48),width=2); d.text((X,Y),t,font=F(32),fill=INK,anchor=a)
    B(3,158,'A la capital','lm'); B(327,114,'Al bosque viejo','rm'); B(272,252,'Al golfo, en barco'); B(232,17,'Hasta aquí llega la copa')
    X=X0+SZ[0]+62; Y=Y0+16
    for i,(a,b) in enumerate(LIST):
        d.ellipse([X-28,Y,X+28,Y+56],fill=(166,28,34),outline='white',width=3); d.text((X,Y+26),str(i+1),font=F(30),fill='white',anchor='mm'); d.text((X+48,Y-9),a,font=F(36),fill=INK); d.text((X+48,Y+35),b,font=F(28),fill=(96,80,66)); Y+=112
    d.ellipse([X-13,Y+12,X+13,Y+38],fill=(170,40,40),outline='white',width=3); d.text((X+48,Y),'Criaturas',font=F(34),fill=INK)
    def put_(x,y,q,a,b=''): im.paste(q,(x,y+92)); d.rectangle([x,y+92,x+q.width,y+92+q.height],outline=(66,48,38),width=5); d.text((x,y),a,font=F(34),fill=INK); d.text((x,y+44),b,font=F(28),fill=(96,80,66))
    Y=Y0+SZ[1]+30; W=742; H=W*MH//MW
    put_(X0,Y,draw('top').resize((W,H),Image.LANCZOS),'Con la copa puesta','Así se ve desde el cielo. Las flores son de los nobles'); put_(X0+784,Y,draw('low').resize((W,H),Image.LANCZOS),'Abajo, en la sombra','La luz dice dónde vive gente')
    put_(X0+1568,Y,M.crop(tuple(int(v*S) for v in(214,108,284,108+70*MH/MW))).resize((W,H),Image.LANCZOS),'Donde se acaban los farolillos','A la izquierda, la ciudad. A la derecha, la caza')
    im.save(sys.argv[1],quality=90); print(im.size)
