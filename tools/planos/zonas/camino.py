import math,random,sys,os; sys.path.insert(0,'tools/planos/zonas'); import carretera as C, trazos as TZ
if os.environ.get('CLEAN'): BARE=sys.argv[1]
from PIL import Image,ImageDraw,ImageFont,ImageFilter
STAGE=globals().get('STAGE',0); OFF=50; S=8; MW,MH=270,270; X0,Y0=40,80; W,H=X0+MW*S+800,Y0+MH*S+40
F=lambda z:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z); T=lambda x,y:(X0+(x+OFF)*S,Y0+y*S); g=random.Random(7)
class Dr:
    def __init__(s,im,o): s.d=ImageDraw.Draw(im); s.o=o
    def __getattr__(s,n):
        f=getattr(s.d,n); o=s.o
        def g_(q,*a,**k):
            if isinstance(q[0],(tuple,list)): q=[(v[0]+o,)+tuple(v[1:]) for v in q]
            elif n=='regular_polygon': q=(q[0]+o,q[1],q[2])
            else: q=[v+o*(i%2==0) for i,v in enumerate(q)]
            return f(q,*a,**k)
        return g_
def in_(p,q):
    c=False
    for i in range(len(q)):
        a,b=q[i],q[i-1]
        if (a[1]>p[1])!=(b[1]>p[1]) and p[0]<(b[0]-a[0])*(p[1]-a[1])/(b[1]-a[1])+a[0]: c=not c
    return c
def sm(p,n=12):
    o=[]; q=[p[0]]+p+[p[-1]]
    for i in range(1,len(q)-2):
        for k in range(n):
            t=k/n; o.append(tuple(.5*(2*q[i][j]+(q[i+1][j]-q[i-1][j])*t+(2*q[i-1][j]-5*q[i][j]+4*q[i+1][j]-q[i+2][j])*t*t+(3*q[i][j]-q[i-1][j]-3*q[i+1][j]+q[i+2][j])*t**3) for j in(0,1)))
    return o+[p[-1]]
P=lambda p:[(x*S,y*S) for x,y in p]; mix=lambda a,b,t:tuple(int(a[i]+(b[i]-a[i])*t) for i in range(3))
m=Image.new('RGB',(MW*S,MH*S)); d=Dr(m,OFF*S)
for y in range(MH*S): d.line([-OFF*S,y,MW*S,y],fill=mix((126,150,84),(150,136,82),min(1,max(0,(y/S-90)/150))))
for _ in range(400):
    x,y=g.uniform(-OFF,220),g.uniform(0,MH); r=g.uniform(4,13); t=min(1,max(0,(y-90)/150)); c=mix(g.choice(((112,140,76),(138,156,92),(122,138,78))),g.choice(((156,128,86),(136,136,72),(166,146,94))),t); d.ellipse([(x-r)*S,(y-r)*S,(x+r)*S,(y+r)*S],fill=c)
WEST=Image.new('RGB',(1,MH)); [WEST.putpixel((0,y),mix((150,163,92),(138,142,84),min(1,y/214))) for y in range(MH)]
FADE=Image.new('L',(MW,1)); [FADE.putpixel((x,0),max(0,int(255*(1-x/75)))) for x in range(MW)]
m.paste(WEST.resize(m.size),(0,0),FADE.resize(m.size))                     # from the battlefield's ground to its own, little by little
m=m.filter(ImageFilter.GaussianBlur(24)); d=Dr(m,OFF*S); keep=Image.new('L',(MW,MH)); k=Dr(keep,OFF)
def way(p,w,c,free=1.6):
    for x,y in sm(p,40): d.ellipse([(x-w/2)*S,(y-w/2)*S,(x+w/2)*S,(y+w/2)*S],fill=c)
    k.line(sm(p,12),fill=255,width=int(w+free*2+2))
def box(x,y,w,h,a,c,o=(44,32,26),lw=3):
    a=math.radians(a); q=[((x+p*math.cos(a)-r*math.sin(a))*S,(y+p*math.sin(a)+r*math.cos(a))*S) for p,r in((-w/2,-h/2),(w/2,-h/2),(w/2,h/2),(-w/2,h/2))]
    if c: d.polygon(q,fill=c)
    d.line(q+q[:2],fill=o,width=lw)
