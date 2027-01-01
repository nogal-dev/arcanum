"""The city of wind from the side, the great island cut open at its shaft: python tools/planos/zonas/viento_corte.py <out.jpg>"""
import sys,math,random
from PIL import Image,ImageDraw,ImageFilter,ImageChops
import viento as V
F,INK,mix,sm,TW,ROOF=V.F,V.INK,V.mix,V.sm,V.TW,V.ROOF
S=10; W,H=2740,1900; TOP=800                                              # ten pixels a square; where the great island's grass is
im=Image.new('RGB',(W,H)); d=ImageDraw.Draw(im); g=random.Random(5)
for y in range(H): d.line([0,y,W,y],fill=mix((112,168,212),(226,238,238),min(1,y/1500)))
def blur(shapes,col,r,al=255):
    l=Image.new('L',(W,H)); e=ImageDraw.Draw(l); [e.ellipse(b,fill=al) for b in shapes]; im.paste(col,(0,0),l.filter(ImageFilter.GaussianBlur(r)))
for y0,c,a in((1640,(164,192,178),50),(1700,(142,176,138),34),(1770,(124,162,110),22)): d.polygon([(0,H)]+[(x,y0+a*math.sin(x/310+y0)+a*.5*math.sin(x/127)) for x in range(0,W+20,20)]+[(W,H)],fill=c)
for _ in range(90): x,y=g.uniform(0,W),g.uniform(1800,1890); r=g.uniform(5,10); d.ellipse([x-r,y-r,x+r,y+r],fill=(84,126,84))
for _ in range(9): x,y=g.uniform(0,W),g.uniform(1815,1880); d.rectangle([x,y,x+20,y+12],fill=(226,214,190)); d.polygon([(x-3,y),(x+10,y-10),(x+23,y)],fill=(176,92,70))
def puff(seed,n,y0,y1,al):
    q=random.Random(seed); b=[]
    for _ in range(n):
        x,y=q.uniform(0,W),q.uniform(y0,y1)
        for _ in range(9): u,v,r=x+q.gauss(0,110),y+q.gauss(0,16),q.uniform(30,62); b.append([u-r*1.3,v-r*.6,u+r*1.3,v+r*.6])
    blur(b,(252,253,254),18,al)
puff(3,8,120,620,130); puff(8,7,1380,1560,190)
def rock(x0,x1,top,dep,seed,pale=0,peak=.5,torn=(0,0)):                     # torn: how sheer it is at either end, where another piece broke off
    q=random.Random(seed); n=22; low=[]
    for i in range(n+1): t=i/n; k=(t/peak if t<peak else (1-t)/(1-peak)); k=max(k,torn[0]*(1+t) if t<peak else torn[1]*(2-t)); low.append((x0+(x1-x0)*t,top+12+dep*k**.8*q.uniform(.86,1.08)))
    sky=(190,214,228); c=lambda a:mix(a,sky,pale); d.polygon([(x0,top)]+low+[(x1,top)],fill=c((120,100,90)),outline=c((70,58,56)))
    for j in range(1,6):                                                  # its beds
        ln=[(x,top+12+(y-top-12)*j/6+q.uniform(-4,4)) for x,y in low]; d.line(ln,fill=c(((98,82,76),(140,118,104))[j%2]),width=5,joint='curve')
    d.line([(x0,top)]+low+[(x1,top)],fill=c((70,58,56)),width=6,joint='curve'); d.rounded_rectangle([x0-8,top-10,x1+8,top+16],12,fill=c((140,182,104)),outline=c((88,122,74)),width=3); return low
def tower(x,base,r,c,pale=0,k=4.6):
    sky=(190,214,228); m=lambda a:mix(a,sky,pale); h=r*k*S*(.9+.2*((x*7)%1)); w=r*S*.8; t=base-h; d.rectangle([x-w,t,x+w,base],fill=m((246,242,232)),outline=m((84,78,84)),width=3); d.rectangle([x+w*.35,t+2,x+w-3,base-2],fill=m((214,208,204)))
    d.polygon([(x-w*1.25,t+4),(x,t-w*2),(x+w*1.25,t+4)],fill=m(ROOF[c]),outline=m((62,66,92)),width=3); y=t+w*.9; d.ellipse([x-w*.36,y-w*.5,x+w*.36,y+w*.5],fill=m((66,70,96))); d.rectangle([x-w*1.5,y+w*.5,x+w*1.5,y+w*.5+7],fill=m((190,142,78)),outline=m((104,72,44)))
