"""The whole island of wind, from when it was one: python tools/planos/zonas/viento_grupos.py <whole.jpg> <groups.jpg>
The city in the middle and five groups of wild islands round it, one for each place where the city stops. The ground is painted once, whole, and then cut: so every piece, and all that is on it, fits. One square is 1.5 m."""
import sys,math,random
import numpy as np
from PIL import Image,ImageDraw,ImageFilter,ImageChops
import viento as V
F,INK,mix,sm=V.F,V.INK,V.mix,V.sm
S=6; MW,MH=476,336; SZ=(MW*S,MH*S); OX,OY=84,61                            # where the city's own plan goes
P=lambda q:[(x*S,y*S) for x,y in q]
SEED=dict(rayo=[(58,66),(108,42),(152,62),(100,92),(44,112),(84,134),(34,158)],planta=[(202,42),(258,36),(224,84),(282,78),(312,44),(180,92)],exilio=[(358,82),(402,118),(442,166),(384,166),(362,212),(408,212)],
    feria=[(330,272),(276,292),(302,246),(224,294),(252,250),(356,250)],horca=[(172,292),(190,250),(118,276),(74,252),(40,204),(92,200),(134,238)])
NAME=dict(rayo='Rayo',planta='Planta',exilio='Los desterrados',feria='La feria',horca='El Risco de la Horca'); G=list(SEED); RG=np.random.default_rng(4)
def noise(cell,amp):
    a=Image.fromarray((RG.random((MH*S//cell+3,MW*S//cell+3))*255).astype('uint8')).resize((SZ[0],SZ[1]),Image.BICUBIC); return (np.asarray(a,dtype='float32')/127.5-1)*amp
yy,xx=np.mgrid[0:SZ[1],0:SZ[0]].astype('float32')/S
wx=xx+noise(200,10)+noise(50,2.6); wy=yy+noise(200,10)+noise(50,2.6)
ALL=[(g,p) for g in G for p in SEED[g]]; best=np.full(xx.shape,1e9,'float32'); LAB=np.zeros(xx.shape,'int16')
for i,(g,(a,b)) in enumerate(ALL): r=(wx-a)**2+(wy-b)**2; m=r<best; best[m]=r[m]; LAB[m]=i+1
t=np.clip((xx+noise(60,2.5)-14)/448,1e-4,1); half=150*np.where(t<.42,np.sqrt(np.clip(1-((.42-t)/.42)**2.4,0,1)),np.clip(1-((t-.42)/.58)**2,0,1)); LAB[np.abs(yy+noise(50,4)-168)>half]=0; LAB[(xx<14)|(xx>462)]=0
city=Image.new('L',SZ); cd=ImageDraw.Draw(city); [cd.polygon(P([(x+OX,y+OY) for x,y in q]),fill=255) for q in V.CUT.values()]; CITY=np.asarray(city.filter(ImageFilter.MaxFilter(5)))>0; LAB[CITY]=99
GROUP=np.zeros(xx.shape,'int8')
for i,(g,_) in enumerate(ALL): GROUP[LAB==i+1]=G.index(g)+1
lab=lambda x,y:int(LAB[min(SZ[1]-1,max(0,int(y*S))),min(SZ[0]-1,max(0,int(x*S)))])
g=random.Random(7)
def spots(k,n,r,gap,taken):
    """places on a group's ground, clear of the cracks"""
    o=[]; t=0
    while len(o)<n and t<6000:
        t+=1; x,y=g.uniform(4,MW-4),g.uniform(4,MH-4); l=lab(x,y)
        if l in(0,99) or ALL[l-1][0]!=k or any(lab(x+r*math.cos(a),y+r*math.sin(a))!=l for a in(0,.8,1.6,2.4,3.1,3.9,4.7,5.5)) or any(math.hypot(x-a,y-b)<max(gap,q+r) for a,b,q in taken): continue
        o.append((x,y)); taken.append((x,y,r))
    return o
BASE=dict(rayo=(146,148,176),planta=(104,152,84),exilio=(196,198,160),feria=(226,194,128),horca=(98,92,92))
def paint():
    """all the ground in one piece, with no cracks"""
    m=Image.new('RGB',SZ,(170,200,126)); tex=noise(70,1)*.6+noise(18,1)*.4
    a=np.asarray(m).astype('float32').copy()
    for i,k in enumerate(G): c=np.array(BASE[k],'float32'); M=GROUP==i+1; a[M]=c
    a+=tex[...,None]*9; m=Image.fromarray(np.clip(a,0,255).astype('uint8')); d=ImageDraw.Draw(m); el=lambda x,y,u,v,**k:d.ellipse(P([(x-u,y-v),(x+u,y+v)]),**k)
    def ruin(x,y,r=3.4):                                                   # a tower from when it was all one city
        d.ellipse(P([(x-r+1,y-r+1.4),(x+r+2,y+r+2.4)]),fill=mix(m.getpixel((int(x*S),int(y*S))),(30,34,40),.35)); o=[(x+r*math.cos(t*math.pi/4+.39),y+r*math.sin(t*math.pi/4+.39)) for t in range(8)]; d.polygon(P(o),fill=(122,114,112)); d.line(P([o[j%8] for j in range(1,7)]),fill=(244,240,230),width=9,joint='curve'); d.line(P([o[j%8] for j in range(1,7)]),fill=(110,102,104),width=2)
    T=[]                                                                   # RAYO: bare charged rock, pools like mirrors
    for x,y in spots('rayo',9,7,15,T): u=g.uniform(4,6.5); el(x,y,u,u*.6,fill=(196,214,238),outline=(108,110,146),width=3); d.chord(P([(x-u,y-u*.6),(x+u,y+u*.6)]),200,320,fill=(236,244,252))
    SP=spots('rayo',20,3.4,9,T)
    for x,y in SP: d.polygon(P([(x-1.8,y+1.6),(x+3.6,y+2.6),(x+1.8,y+1.6)]),fill=(96,98,124)); d.polygon(P([(x-2,y+1.8),(x-.3,y-5),(x+2,y+1.8)]),fill=(92,88,122),outline=(44,42,66),width=2); d.polygon(P([(x-.3,y-5),(x+.5,y-1.6),(x-.9,y-1.6)]),fill=(255,236,130))
    for x,y in spots('rayo',5,4.5,20,T): ruin(x,y)
    T=[]                                                                   # PLANTA: a wood hanging from the great tree's highest boughs
    PR=spots('planta',5,4.5,20,T); R=random.Random(3)
    for _ in range(620):
        x,y=R.uniform(150,345),R.uniform(10,118); l=lab(x,y)
        if l in(0,99) or ALL[l-1][0]!='planta' or any(math.hypot(x-a,y-b)<7 for a,b in PR): continue
        r=R.uniform(2.2,4)
        if any(lab(x+u*(r+1.4),y+v*(r+1.4))!=l for u,v in((1,0),(-1,0),(0,1),(0,-1))): continue
        el(x+1,y+1.3,r,r,fill=(58,96,60)); el(x,y,r,r,fill=R.choice(((74,134,70),(92,150,78),(64,120,72),(116,164,80)))); el(x-r*.3,y-r*.3,r*.4,r*.4,fill=(138,184,98))
    for x,y in PR: ruin(x,y)
    for q in(((176,26),(206,52),(236,60),(262,84),(300,92)),((240,18),(252,48),(228,76),(206,100)),((322,30),(300,58),(272,62),(250,92))): z=P(sm(q)); d.line(z,fill=(70,50,38),width=22,joint='curve'); d.line(z,fill=(136,100,68),width=14,joint='curve')
    T=[]                                                                   # THE EXILES: pale cliffs, and what was left of those who tried to come back
    for x,y in spots('exilio',5,4.5,20,T): ruin(x,y)
    for x,y in spots('exilio',16,3,8,T): el(x,y,3,2.2,fill=(160,182,112))
    for x,y in spots('exilio',8,4,14,T): el(x,y,2.6,2.1,fill=(150,118,80),outline=(92,70,50),width=3); [el(x+u,y+v,.7,.9,fill=(250,248,238)) for u,v in((-.8,0),(.7,-.4),(.2,.8))]
    for x,y in spots('exilio',8,6,17,T):
        t=g.uniform(0,6); r=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t))
        for k in(-1,1): w=[r(1.4,.4*k),r(.4,5.4*k),r(-1.6,5*k if k>0 else 3.2*k),r(-1.6,.4*k)]; d.polygon(P(w),fill=(240,230,204),outline=(110,78,54),width=3); d.line(P([w[0],w[2]]),fill=(110,78,54),width=2)
        d.line(P([r(2.4,0),r(-3.4,0)]),fill=(110,78,54),width=5)
    T=[]                                                                   # THE FAIR: dunes, and towers sunk in them
    FR=spots('feria',7,5,20,T); y=200
    while y<326:
        q=[(x,y+4*math.sin(x/19+y)+2*math.sin(x/7)) for x in range(196,400,3)]
        for (a,b),(c,e) in zip(q,q[1:]):
            if lab(a,b) not in(0,99) and lab(c,e) not in(0,99) and ALL[lab(a,b)-1][0]==ALL[lab(c,e)-1][0]=='feria' and math.sin(a/23+y*1.7)>-.45: d.line(P([(a,b+.9),(c,e+.9)]),fill=(202,164,100),width=9); d.line(P([(a,b),(c,e)]),fill=(246,222,164),width=6)
        y+=7.5
    for x,y in FR: ruin(x,y,3.8); d.chord(P([(x-5.4,y-1),(x+5.4,y+6)]),180,360,fill=(238,208,144))
    T=[]                                                                   # GALLOWS: dead trees, black pools
    for x,y in spots('horca',8,7,18,T): u=g.uniform(4,6.5); el(x,y,u,u*.6,fill=(40,42,54),outline=(66,60,62),width=3)
    for x,y in spots('horca',6,4.5,22,T): ruin(x,y)
    for x,y in spots('horca',46,2.6,6,T):
        for t in(-2.4,-1.9,-1.45,-1.1,-.6): r=g.uniform(2.4,4.4); d.line(P([(x,y),(x+r*math.cos(t),y+r*math.sin(t))]),fill=(42,34,38),width=3)
        d.line(P([(x,y+2.4),(x,y-.4)]),fill=(42,34,38),width=6)
    w=sm([(84+OX,159+OY),(162,236),(150,252),(158,270),(146,288),(150,330)]); d.line(P(w),fill=(66,76,84),width=19,joint='curve'); d.line(P(w),fill=(96,172,208),width=12,joint='curve')                  # the city's stream goes on to the edge
    c=V.draw(True).resize((V.MW*S,V.MH*S),Image.LANCZOS); l=Image.new('RGB',SZ); l.paste(c,(OX*S,OY*S)); m.paste(l,(0,0),city); return m,SP
ART,SPIKES=paint()
def bolt(d,a,b,w=5):
    r=random.Random(repr(a)); q=[a]+[(a[0]+(b[0]-a[0])*t+r.uniform(-2,2),a[1]+(b[1]-a[1])*t+r.uniform(-2,2)) for t in(.2,.4,.6,.8)]+[b]; z=P(q); d.line(z,fill=(255,232,120),width=w+4,joint='curve'); d.line(z,fill=(255,255,240),width=w,joint='curve')
def puffs(m,mask,n,c,al,seed,size=1):
    r=random.Random(seed); l=Image.new('L',m.size); e=ImageDraw.Draw(l); k=0
    while k<n:
        x,y=r.randrange(m.width),r.randrange(m.height)
        if mask is not None and not mask[y,x]: continue
        k+=1
        for _ in range(7): u,v,w=x+r.gauss(0,60*size),y+r.gauss(0,16*size),r.uniform(18,42)*size; e.ellipse([u-w*1.3,v-w*.6,u+w*1.3,v+w*.6],fill=al)
    m.paste(c,(0,0),l.filter(ImageFilter.GaussianBlur(14*size)))
def whole():
    r=random.Random(3); m=Image.new('RGB',SZ,(160,188,146)); d=ImageDraw.Draw(m)
    for _ in range(700): x,y,w=r.uniform(-5,MW),r.uniform(-5,MH),r.uniform(3,10); d.polygon(P([(x,y),(x+w,y+1),(x+w-1,y+w*.7),(x-1,y+w*.6)]),fill=r.choice(((166,188,126),(190,188,122),(130,164,112),(150,176,120),(178,170,118))))
    m=Image.blend(m.filter(ImageFilter.GaussianBlur(3)),Image.new('RGB',SZ,(176,206,222)),.4); M=Image.fromarray(((LAB>0)*255).astype('uint8')); sh=ImageChops.offset(M,130,120).filter(ImageFilter.GaussianBlur(20)).point(lambda v:v*.5); sh.paste(0,(0,0,130,SZ[1])); sh.paste(0,(0,0,SZ[0],120)); m.paste((52,76,84),(0,0),sh); puffs(m,None,16,(250,252,253),130,5)
    for i in range(66,0,-3): m.paste(mix((132,112,98),(74,62,62),i/66) if i%4 else (92,78,74),(0,0),ImageChops.offset(M,0,i))
    m.paste(ART,(0,0),M); E=np.zeros(LAB.shape,bool); E[:-1]|=LAB[:-1]!=LAB[1:]; E[:,:-1]|=LAB[:,:-1]!=LAB[:,1:]; B=np.zeros(LAB.shape,bool); B[:-1]|=(GROUP[:-1]!=GROUP[1:]); B[:,:-1]|=(GROUP[:,:-1]!=GROUP[:,1:]); O=np.zeros(LAB.shape,bool); O[:-1]|=(LAB[:-1]>0)!=(LAB[1:]>0); O[:,:-1]|=(LAB[:,:-1]>0)!=(LAB[:,1:]>0)
    im=lambda a,n:Image.fromarray((a*255).astype('uint8')).filter(ImageFilter.MaxFilter(n)); m.paste((112,78,54),(0,0),im(E&~O,7)); m.paste((94,62,44),(0,0),im(B&~O,13)); m.paste((238,242,222),(0,0),im(O,7)); d=ImageDraw.Draw(m)
    for a,b in((0,5),(3,9),(7,12)): a,b=SPIKES[a],min((p for p in SPIKES if p!=SPIKES[a]),key=lambda p:abs(math.dist(p,SPIKES[a])-22)); bolt(d,(a[0],a[1]-5),(b[0],b[1]-5),3)
    puffs(m,GROUP==1,9,(92,96,128),120,8); puffs(m,GROUP==5,15,(178,182,196),130,9)
    return m
HIDE=dict(rayo=(.8,.72),planta=(.13,.25),exilio=(.85,.22),feria=(.84,.74),horca=(.2,.84))
def group(k,W,H,ground):
    """a group as it is now: its pieces, each pushed away from the middle, over the country where it stays"""
    n=G.index(k)+1; ids=[i+1 for i,(q,_) in enumerate(ALL) if q==k]; m=ground(W,H); ys,xs=np.nonzero(GROUP==n); z=min(.74,1000/(np.ptp(xs)*1.3),730/(np.ptp(ys)*1.27)); cx,cy=xs.mean(),ys.mean(); r=random.Random(k); put=[]
    for i in ids:
        ys,xs=np.nonzero(LAB==i)
        if len(ys)<4000: continue
        x0,x1,y0,y1=xs.min(),xs.max()+1,ys.min(),ys.max()+1; a=ART.crop((x0,y0,x1,y1)); M=Image.fromarray(((LAB[y0:y1,x0:x1]==i)*255).astype('uint8')); w,h=int((x1-x0)*z),int((y1-y0)*z); px,py=xs.mean(),ys.mean(); put.append([y0,a.resize((w,h),Image.LANCZOS),M.resize((w,h),Image.LANCZOS),W/2+((px-cx)*1.42+x0-px)*z,H/2-12+((py-cy)*1.38+y0-py)*z+r.uniform(-12,12),i])
    u=W/2-(min(p[3] for p in put)+max(p[3]+p[1].width for p in put))/2; v=H/2-16-(min(p[4] for p in put)+max(p[4]+p[1].height for p in put))/2
    for p in put: p[3]+=u; p[4]+=v
    mid=lambda p:(p[3]+p[1].width/2,p[4]+p[1].height/2); IN=[0]; LINK=[]           # each island joined to the nearest one
    while len(IN)<len(put): a,b=min(((a,b) for a in IN for b in range(len(put)) if b not in IN),key=lambda e:math.dist(mid(put[e[0]]),mid(put[e[1]]))); IN.append(b); LINK.append((mid(put[a]),mid(put[b])))
    at=lambda a,b,t:(a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t)
    sh=Image.new('L',(W,H)); [sh.paste(120,(int(x+70),int(y+64)),M) for _,a,M,x,y,i in put]; m.paste((34,46,58),(0,0),sh.filter(ImageFilter.GaussianBlur(14)))
    mm=Image.new('L',SZ); ImageDraw.Draw(mm).polygon(P([(x+OX,y+OY) for x,y in V.CUT[k]]),fill=255); bb=mm.getbbox(); w,h=int((bb[2]-bb[0])*z),int((bb[3]-bb[1])*z); fx,fy=HIDE[k]      # the lost piece of the city, among them
    put.append([bb[1]+9999,ART.crop(bb).resize((w,h),Image.LANCZOS),mm.crop(bb).resize((w,h),Image.LANCZOS),fx*W-w/2,fy*H-h/2,0])
    for _,a,M,x,y,i in sorted(put,key=lambda p:p[0]):
        for j in range(38,0,-2): m.paste(mix((132,112,98),(70,58,58),j/38) if j%4 else (92,78,74),(int(x),int(y+j)),M)
        if k=='feria':                                                     # sand over the edges
            f=np.asarray(M)>128; q=ImageDraw.Draw(m)
            for c in range(M.width//5,M.width-30,M.width//2):
                e=Image.new('L',(W,H)); q=ImageDraw.Draw(e)
                for w in range(0,34,2):
                    v=np.nonzero(f[:,c+w])[0]
                    if v.size: L=120+26*math.sin(w*1.3+c); [q.line([(x+c+w,y+v.max()-3+L*t/12),(x+c+w,y+v.max()-3+L*(t+1)/12)],fill=int(250*(1-t/12)),width=2) for t in range(12)]
                m.paste((246,218,156),(0,0),e.filter(ImageFilter.GaussianBlur(1.5)))
        m.paste(a,(int(x),int(y)),M); o=ImageChops.subtract(M,M.filter(ImageFilter.MinFilter(5))); m.paste((240,244,226),(int(x),int(y)),o)
    d=ImageDraw.Draw(m)
    if k=='planta':                                                        # the boughs that hold them together
        for a,b in LINK: u,v=at(a,b,.22),at(a,b,.78); q=sm([u,((u[0]+v[0])/2+10,(u[1]+v[1])/2+22),v]); d.line(q,fill=(64,46,36),width=15,joint='curve'); d.line(q,fill=(130,96,64),width=9,joint='curve')
    if k=='rayo':
        for a,b in LINK: u,v=at(a,b,.3),at(a,b,.7); bolt(d,(u[0]/S,u[1]/S),(v[0]/S,v[1]/S),4)
        puffs(m,None,7,(84,88,120),130,3)
    if k=='horca': puffs(m,None,16,(176,180,194),140,6)
    return m,put
def land(c,f):
    def go(W,H): m=Image.new('RGB',(W,H),c); f(m,ImageDraw.Draw(m),random.Random(2),W,H); return Image.blend(m.filter(ImageFilter.GaussianBlur(4)),Image.new('RGB',(W,H),(180,206,222)),.3)
    return go
def g_rayo(m,d,r,W,H): [d.line([(0,y),(W,y+r.uniform(-20,20))],fill=(206,214,232),width=5) for y in range(0,H,38)]
def g_planta(m,d,r,W,H):
    for _ in range(900): x,y,w=r.uniform(0,W),r.uniform(0,H),r.uniform(14,40); d.ellipse([x-w,y-w,x+w,y+w],fill=r.choice(((62,112,62),(78,132,70),(52,98,58),(92,142,74))))
def g_exilio(m,d,r,W,H): d.polygon([(0,0),(W*.34,0),(W*.3,H*.3),(W*.4,H*.6),(W*.33,H),(0,H)],fill=(196,186,150)); d.line([(W*.34,0),(W*.3,H*.3),(W*.4,H*.6),(W*.33,H)],fill=(238,240,232),width=16)
def g_feria(m,d,r,W,H): [d.line([(x,y+10*math.sin(x/70+y)) for x in range(0,W+20,20)],fill=(204,172,112),width=8) for y in range(0,H,44)]
def g_horca(m,d,r,W,H):
    for _ in range(700): x,y,w=r.uniform(0,W),r.uniform(0,H),r.uniform(8,24); d.ellipse([x-w,y-w,x+w,y+w],fill=r.choice(((84,70,66),(98,80,68),(70,64,66),(112,88,66))))
LAND=dict(rayo=land((188,198,222),g_rayo),planta=land((66,116,64),g_planta),exilio=land((92,146,178),g_exilio),feria=land((222,190,130),g_feria),horca=land((90,76,70),g_horca))
SAY=dict(rayo=('Rayo, las islas cargadas','Los rayos saltan de una isla a otra: por ahí no se cruza','hasta que han pasado'),planta=('Planta, el bosque colgante','Las ramas más altas del gran árbol las alcanzaron:','se va de una a otra por ellas'),exilio=('Los desterrados, las alas de madera','Las hicieron los que nacieron sin ellas,','para intentar volver'),feria=('La feria, las dunas que caen','El viento empuja la arena hasta el borde. Hay torres','enterradas'),horca=('El Risco de la Horca, la niebla','Árboles muertos y charcas negras. Casi no se ve','la isla siguiente'))
def dot(d,x,y,r=12): d.ellipse([x-r,y-r,x+r,y+r],fill=(170,40,40),outline='white',width=4)
def num(d,x,y,t): d.ellipse([x-30,y-30,x+30,y+30],fill=(166,28,34),outline='white',width=4); d.text((x,y-2),t,font=F(34),fill='white',anchor='mm')
if __name__=='__main__':
    PAPER=(252,246,228); m=whole(); X0,Y0=44,96; im=Image.new('RGB',(X0+SZ[0]+860,Y0+SZ[1]+40),PAPER); im.paste(m,(X0,Y0)); d=ImageDraw.Draw(im); d.rectangle([X0,Y0,X0+SZ[0],Y0+SZ[1]],outline=(66,48,38),width=6); d.text((X0,16),'Viento, el final bueno: la isla entera, con sus cinco tierras salvajes',font=F(54),fill=INK)
    LIST=(('La ciudad','En el centro. Ya se va andando a todas partes'),('Lo de Rayo','Roca cargada, charcas de espejo y tormenta'),('Lo de Planta','El bosque que colgaba del gran árbol'),('Lo de los desterrados','Acantilados, nidos y alas de madera: la proa'),('Lo de la feria','Dunas y torres enterradas'),('Lo del Risco de la Horca','Árboles muertos y niebla'),('El arroyo','Ahora cruza hasta el borde de verdad'),('Las grietas','Las gruesas separan los cinco grupos'),('Las cinco perdidas','Lo que le faltaba a la ciudad: había una en cada grupo'),('Torres viejas','En las cinco: todo era la misma ciudad'))
    AT=((240,142),(100,44),(232,62),(412,150),(290,270),(66,222),(150,300),(166,40),(160,173),None); r=random.Random(5); T=[]
    for i,p in enumerate(AT):
        if p: num(d,X0+p[0]*S,Y0+p[1]*S,str(i+1))
    for k in G: [dot(d,X0+x*S,Y0+y*S) for x,y in spots(k,6,4,26,T)]
    X=X0+SZ[0]+66; Y=Y0+40
    for i,(a,b) in enumerate(LIST):
        if AT[i]: num(d,X,Y,str(i+1))
        else: d.ellipse([X-24,Y-24,X+24,Y+24],fill=(122,114,112),outline=(244,240,230),width=8)
        d.text((X+50,Y-40),a,font=F(38),fill=INK); d.text((X+50,Y+8),b,font=F(28),fill=(96,80,66)); Y+=124
    dot(d,X,Y,14); d.text((X+50,Y-24),'Criaturas',font=F(36),fill=INK); d.text((X+50,Y+18),'Las salvajes lo siguen siendo',font=F(28),fill=(96,80,66))
    Y+=110; d.line([X-20,Y,X-20+100*S,Y],fill=INK,width=8); d.text((X-20,Y+14),'100 casillas',font=F(30),fill=INK); im.save(sys.argv[1],quality=90); print(im.size)
    W,H=1180,900; im=Image.new('RGB',(3*W+4*40,110+2*(H+200)+20),PAPER); d=ImageDraw.Draw(im); d.text((40,20),'Las cinco tierras salvajes, como están ahora: una en cada parada',font=F(56),fill=INK)
    d.ellipse([2590,24,2644,78],outline=(38,120,190),width=9); d.text((2664,26),'La pieza perdida de la ciudad',font=F(42),fill=INK)
    for i,k in enumerate(G):
        p,put=group(k,W,H,LAND[k]); x,y=40+(i%3)*(W+40),110+(i//3)*(H+200); im.paste(p,(x,y)); d.rectangle([x,y,x+W,y+H],outline=(66,48,38),width=6); num(d,x+46,y+46,str(i+1)); a,b,c=SAY[k]; d.text((x+4,y+H+10),a,font=F(44),fill=INK); d.text((x+4,y+H+66),b,font=F(33),fill=(96,80,66)); d.text((x+4,y+H+106),c,font=F(33),fill=(96,80,66))
        px,py,w,h=put[-1][3],put[-1][4],put[-1][1].width,put[-1][1].height; t=max(w,h)*.5+38; u,v=x+px+w/2,y+py+h/2+8; d.ellipse([u-t,v-t,u+t,v+t],outline='white',width=15); d.ellipse([u-t+4,v-t+4,u+t-4,v+t-4],outline=(38,120,190),width=8)
        for _,A,M,px,py,j in put[:-1]: a=np.asarray(M)>200; v=np.argwhere(a); q=v[random.Random(j).randrange(len(v))]*.4+v.mean(0)*.6; dot(d,x+px+q[1],y+py+q[0])
    x,y=40+2*(W+40),110+H+200; z=.37; a=m.resize((int(SZ[0]*z),int(SZ[1]*z)),Image.LANCZOS); im.paste(a,(x+40,y+20)); d.rectangle([x+40,y+20,x+40+a.width,y+20+a.height],outline=(66,48,38),width=5)
    for i,p in enumerate(((84,66),(246,58),(410,160),(292,276),(84,240))): num(d,x+40+p[0]*S*z,y+20+p[1]*S*z,str(i+1))
    d.text((x+40,y+30+a.height),'Así encajan, con la ciudad en medio',font=F(40),fill=INK); im.save(sys.argv[2],quality=88); print(im.size)