def free(x,y,r): k.ellipse([x-r,y-r,x+r,y+r],fill=255)
# the sea
coast=sm([(220,42),(200,51),(183,69),(172,92),(168,118),(171,144),(177,168),(188,192),(204,211),(222,222)]); sea=P(coast+[(222,120)])
d.polygon(sea,fill=(48,92,136)); d.line(P(coast),fill=(222,204,156),width=30); d.line(P([(x+1.6,y) for x,y in coast]),fill=(96,146,170),width=10); k.polygon(coast+[(222,120)],fill=255); k.line(coast,fill=255,width=8)
# the capital, over the corner
c0=(274,-97)
d.ellipse(P([(c0[0]-132,c0[1]-132),(c0[0]+132,c0[1]+132)]),fill=(176,166,146),outline=(66,54,48),width=20); k.ellipse([c0[0]-136,c0[1]-136,c0[0]+136,c0[1]+136],fill=255)
for r in(118,104): d.ellipse(P([(c0[0]-r,c0[1]-r),(c0[0]+r,c0[1]+r)]),outline=(138,126,108),width=6)
# rock that is not climbed, as at the quarry's north edge
rocks=[]
class Sheet:                                                               # what the mountains of the other plans ask for, over this one
    sz=m.size; m=m; d=ImageDraw.Draw(m); late=[]; sd=ImageDraw.Draw(Image.new('L',(8,8))); k=ImageDraw.Draw(Image.new('L',(8,8))); L=lambda s:Image.new('L',s.sz); _rock=TZ.Plano._rock
def mountain(l,close):
    C.W,C.H=MW,MH; s=Sheet(); s.late=[]; C.rock(s,l,close,(112,108,98),len(l)); [f(ImageDraw.Draw(m),*q) for f,q in s.late]
for p in([(-50,203),(-41,206),(-33,215),(-25,224),(-13,230),(-2,237),(10,241),(18,250),(19,262),(18,270)],[(46,270),(45,260),(52,250),(70,247),(92,252),(118,250),(140,254),(166,247),(196,250),(220,243)]):
    q=sm(p); a=q+([(-50,270)] if p[0][0]<0 else [(220,270)]); mountain([(x+OFF,y) for x,y in p],[(0,270)] if p[0][0]<0 else [(270,270)]); k.polygon(a,fill=255); k.line(q,fill=255,width=7); rocks.append(a)
stream=[(-50,167),(-24,172),(0,174),(30,180),(58,187),(84,188),(112,183),(140,176),(162,166),(176,157)]
way(stream,4.6,(70,110,132)); way(stream,3.2,(96,146,168))
# fields nobody has ploughed for twenty years, and the two that the town still works
G1,G2,G3=(150,140,84),(126,130,62),(208,176,84)
FI=[(62,112,24,18,4,1,3),(58,140,22,20,-3,0,3),(28,104,30,20,-5,1,4),(24,138,26,22,3,1,4),(30,162,28,14,5,0,4),(-16,98,28,22,4,1,9),(-20,128,26,24,-3,1,9),(-18,155,30,18,2,1,9),(-34,72,24,20,-6,1,9),(-27,189,30,16,3,1,9)]
for x,y,w,h,a,c in[(x,y,w,h,a,(G1 if old else G2) if STAGE<2 else (G3 if (x*7+y)%3 else G2)) for x,y,w,h,a,old,gone in FI if STAGE<gone and not(STAGE<2 and gone==9 and x!=-16 and x!=-20)]:
    box(x,y,w,h,a,c,(104,104,58),4); free(x,y,min(w,h)*.7)
    for i in range(int(w/2)):
        r=math.radians(a); u=-w/2+1+i*2; pt=lambda u,v:((x+u*math.cos(r)-v*math.sin(r))*S,(y+u*math.sin(r)+v*math.cos(r))*S); d.line([pt(u,-h/2+1),pt(u,h/2-1)],fill=(118,112,62) if c[0]==150 else (92,112,46) if c[0]==126 else (178,142,58),width=3)
