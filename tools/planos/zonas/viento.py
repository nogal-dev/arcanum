"""The city of wind, from above: python tools/planos/zonas/viento.py <out.jpg> [whole]   (CLEAN=1: no numbers, labels or frame)
It was one island, and it broke: every piece keeps the edge it had, so they fit. Three are missing. `whole` draws the good ending, with all of them back.
The pieces are cut in the place they had; OFF says how far each has drifted. Made by people who fly: there are no streets. One square is 1.5 m."""
import sys,os,math,random
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
MW,MH,S=274,216,9; SZ=(MW*S,MH*S); CLEAN=os.environ.get('CLEAN')
F=lambda s:ImageFont.truetype('C:/Windows/Fonts/seguisb.ttf',s) if s<40 else ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',s)
INK=(40,34,30); mix=lambda a,b,t:tuple(int(x+(y-x)*t) for x,y in zip(a,b)); P=lambda q:[(x*S,y*S) for x,y in q]
def sm(p,n=14):
    o=[]; q=[p[0]]+list(p)+[p[-1]]
    for a,b,c,d in zip(q,q[1:],q[2:],q[3:]):
        for k in range(n): t=k/n; o.append(tuple(.5*(2*b[i]+(c[i]-a[i])*t+(2*a[i]-5*b[i]+4*c[i]-d[i])*t*t+(3*b[i]-a[i]-3*c[i]+d[i])*t**3) for i in(0,1)))
    return o+[p[-1]]
def inside(x,y,q):
    c=False
    for (a,b),(e,f) in zip(q,q[1:]+q[:1]):
        if (b>y)!=(f>y) and x<(e-a)*(y-b)/(f-b)+a: c=not c
    return c
def crack(a,b):                                                            # a broken edge; the same one seen from either side
    if a>b: return crack(b,a)[::-1]
    g=random.Random(repr((a,b))); l=math.dist(a,b); n=max(3,int(l/5)); nx,ny=(b[1]-a[1])/l,(a[0]-b[0])/l; o=[a]
    for i in range(1,n): t=i/n+g.uniform(-.25,.25)/n; k=(1 if i%2 else -1)*g.uniform(.6,2.9); o.append((a[0]+(b[0]-a[0])*t+nx*k,a[1]+(b[1]-a[1])*t+ny*k))
    return o+[b]
def shore(a,b): g=random.Random(repr((a,b))); return [a]+[(a[0]+(b[0]-a[0])*t+g.uniform(-1,1),a[1]+(b[1]-a[1])*t+g.uniform(-1,1)) for t in(.25,.5,.75)]+[b]
RIM=[]
def piece(*n):                                                             # its corners in order; 'o' after one: from there to the next it is the old outer edge
    c=[]; i=0
    while i<len(n): out=i+1<len(n) and n[i+1]=='o'; c.append((n[i],out)); i+=2 if out else 1
    o=[]
    for (a,out),(b,_) in zip(c,c[1:]+c[:1]): out and RIM.append(shore(a,b)); o+=(shore if out else crack)(a,b)[:-1]
    return o
O1,O2,O3,O4,O6,O7=(150,60),(86,54),(56,66),(36,94),(76,158),(130,158); I1,I2,I3,I4,I5,I6=(128,88),(124,124),(84,92),(80,122),(58,96),(54,126)
A=((130,57),(106,54),(112,66),(124,68)); B=((118,159),(94,160),(98,146),(113,146)); C=((78,93),(66,95),(68,82),(77,81)); EW,DW=(32,122),(50,149)
CUT=dict(big=piece(O1,'o',(178,57),'o',(212,67),'o',(236,86),'o',(251,106),'o',(235,128),'o',(206,147),'o',(170,160),'o',O7,I2,I1),farm=piece(O2,'o',A[1],A[2],A[3],A[0],'o',O1,I1,I3),young=piece(I4,I2,O7,'o',B[0],B[3],B[2],B[1],'o',O6),
    guest=piece(O3,'o',O2,I3,C[0],C[3],C[2],C[1],I5),a=piece(A[1],'o',A[0],A[3],A[2]),b=piece(B[2],B[3],B[0],'o',B[1]),c=piece(*C),d=piece(I6,I4,O6,'o',DW),e=piece(O4,I5,I6,EW,'o'),f=piece(EW,I6,DW,'o',(37,140),'o'),
    l1=piece(I3,I1,I2,I4),l2=piece(I5,C[1],C[0],I3,I4,I6),l3=piece(O4,'o',O3,I5))