def town(x0,x1,y0,y1,base,pale=0):
    for x,y,r,c,_ in sorted(TW,key=lambda t:t[1]):
        if x0<x<x1 and y0<y<y1: tower(x*S,base,r,c,pale)
def tree(x,y,pale=0): c=lambda a:mix(a,(190,214,228),pale); d.rectangle([x-3,y-22,x+3,y],fill=c((110,80,58))); d.ellipse([x-18,y-54,x+18,y-16],fill=c((92,150,86)),outline=c((52,92,58)),width=2); d.ellipse([x+3,y-40,x+10,y-33],fill=c((232,120,84)))
# behind, paler: the guests', the orchards
GU,FA,YO,TA=TOP-300,TOP-180,TOP+190,TOP+330
rock(120,420,GU,130,2,.34,torn=(.3,.4)); town(8,52,8,36,GU-8,.34); x=200; d.rectangle([x,GU-62,x+100,GU-8],fill=mix((206,120,92),(190,214,228),.3),outline=(110,84,80),width=3); d.polygon([(x-10,GU-62),(x+50,GU-100),(x+110,GU-62)],fill=mix((164,86,66),(190,214,228),.3),outline=(110,84,80)); d.rectangle([x+40,GU-40,x+60,GU-8],fill=(244,220,150),outline=(110,84,80),width=2)
d.line(sm([(120,GU+30),(80,GU+80),(64,GU+150)]),fill=(110,84,64),width=6)
rock(580,1240,FA,190,3,.2,torn=(.4,.4)); [tree(650+i*46,FA-8,.2) for i in range(7)]; town(60,126,15,70,FA-8,.2)
def bridge(a,b):
    n=16; p=[(a[0]+(b[0]-a[0])*i/n,a[1]+(b[1]-a[1])*i/n+46*math.sin(math.pi*i/n)) for i in range(n+1)]
    for i,(u,v) in enumerate(zip(p,p[1:])): d.polygon([(u[0],u[1]-26),(v[0]+1,v[1]-26),(v[0]+1,v[1]+4),(u[0],u[1]+4)],fill=((204,84,70),(244,226,180),(86,140,166),(236,182,86))[i%4],outline=(92,60,50)); d.rectangle([u[0],u[1]+4,v[0]+3,u[1]+10],fill=(104,72,50))
bridge((1225,FA-4),(1330,TOP-4))
# the great one, cut at its shaft
X0,X1=1250,2510; L,R=1570,1790; was=im.copy(); low=rock(X0,X1,TOP,480,11,0,.35,torn=(.45,0)); HY=lambda x:next(a[1]+(b[1]-a[1])*(x-a[0])/(b[0]-a[0]) for a,b in zip(low,low[1:]) if a[0]<=x<=b[0])
im.paste(was.crop((L,TOP-14,R,1400)),(L,TOP-14)); d.polygon([(L,TOP-14),(R,TOP-14),(R,HY(R)+8),(L,HY(L)+8)],fill=(196,216,220)); d.polygon([(L,TOP-14),(L+34,TOP-14),(L+34,HY(L+34)+4),(L,HY(L)+4)],fill=(150,164,168)); [d.line([(x,TOP-12),(x,HY(x)+4)],fill=(74,60,58),width=8) for x in(L,R)]
for x,y,r,c,_ in sorted(TW,key=lambda t:t[1]):
    if x>126 and 57<y<160 and not L-r*9<x*S<R+r*9: tower(x*S,TOP-8,r,c,.3 if y<80 else .12 if y<106 else 0)
tower(2290,TOP-8,9.5,2,0,3.5)
d.rectangle([L-26,TOP-26,L+10,TOP-4],fill=(214,208,192),outline=(90,78,74),width=3); d.rectangle([R-10,TOP-26,R+26,TOP-4],fill=(214,208,192),outline=(90,78,74),width=3)
# the face nobody shows: rooms in the rock, galleries hung under it
def room(x,y,w,h=56):
    d.rectangle([x,y,x+w,y+h],fill=(240,196,118),outline=(66,50,44),width=5); d.rectangle([x+3,y+h-10,x+w-3,y+h-3],fill=(150,104,66))
