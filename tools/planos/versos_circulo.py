# The Ring's verses and their twisted twins of the Circle, side by side: python tools/planos/versos_circulo.py out.jpg
import sys,re,math
from PIL import Image,ImageDraw,ImageFont
Z=2; W,H=1800,1560; INK=(48,36,34); PAPER=(246,236,212); RED=(150,34,34); SOFT=(110,90,76); VIO=(92,66,150); BLOOD=(214,48,48); L=(240,228,220); DIM=(188,168,164); GOLD=(236,196,84)
src=open('tools/planos/versos_runicos.py',encoding='utf-8').read(); R=eval(re.search(r'^R=(\{.*?\]\)\})',src,re.S|re.M).group(1))
S={w:l for w,l in R.values()}; up=lambda ls:[[(a,10-b) for a,b in l] for l in ls]
S['Sangre']=up(S['Casa']); S['Ceniza']=up(S['Mano'])
im=Image.new('RGB',(W*Z,H*Z),(40,30,36)); d=ImageDraw.Draw(im)
F=lambda z,b='': ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',int(z*Z))
def r(x,y,X,Y,f,o=INK,w=2,k=8): d.rounded_rectangle([x*Z,y*Z,X*Z,Y*Z],k*Z,fill=f,outline=o,width=w*Z)
def t(x,y,s,z=20,b='',c=INK,an='lm'): d.multiline_text((x*Z,y*Z),s,font=F(z,b),fill=c,anchor=an,spacing=4*Z,align='center' if an[0]=='m' else 'left')
def wrap(s,px,z,b=''):
    o=['']
    for w in s.split():
        if d.textlength((o[-1]+' '+w).strip(),font=F(z,b))<=px*Z: o[-1]=(o[-1]+' '+w).strip()
        else: o.append(w)
    return '\n'.join(o)
def sign(n,x,y,s,c,w=3,drip=False):
    for l in S[n]:
        p=[((x-s/2+a*s/10)*Z,(y-s/2+b*s/10)*Z) for a,b in l]; d.line(p,fill=c,width=int(w*Z),joint='curve')
        for a,b in p: d.ellipse([a-w,b-w,a+w,b+w],fill=c)
    if drip:
        for i,l in enumerate(S[n]):
            a,b=max(l,key=lambda q:q[1]); X,Y=x-s/2+a*s/10,y-s/2+b*s/10; h=4+(i*5+len(n)*3)%6
            d.line([(X*Z,Y*Z),(X*Z,(Y+h)*Z)],fill=c,width=int(1.6*Z)); d.ellipse([(X-2.4)*Z,(Y+h-2)*Z,(X+2.4)*Z,(Y+h+3.4)*Z],fill=c)
def stone(n,x,y,dark,k=58):
    r(x-k/2,y-k/2,x+k/2,y+k/2,(34,22,26) if dark else (226,220,236),(120,44,46) if dark else (120,100,160),2,9); sign(n,x,y-(3 if dark else 0),k*.54,BLOOD if dark else VIO,3,dark)
def dot(x,y,q,c,o=None): d.ellipse([(x-q)*Z,(y-q)*Z,(x+q)*Z,(y+q)*Z],fill=c,outline=o,width=2*Z)
def fig(k,x,y,dark):
    c=BLOOD if dark else VIO; e=(80,40,44) if dark else (206,196,220)
    if k==0:
        for a in ([0,62,104,130,146] if dark else [0,16,42,84,146]): dot(x+a,y,8,c)
    if k==1:
        X=x
        for q in ([19,8,19,19] if dark else [6,10,15,20]): X+=q; dot(X,y,q,e,c); X+=q+5
    if k in(2,4):
        r(x,y-12,x+150,y+12,e,c,2,6)
        f={(2,0):150,(2,1):62,(4,0):140,(4,1):34}[k,dark]; r(x,y-12,x+f,y+12,c,c,1,6)
        if k==2 and dark: d.arc([(x+58)*Z,(y-22)*Z,(x+146)*Z,(y+16)*Z],190,350,fill=GOLD,width=3*Z); d.polygon([((x+137)*Z,(y-10)*Z),((x+153)*Z,(y-10)*Z),((x+146)*Z,(y+3)*Z)],fill=GOLD)
    if k==3:
        if dark:
            d.pieslice([(x+26)*Z,(y-20)*Z,(x+66)*Z,(y+20)*Z],-90,120,fill=c); dot(x+46,y,20,None,c)
            d.polygon([((x+112)*Z,(y-20)*Z),((x+101)*Z,(y+3)*Z),((x+123)*Z,(y+3)*Z)],fill=GOLD); dot(x+112,y+8,12,GOLD)
        else:
            for i,a in enumerate((320,230,150)): d.arc([(x+i*52)*Z,(y-20)*Z,(x+i*52+40)*Z,(y+20)*Z],-90,-90+a,fill=c,width=6*Z)