def split(q,a,b):                                                          # a piece broken in two, from one of its corners to another
    n=lambda p:min(range(len(q)),key=lambda i:math.dist(q[i],p)); i,j=n(a),n(b); c=crack(q[i],q[j]); return q[i:j+1]+c[::-1][1:-1],q[j:]+q[:i+1]+c[1:-1]
CUT['rayo'],CUT['horca']=split(CUT.pop('l1'),(108,91),(102,123)); CUT['feria'],CUT['planta']=split(CUT.pop('l2'),(82,107),(56,111)); CUT['exilio']=CUT.pop('l3')     # the five that were lost, one in each group of islands
SOIL=dict(rayo=(172,176,200),horca=(132,124,112),feria=(228,200,138),planta=(128,172,98),exilio=(200,202,162))      # each comes back with something of where it was
OFF=dict(big=(0,0),farm=(-26,-30),young=(-20,32),guest=(-44,-46),a=(-20,-47),b=(-8,49),c=(-36,-16),d=(-31,48),e=(-27,12),f=(-30,20))
THICK=dict(big=9,farm=6,young=6,guest=5,a=3,b=3,c=3,d=4,e=3,f=3,rayo=6,horca=6,feria=4,planta=4,exilio=3); HIGH=dict(big=0,farm=18,young=-12,guest=30,a=8,b=-6,c=14,d=-20,e=-26,f=-24)
LOST=tuple(SOIL); at=lambda nm:[(x+OFF[nm][0],y+OFF[nm][1]) for x,y in CUT[nm]]
IS={k:(at(k),THICK[k],HIGH[k]) for k in OFF}                               # edge, how thick it looks, how much higher than the great one
BROOK=sm([(158,80),(150,76),(139,76),(124,80),(112,77),(103,91),(101,104),(93,114),(87,124),(83,138),(84,159)])   # a stream from when it was one; dry now, and cut at every edge
HOLE=(168,106); ROOF=((88,132,186),(120,160,204),(140,118,180),(92,160,172)); PATH=sm([(145,121),(140,117),(135,120),(130,113)])
JUMP,HATCH,RULE,NETS=(123,112),(146,120),(226,104),(79,164)
def foot(o):                                                               # where the covered bridge to a piece goes, clear of the stream
    u,v=OFF[o]; c=lambda q,a,b:[p for p in q if min(math.dist((p[0]-a,p[1]-b),r) for r in BROOK)>7]; return near(c(at('big'),0,0),c(at(o),u,v))
def near(a,b): return min(((math.dist(p,q),p,q) for p in a for q in b))[1:]
def towers():
    g=random.Random(9); o=[]
    for nm,n,lo,hi in(('big',46,2.5,4.8),('young',8,2.2,3.4),('farm',4,2,2.8)):
        q=IS[nm][0]; xs=[p[0] for p in q]; ys=[p[1] for p in q]; k=t=0; br=[(x+OFF[nm][0],y+OFF[nm][1]) for x,y in BROOK]
        while k<n and t<9000:
            t+=1; x,y,r=g.uniform(min(xs),max(xs)),g.uniform(min(ys),max(ys)),g.uniform(lo,hi)
            if not all(inside(x+(r+1.6)*math.cos(a),y+(r+1.6)*math.sin(a),q) for a in(0,1,2,3,4,5,6)) or any(math.hypot(x-a,y-b)<r+c+2.2 for a,b,c,*_ in o) or math.hypot(x-HOLE[0],y-HOLE[1])<26 or math.hypot(x-RULE[0],y-RULE[1])<16+r or min(math.hypot(x-a,y-b) for a,b in PATH)<r+3.4 or min(math.hypot(x-a,y-b) for a,b in br)<r+2.2 or nm=='young' and math.hypot(x-NETS[0],y-NETS[1])<12+r or nm=='big' and min(math.hypot(x-201,y-72),math.hypot(x-201,y-137.5))<7+r or nm=='farm' and (x<93 and y>34 or math.hypot(x-105,y-41)<8+r): continue
            o.append((x,y,r,g.randrange(4),nm)); k+=1
    return o
