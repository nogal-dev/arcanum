"""Madda's kilns (v0.108), drawn by code in the Cartographer's manner (draw.py): three brick domes seen from above, each with
its mouth to the middle of the yard, the old one with its long throat; the ash of the yard, the racks of raw tiles, the fired
ones, and what the canteen's roof wears before and after. The fire itself is drawn by the game (godot/world/kilns.gd), in the
holes left dark here. Places and sizes match godot/data/kiln_data.gd. Writes godot/assets/kilns/.

  python tools/carto/kilns.py [sheet.png]
"""
import math,os,random,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from draw import *
import numpy as np
out('godot/assets/kilns')
T=48; R=1.65*T; HOLE=15.0; HALF=15.5; DEEP=17.0                       # a kiln's radius, its crown's hole, half its mouth, how deep the mouth is seen
KILNS=[((49.268, 63.514),(49.312, 65.363),0),((55.395, 70.978),(53.589, 70.574),0),((46.645, 75.105),(48.476, 71.493),2.4*T)]
GRATES=(32,54,80,102)                                                  # of the long throat, from its mouth
NW=math.radians(225)
def tone(c,k): return tuple(max(0,min(255,int(v*k))) for v in c)

def kiln(i,c,m,throat):
    old=i==2; G=random.Random(31+i); ang=math.atan2(m[1]-c[1],m[0]-c[0]); ux,uy=math.cos(ang),math.sin(ang)
    face=R+.2*T if not old else R+throat                              # how far out the mouth's edge is
    e=face+16; p=Pic(-126,-108-(throat if old else 0),126,122)
    at=lambda a,b:(ux*a-uy*b,uy*a+ux*b)
    CLAY=(176,96,66) if not old else (156,88,64)
    # the mouth's porch, or the long throat: a low brick vault, lit from the north-west like everything else
    a0=R*.8; w=HALF+9
    p.poly([at(a0,-w),at(face,-w),at(face,w),at(a0,w)],(72,40,32),1.4)
    n=max(2,round((face-a0)/9.6)); side=1 if math.cos(ang+math.pi/2-NW)>0 else -1
    for k in range(n):
        u,v=a0+(face-a0)*k/n,a0+(face-a0)*(k+1)/n; off=.5*(k%2)
        cols=7
        for j in range(-1,cols):
            b0,b1=-w+2*w*(j+off)/cols,-w+2*w*(j+1+off)/cols; b0,b1=max(-w,b0),min(w,b1)
            if b1-b0<1.5: continue
            mid=(b0+b1)/2/w; light=1.0+.2*side*mid-.1*mid*mid+G.uniform(-.075,.075)
            p.poly([at(u+.5,b0+.5),at(v-.5,b0+.5),at(v-.5,b1-.5),at(u+.5,b1-.5)],tone(CLAY,light))
    if old:
        for g in GRATES:                                              # openings with an iron grate, where the breath is seen to go by
            f=face-g; p.poly([at(f-6.5,-8),at(f+6.5,-8),at(f+6.5,8),at(f-6.5,8)],(22,15,15),1.6,(52,46,48))
        for g in (67,): f=face-g; p.poly([at(f-2.2,-w-1),at(f+2.2,-w-1),at(f+2.2,w+1),at(f-2.2,w+1)],(78,76,84),1.0); p.bolt(*at(f,-w+4),1.5); p.bolt(*at(f,w-4),1.5)
    # the dome: courses of brick in rings, lighter towards the crown and the north-west
    p.dot(0,0,R,(66,36,28),1.6); rows=8
    for k in range(rows):
        ro,ri=R*(1-k/rows*.76),R*(1-(k+1)/rows*.76); nb=max(10,round(math.tau*ro/14.5)); off=.5*(k%2)+(.17*k if old else 0)
        for j in range(nb):
            a,b=(j+off)/nb*math.tau,(j+1+off)/nb*math.tau; mid=(a+b)/2; g=.55/ro
            lit=math.cos(mid-NW); k2=.8+.05*k+(.24-.02*k)*lit+G.uniform(-.07,.07); c2=CLAY
            if old and G.random()<.09: c2=(196,128,94)                # mended with newer bricks
            elif G.random()<.06: c2=(140,70,52)
            q=[(math.cos(a+g+(b-a-2*g)*t/4)*(ro-.5),math.sin(a+g+(b-a-2*g)*t/4)*(ro-.5)) for t in range(5)]+[(math.cos(b-g-(b-a-2*g)*t/4)*(ri+.5),math.sin(b-g-(b-a-2*g)*t/4)*(ri+.5)) for t in range(5)]
            p.poly(q,tone(c2,k2))
    # soot round the crown
    so=Image.new('RGBA',p.im.size,(20,14,14,0)); mk=Image.new('L',p.im.size,0); d=ImageDraw.Draw(mk); q=p.P([(-R*.44,-R*.44),(R*.44,R*.44)]); d.ellipse([*q[0],*q[1]],fill=150); q=p.P([(R*.02,-R*.62),(R*.6,-R*.02)]); d.ellipse([*q[0],*q[1]],fill=90)
    so.putalpha(mk.filter(ImageFilter.GaussianBlur(9*Z))); p.im=Image.alpha_composite(p.im,so); p.d=ImageDraw.Draw(p.im)
    # two iron bands, with their clamps
    for z,ww in ((.955,3.6),(.6,3.0)):
        p.arc(0,0,R*z,0,math.tau,INK,ww+1.8); p.arc(0,0,R*z,0,math.tau,(74,72,80),ww); p.arc(0,0,R*z-.7,NW-1.1,NW+1.1,(146,148,160),.9)
        for s in ((2.3,5.2) if not old else (.9,3.6)):
            a=ang+s; x,y=math.cos(a)*R*z,math.sin(a)*R*z; tx,ty=-math.sin(a),math.cos(a); p.cap((x-tx*4,y-ty*4),(x+tx*4,y+ty*4),(98,98,108),6.2,1.1); p.bolt(x-tx*3,y-ty*3,1.2); p.bolt(x+tx*3,y+ty*3,1.2)
    if old:                                                           # a crack, held with two staples, and moss where the sun never comes
        q=[(26,40),(31,47),(29,54),(37,60),(36,68)]; p.line(q,(34,20,18),2.0); p.line([(x+1,y) for x,y in q],(206,140,104),.6)
        for x,y in ((30,49),(35,61)): p.cap((x-6,y+2.5),(x+6,y-2.5),(104,106,116),2.4,.9)
        for _ in range(26):
            a=G.gauss(math.radians(45),.5); rr=R*G.uniform(.72,.99); x,y=math.cos(a)*rr,math.sin(a)*rr; p.oval(x,y,G.uniform(1.6,4),G.uniform(1.4,3),G.random()*3,(92+G.randint(-12,12),112+G.randint(-14,14),58))
    # the crown: a low collar of bricks round the hole
    p.dot(0,0,HOLE+7.5,(60,34,28),1.4); nb=14
    for j in range(nb):
        a,b=j/nb*math.tau+.04,(j+1)/nb*math.tau-.04; l=.86+.2*math.cos((a+b)/2-NW)
        p.poly([(math.cos(a)*(HOLE+7),math.sin(a)*(HOLE+7)),(math.cos(b)*(HOLE+7),math.sin(b)*(HOLE+7)),(math.cos(b)*(HOLE+.8),math.sin(b)*(HOLE+.8)),(math.cos(a)*(HOLE+.8),math.sin(a)*(HOLE+.8))],tone((150,84,62),l))
    p.dot(0,0,HOLE,(24,16,16),1.2)
    # the mouth: the dark of it, its iron frame, and the door folded back against the side
    p.poly([at(face-DEEP,-HALF),at(face+1,-HALF),at(face+1,HALF),at(face-DEEP,HALF)],(20,14,14),1.2)
    for s in (-1,1): p.cap(at(face-DEEP+1,s*(HALF+1.6)),at(face+.5,s*(HALF+1.6)),(96,96,106),3.4,1.0)
    p.cap(at(face-DEEP,-HALF),at(face-DEEP,HALF),(96,96,106),3.0,1.0)
    s=-1 if i!=1 else 1
    h=at(face-1,s*(HALF+5)); q=at(face+11,s*(HALF+22)); p.cap(h,q,(70,70,80),5.0,1.2); p.line([h,q],(132,134,146),1.0); p.bolt(*h,2.0)
    p.shade(8,11,5,.5); p.save(f'kiln{i}')
