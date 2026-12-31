# The seat of the Circle of Ash (the owner's idea): two ziggurats point to point under the crag, Noctis's room afloat between them, and the
# drowned way out to the sea. python tools/planos/circulo_zigurats.py out.jpg
import sys,math,random
from PIL import Image,ImageDraw,ImageFont,ImageFilter
Z=2; PW,PH=1420,1640; W,H=PW+40+900,PH+140; INK=(34,26,32); LIT=(250,196,96); rnd=random.Random(8)
F=lambda n,b='b': ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',n*Z)
SKY,ROCK,ROCK2,DARK,SEA,DEEP=(196,170,176),(92,84,86),(72,65,70),(36,28,42),(66,106,138),(40,68,100); AIR=(24,30,52)
im=Image.new('RGB',(PW*Z,PH*Z),SKY); d=ImageDraw.Draw(im)
def line(p,c=INK,w=3): d.line([(x*Z,y*Z) for x,y in p],fill=c,width=int(w*Z),joint='curve')
def poly(p,f,o=INK,w=3): d.polygon([(x*Z,y*Z) for x,y in p],fill=f); o and line(list(p)+[p[0]],o,w)
def oval(x,y,a,b,f,o=INK,w=3): d.ellipse([(x-a)*Z,(y-b)*Z,(x+a)*Z,(y+b)*Z],fill=f,outline=o,width=int(w*Z) if o else 0)
def disc(x,y,r,f,o=INK,w=3): oval(x,y,r,r,f,o,w)
def box(a,b,c,e,f,o=INK,w=3): poly([(a,b),(c,b),(c,e),(a,e)],f,o,w)
def wob(p,k=6,n=6):
    r=[]
    for (x,y),(u,v) in zip(p,p[1:]):
        for i in range(n): t=i/n; r.append((x+(u-x)*t+rnd.uniform(-k,k),y+(v-y)*t+rnd.uniform(-k,k)))
    return r+[p[-1]]
def glow(x,y,r,c,a=120):
    global im,d; m=Image.new('L',im.size); ImageDraw.Draw(m).ellipse([(x-r)*Z,(y-r)*Z,(x+r)*Z,(y+r)*Z],fill=a); im.paste(c,(0,0),m.filter(ImageFilter.GaussianBlur(r*Z*.4))); d=ImageDraw.Draw(im)
def person(x,y,c=(70,50,72),s=1.2): poly([(x-5*s,y),(x+5*s,y),(x+2.5*s,y-13*s),(x-2.5*s,y-13*s)],c,INK,1.5); disc(x,y-16*s,3.6*s,(226,190,156),INK,1.5)
def shade(c,k): return tuple(max(0,min(255,int(v*k))) for v in c)
SL,LK=420,1460          # the sea's level, and the lake's
# --- sea, land, cliff
box(1100,SL,PW,PH,SEA,None); line([(1240,SL),(PW,SL)],(170,204,220),4)
land=wob([(0,300),(150,280),(330,232),(600,214),(850,226),(1010,270),(1130,320),(1226,350),(1250,392)],5)+[(1252,SL-6),(1250,560)]+wob([(1250,590),(1330,640),(PW,664)],5)
poly(land+[(PW,PH),(0,PH)],ROCK); line([(x,y+3) for x,y in land[:44]],(124,104,72),9)
for _ in range(210):
    x,y=rnd.uniform(6,PW-30),rnd.uniform(330,PH-8); (x<1230 or y>690) and line([(x,y),(x+rnd.uniform(14,36),y+rnd.uniform(-7,7))],ROCK2,3)
for x,y in((60,290),(210,268),(960,252),(1080,300)): line([(x,y),(x,y-36)],(66,46,44),5); [line([(x,y-k),(x+s*16,y-k-16)],(66,46,44),3) for k,s in((16,1),(24,-1),(32,1))]
def ruin(cx,y,k,c=(122,114,116)):
    P=lambda *p:[(cx+a*k,y-b*k) for a,b in p]
    poly(P((-150,0),(-150,58),(-136,70),(-126,48),(-112,62),(-104,30),(-70,24),(-56,0)),c); poly(P((40,0),(40,86),(52,112),(62,92),(78,104),(90,66),(100,70),(104,0)),c); poly(P((-30,0),(-28,38),(-12,46),(0,30),(20,34),(26,0)),(104,96,98)); poly(P((120,0),(124,30),(140,40),(150,18),(170,0)),c)
    for a,b in((60,50),(78,70),(-130,30)): poly(P((a-5,b),(a+5,b),(a+5,b+16),(a-5,b+16)),(40,34,40),INK,1.5)
