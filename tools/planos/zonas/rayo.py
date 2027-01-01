# The city of lightning: python tools/planos/zonas/rayo.py out.jpg (CLEAN=1: by day, no numbers, labels or frame)
import math,random,sys,os
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
CLEAN=bool(os.environ.get('CLEAN')); S=9; MW,MH=190,170; X0,Y0=40,90; SZ=(MW*S,MH*S)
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
def rect(x,y,w,h,t): c,s=math.cos(t),math.sin(t); return [(x+u*c-v*s,y+u*s+v*c) for u,v in((-w/2,-h/2),(w/2,-h/2),(w/2,h/2),(-w/2,h/2))]
# the street goes from tower to tower, each farther into the salt; the last is the great one
TW=[(163,82),(139,116),(112,34),(82,118),(55,38),(30,92)]; BIG=TW[-1]; SHORE=[(172,-4),(168,22),(174,44),(166,62),(168,84),(175,104),(167,128),(172,150),(166,175)]
ROADS=[([(193,75),(182,77),(172,73),(161,72)],2.6),([(181,174),(184,150),(183,120),(187,96),(180,78)],1.8)]
# the big places, each with its own shape, have the street to themselves: kind, stretch, how far along it, side, width and depth
NAMED=[('guild',0,.5,-1,11,8),('tav',0,.5,1,9,7),('game',1,.55,-1,19,13),('show',1,.42,1,18,13),('tav',1,.3,-1,11,8),('heal',1,.7,1,10,7),('rods',1,.75,-1,9,7),('inn',2,.3,-1,16,11),('game2',2,.62,1,15,12),('pawn',2,.45,1,12,8),('tav',2,.7,-1,12,8),
('game2',3,.3,-1,14,11),('inn2',3,.64,1,14,10),('hire',3,.72,-1,13,9),('tav',3,.5,-1,10,7),('mart',4,.4,1,16,10),('hire',4,.4,-1,12,8)]
LOOK={'inn':((150,104,62),2,11),'inn2':((134,84,74),5,8),'game':((92,40,58),0,15),'game2':((96,52,48),3,11),'show':((78,52,104),1,14),'tav':((166,118,66),5,7),'mart':((84,80,112),4,11),'hire':((92,82,124),4,7),'pawn':((84,112,96),1,6),'guild':((132,60,54),3,6),'heal':((168,160,150),1,5),'rods':((150,96,62),5,6)}   # roof, colour of its sign, how far it shines
HUNT=[(66,148),(94,158),(158,140),(22,38),(84,20),(146,24),(40,142),(84,62)]; UNDER=[(25,120),(42,115),(32,21)]; FALL=(118,158,154,146)
NEON=[(255,84,170),(84,224,255),(255,214,80),(255,92,70),(176,120,255),(255,150,60)]
WOOD=[(150,104,62),(128,92,66),(112,104,98),(134,84,74),(104,96,92),(166,118,66)]
def near(x,y):                                                             # which stretch of street something belongs to, and how far from the fifth tower
    def ds(a,b): l=math.dist(a,b); u=max(0,min(1,((x-a[0])*(b[0]-a[0])+(y-a[1])*(b[1]-a[1]))/l/l)); return math.dist((x,y),(a[0]+(b[0]-a[0])*u,a[1]+(b[1]-a[1])*u))
    if math.dist((x,y),TW[4])<19: return 4,math.dist((x,y),TW[4])
    return min(range(5),key=lambda i:ds(TW[i],TW[i+1])),math.dist((x,y),TW[4])
