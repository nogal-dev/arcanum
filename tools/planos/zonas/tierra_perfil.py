# The city of earth cut open, seen from the side: python tools/planos/zonas/tierra_perfil.py out.jpg
import math,random,sys
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
W,H=2200,2330; g=random.Random(8); F=lambda z:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z)
mix=lambda a,b,t:tuple(int(a[i]+(b[i]-a[i])*t) for i in range(3)); GY=470; LAVA=1790
m=Image.new('RGB',(W,H)); d=ImageDraw.Draw(m)
for y in range(H): d.line([0,y,W,y],fill=mix((150,184,206),(224,222,206),min(1,y/GY)) if y<GY else mix((96,78,64),(48,30,28),min(1,(y-GY)/1250)))
# the ring of mountains, and the smoke
for q,c in(([(-50,GY),(120,230),(300,330),(470,170),(720,360),(900,GY)],(150,146,150)),([(1150,GY),(1330,300),(1480,360),(1720,190),(1900,320),(2300,GY)],(150,146,150)),([(-50,GY),(-50,210),(70,130),(230,300),(330,350),(450,GY)],(104,94,88)),([(1560,GY),(1700,300),(1880,90),(2030,170),(2260,60),(2260,GY)],(104,94,88))): d.polygon(q,fill=c)
for x,y,r in((70,130,52),(470,170,44),(1720,190,44),(1880,90,56)): d.polygon([(x,y),(x+r,y+r*1.1),(x+r*.35,y+r*.85),(x,y+r*1.25),(x-r*.4,y+r*.8),(x-r*.75,y+r*1.05)],fill=(236,240,244))
s=Image.new('RGBA',(W,H)); e=ImageDraw.Draw(s); CH=((170,250),(290,322),(1700,300),(1800,196),(2110,130))
for x,y in CH:
    for i in range(12): r=9+i*3; e.ellipse([x+i*11-r,y-18-i*9-r,x+i*11+r,y-18-i*9+r],fill=(236,230,222,170-i*13))
s=s.filter(ImageFilter.GaussianBlur(7)); m.paste(s,(0,0),s); d=ImageDraw.Draw(m)
for x,y in CH: d.rectangle([x-13,y-22,x+13,y+26],fill=(132,108,92),outline=(52,44,42),width=4)
# rock in layers
for _ in range(900): x,y=g.uniform(0,W),g.uniform(GY+30,LAVA); c=m.getpixel((int(x)%W,int(y))); l=g.uniform(20,80); d.line([x,y,x+l,y+g.uniform(-7,7)],fill=mix(c,g.choice(((20,14,14),(150,122,96))),.2),width=g.randint(3,7))
d.rectangle([0,GY-6,W,GY+16],fill=(118,132,78)); d.line([0,GY-6,W,GY-6],fill=(76,88,52),width=5)
# rooms: cx, floor, width, height, wall colour, how they are lit
R={1:(1000,770,600,235,(150,124,94),(110,92,56)),2:(420,940,580,250,(132,100,72),(110,68,22)),4:(1560,930,500,215,(130,102,92),(84,60,52)),3:(390,1300,560,270,(116,116,122),(44,56,72)),5:(990,1210,520,205,(74,62,62),(34,60,84)),9:(1520,1240,340,180,(150,112,50),(150,96,14)),8:(330,1640,470,215,(108,82,62),(104,66,12)),7:(1810,1590,480,225,(122,100,80),(96,62,20)),6:(1010,1690,680,235,(122,72,50),(150,62,18))}
def cave(k,gw=0):
    cx,f,w,h=R[k][:4]; r=random.Random(k); q=[(cx-w/2-gw,f+gw)]
    for i in range(31): t=math.pi*(1-i/30); q.append((cx+(w/2+gw)*(abs(math.cos(t))**.72)*(1 if math.cos(t)>=0 else -1)+r.uniform(-5,5),f-(h+gw)*(math.sin(t)**.62)+r.uniform(-6,6)))
    return q+[(cx+w/2+gw,f+gw)]