def who(x,y,c,s=1): d.polygon([(x-7*s,y),(x-4*s,y-14*s),(x+4*s,y-14*s),(x+7*s,y)],fill=c); d.ellipse([x-4*s,y-23*s,x+4*s,y-14*s],fill=(214,160,126),outline=(60,44,44))
COL=((120,82,130),(70,120,130),(170,84,70),(86,110,66),(196,150,70)); k=0
def hang(x0,x1):
    """a gallery along the rock's underside, hung from it, with its windows toward the ground"""
    global k
    n=int((x1-x0)/96); 
    for i in range(n):
        x=x0+i*96; y=max(HY(x),HY(x+92))-34; d.line([x+6,y-60,x+6,y],fill=(70,58,56),width=7); d.rectangle([x,y,x+92,y+66],fill=(150,106,70),outline=(74,50,38),width=5); d.polygon([(x-6,y),(x+98,y),(x+86,y-16),(x+6,y-16)],fill=(104,76,60),outline=(74,50,38))
        for u in(14,54): d.rectangle([x+u,y+16,x+u+24,y+46],fill=(255,222,140),outline=(74,50,38),width=3)
        if i%2==0: who(x+26,y+47,COL[k%5],.9)
        d.rectangle([x-4,y+64,x+96,y+72],fill=(104,76,60)); k+=1
        if i: d.line([x-4,y+60,x-4,py+60],fill=(74,50,38),width=10)
        py=y
hang(1290,1500); hang(1810,2110)
for x,y,w in((1380,930,150),(1830,950,190),(1830,1060,230)): room(x,y,w)
d.line([(1455,TOP-4),(1455,930)],fill=(66,50,44),width=30); d.line([(1455,TOP-4),(1455,930)],fill=(222,178,104),width=20); [d.line([1446,y,1464,y],fill=(104,72,50),width=4) for y in range(TOP+6,930,15)]; d.rectangle([1432,TOP-16,1478,TOP-6],fill=(112,80,58),outline=(54,40,34),width=3)
for a,b in(((1455,984),(1455,HY(1455)-50)),((1925,1004),(1925,1062)),((1950,1114),(1950,HY(1950)-50))): d.line([a,b],fill=(66,50,44),width=26); d.line([a,b],fill=(222,178,104),width=16)
for x,y,c,s in((1410,974,0,1),(1500,974,1,.7),(1480,974,3,.7),(1860,994,2,1),(1975,994,4,1),(1870,1104,1,1),(1905,1104,0,.7),(2010,1104,3,1)): who(x,y,COL[c],s)
for a,b in((1530,L-4),(R+4,1832)): d.line([(a,968),(b,968)],fill=(66,50,44),width=26); d.line([(a-4,968),(b+2,968)],fill=(222,178,104),width=16)
for x in range(L+10,R-8,26): d.line([(x,968),(x+14,968)],fill=(150,110,70),width=8)     # the passage goes round behind the shaft
d.rectangle([1185,TOP-16,1285,TOP-2],fill=(178,172,160),outline=(78,70,68),width=4); [d.ellipse([1197+i*17,TOP-27,1209+i*17,TOP-15],fill=((226,96,112),(246,214,110),(240,240,244))[i%3]) for i in range(4)]
# what makes them fly, and the thread that comes up when they stop
gl=Image.new('RGB',(W,H)); e=ImageDraw.Draw(gl); cx,cy=1680,960; e.line([(cx,cy),(cx,1800)],fill=(60,120,120),width=40); e.ellipse([cx-90,cy-110,cx+90,cy+110],fill=(60,130,130)); im.paste(ImageChops.screen(im,gl.filter(ImageFilter.GaussianBlur(20)))); d=ImageDraw.Draw(im)
d.line([(cx,cy+50),(cx,1800)],fill=(214,255,250),width=9); d.ellipse([cx-60,1790,cx+60,1814],outline=(214,255,250),width=6)
d.polygon([(cx,cy-74),(cx+40,cy-22),(cx+28,cy+50),(cx,cy+72),(cx-28,cy+48),(cx-40,cy-18)],fill=(150,240,236),outline=(40,112,124),width=5); d.polygon([(cx,cy-74),(cx+40,cy-22),(cx,cy+4),(cx-10,cy-20)],fill=(232,255,252)); d.polygon([(cx,cy+4),(cx+28,cy+50),(cx,cy+72)],fill=(96,206,212))
for x,y in((1625,1390),(1745,1120)):
    s=x<cx; d.line([(L if s else R,TOP-40),(x,TOP-40)],fill=(96,66,46),width=12); d.line([(x,TOP-40),(x,y)],fill=(96,70,50),width=5); d.polygon([(x-24,y),(x+24,y),(x+18,y+34),(x-18,y+34)],fill=(198,146,84),outline=(84,56,36),width=4); d.line([(x-22,y),(x,y-34),(x+22,y)],fill=(84,56,36),width=3)
