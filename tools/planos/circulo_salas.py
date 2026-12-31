# What is on each floor of the Circle's two ziggurats, cut open. python tools/planos/circulo_salas.py out.jpg
import sys,math,random
from PIL import Image,ImageDraw,ImageFont,ImageFilter
Z=2; PW,PH=1330,2010; W,H=PW+60+960,PH+140; INK=(34,26,32); LIT=(250,196,96); rnd=random.Random(5)
F=lambda n,b='b': ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',n*Z)
im=Image.new('RGB',(PW*Z,PH*Z),(36,28,42)); d=ImageDraw.Draw(im)
def line(p,c=INK,w=3): d.line([(x*Z,y*Z) for x,y in p],fill=c,width=int(w*Z),joint='curve')
def poly(p,f,o=INK,w=2.5): d.polygon([(x*Z,y*Z) for x,y in p],fill=f); o and line(list(p)+[p[0]],o,w)
def oval(x,y,a,b,f,o=INK,w=2.5): d.ellipse([(x-a)*Z,(y-b)*Z,(x+a)*Z,(y+b)*Z],fill=f,outline=o,width=int(w*Z) if o else 0)
def disc(x,y,r,f,o=INK,w=2.5): oval(x,y,r,r,f,o,w)
def box(a,b,c,e,f,o=INK,w=2.5): poly([(a,b),(c,b),(c,e),(a,e)],f,o,w)
def glow(x,y,r,c,a=120):
    global im,d; m=Image.new('L',im.size); ImageDraw.Draw(m).ellipse([(x-r)*Z,(y-r)*Z,(x+r)*Z,(y+r)*Z],fill=a); im.paste(c,(0,0),m.filter(ImageFilter.GaussianBlur(r*Z*.4))); d=ImageDraw.Draw(im)
def person(x,y,c=(74,58,84),s=2.1,skin=(226,190,156)): poly([(x-6*s,y),(x+6*s,y),(x+3*s,y-15*s),(x-3*s,y-15*s)],c,INK,2); disc(x,y-18.5*s,4.4*s,skin,INK,2)
def lamp(x,y): glow(x,y,34,LIT,120); line([(x,y-26),(x,y-8)],INK,2); disc(x,y,8,LIT,INK,2)
CX,FH,TOP=PW/2,160,40; WD=(1130,1010,890,770,650); GAP=330; FLOORS=[]
for i,w in enumerate(WD): FLOORS.append((TOP+i*FH,w,(150,136,146)))
B0=TOP+5*FH+GAP
for i,w in enumerate(WD[::-1]): FLOORS.append((B0+i*FH,w,(158,132,120)))
glow(CX,TOP+5*FH+GAP/2,300,(120,64,70),110)
for y,w,c in FLOORS:
    box(CX-w/2,y,CX+w/2,y+FH,c,INK,5); box(CX-w/2,y+FH-16,CX+w/2,y+FH,tuple(int(v*.66) for v in c),INK,2.5)
def fl(i): y,w,_=FLOORS[i]; return CX-w/2,CX+w/2,y+FH-16
# 1 the cells
a,b,y=fl(0)
for i in range(7):
    x=a+60+i*112; box(x-46,y-104,x+46,y,(96,84,96)); box(x-38,y-30,x+38,y-10,(120,84,60)); box(x-38,y-40,x+38,y-28,((150,60,64) if i==3 else (62,110,130) if i==4 else (190,180,164))); disc(x-26,y-46,8,(236,228,212),INK,2); box(x-14,y-90,x+14,y-68,(50,42,56),INK,2)
box(b-280,y-44,b-60,y-34,(120,84,60)); [line([(x,y-34),(x,y)],(92,64,48),6) for x in(b-262,b-78)]; [person(x,y-2) for x in(b-236,b-180,b-124)]; box(b-280,y-44,b-60,y-34,(120,84,60)); [disc(x,y-50,7,(206,150,90),INK,2) for x in(b-250,b-170,b-100)]; lamp(b-170,y-112)
# 2 the pit
a,b,y=fl(1); box(CX-230,y-6,CX+230,y+4,(196,170,124)); 
for s in(-1,1):
    for k in range(3): x=CX+s*(270+k*62); h=22+k*22; box(x-31,y-h,x+31,y,(120,106,112)); person(x,y-h,rnd.choice([(74,58,84),(96,52,60),(60,66,88)]),1.7)
