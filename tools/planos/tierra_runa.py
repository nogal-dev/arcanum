# The great rune under the city of earth, over its plan: python tools/planos/tierra_runa.py out.jpg
import math,os,subprocess,sys,tempfile
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops,ImageEnhance
t=os.path.join(tempfile.gettempdir(),'tierra-runa.png'); subprocess.run([sys.executable,'tools/planos/zonas/tierra.py',t],env={**os.environ,'CLEAN':'1'},check=True)
p=Image.open(t).convert('RGB'); os.remove(t); S=8; p=p.crop((0,0,p.width,202*S)); W,H=p.size
p=ImageChops.multiply(ImageEnhance.Color(p).enhance(.6),Image.new('RGB',p.size,(120,112,140)))
F=lambda z:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z); BX,BY=105,118; glow=Image.new('RGB',p.size); g=ImageDraw.Draw(glow); d=ImageDraw.Draw(p)
E3=lambda u,v,k=1:((BX+u*88*k)*S,(BY+v*76*k)*S)
def ley(q):
    for o,c,w in((-9,(96,80,200),16),(6,(130,130,240),11),(0,(190,215,255),4)): d.line([(x,y+o) for x,y in q],fill=c,width=w,joint='curve')
    g.line(q,fill=(50,46,130),width=70)
def curve(y0,y1,a,f): return [(x,y0+(y1-y0)*x/W+a*math.sin(x/W*f)) for x in range(-20,W+40,20)]
ley(curve(20*S,176*S,60,5)); ley(curve(188*S,60*S,50,4))
def gold(q,w):
    g.line(q,fill=(120,76,12),width=w+44)
    for c,ww in(((92,54,14),w+10),((238,178,54),w),((255,238,170),w*.32)): d.line(q,fill=c,width=int(ww),joint='curve')
    for x,y in(q[0],q[-1]): d.ellipse([x-w/2,y-w/2,x+w/2,y+w/2],fill=(238,178,54))
ring=lambda k:[E3(math.cos(i*math.tau/120),math.sin(i*math.tau/120),k) for i in range(122)]
gold(ring(1),30); gold(ring(.87),10)
for l in([(0,5),(5,0),(10,5)],[(2,3),(2,10),(8,10),(8,3)]): gold([E3((x-5)/8.2,(y-5)/8.2) for x,y in l],26)
p=ImageChops.screen(p,glow.filter(ImageFilter.GaussianBlur(26))); d=ImageDraw.Draw(p)
im=Image.new('RGB',(W+900,H+150),(252,244,228)); im.paste(p,(40,100)); d=ImageDraw.Draw(im); d.rectangle([40,100,40+W,100+H],outline=(66,48,38),width=6); INK=(44,34,30); d.text((40,18),'La runa bajo la montaña',font=F(52),fill=INK)
X=W+100; Y=110
d.rounded_rectangle([X,Y,X+190,Y+190],26,fill=(226,220,236),outline=(120,100,160),width=5)
for l in([(0,5),(5,0),(10,5)],[(2,3),(2,10),(8,10),(8,3)]):
    q=[(X+38+a*11.4,Y+38+b*11.4) for a,b in l]; d.line(q,fill=(92,66,150),width=14,joint='curve'); [d.ellipse([a-7,b-7,a+7,b+7],fill=(92,66,150)) for a,b in q]
d.text((X+220,Y+12),'Regreso',font=F(50),fill=INK); d.multiline_text((X+220,Y+84),'La misma runa que tú\npones en un hechizo',font=F(31),fill=(96,80,66),spacing=6); Y+=250
for c,a,b in(((238,178,54),'La runa','La tallaron los primeros enanos y la\nrellenaron con la propia veta. Lo que\nsale de la montaña, regresa'),((130,130,240),'Las líneas ley','Los caminos del maná por el continente.\nAquí se cruzan dos, y por eso está aquí'),((160,120,96),'Las chimeneas','Están justo encima del anillo. Si las\nunes en el mapa, lo ves'),((166,28,34),'Lo que no se pica','Los trazos. Si alguien rompe uno, la\nveta deja de crecer')):
    d.ellipse([X,Y+4,X+44,Y+48],fill=c,outline=INK,width=3); d.text((X+66,Y-4),a,font=F(38),fill=INK); d.multiline_text((X+66,Y+48),b,font=F(30),fill=(96,80,66),spacing=6); Y+=218
im.save(sys.argv[1],quality=90); print(im.size)
