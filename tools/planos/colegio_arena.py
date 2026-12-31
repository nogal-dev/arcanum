# The wheel turning into an arena, and what each element makes of its half: python tools/planos/colegio_arena.py steps.jpg halves.jpg (from the root)
import sys,math,random
sys.path.insert(0,'tools/planos/zonas')
from campus import *
from PIL import Image,ImageDraw,ImageFont
F=lambda n,b='b': ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',n); q=16; C=37
GROUND=[(150,118,104),(178,192,186),(166,142,106),(174,192,128),(176,176,178),(128,156,84),(206,222,232),(158,152,142),(188,184,182),(226,202,142)]
def at(r,a): a=math.radians(a); return C+r*math.cos(a),C+r*math.sin(a)
def half(p,e,mid,span=180,grow=1.0):
    """The element's ground over its share of the ring, centred on mid, with its things spread over it."""
    k=span/2*grow; pie(p,C,C,R0,R1,mid-k,mid+k,GROUND[e],INK,1); f=span/180; rnd=random.Random(e*7+3); d=p.d; w=max(1,p.L-1)
    def spots(n,lo=13.5,hi=24):          # evenly round, near and far by turns
        for i in range(n):
            a=mid+(-k+(i+.5)*2*k/n); r=lo+2 if i%2 else hi-2; yield (*at(r,a),a,r)
    if e==0:
        for i in range(int(7*f)): a=mid-k+(i+.5)*2*k/max(1,int(7*f)); d.line([p.P(*at(r,a+rnd.uniform(-5,5))) for r in(13,16,19,22,25)],fill=(240,120,40),width=p.L*2)
        for x,y,a,r in spots(int(8*f)): p.disc(x,y,1.5,fill=(74,62,58),outline=INK,width=p.L); p.disc(x,y,.95,fill=(250,170,60)); p.disc(x,y,.45,fill=(255,232,150))
    elif e==1:
        A=[mid-k*.8+i*k*1.6/60 for i in range(61)]; pts=[at(18.5+2.2*math.sin((a-mid)*.09),a) for a in A]
        for c,z in(((96,140,160),3.4),((86,146,190),2.6)): p.way(pts,z,c)
        for a,R in((mid,4.6),(mid-k*.62,2.9),(mid+k*.62,2.9)): x,y=at(18.5,a); p.disc(x,y,R,fill=PAVE,outline=INK,width=p.L); p.disc(x,y,R-.8,fill=(86,146,190),outline=(58,96,124),width=p.L); p.disc(x,y,R*.28,fill=PAVE,outline=INK,width=w); p.disc(x,y,R*.12,fill=(230,244,250))
    elif e==2:
        for x,y,a,r in spots(int(9*f)): R=rnd.uniform(1.5,2.7); p.disc(x,y,R,fill=(128,112,92),outline=INK,width=p.L); p.disc(x-R*.25,y-R*.3,R*.5,fill=(152,136,114))
        for i in range(int(14*f)): x,y=at(rnd.uniform(13,25),mid+rnd.uniform(-k*.95,k*.95)); p.disc(x,y,.5,fill=(120,102,82),outline=INK,width=w)
    elif e==3:
        for i in range(int(6*f)):
            a=mid-k+(i+.5)*2*k/max(1,int(6*f)); x,y=at(18.5,a); b=[p.P(x+u,y+v) for u,v in((-3,1.4),(-1,.2),(1,.4),(3,-1.2))]; d.line(b,fill=(238,246,240),width=p.L*2); d.line([(u,v+q*1.3) for u,v in b[:3]],fill=(238,246,240),width=p.L)
        for x,y,a,r in spots(int(8*f)): d.line([p.P(x,y+1.6),p.P(x,y-1.8)],fill=(90,80,70),width=p.L*2); d.polygon([p.P(x,y-1.9),p.P(x+2.4,y-1.1),p.P(x,y-.4)],fill=(236,240,236),outline=INK)
    elif e==4:
        for x,y,a,r in spots(int(10*f)): p.box(x,y,3.8,.9,(196,202,212),math.radians(a+90),False); u,v=at(r+.15,a); p.disc(u,v,.35,fill=(110,112,122))
    elif e==5:
        for x,y,a,r in spots(int(9*f)):
            if r>18: p.disc(x,y,2.3,fill=(86,132,60),outline=(42,62,38),width=p.L); p.disc(x-.5,y-.6,1.1,fill=(112,158,78))
            else: p.box(x,y,5,1.3,(78,122,60),math.radians(a+90),False,(42,62,38))
        for i in range(int(30*f)): x,y=at(rnd.uniform(12.6,25.2),mid+rnd.uniform(-k*.95,k*.95)); p.disc(x,y,.3,fill=rnd.choice([(230,200,90),(214,110,130),(240,240,230)]))
    elif e==6:
        for x,y,a,r in spots(int(5*f)): n=[p.P(x+R*math.cos(t*.698),y+R*.8*math.sin(t*.698)) for t in range(9) for R in[rnd.uniform(2.9,4.1)]]; d.polygon(n,fill=(170,212,236),outline=(120,164,192),width=p.L); d.line([p.P(x-1.8,y+1),p.P(x,y-.4),p.P(x+1.9,y-1)],fill=(236,248,255),width=p.L)
        for x,y,a,r in spots(int(6*f),15.5,22): [d.polygon([p.P(x+u-.7,y+.9),p.P(x+u,y-h),p.P(x+u+.7,y+.9)],fill=(224,242,252),outline=(96,136,166),width=w) for u,h in((-.9,1.2),(.7,1.9))]
    elif e==7:
        P=list(spots(int(9*f)))
        for (x,y,*_),(u,v,*_) in zip(P,P[1:]):
            m=[p.P(x+(u-x)*t+(rnd.uniform(-.8,.8) if 0<t<1 else 0),y+(v-y)*t+(rnd.uniform(-.8,.8) if 0<t<1 else 0)) for t in(0,.25,.5,.75,1)]; d.line(m,fill=(120,92,40),width=p.L*2+2); d.line(m,fill=(250,226,110),width=p.L)
        for x,y,a,r in P: p.disc(x,y,1.3,fill=(110,104,100),outline=INK,width=p.L); p.disc(x,y,.55,fill=(250,226,110))
    elif e==8:
        for x,y,a,r in spots(int(7*f)): [p.disc(x+u,y+v,R,fill=(240,241,242)) for u,v,R in((-1.3,.2,1.6),(1.2,.4,1.5),(.1,-1.1,1.7))]; p.disc(x,y,.8,fill=(96,88,84),outline=INK,width=w)
    else:
        for x,y,a,r in spots(int(9*f)): d.pieslice([*p.P(x-3,y-1.8),*p.P(x+3,y+2.2)],180,360,fill=(238,216,160),outline=(166,134,80),width=p.L)
        for i in range(int(4*f)): x,y=at(18.5,mid-k+(i+.5)*2*k/max(1,int(4*f))); p.disc(x,y,1.7,fill=(204,176,116),outline=(166,134,80),width=w); p.disc(x,y,.8,fill=(178,148,92))
