# The capital's quarter of the peoples, from 209 to 270 degrees: python tools/planos/zonas/pueblos.py out.jpg (from the root). Its streets, terraces
# and canals are those of tools/carto/city.py; angles go clockwise from the east, as in capital.py. The round's middle is at (136,152).
import sys,os,math,random,subprocess,tempfile
from PIL import Image,ImageDraw,ImageFont
q=14; X0,Y0,W,H=4,2,154,136; CX,CY=136,152; L=3; INK=(58,38,32)
F=lambda n,b='b': ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',n); rnd=random.Random(12)
PAVE,STONE,WALL,GRASS=(186,176,156),(206,198,178),(98,88,76),(132,158,88); WAT,DEEP=(92,142,176),(58,96,124)
at=lambda r,a:(CX+r*math.cos(math.radians(a)),CY+r*math.sin(math.radians(a)))
P=lambda x,y:((x-X0)*q,(y-Y0)*q)
t=os.path.join(tempfile.gettempdir(),'pueblos.png'); subprocess.run([sys.executable,'tools/planos/zonas/capital.py',t,'whole'],check=True,env={**os.environ,'BARE':'1'})
im=Image.open(t).convert('RGB').crop((X0*8,Y0*8,(X0+W)*8,(Y0+H)*8)).resize((W*q,H*q),Image.LANCZOS); d=ImageDraw.Draw(im); os.remove(t)
def pie(r0,r1,a0,a1,c,o=None,w=L):
    n=max(6,int(a1-a0)*2); A=[a0+(a1-a0)*i/n for i in range(n+1)]; d.polygon([P(*at(r1,a)) for a in A]+[P(*at(r0,a)) for a in A[::-1]],fill=c,outline=o,width=w)
def poly(p,c,o=INK,w=L): d.polygon([P(*v) for v in p],fill=c,outline=o,width=w)
def disc(x,y,r,c,o=INK,w=L): d.ellipse([*P(x-r,y-r),*P(x+r,y+r)],fill=c,outline=o,width=w)
def line(p,c,w): d.line([P(*v) for v in p],fill=c,width=int(w*q),joint='curve')
def frame(r,a,u,v):          # u along the street, v outward
    x,y=at(r+v,a); b=math.radians(a+90); return x+u*math.cos(b),y+u*math.sin(b)
def shade(c,k): return tuple(max(0,min(255,int(v*k))) for v in c)
def house(r,a,w,h,c,chim=True,o=INK):
    Q=lambda u,v:frame(r,a,u,v); poly([Q(-w/2,0),Q(w/2,0),Q(w/2,h/2),Q(-w/2,h/2)],shade(c,.86),o); poly([Q(-w/2,-h/2),Q(w/2,-h/2),Q(w/2,0),Q(-w/2,0)],shade(c,1.1),o)
    if chim: x,y=Q(w*.28,h*.2); disc(x,y,.5,(90,80,74),o,2)
def tree(x,y,r=1.5,c=None): disc(x,y,r,c or rnd.choice([(86,124,62),(98,138,70),(76,112,58)]),(42,62,38),2)
def lamp(x,y): disc(x,y,.5,(250,214,120),INK,2)
# --- the ground: three terraces, their walls, the streets round and the ways up
pie(34.5,131.5,209,270,PAVE); pie(60,98,209,270,shade(PAVE,1.05)); pie(34.5,60,209,270,shade(PAVE,1.1))
YARD=[(119.6,128),(98.8,105.2),(90.2,97.4),(61,67),(71,86),(37.4,43.6),(45,51),(55,59.4)]
pie(108,114.4,211.8,228,shade(GRASS,1.08))
for r0,r1 in YARD: pie(r0,r1,211.8 if r0>60 else 213,267.6 if r0>60 else 265,shade(GRASS,1.08))
RAYS=[(225,88,131,3.2),(232,88,131,4.6),(230,36,88,3.2),(250.5,88,131,3),(261,88,131,2.6),(219,60,98,2.6),(256,36,88,3)]
for a,r0,r1,w in RAYS: line([at(r0,a),at(r1,a)],shade(PAVE,1.04),w)
line([at(r,240) for r in(36,131)],shade(PAVE,1.04),11.6)
for r in(117,88,69,53): pie(r-1.8,r+1.8,209,270,shade(PAVE,1.04))
pie(76.6,85.4,240,268,shade(PAVE,1.04))
for a in(209,270): line([at(36,a),at(131,a)],(206,194,166),6.4)
for r in(98,60):
    pie(r-.5,r+.5,209,270,WALL); pie(r+.5,r+1.3,209,270,shade(PAVE,.72))
    for a,w in((225,3) if r==98 else (230,3),(232,4.4) if r==98 else (219,2.6),(250.5,2.8) if r==98 else (256,2.8),(261,2.6) if r==98 else (244.6,2),(212,3),(267,3)):
        k=math.degrees(w/2/r); pie(r-.5,r+3.2,a-k,a+k,(226,220,204),INK,2); [pie(r+j*.8-.1,r+j*.8+.12,a-k,a+k,(150,140,124)) for j in(0,1,2,3)]