def draw(st='night'):
    # night: the storm, as you mostly find it; day: under a grey sky; below: what is built under the salt, on the same plan
    g=random.Random(4); night=st=='night'; low=st=='below'; m=Image.new('RGB',SZ); d=ImageDraw.Draw(m)
    A,B_=((34,34,78),(66,54,112)) if night else ((12,30,40),(20,46,54)) if low else ((150,152,190),(196,196,218))
    for y in range(SZ[1]): d.line([0,y,SZ[0],y],fill=mix(A,B_,.5+.5*math.sin(y/SZ[1]*5+1)))
    for _ in range(90):                                                    # the clouds of the storm, seen in the ground
        x,y,r=g.uniform(0,MW),g.uniform(0,MH),g.uniform(6,20); c=m.getpixel((int(x*S)%SZ[0],int(y*S)%SZ[1])); d.ellipse(P([(x-r,y-r*.5),(x+r,y+r*.5)]),fill=mix(c,((92,78,140),(28,28,66)) [g.random()<.5] if night else ((24,60,66),(8,22,30))[g.random()<.5] if low else ((226,226,238),(128,130,170))[g.random()<.5],.35))
    m=m.filter(ImageFilter.GaussianBlur(34)); d=ImageDraw.Draw(m); hx=(104,96,160) if night else (34,78,84) if low else (226,228,240)
    R=5.2; w_=R*math.sqrt(3)
    for j in range(-1,int(MH/(R*1.5))+2):                                  # the salt cracks in six-sided plates
        for i in range(-1,int(MW/w_)+2):
            x,y=i*w_+(j%2)*w_/2,j*R*1.5; q=[(x+R*math.sin(k*math.pi/3),y-R*math.cos(k*math.pi/3)) for k in range(4)]; d.line(P(q),fill=mix(m.getpixel((int(max(0,min(MW-1,x))*S),int(max(0,min(MH-1,y))*S))),hx,.55),width=2)
    if night:
        for _ in range(420): x,y=g.uniform(0,MW),g.uniform(0,MH); r=g.choice((.12,.12,.2)); d.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=(214,214,250))
    # dry land: the shore in the east, and the foot of the mountains in the west
    land=L(); e=ImageDraw.Draw(land); e.polygon(P(sm(SHORE)+[(196,175),(196,-4)]),fill=255); gr=Image.new('RGB',SZ); gd=ImageDraw.Draw(gr); G=[(222,220,216),(208,202,172),(190,181,126),(176,176,112)]
    for x in range(SZ[0]): t=max(0,min(2.99,(x/S-164)/26*3)); gd.line([x,0,x,SZ[1]],fill=mix(G[int(t)],G[int(t)+1],t%1))
    for _ in range(200): x,y,r=g.uniform(168,190),g.uniform(0,MH),g.uniform(.3,1); gd.regular_polygon((x*S,y*S,r*S),7,fill=g.choice(((150,152,92),(132,142,84),(160,146,120))),outline=(104,104,70))
    for p,w in ROADS:
        for x,y in sm(p,40): gd.ellipse(P([(x-w/2,y-w/2),(x+w/2,y+w/2)]),fill=(166,138,96))
    fx=[(174+0,108),(186,104),(187,134),(176,137)]; gd.polygon(P(rough([(175,107),(182,105),(183,137),(176,138)],3,.5)),fill=(196,176,128))
    for i in range(5): gd.rectangle(P([(177,109+i*5.6),(180,113.2+i*5.6)]),fill=((214,200,170),(178,84,58),(70,126,122))[i%3],outline=(60,42,32),width=3)
    if night: gr=ImageChops.multiply(gr,Image.new('RGB',SZ,(132,128,176)))
    if low: gr=Image.new('RGB',SZ,(26,28,32))
    rim=land.filter(ImageFilter.GaussianBlur(12)); m.paste((232,232,240) if not night and not low else (142,136,180) if night else (40,48,52),(0,0),ImageChops.multiply(rim.point(lambda v:min(255,v*3)),ImageChops.invert(land)).point(lambda v:v*2//3)); m.paste(gr,(0,0),land)
    rk=L(); e=ImageDraw.Draw(rk); e.polygon(P(rough([(-4,-4),(16,-4),(9,20),(12,44),(5,60),(6,84),(3,98),(9,122),(6,146),(14,175),(-4,175)],5,1.6)),fill=255); ro=Image.new('RGB',SZ,(96,88,92)); rd=ImageDraw.Draw(ro)
    for _ in range(160): x,y,r=g.uniform(0,18),g.uniform(0,MH),g.uniform(1.5,5); rd.regular_polygon((x*S,y*S,r*S),6,rotation=g.uniform(0,60),fill=mix((96,88,92),g.choice(((60,54,62),(136,126,124))),.4))
    if night: ro=ImageChops.multiply(ro,Image.new('RGB',SZ,(130,126,180)))
    if low: ro=Image.new('RGB',SZ,(26,28,32))
    m.paste((30,26,40),(0,0),ImageChops.offset(rk,8,8).filter(ImageFilter.GaussianBlur(5)).point(lambda v:v//2)); m.paste(ro,(0,0),rk); d=ImageDraw.Draw(m)
    if not low:
        for x,y in((25,97),(20,103),(14,107),(8,109),(3,110)): d.line(P([(x,y),(x,y-2.6)]),fill=(70,54,48),width=3); d.polygon(P([(x,y-2.6),(x+1.8,y-2),(x,y-1.4)]),fill=(196,60,56))
    glow=Image.new('RGB',SZ); gl=ImageDraw.Draw(glow); halo=[]
    # what is already taken
    occ=Image.new('L',(MW*4,MH*4)); od=ImageDraw.Draw(occ); mark=lambda q:od.polygon([(x*4,y*4) for x,y in q],fill=255)
    def taken(q):
        xs=[int(v[0]*4) for v in q]; ys=[int(v[1]*4) for v in q]; b=(min(xs),min(ys),max(xs)+1,max(ys)+1); k=Image.new('L',(b[2]-b[0],b[3]-b[1])); ImageDraw.Draw(k).polygon([(v[0]*4-b[0],v[1]*4-b[1]) for v in q],fill=255); return ImageChops.multiply(k,occ.crop(b)).getbbox() is not None
    seg=[(a,b,math.dist(a,b),math.atan2(b[1]-a[1],b[0]-a[0])) for a,b in zip(TW,TW[1:])]
    for a,b,l,t in seg: mark(rect((a[0]+b[0])/2,(a[1]+b[1])/2,l,3.8,t))
    for x,y in TW: r=6.4 if (x,y)!=BIG else 13; od.ellipse([(x-r)*4,(y-r)*4,(x+r)*4,(y+r)*4],fill=255)
    # the copper cables, along the street on their poles, to the great tower
    sh=(20,18,40) if night else (6,14,18) if low else (112,110,150)
    if low:
        cv=L(); e=ImageDraw.Draw(cv); hf=(TW[4][0]+(TW[3][0]-TW[4][0])*.42,TW[4][1]+(TW[3][1]-TW[4][1])*.42); e.line(P([BIG,TW[4],hf]),fill=255,width=26*S,joint='curve'); [e.ellipse(P([(x-k,y-k),(x+k,y+k)]),fill=255) for (x,y),k in((BIG,31),(TW[4],30),(hf,13))]; cv=cv.filter(ImageFilter.GaussianBlur(10)).point(lambda v:255 if v>128 else 0)
        so=Image.new('RGB',SZ,(120,124,156)); sd=ImageDraw.Draw(so); [sd.regular_polygon((g.uniform(0,MW)*S,g.uniform(0,MH)*S,g.uniform(.5,2)*S),6,fill=(108,112,146)) for _ in range(300)]; sd.line(P(TW),fill=(106,110,144),width=3*S,joint='curve'); m.paste(so,(0,0),ImageChops.invert(ImageChops.lighter(cv,ImageChops.lighter(land,rk)))); d=ImageDraw.Draw(m)
    # the street: planks on posts
    for n,(a,b,l,t) in enumerate(seg):
        if low and n<3: continue
        if low and n==3: a=hf; l=math.dist(a,b)
        cx,cy=(a[0]+b[0])/2,(a[1]+b[1])/2; d.polygon(P([(x+.7,y+1.4) for x,y in rect(cx,cy,l,3.4,t)]),fill=sh); d.polygon(P(rect(cx,cy,l,3.4,t)),fill=(142,102,64) if not low else (52,84,84),outline=(58,40,32) if not low else (18,40,42),width=4)
        for i in range(1,int(l/.9)): x,y=a[0]+math.cos(t)*i*.9,a[1]+math.sin(t)*i*.9; d.line(P([(x-1.6*math.sin(t),y+1.6*math.cos(t)),(x+1.6*math.sin(t),y-1.6*math.cos(t))]),fill=(112,78,50) if not low else (36,64,66),width=2)
    for n,(x,y) in enumerate(TW[:-1]):
        if low and n<4: continue
        k=8.2; d.ellipse(P([(x-k+.7,y-k+1.4),(x+k+.7,y+k+1.4)]),fill=sh); d.ellipse(P([(x-k,y-k),(x+k,y+k)]),fill=(142,102,64) if not low else (52,84,84),outline=(58,40,32) if not low else (18,40,42),width=4)
    def venue(x,y,w,h,t,c,side,kind):
        fr=lambda u,v:(x+u*math.cos(t)-v*side*math.sin(t),y+u*math.sin(t)+v*side*math.cos(t)); R_=lambda a,b,c_,e:[fr(a,b),fr(c_,b),fr(c_,e),fr(a,e)]   # v grows away from the street
        c,ni,far=LOOK[kind]; ne=NEON[ni]; tone=ne if night else mix(ne,(150,130,130),.3); dk=mix(c,(20,14,20),.35); ed=(40,26,28); F_=-h/2
        def roof(q,col=c): d.polygon(P(q),fill=col,outline=ed,width=4)
        def tube(q,w_=8):
            d.line(P(q),fill=tone,width=w_+(3 if night else 0),joint='curve')
            if night: d.line(P(q),fill=mix(ne,(255,255,255),.7),width=3,joint='curve')
        body=R_(-w/2,F_,w/2,h/2); d.polygon(P([(a+2,b+3.4) for a,b in body]),fill=sh)
        if kind in('inn','inn2'):                                          # three wings round a yard
            roof(body,mix(c,(30,22,26),.55)); k=h*.36
            for q in(R_(-w/2,F_,-w/2+k,h/2),R_(w/2-k,F_,w/2,h/2),R_(-w/2,h/2-k,w/2,h/2)): roof(q)
            for a,b in((fr(-w/2+k/2,F_+.5),fr(-w/2+k/2,h/2-k/2)),(fr(-w/2+k/2,h/2-k/2),fr(w/2-k/2,h/2-k/2)),(fr(w/2-k/2,h/2-k/2),fr(w/2-k/2,F_+.5))): d.line(P([a,b]),fill=dk,width=6)
            X,Y=fr(0,F_+h*.28); d.ellipse(P([(X-1.1,Y-1.1),(X+1.1,Y+1.1)]),fill=(255,214,120),outline=ed,width=3); tube([fr(-w/2+.3,h/2-.3),fr(-w/2+.3,F_+.3),fr(-w/2+k,F_+.3)]); tube([fr(w/2-.3,h/2-.3),fr(w/2-.3,F_+.3),fr(w/2-k,F_+.3)])
        elif kind in('game','game2'):                                      # a wheel for a roof
            roof(body,dk); k=h*.44; X,Y=fr(0,0); n=16
            for a in(-1,1): roof(R_(a*w/2,F_+1.2,a*k*.8,h/2-1.2))
            for a in range(n): d.pieslice(P([(X-k,Y-k),(X+k,Y+k)]),a*360/n,(a+1)*360/n,fill=((206,44,54),(34,26,34))[a%2] if kind=='game' else ((214,150,54),(70,34,40))[a%2])
            for z in(1,.5): d.ellipse(P([(X-k*z,Y-k*z),(X+k*z,Y+k*z)]),outline=tone,width=11); d.ellipse(P([(X-k*z+.2,Y-k*z+.2),(X+k*z-.2,Y+k*z-.2)]),outline=mix(ne,(255,255,255),.7) if night else tone,width=3)
            d.ellipse(P([(X-1,Y-1),(X+1,Y+1)]),fill=(255,226,150),outline=ed,width=3); tube([fr(-w/2+.4,h/2-.4),fr(-w/2+.4,F_+.4),fr(w/2-.4,F_+.4),fr(w/2-.4,h/2-.4)])
        elif kind=='show':                                                 # the fan of the seats, and the stage behind
            roof(R_(-w*.3,h*.1,w*.3,h/2),dk); q=[fr(0,h*.28)]+[fr(w*.5*math.sin(a),h*.28-h*.78*math.cos(a)) for a in[math.pi*.5*k/10 for k in range(-10,11)]]; roof(q)
            for a in range(-8,9,2): d.line(P([fr(0,h*.28),fr(w*.5*math.sin(a*math.pi/20),h*.28-h*.78*math.cos(a*math.pi/20))]),fill=mix(c,(230,200,255),.3),width=6)
            tube(q[1:],9); tube([fr(w*.3*math.sin(a),h*.28-h*.46*math.cos(a)) for a in[math.pi*.5*k/10 for k in range(-10,11)]],6)
        elif kind=='mart':                                                 # a long hall with a glass roof, and the jars shining under it
            roof(body); roof(R_(-w/2+1,-h*.2,w/2-1,h*.2),(150,136,246) if night else (176,176,214))
            for a in range(1,int(w/1.6)): d.line(P([fr(-w/2+a*1.6,-h*.2),fr(-w/2+a*1.6,h*.2)]),fill=(60,52,92),width=5)
            tube(R_(-w/2+.3,F_+.3,w/2-.3,h/2-.3)+[fr(-w/2+.3,F_+.3)]); X,Y=fr(0,0); gl.ellipse(P([(X-7,Y-7),(X+7,Y+7)]),fill=(70,60,140))
        else:
            roof(body); d.polygon(P(R_(-w/2+.2,0,w/2-.2,h/2-.2)),fill=dk); d.line(P([fr(-w/2,0),fr(w/2,0)]),fill=mix(c,(0,0,0),.5),width=5)
            for a in range(1,int(w/1.1)): d.line(P([fr(-w/2+a*1.1,F_+.3),fr(-w/2+a*1.1,-.2)]),fill=mix(c,(20,14,20),.2),width=2)
            tube([fr(-w/2+.3,F_+.4),fr(w/2-.3,F_+.4)])
            if kind=='tav':                                                # tables out at the back
                roof(R_(-w*.34,h/2,w*.34,h/2+2.4),(120,86,56))
                for a in(-.24,-.08,.08,.24): X,Y=fr(w*a,h/2+1.2); d.ellipse(P([(X-.6,Y-.6),(X+.6,Y+.6)]),fill=(206,160,100),outline=ed,width=2)
            if kind=='heal': X,Y=fr(0,0); d.rectangle(P([(X-2,Y-.7),(X+2,Y+.7)]),fill=(70,160,100)); d.rectangle(P([(X-.7,Y-2),(X+.7,Y+2)]),fill=(70,160,100))
            if kind=='guild': X,Y=fr(w*.3,0); d.line(P([(X,Y),(X,Y-7)]),fill=(50,36,32),width=5); d.polygon(P([(X,Y-7),(X+4,Y-5.6),(X,Y-4.2)]),fill=(196,44,44),outline=ed)
            if kind=='rods': [d.line(P([fr(-w/2+1+a*.8,1),fr(-w/2+3+a*.8,h/2-.4)]),fill=(236,160,90),width=5) for a in range(8)]
            if kind=='pawn': [d.ellipse(P([(X-.8,Y-.8),(X+.8,Y+.8)]),fill=(236,196,90),outline=ed,width=2) for X,Y in(fr(-1.6,1.4),fr(1.6,1.4),fr(0,3))]
            if kind=='hire': [d.polygon(P(R_(a,.8,a+1.6,h/2-.8)),fill=(150,120,236),outline=ed) for a in(-4,-.8,2.4)]
        for a in range(int(w/1.1)+1):                                      # bulbs all along the front
            X,Y=fr(-w/2+a*1.1,F_-.35); d.ellipse(P([(X-.3,Y-.3),(X+.3,Y+.3)]),fill=(255,236,180) if night else (226,206,160),outline=(90,60,40))
        if night: X,Y=fr(0,-h*.1); halo.append((X,Y,far,mix((0,0,0),ne,.95)))
    def house(x,y,w,h,t,c,side,kind=None,lit=True,sign=True):
        old=kind=='old'; kind=None if old else kind
        if old:                                                            # a dark little yard all round it, and no sign
            d.polygon(P(rect(x,y,w+1.5,h+1.3,t)),fill=(30,22,30) if night else (74,60,56)); sign=False
        if kind: return venue(x,y,w,h,t,c,side,kind)
        q=rect(x,y,w,h,t); d.polygon(P([(a+.9,b+1.6) for a,b in q]),fill=sh); fr=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t))
        d.polygon(P(q),fill=mix(c,(30,20,20),.25),outline=(44,30,28),width=3); d.polygon(P([fr(-w/2+.2,0),fr(w/2-.2,0),fr(w/2-.2,h/2-.2),fr(-w/2+.2,h/2-.2)]),fill=c)
        for i in range(1,int(w/.9)): d.line(P([fr(-w/2+i*.9,-h/2+.2),fr(-w/2+i*.9,h/2-.2)]),fill=mix(c,(30,20,20),.32),width=1)
        d.line(P([fr(-w/2,0),fr(w/2,0)]),fill=mix(c,(30,20,20),.5),width=4); X,Y=fr(0,-side*(h/2+.35)); d.polygon(P(rect(X,Y,1.7,1,t)),fill=(255,206,104) if lit else (90,70,56),outline=(60,40,30),width=2)
        if night and lit: gl.ellipse(P([(X-2.4,Y-2.4),(X+2.4,Y+2.4)]),fill=(120,74,20))
        if lit and sign and (x*7+y*13)%5<2:                                                   # glass tubes with a bolt inside
            ne=random.Random(int(x*7+y*13)).choice(NEON); big=kind in('inn','game'); q=[fr(-w/2+.3,-side*(h/2-.1)),fr(w/2-.3,-side*(h/2-.1))]
            if big: q=[fr(-w/2+.2,-h/2+.2),fr(w/2-.2,-h/2+.2),fr(w/2-.2,h/2-.2),fr(-w/2+.2,h/2-.2),fr(-w/2+.2,-h/2+.2)]; ne=NEON[2] if kind=='inn' else NEON[0]
            d.line(P(q),fill=ne if night else mix(ne,(150,130,130),.35),width=7 if night else 5,joint='curve')
            if night: d.line(P(q),fill=mix(ne,(255,255,255),.6),width=2,joint='curve'); X,Y=fr(0,-side*h/2); k=13 if big else 7.5; halo.append((X,Y,k,mix((0,0,0),ne,.95 if big else .62)))
        if kind:
            sg={'inn':(214,170,70),'game':(196,56,60),'pawn':(70,150,120),'hire':(120,96,200),'guild':(176,40,40),'heal':(240,240,232),'rods':(206,130,64)}[kind]; d.polygon(P(rect(*fr(0,-side*h*.1),w*.6,h*.42,t)),fill=sg,outline=(44,30,28),width=3)
            if kind=='guild': X,Y=fr(w*.36,0); d.line(P([(X,Y),(X,Y-6)]),fill=(50,36,32),width=3); d.polygon(P([(X,Y-6),(X+3,Y-5),(X,Y-4)]),fill=sg,outline=(50,26,26))
            if kind=='heal': X,Y=fr(0,-side*h*.1); d.rectangle(P([(X-.9,Y-.3),(X+.9,Y+.3)]),fill=(70,140,90)); d.rectangle(P([(X-.3,Y-.9),(X+.3,Y+.9)]),fill=(70,140,90))
            if kind=='rods': [d.line(P([fr(-w/2-1+i*.5,side*(h/2+.8)),fr(w/2-3+i*.5,side*(h/2+.8+i*.35))]),fill=(206,140,74),width=3) for i in range(3)]
    def pod(x,y,w,h,t,k):                                                  # below: only the last stretch is really there, and the one before it is being built
        i,far=near(x,y)
        if i<3 or i==3 and far>math.dist(hf,TW[4]): return
        if i==3: q=P(rect(x,y,w,h,t)); d.line(q+[q[0]],fill=(190,140,84),width=4); d.line([q[0],q[2]],fill=(150,110,70),width=3); d.line([q[1],q[3]],fill=(150,110,70),width=3); return
        d.polygon(P(rect(x,y,w,h,t)),fill=(24,58,62),outline=(70,140,140),width=3); n=max(1,int(w/1.7))
        for i in range(n):
            u=-w/2+(i+.5)*w/n; X,Y=x+u*math.cos(t),y+u*math.sin(t); q=rect(X,Y,1.05,h*.66,t); d.polygon(P(q),fill=(120,232,214) if not (i+k)%3 else (30,74,78),outline=(20,60,62),width=2)
            if not (i+k)%3: d.polygon(P(rect(X,Y,.5,h*.42,t)),fill=(40,96,104)); gl.ellipse(P([(X-1.8,Y-1.8),(X+1.8,Y+1.8)]),fill=(8,54,50))
    out=[]; at=lambda i,f,o:(seg[i][0][0]+(seg[i][1][0]-seg[i][0][0])*f-o*math.sin(seg[i][3]),seg[i][0][1]+(seg[i][1][1]-seg[i][0][1])*f+o*math.cos(seg[i][3]),seg[i][3])
    PL={}
    od.rectangle([44*4,95*4,57*4,104*4],fill=255)
    for p,w in ROADS: [od.ellipse([(x-w)*4,(y-w)*4,(x+w)*4,(y+w)*4],fill=255) for x,y in sm(p,20)]
    for k,i,f,sd,w,h in NAMED:
        for e in[v*.01*z for v in range(0,40) for z in(1,-1)]:             # as near as it fits to where it was asked for, and clear of the towers
            x,y,t=at(i,f+e,sd*(2.5+h/2)); q=rect(x,y,w+.6,h+.6,t)
            if not taken(q) and all(math.dist(v,c)>12.6 for c in TW for v in q+[at(i,f+e,sd*2.5)[:2]]): break
        else: print('no room',k,i,f); continue
        mark(q); out.append((x,y,w,h,t,LOOK[k][0],sd,k,True)); PL.setdefault(k,(x-sd*(h/2+.6)*math.sin(t),y+sd*(h/2+.6)*math.cos(t)))
    spoke=[]
    for n,(x0,y0) in enumerate(TW[:-1]):                                   # a neighbourhood round each tower, in rings, which the tower itself feeds
        r=random.Random(n+40)
        for ring,(dist,pr) in enumerate(((10.3,1),(15.6,.95))):
            a=r.uniform(0,.5); end=a+2*math.pi
            while a<end-.1:
                w,h=r.uniform(3.2,5),r.uniform(3.2,4.3); x,y=x0+dist*math.cos(a),y0+dist*math.sin(a); t=a+math.pi/2; q=rect(x,y,w+.15,h,t)
                if x<174 and not taken(q) and r.random()<pr: mark(rect(x,y,w,h,t)); out.append((x,y,w,h,t,r.choice(WOOD),-1 if 1 else 1,None,r.random()<.8)); spoke.append((x0,y0,x,y)) if ring==0 else None; a+=(w+.35)/dist
                else: a+=.9/dist
    # the last old houses of the street, from before the money came: one that would not sell, with the gambling house built round it, and a few squeezed in between
    gx,gy,gw,gh,gt,_,gs=next(o for o in out if o[7]=='game')[:7]; u,v=gw/2-3.6,-gh/2+2.1; out.append((gx+u*math.cos(gt)-v*gs*math.sin(gt),gy+u*math.sin(gt)+v*gs*math.cos(gt),4.4,3.8,gt,(128,118,106),gs,'old',True)); draw.NAIL=out[-1][:2]
    r=random.Random(5); last=[]
    for i,(a,b,l,t0) in enumerate(seg):
        for sd in(-1,1):
            f=.2
            while f<.84:
                w,h=r.uniform(3.4,4.4),r.uniform(3.2,3.9); x,y,t=at(i,f,sd*(2.3+h/2)); q=rect(x,y,w+.3,h+.2,t)
                if not taken(q) and all(math.dist((x,y),c)>19 for c in TW) and all(math.dist((x,y),c)>9 for c in last): mark(q); last.append((x,y)); out.append((x,y,w,h,t,r.choice(((128,118,106),(118,100,84),(108,104,100))),sd,'old',r.random()<.75))
                f+=.02
    cx,cy=49,99
    if night:                                                              # seen from straight above nothing on the salt is reflected but the sky: these lights are really down there
        r=random.Random(12); free=[]
        for x,y,w,h,t,c,sd,k,lit in out:
            for o in(h/2+1.7,h/2+2.6): X,Y=x-sd*o*math.sin(t),y+sd*o*math.cos(t); free.append((X,Y,t)) if near(X,Y)[0]==4 and not taken(rect(X,Y,1.6,1.6,t)) and all(math.dist((X,Y),f[:2])>4.5 for f in free) else None
        free+=[(BIG[0]+13.4*math.cos(a),BIG[1]+13.4*math.sin(a),a+1.57) for a in(1.2,1.75,2.3,2.9,3.6)]; LOW=[f for f in free if math.dist(f[:2],BIG)<15 or r.random()<.75]; draw.LOW=LOW
        for X,Y,t in LOW: d.polygon(P(rect(X,Y,1.9,1.5,t)),fill=(44,104,120)); d.polygon(P(rect(X,Y,1.1,.8,t)),fill=(120,226,208)); gl.ellipse(P([(X-2.6,Y-2.6),(X+2.6,Y+2.6)]),fill=(6,74,66))
    for n,(x,y,w,h,t,c,sd,k,lit) in enumerate(sorted(out,key=lambda o:(o[7]=='old',o[1]))): pod(x,y,w,h,t,n) if low else house(x,y,w,h,t,mix(c,(196,190,206),.12) if not night else c,sd,k,lit)
    if not low:                                                            # the map-maker's low hut, the only one with a wire down to the ground
        d.line(P([(39,95),(48,99)]),fill=(142,102,64),width=int(1.4*S)); house(cx,cy,5,3.6,0,(112,104,98),1,sign=False); d.line(P([(cx+2.4,cy),(cx+5,cy+1.4),(cx+5.6,cy+4)]),fill=(236,150,76),width=4); d.ellipse(P([(cx+5,cy+3.6),(cx+6.2,cy+4.8)]),fill=(236,150,76),outline=(70,40,26))
    cab=(222,140,72) if not low else (110,200,190)
    for i,(a,b,l,t) in enumerate(seg):
        if low: continue
        for o in(-1.75,1.75):
            for k in range(1,int(l/1.5)): X,Y,_=at(i,k*1.5/l,o); d.ellipse(P([(X-.28,Y-.28),(X+.28,Y+.28)]),fill=(255,232,176) if night else (226,206,160),outline=(90,60,40))
        if night: gl.line(P([a,b]),fill=(120,84,44),width=int(4*S))
        q=[a,((a[0]+b[0])/2+.5,(a[1]+b[1])/2+1.2),b]; d.line(P([(x+.9,y+2) for x,y in q]),fill=(74,50,36),width=7,joint='curve'); d.line(P(q),fill=(50,30,26),width=13,joint='curve'); d.line(P(q),fill=cab,width=8,joint='curve')
        if night and i in(1,2,4):                                          # what has just struck a tower, on its way to the great one
            r=random.Random(i); z=[(q[0][0]+(q[2][0]-q[0][0])*k/16+r.uniform(-.5,.5),q[0][1]+(q[2][1]-q[0][1])*k/16+1.2*math.sin(k/16*math.pi)+r.uniform(-.5,.5)) for k in range(17)]; gl.line(P(z),fill=(120,104,230),width=40,joint='curve'); d.line(P(z),fill=(176,160,255),width=11,joint='curve'); d.line(P(z),fill='white',width=5,joint='curve')
    if not low: [d.line(P([(a,b),(u,v)]),fill=cab,width=3) for a,b,u,v in spoke]
    # the towers
    for n,(x,y) in enumerate(TW):
        if low and n<4: continue
        big=(x,y)==BIG; r=9 if big else 4.2
        d.regular_polygon(((x+.7)*S,(y+1.3)*S,(r+2.2)*S),8,rotation=22,fill=sh); d.regular_polygon((x*S,y*S,(r+2.2)*S),8,rotation=22,fill=(142,102,64) if not low else (40,78,80),outline=(58,40,32) if not low else (18,40,42))
        d.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=(206,166,96) if not low else (60,120,120),outline=(50,36,40),width=4); d.ellipse(P([(x-r*.78,y-r*.78),(x+r*.78,y+r*.78)]),fill=(66,60,96) if not low else (18,50,54))
        if big: [d.line(P([(x+r*.4*math.cos(k*math.pi/4),y+r*.4*math.sin(k*math.pi/4)),(x+r*.9*math.cos(k*math.pi/4),y+r*.9*math.sin(k*math.pi/4))]),fill=cab,width=5) for k in range(8)]
        c=(170,156,255) if not low else (90,210,196); d.ellipse(P([(x-r*.5,y-r*.5),(x+r*.5,y+r*.5)]),fill=c); d.ellipse(P([(x-r*.24,y-r*.24),(x+r*.24,y+r*.24)]),fill=(255,255,255)); R_=r*(3.4 if not big else 2.6); gl.ellipse(P([(x-R_,y-R_),(x+R_,y+R_)]),fill=(54,46,104) if night else (10,50,48) if low else (14,12,30))
    # the ones who hunt alone, with rod and jar; and the ones who never came back, in the salt under your feet
    if low:
        for x,y in UNDER: d.regular_polygon((x*S,y*S,2.6*S),6,fill=(60,120,120),outline=(120,220,210))
    else:
        for x,y in UNDER:
            d.regular_polygon((x*S,y*S,3.6*S),6,rotation=30,fill=mix(m.getpixel((int(x*S),int(y*S))),(170,176,214),.42),outline=(190,190,226)); t=x; c=(44,46,92) if night else (84,88,132)
            B=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t)); d.ellipse(P([(B(0,-1.7)[0]-.65,B(0,-1.7)[1]-.65),(B(0,-1.7)[0]+.65,B(0,-1.7)[1]+.65)]),fill=c); d.line(P([B(0,-1),B(0,.7)]),fill=c,width=9); [d.line(P([B(0,p),B(*q)]),fill=c,width=5) for p,q in((-.6,(1.5,-1)),(-.6,(-1.4,.2)),(.6,(.9,2.2)),(.6,(-.8,2.3)))]
        for x,y in HUNT:
            for r in(1.9,3): d.ellipse(P([(x-r,y-r*.8),(x+r,y+r*.8)]),outline=(160,156,214),width=2)
            d.line(P([(x,y),(x+3,y-4)]),fill=(236,190,110),width=4); d.ellipse(P([(x-.8,y-.8),(x+.8,y+.8)]),fill=(214,160,112),outline=(50,32,28),width=3)
        # the rods of the ones who never came back, planted in the salt by their mates
        r=random.Random(6)
        for i in range(34): x,y=111+r.uniform(-10,10),144+r.uniform(-4,5); d.line(P([(x,y),(x+.5,y-3.4)]),fill=(190,130,76),width=3); d.ellipse(P([(x+.2,y-3.8),(x+.8,y-3.2)]),fill=(236,220,255))
        # the first tower, that fell before there was a street
        x0,y0,x1,y1=FALL; t=math.atan2(y1-y0,x1-x0); l=math.dist((x0,y0),(x1,y1)); B=lambda u,v:(x0+u*math.cos(t)-v*math.sin(t),y0+u*math.sin(t)+v*math.cos(t))
        d.polygon(P([(a+1,b+1.6) for a,b in(B(0,-3),B(l,-1.4),B(l,1.4),B(0,3))]),fill=sh); d.polygon(P([B(0,-3),B(l*.62,-2),B(l*.6,1),B(l*.64,2),B(0,3)]),fill=(104,96,118),outline=(40,32,44),width=4); d.polygon(P([B(l*.7,-1.8),B(l,-1.4),B(l,1.4),B(l*.72,1.8),B(l*.68,.2)]),fill=(104,96,118),outline=(40,32,44),width=4)
        for i in range(1,7): d.line(P([B(i*3.2,-2.7+i*.1),B(i*3.2,2.7-i*.1)]),fill=(70,62,84),width=3)
        for u,v in((l*.66,3),(l*.67,-3.4),(l*.75,4)): X,Y=B(u,v); d.regular_polygon((X*S,Y*S,.8*S),5,fill=(120,110,130),outline=(40,32,44))
        d.ellipse(P([(x1-1.8,y1-1.8),(x1+1.8,y1+1.8)]),fill=(84,76,110),outline=(206,166,96),width=4); d.ellipse(P([(x0-3,y0-3),(x0+3,y0+3)]),fill=(54,46,66),outline=(120,110,130),width=4)
    if night:                                                              # the storm: always on what stands highest
        def bolt(a,b,seed,w=6):
            r=random.Random(seed); n=9; q=[(a[0]+(b[0]-a[0])*i/n+r.uniform(-2.2,2.2)*(0<i<n),a[1]+(b[1]-a[1])*i/n+r.uniform(-1,1)*(0<i<n)) for i in range(n+1)]
            gl.line(P(q),fill=(96,80,190),width=26,joint='curve'); return q,w
        bl=[bolt((120,-2),TW[2],1),bolt((62,2),TW[4],5),bolt((139,0),(149,20),3,4),bolt((14,40),BIG,7)]
        for q,w in bl:
            d.line(P(q),fill=(150,130,255),width=w+7,joint='curve'); d.line(P(q),fill='white',width=w,joint='curve')
            for i in(3,5): x,y=q[i]; z=[(x,y),(x+3*(1 if i==3 else -1),y+2),(x+4*(1 if i==3 else -1),y+5)]; d.line(P(z),fill=(190,176,255),width=4,joint='curve')
    if halo:                                                               # the shine of the signs, over the salt all round, and hardly on the roofs themselves
        m0=m; od.ellipse([(BIG[0]-13)*4,(BIG[1]-13)*4,(BIG[0]+13)*4,(BIG[1]+13)*4],fill=0); od.regular_polygon((BIG[0]*4,BIG[1]*4,11.2*4),8,rotation=22,fill=255); od.rectangle([44*4,95*4,57*4,104*4],fill=0)
        gw=Image.new('RGB',SZ); w=ImageDraw.Draw(gw); w.line(P(TW),fill=(150,96,44),width=11*S,joint='curve'); m=ImageChops.screen(m,gw.filter(ImageFilter.GaussianBlur(60)))
        for o in(0,1):
            gw=Image.new('RGB',SZ); w=ImageDraw.Draw(gw); [w.ellipse(P([(x-k,y-k),(x+k,y+k)]),fill=c) for x,y,k,c in halo[o::2]]; m=ImageChops.screen(m,gw.filter(ImageFilter.GaussianBlur(40)))
        m=Image.composite(Image.blend(m0,m,.2),m,occ.resize(SZ,Image.LANCZOS))
    m=ImageChops.screen(m,glow.filter(ImageFilter.GaussianBlur(30)))
    draw.PL=PL; draw.out=out; return m
