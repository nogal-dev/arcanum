# The colours of each city, and how the country changes on the way to it: python tools/planos/ciudades_colores.py out.jpg
import sys,random
from PIL import Image,ImageDraw,ImageFont
Z=2; W,H=1800,1990; L=(240,228,220); DIM=(190,172,166); GOLD=(244,196,92)
im=Image.new('RGB',(W*Z,H*Z),(28,24,28)); d=ImageDraw.Draw(im); F=lambda z,b='': ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',int(z*Z))
def t(x,y,s,z=20,b='',c=L,an='lm'): d.text((x*Z,y*Z),s,font=F(z,b),fill=c,anchor=an)
def r(x,y,X,Y,f,o=None,w=2,k=10): d.rounded_rectangle([x*Z,y*Z,X*Z,Y*Z],k*Z,fill=f,outline=o,width=w*Z)
h=lambda s: tuple(int(s[i:i+2],16) for i in(0,2,4))
# name, sketch, crop (parts of one), swatches with names, from, colours of the country on the way (drawn neighbour first), badge
C=[('Tierra','tierra',(.0,.10,1,.93),[('8c8f94','granito'),('5b4636','tierra'),('b8703a','cobre'),('f4bf55','farol'),('ee7a2c','lava')],'Las rodadas y El camino de la piedra','7d9a55 8f9560 97876a 8a7a68 7a6a5c 5b4636','1'),
('Fuego','fuego',(.0,.08,.68,.93),[('b9583a','teja'),('2f8c95','turquesa'),('e2b13c','amarillo'),('7a4a78','morado'),('e0c892','arena')],'El camino de ceniza','4c4748 5f5250 7a5a4c 9c6c50 c0905f e0c892','2'),
('Arena','arena',(.0,.08,.72,.93),[('e4cd96','arena'),('f6eeda','cal'),('c4442f','toldo rojo'),('2a8a8c','toldo verde'),('8a5f34','adobe')],'la del fuego','c0905f cda66c d8b87c e0c78e e8d29c efdcab','3'),
('Rayo','rayo',(.0,.08,.70,.93),[('2a2660','noche'),('8f7bff','rayo'),('f2f0f6','sal'),('b8793a','cable'),('4a3a38','madera')],'El Colegio','86a85a a3ad66 bdb47c cdc7a4 d9d9dc 7f7cb0',''),
('Planta','planta',(.17,.08,.72,.93),[('2f6b35','copa'),('8cc152','hoja'),('7a4a2c','corteza'),('f3d27a','miel'),('f6f2e4','flor')],'La costa del norte','c9c393 b3b87e a89a66 8f9a58 5f8c46 2f6b35',''),
('Hielo','hielo',(.10,.08,.90,.95),[('eaf4fa','nieve'),('8fc4e0','hielo'),('2f4f80','sombra'),('f08a30','el fuego'),('8a7a70','cuero')],'Los llanos del oeste','b9b27c b5b78f b4bfab bccdcf d2e2ea eaf4fa',''),
('Agua','agua',(.0,.08,.70,.93),[('1f4f66','fondo'),('58c4cc','cúpula'),('e6dcc2','caliza'),('f0f0ea','perla'),('ee8468','coral')],'la capital, en barco','6fa6bd 5a96b0 45849f 33708c 285f79 1f4f66',''),
('Viento','viento',(.0,.08,.72,.93),[('f2f2ee','piedra'),('5f7fb4','tejado'),('9fbf7a','hierba'),('9a86bc','lila'),('c9d6e2','nube')],None,None,''),
('Acero y vapor','acero-fortaleza',(.012,.045,.66,.46),[('5a5f6b','hierro'),('8c4a38','óxido'),('c98045','cobre'),('3f8076','verdín'),('d9d2ca','vapor')],None,None,'')]
t(W/2,46,'Los colores de cada ciudad',38,'b',an='mm'); t(W/2,88,'La tira de abajo es cómo cambia el campo según te acercas a la ciudad.',22,'',DIM,'mm')
for n,(a,f,cr,sw,fr,st,bd) in enumerate(C):
    x=30+n%3*590; y=122+n//3*620; r(x,y,x+560,y+596,(42,36,42),GOLD if bd else (92,80,84),4 if bd else 2,14)
    q=Image.open(f'docs/ciudad-{f}.png').convert('RGB'); w,k=q.size; q=q.crop((int(cr[0]*w),int(cr[1]*k),int(cr[2]*w),int(cr[3]*k)))
    A,B=528*Z,300*Z; s=max(A/q.width,B/q.height); q=q.resize((round(q.width*s),round(q.height*s)),Image.LANCZOS); i,j=(q.width-A)//2,(q.height-B)//2; q=q.crop((i,j,i+A,j+B))
    m=Image.new('L',(A,B)); ImageDraw.Draw(m).rounded_rectangle([0,0,A-1,B-1],8*Z,fill=255); im.paste(q,((x+16)*Z,(y+66)*Z),m)
    t(x+18,y+36,a,28,'b',GOLD if bd else L)
    if bd: r(x+500,y+14,x+544,y+56,GOLD,None,0,21); t(x+522,y+34,bd,25,'b',(40,30,20),'mm')
    for i,(c,nm) in enumerate(sw): X=x+16+i*106; r(X,y+380,X+102,y+436,h(c),(20,16,18),2,7); t(X+51,y+454,nm,18,'',DIM,'mm')
    if st:
        cs=[h(c) for c in st.split()]; N=528*Z; g=random.Random(n)
        for i in range(N):
            p=i/N*(len(cs)-1); u=int(p); v=p-u; c=tuple(int(cs[u][e]*(1-v)+cs[u+1][e]*v) for e in range(3)); d.line([((x+16)*Z+i,(y+514)*Z),((x+16)*Z+i,(y+558)*Z)],fill=c)
        t(x+18,y+494,'Desde '+fr,19,'b',L); t(x+18,y+576,'de donde vienes',17,'',DIM); t(x+542,y+576,'la ciudad',17,'',DIM,'rm')
    else: t(x+18,y+510,'Vuela por encima de todas.' if a=='Viento' else 'Anda. Su suelo son Las rodadas.',20,'b',L); t(x+18,y+544,'No tiene camino: no corre prisa.' if a=='Viento' else 'De momento, dibujado su trozo del oeste.',20,'',DIM)
im.resize((W,H),Image.LANCZOS).save(sys.argv[1],quality=90)
