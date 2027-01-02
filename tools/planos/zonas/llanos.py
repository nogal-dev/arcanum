"""Los llanos altos: python tools/planos/zonas/llanos.py <sheet.jpg>   (CLEAN=1: no numbers, labels or frame)
272 x 385 squares, from the ice city's side to the battlefield and the mills. A high cold plain, and the way round it that the giants' oxen have trodden: everything is where it is because of them."""
import sys,os; sys.path[:0]=[os.path.dirname(os.path.abspath(__file__)),os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')]
from trazos import *
from trazos import rough,rect
import numpy as np, risco as R_, rodadas_nueva as N
W,H=272,385; w,h=W*S,H*S; CLEAN=os.environ.get('CLEAN'); N.W,N.H,N.w,N.h=W,H,w,h; R_.w,R_.h=w,h; V,soft,nz,along,mask,below=N.V,N.soft,N.nz,N.along,N.mask,N.below
Yp,Xp=np.mgrid[0:h,0:w].astype('float32')/S
fine=nz(.35,1)-.5; mid=nz(2.4,2)-.5; big=nz(11,3)-.5; wide=nz(30,4)-.5
FLOOR=[(72,-9),(238,-9),(243,30),(236,70),(241,104),(238,126),(247,132),(238,139),(234,160),(240,190),(236,215),(244,240),(240,280),(247,320),(246,350),(252,394),(65,394),(67,370),(58,345),(63,322),(57,302),(48,288),(36,287),(25,294),(12,290),(2,281),(-9,279),(-9,259),(4,260),(14,262),(24,256),(35,264),(48,265),(55,250),(50,230),(58,205),(50,180),(54,150),(64,120),(58,90),(67,50),(63,20)]
LOOP=[(69,276),(70,236),(66,206),(80,168),(74,134),(88,96),(114,60),(152,44),(190,54),(213,86),(219,128),(210,170),(207,214),(217,258),(209,306),(184,342),(152,364),(126,368),(98,350),(80,318)]
WAYS=[([(166,388),(163,362),(160,318),(150,276),(146,232),(151,190),(160,152),(161,108),(154,72),(151,44),(153,18),(157,-3)],2),([(148,258),(122,270),(94,277),(66,276),(44,276),(22,274),(8,270),(-3,269)],2.2),([(158,300),(178,292),(200,290),(226,284)],1.2),([(147,222),(120,250),(97,252)],1.2),([(161,118),(172,118)],1.2)]
HUTS=((96,246,.2,1),(90,128,-.2,0),(176,68,.5,0),(188,232,-.35,0),(122,334,.1,0)); CRAG=(193,196); POND=[(176,98),(188,92),(200,100),(206,116),(204,134),(193,142),(180,136),(172,118)]; BROOK=[(204,130),(214,134),(226,130),(238,132),(247,132)]; SLEEP=(104,76); SALT=(228,264)
TALL=[[(100,160),(124,152),(138,170),(140,206),(132,236),(112,232),(98,200)],[(168,212),(180,206),(184,222),(196,246),(200,276),(184,282),(166,272),(158,240)],[(108,98),(140,84),(146,108),(140,136),(116,140),(102,122)]]
def far(k):                                                                # squares from the nearest of k, by a two-pass sweep
    d=np.where(k,0,9999.).astype('float32'); r2=2**.5
    for _ in range(2):
        for y in range(1,d.shape[0]): u=d[y-1]; c=np.minimum(d[y],np.minimum(u+1,np.minimum(np.r_[9999,u[:-1]],np.r_[u[1:],9999])+r2)); i=np.arange(len(c)); d[y]=np.minimum(np.minimum.accumulate(c-i)+i,(np.minimum.accumulate((c+i)[::-1])[::-1])-i)
        d=d[::-1,::-1]
    return d
def paint():
    m=np.zeros((h,w,3),'float32'); blend=lambda a,b,t:V(*a)*(1-t[...,None])+V(*b)*t[...,None]
    def lay(k,c,g=.15): k=np.asarray(k,'float32')[...,None]; c=c if isinstance(c,np.ndarray) and c.ndim==3 else V(*c)*(1+fine*g+mid*g*.5)[...,None]; m[:]=m*(1-k)+c*k
    LV=np.full((h,w),3.,'float32')
    # pale straw that turns to La bajada's gold in the south, over long low swells
    q=blend((166,166,122),(146,154,108),soft((nz(14,5)*.6+nz(5,6)*.4-.42)*4)); s_=blend((178,167,96),(160,156,86),soft((nz(12,7)-.42)*4)); t=soft((Yp-250+big*40)/110)[...,None]; g=q*(1-t)+s_*t
    sw=nz(46,21,26)*5+nz(20,22,12)*1.6; gy,gx=np.gradient(sw,1/S); lit=np.clip(1+(gx*.5+gy*.9)*.75,.8,1.18); lay(np.ones((h,w)),g*(lit*(1+fine*.17+mid*.1))[...,None])
    # the long grass the wind combs
    for n,p in enumerate(TALL):
        k=np.asarray(Image.fromarray((mask(rough(p,n+40,2.4))*255).astype('uint8')).filter(ImageFilter.GaussianBlur(9))).astype('float32')/255; c=blend((188,178,112),(138,142,78),soft(.5+np.sin((Xp*.55+Yp*1.1+mid*3+big*5)*1.5)*.7)); lay(soft(k*1.5-.1)*.9,c*(1+fine*.34)[...,None])
    # the snow, from the mountains of the ice
    sn=soft((92-Xp+np.clip(Yp-300,0,99)*-.5+wide*46+big*34+mid*9)/16); lay(sn,blend((236,240,246),(206,218,234),soft((nz(9,8)-.45)*3))*(.5+lit*.5+fine*.05)[...,None])
    # where they walk: hundreds of them abreast and behind, year after year
    loop=sm(LOOP+LOOP[:1],26); d,sd,al=along(loop); wob=(nz(9,31)-.5)*5+mid*.8; r=np.abs(sd); e=soft((9.5-r+big*3)/3.5)
    lay(e*.62,blend((150,128,92),(132,112,84),soft((nz(6,9)-.4)*3))); lay(e*soft(np.sin((sd+wob)*2.3)*2.2-.3)*.55,(104,84,64)); lay(e*soft((nz(1.1,12)-.7)*6)*.5,(92,74,58))
    for (x,y),a,b in((SLEEP,21,17),((66,276),15,13),((172,118),0,0)):
        if a: u=np.hypot((Xp-x)/a,(Yp-y)/b)+mid*.1; lay(soft((1-u)*6)*.8,(154,132,96)); lay(soft((1-u)*6)*soft(np.sin(u*26)*2)*.3,(108,88,66))
    # down to the wheat, through the stakes
    for x in(108,117,126,135): dd,_,_=along(sm([(x+10,362),(x+3,374),(x-2,390)],14)); lay(soft((1.7-dd+mid)/1.2)*.6,(122,100,74))
    # the pond, trodden on the side they drink from, and its stream, that goes into the rock and comes out on the battlefield
    pm=mask(sm(POND+POND[:1],10)); fb=np.asarray(Image.fromarray((pm*255).astype('uint8')).filter(ImageFilter.GaussianBlur(26))).astype('float32')/255; lay(soft((fb-.08)*4)*soft((Xp-186)/12)*.7,(120,98,74)); ds,_,_=along(sm(BROOK,20)); lay(soft((2.1-ds)*2),(112,108,80)); lay(soft((1.5-ds)*3),(92,140,164)); lay(soft((fb-.38)*9),(118,112,82)); lay(soft((fb-.5)*12),blend((106,154,174),(54,104,136),soft((fb-.55)*2.4))); lay(soft((fb-.55)*9)*soft((nz(2,13,.5)-.72)*9)*.5,(196,218,226))
    # what nobody climbs
    fm=mask(FLOOR); cell=4; fa=np.asarray(Image.fromarray((fm*255).astype('uint8')).resize((w//cell,h//cell)))>127; f0=Image.fromarray(far(fa)); dd=np.asarray(f0.resize((w//20,h//20),Image.BOX).resize((w,h),Image.BICUBIC))*cell/S; dn=np.asarray(f0.resize((w,h),Image.BILINEAR))*cell/S; dd=np.where(dn<4,dn+(dd-dn)*soft((dn-1)/3),dd); d0=dd+(mid*2.2+big*2+(nz(5,14)-.5)*3)*soft(dd/1.5+.4); rocky=~fm&(d0>.1)
    rocky=np.asarray(Image.fromarray((rocky*255).astype('uint8')).resize((w//6,h//6)).filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.MinFilter(3)).resize((w,h),Image.BICUBIC).filter(ImageFilter.GaussianBlur(3))).astype('float32')+mid*40+fine*30>128
    ridge=1-np.abs(nz(22,15)*2-1); M=3+np.clip(d0,0,5)*1.5+np.clip(d0-3,0,26)*(.22+.5*ridge)+(nz(9,16)-.5)*5*soft(d0/8)+(nz(3.4,17)-.5)*2.6*soft(d0/5)+(nz(1.1,18)-.5)*.9+(1-np.abs(nz(8,19)*2-1))*4*soft(d0/10); gy,gx=np.gradient(M*1.25,1/S); sh=np.clip(.44+(gx*.62+gy*.62+.5)/np.sqrt(gx*gx+gy*gy+1)*.6,.3,1.25); tone=blend((134,126,110),(112,110,112),soft((M-6)/9)); rk=tone*sh[...,None]+np.clip(.6-sh,0,1)[...,None]*V(4,8,20)
    sr=soft((118-Xp+big*40)/50)*soft((sh-.5+mid*.5)*4); rk=rk*(1-sr[...,None]*.93)+V(238,242,250)*(.66+sh*.32)[...,None]*sr[...,None]*.93
    f=Image.fromarray((rocky*255).astype('uint8')); bl=np.asarray(f.filter(ImageFilter.GaussianBlur(13))).astype('float32')/255; off=np.pad(bl,((11,0),(11,0)),'edge')[:h,:w]; m[:]=m*(1-.55*off*(1-rocky))[...,None]; a=np.asarray(f.filter(ImageFilter.GaussianBlur(1))).astype('float32')[...,None]/255; m[:]=m*(1-a)+rk*a; LV=np.where(rocky,99,LV)
    # the crag by the track: too high for you, just right for whoever is up on an ox
    k=mask(rough([(185,191),(188.6,187.6),(194,188.6),(199,187),(201.6,192),(200.4,198),(202,202),(196,205),(190.6,203.4),(185.6,204),(186.4,197)],6,.7,2)); b=below(k); wall=(b>0)&(b<4.2); o=np.pad(k|wall,((18,0),(18,0)))[:h,:w]; m[:]=m*(1-.38*(o&~k&~wall))[...,None]; lay(wall,blend((166,160,146),(74,70,68),soft(b/4.2))*(1+fine*.3+(nz(1,27,6)-.5)*.5)[...,None]); lay(k,blend((158,160,112),(140,148,98),soft((nz(4,13)-.4)*3))*(1+fine*.2)[...,None]); i=np.asarray(Image.fromarray((k*255).astype('uint8')).filter(ImageFilter.MinFilter(9)))>0; lay(k&~i,(222,216,194)); LV=np.where(k,5,np.where(wall,97,LV)); LV=np.where(soft((fb-.38)*9)>.3,98,LV); return m,LV,d,sn,loop
def things(LV,d,sn,loop):
    i=R_.Ink(); g=random.Random(8); px=lambda a,x,y:a[min(h-1,max(0,int(y*S))),min(w-1,max(0,int(x*S)))]; at=lambda x,y:px(LV,x,y); lines=[]; dk=(56,46,42)
    for p,wd in WAYS:
        l=sm(p,90)
        for k,(x,y) in enumerate(l[::2]): s=float(px(sn,x,y)); i.dot(x,y,wd/2+.22,mix((130,106,74),(150,146,146),s))
        for x,y in l[::2]: i.dot(x+g.uniform(-.1,.1),y+g.uniform(-.1,.1),wd/2,mix((178,148,104),(194,184,172),float(px(sn,x,y))))
        lines.append((l,wd))
    wood=(132,94,60)
    def slab(x,y,a,b,t=0,c=(176,170,160),l=1.2): q=rect(x,y,a,b,t); i.shade(q,l); i.poly(q,mix(c,(50,46,48),.4),dk,3); i.poly(rect(x-.15,y-.18,a*.84,b*.8,t),c)
    # the door: two leaves of stone, six rings in each, and the trodden snow before it
    for y in(262.6,289): i.shade(ring(45,y,4.4,9),4); i.poly(rough(ring(45,y,4.6,9),int(y),.5,2),(128,124,126),dk,4); i.poly(rough(ring(44.4,y-.8,3.2,8),int(y)+1,.4,2),(206,212,222))
    for y in(269.8,281.8): slab(45,y,4.2,11.6,0,(186,184,186),3.4); [i.dot(47.9,y+o,.62,(70,60,56),(206,170,92),3) for o in(-3.6,0,3.6)]; i.poly(rough(ring(44,y,1.5,8),3,.2),(150,148,152)); [i.line([(44+1.5*s_,y-1),(44+2.3*s_,y-2.2)],(110,106,112),4) for s_ in(-.6,.6)]
    for k in range(3): x=14+k*9; q=rect(x,284-k*.6,6.6,2.4,.06); i.shade(q,1); i.poly(q,(118,104,92),dk,3); i.poly(rect(x,284-k*.6,5.6,1.3,.06),(226,232,240))                 # (their mangers, with snow in them)
    # five shelters, cut to the giants' size; in one there is a light
    for n,(x,y,t,lit) in enumerate(HUTS):
        q=rough(rect(x,y,13,9.4,t),n+60,.35,2.4); i.shade(q,3); i.poly(q,(122,116,110),dk,4); [i.stone(u,v,.75,g,(168,162,150)) for u,v in every_(q,1.7)]; c=mix((146,148,96),(226,232,240),float(px(sn,x,y))*.8); i.poly(rough(rect(x-.2,y-.3,10.6,7,t),n+70,.3,2),c,(84,78,64),3); R=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t)); i.line([R(-5,-.2),R(4.8,-.2)],mix(c,(255,252,230),.35),6); i.poly(rect(*R(0,4.9),3.4,1.3,t),(244,178,84) if lit else (48,42,44),dk,3)
        if n==3: i.poly(rough(ring(*R(2.6,-.6),2,8),9,.4,2),(46,40,42),dk,2)
        if lit: [i.dot(*R(-3+k*.3,-2.4-k*1.7),.8+k*.28,(228,228,228,150-k*26)) for k in range(5)]; slab(*R(8.4,2.4),1.6,1.6); i.poly(rect(*R(-8.6,1),2.2,5,t),wood,dk,2)
    # the salt: three posts as high as a house, licked thin in the middle
    x,y=SALT
    for a,b,r in((-5,-2,2.5),(1.5,2.4,2.9),(6.5,-3.4,2.2)): i.shade(ring(x+a,y+b,r,10),5); i.poly(rough(ring(x+a,y+b,r,10),int(a+9),.25,2),(206,176,172),(120,92,92),3); i.dot(x+a-.2,y+b-.3,r*.62,(238,220,214)); i.dot(x+a-.3,y+b-.4,r*.3,(250,242,238))
    i.poly(rough(ring(x+1,y,1.1,7),2,.2),(244,238,232),(150,120,120),2)
    # the farmers' stakes, gone down where the herd comes through
    for a,b in(((74,377),(104,380)),((143,381),(159,380)),((171,380),(238,374))):
        n=int(math.dist(a,b)/1.25)
        for k in range(n): x,y=a[0]+(b[0]-a[0])*k/n,a[1]+(b[1]-a[1])*k/n+g.uniform(-.2,.2); i.shade(rect(x,y,.6,.6),1.6); i.poly([(x-.36,y+.9),(x+.36,y+.9),(x+.3,y-.9),(x,y-1.7),(x-.3,y-.9)],g.choice((wood,(146,106,70),(116,82,54))),dk,2)
    for _ in range(20): x,y=g.uniform(104,143),g.uniform(376,384); i.poly(rect(x,y,2.6,.5,g.uniform(0,3)),g.choice((wood,(146,106,70))),dk,1)
    i.poly(rect(198,368,7,3.4,.1),(150,112,74),dk,3); [i.poly(rect(194+k*1.1,364.6,.45,3.4,.3),wood,dk,1) for k in range(6)]
    # the travellers' field
    i.poly(rough(rect(186,17,46,11,.04),5,.8,4),(182,162,118,190)); i.dot(186,17,1,(70,64,62),dk,2); [i.line([(168+k*8,13+k*.3),(173+k*8,20+k*.3)],(150,128,92),2) for k in range(5)]
    # on top of the crag: a horn as long as a man, on its post, and what nobody has come back for
    x,y=CRAG; i.line([(x-3.6,y+1.2),(x-.4,y-.6),(x+3,y-2.4)],dk,11); i.line([(x-3.6,y+1.2),(x-.4,y-.6),(x+3,y-2.4)],(222,200,160),7); i.dot(x+3.2,y-2.5,1,(222,200,160),dk,3); i.poly(rect(x+1,y+3,2,1.5,.2),(140,98,62),(60,42,32),3)
    # the herd, on its way south, and the one in front
    def ox(x,y,a,z=1.,c=None,lead=0):
        c=c or g.choice(((96,68,50),(118,84,58),(80,60,50),(140,104,72),(104,76,58),(168,140,106))); R=lambda u,v:(x+(u*math.cos(a)-v*math.sin(a))*z,y+(u*math.sin(a)+v*math.cos(a))*z); b=rough([R(u,v) for u,v in((-2,-.5),(-1.5,-1),(0,-1.1),(1.1,-1),(1.6,-.5),(1.6,.5),(1.1,1),(0,1.1),(-1.5,1),(-2,.5))],g.randrange(999),.16*z,1); i.shade(b,1.1*z)
        i.poly(b,mix(c,(24,18,18),.5)); i.poly([R(u,v) for u,v in((1.2,-.55),(2.3,-.5),(2.85,-.2),(2.85,.2),(2.3,.5),(1.2,.55))],mix(c,(30,22,20),.35),dk,1); [i.line([R(2,s_*.4),R(1.95,s_*1.1),R(2.35,s_*1.6),R(2.9,s_*1.55)],(240,230,204),3.4*z) for s_ in(-1,1)]
        for u,v,q,t_ in((-1.1,0,1.02,.06),(.45,0,1.16,.16),(.55,-.15,.62,.34)): i.poly(rough([(x+(e-x)*1,y+(f-y)*1) for e,f in ring(*R(u,v),q*z,11)],g.randrange(999),.2*z,.5),mix(c,(244,218,172),t_))                # (rump, hump and the wool on it)
        for _ in range(5): u,v=g.uniform(-1.7,1.2),g.uniform(-.8,.8); i.line([R(u,v),R(u-.55,v+g.uniform(-.1,.1))],mix(c,g.choice(((30,22,20),(244,222,180))),.35),1.3)
        if lead: [i.dot(*R(u,v),.26,k_,dk,1) for u,v,k_ in((-.8,.5,(214,70,54)),(.1,-.6,(240,226,190)),(.7,.5,(92,140,170)),(-1.2,-.3,(226,186,86)),(.3,.2,(196,200,206)))]; i.dot(*R(2,0),.34,(226,184,80),dk,1)
    hd=min(range(len(loop)),key=lambda k:math.dist(loop[k],(209,232))); back=0; path=[]
    for k in range(hd,0,-1):
        back+=math.dist(loop[k],loop[k-1]); path.append((back,loop[k],math.atan2(loop[k][1]-loop[k-1][1],loop[k][0]-loop[k-1][0])))
        if back>128: break
    put=[]
    for _ in range(9000):
        if len(put)>=150: break
        b,(x,y),a=g.choice(path); v=g.gauss(0,3.6); v=max(-8,min(8,v))*min(1,.3+b/18)
        x,y=x-math.sin(a)*v,y+math.cos(a)*v
        if b<5 or at(x,y)>50 or any(abs(x-u)+abs(y-q)<3.5 and math.hypot(x-u,y-q)<3.1 for u,q,_ in put): continue
        if math.dist((x,y),(CRAG[0],CRAG[1]+2))<11.5: continue
        put.append((x,y,a+g.uniform(-.22,.22)))
    for x,y,a in sorted(put,key=lambda q:q[1]): ox(x,y,a,g.choice((1,1,1.06,.94,.9,.62)))
    x,y=loop[hd]; ox(x,y,path[0][2],1.3,(190,166,132),1)
    for x,y,a in((207,112,2.9),(209,119,3.1),(208,126,3.3),(203,140,4.2)): ox(x,y,a,1)
    # what grows, and the stones the ice left
    spots=[(x,y,9) for x,y,_,_ in HUTS]+[(*CRAG,12),(*SALT,11),(186,17,24),(66,276,16),(45,276,12),(*SLEEP,21),(198,367,7),(20,284,14)]
    def free(x,y,r,ok=0): return at(x,y)==3 and all(0<=x+a<W and 0<=y+b<H and at(x+a,y+b)==3 for a,b in((r,0),(-r,0),(0,r+.8),(0,-r-1.2))) and px(d,x,y)>11+r and all(math.dist((x,y),q[:2])>q[2]+r for q in spots) and all(min(math.dist((x,y),p) for p in l[::4])>wd/2+r+.4 for l,wd in lines)
    def grow(n,f,r0,r1,box,test=None):
        k=0
        for _ in range(n*30):
            if k>=n: return
            x,y,r=g.uniform(box[0],box[2]),g.uniform(box[1],box[3]),g.uniform(r0,r1)
            if (test is None or test(x,y)) and free(x,y,r): f(x,y,r); spots.append((x,y,r*.6)); k+=1
    def leafy(x,y,r): c=g.choice(((122,138,82),(134,142,84),(110,130,78))); i.shade(ring(x+r*.3,y,r*.8,9),r*1.6); q=[(x+(u-x)*1.25+r*.25,y+(v-y)*.8) for u,v in ring(x,y,r,9)]; i.poly(rough(q,g.randrange(999),r*.16,2),mix(c,(30,46,24),.35)); i.poly(rough([(x+(u-x)*.76,y+(v-y)*.74-r*.1) for u,v in q],g.randrange(999),r*.14,2),c)   # all of them leaning east, with the wind
    R1=lambda x,y,r:i.stone(x,y,r,g,mix((168,162,148),(196,200,208),float(px(sn,x,y)))); P_=lambda x,y,r:i.pine(x,y,r,g,.6*float(px(sn,x,y)))
    al_=(50,0,250,385); grow(13,R1,2.2,3.8,al_); grow(26,leafy,1.2,2.2,(90,0,250,385),lambda x,y:math.sin(x*.09+1)+math.sin(y*.07)>.3); grow(22,leafy,1.1,2.1,(70,340,250,374)); grow(24,P_,1.1,2.1,(50,0,100,240),lambda x,y:px(sn,x,y)>.4); grow(95,R1,.4,1.3,al_)
    k=0
    for _ in range(9000):
        x,y=g.uniform(50,250),g.uniform(0,385)
        if k>1500: break
        if at(x,y)!=3 or px(sn,x,y)>.5 or px(d,x,y)<9 or any(math.dist((x,y),q[:2])<q[2] for q in spots[:12]): continue
        k+=1; c=g.choice(((198,188,128),(176,172,110),(150,154,96))); [i.line([(x+o*.25,y),(x+o*.3+.7,y-.8)],c,1.6) for o in(-1,0,1)]
    return i
def every_(q,st): return [p for p,_ in every(q+q[:1],st)]
def draw():
    m,LV,d,sn,loop=paint(); m=Image.fromarray(np.clip(m,0,255).astype('uint8')); i=things(LV,d,sn,loop); m.paste((26,24,30),(0,0),i.s.resize((w,h),Image.LANCZOS).filter(ImageFilter.GaussianBlur(1.6)).point(lambda v:v*105//255)); t=i.i.resize((w,h),Image.LANCZOS); m.paste(t,(0,0),t); return m
SITES=((80,206,'La vuelta','El camino que han pisado. Va como el reloj'),(224,172,'La manada','Cientos. Dentro no hay viento ni criaturas'),(219,232,'La guía','Lo que se le ha ido enredando en la lana'),(56,262,'La puerta','Aquí esperan. Nadie les abre'),(82,86,'Donde duermen','En corro, con las crías en medio'),(172,92,'La charca','Su arroyo sale en el campo de batalla'),(180,186,'La peña','Solo se sube desde el lomo de un buey'),(212,272,'La sal','Tres postes que dejaron los gigantes'),(108,242,'El abrigo con luz','Vive alguien a la medida de los gigantes'),(112,324,'Los abrigos vacíos','Cuatro. Para pasar la noche'),(118,192,'La hierba alta','De donde salen los gatos de espigas'),(89,370,'Las estacas','Los del trigo quieren cerrarles el paso'),(206,27,'El campo de los viajeros','Junto al camino'),(18,262,'El paso al hielo','Con los pesebres llenos de nieve'))
if __name__=='__main__':
    m=draw()
    if CLEAN: m.save(sys.argv[1],quality=92); sys.exit()
    len(sys.argv)>2 and m.save(sys.argv[2],quality=92)                  # both in one go: <sheet.jpg> <clean.jpg>
    R_.sheet(m,'Los llanos altos',[q[:2] for q in SITES],((2,252,'A la ciudad del hielo','lm'),(166,380,'A La bajada del Risco','mm'),(157,4,'Al río y al norte','mm'),(270,118,'El campo de batalla','rm'),(270,300,'Los molinos','rm')),[q[2:] for q in SITES],((112,176),(128,212),(176,256),(190,270),(128,112),(60,150),(64,104),(66,36),(232,330)),0,880,118).save(sys.argv[1],quality=86)
