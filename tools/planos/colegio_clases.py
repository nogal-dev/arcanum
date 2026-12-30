# The College's six subjects, each with its test seen from the front: python tools/planos/colegio_clases.py out.jpg
import sys,math,random
from PIL import Image,ImageDraw,ImageFont,ImageFilter
Z=2; PW,PH=520,340; random.seed(5); INK=(48,36,34); PAPER=(251,244,226); WOOD=(150,104,70); DK=(104,70,50); SK=(236,200,164)
F=lambda z,b='b': ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',int(z*Z))
class D:
    def __init__(s,w,h,c): s.im=Image.new('RGB',(w*Z,h*Z),c); s.d=ImageDraw.Draw(s.im)
    def p(s,pts,f,o=INK,w=2): q=[(x*Z,y*Z) for x,y in pts]; s.d.polygon(q,fill=f); o and s.d.line(q+[q[0]],fill=o,width=int(w*Z),joint='curve')
    def r(s,x,y,X,Y,f,o=INK,w=2,k=0): s.d.rounded_rectangle([x*Z,y*Z,X*Z,Y*Z],k*Z,fill=f,outline=o,width=int(w*Z))
    def e(s,x,y,a,b,f,o=INK,w=2): s.d.ellipse([(x-a)*Z,(y-b)*Z,(x+a)*Z,(y+b)*Z],fill=f,outline=o,width=int(w*Z))
    def l(s,pts,f=INK,w=2): s.d.line([(x*Z,y*Z) for x,y in pts],fill=f,width=int(w*Z),joint='curve')
    def t(s,x,y,t,z=17,b='b',c=INK,an='mm'): s.d.text((x*Z,y*Z),t,font=F(z,b),fill=c,anchor=an)
    def glow(s,x,y,a,b,c,al=200,bl=10):
        m=Image.new('L',s.im.size); ImageDraw.Draw(m).ellipse([(x-a)*Z,(y-b)*Z,(x+a)*Z,(y+b)*Z],fill=al); s.im.paste(c,(0,0),m.filter(ImageFilter.GaussianBlur(bl*Z))); s.d=ImageDraw.Draw(s.im)