person(CX-120,y-6,(150,60,64)); person(CX+120,y-6,(62,110,130)); glow(CX,y-52,40,(250,150,70),180); [line([(CX-88+k*4,y-46-k*6),(CX-14,y-50)],(250,150,70),5) for k in(0,1)]; [line([(CX+88,y-46),(CX+14,y-50)],(130,200,220),6)]; disc(CX,y-50,13,(255,236,180),None); lamp(CX-190,y-116); lamp(CX+190,y-116)
# 3 Ilsabet's still room
a,b,y=fl(2)
for k in range(3):
    yy=y-44-k*34; box(a+30,yy,a+300,yy+6,(110,78,58),INK,2); [(poly([(x-8,yy),(x+8,yy),(x+4,yy-13),(x+4,yy-20),(x-4,yy-20),(x-4,yy-13)],rnd.choice([(170,40,50),(170,40,50),(70,120,170),(120,90,150)]),INK,2)) for x in range(int(a)+48,int(a)+292,27)]
poly([(CX-34,y-10),(CX+34,y-10),(CX+46,y-52),(CX-46,y-52)],(70,62,74)); oval(CX,y-52,46,9,(170,40,50)); glow(CX,y-8,30,(250,140,60),150); [disc(CX+rnd.uniform(-20,20),y-66-k*13,5+k,(200,90,96),INK,1.5) for k in range(3)]; person(CX+90,y,(140,44,56),2.3)
box(b-250,y-46,b-50,y-32,(196,188,180)); [line([(x,y-32),(x,y)],(92,64,48),6) for x in(b-236,b-64)]; box(b-236,y-56,b-90,y-46,(74,58,84)); disc(b-76,y-54,10,(226,190,156),INK,2); line([(b-150,y-58),(b-150,y-104)],(170,40,50),3); box(b-162,y-126,b-138,y-102,(170,40,50)); lamp(CX-70,y-116)
# 4 Feyn and Vesk
a,b,y=fl(3); box(CX-5,y-144,CX+5,y,(96,84,96))
for i in range(4): x=a+58+i*66; oval(x,y-104,17,22,((236,224,206),(214,170,136),(150,110,90),(186,196,150))[i]); [oval(x+s*6,y-108,3,4,INK,None) for s in(-1,1)]; line([(x-6,y-94),(x+6,y-94+(2 if i%2 else 0))],INK,2)
box(a+226,y-76,a+290,y,(110,78,58)); box(a+234,y-68,a+282,y-8,(170,200,210)); person(a+110,y,(110,80,140),2.2); person(a+170,y,(110,80,140),2.2,(150,110,90)); person(a+258,y-10,(96,120,130),1.7,(176,190,180))
box(CX+40,y-34,CX+210,y,(120,112,116)); box(CX+48,y-44,CX+202,y-34,(214,206,190)); disc(CX+64,y-50,11,(196,206,190),INK,2); glow(CX+92,y-84,34,(120,220,190),150); [disc(CX+80+k*13,y-66-k*13,4+k*2,(150,226,204),INK,1.5) for k in range(3)]; person(CX+262,y,(46,56,60),2.3); [disc(CX+x,y-126,10,(226,218,198),INK,2) for x in range(60,340,34)]; box(CX+44,y-114,CX+340,y-109,(92,64,48),INK,2)
# 5 the hall of rites
a,b,y=fl(4); [box(x-13,y-144,x+13,y,(112,100,110)) for x in(a+60,a+170,b-170,b-60)]; box(CX-70,y-20,CX+70,y,(96,60,66)); person(CX,y-20,(96,40,50),2.5); [person(CX+s*k,y,(74,58,84),1.9) for s in(-1,1) for k in(118,205)]; box(CX-46,y-132,CX+46,y-84,(110,40,52)); disc(CX,y-108,15,None or (206,198,190),INK,2); disc(CX,y-108,9,(110,40,52),INK,2); lamp(a+115,y-112); lamp(b-115,y-112)
# the room between
M=TOP+5*FH+GAP/2
for _ in range(620):
    t=rnd.uniform(0,6.28); r=rnd.uniform(1,1.12); disc(CX+255*r*math.cos(t),M+132*r*math.sin(t),rnd.uniform(1.6,4),rnd.choice([(196,186,188),(150,140,146),(226,140,86)]),None)