ruin(590,220,1.05)
# --- the cave, the catacombs over it
C=wob([(150,620),(230,548),(420,528),(590,522),(770,528),(950,550),(1026,620),(1060,820),(1040,1060),(1064,1300),(1050,1440),(1010,1560),(800,1596),(590,1604),(370,1596),(170,1560),(130,1430),(116,1240),(138,1000),(112,800),(150,620)],7)
poly(C,DARK,INK,5); CX=590
for r,a in((430,40),(300,44),(170,60)): glow(CX,995,r,(104,60,80),a)
box(574,220,606,360,(52,44,54)); box(470,356,710,424,(52,44,54)); box(574,420,606,540,(52,44,54)); [disc(x,y,6,(214,206,186),INK,1.5) for y in(376,396,412) for x in range(484,700,17) if not 566<x<612]
# --- the lake, lower than the sea
mk=Image.new('L',im.size); ImageDraw.Draw(mk).polygon([(x*Z,y*Z) for x,y in C],fill=255); ImageDraw.Draw(mk).rectangle([0,0,PW*Z,LK*Z],fill=0); im.paste(AIR,(0,0),mk); d=ImageDraw.Draw(im)
# --- the way out: a shaft full of water, from the lake's side up to a pool in an ordinary cave
sh=[(1006,1510),(1090,1524),(1150,1490),(1168,1400),(1168,1000),(1170,700),(1170,460)]
def path(p,c,w): line(p,c,w); [disc(x,y,w/2,c,None) for x,y in p]
path(sh,INK,82); path(sh,DEEP,74); oval(1030,1512,26,40,AIR,None)
poly([(1250,SL),(1250,500),(1216,512),(1190,480),(1146,480),(1112,470),(1096,430),(1094,392),(1120,352),(1176,338),(1226,352),(1252,386)],DARK,INK,4); poly([(1258,SL),(1258,498),(1216,509),(1190,478),(1146,478),(1114,468),(1098,430),(1096,SL)],SEA,None); poly([(1137,470),(1203,470),(1205,520),(1133,520)],DEEP,None); line([(1096,SL),(1260,SL)],(170,204,220),4)
glow(1062,1520,44,(190,120,200),190); oval(1066,1520,8,37,(206,150,216),(110,60,120),2)
line([(122,LK),(1050,LK)],(120,130,160),3)
# --- a ziggurat, seen from the front: s=1 hangs from y with its point down, s=-1 stands on y with its point up
ST=(126,112,118); WID,HT=(790,640,490,340,200),74
def zig(y,s,c):
    for i,w in enumerate(WID):
        a,b=y+s*i*HT,y+s*(i+1)*HT; t=min(a,b); k=1.06-.07*i
        box(CX-w/2,t,CX+w/2,t+HT,shade(c,k)); e=a if s>0 else b; box(CX-w/2-7,(b-12 if s>0 else b),CX+w/2+7,(b if s>0 else b+12),shade(c,k*.8),INK,2)
        [line([(x,t+(8 if s>0 else 16)),(x,t+HT-(14 if s>0 else 4))],shade(c,k*.86),2) for x in range(int(CX-w/2)+22,int(CX+w/2)-8,44)]
        for x in range(int(CX-w/2)+44,int(CX+w/2)-20,44):
            if abs(x-CX)>26 and rnd.random()<.72: yy=t+HT/2+2; poly([(x-7,yy+14),(x-7,yy-7),(x,yy-15),(x+7,yy-7),(x+7,yy+14)],LIT if rnd.random()<.75 else (44,36,46),INK,2)
        yy=t+HT/2; box(CX-13,yy-16,CX+13,yy+(24 if s<0 else 22),(58,44,54),INK,2); 
TOP=540; BASE=LK+14
box(CX-420,BASE,CX+420,BASE+34,(84,76,80)); zig(TOP,1,ST); zig(BASE,-1,(138,112,104)); A,B=TOP+5*HT,BASE-5*HT; M=(A+B)/2
# the ash that runs from one to the other, round the room and never through it
for _ in range(900):
    t=rnd.random(); y=A+t*(B-A); w=16+74*math.sin(math.pi*t)**.8; a=rnd.uniform(0,6.28); disc(CX+w*math.cos(a)+rnd.gauss(0,4),y,rnd.uniform(1,2.8),rnd.choice([(196,186,188),(150,140,146),(226,140,86)]),None)
# --- Noctis's room, afloat
glow(CX,M,96,(240,150,80),130); poly([(CX-62,M-6),(CX+62,M-6),(CX+40,M+30),(CX,M+44),(CX-40,M+30)],(84,70,80)); poly([(CX-54,M-8),(CX-46,M-34),(CX-24,M-50),(CX+24,M-50),(CX+46,M-34),(CX+54,M-8)],(66,48,62)); box(CX-68,M-10,CX+68,M,(150,134,136))
for x in(-34,-12,12,34): poly([(CX+x-6,M-13),(CX+x-6,M-30),(CX+x,M-38),(CX+x+6,M-30),(CX+x+6,M-13)],LIT,INK,2)
# --- the four lifts of stone, from corner to corner
for sx in(-1,1):
    for x,back in((CX+sx*330,1),(CX+sx*428,0)):
        y0,y1=(TOP+HT*2-30,BASE-HT*2+30) if back else (TOP+HT-20,BASE-HT+20); c=(92,82,92) if back else (150,138,140)
        [line([(x+k,y0),(x+k,y1)],c,2 if back else 3) for k in(-13,13)]
        y={(-1,0):860,(1,0):1180,(-1,1):1090,(1,1):930}[(sx,back)]; s=.75 if back else 1; glow(x,y+16,30*s,(230,140,90),120); poly([(x-34*s,y),(x+34*s,y),(x+24*s,y+18*s),(x-24*s,y+18*s)],shade((150,138,140),.7 if back else 1),INK,2.5)
        if not back: person(x-12,y); person(x+12,y,(120,60,70))