t(W/2,48,'El mismo verso, dicho al revés y con sangre',38,'b',L,'mm')
M=W/2; r(30,86,M-8,936,PAPER,(150,120,80),3,14); r(M+8,86,W-30,936,(52,32,38),(140,50,52),3,14)
t(60,122,'El Aro',32,'b'); t(166,125,'da más cuanto mejor lo haces',21,'',SOFT); t(M+38,122,'El Círculo',32,'b',L); t(M+206,125,'lo da de golpe, y se cobra algo',21,'',DIM)
P=[('Velocidad',['Ojo','Huella','Pie','Casa'],'El ojo sigue la huella, y el pie vuelve a casa.','Cogen velocidad según vuelan','La sangre pisa la huella y ciega el ojo.','Salen disparados y se van frenando'),
('Área',['Casa','Lejos','Voz','Pie'],'De casa a lo lejos, hasta donde llegan voz y pie.','Crecen según vuelan o duran','Pie, voz y, a lo lejos, sangre.','Unos salen grandes y otros pequeños. Ves cuál toca'),
('Duración',['Huella','Voz','Espejo','Ojo'],'La huella dura lo que la voz; el espejo, lo que el ojo.','Lo que dejan dura más si te quedas cerca','Ojo al espejo: ni voz ni huella.','Dura menos, pero si alguien muere dentro, vuelve a empezar'),
('Espera',['Pie','Casa','Ojo','Voz'],'El pie en casa, el ojo abierto y la voz lista.','Si no repites hechizo, esperas menos','La voz pide, el ojo elige, la sangre paga y el pie sigue.','Puedes lanzar antes de tiempo, pagando con vida'),
('Daño',['Mano','Hermano','Espejo','Lejos'],'Mano de hermano en el espejo, y nada queda lejos.','Más daño cuanto más entero estás','Lejos del espejo, el hermano es ceniza.','Más daño cuanto más herido estás')]
tw={'Casa':'Sangre','Mano':'Ceniza'}
for i,(n,q,a,ea,b,eb) in enumerate(P):
    y=160+i*154
    for dark in (0,1):
        x=(M+38 if dark else 60); qq=[tw.get(w,w) for w in q[::-1]] if dark else q
        d.line([(x*Z,(y-4)*Z),((x+794)*Z,(y-4)*Z)],fill=(92,54,58) if dark else (214,196,164),width=Z)
        for j,w in enumerate(qq): stone(w,x+32+j*66,y+42,dark); t(x+32+j*66,y+86,w,15,'',DIM if dark else SOFT,'mm')
        fig(i,x+54,y+121,bool(dark))
        t(x+282,y+20,n,18,'b',DIM if dark else SOFT); t(x+282,y+58,wrap(b if dark else a,510,22,'i'),22,'i',L if dark else INK); t(x+282,y+114,wrap(eb if dark else ea,510,22,'b'),22,'b',(255,122,104) if dark else RED)
y=956; r(30,y,M-8,y+170,PAPER,(150,120,80),3,14); r(M+8,y,W-30,y+170,(52,32,38),(140,50,52),3,14)
t(60,y+30,'Solo del Aro',22,'b',SOFT); t(M+38,y+30,'Solo del Círculo: el primero que te enseñan',22,'b',DIM)
for dark,x,q,v,e in ((0,60,['Voz','Mano','Huella','Hermano'],'La voz y la mano dejan huella en el hermano.','Si lanzas los cuatro en su orden, el último sale dos veces'),(1,M+38,['Hermano','Huella','Sangre','Pie'],'Del hermano, la huella: sangre al pie.','Tus hechizos huelen la sangre: se tuercen un poco hacia los heridos')):
    for j,w in enumerate(q): stone(w,x+32+j*66,y+88,dark); t(x+32+j*66,y+134,w,15,'',DIM if dark else SOFT,'mm')
    t(x+282,y+72,v,22,'i',L if dark else INK); t(x+282,y+122,wrap(e,510,22,'b'),22,'b',(255,122,104) if dark else RED)
y=1146; r(30,y,W-30,y+206,(52,60,72),(130,146,160),3,14); t(60,y+30,'De nadie: por el mundo, para cualquiera',26,'b',L)
for i,(q,v,e) in enumerate(((['Ojo','Lejos','Huella','Pie'],'El ojo va lejos; huella y pie, detrás.','Llegan más lejos'),(['Pie','Huella','Voz','Lejos'],'Pie sin huella, voz que no llega lejos.','Gastan menos maná'),(['Espejo','Pie','Ojo','Voz'],'Como el espejo: quietos pie, ojo y voz.','Si te paras un segundo, es más fácil el crítico'))):
    x=60+i*572
    for j,w in enumerate(q): stone(w,x+30+j*64,y+86,False,54)
    t(x+2,y+134,v,21,'i',L); t(x+2,y+174,wrap(e,540,20,'b'),20,'b',GOLD)
y=1372; r(30,y,W-30,H-24,(34,22,26),(140,50,52),3,14); t(60,y+32,'Las dos runas del Círculo son dos del Aro vueltas del revés',26,'b',L)
for x,a,b,rn in((60,'Casa','Sangre','Regreso y Diezmo'),(600,'Mano','Ceniza','Relevo y Herencia')):
    stone(a,x+34,y+98,False,64); t(x+92,y+98,a,24,'b',L); t(x+186,y+98,'→',30,'b',GOLD,'mm'); stone(b,x+250,y+98,True,64); t(x+308,y+88,b,24,'b',(255,122,104)); t(x+308,y+116,rn,17,'',DIM)
t(1130,y+92,wrap('El hermano que se fue cambió esas dos palabras y dijo los versos de atrás adelante. Quien se dé cuenta puede adivinar uno a partir del otro.',610,21),21,'',L)
im.resize((W,H),Image.LANCZOS).save(sys.argv[1],quality=91)
