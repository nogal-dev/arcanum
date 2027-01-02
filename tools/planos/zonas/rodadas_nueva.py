"""Las rodadas drawn again, wider and longer: python tools/planos/zonas/rodadas_nueva.py <sheet.jpg>   (CLEAN=1: no numbers, labels or frame)
272 x 339 squares. All that the old plan had (rodadas.py, which still draws how it ends) is fifty squares further east and no further down; the new ground is to the west, up to
the quarry and Las peñas, and to the south, down to the last wood."""
import sys,os; sys.path[:0]=[os.path.dirname(os.path.abspath(__file__)),os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')]
from trazos import *
from trazos import rough,rect
import numpy as np, risco as R_, fort
W,H=272,339; w,h=W*S,H*S; CLEAN=os.environ.get('CLEAN'); V=lambda *v:np.array(v,'float32'); R_.w,R_.h=w,h
Yp,Xp=np.mgrid[0:h,0:w].astype('float32')/S; soft=lambda v:np.clip(v,0,1)
def nz(a,seed,b=None):
    b=b or a; r=np.random.default_rng(seed); i=Image.fromarray(r.random((int(H/b)+4,int(W/a)+4)).astype('float32')); return np.asarray(i.resize((int((int(W/a)+4)*a*S),int((int(H/b)+4)*b*S)),Image.BICUBIC))[:h,:w]
fine=nz(.35,1)-.5; mid=nz(2.4,2)-.5; big=nz(11,3)-.5; wide=nz(30,4)-.5
FLOOR=[(-9,6),(30,4),(46,9),(62,8),(70,14),(70,7),(80,7),(80,20),(85,20),(85,13),(95,13),(95,29),(100,29),(100,22),(108,22),(108,62),(160,62),(160,58),(168,55),(174,48),(176,40),(224,40),(226,54),(236,72),(242,98),(238,126),(244,150),(248,172),(248,242),(246,254),(226,263),(190,264),(160,258),(138,249),(123,253),(113,265),(104,284),(94,306),(86,324),(84,350),(-9,350),(-9,289),(10,284),(30,275),(50,262),(63,244),(69,224),(66,204),(56,190),(40,180),(20,174),(-9,171)]
BITES=(69,98,0,30)                                                         # where the city took its stone: cut square
HILLS=[[(-9,-9),(14,-9),(18,4),(13,13),(3,17.4),(-9,17)],[(-9,34),(5,35.4),(13,43),(13.6,54),(6,63),(-9,65)],[(-9,105),(7,107),(15,116),(13,127),(3,132.6),(-9,133)],[(-9,141),(5,142.4),(9.6,150),(4,157.6),(-9,158)]]
ROUTE=[(284,215),(262,215),(230,215),(198,209),(167,192),(146,160),(136,126),(134,96),(134,58),(136,36),(148,4),(160,-16)]
YARD=[(156,70),(174,72),(184,84),(186,106),(182,130),(168,146),(154,152)]; ONE=[(252,204),(220,180),(180,166),(152,160)]
WAYS=[([(-3,85.5),(14,84),(32,88),(56,92),(78,94),(95,99)],2),([(88,96),(95,116),(97,146),(100,176),(100,200),(96,224),(84,250),(66,276),(46,302),(33,322),(29,345)],1.8),([(100,198),(122,222),(154,240),(190,250),(226,250),(236,246)],1.5),([(97,152),(134,152),(168,140),(196,120)],1.1),([(199,116),(210,106)],1.1),([(40,89.4),(42,82),(42,76)],2),([(60,68),(78,75),(92,87),(99,98)],2.4)]
DOCK=(104,104); PILE=(42,61)
def mask(p): i=Image.new('L',(w,h)); ImageDraw.Draw(i).polygon(P(p),fill=255); return np.asarray(i)>127
def along(p,cell=4):                                                       # how far from a line, to which side, and how far along it
    sh=(h//cell+2,w//cell+2); d=np.full(sh,1e9,'float32'); sd=np.zeros(sh,'float32'); al=np.zeros(sh,'float32'); y,x=np.mgrid[0:sh[0],0:sh[1]]/(S/cell); n=0
    for a,b in zip(p,p[1:]):
        dx,dy=b[0]-a[0],b[1]-a[1]; L=math.hypot(dx,dy)+1e-6; t=np.clip(((x-a[0])*dx+(y-a[1])*dy)/L**2,0,1); q=np.hypot(x-a[0]-t*dx,y-a[1]-t*dy); k=q<d; d=np.where(k,q,d); sd=np.where(k,np.sign((x-a[0])*dy-(y-a[1])*dx)*q,sd); al=np.where(k,n+t*L,al); n+=L
    up=lambda a:np.asarray(Image.fromarray(a.astype('float32')).resize((sh[1]*cell,sh[0]*cell),Image.BICUBIC))[:h,:w]
    return up(d),up(sd),up(al)
def below(k):
    o=np.full((h,w),99.,'float32'); d=np.full(w,99.,'float32')
    for y in range(h): d=np.where(k[y],0,d+1/S); o[y]=d
    return o
def paint():
    m=np.zeros((h,w,3),'float32'); blend=lambda a,b,t:V(*a)*(1-t[...,None])+V(*b)*t[...,None]
    def lay(k,c,g=.15): k=np.asarray(k,'float32')[...,None]; c=c if isinstance(c,np.ndarray) and c.ndim==3 else V(*c)*(1+fine*g+mid*g*.5)[...,None]; m[:]=m*(1-k)+c*k
    LV=np.full((h,w),3.,'float32')
    # the quarry's grass; grey and thin where the city has been going by for sixty years; green towards the wood
    q=blend((152,130,82),(128,136,74),soft((nz(13,5)*.6+nz(5,6)*.4-.42)*4)); bare=blend((140,132,110),(150,132,92),soft((nz(11,7)-.45)*4)); t=soft((Xp-98+big*26)/46)[...,None]*.85; g=q*(1-t)+bare*t; w_=soft((Yp-214+big*34+np.clip(Xp-96,0,99)*.9)/52)[...,None]; g=g*(1-w_)+blend((104,144,78),(124,152,86),soft((nz(9,8)-.45)*4))*w_; lay(np.ones((h,w)),g*(1+fine*.2+mid*.12)[...,None])
    # the tracks, a tread at a time
    d,sd,al=along(sm(ROUTE,26)); d1,s1,a1=along(sm(ONE,12)); dy_,sy,ay=along(sm(YARD,16)); wob=mid*1.1
    def track(s,a,o,k,c0=(104,88,72),c1=(70,58,50)): r=np.abs(np.abs(s)-o); q=soft((3.1-r)*2.2)*k; lay(q,c0); lay(q*soft(np.sin(a*4.6+np.abs(r)*.0)*3)*(r<2.7),c1); lay(soft(1-np.abs(r-3.1)/.35)*k*.6,(150,132,106))
    k=soft((34-d1-wob*2)/8)*.35; lay(k,(132,128,92)); track(s1,a1,20,.3,(120,114,84),(104,98,74)); lay(soft((28.4-d+wob)/2.4)*.95,blend((134,118,96),(122,106,88),soft((nz(7,9)-.4)*3))); track(sd,al,23.4,1)
    track(sy,ay,5,.42,(128,124,90),(106,104,76))
    for l,x in ((.0,0),):
        pu=soft((nz(3.2,11)-.74)*12)*soft((3-np.abs(np.abs(sd)-23.4))*2)*(Yp>70); lay(pu,(74,104,116)); lay(soft((nz(1.4,12)-.8)*9)*pu,(150,176,184))
    # the quarry's low hills go on, one level up
    for n,p in enumerate(HILLS):
        k=mask(rough(p,n+1,.6)); b=below(k); wall=(b>0)&(b<2.4); lay((b>=2.4)&(b<5),m*(1-.4*soft(1-(b-2.4)/2.6))[...,None]); lay(wall,blend((158,150,134),(86,80,70),soft(b/2.4))*(1+fine*.3)[...,None]); lay(k,blend((122,130,72),(104,124,66),soft((nz(4,13)-.4)*3))*(1+fine*.2)[...,None])
        e=np.asarray(Image.fromarray((k*255).astype('uint8')).filter(ImageFilter.MinFilter(9)))>0; lay(k&~e,(204,196,178)); LV=np.where(k,4,np.where(wall,97,LV))
    # the mountains, nobody's. They stand over the ground on all sides but where the city cut them square
    fm=mask(FLOOR); cell=4; fs=Image.fromarray((fm*255).astype('uint8')).resize((w//cell,h//cell)); fa=np.asarray(fs)>127
    def far(k,n=130):                                                      # squares from the nearest of k, by a two-pass sweep
        d=np.where(k,0,9999.).astype('float32'); r2=2**.5
        for _ in range(2):
            for y in range(1,d.shape[0]): u=d[y-1]; c=np.minimum(d[y],np.minimum(u+1,np.minimum(np.r_[9999,u[:-1]],np.r_[u[1:],9999])+r2)); i=np.arange(len(c)); d[y]=np.minimum(np.minimum.accumulate(c-i)+i,(np.minimum.accumulate((c+i)[::-1])[::-1])-i)
            d=d[::-1,::-1]
        return d
    dd=np.asarray(Image.fromarray(far(fa)).resize((w//20,h//20),Image.BOX).resize((w,h),Image.BICUBIC))*cell/S; cut=(Xp>BITES[0]-1)&(Xp<109)&(Yp<62); dn=np.asarray(Image.fromarray(far(fa)).resize((w,h),Image.BILINEAR))*cell/S; dd=np.where(dn<4,dn+(dd-dn)*soft((dn-1)/3),dd); d0=dd+(mid*2.2+big*2+(nz(5,14)-.5)*3)*np.where(cut,.12,1)*soft(dd/1.5+.4); rocky=~fm&(d0>.1)
    rocky=np.asarray(Image.fromarray((rocky*255).astype('uint8')).resize((w//6,h//6)).filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.MinFilter(3)).resize((w,h),Image.BICUBIC).filter(ImageFilter.GaussianBlur(3))).astype('float32'); rocky=(rocky+mid*40*(~cut)+fine*30>128)|(cut&~fm)
    ridge=1-np.abs(nz(22,15)*2-1); M=3+np.clip(d0,0,5)*1.5+np.clip(d0-3,0,26)*(.22+.5*ridge)+(nz(9,16)-.5)*5*soft(d0/8)+(nz(3.4,17)-.5)*2.6*soft(d0/5)+(nz(1.1,18)-.5)*.9+(1-np.abs(nz(8,19)*2-1))*4*soft(d0/10); gy,gx=np.gradient(M*1.25,1/S); sh=np.clip(.44+(gx*.62+gy*.62+.5)/np.sqrt(gx*gx+gy*gy+1)*.6,.2,1.25); tone=blend((132,124,106),(110,106,106),soft((M-6)/9)); n_=soft((26-Yp)/26)[...,None]; tone=tone*(1-n_*.6)+V(118,112,98)*n_*.6; gr=soft((6.5-M)/3)*soft((Yp-210+big*20)/40)*soft((150-Xp)/30); tone=tone*(1-gr[...,None]*.5)+V(104,122,74)*gr[...,None]*.5; rk=tone*sh[...,None]+np.clip(.6-sh,0,1)[...,None]*V(4,8,20)
    f=Image.fromarray((rocky*255).astype('uint8')); bl=np.asarray(f.filter(ImageFilter.GaussianBlur(13))).astype('float32')/255; off=np.pad(bl,((11,0),(11,0)),'edge')[:h,:w]; m[:]=m*(1-.6*off*(1-rocky))[...,None]; a=np.asarray(f.filter(ImageFilter.GaussianBlur(1))).astype('float32')[...,None]/255; m[:]=m*(1-a)+rk*a; LV=np.where(rocky,99,LV)
    # the two tunnels under it, and the one that fell in
    for k in((Yp<61)&(Xp<190),(Xp>249)&(Yp>150)):
        t=(d<29)&k&rocky; lay(t,V(66,60,58)*np.ones((h,w,1))); t=(d<27)&k&rocky; lay(t,(blend((40,36,40),(26,24,30),soft(d/20)))); lay(t&(d<.55)&(np.sin(al*.62)>0),(196,44,40)); lay(t&(np.abs(d-23.4)<2.6)&(np.sin(al*4.6)>0),(54,48,50))
    b=((Xp-200)/24)**2+((Yp-40)/29)**2; lay((b<1.13)&(Yp<41),(84,78,74)); lay((b<1)&(Yp<41.5),(34,30,34)); return m,LV,d
def things(LV,d):
    i=R_.Ink(); g=random.Random(5); at=lambda x,y:LV[min(h-1,max(0,int(y*S))),min(w-1,max(0,int(x*S)))]; lines=[]
    for p,wd in WAYS:
        l=sm(p,90); [i.dot(x,y,wd/2+.22,(122,96,66)) for x,y in l[::2]]; [i.dot(x+g.uniform(-.1,.1),y+g.uniform(-.1,.1),wd/2,(166,134,92)) for x,y in l[::2]]; lines.append((l,wd))
    dk=(54,46,44); iron=(116,108,104); rust=(146,100,68)
    def cog(x,y,r,c=iron,n=12):
        i.shade(ring(x,y,r,14),r*.5); [i.poly(rect(x+math.cos(a)*r,y+math.sin(a)*r,r*.36,r*.3,a),c,dk,2) for a in(k*6.2832/n for k in range(n))]; i.dot(x,y,r,c,dk,4); i.dot(x,y,r*.72,mix(c,(40,34,34),.25),dk,2); [i.line([(x-math.cos(a)*r*.86,y-math.sin(a)*r*.86),(x+math.cos(a)*r*.86,y+math.sin(a)*r*.86)],mix(c,(255,240,220),.15),r*3.2) for a in(.3,1.35,2.4)]; i.dot(x,y,r*.3,mix(c,(30,26,26),.3),dk,2)
    def block(x,y,a,b,t=0,c=(190,182,164),moss=0):
        q=rect(x,y,a,b,t); i.shade(q,1.3); i.poly(q,mix(c,(60,54,48),.35),(74,68,60),2); i.poly(rect(x-.12,y-.16,a*.86,b*.78,t),c); moss and i.poly(rough(ring(x+g.uniform(-a*.2,a*.2),y,b*.28,7),g.randrange(999),.12,1),(118,138,76))
    # the doors: iron, as wide as the city
    i.shade(rect(134,61.4,56,4),2); i.poly(rect(134,61.4,56,4.6),(126,120,118),dk,4); [i.poly(rect(134+k*2.7,61.4,.7,4),(88,80,80)) for k in range(-10,11)]; i.shade(rect(249,215,4,56),2); i.poly(rect(249,215,4.6,56),(126,120,118),dk,4); [i.poly(rect(249,215+k*2.7,4,.7),(88,80,80)) for k in range(-10,11)]
    for _ in range(150): x,y=g.uniform(177,223),g.uniform(25,47); (abs(x-200)<24*math.sqrt(max(0,1-((min(y,40)-40)/29)**2))+2) and i.stone(x,y,g.uniform(.8,2.5),g,g.choice(((128,122,114),(146,140,130),(110,104,100))))
    # the loading platform and its crane
    x,y=DOCK; i.shade(rect(x,y,9,16,.05),2.4); i.poly(rect(x,y,9,16,.05),(148,142,126),dk,4); [block(x-3+a*2,y-6.6+b*2.2,1.9,2.1,.05,(186,178,160),g.random()<.25) for a in range(4) for b in range(7)]; i.poly(rect(x,y-5,2.8,2.8),(130,90,56),dk,3); i.line([(x,y-5),(x+10,y-8)],dk,8); i.line([(x,y-5),(x+10,y-8)],(150,104,64),5)
    # new: the stone they kept stacking for a buyer who stopped coming
    x0,y0=PILE; rows_=[(0,-12),(0,-6),(0,0),(0,6.4),(0,12)]; i.poly(rough(rect(x0,y0,50,34),8,.9,5),(160,144,112,120))
    for r_,(_,yy) in enumerate(rows_):
        for c_ in range(13):
            x,y=x0-22+c_*3.6+g.uniform(-.15,.15),y0+yy+g.uniform(-.15,.15)
            if (r_,c_) in((0,4),(3,2),(4,7)) or r_ in(2,3) and 5<=c_<=8: continue
            if c_>12-(4,4,2,1,0)[r_]: i.poly(rect(x,y,2.9,2.3),(176,162,130),(148,134,106),1); continue                                       # (as far as her arm reached: gone, and the grass under them still pale)
            block(x,y,3.1,g.choice((2.2,2.6,3)),g.uniform(-.04,.04),mix((196,188,170),(170,160,140),g.random()),g.random()<.5)
    x,y=x0+1.4,y0+3.2                                                      # the big stack, with a room in it
    for a,b in((-6,-3.6),(-2.4,-3.9),(1.2,-3.9),(4.8,-3.6),(-6,0),(4.8,0),(-6,3.5),(-2.4,3.8),(4.8,3.5)): block(x+a,y+b,3.4,3.3,g.uniform(-.03,.03),(202,194,176),a<0)
    i.poly(rect(x-.6,y,7,3.6),(62,54,48),dk,2); i.poly(rect(x-.9,y,1.7,1.3),(150,106,66),dk,2); i.dot(x-2.7,y,.8,(132,92,58),dk,2); i.dot(x+.9,y+.1,.5,(132,92,58),dk,2); [i.dot(x-.9+a,y+b,.14,c) for a,b,c in((-.4,-.3,(210,170,80)),(.1,.1,(220,220,226)),(.4,-.2,(210,170,80)),(-.2,.3,(220,220,226)))]; block(x+1.4,y+5.4,3.1,2.8,.5,(206,198,180)); [i.poly(rect(x+1.2+k*.1,y+3.4+k*.9,3.8,.42,.1),(138,98,62),dk,1) for k in range(3)]
    for a in range(6): i.poly(rect(69+a*4.8,73.6+a*3.1,.5,3,-.5),(132,94,60),dk,1)                                                                                 # (rollers, on the way to the platform)
    # new: where people waited to get on
    x,y=101,137; i.shade(rect(x,y,4,8),1.6); i.poly(rect(x-.9,y,2.2,8),(138,100,68),dk,3); i.poly(rect(x+1,y,2,8),(160,118,80),dk,3); [i.line([(x-2,y+k),(x+2,y+k)],(98,68,46),2) for k in(-2,0,2)]; i.poly(rect(x+.2,y-6.4,.8,3,0),(176,160,136),dk,2); i.line([(x+2.8,y+5.6),(x+2.8,y+7.6)],dk,5); i.dot(x+2.8,y+5.6,.7,(206,166,72),(92,66,26),2)
    # the yard where they took the engine round; its winches; the rubbish; the scrap man; the farm, all of it in the ground
    for x,y in((190,68),(190,142)): i.shade(rect(x,y,8,6),1.4); i.poly(rect(x,y,8,6),(112,90,70),dk,4); cog(x,y,2.5,(128,110,96),10)
    cog(222,90,6.6); cog(209,99,3.4,(138,116,98),10); cog(229,102,2.6,(104,98,98),9)
    for x,y,a,b,t in((215,85,6,2.4,.5),(231,94,7,1.6,1.2),(216,104,5,3,-.3),(206,91,4,2,1),(223,105,6,1.4,.2),(211,107,3,3,.3),(234,86,4,3,.7),(226,79,3,2,.2),(203,103,2.4,1.6,.8)): q=rect(x,y,a,b,t); i.shade(q,1); i.poly(q,g.choice((rust,iron,(160,118,78))),dk,3); [i.dot(x+math.cos(t)*o*a,y+math.sin(t)*o*a,.16,dk) for o in(-.38,.38)]
    i.dot(200,119,5.4,(160,144,104)); q=rect(197,116,5,3.6,-.35); i.shade(q,2); i.poly(q,(190,172,136),dk,3); i.line([(195,117),(199.2,115.3)],(150,130,96),4); i.poly(rect(203.4,117.6,3.2,2.2,.7),(140,98,62),dk,3); i.dot(200.4,121,.9,(70,62,58),dk,2); i.dot(200.4,121,.5,(240,150,60)); cog(205,122.4,1.1,iron,7)
    i.poly(rect(213,162,14,10,.66),(166,154,124),(104,92,76),6); i.poly(rect(210,159,5,6,.66),(142,130,104),(104,92,76),4); i.line([(214,157.6),(208.4,164.6)],(104,92,76),4); i.poly(rect(222,171,6,5,.66),(160,148,118),(104,92,76),5); i.dot(216,163,1,(70,68,70),(110,106,104),2); i.line([(216.8,163.6),(218.2,164.6)],(70,68,70),4); [i.poly(rect(204+k*1.7,172+k*1.3,.8,.8),(126,98,70),dk,1) for k in range(7)]
    i.house(238,181,5,4.4,-.1,(140,104,88)); i.house(238,248,5,4.4,.14,(112,130,142))
    # what grows
    spots=[(x,y,r) for x,y,r in((*DOCK,10),(101,137,7),(190,68,6),(190,142,6),(222,92,11),(210,100,7),(229,103,7),(200,119,8),(213,163,13),(222,171,6),(238,181,6),(238,248,6),(134,61,4),(200,44,20))]; dt=lambda x,y:d[min(h-1,int(y*S)),min(w-1,int(x*S))]
    def free(x,y,r,rut): v=at(x,y); return v<50 and all(0<=x+a<W and at(x+a,y+b)==v for a,b in((r,0),(-r,0),(0,r+.8),(0,-r-1.2)) if 0<=y+b<H) and dt(x,y)>rut+r and all(math.dist((x,y),q[:2])>q[2]+r for q in spots) and all(min(math.dist((x,y),p) for p in l[::3])>wd/2+r+.4 for l,wd in lines)
    pile=lambda x,y:abs(x-PILE[0])<26 and abs(y-PILE[1])<18
    def grow(n,f,r0,r1,box,clump=0,rut=27,inp=False):
        k=0
        for _ in range(n*30):
            if k>=n: return
            x,y,r=g.uniform(box[0],box[2]),g.uniform(box[1],box[3]),g.uniform(r0,r1)
            if clump and math.sin(x*.21+y*.16)+math.sin(x*.13-y*.23)<clump-1.4 or pile(x,y)!=inp: continue
            if free(x,y,r,rut): f(x,y,r); spots.append((x,y,r*.55)); k+=1
    def leafy(x,y,r,cs=((92,140,72),(104,150,74),(80,128,70))): c=g.choice(cs); i.shade(ring(x,y,r*.8,9),r*1.5); i.poly(rough(ring(x,y,r,9),g.randrange(999),r*.16,2),mix(c,(30,50,24),.35)); i.poly(rough(ring(x-r*.14,y-r*.14,r*.78,9),g.randrange(999),r*.16,2),c); i.poly(rough(ring(x-r*.32,y-r*.34,r*.36,7),g.randrange(999),r*.1,2),mix(c,(236,246,170),.4))
    pale=lambda x,y,r:leafy(x,y,r,((134,140,88),(122,132,84))); P_=lambda x,y,r:i.pine(x,y,r,g); R1=lambda x,y,r:i.stone(x,y,r,g)
    grow(190,leafy,1.2,2.4,(0,284,90,338),0); grow(40,P_,1.2,2.1,(0,280,96,338)); grow(90,leafy,1.2,2.3,(56,214,128,286)); grow(44,leafy,1.1,2.1,(0,0,110,180),.9); grow(40,leafy,1.1,2.1,(0,0,110,200),.3); grow(24,P_,1.1,1.9,(0,0,110,200),.8); grow(8,leafy,.9,1.7,(16,44,68,80),0,27,True); grow(16,leafy,1,1.8,(160,68,184,150)); grow(34,pale,.9,1.7,(150,50,246,262)); grow(10,leafy,1,1.8,(124,222,246,262)); grow(70,R1,.4,1.2,(0,0,248,300)); grow(12,R1,1.2,2,(0,0,248,280))
    grow(520,lambda x,y,r:[i.line([(x+k*.25,y),(x+k*.4,y-r)],g.choice(((150,164,88),(182,166,98),(126,146,80))),1.6) for k in(-1,0,1)],.5,1,(0,0,248,338)); return i
def draw():
    m,LV,d=paint(); m=Image.fromarray(np.clip(m,0,255).astype('uint8')); i=things(LV,d); m.paste((26,24,30),(0,0),i.s.resize((w,h),Image.LANCZOS).filter(ImageFilter.GaussianBlur(1.6)).point(lambda v:v*105//255)); t=i.i.resize((w,h),Image.LANCZOS); m.paste(t,(0,0),t); return m
SITES=((152,178,'Las rodadas','Los surcos de la ciudad. Nada queda en pie'),(166,110,'Donde se para','Uno de cada cuatro días. Mide 52 por 80'),(96,110,'El muelle de carga','Hoy vacío'),(90,36,'Los bocados','La piedra que arranca ella misma'),(112,57,'El túnel nuevo','De hace 20 años. Puerta de hierro'),(243,236,'El túnel viejo','De hace 60. Dos guardas que no se hablan'),(200,54,'El agujero ciego','Taladró aquí y se le vino encima'),(236,110,'La chatarra','Lo que la ciudad va soltando'),(190,106,'El apartadero viejo','Con sus tornos, y el chatarrero'),(226,155,'La granja aplastada','Lo que pisó la primera noche'),(72,290,'La vaguada','Ahora más larga, hasta el último bosque'),(43,40.6,'La piedra sin comprador','Nueva. A las filas de la derecha llega su brazo'),(50.6,57.6,'El hueco entre los bloques','Nuevo. Una mesa y una partida a medias'),(93,139,'El apeadero','Nuevo. Donde subía la gente'))
if __name__=='__main__':
    m=draw()
    if CLEAN: m.save(sys.argv[1],quality=92); sys.exit()
    q=fort.fort(S); q.putalpha(q.getchannel('A').point(lambda v:v*205//255)); m.paste(q,(int((134-27)*S),64*S),q)
    R_.sheet(m,'Las rodadas, dibujada de nuevo',[q[:2] for q in SITES],((2,79,'A la cantera','lm'),(2,232,'Las peñas','lm'),(38,334,'Al último bosque','lm'),(160,4,'A la carretera vieja','lm'),(270,206,'A Tierra','rm')),[q[2:] for q in SITES],((30,24),(28,150),(168,166),(226,128),(150,250),(206,72),(60,300),(212,244)),0,860,112).save(sys.argv[1],quality=86)