# --- the water: down the hill, the round basin, along the wall and along the middle terrace
for c,e in((DEEP,1.2),(WAT,0)):
    line([at(36,240),at(111.5,240)],c,5.2+e); pie(108.9-e/2,114.1+e/2,240,270.5,c); pie(77.6-e/2,81.4+e/2,240,270.5,c)
B=at(111.5,240); disc(*B,10.4,shade(PAVE,1.08),WALL); 
for c,e in((DEEP,.6),(WAT,0)): line([at(100,240),at(108,240)],c,5.2+e); pie(108.9-e/2,114.1+e/2,242,252,c); disc(*B,6.8+e,c,None)
for r in(98,60):
    x,y=at(r,240); [line([frame(r,240,-2.4,v),frame(r,240,2.4,v)],(236,244,248),.35) for v in(-.6,.2,1)]
def bridge(r,a,l,w,turn=False):          # across the way down, or across a ring canal
    p=[(-l/2,-w/2),(l/2,-w/2),(l/2,w/2),(-l/2,w/2)]; poly([frame(r,a,*((v,u) if turn else (u,v))) for u,v in p],(214,204,182),INK,3)
for r in(103.6,88,69,53): bridge(r,240,7.6,3)
for a in(250.5,261): bridge(111.5,a,7.4,3,True); a<255 and bridge(79.5,a,6.2,2.6,True)
bridge(79.5,264.5,6.2,2.6,True); bridge(111.5,270,7.6,6.4,True); bridge(79.5,270,6.4,6.4,True)
for i in range(9):          # the washing stones round the basin, and what hangs to dry
    a=math.radians(85+i*32); x,y=B[0]+7.9*math.cos(a),B[1]+7.9*math.sin(a); i in(5,8) or disc(x,y,.75,(232,228,218),INK,2)
def washing(p0,p1,n=6):
    line([p0,p1],(120,100,80),.14)
    for i in range(n): u=(i+.7)/(n+.4); x,y=p0[0]+(p1[0]-p0[0])*u,p0[1]+(p1[1]-p0[1])*u; d.rectangle([*P(x-.5,y),*P(x+.5,y+1.5)],fill=rnd.choice([(74,96,160),(196,72,60),(236,232,220),(222,180,80),(110,140,90),(130,90,140)]),outline=INK,width=1)
# --- the plain houses of the quarter, green roofs and brown ones
GREEN=[(92,136,114),(84,126,106),(104,148,122),(130,104,76),(150,108,84),(112,120,116)]
KEEP=[(98,116,211,223.4),(98,131,227.6,235.8),(100,131,235,246.2),(70,87,220.6,238.4),(90,98,211,218.2),(91,106,243.2,248.8),(60,79,244.8,255.4),(83,98,262,268),(60,77,211,217.8),(37,52,221,230),(37,52,242.6,252.4),(90,98,234,239),(60,68,221,224.6),(99,106,264,266.6)]
def row(r,h,a0,a1):
    """Houses shoulder to shoulder in whatever the streets and the places leave free."""
    R0,R1=r-h/2,r+h/2; e=lambda b,v:math.degrees((v/2+.35)/r); no=[(b-e(b,v),b+e(b,v)) for b,s0,s1,v in RAYS+[(240,36,131,11.4)] if s0<R1 and s1>R0]+[(z[2],z[3]) for z in KEEP if z[0]<R1 and z[1]>R0]+[(a1,400)]; a=a0
    for lo,hi in sorted(no):
        room=math.radians(lo-a)*R0; n=round(room/6.2) or (1 if room>3.6 else 0)
        if n:
            cut=[rnd.uniform(.8,1.2) for _ in range(n)]; T=sum(cut); b=a
            for c in cut:
                w=room*c/T; m=b+(lo-a)*c/T/2; b+=(lo-a)*c/T
                if rnd.random()<.12 and n>2: x,y=at(r,m); tree(x,y,1.3); tree(*at(r+1.4,m+.9),1); continue
                house(r,m,w*r/R0-.35,h-rnd.uniform(0,.9),rnd.choice(GREEN))
        a=max(a,hi)
