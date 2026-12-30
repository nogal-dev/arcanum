# The College's entrance tournament, its bracket and how the final is stopped: python tools/planos/colegio_torneo.py out.jpg
import sys,math,random
from PIL import Image,ImageDraw,ImageFont,ImageFilter
Z=2; W,H=1600,1420; INK=(48,36,34); RED=(160,34,34); GOLD=(214,160,40)
F=lambda z,b='b': ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',z*Z)
im=Image.new('RGB',(W*Z,H*Z),(246,236,212)); d=ImageDraw.Draw(im)
def t(x,y,s,z=20,b='b',c=INK,an='lm'): d.multiline_text((x*Z,y*Z),s,font=F(z,b),fill=c,anchor=an,align='center' if an[0]=='m' else 'left',spacing=4*Z)
def L(p,c,w): d.line([(x*Z,y*Z) for x,y in p],fill=c,width=w*Z,joint='curve')
def disc(x,y,R,f,o=INK,w=3): d.ellipse([(x-R)*Z,(y-R)*Z,(x+R)*Z,(y+R)*Z],fill=f,outline=o,width=w*Z)
t(40,44,'El torneo de entrada',38); t(40,84,'Ocho aspirantes, tres combates. Pierde quien hinca la rodilla.',21,'',(96,76,64))
E={'Tú':(236,226,200),'fuego':(226,96,48),'tierra':(150,110,70),'agua':(70,130,200),'viento':(150,206,190),'rayo':(232,200,60),'planta':(110,160,80),'arena':(220,190,120)}
P=[('Tú','','Tú'),('Tibbot','tierra','tierra'),('Ludo','fuego','fuego'),('Hedwig','tierra','tierra'),('Nerys','viento','viento'),('Oriel','rayo','rayo'),('Lucan','agua','agua'),('Winifred','fuego','fuego')]
ys=[150+i*76 for i in range(8)]
def col(a): return GOLD if a else (170,146,124)
def pair(x,y1,y2,x2,win,g):
    m=(y1+y2)/2
    for y in(y1,y2): L([(x,y),(x2,y),(x2,m)],col(False),4)
    if g is not None: L([(x,win),(x2,win),(x2,m)],g,7)
    return m
q=[]
wins=[0,None,4,6]; cs=[GOLD,None,(110,180,160),(70,130,200)]
for k in range(4):
    y1,y2=ys[2*k],ys[2*k+1]; m=pair(250,y1,y2,360,ys[wins[k]] if wins[k] is not None else 0,cs[k]); q.append(m)
s1=pair(360,q[0],q[1],600,q[0],GOLD); s2=pair(360,q[2],q[3],600,q[3],cs[3])
L([(600,s1),(760,s1),(760,(s1+s2)/2)],GOLD,7); L([(600,s2),(760,s2),(760,(s1+s2)/2)],cs[3],7)
for (n,e,k),y in zip(P,ys):
    d.rounded_rectangle([40*Z,(y-29)*Z,262*Z,(y+29)*Z],29*Z,fill=(255,250,236),outline=RED if n=='Lucan' else GOLD if n=='Tú' else (140,116,96),width=(4 if n in('Tú','Lucan') else 2)*Z)
    disc(70,y,19,E[k],INK,2); t(100,y-1 if not e else y-9,n,21); e and t(100,y+13,e,15,'',(110,90,78))
t(372,q[1]-26,'Ludo o Hedwig',18); t(372,q[1]+22,'cambia cada partida',15,'',(110,90,78))
t(372,q[2]-26,'Nerys',18); t(372,q[3]+26,'Lucan',18,c=RED); t(372,q[0]-26,'Tú',18)
t(612,s2+26,'Nerys se rinde por no\nhacerle daño. Él cree\nque ha ganado.',15,'',(90,70,60),'la')
t(776,(s1+s2)/2-24,'La final',28,c=RED); t(776,(s1+s2)/2+10,'Tú contra Lucan',20)
# notes on the right
N=[('1.er combate','Tibbot. Sirve para que le\ncojas el aire a la arena.'),('Semifinal','Ludo ataca sin parar; Hedwig\naguanta y espera tu fallo.'),('Final','Lucan: el más difícil,\ny pelea limpio. De momento.')]
for i,(a,b) in enumerate(N):
    y=130+i*200; d.rounded_rectangle([1090*Z,y*Z,1560*Z,(y+176)*Z],12*Z,fill=(255,250,236),outline=(140,116,96),width=2*Z); disc(1130,y+40,20,RED,RED); t(1130,y+39,str(i+1),22,c=(255,255,255),an='mm'); t(1164,y+40,a,25); t(1112,y+112,b,20,'')
