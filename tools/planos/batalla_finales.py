"""The battlefield's quest: the rings in the wall of a ditch, the night of the water and the field after each ending: python tools/planos/batalla_finales.py docs/zonas/batalla-finales.jpg"""
import sys,os,math,random; from concurrent.futures import ProcessPoolExecutor
ROOT=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,os.path.join(ROOT,'zonas'))
import batalla as B; from batalla_sello import fog
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
from trazos import S,mix,sm
F=lambda z:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z); INK=(44,34,30); SOFT=(96,80,66); BOX=(18,6,250,262)
FOG=[[(114,196,46),(60,196,40),(114,140,34),(114,256,40),(170,180,38),(176,232,36),(70,140,30),(80,240,30),(150,136,34),(184,160,22),(190,196,24),(198,224,16),(214,214,14),(220,198,15),(220,182,13)]]
def view(k):
    m=B.draw(end=k); m=fog(m,FOG,(0,0,B.W,B.H),3,[B.DITCH],[B.to(a,10) for a in range(0,360,20)]) if k=='all' else m; c=m.crop([v*S for v in BOX]); return c.resize((780,int(780*c.height/c.width)),Image.LANCZOS)
def night(im):                                                             # the water halfway: the palm full, two of the four ditches left to do
    z=780/(BOX[2]-BOX[0]); at=lambda p:((p[0]-BOX[0])*z,(p[1]-BOX[1])*z)
    im=ImageChops.multiply(im,Image.new('RGB',im.size,(104,114,164))); g=Image.new('RGB',im.size); e=ImageDraw.Draw(g)
    e.line([at(p) for p in B.DITCH[:6]+B.CUT],fill=(70,170,230),width=14,joint='curve'); [e.line([at(B.to(a,16)),at(B.to(a,r))],fill=(60,150,220),width=16) for a,r,_ in B.FINGERS[2:]]; im=ImageChops.screen(im,g.filter(ImageFilter.GaussianBlur(12))); d=ImageDraw.Draw(im)
    for i,p in enumerate([(190,24),(186,190),(133,210)]+[B.to(a,r+9) for a,r,_ in B.FINGERS[::-1][:3]]+[(140,234),(172,258)]):
        x,y=at(p); d.ellipse([x-19,y-19,x+19,y+19],fill=(166,28,36),outline=(255,255,255),width=3); b=d.textbbox((0,0),str(i+1),font=F(24)); d.text((x-(b[0]+b[2])/2,y-(b[1]+b[3])/2),str(i+1),font=F(24),fill='white')
    return im
