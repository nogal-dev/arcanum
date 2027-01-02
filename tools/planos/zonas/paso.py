"""El paso del río: python tools/planos/zonas/paso.py <sheet.jpg> [<clean.jpg>]   (CLEAN=1: no numbers, labels or frame)
272 x 269 squares, between Los llanos altos, the city of lightning and the battlefield. A village that fishes for ice: what breaks off the giants' city comes down the river, and the salt from above keeps it cold."""
import sys,os; sys.path[:0]=[os.path.dirname(os.path.abspath(__file__)),os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')]
from trazos import *
from trazos import rough,rect
import numpy as np, risco as R_, rodadas_nueva as N, llanos
far=llanos.far; W,H=272,269; w,h=W*S,H*S; CLEAN=os.environ.get('CLEAN'); N.W,N.H,N.w,N.h=W,H,w,h; R_.w,R_.h=w,h; V,soft,nz,along,mask,below=N.V,N.soft,N.nz,N.along,N.mask,N.below
Yp,Xp=np.mgrid[0:h,0:w].astype('float32')/S
fine=nz(.35,1)-.5; mid=nz(2.4,2)-.5; big=nz(11,3)-.5; wide=nz(30,4)-.5
FLOOR=[(-9,-9),(281,-9),(281,131),(262,139),(248,158),(241,198),(236,236),(238,278),(72,278),(66,246),(60,222),(48,198),(34,182),(12,175),(-9,173),(-9,147),(10,145),(30,137),(43,124),(40,106),(28,86),(14,68),(-9,57)]
RIVER=[(-8,158),(18,157),(42,148),(66,134),(92,126),(120,124),(150,118),(184,108),(220,100),(250,97),(280,96)]; HALF=([0,36,62,86,108,126,146,272],[4.2,5,8,13,12,8.5,7.4,7.4])
SALT_=[(-9,-9),(139,-9),(135,10),(122,24),(104,31),(84,33),(62,40),(38,44),(14,50),(-9,54)]
WAYS=[([(157,272),(156,240),(161,210),(158,180),(155,152),(156,128)],2),([(154,105),(157,82),(165,52),(160,20),(156,-3)],2),([(156,146),(184,136),(216,120),(246,113),(275,112)],2),([(154,150),(126,153),(104,160),(74,164),(48,170),(22,167),(-3,167)],1.5),([(156,92),(130,94),(106,86),(94,78),(86,69)],1.4),([(131,152),(128,143),(130,138)],1.2),([(182,137),(188,126),(191,119)],1.6),([(178,139),(184,150),(190,156)],1.6)]
HOUSES=[(141,136,7,5,.1,0),(146,146,6,5,-.15,1),(166,136,7,5,-.2,2),(170,149,7,5.4,.1,0),(142,158,7,5,-.1,3),(166,160,6,5,.2,1),(132,161,6,4.6,.05,2),(178,164,6.4,5,-.1,3),(141,101,6.4,5,-.1,3),(144,87,7,5,.15,0),(167,97,7,5,-.2,1),(170,84,6.4,5,.1,2),(182,92,6.4,5,-.25,0),(146,74,6,4.6,-.1,2)]
def paint():
    m=np.zeros((h,w,3),'float32'); blend=lambda a,b,t:V(*a)*(1-t[...,None])+V(*b)*t[...,None]
    def lay(k,c,g=.15): k=np.asarray(k,'float32')[...,None]; c=c if isinstance(c,np.ndarray) and c.ndim==3 else V(*c)*(1+fine*g+mid*g*.5)[...,None]; m[:]=m*(1-k)+c*k
    LV=np.full((h,w),3.,'float32'); blur=lambda k,r:np.asarray(Image.fromarray((np.asarray(k)*255).astype('uint8')).filter(ImageFilter.GaussianBlur(r))).astype('float32')/255
    q=blend((166,166,122),(146,154,108),soft((nz(14,5)*.6+nz(5,6)*.4-.42)*4)); e_=blend((146,152,86),(128,142,78),soft((nz(12,7)-.42)*4)); t=soft((Xp-150+big*50)/100)[...,None]; g=q*(1-t)+e_*t
    sw=nz(46,21,26)*4+nz(20,22,12)*1.5; gy,gx=np.gradient(sw,1/S); lit=np.clip(1+(gx*.5+gy*.9)*.75,.82,1.16); lay(np.ones((h,w)),g*(lit*(1+fine*.17+mid*.1))[...,None])
    sn=soft((94-Xp+wide*46+big*34+mid*9)/16)*soft((Yp-128+big*20)/12); lay(sn,blend((236,240,246),(206,218,234),soft((nz(9,8)-.45)*3))*(.5+lit*.5+fine*.05)[...,None])
    # the salt flat ends here, a level or two above the river, and runs over in terraces that the water builds by itself
    sm_=mask(rough(SALT_,5,.8,4)); ds=far(np.asarray(Image.fromarray((sm_*255).astype('uint8')).resize((w//4,h//4)))>127); ds=np.asarray(Image.fromarray(ds).resize((w,h),Image.BICUBIC))*4/S; span=soft((Xp-34+big*16)/10)*soft((118-Xp+big*16)/10); reach=ds+(nz(13,41)-.5)*9+mid*1.2
    T=(reach>0)&(reach<36)&(span>.4)&~sm_; f=(reach/5.2)%1; lv=reach//5.2
    # nothing green by the salt: a white crust, cracked mud, red plants that bear it, and only then dry grass
    u=np.asarray(Image.fromarray(((T|sm_)*255).astype('uint8')).resize((w//4,h//4)))>127; du=np.asarray(Image.fromarray(far(u)).resize((w,h),Image.BICUBIC))*4/S+big*7+mid*1.6; global SALTY; SALTY=du
    lay(soft((27-du)/12)*.85,blend((186,172,120),(170,156,106),soft((nz(4,45)-.4)*4))); lay(soft((15-du)/4),blend((166,148,126),(186,172,154),soft((nz(6,46)-.42)*4)))
    c1,c2=nz(2.6,47),nz(2.2,48); crack=np.maximum(np.abs(c1-.5)<.022,np.abs(c2-.5)<.022); lay(blur(crack,.8)*soft((13-du)/3)*.6,(112,94,80)); lay(soft((nz(3,49)-.5+(6-du)*.07)*7)*soft((11-du)/3)*.9,(236,233,236)); LV=np.where(du<19,97,LV)
    lay(blur(T,5)*.95,(228,226,230)); pool=T&(f>.16)&(f<.84); lay(blur(pool,2),blend((120,186,204),(214,206,222),soft(reach/36+big*.6))*(1+soft((nz(1.6,44)-.7)*6)*.25)[...,None]); rim=T&(f>=.84); lay(blur(rim,1.2),(250,249,250)); lay(blur(T&(f<.16),1.5)*.75,(134,126,142))
    a=blur(sm_,2); hexa=soft((np.abs(np.sin(Xp*.42+mid*.5)*np.sin((Xp*.5+Yp*.87)*.42)*np.sin((Xp*.5-Yp*.87)*.42))<.03)*1.); lay(a,blend((196,196,222),(160,162,200),soft((nz(26,42)-.38)*3))*(1+soft((nz(18,43)-.6)*5)*.16+fine*.03)[...,None]); lay(a*hexa*.3,(226,226,240)); LV=np.where(T,98,LV)
    # the river, from the gorge; its slack water by the village, and the corner where what nobody wants ends up
    d,sd,al=along(sm(RIVER,26)); hw=np.interp(Xp,*HALF).astype('float32'); cove=np.hypot((Xp-84)/12,(Yp-146)/9)*9-9; r=np.minimum(d-hw,cove)+mid*.7; LV=np.where(r<1,98,LV); lay(soft((3.2-r+big*2)/2.4)*.8,blend((122,112,84),(150,150,146),soft((110-Xp)/50))); lay(soft((1.1-r)*2),(70,88,98)); dep=soft(-r/6); lay(soft((.4-r)*3),blend((112,160,180),(52,104,140),dep)*(1+fine*.06)[...,None]); fl=soft((nz(7,13,.55)-.66)*9); lay(soft(-r)*fl*.5,(196,220,230)); lay(soft(-r)*soft((54-Xp)/20)*soft((nz(3,17,.8)-.42)*5)*.75,(232,242,248))
    fm=mask(FLOOR); cell=4; fa=np.asarray(Image.fromarray((fm*255).astype('uint8')).resize((w//cell,h//cell)))>127; f0=Image.fromarray(far(fa)); dd=np.asarray(f0.resize((w//20,h//20),Image.BOX).resize((w,h),Image.BICUBIC))*cell/S; dn=np.asarray(f0.resize((w,h),Image.BILINEAR))*cell/S; dd=np.where(dn<4,dn+(dd-dn)*soft((dn-1)/3),dd); d0=dd+(mid*2.2+big*2+(nz(5,14)-.5)*3)*soft(dd/1.5+.4); rocky=~fm&(d0>.1)&(r>.6)
    rocky=np.asarray(Image.fromarray((rocky*255).astype('uint8')).resize((w//6,h//6)).filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.MinFilter(3)).resize((w,h),Image.BICUBIC).filter(ImageFilter.GaussianBlur(3))).astype('float32')+mid*40+fine*30>128
    ridge=1-np.abs(nz(22,15)*2-1); M=3+np.clip(d0,0,5)*1.5+np.clip(d0-3,0,26)*(.22+.5*ridge)+(nz(9,16)-.5)*5*soft(d0/8)+(nz(3.4,17)-.5)*2.6*soft(d0/5)+(nz(1.1,18)-.5)*.9+(1-np.abs(nz(8,19)*2-1))*4*soft(d0/10); gy,gx=np.gradient(M*1.25,1/S); sh=np.clip(.44+(gx*.62+gy*.62+.5)/np.sqrt(gx*gx+gy*gy+1)*.6,.3,1.25); tone=blend((134,126,110),(112,110,112),soft((M-6)/9)); rk=tone*sh[...,None]+np.clip(.6-sh,0,1)[...,None]*V(4,8,20)
    sr=soft((118-Xp+big*40)/50)*soft((sh-.5+mid*.5)*4); rk=rk*(1-sr[...,None]*.93)+V(238,242,250)*(.66+sh*.32)[...,None]*sr[...,None]*.93
    f=Image.fromarray((rocky*255).astype('uint8')); bl=blur(rocky,13); off=np.pad(bl,((11,0),(11,0)),'edge')[:h,:w]; m[:]=m*(1-.55*off*(1-rocky))[...,None]; a=np.asarray(f.filter(ImageFilter.GaussianBlur(1))).astype('float32')[...,None]/255; m[:]=m*(1-a)+rk*a; LV=np.where(rocky,99,np.where(sm_,98,LV)); return m,LV,r,sn
def things(LV,r,sn):
    i=R_.Ink(); g=random.Random(11); px=lambda a,x,y:a[min(h-1,max(0,int(y*S))),min(w-1,max(0,int(x*S)))]; at=lambda x,y:px(LV,x,y); lines=[]; dk=(56,46,42); wood=(140,100,66)
    for p,wd in WAYS:
        l=sm(p,90)
        for x,y in l[::2]: i.dot(x,y,wd/2+.22,mix((126,104,72),(150,146,146),float(px(sn,x,y))))
        for x,y in l[::2]: i.dot(x+g.uniform(-.1,.1),y+g.uniform(-.1,.1),wd/2,mix((178,148,104),(194,184,172),float(px(sn,x,y))))
        lines.append((l,wd))
    def door(x,y,a,b,t,c,ring_=1):                                         # a giant's door, whatever it is used for now
        R=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t)); i.poly(rect(x,y,a,b,t),c,dk,3); [i.line([R(-a/2,v*b),R(a/2,v*b)],mix(c,(30,24,20),.35),1.5) for v in(-.25,0,.25)]; [i.line([R(u*a,-b/2),R(u*a,b/2)],(84,76,76),5) for u in(-.3,.3)]; ring_ and i.dot(*R(a*.38,b*.3),.5,c,(206,170,92),3)
    blue,red,och,grn=(84,118,150),(150,82,64),(186,144,78),(104,130,96)
    def block(x,y,z,what=1):                                               # ice, with a bit of somebody's room in it
        t=g.uniform(0,3); a0=g.uniform(0,6); q=[(x+math.cos(a0+k*1.047+g.uniform(-.25,.25))*z*g.uniform(.85,1.25),y+math.sin(a0+k*1.047+g.uniform(-.25,.25))*z*g.uniform(.72,1.02)) for k in range(6)]; i.shade(q,1); i.poly(q,(214,232,242),(124,166,194),3); i.poly(rough([(x+(u-x)*.72-z*.1,y+(v-y)*.72-z*.12) for u,v in q],g.randrange(99),z*.06,1.2),(238,247,251)); R=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t))
        if what and z>1.9: i.poly([R(-z*.5,-z*.4),R(z*.34,-z*.4),R(z*.34,z*.36),R(-z*.5,z*.36)],(96,136,172),(64,100,138),2); i.poly(rect(*R(-z*.2,-z*.05),z*.42,z*.3,t),g.choice((wood,red,och)),dk,1); z>2.6 and i.poly(rect(*R(z*.14,z*.14),z*.18,z*.2,t),och,dk,1)
    for x,y,z in((8,157,1.8),(24,154,2.4),(36,151,1.7),(50,143,2.8),(60,138,2),(70,139,2.4),(76,129,1.6),(83,121,3),(90,131,2.2),(94,119,1.8),(98,126,3.1),(103,133,2.2),(106,119,2.5),(109,127,2.9),(114,121,1.7),(112,134,1.8),(116,128,2.1),(89,138,1.6),(101,113.6,1.7)): block(x,y,z)
    # the one that is too big for any hook, run aground: a whole room
    x,y=66,123; q=rough(ring(x,y,8.4,12),4,.9,2); i.shade(q,4); i.poly(q,(206,228,240),(110,152,184),4); i.poly(rough(ring(x-.6,y-.7,6.8,11),8,.6,2),(236,246,251)); i.poly(rect(x+.3,y,9.4,7.4,.25),(92,132,170),(54,90,130),4); door(x-2.6,y-1,3,2,.25+1.57,wood); i.poly(rect(x+2.2,y+1.6,3,2.2,.25),(176,74,58),dk,2); i.dot(x+2.4,y-1.6,1,och,dk,2); i.poly(rect(x-1,y+2.6,2.2,.9,.25),wood,dk,1); i.line([(x+5.6,y+3.6),(x+8.2,y+5.4)],(74,112,150),6)
    # the corner of the river where the rest ends up
    for k in range(26): u,v=84+g.gauss(0,5),149+g.gauss(0,2.6); i.poly(rect(u,v,g.uniform(1,3.2),g.uniform(.6,1.6),g.uniform(0,3)),g.choice((wood,red,och,blue,(118,84,58),(168,128,86))),dk,2)
    # the boom, and the men with hooks
    a,b=(119,109),(129,139); n=11
    for k in range(n): t=k/(n-1); x,y=a[0]+(b[0]-a[0])*t+math.sin(t*3.14)*3.4,a[1]+(b[1]-a[1])*t; i.poly(rect(x,y,1.3,3,-.3+math.cos(t*3.14)*-.32),wood,dk,3); k%3==1 and (i.dot(x+.2,y,.55,(92,66,50),dk,1),i.line([(x,y),(x-4.4,y-1+k%2*2)],(70,60,56),2.6),i.dot(x+.2,y-.1,.34,(206,166,130)))
    for x,y in((118.6,106.6),(130,141)): i.poly(rect(x,y,2.6,2.6,.3),(150,146,142),dk,3)
    # seven doors for a bridge; one of them swings out to let the barges by
    for k in range(6): door(155+(.3 if k%2 else -.2),107.4+k*3.5,5,3.3,.03*(-1)**k,(wood,(120,86,60),(150,112,74),(110,120,130),wood,(132,94,62))[k])
    for k in range(5): i.dot(151.9,109.2+k*3.5,.7,(120,92,64),dk,2); i.dot(158.1,109.2+k*3.5,.7,(120,92,64),dk,2)
    # the quay is a table, lying on its legs; ice going up, ice going out
    i.shade(rect(190,116.4,18,6.6,-.24),2); i.poly(rect(190,116.4,18,6.6,-.24),(168,124,80),dk,4); [i.line([(190-8.6*math.cos(.24)+v*math.sin(.24),116.4+8.6*math.sin(.24)+v*math.cos(.24)),(190+8.6*math.cos(.24)+v*math.sin(.24),116.4-8.6*math.sin(.24)+v*math.cos(.24))],(128,90,60),2) for v in(-1.6,0,1.6)]
    def cut(x,y,z=1.5,t=-.24): q=rect(x,y,z*1.3,z,t); i.shade(q,.9); i.poly(q,(216,234,243),(124,166,194),2); i.poly(rect(x-.1,y-.1,z*.9,z*.6,t),(242,249,252))
    [cut(184+k*2.3,119.2-k*.55-j*1.9) for k in range(4) for j in range(2)]; i.poly(rect(196,115,2.4,2.4,-.24),(130,90,56),dk,3); i.line([(196,115),(201,107.4)],dk,7); i.line([(196,115),(201,107.4)],(160,114,70),4)
    for x,y,t,c in((186,106.8,-.24,red),(203,103.6,-.2,blue),(226,99,-.1,och),(146,120,-.2,grn)):
        R=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t)); q=[R(u,v) for u,v in((-5,-1.7),(4,-1.9),(6.4,0),(4,1.9),(-5,1.7))]; i.shade(q,.8); i.poly(q,(128,90,60),dk,3); i.poly([R(u,v) for u,v in((-4.4,-1.2),(3.6,-1.3),(5,0),(3.6,1.3),(-4.4,1.2))],(168,128,86)); [cut(*R(-2.6+k*2,0),1.5,t) for k in range(3)]; i.poly(rect(*R(-4.2,0),1.4,2.6,t),c,dk,2)
    # the houses, each with something of the giants' on top
    for n,(x,y,a_,b_,t,k) in enumerate(HOUSES):
        c=(blue,wood,red,och)[k]; q=rect(x,y,a_,b_,t); i.shade(q,2); i.poly(q,(196,184,164),dk,3); R=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t))
        if k in(0,1): door(x,y-.2,a_*1.06,b_*.92,t,c)
        elif k==2: i.poly(rect(x,y-.2,a_*1.04,b_*.94,t),c,dk,3); i.poly(rect(x,y-.2,a_*.8,b_*.6,t),mix(c,(244,214,150),.35),mix(c,(40,26,20),.3),2); i.poly([R(0,-b_*.24),R(a_*.3,-.2),R(0,b_*.2),R(-a_*.3,-.2)],mix(c,(244,214,150),.7))        # (a rug)
        else: i.poly(rect(x,y-.2,a_*1.04,b_*.94,t),c,dk,3); [i.poly(rect(*R(-a_*.34+j*a_*.23,-.2),a_*.16,b_*.7,t),mix(c,(50,34,24),.3),dk,1) for j in range(4)]                                                                       # (the back of a chair)
        n%3==0 and [i.dot(*R(a_*.3+j*.3,-b_*.3-j*1.4),.6+j*.24,(232,232,232,140-j*30)) for j in range(4)]
    for x,y in((188,172),(176,176),(163,172),(182,80),(172,72)): q=rect(x,y,6.4,5,.05); [i.line([q[k],q[(k+1)%4]],(206,190,150),2.4) for k in range(4)]; [i.dot(*p,.36,wood,dk,1) for p in q]                                                          # houses still to come, pegged out
    # the store under the hill, with its salt; the tower with the bell
    x,y=194,160; i.shade(ring(x,y,8,14),3.4); i.poly(rough(ring(x,y,8,14),3,.5,2),(122,136,84),(88,98,62),3); i.poly(rough(ring(x-.8,y-1,5.4,12),6,.5,2),(144,156,98)); i.poly(rect(x-4.6,y-5,4.4,3,-.75),(150,146,142),dk,3); i.poly(rect(x-5,y-5.4,2.8,1.4,-.75),(40,48,62),dk,2); [i.dot(x+a*1.5-11,y+6+b,1,(244,243,246),(176,170,180),2) for a,b in((0,0),(1,.5),(.5,1.2))]
    x,y=121,148; i.shade(rect(x,y,4,4),5); i.poly(rect(x,y,4.4,4.4),(118,84,58),dk,3); i.poly(rect(x,y,3.2,3.2),(160,118,78),dk,2); i.dot(x,y,1.1,(214,174,78),(96,68,28),3)
    # the salt pans' path: rakes and heaps, and a board where the flat begins
    for a,b in((92,77),(96,79.4),(88.6,79.6),(100,77)): i.shade(ring(a,b,1.4,9),1.2); i.dot(a,b,1.4,(246,245,248),(178,172,182),2); i.dot(a-.3,b-.4,.7,(255,255,255))
    i.poly(rect(163,33,3.6,1.1),wood,dk,2); i.line([(163,33.4),(163,35.4)],dk,4); i.line([(168.4,28),(171,36)],(96,82,74),4); i.line([(171,36),(170,42)],(96,82,74),2)
    # the travellers' field, and the gorge's ledge, that breaks off
    i.poly(rough(rect(222,132,42,10,-.24),5,.7,4),(178,158,112,190)); i.dot(222,132,1,(70,64,62),dk,2); [i.line([(205+k*8,133-k*2),(210+k*8,139-k*2)],(146,124,88),2) for k in range(5)]
    for k in range(6): i.stone(g.uniform(20,31),g.uniform(165,170),g.uniform(.7,1.7),g,(206,210,218))
    spots=[(x,y,6) for x,y,*_ in HOUSES]+[(194,160,11),(121,148,5),(222,126,0),(190,117,11),(196,119,8),(188,172,5),(176,176,5),(163,172,5),(182,80,5),(172,72,5),(66,123,10),(84,149,9),(95,78,8),(26,168,8)]+[(205+k*8,136-k*2,7) for k in range(6)]
    def free(x,y,z): return at(x,y)==3 and px(r,x,y)>z+2 and all(0<=x+a<W and 0<=y+b<H and at(x+a,y+b)==3 for a,b in((z,0),(-z,0),(0,z+.8),(0,-z-1.2))) and all(math.dist((x,y),q[:2])>q[2]+z for q in spots) and all(min(math.dist((x,y),p) for p in l[::4])>wd/2+z+.4 for l,wd in lines)
    def grow(n,f,r0,r1,box,test=None):
        k=0
        for _ in range(n*30):
            if k>=n: return
            x,y,z=g.uniform(box[0],box[2]),g.uniform(box[1],box[3]),g.uniform(r0,r1)
            if (test is None or test(x,y)) and free(x,y,z): f(x,y,z); spots.append((x,y,z*.6)); k+=1
    k=0
    for _ in range(9000):                                                  # the red plants
        x,y=g.uniform(0,160),g.uniform(0,125); q=px(SALTY,x,y)
        if k>520: break
        if at(x,y)!=97 or not 5<q<18 or math.sin(x*.35)+math.sin(y*.42+x*.1)<-.3 or any(min(math.dist((x,y),p) for p in l[::4])<wd/2+.8 for l,wd in lines): continue
        k+=1; z=g.uniform(.5,1.1); c=g.choice(((150,74,66),(166,92,74),(132,64,70),(170,124,88),(146,112,78))); i.shade(ring(x+.1,y+.1,z*.6,7),.25); [i.line([(x+o*z*.16,y+z*.3),(x+o*z*.42,y-z*g.uniform(.35,.8))],mix(c,(206,120,96),g.random()*.35),2.2) for o in(-2,-1,0,1,2)]
    def leafy(x,y,z): c=g.choice(((116,142,78),(128,146,82),(104,134,76))); i.shade(ring(x+z*.3,y,z*.8,9),z*1.6); q=[(x+(u-x)*1.15+z*.2,y+(v-y)*.86) for u,v in ring(x,y,z,9)]; i.poly(rough(q,g.randrange(999),z*.16,2),mix(c,(30,46,24),.35)); i.poly(rough([(x+(u-x)*.76,y+(v-y)*.74-z*.1) for u,v in q],g.randrange(999),z*.14,2),c)
    R1=lambda x,y,z:i.stone(x,y,z,g,mix((168,162,148),(196,200,208),float(px(sn,x,y)))); P_=lambda x,y,z:i.pine(x,y,z,g,.6*float(px(sn,x,y))); al_=(0,0,272,269)
    grow(60,P_,1.1,2.2,(40,140,130,269)); grow(70,leafy,1.2,2.5,(190,0,272,210),lambda x,y:math.sin(x*.11)+math.sin(y*.09+1)>-.2); grow(40,leafy,1.1,2.2,(110,170,240,269),lambda x,y:math.sin(x*.1+1)+math.sin(y*.12)>.2); grow(26,leafy,1.1,2.1,(120,40,200,100)); grow(9,R1,2,3.4,al_); grow(80,R1,.4,1.3,al_)
    k=0
    for _ in range(6000):
        x,y=g.uniform(40,272),g.uniform(0,269)
        if k>900: break
        if at(x,y)!=3 or px(sn,x,y)>.5 or px(r,x,y)<2 or any(math.dist((x,y),q[:2])<q[2] for q in spots[:32]): continue
        k+=1; c=g.choice(((194,186,126),(170,170,106),(142,152,90))); [i.line([(x+o*.25,y),(x+o*.3+.5,y-.8)],c,1.6) for o in(-1,0,1)]
    return i
def draw():
    m,LV,r,sn=paint(); m=Image.fromarray(np.clip(m,0,255).astype('uint8')); i=things(LV,r,sn); m.paste((26,24,30),(0,0),i.s.resize((w,h),Image.LANCZOS).filter(ImageFilter.GaussianBlur(1.6)).point(lambda v:v*105//255)); t=i.i.resize((w,h),Image.LANCZOS); m.paste(t,(0,0),t); return m
SITES=((178,155,'El pueblo','Cada tejado era algo de un gigante'),(163,117,'El puente de puertas','Una se aparta para que pasen las barcazas'),(124,118,'La barrera','Aquí paran los trozos de hielo'),(199,121,'El muelle','Una mesa. De aquí sale el hielo a la capital'),(205,166,'La nevera','Hielo, paja y sal bajo la loma'),(74,62,'Las terrazas de sal','Lo que rebosa del salar'),(113,142,'La torre de la campana','Avisa cuando baja uno grande'),(54,116,'La habitación','Entera. Ningún gancho puede con ella'),(74,154,'El remanso','Lo que nadie quiere acaba aquí'),(12,148,'La garganta','Por aquí llega el hielo'),(38,175,'El paso cortado','Iba hasta la ciudad del hielo'),(190,181,'Las casas por hacer','Cada año son más'),(232,140,'El campo de los viajeros','Junto al camino'))
if __name__=='__main__':
    m=draw()
    if CLEAN: m.save(sys.argv[1],quality=92); sys.exit()
    len(sys.argv)>2 and m.save(sys.argv[2],quality=92)
    R_.sheet(m,'El paso del río',[q[:2] for q in SITES],((157,265,'A Los llanos altos','mm'),(160,4,'A la ciudad del rayo','lm'),(60,10,'El salar','mm'),(270,104,'Al campo de batalla','rm')),[q[2:] for q in SITES],((60,186),(84,208),(100,172),(128,62),(222,40),(238,62),(250,82),(222,206)),0,880,112).save(sys.argv[1],quality=86)
