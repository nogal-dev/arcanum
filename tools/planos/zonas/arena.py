# The city of sand: python tools/planos/zonas/arena.py out.jpg (CLEAN=1: no numbers, labels or frame)
import math,random,sys,os
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
CLEAN=bool(os.environ.get('CLEAN')); S=8; MW,MH=240,180; X0,Y0=40,90; SZ=(MW*S,MH*S)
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
def even(q,st=1.):                                                         # the same line with a point every square
    o=[q[0]]; r=0
    for a,b in zip(q,q[1:]):
        l=math.dist(a,b)
        if l==0: continue
        t=st-r
        while t<=l: o.append((a[0]+(b[0]-a[0])*t/l,a[1]+(b[1]-a[1])*t/l)); t+=st
        r=(r+l)%st
    return o
RIV=even(sm([(22,-8),(34,14),(58,26),(78,40),(80,60),(98,75),(126,72),(147,86),(146,106),(166,121),(196,118),(218,134),(248,146)],30)); N_=len(RIV)
def fr(s,o=0):                                                             # a point at s squares down the river and o to its left bank, and which way it runs there
    i=int(max(3,min(N_-4,s))); a,b=RIV[i-3],RIV[i+3]; t=math.atan2(b[1]-a[1],b[0]-a[0]); x,y=RIV[i]; return x+o*math.sin(t),y-o*math.cos(t),t
