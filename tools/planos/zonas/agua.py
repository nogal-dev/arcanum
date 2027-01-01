"""The city of water, from above with the sea taken off: python tools/planos/zonas/agua.py <out.jpg>   (CLEAN=1: no numbers, labels or frame)
It stands on the lip of an abyss. Each wall of its dome is held by two mages, one by day and one by night, and every wall is the same length for ever:
there were twelve, there are six, and with each one lost the rest had to close up. One square is 1.5 m."""
import sys,os,math,random
import numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
MW,MH,S=250,210,9; SZ=(MW*S,MH*S); CLEAN=os.environ.get('CLEAN')
F=lambda s:ImageFont.truetype('C:/Windows/Fonts/seguisb.ttf',s) if s<40 else ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',s)
INK=(40,34,30); mix=lambda a,b,t:tuple(int(x+(y-x)*t) for x,y in zip(a,b)); P=lambda q:[(x*S,y*S) for x,y in q]
def sm(p,n=14):
    o=[]; q=[p[0]]+list(p)+[p[-1]]
    for a,b,c,d in zip(q,q[1:],q[2:],q[3:]):
        for k in range(n): t=k/n; o.append(tuple(.5*(2*b[i]+(c[i]-a[i])*t+(2*a[i]-5*b[i]+4*c[i]-d[i])*t*t+(3*b[i]-a[i]-3*c[i]+d[i])*t**3) for i in(0,1)))
    return o+[p[-1]]
def inside(x,y,q):
    c=False
    for (a,b),(e,f) in zip(q,q[1:]+q[:1]):
        if (b>y)!=(f>y) and x<(e-a)*(y-b)/(f-b)+a: c=not c
    return c
