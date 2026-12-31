# The city of fire: python tools/planos/zonas/fuego.py out.jpg (CLEAN=1: no numbers, labels or frame)
import math,random,sys,os
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
CLEAN=bool(os.environ.get('CLEAN')); S=8; MW,MH=210,190; X0,Y0=40,90; SZ=(MW*S,MH*S); CX,CY=52,94; TX,TY=61.5,77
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
pol=lambda r,t:(CX+r*math.cos(math.radians(t)),CY+r*math.sin(math.radians(t)))
TEJ,TUR,AMA,MOR,CAL=(192,86,56),(44,146,158),(230,180,62),(128,78,128),(236,222,196); RAW=(196,164,122)
def draw(cold=False):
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
    way([(134,122),(152,132),(170,140)],1.5,ROAD); way([(136,58),(160,48),(176,44)],1.5,ROAD); way([(120,164),(142,168)],1.4,ROAD)
    # the town's ground: half a round against the slope, with the streets' glazed bricks
    a=L(); e=ImageDraw.Draw(a); e.pieslice(P([(CX-70,CY-70),(CX+70,CY+70)]),-94,94,fill=255); e.rectangle(P([(38,28),(56,160)]),fill=255); m.paste((206,168,120),(0,0),a.filter(ImageFilter.GaussianBlur(9))); k.pieslice(P([(CX-71,CY-71),(CX+71,CY+71)]),-94,94,fill=255); d=ImageDraw.Draw(m)
    ST=(228,202,154)
    for r in(14,27,39,51,66): d.arc(P([(CX-r-1,CY-r-1),(CX+r+1,CY+r+1)]),-90 if r>14 else -92,90,fill=ST,width=2*S)
    d.line(P([(CX-3,CY-66),(CX-3,CY+66)]),fill=ST,width=2*S); [d.line(P([(CX-3,CY+u*r),(CX+1,CY+u*r)]),fill=ST,width=2*S) for r in(27,39,51,66) for u in(-1,1)]
    for t in(-60,-30,30,60): d.line(P([pol(13,t),pol(67,t)]),fill=ST,width=2*S)
    d.pieslice(P([(CX-13,CY-13),(CX+13,CY+13)]),-90,90,fill=ST)
    for r in range(3,13,2):
        for i in range(r*3): t=-90+i*180/(r*3); x,y=pol(r,t); d.rectangle(P([(x-.5,y-.5),(x+.5,y+.5)]),fill=(TEJ,CAL,TUR,CAL,AMA)[(r//2)%5],outline=(170,136,96))
    # the channel and the pond the lava ends in
    can=[(40,94),(66,94),(80,93),(96,95),(113,94)]
    if not cold:
        q=sm(can)
        for w,c in((7.6,(70,52,48)),(5.8,(120,46,26)),(4.6,(226,88,28)),(2.8,(250,150,48)),(1,(255,224,130))): [d.ellipse(P([(x-w/2,y-w/2),(x+w/2,y+w/2)]),fill=c) for a_,b_ in zip(q,q[1:]) for x,y in(a_,((a_[0]+b_[0])/2,(a_[1]+b_[1])/2))]
        for r,c in((9.4,(70,52,48)),(8.2,(120,46,26)),(7.4,(226,88,28)),(5.4,(250,150,48)),(2.8,(255,224,130))): d.ellipse(P([(119-r,94-r),(119+r,94+r)]),fill=c)
    else:
        q=sm(can)
        for w,c in((7.6,(70,52,48)),(5.8,(48,42,44)),(4.4,(62,55,56))): [d.ellipse(P([(x-w/2,y-w/2),(x+w/2,y+w/2)]),fill=c) for a_,b_ in zip(q,q[1:]) for x,y in(a_,((a_[0]+b_[0])/2,(a_[1]+b_[1])/2))]
        for r,c in((9.4,(70,52,48)),(8.2,(48,42,44)),(6.6,(62,55,56))): d.ellipse(P([(119-r,94-r),(119+r,94+r)]),fill=c)
        for i in range(12): x=61+i*4.4; d.rectangle(P([(x-1.4,93.2+(i%2)*1.2-1),(x+1.4,94+(i%2)*1.2)]),fill=(TEJ,CAL,TUR,AMA)[i%4],outline=(40,32,30),width=3)
        for _ in range(26): t,r=g.uniform(0,6.3),g.uniform(0,6); x,y=119+r*math.cos(t),94+r*math.sin(t); d.ellipse(P([(x-.5,y-.4),(x+.5,y+.4)]),fill=g.choice((TEJ,TUR,AMA,CAL)),outline=(40,32,30))
    for x in(79,91,103): d.rectangle(P([(x-1.7,88.6),(x+1.7,99.6)]),fill=(172,112,74),outline=(60,40,32),width=5); [d.line(P([(x-1.7,88.6+i*1.1),(x+1.7,88.6+i*1.1)]),fill=(120,76,52),width=3) for i in range(1,10)]
    def dome(x,y,r,c,raw=False):
        d.ellipse(P([(x-r+.7,y-r+1),(x+r+.7,y+r+1)]),fill=mix(m.getpixel((int(x*S),int(y*S))),(60,40,30),.6)); d.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=mix(c,(40,24,20),.32),outline=(52,36,30),width=3)
        for i,(kk,t) in enumerate(((.86,.12),(.66,-.05),(.44,-.2))): u=.1*(i+1)*r; d.ellipse(P([(x-r*kk-u,y-r*kk-u),(x+r*kk-u,y+r*kk-u)]),fill=mix(c,(40,24,20),t) if t>0 else mix(c,(255,246,224),-t))
        if raw: d.ellipse(P([(x-r*.3,y-r*.3),(x+r*.3,y+r*.3)]),fill=(70,50,40))
        else: d.ellipse(P([(x-r*.52,y-r*.56),(x-r*.22,y-r*.3)]),fill=(255,250,236)); d.ellipse(P([(x+r*.1,y+r*.1),(x+r*.36,y+r*.36)]),fill=(58,38,32))
    # the old quarters, a colour each and the same on both sides: from the lookout, a painted plate
    PL={0:(TEJ,AMA,TEJ),1:(TUR,CAL,TUR),2:(AMA,MOR,TEJ)}
    for ring,(r0,r1) in enumerate(((16,25.4),(28.8,37.4),(40.8,49.4))):
        rows=2
        for j in range(rows):
            r=r0+2.3+j*(r1-r0-4.6)
            n=int(math.pi*r/5.15)
            for i in range(n):
                t=-87+(i+.5)*174/n+(j%2)*1; x,y=pol(r,t); lane=[abs(math.radians(t-u))*r for u in(-60,-30,30,60)]
                if min(lane)<3.3 or abs(y-94)<6.7: continue
                c=PL[ring][int(min(abs(t),89)//30)]; c=mix(c,g.choice(((255,240,210),(60,30,30),c)),g.uniform(0,.12))
                if math.hypot(x-TX,y-TY)>12.6: dome(x,y,2.45,c)
    # the last sixty years, fired with wood
    for r in(54.6,58.9,62.8):
        n=int(math.pi*r/5)
        for i in range(n):
            t=-88+(i+.5)*176/n; x,y=pol(r,t)
            if min(abs(math.radians(t-u))*r for u in(-60,-30,30,60))<2.8 or math.hypot(x-119,y-94)<12.4 or abs(y-94)<6.2 or g.random()<.16: continue
            dome(x,y,g.uniform(1.4,1.85),g.choice(((150,112,84),(134,104,84),(160,110,80),(122,100,86))))
    # this year's quarter, still raw
    k.ellipse(P([(110,108),(146,144)]),fill=255); a=L(); ImageDraw.Draw(a).ellipse(P([(117,115),(138,136)]),fill=190); m.paste((214,188,146),(0,0),a.filter(ImageFilter.GaussianBlur(20))); d=ImageDraw.Draw(m)
    for i,(r,t) in enumerate([(73,q_) for q_ in(18,23,28,33)]+[(79,q_) for q_ in(20,25,30)]): x,y=pol(r,t); dome(x,y,2.5,RAW,True)
    for x,y in((131,131),(136,118)): d.rectangle(P([(x-1.6,y-1),(x+1.6,y+1)]),fill=(150,108,70),outline=(60,42,32),width=3)
    # the long table: a horseshoe round the oldest oven, in a square of its own beside the channel, open toward the lava
    TP=lambda r,t:(TX+r*math.cos(math.radians(t)),TY+r*math.sin(math.radians(t))); u=S/8
    d.ellipse(P([(TX-10.6,TY-10.6),(TX+10.6,TY+10.6)]),fill=(236,214,170),outline=(176,134,92),width=int(4*u))
    ring=lambda r0,r1,a,b,c,o,w:d.polygon(P([TP(r1,a+(b-a)*i/8) for i in range(9)]+[TP(r0,b-(b-a)*i/8) for i in range(9)]),fill=c,outline=o,width=int(w*u))
    A0,A1=138,402
    d.polygon(P([(x+.5,y+.9) for x,y in [TP(8,A0+(A1-A0)*i/40) for i in range(41)]+[TP(6,A1-(A1-A0)*i/40) for i in range(41)]]),fill=(170,132,92))
    for r in(4.6,9.1): [ring(r,r+.8,A0+4+q*32.4,A0+4+q*32.4+28,(134,88,56),(66,44,34),2) for q in range(8)]
    n=22; w=(A1-A0)/n
    for q in range(n): ring(6,8,A0+q*w,A0+(q+1)*w,(255,140,50) if q==n-1 else mix((TEJ,CAL,TUR,AMA,MOR)[q*3%5],(255,246,224),.12),(66,44,34),2)
    for q in range(n):                                                     # a plate on each stretch, and who sits at it, on both sides
        for r,h in((6.5,.36),(7.5,.36)): x,y=TP(r,A0+(q+.5)*w); d.ellipse(P([(x-h,y-h),(x+h,y+h)]),fill=(252,246,230),outline=(90,66,50),width=max(1,int(u)))
        for r,z in((5,5),(9.5,7)):
            if (q*z+z)%6==0: continue
            x,y=TP(r,A0+(q+.5)*w); d.ellipse(P([(x-.62,y-.62),(x+.62,y+.62)]),fill=((118,140,84),(176,112,80),(96,120,70),(200,160,120))[(q*z)%4],outline=(50,36,30),width=max(1,int(2*u))) 
    dome(TX,TY,3.1,(150,70,48)); d.ellipse(P([(TX-.9,TY+1.2),(TX+.9,TY+2.7)]),fill=(255,176,70),outline=(52,36,30),width=int(2*u))
    # clay pits: steps cut in red earth, with water at the bottom
    k.ellipse(P([(162,128),(196,158)]),fill=255)
    for i,(r,c) in enumerate(((14,(172,96,64)),(11,(156,82,54)),(8,(140,70,46)),(5,(96,132,136)))): d.polygon(P(rough([(179+r*1.15*math.cos(u*.63),143+r*.92*math.sin(u*.63)) for u in range(10)],i+3,.5,3)),fill=c,outline=(92,50,36)); 
    for i in range(6): d.rectangle(P([(163+i*2.6,159),(165+i*2.6,160.6)]),fill=RAW,outline=(90,64,48),width=2)
    # the wood yard
    k.rectangle(P([(170,32),(200,56)]),fill=255)
    for j in range(3):
        for i in range(4 if not cold else 4):
            x,y=174+i*6.4,36+j*6.4; d.rectangle(P([(x+.5,y+.8),(x+5.5,y+4.8)]),fill=(110,84,60)); d.rectangle(P([(x,y),(x+5,y+4)]),fill=(142,98,62),outline=(62,42,32),width=3); [d.line(P([(x,y+u*.8),(x+5,y+u*.8)]),fill=(100,66,44),width=3) for u in range(1,5)]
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
    WALL=[(-6,-6),(64,-6),(58,8),(50,18),(46,30),(43,50),(41,70),(41,94),(41,118),(43,138),(47,158),(54,172),(58,196),(-6,196)]
    a=L(); ImageDraw.Draw(a).polygon(P(rough(WALL,4,1)),fill=255); rock=Image.new('RGB',SZ); rd=ImageDraw.Draw(rock)
    for x in range(SZ[0]): rd.line([x,0,x,SZ[1]],fill=mix((62,54,56),(98,80,74),min(1,x/S/56)))
    for _ in range(300): x,y,r=g.uniform(0,66),g.uniform(0,MH),g.uniform(2,7); c=rock.getpixel((int(x*S),int(y*S)%SZ[1])); rd.regular_polygon((x*S,y*S,r*S),6,rotation=g.uniform(0,60),fill=mix(c,g.choice(((44,38,42),(124,100,88))),.26))
    rock=rock.filter(ImageFilter.GaussianBlur(2)); inv=ImageChops.invert(a); m.paste((40,30,28),(0,0),ImageChops.multiply(ImageChops.offset(a,12,12),inv).filter(ImageFilter.GaussianBlur(6)).point(lambda v:v*130//255)); m.paste((84,64,58),(0,0),ImageChops.multiply(ImageChops.offset(a,0,12),inv)); m.paste(rock,(0,0),a); m.paste((46,38,40),(0,0),ImageChops.multiply(a,ImageChops.invert(a.filter(ImageFilter.MinFilter(9))))); d=ImageDraw.Draw(m)
    st=[(44,66),(36,60),(33,50),(28,44)]; d.line(P(st),fill=(60,48,46),width=26,joint='curve'); d.line(P(st),fill=(178,142,108),width=17,joint='curve')
    q=sm(st,12); [d.line(P([(x-.9,y),(x+.9,y)]),fill=(120,92,72),width=3) for x,y in q]; d.ellipse(P([(22,38),(31,46)]),fill=(196,160,122),outline=(60,46,42),width=5)
    # the potters' gallery: a door beside the mouth, with rails, and its way inside the rock
    q=sm([(-6,142),(8,138),(20,128),(30,117),(42,115)],20)
    for w,c in((5.4,(30,24,26)),(3.8,(104,82,68))):
        for x,y in q: d.ellipse(P([(x-w/2,y-w/2),(x+w/2,y+w/2)]),fill=c)
    for x,y in q[::3]: d.line(P([(x-.6,y-1.3),(x+.6,y+1.3)]),fill=(70,52,44),width=5)
    for u in(-.7,.7): d.line(P([(x,y+u) for x,y in q]),fill=(176,170,164),width=3)
    for i in(14,34,54,72): x,y=q[i]; d.ellipse(P([(x-.7,y-3.2),(x+.7,y-1.8)]),fill=(255,206,110),outline=(60,40,30),width=2)
    d.rectangle(P([(40,110.4),(44,119.6)]),fill=(150,84,56),outline=(46,32,30),width=5); [d.rectangle(P([(40.4,111+i*1.1),(41.6,111.9+i*1.1)]),fill=(TUR,AMA,CAL,TEJ)[i%4]) for i in range(8)]; d.rectangle(P([(42,112.8),(44.4,117.2)]),fill=(40,28,26))
    # the mouth: a face of glazed tiles
    d.ellipse(P([(31,83),(47,105)]),fill=(70,48,46),outline=(40,30,30),width=5)
    for i in range(22): t=math.radians(i*360/22); x,y=39+7.2*math.cos(t),94+10*math.sin(t); d.ellipse(P([(x-1.3,y-1.3),(x+1.3,y+1.3)]),fill=(TUR,AMA,TEJ,CAL)[i%4],outline=(50,36,34),width=2)
    d.ellipse(P([(34.6,90),(46,98)]),fill=(250,150,48) if not cold else (30,25,26),outline=(40,26,24),width=5)
    for y in(86.6,101.4): d.ellipse(P([(35.6,y-1.6),(38.8,y+1.6)]),fill=(255,214,120) if not cold else (90,80,76),outline=(40,26,24),width=4)
    gl=Image.new('RGB',SZ); e=ImageDraw.Draw(gl)
    if not cold: e.line(P(sm(can)),fill=(120,48,12),width=13*S); e.ellipse(P([(107,82),(131,106)]),fill=(130,54,14))
    e.ellipse(P([(TX-3,TY),(TX+3,TY+4)]),fill=(70,34,10)); m=ImageChops.screen(m,gl.filter(ImageFilter.GaussianBlur(34)))
    return m
m=draw()
if CLEAN: m.save(sys.argv[1]); sys.exit()
d=ImageDraw.Draw(m)
for x,y in((92,8),(182,14),(200,120),(80,182),(190,176),(152,158)): d.ellipse(P([(x-1.3,y-1.3),(x+1.3,y+1.3)]),fill=(140,40,40),outline='white',width=3)
im=Image.new('RGB',(X0+SZ[0]+880,Y0+SZ[1]+560),(252,244,228)); im.paste(m,(X0,Y0)); d=ImageDraw.Draw(im); d.rectangle([X0,Y0,X0+SZ[0],Y0+SZ[1]],outline=(66,48,38),width=6); INK=(44,34,30)
d.text((X0,16),'La ciudad del fuego',font=F(50),fill=INK)
def N(x,y,t): X,Y=X0+x*S,Y0+y*S; d.ellipse([X-25,Y-25,X+25,Y+25],fill=(166,28,34),outline='white',width=4); d.text((X,Y-2),t,font=F(30),fill='white',anchor='mm')
for q in((29,94,'1'),(47.5,79,'2'),(85,88,'3'),(77,56,'4'),(91,46,'5'),(130,86,'6'),(142,126,'7'),(20,42,'8'),(179,134,'9'),(168,38,'10'),(166,162,'11'),(154,88,'12'),(26,113,'13')): N(*q)
def B(x,y,t,a='mm'): X,Y=X0+x*S,Y0+y*S; b=d.textbbox((X,Y),t,font=F(27),anchor=a); d.rectangle([b[0]-10,b[1]-8,b[2]+10,b[3]+10],fill=(252,246,228),outline=(92,70,48),width=2); d.text((X,Y),t,font=F(27),fill=INK,anchor=a)
B(154,5,'A las tierras del acero','lm'); B(207,103,'Al desierto','rm'); B(121,185,'A la costa del vapor','lm'); B(3,10,'El volcán','lm'); B(3,150,'A la Forja','lm')
X=X0+SZ[0]+70; Y=Y0+14
for i,(a,b) in enumerate((('La boca','Una cara de azulejos en el monte. Por\nella sale la lava de la Forja'),('La mesa larga','Una herradura con el horno más viejo\nen medio. Aquí come todo el mundo'),('El canal','Cruza la ciudad con tres puentes'),('Los barrios viejos','Cocidos con lava, cada uno de su color.\nBrillan como platos'),('Los sesenta años de leña','Sin lava: casas pequeñas y pardas'),('La balsa','De aquí cogen la lava para cocer'),('El barrio nuevo','De barro crudo. Lo cueces tú'),('El mirador','De frente: la ciudad es un plato\npintado, y le falta un trozo'),('Las barreras','De aquí sale el barro, y el agua'),('La leñera','La leña viene de muy lejos. Con la\nlava de vuelta, sobra'),('El monte de los rotos','Todo lo que se ha rajado en siglos.\nAquí hay algo escondido'),('El campo de los viajeros','Camino del desierto'),('La galería de la Forja','Lleva por dentro del monte hasta la\nForja y el camino de ceniza'))):
    d.ellipse([X-27,Y,X+27,Y+54],fill=(166,28,34),outline='white',width=3); d.text((X,Y+25),str(i+1),font=F(29),fill='white',anchor='mm'); d.text((X+48,Y-6),a,font=F(36),fill=INK); d.multiline_text((X+48,Y+41),b,font=F(28),fill=(96,80,66),spacing=6); Y+=94+34*b.count('\n')
d.ellipse([X-11,Y+12,X+11,Y+34],fill=(140,40,40),outline='white',width=3); d.text((X+48,Y),'Criaturas',font=F(30),fill=INK)
c=draw(True); bx=(26,66,136,122); Y=Y0+SZ[1]+40
for i,(q,t) in enumerate(((m0:=draw(),'Si desatascaste la Forja'),(c,'Si no: el canal está frío y han puesto el mercado dentro'))):
    q=q.crop(tuple(v*S for v in bx)).resize((760,387),Image.LANCZOS); x=X0+i*860; im.paste(q,(x,Y+56)); d.rectangle([x,Y+56,x+760,Y+443],outline=(66,48,38),width=5); d.text((x,Y),t,font=F(32),fill=INK)
S,SZ=20,(MW*20,MH*20); q=draw().crop(tuple(int(v*S) for v in (40,65,83.2,87))).resize((760,387),Image.LANCZOS); x=X0+1720; im.paste(q,(x,Y+56)); d.rectangle([x,Y+56,x+760,Y+443],outline=(66,48,38),width=5); d.text((x,Y),'La mesa, de cerca',font=F(32),fill=INK)
im.save(sys.argv[1],quality=90); print(im.size)