ROAD=[(32,270),(35,250),(46,225),(62,204),(80,186),(98,165),(110,145),(114,122),(106,100),(92,78),(80,50),(70,24),(66,0)]
way([(8+16,270),(25,258),(24,244),(30,232),(41,230)],1.6,(140,112,76)); way([(66,200),(96,202),(126,200),(150,208),(176,217),(200,227),(222,230)],2.6,(158,132,90)); way([(131,200),(134,209)],1.8,(150,124,86))
way([(82,54),(62,52),(50,48)],2,(158,132,90)); way([(114,128),(134,123),(152,119),(168,118)],3.4,(158,132,90)); way([(112,142),(86,142),(70,140)],2.4,(158,132,90))
# the town's trodden ground
for x,y,r in((113,140,17),(120,122,17),(136,126,14),(104,118,12),(100,152,12),(150,119,10)): d.ellipse([(x-r)*S,(y-r)*S,(x+r)*S,(y+r)*S],fill=(156,132,94)); free(x,y,r+1)
way(ROAD,5,(104,96,84)); way(ROAD,4.4,(158,150,134)); road=sm(ROAD,40)
for x,y in road[::6]: d.line([(x-1.8)*S,y*S,(x+1.8)*S,y*S],fill=(128,120,106),width=2)
LV={1:[(100,104),(118,94),(142,96),(156,110),(158,128),(142,146),(118,154),(99,146),(92,124)],
 2:[(68,182),(68,160),(71,140),(73,122),(80,104),(94,86),(114,78),(134,86),(158,98),(168,108),(170,130),(166,158),(140,170),(112,177),(84,182)],
 3:[(50,180),(44,150),(44,120),(52,94),(66,72),(84,60),(106,58),(136,64),(174,80),(170,110),(172,140),(168,157),(140,170),(112,177),(84,182)],
 4:[(9,199),(5,178),(4,150),(6,118),(20,88),(46,68),(66,48),(92,40),(122,44),(152,56),(180,72),(170,110),(169,140),(172,166),(180,190),(170,206),(142,205),(112,208),(82,209),(62,206),(46,200)]}
POLY=sm(LV[STAGE]+LV[STAGE][:1],10) if STAGE else []
if STAGE>=3: way(stk0:=[(68,180),(68,160),(71,140),(73,122),(80,104),(94,86),(114,78),(134,86),(158,98),(166,106)],3,(168,146,108)); way([(112,142),(80,141),(58,140),(30,142)],3,(168,146,108)); way([(146,122),(142,150),(120,170)],2.8,(168,146,108))
if STAGE>=4: way([(50,180),(44,150),(44,120),(52,94),(66,72),(84,60),(106,58),(136,64),(170,80)],3,(168,146,108)); way([(30,142),(-20,142)],2.8,(168,146,108)); way([(66,200),(40,198),(20,196)],2.6,(168,146,108)); way([(20,196),(20,150),(24,112),(52,94)],2.4,(168,146,108))
SQ=[(122,134,15,12,'La plaza mayor')]*(STAGE>=2)+[(97,88,10,8,'El mercado'),(158,117,9,9,'El puerto'),(92,164,10,8,'La plaza del puente'),(52,141,9,8,'Las eras')]*(STAGE>=3)
if STAGE==2: SQ.append((97,88,9,7,'El mercado'))
for x,y,a,b,_ in SQ: d.ellipse([(x-a)*S,(y-b)*S,(x+a)*S,(y+b)*S],fill=(176,162,136),outline=(118,102,82),width=4); free(x,y,a)
way(ROAD,4.4,(158,150,134))
# the footprints, one side and the other every 20 squares, carrying on the quarry's
acc,last,side,pr,nxt=0,road[0],1,[],9
for i in range(1,len(road)):
    a,b=road[i-1],road[i]; acc+=math.dist(a,b)
    if acc>=nxt:
        n=math.dist(a,b) or 1; u=((b[0]-a[0])/n,(b[1]-a[1])/n); pr.append((b[0]-u[1]*9.6*side,b[1]+u[0]*9.6*side,math.degrees(math.atan2(u[1],u[0])))); side*=-1; nxt+=20