for i,(c,m,t) in enumerate(KILNS): kiln(i,c,m,t)

# ---- what lies in a mouth that has been choked: a heap, in the colour of what choked it
p=Pic(-26,-26,26,26); G=random.Random(3)
for k in range(90):
    a,r=G.random()*math.tau,abs(G.gauss(0,8.5)); r=min(r,20); v=G.uniform(.72,1.1); p.dot(math.cos(a)*r*.8,math.sin(a)*r*1.1,G.uniform(1.6,4.4)*(1-r/40),tone((224,214,200),v),.35)
p.shade(1.5,2,1,.4).save('heap')

# ---- a rack of raw tiles, drying
def rack(name,w,h,seed):
    p=Pic(-w/2-6,-h/2-6,w/2+12,h/2+14); G=random.Random(seed)
    p.rect(-w/2,-h/2,w,h,(118,84,52),1.3,1.4); p.planks(-w/2+.6,-h/2+.6,w-1.2,h-1.2,3,(126,90,56),seed)
    nx,ny=round(w/15.5),round(h/21)
    for i in range(nx):
        for j in range(ny):
            x,y=-w/2+3+(w-6)*(i+.5)/nx+G.uniform(-.5,.5),-h/2+3+(h-6)*(j+.5)/ny+G.uniform(-.5,.5); a,b=(w-6)/nx*.8,(h-6)/ny*.84; t=G.uniform(.93,1.05)
            p.rect(x-a/2,y-b/2,a,b,tone((182,158,138),t),.8,1.6,(92,72,60)); p.line([(x-a/2+2,y-b/2+2),(x-a/2+2,y+b/2-2)],tone((214,194,174),t),1.0); p.dot(x,y-b/2+4,1.1,(110,90,76))
    for x in (-w/2+1.6,w/2-1.6): p.cap((x,-h/2-3),(x,h/2+3),(96,66,40),3.2,1)
    p.shade(3.5,5,2,.42).save(name)
