# The floors of the Circle's two ziggurats seen from above, all at one scale: python tools/planos/circulo_plantas.py <arriba|abajo> out.jpg
import sys,math,random
from PIL import Image,ImageDraw,ImageFont
WHICH,OUT=sys.argv[1:3]; Z=2; Q=17; INK=(34,26,32); PAPER=(251,244,226); rnd=random.Random(4); UP=WHICH=='arriba'
F=lambda n,b='b': ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',int(n*Z))
W,H=2700,1990; im=Image.new('RGB',(W*Z,H*Z),PAPER); d=ImageDraw.Draw(im); O=[0,0]
WALL=(74,64,74); FL=(176,164,166) if UP else (184,162,146); HALL=(150,138,144) if UP else (158,138,126); EMPTY=(122,112,120) if UP else (128,112,106); WOOD=(130,90,62); RED=(150,54,62)
P=lambda x,y:((O[0]+x*Q)*Z,(O[1]+y*Q)*Z)
def box(x,y,w,h,f,o=INK,k=2): d.rectangle([*P(x,y),*P(x+w,y+h)],fill=f,outline=o,width=int(k*Z) if o else 0)
def disc(x,y,r,f,o=INK,k=2): d.ellipse([*P(x-r,y-r),*P(x+r,y+r)],fill=f,outline=o,width=int(k*Z) if o else 0)
def line(p,c=INK,k=3): d.line([P(*q) for q in p],fill=c,width=int(k*Z),joint='curve')
def poly(p,f,o=INK,k=2): d.polygon([P(*q) for q in p],fill=f); o and line(list(p)+[p[0]],o,k)
def text(x,y,t,n=25,c=INK,bg=PAPER):
    f=F(n); L=t.split('\n'); w=max(d.textlength(l,font=f) for l in L)/Z; h=len(L)*n*1.22; X,Y=P(x,y); d.rounded_rectangle([X-(w/2+8)*Z,Y-(h/2+3)*Z,X+(w/2+8)*Z,Y+(h/2+5)*Z],6*Z,fill=bg,outline=INK,width=2*Z)
    for i,l in enumerate(L): d.text((X,Y+(i-(len(L)-1)/2)*n*1.22*Z),l,font=f,fill=c,anchor='mm')
def who(x,y,c=(84,64,92)): disc(x,y,.85,c); disc(x,y,.42,(226,190,156),INK,1.5)
def base(S,ox,oy,name,sub):
    O[:]=[ox+S/2*Q,oy+S/2*Q]; h=S/2; tx=ox+(74 if S==56 else 0); box(-h,-h,S,S,WALL,INK,5); box(-h+.7,-h+.7,S-1.4,S-1.4,HALL)
    d.text((tx*Z,(oy-86)*Z),name,font=F(36),fill=INK); d.text((tx*Z,(oy-42)*Z),sub,font=F(25,''),fill=(92,74,64))
def room(x,y,w,h,name=None,doors=(),f=None,ty=None):
    e=name=='Vacía'; box(x-.35,y-.35,w+.7,h+.7,WALL); box(x,y,w,h,EMPTY if e else f or FL)
    for a,b,v in doors: box(a-(.4 if v else 1.1),b-(1.1 if v else .4),.8 if v else 2.2,2.2 if v else .8,HALL,None)
    if e: [disc(x+rnd.uniform(1,w-1),y+rnd.uniform(1,h-1),rnd.uniform(.15,.4),(98,90,98),None) for _ in range(int(w*h/9))]
    if name: LAB.append((O[:],x+w/2,y+h/2 if e else (ty if ty is not None else y+1.4),name,e))
LAB=[]
def stairs(x,y,t):
    box(x-1.8,y-2,3.6,4,(206,196,190)); [line([(x-1.8,y-2+k*.66),(x+1.8,y-2+k*.66)],(120,108,112),2) for k in range(1,6)]; LAB.append((O[:],x,y,t,'s'))
def lifts(h):
    for sx in(-1,1):
        for sy in(-1,1): x,y=sx*(h-1.2),sy*(h-1.2); box(x-2.4,y-2.4,4.8,4.8,(212,204,196),INK,4); disc(x,y,1.5,(236,170,110)); poly([(x,y-1),(x+.8,y),(x-.8,y)],INK,None) ; poly([(x,y+1),(x+.8,y+.1),(x-.8,y+.1)],INK,None)