def crack(w=2420,h=900):                                                   # from inside: a wall of earth, and rings that are too even
    r=random.Random(5); im=Image.new('RGB',(w,h)); d=ImageDraw.Draw(im)
    for y in range(h): d.line([0,y,w,y],fill=mix((150,112,80),(70,50,44),y/h))
    for _ in range(420): x,y=r.uniform(0,w),r.uniform(90,h); u=r.uniform(3,16); d.ellipse([x-u,y-u*.7,x+u,y+u*.7],fill=mix(im.getpixel((int(x),int(y))),r.choice(((40,28,26),(206,168,122))),.22))
    lay=Image.new('L',(w,h)); e=ImageDraw.Draw(lay); hi=Image.new('L',(w,h)); f=ImageDraw.Draw(hi); lo=Image.new('L',(w,h)); o=ImageDraw.Draw(lo); x0=-90; i=0
    while x0<w+160:                                                        # thick rings, side by side, like those of an earthworm, pressed into the earth
        wd=r.uniform(112,158); z=lambda y,x=x0:x+70*math.sin((y-60)/h*math.pi)+6*math.sin(y*.017+i)+4*math.sin(y*.041+i*2); q=[(z(y),y) for y in range(40,h+20,12)]
        e.line(q,fill=255,width=26,joint='curve'); f.line([(x+25,y) for x,y in q],fill=165,width=9,joint='curve'); o.line([(x+wd*.52,y) for x,y in q],fill=70,width=6,joint='curve'); o.line([(x+wd-30,y) for x,y in q],fill=110,width=40,joint='curve'); x0+=wd; i+=1
    im.paste((60,42,38),(0,0),lo.filter(ImageFilter.GaussianBlur(14)).point(lambda v:int(v*.75)))
    worn=Image.new('L',(w,h),255); q=ImageDraw.Draw(worn); [q.ellipse([x-u*1.6,y-u,x+u*1.6,y+u],fill=r.choice((0,90))) for x,y,u in [(r.choice((r.uniform(0,420),r.uniform(1900,w),r.uniform(0,w))),r.uniform(60,h),r.uniform(20,70)) for _ in range(44)]]; worn=worn.filter(ImageFilter.GaussianBlur(26))
    im.paste((52,36,34),(0,0),ImageChops.multiply(lay.filter(ImageFilter.GaussianBlur(1.5)),worn)); im.paste((196,152,110),(0,0),ImageChops.multiply(hi.filter(ImageFilter.GaussianBlur(1.5)),worn)); d=ImageDraw.Draw(im)
    top=[(x,84+14*math.sin(x*.011)+9*math.sin(x*.037)) for x in range(0,w+20,20)]; d.polygon([(0,0)]+top+[(w,0)],fill=(150,186,200)); d.polygon(top+[(x,y+30) for x,y in top[::-1]],fill=(112,136,72)); d.line(top,fill=(48,58,34),width=6)
    for _ in range(170): x=r.uniform(0,w); y=84+14*math.sin(x*.011)+9*math.sin(x*.037); u=r.uniform(14,44); d.line([(x,y+4),(x+r.uniform(-9,9),y-u)],fill=r.choice(((214,178,84),(186,146,64),(96,122,62))),width=5)
    for _ in range(30): x=r.uniform(0,w); p=sm([(x+r.uniform(-14,14)*i,112+i*r.uniform(14,26)) for i in range(5)],5); d.line(p,fill=(72,50,40),width=5,joint='curve')
    q=Image.new('L',(w,h)); ImageDraw.Draw(q).rectangle([0,h-130,w,h],fill=220); im.paste((36,24,28),(0,0),q.filter(ImageFilter.GaussianBlur(60))); d=ImageDraw.Draw(im); d.polygon([(0,h)]+[(x,h-54-12*math.sin(x*.013)) for x in range(0,w+20,20)]+[(w,h)],fill=(74,54,46)); d.line([(x,h-54-12*math.sin(x*.013)) for x in range(0,w+20,20)],fill=(34,24,24),width=6)
    fold=os.path.join(ROOT,'..','..','godot','assets','people','whole'); n=[x for x in sorted(os.listdir(fold)) if x=='mage-blue.webp']; 
    if n: g=Image.open(os.path.join(fold,n[0])).convert('RGBA'); g=g.crop(g.getbbox()); g=g.resize((int(g.width*236/g.height),236),Image.LANCZOS); im.paste(g,(760,h-286),g)
    q=Image.new('L',(w,h),120); ImageDraw.Draw(q).ellipse([-60,-160,w+60,h+120],fill=0); im.paste((24,14,20),(0,0),q.filter(ImageFilter.GaussianBlur(110))); return im
if __name__=='__main__':
    with ProcessPoolExecutor(6) as ex: a=ex.map(view,['night','lake','relit','lied','all','told']); dark,lake,relit,lied,every,told=a
    ch=lake.height; W,H=2500,150+900+110+2*(ch+150)-20; im=Image.new('RGB',(W,H),(251,245,228)); d=ImageDraw.Draw(im); d.text((40,24),'Lo que no se apaga',font=F(50),fill=INK)
    d.text((40,96),'La pared de una de las zanjas, de frente. Todos dicen que la cavaron así',font=F(32),fill=INK); im.paste(crack(),(40,150)); d.rectangle([40,150,2460,1050],outline=(66,48,38),width=5)
    for i,(c,t,s) in enumerate(((night(dark),'La noche del agua','1 compuerta, 2 campo, 3 hueco, 4 a 7 zanjas, 8 salida'),(lake,'Llevas el agua','La capilla en un islote, y todo sembrado (bueno para todos)'),(relit,'Encendidos, y le cuentas por qué','Torunn se queda con lo poco que tiene'),(lied,'Encendidos, y le mientes','Se va. La granja se cae sola'),(every,'Los apagas todos y ya','Una gran cosecha. Semanas después, la casa vacía'),(told,'La denuncias a las torres','Echan a Torunn y a Eirik, y queman la casa'))):
        x,y=40+(i%3)*820,1090+(i//3)*(ch+150); d.text((x,y),t,font=F(34),fill=INK); d.text((x,y+44),s,font=F(25),fill=SOFT); im.paste(c,(x,y+84)); d.rectangle([x,y+84,x+780,y+84+ch],outline=(66,48,38),width=5)
    im.save(sys.argv[1],quality=86); print(im.size)
