# The yard of the Inn of the Ten Doors, seen from the front: python tools/planos/posada_puertas.py out.jpg
import sys,math,random
from PIL import Image,ImageDraw,ImageFont,ImageFilter
Z=2; W,H=1900,1330; INK=(48,34,30); F=lambda n,b='b': ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',n*Z); rnd=random.Random(4)
im=Image.new('RGB',(W*Z,H*Z),(251,244,226)); d=ImageDraw.Draw(im); S=lambda *p:[v*Z for v in p]
def box(a,b,c,e,f,o=INK,w=3): d.rectangle(S(a,b,c,e),fill=f,outline=o,width=w*Z)
def poly(p,f,o=INK,w=3): d.polygon([(x*Z,y*Z) for x,y in p],fill=f,outline=o,width=w*Z)
def line(p,f,w): d.line([(x*Z,y*Z) for x,y in p],fill=f,width=w*Z,joint='curve')
def disc(x,y,r,f,o=INK,w=3): d.ellipse(S(x-r,y-r,x+r,y+r),fill=f,outline=o,width=w*Z)
def arch(x,y,w,h,f,o=INK,k=3): d.pieslice(S(x-w/2,y-h,x+w/2,y-h+w),180,360,fill=f,outline=o,width=k*Z); d.rectangle(S(x-w/2,y-h+w/2,x+w/2,y),fill=f); line([(x-w/2,y-h+w/2),(x-w/2,y),(x+w/2,y),(x+w/2,y-h+w/2)],o,k)
d.text(S(40,14),'La Posada de las Diez Puertas: el patio',font=F(42),fill=INK)
X0,X1,Y0,Y1=40,1860,90,1010; box(X0,Y0,X1,Y1,(150,186,214)); WOOD,DARK,LIME=(142,98,62),(104,70,46),(236,222,194)
# the house: two galleries over the yard, and the roof with the tenth door
L,R=150,1750; box(L,300,R,900,LIME); box(X0,900,X1,Y1,(176,166,146)); [line([(x,900),(x-(950-x)*.12,Y1)],(150,140,122),2) for x in range(170,1760,90)]; [line([(X0,y),(X1,y)],(150,140,122),2) for y in(930,965)]
poly([(L-50,310),(R+50,310),(R-60,170),(L+60,170)],(172,86,60)); [line([(L-50+(R-L+100)*i/36,310),(L+60+(R-L-120)*i/36,170)],(146,70,50),2) for i in range(1,36)]
FL=(900,690,500)          # the floors: yard, first, second gallery
def lantern(x,y): line([(x,y-26),(x,y)],INK,3); disc(x,y+9,11,(250,214,120))
def num(n,x,y): disc(x,y,20,(158,34,34),(255,248,232),3); d.text(S(x,y),str(n),font=F(24),fill='white',anchor='mm')
def rail(y,x0,x1):
    box(x0,y,x1,y+16,WOOD); box(x0,y-54,x1,y-44,WOOD); [box(x,y-46,x+7,y,WOOD,INK,2) for x in range(int(x0)+14,int(x1)-8,34)]
