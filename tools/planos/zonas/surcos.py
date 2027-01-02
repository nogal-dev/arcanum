"""Los surcos del mar: python tools/planos/zonas/surcos.py <still | city> <sheet.jpg | -> [<clean.jpg>]
296 x 269 squares, between La orilla del golfo and La curva, with La Cuna to the south. The sea has got into the two ruts of the walking city by the channel it broke the day it left: two straight canals, and people who live on barges in them.
still: the city is away. city: it goes by, over the low house, and the barges are all in their basin."""
import sys,os; sys.path[:0]=[os.path.dirname(os.path.abspath(__file__)),os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')]
from trazos import *
from trazos import rough,rect
import numpy as np, risco as R_, rodadas_nueva as N, llanos, fort
far=llanos.far; W,H=296,269; w,h=W*S,H*S; N.W,N.H,N.w,N.h=W,H,w,h; R_.w,R_.h=w,h; V,soft,nz,mask,along,below=N.V,N.soft,N.nz,N.mask,N.along,N.below
MODE=sys.argv[1] if len(sys.argv)>1 else 'still'; CITY=MODE=='city'
Yp,Xp=np.mgrid[0:h,0:w].astype('float32')/S; fine=nz(.35,1)-.5; mid=nz(2.4,2)-.5; big=nz(11,3)-.5; wide=nz(30,4)-.5
COAST=[(-9,57),(0,59.6),(20,63),(45,59),(70,53),(95,47),(113,45),(135,50),(160,45),(190,36),(225,34),(260,27),(296,24),(306,23)]
ROUTE=[(-24,112),(8,120.5),(60,133),(120,147),(180,161),(240,180),(320,208)]
CHAN=[(111,38),(109,60),(104,90),(99,119)]; CUT=[(99,119),(96,141),(93.5,164)]; HIGH=[(91,178),(88,206),(85,240),(83,274)]
BASIN=[(160,104),(172,98),(192,97),(208,102),(213,112),(206,121),(188,123),(168,121),(159,113)]; MOUTH=[(188,120),(190,132),(191,142)]
FLOOR=[(-20,-20),(320,-20),(320,290),(24,290),(24,269),(19,250),(11,230),(4,215),(-4,205),(-20,202)]
HEAP=(246,252,17,12)
WAYS=[([(-4,164.4),(20,170),(60,182),(100,193),(144,206),(190,213),(240,228),(300,243)],2),([(144,206),(147,226),(149,250),(150,273)],2.2),([(144,206),(143,190),(142,178)],1.8),([(138,125),(139,108),(140,92)],1.6),([(140,92),(128,76),(118,58)],1.4),([(140,92),(152,94),(162,96)],1.6),([(208,98),(222,82),(232,62),(238,48)],1.3),([(140,145),(118,144),(97,141),(82,136),(74,132)],1.1),([(240,228),(243,236),(245,242)],1.1)]
TRAILS=[[(60,273),(54,250),(50,226),(44,204)],[(232,273),(226,256),(214,240),(204,226)]]
def paint():
    m=np.zeros((h,w,3),'float32'); blend=lambda a,b,t:V(*a)*(1-t[...,None])+V(*b)*t[...,None]; LV=np.full((h,w),4.,'float32')
    def lay(k,c,g=.15): k=np.asarray(k,'float32')[...,None]; c=c if isinstance(c,np.ndarray) and c.ndim==3 else V(*c)*(1+fine*g+mid*g*.5)[...,None]; m[:]=m*(1-k)+c*k
    blur=lambda k,r:np.asarray(Image.fromarray((np.asarray(k)*255).astype('uint8')).filter(ImageFilter.GaussianBlur(r))).astype('float32')/255
    dist=lambda k:np.asarray(Image.fromarray(far(np.asarray(Image.fromarray((k*255).astype('uint8')).resize((w//4,h//4)))>127).astype('float32')).resize((w,h),Image.BICUBIC))*4/S
    # dry coast grass, thinner and greyer to the south, where the yard begins
    a=blend((156,148,126),(140,134,112),soft((nz(13,5)-.42)*4)); b=blend((160,154,98),(144,148,90),soft((nz(12,7)-.42)*4)); c=blend((150,146,92),(138,142,88),soft((nz(9,8)-.42)*4)); t=soft((Yp-205+wide*60)/40)[...,None]; u=soft((nz(20,33)-.45)*5)[...,None]; gr=(b*(1-t)+c*t)*(1-u*.7)+a*u*.7; sw=nz(46,21,26)*4+nz(20,22,12)*1.5; gy,gx=np.gradient(sw,1/S); lay(np.ones((h,w)),gr*(np.clip(1+(gx*.5+gy*.9)*.7,.84,1.14)*(1+fine*.16+mid*.1))[...,None]); lay(soft((nz(5,31)-.62)*8)*.36,(170,108,74))
    c_=sm(COAST,20); sea=mask(c_+[(306,-9),(-9,-9)]); dl=dist(~sea); inl=dist(sea); wat=lambda d:blend((108,160,184),(66,112,150),soft((d-4)/14))*(1+soft((nz(9,13,.7)-.64)*9)*.2+fine*.05)[...,None]
    lay(soft((12-inl+mid*5+big*9)/5)*(~sea),(214,198,154)); lay(blur(sea,1),wat(dl)); lay(sea*(soft(1-np.abs(dl-1.2)/.6))*.7,(226,238,240)); lay((~sea)*soft((1.1-inl)*2)*.7,(196,184,146)); LV=np.where(sea|(inl<2),98,LV)
    # the city's road: a strip pressed flat, and the two ruts
    d,sd,al=along(sm(ROUTE,26)); wob=mid*1.1; lay(soft((28.4-d+wob)/2.4)*.95,blend((146,132,106),(130,116,94),soft((nz(7,9)-.4)*3))); r=np.abs(np.abs(sd)-23.4); LV=np.where(d<29.4,97,LV)
    q=soft((3.1-r)*2.2); lay(q,(104,88,72)); lay(q*soft(np.sin(al*4.6)*3)*(r<2.7),(70,58,50))
    # the water in them, which thins out at both ends
    hw=4.4*soft((Xp-26+big*8)/16)*soft((282-Xp+big*8)/16); da,_,_=along(sm(CHAN,14)); db,_,_=along(sm(CUT,8)); dm,_,_=along(sm(MOUTH,8)); bk=mask(rough(sm(BASIN+BASIN[:1],6),5,.7)); bd=np.where(bk,-dist(~bk),dist(bk))
    e=np.minimum.reduce([r-hw+(hw<.4)*9,da-2.9,db-2.6,dm-3.2,bd])+mid*.5; e=np.where(sea&(e>0),9,e); land=~sea
    lay(land*soft((2.6-e)/1.2)*.9,(118,98,76)); lay(land*soft((1.3-e)*2)*.8,(88,74,62)); lay(soft((.2-e)*3)*land,blend((126,168,170),(64,118,136),soft(-e/3))*(1+soft((nz(4,71,.8)-.62)*9)*.16+fine*.05)[...,None]); lay(land*soft(1-np.abs(e+.5)/.35)*.5,(206,226,222)); LV=np.where(land&(e<1.4),96,LV)
    pu=soft((nz(3.2,11)-.7)*12)*soft((3-r)*2)*(hw<2); lay(pu,(84,120,130)); lay(soft((15-e)/8)*soft((nz(3,35)-.5)*6)*(e>1.5)*(d>29)*land*.35,(122,146,92))
    # the scrap hill
    x,y,a_,b_=HEAP
    for l,z in enumerate((1,.62)):
        q=np.hypot((Xp-x+l*1.2)/(a_*z),(Yp-y+l*1.4)/(b_*z))+mid*.16+big*.24; k=q<1; bw=below(k); wall=(bw>0)&(bw<2.2); lay((bw>=2.2)&(bw<4.4),m*(1-.4*soft(1-(bw-2.2)/2.2))[...,None]); lay(wall,blend((118,96,82),(64,54,50),soft(bw/2.2))*(1+fine*.5)[...,None]); lay(k,blend((138,118,102),(112,98,90),soft((nz(1.4,70)-.45)*5))*(1+fine*.4)[...,None]); LV=np.where(k,7,np.where(wall,97,LV))
    # the mountains, nobody's (as in La orilla del golfo)
    fm=mask(FLOOR); cell=4; fa=np.asarray(Image.fromarray((fm*255).astype('uint8')).resize((w//cell,h//cell)))>127; df=Image.fromarray(far(fa).astype('float32')); dd=np.asarray(df.resize((w//20,h//20),Image.BOX).resize((w,h),Image.BICUBIC))*cell/S; dn=np.asarray(df.resize((w,h),Image.BILINEAR))*cell/S; dd=np.where(dn<4,dn+(dd-dn)*soft((dn-1)/3),dd)
    d0=dd+(mid*2.2+big*2+(nz(5,14)-.5)*3)*soft(dd/1.5+.4); rocky=~fm&(d0>.1); rocky=np.asarray(Image.fromarray((rocky*255).astype('uint8')).resize((w//6,h//6)).filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.MinFilter(3)).resize((w,h),Image.BICUBIC).filter(ImageFilter.GaussianBlur(3))).astype('float32'); rocky=(rocky+mid*40+fine*30>128)
    ridge=1-np.abs(nz(22,15)*2-1); M=3+np.clip(d0,0,5)*1.5+np.clip(d0-3,0,26)*(.22+.5*ridge)+(nz(9,16)-.5)*5*soft(d0/8)+(nz(3.4,17)-.5)*2.6*soft(d0/5)+(nz(1.1,18)-.5)*.9+(1-np.abs(nz(8,19)*2-1))*4*soft(d0/10); gy,gx=np.gradient(M*1.25,1/S); sh=np.clip(.44+(gx*.62+gy*.62+.5)/np.sqrt(gx*gx+gy*gy+1)*.6,.2,1.25); rk=blend((132,124,106),(110,106,106),soft((M-6)/9))*sh[...,None]+np.clip(.6-sh,0,1)[...,None]*V(4,8,20)
    f=Image.fromarray((rocky*255).astype('uint8')); bl=np.asarray(f.filter(ImageFilter.GaussianBlur(13))).astype('float32')/255; off=np.pad(bl,((11,0),(11,0)),'edge')[:h,:w]; m[:]=m*(1-.6*off*(1-rocky))[...,None]; a=np.asarray(f.filter(ImageFilter.GaussianBlur(1))).astype('float32')[...,None]/255; m[:]=m*(1-a)+rk*a; LV=np.where(rocky,99,LV)
    return m,LV
dk=(46,40,42); iron=(118,110,106); rust=(150,98,66); cop=(184,118,70); brass=(212,172,84); wood=(160,118,78); g=random.Random(23)
def mid_at(x): p=sm(ROUTE,60); k=min(range(len(p)-1),key=lambda n:abs(p[n][0]-x)); a,b=p[k],p[k+1]; return a[0],a[1],math.atan2(b[1]-a[1],b[0]-a[0])
def rut(x,s): a,b,t=mid_at(x); return a-math.sin(t)*23.4*s,b+math.cos(t)*23.4*s,t
def things(LV):
    i=R_.Ink(); at=lambda x,y:LV[min(h-1,max(0,int(y*S))),min(w-1,max(0,int(x*S)))]; lines=[]; spots=[]
    for p,wd in WAYS: l=sm(p,80); [i.dot(x,y,wd/2+.22,(122,106,82)) for x,y in l[::2]]; [i.dot(x+g.uniform(-.1,.1),y+g.uniform(-.1,.1),wd/2,(184,162,122)) for x,y in l[::2]]; lines.append((l,wd))
    for p in TRAILS: l=sm(p,60); [(i.poly(rect(x-math.sin(t)*s,y+math.cos(t)*s,.75,.46,t),(92,78,68))) for n,((x,y),t) in enumerate(every(l,1.5)) for s in((.75,) if n%2 else (-.75,)) if at(x,y)==4]; lines.append((l,1.6))
    def man(x,y,c): i.dot(x,y,.5,c,dk,1); i.dot(x-.06,y-.06,.24,(226,186,148))
    def barge(x,y,t,c,roof,L=5.2):                                          # a flat boat with a house on it, a stove and a strip of garden
        f=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t)); q=[f(-L,-1.5),f(L*.72,-1.6),f(L,-.7),f(L,.7),f(L*.72,1.6),f(-L,1.5)]; i.shade(q,1.3); i.poly(q,c,dk,4); i.poly([f(-L+.4,-1.1),f(L*.7,-1.2),f(L-.5,-.4),f(L-.5,.4),f(L*.7,1.2),f(-L+.4,1.1)],mix(c,(226,196,150),.45),None); [i.line([f(u*.8,-1.2),f(u*.8,1.2)],mix(c,(90,64,46),.4),1) for u in range(-6,7)]
        a,b=f(-1.5,0); i.shade(rect(a,b,4.4,2.2,t),1); i.poly(rect(a,b,4.4,2.2,t),roof,dk,3); i.line([f(-3.6,0),f(.6,0)],mix(roof,(255,255,255),.3),2); i.dot(*f(-3,-.5),.34,(70,62,62),dk,2); [i.dot(*f(1.5+n*.55,.6),.26,(112,146,76),dk,1) for n in range(4)]; i.dot(*f(3.8,0),.3,brass,dk,1)
    ROOFS=((176,84,66),(84,128,150),(206,160,80),(110,140,92),(150,98,140),(104,148,140),(196,120,76))
    # the tower on the shore, with the gate, and the channel's walls
    for p,k in((CHAN,1),(HIGH,0)):
        l=sm(p,24); o=3.5
        for s in(-1,1): q=[(a-math.sin(t)*o*s,b+math.cos(t)*o*s) for (a,b),t in every(l,2)]; i.line(q,dk,1.3*S); i.line(q,(168,160,146),.8*S)
        if not k: i.shade([(a-3,b) for a,b in l]+[(a+5,b+2) for a,b in l[::-1]],2.6); i.line(l,(160,152,138),6.4*S); i.line(l,dk,5.6*S); i.line(l,(118,104,88),5*S); [i.line([(a-2.4,b),(a+2.4,b+.2)],(134,122,108),2) for (a,b),_ in every(l,5)]; lines.append((l,7))
    [i.stone(x,y,z,g,(160,152,138)) for x,y,z in((95,115,1),(103.6,114,1.2),(92,166.4,1.3),(97.4,169,1),(89,171,.8))]                                   # where it broke
    x,y=110.4,49; i.shade(rect(x,y,13,9,.03),5); i.poly(rect(x-5,y,4.6,8.4,.03),(150,142,130),dk,5); i.poly(rect(x+5,y,4.6,8.4,.03),(150,142,130),dk,5); i.poly(rect(x,y-1,14,3.4,.03),(122,112,104),dk,5); i.dot(x,y-1,2.3,brass,dk,5); [i.line([(x,y-1),(x+math.cos(a)*2.1,y-1+math.sin(a)*2.1)],(140,104,50),3) for a in(0,1.05,2.1,3.14,4.2,5.2)]; i.dot(x-5,y+2.6,.5,(255,214,110),dk,2); spots+=[(x,y,11)]
    # the wheel that lifted the water to the high channel
    x,y=91,176.5; i.shade(ring(x,y,4.6,14),5); i.poly(rect(x,y,10.4,2.6,1.45),wood,dk,4); [i.line([(x-1.2,y+k*1.2),(x+1.4,y+k*1.2)],(104,76,52),3) for k in range(-4,5)]; i.poly(rect(x-3.6,y,2.6,6,-.1),(150,142,130),dk,4); i.poly(rect(x+3.8,y,2.6,6,-.1),(150,142,130),dk,4); i.dot(x,y,1,iron,dk,3); spots.append((x,y,8))
    # two bridges of barges, that are pulled aside when it comes
    if not CITY:
        for s in(-1,1):
            a,b,t=rut(147.6 if s>0 else 133.2,s); [i.poly(rect(a+k*math.cos(t),b+k*math.sin(t),2,9.6,t),(120,88,62),dk,3) for k in(-2.2,0,2.2)]; i.poly(rect(a,b,3.4,11.4,t),(186,146,98),dk,3); [i.line([(a-1.5*math.cos(t)-k*math.sin(t),b-1.5*math.sin(t)+k*math.cos(t)),(a+1.5*math.cos(t)-k*math.sin(t),b+1.5*math.sin(t)+k*math.cos(t))],(130,96,64),1) for k in[-5+n*.9 for n in range(12)]]
        i.line([(139,132),(140,150),(141.6,170)],(184,162,122),1.5*S); lines.append(([(138,126),(142,178)],2))
    # the low house, in the middle: the city goes over it and doesn't touch it
    x,y,t=mid_at(66); i.shade(rect(x,y,7.6,5.4,t),.5); i.poly(rect(x,y,8.4,6.2,t),(128,118,104),dk,4); i.poly(rect(x,y,7,4.8,t),(104,96,92),dk,3); [i.line([(x-3+k*1.2,y-2.2+k*.28),(x-3.6+k*1.2,y+2+k*.28)],(84,76,74),2) for k in range(6)]; i.poly(rect(x+2.4,y+.6,1.8,1.8,t),(46,40,42),dk,3); i.line([(x-5.4,y-3.6),(x-5.4,y+3)],(220,210,180),3); [i.line([(x-5.9,y-3+k*1),(x-4.9,y-3+k*1)],(190,70,56),3) for k in range(6)]
    # the basin, its pier, the smokehouse and the nets
    i.poly(rect(184,97.4,26,2.4,-.02),wood,dk,3); [i.line([(171.8+k*1.4,96.3),(171.8+k*1.4,98.6)],(112,82,56),1) for k in range(19)]; i.house(176,90.6,6,5,0,(122,98,74)); i.house(188,90,5,4.6,.06,(84,128,150)); spots+=[(176,91,7),(188,90,6),(184,97,15)]
    [i.line([(x,92),(x,88)],(104,76,52),3) for x in(198,202,206,210)]; i.line([(198,88.6),(210,88.6)],(226,214,180),3); [i.line([(198+k,88.6),(198.6+k,91)],(206,194,160),1) for k in range(12)]; spots.append((204,90,8)); i.dot(165,91,1,(70,64,62),dk,2); i.dot(165,91,.5,(244,160,60)); spots.append((165,91,4))
    home=[(169,105.4,.1),(182,103.6,-.04),(196,104,.05),(172,113.6,.06),(186,112.6,-.05),(200,113.4,.1),(190,119,.05)]
    if CITY: [barge(x,y,t,(132,96,68),ROOFS[n%7]) for n,(x,y,t) in enumerate(home)]; [man(*q) for q in((172,98,(170,80,70)),(178,97.6,(80,120,150)),(183,98,(200,160,90)),(191,97,(150,98,140)),(194,98,(110,140,92)))]
    else:
        [barge(x,y,t,(132,96,68),ROOFS[n]) for n,(x,y,t) in enumerate(home[:3])]
        for n,(x,s) in enumerate(((60,-1),(118,-1),(226,-1),(172,1))): a,b,t=rut(x,s); barge(a,b,t,(132,96,68),ROOFS[3+n])
        [man(*q) for q in((172,98,(170,80,70)),(183,98,(200,160,90)),(206,92,(80,120,150)),(163,92.6,(150,98,140)),(167.4,92,(110,140,92)))]
        a,b,t=rut(236,1); i.poly([(a+u*math.cos(t)-v*math.sin(t),b+u*math.sin(t)+v*math.cos(t)) for u,v in((-3,0),(-1.6,-1),(.6,-1.1),(2.6,-.3),(3.6,-1.1),(3.9,0),(3.6,1.1),(2.6,.3),(.6,1.1),(-1.6,1))],(72,86,104),(38,48,62),3); i.line([(a-2.2*math.cos(t),b-2.2*math.sin(t)),(a+1.6*math.cos(t),b+1.6*math.sin(t))],(112,128,146),3); [man(a+k,b-7+k*.3,c) for k,c in((-2,(200,160,90)),(.4,(170,80,70)))]
        for x,s in((97.4,-1),): pass
    # gates: between the ruts, and at the basin's mouth
    for x,y,t in((96,141,.1),(190,128.4,.05)): i.shade(rect(x,y,8,1.6,t),1); i.poly(rect(x,y,8,1.6,t),(122,88,62),dk,3); [i.poly(rect(x+s*3.9,y+s*.3,1.2,2.6,t),(150,142,130),dk,3) for s in(-1,1)]; i.dot(x+4.6,y-1.8,.8,brass,dk,2)
    # where the water ends: an old barge that never floated again
    a,b,t=rut(290,-1); q=rect(a,b,9,3,t+.12); i.shade(q,1.4); i.poly(q,(104,88,76),dk,3); [i.line([(a-3.6+k*1.5,b-2.4+k*.5),(a-4+k*1.5,b+.8+k*.5)],(70,58,50),2) for k in range(6)]; i.poly(rect(a-1,b-.2,3.6,2,t+.12),(60,50,48),dk,2)
    # ribs on the sand, and somebody waiting out at sea
    x,y=239,42; i.line([(x-6,y+1),(x+6,y-1)],(222,212,188),.9*S); [i.line(sm([(x-5+k*1.6,y+1-k*.26),(x-4.2+k*1.6,y-3-k*.1+abs(k-3)*.3)],6),(232,224,202),4) for k in range(7)]; [i.line([(x-5+k*1.6,y+1-k*.26),(x-5.6+k*1.6,y+4-abs(k-3)*.3)],(232,224,202),4) for k in range(7)]; i.dot(x+7.4,y-1.4,1.5,(226,218,196),dk,2); spots.append((x,y,9))
    q=[(133,20),(138,17.4),(146,16.6),(153,18.4),(157,20.4),(160.5,17.6),(161.4,21),(160.5,24.4),(157,21.8),(152,23.6),(145,24.4),(138,23)]; i.poly(rough(q,4,.2,2),(44,78,108,190)); i.dot(137,13.4,1,(226,240,244,160)); i.dot(135.6,11.6,1.3,(226,240,244,120))
    # travellers; the sign that says when it comes; scrap
    i.poly(rough(rect(186,222,42,9,.24),5,.7,4),(184,164,122,210)); i.dot(186,222,1,(70,64,62),dk,2); [i.line([(168+k*8,217+k*2),(172+k*8,222+k*2)],(150,128,92),2) for k in range(5)]; spots+=[(x,222+(x-186)*.24,7) for x in range(166,210,7)]
    for x,y in((146,196.6),(137,117.6)): i.line([(x+3,y),(x+3,y-4)],dk,5); i.dot(x+3,y-4,1,brass,dk,3); spots.append((x+3,y-2,3))
    x,y,a,b=HEAP; spots.append((x,y,a+2))
    for _ in range(90): r=math.sqrt(g.random())*.9; q=g.uniform(0,6.28); u,v=x+math.cos(q)*a*r,y+math.sin(q)*b*r; z=g.uniform(1,2.2); i.shade(rect(u,v,z,z*.7,q),.5); i.poly(rect(u,v,z,z*.7,q*3),g.choice((rust,iron,(132,126,122),(104,148,140))),dk,2)
    def free(x,y,z): return all(0<=x+a<W and 0<=y+b<H and at(x+a,y+b)==4 for a,b in((z,0),(-z,0),(0,z+.8),(0,-z-1.2))) and all(math.dist((x,y),q[:2])>q[2]+z for q in spots) and all(min(math.dist((x,y),p) for p in l[::3])>wd/2+z+.5 for l,wd in lines)
    def grow(n,f,r0,r1,box,test=None):
        k=0
        for _ in range(n*30):
            if k>=n: return
            x,y,z=g.uniform(box[0],box[2]),g.uniform(box[1],box[3]),g.uniform(r0,r1)
            if (test is None or test(x,y)) and free(x,y,z): f(x,y,z); spots.append((x,y,z*.6)); k+=1
    def leafy(x,y,z,cs=((124,136,80),(136,138,84),(112,126,76))): c=g.choice(cs); i.shade(ring(x,y,z*.8,9),z*1.5); i.poly(rough(ring(x,y,z,9),g.randrange(999),z*.16,2),mix(c,(30,46,24),.35)); i.poly(rough([(x+(u-x)*.78-z*.1,y+(v-y)*.78-z*.12) for u,v in ring(x,y,z,9)],g.randrange(999),z*.14,2),c)
    R1=lambda x,y,z:i.stone(x,y,z,g,(156,148,134)); J=lambda x,y,z:(i.shade(rect(x,y,z*2,z*1.2,z*9),.6),i.poly(rect(x,y,z*2,z*1.2,z*9),g.choice((rust,iron,(104,148,140))),dk,2)); wv=lambda x,y:math.sin(x*.09)+math.sin(y*.12+1)>.1
    def reed(x,y,z): [i.line([(x+o*.35,y),(x+o*.5+.2,y-2)],g.choice(((128,146,88),(150,156,96))),3) for o in(-2,-1,0,1,2)]
    grow(70,leafy,1,2.2,(4,60,W,120),wv); grow(60,leafy,1,2.1,(20,180,W,H),wv); grow(70,reed,.5,.9,(40,90,230,130)); grow(34,J,.3,1,(20,180,W,H)); grow(16,R1,1.2,2.4,(0,0,W,H)); grow(120,R1,.35,.9,(0,0,W,H)); k=0
    for _ in range(9000):
        x,y=g.uniform(0,W),g.uniform(0,H)
        if k>1000: break
        if at(x,y)!=4 or any(min(math.dist((x,y),p) for p in l[::6])<wd/2+.6 for l,wd in lines): continue
        k+=1; c=g.choice(((186,176,110),(170,166,98),(152,156,90))); [i.line([(x+o*.25,y),(x+o*.3+.1,y-.9)],c,1.6) for o in(-1,0,1)]
    return i
def draw():
    m,LV=paint(); m=Image.fromarray(np.clip(m,0,255).astype('uint8')); i=things(LV); m.paste((26,24,30),(0,0),i.s.resize((w,h),Image.LANCZOS).filter(ImageFilter.GaussianBlur(1.6)).point(lambda v:v*105//255)); t=i.i.resize((w,h),Image.LANCZOS); m.paste(t,(0,0),t)
    if CITY:
        x,y,a=mid_at(186); f=fort.fort(S).rotate(-(90+math.degrees(a)),expand=True,resample=Image.BICUBIC); x,y=int(x*S-f.width/2),int(y*S-f.height/2); sh=Image.new('L',m.size); sh.paste(f.getchannel('A').point(lambda v:v*150//255),(x+26,y+30)); m.paste((20,18,24),(0,0),sh.filter(ImageFilter.GaussianBlur(7))); m.paste(f,(x,y),f)
        st=Image.new('L',(w//4,h//4)); ds=ImageDraw.Draw(st); [ds.ellipse([(a-z)*2,(b-z)*2,(a+z)*2,(b+z)*2],fill=int(c)) for cx,cy,n,r,c in((176,151,10,4,120),(190,166,8,4,110),(146,131,12,3,130),(138,175,12,3,130)) for _ in range(n) for a,b,z in((cx+g.gauss(0,r),cy+g.gauss(0,r),g.uniform(1.4,3.6)),)]; m.paste((240,242,242),(0,0),st.filter(ImageFilter.GaussianBlur(5)).resize((w,h),Image.BICUBIC))
    return m
SITES=((184,84,'El apartadero','Donde viven. Siete gabarras'),(160,137,'El surco de arriba','Cuarenta y siete casillas hasta el otro'),(200,176,'El surco de abajo','Los dos, rectos y llenos de mar'),(124,52,'La torre de la compuerta','Abre y cierra dos veces al día'),(112,82,'El canal roto','Por aquí entra el mar'),(104,148,'El corte','Con compuerta. Une los dos surcos'),(150,160,'El puente de gabarras','Se aparta cuando viene la ciudad'),(66,122,'La casa baja','La ciudad le pasa por encima'),(224,206,'La cría','Entró por el canal y no sabe salir'),(146,30,'La madre','Se la oye de noche'),(252,50,'Las costillas','De otra que entró hace años'),(104,178,'La noria parada','Subía el agua al canal alto'),(76,226,'El canal alto','Seco. Se anda por dentro hasta La Cuna'),(276,184,'Donde se acaba el agua','Con una gabarra que no volvió a flotar'),(186,232,'El campo de los viajeros','Junto al camino'),(246,238,'La colina de hierro','Arriba se ven los dos surcos'))
DOTS=((30,84),(56,80),(80,76),(150,70),(214,64),(270,60),(262,110),(240,130),(30,196),(60,212),(116,226),(122,250),(178,252),(214,250),(276,224),(280,258))
if __name__=='__main__':
    m=draw(); len(sys.argv)>3 and m.save(sys.argv[3],quality=92)
    if sys.argv[2]!='-': R_.sheet(m.copy(),'Los surcos del mar',[q[:2] for q in SITES],((3,172,'A la orilla del golfo','lm'),(293,236,'A la curva','rm'),(150,264,'A La Cuna','mm'),(60,24,'El golfo','mm')),[q[2:] for q in SITES],DOTS,0,880,112).save(sys.argv[2],quality=86)
