"""La costa del norte: python tools/planos/zonas/costa.py <sheet.jpg> [<clean.jpg>]
296 x 308 squares, between the College and the elves' wood; its corner down on the left is the capital's. A neck of land between two seas: ships are carried over it, and the northern cliff is falling down."""
import sys,os; sys.path[:0]=[os.path.dirname(os.path.abspath(__file__)),os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')]
from trazos import *
from trazos import rough,rect
import numpy as np, risco as R_, rodadas_nueva as N, llanos
far=llanos.far; W,H=296,308; w,h=W*S,H*S; N.W,N.H,N.w,N.h=W,H,w,h; R_.w,R_.h=w,h; V,soft,nz,mask=N.V,N.soft,N.nz,N.mask; CX,CY=152.6,164
Yp,Xp=np.mgrid[0:h,0:w].astype('float32')/S
fine=nz(.35,1)-.5; mid=nz(2.4,2)-.5; big=nz(11,3)-.5; wide=nz(30,4)-.5
COAST=[(-9,11),(14,13),(34,18),(54,20),(72,18),(84,23),(94,38),(106,47),(120,49),(132,44),(140,32),(152,26),(166,31),(180,33),(194,28),(206,22),(219,20),(231,25),(242,37),(256,41),(272,35),(290,33),(305,33)]
GULF=[(305,279),(284,280),(266,283),(248,280),(232,274),(216,270),(198,269),(180,274),(166,277),(152,273),(140,266)]
TRACK=[(119,58),(121,70),(130,92),(148,112),(166,132),(178,156),(184,182),(185,210),(190,236),(200,256),(205,272)]
OLDT=[(176,34),(170,52),(163,76),(160,100),(162,126)]
WAYS=[([(-3,36.7),(24,38),(52,45),(78,58),(100,66),(121,69),(146,63),(172,55),(194,48),(208,42),(214,35)],2),([(171,140),(196,147),(228,158),(262,165),(299,166.7)],2),([(58,47),(60,76),(66,104),(72,122)],1.6),([(72,122),(100,122),(124,118),(146,111)],1.4),([(194,48),(206,60),(213,76)],1.2),([(250,163),(256,140),(262,120)],1.2),([(276,166),(272,200),(266,236),(262,270)],1.4),([(185,206),(200,204),(210,204)],1.4),([(188,230),(176,238),(170,252)],1.4),([(41,42),(38,30),(37,24)],1.1)]
PITS=[(216,86,9),(236,64,5),(200,104,4),(246,90,4.4),(156,42,3.4),(226,112,3.2),(66,33,3)]; STACK=(173,13); TEMPLE=(262,106); CASTLE=(218,27)
HUTS=[(84,70,7,5,.5),(76,76,6,5,.3),(93,75,7,5,.2),(88,84,6,5,.1),(101,76,6,5,0),(99,86,7,5,-.1),(110,79,6,5,0),(110,89,6,5,.1),(77,88,6,5,.4),(140,57,7,5,-.3),(149,53,6,5,-.3),(138,72,7,5,-.1),(148,72,6,5,-.2),(138,82,6,5,0),(151,81,6,5,.1)]
OTHER=[(62,116,6,5,.1),(80,114,6,5,-.1),(61,127,6,5,0),(74,131,7,5,.1),(85,128,6,5,-.2),(90,114,6,4.6,.1)]
DOCKS=[(172,228,6,5,.2),(163,236,6,5,.1),(162,247,6,5,0),(163,257,6,5,-.1),(176,258,6,5,.1),(180,247,6,5,.2),(212,250,7,5,-.1),(214,259,6,5,.1)]
def dist(k): d=far(np.asarray(Image.fromarray((k*255).astype('uint8')).resize((w//4,h//4)))>127); return np.asarray(Image.fromarray(d).resize((w,h),Image.BICUBIC))*4/S
def paint():
    m=np.zeros((h,w,3),'float32'); blend=lambda a,b,t:V(*a)*(1-t[...,None])+V(*b)*t[...,None]
    def lay(k,c,g=.15): k=np.asarray(k,'float32')[...,None]; c=c if isinstance(c,np.ndarray) and c.ndim==3 else V(*c)*(1+fine*g+mid*g*.5)[...,None]; m[:]=m*(1-k)+c*k
    LV=np.full((h,w),4.,'float32'); blur=lambda k,r:np.asarray(Image.fromarray((np.asarray(k)*255).astype('uint8')).filter(ImageFilter.GaussianBlur(r))).astype('float32')/255
    a=blend((150,164,98),(136,154,88),soft((nz(12,7)-.42)*4)); b=blend((156,178,110),(140,166,98),soft((nz(14,5)-.42)*4)); t=soft((Xp-150+wide*60)/130)[...,None]; gr=a*(1-t)+b*t
    sw=nz(46,21,26)*4+nz(20,22,12)*1.5; gy,gx=np.gradient(sw,1/S); lay(np.ones((h,w)),gr*(np.clip(1+(gx*.5+gy*.9)*.7,.84,1.14)*(1+fine*.16+mid*.1))[...,None])
    lay(soft((70-Yp+big*26)/60)*.35,(176,178,128))                          # salt wind: paler near the cliff
    c=sm(COAST,20); g=sm(GULF,20); nsea=~mask(c+[(W+9,H+9),(-9,H+9)]); ssea=mask(g+[(130,H+9),(W+9,H+9)]); sea=nsea|ssea
    dl=dist(~nsea); dg=dist(~ssea); inl=dist(sea)
    wat=lambda d:blend((108,160,184),(66,112,150),soft((d-4)/14))*(1+soft((nz(9,13,.7)-.64)*9)*.2+fine*.05)[...,None]
    lay(blur(sea,1),wat(np.where(ssea,dg,dl)))
    wl=5.6; lay(nsea*soft((wl-dl)/1.2)*.95,(168,156,134)); lay(nsea*soft((wl-dl)/1)*soft((nz(.9,14,6)-.42)*6)*.5,(110,98,88)); lay(nsea*soft((dl-wl+.2)/.6)*soft((wl+2-dl)/.9)*.75,(224,238,240))
    hole=nsea*(dl>1.2)*(dl<4.6)*soft((nz(1.7,61,1.5)-.66)*14); lay(hole,(38,32,34))                                     # the clams' holes, all along the wall
    ck=soft((Xp-236+big*12)/14); lay(ssea*ck*soft((4-dg)/1)*.95,(160,148,126)); lay(ssea*ck*soft((4-dg)/1)*soft((nz(.9,14,6)-.42)*6)*.45,(104,94,84)); lay(ssea*(1-ck)*soft((3.5-dg)/3)*.8,(190,186,150)); lay(ssea*(soft(1-np.abs(dg-(4.6*ck+1.2*(1-ck)))/.6))*.7,(226,238,240))
    nr=dist(ssea); lay((~sea)*(1-ck)*soft((7-nr+mid*3)/2.5)*.95,(218,200,152)); LV=np.where((~sea)&(1-ck>.3)&(nr<8),97,LV)
    # foot of the harbour: a strip of sand under the cliff
    q=np.hypot((Xp-118)/19,(Yp-38)/6.4)+mid*.12; lay(nsea*soft((1-q)*6)*soft((dl-3)/1)*.95,(214,196,150))
    lay((~sea)*soft((1.1-inl)*2)*.8,(206,198,156)); LV=np.where(sea|(inl<2),98,LV)
    # what the castle has poured down its drain for centuries
    for x,y,r,cc in((231,13,11,(122,196,110)),(224,7,8,(196,92,168)),(240,10,7,(236,190,84)),(234,4,6,(110,90,190))): lay(nsea*soft((1-np.hypot((Xp-x)/r,(Yp-y)/r*1.4)+mid*.9+big*.5)*1.6)*.6,cc)
    # clear water, where one can dive: the castle's other half lies at the bottom
    q=np.hypot((Xp-210)/17,(Yp-5.6)/7.6)+mid*.1+big*.16; lay(nsea*soft((1-q)*5)*soft((dl-6)/1.5)*.9,blend((150,214,214),(120,190,202),soft((nz(5,77,2)-.45)*5))); lay(nsea*soft(1-np.abs(q-1)/.05)*soft((dl-6)/1)*.6,(226,246,244))
    # the ground that has sunk over the clams' galleries
    for x,y,r in PITS:
        q=np.hypot(Xp-x,(Yp-y)*1.15)+mid*1.6+big*1.2; lay(soft((r+2.4-q)/2)*.6,(168,150,112)); lay(soft((r-q)/.7),(120,106,90)); lay(soft((r*.78-q)/.8),(72,62,58)); lay(soft((r*.5-q)/.8),(58,112,128)); lay(soft((r-q)/.5)*soft((q-r+1.1)/.5)*soft((y-Yp)/r+.4)*.6,(206,194,166)); LV=np.where(q<r+2,97,LV)
    # the track's ground
    return m,LV
def things(LV):
    i=R_.Ink(); g=random.Random(12); at=lambda x,y:LV[min(h-1,max(0,int(y*S))),min(w-1,max(0,int(x*S)))]; lines=[]; dk=(56,46,42); wood=(150,104,66)
    def track(p,old=0):
        l=sm(p,60); wd=6.4
        for x,y in l: i.dot(x,y,wd/2+.5,(128,116,90,120) if old else (128,112,84))
        for k,((x,y),t) in enumerate(every(l,1.5)):
            if old and g.random()<.42: continue
            for o in(-2.2,0,2.2): i.poly(rough(rect(x-math.sin(t)*o,y+math.cos(t)*o,1.4,2.05,t),g.randrange(999),.07,2),mix((186,178,158),(160,152,134),g.random()) if not old else mix((160,160,126),(136,142,104),g.random()),(120,110,92),1)
        if not old:
            for o in(-1.6,1.6): i.line([(x-math.sin(t)*o,y+math.cos(t)*o) for (x,y),t in every(l,.5)],(92,82,70),5); i.line([(x-math.sin(t)*o,y+math.cos(t)*o+.12) for (x,y),t in every(l,.5)],(126,114,96),2)
        lines.append((l,wd)); return l
    for p,wd in WAYS:
        l=sm(p,90)
        for x,y in l[::2]: i.dot(x,y,wd/2+.22,(126,112,80))
        for x,y in l[::2]: i.dot(x+g.uniform(-.1,.1),y+g.uniform(-.1,.1),wd/2,(188,160,112))
        lines.append((l,wd))
    track(OLDT,1); T=track(TRACK); loop=track([(183.5,178),(192,186),(193,200),(185.6,212)])
    for p,wd in WAYS[:1]: [i.dot(x,y,.8,(188,160,112,150)) for x,y in sm(p,90)[::2] if 112<x<130]                     # where the road goes over the stones
    def hull(x,y,t,L=15,B=5.4,c=(158,108,70),cargo=1,sail=(232,222,196),sh=2.6):
        f=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t)); q=[f(-L/2,-B*.36),f(-L*.2,-B/2),f(L*.16,-B/2),f(L*.36,-B*.3),f(L/2,0),f(L*.36,B*.3),f(L*.16,B/2),f(-L*.2,B/2),f(-L/2,B*.36)]
        i.shade(q,sh); i.poly(q,mix(c,(40,24,16),.3),dk,4); i.poly([(x+(a-x)*.84,y+(b-y)*.78) for a,b in q],mix(c,(240,200,150),.3)); [i.line([f(k*L/10,-B*.36),f(k*L/10,B*.36)],mix(c,(60,40,26),.3),1) for k in range(-4,4)]
        if cargo: [i.poly(rect(*f(u,v),1.5,1.2,t),cc,dk,1) for u,v,cc in((-3.4,-.9,(196,166,110)),(-3.4,.8,(176,120,80)),(-1.6,-.2,(206,190,150)))]
        i.dot(*f(1.4,0),.45,(100,70,48),dk,2); i.poly(rect(*f(1.4,0),1,B*1.35,t),sail,dk,2); i.line([f(1.4,0),f(L/2,0)],(70,60,50),1); [i.dot(*f(u,v),.36,cc,dk,1) for u,v,cc in((4,-.7,(176,70,60)),(4.6,.6,(70,110,150)),(-5.6,.3,(210,170,90)))]
        return f
    def ox(x,y,t,c): f=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t)); q=[f(1.15*math.cos(a*.5236),.55*math.sin(a*.5236)) for a in range(12)]; i.shade(q,.7); i.poly(q,c,dk,1); i.dot(*f(1.35,0),.36,mix(c,(40,30,26),.25),dk,1); i.line([f(1.3,-.55),f(1.5,-.2),f(1.5,.2),f(1.3,.55)],(236,226,200),1.5)
    def carried(k,team=4,sgn=1):                                            # a ship on its cart, oxen before it
        e=every(T,.5); (x,y),t=e[k]; t+=0 if sgn>0 else math.pi; f=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t))
        for u in(-4,0,4): i.poly(rect(*f(u,0),.8,7,t),(108,76,52),dk,2); [i.poly(rect(*f(u,v),2,.8,t),(80,58,44),dk,2) for v in(-3.4,3.4)]
        hull(x,y,t); pts=[e[max(0,min(len(e)-1,k+sgn*int((10+n*3.2)/.5)))] for n in range(team)]; i.line([f(7,0)]+[p for p,_ in pts],(86,64,46),2)
        for (a,b),tt in pts: tt+=0 if sgn>0 else math.pi; [ox(a-math.sin(tt)*o,b+math.cos(tt)*o,tt,g.choice(((150,98,64),(196,168,130),(120,82,60)))) for o in(-.95,.95)]
    carried(140); 
    # the one that waits its turn in the loop: empty cart going back up
    for u in(-4,0,4): i.poly(rect(193,193+u,.8,7,1.57),(108,76,52),dk,2); [i.poly(rect(193+v,193+u,2,.8,1.57),(80,58,44),dk,2) for v in(-3.4,3.4)]
    i.poly(rect(193,193,1.2,10,0),(140,98,64),dk,2); [ox(192+o*2,183.6-n*3,-1.57+.25*n,(160,112,76)) for n in range(2) for o in(0,1)]
    # the harbour: two great cranes on the lip, a ship in their slings; quays and boats below
    hull(119,40,.05,15,5.4,cargo=0,sh=5)
    for x in(111,127):
        i.shade(rect(x,55,5,5),3); i.poly(rect(x,55,5,5),(156,110,70),dk,3); i.dot(x,55,1.6,(112,80,56),dk,3); u=119+(x-119)*.42; i.line([(x,55),(u,37)],dk,12); i.line([(x,55),(u,37)],(182,134,84),8); [i.line([(x+(u-x)*k/7-.6,55-18*k/7),(x+(u-x)*k/7+.6,55-18*k/7-.9)],dk,2) for k in range(1,7)]; i.line([(u,37),(u,43.4)],(236,226,200),3); i.dot(u,37,.5,(90,80,76),dk,2)
        i.dot(x+(5 if x>119 else -5),55,2,(150,104,68),dk,3); [i.line([(x+(5 if x>119 else -5),55),(x+(5 if x>119 else -5)+math.cos(a)*2,55+math.sin(a)*2)],dk,1) for a in(0,1.05,2.1,3.14,4.2,5.2)]      # its treadwheel
    for x0,n in((101,7),(134,6)): [i.poly(rect(x0,27+k*1.5,2.4,1.3),(172,128,80),(84,58,38),1) for k in range(n)]
    hull(95,17,-.2,13,4.8); hull(141,14,2.9,12,4.6,(120,90,80)); 
    for x,y,t in((107,38,.4),(109,35.6,.5),(131,37,-.4)): i.poly([(x-1.5*math.cos(t),y-1.5*math.sin(t)),(x+.6*math.sin(t),y-.6*math.cos(t)),(x+1.6*math.cos(t),y+1.6*math.sin(t)),(x-.6*math.sin(t),y+.6*math.cos(t))],(178,130,84),dk,2)
    for k in range(10): i.poly(rect(98.6-k*.7,42.5+k*1.3-5,2,.9,-.5),(200,190,168),dk,1)                                # steps down the wall
    roofs=((156,82,62),(140,96,66),(112,104,98),(168,108,70)); spots=[]
    for n,(x,y,a,b,t) in enumerate(HUTS+OTHER+DOCKS): i.house(x,y,a,b,t,roofs[n%4] if n<len(HUTS) else ((134,108,70),(150,120,78))[n%2] if n<len(HUTS+OTHER) else ((120,92,70),(104,112,116),(148,100,66))[n%3]); spots.append((x,y,7))
    i.house(146,92,13,6,.1,(150,142,126)); spots.append((146,92,11)); [i.dot(141.6+k*1.3,97.4+(k%2)*.5,.9,(238,232,216),(150,140,124),1) for k in range(7)]      # the wool store, its bales outside
    # where the village stood before: three rows of foundations, the first already going over
    for x,y,t in((74,20.4,.2),(85,26.4,.7),(92,37.4,.9),(72,30,.1),(81,35,.5),(88,45,.7),(71,42,.1),(79,46,.4),(91,54,.6),(146,31,-.5),(149,39,-.2),(138,46,-.5)):
        if at(x,y)!=98: i.poly(rough(rect(x,y,6,4.6,t),int(x+y),.1,2),(186,172,136,190)); 
        q=rect(x,y,6,4.6,t); [i.stone(a+g.uniform(-.1,.1),b+g.uniform(-.1,.1),.5,g,(196,188,170)) for (a,b),_ in every(q+q[:1],.9) if at(a,b)!=98 and g.random()<.8]; spots.append((x,y,5))
    # the old road's end, on a rock by itself, with a house still on it
    x,y=STACK; q=rough(ring(x,y,7,14),4,.8,2); i.shade(q,2); i.poly([(a,b+2.6) for a,b in q],(128,114,98),dk,3); i.poly(q,(152,162,104),(206,198,160),3); [i.poly(rough(rect(x+1.6+k*.3,y+3+o*1.7-3,1.4,1.5),k+o,.07,2),(168,164,132),(120,110,92),1) for k in range(3) for o in range(3)]; i.house(x-2.6,y-1,5,4.2,.2,(128,112,98)); i.poly(rect(x-3.4,y-2,1.6,1.4,.3),(40,34,34),dk,1)
    for x,y,r in((160,16,2.6),(184,19,2.2),(252,24,3),(262,28,2),(22,2,2.2),(60,5,2.6)): i.poly([(a,b+1.2) for a,b in rough(ring(x,y,r,9),int(x),.4,2)],(112,100,88),dk,2); i.poly(rough(ring(x,y,r,9),int(x),.4,2),(168,160,136),None)
    # the three hanging houses: half of each over the edge, on props, with their ropes
    for x,y,t,c in((27,16.6,.2,(150,92,66)),(37,18.6,.1,(118,112,106)),(47,19.6,.02,(146,112,68))):
        i.poly(rect(x,y-2.2,7.4,1.4,t),(112,80,56),dk,2); i.house(x,y-1,6,5.4,t,c); spots.append((x,y,7)); [i.line([(x+a,y-3.8),(x+a*1.1,y-8.6)],(232,222,190),2) for a in(-1.6,1.4)]; i.poly(rect(x+1.5,y-8.8,1.1,1.1),(178,138,84),dk,1)
    for _ in range(50): x=g.uniform(4,70); y=g.uniform(6,16); at(x,y)==98 and i.dot(x,y,.24,(250,250,246),(110,110,110),1)
    # the castle: what is left of it, and the other half in the water
    x,y=CASTLE; wc=(166,158,146); wall=lambda p,o=2.2:(i.shade([(a+.1,b) for a,b in p]+[(a+.1,b+1.6) for a,b in p[::-1]],2.4),i.line(p,dk,o*S+6),i.line(p,wc,o*S),[i.poly(rect(a,b,.8,.8),mix(wc,(250,244,226),.4)) for (a,b),_ in every(p,1.7)])
    q=[(203,21),(203,42),(232,42),(235,28)]; i.poly([(203,24),(203,42),(232,42),(234,29),(222,21),(210,22)],(184,172,146)); wall(q)
    for a,b,r in((203,42,3.2),(232,42,3.2),(203,24,2.8)): i.shade(ring(a,b,r,12),3); i.dot(a,b,r,wc,dk,4); i.dot(a,b,r*.66,(112,104,110),dk,2)
    i.poly(rect(214,42,4,2.8),(104,76,54),dk,2); i.house(218,31,15,8,0,(98,92,112)); i.dot(226.4,26.6,3.6,wc,dk,4); i.dot(226.4,26.6,2.4,(104,130,104),dk,2); [i.dot(228+k*.8,23-k*1.6,.7+k*.35,(150,206,130,150-k*26)) for k in range(5)]
    for a in(209,213): i.dot(a,37,1,(96,128,76),dk,1)
    sub=(104,158,164); i.line([(198,9),(199,3.4),(208,1.6)],(84,136,146),16); i.line([(198,9),(199,3.4),(208,1.6)],sub,11); i.line([(203,10.4),(213,9),(214,3)],(84,136,146),14); i.line([(203,10.4),(213,9),(214,3)],sub,9)
    for a,b,z in((198,9.4,2.2),(208,1.8,2),(221,4,1.8)): i.dot(a,b,z,sub,(74,124,136),3); i.dot(a,b,z*.55,(70,116,132))
    i.poly(rect(205.6,5.6,6.4,4,.12),(128,140,158),(74,110,128),3); i.line([(202.5,5.2),(208.7,6)],(160,176,186),2)
    for a,b,t in((211,13,.5),(217,12.4,-.3),(224,12,.9),(228,8,.2)): i.poly(rect(a,b,g.uniform(3,5),1.9,t),mix(wc,(70,90,104),.35),dk,2)
    i.dot(219,13.4,2.6,mix(wc,(70,90,104),.3),dk,3); i.dot(219,13.4,1.5,(70,100,120),dk,2)
    i.poly(rect(235,31,2,1.6,.5),(40,34,34),dk,2); i.line(sm([(235.4,30.4),(236.4,26.6),(235,21)],12),(122,196,110),9); i.line(sm([(236.4,31),(238,27),(238,21)],12),(196,92,168),5)
    spots+=[(218,32,20)]
    # the ship that broke its cart eighty years ago, turned over, and lived in
    x,y=162.6,80; q=[(x-3,y-8),(x+3,y-8),(x+3.6,y),(x+2.4,y+6),(x,y+9),(x-2.4,y+6),(x-3.6,y)]; i.shade(q,3); i.poly(q,(112,80,58),dk,4); [i.line([(x+a*3,y-7.6),(x+a*3.4,y),(x,y+8.4)],(82,58,42),2) for a in(-.7,-.35,.35,.7)]; i.line([(x,y-8),(x,y+9)],(160,122,86),5); i.dot(x+1,y-4,.9,(120,112,106),dk,2); [i.dot(x+1.4+k*.4,y-5.6-k*1.3,.6+k*.25,(232,232,232,140-k*30)) for k in range(4)]; i.poly(rect(x-3.6,y+1,.8,1.6),(250,206,110),dk,1)
    [i.dot(x+a,y+b,1.3,(96,72,54),dk,2) for a,b in((6,8),(7.4,-4))]; spots.append((x,y,12))
    # the clams' way down: steps into the biggest hole, a windlass over it
    for k in range(7): i.poly(rect(209.6+k*.7,80.6+k*.8,2,.8,.7),(190,178,150),dk,1)
    i.line([(207,88),(225,84)],dk,7); i.line([(207,88),(225,84)],wood,4); i.dot(216,86,.8,(112,80,56),dk,2); i.line([(216,86),(216.4,89)],(236,226,200),2)
    for x,y,r in PITS[1:5]: [i.line([(x+math.cos(a)*(r+2.6)-.7,y+math.sin(a)*(r+2.2)),(x+math.cos(a)*(r+2.6)+.7,y+math.sin(a)*(r+2.2))],(222,210,180),3) for a in(0,1,2.2,3.2,4.2,5.4)]
    # the temple, older than anybody's prayers
    x,y=TEMPLE; i.poly(rough(rect(x,y,20,26),3,.5,3),(188,182,160),(116,106,92),3); i.poly(rough(rect(x,y,15,21),5,.3,3),(206,200,180),(150,140,122),2)
    for k in range(6):
        for a in(-8.4,8.4):
            b=y-10.5+k*4.2
            if (k,a) in((1,8.4),(4,-8.4)): i.poly(rect(x+a*1.5,b+1,6,1.5,.3 if a>0 else -.4),(214,208,190),dk,2)
            elif (k,a)!=(5,8.4): i.shade(ring(x+a,b,1.1,10),3); i.dot(x+a,b,1.1,(222,216,198),dk,2); i.dot(x+a,b,.6,(196,188,168))
    i.poly(rect(x,y-7,7,2,0),(176,168,148),dk,2); i.poly(rect(x,y-9.6,13,1.4),(150,120,104),dk,2); [i.dot(x-5+k*2.5,y-9.6,.5,(222,216,198)) for k in range(5)]; spots.append((x,y,19))
    # the oxen's meadow by the halfway stop; the field for travellers; fields and trees of the village across the river
    q=[(210,186),(250,182),(256,206),(236,224),(210,218)]; i.line(rough(q,4,.4,5)+[q[0]],(112,82,56),3); [i.dot(a,b,.42,(150,110,72),dk,1) for (a,b),_ in every(q+q[:1],3)]; [ox(g.uniform(216,246),g.uniform(190,212),g.uniform(0,6.2),g.choice(((150,98,64),(196,168,130),(120,82,60)))) for _ in range(9)]; spots+=[(x,y,9) for x in range(214,254,9) for y in(190,202,214)]
    i.house(203,214,10,6,.05,(140,98,64)); i.house(204,193.6,7,5,-.05,(156,82,62)); spots+=[(203,214,9),(204,194,7)]
    i.poly(rough(rect(214,169,42,10,.2),5,.7,4),(184,164,116,190)); i.dot(214,169,1,(70,64,62),dk,2); [i.line([(196+k*8,162+k*1.6),(200+k*8,168+k*1.6)],(150,128,92),2) for k in range(5)]; spots+=[(x,169+(x-214)*.2,7) for x in range(194,237,7)]
    for x,y,a,b,c in((42,120,18,12,(196,176,96)),(44,138,20,14,(128,152,78)),(70,148,18,12,(170,150,92)),(96,140,16,14,(150,164,86))): i.poly(rough(rect(x,y,a,b),int(x),.4,4),c,(104,92,62),2); [i.line([(x-a/2+.8,y-b/2+k*1.6+1),(x+a/2-.8,y-b/2+k*1.6+1)],mix(c,(70,60,40),.3),2) for k in range(int(b/1.6))]; spots+=[(x+d,y,9) for d in(-6,6)]
    # the bench over the gulf
    x,y=262,272; i.poly(rough(ring(x,y,3.4,10),2,.3,2),(196,172,124)); i.poly(rect(x,y-.6,3.4,.9),wood,dk,2); i.line([(x+4,y),(x+4,y-3)],(96,70,50),4); i.dot(x+4,y-3.2,.7,(250,214,130),dk,2); spots.append((x,y,7))
    # where the ships go back to the water
    for k in range(9): i.poly(rect(200.8+k*.7,266+k*1.4,8.6,.9,-.35),(160,118,76),dk,1)
    hull(214,292,1.1,15,5.4); hull(184,288,.2,12,4.6,(128,96,74)); [i.poly(rect(172.6+k*.05,271+k*1.4,2.4,1.2),(172,128,80),(84,58,38),1) for k in range(9)]
    for x,y,t in((177.6,277,1.4),(168.6,279,1.7)): i.poly([(x-1.5*math.cos(t),y-1.5*math.sin(t)),(x+.6*math.sin(t),y-.6*math.cos(t)),(x+1.6*math.cos(t),y+1.6*math.sin(t)),(x-.6*math.sin(t),y+.6*math.cos(t))],(178,130,84),dk,2)
    for x,y in((181,266),(216,266)): i.line([(x-3,y),(x+3,y+.6)],(96,70,50),3); [i.line([(x-2.6+k*.9,y),(x-2.6+k*.9+.2,y+2.6)],(226,216,190),1) for k in range(6)]
    def free(x,y,z): return not(x<CX+z and y>CY-z) and all(0<=x+a<W and 0<=y+b<H and at(x+a,y+b)==4 for a,b in((z,0),(-z,0),(0,z+.8),(0,-z-1.2))) and all(math.dist((x,y),q[:2])>q[2]+z for q in spots) and all(min(math.dist((x,y),p) for p in l[::4])>wd/2+z+.5 for l,wd in lines)
    def grow(n,f,r0,r1,box,test=None):
        k=0
        for _ in range(n*30):
            if k>=n: return
            x,y,z=g.uniform(box[0],box[2]),g.uniform(box[1],box[3]),g.uniform(r0,r1)
            if (test is None or test(x,y)) and free(x,y,z): f(x,y,z); spots.append((x,y,z*.6)); k+=1
    def leafy(x,y,z): c=g.choice(((108,146,76),(122,156,82),(94,134,70))); i.shade(ring(x,y,z*.8,9),z*1.5); q=ring(x,y,z,9); i.poly(rough(q,g.randrange(999),z*.16,2),mix(c,(30,46,24),.35)); i.poly(rough([(x+(u-x)*.78-z*.1,y+(v-y)*.78-z*.12) for u,v in q],g.randrange(999),z*.14,2),c)
    def bent(x,y,z): c=g.choice(((116,142,78),(132,148,88))); i.shade(ring(x,y+z*.4,z*.7,9),z*1.3); q=[(x+(u-x)*.8,y+(v-y)*1.25+z*.3) for u,v in ring(x,y,z,9)]; i.poly(rough(q,g.randrange(999),z*.16,2),mix(c,(30,46,24),.35)); i.poly(rough([(x+(u-x)*.74,y+(v-y)*.7+.1) for u,v in q],g.randrange(999),z*.14,2),c)      # the sea wind has combed them
    R1=lambda x,y,z:i.stone(x,y,z,g,(176,168,150)); al_=(0,0,W,H)
    grow(40,bent,1,2,(0,20,W,70)); grow(120,leafy,1.4,3,(206,110,W,H),lambda x,y:x<258 and math.sin(x*.09)+math.sin(y*.1+1)>-.2+(260-x)*.012); grow(46,leafy,1.3,2.6,(154,160,206,270)); grow(44,leafy,1.3,2.6,(0,60,150,162)); grow(10,R1,1.6,2.8,al_); grow(90,R1,.35,1.1,al_)
    k=0
    for _ in range(9000):
        x,y=g.uniform(0,W),g.uniform(0,H)
        if k>1300: break
        if at(x,y)!=4 or any(math.dist((x,y),q[:2])<q[2]*.8 for q in spots[:110]) or any(min(math.dist((x,y),p) for p in l[::8])<wd/2+.6 for l,wd in lines): continue
        k+=1; c=g.choice(((196,196,136),(176,184,112),(160,176,100))); [i.line([(x+o*.25,y),(x+o*.3+.1,y-.9)],c,1.6) for o in(-1,0,1)]
    for p,wd in WAYS:                                                       # does a house stand on a road?
        for x,y in sm(p,40):
            for a in HUTS+OTHER+DOCKS+[(146,92,13,6,.1),(203,214,10,6,0),(204,193.6,7,5,0)]:
                u,v=x-a[0],y-a[1]; c_,s_=math.cos(a[4]),math.sin(a[4])
                if abs(u*c_+v*s_)<a[2]/2+.6 and abs(-u*s_+v*c_)<a[3]/2+.6: print('ROAD UNDER HOUSE',a,round(x),round(y)); break
    for a in HUTS+OTHER+DOCKS+[(146,92,13,6,.1),(203,214,10,6,0),(204,193.6,7,5,0)]: min(math.dist(a[:2],p) for p in T+loop)<3.2+a[2]/2 and print('ON THE TRACK',a)
    return i