near=lambda x,y:min(range(N_),key=lambda i:math.dist(RIV[i],(x,y)))
WIDE=lambda s:4.4+.5*math.sin(s*.13)
ARCH=near(80.4,57); TOP=near(33,12)                                          # where the river leaves the nobles' wall, and where it comes in
WALL=[(20,14),(33,8),(52,8),(76,18),(97,33),(98,48),(90,56),(72,60),(56,55),(36,44),(24,32)]
WELLS=[(near(98,75)-9,1.9,'full'),(near(126,72),1.9,'full'),(near(146,106)-9,1.7,'low'),(near(166,121)+3,1.7,'dry'),(near(218,134)-3,1.6,'dry')]
BRIDGE=near(110,75)
ROADS=[([(-3,104),(16,102),(34,96),(54,88),(72,84),(90,85),(107,85)],2.4),([(196,-3),(190,18),(172,34),(154,46),(141,58),(126,64),(113,66)],2.2),([(110,-3),(112,20),(112,40),(112,56),(112,66)],1.8),([(224,142),(214,156),(208,170),(206,183)],1.6)]
RED,TEAL,OCH,LIME,PUR=(196,68,47),(42,138,140),(222,158,52),(240,228,200),(120,70,120); AD=[(206,164,108),(196,150,96),(214,176,122),(188,142,92),(204,158,112)]
MARKET=(95,93,17,9); INN=(41,83,13,10); GUILD=(129,53,8,7); HEAL=(155,72,6,5); DEBT=(82,69.5,7,5.5); TOWER=(120,103)
def draw(st='tied'):
    # tied: the bird is still chained; free: it rains and the nobles keep it behind a gate; all: the water is everybody's; sold: it will never rain again
    g=random.Random(8); m=Image.new('RGB',SZ); d=ImageDraw.Draw(m); G=[(222,197,143),(226,202,148),(231,209,156),(234,213,161)]
    for x in range(SZ[0]): t=min(2.99,x/SZ[0]*3); d.line([x,0,x,SZ[1]],fill=mix(G[int(t)],G[int(t)+1],t%1))
    for _ in range(360):
        x,y,r=g.uniform(0,MW),g.uniform(0,MH),g.uniform(4,11); c=m.getpixel((int(x*S)%SZ[0],int(y*S)%SZ[1])); d.ellipse(P([(x-r,y-r*.6),(x+r,y+r*.6)]),fill=mix(c,g.choice(((244,226,180),(206,176,122))),.22))
    m=m.filter(ImageFilter.GaussianBlur(18)); d=ImageDraw.Draw(m)
    for _ in range(520): x,y=g.uniform(0,MW),g.uniform(0,MH); w=g.uniform(2.5,5); d.arc(P([(x-w,y-1.3),(x+w,y+1.3)]),195,345,fill=(206,176,122),width=3)
    # what is taken: a coarse picture where every building leaves its mark
    occ=Image.new('L',(MW*4,MH*4)); od=ImageDraw.Draw(occ)
    def rect(x,y,w,h,t): c,s=math.cos(t),math.sin(t); return [(x+u*c-v*s,y+u*s+v*c) for u,v in((-w/2,-h/2),(w/2,-h/2),(w/2,h/2),(-w/2,h/2))]
    def taken(q):
        xs=[int(v[0]*4) for v in q]; ys=[int(v[1]*4) for v in q]; b=(min(xs),min(ys),max(xs)+1,max(ys)+1); k=Image.new('L',(b[2]-b[0],b[3]-b[1])); ImageDraw.Draw(k).polygon([(v[0]*4-b[0],v[1]*4-b[1]) for v in q],fill=255); return ImageChops.multiply(k,occ.crop(b)).getbbox() is not None
    mark=lambda q:od.polygon([(x*4,y*4) for x,y in q],fill=255)
    for s in range(N_): x,y=RIV[s]; r=WIDE(s)+1.5; od.ellipse([(x-r)*4,(y-r)*4,(x+r)*4,(y+r)*4],fill=255)
    # trodden earth under the town, and the roads
    a=L(); e=ImageDraw.Draw(a)
    for s in range(12,near(218,134)): x,y=RIV[s]; r=26 if s<near(196,118) else 19; e.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=255)
    m.paste((206,174,122),(0,0),a.filter(ImageFilter.GaussianBlur(50)).point(lambda v:v*200//255)); d=ImageDraw.Draw(m)
    for p,w in ROADS:
        for x,y in sm(p,40): d.ellipse(P([(x-w/2,y-w/2),(x+w/2,y+w/2)]),fill=(236,216,168))
        for x,y in sm(p,20): od.ellipse([(x-w/2-.8)*4,(y-w/2-.8)*4,(x+w/2+.8)*4,(y+w/2+.8)*4],fill=255)
    # the river's bed: two banks, dry mud, and whatever water there is this time
    for r_,c in((1.35,(150,112,74)),(1,(196,160,112)),(.72,(212,180,132))):
        for s in range(N_): x,y=RIV[s]; r=WIDE(s)*(r_ if r_<1.2 else 1)+(.9 if r_>1.2 else 0); d.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=c)
    for s in range(6,N_-6,2):
        for _ in range(2): o=g.uniform(-.8,.8)*WIDE(s); x,y,t=fr(s,o); u=g.uniform(0,3.1); l=g.uniform(.6,1.5); d.line(P([(x-l*math.cos(u),y-l*math.sin(u)),(x,y),(x+l*math.cos(u+.7),y+l*math.sin(u+.7))]),fill=(170,132,88),width=2)
    wet=lambda s:{'tied':0,'sold':0,'all':.86,'free':.9 if s<ARCH else max(0,.24-.0016*(s-ARCH))}[st]
    for k,c in((1.12,(150,140,104)),(1,(58,132,158)),(.62,(86,164,184))):
        for s in range(N_):
            w=wet(s)*WIDE(s)*k
            if w>0: x,y=RIV[s]; d.ellipse(P([(x-w,y-w),(x+w,y+w)]),fill=c)
    if st in('free','all'):
        for s in range(4,N_-4,7):
            w=wet(s)*WIDE(s)
            if w>2: x,y,t=fr(s,g.uniform(-.4,.4)*w); d.line(P([(x-1.4*math.cos(t),y-1.4*math.sin(t)),(x+1.4*math.cos(t),y+1.4*math.sin(t))]),fill=(176,216,222),width=3)
    def box(x,y,w,h,t,c,high=1.,edge=(70,46,32)):
        q=rect(x,y,w,h,t); d.polygon(P([(a_+.8*high,b_+1.1*high) for a_,b_ in q]),fill=(150,116,78)); d.polygon(P(q),fill=mix(c,(60,36,24),.22),outline=edge,width=3); d.polygon(P(rect(x,y,w-.8,h-.8,t)),fill=c)
    HOLES=[]
    def house(x,y,w,h,t,c,r,noble=False,dead=False):
        box(x,y,w,h,t,c); B=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t))
        if dead:
            u,v=r.uniform(-.2,.2)*w,r.uniform(-.2,.2)*h; d.polygon(P(rough(rect(*B(u,v),w*.55,h*.5,t),int(x*y),.3,1)),fill=(92,66,48),outline=(70,46,32)); return
        if noble:                                                          # a yard with water and green in the middle
            d.polygon(P(rect(x,y,w*.46,h*.42,t)),fill=(120,150,84),outline=(150,130,96),width=3); d.polygon(P(rect(x,y,w*.18,h*.16,t)),fill=(70,150,172),outline=(230,220,196),width=2)
        else:
            k=r.random()
            if k<.3: u=w*.24*r.choice((-1,1)); box(*B(u,0),w*.44,h*.86,t,mix(c,(255,240,210),.22),.45)
            elif k<.42: q=rect(*B(0,h*.1),w*.5,h*.36,t); d.polygon(P(q),fill=r.choice((RED,TEAL,OCH,LIME)),outline=(80,52,38),width=2)
        u,v=w*.27*r.choice((-1,1)),-h*.18; hx,hy=B(u,v); HOLES.append((hx,hy,t)); d.polygon(P(rect(hx,hy,1.25,1.25,t)),fill=mix(c,(255,244,216),.35),outline=(70,46,32),width=2); d.polygon(P(rect(hx,hy,.6,.6,t)),fill=(60,40,30))
        if not noble and r.random()<.07: hx,hy=B(-u,h*.15); box(hx,hy,1.5,1.5,t,(226,196,146),1.3); [d.line(P([(hx-.45+i*.45,hy-.45),(hx-.45+i*.45,hy+.45)]),fill=(80,54,40),width=2) for i in range(3)]
    def palm(x,y,r=1.5,dry=False):
        d.ellipse(P([(x-r*.7+.6,y-r*.5+.9),(x+r*.7+.6,y+r*.5+.9)]),fill=(168,136,92))
        for i in range(7): u=i*.9+x; c=((150,120,70),(168,138,84)) if dry else ((74,122,62),(98,148,74)); d.polygon(P([(x,y),(x+r*.7*math.cos(u-.24),y+r*.7*math.sin(u-.24)),(x+r*math.cos(u),y+r*math.sin(u)),(x+r*.7*math.cos(u+.24),y+r*.7*math.sin(u+.24))]),fill=c[i%2],outline=(52,72,40) if not dry else (110,84,50))
    # the buildings with a name, first of all: nothing else may stand on them
    for x,y,w,h in(MARKET,INN,GUILD,HEAL,DEBT,TOWER+(5,5)): mark(rect(x,y,w+2,h+2,0))
    iw=Image.new('L',(MW*4,MH*4)); ImageDraw.Draw(iw).polygon([(x*4,y*4) for x,y in WALL],fill=255); inn=iw.load(); edge=ImageChops.subtract(iw.filter(ImageFilter.MaxFilter(9)),iw.filter(ImageFilter.MinFilter(13))); occ.paste(255,(0,0),edge); od=ImageDraw.Draw(occ)
    END=near(222,136); STREETS=[near(98,75)-2,near(110,75),near(121,71),near(137,77),near(147,92),near(149,110),near(166,121)-3,near(180,121),near(196,118)]
    DEADS=near(190,119) if st=='tied' else near(150,112) if st=='sold' else near(212,130) if st=='free' else 999; lanes=[]; built=[]
    def rows(offs,s0,s1,wmin,wmax,dep,noble):
        for sd in(1,-1):
            for i,o in enumerate(offs):
                r=random.Random(int(o*10)+sd*77+noble*5); s=s0
                while s<s1:
                    w=r.uniform(wmin,wmax); x,y,t=fr(s+w/2,sd*(o+r.uniform(-.25,.25))); dp=dep*r.uniform(.9,1.08); ok=4<x<MW-4 and 4<y<MH-4
                    if ok and ((inn[int(x*4),int(y*4)]>0)!=noble): ok=False
                    if ok and not noble and any(abs(s+w/2-z)<w/2+1.1 for z in STREETS): ok=False
                    if ok and not noble and s>near(166,121) and i>(4 if s<near(196,118) else 1): ok=False
                    q=rect(x,y,w+(.0 if not noble else 1.6),dp+(.1 if not noble else 1.4),t)
                    if ok and not taken(q):
                        mark(rect(x,y,w-.1,dp,t)); built.append((x,y,w,dp,t,mix((246,238,218),(232,214,180),r.random()*.5) if noble else r.choice(AD),r.random(),noble,s)); s+=w*.7
                    else: s+=.35
    rows((10,19.4,28.8),TOP-4,ARCH-2,5.6,8.4,6.6,True); rows((8.4,14.6,19,25.2,29.6,35.8,40.2),ARCH+3,END,3.8,6.2,4.2,False)
    fill=random.Random(4)                                                  # and smaller ones wherever there is still room, with a way round them
    for _ in range(5000):
        s=fill.uniform(ARCH+3,END); sd=fill.choice((1,-1)); o=fill.uniform(8,40 if s<near(147,92) else 31 if s<near(196,118) else 18); w,h=fill.uniform(3.4,5),fill.uniform(3.2,4.2); x,y,t=fr(s,sd*o)
        if 9.9<o<13.2 or 20.7<o<23.6 or not(4<x<MW-4 and 4<y<MH-4) or inn[int(x*4),int(y*4)] or any(abs(s-z)<w/2+.9 for z in STREETS) or taken(rect(x,y,w+1.5,h+1.5,t)): continue
        mark(rect(x,y,w,h,t)); built.append((x,y,w,h,t,fill.choice(AD),fill.random(),False,s))
    # the streets under their awnings
    for b in sorted(built,key=lambda b:b[1]):
        x,y,w,h,t,c,k,no,s=b; r=random.Random(int(x*91+y*7)); dead=not no and (s>DEADS and k<(.9 if st=='sold' else .55)); house(x,y,w,h,t,mix(c,(150,122,90),.3) if dead else c,r,no,dead)
    for sd in(1,-1):
        for o in(11.5,22.1):
            r=random.Random(int(o)*sd)
            for s in range(ARCH+8,min(END,DEADS)-2,2):
                x,y,t=fr(s,sd*o)
                if r.random()<.2 or inn[int(max(0,min(MW-1,x))*4),int(max(0,min(MH-1,y))*4)] or not(5<x<MW-5 and 5<y<MH-5): continue
                q=rect(x,y,1.7,2.7,t); kk=occ.getpixel((int(x*4),int(y*4)))
                near_=sum(1 for b in built if math.dist(b[:2],(x,y))<5.2)
                if kk or near_<2: continue
                c=r.choice((RED,TEAL,OCH,LIME,RED,TEAL)); d.polygon(P([(u+.4,v+.6) for u,v in q]),fill=(160,126,84)); d.polygon(P(q),fill=c,outline=(70,46,36),width=2); z=rect(x,y,.45,2.6,t); d.polygon(P(z),fill=mix(c,(255,250,230),.45))
    # the nobles' great well: a square pit with stairs all round, down to the water
    wx,wy,wt=fr((TOP+ARCH)//2+2); lv={'tied':2.6,'free':6,'all':5.4,'sold':1.5}[st]
    for i in range(6): r=13-i*1.75; d.polygon(P(rect(wx,wy,r,r*.92,wt)),fill=mix((238,222,186),(148,112,78),i/5),outline=(108,78,54),width=3)
    for i in range(5):
        r=13-i*1.75
        for j in range(4):
            for u in(-.25,.25): a_=wt+j*math.pi/2; c_,s_=math.cos(a_),math.sin(a_); l=r/2*(.92 if j%2 else 1)-.45; x,y=wx+l*c_-u*r*s_,wy+l*s_+u*r*c_; d.polygon(P(rect(x,y,.7,1,a_)),fill=(250,238,206),outline=(140,104,72))
    d.polygon(P(rect(wx,wy,lv,lv*.92,wt)),fill=(58,132,158),outline=(60,60,60),width=3); d.polygon(P(rect(wx-lv*.12,wy-lv*.12,lv*.45,lv*.3,wt)),fill=(140,200,212))
    for s,o in((TOP+8,7),(TOP+16,-7.4),(ARCH-26,-7.2),(ARCH-20,7.2),(ARCH-12,6.8),(ARCH-9,-7),(TOP+22,7.2)): palm(*fr(s,o)[:2],1.9,st=='sold' and s%2==0)
    # wells in the bed, each in its raised ring of stone, and people waiting with their jars
    for i,(s,r,k) in enumerate(WELLS):
        x,y,t=fr(s); k={'tied':k,'sold':('low','dry','dry','dry','dry')[i],'free':'low' if k=='dry' else 'full','all':'full'}[st]
        d.ellipse(P([(x-r-1,y-r-.7),(x+r+1.3,y+r+1.4)]),fill=(150,114,76)); d.ellipse(P([(x-r-.8,y-r-.8),(x+r+.8,y+r+.8)]),fill=(226,206,166),outline=(80,56,40),width=4); d.ellipse(P([(x-r+.2,y-r+.2),(x+r-.2,y+r-.2)]),fill=(62,136,160) if k=='full' else (64,46,36),outline=(80,56,40),width=3)
        if k=='low': d.ellipse(P([(x-.6,y-.6),(x+.6,y+.6)]),fill=(62,136,160))
        if k=='full' and st!='all': x_,y_,_=fr(s,-r-1.6); d.rectangle(P([(x-r-2.2,y-.6),(x-r-.9,y+.6)]),fill=(140,40,44),outline=(60,30,26),width=2)
        if k!='dry' and i<3:
            for j in range((9,14,6)[i] if st in('tied','sold') else 2): a_,b_,_=fr(s+r+2+j*1.25,.9*math.sin(j*.8)); d.ellipse(P([(a_-.5,b_-.5),(a_+.5,b_+.5)]),fill=((206,150,96),(150,130,80),(226,190,140),(170,90,60))[j%4],outline=(56,38,30),width=2)
    # the old bridge, far too big for a river nobody under forty has seen
    x,y,t=fr(BRIDGE); t+=math.pi/2; l=16; d.polygon(P([(u+.7,v+1.3) for u,v in rect(x,y,l,4.2,t)]),fill=(140,106,72)); d.polygon(P(rect(x,y,l,4.2,t)),fill=(224,204,164),outline=(78,54,40),width=4)
    for i in range(1,13): u=-l/2+i*l/13; c_,s_=math.cos(t),math.sin(t); d.line(P([(x+u*c_-1.9*-s_*-1,y+u*s_+1.9*c_*-1),(x+u*c_-1.9*s_,y+u*s_+1.9*c_)]),fill=(188,162,120),width=2)
    for v in(-1.9,1.9): c_,s_=math.cos(t),math.sin(t); d.line(P([(x-l/2*c_-v*s_,y-l/2*s_+v*c_),(x+l/2*c_-v*s_,y+l/2*s_+v*c_)]),fill=(150,118,82),width=5)
    # the town's own buildings
    x,y,w,h=MARKET; d.rounded_rectangle(P([(x-w/2,y-h/2),(x+w/2,y+h/2)]),radius=int(1.5*S),fill=(228,206,158),outline=(170,136,92),width=3); r=random.Random(3)
    for i in range(5):
        for j in range(3):
            a_,b_=x-w/2+2+i*3.3,y-h/2+1.7+j*2.9; c=(RED,TEAL,OCH,PUR,LIME)[(i*2+j)%5]; q=rect(a_,b_,2.7,2.1,.0); d.polygon(P([(u+.4,v+.6) for u,v in q]),fill=(170,136,92)); d.polygon(P(q),fill=c,outline=(70,46,36),width=2); [d.line(P([(a_-1.35+k_*.9,b_-1),(a_-1.35+k_*.9,b_+1)]),fill=mix(c,(255,250,232),.55),width=4) for k_ in(1,2)]
    x,y,w,h=INN; d.rectangle(P([(x-w/2+.8,y-h/2+1),(x+w/2+.8,y+h/2+1.1)]),fill=(150,116,78)); d.rectangle(P([(x-w/2,y-h/2),(x+w/2,y+h/2)]),fill=(214,170,112),outline=(70,46,32),width=4); d.rectangle(P([(x-w/2+2.4,y-h/2+2.4),(x+w/2-2.4,y+h/2-2.4)]),fill=(232,212,166),outline=(110,78,52),width=3); d.rectangle(P([(x-1.2,y+h/2-2.5),(x+1.2,y+h/2+.2)]),fill=(232,212,166)); palm(x+2,y-.6,1.4); d.ellipse(P([(x-2.6,y-1.2),(x-.6,y+.8)]),fill=(62,136,160),outline=(80,56,40),width=3)
    for i in range(5): d.rectangle(P([(x-w/2+.5+i*2.5,y-h/2+.5),(x-w/2+1.9+i*2.5,y-h/2+1.7)]),fill=(TEAL,LIME)[i%2],outline=(80,56,40),width=2)
    x,y,w,h=GUILD; box(x,y,w,h,0,(210,168,114)); d.rectangle(P([(x-2.6,y-1),(x+2.6,y+2.6)]),fill=(232,210,164),outline=(110,78,52),width=3); d.line(P([(x+3.2,y+1),(x+3.2,y-5)]),fill=(70,48,38),width=int(.35*S)); d.polygon(P([(x+3.2,y-5),(x+6.2,y-4),(x+3.2,y-3)]),fill=(176,40,40),outline=(60,30,30))
    x,y,w,h=HEAL; box(x,y,w,h,0,(240,230,206)); [d.ellipse(P([(x-2.4+i*1.3,y+.7),(x-1.4+i*1.3,y+1.7)]),fill=(96,138,74),outline=(56,80,44)) for i in range(4)]; d.rectangle(P([(x-1.8,y-1.6),(x+1.8,y-.2)]),fill=TEAL,outline=(70,46,36),width=2)
    x,y,w,h=DEBT; box(x,y,w,h,0,(236,224,196)); box(x,y,w*.5,h*.5,0,(150,52,48),.5)
    # white sand for glass, dug by hand in the north-east
    for i in range(4): r=10-i*2.4; d.polygon(P(rough([(206+r*1.35*math.cos(u*.7),62+r*math.sin(u*.7)) for u in range(9)],i+3,.6,3)),fill=mix((222,196,146),(252,246,230),i/3),outline=(188,158,112))
    for x,y in((189,60),(191,66),(221,56)): d.polygon(P([(x-2,y+1.4),(x,y-1.8),(x+2.2,y+1.4)]),fill=(252,246,230),outline=(180,150,108),width=2)
    # the dunes: long ridges that come from the south, lit on this side and dark on the far one
    dd=random.Random(5)
    def dune(x,y,w,h,tilt=0,cover=False,seed=0):
        r=random.Random(seed or int(x*7+y)); n=26; c_,s_=math.cos(tilt),math.sin(tilt); R=lambda u,v:(x+u*c_-v*s_,y+u*s_+v*c_); a1,a2=r.uniform(0,6),r.uniform(0,6)
        top=[]; crest=[]; bot=[]
        for i in range(n+1):
            u=-1+2*i/n; k=math.sqrt(max(0,1-u*u)); wv=.16*math.sin(3*u+a1)+.08*math.sin(7*u+a2)
            top.append(R(u*w,-h*(k*(.62+wv)))); crest.append(R(u*w,-h*(k*(.3+wv*1.3)))); bot.append(R(u*w,h*(k*(.62-.3*wv))))
        a=L(); e=ImageDraw.Draw(a); e.polygon(P(top+bot[::-1]),fill=255); a=a.filter(ImageFilter.GaussianBlur(5)); m.paste((241,222,174),(0,0),a)
        a=L(); e=ImageDraw.Draw(a); e.polygon(P(top+crest[::-1]),fill=255); m.paste((200,164,110),(0,0),a.filter(ImageFilter.GaussianBlur(2)))
        e=ImageDraw.Draw(m); e.line(P(crest),fill=(252,240,206),width=5,joint='curve')
        for j in range(3): q=[(a_[0]+(b_[0]-a_[0])*(.3+.22*j),a_[1]+(b_[1]-a_[1])*(.3+.22*j)) for a_,b_ in zip(crest[4:-4],bot[4:-4])]; e.line(P(q),fill=(226,202,150),width=2)
        if cover:
            pg=top+bot[::-1]
            q=Image.new('L',(MW*4,MH*4)); ImageDraw.Draw(q).polygon([(a_*4,b_*4) for a_,b_ in pg],fill=255); q=q.load(); shut.append(q)
    shut=[]; H0=list(HOLES)
    FREE=[(14,150,17,6,.05),(38,164,24,7,-.04),(20,126,13,5,.1),(74,160,22,7,.03),(112,166,26,7,-.05),(150,166,24,7,.04),(182,168,18,6,0),(232,172,16,6,.05),(48,120,16,5,-.08),(150,20,20,6,.1),(222,30,18,5.5,-.05),(228,98,14,5,.08),(178,82,12,4.5,-.1),(84,8,14,4,.05),(12,60,11,4,.1)]
    BURY=[(76,112,20,7,-.06),(109,113,17,8,.05),(127,128,17,7,.12),(152,142,20,8,.1),(184,148,18,8,-.05)]
    if st=='sold': BURY+=[(168,137,17,7,.05),(200,136,20,8,.2),(206,110,17,7,.05),(176,103,15,6,0),(216,124,14,6,.1)]
    if st=='tied': BURY+=[(210,146,14,6,.1)]
    for q in FREE: dune(*q)
    for q in BURY: dune(*q,True)
    d=ImageDraw.Draw(m)
    for x,y,t in H0:                                                       # where the sand has covered the street you go in by the roof
        if any(q[int(x*4),int(y*4)] for q in shut if 0<=x<MW and 0<=y<MH): d.polygon(P([(u+.4,v+.6) for u,v in rect(x,y,1.7,1.7,t)]),fill=(196,162,110)); d.polygon(P(rect(x,y,1.7,1.7,t)),fill=(222,184,128),outline=(70,46,32),width=3); d.polygon(P(rect(x,y,.85,.85,t)),fill=(60,40,30))
    # the tower where the vulpines listen for the dunes, over the sand
    x,y=TOWER; box(x,y,5,5,0,(218,178,122),2.2); d.ellipse(P([(x-1.7,y-1.7),(x+1.7,y+1.7)]),fill=(236,208,156),outline=(70,46,32),width=4); d.ellipse(P([(x-.8,y-.8),(x+.8,y+.8)]),fill=(206,150,52),outline=(70,46,32),width=3)
    # the travellers' field
    a=L(); ImageDraw.Draw(a).polygon(P(rough([(6,107),(43,99),(45,107),(8,116)],9,.6)),fill=255); m.paste((240,222,176),(0,0),a.filter(ImageFilter.GaussianBlur(5))); d=ImageDraw.Draw(m)
    for i in range(5): d.polygon(P(rect(12+i*7,109.6-i*1.6,4.6,2.4,-.22)),fill=((214,200,170),(178,84,58),(70,126,122))[i%3],outline=(60,42,32),width=3)
    # palms and dry stumps along the river, below the wall
    for s in range(ARCH+5,N_-4,6):
        for sd in(1,-1):
            x,y,_=fr(s+2*sd,sd*(WIDE(s)+.6))
            if abs(s-BRIDGE)>5 and g.random()<.62: palm(x,y,1.35 if st!='all' else 1.7,st in('tied','sold') or (st=='free' and g.random()<.6))
    # the last house with somebody in it
    x,y,t=fr(near(206,126),8.4); LAST=(x,y)
    if st!='sold': d.polygon(P(rect(x,y,4.6,4,t)),fill=(214,170,112),outline=(70,46,32),width=4); d.ellipse(P([(x-.9,y-.9),(x+.9,y+.9)]),fill=(255,214,110),outline=(110,74,44),width=3)
    # the nobles' wall, with a gate on the road, and the arch the river goes out by
    W=WALL+[WALL[0]]
    d.line(P([(x+1,y+1.8) for x,y in even(W,.5)]),fill=(158,124,82),width=int(2.2*S),joint='curve')
    for w,c in((2.4,(74,50,36)),(1.8,(232,214,176)),(.7,(206,178,132))):
        for x,y in even(W,.5): d.ellipse(P([(x-w/2,y-w/2),(x+w/2,y+w/2)]),fill=c)
    for x,y in WALL: box(x,y,4.4,4.4,.2,(240,226,194),1.2); d.polygon(P(rect(x,y,1.6,1.6,.2)),fill=(150,52,48))
    x,y=57,55.2; box(x,y,6.4,4.4,.28,(240,226,194),1.2); d.polygon(P(rect(x,y+.3,2.6,4.6,.28)),fill=(92,60,42),outline=(60,38,28),width=3)
    for s in(TOP,ARCH):
        x,y,t=fr(s); c_,s_=math.cos(t+math.pi/2),math.sin(t+math.pi/2)
        d.polygon(P(rect(x,y,3.4,13,t)),fill=(232,214,176),outline=(74,50,36),width=4)
        for u in(-3,0,3): X,Y=x+u*c_,y+u*s_; d.polygon(P(rect(X,Y,3.5,2.1,t)),fill=((58,132,158) if wet(s) else (84,60,44)),outline=(74,50,36),width=3)
        if s==ARCH and st in('free','all'):                                # the gate they put in when the water came back
            for u in(-3,0,3): X,Y=x+u*c_+(1.9 if st=='free' else -2.6)*math.cos(t),y+u*s_+(1.9 if st=='free' else -2.6)*math.sin(t); d.polygon(P(rect(X,Y,1.1,2.6,t)),fill=(120,60,52),outline=(46,26,24),width=3)
    # stones and dry bushes out in the sand
    bp=occ.load()
    for _ in range(150):
        x,y=g.uniform(2,238),g.uniform(2,178)
        if bp[int(x*4),int(y*4)] or near_house(built,x,y): continue
        r=g.uniform(.4,1.1); d.regular_polygon((x*S,y*S,r*S),g.choice((6,9)),fill=g.choice(((176,146,102),(150,146,86),(166,152,92))),outline=(120,98,66))
    return m
def near_house(b,x,y): return any(math.dist(q[:2],(x,y))<5 for q in b)
m=draw()
if CLEAN: m.save(sys.argv[1]); sys.exit()
im=Image.new('RGB',(X0+SZ[0]+860,Y0+SZ[1]+630),(252,244,228)); d=ImageDraw.Draw(m)
for x,y in((180,30),(232,80),(60,140),(100,176),(194,172),(10,26)): d.ellipse(P([(x-1.3,y-1.3),(x+1.3,y+1.3)]),fill=(140,40,40),outline='white',width=3)
im.paste(m,(X0,Y0)); d=ImageDraw.Draw(im); d.rectangle([X0,Y0,X0+SZ[0],Y0+SZ[1]],outline=(66,48,38),width=6); INK=(44,34,30)
d.text((X0,16),'La ciudad de la arena',font=F(50),fill=INK)
def Nn(x,y,t): X,Y=X0+x*S,Y0+y*S; d.ellipse([X-25,Y-25,X+25,Y+25],fill=(166,28,34),outline='white',width=4); d.text((X,Y-2),t,font=F(30),fill='white',anchor='mm')
AT=((101,40),(67,24),(80,49.5),(181,121.5),(116,83),(88,63),(134,79),(171,127),(105.6,93),(127,105),(110,122),(199,139),(42,75.5),(32,113),(137,50),(161,69),(77,75),(217,66),(212,112))
for i,(x,y) in enumerate(AT): Nn(x,y,str(i+1))
def B(x,y,t,a='mm'): X,Y=X0+x*S,Y0+y*S; b=d.textbbox((X,Y),t,font=F(27),anchor=a); d.rectangle([b[0]-10,b[1]-8,b[2]+10,b[3]+10],fill=(252,246,228),outline=(92,70,48),width=2); d.text((X,Y),t,font=F(27),fill=INK,anchor=a)
B(3,95,'A la ciudad del fuego','lm'); B(114,5,'A donde para la ciudad de acero','lm'); B(200,5,'A la costa de los pozos','lm'); B(203,176,'Al desierto hondo','rm')
X=X0+SZ[0]+70; Y=Y0+14
LIST=(('La muralla','Dentro viven los nobles dracónidos'),('El pozo grande','Escaleras hasta el agua. Es de ellos'),('El arco del río','Si vuelve el agua, le ponen una compuerta'),('El río seco','Nadie construye dentro: «se acuerda»'),('El puente viejo','Enorme, y no pasa agua desde hace 40 años'),('Los pozos con agua','Son de un noble, y se paga'),('El pozo que cansa','La cola más larga. Se vende por tiempo'),('Los pozos secos','Cuanto más abajo, más secos'),('El mercado','Bajo los toldos'),('La torre de escucha','Los vulpinos oyen venir las dunas y avisan'),('Las calles tapadas','Se anda por encima y se entra por el tejado'),('El barrio de abajo','Medio vacío: su pozo fue el primero en secarse'),('La posada','Con patio y cuadras'),('El campo de los viajeros','Junto al camino'),('Los aventureros','La sucursal'),('La curandera','Lo que más ve es sed'),('La casa de las cuentas','Quién debe agua, y cuánta'),('La arena blanca','Para el vidrio de la ciudad del fuego'),('La última luz','Alguien que se acuerda del río'))
for i,(a,b) in enumerate(LIST):
    d.ellipse([X-25,Y,X+25,Y+50],fill=(166,28,34),outline='white',width=3); d.text((X,Y+23),str(i+1),font=F(27),fill='white',anchor='mm'); d.text((X+46,Y-9),a,font=F(33),fill=INK); d.text((X+46,Y+34),b,font=F(26),fill=(96,80,66)); Y+=104
d.ellipse([X-11,Y+12,X+11,Y+34],fill=(140,40,40),outline='white',width=3); d.text((X+46,Y),'Criaturas',font=F(30),fill=INK)
def put_(x,y,q,a,b=''): im.paste(q,(x,y+92)); d.rectangle([x,y+92,x+q.width,y+92+q.height],outline=(66,48,38),width=5); d.text((x,y),a,font=F(28),fill=INK); d.text((x,y+42),b,font=F(24),fill=(96,80,66))
Y=Y0+SZ[1]+30
for i,(k,a,b) in enumerate((('free','Soltaste al ave: vuelve el río','Los nobles lo cierran, y abajo llega un hilo'),('all','Soltaste al ave: el agua es de todos','Con la compuerta abierta'),('sold','Entregaste a la cría: no llueve más','La arena se come los barrios de abajo'))): put_(X0+i*648,Y,draw(k).resize((624,468),Image.LANCZOS),a,b)
im.save(sys.argv[1],quality=90); print(im.size)
