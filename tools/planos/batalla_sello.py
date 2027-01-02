"""What holds the dark in the battlefield, in pictures: it stops at the water, the stones of the chapel, and the harvest without anybody: python tools/planos/batalla_sello.py docs/zonas/batalla-sello.jpg"""
import sys,os,math,random
ROOT=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,ROOT); sys.path.insert(0,os.path.join(ROOT,'zonas'))
import batalla as B, numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
from trazos import S,mix,sm
F=lambda z:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z); INK=(44,34,30); SOFT=(96,80,66); EDGE=(66,48,38)
def fog(m,lots,box,seed=1,water=(),keep=None):                             # the dark over a picture of the plan (box in squares): lumps (x,y,r) with a rolling edge, never over the water nor beyond it
    x0,y0,x1,y1=box; w,h=m.size; k=w/(x1-x0); r=random.Random(seed); at=lambda x,y:((x-x0)*k,(y-y0)*k)
    im=ImageChops.multiply(m,Image.new('RGB',m.size,(108,114,160))); a=Image.new('L',m.size); d=ImageDraw.Draw(a)
    for lot in lots:
        for x,y,q in lot:
            d.ellipse([*at(x-q,y-q*.9),*at(x+q,y+q*.9)],fill=255)
            for i in range(26): t=i/26*6.283; u=q*r.uniform(.84,1.05); v=q*r.uniform(.1,.24); d.ellipse([*at(x+u*math.cos(t)-v,y+u*.9*math.sin(t)-v),*at(x+u*math.cos(t)+v,y+u*.9*math.sin(t)+v)],fill=255)
    for l in water: d.line([at(*p) for p in sm(l)],fill=0,width=int(k*3.6),joint='curve')
    if keep: d.polygon([at(*p) for p in keep],fill=0)
    rim=ImageChops.subtract(a,a.filter(ImageFilter.GaussianBlur(k*1.1))).point(lambda v:min(255,v*2)); im.paste((16,9,26),(0,0),a.filter(ImageFilter.GaussianBlur(k*.3)).point(lambda v:int(v*.86)))
    sw=Image.new('L',m.size); e=ImageDraw.Draw(sw)
    for lot in lots:
        for x,y,q in lot:
            for _ in range(int(q*.5)): t,u=r.uniform(0,6.28),q*r.uniform(.1,.8); cx,cy=x+u*math.cos(t),y+u*.9*math.sin(t); z=r.uniform(1.2,3.4); e.arc([*at(cx-z,cy-z*.7),*at(cx+z,cy+z*.7)],r.randint(0,360),r.randint(360,560),fill=95,width=max(2,int(k*.35)))
    im.paste((74,48,104),(0,0),ImageChops.multiply(sw,a)); im.paste((126,88,170),(0,0),rim); return im
def strip():
    BOX=(150,140,236,232); west=[(150,164,15),(152,180,16),(151,226,15),(154,206,18)]; near=west+[(172,172,15),(174,206,17),(168,190,16),(176,222,13)]
    bank=near+[(195,166,12),(197,180,12),(198,194,12),(192,148,13),(196,206,8),(189,188,15),(187,172,14),(190,204,12),(190,156,13),(194,142,11),(178,152,14),(160,148,14),(190,214,10)]; tip=bank+[(194,222,9),(203,222,8),(211,219,7),(168,232,10)]; ring=tip+[(224,218,10),(234,206,9),(238,190,8),(236,172,9),(222,160,8),(211,152,9),(232,160,9),(214,142,8)]
    W=[B.DITCH]; A=[(198,136),(236,136),(236,140),(236,232),(206,232),(201,213),(207,208),(207,178),(202,150)]; T=[(198,136),(236,136),(236,140),(236,202),(214,209),(210,206),(207,178),(202,150)]; L=[(204,164),(216,168),(227,178),(229,194),(222,207),(209,209),(207,178)]
    o=[]
    for lots,w,keep,loop in(([near],W,A,0),([bank],W,A,0),([tip],W,T,0),([ring],W+[B.LOOP],L,1)):
        m=B.draw(out=('water','blades','thorns'),loop=bool(loop)); c=m.crop([v*S for v in BOX]); c=fog(c,lots,BOX,4,w,keep); d=ImageDraw.Draw(c); at=lambda x,y:((x-BOX[0])*S,(y-BOX[1])*S)
        for l in w: q=[at(*p) for p in sm(l)]; d.line(q,fill=(70,140,196),width=14,joint='curve'); d.line(q,fill=(168,222,250),width=4,joint='curve')
        g=Image.new('RGB',c.size); ImageDraw.Draw(g).ellipse([*at(207,178),*at(225,194)],fill=(150,96,36)); o.append(ImageChops.screen(c,g.filter(ImageFilter.GaussianBlur(26))))
    return o
