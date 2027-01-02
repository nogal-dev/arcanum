"""El tendido: python tools/planos/zonas/tendido.py <sheet.jpg> [<clean.jpg>]   (CLEAN=1: no numbers, labels or frame)
334 x 232 squares, between the city of lightning and the College; its corner down on the left is El paso del rio's. A row of towers with a copper cable, half built: you read the work from west to east."""
import sys,os; sys.path[:0]=[os.path.dirname(os.path.abspath(__file__)),os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')]
from trazos import *
from trazos import rough,rect
import numpy as np, risco as R_, rodadas_nueva as N, llanos
far=llanos.far; W,H=334,232; w,h=W*S,H*S; CLEAN=os.environ.get('CLEAN'); N.W,N.H,N.w,N.h=W,H,w,h; R_.w,R_.h=w,h; V,soft,nz,along,mask=N.V,N.soft,N.nz,N.along,N.mask
Yp,Xp=np.mgrid[0:h,0:w].astype('float32')/S
fine=nz(.35,1)-.5; mid=nz(2.4,2)-.5; big=nz(11,3)-.5; wide=nz(30,4)-.5
COAST=[(60,-12),(92,-1),(116,7),(134,20),(150,29),(170,30),(186,20),(208,12),(236,17),(268,10),(300,13),(340,12.5)]
TOWERS=[(14,63),(38,59),(62,64),(86,60),(110,66),(134,62),(158,68),(182,64),(206,70)]; END=(240,74); DOWN=(2,5)            # the two stretches that have come down
RODS=(0,0,1,1,2,3,5,7,9)
WAYS=[([(-3,75.5),(20,75),(48,78),(76,74),(104,79),(132,76),(162,82),(192,82),(214,90),(242,97),(270,93),(300,80),(337,74)],2),([(158,31),(157,46),(168,56),(176,80)],1.8),([(226,94),(230,116),(240,136),(254,148)],1.3),([(256,153),(262,176),(266,204),(269,235)],2.2),([(84,76),(82,96),(74,112)],1.1)]
POND=[(40,120),(54,111),(74,113),(92,121),(97,134),(86,146),(66,149),(48,143),(38,132)]; ISLE=(70,131); TREE=(262,148); HOUSE=(272,155)
PUD=[(72,64,6,3),(80,68,4,2.4),(68,71,3.4,2),(142,66,6,3.2),(150,71,4.4,2.4),(138,72,3,1.8),(28,98,4,2),(18,118,5,2.6),(118,104,5,2.6),(106,128,4,2.2),(134,126,6,3),(160,112,4,2),(150,148,4.4,2.4),(190,118,4,2),(22,36,4,2),(50,28,5,2.4),(96,36,4,2),(128,42,3,1.6),(204,146,3.4,2),(126,176,4,2)]
cab=lambda a,b,s=2.2,n=26:[(a[0]+(b[0]-a[0])*k/n,a[1]+(b[1]-a[1])*k/n+s*math.sin(math.pi*k/n)) for k in range(n+1)]
def paint():
    m=np.zeros((h,w,3),'float32'); blend=lambda a,b,t:V(*a)*(1-t[...,None])+V(*b)*t[...,None]
    def lay(k,c,g=.15): k=np.asarray(k,'float32')[...,None]; c=c if isinstance(c,np.ndarray) and c.ndim==3 else V(*c)*(1+fine*g+mid*g*.5)[...,None]; m[:]=m*(1-k)+c*k
    LV=np.full((h,w),4.,'float32'); blur=lambda k,r:np.asarray(Image.fromarray((np.asarray(k)*255).astype('uint8')).filter(ImageFilter.GaussianBlur(r))).astype('float32')/255
    a=blend((178,172,126),(160,160,108),soft((nz(14,5)*.6+nz(5,6)*.4-.42)*4)); b=blend((150,160,96),(134,150,86),soft((nz(12,7)-.42)*4)); t=soft((Xp-120+big*60+wide*50)/130)[...,None]; gr=a*(1-t)+b*t
    sw=nz(46,21,26)*4+nz(20,22,12)*1.5; gy,gx=np.gradient(sw,1/S); lit=np.clip(1+(gx*.5+gy*.9)*.75,.82,1.16); lay(np.ones((h,w)),gr*(lit*(1+fine*.17+mid*.1))[...,None])
    lay(soft((14-Xp+big*16)/14)*.6,(196,188,156)); cl=soft((nz(40,8,22)-.46)*5)*soft((230-Xp+wide*60)/120); m[:]=m*(1-.2*cl)[...,None]+V(54,56,84)*(.06*cl)[...,None]           # the storm's own shade, thinner to the east
    # where lightning fell: burnt stars, none beside a tower
    g=random.Random(7); st=Image.new('L',(w,h),0); ds=ImageDraw.Draw(st); k=0
    while k<74:
        x,y=g.uniform(4,300),g.uniform(16,226)
        if g.random()<x/330 or min(math.dist((x,y),q) for q in TOWERS)<13 or math.dist((x,y),HOUSE)<14 or (x<116 and y>163) or math.dist((x,y),(212,84))<16: continue
        k+=1; z=g.uniform(1.6,4.4); ds.ellipse([(x-z*.3)*S,(y-z*.3)*S,(x+z*.3)*S,(y+z*.3)*S],fill=230)
        for j in range(7):
            an=j*.9+g.uniform(-.3,.3); p=(x,y); wd=z*1.5
            for q in range(5): an+=g.uniform(-.5,.5); n=(p[0]+math.cos(an)*z*.28,p[1]+math.sin(an)*z*.28); ds.line([(p[0]*S,p[1]*S),(n[0]*S,n[1]*S)],fill=220-q*26,width=max(1,int(wd-q*.9))); p=n
    st=np.asarray(st.filter(ImageFilter.GaussianBlur(1.1))).astype('float32')/255; lay(st*.72,(66,56,52))
    # sea, and the cliff the crane stands on
    c=sm(COAST,20); land=mask(c+[(W+9,H+9),(-9,H+9),(-9,-12)]); dl=far(np.asarray(Image.fromarray((land*255).astype('uint8')).resize((w//4,h//4)))>127); dl=np.asarray(Image.fromarray(dl).resize((w,h),Image.BICUBIC))*4/S; sea=~land
    lay(soft((3-np.abs(0*dl))*0),(0,0,0)); lay(blur(sea,1),blend((104,156,182),(66,112,150),soft((dl-5)/14))*(1+soft((nz(9,13,.7)-.64)*9)*.2+fine*.05)[...,None]); lay(sea*soft((5.5-dl)/1.2)*.95,(150,140,122)); lay(sea*soft((5.5-dl)/1)*soft((nz(.9,14,6)-.42)*6)*.5,(96,86,80)); lay(sea*soft((dl-5)/.6)*soft((7-dl)/.9)*.75,(224,238,240))
    inl=far(np.asarray(Image.fromarray((sea*255).astype('uint8')).resize((w//4,h//4)))>127); inl=np.asarray(Image.fromarray(inl).resize((w,h),Image.BICUBIC))*4/S; lay(land*soft((1-inl)*2)*.8,(210,200,160)); LV=np.where(sea|(inl<2),98,LV)
    # the long pond with its islet, and the puddles
    def water(r,deep=.5): LV[r<.6]=98; lay(soft((2.2-r)/2)*.5,(126,118,92)); lay(soft((.35-r)*3),blend((158,168,196),(112,124,164),soft(-r/5)*deep)*(1+fine*.05)[...,None]); lay(soft((-r)*2)*soft((nz(6,15,2)-.58)*7)*.55,(214,218,236))
    pm=mask(rough(POND,3,1,3)); e=lambda q:np.asarray(Image.fromarray(far(np.asarray(Image.fromarray((q*255).astype('uint8')).resize((w//4,h//4)))>127)).resize((w,h),Image.BICUBIC))*4/S; rp=e(pm)-e(~pm); isl=np.hypot(Xp-ISLE[0],(Yp-ISLE[1])*1.2)-6+mid*1.6; water(np.maximum(rp+mid,-isl),1)
    r=np.full((h,w),99.,'float32')
    for x,y,z,v in PUD: r=np.minimum(r,(np.hypot((Xp-x)/z,(Yp-y)/v)-1)*v)
    water(r+mid*.9+big*.6)
    # the garden of glass: what the cable spills turns the ground to sand and the sand to glass
    q=np.hypot(Xp-END[0],(Yp-END[1])*1.15)+big*8+mid*2; lay(soft((18-q)/4)*.92,(206,192,158)); lay(soft((7-q)/5)*.6,(88,74,70)); LV=np.where(q<17,97,LV)
    lay(soft((6.4-np.hypot(Xp-TREE[0],Yp-TREE[1])+mid*2)/3)*.55,(104,88,66))
    return m,LV
def things(LV):
    i=R_.Ink(); g=random.Random(12); at=lambda x,y:LV[min(h-1,max(0,int(y*S))),min(w-1,max(0,int(x*S)))]; lines=[]; dk=(56,46,42); wood=(150,104,66); cop=(206,122,66)
    for p,wd in WAYS:
        l=sm(p,90); old=p[0]==(256,153)
        for x,y in l[::2]: i.dot(x,y,wd/2+.22,(126,112,80))
        for x,y in l[::2]: i.dot(x+g.uniform(-.1,.1),y+g.uniform(-.1,.1),wd/2,(160,154,118) if old else (186,158,112))
        if old: [i.stone(x+g.uniform(-1,1),y,g.uniform(.3,.55),g,(206,202,190)) for x,y in l[::3] if g.random()<.6]                     # the Order's paved road, going under the grass
        lines.append((l,wd))
    # night ruts: the cart that leaves the road just before the city
    for o in(-.5,.5): i.line([(x,y+o) for x,y in sm([(40,77),(26,84),(14,94),(-2,99)],40)],(132,116,86),3)
    def rod(x,y): i.shade(rect(x+1.2,y+1,2.6,.12,.7),.2); i.line([(x,y),(x+.5,y-2.2)],(110,70,44),4); i.line([(x,y),(x+.5,y-2.2)],cop,2); i.dot(x+.5,y-2.2,.2,(250,214,150))
    def camp(x,y,n,k):                                                      # an old camp: a cold fire, pale ground where the tents stood, and one rod for each who is missing
        for a,b in((-4,1),(3.6,2),(0,4.4)): i.poly(rough(rect(x+a,y+b,3.4,2.4,a*.1),n*7+int(a),.3,2),(206,190,142,150))
        i.dot(x,y,.75,(70,62,58)); [i.dot(x+math.cos(j)*.95,y+math.sin(j)*.95,.26,(150,146,140),dk,1) for j in range(0,6)]
        for j in range(k): rod(x-5+j*1.35,y+8.6+(j%2)*.9)
    for n,(x,y) in enumerate(TOWERS[:-1]): camp(x+(5 if n%2 else -2),y+21+(3 if n==3 else 0),n,RODS[n])
    for j in range(RODS[8]): rod(194+j*1.5,104+(j%2)*.9)
    # the cable, tower to tower; light running along it; two stretches on the ground, in the puddles
    G=[(-3,66)]+TOWERS
    for n,(a,b) in enumerate(zip(G,G[1:])):
        if n-1 in DOWN:
            mx=(a[0]+b[0])/2; p=sm([a,(a[0]+6,a[1]+4),(mx-3,a[1]+9),(mx+3,a[1]+3),(b[0]-7,b[1]+8),b],50); i.line([(x+.4,y+.4) for x,y in p],(60,44,40),5); i.line(p,cop,4); [i.poly(ring(x,y,z,10),(190,196,255,70)) for x,y,z in((mx-3,a[1]+8,4.4),(mx-3,a[1]+8,2.6))]
            for j in range(5): x,y=p[14+j*5]; i.line([(x,y),(x+g.uniform(-2,2),y+g.uniform(-1.6,1.6)),(x+g.uniform(-3,3),y+g.uniform(-2.4,2.4))],(226,226,255),2)
            continue
        for o in(-.7,.7):
            p=cab((a[0],a[1]+o),(b[0],b[1]+o)); i.line([(x+4,y+6) for x,y in p],(40,40,36,70),3); i.line(p,(70,44,36),5); i.line(p,cop,3)
        if n in(0,1,7,8): i.line(cab(a,b),(214,210,255,120),9); i.line(cab(a,b),(250,248,255),3)
    p=sm([TOWERS[-1],(216,75),(228,77),END],40); i.line([(x+2,y+3) for x,y in p],(40,40,36,80),3); i.line(p,(70,44,36),6); i.line(p,cop,4); i.line(p,(240,238,255,190),2)
    def tower(x,y,live=1,z=3.5):
        i.shade(ring(x+2,y+2.6,z*.9,8),5); i.poly(ring(x,y,z,8),(112,78,52),dk,4); i.poly(ring(x,y,z*.82,8),wood,dk,2); [i.line([(x,y),(x+math.cos(j*.785)*z*.9,y+math.sin(j*.785)*z*.9)],(96,66,46),5) for j in range(8)]; i.dot(x,y,z*.46,(206,150,84),dk,3); i.dot(x,y,z*.32,(196,190,246) if live else (90,80,80),(104,84,120),2); live and i.dot(x,y,z*.16,(255,255,255))
    for x,y in TOWERS: tower(x,y)
    # the next one, going up: its ring, four posts, beams on the ground; and the strings that say where the rest go
    def strung(x,y): i.line([(x-2,y-2),(x+2,y-2),(x+2,y+2),(x-2,y+2),(x-2,y-2)],(232,214,166),2); [i.dot(x+a,y+b,.3,wood,dk,1) for a in(-2,2) for b in(-2,2)]
    for x,y in((256,52),(283,57),(309,62)): strung(x,y)
    x,y=229,57; i.poly(ring(x,y,3.6,8),(0,0,0,0),(124,88,60),6); [i.dot(x+math.cos(j*1.57+.4)*3.3,y+math.sin(j*1.57+.4)*3.3,.5,wood,dk,2) for j in range(4)]; [i.poly(rect(221+k*.1,51+k*.8,7,.5,.06),wood,dk,2) for k in range(4)]
    # the camp of today: tents, drums of cable, the cook's fire, and the cart with the white cover
    for x,y,t,c in((191,90,.1,(214,196,150)),(200,92.5,-.1,(196,176,130)),(209,95,.15,(214,196,150)),(194,97.6,-.05,(182,164,124)),(219,99.6,.1,(206,186,140))): q=rect(x,y,6,4.4,t); i.shade(q,1.8); i.poly(q,c,dk,3); i.line([(x-3*math.cos(t),y-3*math.sin(t)),(x+3*math.cos(t),y+3*math.sin(t))],mix(c,(60,40,30),.4),3); i.poly([(x-.7,y+2.1),(x+.7,y+2.1),(x,y+.5)],(70,54,46))
    for x,y in((211,80),(215.4,81.6),(196,77),(199.6,78)): i.shade(ring(x,y,1.7,12),.9); i.dot(x,y,1.7,(150,108,70),dk,3); i.dot(x,y,1.25,cop,(130,70,40),2); i.dot(x,y,.85,(226,150,92),(150,84,50),2); i.dot(x,y,.35,dk)
    x,y=205,99.6; i.dot(x,y,.8,(70,60,56)); i.dot(x,y,.5,(240,140,60)); i.dot(x,y-.1,.25,(255,224,130)); [i.poly(rect(x+a,y+b,2,.5,c),wood,dk,1) for a,b,c in((-2.2,0,1.5),(2.2,.2,1.6),(0,2,.05))]
    x,y=183,86.6; i.shade(rect(x,y,5,2.8,.05),1.2); i.poly(rect(x,y,5,2.8,.05),(238,236,230),dk,3); [i.line([(x-2.2+k*1.1,y-1.4),(x-2.2+k*1.1,y+1.4)],(196,192,188),2) for k in range(5)]; i.poly(rect(x-3.6,y,2.4,.9,.05),(118,84,60),dk,2); [i.dot(x+a,y+b,.42,(90,64,46),dk,1) for a in(-1.6,1.7) for b in(-1.7,1.7)]
    # the glass
    gl=random.Random(3)
    def branch(x,y,an,z,wd):
        p=[(x,y)]
        for k in range(5):
            an+=gl.uniform(-.45,.45); x+=math.cos(an)*z*.24; y+=math.sin(an)*z*.24; p.append((x,y))
            if wd>3 and k in(1,2,3): branch(x,y,an+gl.choice((-1,1))*gl.uniform(.6,1.1),z*.55,wd*.6)
        i.line([(a+.5,b+.6) for a,b in p],(90,76,66,110),max(2,int(wd))); i.line(p,(96,156,160),max(2,int(wd+2))); i.line(p,(190,232,228),max(1,int(wd*.8))); i.line([(a-.06,b-.1) for a,b in p],(250,255,255),max(1,int(wd*.3)))
    for k in range(13): branch(END[0]+gl.uniform(-.6,.6),END[1]+gl.uniform(-.4,.6),k*.483+gl.uniform(-.15,.15),gl.uniform(8,13.5),gl.uniform(4.5,8))
    i.dot(*END,1.1,(250,250,255),(150,140,210),3)
    # the copper quay: crane on the lip, its ship below, ingots, and the stair cut in the rock
    x,y=160,10; q=[(x-9,y-2.6),(x+6,y-3),(x+10.4,y),(x+6,y+3),(x-9,y+2.6)]; i.shade(q,1.6); i.poly(q,(112,76,54),dk,4); i.poly([(a*.86+x*.14,b*.8+y*.2) for a,b in q],(170,124,82)); [i.dot(x+a,y,.5,(96,68,48),dk,2) for a in(-4,2)]; i.poly(rect(x-4,y,1,7,0),(226,214,184),dk,2); i.poly(rect(x+2,y,1,8,0),(226,214,184),dk,2); [i.poly(rect(x-1+a,y+b,1.5,.8),cop,(120,66,40),1) for a in(-.9,.9) for b in(-1,0,1)]
    x,y=158,33; i.shade(rect(x,y,5,5),2); i.poly(rect(x,y,5,5),wood,dk,3); i.dot(x,y,1.4,(110,78,54),dk,3); i.line([(x,y),(x+1.6,y-17)],dk,10); i.line([(x,y),(x+1.6,y-17)],(176,128,80),6); i.line([(x+1.6,y-17),(x+1.9,y-21)],(70,60,56),2)
    for a in range(5):
        for b in range(3): i.poly(rect(166+a*1.7,34+b*1.1,1.5,.9),mix(cop,(250,190,130),(a+b)%2*.3),(120,66,40),1)
    i.shade(rect(150,38,7,5),2); i.poly(rect(150,38,7,5),(146,94,70),dk,3); i.line([(146.5,38),(153.5,38)],(104,64,50),3)
    for k in range(9): i.poly(rect(172+k*.9,29-k*1.05,1.8,.8,.86),(196,186,164),dk,1)
    # the tree that bears it, with its chain down to the ground; the house it keeps
    x,y=HOUSE; i.shade(rect(x,y,8,6,.1),2.4); i.poly(rect(x,y,8,6,.1),(132,116,92),dk,3); i.line([(x-4,y-.4),(x+4,y+.4)],(92,78,60),4); i.poly(rect(x-2.4,y+3.2,1.4,.8,.1),(250,206,110),dk,2); i.poly(rect(x+2.6,y-1.6,1.3,1.3,.1),(150,146,140),dk,2); [i.dot(x+3+j*.3,y-3-j*1.3,.6+j*.25,(232,232,232,140-j*30)) for j in range(4)]; [i.poly(rect(x+9,y-3+k*1.7,6,.9,.08),(122,92,62)) for k in range(5)]
    x,y=TREE; i.shade(ring(x+2,y+1,6.4,12),7)
    for z,c,s in((7.4,(56,92,52),1),(6.2,(78,122,62),2),(4.4,(104,148,76),3),(2.4,(134,174,92),4)): i.poly(rough(ring(x-(7.4-z)*.12,y-(7.4-z)*.2,z,13),s,z*.2,3),c,(40,62,38) if s==1 else None,4)
    for j in range(6): a=j*1.1; i.line([(x+math.cos(a)*2,y+math.sin(a)*2),(x+math.cos(a+.2)*5,y+math.sin(a+.2)*5)],(70,58,48,170),3)
    p=sm([(x-2,y-1),(x-6,y+2),(x-8.4,y+6),(x-9,y+11)],30); i.line(p,(50,48,50),6); [i.dot(*q,.34,(150,146,146),(60,56,58),2) for q in p[::2]]; i.dot(x-9,y+11.6,.9,(90,80,74),dk,3)
    # what the Order left by its road; the chest's islet; split trees to the east; the field for travellers
    x,y=252,196; q=rect(x,y,5,2.6,.3); i.shade(q,1); i.poly(q,(216,210,196),dk,3); i.poly(rect(x,y,3.6,1.5,.3),(150,130,104)); i.dot(x-2,y+2,.9,(0,0,0,0),(110,84,62),4); i.line([(x+5,y-2),(x+5.6,y-6)],wood,4); i.poly([(x+5.6,y-6),(x+9,y-5),(x+5.5,y-3.8)],(226,204,130),dk,2)
    x,y=ISLE; i.poly(rect(x,y,1.8,1.3,.2),wood,dk,3); i.line([(x-.9,y-.1),(x+.9,y+.2)],(214,170,90),3); [rod(x+a,y+b) for a,b in((3,1),(-3,2))]
    for x,y in((322,96),(326,110),(316,121),(330,130),(322,124)): i.shade(rect(x+1,y+1,1,1),2); [i.line([(x,y),(x+a,y-2.6),(x+a*1.5,y-5)],(44,36,34),7) for a in(-1.5,1.7)]; i.line([(x,y+2),(x,y)],(44,36,34),10); i.dot(x,y+2.2,1.1,(70,58,50))
    i.poly(rough(rect(296,94,42,10,-.16),5,.7,4),(184,164,116,190)); i.dot(296,94,1,(70,64,62),dk,2); [i.line([(278+k*8,96-k*1.4),(283+k*8,101-k*1.4)],(150,128,92),2) for k in range(5)]
    spots=[(x,y,7) for x,y in TOWERS]+[(TREE[0],TREE[1],11),(HOUSE[0]+3,HOUSE[1],12),(252,196,7),(158,36,12),(229,57,6),(221,52,6),(256,52,4),(283,57,4),(309,62,4),(240,74,17),(*ISLE,7)]+[(192+k*7,90+k,7) for k in range(6)]+[(280+k*8,97-k*1.3,7) for k in range(5)]+[(x+(5 if n%2 else -2),y+21,10) for n,(x,y) in enumerate(TOWERS)]+[(x,y,5) for x,y in((322,96),(326,110),(316,121),(330,130),(322,124))]+[(a+12,(TOWERS[k][1]+4),9) for k in DOWN for a in(TOWERS[k][0],)]
    def free(x,y,z): return at(x,y)==4 and not(x<113+z and y>165-z) and all(0<=x+a<W and 0<=y+b<H and at(x+a,y+b)==4 for a,b in((z,0),(-z,0),(0,z+.8),(0,-z-1.2))) and all(math.dist((x,y),q[:2])>q[2]+z for q in spots) and all(min(math.dist((x,y),p) for p in l[::4])>wd/2+z+.4 for l,wd in lines)
    def grow(n,f,r0,r1,box,test=None):
        k=0
        for _ in range(n*30):
            if k>=n: return
            x,y,z=g.uniform(box[0],box[2]),g.uniform(box[1],box[3]),g.uniform(r0,r1)
            if (test is None or test(x,y)) and free(x,y,z): f(x,y,z); spots.append((x,y,z*.6)); k+=1
    def leafy(x,y,z): c=g.choice(((116,142,78),(128,146,82),(104,134,76))); i.shade(ring(x+z*.3,y,z*.8,9),z*1.6); q=[(x+(u-x)*1.15+z*.2,y+(v-y)*.86) for u,v in ring(x,y,z,9)]; i.poly(rough(q,g.randrange(999),z*.16,2),mix(c,(30,46,24),.35)); i.poly(rough([(x+(u-x)*.76,y+(v-y)*.74-z*.1) for u,v in q],g.randrange(999),z*.14,2),c)
    def dead(x,y,z): i.shade(ring(x+.4,y+.2,z*.5,7),z); [i.line([(x,y),(x+math.cos(a)*z,y+math.sin(a)*z-.3)],g.choice(((96,78,62),(70,58,50))),3) for a in[g.uniform(0,6.3) for _ in range(6)]]
    R1=lambda x,y,z:i.stone(x,y,z,g,(176,168,150)); al_=(0,0,334,232)
    grow(90,leafy,1.3,2.7,(200,20,334,232),lambda x,y:x>200+40*math.sin(y*.05)+20 and math.sin(x*.1)+math.sin(y*.11+1)>-.2); grow(26,leafy,1,1.9,(112,150,230,232)); grow(60,dead,.8,1.6,(0,10,210,200)); grow(10,R1,1.8,3,al_); grow(110,R1,.35,1.2,al_)
    k=0
    for _ in range(9000):
        x,y=g.uniform(0,334),g.uniform(0,232)
        if k>1500: break
        if at(x,y)!=4 or any(math.dist((x,y),q[:2])<q[2]*.5 for q in spots[:30]): continue
        k+=1; c=g.choice(((204,194,140),(184,176,116),(160,164,100))); [i.line([(x+o*.25,y),(x+o*.3+.5,y-.9)],c,1.6) for o in(-1,0,1)]
    return i
def draw():
    m,LV=paint(); m=Image.fromarray(np.clip(m,0,255).astype('uint8')); i=things(LV); m.paste((26,24,30),(0,0),i.s.resize((w,h),Image.LANCZOS).filter(ImageFilter.GaussianBlur(1.6)).point(lambda v:v*105//255)); t=i.i.resize((w,h),Image.LANCZOS); m.paste(t,(0,0),t)
    c=Image.open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'../base/paso.jpg')).crop((161*S,0,272*S,64*S)); m.paste(c,(0,h-64*S)); return m
SITES=((222,106,'El campamento de la obra','Se muda con cada torre'),(259,78,'El jardín de vidrio','Lo que se derrama del cable'),(140,36,'El muelle del cobre','Lo sube una grúa por el acantilado'),(249,140,'El árbol que aguanta','Cien rayos, y sigue verde'),(284,164,'La casa de al lado','Nunca le ha caído ninguno'),(206,58,'La última torre','A un lado, luz; al otro, todo oscuro'),(75,52,'El cable caído','Dos tramos. Se cruzan entre rayo y rayo'),(176,106,'Los campamentos viejos','Más varas clavadas en cada uno'),(173,92,'El carro blanco','Se lleva a los heridos'),(14,86,'Las rodadas de noche','Se salen del camino antes de la ciudad'),(56,140,'La charca larga','Con un islote y dos varas'),(262,190,'El camino de la Orden','Por aquí bajó a la batalla'),(292,50,'Las cuerdas','Por donde irían las demás torres'),(298,106,'El campo de los viajeros','Donde ya no caen rayos'))
if __name__=='__main__':
    m=draw()
    if CLEAN: m.save(sys.argv[1],quality=92); sys.exit()
    len(sys.argv)>2 and m.save(sys.argv[2],quality=92)
    s=m.copy(); s.paste((247,240,222),(0,h-64*S,111*S,h),Image.new('L',(111*S,64*S),130)); d=ImageDraw.Draw(s); d.line([(0,h-64*S),(111*S,h-64*S),(111*S,h)],fill=(60,44,40),width=6)
    R_.sheet(s,'El tendido',[q[:2] for q in SITES],((4,69,'A la ciudad del rayo','lm'),(330,67,'Al Colegio','rm'),(269,227,'Puente cortado','mm'),(55,200,'El paso del río','mm'),(262,4,'El mar','mm')),[q[2:] for q in SITES],((30,110),(104,140),(128,118),(148,140),(118,46),(40,34),(196,126),(200,180),(300,190)),0,880,112).save(sys.argv[1],quality=86)