for r,h,a0,a1 in((122.7,6,211.4,268),(111,6,211.4,228),(102.4,5,211.4,267.8),(93.2,5.2,211.6,267.6),(83.9,3,242.6,262),(73.8,5,212,267.2),(64.2,5,212.4,266.6),(57.2,4.2,213,266),(48,5.2,213.6,265.4),(40.6,5,214.6,264)): row(r,h,a0,a1)
for i in range(70):
    r,a=rnd.choice([(127.2,rnd.uniform(212,267)),(95.9+rnd.uniform(0,1),rnd.uniform(212,262)),(61.6,rnd.uniform(214,266)),(77.6,rnd.uniform(212,219))]); all(not(z[0]<r<z[1] and z[2]<a<z[3]) for z in KEEP) and all(abs(a-b)>2.4 for b,*_ in RAYS+[(240,)]) and tree(*at(r,a),rnd.uniform(.7,1.1))
# --- the wall, its towers and the gate
pie(128,134.6,208.6,280,(150,142,128),INK); pie(130.4,132.4,208.6,280,(176,168,152))
for a in(212,219,226,238,245,252,259,266,273): x,y=at(131.4,a); disc(x,y,2.4,(168,160,144)); disc(x,y,1.4,(190,182,166),INK,2)
pie(127.4,135.4,230.4,233.6,(216,204,172),INK)
for a in(229.4,234.6): x,y=at(131.4,a); disc(x,y,3.2,(168,160,144)); disc(x,y,2,(96,124,150),INK,2)
line([at(136.5,232),at(150.5,232)],(70,50,36),4.8); line([at(136,232),at(151,232)],(158,120,78),3.8)
# --- the places
SQ=at(121,232); pie(107,127.6,227.8,235.2,(214,204,180),WALL,2)          # the square inside the gate
x,y=at(114,231.8); disc(x,y,2,STONE); disc(x,y,1.3,WAT,DEEP,2)
[lamp(*at(r,a)) for r,a in((125,228.8),(125,235),(109,228.8),(118,235))]
def inn(r,a,w,h,t=4.4):          # four wings round a yard with galleries
    c=(172,92,66); Q=lambda u,v:frame(r,a,u,v)
    poly([Q(-w/2,-h/2),Q(w/2,-h/2),Q(w/2,h/2),Q(-w/2,h/2)],c,INK,5); i=lambda k:[Q(-w/2+k,-h/2+k),Q(w/2-k,-h/2+k),Q(w/2-k,h/2-k),Q(-w/2+k,h/2-k)]
    poly(i(t/2),shade(c,.88),INK,2); [line([Q(sx*w/2,sy*h/2),Q(sx*(w/2-t),sy*(h/2-t))],INK,.2) for sx in(-1,1) for sy in(-1,1)]; poly(i(t),(150,104,66),INK,3); poly(i(t+.9),(222,210,182),INK,2)
    for u,v in((-2,-.4),(1.8,.6),(-.2,.9)): disc(*Q(u,v),.7,(130,88,56),INK,2)
    for u in(-w*.3,w*.3): disc(*Q(u,h/2-1.2),.6,(90,80,74),INK,2)
    poly([Q(w/2-t-.4,-1.2),Q(w/2+.3,-1.2),Q(w/2+.3,1.2),Q(w/2-t-.4,1.2)],(222,210,182),INK,2)
inn(106.8,217,22,14.2)
# dwarves and giants of the hill: dug into the terrace's wall, grass on top
for i,(a,w) in enumerate(((244.4,3.8),(247.1,5))):
    if w<3: continue
    Q=lambda u,v:frame(98.6,a,u,v); pie(92.6,99.6,a-math.degrees(w/2/98),a+math.degrees(w/2/98),(120,150,78),INK); pie(98.4,101.4,a-math.degrees(w/2/98),a+math.degrees(w/2/98),(150,138,118),INK); poly([Q(-.7-i*.5,1.2),Q(.7+i*.5,1.2),Q(.7+i*.5,2.9),Q(-.7-i*.5,2.9)],(110,70,44),INK,2); disc(*Q(w*.25,-2.4),.6,(90,80,74),INK,2)
