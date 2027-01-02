"""La orilla del golfo: python tools/planos/zonas/golfo.py <full | dry | pools | baths> <sheet.jpg | -> [<clean.jpg>]
292 x 425 squares, between the stone road and the steel lands, the pass to the city of earth in the south. The walking city stops here to drink one day in four: it drinks a whole cove, and the village goes down to its bottom with baskets.
full: the city is away. dry: it is here and the cove is empty. pools: as dry, with the pools that cool its water. baths: it never comes back, and the cove's own steps are the village's baths. rock: only the mountain, cut for the strip between this zone and the old road (base/sierra-golfo.jpg)."""
import sys,os; sys.path[:0]=[os.path.dirname(os.path.abspath(__file__)),os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')]
from trazos import *
from trazos import rough,rect
import numpy as np, risco as R_, rodadas_nueva as N, llanos, fort
far=llanos.far; W,H=292,425; w,h=W*S,H*S; N.W,N.H,N.w,N.h=W,H,w,h; R_.w,R_.h=w,h; V,soft,nz,mask,along,below=N.V,N.soft,N.nz,N.mask,N.along,N.below
MODE=sys.argv[1] if len(sys.argv)>1 else 'dry'; DRY=MODE in('dry','pools'); BATHS=MODE=='baths'; POND=MODE in('pools','baths')
Yp,Xp=np.mgrid[0:h,0:w].astype('float32')/S; fine=nz(.35,1)-.5; mid=nz(2.4,2)-.5; big=nz(11,3)-.5; wide=nz(30,4)-.5
COAST=[(-9,21),(0,22),(20,25),(44,27),(64,24),(84,21),(100,23),(110,31),(117,42),(125,49),(136,48),(139,62),(144,80),(156,97),(174,109),(193,111),(208,104),(217,95),(222,86),(236,92),(252,105),(268,118),(284,127),(301,133)]
COVE=[(136,48),(139,62),(144,80),(156,97),(174,109),(193,111),(208,104),(217,95),(222,86),(206,71),(184,58),(158,49)]
WALL=[(136,48),(158,49),(184,58),(206,71),(222,86)]; GATE=(184,58)
FLOOR=[(-20,-20),(312,-20),(312,272),(270,281),(240,272),(214,285),(186,274),(160,287),(132,276),(112,287),(99,304),(97,320),(104,328),(105,340),(98,348),(90,362),(92,386),(85,408),(81,425),(81,445),(66,445),(66,425),(62,408),(66,384),(60,360),(67,332),(62,306),(70,284),(60,262),(46,240),(36,214),(28,186),(24,158),(29,132),(39,107),(61,57),(52,46),(30,43),(0,43),(-20,43)]
ROUTE=[(-24,80),(8,74),(30,75),(50,82),(100,111),(154,140),(192,157),(230,171),(264,181),(304,192)]
TIERS=(6,11.8,17.5); PARTS=((-2.75,-1.7,-.75,.25,1.15,2.1),(-2.3,-.3,.8,2.6),(-1.2,1.7)); FALLS=((-2.2,.7,1.7,2.8),(-1.2,.3,1.5),(.9,2.5)); al_=lambda e:e
HILL=[(66,37),(80,31),(97,33),(106,41),(107,52),(98,59),(80,60),(67,54),(62,45)]
POOLS=[(123,92,6.4),(117,82,5.6),(126,73,6),(119,64,5),(124.6,56,3.6)]
WAYS=[([(-3,30.3),(14,33),(34,36),(52,38),(64,46),(80,47)],2),([(92,48),(104,55),(110,68),(106,86),(96,112),(86,138),(80,160),(78,190),(86,222),(88,250),(84,290),(78,330),(80,372),(75,402),(74,428)],2),([(80,162),(108,178),(150,192),(196,206),(240,220),(295,236)],2),([(104,55),(118,50.6),(134,50)],1.4),([(232,206),(226,214)],1.3),([(81,184),(70,190),(62,200)],1.3),([(89,128),(72,134),(54,138),(36,138)],1.2),([(224,90),(232,104),(242,122),(243,140)],1.3)]
HUTS=[(73,42,7,5,.1),(74,52,6,5,-.1),(84,37,6,5,0),(95,38.6,6.4,5,.15),(99,48,6,5,1.5),(86,55,6.4,5,.05)]; INN=(88,43.6)
def dist(k): d=far(np.asarray(Image.fromarray((k*255).astype('uint8')).resize((w//4,h//4)))>127); return np.asarray(Image.fromarray(d.astype('float32')).resize((w,h),Image.BICUBIC))*4/S
def paint():
    m=np.zeros((h,w,3),'float32'); blend=lambda a,b,t:V(*a)*(1-t[...,None])+V(*b)*t[...,None]; LV=np.full((h,w),4.,'float32')
    def lay(k,c,g=.15): k=np.asarray(k,'float32')[...,None]; c=c if isinstance(c,np.ndarray) and c.ndim==3 else V(*c)*(1+fine*g+mid*g*.5)[...,None]; m[:]=m*(1-k)+c*k
    blur=lambda k,r:np.asarray(Image.fromarray((np.asarray(k)*255).astype('uint8')).filter(ImageFilter.GaussianBlur(r))).astype('float32')/255
    # dry grass as on the stone road; grey gravel with rust towards the steel lands; greener up the pass
    a=blend((150,146,86),(138,152,84),soft((nz(12,7)-.42)*4)); b=blend((156,148,126),(140,134,112),soft((nz(13,5)-.42)*4)); c=blend((116,130,84),(126,124,92),soft((nz(9,8)-.42)*4)); t=soft((Xp-170+wide*60+big*20)/90)[...,None]; u=soft((Yp-262+big*24)/50)[...,None]; gr=(a*(1-t)+b*t)*(1-u)+c*u
    sw=nz(46,21,26)*4+nz(20,22,12)*1.5; gy,gx=np.gradient(sw,1/S); lay(np.ones((h,w)),gr*(np.clip(1+(gx*.5+gy*.9)*.7,.84,1.14)*(1+fine*.16+mid*.1))[...,None]); lay(t[...,0]*soft((nz(4,31)-.64)*8)*.3,(168,112,78))
    cm=mask(sm(COVE,1) if 0 else COVE_); c_=sm(COAST,20); sea=mask(c_+[(301,-9),(-9,-9)])|cm; cm=cm&sea; open_=sea&~cm; dl=dist(~sea); dc=dist(~cm); inl=dist(sea)
    wat=lambda d:blend((108,160,184),(66,112,150),soft((d-4)/14))*(1+soft((nz(9,13,.7)-.64)*9)*.2+fine*.05)[...,None]
    lay(blur(sea,1),wat(dl)); lay(sea*(soft(1-np.abs(dl-1.2)/.6))*.7,(226,238,240)); lay((~sea)*soft((6-inl+mid*3)/2.5)*.95,(214,198,154)); lay((~sea)*soft((1.1-inl)*2)*.7,(196,184,146)); LV=np.where(sea|(inl<3),98,LV)
    # the cove's rim: cut in steps, with the mark the water leaves
    if DRY:
        f=blend((190,172,128),(122,120,96),soft((dc-3+mid*3)/13)); f=f*(1-soft((dc-15+big*6)/8)[...,None]*.35); rip=np.sin(dc*3.1+mid*3+big*5)*.06; lay(blur(cm,1),f*(1+fine*.2+rip)[...,None]); lay(cm*soft(1-np.abs(dc-2.4)/.5)*.6,(104,98,74)); lay(cm*soft((3-np.abs(dc-6))/2)*soft((nz(2,51,1.4)-.56)*9)*.7,(86,112,70))
        pu=cm*soft((nz(4.5,52)-.66)*14)*(dc>4); lay(pu,(104,150,160)); lay(pu*soft((nz(1.2,12)-.7)*8),(190,216,220))
        q=np.hypot((Xp-180)/9,(Yp-91)/6.4)+mid*.2+big*.3; lay(cm*soft((1.3-q)*4)*.7,(92,92,78)); lay(cm*soft((1-q)*6),(66,112,134))                    # the one pool that never drains
        for n,t_ in enumerate(TIERS):                                       # three steps of rock, each darker: twelve metres in the middle
            e=dc+mid*1.1+big*.9-t_; lay(cm*soft(e*2)*.3,(58,62,60)); ny,nx=np.gradient(dc,1/S); lit=np.clip(.62-ny*.34-nx*.2,.2,1); face=cm*soft(e*3)*soft((2.5-e)*3); lay(face,blend((74,68,64),(176,164,140),lit)*(1+fine*.35+np.sin(al_(e)*2.6)*.06)[...,None]); lay(cm*soft(1-np.abs(e+.2)/.35),(214,200,160)); lay(cm*soft((e-2.3)*2)*soft((4.6-e)/2)*soft(.9-lit)*.9,(34,36,38))
        LV=np.where(cm,96,LV)
    else: lay(blur(cm,1)*.55,blend((136,186,190),(78,134,158),soft((dc-3)/14))); [lay(cm*soft((dc+mid*1.1+big*.9-t_)*1.4)*.3,(24,62,98)) for t_ in TIERS]; q=np.hypot((Xp-180)/9,(Yp-91)/6.4)+mid*.2+big*.3; lay(cm*soft((1-q)*3)*.5,(46,88,118))
    if BATHS:                                                              # each step has its wall and its own water: it burns at the top and cools as it spills down; the middle stays deep and cold
        an=np.arctan2(Yp-81,(Xp-178)*.72); lev=(0,)+TIERS; cols=((150,222,212),(112,202,202),(62,144,170)); ds=dc+(wide*1.2)
        for n in range(3):
            k=cm*(ds>lev[n]+(.9 if n==0 else .7))*(ds<lev[n+1]-.6); part=np.zeros((h,w),'float32')
            for t_ in PARTS[n]: dx,dy=math.cos(t_)/.72,math.sin(t_); L=math.hypot(dx,dy); u=(Xp-178)*dx/L+(Yp-81)*dy/L; v=np.abs(-(Xp-178)*dy/L+(Yp-81)*dx/L); part=np.maximum(part,(u>0)*soft((.75-v)*3))
            lay(k,V(*cols[n])*(1+fine*.06+soft((nz(4,71+n,.8)-.62)*9)*.16)[...,None]); lay(k*part,(214,204,182)); lay(k*soft(1-np.abs(ds-lev[n]-1.3)/.5)*.6,(236,250,246))
        for n,t_ in enumerate((0.9,)+TIERS): e=np.abs(ds-t_); lay(cm*soft((1.1-e)*2),(150,140,122)); lay(cm*soft((.75-e)*3),(220,210,188)); n and [lay(cm*soft((.8-np.abs(an-a_)*(26-t_))*3)*(ds>t_-.5)*(ds<t_+2.3)*(.75+.25*np.sin(an*190)),(240,250,250)) for a_ in FALLS[n-1]]
        LV=np.where(cm,95,LV)
    # the city's road
    d,sd,al=along(sm(ROUTE,26)); wob=mid*1.1; k_=.34 if BATHS else 1.; lay(soft((28.4-d+wob)/2.4)*.95*(.25 if BATHS else 1)*(~sea),blend((146,132,106),(130,116,94),soft((nz(7,9)-.4)*3)))
    r=np.abs(np.abs(sd)-23.4); q=soft((3.1-r)*2.2)*(~sea)*(.5 if BATHS else 1); lay(q,(112,116,76) if BATHS else (104,88,72)); lay(q*soft(np.sin(al*4.6)*3)*(r<2.7),(96,104,68) if BATHS else (70,58,50)); BATHS or lay(soft(1-np.abs(r-3.1)/.35)*.6,(150,132,106))
    pu=soft((nz(3.2,11)-.72)*12)*soft((3-r)*2)*(Xp>62)*(~sea); lay(pu,(74,104,116)); lay(soft((nz(1.4,12)-.8)*9)*pu,(150,176,184)); LV=np.where((d<28)&(LV==4),5 if BATHS else 97,LV)
    # where its hot water runs back: a scalded gully, or the village's pools
    gu,_,ga=along(sm([(127,97),(120,86),(125,74),(119,64),(125,54),(124,47)],14)); lay(soft((9+big*6-gu)/5)*.75*(.3 if POND else 1)*(~sea),(196,184,160)); LV=np.where((gu<7)&(LV==4),97,LV); q=np.hypot(Xp-122,(Yp-42)*1.2)
    if not POND:
        lay(soft((2.6+mid*1.4-gu)*2)*(~sea),(120,92,74)); lay(soft((1.5+mid-gu)*2)*(~sea),(150,190,186) if DRY else (110,104,92)); lay(sea*(~cm)*soft((15-q+big*9)/8)*.62,(196,196,168)); lay(sea*(~cm)*soft((8-q+big*6)/6)*.5,(222,214,180))
    for x,y,r_ in POOLS if POND else []:
        q=np.hypot(Xp-x,(Yp-y)*1.12)+mid*.9; lay(soft((r_+1.5-q)*2),(164,156,142)); lay(soft((r_+.5-q)*2),(206,198,180)); lay(soft((r_-q)*2),blend((120,206,200),(74,160,170),soft((r_-q)/4))); lay(soft(1-np.abs(q-r_+.9)/.4)*.5,(228,246,240)); LV=np.where(q<r_+2.4,97,LV)
    # the village's rise, one level
    k=mask(rough(HILL,3,.6)); b=below(k); wall=(b>0)&(b<2.4)&(~sea); lay((b>=2.4)&(b<5),m*(1-.4*soft(1-(b-2.4)/2.6))[...,None]); lay(wall,blend((158,150,134),(86,80,70),soft(b/2.4))*(1+fine*.3)[...,None]); lay(k,blend((150,160,92),(136,152,84),soft((nz(4,13)-.4)*3))*(1+fine*.2)[...,None]); e=np.asarray(Image.fromarray((k*255).astype('uint8')).filter(ImageFilter.MinFilter(9)))>0; lay(k&~e,(206,198,170)); LV=np.where(k,7,np.where(wall,97,LV)); q=np.hypot((Xp-88)/11,(Yp-47.6)/5)+mid*.2; lay(soft((1-q)*4)*.9,(184,166,128))
    # the mountains, nobody's (as in Las rodadas)
    fm=mask(FLOOR); cell=4; fa=np.asarray(Image.fromarray((fm*255).astype('uint8')).resize((w//cell,h//cell)))>127; df=Image.fromarray(far(fa).astype('float32')); dd=np.asarray(df.resize((w//20,h//20),Image.BOX).resize((w,h),Image.BICUBIC))*cell/S; dn=np.asarray(df.resize((w,h),Image.BILINEAR))*cell/S; dd=np.where(dn<4,dn+(dd-dn)*soft((dn-1)/3),dd)
    d0=dd+(mid*2.2+big*2+(nz(5,14)-.5)*3)*soft(dd/1.5+.4); rocky=~fm&(d0>.1); rocky=np.asarray(Image.fromarray((rocky*255).astype('uint8')).resize((w//6,h//6)).filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.MinFilter(3)).resize((w,h),Image.BICUBIC).filter(ImageFilter.GaussianBlur(3))).astype('float32'); rocky=(rocky+mid*40+fine*30>128)
    ridge=1-np.abs(nz(22,15)*2-1); M=3+np.clip(d0,0,5)*1.5+np.clip(d0-3,0,26)*(.22+.5*ridge)+(nz(9,16)-.5)*5*soft(d0/8)+(nz(3.4,17)-.5)*2.6*soft(d0/5)+(nz(1.1,18)-.5)*.9+(1-np.abs(nz(8,19)*2-1))*4*soft(d0/10); gy,gx=np.gradient(M*1.25,1/S); sh=np.clip(.44+(gx*.62+gy*.62+.5)/np.sqrt(gx*gx+gy*gy+1)*.6,.2,1.25); rk=blend((132,124,106),(110,106,106),soft((M-6)/9))*sh[...,None]+np.clip(.6-sh,0,1)[...,None]*V(4,8,20)
    f=Image.fromarray((rocky*255).astype('uint8')); bl=np.asarray(f.filter(ImageFilter.GaussianBlur(13))).astype('float32')/255; off=np.pad(bl,((11,0),(11,0)),'edge')[:h,:w]; m[:]=m*(1-.6*off*(1-rocky))[...,None]; a=np.asarray(f.filter(ImageFilter.GaussianBlur(1))).astype('float32')[...,None]/255; m[:]=m*(1-a)+rk*a; LV=np.where(rocky,99,LV)
    k=(Xp<72)&(Yp<125); t=(d<29)&k&rocky; lay(t,V(66,60,58)*np.ones((h,w,1))); t=(d<27)&k&rocky; lay(t,blend((40,36,40),(26,24,30),soft(d/20))); lay(t&(d<.55)&(np.sin(al*.62)>0),(196,44,40)); lay(t&(np.abs(d-23.4)<2.6)&(np.sin(al*4.6)>0),(54,48,50))
    return m,LV
COVE_=sm(COVE[:9],20)+sm(WALL[::-1],20)
STEAM=[]
def things(LV):
    i=R_.Ink(); g=random.Random(9); at=lambda x,y:LV[min(h-1,max(0,int(y*S))),min(w-1,max(0,int(x*S)))]; dk=(54,46,44); iron=(116,108,104); wood=(150,104,66); lines=[]; spots=[]
    for p,wd in WAYS:
        l=sm(p,90); [i.dot(x,y,wd/2+.22,(122,100,70)) for x,y in l[::2]]; [i.dot(x+g.uniform(-.1,.1),y+g.uniform(-.1,.1),wd/2,(182,154,108)) for x,y in l[::2]]; lines.append((l,wd))
    def boat(x,y,t,c=(178,130,84),L=1.7): f=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t)); q=[f(-L,-.5),f(0,-.8),f(L*.7,-.5),f(L*1.1,0),f(L*.7,.5),f(0,.8),f(-L,.5)]; i.shade(q,.8); i.poly(q,c,dk,2); i.poly([(x+(a-x)*.66,y+(b-y)*.6) for a,b in q],mix(c,(50,36,26),.45)); i.line([f(-.3,-.6),f(-.3,.6)],mix(c,(250,220,170),.3),2)
    def man(x,y,c,basket=0): i.dot(x,y,.5,c,dk,1); i.dot(x-.06,y-.06,.24,(226,186,148)); basket and i.dot(x+.6,y+.3,.42,(206,166,100),dk,1)
    def puff(x,y,r,a=150): STEAM.extend((x+g.uniform(-r,r)*.7,y+g.uniform(-r,r)*.6,r*g.uniform(.3,.62),a) for _ in range(6))
    # the city's iron door over the tunnel
    t=.48; q=rect(51,83,4.4,57,t); i.shade(q,2); i.poly(q,(126,120,118),dk,4); [i.poly(rect(51-math.sin(t)*k*2.7,83+math.cos(t)*k*2.7,4,.7,t),(88,80,80)) for k in range(-10,11)]
    # the wall that shuts the cove, and its gate
    wl=sm(WALL,24); gap=lambda p:math.dist(p,GATE)<4.6; wc=(168,160,148)
    for part in([p for p in wl if p[0]<GATE[0] and not gap(p)],[p for p in wl if p[0]>GATE[0] and not gap(p)]): i.shade([(a,b) for a,b in part]+[(a,b+2) for a,b in part[::-1]],2); i.line(part,dk,4.2*S); i.line(part,wc,3.5*S); i.line(part,mix(wc,(250,244,226),.35),1.5*S); [i.line([(a-math.sin(t)*1.7,b+math.cos(t)*1.7),(a+math.sin(t)*1.7,b-math.cos(t)*1.7)],mix(wc,(70,62,56),.4),1) for (a,b),t in every(part,2.6)]
    gt=math.atan2(71-49,206-158)
    for s_ in(-1,1): a,b=GATE[0]+math.cos(gt)*5.6*s_,GATE[1]+math.sin(gt)*5.6*s_; i.shade(rect(a,b,5,6.4,gt),3); i.poly(rect(a,b,5,6.4,gt),(138,130,124),dk,3); i.dot(a,b,1.5,(150,100,66),dk,2); i.dot(a,b,.6,(90,82,78),dk,1)
    if not DRY and BATHS: i.poly(rect(*GATE,7,1.6,gt),(120,92,78),dk,3)
    elif DRY: i.poly(rect(*GATE,7,1.6,gt),(120,92,78),dk,3); [i.line([(GATE[0]+k-.5,GATE[1]+k*.42-.8),(GATE[0]+k-.5,GATE[1]+k*.42+.8)],(80,62,56),2) for k in(-2,-1,0,1,2)]; [i.line([(GATE[0]+k,GATE[1]+k*.42+1.4),(GATE[0]+k+g.uniform(-1,0),GATE[1]+k*.42+4+g.random()*2)],(190,222,228,210),2) for k in(-2.4,-.6,1.7)]
    else: [i.line([(GATE[0]-3+k*1.2,GATE[1]-2-abs(k-2)*.2),(GATE[0]-4+k*1.2,GATE[1]+5)],(214,234,238,190),2) for k in range(5)]; i.poly(rect(GATE[0]-4.6,GATE[1]-5.4,7,1.4,gt),(120,92,78),dk,2)
    # what lies at the bottom
    lo=lambda c:c if DRY else tuple(int(v*.45+u*.55) for v,u in zip(c,(84,136,156)))+(210,)
    [i.poly(rough(ring(a,b,z,8),int(a*3+b),z*.16,2),lo(mix((150,142,124),(112,104,92),q_)),lo(dk),2) for a,b,z,q_ in(() if BATHS else ((177,72.6,1.9,.3),(181,72,2.3,.6),(184.8,75,1.9,.2)))]; i.poly(rough([(178.4,77),(178.8,74.6),(180.6,73.6),(182.6,74.6),(183,78.2)],6,.2,2),lo((24,22,28)),lo(dk),3)               # the cave in the lowest wall
    for x,y,t in((169.6,78,.62),(185,84.4,.38)): q=[(x+a*math.cos(t)-b*math.sin(t),y+a*math.sin(t)+b*math.cos(t)) for a,b in((-5,-1.5),(0,-2.1),(4,-1.3),(6,0),(4,1.3),(0,2.1),(-5,1.5))]; i.poly(q,lo((104,80,60)),lo(dk),2); [i.line([(x+a*math.cos(t)-b*math.sin(t),y+a*math.sin(t)+b*math.cos(t)) for b in(-1.8,1.8)],lo((70,54,42)),2) for a in(-3,-1.4,.2,1.8,3.2)]
    for k in range(0 if BATHS else 6): i.poly(rect(149+k*1.5,66+k*.9,.8,2.6,.5),lo((120,92,66)),lo(dk),1)                                                         # the old pier, from before the wall
    for _ in range(46 if DRY else 0): x,y=g.uniform(140,218),g.uniform(56,110); at(x,y)==(96 if DRY else 98) and i.stone(x,y,g.uniform(.4,1.2),g,lo((140,134,116)))
    for a0,b0 in((147.4,86),(153,82.4),(158.6,79.4)): [i.poly(rect(a0+k*1.05,b0-k*.62,1,3,-.53),mix((196,182,150),(150,138,116),k/5),dk,1) for k in range(5 if a0<150 else 4 if DRY else 0)]                                                              # steps down, from the village's side
    # the village
    roofs=((156,92,66),(120,112,106),(140,104,70),(112,122,128))
    for n,(x,y,a,b,t) in enumerate(HUTS): i.house(x,y,a,b,t,roofs[n%4]); spots.append((x,y,6))
    x,y=INN; i.dot(x,49.4,.9,(150,144,134),dk,2); i.dot(x,49.4,.45,(84,132,150)); i.house(x+(1 if BATHS else 0),y-.8 if 0 else y,9 if not BATHS else 11,5.4 if not BATHS else 6.4,0,(168,76,58)); [i.poly(rect(x-8+k*3.2,53.2-abs(k-2)*.3,2,1.4,.1*k),c,dk,1) for k,c in((0,(196,150,70)),(4,(76,130,124)))]; spots+=[(88,48,14)]
    if BATHS: i.house(138.4,76,7,12,-.28,(118,140,140)); i.house(108,74,0.1+6,5,.2,(168,120,76)); [i.poly(rect(142.6+k*1.1,70.6+k*3.4,1.4,2.2,-.28),c,dk,1) for k,c in enumerate(((226,214,186),(200,90,76),(226,214,186),(86,130,160)))]; spots+=[(138,76,11),(108,74,6)]
    # its pier and boats, the shed
    i.poly(rect(90,16,2,13),(160,118,76),dk,2); [i.line([(89,11+k*1.5),(91,11+k*1.5)],(104,74,50),1) for k in range(8)]; i.poly(rect(90,10.4,8,1.8),(160,118,76),dk,2); [boat(x,y,t,c) for x,y,t,c in((84,16,1.4,(178,130,84)),(95.6,15,1.7,(120,140,150)),(96,8,.2,(176,84,66)))]
    i.house(44,32.4 if 0 else 41,8,5,.05,(122,98,74)); [boat(x,y,t) for x,y,t in((36,30,.3),(41,30.6,.1))]; spots.append((44,41,7)); [i.line([(x,31.4),(x,28.6)],(104,76,52),2) for x in(52,55,58,61)]; i.line([(52,29),(61,29)],(220,206,170),1)
    # the bollards it drinks from: five iron heads along the cove's edge
    HEADS=[(151,105),(161,111.6),(171,116),(182,118),(193,118.4)]
    for x,y in HEADS: i.shade(ring(x,y,1.5,10),1.6); i.dot(x,y,1.6,(132,92,72),dk,3); i.dot(x,y,.8,(86,78,76),dk,2); i.line([(x-2.2,y+.2),(x+2.2,y-.2)],(108,98,94),4)
    i.shade(rect(125.6,94.6,5,4,.5),1.4); i.poly(rect(125.6,94.6,5,4,.5),(132,92,72),dk,3)                                                                    # where its hot water comes out
    # the small way under the road, for when the city is going by
    for x,y,t in((243,142.6,0),(232,204,0)): i.poly(rough(ring(x,y,2.5,10),int(x),.3,2),(150,142,128),dk,2); i.poly(rect(x,y+.3,2.6,2.2),(34,32,36),dk,2); [i.line([(x+k*.7,y-.8),(x+k*.7,y+1.4)],(132,122,112),2) for k in(-1,0,1)]
    # travellers; the two goliats' fire; the baskets' beach
    i.poly(rough(rect(146,203,42,9,.28),5,.7,4),(182,162,118,200)); i.dot(146,203,1,(70,64,62),dk,2); [i.line([(128+k*8,197+k*2.2),(132+k*8,202+k*2.2)],(150,128,92),2) for k in range(5)]; spots+=[(x,203+(x-146)*.28,7) for x in range(126,170,7)]
    # the house that got off: a slice of the city, with its tin roof, its number and a bell on a post
    x,y=55,204; i.shade(rect(x,y,9,6,.1),2.4); i.poly(rect(x,y,9,6,.1),(104,148,140),dk,4); [i.line([(x-4+k,y-3.1+k*.1),(x-4.5+k,y+2.8+k*.1)],(78,116,110),2) for k in range(9)]; i.poly(rect(x-6.6,y+.6,4,3.4,.1),(184,120,70),dk,3); i.dot(x+2.4,y-1,.9,(96,86,82),dk,2); [i.dot(x+2.6+k*.5,y-2.4-k*1.2,.5+k*.25,(236,236,236,130-k*30)) for k in range(3)]; [i.dot(x+a,y+b,.45,(132,92,72),dk,1) for a,b in((-4.4,-3.4),(4.6,-2.4),(4,3.6))]
    for k in range(3): i.poly(rect(x-4+k*4.4,y+9,3.6,5,.1),(122,96,66),dk,1); [i.dot(x-5+k*4.4+a*1,y+7.6+b*1.4,.34,(120,160,78)) for a in range(3) for b in range(3)]
    i.line([(x+8,y-3),(x+8,y-6)],dk,5); i.dot(x+8,y-6,.7,(214,176,84),dk,2); spots.extend([(x,y,9),(x,y+9,9)])
    # the crack in the western wall, that gives on the tunnel
    x,y=31,136; [i.stone(x+a,y+b,z,g,(128,122,114)) for a,b,z in((-3,-3.4,2),(1.6,-4,1.7),(-3.4,3,1.8),(2,3.6,1.4),(5,2.6,.8))]; i.poly(rough([(x-6,y-1.4),(x-1,y-2.2),(x+3,y-.8),(x+3.4,y+1),(x-1,y+1.8),(x-6,y+.6)],8,.25,2),(24,22,28),dk,3); spots.append((x,y,7))
    # a stone for each goliat who has gone out; the last place in the row is empty
    i.dot(68,352,3,(150,138,104,120))
    for k in range(8): x,y=65.6+(k%2)*3.4,340+k*3.1; i.stone(x,y,1.15,g,(166,160,148)); k!=3 and i.stone(x-.1,y-.4,.7,g,(186,178,164)); i.line([(x-.3,y-.5),(x+.2,y-.3)],(190,110,70),2)
    i.dot(65.8,365.4,1.1,(118,102,74)); spots.append((67,346,6)); spots.append((67,358,7))
    x,y=97,334; i.shade(rect(x,y,3.4,11),2); i.poly(rough(rect(x,y,3.4,11),4,.25,2),(150,144,134),dk,3); i.poly(rough(rect(x+1.9,y,1.5,11.4),5,.25,2),(120,114,108),dk,2); i.poly(rect(x-2.6,y+4,1.4,1.4),(176,170,156),dk,2); spots.append((x,y,8))   # a bench to a goliat's measure, with a step for everybody else
    [i.poly(rect(124.4,51+k*.8-1.4,7,.7,.06),(160,118,76),dk,1) for k in range(4)]; i.poly(rect(124.4,51,7.4,3,-.06),(160,118,76),dk,2); [i.line([(121.4+k,49.6),(121.4+k,52.3)],(110,80,54),1) for k in range(7)]
    x,y=100,262; i.dot(x,y,3.6,(150,138,104)); [i.stone(x+math.cos(a)*1.3,y+math.sin(a)*1.3,.4,g) for a in(0,1,2,3,4,5)]; i.dot(x,y,.7,(244,160,60)); [(i.dot(a,b,1.15,(150,144,138),dk,2),i.dot(a-.1,b-.1,.6,(118,110,106))) for a,b in((97.2,260.8),(102.6,263.6))]; i.poly(rect(104,258.6,3.4,2.2,.5),(132,110,84),dk,2); spots.append((x,y,8))
    for k in range(7): x,y=250+k*5.2,110.6+k*3.3; i.line([(x,y),(x+1,y-2)],(104,76,52),3); i.dot(x+1.6,y-1.4,.9,(196,156,96),dk,2)
    # the east: what the city has let fall. A hose sixty paces long, and things live in it; a tank split in two
    p=sm([(198,244),(214,236),(230,246),(246,258),(262,250),(276,258),(286,252)],30); i.shade(p+[(a,b+3) for a,b in p[::-1]],1.6); i.line(p,dk,4.4*S); i.line(p,(96,84,78),3.7*S); i.line([(a-.4,b-.7) for a,b in p],(130,116,106),1.1*S); [i.line([(a-math.sin(t)*1.9,b+math.cos(t)*1.9),(a+math.sin(t)*1.9,b-math.cos(t)*1.9)],(146,100,68),3) for (a,b),t in every(p,3)]
    for a,b in(p[0],p[-1]): i.dot(a,b,2.1,(146,100,68),dk,3); i.dot(a,b,1.4,(34,30,34))
    i.poly(rough(ring(230,246,1.9,8),3,.4,2),(34,30,34),dk,2); spots+=[(a,b,5) for a,b in p[::12]]
    for x,y,t in((266,135,.5),(274,141,1)): i.shade(rect(x,y,8,7,t),2.4); i.poly(rect(x,y,8,7,t),(150,98,66),dk,4); i.poly(rect(x,y,6.4,5.4,t),(88,70,62),dk,2)
    spots+=[(270,138,11)]
    for _ in range(16): x,y=g.uniform(206,288),g.uniform(206,268); at(x,y)==4 and i.poly(rect(x,y,g.uniform(.8,2.4),g.uniform(.5,1.2),g.uniform(0,3)),g.choice(((150,98,66),(120,110,106))),dk,1)
    if BATHS:                                                              # the old boiler and the pump the city left them
        i.shade(rect(129,95,9,6,.5),3); i.poly(rect(129,95,9,6,.5),(138,92,68),dk,4); i.dot(127,94,1.7,(250,160,66),dk,2); [i.line([(133,97),(141,97),(150,92.6)],c,z) for c,z in((dk,8),((150,138,130),5))]; i.dot(150,92.6,1.1,(132,92,72),dk,2); i.line([(150.6,92.2),(153,90.8)],(226,248,244),9); spots.append((130,95,8))
        for n,a in enumerate((-2.9,-2.4,-2,-1.3,-.9,-.4,0,.5,.9,1.5,1.9,2.4,2.9)):                                  # the hot step smokes, and everywhere people are in the water
            for m_,z in((44,3.4),(31,0),(22,0)):
                x,y=178+math.cos(a+m_)*.01+math.cos(a)*m_*.86,81+math.sin(a)*m_*.56
                if at(x,y)==95: z and puff(x,y,z*.9,110); [man(x+g.uniform(-2,2),y+g.uniform(-1,1),(226,186,148)) for _ in range(g.choice((0,1,2)))]
    if POND:
        for (a,b,r),(c,d_,s_) in zip(POOLS,POOLS[1:]): e=math.atan2(d_-b,c-a); i.line([(a+math.cos(e)*r,b+math.sin(e)*r),(c-math.cos(e)*s_,d_-math.sin(e)*s_)],(214,206,188),12); i.line([(a+math.cos(e)*r*.9,b+math.sin(e)*r*.9),(c-math.cos(e)*s_*.9,d_-math.sin(e)*s_*.9)],(130,206,204),6)
        for x,y,r in POOLS: puff(x,y-.6,r*.8,70 if BATHS else 100); [man(x+math.cos(a)*r*.55,y+math.sin(a)*r*.5,(226,186,148)) for a in(g.uniform(0,6) for _ in range(2))]
        [man(g.uniform(106,114),g.uniform(56,90),g.choice(((170,80,70),(80,120,150),(200,160,90)))) for _ in range(7)]
    def free(x,y,z): return all(0<=x+a<W and 0<=y+b<H and at(x+a,y+b) in(4,5) for a,b in((z,0),(-z,0),(0,z+.8),(0,-z-1.2))) and all(math.dist((x,y),q[:2])>q[2]+z for q in spots) and all(min(math.dist((x,y),p) for p in l[::4])>wd/2+z+.5 for l,wd in lines) and not(112<x<146 and 46<y<110)
    def grow(n,f,r0,r1,box,test=None):
        k=0
        for _ in range(n*30):
            if k>=n: return
            x,y,z=g.uniform(box[0],box[2]),g.uniform(box[1],box[3]),g.uniform(r0,r1)
            if (test is None or test(x,y)) and free(x,y,z): f(x,y,z); spots.append((x,y,z*.6)); k+=1
    def leafy(x,y,z,cs=((112,136,72),(128,142,76),(98,126,70))): c=g.choice(cs); i.shade(ring(x,y,z*.8,9),z*1.5); i.poly(rough(ring(x,y,z,9),g.randrange(999),z*.16,2),mix(c,(30,46,24),.35)); i.poly(rough([(x+(u-x)*.78-z*.1,y+(v-y)*.78-z*.12) for u,v in ring(x,y,z,9)],g.randrange(999),z*.14,2),c)
    dead=lambda x,y,z:leafy(x,y,z,((150,140,104),(138,128,96))); P_=lambda x,y,z:i.pine(x,y,z,g); R1=lambda x,y,z:i.stone(x,y,z,g,(158,150,136))
    grow(70,leafy,1.2,2.6,(30,110,150,280),lambda x,y:math.sin(x*.11)+math.sin(y*.1+1)>-.3); grow(26,leafy,1.1,2.1,(100,150,230,270)); grow(10,leafy,1,1.7,(4,26,64,46)); grow(60,P_,1.2,2.2,(56,250,104,424)); grow(22,dead,.9,1.7,(190,90,290,275)); grow(14,R1,1.2,2.4,(0,0,W,H)); grow(120,R1,.35,1,(0,0,W,H))
    if BATHS: grow(46,leafy,.8,1.5,(62,70,290,215),lambda x,y:at(x,y)==5)
    k=0
    for _ in range(9000):
        x,y=g.uniform(0,W),g.uniform(0,H); v=at(x,y)
        if k>1100: break
        if v not in(4,5,7) or any(min(math.dist((x,y),p) for p in l[::8])<wd/2+.6 for l,wd in lines): continue
        k+=1; c=g.choice(((186,176,110),(164,164,92),(150,160,88))); [i.line([(x+o*.25,y),(x+o*.3+.1,y-.9)],c,1.6) for o in(-1,0,1)]
    if DRY:                                                                # everybody runs down with baskets; the market beside the city
        for _ in range(26): x,y=g.uniform(146,212),g.uniform(64,106); at(x,y)==96 and man(x,y,g.choice(((170,80,70),(80,120,150),(200,160,90),(110,140,90))),1)
        for x,y in((110,64),(112,60),(118,51),(126,50.6),(133,53)): man(x,y,g.choice(((170,80,70),(80,120,150),(200,160,90))),1)
        for k in range(18): a,b=g.uniform(148,206),g.uniform(66,104); at(a,b)==96 and i.line([(a-.5,b),(a+.5,b+.2)],(226,232,236),2.4)
        for k,c in enumerate(((180,72,62),(208,168,76),(86,120,160),(110,142,84),(150,98,140))): x,y=100+k*6.2,151+k*3.7; i.shade(rect(x,y,3.6,2.6,.5),1.4); i.poly(rect(x,y,3.6,2.6,.5),c,dk,2); [man(x+g.uniform(-3,3),y+3+g.uniform(0,2),g.choice(((170,80,70),(90,96,120),(200,160,90)))) for _ in range(3)]
    return i,HEADS,puff
def draw():
    m,LV=paint(); m=Image.fromarray(np.clip(m,0,255).astype('uint8')); i,HEADS,puff=things(LV); m.paste((26,24,30),(0,0),i.s.resize((w,h),Image.LANCZOS).filter(ImageFilter.GaussianBlur(1.6)).point(lambda v:v*105//255)); t=i.i.resize((w,h),Image.LANCZOS); m.paste(t,(0,0),t)
    if DRY:                                                                # the city, its hoses and its steam
        f=fort.fort(S).rotate(-(90+25),expand=True,resample=Image.BICUBIC); x,y=int(154*S-f.width/2),int(140*S-f.height/2); sh=Image.new('L',m.size); sh.paste(f.getchannel('A').point(lambda v:v*150//255),(x+26,y+30)); m.paste((20,18,24),(0,0),sh.filter(ImageFilter.GaussianBlur(7))); m.paste(f,(x,y),f); j=R_.Ink(); ends=((163,87),(170,90.6),(177,91),(184,90),(190.6,88)); g=random.Random(3); dk=(44,38,40)
        for n,((a,b),(c,e)) in enumerate(zip(HEADS,ends)):
            u=(132+n*12,106+n*5.6); u=(u[0]+4,u[1]+3)
            for q in(sm([u,((u[0]+a)/2+1.4,(u[1]+b)/2-2),(a,b)],16),sm([(a,b),((a+c)/2+2.4,(b+e)/2+1),(c,e)],16)): j.line(q,dk,2.1*S); j.line(q,(126,92,74),1.5*S); j.line([(x_-.2,y_-.3) for x_,y_ in q],(164,126,100),.4*S)
            j.dot(a,b,1.7,(150,140,132),dk,3); j.dot(c,e,1.3,(104,96,92),dk,2)
        st=Image.new('L',(w//4,h//4)); ds=ImageDraw.Draw(st)
        for cx,cy,n,r,a in(*(((122,88,14,3.4,54),) if POND else ((122,86,26,4.6,70),(122,56,22,5,80),(122,40,20,6,70))),(190,157,12,4,60),(120,124,9,4,60)):
            for _ in range(n): x_,y_=cx+g.gauss(0,r),cy+g.gauss(0,r); z=g.uniform(1.4,4); ds.ellipse([(x_-z)*2,(y_-z)*2,(x_+z)*2,(y_+z)*2],fill=int(a*1.9))
        t=j.i.resize((w,h),Image.LANCZOS); m.paste(t,(0,0),t); m.paste((240,242,242),(0,0),st.filter(ImageFilter.GaussianBlur(5)).resize((w,h),Image.BICUBIC))
    if STEAM:
        st=Image.new('L',(w//4,h//4)); ds=ImageDraw.Draw(st); [ds.ellipse([(x-r)*2,(y-r)*2,(x+r)*2,(y+r)*2],fill=a) for x,y,r,a in STEAM]; m.paste((240,244,244),(0,0),st.filter(ImageFilter.GaussianBlur(2.6)).resize((w,h),Image.BICUBIC))
    return m
SITES=((80,26,'Bajamar','Seis casas, una plaza y una taberna'),(168,70,'La cala','Vacía cuando ella bebe. Se baja a su fondo'),(198,58,'El muro y la compuerta','De hace 60 años. Aquí, la vista de frente'),(154,140,'Donde se para','Uno de cada cuatro días. 52 por 80'),(205,118,'Las bocas','Cinco mangueras que llegan al fondo'),(136,88,'El desagüe','Devuelve el agua hirviendo'),(112,38,'La cría','Aquí nacían los peces'),(190,73,'La cueva del fondo','Solo se entra sin agua, o con la burbuja'),(36,80,'El túnel nuevo','Por aquí sale de la montaña'),(90,118,'El cruce','El camino pasa por encima de los surcos'),(30,40,'El cobertizo de las barcas','Alguien demasiado grande duerme ahí'),(250,140,'El paso de debajo','Un atajo bajo los surcos, con reja'),(262,112,'La playa de las nasas','Donde pescan los otros tres días'),(146,214,'El campo de los viajeros','Junto al camino del este'),(112,262,'La lumbre de los dos','Dos goliats que esperan a alguien'),(230,256,'La manguera vieja','Cien pasos de largo. Algo vive dentro'),(281,146,'El depósito partido','Lo que se le va cayendo'),(84,372,'El paso de atrás','A la ciudad de la tierra'),(104,346,'El banco de los goliats','A su medida: a ti te llega al pecho'),(46,214,'La casa que se bajó','Alguien de la ciudad, harto del ruido'),(44,146,'La grieta','Acaba en un agujero al túnel'),(59,352,'Las piedras de los que se van','Una por goliat. Falta la del joven'))
DOTS=((210,190),(262,200),(200,226),(252,238),(270,240),(284,262),(216,262),(250,118),(252,126),(52,160),(104,206),(120,240),(160,250),(76,310),(84,392))
if __name__=='__main__':
    if MODE=='rock': FLOOR[:]=[(-30,-30),(-29,-30),(-29,-29)]; m,_=paint(); Image.fromarray(np.clip(m,0,255).astype('uint8')).crop((1500,200,1500+760,200+2860)).save(sys.argv[2],quality=90); sys.exit()
    m=draw(); len(sys.argv)>3 and m.save(sys.argv[3],quality=92)
    if sys.argv[2]!='-': R_.sheet(m.copy(),'La orilla del golfo',[q[:2] for q in SITES],((3,14,'A tu pueblo de la luz','lm'),(289,246,'A las tierras del acero','rm'),(74,420,'A la ciudad de la tierra','mm'),(230,20,'El golfo','mm')),[q[2:] for q in SITES],DOTS,0,880,112).save(sys.argv[2],quality=86)
