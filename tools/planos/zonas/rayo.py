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
TW=[(161,72),(147,33),(125,90),(104,49),(79,110),(53,39),(30,90)]; BIG=TW[-1]; SHORE=[(172,-4),(168,22),(174,44),(166,62),(168,84),(175,104),(167,128),(172,150),(166,175)]
ROADS=[([(193,75),(182,77),(172,73),(161,72)],2.6),([(181,174),(184,150),(183,120),(187,96),(180,78)],1.8)]
NAMED=[('board',2,.5,1,'inn'),('board',1,.52,-1,'game'),('board',3,.4,1,'pawn'),('board',4,.62,-1,'hire'),('board',0,.5,1,'guild'),('board',2,.24,-1,'heal'),('board',3,.7,-1,'rods')]
HUNT=[(70,140),(112,146),(140,132),(22,38),(76,22),(120,18),(40,142),(98,122)]; UNDER=[(60,128),(21,60),(98,24),(150,120),(110,112)]; FALL=(118,158,154,146)
WOOD=[(150,104,62),(128,92,66),(112,104,98),(134,84,74),(104,96,92),(166,118,66)]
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
    glow=Image.new('RGB',SZ); gl=ImageDraw.Draw(glow)
    # what is already taken
    occ=Image.new('L',(MW*4,MH*4)); od=ImageDraw.Draw(occ); mark=lambda q:od.polygon([(x*4,y*4) for x,y in q],fill=255)
    def taken(q):
        xs=[int(v[0]*4) for v in q]; ys=[int(v[1]*4) for v in q]; b=(min(xs),min(ys),max(xs)+1,max(ys)+1); k=Image.new('L',(b[2]-b[0],b[3]-b[1])); ImageDraw.Draw(k).polygon([(v[0]*4-b[0],v[1]*4-b[1]) for v in q],fill=255); return ImageChops.multiply(k,occ.crop(b)).getbbox() is not None
    seg=[(a,b,math.dist(a,b),math.atan2(b[1]-a[1],b[0]-a[0])) for a,b in zip(TW,TW[1:])]
    for a,b,l,t in seg: mark(rect((a[0]+b[0])/2,(a[1]+b[1])/2,l,3.8,t))
    for x,y in TW: r=6.4 if (x,y)!=BIG else 13; od.ellipse([(x-r)*4,(y-r)*4,(x+r)*4,(y+r)*4],fill=255)
    # the copper cables, along the street on their poles, to the great tower
    sh=(20,18,40) if night else (6,14,18) if low else (112,110,150)
    TEAL=(130,255,224)                                                     # under each tower its reflection: some of the lights down there aren't lit above
    for n,(x,y) in enumerate(TW):
        big=(x,y)==BIG; r=9 if big else 4.2; ln=34 if big else 17
        if not low:
            a=L(); e=ImageDraw.Draw(a); e.polygon(P([(x-r*.8,y),(x+r*.8,y),(x+r*.42,y+ln),(x-r*.42,y+ln)]),fill=150 if night else 90); e.ellipse(P([(x-r*.5,y+ln-r*.5),(x+r*.5,y+ln+r*.5)]),fill=210); m.paste((116,100,214) if night else (112,110,168),(0,0),a.filter(ImageFilter.GaussianBlur(3)))
            for i in range(int((ln-r-3)/1.7)):
                Y=y+r+2+i*1.7; te=night and (n*3+i)%5 in((0,1) if big else (0,)); d.rectangle(P([(x-.42,Y-.42),(x+.42,Y+.42)]),fill=TEAL if te else (232,196,132) if night else (196,190,206))
                if te: gl.ellipse(P([(x-2.2,Y-2.2),(x+2.2,Y+2.2)]),fill=(10,96,84))
    # the street: planks on posts
    for a,b,l,t in seg:
        cx,cy=(a[0]+b[0])/2,(a[1]+b[1])/2; d.polygon(P([(x+.7,y+1.4) for x,y in rect(cx,cy,l,3.4,t)]),fill=sh); d.polygon(P(rect(cx,cy,l,3.4,t)),fill=(142,102,64) if not low else (52,84,84),outline=(58,40,32) if not low else (18,40,42),width=4)
        for i in range(1,int(l/.9)): x,y=a[0]+math.cos(t)*i*.9,a[1]+math.sin(t)*i*.9; d.line(P([(x-1.6*math.sin(t),y+1.6*math.cos(t)),(x+1.6*math.sin(t),y-1.6*math.cos(t))]),fill=(112,78,50) if not low else (36,64,66),width=2)
    def house(x,y,w,h,t,c,side,kind=None,lit=True):
        q=rect(x,y,w,h,t); d.polygon(P([(a+.9,b+1.6) for a,b in q]),fill=sh); fr=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t))
        d.polygon(P(q),fill=mix(c,(30,20,20),.25),outline=(44,30,28),width=3); d.polygon(P([fr(-w/2+.2,0),fr(w/2-.2,0),fr(w/2-.2,h/2-.2),fr(-w/2+.2,h/2-.2)]),fill=c)
        for i in range(1,int(w/.9)): d.line(P([fr(-w/2+i*.9,-h/2+.2),fr(-w/2+i*.9,h/2-.2)]),fill=mix(c,(30,20,20),.32),width=1)
        d.line(P([fr(-w/2,0),fr(w/2,0)]),fill=mix(c,(30,20,20),.5),width=4); X,Y=fr(0,-side*(h/2+.35)); d.polygon(P(rect(X,Y,1.7,1,t)),fill=(255,206,104) if lit else (90,70,56),outline=(60,40,30),width=2)
        if night and lit: gl.ellipse(P([(X-2.4,Y-2.4),(X+2.4,Y+2.4)]),fill=(120,74,20))
        if kind:
            sg={'inn':(214,170,70),'game':(196,56,60),'pawn':(70,150,120),'hire':(120,96,200),'guild':(176,40,40),'heal':(240,240,232),'rods':(206,130,64)}[kind]; d.polygon(P(rect(*fr(0,-side*h*.1),w*.6,h*.42,t)),fill=sg,outline=(44,30,28),width=3)
            if kind=='guild': X,Y=fr(w*.36,0); d.line(P([(X,Y),(X,Y-6)]),fill=(50,36,32),width=3); d.polygon(P([(X,Y-6),(X+3,Y-5),(X,Y-4)]),fill=sg,outline=(50,26,26))
            if kind=='heal': X,Y=fr(0,-side*h*.1); d.rectangle(P([(X-.9,Y-.3),(X+.9,Y+.3)]),fill=(70,140,90)); d.rectangle(P([(X-.3,Y-.9),(X+.3,Y+.9)]),fill=(70,140,90))
            if kind=='rods': [d.line(P([fr(-w/2-1+i*.5,side*(h/2+.8)),fr(w/2-3+i*.5,side*(h/2+.8+i*.35))]),fill=(206,140,74),width=3) for i in range(3)]
    def pod(x,y,w,h,t,k):                                                  # below: the same places, full of people asleep
        d.polygon(P(rect(x,y,w,h,t)),fill=(24,58,62),outline=(70,140,140),width=3); n=max(1,int(w/1.7))
        for i in range(n):
            u=-w/2+(i+.5)*w/n; X,Y=x+u*math.cos(t),y+u*math.sin(t); q=rect(X,Y,1.05,h*.66,t); d.polygon(P(q),fill=(120,232,214) if (i+k)%5 else (30,74,78),outline=(20,60,62),width=2)
            if (i+k)%5: d.polygon(P(rect(X,Y,.5,h*.42,t)),fill=(40,96,104)); gl.ellipse(P([(X-1.8,Y-1.8),(X+1.8,Y+1.8)]),fill=(8,54,50))
    out=[]; at=lambda i,f,o:(seg[i][0][0]+(seg[i][1][0]-seg[i][0][0])*f-o*math.sin(seg[i][3]),seg[i][0][1]+(seg[i][1][1]-seg[i][0][1])*f+o*math.cos(seg[i][3]),seg[i][3])
    PL={}
    for _,i,f,sd,k in NAMED: w,h=(9.4,6.4) if k in('inn','game','hire') else (7.2,5.4); x,y,t=at(i,f,sd*(2.3+h/2)); mark(rect(x,y,w+.8,h+.6,t)); out.append((x,y,w,h,t,g.choice(WOOD),sd,k,True)); PL[k]=(x,y)
    for i,(a,b,l,t) in enumerate(seg):
        for row in(0,1):
            for sd in(1,-1):
                r=random.Random(i*10+sd+row*3); f=0
                while f<l:
                    w,h=r.uniform(3.8,6.6),r.uniform(3.6,4.8); x,y,_=at(i,(f+w/2)/l,sd*(2.4+h/2+row*6.2+r.uniform(0,.4)))
                    if f+w<l and x<164 and not taken(rect(x,y,w+.2,h,t)) and (row==0 or r.random()<.32): mark(rect(x,y,w,h,t)); out.append((x,y,w,h,t,r.choice(WOOD),sd,None,r.random()<.75)); f+=w+.3
                    else: f+=.6
    cx,cy=49,99; od.rectangle([44*4,95*4,57*4,104*4],fill=255)
    for n,(x,y,w,h,t,c,sd,k,lit) in enumerate(sorted(out,key=lambda o:o[1])): pod(x,y,w,h,t,n) if low else house(x,y,w,h,t,mix(c,(196,190,206),.12) if not night else c,sd,k,lit)
    if not low:                                                            # the map-maker's low hut, the only one with a wire down to the ground
        d.line(P([(39,95),(48,99)]),fill=(142,102,64),width=int(1.4*S)); house(cx,cy,5,3.6,0,(112,104,98),1); d.line(P([(cx+2.4,cy),(cx+5,cy+1.4),(cx+5.6,cy+4)]),fill=(236,150,76),width=4); d.ellipse(P([(cx+5,cy+3.6),(cx+6.2,cy+4.8)]),fill=(236,150,76),outline=(70,40,26))
    cab=(222,140,72) if not low else (110,200,190)
    for i,(a,b,l,t) in enumerate(seg):
        for o in(-1.95,1.95)[:1 if i<2 else 2]:
            n=int(l/8); q=[at(i,k/n,o)[:2] for k in range(n+1)]
            for u,v in zip(q,q[1:]): d.line(P([u,((u[0]+v[0])/2+.0,(u[1]+v[1])/2+.8),v]),fill=(40,26,24),width=6,joint='curve'); d.line(P([u,((u[0]+v[0])/2,(u[1]+v[1])/2+.8),v]),fill=cab,width=3,joint='curve'); d.ellipse(P([(u[0]-.45,u[1]-.45),(u[0]+.45,u[1]+.45)]),fill=(60,44,40),outline=(26,18,20))
    # the towers
    for n,(x,y) in enumerate(TW):
        big=(x,y)==BIG; r=9 if big else 4.2
        d.regular_polygon(((x+.7)*S,(y+1.3)*S,(r+2.2)*S),8,rotation=22,fill=sh); d.regular_polygon((x*S,y*S,(r+2.2)*S),8,rotation=22,fill=(142,102,64) if not low else (40,78,80),outline=(58,40,32) if not low else (18,40,42))
        d.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=(206,166,96) if not low else (60,120,120),outline=(50,36,40),width=4); d.ellipse(P([(x-r*.78,y-r*.78),(x+r*.78,y+r*.78)]),fill=(66,60,96) if not low else (18,50,54))
        if big: [d.line(P([(x+r*.4*math.cos(k*math.pi/4),y+r*.4*math.sin(k*math.pi/4)),(x+r*.9*math.cos(k*math.pi/4),y+r*.9*math.sin(k*math.pi/4))]),fill=cab,width=5) for k in range(8)]
        c=(170,156,255) if not low else (90,210,196); d.ellipse(P([(x-r*.5,y-r*.5),(x+r*.5,y+r*.5)]),fill=c); d.ellipse(P([(x-r*.24,y-r*.24),(x+r*.24,y+r*.24)]),fill=(255,255,255)); R_=r*(3.4 if not big else 2.6); gl.ellipse(P([(x-R_,y-R_),(x+R_,y+R_)]),fill=(54,46,104) if night else (10,50,48) if low else (14,12,30))
    # the ones who hunt alone, with rod and jar; and the ones who never came back, in the salt under your feet
    if low:
        for x,y in UNDER+[(134,100),(66,96)]: d.regular_polygon((x*S,y*S,2.6*S),6,fill=(60,120,120),outline=(120,220,210))
    else:
        for x,y in UNDER:
            d.regular_polygon((x*S,y*S,3.6*S),6,rotation=30,fill=mix(m.getpixel((int(x*S),int(y*S))),(170,176,214),.42),outline=(190,190,226)); t=x; c=(44,46,92) if night else (84,88,132)
            B=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t)); d.ellipse(P([(B(0,-1.7)[0]-.65,B(0,-1.7)[1]-.65),(B(0,-1.7)[0]+.65,B(0,-1.7)[1]+.65)]),fill=c); d.line(P([B(0,-1),B(0,.7)]),fill=c,width=9); [d.line(P([B(0,p),B(*q)]),fill=c,width=5) for p,q in((-.6,(1.5,-1)),(-.6,(-1.4,.2)),(.6,(.9,2.2)),(.6,(-.8,2.3)))]
        for x,y in HUNT:
            for r in(1.9,3): d.ellipse(P([(x-r,y-r*.8),(x+r,y+r*.8)]),outline=(160,156,214),width=2)
            d.line(P([(x,y),(x+3,y-4)]),fill=(236,190,110),width=4); d.ellipse(P([(x-.8,y-.8),(x+.8,y+.8)]),fill=(214,160,112),outline=(50,32,28),width=3)
        # the rods of the ones who never came back, planted in the salt by their mates
        r=random.Random(6)
        for i in range(34): x,y=144+r.uniform(-10,10),101+r.uniform(-5,5); d.line(P([(x,y),(x+.5,y-3.4)]),fill=(190,130,76),width=3); d.ellipse(P([(x+.2,y-3.8),(x+.8,y-3.2)]),fill=(236,220,255))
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
        bl=[bolt((136,-2),TW[1],1),bolt((60,2),TW[5],5),bolt((112,118),(115,142),3,4),bolt((14,40),BIG,7)]
        for q,w in bl:
            d.line(P(q),fill=(150,130,255),width=w+7,joint='curve'); d.line(P(q),fill='white',width=w,joint='curve')
            for i in(3,5): x,y=q[i]; z=[(x,y),(x+3*(1 if i==3 else -1),y+2),(x+4*(1 if i==3 else -1),y+5)]; d.line(P(z),fill=(190,176,255),width=4,joint='curve')
    m=ImageChops.screen(m,glow.filter(ImageFilter.GaussianBlur(30)))
    draw.PL=PL; return m
