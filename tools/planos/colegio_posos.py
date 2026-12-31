# The house of dregs cut in half, with what it hides: python tools/planos/colegio_posos.py out.jpg
import sys,math,random
from PIL import Image,ImageDraw,ImageFont,ImageFilter
Z=2; W,H=1640,1180; INK=(48,36,34); F=lambda n,b='b': ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',n*Z); rnd=random.Random(3)
EL=[(222,92,46),(74,140,200),(140,104,66),(190,222,216),(150,156,168),(92,160,70),(170,214,236),(236,206,74),(222,218,222),(222,190,118)]
im=Image.new('RGB',(W*Z,H*Z),(251,244,226)); d=ImageDraw.Draw(im); S=lambda *p:[v*Z for v in p]
def box(a,b,c,e,f,o=INK,w=3): d.rectangle(S(a,b,c,e),fill=f,outline=o,width=w*Z)
def poly(p,f,o=INK,w=3): d.polygon([(x*Z,y*Z) for x,y in p],fill=f,outline=o,width=w*Z)
def line(p,f,w): d.line([(x*Z,y*Z) for x,y in p],fill=f,width=w*Z,joint='curve')
def disc(x,y,r,f,o=INK,w=3): d.ellipse(S(x-r,y-r,x+r,y+r),fill=f,outline=o,width=w*Z)
d.text(S(40,18),'La casa de los posos, por dentro',font=F(40),fill=INK)
X0,Y0,X1,Y1=40,90,1000,1140; box(X0,Y0,X1,Y1,(176,204,222)); box(X0,300,X1,Y1,(126,96,70)); box(X0,290,X1,310,(134,160,86),(134,160,86))
rooms=[(230,330,810,520),(230,560,810,760),(150,800,890,1110)]          # the sieve, the ten keys, the bottom
for r in rooms: box(*r,(232,220,192))
poly([(330,290),(330,190),(520,120),(710,190),(710,290)],(214,198,166)); box(560,96,600,150,(150,84,58)); poly([(330,190),(520,120),(710,190)],(150,84,58)); box(480,220,560,290,(250,204,110))
for i in range(3): disc(592+i*17,112-i*3,8+i*2,(236,238,236),(200,204,204),1)
box(484,290,556,330,(232,220,192),(232,220,192),1); line([(484,290),(484,330)],INK,3); line([(556,290),(556,330)],INK,3)          # the shaft down
# a cart with what went wrong
box(130,248,210,276,(140,96,62)); [disc(x,282,11,(96,66,48)) for x in(148,192)]; [disc(142+i*14,242-(i%2)*8,9,EL[i]) for i in range(5)]
# the sieve: turning drums
for i in range(4):
    x=310+i*140; disc(x,430,48,(150,144,130)); disc(x,430,36,(196,188,168)); a0=i*.4
    for k in range(6): a=a0+k*1.047; line([(x,430),(x+36*math.cos(a),430+36*math.sin(a))],(110,102,90),4)
    disc(x,430,9,(96,88,80)); [disc(x+rnd.uniform(-26,26),430+rnd.uniform(-26,26),4,rnd.choice(EL),None,0) for _ in range(7)]
# the ten keys
for i in range(10):
    x=262+i*57; line([(x,520),(x,640)],INK,22); line([(x,520),(x,640)],EL[i],15); disc(x,640,20,(120,92,64)); [line([(x-14*math.cos(a),640-14*math.sin(a)),(x+14*math.cos(a),640+14*math.sin(a))],(230,206,160),4) for a in(.4,1.97)]
    line([(x,662),(x,730)],EL[i],9); box(x-20,722,x+20,752,EL[i])
box(484,760,556,800,(232,220,192),(232,220,192),1); line([(484,760),(484,800)],INK,3); line([(556,760),(556,800)],INK,3)
# the bottom: the pool, what lives in it, and the pipe that is on no plan
dark=Image.new('RGB',im.size,(20,16,30)); m=Image.new('L',im.size); ImageDraw.Draw(m).rectangle(S(153,803,887,1107),fill=120); im.paste(dark,(0,0),m); d=ImageDraw.Draw(im)
line([(152,820),(152,1108)],INK,3)
box(153,985,887,1107,(44,38,62),None,0)
for i in range(170):
    x,y=rnd.uniform(160,838),rnd.uniform(990,1100); c=rnd.choice(EL); line([(x,y),(x+rnd.uniform(14,46),y+rnd.uniform(-4,4))],tuple(int(v*.55+20) for v in c),3)
g=Image.new('L',im.size); e=ImageDraw.Draw(g); [e.ellipse(S(400+i*30,930-60*math.sin(i*.42),500+i*30,1040),fill=190) for i in range(8)]; g=g.filter(ImageFilter.GaussianBlur(14*Z)); im.paste((30,24,44),(0,0),g); d=ImageDraw.Draw(im)
for i in range(10): a=i*.7; disc(520+90*math.cos(a)*(.5+i/20),945+34*math.sin(a),4+i%3,EL[i],None,0)
line([(1000,850),(840,850),(840,985)],INK,40); line([(1000,850),(840,850),(840,985)],(74,66,80),30); line([(840,900),(840,990)],(26,20,34),16)
d.text(S(985,816),'viene del Aro',font=F(20),fill=(250,240,220),anchor='rm')
box(X0,Y0,X1,Y1,None); 
def num(n,x,y): disc(x,y,20,(158,34,34),(255,248,232),3); d.text(S(x,y),str(n),font=F(24),fill='white',anchor='mm')
N=[('Los carros','Botellas, papeles y hechizos a medias.\nDel Colegio viene uno cada día.',232,250),('La criba','Tambores que giran. Con tu magia los paras\no los empujas, y cruzas por dentro.',255,360),
 ('Las diez llaves','Cada resto tiene que salir por el suyo.\nSe ve de frente: los colores llegan mezclados\ny tú abres y cierras.',255,590),('El fondo','Lo que no se deja separar cae aquí.\nLleva años juntándose.',190,850),('El Poso','Todo lo que ha salido mal en el Colegio,\nen una sola cosa.',700,945),
 ('El tubo de más','En el plano hay diez. Este baja negro,\ny ningún alumno hace magia oscura.',800,820)]
y=100
for i,(t,s,x,yy) in enumerate(N): num(i+1,x,yy); num(i+1,1058,y+22); d.text(S(1094,y),t,font=F(30),fill=INK); d.multiline_text(S(1094,y+42),s,font=F(22,''),fill=(92,74,64),spacing=6*Z); y+=100+30*s.count('\n')+42
im.resize((W,H),Image.LANCZOS).save(sys.argv[1],quality=90)