def base(p,people=170,ways=True):
    if ways: p.way([(0,C),(74,C)],3.4,SAND)
    p.disc(C,C,R2,fill=(214,206,186),outline=WALL,width=p.L*2)
    for r in(30.4,28.8,27.4): p.disc(C,C,r,outline=(150,138,118),width=max(1,p.L-1))
    crowd(p,C,C,27.4,31,people); p.disc(C,C,R1,fill=PAVE,outline=WALL,width=p.L*2)
def middle(p): p.disc(C,C,R0,fill=SAND,outline=PEDGE,width=p.L); p.disc(C,C,3.6,outline=(150,128,90),width=p.L)
def corridors(p):
    for a in(0,180): pie(p,C,C,R0-.4,R2+.6,a-6,a+6,SAND,PEDGE,1)
def fight(p,parts,ways=False,grow=1.0,barrier=True):
    base(p); n=len(parts); [half(p,e,(270 if n==2 else 225)+i*360/n,360/n,grow) for i,e in enumerate(parts)]
    middle(p)
    if ways: corridors(p)
    if barrier: p.disc(C,C,R1+.5,outline=(150,214,240),width=p.L*3)
FIRE,WATER=(222,92,46),(74,140,200); STONE=(176,168,152)
def yard(p,e,mid): pie(p,C,C,R0,R1,mid-16,mid+16,YARDS[e][1]); YARDS[e][0](p,*at(19.4,mid)); pie(p,C,C,R0-.6,R0+.7,mid-16,mid+16,EL[e],INK,1)
def lids(p,shut=True):
    base(p)
    for i,(a0,a1) in enumerate(SECT):
        pie(p,C,C,R0,R1,a0,a1,STONE if shut else (52,46,50),INK,1)
        if not shut: g=[13,10,7,4][i%4]; pie(p,C,C,R0,R1,a0,a0+16-g,STONE,INK,1); pie(p,C,C,R0,R1,a1-16+g,a1,STONE,INK,1)