poly([(CX-200,M+34),(CX+200,M+34),(CX+130,M+76),(CX,M+96),(CX-130,M+76)],(84,70,80)); poly([(CX-180,M+30),(CX-150,M-48),(CX-80,M-96),(CX+80,M-96),(CX+150,M-48),(CX+180,M+30)],(66,48,62)); glow(CX,M-10,110,(230,130,70),110); box(CX-212,M+28,CX+212,M+40,(150,134,136))
box(CX-30,M-54,CX+30,M+28,(110,40,52)); poly([(CX-30,M-54),(CX,M-84),(CX+30,M-54)],(110,40,52)); person(CX,M+22,(24,20,28),2.7,(206,190,180)); [person(CX+k,M+28,(96,40,50),1.6) for k in(-130,-86,86,130)]
# 6 the lords' rooms (the tip), 7 those who pay, 8 the stolen books, 9 the cages, 10 the quay
a,b,y=fl(5)
for s,c in((-1,(110,40,52)),(1,(62,86,110))): x=CX+s*200; box(x-62,y-40,x+62,y-8,(110,78,58)); box(x-62,y-50,x+62,y-34,c); disc(x-s*-40,y-54,11,(236,228,212),INK,2); box(x-24,y-128,x+24,y-76,LIT); line([(x,y-128),(x,y-76)],INK,2)
person(CX-96,y,(96,40,50),2.1); person(CX+96,y,(62,86,110),2.1)
a,b,y=fl(6); PAY=[a+66+i*(b-a-132)/7 for i in range(8)]
for i,x in enumerate(PAY): box(x-30,y-22,x+30,y,(104,94,100)); poly([(x-15,y-22),(x+15,y-22),(x+8,y-58),(x-8,y-58)],(150,146,142),INK,2); disc(x,y-66,9,(206,190,176),INK,2)
a,b,y=fl(7)
for x in(a+100,a+250,b-250,b-100):
    box(x-62,y-136,x+62,y,(110,78,58)); [(box(x-56,y-130+r*32,x+56,y-104+r*32,(60,44,40),None),[box(x-54+k*9,y-128+r*32+rnd.uniform(0,6),x-46+k*9,y-104+r*32,rnd.choice([(130,48,50),(60,84,100),(150,122,70),(86,72,96),(70,96,76)]),INK,1) for k in range(12)]) for r in range(4)]
box(CX-52,y-46,CX+52,y-36,(120,84,60)); line([(CX,y-36),(CX,y)],(92,64,48),8); poly([(CX-34,y-48),(CX,y-54),(CX+34,y-48),(CX+34,y-60),(CX,y-66),(CX-34,y-60)],(240,232,214),INK,2); lamp(CX,y-112); line([(CX-34,y-44),(CX-60,y-10)],(150,150,156),3)
a,b,y=fl(8)
def cage(x,w,h):
    [line([(x-w+k*2*w/6,y-h),(x-w+k*2*w/6,y)],(150,146,150),4) for k in range(7)]; box(x-w-4,y-h-8,x+w+4,y-h,(110,106,112))