def cage(x,y,w,h,c): box(x,y,w,h,(104,98,100)); disc(x+w/2,y+h/2,min(w,h)*.3,c); [line([(x+k,y),(x+k,y+h)],(196,192,196),2) for k in [i*.8 for i in range(1,int(w/.8)+1)]]
def shelf(x,y,w,h):
    box(x,y,w,h,WOOD); n=int(max(w,h)/.45)
    for k in range(n): c=rnd.choice([(130,48,50),(60,84,100),(150,122,70),(86,72,96),(70,96,76)]); a=.1+k*.45; box(x+(a if w>h else .15),y+(.15 if w>h else a),(.38 if w>h else w-.3),(h-.3 if w>h else .38),c,None)
def bed(x,y,c=(150,60,64),v=1): box(x,y,1.8,3.2,WOOD); box(x+.15,y+(1 if v else .15),1.5,2.05,c,INK,1); box(x+.35,y+(.2 if v else 2.35),1.1,.65,(238,230,214),INK,1)
if UP:
    # 1: the way in, the pit, the cages
    base(56,50,200,'1. La entrada y el foso','Quien se cuela sale a una arena rodeada de magos')
    room(-22,-26,15,11,'La guardia',[(-7,-20,1)]); room(7,-26,15,11,'La enfermería',[(7,-20,1)]); room(-26,-12,11,24,'Las jaulas\nde Ghast',[(-15,0,1)],ty=10); room(15,-12,11,24,'Vacía',[(15,0,1)]); room(-22,15,18,11,'Vacía',[(-4,20,1)]); room(4,15,18,11,'Los que esperan\na ser admitidos',[(4,20,1)],ty=23.5)
    disc(0,0,13.4,(120,108,116)); disc(0,0,11.4,(138,124,130)); disc(0,0,9.4,(196,172,128),INK,4); [line([(9.4*math.cos(a),9.4*math.sin(a)),(13.4*math.cos(a),13.4*math.sin(a))],WALL,3) for a in(.785,2.356,3.927,5.498)]
    [who(12.3*math.cos(a),12.3*math.sin(a),rnd.choice([(84,64,92),(110,56,64),(66,72,96)])) for a in[i*.42+.1 for i in range(15)]]; who(-5,1,(150,60,64)); who(5,-1,(62,110,130)); line([(-3.8,.8),(-.4,.1)],(250,150,70),7); line([(3.8,-.8),(.4,-.1)],(130,200,220),7); disc(0,0,.9,(255,236,180),None); LAB.append((O[:],0,5.6,'El foso',0))
    [cage(-25.2,-11.4+k*4.9,4.4,4.4,c) for k,c in enumerate([(120,124,96),(80,130,150),(110,84,70),(150,96,60)])]; who(-17.5,6,(70,92,64)); box(-20,-23,8,2.4,WOOD); [who(x,-19) for x in(-19,-16,-13)]; [bed(9.5+k*3,-20.5,(200,196,188)) for k in range(4)]; box(8,17,9,1.4,WOOD); [who(8.8+k*2.2,19.6,(150,130,110)) for k in range(4)]
    lifts(28); stairs(0,-22.6,'de las catacumbas'); stairs(0,19.5,'al 2')
    # 2: to fight
    base(48,1070,268,'2. Lecciones: hacer daño','Puntería, Desborde y Estragos')
    room(-22.6,-22.6,19.6,28,'Puntería',[(-3,-10,1)]); room(-22.6,7.4,19.6,15.2,'Vacía',[(-3,15,1)]); room(3,-22.6,19.6,21.6,'Desborde',[(3,-12,1)]); room(3,1,19.6,21.6,'Estragos',[(3,12,1)])
    [line([(-21,-14+k*6),(-6,-14+k*6)],(150,138,142),3) for k in range(4)]; [cage(-21.8,-18.6+k*5.4,3.4,3.4,c) for k,c in enumerate([(120,124,96),(150,96,60),(80,130,150),(110,84,70)])]; [who(-6,-14+k*6,c) for k,c in((0,(84,64,92)),(1,(110,56,64)),(2,(84,64,92)))]
    EL=[(222,98,50),(80,140,200),(130,96,66),(206,226,220),(150,156,166),(92,150,74),(170,216,236),(240,206,80),(196,206,204),(224,190,126)]
    [disc(12.8+7.2*math.cos(a),-10.4+7.2*math.sin(a),1.7,EL[i]) for i,a in enumerate([k*.6283 for k in range(10)])]; disc(12.8,-10.4,2.6,(120,108,116)); who(12.8,-10.4,(110,56,64))
    box(6.5,6,12.6,9.6,(136,154,106)); [(box(x,y,2.4,2,c),line([(x,y+1),(x+2.4,y+1)],INK,1.5)) for x,y,c in((8,7.4,(170,80,60)),(12.4,6.9,(170,80,60)),(15.6,9.6,(92,108,138)),(8.6,11.8,(92,108,138)),(12.6,12.4,(170,80,60)))]; disc(13.6,8,1.1,(250,150,60)); [disc(5+k*3.2,20.6,1,((236,224,206),(214,170,136),(150,110,90),(186,196,150),(236,224,206))[k]) for k in range(5)]; who(20.8,11,(110,80,140)); who(12.8,18,(84,64,92))
    stairs(0,19.5,'al 1'); stairs(0,-14,'al 3')
    # 3: to know
    base(40,1950,336,'3. Lecciones: saber','Marcas, Venenos y Secretos')
    room(-18.6,-18.6,15.6,24,'Venenos',[(-3,-6,1)]); room(-18.6,7.4,15.6,11.2,'Vacía',[(-3,13,1)]); room(3,-18.6,15.6,15.6,'Marcas',[(3,-8,1)]); room(3,-1,15.6,19.6,'Secretos',[(3,9,1)])
    shelf(-18.3,-14,1.4,17); [disc(-17.6,-13+k*1.6,.45,rnd.choice([(170,40,50),(70,120,170),(120,90,150)]),INK,1) for k in range(10)]; [(box(-13.6,-12+k*6,7,2.2,WOOD),[disc(-12.6+j*1.6,-10.9+k*6,.5,rnd.choice([(170,40,50),(110,170,90),(120,90,150)]),INK,1) for j in range(4)],who(-10,-8.6+k*6)) for k in range(2)]; disc(-10,1.6,1.8,(170,40,50),INK,4); who(-6.6,1.6,(140,44,56))
    box(8.2,-12.4,5.6,3,(196,188,180)); who(11,-8,(90,86,80)); [disc(5.5+k*3.6,-5,1.1,(110,104,110)) for k in range(4)]; [line([(5.1+k*3.6,-5.5),(5.5+k*3.6,-4.4),(6+k*3.6,-5.3)],(250,150,70),3) for k in range(4)]
    box(7,3,7.6,3,(120,112,116)); box(7.4,3.4,6.8,2.2,(214,206,190),INK,1); disc(8.2,4.5,.8,(196,206,190)); [disc(9.6+k*1.3,2-k*.5,.35+k*.15,(150,226,204),INK,1) for k in range(3)]; who(16,4.5,(46,56,60)); [who(6+k*3,10+(k%2)*2.6,c) for k,c in enumerate([(84,64,92),(110,56,64),(84,64,92),(66,72,96)])]; [disc(5+k*1.7,16.8,.55,(226,218,198),INK,1) for k in range(8)]
    stairs(0,-14,'al 2'); stairs(0,11,'al 4')
    base(32,50,1330,'4. Los libros robados','Encadenados a la estantería')
    room(-14.6,-14.6,11.6,29.2,None,[(-3,0,1)]); [shelf(-13.6,-12+k*4.4,8,1.5) for k in range(6)]; LAB.append((O[:],-9,12.6,'La biblioteca',0)); room(3,-14.6,11.6,13,'La verja',[(3,-7,1)],f=(120,100,112)); [line([(4+k*1.1,-3.6),(4+k*1.1,-1.8)],(210,206,210),3) for k in range(10)]; shelf(5,-10.8,7.6,1.5); shelf(5,-7.6,7.6,1.5); room(3,.6,11.6,14,'La mesa\nde copiar',[(3,6,1)],ty=12)
    [(box(5+k*4.4,3,3.4,2,WOOD),box(5.6+k*4.4,3.4,2,1.2,(240,232,214),INK,1),who(6.6+k*4.4,6.2)) for k in range(2)]; stairs(0,11,'al 3'); stairs(0,-9,'al 5')
    base(24,790,1450,'5. La sala de ritos','La punta, justo encima de Noctis')
    [disc(x,y,.9,(112,100,110)) for x in(-8,8) for y in(-7,-1,5)]; disc(0,2.4,4.4,(196,188,184),INK,4); disc(0,2.4,3.4,(66,40,48)); disc(0,2.4,1.5,(250,170,90)); [disc(0,2.4,3.4+k*.25,None,(214,206,204),1) for k in range(1,4)]; [who(5.9*math.cos(a),2.4+5.9*math.sin(a),c) for a,c in((.3,(84,64,92)),(1.1,(110,56,64)),(2,(84,64,92)),(2.8,(66,72,96)))]; who(0,-4,(130,40,50)); stairs(0,-9,'al 4'); LAB.append((O[:],0,9.9,'El ojo de cristal',0))
    tit='El zigurat de arriba: donde se aprende'
    NOTE=[('Las seis lecciones','son el reflejo malo de las seis del Colegio'),('Puntería · Formas','los blancos se mueven porque están vivos'),('Desborde · Elementos','meter más de lo que aguantas'),('Estragos · Conjuros','la misma maqueta: arruinarla sin que se sepa'),('Marcas · Runas','se graban con hierro, y duelen'),('Venenos · Alquimia','te bebes lo que haces'),('Secretos · Historia','la cuenta el muerto que estuvo allí')]; NX,NY=1330,1300