def draw():
    m,LV=paint(); m=Image.fromarray(np.clip(m,0,255).astype('uint8')); i=things(LV); m.paste((26,24,30),(0,0),i.s.resize((w,h),Image.LANCZOS).filter(ImageFilter.GaussianBlur(1.6)).point(lambda v:v*105//255)); t=i.i.resize((w,h),Image.LANCZOS); m.paste(t,(0,0),t)
    import grande as G; u=6.25; k=G.draw(None,u,False).crop([int(v*u) for v in(878.84,259,997.84,371.6)]).resize((int(CX*S),h-int(CY*S)),Image.LANCZOS) if not os.environ.get('FAST') else None
    k and m.paste(k,(0,int(CY*S))); return m
SITES=((119,64,'El puerto de arriba','Las grúas suben el barco entero'),(139,104,'El camino de los barcos','Losas con dos surcos, de mar a mar'),(198,178,'El cambio','A medio camino: bueyes, cuadra y apartadero'),(206,262,'La playa del golfo','Aquí vuelven al agua'),(76,28,'Las casas que ya no están','Tres filas de cimientos; una ya cae'),(37,12,'Las casas colgadas','Antes estaban lejos del borde'),(218,36,'El castillo del acantilado','Medio en el agua. Siempre la misma cara'),(242,24,'El desagüe','Siglos de pociones que salieron mal'),(226,92,'La boca grande','Por aquí se baja a los túneles'),(246,76,'El suelo hundido','Cada hoyo, un túnel que se ha caído'),(174,20,'La roca de la casa','El camino viejo sigue ahí enfrente'),(171,86,'El barco del revés','Se rompió el carro, y viven en él'),(262,122,'El templo de los dioses','Un mural con las caras borradas'),(74,140,'La aldea de la otra orilla','Huertas para la capital'),(172,244,'La aldea de los muelles','Redes, barcas y quien guía los barcos'),(262,264,'El banco del golfo','De noche, algo brilla bajo el agua'),(222,176,'El campo de los viajeros','Junto al camino de los elfos'),(192,5,'El castillo hundido','Agua clara: se baja con la burbuja'))
if __name__=='__main__':
    m=draw(); len(sys.argv)>2 and m.save(sys.argv[2],quality=92); s=m.copy(); d=ImageDraw.Draw(s); q=int(CX*S),int(CY*S); s.paste((247,240,222),(0,q[1],q[0],h),Image.new('L',(q[0],h-q[1]),110)); d.line([(0,q[1]),q,(q[0],h)],fill=(60,44,40),width=6)
    R_.sheet(s,'La costa del norte',[q[:2] for q in SITES],((3,42,'Al Colegio','lm'),(293,172,'Al bosque de los elfos','rm'),(75,236,'La capital','mm'),(262,5,'El mar del norte','mm'),(250,300,'El golfo','mm')),[q[2:] for q in SITES],((208,68),(232,80),(194,92),(212,112),(250,58),(178,46),(144,44),(282,80),(284,216),(284,246),(232,246),(20,80)),0,880,112).save(sys.argv[1],quality=86)