TW=towers()
def draw(whole=False):
    g=random.Random(3); m=Image.new('RGB',SZ,(150,178,128)); d=ImageDraw.Draw(m)
    names=list(OFF)+(list(LOST) if whole else []); edge=lambda nm:CUT[nm] if whole else at(nm)
    mv=lambda nm,x,y:(x-OFF[nm][0],y-OFF[nm][1]) if whole else (x,y)       # things are written where they fly; whole, they go back with their piece
    # the country far below, small and hazy
    for _ in range(330): x,y,w=g.uniform(-5,MW),g.uniform(-5,MH),g.uniform(3,10); t=g.uniform(-.3,.3); r=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t)); d.polygon(P([r(0,0),r(w,0),r(w,w*.7),r(0,w*.7)]),fill=g.choice(((166,188,126),(190,188,122),(130,164,112),(150,176,120),(178,170,118))))
    d.line(P(sm([(-4,150),(40,136),(90,150),(150,140),(200,160),(278,146)])),fill=(112,160,186),width=34); d.line(P(sm([(150,-4),(156,50),(140,110),(160,150),(150,220)])),fill=(206,190,150),width=12); d.line(P(sm([(-4,60),(70,70),(156,50),(278,70)])),fill=(206,190,150),width=9)
    for _ in range(420): x,y=g.choice(((40,90),(200,40),(70,190),(240,180),(120,80)));  x+=g.gauss(0,13); y+=g.gauss(0,9); d.ellipse(P([(x-.8,y-.8),(x+.8,y+.8)]),fill=(96,136,92))
    m=m.filter(ImageFilter.GaussianBlur(3)); m=Image.blend(m,Image.new('RGB',SZ,(176,206,222)),.34); sh=Image.new('L',SZ); sd=ImageDraw.Draw(sh)
    for nm in names: o=20+(0 if whole else HIGH[nm]*.22); sd.polygon(P([(x+o,y+o*.9) for x,y in edge(nm)]),fill=120)
    m.paste((52,76,84),(0,0),sh.filter(ImageFilter.GaussianBlur(14)))
    def clouds(seed,n,al,sc=1):
        g2=random.Random(seed); c=Image.new('L',SZ); cd=ImageDraw.Draw(c)
        for _ in range(n):
            x,y=g2.uniform(0,MW),g2.uniform(0,MH)
            for _ in range(8): u,v,r=x+g2.gauss(0,10*sc),y+g2.gauss(0,3*sc),g2.uniform(3,7)*sc; cd.ellipse(P([(u-r,v-r*.7),(u+r,v+r*.7)]),fill=al)
        m.paste((250,252,253),(0,0),c.filter(ImageFilter.GaussianBlur(20)))
    clouds(5,13,150)
    gl=Image.new('RGB',SZ); gd=ImageDraw.Draw(gl); d=ImageDraw.Draw(m)
    if not whole:
        # the ropes that once tied the last one, and the winds that go from one piece to the next
        
        for o in('e','d'): a,b=near(at(o),at('f')); d.line(P(sm([a,((a[0]+b[0])/2-2,(a[1]+b[1])/2+1),b])),fill=(96,70,50),width=10)
        for (x,y),(u,v) in(((13,110),(6,99)),((24,110),(23,97)),((14,48),(5,58))): d.line(P(sm([(x,y),((x+u)/2+1.5,(y+v)/2),(u,v)])),fill=(96,70,50),width=9); d.line(P([(u,v),(u-1,v+1.2)]),fill=(96,70,50),width=4); d.line(P([(u,v),(u+1,v+1.3)]),fill=(96,70,50),width=4)
        for n1,n2,k in(('guest','farm',-3),('guest','c',3),('farm','a',3),('c','e',5),('d','young',3),('young','b',-3)):
            a,b=near(at(n1),at(n2)); a,b=(a,b); wind(d,a,b,k)
        wind(d,(109,15),(160,58),12); wind(d,(109,203),(150,161),-10); wind(d,(44,76),(60,156),-10)
    def land(nm):
        q,h=edge(nm),THICK[nm]; cx=sum(p[0] for p in q)/len(q); cy=sum(p[1] for p in q)/len(q)
        for i in range(h*3,-1,-1): t=i/(h*3); k=1-.10*t; d.polygon(P([(cx+(x-cx)*k,cy+(y-cy)*k+i/3+.6) for x,y in q]),fill=mix((132,112,98),(74,62,62),t) if i%4 else (92,78,74))
    def top(nm):
        q,h=edge(nm),THICK[nm]; d.polygon(P(q),fill=SOIL.get(nm,(170,200,126))); d.line(P(q+q[:1]),fill=(118,84,58) if whole else (232,240,214),width=11 if whole else 6,joint='curve')
        gg=random.Random(nm)
        for _ in range(int(h*h*3)): x,y=gg.uniform(min(p[0] for p in q),max(p[0] for p in q)),gg.uniform(min(p[1] for p in q),max(p[1] for p in q)); inside(x,y,q) and d.line(P([(x,y),(x+gg.uniform(-.5,.9),y-.9)]),fill=mix(SOIL[nm],(60,70,50),.25) if nm in SOIL else (128,168,96),width=3)
        if nm in('big','farm','young','horca'):                               # the stream, as much of it as this piece has
            o=(0,0) if whole else OFF[nm]; l=Image.new('L',SZ); ImageDraw.Draw(l).polygon(P(q),fill=255); w=Image.new('RGB',SZ); wd=ImageDraw.Draw(w); lm=Image.new('L',SZ); ld=ImageDraw.Draw(lm); b=P([(x+o[0],y+o[1]) for x,y in BROOK])
            wd.line(b,fill=(150,134,96),width=28,joint='curve'); wd.line(b,fill=(96,172,208) if whole else (204,190,146),width=18,joint='curve'); ld.line(b,fill=255,width=28,joint='curve'); m.paste(w,(0,0),ImageChops.multiply(l,lm))
            if not whole: [d.ellipse([x-5,y-4,x+5,y+4],fill=(168,160,140)) for x,y in b[6::11] if inside(x/S,y/S,q)]
    for nm in(names if whole else('e','f','d','c','guest','a','b','farm','young','big')):
        land(nm); whole or top(nm)
    if whole:
        for nm in names: top(nm)
        for q in RIM: d.line(P(q),fill=(232,240,214),width=12,joint='curve')
        for nm in names:                                                   # the cracks, full of new earth and with things growing along them
            q=CUT[nm]; gg=random.Random(nm+'x')
            for (x,y),(u,v) in zip(q,q[1:]+q[:1]):
                if sum(min(math.dist(((x+u)/2,(y+v)/2),p) for p in CUT[o])<2.5 for o in names)>1 and gg.random()<.5: a,b=(x+u)/2+gg.uniform(-1,1),(y+v)/2+gg.uniform(-1,1); d.ellipse(P([(a-1,a and b-1),(a+1,b+1)]),fill=gg.choice(((92,150,86),(110,168,96),(236,196,96),(226,110,120))),outline=(60,92,58),width=2)
    else:
        for o in('farm','young'):                                          # the bridges nobody explains, under feast-day cloth
            a,b=foot(o); u=((b[0]-a[0]),(b[1]-a[1])); l=math.hypot(*u); u=(u[0]/l,u[1]/l); a=(a[0]-u[0]*2.4,a[1]-u[1]*2.4); l+=4.8; n=(-u[1]*2,u[0]*2); N=int(l/1.7)
            for i in range(N): s,e=l*i/N,l*(i+1)/N; d.polygon(P([(a[0]+u[0]*s+n[0],a[1]+u[1]*s+n[1]),(a[0]+u[0]*e+n[0],a[1]+u[1]*e+n[1]),(a[0]+u[0]*e-n[0],a[1]+u[1]*e-n[1]),(a[0]+u[0]*s-n[0],a[1]+u[1]*s-n[1])]),fill=((204,84,70),(244,226,180),(86,140,166),(236,182,86))[i%4],outline=(92,60,50),width=2)
    ways=[PATH] if not whole else [PATH+sm([(130,113),(116,110),(100,112),(88,106),(70,110),(46,108)]),sm([(150,100),(136,96),(122,92),(112,86),(98,86),(76,74)]),sm([(150,122),(132,134),(112,132),(92,134),(66,140)])]
    for w in ways: d.line(P(w),fill=(190,176,124),width=15,joint='curve'); d.line(P(w),fill=(206,192,142),width=7,joint='curve')
    x,y=HATCH; d.rectangle(P([(x-1.9,y-1.5),(x+1.9,y+1.5)]),fill=(66,52,46) if whole else (112,80,58),outline=(54,40,34),width=5); d.line(P([(x,y-1.5),(x,y+1.5)]),fill=(54,40,34),width=3)
    x,y=JUMP
    if whole: d.polygon(P([(x+4,y-3),(x-4,y-3),(x-4,y+3),(x+4,y+3)]),fill=(178,172,160),outline=(78,70,68),width=5); [d.ellipse(P([(x-3+(i*7%7)-.6,y-2+(i*5%5)-.6),(x-3+(i*7%7)+.6,y-2+(i*5%5)+.6)]),fill=((226,96,112),(246,214,110),(240,240,244))[i%3]) for i in range(12)]; [d.ellipse(P([(x-3+(i*3%7)-.6,y-2+(i*2%5)-.6),(x-3+(i*3%7)+.6,y-2+(i*2%5)+.6)]),fill=((226,96,112),(246,214,110),(240,240,244))[i%3]) for i in range(14)]
    else: d.polygon(P([(x+6,y-2.6),(x-6,y-2),(x-6,y+2),(x+6,y+2.6)]),fill=(178,172,160),outline=(78,70,68),width=5); [d.ellipse(P([(x-3+i*1.7-.6,y-.6+(i%2)),(x-3+i*1.7+.6,y+.6+(i%2))]),fill=((226,96,112),(246,214,110),(240,240,244))[i%3]) for i in range(4)]
    def tree(x,y,fruit=None,s=1): d.ellipse(P([(x-1.7*s,y-1*s),(x+2.3*s,y+2.4*s)]),fill=(108,146,84)); d.ellipse(P([(x-1.9*s,y-1.9*s),(x+1.9*s,y+1.9*s)]),fill=(92,150,86),outline=(52,92,58),width=3); fruit and d.ellipse(P([(x+.2,y-.9),(x+1.1,y)]),fill=fruit)
    fb=[(x+OFF['farm'][0],y+OFF['farm'][1]) for x,y in BROOK]
    for i in range(5):                                                     # orchards, and the nets that drink from the clouds
        for j in range(4):
            x,y=65+i*6,39+j*4.9
            if all(inside(x+u,y+v,at('farm')) for u in(-2.4,2.4) for v in(-2.4,2.4)) and min(math.dist((x,y),p) for p in fb)>3.6: tree(*mv('farm',x,y),(232,120,84))
    for nm,a,b in(('farm',(106,32),(116,36)),('farm',(96,55),(104,50)),('big',(196,69),(206,75)),('big',(196,140),(207,135))):
        a,b=mv(nm,*a),mv(nm,*b); d.line(P([(a[0]+1.5,a[1]+2),(b[0]+1.5,b[1]+2)]),fill=(116,150,92),width=14); d.line(P([a,b]),fill=(236,246,250),width=14); d.line(P([a,b]),fill=(150,190,206),width=3); [d.ellipse(P([(x-.9,y-.9),(x+.9,y+.9)]),fill=(110,80,58)) for x,y in(a,b)]
    x,y=mv('farm',105,42); d.ellipse(P([(x-3,y-2.5),(x+3,y+2.5)]),fill=(96,168,200),outline=(228,224,210),width=6)
    x,y=mv('young',*NETS); d.ellipse(P([(x-10,y-7),(x+10,y+7)]),fill=(126,158,152),outline=(110,80,58),width=9)      # where the young learn: a net over nothing
    for i in range(-9,10,3): h=6.6*math.sqrt(max(0,1-(i/10)**2)); d.line(P([(x+i,y-h),(x+i,y+h)]),fill=(238,230,206),width=3)
    for i in range(-5,6,3): h=9.6*math.sqrt(max(0,1-(i/7)**2)); d.line(P([(x-h,y+i),(x+h,y+i)]),fill=(238,230,206),width=3)
    def house(x,y,c=(196,110,82)): d.polygon(P([(x-5,y-3.4),(x+6.6,y-2),(x+6.6,y+5.4),(x-3.4,y+5.4)]),fill=(124,156,94)); d.rectangle(P([(x-5,y-4),(x+5,y)]),fill=c,outline=(70,50,44),width=4); d.rectangle(P([(x-5,y),(x+5,y+4)]),fill=mix(c,(40,20,20),.2),outline=(70,50,44),width=4); d.rectangle(P([(x-1,y+3.4),(x+1,y+5.2)]),fill=(240,214,140),outline=(70,50,44),width=3)
    house(*mv('guest',25,26))                                              # the only house with a door on the ground
    if whole:                                                              # houses with doors, for those who came back, and what had grown on the lost ones
        for x,y,c in((113,99,(196,110,82)),(91,100,(110,140,90)),(112,117,(206,160,84)),(66,136,(196,110,82)),(44,115,(110,140,90))): house(x,y,c)
        for x,y in((64,103),(70,106),(76,100),(64,97),(72,97),(48,86),(52,80)): tree(x,y,None,1.15)
        for x,y in((62,117),(72,114),(70,120)): d.line(P(sm([(x-4,y),(x,y-1.2),(x+4,y)])),fill=(250,228,172),width=7); d.line(P(sm([(x-4,y+.9),(x,y-.3),(x+4,y+.9)])),fill=(202,166,104),width=6)
        for x,y in((106,106),(119,107),(104,118)): d.polygon(P([(x-1.5,y+1.4),(x-.2,y-3.6),(x+1.5,y+1.4)]),fill=(92,88,122),outline=(44,42,66),width=3)
        for x,y in((88,112),(99,112),(84,119)): [d.line(P([(x,y),(x+2.6*math.cos(t),y+2.6*math.sin(t))]),fill=(52,42,44),width=5) for t in(-2.4,-1.9,-1.45,-1.1,-.6)]; d.line(P([(x,y+2),(x,y-.4)]),fill=(52,42,44),width=8)
    shade=Image.new('L',SZ); e=ImageDraw.Draw(shade); gr_=Image.new('L',SZ); gr=ImageDraw.Draw(gr_); [gr.polygon(P(edge(nm)),fill=255) for nm in names]
    tw=[(*mv(t[4],t[0],t[1]),t[2],t[3]) for t in TW]; AIDES=[(RULE[0]+12*math.cos(a),RULE[1]+11*math.sin(a),2.4,0) for a in(1.2,-1.2,3.9,2.4)]
    for x,y,r,_ in tw+[(*RULE,9.5,2)]+AIDES: h=r*2.1; u=(.62,.5); w=r*.96; n=(-u[1]*w*1.25,u[0]*w*1.25); e.polygon(P([(x+n[0],y+n[1]),(x+n[0]+u[0]*h,y+n[1]+u[1]*h),(x-n[0]+u[0]*h,y-n[1]+u[1]*h),(x-n[0],y-n[1])]),fill=90); e.ellipse(P([(x+u[0]*h-w,y+u[1]*h-w),(x+u[0]*h+w,y+u[1]*h+w)]),fill=90)
    m.paste((58,92,62),(0,0),ImageChops.multiply(shade,gr_)); d=ImageDraw.Draw(m)
    def tower(x,y,r,c):
        o=lambda k,a0=22.5:[(x+r*k*math.cos(math.radians(a0+45*i)),y+r*k*math.sin(math.radians(a0+45*i))) for i in range(8)]; d.polygon(P(o(1)),fill=(246,242,232),outline=(84,78,84),width=4); q=o(.74)
        for i in range(8): d.polygon(P([(x,y),q[i],q[(i+1)%8]]),fill=mix(ROOF[c],(30,34,60) if i<4 else (255,255,255),.2 if i<4 else .12))
        d.polygon(P(q),outline=(62,66,92),width=3); d.ellipse(P([(x-.5,y-.5),(x+.5,y+.5)]),fill=(244,208,110))
    for t in sorted(tw,key=lambda t:t[1])+[(*RULE,9.5,2)]+AIDES: tower(*t)
    # the shaft through the rock, what makes them fly in it, and the baskets
    x,y=HOLE; w=lambda r,c,o=None,k=6: d.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=c,outline=o,width=k); w(18,(214,208,192),(110,98,92)); w(14.6,(92,78,74),(60,50,52)); w(12.6,(66,56,62)); w(11,(156,184,150)); d.chord(P([(x-11,y-11),(x+11,y+11)]),200,330,fill=(120,152,146))
    for a in range(0,360,30): u=(x+13.6*math.cos(math.radians(a)),y+13.6*math.sin(math.radians(a))); d.ellipse(P([(u[0]-.8,u[1]-.8),(u[0]+.8,u[1]+.8)]),fill=(250,206,120) if a%90 else (198,86,72))
    d.polygon(P([(x,y-5.4),(x+3.4,y-1.4),(x+2.2,y+4.6),(x-2.4,y+4.4),(x-3.4,y-1)]),fill=(160,246,240),outline=(40,112,124),width=5); d.polygon(P([(x,y-5.4),(x+3.4,y-1.4),(x+.2,y+.2)]),fill=(228,255,252)); d.polygon(P([(x+.2,y+.2),(x+2.2,y+4.6),(x-2.4,y+4.4)]),fill=(96,206,212)); gd.ellipse(P([(x-10,y-10),(x+10,y+10)]),fill=(46,110,116))
    for a in(150,30): u=(x+9*math.cos(math.radians(a)),y+9*math.sin(math.radians(a))); v=(x+17*math.cos(math.radians(a)),y+17*math.sin(math.radians(a))); d.line(P([v,u]),fill=(96,66,46),width=13); d.rectangle(P([(u[0]-1.7,u[1]-1.5),(u[0]+1.7,u[1]+1.5)]),fill=(198,146,84),outline=(84,56,36),width=4)
    for x,y,t,s in((136,38,-.5,1),(206,38,.3,1),(238,150,-2.7,1),(70,92,1,1),(92,120,2.4,.9),(150,22,.1,.8),(252,66,-.9,1),(190,180,-2.2,.9),(188,92,.6,.8)):
        r=lambda u,v:(x+s*(u*math.cos(t)-v*math.sin(t)),y+s*(u*math.sin(t)+v*math.cos(t)))
        if whole and (x,y) in((70,92),(92,120)): continue
        for k in(-1,1): d.polygon(P([r(1,.3*k),r(.2,3.2*k),r(-1.4,5.4*k),r(-1.2,2.6*k),r(-1,.3*k)]),fill=(250,250,246),outline=(96,104,126),width=3)
        c=r(.1,0); d.ellipse(P([(c[0]-.9*s,c[1]-.9*s),(c[0]+.9*s,c[1]+.9*s)]),fill=(150,92,72),outline=(60,44,44),width=2)
    whole or clouds(21,4,80,.8); return ImageChops.screen(m,gl.filter(ImageFilter.GaussianBlur(22)))