else:
    B=(13,13)
    def back(big=0): box(B[0]-1.4,B[1]-1.4,2.8,2.8,(24,18,24),RED,4); [line([(B[0]-1.2,B[1]-1.2+k*.6),(B[0]+1.2,B[1]-1.2+k*.6)],(120,50,56),2) for k in range(1,5)]
    base(24,790,1390+60,'6. Los Señores de Ceniza','La punta, justo debajo de Noctis')
    for x,y,c in((-10.6,-10.6,(150,60,64)),(2.6,-10.6,(66,92,120)),(-10.6,3.4,(96,110,80)),(2.6,3.4,(110,84,120))): room(x,y,8,7.2,None,[(x+(8 if x<0 else 0),y+(5.6 if y<0 else 1.6),1)]); bed(x+(.6 if x<0 else 5.6),y+.6,c); box(x+3.2,y+.5,1.8,1.2,WOOD)
    disc(0,0,2.6,(40,28,36),INK,4); [line([(0,0),(2.3*math.cos(k*.785),2.3*math.sin(k*.785))],(246,176,110),3) for k in range(8)]; LAB.append((O[:],-6.5,0,'Los hilos',0)); LAB.append((O[:],6.6,-5.2,'El tuyo',0)); stairs(0,8.4,'al 7')
    base(32,50,1390-60,'7. Los que pagan','Cerrado. Nadie habla de este piso')
    room(-14.6,-14.6,29.2,20.4,None,[(0,5.8,0)],f=(150,130,122)); O2=O[:]
    for k in range(12): a=k*.5236; x,y=9.6*math.cos(a),-4.6+7.4*math.sin(a); line([(x,y),(0,-4.6)],(236,170,110),3); box(x-1.2,y-1.2,2.4,2.4,(104,94,100)); disc(x,y,.85,(176,172,166)); disc(x,y,.42,(206,190,176),INK,1.5)
    disc(0,-4.6,1.8,(250,190,120)); room(-14.6,8,11,6.6,'El carcelero',[(-3.6,11,1)]); room(7,8,7.6,6.6,None,[(7,10,1)]); back(); stairs(0,9.6,'al 6'); stairs(4.4,12.4,'al 8') if 0 else None
    # way down, on the other side of the hall
    box(-2.9,12.2,5.8,2.2,(206,196,190)); [line([(-2.9+k*.8,12.2),(-2.9+k*.8,14.4)],(120,108,112),2) for k in range(1,7)]; LAB.append((O[:],0,13.4,'al 8','s'))
    base(40,1950,336,'8. Los cuartos propios','Adeptos y Heraldos. La mitad, sin nadie')
    for sx in(-18.6,3):
        for k,(y,dr) in enumerate(((-18.6,5.8),(-10.4,0),(-3.8,5.8),(4.4,0))):
            for j in range(2):
                x=sx+j*8.1; e=(k*3+j*2+(sx>0))%5 in(1,3); room(x,y,7.5,5.8,None,[(x+5.6,y+dr,0)],f=EMPTY if e else FL)
                if not e: bed(x+.5,y+(.4 if dr else 2.2),rnd.choice([(150,60,64),(66,92,120),(96,110,80),(110,84,120)])); box(x+3.2,y+(.5 if dr else 4),2.2,1.2,WOOD)
    room(-18.6,11,15.6,7.6,'Vacía',[(-3,16,1)]); room(3,11,15.6,7.6,None,f=(140,122,114)); LAB.append((O[:],7.6,14.8,'Tapiada',0)); back(); stairs(0,14.8,'al 7'); stairs(0,-13,'al 9')
    base(48,1070,268,'9. Donde se vive','Las camas de los iniciados, el comedor y los baños')
    room(-22.6,-22.6,19.6,14,'Dormitorio',[(-3,-16,1)],ty=-10); room(-22.6,-6.6,19.6,14,'Dormitorio, medio vacío',[(-3,0,1)],ty=6); room(-22.6,9.4,19.6,13.2,'Los baños',[(-3,16,1)]); room(3,-22.6,19.6,22,'El comedor',[(3,-12,1)]); room(3,1.4,8,21.2,'La cocina',[(3,8,1),(11,19,1)]); room(16,1.4,6.6,21.2,'La\ndespensa',[(16,19,1)],f=FL); room(11.4,9.4,4.2,6.2,None,f=(140,122,114)); back()
    for k in range(8): bed(-21.6+k*2.35,-21.8,((150,60,64) if k==3 else (62,110,130) if k==4 else (170,160,146))); bed(-21.6+k*2.35,-5.8,(170,160,146) if k in(1,2,6) else (140,132,126))
    [bed(-21.6+k*2.35,-14.2,(170,160,146),0) for k in(0,1,5,6,7)]; [box(5+k*6.2,-18,3,14,WOOD) for k in range(3)]; [[who(4.3+k*6.2+s*4.4,-16.6+j*3,rnd.choice([(84,64,92),(110,56,64),(66,72,96)])) for j in range(4) if rnd.random()<.5] for k in range(3) for s in(0,1)]
    [disc(-19.4+k*4.5,17.6,2.0,(92,136,160)) for k in range(4)]; disc(5.4,6,1.3,(250,150,60)); disc(8.6,6,1.3,(110,104,110)); box(4,12,6,2,WOOD); [disc(18+k*2.6,14+j*2.6,1,WOOD) for k in range(2) for j in range(3)]; stairs(0,-17,'al 8'); stairs(0,18,'al 10')
    # 10: on the lake
    box0=(50-60,200-60); O[:]=[50+28*Q,200+28*Q]; box(-29.4,-28,58.8,60,(38,56,88),None); base(56,50,200,'10. El puerto','La base, rodeada de lago. Es la otra puerta')
    room(-26,-22,18,15,'El almacén',[(-8,-14,1)]); room(8,-22,18,15,'El taller\nde barcas',[(8,-14,1)],ty=-9.6); room(-26,-4,14,17,'Vacía',[(-12,4,1)]); room(9,4,17,12,'Los que llegan',[(9,10,1)],ty=6,f=(150,130,122)); back()
    [box(-25+k*3.4,-20.5+j*3.6+2,2.8,2.8,(160,122,80)) for k in range(4) for j in range(3) if rnd.random()<.8]; [who(17.6+k*2,14.4,(150,130,110)) for k in range(4)]; line([(17.6,14.4),(23.6,14.4)],(210,196,160),2)
    def boat(x,y,b=1): b and disc(x,y,2.8,(92,124,156),(206,230,240),3); poly([(x-2,y-.9),(x+1.2,y-.9),(x+2.3,y),(x+1.2,y+.9),(x-2,y+.9)],(120,82,56)); 
    boat(17,-16.6,0); poly([(11,-20),(14,-20),(14,-19),(11,-19)],WOOD); box(-7,17,14,11.2,(38,56,88)); [box(x,17,1.2,8,WOOD) for x in(-7.6,6.4)]; boat(-3,20.6); boat(3,24.4); [disc(9.4+k*1.9,19,.8,(150,146,150)) for k in range(5)]; LAB.append((O[:],13.4,21.6,'Las piedras\nde lastre',0)); LAB.append((O[:],0,29.6,'al túnel y al mar',0)); lifts(28); stairs(0,-17,'al 9'); who(-3,6); who(3,8,(110,56,64)); who(-4,-3,(66,72,96))
    tit='El zigurat de abajo: donde se vive'
    NOTE=[('La escalera de atrás','el cuadro negro y rojo que se repite del 7 al 10'),('Para qué es','sube a los que llegan sin que los vea nadie'),('Cómo se nota','de noche oyes pasos dentro de la pared'),('Los ascensores','en las esquinas: del puerto a la entrada'),('Los cuartos oscuros','sin nadie: caben muchos más de los que hay')]; NX,NY=1330,1330
for o,x,y,t,k in LAB:
    O[:]=o; text(x,y,t,20 if k=='s' else 21 if k is True else 25,(70,58,62) if k is True else INK,(228,220,206) if k is True else PAPER)
O[:]=[0,0]; d.text((50*Z,18*Z),tit,font=F(52),fill=INK)
for i,(t,s) in enumerate(NOTE): y=NY+i*88; d.ellipse([(NX)*Z,(y+12)*Z,(NX+20)*Z,(y+32)*Z],fill=(158,34,34)); d.text(((NX+38)*Z,(y-6)*Z),t,font=F(33),fill=INK); d.text(((NX+38)*Z,(y+36)*Z),s,font=F(28,''),fill=(92,74,64))
im=im.resize((W,H),Image.LANCZOS); im.save(OUT,quality=88); print(im.size)