# fire: round houses of glazed clay
for a,r,k,c in((212.6,94,2.9,(206,92,58)),(215,94.2,2.3,(62,140,150)),(217,93.8,2.6,(222,164,70))): x,y=at(r,a); disc(x,y,k,c); disc(x-k*.25,y-k*.25,k*.45,shade(c,1.22),None); disc(x,y,.5,(60,46,42),INK,2)
# water: on piles over the canal, their door to it
for a,w in((254,4.8),(256.7,5),):
    pie(107.9,115.1,a-math.degrees(w/2/112)-.1,a+math.degrees(w/2/112)+.1,(150,112,72),INK,2); house(111.5,a,w,5.8,(86,120,160))
# plants: the house that is still growing
x,y=at(69.8,250); disc(x,y,8.6,(150,176,98),(92,112,62),2)
for i in range(9): u=math.radians(i*40+8); line([(x,y),(x+7.4*math.cos(u),y+7.4*math.sin(u))],(116,84,54),.5)
for i in range(9): u=math.radians(i*40+8); disc(x+5.6*math.cos(u),y+5.6*math.sin(u),2.5,[(96,142,68),(110,156,76),(86,130,64)][i%3],(42,62,38),2)
disc(x,y,3.6,(122,168,84),(42,62,38)); disc(x+.6,y+.4,1.6,(150,108,66),INK,2)
for u,v in((-7.4,3.6),(6.6,-5)): disc(x+u,y+v,1.5,(196,150,90),INK,2)
# sand: white, close together, with awnings and a door on the roof
for a,r in((263.2,95),(265.8,95),(263.3,91),(265.9,91.2),(263.6,86.4),(266,86.4)):
    house(r,a,3.8,3.4,(236,228,206),False); disc(*frame(r,a,.8,.4),.55,(120,84,56),INK,2)
for r,c in((93,(206,92,64)),(88.8,(74,130,140))): pie(r-.8,r+.8,262.4,264.2,c,INK,2); pie(r-.8,r+.8,264.9,266.7,shade(c,1.2),INK,2)
# steel and steam: one on top of another, chained
for a,r,w,h,c in((213.4,72.4,7,6,(118,124,134)),(216.4,72.6,6,5.4,(150,154,162)),(214.6,65.2,8,5.4,(134,120,112))): house(r,a,w,h,c,False); disc(*frame(r,a,w*.25,0),1,(84,80,80)); disc(*frame(r,a,w*.25+.6,.9),1.1,(240,240,240),(190,190,190),1)
line([at(70,213),at(67,216)],(60,60,66),.5)
# lightning: the pawnshop, tall and thin
house(64.4,222.8,3.6,5,(196,154,64),False); disc(*at(64.4,222.8),.9,(250,226,110),INK,2)
# ice: a house to a giant's measure, and the ice cellar
house(46,246.6,9.6,8,(206,222,230)); disc(*frame(46,246.6,-3,2),.7,(90,80,74),INK,2); poly([frame(46,246.6,u,v) for u,v in((-1.6,4),(1.6,4),(1.6,4.8),(-1.6,4.8))],(110,70,44),INK,2)
# wind: the tower of letters, with no door at its foot
x,y=at(45,225.6); disc(x,y,5.4,(204,214,212)); disc(x,y,3.9,(232,238,234)); disc(x,y,1.5,(120,150,160))
for i in range(4): u=math.radians(i*90+30); line([(x+3.6*math.cos(u),y+3.6*math.sin(u)),(x+7.6*math.cos(u),y+7.6*math.sin(u))],(140,104,70),.7)
# the square of the ten hearths
pie(71.6,86,221,238,(222,208,176),WALL,2); x,y=at(78.8,229.6); disc(x,y,2.6,(120,110,100)); disc(x,y,1.5,(250,170,60),INK,2)
AW=[(206,82,54),(74,140,200),(140,104,66),(214,232,228),(150,156,168),(92,160,70),(170,214,236),(236,206,74),(222,218,222),(222,190,118)]
for i,c in enumerate(AW):
    a,r=222.9+(i%5)*3.3,(83.4 if i<5 else 74.2); Q=lambda u,v:frame(r,a,u,v); poly([Q(-1.7,-1.2),Q(1.7,-1.2),Q(1.7,1.2),Q(-1.7,1.2)],c,INK,2); poly([Q(-.6,-1.2),Q(.6,-1.2),Q(.6,1.2),Q(-.6,1.2)],shade(c,.8),INK,1); disc(*Q(0,-2.4 if i<5 else 2.4),.5,(130,88,56),INK,1)