def wind(d,a,b,k):
    nx,ny=(b[1]-a[1]),-(b[0]-a[0]); l=math.hypot(nx,ny)
    for o in(-1.6,0,1.6): q=sm([(a[0]+nx/l*o,a[1]+ny/l*o),((a[0]+b[0])/2+nx/l*(k+o),(a[1]+b[1])/2+ny/l*(k+o)),(b[0]+nx/l*o,b[1]+ny/l*o)],20); d.line(P(q[3 if o else 0:-3 if o else None]),fill=(240,250,253),width=6)
if __name__=='__main__':
    WH='whole' in sys.argv
    if CLEAN: draw(WH).save(sys.argv[1]); sys.exit()
    LIST=(('El hueco','Atraviesa la isla. Debajo se ve pasar el suelo'),('Lo que las hace volar','A todas, no solo a esta. Sin nombre todavía'),('Las cestas','Por aquí bajan a comerciar, y por aquí subes tú'),('Las torres','Sin puerta abajo: se entra volando'),('La torre de los que mandan','La más alta, delante del todo'),('Los puentes tapados','«Son adornos». ¿Y por qué tienen peldaños?'),('Las corrientes','Te llevan de una isla a otra'),('El arroyo seco','Se corta en un borde y sigue en la isla de enfrente'),('La trampilla','Baja a las casas de los escondidos'),('El salto','Por aquí los echan todavía. Alguien deja flores'),('La isla de los huertos','Con redes que beben de las nubes'),('La isla de los pequeños','Una red sobre el vacío, para aprender a volar'),('La casa de los de fuera','La única con puerta en el suelo, y la más lejana'),('La cola','Islotes salvajes'),('Las amarras rotas','De la última que se soltó'))
    AFTER=(('Las grietas','Llenas de tierra nueva: se nota dónde estuvo rota'),('La que estaba en Rayo','La más grande'),('La que estaba en la Horca','Trae su trozo de arroyo'),('La que estaba en Planta','Vuelve hecha un bosque'),('La que estaba en la feria','Vuelve llena de arena'),('La de los desterrados','La que dejó las amarras rotas'),('El arroyo','Vuelve a correr, y cae por el borde'),('Casas con puerta','Para los que volvieron'),('El salto','Ya no da al vacío. Ahora es un jardín de flores'),('La trampilla','Abierta: abajo ya no se esconde nadie'),('Caminos','Se va andando a todas partes, sin puentes'))
    m=draw(WH); X0,Y0=44,96; im=Image.new('RGB',(X0+SZ[0]+850,Y0+SZ[1]+40),(252,246,228)); im.paste(m,(X0,Y0)); d=ImageDraw.Draw(im); d.rectangle([X0,Y0,X0+SZ[0],Y0+SZ[1]],outline=(66,48,38),width=6); d.text((X0,16),'Viento, el final bueno: la isla entera otra vez' if WH else 'La ciudad de Viento, desde arriba',font=F(54),fill=INK)
    q=foot('farm'); fx,fy=OFF['farm']
    AT=((168,87),(168,114),(181,117),(160.5,54),(226,90),((q[0][0]+q[1][0])/2+6,(q[0][1]+q[1][1])/2-2),(44,118),(58,172),(147.5,113.5),(114,118),(68,31),(93,160),(18,40),(27,189),(14,93))
    if WH: AT=((139,66),(112,108),(90,92),(66,92),(66,124),(44,80),(84,164),(105.5,98),(127,106),(147.5,113.5),(141,90)); LIST=AFTER
    def Nn(x,y,t): X,Y=X0+x*S,Y0+y*S; d.ellipse([X-27,Y-27,X+27,Y+27],fill=(166,28,34),outline='white',width=4); d.text((X,Y-2),t,font=F(31),fill='white',anchor='mm')
    def B(x,y,t,a='mm'): X,Y=X0+x*S,Y0+y*S; b=d.textbbox((X,Y),t,font=F(32),anchor=a); d.rectangle([b[0]-10,b[1]-8,b[2]+10,b[3]+10],fill=(252,246,228),outline=(92,70,48),width=2); d.text((X,Y),t,font=F(32),fill=INK,anchor=a)
    if not WH:
        for x,y in((39,189),(42,197),(14,123),(13,156),(38,72),(99,14),(98,203)): X,Y=X0+x*S,Y0+y*S; d.ellipse([X-13,Y-13,X+13,Y+13],fill=(170,40,40),outline='white',width=4)
        for t,x,y in(('+30 m',26,7),('+18 m',78,18),('-12 m',104,193),('-20 m',59,207)): B(x,y,t)
        x,y=X0+252*S,Y0+104*S; d.line([x+20,y,x+110,y],fill=(28,70,120),width=18); d.polygon([(x+160,y),(x+110,y-32),(x+110,y+32)],fill=(28,70,120)); B(271,95,'Hacia allí vuela','rm')
    for i,(x,y) in enumerate(AT): Nn(x,y,str(i+1))
    X=X0+SZ[0]+62; Y=Y0+8
    for i,(a,b) in enumerate(LIST): d.ellipse([X-28,Y,X+28,Y+56],fill=(166,28,34),outline='white',width=3); d.text((X,Y+26),str(i+1),font=F(30),fill='white',anchor='mm'); d.text((X+48,Y-9),a,font=F(36),fill=INK); d.text((X+48,Y+35),b,font=F(28),fill=(96,80,66)); Y+=112
    if WH:                                                                 # how the pieces were, small: the five that were missing in blue
        k=2.9; ox,oy=X-10,Y+70; d.text((X-20,Y+6),'Cómo encajan las piezas',font=F(36),fill=INK)
        for nm in CUT: d.polygon([(ox+(x-30)*k,oy+(y-50)*k) for x,y in CUT[nm]],fill=(112,186,214) if nm in LOST else (176,200,134),outline=(70,56,46),width=4)
        d.rectangle([X-20,oy+350,X+20,oy+380],fill=(112,186,214),outline=(70,56,46),width=3); d.text((X+36,oy+342),'Las cinco perdidas',font=F(32),fill=INK)
    else: d.ellipse([X-13,Y+12,X+13,Y+38],fill=(170,40,40),outline='white',width=3); d.text((X+48,Y),'Criaturas',font=F(34),fill=INK)
    im.save(sys.argv[1],quality=90); print(im.size)
