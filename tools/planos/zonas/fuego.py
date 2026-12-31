# The city of fire: python tools/planos/zonas/fuego.py out.jpg (CLEAN=1: no numbers, labels or frame)
import math,random,sys,os
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
CLEAN=bool(os.environ.get('CLEAN')); S=8; MW,MH=210,190; X0,Y0=40,90; SZ=(MW*S,MH*S); OX,OY=73.5,88.2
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
# the lava's tree: trunk, boughs and twigs, each with its width and whether a pond ends it
CAN=[([(40,94),(54,92),(66,94)],6,0),([(66,94),(80,97),(95,93),(107,96),(118,95)],4.6,1),([(66,94),(73,82),(80,67),(77,48),(83,32)],4.6,1),([(66,94),(71,109),(83,123),(88,141),(98,155)],4.6,1),
     ([(79,69),(93,60),(104,45)],3.4,1),([(78,53),(66,42),(53,35)],3.4,1),([(101,94),(112,82),(121,72)],3.4,1),([(72,110),(70,128),(63,144),(52,152)],3.4,1),([(82,122),(97,122),(108,130)],3.4,1)]
CQ=[(sm(p,20),w,e) for p,w,e in CAN]
# the quarters fired with lava, a colour each; those of the last sixty years, fired with wood; and this year's
OLD=[(49,75,10,'TEJ'),(50,113,9,'CAL'),(66,63,7.5,'TUR'),(92,76,9.5,'AMA'),(45,30,8.5,'MOR'),(66,27,8,'TEJ'),(92,42,8,'CAL'),(103,61,7.5,'TUR'),(111,109,8,'MOR'),(88,109,8,'TEJ'),(58,130,8,'AMA'),(77,143,8,'TUR'),(46,163,7.5,'TEJ'),(99,141,7.5,'CAL')]
WOOD=[(92,15,7.5),(116,21,8),(122,50,7.5),(76,169,8),(103,172,7.5)]
NEW=(118,133)
WAYS=[[(134,94),(128,87),(117,86),(106,84),(92,86),(77,82),(64,82),(54,86)],[(77,82),(86,68),(86,58),(85,46),(93,31),(112,33),(140,36)],[(85,45),(70,51),(59,52)],[(93,31),(91,24),(78,18),(63,16.5),(55,23)],[(56,86),(58,96),(59,106),(64,120),(62,136),(66,154),(86,160),(104,161),(124,159)],[(134,112),(120,118),(100,103),(82,113),(64,119)],[(134,124),(126,125),(112,122),(94,130),(84,132),(76.6,130),(76.6,127)],[(41,113),(50,114),(60,111)],[(43,66),(51,69),(57,75),(58,84)],[(112,33),(116,42),(114,54),(116,62),(127,68),(129,88)]]
WALL=[(-6,-6),(64,-6),(58,8),(44,16),(34,26),(36,38),(50,46),(56,52),(50,59),(39,66),(37,78),(41,86),(41,102),(38,112),(42,122),(50,121),(52,126),(46,136),(50,143),(38,152),(35,162),(46,174),(58,180),(60,196),(-6,196)]
TEJ,TUR,AMA,MOR,CAL=(192,86,56),(44,146,158),(230,180,62),(128,78,128),(236,222,196); RAW=(196,164,122)
# the town's own buildings: what it is, where, and how much room it takes
TOWN=[('hall',66.5,74.5,6.6),('guild',125,104,4.6),('healer',99.5,78.5,3.6),('baths',109,102.6,3.9),('store',118.5,147,5),('church',76.6,124,2.6),('shop',110.6,45,4),('shop',112.5,70.5,3.8),('shop',107.6,138,3.6),('shop',107,154,3.8)]
# where a house is missing, among the last ones fired with lava: nobody has built there again
GAP=(77.5,142.5,2.9)
def draw(cold=False,stage=None):
    # how far the woodcutters' inn has got: 0, the wood is still being bought; 3, it is finished
    stage=(0 if cold else 3) if stage is None else stage
    g=random.Random(6); m=Image.new('RGB',SZ); d=ImageDraw.Draw(m)
    G=[(76,71,72),(122,90,76),(160,112,82),(196,148,98),(214,178,124),(224,200,146)]
    for x in range(SZ[0]): t=max(0,min(4.99,(x/S-6)/200*5+.4)); d.line([x,0,x,SZ[1]],fill=mix(G[int(t)],G[int(t)+1],t%1))
    for _ in range(520):
        x,y,r=g.uniform(0,MW),g.uniform(0,MH),g.uniform(3,10); c=m.getpixel((int(x*S)%SZ[0],int(y*S)%SZ[1])); d.ellipse(P([(x-r,y-r*.8),(x+r,y+r*.8)]),fill=mix(c,g.choice(((112,84,70),(232,206,152),(170,124,84))),.2))
    m=m.filter(ImageFilter.GaussianBlur(16)); d=ImageDraw.Draw(m); keep=L(); k=ImageDraw.Draw(keep)
    for _ in range(150):                                                   # the desert's ripples, toward the east
        x,y=g.uniform(130,208),g.uniform(3,187)
        if g.random()<(x-120)/90: d.arc(P([(x-4,y-1.4),(x+4,y+1.4)]),190,350,fill=(200,170,116),width=4)
    def way(p,w,c):
        q=sm(p,26)
        for x,y in q: d.ellipse(P([(x-w/2,y-w/2),(x+w/2,y+w/2)]),fill=c)
        k.line(P(q),fill=255,width=int((w+3)*S)); return q
    ROAD=(206,176,126)
    way([(150,-3),(146,16),(138,40),(136,66),(134,94)],2.2,ROAD); way([(134,94),(160,98),(186,94),(213,97)],2.2,ROAD); way([(134,94),(134,124),(126,152),(118,172),(116,193)],1.6,ROAD)
    way([(182,79),(182,92),(180,95)],1.4,ROAD)
    way([(134,122),(152,132),(170,140)],1.5,ROAD); way([(136,58),(160,48),(176,44)],1.5,ROAD); way([(120,164),(142,168)],1.4,ROAD)
    # the town's ground: the lanes, and trodden earth under each quarter
    wm=L(); ImageDraw.Draw(wm).polygon(P(rough(WALL,4,1)),fill=255); wp=wm.load()
    a=L(); e=ImageDraw.Draw(a)
    for x,y,r in [(x,y,r) for x,y,r,_ in OLD]+WOOD+[NEW+(8,)]: e.polygon(P(rough([(x+(r+2.4)*math.cos(u*.63),y+(r+2)*math.sin(u*.63)) for u in range(10)],int(x*y),1.2,4)),fill=255)
    m.paste((212,176,128),(0,0),a.filter(ImageFilter.GaussianBlur(9))); k.bitmap((0,0),a,fill=255); d=ImageDraw.Draw(m)
    for w in WAYS: way(w,1.7,(226,200,152))
    d.polygon(P(rough([(70,88),(74,85.4),(88,87),(100,87),(103,90),(96,91),(84,95),(76,94)],3,.4,3)),fill=(236,214,170))
    # the lava, and the pond at the end of each bough
    LV=((1.5,(70,52,48)),(1.15,(120,46,26)),(.92,(226,88,28)),(.56,(250,150,48)),(.2,(255,224,130))) if not cold else ((1.5,(70,52,48)),(1.15,(48,42,44)),(.88,(62,55,56)))
    for w_,c in LV:
        for q,w,e_ in CQ:
            n=len(q)
            for i in range(n-1):
                for u in(0,.33,.66): x=q[i][0]+(q[i+1][0]-q[i][0])*u; y=q[i][1]+(q[i+1][1]-q[i][1])*u; r=w*w_/2*(1-.22*i/n); d.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=c)
            if e_: x,y=q[-1]; r=(w*.62+w_*1.5); r*=.55+.45*w_; d.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=c)
    for q,w,e_ in CQ: k.line(P(q),fill=255,width=int((w+3)*S)); x,y=q[-1]; k.ellipse(P([(x-7,y-7),(x+7,y+7)]),fill=255)
    if cold:                                                               # sixty years without lava: the market is inside
        for q,step in((CQ[0][0],7),(CQ[1][0],6),(CQ[2][0][:44],7),(CQ[3][0][:40],7)):
            for i in range(5,len(q)-6,step): x,y=q[i]; o=((i//step)%2)*1.5-.75; d.rectangle(P([(x-1.3,y+o-.8),(x+1.3,y+o+.8)]),fill=(TEJ,CAL,TUR,AMA)[(i//step)%4],outline=(40,32,30),width=3)
    for w in WAYS:                                                         # a bridge wherever a lane meets the lava
        q=sm(w,40); last=None
        for i in range(2,len(q)-2):
            x,y=q[i]; b=min(((math.dist((x,y),c),cw) for z,cw,_ in CQ for c in z))
            if b[0]<.75 and (last is None or math.dist(last,(x,y))>8):
                last=(x,y); t=math.atan2(q[i+2][1]-q[i-2][1],q[i+2][0]-q[i-2][0]); l=b[1]*.75+1.1; B_=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t))
                d.polygon(P([B_(-l,-1.5),B_(l,-1.5),B_(l,1.5),B_(-l,1.5)]),fill=(172,112,74),outline=(60,40,32),width=4); [d.line(P([B_(-l+j*l/5,-1.4),B_(-l+j*l/5,1.4)]),fill=(120,76,52),width=3) for j in range(1,10)]
    def dome(x,y,r,c,raw=False):
        d.ellipse(P([(x-r+.7,y-r+1),(x+r+.7,y+r+1)]),fill=mix(m.getpixel((int(x*S),int(y*S))),(60,40,30),.6)); d.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=mix(c,(40,24,20),.32),outline=(52,36,30),width=3)
        for i,(kk,t) in enumerate(((.86,.12),(.66,-.05),(.44,-.2))): u=.1*(i+1)*r; d.ellipse(P([(x-r*kk-u,y-r*kk-u),(x+r*kk-u,y+r*kk-u)]),fill=mix(c,(40,24,20),t) if t>0 else mix(c,(255,246,224),-t))
        if raw: d.ellipse(P([(x-r*.3,y-r*.3),(x+r*.3,y+r*.3)]),fill=(70,50,40))
        else: d.ellipse(P([(x-r*.52,y-r*.56),(x-r*.22,y-r*.3)]),fill=(255,250,236)); d.ellipse(P([(x+r*.1,y+r*.1),(x+r*.36,y+r*.36)]),fill=(58,38,32))
    wq=[p for w in WAYS for p in sm(w,14)]
    def free(x,y,r,put):
        if any(wp[int(max(0,x+(r+.6)*math.cos(u))*S),int(max(0,y+(r+.6)*math.sin(u))*S)] for u in range(7)): return False
        if any(math.dist((x,y),p)<w*.75+r+.3 for q,w,_ in CQ for p in q[::2]): return False
        if any(math.dist((x,y),q[-1])<w*.62+r+2.2 for q,w,e_ in CQ if e_): return False
        return not any(math.dist((x,y),p)<r+1 for p in wq) and not any(math.dist((x,y),p[:2])<(r+p[2])*.96 for p in put)
    put=[(x,y,r) for _,x,y,r in TOWN]+[GAP]
    def cracks(x,y,r,h,n):
        for _ in range(n):
            t=h.uniform(0,6.28); q=[(x+r*.9*math.cos(t),y+r*.9*math.sin(t))]
            for j in range(3): t2=t+math.pi+h.uniform(-.9,.9); q.append((q[-1][0]+r*.42*math.cos(t2),q[-1][1]+r*.42*math.sin(t2)))
            d.line(P(q),fill=(58,38,32),width=max(2,int(.22*S)))
    def ruin(x,y,r,c,h):                                                   # half a shell, and what fell off it
        t=h.uniform(0,360); d.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=(134,100,78)); d.arc(P([(x-r,y-r),(x+r,y+r)]),t,t+190,fill=(52,36,30),width=int(.75*S)); d.arc(P([(x-r+.12,y-r+.12),(x+r-.12,y+r-.12)]),t+4,t+186,fill=c,width=int(.45*S))
        for _ in range(7): a_,b_=math.radians(t+275+h.uniform(-70,70)),r*h.uniform(.2,1.3); d.regular_polygon(((x+b_*math.cos(a_))*S,(y+b_*math.sin(a_))*S,h.uniform(.25,.5)*S),4,rotation=h.uniform(0,90),fill=c,outline=(60,42,34))
    def cluster(x0,y0,R_,r0,r1,c,seed,most,wood=False):
        h=random.Random(seed); n=0; o=[]
        for _ in range(900):
            t,q=h.uniform(0,6.28),R_*h.random()**.5; r=h.uniform(r0,r1); x,y=x0+q*math.cos(t),y0+q*math.sin(t)
            if n<most and free(x,y,r,put):
                put.append((x,y,r)); o.append([x,y,r,0]); n+=1
                if not wood and n in(1,2,4):                               # a big family's house: two or three domes in one
                    for _ in range(40):
                        t=h.uniform(0,6.28); r2=r*h.uniform(.62,.8); u_,v_=x+(r+r2*.55)*math.cos(t),y+(r+r2*.55)*math.sin(t)
                        if free(u_,v_,r2,[z for z in put if z!=(x,y,r)]): put.append((u_,v_,r2)); o.append([u_,v_,r2,0]); break
                elif not wood and n==3 and seed%2==0: o[-1][3]=1
        for i,(x,y,r,rich) in enumerate(sorted(o,key=lambda z:z[1])):
            if wood:
                k_=mix((TEJ,TUR,AMA,MOR,CAL)[h.randrange(5)],(172,140,112),h.uniform(.5,.68))
                if i%8==3: ruin(x,y,r,k_,h); continue
                dome(x,y,r,k_)
                if i%2==0: a_=h.uniform(0,6.28); d.ellipse(P([(x+r*.4*math.cos(a_)-r*.34,y+r*.4*math.sin(a_)-r*.3),(x+r*.4*math.cos(a_)+r*.34,y+r*.4*math.sin(a_)+r*.3)]),fill=(158,120,92))
                cracks(x,y,r,h,1+i%2)
                if i%5==1: d.line(P([(x+r*1.5,y+r*.9),(x+r*.75,y+r*.4)]),fill=(112,76,48),width=int(.32*S)); d.line(P([(x+r*1.5,y-r*.5),(x+r*.8,y-r*.2)]),fill=(112,76,48),width=int(.32*S))
            else:
                dome(x,y,r,mix(c,h.choice(((255,240,210),(60,30,30))),h.uniform(0,.12)))
                if rich: bands(x,y,r,c)
    def bands(x,y,r,c):                                                    # painted in slices of several colours, from the top down
        q=[z for z in(CAL,TUR,AMA,TEJ,MOR) if z!=c]; r*=.94; tx,ty=x-r*.14,y-r*.14; n=12
        for i in range(n):
            a_,b_=math.tau*i/n,math.tau*(i+1)/n; z=(q[0],q[1],q[0],q[2])[i%4]; f=math.cos((a_+b_)/2-math.radians(225)); z=mix(z,(255,246,224),.2*f) if f>0 else mix(z,(40,24,20),-.34*f)
            d.polygon(P([(tx,ty)]+[(x+r*math.cos(a_+(b_-a_)*k_/5),y+r*math.sin(a_+(b_-a_)*k_/5)) for k_ in range(6)]),fill=z)
        d.ellipse(P([(tx-r*.2,ty-r*.2),(tx+r*.2,ty+r*.2)]),fill=mix(c,(255,246,224),.2),outline=(70,48,40),width=max(1,S//8)); d.ellipse(P([(x-r*.56,y-r*.6),(x-r*.3,y-r*.38)]),fill=(255,250,236))
    for what,x,y,r in TOWN:
        if what=='hall':                                                   # one great dome with five small ones against it
            for i in range(5): a_=math.radians(-90+i*72); dome(x+4.6*math.cos(a_),y+4.6*math.sin(a_),1.95,(TEJ,TUR,AMA,CAL,MOR)[i])
            dome(x,y,3.9,CAL); bands(x,y,3.9,TEJ)
        elif what=='guild':                                                # a yard inside a round wall, the house on it, and a flag
            d.ellipse(P([(x-4.4,y-4),(x+4.4,y+4)]),fill=(222,194,146),outline=(120,74,52),width=int(.7*S)); dome(x-1.4,y-.8,2.7,TUR); dome(x+1.7,y-1.6,1.6,TUR); d.rectangle(P([(x+.6,y+1.4),(x+2.6,y+2.2)]),fill=(134,88,56),outline=(60,40,30),width=2); d.line(P([(x+3.4,y+1.6),(x+3.4,y-3.4)]),fill=(70,48,38),width=int(.35*S)); d.polygon(P([(x+3.4,y-3.4),(x+6,y-2.5),(x+3.4,y-1.6)]),fill=(176,40,40),outline=(60,30,30))
        elif what=='healer':
            dome(x-1.2,y,2.1,CAL); dome(x+1.6,y+.5,1.6,CAL)
            for i in range(5): d.ellipse(P([(x-2.6+i*1.2,y+2.5),(x-1.7+i*1.2,y+3.4)]),fill=(96,138,74),outline=(56,80,44))
        elif what=='baths':                                                # three pools the lava warms
            d.ellipse(P([(x-3.8,y-3.2),(x+3.8,y+3.4)]),fill=(228,206,164),outline=(150,108,78),width=3)
            for u_,v_,q in((-1.6,-.9,1.4),(1.7,-.6,1.2),(.1,1.6,1.3)): d.ellipse(P([(x+u_-q,y+v_-q),(x+u_+q,y+v_+q)]),fill=(104,188,196),outline=(70,86,92),width=4); d.ellipse(P([(x+u_-q*.5,y+v_-q*.6),(x+u_+q*.1,y+v_-q*.2)]),fill=(206,238,236))
        elif what in('store','shop'):                                      # long clay vaults; the workshops have chimneys
            w,h_=(4.8,2.2) if what=='store' else (3.5,1.7); c=(196,140,96) if what=='store' else (164,86,62)
            d.rounded_rectangle(P([(x-w+.7,y-h_+1),(x+w+.7,y+h_+1)]),radius=int(1.4*S),fill=(120,88,66)); d.rounded_rectangle(P([(x-w,y-h_),(x+w,y+h_)]),radius=int(1.4*S),fill=c,outline=(52,36,30),width=3); d.rounded_rectangle(P([(x-w+.5,y-h_+.4),(x+w-.5,y-h_*.1)]),radius=int(.7*S),fill=mix(c,(255,240,210),.25))
            for i in range(1,5): d.line(P([(x-w+i*w*.4,y-h_+.2),(x-w+i*w*.4,y+h_-.2)]),fill=mix(c,(40,24,20),.35),width=2)
            if what=='shop':
                for u_ in(-1.7,1.3): d.ellipse(P([(x+u_-.75,y-1),(x+u_+.75,y+.5)]),fill=(96,62,50),outline=(46,30,26),width=3); d.ellipse(P([(x+u_-.35,y-.6),(x+u_+.35,y+.1)]),fill=(255,150,60) if not cold else (34,28,28))
            else:
                for i,z in enumerate((TEJ,TUR,AMA,MOR,CAL)): d.ellipse(P([(x-4+i*1.8,y+2.7),(x-2.8+i*1.8,y+3.9)]),fill=z,outline=(60,42,32),width=2)
        elif what=='church': dome(x,y,2.3,(226,214,196)); d.ellipse(P([(x-.95,y-.95),(x+.95,y+.95)]),fill=(255,214,110),outline=(110,74,44),width=3); d.ellipse(P([(x-.4,y-.45),(x+.4,y+.35)]),fill=(255,248,214))
    for i,(x,y,r,c) in enumerate(OLD): cluster(x,y,r,1.95,2.8,globals()[c],i+40,11)
    for i,(x,y,r) in enumerate(WOOD): cluster(x,y,r,1.45,1.95,None,i+70,17,True)
    x,y,r=GAP; r-=.5; d.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=(150,116,88)); [d.arc(P([(x-r,y-r),(x+r,y+r)]),t,t+38,fill=(92,62,48),width=int(.5*S)) for t in(10,75,140,215,290)]
    for u,v in((-.9,.3),(.8,-.8),(.5,1.1)): [d.line(P([(x+u,y+v+.4),(x+u+w,y+v-.6)]),fill=(108,124,66),width=int(.25*S)) for w in(-.5,0,.5)]
    for x,y in((0,-4.4),(5,-2.4),(-4.9,-.6),(.2,1.2),(5.4,3),(-3.6,4.8),(1.8,6.4)): dome(NEW[0]+x+1,NEW[1]+y,2.4,RAW,True)
    for x,y in((128,135),(127.4,139)): d.rectangle(P([(x-1.6,y-1),(x+1.6,y+1)]),fill=(150,108,70),outline=(60,42,32),width=3)
    # kitchen gardens in the gaps between quarters
    for x,y,t in((108,148,.2),(74,38,.2),(112,118.5,.1),(60,101,1.3),(88,53,.1)):
        for j in range(4): B_=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t)); d.line(P([B_(-2,j*1-1.5),B_(2,j*1-1.5)]),fill=(112,132,66),width=int(.55*S))
    # the long table: it follows the lava's bank from the oldest oven, in the crook of the first fork
    u=S/8; q=[p for p in sm([(p[0],p[1]-5.2) for p in CAN[1][0][:4]],40) if 77<p[0]<100]
    n=16; st=len(q)//n; nor=lambda i:(lambda a,b:(-(b[1]-a[1])/math.dist(a,b),(b[0]-a[0])/math.dist(a,b)))(q[max(0,i-1)],q[min(len(q)-1,i+1)])
    def strip(o0,o1,i0,i1,c,w=2): d.polygon(P([(q[i][0]+nor(i)[0]*o0,q[i][1]+nor(i)[1]*o0) for i in range(i0,i1+1)]+[(q[i][0]+nor(i)[0]*o1,q[i][1]+nor(i)[1]*o1) for i in range(i1,i0-1,-1)]),fill=c,outline=(66,44,34),width=max(1,int(w*u)))
    for o in(-1.75,1.3):
        for j in range(0,n,4): strip(o,o+.45,j*st,(j+4)*st-2,(134,88,56),1.4)
    for j in range(n): strip(-.75,.75,j*st,min(len(q)-1,(j+1)*st),(255,140,50) if j==n-1 else mix((TEJ,CAL,TUR,AMA,MOR)[j*3%5],(255,246,224),.12),1.6)
    for j in range(n*2):
        i=min(len(q)-1,j*st//2+st//4); nx,ny=nor(i); x,y=q[i]
        for v in(-.36,.36): d.ellipse(P([(x+nx*v-.2,y+ny*v-.2),(x+nx*v+.2,y+ny*v+.2)]),fill=(252,246,230),outline=(90,66,50),width=max(1,int(.6*u)))
        for v,z in((-1.55,5),(1.55,7)):
            if (j*z+z)%4==0: continue
            d.ellipse(P([(x+nx*v-.42,y+ny*v-.42),(x+nx*v+.42,y+ny*v+.42)]),fill=((118,140,84),(176,112,80),(96,120,70),(200,160,120))[(j*z)%4],outline=(50,36,30),width=max(1,int(u)))
    dome(OX,OY,2.7,(150,70,48)); d.ellipse(P([(OX+.9,OY-.5),(OX+2.3,OY+.9)]),fill=(255,176,70),outline=(52,36,30),width=int(2*u))
    # clay pits: steps cut in red earth, with water at the bottom
    k.ellipse(P([(162,128),(196,158)]),fill=255)
    for i,(r,c) in enumerate(((14,(172,96,64)),(11,(156,82,54)),(8,(140,70,46)),(5,(96,132,136)))): d.polygon(P(rough([(179+r*1.15*math.cos(u*.63),143+r*.92*math.sin(u*.63)) for u in range(10)],i+3,.5,3)),fill=c,outline=(92,50,36)); 
    for i in range(6): d.rectangle(P([(163+i*2.6,159),(165+i*2.6,160.6)]),fill=RAW,outline=(90,64,48),width=2)
    # the wood yard
    k.rectangle(P([(164,30),(202,79)]),fill=255)
    LEFT=[(i,j) for j in range(3) for i in range(4)][:(12,8,4,1)[stage]]
    for j in range(3):
        for i in range(4):
            x,y=174+i*6.4,36+j*6.4
            if (i,j) not in LEFT: d.rectangle(P([(x+.2,y+.2),(x+5,y+4)]),fill=(178,142,98)); [d.line(P([(x+q,y+1+q*.4),(x+q+1.1,y+1.2+q*.4)]),fill=(140,102,66),width=3) for q in(.6,2,3.4)]; continue
            d.rectangle(P([(x+.5,y+.8),(x+5.5,y+4.8)]),fill=(110,84,60)); d.rectangle(P([(x,y),(x+5,y+4)]),fill=(142,98,62),outline=(62,42,32),width=3); [d.line(P([(x,y+u*.8),(x+5,y+u*.8)]),fill=(100,66,44),width=3) for u in range(1,5)]
    # the inn the woodcutters build with it: the one wooden house of a town of clay, away from the lava
    if stage:
        x0,y0,x1,y1=170,64,187,72.5; W1,W2=(150,104,66),(96,62,42); wing=(170,70,177,78)
        for b in((x0,y0,x1,y1),wing): d.rectangle(P([(b[0]-.8,b[1]-.8),(b[2]+.8,b[3]+.8)]),fill=(196,158,110))
        if stage==1:
            for b in((x0,y0,x1,y1),wing):
                d.rectangle(P([(b[0],b[1]),(b[2],b[3])]),fill=(206,172,124),outline=W2,width=int(.6*S))
                for i in range(1,6): x=b[0]+(b[2]-b[0])*i/6; d.line(P([(x,b[1]),(x,b[3])]),fill=W1,width=int(.4*S))
            for x,y in((191,66),(194.5,71)): d.polygon(P([(x-2,y+1.6),(x,y-1.8),(x+2,y+1.6)]),fill=(206,190,150),outline=(70,50,40),width=3)
        else:
            done=stage==3
            d.rectangle(P([(x0+.9,y0+1.3),(x1+.9,y1+1.3)]),fill=(140,106,74)); d.rectangle(P([(wing[0]+.9,wing[1]),(wing[2]+.9,wing[3]+1.2)]),fill=(140,106,74))
            for b,hor in((wing,False),((x0,y0,x1,y1),True)):
                d.rectangle(P([(b[0],b[1]),(b[2],b[3])]),fill=W1,outline=(54,36,28),width=4)
                a_,b_=((b[1]+b[3])/2,b[3]) if hor else ((b[0]+b[2])/2,b[2])
                if hor: d.rectangle(P([(b[0]+.3,a_),(b[2]-.3,b[3]-.3)]),fill=mix(W1,(40,24,20),.22)); [d.line(P([(b[0]+q*1.06,b[1]),(b[0]+q*1.06,b[3])]),fill=W2,width=2) for q in range(1,16)]; d.line(P([(b[0]-.4,a_),(b[2]+.4,a_)]),fill=(72,46,34),width=int(.5*S))
                else: d.rectangle(P([(a_,b[1]+.3),(b[2]-.3,b[3]-.3)]),fill=mix(W1,(40,24,20),.22)); [d.line(P([(b[0],b[1]+q),(b[2],b[1]+q)]),fill=W2,width=2) for q in range(1,8)]; d.line(P([(a_,b[1]),(a_,b[3]+.4)]),fill=(72,46,34),width=int(.5*S))
            if not done:
                d.rectangle(P([(179.5,64.4),(186.6,72.1)]),fill=(206,172,124),outline=(54,36,28),width=3); [d.line(P([(x,64.4),(x,72.1)]),fill=W1,width=int(.4*S)) for x in(181,183,185)]
                d.polygon(P([(189,67.6),(191,64.2),(193,67.6)]),fill=(206,190,150),outline=(70,50,40),width=3)
            else:
                d.ellipse(P([(182.2,65),(184.2,67)]),fill=(110,92,84),outline=(50,36,30),width=3)
                for x,y in((180,75.6),(184,75.6),(188.5,70)): d.ellipse(P([(x-.95,y-.95),(x+.95,y+.95)]),fill=(172,122,78),outline=(60,40,30),width=3)
                d.line(P([(178.6,73),(178.6,76.4)]),fill=(70,48,38),width=int(.35*S)); d.rectangle(P([(177.9,76),(179.7,77.6)]),fill=(214,170,88),outline=(60,40,30),width=2)
        for i in range(5 if stage<3 else 2): x,y=(178.6+i*2.7,75.8) if stage<3 else (181.6+i*4.6,77.4); d.ellipse(P([(x-.62,y-.62),(x+.62,y+.62)]),fill=((200,160,120),(150,96,66),(176,112,80))[i%3],outline=(50,36,30),width=3)
    # the hill of broken pots
    k.ellipse(P([(136,154),(168,184)]),fill=255); r2=random.Random(9)
    for i in range(5): r=14-i*2.5; d.polygon(P(rough([(152+r*math.cos(u*.63),169-i*.9+r*.82*math.sin(u*.63)) for u in range(10)],i+20,.6,3)),fill=mix((140,92,70),(214,150,108),i/4),outline=(98,62,48))
    for _ in range(420): t,r=r2.uniform(0,6.3),13*r2.random()**.6; x,y=152+r*math.cos(t),168+r*.8*math.sin(t); q=r2.uniform(.35,.8); d.regular_polygon((x*S,y*S,q*S),r2.choice((3,4)),rotation=r2.uniform(0,90),fill=r2.choice((TEJ,TUR,AMA,CAL,(150,112,84),(150,112,84))),outline=(90,58,46))
    # the travellers' field, beside the road to the desert
    a=L(); ImageDraw.Draw(a).polygon(P(rough([(158,84),(194,81),(196,90),(160,93)],9,.6)),fill=255); m.paste((226,200,150),(0,0),a.filter(ImageFilter.GaussianBlur(5))); d=ImageDraw.Draw(m); k.rectangle(P([(155,79),(199,95)]),fill=255)
    for i in range(5): x=163+i*7; d.rectangle(P([(x,85),(x+4.6,87.4)]),fill=((214,200,170),(178,84,58),(70,126,122))[i%3],outline=(60,42,32),width=3)
    # stones, dry bushes
    kp=keep.load()
    for _ in range(260):
        x,y=g.uniform(20,208),g.uniform(2,188)
        if kp[int(x*S),int(y*S)]: continue
        r=g.uniform(.4,1.2)
        if x<140 and g.random()<.7: d.regular_polygon((x*S,y*S,r*S),6,rotation=g.uniform(0,60),fill=g.choice(((96,84,82),(120,100,92))),outline=(58,48,48))
        else: d.regular_polygon((x*S,y*S,r*1.1*S),9,fill=g.choice(((142,138,78),(158,142,82))),outline=(98,90,54))
    # the volcano's foot: a limit, dark, with one stair and the mouth
    a=wm; rock=Image.new('RGB',SZ); rd=ImageDraw.Draw(rock)
    for x in range(SZ[0]): rd.line([x,0,x,SZ[1]],fill=mix((62,54,56),(98,80,74),min(1,x/S/56)))
    for _ in range(300): x,y,r=g.uniform(0,66),g.uniform(0,MH),g.uniform(2,7); c=rock.getpixel((int(x*S),int(y*S)%SZ[1])); rd.regular_polygon((x*S,y*S,r*S),6,rotation=g.uniform(0,60),fill=mix(c,g.choice(((44,38,42),(124,100,88))),.26))
    rock=rock.filter(ImageFilter.GaussianBlur(2)); inv=ImageChops.invert(a); m.paste((40,30,28),(0,0),ImageChops.multiply(ImageChops.offset(a,12,12),inv).filter(ImageFilter.GaussianBlur(6)).point(lambda v:v*130//255)); m.paste((84,64,58),(0,0),ImageChops.multiply(ImageChops.offset(a,0,12),inv)); m.paste(rock,(0,0),a); m.paste((46,38,40),(0,0),ImageChops.multiply(a,ImageChops.invert(a.filter(ImageFilter.MinFilter(9))))); d=ImageDraw.Draw(m)
    st=[(44,66),(36,60),(33,50),(28,44)]; d.line(P(st),fill=(60,48,46),width=26,joint='curve'); d.line(P(st),fill=(178,142,108),width=17,joint='curve')
    q=sm(st,12); [d.line(P([(x-.9,y),(x+.9,y)]),fill=(120,92,72),width=3) for x,y in q]; d.ellipse(P([(22,38),(31,46)]),fill=(196,160,122),outline=(60,46,42),width=5)
    # the potters' gallery: a door beside the mouth, with rails, and its way inside the rock
    q=sm([(-6,142),(8,138),(20,128),(30,115),(40,113)],20)
    for w,c in((5.4,(30,24,26)),(3.8,(104,82,68))):
        for x,y in q: d.ellipse(P([(x-w/2,y-w/2),(x+w/2,y+w/2)]),fill=c)
    for x,y in q[::3]: d.line(P([(x-.6,y-1.3),(x+.6,y+1.3)]),fill=(70,52,44),width=5)
    for u in(-.7,.7): d.line(P([(x,y+u) for x,y in q]),fill=(176,170,164),width=3)
    for i in(14,34,54,72): x,y=q[i]; d.ellipse(P([(x-.7,y-3.2),(x+.7,y-1.8)]),fill=(255,206,110),outline=(60,40,30),width=2)
    d.rectangle(P([(38,108.4),(42,117.6)]),fill=(150,84,56),outline=(46,32,30),width=5); [d.rectangle(P([(38.4,109+i*1.1),(39.6,109.9+i*1.1)]),fill=(TUR,AMA,CAL,TEJ)[i%4]) for i in range(8)]; d.rectangle(P([(40,110.8),(42.4,115.2)]),fill=(40,28,26))
    # the mouth: a face of glazed tiles
    d.ellipse(P([(31,83),(47,105)]),fill=(70,48,46),outline=(40,30,30),width=5)
    for i in range(22): t=math.radians(i*360/22); x,y=39+7.2*math.cos(t),94+10*math.sin(t); d.ellipse(P([(x-1.3,y-1.3),(x+1.3,y+1.3)]),fill=(TUR,AMA,TEJ,CAL)[i%4],outline=(50,36,34),width=2)
    d.ellipse(P([(34.6,90),(46,98)]),fill=(250,150,48) if not cold else (30,25,26),outline=(40,26,24),width=5)
    for y in(86.6,101.4): d.ellipse(P([(35.6,y-1.6),(38.8,y+1.6)]),fill=(255,214,120) if not cold else (90,80,76),outline=(40,26,24),width=4)
    gl=Image.new('RGB',SZ); e=ImageDraw.Draw(gl)
    if not cold:
        for q,w,e_ in CQ: e.line(P(q),fill=(112,44,12),width=int(w*2*S)); x,y=q[-1]; e_ and e.ellipse(P([(x-w*1.5,y-w*1.5),(x+w*1.5,y+w*1.5)]),fill=(112,46,12))
    m=ImageChops.screen(m,gl.filter(ImageFilter.GaussianBlur(34)))
    return m
m=draw()
if CLEAN: m.save(sys.argv[1]); sys.exit()
d=ImageDraw.Draw(m)
for x,y in((72,5),(182,14),(200,120),(80,182),(190,176),(152,158)): d.ellipse(P([(x-1.3,y-1.3),(x+1.3,y+1.3)]),fill=(140,40,40),outline='white',width=3)
im=Image.new('RGB',(X0+SZ[0]+880,Y0+SZ[1]+1040),(252,244,228)); im.paste(m,(X0,Y0)); d=ImageDraw.Draw(im); d.rectangle([X0,Y0,X0+SZ[0],Y0+SZ[1]],outline=(66,48,38),width=6); INK=(44,34,30)
d.text((X0,16),'La ciudad del fuego',font=F(50),fill=INK)
def N(x,y,t): X,Y=X0+x*S,Y0+y*S; d.ellipse([X-25,Y-25,X+25,Y+25],fill=(166,28,34),outline='white',width=4); d.text((X,Y-2),t,font=F(30),fill='white',anchor='mm')
for q in((29,94,'1'),(104,83.5,'2'),(86,97,'3'),(112.6,59,'4'),(127,13,'5'),(124,96,'6'),(130,131,'7'),(20,42,'8'),(179,134,'9'),(168,38,'10'),(166,162,'11'),(154,88,'12'),(26,113,'13'),(66.5,84.6,'14'),(125,111.4,'15'),(119,43,'16'),(103.6,73.6,'17'),(116.2,102.6,'18'),(118.5,154,'19'),(79.6,119.4,'20'),(192.5,67,'21'),(76.5,153.2,'22')): N(*q)
def B(x,y,t,a='mm'): X,Y=X0+x*S,Y0+y*S; b=d.textbbox((X,Y),t,font=F(27),anchor=a); d.rectangle([b[0]-10,b[1]-8,b[2]+10,b[3]+10],fill=(252,246,228),outline=(92,70,48),width=2); d.text((X,Y),t,font=F(27),fill=INK,anchor=a)
B(154,5,'A las tierras del acero','lm'); B(207,103,'Al desierto','rm'); B(121,185,'A la costa del vapor','lm'); B(3,10,'El volcán','lm'); B(3,150,'A la Forja','lm')
X=X0+SZ[0]+70; Y=Y0+14
LIST=(('La boca','Una cara de azulejos, y de ella sale la lava'),('La mesa larga','Junto al horno más viejo. Comen todos juntos'),('El árbol de lava','La ciudad ha crecido siguiendo sus ramas'),('Los barrios viejos','Cocidos con lava: enteros y brillantes'),('Los barrios de leña','Color desvaído, grietas y alguna casa hundida'),('Las balsas','De aquí cogen la lava para cocer'),('El barrio nuevo','De barro crudo. Lo cueces tú'),('El mirador','De frente: el árbol, y le falta una hoja'),('Las barreras','De aquí sale el barro, y el agua'),('La leñera','Con la lava de vuelta, se va vaciando'),('El monte de los rotos','Todo lo que se ha rajado en siglos'),('El campo de los viajeros','Camino del desierto'),('La galería de la Forja','Por dentro del monte'),('El ayuntamiento','La cúpula más grande'),('Los aventureros','La sucursal, junto al camino'),('Los talleres','Uno al lado de casi cada balsa'),('La curandera','Con su huerto de hierbas'),('Los baños','El agua la calienta la lava'),('El almacén','Barro y pinturas'),('La iglesia de la Vela','Pequeña'),('La posada de los leñadores','La única casa de madera. Solo si vuelve la lava'),('El hueco','Falta una casa, y nadie ha vuelto a construir'))
for i,(a,b) in enumerate(LIST):
    d.ellipse([X-27,Y,X+27,Y+54],fill=(166,28,34),outline='white',width=3); d.text((X,Y+25),str(i+1),font=F(29),fill='white',anchor='mm'); d.text((X+48,Y-8),a,font=F(35),fill=INK); d.text((X+48,Y+38),b,font=F(27),fill=(96,80,66)); Y+=111
d.ellipse([X-11,Y+12,X+11,Y+34],fill=(140,40,40),outline='white',width=3); d.text((X+48,Y),'Criaturas',font=F(30),fill=INK)
Y=Y0+SZ[1]+40; q=draw(True).crop(tuple(int(v*S) for v in (30,4,142,184))).resize((560,900),Image.LANCZOS)
def put_(x,y,q,a): im.paste(q,(x,y+52)); d.rectangle([x,y+52,x+q.width,y+52+q.height],outline=(66,48,38),width=5); d.text((x,y),a,font=F(32),fill=INK)
put_(X0,Y,q,'Con la Forja atascada')
for i,a in enumerate(('La posada, al empezar','A medias','Terminada')): put_(X0+610+i*362,Y+462,draw(False,i+1).crop(tuple(int(v*S) for v in (163,31,203,82))).resize((346,441),Image.LANCZOS),a)
S,SZ=20,(MW*20,MH*20); put_(X0+610,Y,draw().crop(tuple(int(v*S) for v in (57,70,127,96))).resize((1070,397),Image.LANCZOS),'La mesa y el ayuntamiento, de cerca')
im.save(sys.argv[1],quality=90); print(im.size)