who(1625,1392,(60,80,150),1.1)
# in front: the young ones' island, its net under it, and the tail
was=im.copy(); low2=rock(560,1100,YO,220,6,torn=(.4,.4)); town(50,112,140,200,YO-8); bridge((1085,YO-4),(1262,TOP+34))
im.paste(was.crop((696,YO-12,884,1400)),(696,YO-12)); HL=lambda x:next(a[1]+(b[1]-a[1])*(x-a[0])/(b[0]-a[0]) for a,b in zip(low2,low2[1:]) if a[0]<=x<=b[0])
for x in(696,884): d.line([(x,YO-8),(x,HL(x)+3)],fill=(74,60,58),width=8)
d.line(sm([(696,YO+150),(790,YO+186),(884,YO+150)]),fill=(250,244,222),width=6); [d.line([(696+i*23.5,YO+150+36*math.sin(math.pi*i/8)),(696+i*23.5+10,YO+140+36*math.sin(math.pi*i/8))],fill=(250,244,222),width=3) for i in range(9)]
rock(260,470,TA,90,8,torn=(0,.5)); rock(60,230,TA-60,70,9,torn=(.4,.4)); rock(50,215,TA+110,70,12,torn=(.1,.4)); d.line(sm([(130,TA+20),(118,TA+62),(126,TA+102)]),fill=(96,70,50),width=7); d.line(sm([(205,TA+136),(240,TA+150),(276,TA+70)]),fill=(96,70,50),width=7); d.line(sm([(215,TA-34),(240,TA+30),(272,TA+14)]),fill=(96,70,50),width=7); [d.line(sm([(a,TA+160),(a-14,TA+230),(a-4,TA+300)]),fill=(96,70,50),width=6) for a in(100,150)]
def fly(x,y,s=1,c=(150,92,72)):
    for k in(-1,1): d.polygon([(x,y),(x+k*26*s,y-22*s),(x+k*54*s,y-12*s),(x+k*30*s,y-4*s)],fill=(252,252,248),outline=(96,104,126),width=2)
    d.ellipse([x-7*s,y-8*s,x+7*s,y+12*s],fill=c,outline=(60,44,44),width=2)
for x,y,s in((800,300,1),(1330,330,.9),(1960,300,1),(2640,520,1),(2120,250,.7),(1010,420,.8),(800,YO+70,.55),(420,760,.8)): fly(x,y,s)
puff(14,4,1500,1620,120)
LIST=(('La cara de arriba','Torres, sol y los que vuelan'),('La cara de abajo','Las familias que mandan esconden aquí a los suyos'),('La trampilla','La única salida para quien no vuela'),('Lo que las hace volar','A todas las islas a la vez'),('El hilo de luz','Solo sale cuando se paran a recargar'),('La cesta','Subes por aquí: lo primero que ves son las ventanas'),('El salto','A los de las demás familias los echan por aquí'),('Los puentes con peldaños','Para que los escondidos salgan de noche'),('La casa de los de fuera','Lejos, para que no veas demasiado'),('La red de los pequeños','El que no aprende, desaparece de aquí'),('Las amarras rotas','De las islas que se perdieron'))
AT=((2130,470),(2190,1160),(1420,770),(1750,960),(1720,1620),(1570,1400),(1180,735),(1175,1010),(260,360),(790,YO+230),(210,TA+270))
X0P,Y0P=44,96; out=Image.new('RGB',(W+X0P+900,H+Y0P+40),(252,246,228)); out.paste(im,(X0P,Y0P)); d=ImageDraw.Draw(out); d.rectangle([X0P,Y0P,X0P+W,Y0P+H],outline=(66,48,38),width=6); d.text((X0P,16),'La ciudad de Viento, de lado y con la isla grande abierta',font=F(54),fill=INK)
def N(x,y,t): d.ellipse([x-28,y-28,x+28,y+28],fill=(166,28,34),outline='white',width=4); d.text((x,y-2),t,font=F(32),fill='white',anchor='mm')
for i,(x,y) in enumerate(AT): N(x+X0P,y+Y0P,str(i+1))
Y=Y0P+36
for i,(a,b) in enumerate(LIST): N(X0P+W+62,Y,str(i+1)); d.text((X0P+W+108,Y-40),a,font=F(38),fill=INK); d.text((X0P+W+108,Y+8),b,font=F(29),fill=(96,80,66)); Y+=132
out.save(sys.argv[1],quality=90); print(out.size)