# --- the quay and the boats, each in its bubble
box(930,LK-14,1046,LK+8,(96,70,52)); [line([(x,LK+8),(x,LK+46)],(70,50,40),5) for x in(944,990,1036)]; person(956,LK-14); person(976,LK-14); glow(1030,LK-44,26,LIT,120); line([(1030,LK-14),(1030,LK-44)],INK,3); disc(1030,LK-46,6,LIT,INK,2)
def boat(x,y,k=1,bub=1,st=0):
    if bub: oval(x,y-6*k,36*k,30*k,(110,150,180),(206,230,240),3)
    [person(x+a*k,y+2,c,.9*k) for a,c in((-9,(70,50,72)),(9,(120,60,70)))]; poly([(x-28*k,y),(x+28*k,y),(x+19*k,y+14*k),(x-20*k,y+14*k)],(104,70,48),INK,2.5); line([(x-24*k,y+5*k),(x+24*k,y+5*k)],(168,160,160),2)
    if st: line([(x,y+14),(x,y+38)],(200,190,170),2); poly([(x-11,y+38),(x+11,y+38),(x+13,y+56),(x-13,y+56)],(150,142,140),INK,2)
boat(1168,1180,1,1,0); boat(1168,760,1,1,1); boat(1172,SL-5,1,0); boat(1330,SL-5,1.1,0)
[disc(1168+rnd.uniform(-26,26),y,rnd.uniform(2,5),None,(170,204,220),1.5) for y in range(560,1130,34)]
boat(880,LK-3,1,0)
# --- numbers and words
N=[('Las ruinas','lo único que se ve desde fuera',400,196),('Las catacumbas','la entrada andando, por la escalera',740,392),('El zigurat de arriba','cuelga del techo; cada piso, más pequeño',168,582),
 ('La sala de Noctis','flota en el hueco; aquí se reúne el Círculo',CX,M+20),('El zigurat de abajo','hay que llegar a su punta, no a su fondo',168,1432),('Los ascensores de piedra','cuatro, uno por esquina, por fuera',CX-428,960),
 ('El lago','mucho más bajo que el mar',250,1520),('El embarcadero','de aquí salen las barcas',900,LK-50),('La tapa','lo que impide que el mar lo inunde todo',1062,1590),
 ('El pozo de agua','se baja con una piedra de lastre; para subir, se suelta',1240,960),('Una cueva cualquiera','con un charco hondo y nada más',1060,SL-44)]
for i,(_,_,x,y) in enumerate(N): disc(x,y,21,(158,34,34),(255,248,232),4); d.text((x*Z,y*Z),str(i+1),font=F(24),fill='white',anchor='mm')
def tag(x,y,t): f=F(24); w=d.textlength(t,font=f)/Z; box(x-w/2-10,y-19,x+w/2+10,y+21,(251,244,226),(92,70,58),2); d.text((x*Z,y*Z),t,font=f,fill=INK,anchor='mm')
tag(1330,500,'El mar'); 
line([(1290,SL),(1290,LK)],(251,244,226),3) if 0 else None
o=Image.new('RGB',(W*Z,H*Z),(251,244,226)); e=ImageDraw.Draw(o); e.text((40*Z,20*Z),'El Círculo de Ceniza: los dos zigurats',font=F(50),fill=INK); o.paste(im,(40*Z,100*Z)); e.rectangle([40*Z,100*Z,(40+PW)*Z,(100+PH)*Z],outline=INK,width=5*Z)
for i,(t,s,_,_) in enumerate(N):
    x,y=PW+100,160+i*136; e.ellipse([(x-26)*Z,(y-26)*Z,(x+26)*Z,(y+26)*Z],fill=(158,34,34),outline=(255,248,232),width=4*Z); e.text((x*Z,y*Z),str(i+1),font=F(30),fill='white',anchor='mm'); e.text(((x+44)*Z,(y-36)*Z),t,font=F(38),fill=INK); e.text(((x+44)*Z,(y+14)*Z),s,font=F(29,''),fill=(92,74,64))
o=o.resize((W,H),Image.LANCZOS); o.save(sys.argv[1],quality=90); print(o.size)