if CLEAN: draw('day').save(sys.argv[1]); sys.exit()
m=draw(); PL=draw.PL; d=ImageDraw.Draw(m)
for x,y in((50,20),(170-50,128),(20,130),(60,158),(158,20),(94,146)): d.ellipse(P([(x-1.2,y-1.2),(x+1.2,y+1.2)]),fill=(170,40,40),outline='white',width=3)
im=Image.new('RGB',(X0+SZ[0]+860,Y0+SZ[1]+640),(252,244,228)); im.paste(m,(X0,Y0)); d=ImageDraw.Draw(im); d.rectangle([X0,Y0,X0+SZ[0],Y0+SZ[1]],outline=(66,48,38),width=6); INK=(44,34,30)
d.text((X0,16),'La ciudad del rayo, una noche de tormenta',font=F(50),fill=INK)
def Nn(x,y,t): X,Y=X0+x*S,Y0+y*S; d.ellipse([X-25,Y-25,X+25,Y+25],fill=(166,28,34),outline='white',width=4); d.text((X,Y-2),t,font=F(30),fill='white',anchor='mm')
n_=lambda k,a,b:(PL[k][0]+a,PL[k][1]+b)
AT=((19,83),(110,44),(149.6,40.5),n_('inn',7,0),n_('game',7,0),n_('pawn',7,0),n_('hire',-8,0),n_('rods',-7,0),n_('guild',7,2),n_('heal',7,0),(49,105.5),(144,109),(75,143),(65,125),(36.5,118),(136,158),(186,122))
for i,(x,y) in enumerate(AT): Nn(x,y,str(i+1))
def B(x,y,t,a='mm'): X,Y=X0+x*S,Y0+y*S; b=d.textbbox((X,Y),t,font=F(27),anchor=a); d.rectangle([b[0]-10,b[1]-8,b[2]+10,b[3]+10],fill=(252,246,228),outline=(92,70,48),width=2); d.text((X,Y),t,font=F(27),fill=INK,anchor=a)
B(187,68,'Al Colegio','rm'); B(178,165,'Al paso del río','rm'); B(3,115.5,'A la sierra','lm')
X=X0+SZ[0]+70; Y=Y0+14
LIST=(('La torre grande','De los dueños. Aquí se guarda el rayo'),('Las torres','Cerca de una no te cae ninguno'),('La calle','Tablas sobre postes. Creció de torre en torre'),('La posada','La más grande de varias'),('La casa de juego','Donde se va lo que se gana'),('La casa de empeños','Llena de cosas que nadie ha recogido'),('La ventanilla','Contratan cazadores, y no preguntan'),('Varas y frascos','Te los fían'),('Los aventureros','La sucursal'),('La curandera','Quemaduras con forma de rama'),('La caseta del cartógrafo','La única con un cable a tierra'),('Las varas','Una por cada cazador que no volvió'),('Los cazadores','Lejos de las torres, lo más alto son ellos'),('Los de debajo','Caras en la sal que parecen la tuya'),('Las luces que no cuadran','Encendidas abajo y apagadas arriba'),('La torre caída','La primera. Desde ella se ve la ciudad de frente'),('El campo de los viajeros','En tierra firme'))
for i,(a,b) in enumerate(LIST):
    d.ellipse([X-25,Y,X+25,Y+50],fill=(166,28,34),outline='white',width=3); d.text((X,Y+23),str(i+1),font=F(27),fill='white',anchor='mm'); d.text((X+46,Y-9),a,font=F(33),fill=INK); d.text((X+46,Y+34),b,font=F(26),fill=(96,80,66)); Y+=118
d.ellipse([X-11,Y+12,X+11,Y+34],fill=(170,40,40),outline='white',width=3); d.text((X+46,Y),'Criaturas',font=F(30),fill=INK)
def put_(x,y,q,a,b=''): im.paste(q,(x,y+92)); d.rectangle([x,y+92,x+q.width,y+92+q.height],outline=(66,48,38),width=5); d.text((x,y),a,font=F(28),fill=INK); d.text((x,y+42),b,font=F(24),fill=(96,80,66))
Y=Y0+SZ[1]+30; W=552; H=W*MH//MW
put_(X0,Y,draw('day').resize((W,H),Image.LANCZOS),'De día','Sal con un dedo de agua: refleja las nubes'); put_(X0+579,Y,draw('below').resize((W,H),Image.LANCZOS),'Debajo de la sal','La misma ciudad, llena de gente dormida')
put_(X0+1158,Y,m.crop(tuple(int(v*S) for v in(4,58,82,58+78*MH/MW))).resize((W,H),Image.LANCZOS),'La torre grande, de cerca','Por dentro baja tanto como sube')
im.save(sys.argv[1],quality=90); print(im.size)