# Ludo's parents' bakery, with its cold oven; the students' rooms are the rows by the wall
house(93.6,236.6,6.6,5.2,(214,126,74)); disc(*frame(93.6,236.6,0,-3.4),.9,(70,62,60),INK,2)
washing(at(107,243.8),at(107.4,249.4),8); washing(at(119,252.4),at(119.2,259),9); washing(at(76.6,257.6),at(76.8,263),7)
x,y=at(102.4,265.3); disc(x,y,1.1,(60,56,58),(170,164,150),3); [line([(x+u,y-.8),(x+u,y+.8)],(170,164,150),.14) for u in(-.4,0,.4)]          # the grating
for a in(215,222,245,255.6,264.4): lamp(*at(114.8 if a<240 else 119,a)); lamp(*at(90,a))
# --- the numbers and the list
N=[('La puerta de los pueblos','el puente que viene del Colegio',131.6,232),('La plaza de la llegada','aquí se para todo el que viene de fuera',122,232),('La Posada de las Diez Puertas','la grande, para quien viene de otras ciudades',106.8,217),
 ('Los cuartos de alquiler','calle entera de alumnos, pegada a la muralla',122.7,247.6),('La dársena de los lavaderos','túnicas de todos los colores tendidas al sol',111.5,240),('El horno frío','la panadería de los padres de Ludo',93.6,236.6),
 ('La plaza de los fogones','diez puestos, la comida de cada tierra; de noche, abierta',78.8,225.4),('El barro cocido','fuego: casas redondas y vidriadas',94,214.8),('Las casas del muro','tierra: enanos y goliats, metidos en la ladera',95.4,246),
 ('Las casas del canal','agua: encima del canal, y las barcazas pasan por debajo',111.5,255.4),('La casa que crece','planta: lleva doce años y le falta una habitación',69.8,250),('Las dos puertas','arena: una en la calle y otra en el tejado',88.6,264.5),
 ('El apilado','acero y vapor: unas encima de otras, con cadenas',68.8,214.6),('La casa de empeños','rayo: no preguntan de dónde sale',64.4,222.8),('La casa grande','hielo: todo a la medida de un goliat; tiene la nevera',46,246.6),
 ('La torre de las cartas','viento: los alados traen el correo; sin puerta abajo',45,225.6),('La reja','baja a la cloaca',106.8,265.3)]
im.save('docs/capital/peoples-plain.jpg',quality=88)          # without numbers: capital.py lays it on the round
def tag(t,x,y,c='mm'):
    x,y=P(x,y); w=d.textlength(t,font=F(30)); d.rectangle([x-w/2-12,y-23,x+w/2+12,y+25],fill=(251,244,226),outline=(120,88,60),width=3); d.text((x,y),t,font=F(30),fill=INK,anchor='mm')
for i,(_,_,r,a) in enumerate(N): x,y=P(*at(r,a)); d.ellipse([x-25,y-25,x+25,y+25],fill=(158,34,34),outline=(255,248,232),width=5); d.text((x,y),str(i+1),font=F(30),fill='white',anchor='mm')
tag('El pueblo de los alumnos',29,23.5); tag('Puerta y mercado',31,122); tag('Barrio viejo',149.5,60); tag('La Corona',124,133)
G=40; o=Image.new('RGB',(W*q+G*3+930,H*q+130),(251,244,226)); e=ImageDraw.Draw(o); e.text((G,18),'La capital: el barrio de los pueblos',font=F(62),fill=INK); o.paste(im,(G,110)); e.rectangle([G-3,107,G+W*q+2,112+H*q],outline=(90,72,58),width=6)
for i,(t,s,_,_) in enumerate(N): x,y=G*2+W*q+30,140+i*110; e.ellipse([x-28,y-28,x+28,y+28],fill=(158,34,34),outline=(255,248,232),width=4); e.text((x,y),str(i+1),font=F(34),fill='white',anchor='mm'); e.text((x+46,y-30),t,font=F(38),fill=INK); e.text((x+46,y+18),s,font=F(31,''),fill=(92,74,64))
o.save(sys.argv[1],quality=88); print(o.size)