def harvest(w=2420,h=820):                                                 # nobody left, and the shadows still at work
    r=random.Random(8); im=Image.new('RGB',(w,h)); d=ImageDraw.Draw(im); hor=430
    for y in range(h): d.line([0,y,w,y],fill=mix((18,20,48),(74,70,112),min(1,y/hor)))
    for _ in range(130): x,y,s=r.uniform(0,w),r.uniform(0,330),r.choice((3,3,4,6)); d.ellipse([x,y,x+s,y+s],fill=(226,226,240))
    g=Image.new('RGB',(w,h)); ImageDraw.Draw(g).ellipse([1560,20,1860,320],fill=(70,74,104)); im=ImageChops.screen(im,g.filter(ImageFilter.GaussianBlur(50))); d=ImageDraw.Draw(im); d.ellipse([1630,90,1790,250],fill=(232,232,216)); d.ellipse([1670,130,1705,160],fill=(210,210,198)); d.ellipse([1722,178,1752,204],fill=(210,210,198))
    d.polygon([(0,hor+20)]+[(x,hor-26-26*math.sin(x*.003+1)) for x in range(0,w+20,20)]+[(w,hor+20)],fill=(44,44,76)); d.rectangle([0,hor,w,h],fill=(104,88,70))
    O=(22,16,28); d.rectangle([190,300,560,520],fill=(78,68,84),outline=O,width=7); d.polygon([(150,306),(250,170),(500,170),(600,306)],fill=(98,54,60),outline=O); d.line([(150,306),(250,170),(500,170),(600,306),(150,306)],fill=O,width=7,joint='curve')
    d.rectangle([300,370,392,520],fill=(14,10,20),outline=O,width=6); d.polygon([(300,370),(262,392),(262,540),(300,520)],fill=(96,74,62),outline=O); d.rectangle([452,372,516,428],fill=(14,10,20),outline=O,width=6)       # door open, no light
    def row(y,z,x0=0,x1=w):
        for _ in range(int((x1-x0)/w*520)): x=r.uniform(x0,x1); u=z*r.uniform(.8,1.15); k=r.uniform(-10,10); c=mix((150,126,78),(92,82,92),r.random()*.8); d.line([(x,y),(x+k,y-u)],fill=c,width=5); d.ellipse([x+k-5,y-u-16,x+k+5,y-u+6],fill=mix(c,(230,200,130),.25))
    for y,z in((530,46),(560,58),(594,70)): row(y,z,640)
    fold=os.path.join(ROOT,'..','..','godot','assets','people','whole')
    def shade(n,x,y,H,flip):
        g=Image.open(os.path.join(fold,n)).convert('RGBA'); g=g.crop(g.getbbox()); g=g.resize((int(g.width*H/g.height),H),Image.LANCZOS); a=g.getchannel('A'); q=Image.new('L',(w,h)); q.paste(a,(x,y-H)); e=ImageDraw.Draw(q); s=-1 if flip else 1; cx=x+g.width//2; hx,hy=cx+s*g.width*.42,y-H*.36
        e.line([(hx-s*H*.5,hy-H*.34),(hx+s*H*.34,hy+H*.22)],fill=255,width=11); t=(hx+s*H*.34,hy+H*.22); e.polygon([t,(t[0]-s*H*.1,t[1]+H*.12),(t[0]-s*H*.46,t[1]+H*.12),(t[0]-s*H*.16,t[1]+H*.03)],fill=255)                # the scythe
        for i in range(15): u=r.uniform(-.5,.5)*g.width; v=r.uniform(16,50); e.ellipse([cx+u-v,y-v*.35,cx+u+v,y+v*.35],fill=255)                                     # and no feet: it comes out of the ground
        halo=q.filter(ImageFilter.GaussianBlur(12)).point(lambda v:int(v*.75)); im.paste((112,74,160),(0,0),halo); im.paste((12,7,20),(0,0),q.filter(ImageFilter.GaussianBlur(1)))
    shade('mage-f-blue.webp',1000,650,300,False); shade('mage-blue.webp',1450,690,330,True); d=ImageDraw.Draw(im)
    for y,z,x0,x1 in((650,80,0,930),(690,90,0,860),(700,90,1850,w),(740,100,0,900),(750,100,1900,w),(800,110,0,980),(815,110,1820,w)): row(y,z,x0,x1)
    for _ in range(360): x,y=r.uniform(940,1840),r.uniform(660,h); d.line([(x,y),(x+r.uniform(-4,4),y-r.uniform(10,20))],fill=(138,114,76),width=5)
    for x,y in((1260,760),(1350,720),(1130,790),(1640,780)): d.polygon([(x-44,y),(x-14,y-46),(x-52,y-96),(x+52,y-96),(x+14,y-46),(x+44,y)],fill=(150,124,74),outline=O); d.line([(x-15,y-46),(x+15,y-46)],fill=(92,66,48),width=10)
    return im
