# The whole continent with every zone drawn on it: python tools/planos/mundo.py (from the root). Writes tools/planos/base/continente-junto.jpg: the zones as they touched before the continent grew; grande.py takes them from there and sets them apart.
# A new zone of the ring goes in Z and in NEW, and its name in the list of U().
import sys,glob,re
import numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter
Image.MAX_IMAGE_PIXELS=None
sc='tools/planos/base'; K=1.6; G=1.6; SQ=1.5*K; M='godot/assets/maps/'
# the biggest (or smallest) in a square of n by n: the same as Pillow's MaxFilter and MinFilter, which take half a minute each at this size
def grow(q,n,f=np.maximum):
    a=np.asarray(q)
    for ax in (0,1):
        r=n//2; a=np.pad(a,[(r,r) if i==ax else (0,0) for i in (0,1)],mode='edge'); k=1
        while k<n: t=min(k,n-k); L=a.shape[ax]; a=f(np.take(a,range(0,L-t),ax),np.take(a,range(t,L),ax)); k+=t
    return Image.fromarray(a)
F=lambda z: ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',int(z*K))
im=Image.open(sc+'/base.png').convert('RGB'); im=im.resize((int(1800*K*G),)*2,Image.LANCZOS)
def whole(z): return Image.open(f'{sc}/full-{z}.png').convert('RGB')
def marsh():
    a=whole('marsh'); g=np.asarray(Image.open(M+'marsh/ground.png').convert('RGB').resize(a.size,Image.BILINEAR))[...,0].astype(float)
    d=.34-np.interp(g,[0,27,227,255],[-1.4,-.1,.62,1.2]); A=np.asarray(a).astype(float)
    kn=[0,.12,.45,1,1.7]; col=np.stack([np.interp(d,kn,[(.47,.36,.25,.165,.11)[i] for i in range(5)]),np.interp(d,kn,(.71,.63,.52,.415,.31)),np.interp(d,kn,(.69,.64,.60,.54,.455))],-1)*255
    al=np.where(d>0,np.interp(d,kn,(.4,.62,.86,.96,.96)),0)[...,None]; a=Image.fromarray((A*(1-al)+col*al).astype('uint8'))
    for f in glob.glob(M+'marsh/over/*.webp'):
        i,j=map(int,re.search(r'(\d+)-(\d+)\.webp$',f).groups()); q=Image.open(f).convert('RGBA'); q=q.resize((280,304),Image.LANCZOS); a.paste(q,(i*280,j*304),q)
    return a
def crop(f,b): return Image.open(f).convert('RGB').crop(b)
def paste(q,cx,cy,w,h,edge=5,line=(60,42,28)):
    w,h=int(w*SQ),int(h*SQ); q=q.resize((w,h),Image.LANCZOS); x,y=int(cx*K-w/2),int(cy*K-h/2)
    m=Image.new('L',(w,h)); ImageDraw.Draw(m).rounded_rectangle([0,0,w-1,h-1],int(9*K),fill=255)
    im.paste(q,(x,y),m); ImageDraw.Draw(im).rounded_rectangle([x,y,x+w,y+h],int(9*K),outline=line,width=edge)
