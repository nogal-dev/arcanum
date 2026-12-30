# The index of runes and the runic verses, as pages of the book: python tools/planos/versos_runicos.py out.jpg notebook.jpg
import sys
from PIL import Image,ImageDraw,ImageFont
Z=2; W,H=1700,1240; INK=(48,36,34); PAPER=(246,236,212); RED=(150,34,34); SOFT=(110,90,76); VIO=(92,66,150)
im=Image.new('RGB',(W*Z,H*Z),(92,62,48)); d=ImageDraw.Draw(im)
F=lambda z,b: ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',z*Z)
def r(x,y,X,Y,f,o=INK,w=2,k=0): d.rounded_rectangle([x*Z,y*Z,X*Z,Y*Z],k*Z,fill=f,outline=o,width=w*Z)
def t(x,y,s,z=20,b='',c=INK,an='lm'): d.text((x*Z,y*Z),s,font=F(z,b),fill=c,anchor=an)
# name, its word, its sign (strokes in a box of 10 x 10)
R={'Inversión':('Espejo',[[(5,0),(5,10)],[(1,2),(5,5),(1,8)],[(9,2),(5,5),(9,8)]]),
'Búsqueda':('Ojo',[[(0,5),(5,1),(10,5),(5,9),(0,5)],[(5,4),(5,6)]]),
'Lejanía':('Lejos',[[(0,9),(10,9)],[(5,9),(5,0)],[(2,3),(5,0),(8,3)]]),
'Resonancia':('Voz',[[(2,0),(2,10)],[(5,2),(5,8)],[(8,4),(8,6)]]),
'Estela':('Huella',[[(1,10),(9,0)],[(1,5),(5,5)],[(5,0),(9,0),(9,4)]]),
'Paso':('Pie',[[(2,0),(2,10),(9,10)],[(2,5),(7,5)]]),
'Géminis':('Hermano',[[(2,0),(2,10)],[(8,0),(8,10)],[(2,3),(8,7)],[(2,7),(8,3)]]),
'Regreso':('Casa',[[(0,5),(5,0),(10,5)],[(2,3),(2,10),(8,10),(8,3)]]),
'Relevo':('Mano',[[(5,10),(5,4)],[(1,0),(5,4),(9,0)],[(5,0),(5,4)]])}
def sign(n,x,y,s,c=VIO,w=4):
    for l in R[n][1]:
        p=[((x-s/2+a*s/10)*Z,(y-s/2+b*s/10)*Z) for a,b in l]; d.line(p,fill=c,width=w*Z,joint='curve')
        for a,b in p: d.ellipse([a-w,b-w,a+w,b+w],fill=c)
def stone(n,x,y,k=62,clay=False):
    r(x-k/2,y-k/2,x+k/2,y+k/2,(222,176,140) if clay else (226,220,236),(150,96,64) if clay else (120,100,160),2,10)
    if n: sign(n,x,y,k*.56,(136,70,40) if clay else VIO,3)
    else: t(x,y,'?',28,'b',(150,136,120),'mm')
r(16,16,W-16,H-16,PAPER,(60,40,32),4,14); d.line([(610*Z,40*Z),(610*Z,900*Z)],fill=(196,176,144),width=3*Z)
t(50,62,'Índice de runas',36,'b'); t(50,104,'Cada runa es también una palabra.',20,'',SOFT)
for i,(n,(p,_)) in enumerate(R.items()):
    y=164+i*82; stone(n,84,y); t(136,y-13,n,24,'b'); t(136,y+17,'quiere decir',18,'',SOFT); t(248,y+16,p,23,'b',RED)
    if n=='Búsqueda': t(380,y,'la de segundo',18,'i',SOFT)
    if n=='Regreso': t(380,y,'la de primero',18,'i',SOFT)
    if n=='Relevo': t(380,y,'la de cuarto',18,'i',SOFT)
t(650,62,'Versos rúnicos',36,'b'); t(650,104,'Cuatro runas en su orden, una por hechizo.',20,'',SOFT)
V=[(['Búsqueda','Estela','Paso','Regreso'],'El ojo sigue la huella, y el pie vuelve a casa.','Tus hechizos vuelan un 15 % más rápido',''),
(['Regreso','Lejanía','Resonancia','Paso'],'De casa a lo lejos, hasta donde llegan voz y pie.','Un 15 % más de área',''),
(['Estela','Resonancia','Inversión','Búsqueda'],'La huella dura lo que la voz; el espejo, lo que el ojo.','Lo que dejan dura un 20 % más',''),
(['Paso','Regreso','Búsqueda','Resonancia'],'El pie en casa, el ojo abierto y la voz lista.','Un 10 % menos de espera',''),
(['Relevo','Géminis','Inversión','Lejanía'],'Mano de hermano en el espejo, y nada queda lejos.','Un 10 % más de daño','difícil'),
(['Resonancia',None,None,'Géminis'],'La voz ··· ··· en el hermano.','Aún no lo sabes','especial')]
for i,(q,s,e,m) in enumerate(V):
    y=172+i*122
    for j,n in enumerate(q): stone(n,690+j*74,y+4)
    t(976,y-22,s,23,'i'); t(976,y+18,e,22,'b',RED if '%' in e else SOFT)
    if m: r(1540,y+2,1640,y+34,(238,220,176),(160,130,80),1,8); t(1590,y+17,m,18,'b',c=INK,an='mm')
    if i<5: d.line([(650*Z,(y+62)*Z),(1650*Z,(y+62)*Z)],fill=(214,196,164),width=1*Z)
