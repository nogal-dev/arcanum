"""The Galecrag drawn again from nothing, so that it goes up: python tools/planos/zonas/risco.py <sheet.jpg>   (CLEAN=1: no numbers, labels or frame)
210 x 257 squares. What nobody climbs comes from the range (tools/planos/cordillera.py); the steps, the sea of cloud and the snow are its own, each one paler than
the last and with its wall seen. Heights are the game's: 3 more than the zone's own, which begin at 0 in the meadow."""
import sys,os; sys.path[:0]=[os.path.dirname(os.path.abspath(__file__)),os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')]
from trazos import *
import numpy as np, cordillera as K
W,H=210,257; w,h=W*S,H*S; CLEAN=os.environ.get('CLEAN'); V=lambda *v:np.array(v,'float32'); Z=2
Yp,Xp=np.mgrid[0:h,0:w].astype('float32')/S; cx=np.arange(w)/S
def nz(a,b,seed):                                                          # soft noise, a squares wide and b tall, from 0 to 1
    r=np.random.default_rng(seed); i=Image.fromarray(r.random((int(H/b)+4,int(W/a)+4)).astype('float32')); return np.asarray(i.resize((int((int(W/a)+4)*a*S),int((int(H/b)+4)*b*S)),Image.BICUBIC))[:h,:w]
fine=nz(.35,.35,1)-.5; mid=nz(2.4,2.4,2)-.5; big=nz(11,11,3)-.5; grain=nz(.5,2.6,4)-.5; fluff=(nz(13,8,5)*.5+nz(5,3.4,6)*.32+nz(2,1.5,7)*.18)
def lip(pts,seed):                                                         # the edge of a step: how far down the map it comes at each place
    l=sm(pts,20); y=np.interp(cx,[a for a,_ in l],[b for _,b in l]); r=np.random.default_rng(seed); k=np.interp(cx,np.arange(0,W+4,3.1),(r.random(int((W+4)/3.1)+1)-.5)*1.5); k+=np.interp(cx,np.arange(0,W+2,1.1),(r.random(int((W+2)/1.1)+1)-.5)*.6); return y+k
S1=lip([(0,186),(28,183),(50,180),(76,178),(98,182),(114,178),(122,176),(150,177),(210,178)],1)
S2=lip([(0,168),(30,165),(52,166),(74,167),(98,159.6),(120,163),(150,160),(210,160)],2)
S3=lip([(0,128),(36,125.6),(60,127),(78,123),(96,125.6),(112,124),(150,122),(210,122)],3)
S4=lip([(0,112),(36,109),(62,112),(80,108),(98,111),(118,107),(150,108),(210,108)],4)
S5=lip([(0,100),(34,97),(60,99.6),(84,95),(102,98),(122,92),(150,92),(210,92)],5)
BACK=lip([(0,88),(34,86),(60,88.6),(80,86),(100,87.6),(124,85),(150,86),(210,86)],6)
S7=lip([(0,30),(34,34),(46,42),(62,47),(84,44),(98,48),(118,45),(136,48),(150,44),(210,44)],7)
S8=lip([(0,20),(44,24),(58,31),(74,36),(96,33.6),(112,36),(130,33),(144,30),(210,30)],8)
NEST=(76,18); SPIRE=(116,16,7.6)
ISLES=dict(oeste=(67,72.4,9.2,5.9),plaza=(95,73.2,13.8,6.7),este=(121,70,7.6,4.6),lejos=(56,57.6,7.4,4.2),medio=(83,58.8,8.8,4.4),alta=(107,58,7.6,4.2),halcones=(126,55.6,3.4,2.9),boca=(39,64,5.6,3.8))
GULLY=[(139,38),(146,46),(151,58),(151,74),(155,90),(153,106),(157,122),(154,138),(155,152),(150,166),(147,178),(143,188)]
WAYS=[([(216,196),(196,195),(178,193),(160,192),(144,193.5)],2.6),([(144,193.5),(124,199),(102,198),(84,203),(70,213),(56,226),(44,240),(40,262)],2),
      ([(144,193.5),(132,189),(122,184),(120,178),(119,170),(108,168.4),(100,166),(98,160),(98,154),(103,151),(106,147)],1.6),([(106,140),(102,134),(98,129),(96,124),(96,118),(104,117),(114,112),(118,106),(117,101),(108,100.6),(102,97),(101,92),(99,88)],1.6),
      ([(98,78.4),(96,74),(102,72.4),(107,73)],1),([(97,74),(88,75),(83,73.7)],1),([(116,71),(120,70),(119,67)],1),([(74.6,72.5),(69,71.2),(64,68.6)],1),([(79,61.6),(84,61),(91,59.2)],1),([(101,58.4),(107,59.8),(103,55)],1),([(59.6,61),(54,58),(49,58.6)],1),
      ([(100,46.6),(94,42),(90,38),(89,33),(84,29),(80,25)],1.3),([(89,31),(102,29),(114,27),(116,24.6)],1.2),([(89,40),(70,40),(54,36)],1)]
PAVED=[(169.6,-6),(169,14),(172,34),(167,52),(171,72),(178,92),(184,112),(181,132),(173,150),(170,166),(168,180),(163,191)]
TO_PASS=[(171,31),(178,29),(186,26),(194,24),(204,24),(216,24)]
BRIDGES=[((98.6,87),(98,79)),((108,73),(114.6,71.4)),((75.4,72.6),(82.4,73.6)),((64.6,68),(60,61)),((73,68),(78.6,62)),((91,59),(100.6,58.4)),((112,61),(117.6,66.6)),((102.6,55),(99.8,47.4)),((49.4,58.4),(43.6,62))]
CHASM=[(20,147),(40,148.6),(62,146),(84,148.6),(106,143.4),(124,146),(140,141),(150,141)]
def relief():
    hh,_,_,_=K.relief((142,1087,142+W/1.28,1087+H/1.28),S/2*1.28); q=Image.fromarray(hh.astype('float32')).resize((w,h),Image.BICUBIC); q=np.asarray(q).copy()
    l=sm(GULLY,16); d=np.full((h//4+1,w//4+1),1e9,'float32'); y,x=np.mgrid[0:h//4+1,0:w//4+1]/(S/4)                                   # the gully, sunk into its side
    for a,b in l: d=np.minimum(d,np.hypot(x-a,y-b))
    d=np.asarray(Image.fromarray(d).resize((w+4,h+4),Image.BICUBIC))[:h,:w]; d=d+mid*1.1; return q-3*np.clip(1-d/5.6,0,1)**.8,d
def away(p,shape):                                                         # how far each place is from a line
    l=sm(p,14); d=np.full((h//8+1,w//8+1),1e9,'float32'); y,x=np.mgrid[0:h//8+1,0:w//8+1]
    for a,b in l: d=np.minimum(d,np.hypot(x-a,y-b))
    return np.asarray(Image.fromarray(d).resize((w+8,h+8),Image.BICUBIC))[:h,:w]
RIM=[(-4,141),(30,140),(50,138),(70,137.4),(88,140),(104,142),(126,142.6),(150,143),(168,142),(184,139),(192,137)]                # where the steps end to the east, and the mountain's side begins
FOOT=[(-4,164.5),(20,164),(50,161),(72,164.6),(92,169),(112,172.6),(132,170),(150,164.6),(166,160),(178,154),(187,147),(194,140)]   # and where that side comes down to the road's valley
def side():                                                                # the mountain's side: it comes up from the valley, makes a shelf where the sled goes, and goes on up to the steps
    ys=np.arange(h)/S; at=lambda p:np.interp(ys,[a for a,_ in sm(p,12)],[b for _,b in sm(p,12)])[:,None]; g=sm(GULLY,16); e=at(RIM); f=at(FOOT); gx=np.interp(ys,[q[1] for q in g],[q[0] for q in g])[:,None]; x=Xp+mid*2.6+big*3.4*np.clip(np.abs(Xp-gx)/8-.5,0,1)
    top=np.interp(ys,[0,44,52,86,92,100,104,111,117,127,133,162,168,177,184],[9.3,9.2,8.6,8.2,6.8,6.4,5.5,5.1,4.3,4,3.2,3,2,1.4,0])[:,None]+np.sin(ys/4.7)[:,None]*.35; tr=np.interp(ys,[0,40,50,62,90,110,130,150,168,186],[9,8.6,7,5.8,4.4,3.4,2.4,1.5,.7,0])[:,None]; a,b=gx-3.1,gx+3.1; on=np.clip((ys[:,None]-20)/26,0,1); on=on*on*(3-2*on); near=np.clip((np.abs(Xp-gx)-2.6)/4,0,1); ribs=((nz(7,2.1,73)-.5)*2.6+(nz(2.6,1.1,74)-.5)*1.1)*near
    z=np.where(x<a,tr+(top-tr)*np.clip((a-x)/np.maximum(a-e,.5),0,1)**.8,np.where(x<b,tr,tr*np.clip((f-x)/np.maximum(f-b,.5),0,1)**.85)); z=z*on+top*np.clip((f-x)/(f-e),0,1)**.8*(1-on); return 3+z*1.35+ribs*np.clip(z/2.5,0,1),(x>e)&(x<f)&(ys[:,None]+mid*3<187-np.clip(142-Xp,0,9)*2)
def paint():
    R,dg=relief(); up_=(Xp+mid*2.6<np.interp(Yp[:,0],[a for a,_ in RIM],[b for _,b in RIM])[:,None]+1.5).astype('float32')                     # (all that climbs is west of the ridge: to the east there is only the valley)
    m=np.zeros((h,w,3),'float32')
    def lay(k,c,g=.16): k=k[...,None]; f=1+fine*g+mid*g*.5; m[:]=m*(1-k)+(c if isinstance(c,np.ndarray) and c.ndim==3 else V(*c)*f[...,None])*k
    blend=lambda a,b,t:V(*a)*(1-t[...,None])+V(*b)*t[...,None]; soft=lambda v:np.clip(v,0,1); tone=lambda a,b,t,g=.15:blend(a,b,t)*(1+fine*g+mid*g*.55)[...,None]
    patch=lambda n,lo,k:soft((nz(n,n,40+int(n*7+lo*10))+mid*.25-lo)*k)
    # the meadow: gold, green towards the woods, and Rimewater's snow coming in by the south-west
    lay(np.ones((h,w),'float32'),tone((176,152,70),(142,142,72),patch(12,.5,4))); cold=soft((70-Yp+big*40)/50)*soft((Xp-150)/10); lay(cold*patch(8,.4,5)*.9,(226,231,234)); lay(cold*.5,(158,154,122))
    s=soft((Yp-214+big*16+(50-Xp)*.28)/24)*soft((92-Xp+big*22+(Yp-214)*.5)/26); lay(soft((s-nz(5,5,31)*.75)*4),(236,241,247),.06)
    LV=np.zeros((h,w),'float32'); gx=np.zeros((h,w),'float32')
    def face(y,deep,a,b,mask=1.,fade=None):                                # the wall under an edge: lit at the top, dark at its foot, and the shadow it throws
        mask=mask*up_; t=(Yp-y)/deep; k=(t>=0)&(t<1)&(mask>0); strata=np.sin((Yp-y)*3.1+mid*5)*.05; c=blend(a,b,soft(t*1.05))*(1+grain*.5+strata+fine*.2)[...,None]; z=k.astype('float32')
        sh=soft(1-(t-1)*deep/3.4)*(t>=1)*.5*(mask>0)*(fade is None); m[:]=m*(1-sh[...,None])+V(34,36,44)*sh[...,None]
        if fade is not None: z*=fade(t)
        lay(z,c); e=soft(1-np.abs(Yp-y-.12)/.3)*(mask>0); lay(e*.85,(246,238,212),.05)
    step=lambda y,l:np.where((Yp<y)&(up_>0),l,0)
    for y,l,deep,a,b,c1,c2 in((S1,1,3.6,(176,160,126),(84,72,60),(132,138,66),(104,124,60)),(S2,2,3.6,(182,166,134),(88,78,66),(150,152,78),(122,138,68)),(S3,3,4,(188,180,162),(84,82,80),(150,150,138),(128,138,104)),(S4,4,4,(198,191,174),(92,90,88),(172,171,160),(150,156,126)),(S5,5,4.4,(226,210,174),(110,100,84),(214,198,148),(198,172,92))):
        face(y,deep,a,b); k=(Yp<y)*up_; lay(k,tone(c1,c2,patch(9+l,.46,4))); LV=np.maximum(LV,step(y,l))
    wisp=soft((fluff-.5)*4.4)*((Yp<S3+4)&(Yp>S5))*up_*.5; lay(wisp,(236,240,243),.03)                                                  # the two steps that stand in the cloud
    # the sea of cloud: the crags' feet are lost in it
    sea=(Yp<BACK)&(up_>0); gy,gq=np.gradient(nz(13,8,5)*6+nz(5,3.4,6)*3+nz(2,1.5,7)*1.1,1/S); lit=np.clip(1+(-gy*-.16-gq*-.1),.8,1.1); cl=blend((196,210,226),(247,250,252),soft((fluff-.3)*2.6))*np.clip(lit,.86,1.05)[...,None]
    lay(sea.astype('float32'),cl,0); e=soft(1-np.abs(Yp-BACK-.1)/.35)*up_; lay(e*.8,(248,242,218),.05); LV=np.where(sea,4.6,LV)
    lost=lambda t:soft((.9-t)*2.2+(fluff-.5)*3.4*soft((t-.2)*3))*soft((1-t)*4)
    deep=(226,212,184),(134,142,158)
    # the snow above, leaning on the range
    face(S7,11,(232,232,234),(122,132,154),1.,lost); k=(Yp<S7)*up_; lay(k,tone((226,233,242),(196,204,214),patch(7,.62,5)),.05); LV=np.where(k>0,7,LV)
    for n,(x,y,a,b) in sorted(ISLES.items(),key=lambda v:v[1][1]):
        g=np.random.default_rng(len(n)*7+int(x)); q=((cx-x)/a); v=np.clip(1-np.abs(q)**2.5,0,1)**.5*b; j=np.interp(cx,np.arange(0,W+3,1.7),(g.random(int((W+3)/1.7)+1)-.5)*1.3)*(v>0); lo,hi=y+v+j,y-v+j*.6; inx=np.broadcast_to(np.abs(q)<1,(h,w))
        face(lo,8.5,*deep,inx.astype('float32'),lost); k=(inx&(Yp<lo)&(Yp>hi)).astype('float32'); lay(k,tone((222,200,136),(202,176,92),patch(5,.5,5))); e=(inx&(np.abs(Yp-hi)<.22)).astype('float32'); lay(e,(118,104,82)); LV=np.where(k>0,6,LV)
    face(S8,4,(222,224,230),(112,120,142)); k=(Yp<S8)*up_; lay(k,tone((238,243,249),(212,220,230),patch(7,.66,5))); LV=np.where(k>0,8,LV)
    a,b=NEST; v=np.clip(1-np.abs((cx-a)/19)**2.4,0,1)**.5*10.5; r=np.interp(cx,np.arange(0,W+3,2.1),(np.random.default_rng(9).random(int((W+3)/2.1)+1)-.5)*1.5)*(v>0); lo,hi=b+v+r,b-v; inx=np.broadcast_to(np.abs(cx-a)<19,(h,w)); face(lo,4.4,(214,216,224),(100,108,130),inx.astype('float32')); k=(inx&(Yp<lo)&(Yp>hi)).astype('float32'); lay(k,tone((250,252,254),(230,236,243),patch(5,.6,5))); LV=np.where(k>0,9,LV)
    # the chasm: pale mist at the bottom of a dark cut
    l=sm(CHASM,20); mn=np.interp(cx,[p[0] for p in l],[p[1] for p in l]); g=np.random.default_rng(5); j=np.interp(cx,np.arange(0,W+3,1.9),(g.random(int((W+3)/1.9)+1)-.5)*1.4); up,dn=mn-3+j,mn+3.2-j*.7; k=(Yp>up)&(Yp<dn)&(up_>0); t=(Yp-up)/(dn-up); lay(k.astype('float32'),blend((150,142,124),(36,36,48),soft(t*2.2))*(1+grain*.5)[...,None]); lay(k*soft((t-.45)*2.4)*soft((fluff-.3)*3)*.75,(198,210,222),.03); e=soft(1-np.abs(Yp-dn-.1)/.3)*up_; lay(e*.8,(214,210,160),.05); e=soft(1-np.abs(Yp-up)/.25)*up_; lay(e*.7,(60,54,46),.05)
    # the range, wherever it stands above all that, with the shadow of its foot
    R=np.maximum(R,3+(21-Xp+big*22+np.sin(Yp/9)*3+mid*3)*.72); R=R-14*np.exp(-((Xp-187)/12)**2-((Yp-64)/24)**2); R=np.minimum(R,3+np.maximum(away(PAVED+[(163,200)],R.shape)-3.6+mid*2.4,0)*.85); sd,flank=side(); R=np.where(flank,sd,R); R=R+(mid*1.5+(nz(1.1,1.1,71)-.5)*.9+fine*.25)*soft((R-5)/6); keep=((R-3)>LV*1.0+.9); foot=Image.fromarray((keep*255).astype('uint8')).resize((w//8,h//8)).filter(ImageFilter.MinFilter(7)).filter(ImageFilter.MaxFilter(7)).resize((w,h),Image.BICUBIC).filter(ImageFilter.GaussianBlur(5)); keep=np.asarray(foot).astype('float32')+mid*70+fine*40>128; keep=keep|flank; foot=Image.fromarray((keep*255).astype('uint8')); blur=np.asarray(foot.filter(ImageFilter.GaussianBlur(14))).astype('float32')/255; off=np.pad(blur,((10,0),(12,0)),'edge')[:h,:w]; m*=(1-.62*off*(1-keep))[...,None]
    rock=K.light(R,S); warm=soft((9.5-R)/5)[...,None]; rock=rock*(1-warm*.45)+(rock*V(1.12,1.02,.72))*warm*.45
    gy,gx=np.gradient(R,1/S); sh=np.clip(1.02+(gx*.5+gy*.5)/np.sqrt(gx*gx+gy*gy+1)*.95,.42,1.35); wall=soft((np.hypot(gx,gy)-.62)*1.6); hill=blend((150,146,138),(122,112,92),soft((Yp-70)/70)); veg=soft((Yp-88)/50)*(1-wall)*soft((nz(4,4,75)-.3)*4); hill=hill*(1-veg[...,None])+blend((128,140,70),(176,154,74),patch(6,.5,4))*veg[...,None]
    sn=soft((96-Yp+mid*12)/60)*(1-wall*.8)*soft((nz(3.4,3,76)+.45*soft((70-Yp)/50)-.42)*5); hill=hill*(1-sn[...,None])+V(240,245,250)*sn[...,None]; hill=hill*(sh*(1+fine*.16))[...,None]; rock=np.where(flank[...,None],hill,rock)
    under=soft(1-np.abs(dg-3.9)/1.5)*(Xp>np.interp(Yp[:,0],[q[1] for q in sm(GULLY,16)],[q[0] for q in sm(GULLY,16)])[:,None])*flank*(Yp>46); rock=rock*(1-.34*under)[...,None]                             # (under the shelf's lip, the ground drops again)
    brow=soft(1-np.abs(Xp+mid*2.6-np.interp(Yp[:,0],[a for a,_ in RIM],[b for _,b in RIM])[:,None]-1.9)/.55)*flank; rock=rock*(1-brow[...,None]*.6)+V(244,238,220)*brow[...,None]*.6; a=np.asarray(foot.filter(ImageFilter.GaussianBlur(1))).astype('float32')[...,None]/255; m=m*(1-a)+rock*a; LV=np.where(keep,np.where(flank&(dg>4.4)&(Yp>84),40,99),LV)
    g=soft((2.7-dg)*3)*soft((Yp-44+mid*3)/2)*soft((187-Yp+mid*4)/2); k=soft(1-np.abs(dg-3.1)/.8)*(Yp>46)*(Yp<185)*.55; m=m*(1-k[...,None])+V(70,80,104)*k[...,None]; m=m*(1-g[...,None])+(blend((250,252,254),(184,202,226),soft(dg/2.8))*(1+fine*.05)[...,None])*g[...,None]; LV=np.where(g>.4,98,LV)
    return np.clip(m,0,255).astype('uint8'),LV
class Ink:                                                                 # what stands on it, drawn at double size over it all, with its shadows below
    def __init__(s): s.i=Image.new('RGBA',(w*Z,h*Z)); s.d=ImageDraw.Draw(s.i); s.s=Image.new('L',(w*Z,h*Z)); s.e=ImageDraw.Draw(s.s)
    q=lambda s,p:[(x*S*Z,y*S*Z) for x,y in p]
    def poly(s,p,c,o=None,lw=2): s.d.polygon(s.q(p),fill=c); o and s.d.line(s.q(p+p[:1]),fill=o,width=lw*Z,joint='curve')
    def dot(s,x,y,r,c,o=None,lw=2): s.d.ellipse(s.q([(x-r,y-r),(x+r,y+r)]),fill=c,outline=o,width=lw*Z if o else 0)
    def line(s,p,c,lw): s.d.line(s.q(p),fill=c,width=int(lw*Z),joint='curve')
    def shade(s,p,l): [s.e.polygon(s.q([(x+t*l/6,y+t*l/6*1.05) for x,y in p]),fill=255) for t in range(7)]
    def way(s,p,wd,c,o,g): l=sm(p,90); [s.dot(x,y,wd/2+.25,o) for x,y in l[::2]]; [s.dot(x+g.uniform(-.1,.1),y+g.uniform(-.1,.1),wd/2,c) for x,y in l[::2]]; return l
    def pine(s,x,y,r,g,snow=0):
        s.shade(ring(x,y,r*.8,9),r*1.7)
        for k,c in((1,(38,74,54)),(.72,(54,98,66)),(.42,(82,128,78))): n=9; a=g.uniform(0,1); s.poly([(x-(1-k)*r*.3+math.cos(a+i*math.pi/n)*r*k*(1 if i%2 else .66),y-(1-k)*r*.3+math.sin(a+i*math.pi/n)*r*k*(1 if i%2 else .66)) for i in range(2*n)],mix(c,(236,242,246),snow*(1.3-k)))
    def larch(s,x,y,r,g): s.shade(ring(x,y,r*.8,9),r*1.4); c=g.choice(((206,150,42),(222,172,58),(190,128,40))); s.poly(rough(ring(x,y,r,9),g.randrange(999),r*.16,2),mix(c,(70,40,16),.35)); s.poly(rough(ring(x-r*.14,y-r*.14,r*.78,9),g.randrange(999),r*.16,2),c); s.poly(rough(ring(x-r*.32,y-r*.34,r*.36,7),g.randrange(999),r*.1,2),mix(c,(255,240,170),.5))
    def stone(s,x,y,r,g,c=(150,146,138)): q=rough(ring(x,y,r,7),g.randrange(999),r*.16,2); s.shade(q,r*.8); s.poly(q,mix(c,(50,46,46),.45)); s.poly([(x+(u-x)*.72-r*.16,y+(v-y)*.72-r*.18) for u,v in q],mix(c,(250,246,236),.3))
    def house(s,x,y,a,b,t,c,snow=0):
        q=rect(x,y,a,b,t); s.shade(q,2.2); z=[((q[0][0]+q[3][0])/2,(q[0][1]+q[3][1])/2),((q[1][0]+q[2][0])/2,(q[1][1]+q[2][1])/2)]; s.poly(q,mix(c,(30,20,20),.22)); s.poly([q[0],q[1],z[1],z[0]],mix(c,(255,236,206),.24))
        for k in range(1,int(a)): u=k/int(a); e=lambda i,j:(q[i][0]+(q[j][0]-q[i][0])*u,q[i][1]+(q[j][1]-q[i][1])*u); s.line([e(0,1),e(3,2)],mix(c,(20,14,14),.38),1)
        s.line(z,mix(c,(255,244,220),.5),3); s.line(q+q[:1],(52,36,30),3); k=(z[0][0]*.7+z[1][0]*.3,z[0][1]*.7+z[1][1]*.3-.5); s.poly(rect(*k,.8,.8,t),(120,112,106),(52,40,36),1)
    def bridge(s,a,b):
        n=math.dist(a,b); t=math.atan2(b[1]-a[1],b[0]-a[0]); nx,ny=-math.sin(t),math.cos(t); f=lambda u,k:(a[0]+(b[0]-a[0])*u+nx*k,a[1]+(b[1]-a[1])*u+ny*k+math.sin(u*math.pi)*.5); s.shade([f(0,-.6),f(1,-.6),f(1,.6),f(0,.6)],1.2)
        m=int(n/.55); [s.poly([f(i/m,-.62),f((i+.72)/m,-.62),f((i+.72)/m,.62),f(i/m,.62)],((172,128,80),(154,112,70),(186,144,94))[i%3],(84,58,38),1) for i in range(m)]; [s.line([f(i/16,k) for i in range(17)],(96,66,42),2) for k in(-.85,.85)]; [s.dot(*f(u,k),.3,(92,62,40)) for u in(0,1) for k in(-.9,.9)]
    def stairs(s,x,y,a,n): q=rect(x,y,a,n); s.shade(q,.8); s.poly(q,(206,186,146),(84,70,54),2); [s.line([(x-a/2,y-n/2+i*n/7),(x+a/2,y-n/2+i*n/7)],(132,112,84),2) for i in range(1,7)]
    def mouth(s,x,y,r): q=rough(ring(x,y,r*1.5,12),int(x+y),r*.2,3); s.poly(q,(136,130,122),(54,48,46),3); s.poly([(x-r*.9,y+r*.9),(x-r*.85,y-r*.3),(x-r*.4,y-r*.85),(x+r*.4,y-r*.85),(x+r*.85,y-r*.3),(x+r*.9,y+r*.9)],(20,17,22),(40,34,34),3)
def things(LV):
    i=Ink(); g=random.Random(7); at=lambda x,y:LV[min(h-1,max(0,int(y*S))),min(w-1,max(0,int(x*S)))]; rows=[]
    for p,wd in WAYS:
        up=min(y for _,y in p)<60; rows.append((i.way(p,wd,(206,190,158) if up and p[0][1]<50 else (178,142,94),(132,104,68) if not(up and p[0][1]<50) else (168,160,150),g),wd))
    l=sm(PAVED,60); rows.append((l,4)); [i.dot(x,y,1.75,(112,98,78)) for x,y in l[::2]]
    for (x,y),t in every(l,.62): [i.poly(rough(rect(x-math.sin(t)*o,y+math.cos(t)*o,.5,.62,t+g.uniform(-.2,.2)),g.randrange(999),.05,1),mix((168,158,140),(206,198,180),g.random())) for o in(-1.15,-.38,.38,1.15)]
    rows.append((i.way(TO_PASS,1.8,(178,142,94),(132,104,68),g),2))
    for x,y,a,n in((120,178,3.6,5),(98,161.4,3.6,5),(96,127.4,3.4,5),(117.6,109,3.4,5),(102,99.6,3.4,5),(89,35.8,3.2,5),(80.6,29,3,4.6)): i.stairs(x,y,a,n); rows.append(([(x,y)],6))
    spots=[(*NEST,20),(SPIRE[0],SPIRE[1],11),(34,172,5),(43,118,8),(184,38,9),(178,203,9),(113,197.5,11),(98,197.5,11),(128,197.5,10),(44,139,8),(40,64,4),(48,38,4)]+[(x,y,2.6) for x,y in((139,183),(112,172),(134,160),(86,132),(132,113))]
    def free(x,y,r):
        v=at(x,y); return v<50 and all(at(x+a,y+b)==v for a,b in((r,0),(-r,0),(0,r+.6),(0,-r-1))) and not(abs(y-np.interp(x,[p[0] for p in CHASM],[p[1] for p in CHASM]))<4+r and x<152) and all(math.dist((x,y),q[:2])>q[2]+r for q in spots) and all(min(math.dist((x,y),p) for p in l[::3])>wd/2+r+.4 for l,wd in rows)
    def grow(n,f,r0,r1,lv,box,clump=0):
        k=0
        for _ in range(n*30):
            if k>=n: return
            x,y,r=g.uniform(box[0],box[2]),g.uniform(box[1],box[3]),g.uniform(r0,r1)
            if clump and math.sin(x*.23+y*.17)+math.sin(x*.13-y*.25)<clump-1.4: continue
            if at(x,y) in lv and free(x,y,r): f(x,y,r); spots.append((x,y,r*.55)); k+=1
    P_=lambda x,y,r:i.pine(x,y,r,g,.5 if y<60 or(x<74 and y>216) else 0); L_=lambda x,y,r:i.larch(x,y,r,g); R_=lambda x,y,r:i.stone(x,y,r,g,(168,164,156) if y<128 else (150,142,126))
    grow(210,P_,1.1,2,(1,2),(22,128,150,186),1); grow(110,L_,1,1.8,(1,2),(22,128,150,186),1); grow(36,P_,1.1,1.9,(0,),(40,186,206,250),.8); grow(34,L_,1,1.8,(0,),(70,186,206,240)); grow(60,P_,1.1,1.9,(0,),(160,0,206,186),.8); grow(34,L_,1,1.7,(0,),(160,70,206,186)); grow(40,R_,.5,1.5,(3,4),(24,90,150,128)); grow(34,R_,.4,1.2,(0,1,2),(24,128,206,250)); grow(18,R_,.5,1.3,(7,8),(30,2,150,48)); grow(9,R_,.4,.9,(5,),(24,86,140,100)); grow(20,P_,.8,1.3,(3,4),(24,90,150,128))
    grow(34,P_,.9,1.6,(40,),(138,84,172,182)); grow(16,L_,.9,1.5,(40,),(138,110,172,182)); grow(14,R_,.5,1.2,(40,),(138,84,172,182))
    grass=lambda x,y,r:[i.line([(x+k*.25,y),(x+k*.4,y-r)],g.choice(((206,184,98),(150,150,74),(222,200,120))),1.6) for k in(-1,0,1)]
    grow(420,grass,.5,1,(0,1,2,5,6),(24,50,206,216))
    # the sky's own: the nest and who is tied in it, the Spire, the watchman's post
    x,y=NEST; q=rough(oval(x,y,9.6,6.6),3,.5,2); i.shade(q,1.6); i.poly(q,(118,98,78),(60,46,38),2)
    for k in range(190): t=g.uniform(0,6.283); a=g.uniform(.72,1.02); u,v=x+math.cos(t)*9.6*a,y+math.sin(t)*6.6*a; s=t+1.57+g.uniform(-.5,.5); z=g.uniform(.8,2); i.line([(u-math.cos(s)*z,v-math.sin(s)*z*.8),(u+math.cos(s)*z,v+math.sin(s)*z*.8)],g.choice(((150,126,98),(96,76,60),(186,164,132),(128,104,80))),2)
    i.poly(rough(oval(x,y,6.6,4.2),5,.3,2),(92,76,64)); wing=lambda d:[(x-1.5,y-.6*d),(x+1.6,y-2.6*d),(x+.2,y-4.6*d),(x-3,y-4.9*d),(x-6.6,y-3.5*d),(x-5.4,y-2.3*d),(x-3.2,y-1.2*d)]
    i.poly([(x-3,y-1.1),(x-8,y-1.9),(x-8.9,y),(x-8,y+1.9),(x-3,y+1.1)],(176,190,204),(92,104,120),2)
    for d in(1,-1): i.poly(sm(wing(d)+[wing(d)[0]],6)[:-1],(206,216,226),(92,104,120),2); [i.line([(x-.5-k*.9,y-1.5*d),(x-1.2-k*1.2,y-(4.5-k*.2)*d)],(148,164,182),2) for k in range(4)]
    i.poly(rough(oval(x-.4,y,3.7,1.8),2,.1,2),(236,241,246),(92,104,120),2); i.dot(x+3.9,y-.1,1.25,(240,244,248),(92,104,120)); i.poly([(x+4.9,y-.6),(x+6.5,y),(x+4.9,y+.5)],(226,180,84),(120,84,40),1); i.dot(x+4.2,y-.45,.2,(30,34,44)); i.line([(x+1,y+1.6),(x+4,y+5),(x+8,y+8)],(70,72,80),3)
    x,y,r=SPIRE; i.shade(ring(x,y,r,40),5)
    for k in range(8): t=.39+k*.785; i.poly(rect(x+math.cos(t)*r,y+math.sin(t)*r,2.6,1.7,t),(152,154,162),(66,68,78),2)
    for k,c in((1,(178,178,186)),(.8,(152,154,164)),(.58,(190,190,196))): i.dot(x,y,r*k,c,(70,72,84),3); [i.line([(x+math.cos(t)*r*k,y+math.sin(t)*r*k),(x+math.cos(t)*r*(k-.17),y+math.sin(t)*r*(k-.17))],(112,114,126),1) for t in np.arange(0,6.28,.3)]
    i.dot(x,y,r*.4,(32,44,74),(70,72,84),3); [i.line([(x+math.cos(t*.5+k)*r*.37*(1-t/9),y+math.sin(t*.5+k)*r*.37*(1-t/9)) for t in range(9)],(160,196,232),3) for k in(0,2.09,4.19)]; i.poly(rect(x,y+r,3.2,2.4),(196,194,192),(66,64,70),2); i.poly(rect(x,y+r+.1,1.9,2),(20,20,30)); [i.poly(rect(x,y+r+1.7+k*.6,4+k*.6,.55),(186-k*12,184-k*12,182-k*10),(96,94,96),1) for k in range(3)]
    i.house(48,36.5,5,3.6,.15,(132,104,80)); i.line([(43,40.6),(53,42.4)],(96,70,48),3)
    for x,y,a,b,t,c in((63.6,70.6,5,3.8,-.17,(198,62,48)),(70.6,74.6,5,3.8,.24,(44,142,128)),(89.6,70.2,6,3.8,-.14,(206,72,50)),(101.6,70,6,3.8,.1,(64,104,178)),(91,76.6,5,3.6,.17,(224,158,48)),(123.6,70.8,4.6,3.8,.2,(226,152,46)),(83,56.8,5,3.6,.07,(148,78,138)),(109,56.8,4.8,3.6,-.1,(204,66,52))): i.house(x,y,a,b,t,c)
    for a,b in((75,67),(85,69.4)),((105,68.6),(117,67.4)),((88,58),(102,56)): l=[(a[0]+(b[0]-a[0])*t/10,a[1]+(b[1]-a[1])*t/10+math.sin(t/10*3.14)*1) for t in range(11)]; i.line(l,(110,84,60),1.4); [i.poly([l[k],l[k+1],((l[k][0]+l[k+1][0])/2,l[k][1]+1)],((206,64,52),(238,190,70),(70,120,186),(240,238,228))[k%4]) for k in range(10)]
    for a,b in BRIDGES: i.bridge(a,b)
    i.bridge((106,147.4),(106,139.4)); i.mouth(30,62,2.4); i.bridge((33,63.4),(34.6,64)); i.mouth(34,172,3)
    # the fall that goes up: out of the range into the chasm, and each gust sends it back into the air
    i.poly(rough([(22,139),(27,138.4),(33,141),(36,144),(35.6,147),(31,147.4),(27,145),(22,144.4)],2,.4,2),(108,166,198),(70,100,122),2); [i.line(sm([(22,140+k*.8),(28,140.4+k*.9),(33.4,144+k*.6)],8),(188,222,238),1.6) for k in range(5)]
    up=lambda t,k:(35+t*13+k*t*4.6-t*t*2,146-t*25+t*t*8+k*t*2.6)
    for k in range(-9,10): u=k/9; z=g.uniform(.72,1); i.line([up(t/16*z,u) for t in range(17)],(236,246,252,int(210-90*abs(u))),g.uniform(2,5))
    for _ in range(190): t=g.uniform(.5,1.25); x,y=up(t,g.uniform(-1.3,1.3)); i.dot(x+g.gauss(0,.8),y+g.gauss(0,.8),g.uniform(.12,.5)*(1.5-t),(242,249,253,g.randrange(130,240)))
    for k,(x,y) in enumerate(((38,117),(42,120),(46.5,117.4),(49,121),(42.6,114.6))): i.stone(x,y,1.7,g,(178,174,164)); i.dot(x-.2,y-.2,.5,(36,32,36))
    for x,y in((139,183),(112,172),(134,160),(86,132),(132,113)): i.stone(x,y,1.6,g,(172,166,152)); i.poly(oval(x-.2,y-.4,.95,.7),(176,222,240),(206,164,78),2)
    # in the valley and the meadow
    i.house(184,36,9,6,.05,(140,102,74)); i.house(184,43.6,8,3.4,.03,(158,128,92)); [i.stone(200+g.uniform(-3,3),24+g.uniform(-3.4,3.4),g.uniform(.5,1.4),g) for _ in range(34)]
    i.poly(rough(oval(113,197.6+5.6,18,3.8),4,.6,3),(184,156,104)); [i.line([(99+k*6,200+k%2),(103+k*6,206-k%2)],(146,118,76),2) for k in range(5)]; i.dot(113,203,.9,(70,64,62),(140,132,122))
    q=rough(oval(180,204,12,2.2,.06),12,.4,2); i.poly(q,(24,24,34),(196,186,150),2); i.poly(rect(168,197.6,4.4,2.6,.2),(176,120,70),(60,40,30),2); i.poly(rect(167.2,197.4,2.6,2.6,.2),(232,220,190),(90,70,50),1)
    return i
def draw():
    m,LV=paint(); m=Image.fromarray(m); i=things(LV); m.paste((26,28,40),(0,0),i.s.resize((w,h),Image.LANCZOS).filter(ImageFilter.GaussianBlur(1.6)).point(lambda v:v*105//255)); t=i.i.resize((w,h),Image.LANCZOS); m.paste(t,(0,0),t); return m
def oval(x,y,a,b,t=0,n=28): return [(x+a*math.cos(k*6.2832/n)*math.cos(t)-b*math.sin(k*6.2832/n)*math.sin(t),y+a*math.cos(k*6.2832/n)*math.sin(t)+b*math.sin(k*6.2832/n)*math.cos(t)) for k in range(n)]
if __name__=='__main__':
    m=draw()
    if CLEAN: m.save(sys.argv[1],quality=92); sys.exit()
    SITES=((76,5,'El nido','Más adentro, pegado a la montaña'),(128,18,'La Aguja del Cielo','Ahora a la derecha del nido'),(40,36,'La caseta del vigía','Al borde de la nieve'),(95,62,'La Calma','Las ocho casas, sobre la nube'),(25,70,'La boca de la cordillera','Lleva al valle de la riada'),(31,113,'Las piedras que silban','Dentro de la nube'),(28,128,'La cascada que sube','La racha la devuelve al aire'),(115,139,'La sima y su puente','Como estaba'),(42,178,'La cueva de la osa','En el pinar'),(133,118,'El barranco del trineo','Baja por la ladera de la montaña'),(190,120,'El valle del camino','Se ensancha y se estrecha'),(197,37,'La casa de postas','Donde cambiaban de bestias'),(200,14,'El paso al puerto','Tapado por un derrumbe'),(113,212,'El campo de los viajeros','En el prado'),(192,212,'Odo y la grieta','Junto al camino'),(150,240,'El monte de la cueva','El que comparten cuatro zonas'))
    sheet(m,'El Risco del Vendaval, dibujado de nuevo',[q[:2] for q in SITES],((170,2,'A La bajada','mt'),(208,187,'A Las cuestas','rm'),(44,254,'A Rimewater','lb')),[q[2:] for q in SITES],(),0,760,114).save(sys.argv[1],quality=88)