print([(round(a),round(b)) for a,b,_ in pr]); PIT=min(range(len(pr)),key=lambda i:math.dist(pr[i][:2],(122,136)))
for i,(x,y,a) in enumerate(pr):
    c=[(108,136,66),(74,128,140),(104,112,60),(116,144,70)][i%4]
    if i==PIT: c=(112,88,64) if STAGE<2 else (92,144,150)
    d.ellipse([(x-5.9)*S,(y-5.5)*S,(x+5.9)*S,(y+5.5)*S],fill=(98,84,60)); d.ellipse([(x-4.9)*S,(y-4.3)*S,(x+4.9)*S,(y+4.9)*S],fill=c); free(x,y,8)
    if i==PIT:
        for r in(5.9,4.9) if STAGE<2 else (5.9,): d.ellipse([(x-r)*S,(y-r)*S,(x+r)*S,(y+r)*S],outline=(62,46,34),width=4)
        if not STAGE: box(x,y,2.6,2.6,0,(138,104,66))
# the town: the old walls to the knee, and the shacks that lean on them
px,py=pr[PIT][:2]; big=(133,112); OLD=[]
for x,y,w,h,a in((96,128,8,6,4),(97,138,7,6,-3),(95,110,7,6,14),(88,120,7,6,8),(86,131,7,5,0),(120,150,8,6,28),(110,162,8,6,40),(92,152,7,6,48),(84,162,8,6,46),(128,144,7,6,14),(140,138,8,6,-6),(142,128,6,5,0),(118,97,8,6,-14),(94,96,7,6,-16),(152,111,7,5,0),(150,128,7,6,4),(101,170,7,5,44),(122,163,7,5,20),(80,146,6,5,10),(146,100,7,6,10),(122,86,6,5,-18)):
    if min(math.dist((x,y),q[:2]) for q in pr)<9.4:
        c=[(x+a,y+b) for a in range(-14,15,2) for b in range(-14,15,2) if min(math.dist((x+a,y+b),q[:2]) for q in pr)>9.6 and min(math.dist((x+a,y+b),q) for q in road[::5])>7.5 and all(math.dist((x+a,y+b),o)>9.5 for o in OLD) and math.dist((x+a,y+b),(133,112))>15 and 78<x+a<152 and y+b>90 and math.dist((x+a,y+b),(122,86))>10 and math.dist((x+a,y+b),(118,97))>9]
        if not c: print('no room',x,y); continue
        x,y=min(c,key=lambda q:math.dist(q,(x,y)))
    OLD.append((x,y)); free(x,y,6)
    if STAGE<2 or not in_((x,y),POLY): box(x,y,w,h,a,(140,130,112),(92,88,84),7)
WOOD=((150,110,70),(132,94,60),(166,124,80)); TILE=((158,78,60),(146,70,58),(170,92,66),(120,92,84),(150,110,70))
for i,(x,y) in enumerate(OLD):
    if STAGE and in_((x,y),POLY):
        if any(math.hypot((x-a)/(p+3),(y-b)/(q+3))<1 for a,b,p,q,_ in SQ): continue
        if STAGE>1 or i%3: box(x,y,7,5.6,g.uniform(-14,14),g.choice(WOOD if STAGE<3 else TILE),(60,40,32)); continue
    if STAGE or i%7==5: continue
    box(x+g.uniform(-1,1),y+g.uniform(-1,1),g.uniform(4,5.6),g.uniform(3.4,4.4),g.uniform(-20,30),g.choice(((122,86,56),(104,74,52),(136,104,68),(178,160,122))),(54,38,28))
box(*big,18,11,3,(120,70,54),(46,32,28),5); d.line([(big[0]-9)*S,(big[1]-.5)*S,(big[0]+9)*S,(big[1]+.5)*S],fill=(80,44,36),width=5); box(big[0]+6,big[1]+2.5,4.6,4,3,(84,66,54)); free(*big,11)
box(159,126,10,5,2,(112,84,60)); d.line([154*S,126*S,164*S,126*S],fill=(74,54,40),width=4); free(159,126,7)
box(173,118,14,3,0,(150,144,132),(80,74,70)); box(178,122.4,8,3.2,4,(104,70,46)); box(171.4,112,5,3,0,(150,144,132),(80,74,70))
# the stockade
stk=sm([(68,180),(68,160),(71,140),(73,122),(80,104),(94,86),(114,78),(134,86),(158,98),(166,106)]); 
gate=lambda a:min(min(math.dist(a,q) for q in road),9)>4.4 and abs(a[1]-141)>2.8
if STAGE<3:
    for a,b in zip(stk,stk[1:]):
        if gate(a): d.line(P([a,b]),fill=(74,52,36) if STAGE!=1 else (96,76,54),width=9 if STAGE!=1 else 5)
    k.line(stk,fill=255,width=5)
