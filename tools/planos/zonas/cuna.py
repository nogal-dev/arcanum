"""La Cuna: python tools/planos/zonas/cuna.py <before | up> <sheet.jpg | -> [<clean.jpg>]
296 x 296 squares, in the middle of the steel lands. The yard where the walking city was built, half steel and half steam, and its automatons, whom nobody told that they had finished: they are building a second one in the same pit out of what the first lets fall. It is the dungeon, and its boss.
before: as you find it. up: the last room is lit and it stands up in its pit: its cranes are arms and its fallen belfry a head."""
import sys,os; sys.path[:0]=[os.path.dirname(os.path.abspath(__file__)),os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')]
from trazos import *
from trazos import rough,rect
import numpy as np, risco as R_, rodadas_nueva as N, llanos
far=llanos.far; W,H=296,296; w,h=W*S,H*S; N.W,N.H,N.w,N.h=W,H,w,h; R_.w,R_.h=w,h; V,soft,nz,mask,along,below=N.V,N.soft,N.nz,N.mask,N.along,N.below
MODE=sys.argv[1] if len(sys.argv)>1 else 'before'; UP=MODE=='up'
Yp,Xp=np.mgrid[0:h,0:w].astype('float32')/S; fine=nz(.35,1)-.5; mid=nz(2.4,2)-.5; big=nz(11,3)-.5; wide=nz(30,4)-.5
PIT=[(122,84),(127,78),(169,78),(174,84),(174,96),(180,97),(180,113),(174,114),(174,119),(180,120),(180,136),(174,137),(174,142),(180,143),(180,159),(174,160),(174,170),(122,170),(122,160),(116,159),(116,143),(122,142),(122,137),(116,136),(116,120),(122,119),(122,114),(116,113),(116,97),(122,96)]   # the city's own shape, with a bay for each of its six tracks
RAMP=[(148,150),(148,176),(152,206),(172,236),(206,256),(236,259)]; ROUTE=[(312,233),(272,245),(236,262),(204,284),(182,306)]
FLOOR=[(-20,-20),(20,-20),(24,0),(28,22),(34,48),(30,74),(24,100),(28,126),(22,152),(26,178),(20,206),(30,232),(42,256),(46,280),(44,316),(320,316),(320,-20)]; FLOOR=FLOOR[1:]
HEAPS=[(236,46,15,12,'doors'),(262,76,14,12,'wheels'),(226,82,11,9,'chairs'),(270,150,13,11,'pots'),(96,236,13,10,'plates')]
VENTS=[(52,168,8),(44,186,6),(62,186,7),(54,206,5.4),(40,150,4.6),(70,204,4)]
WAYS=[([(150,-4),(149,10),(146,24),(148,40),(149,58),(148,72)],2.2),([(148,64),(128,68),(108,76),(106,104),(104,140),(106,176),(98,200),(80,226),(72,258),(70,300)],2),([(148,64),(170,68),(190,78),(192,110),(194,150),(192,178),(186,196)],2),([(192,112),(214,116),(250,112),(300,118)],1.8),([(104,150),(88,160),(72,172)],1.4),([(118,28),(146,27)],1.4),([(72,258),(92,259),(112,262)],1.4)]
TRAILS=[[(300,100),(268,102),(238,100),(212,98),(186,92)],[(232,-4),(222,24),(206,44),(190,58),(176,76)],[(252,246),(238,214),(222,186),(204,166),(184,152)],[(60,-4),(72,30),(88,54),(104,76),(116,90)],[(30,262),(64,240),(92,212),(104,186),(116,164)]]
def paint():
    m=np.zeros((h,w,3),'float32'); blend=lambda a,b,t:V(*a)*(1-t[...,None])+V(*b)*t[...,None]; LV=np.full((h,w),4.,'float32')
    def lay(k,c,g=.15): k=np.asarray(k,'float32')[...,None]; c=c if isinstance(c,np.ndarray) and c.ndim==3 else V(*c)*(1+fine*g+mid*g*.5)[...,None]; m[:]=m*(1-k)+c*k
    blur=lambda k,r:np.asarray(Image.fromarray((np.asarray(k)*255).astype('uint8')).filter(ImageFilter.GaussianBlur(r))).astype('float32')/255
    # grey gravel, rust, and some dry grass on the outside; the nearer the pit the more trodden
    a=blend((156,148,126),(140,134,112),soft((nz(13,5)-.42)*4)); b=blend((150,146,92),(138,142,88),soft((nz(12,7)-.42)*4)); c=blend((134,122,104),(118,106,92),soft((nz(8,8)-.4)*4)); q=np.hypot(Xp-148,(Yp-122)*.92)
    t=soft((q-104+wide*70+big*20)/50)[...,None]; u=soft((96-q+big*30)/36)[...,None]; gr=(a*(1-t)+b*t)*(1-u)+c*u; lay(np.ones((h,w)),gr*(1+fine*.18+mid*.12)[...,None])
    lay(soft((nz(5,31)-.6)*8)*.42,(170,108,74)); lay(soft((nz(2,32)-.72)*12)*.4,(104,92,84)); z=soft((60-Xp+big*20)/30)*soft((Yp-130)/14)*soft((222-Yp)/14); lay(z*.55,(206,192,166))
    # the city's road, and the old way it went out by, with grass on it
    for p,hw,old in((RAMP,26,1),(ROUTE,28.4,0)):
        d,sd,al=along(sm(p,26)); wob=mid*1.1; lay(soft((hw-d+wob)/2.4)*(.7 if old else .95),blend((140,134,98),(126,124,88),soft((nz(7,9)-.4)*3)) if old else blend((146,132,106),(130,116,94),soft((nz(7,9)-.4)*3)))
        r=np.abs(np.abs(sd)-(hw-5)); q=soft((3.1-r)*2.2)*(.55 if old else 1); lay(q,(112,112,76) if old else (104,88,72)); lay(q*soft(np.sin(al*4.6)*3)*(r<2.7),(94,98,66) if old else (70,58,50)); old or lay(soft(1-np.abs(r-3.1)/.35)*.6,(150,132,106)); LV=np.where(d<hw,97 if not old else 5,LV)
    # the pit: three levels of cut stone and iron, in the shape of what was born in it
    pk=mask(PIT); big_=mask([(148+(x-148)*1.2,124+(y-124)*1.13) for x,y in PIT]); rim=big_&~pk&(Yp<168); lay(blur(rim,2),blend((152,146,136),(132,126,118),soft((nz(3,61)-.4)*4))); ln=(np.abs((Xp%6)-3)<.12)|(np.abs((Yp%6)-3)<.12); lay(rim&ln,(110,104,98)); LV=np.where(rim,8,LV)
    fa=np.asarray(Image.fromarray((pk*255).astype('uint8')).resize((w//4,h//4)))>127; di=np.asarray(Image.fromarray(far(~fa).astype('float32')).resize((w,h),Image.BICUBIC))*4/S
    g_=soft((Yp-150)/22); lay(pk,blend((66,60,60),(140,130,96),g_)*(1+fine*.25)[...,None]); ln=(np.abs((Xp%4)-2)<.14)|(np.abs((Yp%8)-4)<.14); lay(pk&ln,(46,42,44)); lay(pk*soft((nz(2.6,62)-.6)*9)*.6,(132,84,60))
    for n,t_ in enumerate((.2,1.5,2.8)): e=di-t_; lay(pk*soft(e*4)*soft((1.3-e)*4)*(1-g_),blend((118-n*18,110-n*18,104-n*16),(74-n*12,68-n*12,68-n*10),soft(e))*(1+fine*.3)[...,None]); lay(pk*soft(1-np.abs(e)/.2)*(1-g_),(184-n*26,174-n*26,158-n*24))
    off=np.pad(blur(~pk,16),((26,0),(18,0)),'edge')[:h,:w]; lay(pk*off*.62*(1-g_*.8),(14,12,18)); LV=np.where(pk,95,LV)
    # the heaps, each of one kind of thing
    for n,(x,y,a_,b_,k_) in enumerate(HEAPS):
        for l,z in enumerate((1,.62)):
            q=np.hypot((Xp-x+l*1.2)/(a_*z),(Yp-y+l*1.4)/(b_*z))+mid*.16+big*.24; k=q<1; bw=below(k); wall=(bw>0)&(bw<2.2); lay((bw>=2.2)&(bw<4.4),m*(1-.4*soft(1-(bw-2.2)/2.2))[...,None]); lay(wall,blend((118,96,82),(64,54,50),soft(bw/2.2))*(1+fine*.5)[...,None]); lay(k,blend((138,118,102),(112,98,90),soft((nz(1.4,70+n)-.45)*5))*(1+fine*.4)[...,None]); LV=np.where(k,7,np.where(wall,97,LV))
    # the ground that smokes: why they chose this place
    for n,(x,y,r_) in enumerate(VENTS):
        q=np.hypot(Xp-x,(Yp-y)*1.15)+mid*2+big*3; lay(soft((r_+2-q)/1.4)*.9,(222,210,184)); lay(soft((r_*.72-q)*1.5),(190,150,96)); lay(soft((r_*.55-q)*2),blend((120,200,196),(70,146,158),soft((r_*.55-q)/3))); LV=np.where(q<r_+1,97,LV)
    # the mountains, nobody's (as in La orilla del golfo)
    fm=mask(FLOOR); cell=4; fa=np.asarray(Image.fromarray((fm*255).astype('uint8')).resize((w//cell,h//cell)))>127; df=Image.fromarray(far(fa).astype('float32')); dd=np.asarray(df.resize((w//20,h//20),Image.BOX).resize((w,h),Image.BICUBIC))*cell/S; dn=np.asarray(df.resize((w,h),Image.BILINEAR))*cell/S; dd=np.where(dn<4,dn+(dd-dn)*soft((dn-1)/3),dd)
    d0=dd+(mid*2.2+big*2+(nz(5,14)-.5)*3)*soft(dd/1.5+.4); rocky=~fm&(d0>.1); rocky=np.asarray(Image.fromarray((rocky*255).astype('uint8')).resize((w//6,h//6)).filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.MinFilter(3)).resize((w,h),Image.BICUBIC).filter(ImageFilter.GaussianBlur(3))).astype('float32'); rocky=(rocky+mid*40+fine*30>128)
    ridge=1-np.abs(nz(22,15)*2-1); M=3+np.clip(d0,0,5)*1.5+np.clip(d0-3,0,26)*(.22+.5*ridge)+(nz(9,16)-.5)*5*soft(d0/8)+(nz(3.4,17)-.5)*2.6*soft(d0/5)+(nz(1.1,18)-.5)*.9+(1-np.abs(nz(8,19)*2-1))*4*soft(d0/10); gy,gx=np.gradient(M*1.25,1/S); sh=np.clip(.44+(gx*.62+gy*.62+.5)/np.sqrt(gx*gx+gy*gy+1)*.6,.2,1.25); rk=blend((132,124,106),(110,106,106),soft((M-6)/9))*sh[...,None]+np.clip(.6-sh,0,1)[...,None]*V(4,8,20)
    f=Image.fromarray((rocky*255).astype('uint8')); bl=np.asarray(f.filter(ImageFilter.GaussianBlur(13))).astype('float32')/255; off=np.pad(bl,((11,0),(11,0)),'edge')[:h,:w]; m[:]=m*(1-.6*off*(1-rocky))[...,None]; a=np.asarray(f.filter(ImageFilter.GaussianBlur(1))).astype('float32')[...,None]/255; m[:]=m*(1-a)+rk*a; LV=np.where(rocky,99,LV)
    return m,LV
STEAM=[]; GLOW=[]; dk=(46,40,42); iron=(118,110,106); rust=(150,98,66); cop=(184,118,70); brass=(212,172,84)
PATCH=((128,66,50),(74,128,122),(184,120,70),(104,92,88),(86,120,160),(208,168,76),(110,142,84),(146,82,56),(150,98,140),(104,148,140))
g=random.Random(17)
def puff(x,y,r,a=120,n=6): STEAM.extend((x+g.uniform(-r,r)*.7,y+g.uniform(-r,r)*.6,r*g.uniform(.3,.62),a) for _ in range(n))
def auto(i,x,y,c=None,t=0,load=None):                                     # one of them: a barrel with a lamp, two arms and something on its back
    i.shade(ring(x,y,.7,8),.7); [i.line([(x,y),(x+math.cos(t+s)*.95,y+math.sin(t+s)*.95)],dk,3) for s in(-.7,.7)]; i.dot(x,y,.68,c or g.choice((cop,iron,(150,140,126))),dk,2); i.dot(x+math.cos(t)*.25,y+math.sin(t)*.25,.24,(255,214,110)); load and i.poly(rect(x-math.cos(t)*.8,y-math.sin(t)*.8,1.5,.9,t+.4),load,dk,1)
def crane(i,x,y,t,L,c=(176,138,72),hook=True):
    e=(x+math.cos(t)*L,y+math.sin(t)*L); i.shade([(x-1,y-1),(x+1,y+1),(e[0]+.8,e[1]+.8),(e[0]-.8,e[1]-.8)],6); n=(-math.sin(t),math.cos(t)); b=(x-math.cos(t)*L*.22,y-math.sin(t)*L*.22)
    for s in(-1,1): i.line([(b[0]+n[0]*1.1*s,b[1]+n[1]*1.1*s),(e[0]+n[0]*.5*s,e[1]+n[1]*.5*s)],dk,8); i.line([(b[0]+n[0]*1.1*s,b[1]+n[1]*1.1*s),(e[0]+n[0]*.5*s,e[1]+n[1]*.5*s)],c,5)
    k=int(L/1.8); pt=lambda f,s:(x+math.cos(t)*L*f+n[0]*(1.1-.6*f)*s,y+math.sin(t)*L*f+n[1]*(1.1-.6*f)*s); [i.line([pt(q/k,1-2*(q%2)),pt((q+1)/k,2*(q%2)-1)],mix(c,(60,40,30),.25),3) for q in range(k)]
    i.poly(rect(b[0],b[1],3.4,3.2,t),(104,96,92),dk,3); i.dot(x,y,2.1,iron,dk,4); i.dot(x,y,.8,brass,dk,2); hook and i.dot(*e,.8,(90,82,80),dk,3)
def heap(i,x,y,a,b,k):
    for _ in range(int(a*b*.62)):
        r=math.sqrt(g.random())*.9; q=g.uniform(0,6.28); u,v=x+math.cos(q)*a*r,y+math.sin(q)*b*r; t=g.uniform(0,3.1)
        if k=='doors': c=g.choice(((150,104,66),(118,80,56),(96,130,126),(170,84,64))); i.shade(rect(u,v,1.5,2.6,t),.5); i.poly(rect(u,v,1.5,2.6,t),c,dk,2); i.dot(u+math.cos(t)*.45,v+math.sin(t)*.45,.16,brass)
        elif k=='wheels': z=g.uniform(.7,1.7); i.shade(ring(u,v,z,10),.5); i.dot(u,v,z,g.choice((iron,rust,(104,92,84))),dk,3); i.dot(u,v,z*.55,(74,66,64),dk,1); [i.line([(u,v),(u+math.cos(o)*z*.9,v+math.sin(o)*z*.9)],(150,138,128),2) for o in(t,t+1.57,t+3.14,t+4.71)]
        elif k=='chairs': c=g.choice(((160,112,70),(128,88,58),(184,140,90))); i.poly(rect(u,v,1.1,1.1,t),c,dk,2); i.line([(u+math.cos(t)*.6-math.sin(t)*.55,v+math.sin(t)*.6+math.cos(t)*.55),(u+math.cos(t)*.6+math.sin(t)*.55,v+math.sin(t)*.6-math.cos(t)*.55)],mix(c,(40,24,16),.3),5)
        elif k=='pots': z=g.uniform(.5,1.1); c=g.choice((cop,(130,126,124),(96,92,96))); i.shade(ring(u,v,z,10),.4); i.dot(u,v,z,c,dk,2); i.dot(u,v,z*.66,mix(c,(30,24,24),.55)); i.line([(u+math.cos(t)*z,v+math.sin(t)*z),(u+math.cos(t)*(z+.9),v+math.sin(t)*(z+.9))],dk,3)
        else: z=g.uniform(1.2,2.6); i.shade(rect(u,v,z,z*.7,t),.5); i.poly(rect(u,v,z,z*.7,t),g.choice((rust,iron,(132,126,122),(104,148,140))),dk,2)
def city(i):                                                               # the second one. Nothing in it is where it should be
    cx,cy=148,122; X,Y,A,B=(124.6,92,46.8,62) if not UP else (121,87,54,70); f=1 if not UP else 1.14; P=lambda x,y:(cx+(x-cx)*f,cy+(y-cy)*f)
    def box(x,y,a,b,t,c,o=dk,l=3): x,y=P(x,y); i.poly(rect(x,y,a*f,b*f,t),c,o,l)
    i.shade([(X,Y),(X+A,Y),(X+A,Y+B),(X,Y+B)],9 if UP else 4)
    for x in(119.4,176.6):                                                 # four tracks and two lots of barrels, where there should be six
        for n,y in enumerate((105,128,151)):
            if (x<148,n) in((True,1),(False,2)): [i.dot(*P(x,y+k*3.4),1.9*f,(130,86,58),dk,3) for k in(-2,-1,0,1,2)]; continue
            box(x,y,6,14.6,0,(66,60,62),dk,4); [i.line([P(x-3,y-7+k*1.5),P(x+3,y-7+k*1.5)],(100,92,92),2) for k in range(10)]
    hull=rough([(X,Y+2),(X+A*.4,Y-1),(X+A,Y+1),(X+A+.8,Y+B*.5),(X+A-1,Y+B),(X+A*.5,Y+B+1.6),(X+1,Y+B-1)],5,.5,5); i.poly(hull,(112,102,96),dk,6)
    for _ in range(150): a,b=g.uniform(126,170),g.uniform(93,152); box(a,b,g.uniform(2,6),g.uniform(1.6,4),g.choice((0,0,.1,-.12,1.5)),mix(g.choice((iron,rust,(140,132,124),(96,88,86),cop)),(90,82,80),.3),(70,62,62),1)
    for x,y in((127,95),(130,118),(168,104),(166,146)): i.poly(rough([P(x-2.6,y-1.6),P(x+2.4,y-1.8),P(x+2.8,y+1.6),P(x-2.2,y+1.8)],int(x+y),.3,2),(28,24,28),dk,2); [i.line([P(x-3+k*2,y-2.4),P(x-3+k*2,y+2.4)],(138,120,104),3) for k in range(4)]   # where the ribs still show
    n=0
    for r in range(8):
        for c in range(6):
            x,y=129+c*7.2+g.uniform(-.8,.8),98+r*6.9+g.uniform(-.7,.7)
            if g.random()<.2 or abs(x-148)<4.4 and 112<y<136 or y>146 and 138<x<158: continue
            n+=1; t=g.choice((0,0,.14,-.16,.3,-.28)); a,b=g.uniform(4.6,6.2),g.uniform(4,5); col=g.choice(PATCH); i.shade(rect(*P(x,y),a*f,b*f,t),1.6); box(x,y,a,b,t,col)
            if n%4==0: box(x,y,a*.72,b*.64,t,(206,186,150),dk,2); box(x-a*.16,y,1,1.4,t,(120,80,54),dk,1); box(x+a*.2,y,1,.9,t,(150,196,206),dk,1)      # a house lying on its back, its door to the sky
            else: u,v=P(x-math.cos(t)*a*.44,y-math.sin(t)*a*.44),P(x+math.cos(t)*a*.44,y+math.sin(t)*a*.44); i.line([u,v],mix(col,(30,20,20),.35),3); n%3==0 and box(x+a*.2,y-b*.22,1.1,1.6,t+.5,(150,104,66),dk,1)
    x,y=P(148,124)                                                         # the boiler in its chest, patched, with the heart behind a grille
    i.shade(ring(x,y,6*f,20),3); i.dot(x,y,6.2*f,cop,dk,6); i.dot(x-.7,y-.7,4.9*f,(206,146,94)); i.dot(x,y,3.3*f,(255,186,84) if UP else (76,58,52),dk,5); [i.line([(x-3.1*f,y+k*1.3*f),(x+3.1*f,y+k*1.3*f)],dk,5) for k in(-1.6,-.5,.6,1.7)]; UP and GLOW.append((x,y,15))
    if UP: [i.poly(rect(x+math.cos(o)*9.6,y+math.sin(o)*9.6,5.6,2.6,o+1.57),(132,126,122),dk,4) for o in(.5,1.5,2.6,3.7,4.7,5.8)]
    CH=((133,104),(163,110),(136,141),(161,137))
    for x,y in CH: x,y=P(x,y); i.shade(ring(x,y,2.3*f,12),4); i.dot(x,y,2.3*f,(128,84,60),dk,5); i.dot(x,y,1.4*f,(30,26,30),dk,2); UP and [puff(x+k*1.9,y-k*2.5,2.6+k*1.1,160) for k in range(4)]
    UP or [puff(*P(133+k,104-k*1.6),1.6+k*.5,90,3) for k in range(3)]
    # the belfry: fallen along the prow, or up, looking at you
    if not UP:
        q=rect(148,157,26,7,.1); i.shade(q,3); i.poly(q,(176,160,136),dk,5); [i.line([(136+k*3,152.6+k*.3),(135.4+k*3,159.6+k*.3)],(140,124,104),2) for k in range(7)]; i.poly([(160.8,153.8),(171,159.4),(160.2,162.6)],(86,120,160),dk,4); i.poly(rect(155.6,157.8,5,5,.1),(40,34,38),dk,3); i.dot(155.6,157.8,2,brass,dk,3); i.dot(155.6,157.8,.7,(120,86,44))
        [i.poly(rect(139+k*6,162.6+k*.5,2,1.2,g.uniform(0,3)),(160,148,126),dk,1) for k in range(4)]
    else:
        i.shade([(140,166),(156,166),(160,188),(138,188)],12); i.poly([(142,158),(154,158),(156.4,176),(139.6,176)],(150,134,112),dk,6); [i.line([(141.8-k*.4,161+k*3.4),(154.2+k*.4,161+k*3.4)],(118,102,86),3) for k in range(5)]
        i.poly(rect(148,180,18,15,0),(186,168,140),dk,7); i.poly([(139,172.5),(157,172.5),(148,182)],(104,142,182),dk,4); i.poly([(139,187.5),(157,187.5),(148,182)],(64,92,128),dk,4); i.poly([(139,172.5),(139,187.5),(148,182)],(86,120,160),dk,4); i.poly([(157,172.5),(157,187.5),(148,182)],(74,106,144),dk,4)
        for x in(143.2,152.8): i.dot(x,188.6,1.9,(40,32,36),dk,4); i.dot(x,188.8,1.1,(255,206,104)); GLOW.append((x,188.8,7))
        i.poly([(144.6,190.4),(151.4,190.4),(153,196),(143,196)],brass,dk,5); i.line([(143,196),(153,196)],(150,112,50),6); i.dot(148,197,1,(104,76,44),dk,3)
def things(LV):
    i=R_.Ink(); at=lambda x,y:LV[min(h-1,max(0,int(y*S))),min(w-1,max(0,int(x*S)))]; lines=[]; spots=[]
    for p,wd in WAYS: l=sm(p,80); [i.dot(x,y,wd/2+.22,(112,98,82)) for x,y in l[::2]]; [i.dot(x+g.uniform(-.1,.1),y+g.uniform(-.1,.1),wd/2,(176,154,118)) for x,y in l[::2]]; lines.append((l,wd))
    for p in TRAILS:                                                       # their feet, all to the same place
        l=sm(p,60); [(i.poly(rect(x-math.sin(t)*s,y+math.cos(t)*s,.75,.46,t),(92,78,68))) for n,((x,y),t) in enumerate(every(l,1.5)) for s in((.75,) if n%2 else (-.75,)) if at(x,y) in(4,5,8)]; lines.append((l,1.6))
    # the old channel that brought the gulf's water: dry
    c_=sm([(84,-4),(80,20),(74,44),(70,66),(72,88)],30); i.shade(c_+[(a+5,b) for a,b in c_[::-1]],1.6); i.line(c_,dk,5*S); i.line(c_,(160,152,138),4.2*S); i.line(c_,(112,98,84),2.4*S); [i.line([(a-2.1,b),(a+2.1,b+.2)],(130,120,108),2) for (a,b),_ in every(c_,5)]; lines.append((c_,5))
    i.poly(rough(rect(71,41,7,3.4,.2),3,.5,2),(134,122,104),dk,2)                                                                                  # where it has fallen in, and can be crossed
    # the west: boilers and pipes, the gnomes' half
    B=((74,98,6),(70,116,7),(76,134,6.4)); pipe=lambda p,z=1.5:(i.shade(p+[(a,b+z) for a,b in p[::-1]],1.4),i.line(p,dk,(z+.5)*S),i.line(p,cop,z*S),i.line([(a-.2,b-.3) for a,b in p],(222,166,116),z*.3*S),[i.poly(rect(a,b,.9,z+1,t),(140,92,60),dk,2) for (a,b),t in every(p,8)])
    pipe(sm([(54,164),(58,146),(62,130),(68,118)],16)); pipe(sm([(44,180),(48,152),(56,116),(68,100)],20),1.2)
    for p in([(78,98),(92,96),(104,99),(119,104)],[(76,116),(94,118),(108,124),(119,128)],[(80,134),(96,138),(106,146),(119,150)]): pipe(sm(p,16),1.9)
    for x,y,r in B: i.shade(ring(x,y,r,24),5); i.dot(x,y,r,cop,dk,6); i.dot(x-r*.12,y-r*.12,r*.78,(204,142,90)); i.dot(x,y,r*.3,(132,92,66),dk,4); [i.dot(x+math.cos(a)*r*.88,y+math.sin(a)*r*.88,.3,(110,74,50)) for a in[k*.45 for k in range(14)]]; i.dot(x+r*.5,y-r*.5,1,(104,148,140),dk,3); puff(x+r*.5,y-r*.5-1.5,2.4,110); spots.append((x,y,r+1.6))
    i.house(90,110,7,9,0,(74,128,122)); i.house(91,127,6.4,7,.05,(184,120,70)); spots+=[(90,110,6),(91,127,6)]
    for x,y,r in VENTS: puff(x,y-1,r*.9,130,8)
    # the east: furnaces, rollers, hammers, the dwarves' and orcs' half
    for k in range(4): x,y=246,98+k*0+0; x=222+k*11; y=136; i.shade(rect(x,y,8,9),4); i.poly(rect(x,y,8,9),(112,90,82),dk,5); i.poly(rect(x,y-.6,5.6,5.6),(86,70,66),dk,3); lit=k!=2; i.dot(x,y-.6,1.9,(255,160,64) if lit else (48,42,44),dk,3); i.poly(rect(x,y+5,3,1.6),(255,176,80) if lit else (48,42,44),dk,2); lit and (GLOW.append((x,y+4,7)),puff(x,y-5,2.2,80)); spots.append((x,y,7))
    i.house(222,158,26,11,0,(104,92,88)); [i.poly(rect(212+k*5,158,2.4,2),(64,58,62),dk,2) for k in range(5)]; spots+=[(212,158,8),(222,158,8),(232,158,8)]
    for k in range(5): x,y=208+k*6.4,172.6; i.shade(rect(x,y,3.6,4.4),2); i.poly(rect(x,y,3.6,4.4),(138,130,124),dk,4); i.poly(rect(x,y+(.9 if k%2 else -.6),2.4,2),(88,82,84),dk,3); spots.append((x,y,3.4))
    for k in range(6): x,y=205+(k%3)*5,128+(k//3)*5.4; [i.poly(rect(x+o*.3,y-o*.35,4,3,.03*o),mix((150,144,142),rust,o*.16),dk,2) for o in range(4)]; spots.append((x,y,3))
    # where those who built it lived: no line down the middle
    for n in range(20):
        x,y=117+(n%10)*7.1-(0 if n%10<5 else -4),37+(n//10)*14.6+math.sin(n*2.1)*1.7
        if abs(x-149)<4.6: continue
        r=n in(3,7,12,18); i.house(x,y,5.4+n%3*.4,5,math.sin(n*3.7)*.13,((128,66,50),(74,128,122),(146,82,56),(104,148,140),(184,120,70))[n*3%5]); r and i.poly(rough(ring(x-.6,y,1.5,7),n,.4,2),(40,34,38),dk,2); spots.append((x,y,5))
    i.poly(rect(149,44.6,30,2.2),(150,106,68),dk,3); [(i.dot(136+k*2.2,42.8,.45,(128,88,58),dk,1),i.dot(136+k*2.2,46.4,.45,(128,88,58),dk,1),i.dot(136+k*2.2,44.6+(k%2-.5)*.5,.34,(222,214,196),dk,1)) for k in range(13)]; spots.append((149,44.6,16))
    # the foreman's balcony, and the whistle nobody blew
    i.shade(rect(148,75.6,16,5),3); i.poly(rect(148,75.6,16,5),(160,118,78),dk,4); [i.line([(140+k*1.6,73.2),(140+k*1.6,78)],(122,86,58),2) for k in range(11)]; i.line([(140,78),(156,78)],(86,62,46),5)
    # the control tower: a deck on four legs, glass all round, and the whistle nobody blew on its roof
    x,y=116,262; i.shade([(x-4,y-4),(x+4,y-4),(x+22,y+15),(x+16,y+21),(x-4,y+4)],9); [(i.line([(x+a*5.4,y+b*5.4),(x+a*2.6,y+b*2.6)],dk,10),i.line([(x+a*5.4,y+b*5.4),(x+a*2.6,y+b*2.6)],rust,6),i.dot(x+a*5.4,y+b*5.4,1,iron,dk,3)) for a in(-1,1) for b in(-1,1)]
    i.poly(ring(x,y,5,8),(104,96,92),dk,6); [i.line([(x,y),(x+math.cos(o)*5,y+math.sin(o)*5)],(150,196,206),4) for o in[k*.785 for k in range(8)]]; i.poly(ring(x,y,3.9,8),(104,148,140),dk,5); [i.line([(x,y),(x+math.cos(o)*3.8,y+math.sin(o)*3.8)],(78,116,110),2) for o in[k*.785 for k in range(8)]]; i.dot(x,y,1.5,brass,dk,4); i.dot(x,y,.6,(54,46,44)); [i.line([(x-9.5,y-1+k*.8),(x-5,y-1+k*.8)],(160,118,78),3) for k in range(3)]; spots.append((x,y,9))
    i.poly(rect(133,71.5,6,2.2,0),(122,92,66),dk,3); [i.poly(rect(130.8+k*1.1,71.4,.8,1.2),(232,222,196),(120,110,96),1) for k in range(5)]; spots.append((133,71.5,4))
    # the house of the plans; those who wait their turn to be mended; the lift; the travellers' field
    i.house(199,194,9,7,.1,(86,120,160)); i.dot(204.6,190,1,(210,200,176),dk,2); spots.append((199,194,8))
    for k in range(14): auto(i,82+(k%7)*2.5,204+(k//7)*3+(k%7)*-.5,(150,120,98) if k<11 else (120,112,106),1.57)
    i.poly(rect(89,200.4,20,1.6,-.19),(132,100,70),dk,2); spots+=[(82,206,7),(92,203,8)]
    i.shade(rect(112,152.5,5,6),3); i.poly(rect(112,152.5,5,6),(122,92,66),dk,4); [i.line([(110,150.4+k*1.4),(114,150.4+k*1.4)],(92,66,48),2) for k in range(4)]; i.dot(112,148.6,1,iron,dk,3)
    i.poly(rough(rect(98,26,40,9,.04),5,.7,4),(176,158,122,210)); i.dot(98,26,1,(70,64,62),dk,2); [i.line([(82+k*8,23),(86+k*8,28)],(146,126,96),2) for k in range(5)]; spots+=[(x,26,7) for x in range(80,118,7)]
    for x,y,a,b,k in HEAPS: heap(i,x,y,a,b,k); spots.append((x,y,a+2))
    city(i)
    # the yard's cranes, and the two that are its arms
    crane(i,186,86,2.5,19,hook=not UP); crane(i,110,142,-.5,17) if not UP else None; crane(i,187,142,3.5,16)
    if not UP:
        crane(i,120,118,-.35,24,(168,92,66)); crane(i,177,116,2.7,26,(104,148,140))
        for (x,y),c in(((141.5,111),(150,104,66)),((154,126.5),rust)): i.line([(x,y),(x,y+3)],dk,2); i.poly(rect(x,y+4.4,3.2,2.2,.3),c,dk,2)
    else:
        for (a,b),(c,d),(e,f),col in(((121,112),(97,150),(124,203),(168,92,66)),((177,108),(207,144),(177,207),(104,148,140))):
            for p_,q_ in(((a,b),(c,d)),((c,d),(e,f))): t=math.atan2(q_[1]-p_[1],q_[0]-p_[0]); crane(i,*p_,t,math.dist(p_,q_),col,False)
            i.dot(c,d,3.4,iron,dk,6); i.dot(c,d,1.5,brass,dk,3); i.dot(a,b,3.6,iron,dk,6); i.poly(rough(ring(e,f,5.6,12),int(e),.9,2),(60,50,48,190)); [i.poly([(e+math.cos(o)*1.2,f+math.sin(o)*1.2),(e+math.cos(o+.25)*4.4,f+math.sin(o+.25)*4.4),(e+math.cos(o-.1)*6.6,f+math.sin(o-.1)*6.6),(e+math.cos(o-.35)*4,f+math.sin(o-.35)*4)],(150,142,136),dk,4) for o in(.6,1.9,3.3,4.9)]; i.dot(e,f,2.4,iron,dk,5); puff(e,f,5,70,5)
        for p in(((128,92),(118,84),(112,74)),((168,92),(182,80),(196,76))): [i.dot(x,y,.42,(84,78,80),dk,2) for (x,y),_ in every(sm(p,12),.8)]                     # chains it has pulled out
        for _ in range(26): a=g.uniform(0,6.28); r=g.uniform(34,52); x,y=148+math.cos(a)*r,126+math.sin(a)*r*1.1; (136<x<160 and 120<y<200) or i.poly(rect(x,y,g.uniform(.6,2),g.uniform(.5,1.2),a),g.choice((rust,iron,(150,104,66))),dk,1)
    L=((150,104,66),rust,iron,(104,148,140),None)
    if not UP:
        for p in TRAILS[:3]+TRAILS[4:]: [auto(i,x,y,None,t,g.choice(L[:4])) for n,((x,y),t) in enumerate(every(sm(p,60),16)) if at(x,y) in(4,5,8)]
        for _ in range(16): a,b=g.choice(((g.uniform(116,120),g.uniform(86,96)),(g.uniform(177,186),g.uniform(92,160)),(g.uniform(128,168),g.uniform(66,70)),(g.uniform(208,250),g.uniform(144,149)))); auto(i,a,b,None,g.uniform(0,6),g.choice(L))
    else:
        for n in range(22): a=n*.285+.1; x,y=148+math.cos(a)*(44+g.uniform(0,5)),126+math.sin(a)*(60+g.uniform(0,4)); at(x,y) in(4,5,8) and auto(i,x,y,None,a+3.14,g.choice(L) if n%2 else None)
        i.dot(148,218,.62,(70,60,120),dk,2); i.dot(147.9,217.9,.28,(226,186,148)); i.dot(149,217.5,.3,(140,210,255)); GLOW.append((149,217.5,3))
    UP and spots.extend([(148,162,9),(148,172,10),(148,182,13),(148,193,7),(124,203,7),(177,207,7)])
    def free(x,y,z): return all(0<=x+a<W and 0<=y+b<H and at(x+a,y+b) in(4,5) for a,b in((z,0),(-z,0),(0,z+.8),(0,-z-1.2))) and all(math.dist((x,y),q[:2])>q[2]+z for q in spots) and all(min(math.dist((x,y),p) for p in l[::3])>wd/2+z+.5 for l,wd in lines)
    def grow(n,f,r0,r1,box,test=None):
        k=0
        for _ in range(n*30):
            if k>=n: return
            x,y,z=g.uniform(box[0],box[2]),g.uniform(box[1],box[3]),g.uniform(r0,r1)
            if (test is None or test(x,y)) and free(x,y,z): f(x,y,z); spots.append((x,y,z*.6)); k+=1
    def leafy(x,y,z,cs=((124,136,80),(136,138,84),(112,126,76))): c=g.choice(cs); i.shade(ring(x,y,z*.8,9),z*1.5); i.poly(rough(ring(x,y,z,9),g.randrange(999),z*.16,2),mix(c,(30,46,24),.35)); i.poly(rough([(x+(u-x)*.78-z*.1,y+(v-y)*.78-z*.12) for u,v in ring(x,y,z,9)],g.randrange(999),z*.14,2),c)
    out=lambda x,y:math.hypot(x-148,y-124)>104; R1=lambda x,y,z:i.stone(x,y,z,g,(150,142,130)); J=lambda x,y,z:(i.shade(rect(x,y,z*2,z*1.2,z*9),.6),i.poly(rect(x,y,z*2,z*1.2,z*9),g.choice((rust,iron,(132,126,122),(104,148,140),(150,104,66))),dk,2))
    grow(60,leafy,1,2.2,(26,0,W,H),out); grow(110,J,.3,1,(40,0,W,H)); grow(18,R1,1.2,2.4,(20,0,W,H),out); grow(110,R1,.35,.9,(20,0,W,H)); k=0
    for _ in range(5000):
        x,y=g.uniform(0,W),g.uniform(0,H); v=at(x,y)
        if k>520: break
        if UP and 134<x<176 and 155<y<206 or v not in(4,5) or not out(x,y) and v==4 or any(min(math.dist((x,y),p) for p in l[::6])<wd/2+.6 for l,wd in lines): continue
        k+=1; c=g.choice(((186,176,110),(164,160,92),(150,148,88))); [i.line([(x+o*.25,y),(x+o*.3+.1,y-.9)],c,1.6) for o in(-1,0,1)]
    return i
def draw():
    m,LV=paint(); m=Image.fromarray(np.clip(m,0,255).astype('uint8')); i=things(LV); m.paste((22,20,26),(0,0),i.s.resize((w,h),Image.LANCZOS).filter(ImageFilter.GaussianBlur(1.6)).point(lambda v:v*115//255)); t=i.i.resize((w,h),Image.LANCZOS); m.paste(t,(0,0),t)
    def cloud(L,c,b,top): st=Image.new('L',(w//4,h//4)); ds=ImageDraw.Draw(st); [ds.ellipse([(x-r)*2,(y-r)*2,(x+r)*2,(y+r)*2],fill=min(255,int(a))) for x,y,r,a in L]; m.paste(c,(0,0),st.filter(ImageFilter.GaussianBlur(b)).resize((w,h),Image.BICUBIC).point(lambda v:min(top,v)))
    cloud([(x,y,r*.6,120) for x,y,r in GLOW],(255,170,70),7,120); cloud(STEAM,(242,244,244),2.8,190)
    return m
SITES=((148,140,'La segunda ciudad','A medias y torcida. Es la mazmorra'),(182,166,'El foso','Con la forma exacta de la primera'),(158,206,'La rampa','Por aquí salió andando la primera'),(126,252,'La torre de control','Aquí, la vista de frente, a los dos lados'),(138,80,'El balcón del capataz','Da encima del foso'),(126,58,'El barrio de los dos','Enanos y gnomos, puerta con puerta'),(168,39,'La mesa larga','La ponen cada día. Nadie viene'),(61,104,'Las calderas','La mitad del vapor'),(66,158,'El suelo que humea','Por esto eligieron este sitio'),(88,80,'El canal seco','Traía el agua del golfo'),(238,126,'Los hornos','La mitad del acero. Uno, apagado'),(222,182,'Los martillos','Cinco, y marcan el paso'),(252,36,'El montón de las puertas','Lo ordenan todo por clases'),(278,66,'El de las ruedas','También hay uno de sillas'),(210,200,'La casa de los planos','Con una maqueta encima de la mesa'),(76,214,'Los que esperan turno','Rotos, sentados en fila'),(106,160,'El montacargas','El atajo, desde el fondo del foso'),(98,16,'El campo de los viajeros','Junto al camino del norte'),(276,262,'Los surcos','La de verdad pasa por esta esquina'))
DOTS=((204,26),(210,60),(262,112),(284,176),(250,190),(238,226),(196,228),(120,214),(136,286),(104,284),(56,238),(44,126),(52,66),(56,30),(280,30),(106,112))
if __name__=='__main__':
    m=draw(); len(sys.argv)>3 and m.save(sys.argv[3],quality=92)
    if sys.argv[2]!='-': R_.sheet(m.copy(),'La Cuna',[q[:2] for q in SITES],((150,5,'A los surcos del mar','mm'),(293,118,'A la curva','rm'),(70,291,'A la ciudad del fuego','mm')),[q[2:] for q in SITES],DOTS,0,880,112).save(sys.argv[2],quality=86)
