# The ring that turns, shared out: python tools/planos/colegio_aro_vida.py out.jpg
import sys,math,random
from PIL import Image,ImageDraw,ImageFont
Z=2; W,H=1640,1130; random.seed(4); INK=(48,36,34); PAPER=(251,244,226); F=lambda z,b='b': ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',z*Z)
im=Image.new('RGB',(W*Z,H*Z),PAPER); d=ImageDraw.Draw(im); cx,cy=500,632
STONE=(206,196,176); HALL=(232,222,196); WOOD=(164,118,78); BLUE=(66,84,142); RED=(150,34,34)
P=lambda r,a:((cx+r*math.sin(a))*Z,(cy+r*math.cos(a))*Z)
def band(R,r,a,b,c,w=2):
    n=max(2,int(abs(b-a)*40)); p=[P(R,a+(b-a)*i/n) for i in range(n+1)]+[P(r,b-(b-a)*i/n) for i in range(n+1)]; d.polygon(p,fill=c); w and d.line(p+[p[0]],fill=INK,width=w*Z,joint='curve')
d.rectangle([20*Z,70*Z,980*Z,1112*Z],fill=(176,204,222)); g=cy+402; d.rectangle([20*Z,g*Z,980*Z,1112*Z],fill=(126,96,70)); d.rectangle([20*Z,g*Z,980*Z,(g+8)*Z],fill=(142,160,92))
band(474,404,0,2*math.pi,(196,190,180),2); band(474,404,-.42,.42,(72,54,48),1)
C=[(170,204,140),(142,184,226),(188,162,220),(238,182,122)]; lo,hi=math.radians(26),math.radians(160)
for sg in(-1,1):
    for i in range(12): a=lo+(hi-lo)*i/12; b=a+(hi-lo)/12; band(468,428,sg*(a+.008),sg*(b-.008),tuple(int(v*.55+200*.45) for v in C[i//3]),1)
band(474,424,hi,2*math.pi-hi,(236,216,160),1)
band(400,196,0,2*math.pi,STONE,2); band(394,366,0,2*math.pi,HALL,1); d.ellipse([(cx-196)*Z,(cy-196)*Z,(cx+196)*Z,(cy+196)*Z],fill=(176,204,222),outline=INK,width=2*Z)
class Room:              # u: along the ring in pixels at its middle; v: from the hole (0) to the corridor (100)
    def __init__(s,a,b,c): s.a,s.b=math.radians(a),math.radians(b); s.m=(s.a+s.b)/2; s.w=(s.b-s.a)*281; band(362,202,s.a+.008,s.b-.008,c,2); e=.05; band(367,359,s.m-e,s.m+e,(214,60,46),1)
    def q(s,u,v): return P(208+v*1.48,s.m+u/281)
    def rect(s,u,v,w,h,c,o=INK):
        p=[s.q(u-w/2,v-h/2),s.q(u+w/2,v-h/2),s.q(u+w/2,v+h/2),s.q(u-w/2,v+h/2)]; d.polygon(p,fill=c); o and d.line(p+[p[0]],fill=o,width=Z)
    def dot(s,u,v,r,c,o=INK): x,y=s.q(u,v); d.ellipse([x-r*Z,y-r*Z,x+r*Z,y+r*Z],fill=c,outline=o,width=Z)
    def man(s,u,v,c=BLUE): s.dot(u,v,5,c); s.dot(u,v,2.6,(112,76,52),None)
    def bed(s,u,v,c=(120,146,196)): s.rect(u,v,12,17,(240,234,216)); s.rect(u,v-3,12,10,c)
R=[]
def room(a,b,c): R.append(Room(a,b,c)); return R[-1]
r=room(-42,42,(238,206,160)); ROBE=[(96,150,70),BLUE,(120,84,160),(206,120,50)]                    # 1 dining: long tables that follow the ring, an aisle in the middle
for k,v in enumerate((20,50,80)):
    for sg in(-1,1):
        band(208+(v+5)*1.48,208+(v-5)*1.48,sg*.07,sg*.665,WOOD,1); rr=208+v*1.48; n=int((.665-.1)*rr/17)
        for t in range(n):
            a=.1+(.55*t/(n-1))
            for e in(-14,14): x,y=P(rr+e,sg*a); c=random.choice(ROBE); d.ellipse([x-5*Z,y-5*Z,x+5*Z,y+5*Z],fill=c,outline=INK,width=Z); d.ellipse([x-2.6*Z,y-2.6*Z,x+2.6*Z,y+2.6*Z],fill=(112,76,52))
r=room(42,63,(214,150,120)); r.rect(0,16,56,12,(120,110,104)); [r.dot(u,16,4,(240,140,60)) for u in(-16,0,16)]; r.rect(0,52,40,14,WOOD); r.man(0,33,(240,240,236)); r.rect(-28,80,14,16,WOOD)    # 3
r=room(63,88,(226,240,232)); [(r.bed(u,20,(196,220,206)),r.bed(u,76,(196,220,206))) for u in(-36,-12,12,36)]; r.man(0,48,(240,240,236)); r.dot(12,24,3.4,(110,170,90),None)                       # 4
r=room(88,128,(190,206,176)); [r.rect(u,46,30,20,WOOD) for u in(-44,0,44)]; [r.dot(u+random.uniform(-9,9),46+random.uniform(-5,5),3.6,c) for u in(-44,0,44) for c in((214,92,50),(90,170,200),(150,90,190))]; r.dot(44,78,12,(70,60,56),None); r.rect(0,10,120,8,WOOD); r.man(-20,66); r.man(22,28)   # 5
r=room(128,166,(204,196,232)); r.rect(-52,48,9,80,(130,86,60)); [(r.dot(u,48,17,STONE),r.dot(u,48,11,(120,200,240)),r.dot(u,48,7,STONE,None)) for u in(-14,34)]; r.man(-14,14,RED); r.man(34,82); r.rect(66,50,12,40,WOOD); r.man(10,80)     # 5 runes
r=room(166,194,(236,206,150)); r.dot(0,48,25,WOOD); [r.man(35*math.cos(k*.628),48+22*math.sin(k*.628),RED) for k in range(10)]                     # 6
r=room(194,214,(240,196,150)); [(r.bed(u,24,RED),r.rect(u,74,12,12,WOOD)) for u in(-36,-12,12,36)]; [r.rect(u,48,2,88,STONE) for u in(-24,0,24)]   # 9
r=room(214,251,(214,184,146)); [r.rect(u,v,9,34,(130,86,60)) for u in range(-80,81,20) for v in(24,72)]; [r.man(u,48) for u in(-60,10,70)]         # 10
r=room(251,263,(180,226,170)); r.bed(-12,22,(70,150,90)); r.rect(12,22,16,12,WOOD); r.man(4,56,(70,120,84)); r.rect(12,84,18,8,WOOD)                # 11
r=room(263,297,(170,196,230)); [(r.bed(u,20),r.bed(u,78)) for u in range(-72,73,24)]; r.bed(72,78,(240,234,216)); r.man(-40,48); r.man(30,50)   # 12
r=room(297,318,(206,176,196)); r.dot(-14,50,17,(150,70,70)); r.dot(30,18,9,(240,140,60)); [r.man(-14+24*math.cos(k*1.3),50+17*math.sin(k*1.3)) for k in range(5)]; r.rect(34,80,18,14,WOOD)   # 13
T=lambda x,y,t,z=20,b='b',c=INK,an='lm': d.text((x*Z,y*Z),t,font=F(z,b),fill=c,anchor=an)
def num(x,y,n): d.ellipse([(x-15)*Z,(y-15)*Z,(x+15)*Z,(y+15)*Z],fill=(178,38,34),outline=PAPER,width=2*Z); T(x,y-1,str(n),18,c=PAPER,an='mm')
for i,r in enumerate(R): x,y=P(180,r.m); num(x/Z,y/Z,i+1)
hx,hy=cx,cy-474; d.rectangle([(hx-34)*Z,(hy-32)*Z,(hx+34)*Z,(hy+2)*Z],fill=(236,214,160),outline=INK,width=2*Z); d.polygon([((hx-44)*Z,(hy-32)*Z),((hx+44)*Z,(hy-32)*Z),(hx*Z,(hy-66)*Z)],fill=(150,60,46),outline=INK); d.rectangle([(hx-7)*Z,(hy-22)*Z,(hx+7)*Z,(hy+2)*Z],fill=(96,62,44),outline=INK,width=Z); [d.rectangle([(hx+u-6)*Z,(hy-24)*Z,(hx+u+6)*Z,(hy-12)*Z],fill=(250,224,140),outline=INK,width=Z) for u in(-21,21)]
num(hx+68,hy-24,12); T(24,36,'El aro que gira: donde se vive',34); T(cx,cy-14,'el hueco',28,an='mm'); T(cx,cy+20,'todas las habitaciones dan aquí',18,'',an='mm')
L=[('Comedor','ancho y en el centro; todos los rangos juntos'),('Cocina','pegada al comedor'),('Enfermería','pegada al laboratorio, por algo'),('Laboratorio','pociones y pruebas; el techo, negro'),('Taller de runas','donde se graban las de tus hechizos'),('Sala de reuniones','la de los maestros, para lo de cada día'),('Maestros','una habitación para cada uno'),('Biblioteca','con una parte cerrada'),('Tu habitación','cambia según subes de rango'),('Dormitorios','una cama hecha, y nadie dice de quién'),('Sala común','al otro lado del comedor: fuego y sofás'),('Casa del Gran Maestro','fuera, en lo más alto del aro que no se mueve')]
for i,(n,t) in enumerate(L): y=104+i*53; num(1024,y,i+1); T(1050,y-10,n,21); T(1050,y+14,t,16,'',(92,74,64))
T(1008,800,'Cómo está el aro, visto desde el cielo',23)
for i,(n,t,a) in enumerate((('Mediodía','alineados: se abren\ntodas las puertas',0),('Resto del día','solo se pasa por\nabajo, al comedor',58),('De noche','se tumba, y se pasa\npor los dos lados',None))):
    x,y=1100+i*200,900; d.ellipse([(x-62)*Z,(y-62)*Z,(x+62)*Z,(y+62)*Z],fill=(196,186,164),outline=INK,width=2*Z)
    def bar(R_,e,t_,c): co,si=math.cos(t_),math.sin(t_); d.polygon([((x+u*co-v*si)*Z,(y+u*si+v*co)*Z) for u,v in((-R_,-e),(R_,-e),(R_,e),(-R_,e))],fill=c,outline=INK)
    
    if a is None: d.ellipse([(x-46)*Z,(y-46)*Z,(x+46)*Z,(y+46)*Z],fill=(120,146,196),outline=INK,width=Z); d.ellipse([(x-26)*Z,(y-26)*Z,(x+26)*Z,(y+26)*Z],fill=(196,186,164),outline=INK,width=Z); bar(58,9,0,(232,222,200))
    else: bar(58,9,0,(232,222,200)); t_=math.radians(a); bar(44,6,t_,(120,146,196)); d.ellipse([(x+38*math.cos(t_)-6)*Z,(y+38*math.sin(t_)-6)*Z,(x+38*math.cos(t_)+6)*Z,(y+38*math.sin(t_)+6)*Z],fill=(236,180,60),outline=INK,width=Z)
    T(x,y+82,n,19,an='mm'); d.multiline_text((x*Z,(y+118)*Z),t,font=F(15,''),fill=(92,74,64),anchor='mm',align='center')
im.resize((W,H),Image.LANCZOS).save(sys.argv[1],quality=91)