y=920; r(44,y,W-44,H-44,(52,58,96),(30,30,54),3,10); L=(240,236,224)
t(76,y+40,'Aplicar verso',28,'b',(236,196,84)); t(280,y+42,'las cuatro runas van a tus cuatro huecos, y tú pones en cada uno el hechizo que quieras',20,'',L)
for j,(n,sp,ok) in enumerate((('Búsqueda','Lanza de fuego','Busca al enemigo'),('Estela','Orbe de agua','Deja un remolino'),('Paso','Escudo de tierra','No le va: solo cuenta como palabra'),('Regreso','Orbe de viento','Vuelve a tu mano'))):
    x=76+j*392; r(x,y+76,x+372,y+178,(70,78,122),(120,128,176),2,8); stone(n,x+48,y+127,64,clay=False)
    t(x+92,y+106,f'{j+1}. {sp}',22,'b',L); t(x+92,y+146,ok if len(ok)<30 else 'No le va: solo es palabra',19,'',(206,206,226))
t(76,y+218,'Para el primer verso te dan en clase dos de sus runas, Regreso y Búsqueda. Las otras dos salen de misiones.',20,'',L)
im.resize((W,H),Image.LANCZOS).save(sys.argv[1],quality=91)

# the notebook: a drawing of four stones by the road, before you can read runes and after
W,H=1700,980; im=Image.new('RGB',(W*Z,H*Z),(92,62,48)); d=ImageDraw.Draw(im); PEN=(120,112,106)
import random
r(16,16,W-16,H-16,PAPER,(60,40,32),4,14); d.line([(850*Z,40*Z),(850*Z,(H-40)*Z)],fill=(196,176,144),width=3*Z)
def wob(p,c,w,g,close=False):
    p=p+[p[0]] if close else p
    for k in range(2):
        q=[]
        for (a,b),(e,f) in zip(p,p[1:]):
            n=max(2,int(((a-e)**2+(b-f)**2)**.5/14)); q+=[((a+(e-a)*i/n+g.uniform(-1.6,1.6))*Z,(b+(f-b)*i/n+g.uniform(-1.6,1.6))*Z) for i in range(n+1)]
        d.line(q,fill=c,width=w*Z,joint='curve')
def page(x,ink,title,sub):
    g=random.Random(4); c=INK if ink else PEN; t(x,66,title,34,'b'); t(x,108,sub,20,'',SOFT)
    r(x,140,x+740,560,(250,242,222),(190,168,136),2,6)
    wob([(x+20,300),(x+150,240),(x+290,280),(x+430,215),(x+570,265),(x+720,225)],c,1,g)
    wob([(x+20,535),(x+240,500),(x+480,480),(x+720,420)],c,1,g); wob([(x+20,455),(x+240,440),(x+480,425),(x+720,385)],c,1,g)
    for j,n in enumerate(('Búsqueda','Estela','Paso','Regreso')):
        a=x+52+j*170; b=470-j*18; h=200-j*8
        wob([(a,b),(a+8,b-h+30),(a+42,b-h),(a+88,b-h+10),(a+112,b-h+44),(a+118,b)],c,2,g,True); 
        for k in range(5): wob([(a+96+k*4,b-20-k*22),(a+110+k,b-34-k*22)],c,1,g)
        sign(n,a+58,b-h/2+6,66,VIO if ink else PEN,4 if ink else 2)
        if ink: t(a+58,b+34,R[n][0],22,'b',RED,'mm')
page(56,False,'Antes de saber leerlas','a lápiz, tal como lo viste'); page(904,True,'Cuando ya sabes','en tinta, y tu mago lo traduce')
for i,l in enumerate(('Cuatro piedras de pie, junto al camino.','Cada una tiene una marca, y no son del mismo tamaño.','Parecen letras. ¿Quién escribe en una piedra','para que se lea andando?')): t(76,616+i*44,l,25,'i',PEN)
t(924,616,'«El ojo sigue la huella, y el pie vuelve a casa.»',25,'i'); t(924,668,'Es un verso rúnico.',25,'i')
t(924,720,'Tus hechizos vuelan un 15 % más rápido',24,'b',RED); r(924,762,1190,812,(238,220,176),(160,130,80),2,8); t(1057,787,'Ver en el índice',21,'b',an='mm')
r(56,846,W-56,930,(52,58,96),(30,30,54),2,8); t(84,888,'Dibujar',26,'b',(236,196,84)); t(200,889,'un botón en las vistas de frente. Tu mago saca el lápiz y la hoja se guarda en el cuaderno.',21,'',(240,236,224))
im.resize((W,H),Image.LANCZOS).save(sys.argv[2],quality=91)