# the scene
Y0=770; d.rectangle([0,Y0*Z,W*Z,H*Z],fill=(34,38,62))
t(40,Y0+40,'Lo que pasa si le ganas',32,c=(250,236,196))
def person(x,y,ang,rob,R=30,kneel=False,hair=(90,60,40)):
    def pt(u,v): a=math.radians(ang); return ((x+u*math.cos(a)-v*math.sin(a))*Z,(y+u*math.sin(a)+v*math.cos(a))*Z)
    d.ellipse([(x-R+5)*Z,(y-R+9)*Z,(x+R+5)*Z,(y+R+9)*Z],fill=(60,54,48))
    dk=tuple(int(c*.68) for c in rob)
    d.polygon([pt(-R*.75+R*.1,-R*.9),pt(R*.35,-R),pt(R*.5,0),pt(R*.35,R),pt(-R*.65,R*.9),pt(-R*1.05,0)],fill=rob,outline=INK,width=2*Z)
    for s in(-1,1): 
        a=pt(R*.25,s*R*.8); b=pt(R*1.15,s*R*.45); d.line([a,b],fill=INK,width=16*Z); d.line([a,b],fill=dk,width=12*Z); d.ellipse([b[0]-6*Z,b[1]-6*Z,b[0]+6*Z,b[1]+6*Z],fill=(232,190,150),outline=INK,width=Z)
    c=pt(0,0); r=R*.5*Z; d.ellipse([c[0]-r,c[1]-r,c[0]+r,c[1]+r],fill=hair,outline=INK,width=2*Z)
def arena(cx,cy,R,broken=False):
    disc(cx,cy,R+16,(110,104,100)); disc(cx,cy,R,(206,186,146))
    rnd=random.Random(cx)
    for _ in range(90):
        a=rnd.random()*6.28; r=rnd.random()**.5*(R-8); x,y=cx+r*math.cos(a),cy+r*math.sin(a); d.ellipse([(x-2)*Z,(y-1)*Z,(x+2)*Z,(y+2)*Z],fill=(184,162,122))
    if not broken: d.ellipse([(cx-R+7)*Z,(cy-R+7)*Z,(cx+R-7)*Z,(cy+R-7)*Z],outline=(150,200,240),width=5*Z)
    else:
        for a in range(0,360,40): d.arc([(cx-R+7)*Z,(cy-R+7)*Z,(cx+R-7)*Z,(cy+R-7)*Z],a+rnd.randint(0,12),a+22,fill=(150,200,240),width=5*Z)
R=176; cy=Y0+290; C=[250,800,1350]; US=(70,110,90); LU=(66,84,160); BL=(214,190,130)
arena(C[0],cy,R); person(C[0]-80,cy,180,US); person(C[0]+76,cy,180,LU,26,hair=BL)
for s in(-1,1): pass
arena(C[1],cy,R,True); person(C[1]-104,cy+10,0,US); person(C[1]+112,cy-6,180,LU,hair=BL)
def spear(x1,x2,y,hh,cut=1):
    d.polygon([(x1*Z,y*Z),((x1+58)*Z,(y-hh)*Z),(x2*Z,(y-hh*.45)*Z),(x2*Z,(y+hh*.45)*Z),((x1+58)*Z,(y+hh)*Z)],fill=(60,120,206),outline=(24,50,110),width=2*Z)
    d.polygon([((x1+16)*Z,y*Z),((x1+60)*Z,(y-hh*.5)*Z),(x2*Z,(y-hh*.16)*Z),(x2*Z,(y+hh*.16)*Z),((x1+60)*Z,(y+hh*.5)*Z)],fill=(170,216,250))
spear(C[1]-52,C[1]+70,cy,26)
arena(C[2],cy,R,True)
for x in(C[2]-92,C[2]+92):
    d.ellipse([(x-60)*Z,(cy-60)*Z,(x+60)*Z,(cy+60)*Z],outline=(150,104,20),width=13*Z); d.ellipse([(x-58)*Z,(cy-58)*Z,(x+58)*Z,(cy+58)*Z],outline=(250,212,96),width=9*Z)
    for k in range(12): a=k*math.pi/6; disc(x+54*math.cos(a),cy+54*math.sin(a),3,(255,250,220),(255,250,220),1)
person(C[2]-92,cy,0,US); person(C[2]+92,cy,180,LU,hair=BL)
for k,(x,y) in enumerate([(-4,-52),(10,-24),(-9,2),(6,30),(-3,56),(16,60),(-18,-34)]): d.ellipse([(C[2]+x-7)*Z,(cy+y-7)*Z,(C[2]+x+7)*Z,(cy+y+7)*Z],fill=(110,170,236),outline=(24,50,110),width=Z)
T=[('1. Hinca la rodilla','Todos aplauden. Te das la vuelta.'),('2. Rompe las reglas','«¡Tramposo! ¡Un pueblerino no puede!»\nSin campo de maná, ahora sí hace daño.'),('3. Dos aros de luz','Os separan, y el golpe se deshace en gotas.\nNadie ve quién ha sido.')]
for x,(a,b) in zip(C,T): t(x,cy+R+52,a,26,c=(250,212,96),an='mm'); t(x,cy+R+78,b,18,'',(226,226,240),'ma')
im.resize((W,H),Image.LANCZOS).save(sys.argv[1],quality=91)
