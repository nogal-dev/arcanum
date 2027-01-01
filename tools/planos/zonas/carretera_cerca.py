"""The king's head from the front, and the plan of the steel city's mine: python tools/planos/zonas/carretera_cerca.py <head.jpg> <mine.jpg>"""
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from trazos import *
import numpy as np
def head(out):
    W,H=1800,1000; g=random.Random(3); im=Image.new('RGB',(W,H)); d=ImageDraw.Draw(im)
    for y in range(H): d.line([(0,y),(W,y)],fill=mix((120,142,168),(240,206,160),min(1,y/560)))
    for k,(b,c,a) in enumerate(((430,(140,140,150),90),(500,(112,114,112),70),(560,(92,98,80),40))): d.polygon([(0,H)]+[(x,b-a*(math.sin(x*.0042+k*2.1)+.45*math.sin(x*.013+k)+.16*math.sin(x*.05+k*5))) for x in range(0,W+1,8)]+[(W,H)],fill=c)
    d.polygon([(0,H),(0,640)]+[(x,630+10*math.sin(x*.01)) for x in range(0,W+1,20)]+[(W,H)],fill=(126,124,74))
    for i in range(1500): x,y=g.uniform(0,W),g.uniform(640,H); q=(y-600)/400; d.line([(x,y),(x+4*q,y-16*q-3)],fill=g.choice(((150,148,84),(104,110,60),(176,164,104))),width=int(1+2*q))
    # the road comes toward you, its slabs out of place
    vx,vy=930,600
    for r in range(13):
        z0,z1=1/(.42+r*.13),1/(.42+(r+1)*.13) if r<12 else .5; 
        for c in range(-3,3):
            f=lambda u,z:(vx+u*150*3/z*.42,vy+400/z*.42*1.0); a=.42+(13-r)*.17; b=a-.16; q=[f(c+.04,1/a),f(c+.96,1/a),f(c+.96,1/b),f(c+.04,1/b)]
            if g.random()<.14: continue
            j=g.uniform(-4,4); q=[(x+j,y+g.uniform(-2,2)) for x,y in q]; d.polygon([(x,y+5) for x,y in q],fill=(84,78,68)); d.polygon(q,fill=mix((172,166,150),(140,136,120),g.random()),outline=(96,90,78))
    # the head: on its ear, the crown to the left, looking at you
    cx,cy=900,470; sh=Image.new('L',(W,H)); e=ImageDraw.Draw(sh); e.ellipse([330,690,1560,850],fill=190); im.paste((52,46,40),(0,0),sh.filter(ImageFilter.GaussianBlur(26))); d=ImageDraw.Draw(im)
    st=(188,182,168); dk=(124,118,106); body=sm([(560,300),(700,190),(900,160),(1110,186),(1290,270),(1390,410),(1400,560),(1330,700),(1180,770),(900,790),(680,776),(548,700),(500,540),(510,400),(560,300)],14)
    m=Image.new('L',(W,H)); ImageDraw.Draw(m).polygon(body,fill=255); yy,xx=np.mgrid[0:H,0:W]; l=np.clip(1.16-((xx-760)/900)**2*.55-((yy-250)/620)**2*.72,.34,1.1)[...,None]; n=np.asarray(Image.effect_noise((W//3,H//3),34).resize((W,H),Image.BICUBIC)).astype(float)[...,None]-128
    im.paste(Image.fromarray(np.clip(np.array(st)*l+n*.35,0,255).astype('uint8')),(0,0),m); d=ImageDraw.Draw(im)
    # hair along the top and the beard to the right, still as he carved them
    def curls(pts,r,c):
        for x,y in pts: d.ellipse([x-r,y-r+5,x+r,y+r+5],fill=mix(c,(60,54,48),.5)); d.ellipse([x-r,y-r,x+r,y+r],fill=c,outline=(104,98,88),width=3); d.arc([x-r*.55,y-r*.55,x+r*.55,y+r*.55],20,310,fill=(112,106,96),width=5)
    curls([(590+i*66,262-88*math.sin((i+1)*.245)+g.uniform(-5,5)) for i in range(12)],44,(190,184,170)); curls([(600+i*64,330-74*math.sin((i+1)*.25)) for i in range(12)],34,(176,170,156))
    curls([(1300+46*math.sin(i*1.3)+(i%2)*40,352+i*52) for i in range(8)],42,(172,166,152)); curls([(1236+i%2*34,720-i*14) for i in range(2)],34,(160,154,142))
    # the crown, whole, and its gold leaf
    C=[(596,296),(556,420),(548,560),(600,724),(520,742),(360,760),(430,664),(330,606),(424,540),(310,470),(430,420),(350,320),(476,344),(500,250)]; d.polygon([(x+10,y+12) for x,y in C],fill=(84,68,40)); d.polygon(C,fill=(208,172,92)); d.line(C+C[:1],fill=(92,70,36),width=6,joint='curve'); d.line([(560,300),(520,420),(514,560),(562,722)],fill=(246,220,150),width=9,joint='curve'); d.line([(536,300),(494,424),(488,560),(534,728)],fill=(140,106,52),width=6,joint='curve')
    for x,y in((470,372),(440,476),(446,596),(470,700)): d.ellipse([x-15,y-19,x+15,y+19],fill=(150,52,56),outline=(92,70,36),width=5)
    for _ in range(90): x,y=g.uniform(380,590),g.uniform(290,740); d.ellipse([x-3,y-2,x+3,y+2],fill=(176,160,128)) if im.getpixel((int(x),int(y)))[0]>190 else None
    # and where the face was, hacked flat: thousands of blows, all from the same hand
    fc=sm([(700,372),(840,336),(1010,340),(1150,392),(1216,500),(1196,640),(1110,738),(900,766),(730,742),(650,640),(640,490),(700,372)],12); fr=rough(fc,5,9,26); d.polygon([(x-9,y-10) for x,y in fr],fill=(96,90,80)); d.polygon(fr,fill=(158,150,134)); fm=Image.new('L',(W,H)); ImageDraw.Draw(fm).polygon(fr,fill=255); ly=Image.new('RGB',(W,H),(158,150,134)); q=ImageDraw.Draw(ly)
    for _ in range(2600):
        x,y,t,z=g.uniform(630,1220),g.uniform(330,770),g.gauss(.9,.35),g.uniform(12,38); a=(x+z*math.cos(t),y+z*math.sin(t)); q.line([(x+3,y+3),(a[0]+3,a[1]+3)],fill=(190,182,166),width=5); q.line([(x,y),a],fill=g.choice(((112,104,92),(126,118,104),(140,132,118))),width=int(g.uniform(3,7)))
    im.paste(ly,(0,0),fm); d=ImageDraw.Draw(im); d.line(fr+fr[:1],fill=(84,78,68),width=5)
    # what is left of him: the corner of an eye, and half a smile
    d.arc([724,376,800,452],150,300,fill=(90,84,74),width=7); d.arc([1100,470,1180,600],300,70,fill=(90,84,74),width=8)
    # the house: door, window, stove pipe, washing
    d.rectangle([864,560,1000,772],fill=(70,48,34)); d.rectangle([876,572,988,772],fill=(132,82,52)); [d.line([(876+i*28,572),(876+i*28,772)],fill=(92,58,38),width=5) for i in range(1,4)]; d.ellipse([964,668,978,682],fill=(230,196,110)); d.polygon([(846,566),(1018,566),(1004,538),(860,538)],fill=(104,74,50),outline=(60,42,30))
    gl=Image.new('L',(W,H)); ImageDraw.Draw(gl).ellipse([700,520,850,680],fill=150); im.paste((255,206,120),(0,0),gl.filter(ImageFilter.GaussianBlur(30))); d=ImageDraw.Draw(im); d.rectangle([738,566,816,640],fill=(255,218,130),outline=(70,48,34),width=10); d.line([(777,566),(777,640)],fill=(70,48,34),width=6); d.line([(738,603),(816,603)],fill=(70,48,34),width=6)
    d.rectangle([1092,106,1124,216],fill=(74,66,62)); d.rectangle([1082,92,1134,112],fill=(92,82,76))
    sm_=Image.new('L',(W,H)); e=ImageDraw.Draw(sm_); [e.ellipse([1108+i*17-14-i*3.4,70-i*9-12-i*2,1108+i*17+14+i*3.4,70-i*9+12+i*2],fill=170-i*13) for i in range(12)]; im.paste((238,232,224),(0,0),sm_.filter(ImageFilter.GaussianBlur(9))); d=ImageDraw.Draw(im)
    # the nose, for a bench; half an ear, with flowers; the other bits, where they fell
    d.ellipse([612,838,822,870],fill=(76,70,54)); d.polygon([(620,852),(628,806),(700,786),(786,790),(816,812),(812,852)],fill=(182,176,160),outline=(84,78,68)); d.polygon([(628,806),(700,786),(786,790),(816,812),(730,818)],fill=(206,200,184)); d.ellipse([790,822,806,842],fill=(92,84,74)); d.ellipse([768,828,784,846],fill=(92,84,74))
    d.ellipse([1060,826,1170,850],fill=(76,70,54)); d.pieslice([1062,750,1168,856],0,180,fill=(178,172,156),outline=(84,78,68),width=4); d.arc([1084,780,1146,838],10,170,fill=(112,104,94),width=6)
    for i in range(16): x=1072+i*5.6; y=800-g.uniform(16,52); d.line([(x,804),(x+g.uniform(-6,6),y)],fill=(84,122,58),width=4); d.ellipse([x-7,y-7,x+7,y+7],fill=g.choice(((226,120,90),(240,200,90),(214,90,110))))
    for x,y,r in((540,880,22),(1250,830,30),(1330,880,17),(470,826,14),(1420,800,20)): d.polygon([(x+r*1.3*math.cos(a),y+r*.8*math.sin(a)) for a in(.2,1.1,2.2,3.4,4.5,5.5)],fill=(176,170,154),outline=(84,78,68))
    d.line([(1186,760),(1210,600)],fill=(96,68,46),width=9); d.polygon([(1172,586),(1212,566),(1262,586),(1214,606)],fill=(112,112,116),outline=(54,50,48))   # his hammer, by the door
    O=Image.new('RGB',(W+80,H+140),(252,244,228)); O.paste(im,(40,95)); d=ImageDraw.Draw(O); d.rectangle([40,95,40+W,95+H],outline=(66,48,38),width=6); d.text((40,16),'La cabeza del rey, vista desde la carretera',font=F(50),fill=INK); O.save(out,quality=90); print(O.size)
def mine(out):
    T=14; W,H=150,104; K=lambda q:[(x*T,y*T) for x,y in q]; g=random.Random(6); im=Image.new('RGB',(W*T,H*T),(74,66,64)); d=ImageDraw.Draw(im)
    for _ in range(900): x,y,r=g.uniform(0,W),g.uniform(0,H),g.uniform(.6,2.6); d.polygon(K(rough(ring(x,y,r,7),g.randrange(999),r*.2,2)),fill=mix((74,66,64),g.choice(((104,94,88),(52,46,46))),.5))
    R=10; loop=[(40,26),(78,26),(112,26),(112,48),(112,74),(78,74),(40,74),(40,48),(40,26)]; G=[(loop,R),([(40,48),(78,48),(112,48)],R),([(10,48),(40,48)],6),([(112,26),(138,26)],R),([(112,74),(138,80)],5),([(78,74),(78,96),(48,96)],R),([(78,26),(78,8)],5)]; rooms=[((3,38,17,20),),((126,14,22,26),),((130,72,18,16),),((68,2,20,11),),((28,90,22,12),)]
    def floor(grow,c):
        for q,w in G: d.line(K(q),fill=c,width=int((w+grow)*T),joint='curve'); [d.rectangle(K([(x-(w+grow)/2,y-(w+grow)/2),(x+(w+grow)/2,y+(w+grow)/2)]),fill=c) for x,y in q]
        for ((x,y,w,h),) in rooms: d.rectangle(K([(x-grow/2,y-grow/2),(x+w+grow/2,y+h+grow/2)]),fill=c)
        for x,y in NICHE: d.rectangle(K([(x-2-grow/2,y-2-grow/2),(x+2+grow/2,y+2+grow/2)]),fill=c)
    NICHE=[(52,19),(66,19),(92,19),(102,19),(33,36),(33,62),(119,58),(119,40),(54,81),(94,81),(64,67),(102,67),(58,55),(94,55),(92,41),(56,41),(71,88),(85,90)]
    floor(1.4,(40,34,34)); floor(0,(150,132,112)); [d.rectangle(K([(x-2,y-2),(x+2,y+2)]),fill=(178,160,132)) for x,y in NICHE]
    for q,w in G:
        if w==R:
            for o in(-2.6,2.6):
                for a,b in zip(q,q[1:]): dx,dy=b[0]-a[0],b[1]-a[1]; n=math.hypot(dx,dy); ox,oy=-dy/n*o,dx/n*o; d.line(K([(a[0]+ox,a[1]+oy),(b[0]+ox,b[1]+oy)]),fill=(92,80,74),width=7)
    for _ in range(900):
        x,y=g.uniform(0,W),g.uniform(0,H); c=im.getpixel((int(x*T),int(y*T)))
        if c==(150,132,112): d.ellipse(K([(x-.25,y-.2),(x+.25,y+.2)]),fill=g.choice(((122,106,90),(176,158,134))))
    def drill(x,y,t,k=1.):                                                  # a barrel on tracks, its lamp, and the cone before it: as wide as the gallery
        M=lambda q:K([(x+k*(u*math.cos(t)-v*math.sin(t)),y+k*(u*math.sin(t)+v*math.cos(t))) for u,v in q]); b=Image.new('L',im.size); ImageDraw.Draw(b).polygon(M([(8,-2),(22,-4.6),(22,4.6),(8,2)]),fill=120); im.paste((255,222,140),(0,0),b.filter(ImageFilter.GaussianBlur(10))); d=ImageDraw.Draw(im)
        for v in(-3.6,3.6): d.polygon(M([(-6,v-1),(4,v-1),(4,v+1),(-6,v+1)]),fill=(58,52,52),outline=(28,24,24)); [d.line(M([(-6+i*1.2,v-1),(-6+i*1.2,v+1)]),fill=(28,24,24),width=3) for i in range(9)]
        d.polygon(M([(-7,-2.9),(4,-3.2),(4,3.2),(-7,2.9)]),fill=(168,98,60),outline=(40,28,24)); [d.line(M([(u,-3),(u,3)]),fill=(112,64,42),width=5) for u in(-5,-2,1)]; d.polygon(M([(4,-4),(11,0),(4,4)]),fill=(186,184,182),outline=(40,36,36)); [d.line(M([(4+i*1.7,-4+i*.95),(5.4+i*1.7,3.2-i*.95)]),fill=(104,102,104),width=5) for i in range(4)]; a=M([(-3.4,0)])[0]; d.ellipse([a[0]-15*k,a[1]-15*k,a[0]+15*k,a[1]+15*k],fill=(255,206,110),outline=(40,28,24),width=4)
    drill(62,26,0); drill(112,62,1.571); drill(52,74,3.1416); drill(96,48,3.1416)
    d=ImageDraw.Draw(im)
    for q in([(46,23.2),(50,26),(46,28.8)],): pass
    for x,y,t in((88,26,0),(112,38,1.571),(92,74,3.1416),(40,60,-1.571)): d.polygon(K([(x+2*math.cos(t),y+2*math.sin(t)),(x+1.6*math.cos(t+2.4),y+1.6*math.sin(t+2.4)),(x+1.6*math.cos(t-2.4),y+1.6*math.sin(t-2.4))]),fill=(250,230,170),outline=(90,70,50))
    # the hard vein and the first bore stuck in it; the lift; the crew's shelter; the board; the props under the road; the blind bore
    for i in range(7): x,y=147-i*.4,16+i*3.7; d.polygon(K([(x+3,y-2),(x-2.4-g.uniform(0,2),y),(x+3,y+2.4)]),fill=(126,180,190),outline=(50,84,92))
    drill(135,27,0,1.25); d=ImageDraw.Draw(im); d.rectangle(K([(5,43),(12,53)]),fill=(36,32,32),outline=(200,140,80),width=8); [d.line(K([(5+i*1.75,43),(5+i*1.75,53)]),fill=(112,90,70),width=3) for i in range(1,4)]; d.ellipse(K([(14,40),(17,43)]),fill=(236,150,60),outline=(60,40,30),width=5)
    d.rectangle(K([(70,3),(86,6)]),fill=(122,84,56),outline=(50,36,28),width=5); [d.ellipse(K([(71.6+i*2.8,3.8),(73+i*2.8,5.2)]),fill=(g.choice(((240,190,90),(120,200,140),(220,90,70))))) for i in range(5)]
    for x,y in((60,91),(66,91),(60,101),(66,101),(54,91),(54,101)): d.rectangle(K([(x-.8,y-1),(x+.8,y+1)]),fill=(132,94,58),outline=(50,36,28),width=4)
    for i in range(26): x,y,r=g.uniform(28,36),g.uniform(91,101),g.uniform(.7,1.9); d.polygon(K(rough(ring(x,y,r,7),i,.2,2)),fill=mix((166,158,146),(120,114,106),g.random()),outline=(56,50,48))
    for i in range(24): x,y,r=g.uniform(142,148),g.uniform(73,87),g.uniform(.7,1.7); d.polygon(K(rough(ring(x,y,r,7),i,.2,2)),fill=mix((150,142,132),(112,104,98),g.random()),outline=(56,50,48))
    d.polygon(K(rough([(69,42.6),(77,42.6),(76.4,48),(77,53.4),(69,53.4),(69.8,48)],4,.3,2)),fill=(104,90,82),outline=(40,34,34))     # a thin wall, cracked, that a drill goes through
    for q in([(73,43),(71.6,46),(74,48.6),(72.4,53)],[(71.6,46),(69.8,47)],[(74,48.6),(76.4,50)]): d.line(K(q),fill=(232,196,140),width=5)
    q=im.resize((W*S,H*S),Image.LANCZOS); o=sheet(q,'La mina de la ciudad de acero',((21,42),(47,40),(66,19),(78,15),(66,57.4),(64,84),(140,40),(132,66),(24,86)),(),(('El ascensor y el refugio','Aquí esperan los de la cuadrilla'),('La ronda','Los taladros la llenan entera y no paran'),('Los huecos','Donde te metes cuando tiembla'),('La caseta de las agujas','Cambias la vía por la que van'),('La pared floja','Un taladro te la abre, si lo traes'),('Debajo de la carretera','Las grietas. Aquí hay que apuntalar'),('La veta dura y la primera perforadora','Se clava, y entonces le puedes dar'),('El atajo','Sale al agujero ciego de Las rodadas'),('El derrumbe de la cantera, por dentro','Por aquí se puede abrir')),(),0,900,88); o.save(out,quality=90); print(o.size)
if __name__=='__main__': head(sys.argv[1]); mine(sys.argv[2])