C=(118,106); SIDE=46; R=lambda n:SIDE/2/math.sin(math.pi/n); at=lambda r,a,c=C:(c[0]+r*math.cos(math.radians(a)),c[1]+r*math.sin(math.radians(a)))
poly=lambda n,c=C,k=1:[at(R(n)*k,(30 if n==6 else 90+180/n if n%2==0 else 90)+360/n*i,c) for i in range(n)]; HEX,OLD=poly(6),poly(12)
LIP=sm([(-6,158),(30,141),(70,130),(106,131),(140,136),(176,131),(216,145)],30); LY=np.array([a for a,_ in LIP]); LX=np.array([b for _,b in LIP]); E=lambda y:float(np.interp(y,LY,LX))
STEP,LAST=12,72; level=lambda x,y:max(0,min(6,int((x-E(y))//STEP)+1))                       # terraces down the wall, then nothing
LOST=[at(R(12-i),a) for i,a in enumerate((-12,130,250,44,190,300))]                          # each stone stayed where its wall was when its mage died
SINGLE=1                                                                                     # the wall that one mage holds alone
EW=sm([(-4,100),(40,103),(80,108),(118,106),(150,104),(180,108),(206,112)]); NS=[(E(y)-13 if abs(y-106)>18 else E(y)-13+(C[0]-E(y)+13)*(1-abs(y-106)/18),y) for y in range(-4,216,3)]
NEEDLE,BELL=(62,60),(95,84); TENTS,GUILD,CARTO,SPRING,GARDEN=(100,131),(88,117),(151,120),(141,90),(34,178)
def near(p,q): return min(math.hypot(p[0]-a,p[1]-b) for a,b in q)
def houses():
    g=random.Random(5); o=[]
    for off in [-5.5,-21,-31,-37,-48,-54,-65,-71,-82,-88]+[STEP*k+5.6 for k in range(6)]:
        y=12
        while y<202:
            x=E(y)+off; t=math.atan2(E(y+2)-E(y-2),4); w=g.uniform(5.4,7); y+=w+1.1+(3 if g.random()<.14 else 0)
            if not inside(x,y,poly(12,C,.965)) or near((x,y),EW)<6 or near((x,y),NS)<5.2 or math.hypot(x-C[0],y-C[1])<18 or math.hypot(x-NEEDLE[0],y-NEEDLE[1])<18 or g.random()<.06: continue
            if any(math.hypot(x-a,y-b)<r for a,b,r in((*BELL,11),(*TENTS,10.5),(*GUILD,10),(*CARTO,7),(*SPRING,6))) or near((x,y),LOST)<6: continue
            o.append((x,y,w-.6,5,-t,g.randrange(5)))
    return o
HOUSES=houses(); ROOF=((232,228,214),(118,170,172),(214,182,146),(150,192,178),(196,120,92))
def floor():
    y,x=np.mgrid[0:SZ[1]:3,0:SZ[0]:3]/S; off=x-np.interp(y[:,0],LY,LX)[:,None]; lv=np.clip(np.floor(off/STEP)+1,0,6); void=off>LAST; r=np.random.RandomState(3); n=sum(np.array(Image.fromarray(r.rand(MH//k+2,MW//k+2).astype('f4')).resize((x.shape[1],x.shape[0]),Image.BICUBIC))*w for k,w in((26,.6),(9,.4)))-.5
    n=np.round(n*7)/7; col=np.stack([210-lv*7+n*26,198-lv*7+n*26,168-lv*3+n*22],-1); return Image.fromarray(np.clip(col,0,255).astype('u1')).resize(SZ,Image.NEAREST),off,lv,void
def draw(inner=HEX,sea=False,bare=False):
    g=random.Random(8); m,off,lv,void=floor(); d=ImageDraw.Draw(m); ln=lambda q,c,w: d.line(P(q),fill=c,width=int(w*S),joint='curve')
    for k in range(6): q=[(E(y)+STEP*k,y) for y in range(-4,216,3)]; ln([(a+1,b) for a,b in q],(120,108,92),1.7); ln(q,(238,230,206),.5)
    # fields of weed, fish pens and the spring
    for i in range(7): q=sm([(GARDEN[0]-22+i*6.6,GARDEN[1]-12),(GARDEN[0]-20+i*6.6,GARDEN[1]),(GARDEN[0]-23+i*6.6,GARDEN[1]+12)]); ln(q,(66,128,78),2.6); [d.ellipse(P([(a-1,b-1),(a+1,b+1)]),fill=(104,168,92)) for a,b in q[::5]]
    for x,y in((18,62),(31,50)): d.ellipse(P([(x-6,y-6),(x+6,y+6)]),outline=(120,92,62),width=8); [d.line(P([at(6,a,(x,y)),at(6,a+150,(x,y))]),fill=(150,122,86),width=3) for a in range(0,360,40)]
    for x,y,r,c in((*BELL,9,(226,214,184)),(*TENTS,10,(216,200,166))): d.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=c,outline=(150,134,110),width=5)
    ln([SPRING,(SPRING[0]+6,SPRING[1]+2),(SPRING[0]+9,SPRING[1]+8)],(96,176,206),1.3); d.ellipse(P([(SPRING[0]-3.4,SPRING[1]-3.4),(SPRING[0]+3.4,SPRING[1]+3.4)]),fill=(96,176,206),outline=(232,226,210),width=9)
    def house(x,y,w,h,t,c,dark=False):
        q=lambda u,v:(x+v*math.cos(t)-u*math.sin(t),y+v*math.sin(t)+u*math.cos(t)); d.polygon(P([(a+.8,b+1) for a,b in(q(-w/2,-h/2),q(w/2,-h/2),q(w/2,h/2),q(-w/2,h/2))]),fill=(132,118,98)); d.polygon(P([q(-w/2,-h/2),q(w/2,-h/2),q(w/2,0),q(-w/2,0)]),fill=c); d.polygon(P([q(-w/2,0),q(w/2,0),q(w/2,h/2),q(-w/2,h/2)]),fill=mix(c,(60,54,60),.24)); d.line(P([q(-w/2,-h/2),q(w/2,-h/2),q(w/2,h/2),q(-w/2,h/2),q(-w/2,-h/2)]),fill=(70,58,54),width=4); d.line(P([q(-w/2,0),q(w/2,0)]),fill=(70,58,54),width=3)
    for h in HOUSES: house(*h[:5],ROOF[h[5]])
    house(*GUILD,11,8.5,0,(176,74,58)); house(CARTO[0],CARTO[1],6,5,0,(206,160,82))
    for i in range(11): a=i*360/8 if i<8 else (i-8)*120; r=6.6 if i<8 else 2.4; x,y=at(r,a+9,TENTS); d.polygon(P([(x-1.9,y+1.3),(x,y-1.9),(x+1.9,y+1.3)]),fill=((196,92,66),(222,196,146),(86,132,140))[i%3],outline=(66,50,42),width=3)
    for x,y in LOST[1:]: d.ellipse(P([(x-3.2,y-3.2),(x+3.2,y+3.2)]),fill=(150,146,140),outline=(72,68,70),width=6); d.ellipse(P([(x-1.7,y-1.7),(x+1.7,y+1.7)]),fill=(196,192,182)); d.ellipse(P([(x+2.4,y+1.6),(x+4,y+3.2)]),fill=(255,214,128),outline=(90,70,40),width=2)
    # the streets of water, up on arches
    for q in(EW,NS): ln([(a+1.6,b+2.2) for a,b in q],(120,106,88),5.4); ln(q,(228,220,198),5.6); ln(q,(92,84,80),4.5); ln(q,(56,142,178),3.9); ln([(a,b-.8) for a,b in q],(130,200,218),.5)
    # the tower and its basin
    c=lambda r,f,o=None,w=5: d.ellipse(P([(C[0]-r,C[1]-r),(C[0]+r,C[1]+r)]),fill=f,outline=o,width=w)
    c(13,(228,220,198),(96,86,80)); c(11,(56,142,178),(92,84,80)); c(7.6,(238,234,222),(96,86,80)); c(5.8,(214,206,190))
    dry=m
    # everything the sea has now: bluer and darker the deeper it is
    a=np.array(m.resize((off.shape[1],off.shape[0]),Image.BILINEAR)).astype('f4'); dep=np.clip(.52+.05*lv,0,.84)[...,None]; sea_c=np.array([44,104,142])-np.stack([lv*3.2,lv*9,lv*9],-1); full=np.array(m).astype('f4')
    up=lambda v:np.array(Image.fromarray(v.astype('f4')).resize(SZ,Image.BILINEAR))
    D=up(dep[...,0])[...,None]; SC=np.stack([up(sea_c[...,i]) for i in range(3)],-1); V=np.clip((up(off)-LAST)/26,0,1)[...,None]; wet=full*(1-D)+SC*D; wet=np.where(up(off)[...,None]>LAST,np.array([20,48,76])*(1-V)+np.array([5,12,26])*V,wet); wet=Image.fromarray(wet.astype('u1')); dw=ImageDraw.Draw(wet)
    q=[(E(y)+LAST,y) for y in range(-4,216,3)]; dw.line(P(q),fill=(88,132,150),width=6,joint='curve')
    # what lives down there, hardly seen, and the first stone beside it
    b=Image.new('L',SZ); bd=ImageDraw.Draw(b); body=sm([(246,40),(226,62),(222,92),(236,120),(234,150),(218,176),(226,206)],20)
    for i,(x,y) in enumerate(body): r=7*math.sin(math.pi*min(1,(i+8)/(len(body)+8)))+1.5; bd.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=255)
    wet.paste((22,50,74),(0,0),b.filter(ImageFilter.GaussianBlur(9)).point(lambda v:int(v*.8))); dw=ImageDraw.Draw(wet); glow=Image.new('RGB',SZ); gd=ImageDraw.Draw(glow); gl=lambda x,y,r,k: gd.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=k); gl(229,105,8,(20,120,130)); gl(229,105,3,(70,220,220)); x,y=LOST[0]; dw.polygon(P([(x-5,y+2),(x+4,y-2.4),(x+6,y+.6),(x-3,y+5)]),fill=(74,92,104),outline=(30,44,60),width=4)
    for i,h in enumerate(HOUSES):
        if not inside(h[0],h[1],inner) and i%3==0: gl(h[0],h[1],2.6,(20,90,84)); dw.ellipse(P([(h[0]-.6,h[1]-.6),(h[0]+.6,h[1]+.6)]),fill=(168,240,214))
    def swim(x,y,t): r=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t)); dw.polygon(P([r(2.2,0),r(.6,.8),r(-1.6,.3),r(-3.2,1.1),r(-2.8,0),r(-3.2,-1.1),r(-1.6,-.3),r(.6,-.8)]),fill=(150,226,198),outline=(28,72,84),width=3)
    for x,y,t in((40,88,.4),(72,150,2),(103,30,1),(176,70,2.6),(168,128,.3),(186,100,-.8),(52,126,-1),(150,178,3),(84,180,.2),(120,186,-.6),(24,172,.9),(20,104,.1),(190,140,1.9)): swim(x,y,t)
    hm=Image.new('L',SZ); ImageDraw.Draw(hm).polygon(P(inner),fill=255); m=Image.composite(dry,wet,hm); d=ImageDraw.Draw(m)
    for x,y,t in((103,107.6,0),(136,105,3.1),(118,80,1.5),(122,130,-1.5)): dw=d; swim(x,y,t)
    if bare: return m
    # the walls of water: five held, and one that one alone holds
    n=len(inner); al=Image.new('L',SZ); ad=ImageDraw.Draw(al); [ad.line(P([a,b]),fill=150,width=int(3.4*S)) for a,b in zip(inner,inner[1:]+inner[:1])]; m.paste((150,226,240),(0,0),al.filter(ImageFilter.GaussianBlur(12))); d=ImageDraw.Draw(m)
    for i,(a,b) in enumerate(zip(inner,inner[1:]+inner[:1])):
        mid=((a[0]+b[0])/2,(a[1]+b[1])/2); d.line(P([C,mid]),fill=(190,244,250),width=3)
        if n==6 and i==0:
            for k in range(23):
                if k%3<2: j=lambda t,o:(a[0]+(b[0]-a[0])*t+o*math.cos(t*40),a[1]+(b[1]-a[1])*t+o*math.sin(t*31)); d.line(P([j(k/23,.9),j((k+1)/23,.9)]),fill=(226,250,252),width=7)
            for k in range(7): t=.12+k*.12; x,y=a[0]+(b[0]-a[0])*t-2.6-g.random()*2,a[1]+(b[1]-a[1])*t-3-g.random()*2; d.ellipse(P([(x-1.7,y-1),(x+1.7,y+1)]),fill=(92,164,190))
        else: d.line(P([a,b]),fill=(40,104,140),width=18); d.line(P([a,b]),fill=(214,248,252),width=9)
    for x,y in inner: d.polygon(P([at(3.4,45*i+22,(x,y)) for i in range(8)]),fill=(186,182,172),outline=(66,62,66),width=7); d.ellipse(P([(x-1.5,y-1.5),(x+1.5,y+1.5)]),fill=(170,240,248),outline=(66,110,124),width=3)
    for i in range(6): x,y=at(4.3,60*i+60); d.ellipse(P([(x-1,y-1),(x+1,y+1)]),fill=(36,66,110) if i else (170,60,60),outline='white',width=2)
    d.ellipse(P([(C[0]-1.9,C[1]-1.9),(C[0]+1.9,C[1]+1.9)]),fill=(214,252,255)); gl(*C,9,(40,90,100))
    # the needle of rock, the harbour on it and the pier they lengthen each time the dome shrinks
    x,y=NEEDLE; rk=[at(13*(1+g.uniform(-.14,.14)),a,NEEDLE) for a in range(0,360,24)]; d.polygon(P([(a+2.5,b+4) for a,b in rk]),fill=(24,58,82)); d.polygon(P(rk),fill=(128,120,112),outline=(232,244,246),width=12); d.polygon(P([at(9.5*(1+g.uniform(-.14,.14)),a,NEEDLE) for a in range(0,360,24)]),fill=(150,158,112)); [house(a,b,5,4,t,k) for a,b,t,k in((57,55,0,(196,120,92)),(64,53,.2,(214,182,146)),(57,64,-.2,(196,120,92)))]
    u=((BELL[0]-69)/31,(BELL[1]-66)/31); d.line(P([(69+3,66+6),(BELL[0]+3,BELL[1]+6)]),fill=(120,106,88),width=int(2.6*S)); d.line(P([(69,66),BELL]),fill=(84,58,42),width=int(3.4*S)); d.line(P([(69,66),BELL]),fill=(164,120,80),width=int(2.6*S))
    for i in range(15): a,b=69+(BELL[0]-69)*i/15,66+(BELL[1]-66)*i/15; d.line(P([(a-.9,b+1.1),(a+.9,b-1.1)]),fill=(104,74,52),width=3)
    for a in(0,.36,.68): d.line(P([(69+(BELL[0]-69)*a-1.5,66+(BELL[1]-66)*a+2),(69+(BELL[0]-69)*a+1.5,66+(BELL[1]-66)*a-2)]),fill=(60,42,32),width=9)
    d.ellipse(P([(BELL[0]-3.6,BELL[1]-3.6),(BELL[0]+3.6,BELL[1]+3.6)]),fill=(196,142,62),outline=(84,56,28),width=7); d.ellipse(P([(BELL[0]-1.5,BELL[1]-1.5),(BELL[0]+1.5,BELL[1]+1.5)]),fill=(232,190,104),outline=(84,56,28),width=3)
    for a,b,t in((46,48,.6),(43,68,-.3)): r=lambda p,q:(a+p*math.cos(t)-q*math.sin(t),b+p*math.sin(t)+q*math.cos(t)); d.polygon(P([r(-4,-1.6),r(2,-1.6),r(5,0),r(2,1.6),r(-4,1.6)]),fill=(134,92,60),outline=(54,38,30),width=4); d.line(P([r(-.5,-3),r(-.5,3)]),fill=(240,232,208),width=12)
    q=OLD+OLD[:1]
    for a,b in zip(q,q[1:]):
        for k in range(0,16,2): d.line(P([(a[0]+(b[0]-a[0])*k/16,a[1]+(b[1]-a[1])*k/16),(a[0]+(b[0]-a[0])*(k+1)/16,a[1]+(b[1]-a[1])*(k+1)/16)]),fill=(182,226,236),width=5)
    return ImageChops.screen(m,glow.filter(ImageFilter.GaussianBlur(13)))
if __name__=='__main__':
    if CLEAN: draw().save(sys.argv[1]); sys.exit()
    LIST=(('La campana','Baja de la isla y atraviesa la cúpula. Así se entra'),('La aguja y el muelle','Lo alargan cada vez que la cúpula encoge'),('La torre','Los magos, dos por pared: uno de día y otro de noche'),('La pared de uno solo','Lleva semanas casi sin dormir, y ya gotea'),('Los pilares perdidos','Seis. Cada uno, con el nombre de quien murió'),('El primer pilar','Se cayó al abismo'),('Las casas partidas','Media cocina seca y media en el agua'),('Las tiendas','Familias que tenían la casa fuera'),('La sucursal del gremio','Aquí los encargos dan por hecho que nadas'),('Las calles de agua','Sobre arcos: la gente del agua entra nadando'),('Los barrios de fuera','Ya solo vive allí la gente del agua'),('Las terrazas','Bajan por la pared, hacia lo oscuro'),('El abismo','Hay algo enorme. Se ve una luz'),('La fuente dulce','Agua que se puede beber: sale de la roca'),('Las huertas de algas','Lo que comen los dos pueblos'),('La casa del cartógrafo','Pegada a la cúpula. Dibuja el fondo del mar'))
    m=draw(); X0,Y0=44,96; W=1094; H=W*150//250; im=Image.new('RGB',(X0+SZ[0]+850,Y0+SZ[1]+30+92+H+34),(252,246,228)); im.paste(m,(X0,Y0)); d=ImageDraw.Draw(im); d.rectangle([X0,Y0,X0+SZ[0],Y0+SZ[1]],outline=(66,48,38),width=6); d.text((X0,16),'La ciudad de Agua, con el mar quitado',font=F(54),fill=INK)
    AT=((95,76),(62,74),(118,92),(139,145),(59,86),(206,100),(78,94),(TENTS[0],142.5),(GUILD[0],125),(40,110),(66,140),(174,92),(232,92),(147,84),(34,160),(157,126))
    def Nn(x,y,t): X,Y=X0+x*S,Y0+y*S; d.ellipse([X-27,Y-27,X+27,Y+27],fill=(166,28,34),outline='white',width=4); d.text((X,Y-2),t,font=F(31),fill='white',anchor='mm')
    for x,y in((12,30),(36,26),(10,128),(70,198),(118,14),(172,24),(160,190),(196,170),(214,50),(206,140),(226,190),(190,60)): d.ellipse([X0+x*S-13,Y0+y*S-13,X0+x*S+13,Y0+y*S+13],fill=(170,40,40),outline='white',width=4)
    for i,(x,y) in enumerate(AT): Nn(x,y,str(i+1))
    def B(x,y,t,a='mm'): X,Y=X0+x*S,Y0+y*S; b=d.textbbox((X,Y),t,font=F(32),anchor=a); d.rectangle([b[0]-10,b[1]-8,b[2]+10,b[3]+10],fill=(252,246,228),outline=(92,70,48),width=2); d.text((X,Y),t,font=F(32),fill=INK,anchor=a)
    B(3,20,'A la capital, en barco','lm'); B(74,11,'Hasta aquí llegaba','rm'); d.line([X0+75*S,Y0+12*S,X0+90*S,Y0+21*S],fill=(252,240,200),width=5)
    X=X0+SZ[0]+62; Y=Y0+8
    for i,(a,b) in enumerate(LIST): d.ellipse([X-28,Y,X+28,Y+56],fill=(166,28,34),outline='white',width=3); d.text((X,Y+26),str(i+1),font=F(30),fill='white',anchor='mm'); d.text((X+48,Y-9),a,font=F(36),fill=INK); d.text((X+48,Y+35),b,font=F(28),fill=(96,80,66)); Y+=112
    d.ellipse([X-13,Y+12,X+13,Y+38],fill=(170,40,40),outline='white',width=3); d.text((X+48,Y),'Criaturas',font=F(34),fill=INK)
    def put_(x,y,q,a,b=''): im.paste(q,(x,y+92)); d.rectangle([x,y+92,x+q.width,y+92+q.height],outline=(66,48,38),width=5); d.text((x,y),a,font=F(34),fill=INK); d.text((x,y+44),b,font=F(28),fill=(96,80,66))
    # how it shrank: every wall the same length, one fewer each time
    k=3.35; q=Image.new('RGB',(W,H),(30,76,108)); e=ImageDraw.Draw(q); cc=(W*.3,H/2); big=lambda n:[(cc[0]+(x-C[0])*k,cc[1]+(y-C[1])*k) for x,y in poly(n)]
    for n in range(12,5,-1): e.polygon(big(n),fill=mix((40,92,124),(214,204,172),0 if n>6 else 1),outline=(214,244,250) if n in(12,6) else (110,164,186),width=8 if n in(12,6) else 4)
    f=big(5); [e.line([(a[0]+(b[0]-a[0])*t/9,a[1]+(b[1]-a[1])*t/9),(a[0]+(b[0]-a[0])*(t+1)/9,a[1]+(b[1]-a[1])*(t+1)/9)],fill=(196,44,44),width=8) for a,b in zip(f,f[1:]+f[:1]) for t in range(0,9,2)]
    for i,(x,y) in enumerate(LOST): x,y=cc[0]+(x-C[0])*k,cc[1]+(y-C[1])*k; e.ellipse([x-21,y-21,x+21,y+21],fill=(196,192,182),outline=(50,50,58),width=4); e.text((x,y-1),str(i+1),font=F(27),fill=INK,anchor='mm')
    for i,(a,b,c_) in enumerate((('12','Al principio',(214,244,250)),('6','Ahora: menos de la cuarta parte',(214,204,172)),('5','Si muere otro',(232,92,84)))): y=H*.25+i*H*.25; e.text((W*.65,y),a,font=F(74),fill=c_,anchor='rm'); e.text((W*.67,y+4),b.replace(': ',':\n'),font=F(29),fill='white',anchor='lm',spacing=2)
    Y=Y0+SZ[1]+30; put_(X0,Y,q,'De doce lados a seis','Cada pared mide siempre lo mismo. Con una menos, las demás se tienen que juntar'); w=44; x0,y0=114,60; put_(X0+W+62,Y,draw(bare=False).crop((x0*S,y0*S,(x0+w)*S,int((y0+w*H/W)*S))).resize((W,H),Image.LANCZOS),'La pared, de cerca','Hay casas que tienen medio cuarto a cada lado')
    im.save(sys.argv[1],quality=90); print(im.size)