disc(a+130,y-34,32,(120,124,96)); disc(a+118,y-42,5,LIT,INK,1.5); disc(a+142,y-42,5,LIT,INK,1.5); cage(a+130,62,96)
[poly([(CX-150+k*46,y),(CX-128+k*46,y),(CX-120+k*46,y-26),(CX-139+k*46,y-40),(CX-158+k*46,y-26)],(80,130,150),INK,2) for k in range(2)]; cage(CX-116,74,76); oval(b-160,y-46,66,38,(110,84,70)); poly([(b-222,y-58),(b-250,y-96),(b-196,y-80)],(110,84,70)); disc(b-206,y-56,6,(230,90,60),INK,1.5); cage(b-164,96,116); person(CX+70,y,(70,92,64),2.3); line([(CX+92,y-34),(CX+126,y-20)],(120,84,60),5)
a,b,y=fl(9); box(a+3,y-26,b-3,y+13,(40,62,96),INK,2); box(a+3,y-34,a+430,y-22,(110,78,58)); box(b-300,y-34,b-3,y-22,(110,78,58)); [line([(x,y-22),(x,y+12)],(80,56,44),7) for x in(a+60,a+240,a+410,b-280,b-120)]
[box(a+40+k*62,y-34-h,a+94+k*62,y-34,(150,112,72)) for k,h in((0,44),(1,44),(2,30))]; box(a+70,y-116,a+124,y-78,(150,112,72)); person(a+290,y-34,(74,58,84),2); person(a+350,y-34,(150,122,84),1.9); person(a+392,y-34,(110,130,96),1.9); line([(a+300,y-62),(a+350,y-58),(a+392,y-58)],(206,190,150),3)
x=CX+100; oval(x,y-50,82,64,(92,124,156),(206,230,240),4); person(x-22,y-30,(74,58,84),1.8); person(x+22,y-30,(96,52,60),1.8); poly([(x-62,y-34),(x+62,y-34),(x+44,y-6),(x-46,y-6)],(104,70,48)); [disc(b-60-k*46,y-52,18,(150,146,150)) for k in range(4)]; lamp(b-200,y-112); lamp(a+230,y-116)
# the threads, from each who pays, through the lords' rooms, to him
for x in PAY: y=fl(6)[2]; line([(x,y-74),(CX+(x-CX)*.45,fl(5)[2]-60),(CX+(x-CX)*.12,M+90)],(236,170,110),2.5); 
# numbers and words
RK=[('INICIADO',(92,112,84)),('ADEPTO',(74,100,130)),('ARCHIMAGO',(34,26,32)),('SEÑOR',(132,40,52)),('HERALDO',(150,96,48))]
N=[('Las celdas','Siete camas y una mesa larga. La tuya está al lado de la de Corvin.',0,0),('El foso','Duelos. Cuando se asciende hay un solo sitio, y se decide aquí.',1,0),('La botica','Ilsabet. Pociones, y la magia de sangre que las paga.',2,0),
('Las caras y los muertos','Feyn te presta una cara; Vesk le pregunta a quien ya no está.',3,1),('La sala de ritos','Morrow reparte los encargos. Por la ventana del fondo se ve la sala de Noctis.',4,1),('La sala de Noctis','No se entra sin que te llame.',None,2),
('Los cuartos de los Señores','El de Morrow y el tuyo. Los hilos pasan por en medio.',5,3),('Los que pagan','La gente atada. Un hilo por cada uno, y todos suben hasta él.',6,4),('Los libros robados','Atados con cadenas. Aquí están los que la Vela busca.',7,4),('Las jaulas','Ghast. Criaturas traídas vivas, para estudiarlas o soltarlas.',8,4),('El puerto','Lo que entra y lo que sale sin que nadie lo sepa.',9,4)]
o=Image.new('RGB',(W*Z,H*Z),(251,244,226)); e=ImageDraw.Draw(o); e.text((40*Z,20*Z),'El Círculo de Ceniza por dentro: qué hay en cada piso',font=F(50),fill=INK); o.paste(im,(40*Z,100*Z)); e.rectangle([40*Z,100*Z,(40+PW)*Z,(100+PH)*Z],outline=INK,width=5*Z)
def wrap(t,f,w):
    r=['']
    for k in t.split():
        n=(r[-1]+' '+k).strip()
        if e.textlength(n,font=f)<=w*Z: r[-1]=n
        else: r.append(k)
    return r
def num(x,y,t,r=25): e.ellipse([(x-r)*Z,(y-r)*Z,(x+r)*Z,(y+r)*Z],fill=(158,34,34),outline=(255,248,232),width=4*Z); e.text((x*Z,y*Z),str(t),font=F(28),fill='white',anchor='mm')
Y=[]
for i,(t,s,f,rk) in enumerate(N):
    if f is None: yy,x=100+M,40+CX+290
    else: yy=100+FLOORS[f][0]+FH/2-8; x=40+CX+FLOORS[f][1]/2+30
    num(x,yy,i+1); X=PW+150; e.line([((x+28)*Z,yy*Z),((40+PW-4)*Z,yy*Z)],fill=(120,100,112),width=2*Z); num(X-34,yy-24,i+1); e.text(((X+8)*Z,(yy-52)*Z),t,font=F(37),fill=INK)
    [e.text(((X+8)*Z,(yy-2+k*36)*Z),l,font=F(27,''),fill=(92,74,64)) for k,l in enumerate(wrap(s,F(27,''),650))]; Y.append((yy,rk))
for k,(t,c) in enumerate(RK):
    q=[y for y,r in Y if r==k]; a,b=min(q)-66,max(q)+66; x=PW+66; e.rectangle([x*Z,a*Z,(x+20)*Z,b*Z],fill=c)
    T=Image.new('RGBA',(int(e.textlength(t,font=F(24)))+8*Z,36*Z)); 
    X0=W-86; e.rectangle([X0*Z,a*Z,(X0+54)*Z,b*Z],fill=c); g=F(24 if b-a>220 else 17 if t=='ARCHIMAGO' else 24); tw=int(e.textlength(t,font=g)); T=Image.new('RGBA',(tw+4*Z,40*Z),(0,0,0,0)); ImageDraw.Draw(T).text((T.width/2,20*Z),t,font=g,fill='white',anchor='mm'); T=T.rotate(90,expand=True); o.paste(T,(int((X0+27)*Z-T.width/2),int((a+b)/2*Z-T.height/2)),T)
o=o.resize((W,H),Image.LANCZOS); o.save(sys.argv[1],quality=90); print(o.size)