else:
    n={3:15,4:20}[STAGE]; q=[p for p in POLY if not(p[0]>166 and 74<p[1]<(168 if STAGE<4 else 184))]
    for a,b in zip(POLY,POLY[1:]):
        if a in q and b in q and gate(a) and min(math.dist(a,z) for z in sm(stream,20))>(3.4 if STAGE==4 else 0): d.line(P([a,b]),fill=(58,52,50),width=19); 
    for a,b in zip(POLY,POLY[1:]):
        if a in q and b in q and gate(a) and min(math.dist(a,z) for z in sm(stream,20))>(3.4 if STAGE==4 else 0): d.line(P([a,b]),fill=(168,160,148),width=10)
    k.line(POLY,fill=255,width=6)
HS=list(OLD)
ST=[road]+([sm(q,20) for q in([(114,128),(134,123),(152,119),(168,118)],[(112,142),(80,141),(58,140),(30,142)])])+([sm(stk0,20),sm([(146,122),(142,150),(120,170)],20)] if STAGE>2 else [])+([sm(q,20) for q in([(50,180),(44,150),(44,120),(52,94),(66,72),(84,60),(106,58),(136,64),(170,80)],[(66,200),(40,198),(20,196)],[(20,196),(20,150),(24,112),(52,94)],[(66,200),(96,202),(130,199),(170,203)])] if STAGE>3 else [])
SS=sm(stream,20)
for _ in range({0:0,1:60,2:2600,3:9000,4:20000}[STAGE]):
    x,y=g.uniform(4,190),g.uniform(42,208)
    if not in_((x,y),POLY) or min(math.dist((x,y),p) for p in POLY)<5.5 or any(math.dist((x,y),o)<8.6 for o in HS): continue
    if math.dist((x,y),(133,112))<14 or abs(x-159)<9 and abs(y-126)<6 or min(math.dist((x,y),p) for p in SS)<6.5 or min(math.dist((x,y),p) for p in coast)<7: continue
    if any(math.dist((x,y),p[:2])<9.4 for p in pr) or any(math.hypot((x-a)/(p+4.4),(y-b)/(q+4.4))<1 for a,b,p,q,_ in SQ) or math.dist((x,y),(84,60))<9 or math.dist((x,y),(70,215))<8: continue
    if STAGE<4 and any(abs(x-f[0])<f[2]/2+4 and abs(y-f[1])<f[3]/2+4 for f in FI if STAGE<f[6]): continue
    e,near=min((math.dist((x,y),z),(l,i)) for l,q in enumerate(ST) for i,z in enumerate(q))
    if e<6.4: continue
    q=ST[near[0]]; i=min(near[1],len(q)-2); a=math.degrees(math.atan2(q[i+1][1]-q[i][1],q[i+1][0]-q[i][0]))
    HS.append((x,y)); free(x,y,6); box(x,y,g.uniform(6,7.6),g.uniform(4.8,6),a,g.choice(WOOD if STAGE<3 else TILE),(60,40,32))
if STAGE: print('stage',STAGE,'houses',sum(in_(h,POLY) for h in HS))
if STAGE>=2:
    for x,y in((-2,110),(-2,140),(-36,150),(-30,88)): box(x,y,7,5,8,(150,110,70),(60,40,32)); free(x,y,6)
