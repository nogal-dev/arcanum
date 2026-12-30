# The Aro at night from right above, clean, to draw on: python tools/planos/colegio_aro_arriba.py out.png
import sys,math
from PIL import Image,ImageDraw,ImageFont
Z=2; W,H=1700,1400; INK=(48,36,34); F=lambda z,b='b': ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',z*Z)
im=Image.new('RGB',(W*Z,H*Z),(150,164,176)); d=ImageDraw.Draw(im); cx,cy=850,680; K=1.2
def circ(r,f,o=INK,w=2,x=cx,y=cy): d.ellipse([(x-r)*Z,(y-r)*Z,(x+r)*Z,(y+r)*Z],fill=f,outline=o,width=w*Z)
circ(590,(198,190,170),(160,152,134))                       # the yard
Ro,Ri,A,B,E=474*K,404*K,400*K,196*K,38*K
circ(A,(122,150,202),w=3); circ(B,(198,190,170),w=3)       # the ring that lies down, and the yard through its hole
for a in range(0,360,30): u=math.radians(a+15); d.line([((cx+B*math.cos(u))*Z,(cy+B*math.sin(u))*Z),((cx+A*math.cos(u))*Z,(cy+A*math.sin(u))*Z)],fill=(100,126,178),width=2*Z)
for r in(B*.8,B*.66): circ(r,None,(88,176,214),3)
for a in range(0,360,20): u=math.radians(a); d.line([((cx+B*.68*math.cos(u))*Z,(cy+B*.68*math.sin(u))*Z),((cx+B*.78*math.cos(u+.08))*Z,(cy+B*.78*math.sin(u+.08))*Z)],fill=(88,176,214),width=3*Z)
o=im.copy(); q=ImageDraw.Draw(o); q.rectangle([(cx-Ro)*Z,(cy-E)*Z,(cx+Ro)*Z,(cy+E)*Z],fill=(234,224,200)); im=Image.blend(im,o,.62); d=ImageDraw.Draw(im)
for s in(-1,1): d.rectangle(sorted([(cx+s*Ro)*Z,(cx+s*Ri)*Z])[:1]+[(cy-E)*Z]+sorted([(cx+s*Ro)*Z,(cx+s*Ri)*Z])[1:]+[(cy+E)*Z],fill=(234,224,200))
d.rectangle([(cx-Ro)*Z,(cy-E)*Z,(cx+Ro)*Z,(cy+E)*Z],outline=INK,width=3*Z)
d.rectangle([(cx-40)*Z,(cy-32)*Z,(cx+40)*Z,(cy+32)*Z],fill=(168,72,56),outline=INK,width=2*Z); d.line([((cx-40)*Z,cy*Z),((cx+40)*Z,cy*Z)],fill=INK,width=2*Z)
T=lambda x,y,t,z=22,b='b',an='lm': d.text((x*Z,y*Z),t,font=F(z,b),fill=INK,anchor=an)
T(30,42,'El Aro de noche, visto desde arriba',34)
def lab(x,y,X,Y,t,an): d.line([(x*Z,y*Z),(X*Z,Y*Z)],fill=INK,width=2*Z); d.ellipse([(X-5)*Z,(Y-5)*Z,(X+5)*Z,(Y+5)*Z],fill=INK); T(x+(8 if an=='lm' else -8),y,t,21,an=an)
lab(1290,120,cx+300,cy-330,'el tumbado (gira de día)','lm'); lab(1450,430,cx+525,cy-30,'el que está de pie','lm')
T(cx,cy-88,'casa del Gran Maestro,',18,an='mm'); T(cx,cy-64,'arriba del todo',18,an='mm'); T(cx,cy+76,'las runas, abajo,',18,an='mm'); T(cx,cy+100,'en el suelo',18,an='mm')
# the same, from the front, small
x,y=1520,1235; d.rectangle([(x-150)*Z,(y-150)*Z,(x+150)*Z,(y+130)*Z],fill=(186,206,220),outline=INK,width=2*Z); d.rectangle([(x-148)*Z,(y+92)*Z,(x+148)*Z,(y+128)*Z],fill=(126,96,70))
circ(110,(234,224,200),x=x,y=y); circ(94,(186,206,220),x=x,y=y); d.rectangle([(x-92)*Z,(y-8)*Z,(x+92)*Z,(y+8)*Z],fill=(122,150,202),outline=INK,width=2*Z)
d.rectangle([(x-9)*Z,(y-124)*Z,(x+9)*Z,(y-109)*Z],fill=(168,72,56),outline=INK,width=Z); T(x,y-172,'lo mismo, de frente',21,an='mm')
im.resize((W,H),Image.LANCZOS).save(sys.argv[1])
