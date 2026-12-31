# The verse of four runes under the city of earth, over its plan: python tools/planos/tierra_runa.py out.jpg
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
gold(ring(1),30); gold(ring(.9),9)
# four runes in the ring, read as the sun goes round; the signs are those of versos_runicos.py
V=((-1,-1,'Lejos','Lejanía',[[(0,9),(10,9)],[(5,9),(5,0)],[(2,3),(5,0),(8,3)]]),(1,-1,'Pie','Paso',[[(2,0),(2,10),(9,10)],[(2,5),(7,5)]]),(1,1,'Casa','Regreso',[[(0,5),(5,0),(10,5)],[(2,3),(2,10),(8,10),(8,3)]]),(-1,1,'Hermano','Géminis',[[(2,0),(2,10)],[(8,0),(8,10)],[(2,3),(8,7)],[(2,7),(8,3)]]))
for a,b,_,_,l in V:
    x,y=E3(a*.69,b*.69); r=19*S; d.ellipse([x-r-9,y-r-9,x+r+9,y+r+9],fill=(92,54,14)); d.ellipse([x-r,y-r,x+r,y+r],fill=(48,38,42),outline=(238,178,54),width=20); g.ellipse([x-r,y-r,x+r,y+r],outline=(120,76,12),width=60)
    for q in l: gold([(x+(u-5)*.17*r*.72,y+(v-5)*.17*r*.72) for u,v in q],19)
p=ImageChops.screen(p,glow.filter(ImageFilter.GaussianBlur(26))); d=ImageDraw.Draw(p)
im=Image.new('RGB',(W+900,H+150),(252,244,228)); im.paste(p,(40,100)); d=ImageDraw.Draw(im); d.rectangle([40,100,40+W,100+H],outline=(66,48,38),width=6); INK=(44,34,30); d.text((40,18),'El verso bajo la montaña',font=F(52),fill=INK)
X=W+100; Y=104
for i,(_,_,w,n,l) in enumerate(V):
    x=X+i*184; d.rounded_rectangle([x,Y,x+150,Y+150],24,fill=(226,220,236),outline=(120,100,160),width=5)
    for q in l: q=[(x+32+a*8.6,Y+32+b*8.6) for a,b in q]; d.line(q,fill=(92,66,150),width=12,joint='curve'); [d.ellipse([a-6,b-6,a+6,b+6],fill=(92,66,150)) for a,b in q]
    d.text((x+75,Y+176),w,font=F(33),fill=(150,34,34),anchor='mm'); d.text((x+75,Y+212),n,font=F(25),fill=(96,80,66),anchor='mm')
Y+=262; d.multiline_text((X,Y),'«Lo que va lejos vuelve por su pie\na casa, y trae un hermano.»',font=ImageFont.truetype('C:/Windows/Fonts/segoeuiz.ttf',42),fill=INK,spacing=8); Y+=160
for c,a,b in(((238,178,54),'El anillo','Lo tallaron los primeros enanos y lo\nrellenaron con la propia veta. Lo que\nsacan de la montaña vuelve, y crece'),((130,130,240),'Las líneas ley','Aquí se cruzan dos. De ahí sale el maná'),((160,120,96),'Las chimeneas','Están encima del anillo. Si las unes en\nel mapa, lo ves'),((166,28,34),'Lo que no se pica','Las cuatro runas. Si alguien rompe una,\nel verso se calla y la veta no crece'),((92,66,150),'También es tuyo','Si juntas las cuatro, lo puedes llevar\nen tus hechizos')):
    d.ellipse([X,Y+4,X+44,Y+48],fill=c,outline=INK,width=3); d.text((X+66,Y-4),a,font=F(38),fill=INK); d.multiline_text((X+66,Y+48),b,font=F(30),fill=(96,80,66),spacing=6); Y+=118+38*b.count('\n')+20
im.save(sys.argv[1],quality=90); print(im.size)