def arrow(p,a0,a1,r=22.6):
    A=[a0+(a1-a0)*i/30 for i in range(31)]; pts=[p.P(*at(r,a)) for a in A]; s=1 if a1>a0 else -1; tip=[p.P(*at(r,a1+7*s)),p.P(*at(r+2,a1-1*s)),p.P(*at(r-2,a1-1*s))]
    p.d.line(pts,fill=(158,34,34),width=int(q*1.1)); p.d.polygon(tip,fill=(158,34,34))
def s1(p): p.way([(0,C),(74,C)],3.4,SAND); wheel(p,C,C,(),0)
def s2(p): lids(p,False); yard(p,0,26); yard(p,1,58); middle(p); corridors(p)          # eight go down, and stone closes over them
def s3(p): lids(p); yard(p,0,270); yard(p,1,90); middle(p); corridors(p); arrow(p,8,-66)
def s4(p): lids(p); half(p,0,270,180,.55); half(p,1,90,180,.55); middle(p); corridors(p); [arrow(p,m+s*56,m+s*70,18.5) for m in(270,90) for s in(-1,1)]
def s5(p): fight(p,(0,1),True,1,False); mage(p,17,C,FIRE); mage(p,57,C,WATER)
def s6(p): fight(p,(0,1)); mage(p,34,30,FIRE); mage(p,41,44,WATER)
def view(f):
    im=Image.new('RGB',(74*q,74*q),(146,164,96)); f(Pen(im,q)); return im
def sheet(out,title,cells,cols,PW,line):
    G=40; H=PW+line+40; o=Image.new('RGB',(PW*cols+G*(cols+1),110+H*-(-len(cells)//cols)),(251,244,226)); d=ImageDraw.Draw(o); d.text((G,16),title,font=F(56),fill=INK)
    for i,(t,s,f) in enumerate(cells):
        X,Y=G+i%cols*(PW+G),110+i//cols*H; d.text((X,Y),t,font=F(40),fill=INK); d.multiline_text((X,Y+52),s,font=F(28,''),fill=(92,74,64),spacing=6); Y+=line; o.paste(view(f).resize((PW,PW),Image.LANCZOS),(X,Y)); d.rectangle([X-3,Y-3,X+PW+2,Y+PW+2],outline=(90,72,58),width=5)
    o.save(out,quality=88); print(o.size)
if __name__=='__main__':
    sheet(sys.argv[1],'La arena que se transforma',[('1. Un día de clase','Diez patios sueltos y una plaza en medio.\nLes toca a fuego y agua, que están pegados.',s1),('2. Tiembla el suelo','Los otros ocho bajan unos pisos\ny la piedra los tapa.',s2),
     ('3. Se separan','Los dos giran por la rueda\nhasta quedar uno enfrente del otro.',s3),('4. Crecen','Cada uno se abre hacia los lados\ny saca más cosas suyas.',s4),
     ('5. Entran los magos','Una mitad arriba y otra abajo.\nLos pasillos quedan justo en medio.',s5),('6. Empieza el duelo','Los pasillos se cierran\ny sube la barrera de las gradas.',s6)],3,760,150)
    D=lambda a,b:(lambda p:fight(p,(a,b)))
    sheet(sys.argv[2],'Lo que pone cada elemento en su mitad',[('Fuego arriba, hielo abajo','Braseros que se vuelcan y grietas que queman.\nHielo que resbala y puntas que se rompen.',D(0,6)),('Agua arriba, rayo abajo','Fuentes y un riachuelo que apaga y frena.\nPostes: un rayo salta de uno a otro.',D(1,7)),
     ('Tierra arriba, viento abajo','Rocas para cubrirse, que se pueden romper.\nRachas que empujan a quien pasa.',D(2,3)),('Acero arriba, planta abajo','Planchas hincadas que paran hechizos.\nSetos y árboles que tapan y arden.',D(4,5)),
     ('Vapor arriba, arena abajo','Chorros a su ritmo, que esconden y empujan.\nDunas que frenan y hoyos que tragan.',D(8,9)),('Dos contra dos','Un cuarto para cada uno.',lambda p:fight(p,(1,0,7,5)))],3,760,150)