if STAGE>=4: box(20,176,4,9,0,(156,150,136),(70,64,60),4)
if STAGE>=3: box(172,132,12,2.6,0,(150,144,132),(80,74,70)); box(182,128,8,3,-6,(120,84,56)); box(184,136,7,3,8,(150,70,60)); k.polygon(POLY,fill=0) if 0 else None
# bridge, toll tower, old inn
box(79,187,5.4,8,42,(156,150,136),(70,64,60),4); free(79,187,6)
box(84.4,60,11,6,-20,(132,126,116),(52,46,44),5); box(84.4,60,4.4,6.6,-20,(158,150,134),(52,46,44),2); free(84,60,10)
box(36,216,13,8,-50,(110,82,62),(48,36,30),4); d.line([(36-4.2)*S,(216+5)*S,(36+4.2)*S,(216-5)*S],fill=(74,54,42),width=4); box(26,210,7,5,-50,(96,74,58)); free(36,216,10); free(26,210,6)
# where the companies stop
d.ellipse([30*S,40*S,54*S,56*S],fill=(168,146,100)); free(42,48,14)
for i in range(5): box(35+i*3.6,45+((i-2)**2)*.4,2.6,1.6,0,((168,60,52),(196,150,70))[i%2])
# the watch hill, two steps
for q,c in(((134,226,24,14),(142,132,82)),((136,224,14,8),(152,142,92))):
    x,y,a,b=q; d.ellipse([(x-a)*S,(y-b)*S,(x+a)*S,(y+b)*S],fill=c,outline=(66,58,50),width=12); d.arc([(x-a)*S+3,(y-b)*S+7,(x+a)*S-3,(y+b)*S+3],10,170,fill=(204,190,150),width=4); free(x,y,a if a<20 else 17)
box(134,212.4,5,4,0,(168,148,106),(96,80,58),2); box(133,217,4,3,0,(168,148,106),(96,80,58),2); box(138,223,3,2.4,0,(84,62,44))
# graves of the carters, west of the road
for i in range(4):
    for j in range(3): box(80+i*2.2-14,212+j*2.8,.8,1.2,0,(196,192,180),(80,74,70),2)
free(70,215,7)
trees=[]
for _ in range(30000):
    x,y=g.uniform(-48,218),g.uniform(2,268)
    if keep.getpixel((int(x+OFF),int(y))) or STAGE>1 and in_((x,y),POLY) and g.random()<.93: continue
    n=math.sin(x*.07+1)+math.sin(y*.06+x*.03)+math.sin((x-y)*.045)
    if g.random()>(.8 if n>1 else .05): continue
    if any(math.hypot(x-a,y-b)<2.7 for a,b in trees): continue
    trees.append((x,y))
    if len(trees)>760: break
for x,y in sorted(trees,key=lambda t:t[1]):
    r=g.uniform(9,16); X,Y=x*S,y*S; c=mix(g.choice(((66,110,58),(84,126,64),(54,96,60))),g.choice(((96,116,56),(122,112,56),(74,104,62))),min(1,max(0,(y-110)/120)))
    d.ellipse([X-r+5,Y-r+6,X+r+5,Y+r+6],fill=(78,76,50)); d.regular_polygon((X,Y,r),9,rotation=g.uniform(0,40),fill=c,outline=tuple(v-28 for v in c))
for _ in range(90):
    x,y=g.uniform(-46,216),g.uniform(212,245)
    if keep.getpixel((int(x+OFF),int(y))): continue
    v=g.randint(120,156); r=g.uniform(5,12); d.regular_polygon((x*S,y*S,r),6,rotation=g.uniform(0,60),fill=(v,v-4,v-12),outline=(70,64,58))
for x,y in((20,214),(100,218),(172,230),(-24,40),(140,30),(18,20),(-8,222),(196,238)): d.ellipse([x*S-9,y*S-9,x*S+9,y*S+9],fill=(140,44,40),outline='white',width=3)
TU=sm([(138,322),(147,298),(182,281),(228,273)],14)
TT=[(a[0]+(b[0]-a[0])*t/6,a[1]+(b[1]-a[1])*t/6) for a,b in zip(TU,TU[1:]) for t in range(6)]
for w_,c_ in((26.6,(66,60,58)),(25,(38,34,36))):
    for x,y in TT: d.ellipse([(x-w_)*S,(y-w_)*S,(x+w_)*S,(y+w_)*S],fill=c_)
if STAGE<2:
    gr=__import__("random").Random(8); L=[]
    for _ in range(4000):
        x,y=gr.uniform(16,54),gr.uniform(244.5,256.5); r=gr.uniform(1.1,3.1)*(1-abs(y-250.5)/16)
        if abs(x-24.3)<1.5+r*.8 or abs(y-250.5)>6.2-r*.5 or any(math.dist((x,y),(a,b))<(r+c)*.66 for a,b,c in L): continue
        L.append((x,y,r))
    for x,y,r in sorted(L,key=lambda v:v[1]):
        n=gr.choice((6,7,8)); t0=gr.uniform(0,6); q=[(x+r*gr.uniform(.8,1.08)*math.cos(t0+i*6.283/n),y+r*gr.uniform(.8,1.08)*math.sin(t0+i*6.283/n)) for i in range(n)]
        d.polygon(P([(u+.4,v+.6) for u,v in q]),fill=(58,50,42)); c=gr.randint(-14,12); d.polygon(P(q),fill=(142+c,136+c,126+c),outline=(74,68,62)); d.polygon(P([(x+(u-x)*.5-.2*r,y+(v-y)*.5-.25*r) for u,v in q]),fill=(164+c,158+c,146+c))