rack('rack0',2.4*T,1.1*T,5); rack('rack1',1.9*T,.95*T,8)

# ---- the fired ones, in stacks on a pallet: pale, for the game to give them your element's glaze
p=Pic(-44,-34,50,44); p.rect(-36,-25,72,50,(112,78,46),1.4,1.2); p.planks(-35.4,-24.4,70.8,48.8,5,(128,92,58),12,'y'); p.shade(3.5,5,2,.42).save('pallet')
p=Pic(-44,-34,44,34); G=random.Random(6)
for i in range(4):
    for j in range(2):
        x,y=-26+i*17.4,-11.5+j*23
        for k in range(3): p.rect(x-7.4+G.uniform(-1,1)-k*.7,y-10+G.uniform(-1,1)-k*.9,14.8,20,tone((214,210,204),.8+.1*k),.9,1.8,(60,48,48))
        p.line([(x-7,y-10),(x-7,y+4)],(255,255,255),1.5); p.line([(x-3.4,y-9.6),(x-3.4,y-4)],(255,255,255),1.0); p.rect(x+3.4,y-9,2.4,16,(168,164,162),0,1)
p.save('fired')

# ---- the yard's ash: a pale film, thicker by the kilns, with nothing even about it. One pixel a unit
X0,Y0,X1,Y1=39.6,60.4,58,80.6; w,h=int((X1-X0)*T),int((Y1-Y0)*T); rg=np.random.default_rng(12)
def noise(cell):
    a=rg.random((h//cell+3,w//cell+3)); return np.asarray(Image.fromarray((a*255).astype('uint8')).resize((w+cell,h+cell),Image.BICUBIC),dtype=float)[:h,:w]/255
n=.5*noise(90)+.3*noise(34)+.2*noise(11); yy,xx=np.mgrid[0:h,0:w]; far=np.full((h,w),1e9)
for (c,m,t) in KILNS:
    far=np.minimum(far,np.hypot(xx-(m[0]-X0)*T,yy-(m[1]-Y0)*T)); far=np.minimum(far,np.maximum(0,np.hypot(xx-(c[0]-X0)*T,yy-(c[1]-Y0)*T)-R)*1.5)
k=np.clip(1.15-far/330,0,1)*np.clip((n-.3)*2.6,0,1); fleck=(rg.random((h,w))>.982)*np.clip(1.3-far/330,0,1)*.55
k=np.clip(k*.34+np.asarray(Image.fromarray((fleck*255).astype('uint8')).filter(ImageFilter.GaussianBlur(.7)),dtype=float)/255*1.3,0,1)
# nothing of it outside the gravel: the yard's own shape (its sides, in squares), faded a little inwards; and the basin's round street
YARD=[(57.6,71),(55.4,76),(52.2,80.4),(39.6,69.7),(47.6,60.8)]
def edge(p,q): return ((xx/T+X0-p[0])*(q[1]-p[1])-(yy/T+Y0-p[1])*(q[0]-p[0]))/math.hypot(q[0]-p[0],q[1]-p[1])
k*=np.clip(np.minimum.reduce([-edge(p,q) for p,q in zip(YARD,YARD[1:]+YARD[:1])])/.9,0,1)
im=np.zeros((h,w,4),'uint8'); im[...,:3]=(206,200,192); im[...,3]=(k*255).astype('uint8'); im=Image.fromarray(im)
im.save('godot/assets/kilns/ash.webp',quality=88); art['ash']=[X0*T,Y0*T]
# ---- and the soot before each mouth, which stays whatever you do
im=Image.new('RGBA',(w,h),(18,14,16,0)); mk=Image.new('L',(w,h),0); d=ImageDraw.Draw(mk); G=random.Random(2)
for (c,m,t) in KILNS:
    L=math.hypot(m[0]-c[0],m[1]-c[1]); ux,uy=(m[0]-c[0])/L,(m[1]-c[1])/L; x,y=(m[0]-X0)*T,(m[1]-Y0)*T
    for _ in range(70):
        a=abs(G.gauss(0,26)); b=G.gauss(0,8+a*.32); r=G.uniform(3,11)*(1-a/120); 
        if r>0: q=(x+ux*a-uy*b,y+uy*a+ux*b); d.ellipse([q[0]-r,q[1]-r,q[0]+r,q[1]+r],fill=int(150*max(0,1-a/90)))
im.putalpha(mk.filter(ImageFilter.GaussianBlur(4))); im.save('godot/assets/kilns/soot.webp',quality=88); art['soot']=[X0*T,Y0*T]

# ---- the canteen's roof, on the picture the Cartographer gave (work-roof9): a waxed cloth over the holes, and later your tiles
from PIL import Image as I2
roof=I2.open('godot/assets/capital/work-roof-canteen.webp').convert('RGBA'); rw,rh=roof.size
PATCH=[(150,264,300,350),(392,94,506,166)]                           # the two leaks, in pixels of that picture
def over(): return I2.new('RGBA',(rw*3,rh*3),(0,0,0,0))
G=random.Random(4); im=over(); d=ImageDraw.Draw(im)
for (x0,y0,x1,y1),col in zip(PATCH,((104,112,92),(128,116,88))):
    q=[(x0-14,y0-9),(x0+(x1-x0)*.5,y0-13),(x1+13,y0-7),(x1+16,y0+(y1-y0)*.5),(x1+11,y1+10),(x0+(x1-x0)*.45,y1+13),(x0-12,y1+8),(x0-16,y0+(y1-y0)*.55)]
    sh=over(); ImageDraw.Draw(sh).polygon([(x*3+12,y*3+16) for x,y in q],fill=(8,8,12,110)); im.alpha_composite(sh.filter(ImageFilter.GaussianBlur(6))); d=ImageDraw.Draw(im)
    q3=[(x*3,y*3) for x,y in q]; d.line(q3+[q3[0],q3[1]],fill=INK,width=10,joint='curve'); d.polygon(q3,fill=col)
    for t in range(1,4): x=x0+(x1-x0)*t/4; d.line([(x*3,(y0-10)*3),((x+4)*3,(y1+10)*3)],fill=tone(col,.86),width=5); d.line([(x*3+6,(y0-10)*3),((x+4)*3+6,(y1+10)*3)],fill=tone(col,1.12),width=3)
    mx,my=(x0+x1)/2,(y0+y1)/2; d.ellipse([(mx-22)*3,(my-12)*3,(mx+26)*3,(my+16)*3],fill=tone(col,.8)); d.ellipse([(mx-15)*3,(my-7)*3,(mx+17)*3,(my+10)*3],fill=(86,104,116)); d.arc([(mx-13)*3,(my-6)*3,(mx+14)*3,(my+8)*3],190,280,fill=(196,214,224),width=5)      # rain that has pooled
    for x,y in ((x0-4,y0-1),(x1+4,y0+1),(x1+3,y1),(x0-3,y1-1)):       # held down with stones
        d.ellipse([(x-7)*3,(y-6)*3,(x+7)*3,(y+6)*3],fill=(132,130,128),outline=INK,width=4); d.ellipse([(x-5)*3,(y-5)*3,(x+1)*3,(y)*3],fill=(172,170,166))
im.resize((rw,rh),I2.LANCZOS).save('godot/assets/kilns/tarp.webp',quality=92)
im=over(); d=ImageDraw.Draw(im); H0,W0=14.2,16.0                      # that roof's own courses
for x0,y0,x1,y1 in PATCH:
    top=y0<224; k0=round((y0-(67 if top else 226))/H0); k1=round((y1-(67 if top else 226))/H0)
    for k in range(k0,k1):
        y=(67 if top else 226)+k*H0; off=8 if k%2 else 0; a=round((x0+G.uniform(-12,12)-68)/W0); b=round((x1+G.uniform(-12,12)-68)/W0)
        for j in range(a,b):
            x=68+j*W0+off; t=G.uniform(.9,1.04)*(1.0 if top else .74); d.rectangle([x*3,y*3,(x+W0)*3,(y+H0)*3],fill=tone((226,222,216),t),outline=(38,30,34),width=3)
            d.line([((x+3)*3,(y+2.4)*3),((x+8.5)*3,(y+2.4)*3)],fill=(255,255,255),width=5); d.line([((x+2.4)*3,(y+3)*3),((x+2.4)*3,(y+9)*3)],fill=(255,255,255),width=4)
im.resize((rw,rh),I2.LANCZOS).save('godot/assets/kilns/tiles.webp',quality=92)
done()
