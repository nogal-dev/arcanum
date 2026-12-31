# The Circle's secret: the two ziggurats are an hourglass, and there is a small one in two halves: python tools/planos/circulo_reloj.py out.jpg
import sys,math,random
from PIL import Image,ImageDraw,ImageFont
Z=2; W,H=1800,1290; L=(240,228,220); DIM=(190,172,166); GOLD=(244,196,92); EMB=(240,132,62); GL=(168,206,222); ASH=(176,160,152)
im=Image.new('RGB',(W*Z,H*Z),(28,20,26)); d=ImageDraw.Draw(im); F=lambda z,b='': ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',int(z*Z)); g=random.Random(5)
def r(x,y,X,Y,f,o,w=2,k=12): d.rounded_rectangle([x*Z,y*Z,X*Z,Y*Z],k*Z,fill=f,outline=o,width=w*Z)
def t(x,y,s,z=20,b='',c=L,an='lm'): d.multiline_text((x*Z,y*Z),s,font=F(z,b),fill=c,anchor=an,spacing=5*Z)
def wrap(s,px,z,b=''):
    o=['']
    for w in s.split():
        if d.textlength((o[-1]+' '+w).strip(),font=F(z,b))<=px*Z: o[-1]=(o[-1]+' '+w).strip()
        else: o.append(w)
    return '\n'.join(o)
def bulb(cx,cy,w,h,up):  # one bulb's outline, from the neck (cy) to its cap; up=-1 above, 1 below
    p=[]
    for i in range(41):
        k=i/40; half=w*(.06+.94*math.sin(min(1,k*1.25)*math.pi/2)**1.6); p.append((half,k*h))
    return [((cx-a)*Z,(cy+up*b)*Z) for a,b in p]+[((cx+a)*Z,(cy+up*b)*Z) for a,b in p[::-1]]
def glass(cx,cy,w,h,top=True,bot=True,ft=.5,fb=.4,line=3,cap=GOLD,fall=0):
    for on,up,f in((top,-1,ft),(bot,1,fb)):
        if not on: continue
        p=bulb(cx,cy,w,h,up); n=len(p)//2; d.polygon(p,fill=(52,58,70))
        m=int(f*n)
        q=(p[:m]+p[len(p)-m:]) if up<0 else (p[n-m:n]+p[n:n+m])
        if len(q)>2: d.polygon(q,fill=ASH)
        d.line(p+[p[0]],fill=GL,width=line*Z,joint='curve'); y=cy+up*h; r(cx-w-6,min(y,y+up*9),cx+w+6,max(y,y+up*9),cap,(90,60,20),1,3)
    for i in range(fall): a=g.uniform(-3,3); d.ellipse([(cx+a-1.6)*Z,(cy+i*h*.5/fall-1.6)*Z,(cx+a+1.6)*Z,(cy+i*h*.5/fall+1.6)*Z],fill=EMB)
t(W/2,50,'El reloj de ceniza',42,'b',an='mm'); t(W/2,96,'Los dos zigurats, punta con punta, son un reloj de arena. Casi nadie se ha dado cuenta.',23,'',DIM,'mm')
src=Image.open('docs/zonas/circulo-zigurats.jpg'); k=src.width/2212; c=src.crop([int(v*k) for v in(140,590,1040,1530)]); c=c.resize((700*Z,731*Z),Image.LANCZOS)
im.paste(c,(30*Z,130*Z)); r(30,130,730,861,None,(120,86,80),3,2)
cx,cy=30+(590-140)*700/900,130+(1037-590)*731/940
for up in(-1,1):
    p=bulb(cx,cy,305,335,up); d.line(p,fill=(20,14,18),width=11*Z,joint='curve'); d.line(p,fill=GOLD,width=6*Z,joint='curve')
S=[('1','Del fondo del lago','Un muerto te pregunta cuántos granos quedan. Es el primer aprendiz, y sigue abajo, con media ampolla entre las manos. Bajas en la burbuja, con una piedra de lastre.','La mitad de abajo'),
('2','De qué es la ceniza','Cada grano es un día de vida de alguien. El hermano empezó con sus propios alumnos. Noctis no inventó a los que pagan: lo copió.','Oír a los muertos: una pregunta a cada uno'),
('3','El agua que cansa','En la ciudad de la arena, los nobles venden el agua por tiempo, y lo miden con la otra mitad. Quien hace cola en ese pozo envejece antes, y nadie sabe por qué.','La mitad de arriba'),
('4','Darle la vuelta','Lo levantas delante de los zigurats, lo giras, y la ceniza de la cueva sube. Ves su último día: quería vivir hasta que su hermana viniera a buscarlo. Nunca le escribió.','El reloj entero, y el verso del daño')]
for i,(n,a,b,p) in enumerate(S):
    y=130+i*185; r(750,y,W-30,y+176,(52,36,42),(120,76,70)); X,Y=830,y+88
    if n=='2':
        for j in range(120): q=g.uniform(0,6.3); s=g.uniform(0,44); d.ellipse([(X+s*math.cos(q)-2)*Z,(Y+s*math.sin(q)*.8-2)*Z,(X+s*math.cos(q)+2)*Z,(Y+s*math.sin(q)*.8+2)*Z],fill=g.choice([ASH,(120,108,104),EMB]))
        t(X,Y,'?',50,'b',(255,240,220),'mm')
    else: glass(X,Y-(34 if n=='1' else -34 if n=='3' else 0),36,62,n!='1',n!='3',.82 if n=='4' else .6,.18 if n=='4' else .45,3,GOLD,0 if n!='4' else 8)
    t(910,y+30,f'{n}. {a}',25,'b',GOLD); t(910,y+88,wrap(b,W-30-910-24,20.5),20.5); t(910,y+150,p,21,'b',(255,150,110))
y=884; t(30,y+18,'Lo que hacen',28,'b')
for i,(a,b,q) in enumerate((('La mitad de abajo','Un tercio de cada golpe te llega poco a poco, como arena. Si derrotas a alguien antes de que caiga, se te perdona.',(0,1)),('La mitad de arriba','Cada enemigo que derrotas adelanta un segundo todas tus esperas.',(1,0)),('El reloj entero','Lo de las dos y, si lo giras, tres segundos en que la ceniza sube: lo que te golpea te cura.',(1,1)))):
    x=30+i*585; r(x,y+46,x+570,y+206,(52,36,42),EMB if i==2 else (120,76,70),3 if i==2 else 2); glass(x+62,y+126+(-28 if q==(0,1) else 28 if q==(1,0) else 0),30,56,q[0],q[1],.6,.45)
    t(x+126,y+76,a,23,'b',GOLD); t(x+126,y+140,wrap(b,424,20),20)
y=1112; r(30,y,W-30,H-24,(44,52,62),(130,146,160),3); t(60,y+34,'Y los brazaletes, aparte',26,'b')
t(60,y+96,wrap('Ya no son premio del Círculo. Están en el mundo, la estatua del patio y la casa de la montaña, y los coge quien sepa dónde mirar, sea de donde sea. En el Colegio te lo cuentan; si ya lo sabes de otra partida, vas y ya está. Con el reloj pasa lo mismo: nadie comprueba que hayas ido a las lecciones.',W-120,22),22)
im.resize((W,H),Image.LANCZOS).save(sys.argv[1],quality=91)
