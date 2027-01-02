"""Rimewater drawn again, longer: python tools/planos/zonas/rimewater.py <sheet.jpg>   (CLEAN=1: no numbers, labels or frame)
250 x 146 squares. All that is built (tools/carto/rime.py) stays where it is; the fifty new ones are to the east, where the snow gives out bit by bit. What nobody climbs
comes from the range (cordillera.py), and by the steps beside the ice you go up to the valley the flood came down."""
import sys,os; sys.path[:0]=[os.path.dirname(os.path.abspath(__file__)),os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')]
from trazos import *
import numpy as np, cordillera as K, risco as R_
W,H=250,146; w,h=W*S,H*S; CLEAN=os.environ.get('CLEAN'); V=lambda *v:np.array(v,'float32'); Z=2; R_.w,R_.h=w,h; oval=R_.oval
Yp,Xp=np.mgrid[0:h,0:w].astype('float32')/S
def nz(a,b,seed):
    r=np.random.default_rng(seed); i=Image.fromarray(r.random((int(H/b)+4,int(W/a)+4)).astype('float32')); return np.asarray(i.resize((int((int(W/a)+4)*a*S),int((int(H/b)+4)*b*S)),Image.BICUBIC))[:h,:w]
fine=nz(.35,.35,1)-.5; mid=nz(2.4,2.4,2)-.5; big=nz(11,11,3)-.5; grain=nz(.5,2.6,4)-.5; soft=lambda v:np.clip(v,0,1)
# ---- as it is built
NORTH=[(-6,45.5),(3,45),(22,41),(40,30),(54,23),(66,21),(68,12),(70,3.4),(84,2.4),(100,3),(108,4),(116,-1),(118,-9),(-6,-9)]
SOUTH=[(-6,82),(3,81),(14,84),(28,92.5),(42,106),(62,121),(84,129),(112,134),(140,139),(160,150),(160,156),(-6,156)]
CAVE=[(177,-9),(179,2),(184,13),(196,24),(210,33),(229,45),(243,56),(256,59),(256,-9)]
S1=[(63,22.4),(74,22.4),(96,22),(100.6,17),(102.6,11),(101,-8),(60,-8)]; S2=[(63,15.4),(74,16),(91,15.6),(95.4,12),(96.4,7),(95,-8),(60,-8)]; S3=[(62,9.6),(76,10),(89.4,9.6),(91,6),(90.4,-8),(60,-8)]
UP=[(75,6.8),(66,6.4),(57,10),(48,14.4),(39,20),(30,26.4),(21,32.4),(12,37.4),(3,40.6),(-6,42)]                                        # new: the way goes on, above the ice, to where the water came from
FRONT=[(72,21.6),(78.4,25),(80.2,29),(80.6,29.4),(75.4,30),(75.6,35.2),(81.6,35.8),(83.6,48),(82.4,60),(84.6,74),(85,94),(81,107),(74.6,115)]
FLOOD=rough(FRONT,11,.5,3,False)+[(74.6,115),(62,109.6),(50,99.6),(40,90.8),(30,82),(20,76),(13.4,72.4),(13,50),(13,47),(22,38),(40,27),(54,20),(66,18)]
FALL=[(-6,47),(15,47.4),(15.4,60),(14.6,73),(8,73.4),(-6,71.6)]; HEART=(71,61.4)
LAKE=[(82,96),(84,86),(92,78.6),(104,75.4),(117,76.6),(129,81.6),(136.4,89),(137.4,101),(131,109),(119,114.6),(105,115.4),(92,112),(84,104.6)]
RIVER=[(130,95),(140,96),(152,95),(164,94),(178,96),(192,95.4),(206,94),(220,95.6),(236,99),(256,100.6)]
CLEFT=[(45.6,92),(43.8,97),(41,101.4),(39.4,107.4),(41.4,108.6),(43.6,102.6),(46.4,98),(48.4,93.8)]
WAYS=[([(258,60.4),(246,61),(232,64.6),(216,66.4),(200,64),(186,64.4),(165,63.4),(146,65),(129,61.4),(118,57.6),(111,56.6)],2.2),([(133.4,-4),(134.2,6),(131,20),(123,33),(115.6,45),(111,55.4)],2),([(111,56.6),(100,56),(87,55.4)],2),([(110.6,58),(111,67),(109.6,76)],1.5),
      ([(97.4,55.6),(94,46.6),(90,38),(88,30.6),(88,20),(84,19),(80,19.6),(80,13.4),(83,13.4),(86,13),(86,7),(80,6.8),(75.4,6.8)],1.2),(UP,1.2),([(89,32),(84,32.4),(78,32.6)],1.1),([(112,118.4),(99,119.6),(88,118.6),(77,118.6),(62,114.6),(52,107.4),(46,100.6),(38.6,97.4),(28,87),(18,79),(8,76.6),(-2,76.6)],1),
      ([(216,66.4),(219,60),(217,54),(210,45),(205.6,36)],1.2)]
HOUSES=[(91,50.2,5.4,4.2),(100.6,50.6,4.6,3.8),(107,44.6,5.4,4.2),(119.4,51,4.6,3.8),(91.4,62,5.4,4.2),(100,63.4,4.6,3.8),(120,65.4,5.4,4.2),(96,49.8,2.6,2.2),(104.6,62.8,2.6,2.2),(124,50.4,2.6,2.2)]
SUNK=[(69,42,5,4,28),(62,49.6,5,4,64),(72,53.4,5,4,-38),(61,61.8,5,4,-22),(70.4,68.4,6,4,17),(56,70,5,4,9),(62,76,5,4,-56),(71.6,82,6,4,50),(70,96,5,4,27),(50,58,5,4,75)]
BLOCKS=[(85,27.6,1.8,1.4,8),(90.8,26.2,1.5,1.5,-14),(91,28.8,2,1.4,20),(86,34.6,1.5,1.2,-8),(79.6,31.2,1.6,1.6,4),(92.4,34.2,1.7,1.3,30)]
def mask(p,soft_=0):
    i=Image.new('L',(w,h)); ImageDraw.Draw(i).polygon(P(p),fill=255); return np.asarray(i.filter(ImageFilter.GaussianBlur(soft_)) if soft_ else i).astype('float32')/255
def away(p,cell=4):                                                        # how far each place is from a line
    d=np.full((h//cell+1,w//cell+1),1e9,'float32'); y,x=np.mgrid[0:h//cell+1,0:w//cell+1]/(S/cell)
    for a,b in zip(p,p[1:]):
        dx,dy=b[0]-a[0],b[1]-a[1]; t=np.clip(((x-a[0])*dx+(y-a[1])*dy)/(dx*dx+dy*dy+1e-6),0,1); d=np.minimum(d,np.hypot(x-a[0]-t*dx,y-a[1]-t*dy))
    return np.asarray(Image.fromarray(d.astype('float32')).resize((w+cell,h+cell),Image.BICUBIC))[:h,:w]
def below(k):                                                              # how far down the map from the nearest edge above, in squares
    o=np.full((h,w),99.,'float32'); d=np.full(w,99.,'float32')
    for y in range(h): d=np.where(k[y],0,d+1/S); o[y]=d
    return o
def rows(y0,y1,a,b,n,g): return [(g.uniform(a,b),g.uniform(y0,y1)) for _ in range(n)]
def paint():
    m=np.zeros((h,w,3),'float32'); blend=lambda a,b,t:V(*a)*(1-t[...,None])+V(*b)*t[...,None]
    def lay(k,c,g=.15): k=np.asarray(k,'float32')[...,None]; c=c if isinstance(c,np.ndarray) and c.ndim==3 else V(*c)*(1+fine*g+mid*g*.5)[...,None]; m[:]=m*(1-k)+c*k
    patch=lambda n,lo,k:soft((nz(n,n,40+int(n*7+lo*10))+mid*.25-lo)*k); LV=np.full((h,w),3.,'float32')
    # the ground: the river's valley green in the east, the Galecrag's gold by the pass, and the snow that gives out towards them
    green=blend((112,146,84),(134,156,88),patch(12,.5,4)); gold=blend((176,152,70),(150,146,74),patch(10,.5,4)); t=soft((34-Yp+big*26)/30)[...,None]; lay(np.ones((h,w)),(green*(1-t)+gold*t)*(1+fine*.16+mid*.08)[...,None])
    cold=soft((222-Xp+big*22)/46); lay(cold*.5,(158,154,118)); q=(182+np.sin(Yp/17)*6-Xp-np.clip(30-Yp,0,30)*.3)/62; s=soft((q+.5+(nz(8,7,31)-.5)*1.25+(nz(2.6,2.4,32)-.5)*.5)*5-1.4); s=np.maximum(s,soft((150-Xp+big*8)/6)); lay(s,blend((240,244,249),(212,222,234),patch(9,.58,4))*(1+fine*.05)[...,None])
    edge=soft(1-np.abs(s-.3)/.3)*(Xp>140); lay(edge*.3,(150,160,168)); lay(soft((nz(6,2.2,33)-.66)*6)*s*.5,(196,208,226),.05)                       # (drifts)
    # the steps by the ice, and above them the new ledge that goes on to the valley
    up=sm(UP,14); d_up=away(up)+mid*.8; lx=np.array([x for x,_ in up])[::-1]; near=np.interp(Xp+Yp*.0,lx,np.array([y for _,y in up])[::-1]); side_=Yp-near
    regs=[(4,mask(rough(S1,5,.5,4))>.5,3.2),(5,mask(rough(S2,7,.5,4))>.5,3.2),(6,(mask(rough(S3,9,.5,4))>.5)|((d_up<4.6)&(Xp<76)),3.2)]+[(l,(d_up<4.6)&(Xp-(Yp-near)*.55<x),3.) for l,x in((7,54),(8,37),(9,19))]
    for l,k,deep in regs:
        b=below(k); wall=(b>0)&(b<deep)&~k; t=soft(b/deep); strata=np.sin(b*3.1+mid*5)*.05; lay((b>=deep)&(b<deep+3)&~k,m*(1-.45*soft(1-(b-deep)/3))[...,None]); lay(wall,blend((196,200,208),(86,92,112),t)*(1+grain*.5+strata+fine*.2)[...,None]); lay(k,blend((244,247,251),(214,222,234),patch(4+l*.4,.6,4))*(1+fine*.05)[...,None]); lay((b>0)&(b<.28),(252,253,255),.03); LV=np.where(k,l,np.where(wall,97,LV))
    # the mountains, nobody's
    hh,_,_,_=K.relief((69,1288,69+W/1.28,1288+H/1.28),S/2*1.28); rel=np.asarray(Image.fromarray(hh.astype('float32')).resize((w,h),Image.BICUBIC)).copy(); rough_=nz(7,7,61)*.55+nz(3,3,62)*.3+nz(1.3,1.3,63)*.15; vale=K.VALE; K.VALE=[(-9999,-9999,0),(-9990,-9999,0),(-9980,-9999,0)]; top_,_,_,_=K.relief((8,1096,8+W/1.28,1096+H/1.28),S/2*1.28); K.VALE=vale; top_=np.asarray(Image.fromarray(top_.astype('float32')).resize((w,h),Image.BICUBIC))      # (rock of the range's own, from its thickest part)
    M=np.zeros((h,w),'float32')
    for p,sl,top,keep_ in((NORTH,.95,1.,lambda:Xp<120),(SOUTH,.8,1.,lambda:Yp>70),(CAVE,.72,1.,lambda:Xp>165)):
        k=mask(p)>.5; d=away(p[:-2]); d=np.where(k,d,-d)+(rough_-.5)*5; e=np.clip(d,0,None); z=np.minimum(3+e*sl*(.7+nz(6,6,65)*.9),3+(top_-3)*soft(.3+e/26)); M=np.maximum(M,np.where(d>0,np.maximum(z,np.minimum(rel,3+d*1.6)),0))
    M=np.minimum(M,np.where(Xp<64,np.interp(Xp,[0,19,37,54,64],[9,9,8,7,6]),3)+np.maximum(d_up-3.9+mid*1.2,0)*1.25)
    for p,g in((WAYS[7][0],2.4),(WAYS[0][0],2.6),(WAYS[8][0],1.4)): M=np.minimum(M,3+np.maximum(away(p)-g+mid,0)*1.25)
    fl=mask(FLOOD); fa=mask(FALL); M=M+((nz(1.1,1.1,71)-.5)*.9+mid*1.2)*soft((M-4.5)/5); keep=(M>np.where(LV>90,7.5,LV)+.8)&(fl<.5)&(fa<.5)&~((Xp<72)&(Yp>near+2.6)&(Yp<near+16)&(Yp<47)); f=Image.fromarray((keep*255).astype('uint8')).resize((w//8,h//8)).filter(ImageFilter.MinFilter(3)).filter(ImageFilter.MaxFilter(3)).resize((w,h),Image.BICUBIC).filter(ImageFilter.GaussianBlur(4)); keep=(np.asarray(f).astype('float32')+mid*60+fine*40>128)&(fl<.5)&(fa<.5)&~((Xp<72)&(Yp>near+2.6)&(Yp<near+16)&(Yp<47))
    foot=Image.fromarray((keep*255).astype('uint8')); bl=np.asarray(foot.filter(ImageFilter.GaussianBlur(13))).astype('float32')/255; off=np.pad(bl,((10,0),(12,0)),'edge')[:h,:w]; m*=(1-.58*off*(1-keep))[...,None]
    rock=K.light(M,S); wm=soft((9-M)/5)*soft((Xp-150)/40); rock=rock*(1-wm[...,None]*.5)+rock*V(1.14,1.03,.74)*wm[...,None]*.5; gy,gx=np.gradient(M,1/S); sn=soft((1.25-np.hypot(gx,gy))*1.5)*soft((196-Xp+big*30)/40)*soft((nz(4,3,77)-.3)*4); sh=np.clip(1.02+(gx*.5+gy*.5)/np.sqrt(gx*gx+gy*gy+1)*.95,.5,1.2); rock=rock*(1-sn[...,None]*.85)+V(240,245,251)*sh[...,None]*sn[...,None]*.85
    a=np.asarray(foot.filter(ImageFilter.GaussianBlur(1))).astype('float32')[...,None]/255; m[:]=m*(1-a)+rock*a; LV=np.where(keep,99,LV)
    # the lake and its river: all of it ice, until the snow gives out
    lk=mask(sm(LAKE+LAKE[:1],8)); c=away(sm(RIVER,10)); wide=4.4+5.4*soft((147-Xp)/13)**2+mid*.7; rv=soft((wide-c)*3)*(Xp>128); wt=np.maximum(lk,rv); ds=away(sm(LAKE+LAKE[:1],8)); rim=np.maximum(soft(1-np.abs(c-wide)/.7)*(Xp>136),soft(1-ds/.8)*(Xp<134)); lay(rim*soft((206-Xp)/20)*.9,(250,252,254),.04); lay(rim*soft((Xp-196)/20)*.9,(150,140,112))
    lay(wt,blend((58,98,124),(112,160,182),soft(nz(9,9,81)*1.4-.3+mid*.2))); run=soft((Xp-170-np.abs(c)*9)/3)*rv; lay(run,blend((38,84,122),(66,122,160),soft(.5+np.sin(c*2.4+np.sin(Xp*.5)*.9+nz(5,1,83)*5)*.5))); lay(run*soft((nz(4,.5,84)-.72)*8)*.8,(222,238,246),.03)
    old=(wt>0)*(1-run); lay(old*soft((nz(8,6,82)*.6+nz(3,2.2,103)*.28+nz(1,.7,104)*.12-.56)*8)*soft((212-Xp)/20)*.8,(238,244,250),.05)
    # the flood: its long back, the veins of the way it was going, and the crest curled over its foot
    fr=away(FRONT); allr=away(FLOOD+FLOOD[:1]); n3=nz(5,5,91); wav=fr+(n3-.5)*5+1.1*np.sin(Yp*.21+1); body=blend((120,190,204),(54,122,148),soft((fr+(n3-.5)*12-3)/31)); w1=np.sin(wav*.62); body*=(1+w1*.1)[...,None]; lay(fl,body*(1+fine*.06)[...,None]); lay(fl*soft((w1-.82)*5.5)*.42*soft((fr-3)/5),(214,242,248),.03); lay(fl*soft((-w1-.7)*3.3)*.3*soft((fr-3)/5),(26,78,104),.03); lay(fl*soft((nz(6,.5,92)*.7+nz(2,.3,93)*.3-.62)*7)*.5,(214,242,247),.03); lay(fl*soft((nz(7,6,94)*.55+nz(2.6,2,101)*.3+nz(.9,.7,102)*.15-.62)*9)*soft((fr-8)/10)*.85,(240,246,251),.04)
    lay(fl*soft(1-allr/1.6)*soft((fr-1)/2)*.45,(36,92,116)); return m,LV,fl,fa,fr,wt,run
def crest(m,fl,fa,fr):                                                     # what goes over the drowned houses: the crest, the face, the fall
    def lay(k,c): k=np.asarray(k,'float32')[...,None]; m[:]=m*(1-k)+(c if isinstance(c,np.ndarray) and c.ndim==3 else V(*c))*k
    blend=lambda a,b,t:V(*a)*(1-t[...,None])+V(*b)*t[...,None]
    out=(1-fl)*soft(1-fr/3.4)*(Xp>70); m*=(1-.5*out)[...,None]; t=soft((fr-.1)/1.6); face=fl*(fr<2); lay(face*.94,blend((46,108,132),(154,214,224),t)*(1+grain*.7)[...,None]); lace=nz(1,.7,95); c=fl*soft((fr-1.5-nz(1.5,1.5,96)*.6)*9)*soft((3.4+lace*3.4-fr)*1.2); lay(c,blend((251,254,255),(208,236,244),soft((fr-1.7)/3)))
    v=nz(6,.5,97); v2=nz(2,.3,98); wob=(nz(9,2.2,99)-.5)*2.4+1.2*np.cos((Yp-60)*.15); lay(fa,blend((56,122,148),(134,200,214),v)); lay(fa*soft((v*.6+v2*.4-.54)*6)*.75,(226,246,251))
    for x in(14.4,10.2,6,1.6): q=Xp-x-wob; lay(fa*soft((q+1.9+v2)*1.1)*(q<0)*.9,(250,254,255)); m*=(1-.42*fa*(q>=0)*soft(1-q/1.5))[...,None]
def things(LV,wt):
    i=R_.Ink(); g=random.Random(7); at=lambda x,y:LV[min(h-1,max(0,int(y*S))),min(w-1,max(0,int(x*S)))]; lines=[]
    for n,(p,wd) in enumerate(WAYS):
        l=sm(p,90); e=lambda x:max(0,min(1,(x-168)/34)); [i.dot(x,y,wd/2+.22,mix((172,172,176),(132,104,68),e(x))) for x,y in l[::2]]; [i.dot(x+g.uniform(-.1,.1),y+g.uniform(-.1,.1),wd/2,mix((204,196,186),(178,142,94),e(x))) for x,y in l[::2]]; lines.append((l,wd))
    i.dot(111,56.6,3.2,(200,186,166))
    for x,y,a,n in((88,23.4,3.4,5),(80,17.1,3.2,5),(86,11,3,5)): i.stairs(x,y,a,n); lines.append(([(x,y)],6))
    for x in(54,37,19):                                                    # the new stairs, along the way itself
        l=sm(UP,40); k=min(range(len(l)),key=lambda j:abs(l[j][0]-x-.6)); a,b=l[max(0,k-4)],l[min(len(l)-1,k+4)]; t=math.atan2(b[1]-a[1],b[0]-a[0]); q=rect(*l[k],4.6,3,t); i.shade(q,.8); i.poly(q,(212,210,206),(84,80,84),2); [i.line([(l[k][0]+math.cos(t)*o-math.sin(t)*z,l[k][1]+math.sin(t)*o+math.cos(t)*z) for z in(-1.5,1.5)],(140,140,146),2) for o in(-1.5,-.75,0,.75,1.5)]
    FOLD=(218,48.6); ROOF=(224,121)
    spots=[(x,y,4) for x,y,_,_ in HOUSES]+[(105.4,53,4),(85,66.8,5),(111.4,54.2,3),(108.4,28.6,3.4),(163,119,4),(205,34,4),(*FOLD,10),(*ROOF,8),(210,46,4)]+[(x,59.4,6.4) for x in range(150,186,6)]+[(x,y,2) for x,y,*_ in BLOCKS]+[(75,6.8,3),(20,34,3)]
    wet=lambda x,y:wt[min(h-1,max(0,int(y*S))),min(w-1,max(0,int(x*S)))]>0
    def free(x,y,r):
        v=at(x,y); return v<50 and all(0<=x+a and at(x+a,y+b)==v and not wet(x+a,y+b) for a,b in((r,0),(-r,0),(0,r+.8),(0,-r-1.4))) and not(mask_[min(h-1,int(y*S)),min(w-1,int((x-1.5)*S))]) and all(math.dist((x,y),q[:2])>q[2]+r for q in spots) and all(min(math.dist((x,y),p) for p in l[::3])>wd/2+r+.4 for l,wd in lines)
    def grow(n,f,r0,r1,box,clump=0,keep=None):
        k=0
        for _ in range(n*30):
            if k>=n: return
            x,y,r=g.uniform(box[0],box[2]),g.uniform(box[1],box[3]),g.uniform(r0,r1)
            if clump and math.sin(x*.21+y*.16)+math.sin(x*.13-y*.23)<clump-1.4 or keep and not keep(x,y): continue
            if free(x,y,r): f(x,y,r); spots.append((x,y,r*.55)); k+=1
    snow=lambda x:max(0,min(.62,(196-x)/70)); P_=lambda x,y,r:i.pine(x,y,r,g,snow(x)); R1=lambda x,y,r:i.stone(x,y,r,g,(176,178,186) if x<170 else (150,142,126)); L_=lambda x,y,r:i.larch(x,y,r,g)
    def glass(x,y,r):                                                      # a tree the flood wetted: bare, all ice
        i.shade(ring(x,y,r*.4,7),r*1.8); n=8; a=g.uniform(0,1)
        for k in range(n): t=a+k*math.pi*2/n; e=(x+math.cos(t)*r,y+math.sin(t)*r); i.line([(x,y),e],(120,176,200),3.4); i.line([(x,y),e],(222,243,250),1.8); [i.line([(x+math.cos(t)*r*.55,y+math.sin(t)*r*.55),(x+math.cos(t+o)*r*.95,y+math.sin(t+o)*r*.95)],(200,232,243),1.5) for o in(-.36,.36)]
        i.dot(x,y,r*.16,(250,254,255))
    def leafy(x,y,r): c=g.choice(((92,140,72),(104,150,74),(80,128,70))); i.shade(ring(x,y,r*.8,9),r*1.5); i.poly(rough(ring(x,y,r,9),g.randrange(999),r*.16,2),mix(c,(30,50,24),.35)); i.poly(rough(ring(x-r*.14,y-r*.14,r*.78,9),g.randrange(999),r*.16,2),c); i.poly(rough(ring(x-r*.32,y-r*.34,r*.36,7),g.randrange(999),r*.1,2),mix(c,(236,246,170),.4))
    i.shade(ring(108.4,28.6,2,9),4); glass(108.4,28.6,3.3); grow(80,glass,1,1.7,(94,7,127,42)); grow(26,P_,1.1,1.7,(90,36,150,76),.8); grow(40,P_,1.1,1.8,(126,4,182,62),.9); grow(44,P_,1.1,1.9,(118,100,206,138),.9); grow(34,P_,1.1,1.9,(140,66,206,90),.9); grow(44,P_,1.1,1.9,(196,40,249,142),.9); grow(40,leafy,1,1.9,(198,58,249,142),1); grow(8,L_,1,1.6,(150,4,190,34)); grow(44,R1,.4,1.3,(86,8,249,142)); grow(8,R1,1.2,2,(140,20,249,140))
    grow(300,lambda x,y,r:[i.line([(x+k*.25,y),(x+k*.4,y-r)],g.choice(((150,170,92),(176,172,104),(126,154,84))),1.6) for k in(-1,0,1)],.5,1,(184,4,249,143))
    for _ in range(150):                                                   # reeds begin where the water runs
        x=g.uniform(208,250); y=np.interp(x,[p[0] for p in RIVER],[p[1] for p in RIVER])+g.choice((-1,1))*g.uniform(4.6,6); i.line([(x,y),(x+g.uniform(-.2,.2),y-g.uniform(.8,1.5))],g.choice(((128,142,70),(170,160,90),(104,126,64))),1.8)
    # the village
    for n,(x,y,a,b) in enumerate(HOUSES): i.house(x,y,a,b,(.06,-.1,.12,-.05,.1,-.08,.05,.2,-.1,.1)[n],(150,112,88) if a>3 else (132,104,80)); k=rect(x-.1,y-b*.24,a*.86,b*.4,(.06,-.1,.12,-.05,.1,-.08,.05,.2,-.1,.1)[n]); i.poly(rough(k,n,.2,1.4),(240,244,249))
    i.shade(rect(105.4,53,4,4),4.4); i.poly(rect(105.4,53,4,4),(150,104,70),(52,36,30),3); [i.line([(105.4,53),(105.4+a,53+b)],(96,66,48),3) for a in(-2,2) for b in(-2,2)]; i.dot(105.4,53,.8,(226,176,70),(90,60,30),2); i.poly(rect(84.6,66.8,4.4,4,.1),(150,112,88),(52,36,30),3); i.poly(rough(rect(85,66,3,1.4,.1),2,.2,1),(240,244,249))
    i.shade(ring(111.4,54.2,1,10),.8); i.dot(111.4,54.2,1.15,(156,154,156),(60,58,62),2); i.dot(111.4,54.2,.65,(150,206,226)); i.dot(113.8,58.6,.55,(250,252,254),(150,164,184)); i.dot(113.8,57.9,.38,(250,252,254),(150,164,184)); i.line([(113.4,58.2),(114.2,58.2)],(196,40,40),3)
    for x,y,a,b,t in BLOCKS: q=rect(x,y,a,b,math.radians(t)); i.shade(q,1); i.poly(q,(150,212,230),(70,130,156),2); i.poly(rect(x-.12,y-.16,a*.7,b*.6,math.radians(t)),(206,238,246))
    i.poly(rect(93.4,31.4,1,2.6),(134,98,66),(60,42,32),2); [i.dot(x,y,.5,(28,60,84),(214,232,242),2) for x,y in((112,82),(121,99))]; i.poly(sm(CLEFT+CLEFT[:1],4)[:-1],(24,40,66),(206,222,238),2)
    # the south shore where something knocks, the den under its pine
    l=sm([(100,112.4),(108,111),(116,108),(122,103)],12); i.poly([(x,y-1.3*math.sin(k/len(l)*3.14)) for k,(x,y) in enumerate(l)]+[(x,y+1.3*math.sin(k/len(l)*3.14)) for k,(x,y) in enumerate(l)][::-1],(26,52,78,190)); i.line([(160.6,119.6),(166,117.8)],(104,76,54),6); i.pine(167,117.6,2,g,.3); i.dot(162,120,.7,(30,26,26))
    # the travellers' field, in its place
    i.poly(rough(oval(167,58.4,17,3.6),4,.5,3),(188,172,146)); [i.line([(154+k*6,56.6+k%2),(158+k*6,61-k%2)],(150,126,92),2) for k in range(5)]; i.dot(167,58.6,.8,(70,64,62),(140,132,122))
    # new: the herds' fold under the mountain, and the mouth the sheep went in by
    i.mouth(205,33,2.5); i.poly(rect(205,33.6,3.2,3.4),(176,222,238),(90,150,176),2); [i.line([(204+k*.7,32),(203.8+k*.8,35)],(236,248,252),2) for k in range(4)]
    x,y=FOLD; q=rough(oval(x+2,y-.6,7.4,4.6),6,.4,3)
    for k,((a,b),t) in enumerate(every(q+q[:1],.95)):
        if not(-5.9<a-x<-3.4 and b>y): i.stone(a,b,g.uniform(.5,.72),g,(168,164,152))
    i.house(x+4,y-1.6,4.6,3.4,.1,(132,112,88)); i.poly(rect(x+5,y-1.2,1.5,1.4,.2),(40,34,32)); i.line([(x-1,y+1.4),(x+2.6,y+1.6)],(120,92,66),5)
    # new: what the first water carried farther than the ice
    x,y=ROOF; q=rect(x,y,7,4.6,-.35); i.shade(q,1.4); i.house(x,y,7,4.6,-.35,(124,104,92)); i.poly(rough(ring(x+1.6,y+.4,1,7),3,.3,1),(44,38,36)); [i.line([(x+a,y+b),(x+a+c,y+b+d)],(118,92,68),5) for a,b,c,d in((-7,2,3,1.6),(5,3.4,3.4,-.4),(-2,4.6,2.6,1.2))]; i.stone(x-5,y-2.4,1.4,g); i.dot(x+6.4,y-.6,.8,(140,104,70),(60,42,32),2)
    return i
def draw():
    global mask_; m,LV,fl,fa,fr,wt,run=paint(); mask_=(fl>0)|(fa>0); pic=Image.fromarray(np.clip(m,0,255).astype('uint8')); q=R_.Ink()
    for n,(x,y,a,b,t) in enumerate(SUNK): q.house(x,y,a,b,math.radians(t),(130,96,76))
    g=random.Random(3)
    for x,y in((66,57),(74.6,90),(45,66),(58,84)): q.pine(x,y,1.7,g)
    for x,y,t in((76,47,.7),(66,88,-.3)): q.poly(rect(x,y,3,1.7,t),(150,112,76),(60,42,32),2)
    t=q.i.resize((w,h),Image.LANCZOS); t.putalpha(t.getchannel('A').point(lambda v:int(v*.5))); pic.paste(t,(0,0),t); m=np.asarray(pic).astype('float32').copy(); glow=np.exp(-((Xp-HEART[0])**2+(Yp-HEART[1])**2)/26)*fl; m=m*(1-glow[...,None]*.8)+V(236,252,255)*glow[...,None]*.8; crest(m,fl,fa,fr)
    for r in(9,15,22): k=soft(1-np.abs(np.hypot(Xp-HEART[0],Yp-HEART[1])-r)/.35)*.5*(20/(r+12)); m=m*(1-k[...,None])+V(240,252,255)*k[...,None]
    m=Image.fromarray(np.clip(m,0,255).astype('uint8')); i=things(LV,wt); m.paste((26,28,44),(0,0),i.s.resize((w,h),Image.LANCZOS).filter(ImageFilter.GaussianBlur(1.6)).point(lambda v:v*100//255)); t=i.i.resize((w,h),Image.LANCZOS); m.paste(t,(0,0),t); return m
SITES=((118,40,'La aldea','El campanario, el pozo y las casas'),(90,74,'La pared','Con la gente dentro'),(48,46,'La riada helada','Llena el valle de lado a lado'),(71,68,'El Corazón','De aquí sale el latido'),(97,37,'La cantera de Ragna','Corta el hielo'),(70,13,'El mirador','En lo alto de los escalones'),(36,13,'La subida al valle','Nueva. Por encima del hielo'),(8,82,'La cascada parada','Por aquí bajó todo'),(122,16,'El bosque de cristal','Los árboles que mojó la riada'),(112,92,'El lago','Entero en la nieve'),(171,122,'La madriguera','La del zorro'),(190,58,'El campo de los viajeros','En la última nieve'),(197,38,'La boca helada','Lleva al monte de la cueva'),(232,48,'La majada','Nueva. De cuando pasaban rebaños'),(233,126,'El tejado varado','Nuevo. Hasta aquí llegó el agua'))
if __name__=='__main__':
    m=draw()
    if CLEAN: m.save(sys.argv[1],quality=92); sys.exit()
    R_.sheet(m,'Rimewater, dibujada de nuevo',[q[:2] for q in SITES],((136.6,1,'Al Risco','lt'),(248,70,'Al valle del río','rm'),(3,31,'Al valle de la riada','lm')),[q[2:] for q in SITES],(),0,760,114 if H>200 else 76).save(sys.argv[1],quality=88)