if __name__=='__main__':
    from concurrent.futures import ProcessPoolExecutor; import batalla_capilla as K
    with ProcessPoolExecutor(5) as ex: a=ex.submit(strip); b=[ex.submit(K.inside,2000,980,*v) for v in(((),False,1.),((1,4,5),False,.62),((),True,1.))]; c=ex.submit(harvest); a=a.result(); b=[v.result() for v in b]; c=c.result()
    W=2500; u=590; v=int(u*92/86); y2=150+90+v+50; y3=y2+60+90+386+50; im=Image.new('RGB',(W,y3+110+820+40),(251,245,228)); d=ImageDraw.Draw(im); d.text((40,24),'La oscuridad y el agua',font=F(50),fill=INK); d.text((40,94),'Con tres hechizos apagados, de noche sale de las zanjas',font=F(32),fill=INK)
    fr=lambda x,y,g:(im.paste(g,(x,y)),d.rectangle([x,y,x+g.width,y+g.height],outline=EDGE,width=5))
    for i,(g,t,s) in enumerate(zip(a,('1. Llega','2. Se topa con la acequia','3. Encuentra la punta','4. Cierras el anillo'),('Cubre los campos','No cruza: se extiende por la orilla','La rodea, y va a por la casa','No tiene por dónde entrar'))): x=40+i*610; d.text((x,150),t,font=F(34),fill=INK); d.text((x,194),s,font=F(26),fill=SOFT); fr(x,240,g.resize((u,v),Image.LANCZOS))
    d.text((40,y2),'Las piedras de la capilla',font=F(40),fill=INK)
    for i,(g,t) in enumerate(zip(b,('Todos encendidos','Tres apagados: tres piedras, y menos llama','Con el agua del río'))): x=40+i*816; d.text((x,y2+56),t,font=F(30),fill=SOFT); fr(x,y2+104,g.resize((788,386),Image.LANCZOS))
    d.text((40,y3),'Si los apagas todos, semanas después',font=F(40),fill=INK); d.text((40,y3+54),'La casa vacía, y las dos sombras siguen segando',font=F(30),fill=SOFT); fr(40,y3+104,c); im.save(sys.argv[1],quality=87); print(im.size)