glow=Image.new('RGB',(W,H)); dg=ImageDraw.Draw(glow)
# the ring, seen edge on: its far half goes behind the rooms
q=[(1100+1235*math.cos(i*math.pi/60),800-120*math.sin(i*math.pi/60)) for i in range(61)]; d.line(q,fill=(96,62,26),width=24); d.line(q,fill=(178,130,48),width=11); dg.line(q,fill=(60,36,6),width=44)
# ramps: from one floor down to the next
def ramp(a,b,w=58):
    n=math.dist(a,b)
    for ww,c in((w+18,(34,24,22)),(w,(112,88,68))): d.line([a,b],fill=c,width=ww); [d.ellipse([p[0]-ww/2,p[1]-ww/2,p[0]+ww/2,p[1]+ww/2],fill=c) for p in(a,b)]
    u=((b[0]-a[0])/n,(b[1]-a[1])/n)
    for i in range(1,int(n/26)): x,y=a[0]+u[0]*26*i,a[1]+u[1]*26*i+w*.2; d.line([x-13,y,x+13,y],fill=(168,136,104),width=5)
ramp((740,745),(650,890)); ramp((1270,745),(1370,880)); ramp((1060,740),(1060,1060)); ramp((440,920),(440,1090)); ramp((640,1260),(770,1180)); ramp((1000,1190),(1000,1500)); ramp((1600,910),(1530,1100),40); ramp((1660,1220),(1740,1400),40); ramp((360,1280),(330,1460)); ramp((540,1615),(700,1660)); ramp((1330,1660),(1600,1565),70)
for k in R:
    d.polygon(cave(k,15),fill=(30,21,20)); d.polygon(cave(k),fill=R[k][4]); cx,f,w,h=R[k][:4]
    l=Image.new('L',(W,H)); ImageDraw.Draw(l).polygon(cave(k),fill=255); sh=Image.new('L',(W,H)); ImageDraw.Draw(sh).ellipse([cx-w*.42,f-h*.72,cx+w*.42,f+h*.5],fill=255)
    bx=(int(cx-w/2-40),int(f-h-40),int(cx+w/2+40),int(f+40)); a=ImageChops.multiply(l.crop(bx),ImageChops.invert(sh.crop(bx).filter(ImageFilter.GaussianBlur(40)))).point(lambda v:v*110//255); m.paste((24,16,16),bx,a); d=ImageDraw.Draw(m)
    d.rectangle([cx-w/2,f-10,cx+w/2,f+4],fill=mix(R[k][4],(230,200,160),.3)); d.line([cx-w/2,f+5,cx+w/2,f+5],fill=(30,21,20),width=6); dg.polygon(cave(k,6),fill=R[k][5])
# the Mouth: open to the sky, with its ramp and the water
d.polygon([(850,GY-8),(1150,GY-8),(1120,560),(880,560)],fill=(178,170,148)); d.line([(850,GY-8),(880,560)],fill=(34,24,22),width=9); d.line([(1150,GY-8),(1120,560)],fill=(34,24,22),width=9)
b=Image.new('L',(W,H)); ImageDraw.Draw(b).polygon([(880,GY-8),(1120,GY-8),(1190,760),(810,760)],fill=120); m.paste((255,244,206),(0,0),b.filter(ImageFilter.GaussianBlur(22))); d=ImageDraw.Draw(m)
z=[(1130,GY-4),(880,520),(1116,566),(890,614),(1110,662),(900,710),(1080,758)]
for i,(p,q) in enumerate(zip(z,z[1:])): d.line([p,q],fill=(70,52,42),width=17 if i%2==0 else 13); d.line([(p[0],p[1]-4),(q[0],q[1]-4)],fill=(196,160,116) if i%2==0 else (150,122,92),width=8)
d.line([(862,GY),(866,760)],fill=(120,178,196),width=15); d.line([(860,GY),(864,760)],fill=(222,240,244),width=5); d.ellipse([820,750,912,772],fill=(96,166,184),outline=(52,82,92),width=4)
d.line([(840,764),(745,782),(640,905)],fill=(96,166,184),width=8)
# the vein: from below, through everything, ever finer
def vein(p,w,s,k=0):
    r=random.Random(s); q=[]
    for a,b in zip(p,p[1:]): n=max(2,int(math.dist(a,b)/34)); q+=[(a[0]+(b[0]-a[0])*i/n+r.uniform(-9,9)/(k+1),a[1]+(b[1]-a[1])*i/n+r.uniform(-9,9)/(k+1)) for i in range(n)]
    q.append(p[-1]); dg.line(q,fill=(96,58,8),width=int(w+34)); d.line(q,fill=(122,74,20),width=int(w+7),joint='curve'); d.line(q,fill=(238,178,54),width=int(w),joint='curve'); d.line(q,fill=(255,236,160),width=max(2,int(w*.35)),joint='curve')
    if k<2:
        for i in range(3,len(q)-1,5 if k==0 else 3):
            a=math.atan2(q[i+1][1]-q[i-1][1],q[i+1][0]-q[i-1][0])+r.choice((-1,1))*r.uniform(.6,1.1); n=r.uniform(60,120)/(k+1); x,y=q[i]; vein([(x,y),(x+n*.5*math.cos(a),y+n*.5*math.sin(a)),(x+n*math.cos(a+.3),y+n*math.sin(a+.3))],max(2,w*.45),s*7+i,k+1)
vein([(1410,1770),(1420,1560),(1340,1420),(1290,1290),(1240,1010),(1300,840),(1390,640),(1560,560),(1850,540)],19,3); vein([(640,1770),(640,1500),(740,1390),(720,1080),(690,900),(640,700),(480,600),(180,560),(-10,560)],19,6); vein([(1290,1290),(1360,1230),(1430,1200)],10,9); vein([(640,1740),(470,1730),(130,1700),(-10,1700)],15,12); vein([(1420,1560),(1540,1480),(1720,1330),(1880,1180),(1900,1100)],10,15); vein([(150,1600),(220,1530),(340,1500),(480,1540)],10,17)
for i in range(8): a=math.pi*(1.08+i*.12); x,y=1520+140*math.cos(a),1238+135*math.sin(a); vein([(x,y),(1520+50*math.cos(a+.2),1238+56*math.sin(a+.2))],6,70+i,1)
# what is in each room
def door(x,f,w,h,c=(255,214,120)): d.rounded_rectangle([x-w/2,f-h,x+w/2,f],int(w*.45),fill=c,outline=(48,32,24),width=5); dg.ellipse([x-w,f-h*1.2,x+w,f],fill=(80,52,16))
def man(x,f,h,c,hair=(220,206,186)): d.polygon([(x-h*.24,f-8),(x-h*.13,f-h*.66),(x+h*.13,f-h*.66),(x+h*.24,f-8)],fill=c,outline=(34,24,22)); d.ellipse([x-h*.13,f-h*.95,x+h*.13,f-h*.68],fill=hair,outline=(34,24,22),width=2)
def hut(x,f,w,h,c): d.rectangle([x-w/2,f-h,x+w/2,f-8],fill=mix(c,(30,20,16),.25),outline=(34,24,22),width=4); d.polygon([(x-w/2-10,f-h),(x,f-h-w*.42),(x+w/2+10,f-h)],fill=c,outline=(34,24,22)); door(x,f-8,w*.3,h*.7)
for x,c in((800,(190,62,50)),(1150,(214,164,68)),(1215,(66,122,126))): d.rectangle([x-30,716,x+30,760],fill=(120,88,60),outline=(34,24,22),width=3); d.polygon([(x-38,716),(x-26,692),(x+26,692),(x+38,716)],fill=c,outline=(34,24,22))
for x,c in((960,(128,84,60)),(1010,(70,96,110)),(1180,(140,70,60))): man(x,768,46,c)
for i,x in enumerate((205,275,345,480,550,620)): hut(x,940,52,46,((176,106,60),(158,92,54),(188,122,72))[i%3])
for i,x in enumerate((240,330,410,500,585)): door(x,820+(i%2)*14,24,34)
man(410,938,42,(150,84,56)); man(440,938,42,(90,104,84))
for x in(200,320,540): door(x,1292,58,130)
man(430,1298,92,(98,108,128),(178,186,196)); man(478,1298,96,(124,98,92),(178,186,196)); d.ellipse([590,1276,656,1300],fill=(82,150,170),outline=(44,62,72),width=4)
for i in range(5):
    x=1390+i*72; d.rectangle([x-26,898,x+26,922],fill=(112,82,60),outline=(34,24,22),width=3)
    for j in range(3): c=((230,70,96),(90,190,236),(120,220,130),(196,130,240),(255,206,90))[(i+j)%5]; d.regular_polygon((x-16+j*16,890,9),6,fill=c,outline=(30,22,24)); dg.ellipse([x-30+j*16,872,x-2+j*16,908],fill=tuple(v//4 for v in c))
    man(x+36,928,34,(110,90,120))
for i in range(5): door(1420+i*70,800+(i%2)*12,20,28)
for i in range(46):
    x=g.uniform(770,1210); h=g.uniform(16,48); c=g.choice(((92,214,214),(122,170,240),(178,134,232))); d.line([x,1202,x,1202-h],fill=(206,206,214),width=5); d.pieslice([x-h*.42,1202-h*1.35,x+h*.42,1202-h*.65],180,360,fill=c,outline=(34,36,48),width=2); dg.ellipse([x-22,1202-h-22,x+22,1202-h+22],fill=tuple(v//5 for v in c))
for i in range(5):
    x=780+i*115; d.line([(x,1682),(x+10,LAVA+6)],fill=(250,140,44),width=15); d.rectangle([x-34,1610,x+34,1682],fill=(84,70,66),outline=(28,20,20),width=5); d.ellipse([x-18,1630,x+18,1666],fill=(255,176,70)); dg.ellipse([x-60,1590,x+60,1700],fill=(110,48,10)); man(x+54,1688,42,(130,82,60))
for x in(180,290,440): man(x,1638,42 if x!=290 else 92,(120,84,60) if x!=290 else (98,108,128)); d.line([x+10,1606,x+34,1586],fill=(140,132,126),width=5)
def heap(x,f,r):
    for _ in range(int(r)): a,k=g.uniform(0,3.14),r*g.random()**.5; d.regular_polygon((x+k*1.4*math.cos(a),f-6-k*math.sin(a)*.8,10),6,rotation=g.uniform(0,60),fill=g.choice(((230,170,56),(196,138,44),(110,92,78),(255,216,110))),outline=(46,34,24))
    dg.ellipse([x-r*2,f-r*2,x+r*2,f+10],fill=(60,38,8))
heap(380,1640,34); heap(1660,1590,44); heap(1790,1590,34)
# the lift and the tunnel at the top of it
d.pieslice([1760,250,2170,770],180,360,fill=(40,34,36),outline=(28,22,22),width=8); d.rectangle([1766,GY-20,2164,GY+16],fill=(40,34,36))
d.rectangle([1830,390,2060,450],fill=(122,116,112),outline=(34,28,28),width=5)
for x,h,c in((1850,40,(160,96,60)),(1890,64,(70,126,122)),(1936,50,(150,82,62)),(1984,72,(70,126,122))): d.rectangle([x,390-h,x+38,390],fill=c,outline=(34,28,28),width=4); d.rectangle([x+13,390-h+12,x+25,390-h+26],fill=(255,214,120))
for i in range(6): d.ellipse([1836+i*37,436,1868+i*37,468],fill=(84,78,76),outline=(28,24,24),width=5)
d.rectangle([1750,GY-2,2180,GY+14],fill=(150,142,128)); d.rectangle([1914,GY+12,2006,1580],fill=(26,20,22),outline=(120,112,106),width=6)
for y in range(GY+50,1580,60): d.line([1917,y,2003,y],fill=(82,76,74),width=4)
for x in(1938,1982): d.line([x,GY+12,x,1570],fill=(160,152,146),width=5)
d.rectangle([1922,1010,1998,1076],fill=(112,104,100),outline=(34,28,28),width=5); heap(1960,1016,26)
d.rectangle([1170,GY-2,1764,GY+30],fill=(100,80,64),outline=(34,24,22),width=6)
# the houses above
for x,c in((560,(178,104,58)),(640,(112,114,120)),(720,(160,92,54)),(800,(178,104,58)),(1240,(160,92,54)),(1320,(178,104,58)),(1400,(112,114,120))): hut(x,GY+2,60,46,c)
d.rectangle([1100,396,1172,GY-6],fill=(142,140,142),outline=(40,34,34),width=5); d.polygon([(1088,396),(1110,362),(1162,362),(1184,396)],fill=(112,110,114),outline=(40,34,34)); door(1136,GY-6,24,44)
# the lava, and nothing else but the ley line far below
for y0,c in((LAVA,(206,70,24)),(LAVA+16,(244,132,40)),(LAVA+58,(255,190,84)),(LAVA+150,(244,132,40)),(LAVA+230,(190,64,26))): d.polygon([(0,H)]+[(x,y0+9*math.sin(x/70+y0)+5*math.sin(x/31)) for x in range(0,W+20,20)]+[(W,H)],fill=c)
b=Image.new('L',(W,H)); ImageDraw.Draw(b).rectangle([0,LAVA+320,W,H],fill=255); m.paste((48,30,34),(0,0),b.filter(ImageFilter.GaussianBlur(24))); d=ImageDraw.Draw(m); dg.rectangle([0,LAVA-30,W,LAVA+300],fill=(120,50,12))
def gold(q,w): dg.line(q,fill=(130,82,12),width=w+34); [d.line(q,fill=c,width=int(ww),joint='curve') for c,ww in(((122,74,20),w+9),((238,178,54),w),((255,236,160),w*.35))]
# rock on both sides, for the ring to go through
M=250; ex=lambda q:(lambda o:(o.paste(q.crop((0,0,3,H)).resize((M,H)),(0,0)),o.paste(q.crop((W-3,0,W,H)).resize((M,H)),(M+W,0)),o.paste(q,(M,0)),o)[-1])(Image.new('RGB',(W+2*M,H)))
m,glow=ex(m),ex(glow); d,dg=ImageDraw.Draw(m),ImageDraw.Draw(glow)
for _ in range(330):
    x,y=g.choice((g.uniform(0,M),g.uniform(M+W,W+2*M))),g.uniform(GY+30,LAVA-20); c=m.getpixel((int(x),int(y))); l=g.uniform(20,70); d.line([x,y,x+l,y+g.uniform(-7,7)],fill=mix(c,g.choice(((20,14,14),(150,122,96))),.2),width=g.randint(3,7))
for i in range(9):
    q=[(x,LAVA+430+(i-4)*15+20*math.sin(x/210+i*.5)) for x in range(-20,W+2*M+40,20)]; c=((96,70,190),(120,110,236),(150,190,255))[i%3]; d.line(q,fill=c,width=(16,9,5)[i%3],joint='curve'); dg.line(q,fill=(38,34,96),width=40)
RYY=800; LX,RX=130,W+2*M-130
vein([(LX,RYY),(150,1100),(200,1400),(300,1640),(M+130,1700)],19,31,1); vein([(LX,RYY),(190,640),(M+180,560)],17,32,1); vein([(RX,RYY),(2560,1100),(2520,1500),(2380,1700),(1960,1735),(M+1400,1740)],19,33,1); vein([(RX,RYY),(2500,640),(2290,600)],13,34,1)
for x,l in((LX,[[(0,9),(10,9)],[(5,9),(5,0)],[(2,3),(5,0),(8,3)]]),(RX,[[(0,5),(5,0),(10,5)],[(2,3),(2,10),(8,10),(8,3)]])):
    r=104; d.ellipse([x-r-8,RYY-r-8,x+r+8,RYY+r+8],fill=(92,54,14)); d.ellipse([x-r,RYY-r,x+r,RYY+r],fill=(44,34,38),outline=(238,178,54),width=17); dg.ellipse([x-r,RYY-r,x+r,RYY+r],outline=(130,82,12),width=60)
    for q in l: gold([(x+(u-5)*12,RYY+(v-5)*12) for u,v in q],15)
m=ImageChops.screen(m,glow.filter(ImageFilter.GaussianBlur(30))); d=ImageDraw.Draw(m)
def T(x,y,t,n=36,a='lm',c=(255,250,235)): d.multiline_text((x+M,y),t,font=F(n),fill=c,anchor=a,stroke_width=6,stroke_fill=(36,24,20),spacing=2)
def N(x,y,t,name,right=True):
    x+=M; d.ellipse([x-30,y-30,x+30,y+30],fill=(166,28,34),outline='white',width=4); d.text((x,y-2),t,font=F(35),fill='white',anchor='mm'); T(x-M+42,y,name)
d.text((40,26),'La ciudad de la tierra, cortada de lado',font=F(62),fill=(255,250,235),stroke_width=7,stroke_fill=(44,34,30))
for x,y,t,n in((905,590,'1','La plaza honda'),(205,664,'2','Los enanos'),(1420,690,'4','Los gnomos'),(230,1012,'3','Los goliats'),(830,980,'5','Los huertos de setas'),(1400,1036,'9','La sala vieja'),(180,1400,'8','El frente'),(850,1430,'6','Las fraguas'),(1530,1335,'7','La sala de carga')): N(x,y,t,n)
T(1000,350,'La Boca',34,'mm'); T(2030,1150,'El\nascensor',32,'lm'); T(1965,230,'Los de acero',32,'mm'); T(1460,520,'El paso a pie',30,'mm')
T(LX-M,665,'Lejos',36,'mm'); T(RX-M,665,'Casa',36,'mm'); T(LX-M+4,960,'Dos de las\ncuatro runas',30,'mm'); T(1100,2268,'La línea ley: el maná que cruza el continente',38,'mm')
m.save(sys.argv[1],quality=90); print(m.size)
