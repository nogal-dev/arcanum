"""El camino de los elfos: python tools/planos/zonas/elfos.py <sheet.jpg> [<clean.jpg>]
123 x 353 squares, between the northern coast and the woodcutters. The elves' wood reached this far sixty years ago: not a tree is left, only stumps, older in the west and newer toward the wood."""
import sys,os; sys.path[:0]=[os.path.dirname(os.path.abspath(__file__)),os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')]
from trazos import *
from trazos import rough,rect
import numpy as np, risco as R_, rodadas_nueva as N, llanos
far=llanos.far; W,H=123,353; w,h=W*S,H*S; N.W,N.H,N.w,N.h=W,H,w,h; R_.w,R_.h=w,h; V,soft,nz,mask=N.V,N.soft,N.nz,N.mask
Yp,Xp=np.mgrid[0:h,0:w].astype('float32')/S
fine=nz(.35,1)-.5; mid=nz(2.4,2)-.5; big=nz(11,3)-.5; wide=nz(30,4)-.5
COAST=[(-9,78),(8,78),(24,75),(40,71),(54,63),(66,50),(76,34),(90,26),(106,18),(123,9),(134,2)]
GULF=[(134,324),(110,325),(92,324),(74,327),(52,325),(30,326),(12,324),(-9,324)]
ROAD=[(-3,211.5),(18,213),(40,219),(62,224),(86,229),(106,235),(126,237)]
WAYS=[(ROAD,2),([(44,220),(48,196),(40,172),(38,150),(46,126),(60,104),(74,84),(88,62),(98,50)],1.5),([(66,224),(70,214),(70,205)],1.3),([(86,229),(90,212),(95,194),(95,183)],1.2),([(38,150),(54,146),(68,144)],1.1),([(66,225),(58,250),(56,276),(62,300),(64,314)],1.3),([(56,272),(74,278),(86,284)],1.1)]
ROOTS=[([(128,33),(112,36),(98,31),(84,40),(70,36),(58,44),(44,38)],3.2),([(98,31),(92,20),(78,14),(66,18),(54,10)],2.3),([(84,40),(72,52),(60,56),(48,54)],2.1),([(112,36),(108,18),(100,8),(88,2)],1.8)]
BRIDGE=[([(4,166),(18,158),(30,152),(40,150),(52,156),(62,166),(70,164)],2.3),([(104,112),(90,108),(74,112),(60,104),(46,108),(34,100)],2.1)]
LOMAS=[(14,98,7.6),(30,120,8.4),(12,136,7),(12,188,8.6),(18,236,6.8),(8,262,7.8),(40,256,6.6),(40,300,7.4),(12,304,8),(56,128,5.6)]; SPLIT=(27,199,9); HUT=(34,287,10.5)
INN=(70,193,11.5); HIGH=(95,173,9); SAW=(77,144,8.4); HOLLOW=(88,122,8.6)
def dist(k): d=far(np.asarray(Image.fromarray((k*255).astype('uint8')).resize((w//4,h//4)))>127); return np.asarray(Image.fromarray(d).resize((w,h),Image.BICUBIC))*4/S
def paint():
    m=np.zeros((h,w,3),'float32'); blend=lambda a,b,t:V(*a)*(1-t[...,None])+V(*b)*t[...,None]
    def lay(k,c,g=.15): k=np.asarray(k,'float32')[...,None]; c=c if isinstance(c,np.ndarray) and c.ndim==3 else V(*c)*(1+fine*g+mid*g*.5)[...,None]; m[:]=m*(1-k)+c*k
    LV=np.full((h,w),4.,'float32'); blur=lambda k,r:np.asarray(Image.fromarray((np.asarray(k)*255).astype('uint8')).filter(ImageFilter.GaussianBlur(r))).astype('float32')/255
    gr=blend((158,180,112),(142,166,100),soft((nz(14,5)-.42)*4)); dr=blend((172,170,112),(160,154,100),soft((nz(9,8)-.42)*4)); ea=blend((180,160,114),(170,148,102),soft((nz(9,6)-.42)*4))
    t=soft((Xp-22+wide*26+big*14)/34)[...,None]; u=soft((Xp-62+wide*26+big*16)/36)[...,None]; g0=(gr*(1-t)+dr*t)*(1-u)+ea*u
    sw=nz(46,21,26)*4+nz(20,22,12)*1.5; gy,gx=np.gradient(sw,1/S); lay(np.ones((h,w)),g0*(np.clip(1+(gx*.5+gy*.9)*.7,.84,1.14)*(1+fine*.16+mid*.1))[...,None]); lay(u[...,0]*soft((nz(4,31)-.6)*8)*.35,(150,150,92))
    c=sm(COAST,20); g=sm(GULF,20); nsea=mask(c+[(134,-9),(-9,-9)]); ssea=mask(g+[(-9,H+9),(134,H+9)]); sea=nsea|ssea; dl=dist(~nsea); dg=dist(~ssea); inl=dist(sea)
    wat=lambda d:blend((108,160,184),(66,112,150),soft((d-4)/14))*(1+soft((nz(9,13,.7)-.64)*9)*.2+fine*.05)[...,None]; lay(blur(sea,1),wat(np.where(ssea,dg,dl)))
    wl=5.6; lay(nsea*soft((wl-dl)/1.2)*.95,(168,156,134)); lay(nsea*soft((wl-dl)/1)*soft((nz(.9,14,6)-.42)*6)*.5,(110,98,88)); lay(nsea*soft((dl-wl+.2)/.6)*soft((wl+2-dl)/.9)*.75,(224,238,240))
    ck=soft((74-Xp+big*10)/14); lay(ssea*ck*soft((4-dg)/1)*.95,(160,148,126)); lay(ssea*ck*soft((4-dg)/1)*soft((nz(.9,14,6)-.42)*6)*.45,(104,94,84)); lay(ssea*(1-ck)*soft((3.5-dg)/3)*.8,(190,186,150)); lay(ssea*(soft(1-np.abs(dg-(4.6*ck+1.2*(1-ck)))/.6))*.7,(226,238,240))
    nr=dist(ssea); lay((~sea)*(1-ck)*soft((6-nr+mid*3)/2.5)*.95,(218,200,152)); lay((~sea)*soft((1.1-inl)*2)*.8,(206,198,156)); LV=np.where(sea|(inl<2),98,LV)
    return m,LV
def things(LV):
    i=R_.Ink(); g=random.Random(7); at=lambda x,y:LV[min(h-1,max(0,int(y*S))),min(w-1,max(0,int(x*S)))]; dk=(56,46,42); wood=(150,104,66); lines=[]; spots=[(x,y,r+1.5) for x,y,r in LOMAS+[SPLIT,HUT,INN,HIGH,SAW,HOLLOW]]
    # the trunks were dragged over here for sixty years
    for k in range(13): x=g.uniform(70,112); y=g.uniform(110,312); i.line(sm([(x,y),(x+8,y+g.uniform(-2,3)),(122,y+g.uniform(-5,6))],16),(140,116,80,110),g.choice((5,8)))
    for p,wd in WAYS:
        l=sm(p,90)
        for x,y in l[::2]: i.dot(x,y,wd/2+.22,(126,106,74))
        for x,y in l[::2]: i.dot(x+g.uniform(-.1,.1),y+g.uniform(-.1,.1),wd/2,(192,164,116))
        lines.append((l,wd))
    def root(p,z,c,grow=0):                                                # a root as thick as a house, going in and out of the ground
        l=sm(p,40); n=len(l); Q=[(x,y,z*(1-.72*k/n)+math.sin(k*.19)*.16*z*.5) for k,(x,y) in enumerate(l)]
        for x,y,r in Q[::3]: i.e.ellipse(i.q([(x-r+.9,y-r+1),(x+r+.9,y+r+1)]),fill=255)
        for o,f,cc in((0,1,dk),(0,.9,c),(-.22,.55,mix(c,(244,226,190),.25))): [i.dot(x+o*r,y+o*r,r*f+(.16 if f==1 else 0),cc) for x,y,r in Q]
        for o in(-.3,.1,.4): i.line([(x+o*r,y+o*r*.8+math.sin(k*.3+o*9)*.14) for k,(x,y,r) in enumerate(Q)],mix(c,(50,38,30),.45),1.5)
        return Q
    def loma(x,y,r):                                                       # the oldest stumps: a round hill, if nobody tells you
        q=rough(ring(x,y,r,26),int(x*y),r*.1,3); i.shade(q,1.8); i.poly(q,(112,134,82)); f=lambda k,o:[(x+(a-x)*k-o,y+(b-y)*k-o) for a,b in q]; i.poly(f(.93,.15),(132,156,92)); i.poly(f(.74,.5),(150,174,106)); i.poly(f(.5,.8),(162,186,116))
        for a in range(7): t=a*.9+x; i.line([(x+math.cos(t)*r*.96,y+math.sin(t)*r*.96),(x+math.cos(t)*r*1.22,y+math.sin(t)*r*1.22)],(122,142,86),7)
    def stump(x,y,r,age,cracks=3,n=None):                                  # age 0: cut this year; 1: grey and split
        bark=mix((120,84,56),(104,98,92),age); top=mix((222,172,112),(178,172,160),age); q=rough(ring(x,y,r,max(9,int(r*5))),int(x*9+y),r*.1,2)
        if r>2: [i.poly([(x+math.cos(t-.26)*r*.93,y+math.sin(t-.26)*r*.93),(x+math.cos(t-.07)*r*1.13,y+math.sin(t-.07)*r*1.13),(x+math.cos(t+.05)*r*1.16,y+math.sin(t+.05)*r*1.16),(x+math.cos(t+.24)*r*.93,y+math.sin(t+.24)*r*.93)],bark,dk,2) for t in(a*.79+x for a in range(8))]
        i.shade(q,min(2.4,r*.7)); i.poly(q,bark,dk,2 if r<2 else 3); f=lambda k:[(x+(a-x)*k,y+(b-y)*k) for a,b in q]; i.poly(f(.84),top)
        for k in range(1,(n or max(2,int(r*1.5)))): i.line(f(.84*k/(n or max(2,int(r*1.5))))+f(.84*k/(n or max(2,int(r*1.5))))[:1],mix(top,(96,70,50),.3),1.2)
        for a in range(cracks if r>1.6 else 0): t=a*2.1+y; i.line([(x+math.cos(t)*r*.2,y+math.sin(t)*r*.2),(x+math.cos(t+.1)*r*.5,y+math.sin(t+.1)*r*.5),(x+math.cos(t)*r*.86,y+math.sin(t)*r*.86)],(74,62,54),2+r*.25)
    for q in LOMAS: loma(*q)
    # the hill that has split open, with rings inside
    x,y,r=SPLIT; loma(x,y,r); q=[(x+2,y-8.6),(x+8.4,y-4),(x+9.2,y+3),(x+5,y+8),(x-1,y+6),(x+1,y),(x-2,y-5)]; i.poly(rough(q,3,.5,3),(126,100,74),dk,3); [i.line([(x+math.cos(a/10)*k,y+math.sin(a/10)*k) for a in range(-11,12)],(206,178,134) if k%2 else (160,128,92),4) for k in range(2,9)]; [i.stone(x+10.6+a,y+b,.8,g,(150,120,88)) for a,b in((0,-3),(1.4,0),(.2,3.6),(-3,7))]
    for p,z in BRIDGE: root(p,z,(138,112,82))
    for a,b,t in((38.6,153.2,.05),(38.1,147.8,.05),(57.6,107,.62),(61,101.6,.62)):                # the path goes under them, through an arch: dark at both mouths
        i.poly(rect(a,b,2.6,2,t),(54,42,36),dk,2)
    # the northern headland: cut too, and its roots go on into the sea
    for p,z in ROOTS[::-1]: root(p,z,(132,122,110) if z<3 else (136,116,92))
    def wreck(x,y,t,L,B,c):
        f=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t)); q=[f(-L*.5,-B*.3),f(-L*.16,-B/2),f(L*.16,-B*.48),f(L*.02,-B*.1),f(L*.2,B*.16),f(0,B/2),f(-L*.3,B*.44)]; i.shade(q,1.4); i.poly(q,c,dk,3); [i.line([f(k*L/12-L*.1,-B*.42),f(k*L/12-L*.1,B*.4)],mix(c,(40,26,18),.5),2) for k in range(-3,3)]; i.poly([f(L*.26,-B*.36),f(L*.5,0),f(L*.3,B*.4),f(L*.34,0)],c,dk,3); i.line([f(-L*.1,0),f(-L*.05,B*1.3)],(104,76,54),4)
    for a in((50,26,.5,15,5.4,(128,92,66)),(70,8,-.5,14,5,(112,90,76)),(34,50,1.2,12,4.6,(142,104,72))): wreck(*a)
    [i.poly(rect(g.uniform(20,86),g.uniform(4,46),1.6,.4,g.uniform(0,3)),(170,128,84),dk,1) for _ in range(0)]
    for a,b,t in((40,20,.3),(58,24,1),(80,22,.2),(28,42,.8),(46,60,2),(62,3,.5),(24,58,.1)): i.poly(rect(a,b,1.9,.5,t),(170,128,84),dk,1)
    # those who live on what the sea brings: a house made of ships
    i.house(103,52,8,5.4,.1,(128,92,70)); i.poly([(108.6,49.8),(111.6,52.4),(108.6,55)],(142,104,72),dk,2); i.house(110,62,5,4,-.2,(104,104,108)); [i.poly(rect(95+k*.3,57+k*1.1,5,.8,.06),(166,122,80),(84,58,38),1) for k in range(4)]; i.dot(97,44,1.1,(80,72,68),dk,2); i.dot(97,44,.55,(250,170,80)); spots+=[(104,53,9),(110,62,6),(97,45,3)]
    # the inn inside a stump
    x,y,r=INN; stump(x,y,r,1,0,14); q=rough(ring(x,y,r*.74,24),5,.3,2); i.poly(q,(70,52,42),dk,4); i.poly(rough(ring(x,y,r*.7,24),5,.3,2),(178,136,92))
    for a,b in(((-7.8,-1),(-1.5,-1)),((1.6,-7.8),(1.6,-2.4)),((1.6,1.6),(1.6,7.4))): i.line([(x+a[0],y+a[1]),(x+b[0],y+b[1])],(96,68,48),6)
    i.dot(x-3.6,y+3.4,1.1,(90,80,76),dk,2); i.dot(x-3.6,y+3.4,.6,(250,170,80)); [i.dot(x+a,y+b,.7,(134,92,60),dk,1) for a,b in((-.8,3.6),(-5.4,1.4),(-1.6,6))]; [i.poly(rect(x+a,y+b,1.3,2.2,t),(196,84,72) if a>4 else (88,120,150),dk,1) for a,b,t in((4,-5.2,0),(6.2,-3.6,.3),(4.2,4.6,0),(6.2,2.6,0),(-5,-3.6,.4),(-2.6,-5.6,.1))]
    i.poly([(x-r*.55,y-r*.5),(x+r*.1,y-r*.72),(x+r*.66,y-r*.3),(x+r*.2,y-.4),(x-r*.5,y-1.4)],(146,106,72,235),dk,3); [i.line([(x-6+k*1.5,y-7+abs(k-3)*.3),(x-5.4+k*1.5,y-1.8)],(112,80,56),1.5) for k in range(8)]; i.dot(x-1.4,y-5,.9,(120,112,106),dk,2); [i.dot(x-1+k*.5,y-6.6-k*1.5,.6+k*.3,(232,232,232,140-k*30)) for k in range(4)]; i.poly(rect(x,y+r*.86,2.4,2.4),(192,164,116)); i.line([(x+3.4,y+12.6),(x+3.4,y+10)],(96,70,50),4); i.poly(rect(x+4.8,y+10.2,2.4,1.5),(206,160,90),dk,1)
    q=rect(60,236.6,44,10,.17); i.poly(rough(q,5,.7,4),(188,164,118,200)); i.dot(60,237,1,(70,64,62),dk,2); [i.line([(40+k*9,230+k*1.5),(45+k*9,236+k*1.5)],(150,128,92),2) for k in range(5)]; spots+=[(x,237+(x-60)*.17,7) for x in range(38,84,7)]
    # the one you can climb: the whole valley of stumps, and the tree
    x,y,r=HIGH; stump(x,y,r,1,2,12); [i.poly(rect(x-1.4+k*.7,y+r*1.14-k*.5+.6,2.2,1,-.2),(196,160,112),dk,1) for k in range(4)]; i.poly(rect(x,y-3,4,1.1),wood,dk,2)
    # the saw that stuck
    x,y,r=SAW; stump(x,y,r,.9,1,10); f=lambda u,v:(x+u*.96-v*.28,y+u*.28+v*.96); q=[f(-11.4,-.9),f(11.4,-.9)]+[f(11.4-k*.76,.9 if k%2 else 1.6) for k in range(31)]; i.shade(q,1.4); i.poly(q,(160,104,72),dk,2); i.line([f(-11,-.4),f(11,-.4)],(196,144,106),2); [i.poly([f(a-.4,-2.2),f(a+.4,-2.2),f(a+.4,2.2),f(a-.4,2.2)],(112,80,56),dk,2) for a in(-12,12)]
    # the hollow one, where a root still lives
    x,y,r=HOLLOW; stump(x,y,r,1,0,10); i.poly(rough(ring(x,y,r*.56,16),8,.5,2),(44,36,34),dk,3); i.line(sm([(x-3,y-3),(x,y-.5),(x+1,y+3)],9),(96,128,70),8); i.line(sm([(x-3,y-3),(x,y-.5),(x+1,y+3)],9),(172,220,120),3); [i.poly(rect(x-r*.5-k*.9,y+3+k*.5,1.6,.8,.5),(176,150,112),dk,1) for k in range(3)]
    # the woodcutter's hut, and the only tree
    x,y,r=HUT; loma(x,y,r); i.poly(rough(ring(x,y,r*.66,18),9,.5,2),(108,88,62),dk,3); i.poly(rough(ring(x,y,r*.6,18),9,.5,2),(140,160,96)); i.house(x+3,y+2.6,4.4,3.6,.1,(140,98,64)); i.shade(ring(x-2.2,y-1.4,1.9,9),3); i.poly(rough(ring(x-2.2,y-1.4,2.3,11),3,.4,2),(66,120,56)); i.poly(rough(ring(x-2.6,y-1.9,1.7,10),4,.3,2),(112,178,82)); i.dot(x-3,y-2.5,.7,(176,220,130)); i.poly(rect(x-2,y-r*.66,2,2.4),(192,164,116))
    # the elves' dead lanterns: their town came to here
    for k in range(9): x=52+math.sin(k*1.3)*3; y=92+k*27; at(x,y)==4 and all(math.dist((x,y),q[:2])>q[2] for q in spots) and (i.shade(rect(x,y,.5,.5),2.6),i.line([(x,y),(x+.2,y-3.4)],(206,206,196),4),i.dot(x+.3,y-4,.95,(150,160,160),dk,2),i.dot(x+.3,y-4,.45,(84,92,96)),spots.append((x,y,2.4)))
    # goats, which eat whatever comes up
    q=[(80,280),(104,278),(108,296),(96,304),(78,300)]; i.line(rough(q,4,.4,5)+[q[0]],(112,82,56),3); [i.dot(a,b,.4,(150,110,72),dk,1) for (a,b),_ in every(q+q[:1],3)]; i.house(85,284.6,6,4.6,.05,(134,104,72)); spots+=[(x,y,8) for x in(84,94,104) for y in(283,296)]
    for _ in range(12): x,y=g.uniform(82,103),g.uniform(289,300); t=g.uniform(0,6.2); i.shade(ring(x,y,.6,8),.5); i.poly([(x+.8*math.cos(t)*math.cos(a)-.45*math.sin(t)*math.sin(a),y+.8*math.sin(t)*math.cos(a)+.45*math.cos(t)*math.sin(a)) for a in(k*.63 for k in range(10))],g.choice(((236,230,216),(206,190,164),(120,96,78))),dk,1); i.dot(x+math.cos(t),y+math.sin(t),.32,(224,214,196),dk,1)
    # the slide the trunks went down to the sea, and a quay nobody uses
    for o in(-1.6,1.6): i.line([(64+o,308),(64+o,330)],(104,74,52),6)
    for k in range(14): k not in(8,11) and i.poly(rect(64,309+k*1.6,4,.9,.02*((k%3)-1)),(160,120,82),dk,1)
    for k in range(8): k not in(4,) and i.poly(rect(64,332+k*1.5,3,1.2),(150,116,84),(84,58,38),1)
    for a,b,t in((56,310,.2),(56.6,312,.25),(72,313,-.1),(73,340,.7),(54,336,-.3)): i.shade(rect(a,b,7,1.1,t),.6); i.poly(rect(a,b,7,1.1,t),(132,110,88),dk,2); i.dot(a+3.5*math.cos(t),b+3.5*math.sin(t),.55,(196,176,146),dk,1)
    spots+=[(64,314,8)]
    # and the rest of the wood that was
    def free(x,y,z): return all(-2<x+a<W+2 and at(x+a,y+b)==4 for a,b in((z,0),(-z,0),(0,z+.6),(0,-z-.6))) and all(math.dist((x,y),q[:2])>q[2]+z for q in spots) and all(min(math.dist((x,y),p) for p in l[::4])>wd/2+z+.5 for l,wd in lines+roots)
    roots=[(sm(p,20),z*1.7) for p,z in ROOTS+BRIDGE]
    for n,r0,r1,x0,x1,big_ in((60,2.4,4.6,22,90,1),(90,1.2,2.2,20,118,0),(250,.7,1.15,70,123,0)):
        k=0
        for _ in range(n*30):
            if k>=n: break
            x,y,z=g.uniform(x0,x1),g.uniform(12,322),g.uniform(r0,r1)
            if not free(x,y,z): continue
            k+=1; spots.append((x,y,z*(1.3 if big_ else 1))); age=1 if x<100 or g.random()<.7 else .25
            if x<44 and g.random()<.75: q=rough(ring(x,y,z,12),int(x*y),z*.12,2); i.shade(q,.8); i.poly(q,(116,136,84)); i.poly([(x+(a-x)*.72-.15,y+(b-y)*.72-.15) for a,b in q],(152,172,106))
            else: stump(x,y,z,age,2)
    k=0
    for _ in range(6000):
        x,y=g.uniform(0,W),g.uniform(0,H)
        if k>520: break
        if at(x,y)!=4 or g.random()<(x-20)/90 or any(math.dist((x,y),q[:2])<q[2] for q in spots) or any(min(math.dist((x,y),p) for p in l[::8])<wd/2+.6 for l,wd in lines): continue
        k+=1; c=g.choice(((196,196,136),(176,184,112),(160,176,100))); [i.line([(x+o*.25,y),(x+o*.3+.1,y-.9)],c,1.6) for o in(-1,0,1)]
    for _ in range(260):                                                   # chips and bark where they still cut
        x,y=g.uniform(74,W),g.uniform(20,316); at(x,y)==4 and i.poly(rect(x,y,.5,.2,g.uniform(0,3)),g.choice(((214,176,122),(140,108,78))))
    for p,wd in WAYS:
        for x,y in sm(p,40):
            for a in LOMAS+[SPLIT,HIGH,SAW]: math.dist((x,y),a[:2])<a[2]+wd/2 and print('ROAD OVER STUMP',a,round(x),round(y))
    return i
def draw():
    m,LV=paint(); m=Image.fromarray(np.clip(m,0,255).astype('uint8')); i=things(LV); m.paste((26,24,30),(0,0),i.s.resize((w,h),Image.LANCZOS).filter(ImageFilter.GaussianBlur(1.6)).point(lambda v:v*105//255)); t=i.i.resize((w,h),Image.LANCZOS); m.paste(t,(0,0),t); return m
SITES=((27,212,'La loma rota','Por dentro tiene anillos: no era una loma'),(84,202,'La posada del tocón','Dentro de un tocón hueco, con medio techo'),(80,246,'El campo de los viajeros','Entre la posada y el camino'),(44,160,'Las raíces','Altas como casas. El sendero pasa por un arco'),(64,137,'La sierra atascada','Nadie pudo sacarla. Sigue ahí'),(108,172,'El mirador del tocón','Desde arriba: la calva entera, y el árbol'),(102,122,'El tocón hueco','Dentro, una raíz que aún vive'),(60,92,'Los farolillos apagados','Hasta aquí llegaba la ciudad de los elfos'),(48,287,'El único árbol','Un leñador viejo lo esconde'),(95,308,'Las cabras','Se comen todo lo que brota'),(78,320,'El tobogán','Por aquí bajaban los troncos al barco'),(26,26,'La punta','Las raíces siguen bajo el agua, y rompen los barcos'),(114,44,'La casa de los restos','Hecha de barcos rotos'))
if __name__=='__main__':
    m=draw(); len(sys.argv)>2 and m.save(sys.argv[2],quality=92)
    R_.sheet(m,'El camino de los elfos',[q[:2] for q in SITES],((3,220,'A la costa','lm'),(120,228,'A los leñadores','rm'),(28,12,'El mar del norte','mm'),(28,344,'El golfo','mm')),[q[2:] for q in SITES],((16,118),(44,132),(20,160),(106,148),(80,92),(104,96),(112,206),(10,284),(24,244),(106,262)),0,880,112).save(sys.argv[1],quality=86)