if globals().get('BARE'): m.save(BARE)
if STAGE or os.environ.get('CLEAN'): raise SystemExit
# how far it will go
lim=[p for p in sm(LV[4]+LV[4][:1],20) if not(p[0]>166 and 74<p[1]<184)]
for i in range(0,len(lim)-4,10): 
    if math.dist(lim[i],lim[i+4])<20: d.line(P(lim[i:i+5]),fill=(250,240,150),width=9)
im=Image.new('RGB',(W,H),(252,244,228)); im.paste(m,(X0,Y0)); d=ImageDraw.Draw(im)
d.rectangle([X0-3,Y0-3,X0+MW*S+2,Y0+MH*S+2],outline=(70,52,40),width=5); d.text((X0,16),'El camino de la piedra, y Ninguna Parte',font=F(42),fill=(46,34,34))
def B(x,y,t,a='mm'):
    X,Y=T(x,y); q=d.textbbox((X,Y),t,font=F(24),anchor=a); d.rectangle([q[0]-8,q[1]-6,q[2]+8,q[3]+8],fill=(250,244,226),outline=(92,70,48),width=2); d.text((X,Y),t,font=F(24),fill=(50,38,28),anchor=a)
B(72,4,'Al Alto y a la capital','lm'); B(50,266,'A la cantera (derrumbe)','lm'); B(198,116,'El golfo'); B(217,236,'A la orilla del golfo','rm'); B(217,8,'La capital','rm'); B(-44,58,'Hasta aquí crecerá tu ciudad','lm')
L=[('El derrumbe, y el sendero que lo rodea',(33,262)),('Los hoyos',(pr[2][0],pr[2][1])),('La posada vieja, vacía',(42,206)),('El cementerio de los carreteros',(75,220)),('El puente: la entrada del sur',(88,192)),('Ninguna Parte',(108,132)),('La casa grande',(133,108)),('El hoyo de las subastas',(px+4.5,py-5)),('Las cuadras: ahí encierran a la gente',(160,132)),('El muelle viejo, con la barca',(183,116)),('Los campos sin arar',(12,121)),('El peaje: la entrada del norte',(95,58)),('El campo de los viajeros',(42,37)),('El alto del vigía: se ve el pueblo de frente',(146,221)),('La muralla de la capital. Aquí no hay puerta',(204,20)),('El túnel de la ciudad de acero',(196,264))]
for i,(t,p) in enumerate(L):
    X,Y=T(*p); d.ellipse([X-22,Y-22,X+22,Y+22],fill=(166,30,34),outline='white',width=4); d.text((X,Y-2),str(i+1),font=F(24),fill='white',anchor='mm')
    X,Y=X0+MW*S+56,Y0+40+i*92; d.ellipse([X-24,Y-24,X+24,Y+24],fill=(166,30,34),outline='white',width=4); d.text((X,Y-2),str(i+1),font=F(26),fill='white',anchor='mm'); d.text((X+44,Y-2),t,font=F(31),fill=(46,34,34),anchor='lm'); assert X+44+d.textlength(t,font=F(31))<W-8,t
Y=Y0+40+16*92; d.ellipse([X-10,Y-10,X+10,Y+10],fill=(140,44,40),outline='white',width=3); d.text((X+44,Y-2),'Criaturas',font=F(31),fill=(46,34,34),anchor='lm')
Y+=92; box_=[X-24,Y-18,X+24,Y+18]; d.rectangle(box_,fill=(140,130,112),outline=(92,88,84),width=7); d.text((X+44,Y-2),'Paredes viejas: serán tus solares',font=F(31),fill=(46,34,34),anchor='lm')
im.save('docs/zonas/camino-plano.png'); print(im.size,len(trees))