def wall(c=(196,186,170)):
    s=D(PW,PH,c)
    for y in range(0,PH,34):
        s.l([(0,y),(PW,y)],tuple(v-14 for v in c),1)
        for x in range((y//34%2)*32,PW,64): s.l([(x,y),(x,y+34)],tuple(v-14 for v in c),1)
    return s
def table(s,y): s.r(-4,y,PW+4,PH+4,WOOD); s.r(-4,y,PW+4,y+12,(176,126,86)); [s.l([(0,y+30+i*26),(PW,y+34+i*26)],DK,1) for i in range(5)]
def head(s,x,y,k,robe,hair,hat=None):
    s.p([(x-44*k,y+92*k),(x-30*k,y+34*k),(x+30*k,y+34*k),(x+44*k,y+92*k)],robe); s.e(x,y,25*k,29*k,SK); s.d.pieslice([(x-28*k)*Z,(y-33*k)*Z,(x+28*k)*Z,(y+22*k)*Z],180,360,fill=hair,outline=INK,width=2*Z)
    hat and s.p([(x-40*k,y-16*k),(x+40*k,y-16*k),(x+6*k,y-78*k)],hat)
def book(s,y=PH):
    s.p([(150,y+6),(160,y-54),(258,y-44),(258,y+6)],(244,234,208)); s.p([(370,y+6),(360,y-54),(262,y-44),(262,y+6)],(244,234,208)); [s.l([(172,y-40+i*10),(246,y-34+i*10)],(170,150,130),1.4) for i in range(4)]; [s.l([(276,y-34+i*10),(348,y-40+i*10)],(170,150,130),1.4) for i in range(4)]
    for x in(146,374): s.e(x,y-8,17,14,SK)
def forms():
    s=wall((186,196,204)); s.p([(0,250),(PW,250),(PW,PH),(0,PH)],(150,136,118))
    for x,y,r in((96,112,34),(250,84,26),(404,128,38)):
        s.l([(x,0),(x,y-r)],DK,2)
        for q,c in((r,(240,234,216)),(r*.68,(190,60,46)),(r*.36,(240,234,216)),(r*.14,(190,60,46))): s.e(x,y,q,q,c,w=1.5)
    s.l([(210,30),(290,30)],DK,1); [s.l([(250+sg*36,84),(250+sg*58,84)],(110,120,130),3) for sg in(-1,1)]
    head(s,470,196,.8,(120,60,60),(80,60,50),(60,70,120)); s.glow(170,196,26,20,(255,170,60)); s.e(170,196,13,13,(244,120,40)); s.e(173,193,6,6,(255,226,150),None); s.l([(250,290),(214,240),(182,208)],(255,190,90),3); book(s); return s
def elements():
    s=wall(); table(s,214)
    for x,c,g in((104,(236,104,44),(255,190,90)),(220,(70,136,206),(150,210,250))): s.glow(x,168,48,48,c,150); s.e(x,168,32,32,c); s.e(x-8,158,13,13,g,None)
    s.t(162,186,'+',34); s.t(272,186,'=',34); s.p([(320,170),(430,170),(410,220),(340,220)],(90,84,90)); [s.e(x,y,r,r,(236,240,240),(170,180,184),1.5) for x,y,r in((350,146,24),(390,136,30),(420,156,20),(372,106,22),(404,92,16))]; s.t(382,124,'¿?',26)
    for i,(c,t) in enumerate((((196,222,214),'vapor'),((130,96,62),'barro'),((236,200,70),'susto'))): x=130+i*130; s.r(x-54,262,x+54,318,PAPER,k=6); s.e(x-30,290,12,12,c); s.t(x+16,289,t,18)
    return s
def conjure():
    s=wall((206,198,180)); s.p([(40,206),(480,206),(PW+20,290),(-20,290)],(150,170,100)); s.r(-20,290,PW+20,304,DK); s.p([(300,206),(352,206),(420,290),(330,290)],(84,150,200))
    for x,y,k,c in((120,214,1,(150,70,52)),(214,236,1.25,(150,70,52)),(446,226,1.1,(80,96,130))): s.r(x-22*k,y-28*k,x+22*k,y+6*k,(236,222,190)); s.p([(x-28*k,y-28*k),(x+28*k,y-28*k),(x,y-54*k)],c); s.r(x-5*k,y-12*k,x+5*k,y+6*k,DK,w=1)
    s.glow(214,176,26,30,(255,170,60),180); [s.p([(214+u-9,180),(214+u+9,180),(214+u+2,180-h)],c,None) for u,h,c in((-10,34,(236,110,40)),(10,40,(236,110,40)),(0,28,(255,210,90)))]
    head(s,62,96,.9,(70,104,84),(200,200,204)); s.r(118,30,362,72,PAPER,k=10); s.t(240,50,'«Es una maqueta. Casi siempre.»',14)
    for i,c in enumerate(((214,92,50),(74,132,196),(130,96,62),(206,220,220),(146,152,166),(86,150,72),(170,214,228))): a=math.radians(200+i*23.3); s.e(260+150*math.cos(a),336+86*math.sin(a),14,14,c)
    book(s); return s
def runes():
    s=wall((176,170,176)); table(s,276); s.p([(110,20),(410,20),(430,286),(90,286)],(74,78,90),w=3); pts=[(180,236),(180,90),(260,54),(340,90),(260,140),(340,236)]; s.l(pts,(120,126,140),16); s.l(pts,(54,58,68),10); done=[(180,236),(180,90),(260,54),(306,75)]
    m=Image.new('L',s.im.size); ImageDraw.Draw(m).line([(x*Z,y*Z) for x,y in done],fill=255,width=14*Z,joint='curve'); s.im.paste((90,200,255),(0,0),m.filter(ImageFilter.GaussianBlur(7*Z))); s.d=ImageDraw.Draw(s.im); s.l(done,(224,246,255),7)
    s.p([(310,72),(322,60),(392,130),(380,142)],(170,120,80)); s.p([(306,78),(310,72),(322,60),(314,82)],(200,206,214)); s.e(402,150,26,22,SK); s.p([(392,168),(424,150),(500,250),(460,276)],(66,84,142)); [s.l([(306,75),(306+18*math.cos(a),75+18*math.sin(a))],(255,240,170),2) for a in(3.4,4.1,4.8,2.7)]
    s.t(260,314,'de un trazo y sin salirse. Si te sales, chispea',16,c=PAPER); return s
def alchemy():
    s=wall((184,190,176)); s.r(20,84,214,94,DK); s.r(306,84,500,94,DK)
    for x,c in((44,(214,92,50)),(82,(90,170,200)),(120,(150,90,190)),(158,(96,160,80)),(194,(236,200,70)),(330,(70,60,56)),(368,(230,226,216)),(406,(200,110,150)),(444,(120,90,60)),(480,(110,200,180))): s.r(x-12,50,x+12,84,c,k=4); s.r(x-7,42,x+7,51,(222,234,238),w=1.4)
    table(s,250)
    def pot(x,c,t,sm):
        [s.e(x+dx,176-dy,r,r,sm,tuple(v-40 for v in sm),1.4) for dx,dy,r in((-10,14,12),(12,30,15),(-4,52,11))]
        s.p([(x-52,190),(x+52,190),(x+40,250),(x-40,250)],(74,70,78)); s.e(x,190,54,13,(74,70,78)); s.e(x,190,45,9,c); [s.e(x+dx,189,3,3,PAPER,None) for dx in(-22,4,24)]; s.t(x,226,t,15,c=PAPER)
    pot(150,(120,190,110),'la suya',(206,226,190)); pot(372,(196,150,80),'la tuya',(222,214,206)); s.t(261,214,'¿=?',30)
    head(s,480,150,.85,(96,70,120),(206,206,210)); s.p([(462,128),(498,128),(512,116),(448,116)],(120,170,90))
    for i,t in enumerate(('más hongo','menos sal','probarla')): x=110+i*150; s.r(x-68,276,x+68,324,PAPER,k=6); s.t(x,299,t,17)
    return s
def history():
    s=wall((202,190,168)); s.r(60,20,390,190,(52,84,68),(120,84,56),7); g=(226,236,226); s.d.ellipse([90*Z,96*Z,210*Z,140*Z],outline=g,width=3*Z); s.d.ellipse([264*Z,50*Z,354*Z,140*Z],outline=g,width=3*Z); s.t(150,162,'la ciudad',14,c=g); s.t(309,162,'el Aro',14,c=g); s.t(232,104,'¿?',26,c=g)
    table(s,236); s.e(450,214,34,30,SK); s.d.pieslice([414*Z,178*Z,486*Z,240*Z],150,330,fill=(232,232,228),outline=INK,width=2*Z); s.p([(388,238),(400,222),(500,222),(516,238)],(120,60,60)); s.t(466,150,'Z',26); s.t(486,122,'z',20); s.t(500,102,'z',15)
    s.p([(70,250),(330,250),(346,336),(54,336)],PAPER); s.t(200,264,'¿Quién construyó el Aro?',15); [(s.r(82,277+i*19,94,289+i*19,(255,255,255),w=1.4),s.t(102,282+i*19,t,13,'',an='lm')) for i,t in enumerate(('Los primeros magos','Nadie lo sabe','Alguien con mucho tiempo libre'))]; s.l([(83,303),(88,308),(98,293)],(150,34,34),3); return s
S=[('1. Formas',forms,'Lanzar bien: apuntar, medir y soltar a tiempo.','La prueba: dianas que se mueven, cada año peor.'),('2. Elementos',elements,'Qué pasa cuando dos se juntan, y por qué.','La prueba: adivinar qué sale antes de mezclar.'),('3. Conjuros',conjure,'Resolver problemas sin atacar a nadie.','La prueba: una maqueta con un lío dentro.'),
   ('4. Runas',runes,'Grabar un hechizo para que dure o pueda más.','La prueba: trazarla con buen pulso.'),('5. Alquimia',alchemy,'Pociones que te tomas en la hoguera y duran.','La prueba: copiar la del profesor sin saber qué lleva.'),('6. Historia',history,'De dónde sale todo esto, y lo que no cuentan.','La prueba: un test con respuestas malísimas.')]
G=30; W=PW*3+G*4; RH=PH+132; H=90+RH*2+330; o=D(W,H,PAPER); o.t(G,44,'Seis asignaturas, y cada una con su prueba vista de frente',34,an='lm')
for i,(n,f,a,b) in enumerate(S): x=G+(i%3)*(PW+G); y=84+(i//3)*RH; im=f().im; o.im.paste(im,(x*Z,(y+38)*Z)); o.d.rectangle([x*Z,(y+38)*Z,(x+PW)*Z,(y+38+PH)*Z],outline=(90,72,58),width=3*Z); o.t(x,y+18,n,25,c=(150,34,34),an='lm'); o.t(x,y+PH+56,a,17,'',an='lm'); o.t(x,y+PH+80,b,17,an='lm')
y=84+RH*2+20; o.t(G,y+10,'Seis clases por rango: una para cada asignatura',25,c=(150,34,34),an='lm')
C=[(170,204,140),(142,184,226),(188,162,220),(238,182,122)]; N=['Formas','Elementos','Conjuros','Runas','Alquimia','Historia']
for k,(n,t) in enumerate((('Aspirante','lo básico, y mucha broma'),('Discípulo','dos cosas a la vez'),('Erudito','ya sale mal de verdad'),('Maestro','la última la das tú'))):
    yy=y+44+k*60; o.t(G,yy+14,n,21,an='lm'); o.t(G,yy+38,t,15,'',(92,74,64),'lm')
    for i in range(6): x=290+i*205; o.r(x,yy,x+195,yy+50,C[k]); o.t(x+97,yy+24,N[i],18)
o.im.resize((W,H),Image.LANCZOS).save(sys.argv[1],quality=91); print(W,H)
