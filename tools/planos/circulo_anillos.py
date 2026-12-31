# What each ring of ash gives in the Circle, the dark twin of the College's card: python tools/planos/circulo_anillos.py out.jpg
import sys,math
from PIL import Image,ImageDraw,ImageFont
Z=2; W,H=1760,1200; INK=(236,226,216); DIM=(178,164,160); EMB=(240,132,62); VIO=(196,150,236); F=lambda z,b='b': ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',int(z*Z))
im=Image.new('RGB',(W*Z,H*Z),(24,18,24)); d=ImageDraw.Draw(im)
def r(x,y,X,Y,f,o=INK,w=2,k=0): d.rounded_rectangle([x*Z,y*Z,X*Z,Y*Z],k*Z,fill=f,outline=o,width=w*Z)
def t(x,y,s,z=18,b='b',c=INK,an='lm'): d.multiline_text((x*Z,y*Z),s,font=F(z,b),fill=c,anchor=an,align='center' if an[0]=='m' else 'left',spacing=4*Z)
def wrap(s,px,z):
    o=['']
    for w in s.split():
        if d.textlength((o[-1]+' '+w).strip(),font=F(z,''))<=px*Z: o[-1]=(o[-1]+' '+w).strip()
        else: o.append(w)
    return '\n'.join(o)
r(14,14,W-14,H-14,(42,33,42),(110,80,84),4,14)
t(46,56,'Los cuatro anillos de ceniza',38); t(46,98,'Cada lección cierra un trozo del anillo. Con las seis, se cierra entero y se abre el siguiente.',21,'',DIM)
r(1160,38,1190,68,(74,48,40),EMB,2,5); t(1202,53,'solo del Círculo',20); r(1420,38,1450,68,(58,49,58),(98,84,96),2,5); t(1462,53,'igual que en el Colegio',20)
S=[('Puntería','Formas'),('Desborde','Elementos'),('Estragos','Conjuros'),('Marcas','Runas'),('Venenos','Alquimia'),('Secretos','Historia')]
Y=[[('+1 en orbe, lanza, nova y canalización',0),('+1 en fuego, agua, tierra y viento',0),('El clon de ceniza: engaña, apaga luces y roba',1),('Leer runas, grabarlas, y la runa Diezmo: cada golpe te devuelve maná',1),('Gotas de víbora: cada 30 segundos sudas un estado',1),('Media ampolla, del fondo del lago',1)],
   [('+1 en escudo y en sus cuatro derivadas',0),('Infundir hechizos con los básicos',0),('Echarle la culpa a otro',1),('Sus propios versos rúnicos, y la runa Géminis',1),('La sanguijuela: lo que derrotas rellena tus frascos',1),('Oír a los muertos: una pregunta a cada uno',1)],
   [('+1 en las otras seis derivadas',0),('+1 en los seis derivados',0),('El clon lanza un hechizo cuando lanzas tú',1),('Un hueco de runa más en un hechizo',0),('Piel de sapo: quien te pega se envenena. Y hacerse el muerto',1),('La otra media, en la ciudad de la arena',1)],
   [('Hechizo único: Titiritero',1),('Hechizo único de sangre, que pagas con vida',1),('La máscara: nadie te conoce, o le pones tu cara a otro',1),('La runa Herencia: el hechizo pasa del muerto al siguiente',1),('Tu veneno, y dos frascos que se rellenan solos',0),('El reloj de ceniza entero, y el verso del daño',1)]]
E=[('Corvin va contigo','si no lo has traicionado'),('El almacén del puerto','a mitad de precio, y te compran lo robado sin preguntar'),('El pacto de sangre','un elemento y una forma: cada poco, un hechizo gratis'),('Tres iniciados','van a vivir a tu pueblo')]
x0,cw=196,206
for i,(a,b) in enumerate(S): t(x0+i*cw+cw/2-3,140,a,24,an='mm'); t(x0+i*cw+cw/2-3,166,'allí, '+b,16,'',DIM,'mm')
t(x0+6*cw+(W-34-x0-6*cw)/2,150,'Al cerrarlo',24,c=EMB,an='mm')
for k in range(4):
    y=186+k*170; r(34,y,W-34,y+160,(60,44,50),(98,72,76),2,10); X,Yc=114,y+80
    for q in range(4):
        R=22+q*13; on=q<=k
        for s in range(6): d.arc([(X-R)*Z,(Yc-R)*Z,(X+R)*Z,(Yc+R)*Z],s*60-88,s*60-32 if not on else s*60-27,fill=EMB if q==k else ((150,136,132) if on else (84,68,72)),width=(8 if on else 3)*Z)
    t(X,Yc-2,str(k+1),25,an='mm')
    for i,(s,own) in enumerate(Y[k]):
        x=x0+i*cw; r(x,y+10,x+cw-8,y+150,(74,48,40) if own else (58,49,58),EMB if own else (98,84,96),2,8); t(x+cw/2-4,y+80,wrap(s,cw-28,20),20,'',an='mm')
    x=x0+6*cw+4; r(x,y+10,W-46,y+150,(88,56,40),(244,190,110),2,8); t((x+W-46)/2,y+42,E[k][0],22,c=(250,206,130),an='mm'); t((x+W-46)/2,y+98,wrap(E[k][1],W-46-x-24,18),18,'',an='mm')
y=878; t(46,y+18,'Cómo se paga cada lección',28)
for i,(a,b) in enumerate((('Con un favor','Cada encargo que haces para el Círculo te deja uno. Un favor, una lección.'),('En el foso','Retas a quien ya la sabe. Si ganas, te la enseña el maestro delante de él.'),('Fiada','La aprendes ya. Te la cobran luego, cuando les venga bien a ellos.'))):
    x=46+i*322; r(x,y+44,x+310,y+206,(58,49,58),(98,84,96),2,8); t(x+155,y+74,a,24,c=(250,206,130),an='mm'); t(x+155,y+138,wrap(b,280,20),20,'',an='mm')
x=1024; r(x,y+4,W-34,y+290,(26,18,34),VIO,3,10); X,Yc=x+116,y+146
for q,R in enumerate((84,66,48,30)): d.ellipse([(X-R)*Z,(Yc-R)*Z,(X+R)*Z,(Yc+R)*Z],outline=(150,136,132) if q%2 else EMB,width=9*Z)
d.ellipse([(X-13)*Z,(Yc-13)*Z,(X+13)*Z,(Yc+13)*Z],fill=(6,4,10),outline=VIO,width=2*Z)
t(x+226,y+48,'El Nadir',40,c=VIO); t(x+226,y+94,'El punto contrario al Cénit.',21,'',DIM); t(x+226,y+178,wrap('El Archimago con los cuatro anillos cerrados. No queda nadie vivo para examinarte: lo hace el muerto que levantó todo esto.',450,21),21,'')
t(46,y+246,wrap('El maestro que faltaba: Alaric, que marca con sangre. De joven ponía los números a los ahorcados del juez. Es quien poda el huerto.',950,22),22,'',c=(250,206,130))
im.resize((W,H),Image.LANCZOS).save(sys.argv[1],quality=91)