# --- the capital: its round comes from zonas/capital.py, and is laid further down
cx,cy=858*G,452*G; R=136*SQ; X,Y=cx*K,cy*K; d=ImageDraw.Draw(im)
sys.path.insert(0,'tools/planos/zonas'); import capital; ROUND,RM=capital.city(SQ)
PLAN=(250,236,200)
hx,hy=573*G,1126*G; jt=Image.open(sc+'/anillo.webp').convert('RGB'); import json; OX,OY=json.load(open('tools/planos/zonas.json',encoding='utf-8'))['origen']
sea=im.getpixel((int(1000*G*K),int(1560*G*K))); print('sea',sea)
at=lambda x,y:((hx+(x-90)*1.5)*K,(hy+(y-64)*1.5)*K)
from PIL import ImageChops as IC
bay=[(205,190),(232,176),(300,190),(380,220),(560,250),(760,700),(372,690),(345,660),(300,610),(255,560),(212,524),(205,418)]
m=Image.new('L',im.size); ImageDraw.Draw(m).polygon([at(*q) for q in bay],fill=255); m=m.filter(ImageFilter.GaussianBlur(26)).point(lambda v:255 if v>127 else 0)
land=Image.new('L',im.size); big=grow(m.resize((im.width//4,im.height//4)),9).resize(im.size)
A=np.asarray(im).astype(int); issea=(abs(A-np.array(sea)).sum(-1)<14)
im.paste((112,160,184),(0,0),IC.subtract(big,Image.fromarray((issea*255).astype('uint8')))); im.paste(sea,(0,0),m)
Z={'q':(0,-280,180,170),'c':(-270,-147,140,224),'a':(310,0,250,112),'m':(0,228,210,190),'r':(-382,77,200,144),'p':(0,-110,180,110),'u':(-130,-20,130,148),'b':(180,-10,130,138),'d':(0,128,210,100),'v':(-182,128,182,190),'h':(0,0,180,128),'g':(-182,77,52,51),'x':(0,418,210,250),'n':(180,-280,210,280),'y':(210,520,140,230),'k':(0,668,240,115)}
NEW='pubdvhxnky'
e=ImageDraw.Draw(im); ice=im.getpixel(tuple(int(v) for v in at(-330,300))); print('ice',ice)
e.polygon([at(*q) for q in ((-310,215),(-180,215),(-180,300),(5,300),(-3,352),(-45,350),(-120,385),(-250,385),(-262,330),(-310,250))],fill=ice); e.rectangle([*at(-184,75),*at(-128,130)],fill=(96,92,90))
sh=Image.new('L',im.size); ds=ImageDraw.Draw(sh)
for b in Z.values(): ds.rectangle([*at(b[0]-3,b[1]-3),*at(b[0]+b[2]+3,b[1]+b[3]+3)],fill=255)
im.paste((60,42,28),(0,0),sh)
for k,b in Z.items():
    q=jt.crop(tuple(int(v*5) for v in(b[0]-OX,b[1]-OY,b[0]+b[2]-OX,b[1]+b[3]-OY))); a,c=at(b[0],b[1]),at(b[0]+b[2],b[1]+b[3]); im.paste(q.resize((round(c[0])-round(a[0]),round(c[1])-round(a[1])),Image.LANCZOS),(round(a[0]),round(a[1])))
gm=Image.new('L',im.size); ImageDraw.Draw(gm).polygon([(int(a*K),int(b*K)) for a,b in ((1262,935),(1300,936),(1360,915),(1450,905),(1520,1000),(1500,1120),(1400,1178),(1262,1172))],fill=255); gm=gm.filter(ImageFilter.GaussianBlur(12)).point(lambda v:255 if v>127 else 0); 
A=np.asarray(im).astype(int); lnd=Image.fromarray(((A[...,2]<A[...,0]+30)*255).astype('uint8')); gm=IC.multiply(gm,grow(lnd,15))
e2=grow(gm,17); nb=Image.fromarray(((A[...,2]<A[...,0]+30)*255).astype('uint8')); im.paste((112,86,60),(0,0),IC.multiply(e2,nb)); im.paste((134,178,192),(0,0),gm); im.paste(sea,(0,0),grow(gm,41,np.minimum).filter(ImageFilter.GaussianBlur(8)))
ce=Image.new('L',im.size); ImageDraw.Draw(ce).ellipse([X-R-6,Y-R-6,X+R+6,Y+R+6],fill=255); pm=Image.new('L',im.size); ImageDraw.Draw(pm).rectangle([2030,1440,2130,1484],fill=255); im.paste((216,207,152),(0,0),IC.subtract(IC.subtract(pm,gm),ce))
Z['s']=(64,-550,270,270); NEW+='s'; q=Image.open(sc+'/cam0.png').convert('RGB'); a,c=at(64,-550),at(334,-280); q=q.resize((round(c[0]-a[0]),round(c[1]-a[1])),Image.LANCZOS)
mm=Image.new('L',q.size,255); ImageDraw.Draw(mm).ellipse([X-R-a[0],Y-R-a[1],X+R-a[0],Y+R-a[1]],fill=0); im.paste(q,(round(a[0]),round(a[1])),mm)
d=ImageDraw.Draw(im)
d.line([at(180,-280),at(390,-280),at(390,0),at(310,0)],fill=PLAN,width=4); d.line([at(180,-280),at(180,-10)],fill=PLAN,width=4)
for k in 'bpudvhxyks': b=Z[k]; d.rectangle([*at(b[0],b[1]),*at(b[0]+b[2],b[1]+b[3])],outline=PLAN,width=4)
r=Image.open(M+'rise.webp').convert('RGB'); print('rise',r.size)
# the old rise is not laid: its hill is part of El Alto's plan (tools/planos/zonas/colina.py)
# --- the capital as a square with its corners, and what touches it: 2.4 px a square, all of it edge to edge
import subprocess,os,tempfile
def plan(n,w,h):
    t=os.path.join(tempfile.gettempdir(),n+'.png'); subprocess.run([sys.executable,f'tools/planos/zonas/{n}.py',t],env={**os.environ,'CLEAN':'1'},check=True)
    p=Image.open(t).convert('RGB').resize((round(w*SQ),round(h*SQ)),Image.LANCZOS); os.remove(t); return p
X,Y=int(cx*K),int(cy*K); x0,y0=X-326,Y-364; jx,jy=map(round,at(334,-280)); jy0=round(at(64,-550)[1]); d=ImageDraw.Draw(im)
d.line([(X-850,Y-152),(X-760,Y-180),(X-637,Y-222),(X-540,Y-262),(X-400,Y-290),(X-250,Y-270)],fill=(216,207,152),width=84,joint='curve')
c=plan('capital',288,288); m=Image.new('L',c.size,255); ImageDraw.Draw(m).rectangle([0,jy0-y0,jx-x0,c.height],fill=0); im.paste(c,(x0,y0),m)          # (the stone road's own corner shows there)
b=y0+c.height; d.polygon([(jx,b),(x0+int(96*SQ),b),(x0+int(88*SQ),b+20),(jx,b+44)],fill=(226,206,150))
d.polygon([(x0+int(99*SQ),b),(x0+c.width,b),(x0+c.width,b+60),(jx+4,b+60),(jx+4,b+46),(x0+int(90*SQ),b+20)],fill=(134,178,192)); d.polygon([(jx+2,b),(x0+int(92*SQ),b),(x0+int(86*SQ),b+14),(jx+2,b+32)],fill=(132,150,84))
# the bay and the gulf in one water: pale by the shore, deep away from it, melting into what the base has
u0,v0,u1,v1=jx-140,Y-172,x0+1100,b+330; reg=im.crop((u0,v0,u1,v1)); a=np.asarray(reg).astype(float); wat=(a[...,2]>a[...,0]+34)&(a[...,2]>a[...,1]+4); rx,ry=X-u0,Y-v0
yy,xx=np.mgrid[0:a.shape[0],0:a.shape[1]]; wat&=(xx-rx)**2+(yy-ry)**2>R*R
sml=lambda q_,s_: np.asarray(Image.fromarray((q_*255).astype('uint8')).resize((a.shape[1]//4,a.shape[0]//4)).filter(ImageFilter.GaussianBlur(s_/4)).resize((a.shape[1],a.shape[0]),Image.BICUBIC)).astype(float)/255
far=np.clip(sml(wat.astype(float),42)*2.1-1.05,0,1)[...,None]; new=np.array([134,178,192])*(1-far)+np.array([72,120,170])*far
fe=np.minimum.reduce([np.clip((a.shape[1]-xx)/330,0,1),np.clip((a.shape[0]-yy)/230,0,1),np.clip(yy/60+(xx<x0+691-u0)*1.,0,1),np.clip((xx-12)/16,0,1)])[...,None]*wat[...,None]
im.paste(Image.fromarray((a*(1-fe)+new*fe).clip(0,255).astype('uint8')),(u0,v0))
im.paste(ROUND,(X-ROUND.width//2,Y-ROUND.height//2),RM)
c=plan('alto',220,185); im.paste(c,(x0-c.width,jy0-c.height)); ay=jy0-c.height; ax=x0-c.width
c=plan('colegio',356,235); m=Image.new('L',c.size,255); ImageDraw.Draw(m).rectangle([x0-ax,y0-(ay-c.height),c.width,c.height],fill=0); im.paste(c,(ax,ay-c.height),m); ex=ax+c.width; d=ImageDraw.Draw(im)          # (its corner is the capital's)
d.line([(x0,jy0),(ax,jy0),(ax,ay-c.height),(ex,ay-c.height),(ex,y0)],fill=PLAN,width=4); d.line([(ax,ay),(x0,ay)],fill=PLAN,width=4); d.line([(x0,jy0),(x0,y0),(x0+691,y0),(x0+691,b),(jx,b)],fill=PLAN,width=4)
c=plan('tierra',210,260); a=at(390,-290); im.paste(c,(round(a[0]),round(a[1]))); d=ImageDraw.Draw(im); d.rectangle([round(a[0]),round(a[1]),round(a[0])+c.width,round(a[1])+c.height],outline=PLAN,width=4)
c=plan('fuego',210,190); a=at(620,-36); im.paste(c,(round(a[0]),round(a[1]))); d=ImageDraw.Draw(im); d.rectangle([round(a[0]),round(a[1]),round(a[0])+c.width,round(a[1])+c.height],outline=PLAN,width=4)
c=plan('arena',240,180); a=at(1010,-70); im.paste(c,(round(a[0]),round(a[1]))); d=ImageDraw.Draw(im); d.rectangle([round(a[0]),round(a[1]),round(a[0])+c.width,round(a[1])+c.height],outline=PLAN,width=4)
# the fair, where the walking city and the island of wind cross; the city leaves it a little further south than the base has it
b_=(2872,2420,3010,2566); q=im.crop(b_); w_=Image.new('L',q.size); ImageDraw.Draw(w_).line([(138,26),(60,92),(0,136)],fill=255,width=26); im.paste(Image.composite(q.filter(ImageFilter.MedianFilter(45)),q,w_),b_[:2])
d=ImageDraw.Draw(im); d.polygon([(2900,2536),(2962,2492),(3004,2470),(3004,2498),(2960,2504)],fill=im.getpixel((2960,2440))); d.line([(3004,2500),(2962,2500),(2922,2526),(2884,2552)],fill=(94,72,50),width=17,joint='curve')
c=plan('feria',200,175); a=at(730,-211); im.paste(c,(round(a[0]),round(a[1]))); d=ImageDraw.Draw(im); d.rectangle([round(a[0]),round(a[1]),round(a[0])+c.width,round(a[1])+c.height],outline=PLAN,width=4)
q=[(3001-u*124/30,2527+30*(u/30)**2) for u in range(31)]; d.line(q,fill=(232,214,206),width=3); [d.line(q[i:i+5],fill=(196,40,40),width=9) for i in range(1,28,9)]
# the exiles' cliff, by the sea
c=plan('desterrados',200,182); a=at(1084,-309); im.paste(c,(round(a[0]),round(a[1]))); d=ImageDraw.Draw(im); d.rectangle([round(a[0]),round(a[1]),round(a[0])+c.width,round(a[1])+c.height],outline=PLAN,width=4)
# the western plains, in two halves, with the rock that closes the corner between them and the quarry
d=ImageDraw.Draw(im); d.rectangle([*at(4,-588),*at(36,-553)],fill=(216,207,152)); d.rectangle([*at(0,-337),*at(65,-280)],fill=(104,99,82))
for n_,x_,y_,w_,h_ in(('molinos',-200,-337,200,190),('batalla',-185,-551,250,214)): c=plan(n_,w_,h_); a=at(x_,y_); im.paste(c,(round(a[0]),round(a[1]))); d=ImageDraw.Draw(im); d.rectangle([round(a[0]),round(a[1]),round(a[0])+c.width,round(a[1])+c.height],outline=PLAN,width=4)
c=plan('travesia',180,150); a=at(830,-36); im.paste(c,(round(a[0]),round(a[1]))); d=ImageDraw.Draw(im); d.rectangle([round(a[0]),round(a[1]),round(a[0])+c.width,round(a[1])+c.height],outline=PLAN,width=4)
# the salt flat, a little wider toward the west than the base has it, so that a whole zone fits between its city and the College
q=[(545,262),(518,340),(503,420),(507,500),(520,570),(548,630),(552,700),(530,770),(540,830),(598,890),(650,930),(700,962),(750,1015),(794,1070)]; ye=im.getpixel((1200,800)); yy_=np.linspace(262,1070,120); q=[(float(np.interp(y,[b for a,b in q],[a for a,b in q]))+5*np.sin(y*.05)+3*np.sin(y*.13),y) for y in yy_]
new=Image.new('L',(im.width,1200)); ImageDraw.Draw(new).polygon(q+[(960,1070),(960,240),(545,240)],fill=255); a_=np.asarray(im.crop((0,0,im.width,1200))).astype(int)
old=(a_[...,2]<a_[...,0]+20)&(np.arange(1200)[:,None]>np.interp(np.arange(im.width),[545,600,700,800,870,1340],[262,280,312,343,362,440])); im.paste(ye,(0,0),IC.multiply(new,Image.fromarray((old*255).astype('uint8')))); ImageDraw.Draw(im).line(q,fill=(94,74,52),width=17,joint='curve')
c=plan('rayo',190,170); im.paste(c,(590,400)); d=ImageDraw.Draw(im); d.rectangle([590,400,590+c.width,400+c.height],outline=PLAN,width=4)
c=plan('planta',330,260); im.paste(c,(2720,500)); d=ImageDraw.Draw(im); d.rectangle([2720,500,2720+c.width,500+c.height],outline=PLAN,width=4)
# the city of ice, and the two rivers that come down from its lake
for q in([(581,1600),(604,1500),(575,1370),(480,1275)],[(554,1990),(530,2070),(430,2160),(382,2275)]): d.line([(q[0][0]*(1-t)**3+3*q[1][0]*t*(1-t)**2+3*q[2][0]*t*t*(1-t)+q[3][0]*t**3,q[0][1]*(1-t)**3+3*q[1][1]*t*(1-t)**2+3*q[2][1]*t*t*(1-t)+q[3][1]*t**3) for t in(i/30 for i in range(31))],fill=(70,124,162),width=26,joint='curve')
c=plan('hielo',250,170); im.paste(c,(60,1590)); d=ImageDraw.Draw(im); d.rectangle([60,1590,60+c.width,1590+c.height],outline=PLAN,width=4)
# the city of water, in the middle of the gulf
c=plan('agua',274,234); im.paste(c,(2760,1130)); d=ImageDraw.Draw(im); d.rectangle([2760,1130,2760+c.width,1130+c.height],outline=PLAN,width=4)
# the gallery from the Forge's drain, on the Cinder Road, to the city of fire, inside the volcano
q=[at(541,90),at(556,92),at(575,86),at(598,96),at(620,104)]; q=[(a[0]+(b[0]-a[0])*i/12,a[1]+(b[1]-a[1])*i/12) for a,b in zip(q,q[1:]) for i in range(12)]
for i in range(0,len(q)-3,6): d.line(q[i:i+4],fill=(40,26,22),width=20,joint='curve'); d.line(q[i:i+4],fill=(255,206,110),width=10,joint='curve')
# --- the cities that are only an idea: rounds, not to scale
k=1800/495
def city(n,b,cx,cy,w,ww=495):
    q0=Image.open(f'docs/ciudad-{n}.png').convert('RGB'); kk=q0.width/ww; q=q0.crop([int(v*kk) for v in b]); h=w*q.height/q.width; W,H=int(w*K),int(h*K); q=q.resize((W,H),Image.LANCZOS)
    m=Image.new('L',(W,H)); ImageDraw.Draw(m).ellipse([0,0,W-1,H-1],fill=255); x,y=int(cx*K-W/2),int(cy*K-H/2); im.paste(q,(x,y),m)
    dd=ImageDraw.Draw(im)
    for t in range(0,360,12): dd.arc([x-4,y-4,x+W+4,y+H+4],t,t+7,fill='white',width=9)

d=ImageDraw.Draw(im)
def T(x,y,t,n=30,col=(255,250,235),st=(40,28,20)): d.multiline_text((x*K,y*K),t,font=F(n),fill=col,anchor='mm',align='center',spacing=4,stroke_width=int(4*K),stroke_fill=st)
def U(x,y,t,n=30,col=(255,250,235)): a=at(x,y); T(a[0]/K,a[1]/K,t,n,col)
for a in ((90,-265,'Cantera'),(105,400,'Marisma'),(435,14,'Camino de ceniza'),(-200,-132,'Risco del Vendaval'),(-280,92,'Rimewater'),(90,14,'Hollowmere')): U(*a)
for a in ((90,-60,'Las peñas'),(-65,105,'Las cuestas'),(245,108,'El último bosque'),(105,216,'Los prados bajos'),(-105,302,'El valle del río'),(275,-85,'Las rodadas'),(100,652,'El bosque de la horca'),(120,765,'Risco de la Horca'),(282,535,'La Punta Verde'),(190,-330,'El camino de la piedra'),(495,-262,'La ciudad de la tierra'),(750,132,'La ciudad del fuego'),(1130,97,'La ciudad de la arena'),(860,-52,'La feria'),(1184,-150,'Los desterrados'),(920,98,'La travesía'),(-95,-162,'Los molinos'),(-65,-352,'El campo de batalla'),(-180,-812,'La ciudad del rayo')): U(*a,26,(255,222,120))
T(cx-340,cy+130,'El Alto',26,(255,222,120)); T(cx-424,cy-209,'El Colegio',26,(255,222,120)); T(cx+265,cy+195,'La capital',36); T(3060/K,1664/K,'La ciudad de Agua',26,(255,222,120)); T(360/K,1966/K,'La ciudad de Hielo',26,(255,222,120)); T(3116/K,1100/K,'La ciudad de Planta',26,(255,222,120))
for t,r,n in((180,84,'Puerta\ny mercado'),(240,92,'Los\npueblos'),(300,92,'Barrio\nviejo'),(2,72,'Muelles'),(60,88,'Barrio\nnoble'),(120,86,'Talleres'),(0,0,'La Corona')): T(cx+r*SQ/K*np.cos(np.radians(t)),cy+r*SQ/K*np.sin(np.radians(t)),n,17,(255,250,235))

for a in ((96,240,'Rayo, la sierra'),(985,205,'La costa del norte'),(1560,300,'Planta,\nel bosque viejo'),(1165,840,'Acero'),(1460,755,'La costa\nde los pozos'),(1500,1330,'Arena,\nel desierto hondo'),(1110,1250,'Vapor'),(225,1650,'La Estrella Hueca')): T(a[0]*G,a[1]*G,a[2],28,(70,58,40),(246,238,216))
G2=1; x0,y0=1010*G+240,1545*G+60; d.rectangle([x0*K,y0*K,(x0+800)*K,(y0+300)*K],fill=(250,244,226),outline=(110,92,66),width=8)
def leg(i,draw,t): draw((x0+45)*K,(y0+48+i*68)*K); d.text(((x0+90)*K,(y0+48+i*68)*K),t,font=F(30),fill=(60,48,36),anchor='lm')
r=16*K
leg(0,lambda a,b:d.rounded_rectangle([a-r*1.4,b-r,a+r*1.4,b+r],12,fill=(120,140,80),outline=(60,42,28),width=8),'Mapa que ya está en el juego')
leg(1,lambda a,b:d.rounded_rectangle([a-r*1.4,b-r,a+r*1.4,b+r],12,fill=(120,140,80),outline=(225,196,130),width=10),'Plano, sin hacer (borde claro)')
leg(2,lambda a,b:[d.arc([a-r,b-r,a+r,b+r],t,t+20,fill=(150,120,60),width=9) for t in range(0,360,36)],'Boceto de una ciudad (tamaño libre)')
leg(3,lambda a,b:d.text((a,b),'Aa',font=F(20),fill=(70,58,40),anchor='mm'),'Solo el nombre: sin dibujo todavía')
def tun(p):
    q=[(a[0]+(b[0]-a[0])*t/30,a[1]+(b[1]-a[1])*t/30) for a,b in zip(p,p[1:]) for t in range(31)]
    for w,c in((66,(66,60,58)),(62,(44,39,40))):
        for x,y in q: d.ellipse([x-w,y-w,x+w,y+w],fill=c)
    for i in range(3,len(q)-6,12): d.line(q[i:i+6],fill=(196,40,40),width=8)
d=ImageDraw.Draw(im); g0=at(495,-291); d.line([g0,(g0[0]+16,g0[1]-70),(g0[0]-20,g0[1]-130)],fill=(150,130,100),width=11,joint='curve'); e0=at(627,-64); tun([e0,(e0[0]+60,e0[1]),(2785,2582)])
im.save('tools/planos/base/continente-junto.jpg',quality=88); print(im.size)