# --- yard: the giant's, the tavern, the dwarves', fire's
arch(330,900,190,370,(168,176,180)); arch(330,900,160,350,(112,82,60)); [line([(330+u,900),(330+u,590)],(84,60,44),3) for u in(-40,0,40)]; disc(385,745,13,(196,170,90)); box(250,690,410,704,(84,86,92)); box(250,850,410,864,(84,86,92))
arch(800,900,300,190,(120,84,58)); arch(800,900,268,176,(255,214,130)); [disc(740+i*60,850,15,(120,84,58)) for i in range(3)]; [box(716+i*60,868,764+i*60,900,(142,98,62)) for i in range(3)]; box(700,672,900,716,WOOD); d.text(S(800,692),'TABERNA',font=F(24),fill=(255,236,190),anchor='mm')
disc(1190,866,66,(150,138,118)); disc(1190,866,52,(108,70,44)); disc(1190,866,34,(108,70,44),(196,170,90),3); disc(1222,866,6,(196,170,90)); box(1100,900,1280,934,(150,138,118)); box(1130,908,1250,934,(120,110,96),INK,2)
arch(1500,900,150,176,(206,92,58)); arch(1500,900,118,158,(62,140,150)); [disc(1500+70*math.cos(a),794+70*math.sin(a),8,(222,164,70),INK,2) for a in[math.pi+i*math.pi/6 for i in range(7)]]; disc(1540,836,7,(240,220,160))
# --- first gallery: water, plant, sand
def gallery(y,x0): box(x0,y-190,R,y,(222,204,172),None,0)
box(470,500,R,690,(224,208,178),INK,2)
disc(660,612,70,(176,128,62)); disc(660,612,54,(96,60,34)); disc(660,612,42,(92,170,206)); d.chord(S(620,572,700,652),10,170,fill=(58,120,164)); [disc(660+62*math.cos(i*.785),612+62*math.sin(i*.785),5,(230,196,120),INK,2) for i in range(8)]
poly([(1010,690),(1000,600),(1024,540),(1070,520),(1116,540),(1140,600),(1130,690)],(116,84,54)); poly([(1034,690),(1032,600),(1070,552),(1108,600),(1106,690)],(120,164,84)); [line([(1070,690),(1070+u,560+abs(u)*.8)],(86,124,62),3) for u in(-24,0,24)]
[disc(x,y,16,rnd.choice([(96,142,68),(120,164,84),(80,122,60)]),(42,62,38),2) for x,y in((1000,590),(1012,560),(1036,534),(1070,518),(1104,534),(1130,560),(1142,592),(996,624),(1146,626))]; disc(1100,524,6,(240,190,200),INK,1); disc(1022,548,6,(240,190,200),INK,1)
box(1440,540,1560,690,(244,238,220)); poly([(1450,690),(1450,550),(1550,550),(1550,690),(1524,690),(1512,600),(1500,690)],(206,120,70)); [line([(1450+i*20,550),(1450+i*18,690)],(74,130,140),5) for i in range(1,5)]; line([(1610,690),(1610,470)],WOOD,6); line([(1650,690),(1650,470)],WOOD,6); [line([(1610,y),(1650,y)],WOOD,5) for y in range(490,690,28)]
rail(690,470,R)
# --- second gallery: steam, steel, lightning, ice's neighbour
box(470,318,R,500,(214,196,164),INK,2)
box(600,356,716,500,(168,172,178)); disc(658,404,24,(96,88,84)); disc(658,404,15,(250,214,120)); line([(716,380),(760,380),(760,330)],(150,110,70),10); [disc(764+i*15,336-i*6,9+i*4,(246,246,246),(200,204,204),1) for i in range(3)]; [disc(x,y,4,(110,112,118),None,0) for x in(612,704) for y in(368,488)]
box(960,350,1084,500,(120,126,136)); line([(960,350),(1084,500)],(84,88,96),7); line([(1084,350),(960,500)],(84,88,96),7); disc(1022,425,18,(196,202,212)); [disc(x,y,5,(196,202,212),None,0) for x in(972,1072) for y in(362,488)]
box(1300,352,1380,500,(196,140,70)); line([(1340,352),(1340,316)],(196,120,60),6); poly([(1346,384),(1322,430),(1340,430),(1332,470),(1360,418),(1342,418)],(250,226,110),INK,2)
# people's own: planks and a latch
box(1560,352,1650,500,(150,108,70)); [line([(1560+u,352),(1560+u,500)],(120,84,56),2) for u in(30,60)]; disc(1636,430,6,(196,170,90))
rail(500,470,R)
box(L+300,300,L+322,900,WOOD); [box(x,300,x+16,900,WOOD) for x in(900,1390,1716)]
# --- the roof: the winged ones' door
poly([(1150,200),(1150,118),(1210,92),(1270,118),(1270,200)],(204,214,212)); arch(1210,200,58,76,(120,150,160)); box(1120,200,1300,212,WOOD); line([(1120,212),(1140,236)],WOOD,6); line([(1300,212),(1280,236)],WOOD,6); disc(1228,170,5,(240,220,160),INK,2)
# stairs, laundry, tables, lanterns
[box(476+i*26,872-i*30 if i<7 else 690,502+i*26,900-i*30 if i<7 else 700,WOOD,INK,2) for i in range(7)]
line([(L+330,440),(900,446)],(90,70,54),2)
for x,c in((490,(74,96,160)),(790,(196,72,60)),(850,(236,232,220))): poly([(x,442),(x+44,444),(x+52,498),(x-8,498)],c,INK,2)
[lantern(x,y) for x,y in((240,540),(560,640),(850,560),(1250,560),(560,760),(1040,760),(1360,760),(1640,760),(850,370),(1210,370),(1480,370))]
for x in(560,1000,1660): box(x-52,950,x+52,964,WOOD); box(x-8,964,x+8,996,WOOD); disc(x-24,944,7,(250,214,120),INK,2); disc(x+20,943,8,(214,232,228),INK,2)
for i,(x,y) in enumerate(((238,870),(1290,860),(1602,860),(560,560),(960,650),(1410,660),(572,400),(930,400),(1280,400),(1530,400),(1330,170))): i<10 and num((1,2,3,4,5,6,7,8,9,10)[i],x,y)
im.paste(im,(0,0)); num(11,1330,170); num(12,650,880)
NX=['Hielo: a la medida de un goliat','Tierra: redonda, baja y dos escalones hundida','Fuego: de barro vidriado','Agua: una escotilla de bronce','Planta: está viva, y en primavera florece','Arena: una cortina, y otra salida al tejado','Vapor: con un ojo de buey que sopla','Acero: hay que saber cómo se abre','Rayo: de cobre; si no la conoces, da calambre','La de los humanos, y la más aburrida','Viento: en el tejado. Nadie recuerda quién la pidió','La taberna: cenan juntos alumnos y viajeros']
for i,t in enumerate(NX): x,y=70+i%3*615,1056+i//3*66; num(i+1,x,y); d.text(S(x+32,y),t,font=F(23,''),fill=INK,anchor='lm')
box(X0,Y0,X1,Y1,None,(90,72,58),5); im.resize((W,H),Image.LANCZOS).save(sys.argv[1],quality=90)