if CLEAN: draw('day').save(sys.argv[1]); sys.exit()
m=draw(); PL=draw.PL; d=ImageDraw.Draw(m)
for x,y in((84,8),(100,8),(18,134),(60,158),(158,44),(18,18)): d.ellipse(P([(x-1.2,y-1.2),(x+1.2,y+1.2)]),fill=(170,40,40),outline='white',width=3)
im=Image.new('RGB',(X0+SZ[0]+860,Y0+SZ[1]+640),(252,244,228)); im.paste(m,(X0,Y0)); d=ImageDraw.Draw(im); d.rectangle([X0,Y0,X0+SZ[0],Y0+SZ[1]],outline=(66,48,38),width=6); INK=(44,34,30)
d.text((X0,16),'La ciudad del rayo, una noche de tormenta',font=F(50),fill=INK)
def Nn(x,y,t): X,Y=X0+x*S,Y0+y*S; d.ellipse([X-25,Y-25,X+25,Y+25],fill=(166,28,34),outline='white',width=4); d.text((X,Y-2),t,font=F(30),fill='white',anchor='mm')
n_=lambda k,a,b:(PL[k][0]+a,PL[k][1]+b)
AT=((19,85),(118,42),(149,92),PL['inn'],PL['game'],PL['pawn'],PL['hire'],(PL['rods'][0]-2,PL['rods'][1]-4),PL['guild'],PL['heal'],(49,105.5),(111,152),(75,149),(46.5,119),(27,109),(136,158),(186,122),(97,76),PL['show'],PL['mart'],PL['tav'],(93,126),(draw.NAIL[0]-8.5,draw.NAIL[1]-2.5))
for i,(x,y) in enumerate(AT): Nn(x,y,str(i+1))
def B(x,y,t,a='mm'): X,Y=X0+x*S,Y0+y*S; b=d.textbbox((X,Y),t,font=F(27),anchor=a); d.rectangle([b[0]-10,b[1]-8,b[2]+10,b[3]+10],fill=(252,246,228),outline=(92,70,48),width=2); d.text((X,Y),t,font=F(27),fill=INK,anchor=a)
B(187,68,'Al Colegio','rm'); B(178,165,'Al paso del río','rm'); B(3,115.5,'A la sierra','lm')
X=X0+SZ[0]+70; Y=Y0+14
LIST=(('La torre grande','De los dueños. Aquí se guarda el rayo'),('Las torres','Cazan el rayo. Cerca de una no te cae ninguno'),('La calle','Tablas sobre postes. Creció de torre en torre'),('La posada','Hay dos. Esta es la más grande'),('La casa de juego','Con una ruleta por tejado'),('La casa de empeños','Llena de cosas que nadie ha recogido'),('La ventanilla','Contratan cazadores, y no preguntan'),('Varas y frascos','Te los fían'),('Los aventureros','La sucursal'),('La curandera','Quemaduras con forma de rama'),('La caseta del cartógrafo','La única con un cable a tierra'),('Las varas','Una por cada cazador que no volvió'),('Los cazadores','Lejos de las torres, lo más alto son ellos'),('Los de debajo','Te mueves y ellos no'),('Las luces de abajo','Dicen que es el reflejo'),('La torre caída','El mirador: la ciudad y su reflejo, de frente'),('El campo de los viajeros','En tierra firme'),('Los cables','Llevan cada rayo, de torre en torre, a la grande'),('El teatro','Con la fachada en abanico'),('La lonja','Aquí se compra y se vende el rayo'),('Las tabernas','Una en casi cada tramo'),('Los barrios','Aquí acabaron los que vivían en la calle'),('Las que resisten','No quisieron vender, y les edificaron alrededor'))
for i,(a,b) in enumerate(LIST):
    d.ellipse([X-25,Y,X+25,Y+50],fill=(166,28,34),outline='white',width=3); d.text((X,Y+23),str(i+1),font=F(27),fill='white',anchor='mm'); d.text((X+46,Y-9),a,font=F(32),fill=INK); d.text((X+46,Y+31),b,font=F(26),fill=(96,80,66)); Y+=91
d.ellipse([X-11,Y+12,X+11,Y+34],fill=(170,40,40),outline='white',width=3); d.text((X+46,Y),'Criaturas',font=F(30),fill=INK)
def put_(x,y,q,a,b=''): im.paste(q,(x,y+92)); d.rectangle([x,y+92,x+q.width,y+92+q.height],outline=(66,48,38),width=5); d.text((x,y),a,font=F(28),fill=INK); d.text((x,y+42),b,font=F(24),fill=(96,80,66))
Y=Y0+SZ[1]+30; W=552; H=W*MH//MW
put_(X0,Y,draw('day').resize((W,H),Image.LANCZOS),'De día','Sal con un dedo de agua: refleja las nubes'); put_(X0+579,Y,draw('below').resize((W,H),Image.LANCZOS),'Debajo de la sal','Solo aquí es de verdad; el resto es reflejo')
put_(X0+1158,Y,m.crop(tuple(int(v*S) for v in(93,50,143,50+50*MH/MW))).resize((W,H),Image.LANCZOS),'La casa que no se vendió','La de juego se hizo a su alrededor')
im.save(sys.argv[1],quality=90); print(im.size)
