# The student's card: what each class gives, year by year: python tools/planos/colegio_cartilla.py out.jpg
import sys,math
from PIL import Image,ImageDraw,ImageFont
Z=2; W,H=1700,1090; INK=(48,36,34); PAPER=(246,236,212); RED=(150,34,34); F=lambda z,b='b': ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',z*Z)
im=Image.new('RGB',(W*Z,H*Z),(92,62,48)); d=ImageDraw.Draw(im)
def r(x,y,X,Y,f,o=INK,w=2,k=0): d.rounded_rectangle([x*Z,y*Z,X*Z,Y*Z],k*Z,fill=f,outline=o,width=w*Z)
def t(x,y,s,z=18,b='b',c=INK,an='lm'): d.multiline_text((x*Z,y*Z),s,font=F(z,b),fill=c,anchor=an,align='center' if an[0]=='m' else 'left',spacing=4*Z)
def wrap(s,n):
    o=['']
    for w in s.split(): o[-1]=(o[-1]+' '+w).strip() if len(o[-1]+' '+w)<=n else o.append(w) or o[-1]
    return '\n'.join(o)
r(16,16,W-16,H-16,PAPER,(60,40,32),4,14)
t(50,58,'Cartilla del Colegio del Cénit',36); t(50,98,'Cada clase acaba en su examen, y si lo pasas, un sello. Con los seis de un curso subes de rango y se abre el siguiente.',19,'',(92,74,64))
S=['Formas','Elementos','Conjuros','Runas','Alquimia','Historia']; C=[(176,208,146),(150,190,228),(196,172,224),(240,190,132)]
Y=[('1.º','Bachiller','Aspirante',['+1 en orbe, lanza, nova y canalización','+1 en fuego, agua, tierra y viento','La mano de viento','Leer runas, grabarlas y una runa','Poción: ojos de gato','El brazalete de la que se quedó']),
   ('2.º','Licenciado','Discípulo',['+1 en escudo y en sus cuatro derivadas','Infundir hechizos con los básicos','Ver qué conjuros ayudan y cuáles no','Los versos rúnicos y otra runa','El gotero bebe las pociones por ti','La runa Géminis, y algo que no cuadra']),
   ('3.º','Doctor','Erudito',['+1 en las otras seis derivadas','+1 en los seis derivados','La mano lanza un hechizo por ti','Un hueco de runa más en un hechizo','Pociones: corteza y fondo falso','El brazalete del que se fue']),
   ('4.º','Catedrático','Maestro',['Un hechizo único de varias formas','Un hechizo único de dos elementos','Un artefacto: un conjuro listo para pelear','La runa Relevo: de un hechizo sale otro','Tu poción, y dos frascos que se rellenan solos','El verso del daño, y los dos en uno'])]
x0,cw=290,172; 
for i,n in enumerate(S): t(x0+i*cw+cw/2,142,n,21,an='mm')
t(x0+6*cw+92,142,'Al acabar el curso',21,c=RED,an='mm')
done={(0,i) for i in range(6)}|{(1,0),(1,2)}
for k,(n,ac,rk,g) in enumerate(Y):
    y=168+k*168; r(44,y,W-44,y+156,C[k],(110,86,70),2,8); t(62,y+38,n,34); t(62,y+82,ac,24,c=RED); t(62,y+116,'aulas de '+rk,16,'',(70,56,50))
    for i,s in enumerate(g):
        x=x0+i*cw; r(x+4,y+10,x+cw-6,y+146,(252,246,230),(140,116,96),1,6); t(x+cw/2,y+102,wrap(s,19),15,'',an='mm')
        X,Yc=x+cw/2,y+40; got=(k,i) in done
        if got: d.ellipse([(X-22)*Z,(Yc-22)*Z,(X+22)*Z,(Yc+22)*Z],outline=RED,width=3*Z); d.ellipse([(X-16)*Z,(Yc-16)*Z,(X+16)*Z,(Yc+16)*Z],outline=RED,width=1*Z); d.line([((X-8)*Z,Yc*Z),((X-2)*Z,(Yc+7)*Z),((X+10)*Z,(Yc-8)*Z)],fill=RED,width=4*Z,joint='curve')
        else: [d.arc([(X-20)*Z,(Yc-20)*Z,(X+20)*Z,(Yc+20)*Z],a,a+16,fill=(170,146,124),width=2*Z) for a in range(0,360,30)]
    x=x0+6*cw+8; r(x,y+10,W-54,y+146,(250,232,180),(140,116,96),2,6); t((x+W-54)/2,y+42,ac,20,c=RED,an='mm'); t((x+W-54)/2,y+96,['Tu mejor amigo de\nclase va contigo','Laboratorio: las\nmejores pociones,\na mitad de precio','Tu tesis: elemento y\nforma, con hechizos\na mitad de maná','Tres alumnos van\na vivir a tu pueblo'][k],17,'',an='mm')
y=852; r(44,y,W-44,y+194,(52,58,96),(30,30,54),3,10)
def ring(x,y,R,c,w): d.ellipse([(x-R)*Z,(y-R)*Z,(x+R)*Z,(y+R)*Z],outline=c,width=w*Z)
for x,a,b in((190,'Gran Maestro','rango de mago, al máximo'),(530,'Catedrático','rango académico, al máximo'),(890,'El examen final','te lo hace Solenne, el Cénit de ahora')): t(x,y+78,a,28,c=(250,236,196),an='mm'); t(x,y+116,b,17,'',(206,206,226),'mm')
for x,a in((362,'+'),(698,'+'),(1086,'=')): t(x,y+82,a,42,c=(236,196,84),an='mm')
X=1200; ring(X,y+97,74,(232,222,200),13); ring(X,y+97,57,(236,196,84),9); d.ellipse([(X-10)*Z,(y+87)*Z,(X+10)*Z,(y+107)*Z],fill=(255,244,200))
t(1296,y+56,'El Cénit',38,c=(236,196,84)); t(1296,y+100,'En doscientos años, solo una persona.',19,'',(230,230,244)); t(1296,y+130,'Las runas del Aro pasan',19,'',(230,230,244)); t(1296,y+156,'al color de tu elemento.',19,'',(230,230,244))
im.resize((W,H),Image.LANCZOS).save(sys.argv[1],quality=91)
