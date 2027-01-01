# La Galana por dentro (docs/zona-bajada.md): python tools/planos/zonas/galana.py docs/zonas/galana.jpg
import sys,math,random
from PIL import Image,ImageDraw,ImageFilter
from trazos import F,INK
U=30; W,H=2620,2660; X=70; WOOD=(190,152,106); DARK=(84,56,36); im=Image.new('RGB',(W,H),(252,244,228)); d=ImageDraw.Draw(im); g=random.Random(4)
def half(x): return 5.6+2.4*min(1,x/12)**.6 if x<12 else 8. if x<28 else 8*max(0,1-((x-28)/22)**2.3)
def hull(k=0): a=[(x/4,half(x/4)-k) for x in range(0,201) if half(x/4)>k]; return [(x,8-h) for x,h in a]+[(x,8+h) for x,h in reversed(a)]
class Deck:
    def __init__(s,y,title,sub,low=0,floor=WOOD):
        s.y=y; d.text((X,y-62),title,font=F(38),fill=INK); n=d.textlength(title,font=F(38)); d.text((X+n+22,y-52),sub,font=F(27),fill=(110,92,80))
        sh=Image.new('L',im.size,0); ImageDraw.Draw(sh).polygon([(a+12,b+14) for a,b in s.P(hull())],fill=110); im.paste((90,74,60),(0,0),sh.filter(ImageFilter.GaussianBlur(9)))
        d.polygon(s.P(hull()),fill=DARK); s.m=Image.new('L',im.size,0); ImageDraw.Draw(s.m).polygon(s.P(hull(.55)),fill=255)
        t=Image.new('RGB',(50*U,16*U),floor); e=ImageDraw.Draw(t)
        for i in range(17): e.line([(0,i*U),(50*U,i*U)],fill=tuple(int(c*.86) for c in floor),width=2); [e.line([(q*U,i*U),(q*U,i*U+U)],fill=tuple(int(c*.86) for c in floor),width=2) for q in [g.uniform(0,50) for _ in range(7)]]
        if low:                                                             # the lower side, darker
            r=Image.new('L',(1,16)); [r.putpixel((0,i),int(150*max(0,((i if low>0 else 15-i)-6)/9))) for i in range(16)]; t.paste((62,42,34),(0,0),r.resize(t.size))
        im.paste(t,(X,y),s.m.crop((X,y,X+50*U,y+16*U))); s.line([(.25,2.5),(.25,13.5)],DARK,17)
    def P(s,q): return [(X+a*U,s.y+b*U) for a,b in q]
    def poly(s,q,c=(58,50,48)): d.polygon(s.P(q),fill=c,outline=INK,width=3)
    def box(s,x,y,w,h,c,t=0,o=INK,lw=3): a,b=math.cos(t),math.sin(t); d.polygon(s.P([(x+u*w/2*a-v*h/2*b,y+u*w/2*b+v*h/2*a) for u,v in((-1,-1),(1,-1),(1,1),(-1,1))]),fill=c,outline=o,width=lw)
    def dot(s,x,y,r,c,o=INK,w=3): d.ellipse(s.P([(x-r,y-r),(x+r,y+r)]),fill=c,outline=o,width=w)
    def line(s,q,c,w): d.line(s.P(q),fill=c,width=w,joint='curve')
    def wall(s,x,doors=(),shut=()):                                         # a bulkhead, with its doors
        h=half(x)-.3; ys=[8-h]
        for y in sorted(doors): ys+=[y-1.1,y+1.1]
        ys.append(8+h)
        for a,b in zip(ys[::2],ys[1::2]): s.line([(x,a),(x,b)],DARK,15)
        for y in shut: s.line([(x,y-1.1),(x,y+1.1)],(150,44,36),9)
    def bale(s,x,y,t=0,c=(222,208,176)): s.box(x,y,1.7,1.3,c,t); s.line([(x-.5*math.cos(t),y-.5*math.sin(t)),(x+.5*math.cos(t),y+.5*math.sin(t))],(140,104,70),5)
    def stairs(s,x,y,w=2.6,h=1.7,hole=0):
        s.box(x,y,w,h,(40,30,26) if hole else (150,110,70))
        for i in range(1,5): s.line([(x-w/2+w*i/5,y-h/2),(x-w/2+w*i/5,y+h/2)],(206,170,120) if hole else (80,54,36),4)
    def grub(s,x,y,c,t=0): s.box(x,y,1.1,.55,c,t,lw=2); s.dot(x+.62*math.cos(t),y+.62*math.sin(t),.2,(120,66,40),w=2)
    def path(s,q):
        q=s.P(q); c=(196,40,40); left=0
        for (a,b),(e,f) in zip(q,q[1:]):
            n=math.hypot(e-a,f-b); k=left
            while k<n: x,y=a+(e-a)*k/n,b+(f-b)*k/n; d.ellipse([x-5,y-5,x+5,y+5],fill=c,outline=(255,250,240)); k+=20
            left=k-n
        (a,b),(e,f)=q[-2:]; t=math.atan2(f-b,e-a); d.polygon([(e+20*math.cos(t+v),f+20*math.sin(t+v)) for v in(0,2.4,-2.4)],fill=c,outline=(255,250,240))
    def num(s,x,y,n): x,y=s.P([(x,y)])[0]; d.ellipse([x-25,y-25,x+25,y+25],fill=(168,28,36),outline=(255,255,255),width=4); d.text((x,y),str(n),font=F(30),fill=(255,255,255),anchor='mm')
    def cast(s,x,y):                                                        # something to conjure here
        x,y=s.P([(x,y)])[0]; d.polygon([(x+r*math.cos(i*math.pi/4-math.pi/2),y+r*math.sin(i*math.pi/4-math.pi/2)) for i in range(8) for r in [(27,13)[i%2]]],fill=(96,70,190),outline=(255,255,255)); d.ellipse([x-6,y-6,x+6,y+6],fill=(255,255,255))
    def plug(s,x,y):
        for i in range(26): s.dot(x+g.uniform(-1.2,1.2),y+g.uniform(-.75,.75),g.uniform(.25,.5),((236,228,206),(214,200,170),(184,84,72))[i%8//3],(150,126,96),1)
    def low(s,up=0):
        x,y=s.P([(46.2,.6 if up else 15.4)])[0]; d.text((x,y),'Lado bajo '+('▲' if up else '▼'),font=F(27),fill=(168,28,36),anchor='mm')
# the deck
k=Deck(110,'La cubierta','Fuera, al viento',floor=(206,170,122))
k.box(5,8,.6,2.6,(120,80,50)); k.dot(6.1,8,1.1,(206,170,122),DARK,8); k.stairs(19,8,2.4,2.,1); k.stairs(33,11.2,2.6,1.8,1)
d.polygon(k.P([(25,7.2),(37,2.2),(42,4.6),(40,6.4),(31,9.2)]),fill=(232,222,196),outline=INK,width=3); k.line([(28,7.6),(38.6,3.7)],(170,140,110),4); k.line([(34.5,3.4),(35.6,5.2),(35.2,6.6),(36.4,7.6)],(252,244,228),9)
k.dot(26,8,1.05,(110,72,44),INK,4); [k.line([(26,8),q],(120,96,70),3) for q in((16,1.2),(16,14.8),(36,13.2))]; k.box(12,3.2,1.7,1.5,(156,112,70),.2); k.box(13.8,3.,1.3,1.3,(170,124,80),-.1)
k.line([(4.,13.2),(4.6,14.6),(4.2,16.3)],(226,206,150),7); k.plug(33,11.2); k.num(22.6,11.4,3); k.path([(33,11.2),(29.5,12.4),(25,12.2),(20.8,9)]); k.path([(8,10),(5.2,12),(4.3,14.6)])
# between decks
k=Deck(740,'El entrepuente','Literas y cocina',1)
k.wall(4,(8,)); k.wall(22.5,(5.2,)); k.wall(36.5,(8,)); k.box(1.9,4.6,1.5,2.2,(150,106,68)); k.box(1.7,11.,1.5,1.2,(120,80,48)); [k.box(40.4+i*1.5,6.-i*.1+j*(3.9-i*.25),.9,3.,(232,222,196)) for i in range(3) for j in(0,1)]
for i in range(5):
    for y in(1.5,14.5): k.box(7.2+i*3.1,y,2.5,1.4,(132,92,60)); k.box(7.2+i*3.1,y,1.9,.95,((176,70,56),(92,120,140),(206,196,170))[(i+(y>5))%3],lw=2)
for x,a,b in((10.3,5.2,8.2),(14.6,8.6,11.8)): k.line([(x,a),(x,b)],DARK,13)
k.box(19,8,2.6,2.2,(110,78,50)); k.stairs(8,4.,2.6,1.7); k.stairs(33,11.2,2.6,1.8)
for x,y,c,t in((12.2,11.8,0,1.5),(13.2,12.6,1,1.2),(16.4,12.2,2,1.7),(17.8,12.6,0,1.4),(12.6,9.6,2,1.6),(27.6,12.8,1,1.5)): k.grub(x,y,((232,224,204),(176,62,54),(138,104,72))[c],t)
k.box(25.4,2.4,2.6,1.7,(70,66,66)); k.dot(25.,2.4,.45,(40,36,36)); k.dot(26.1,2.4,.45,(40,36,36)); k.box(26.6,9.2,3.6,1.8,(160,116,74)); [k.dot(28.4+i*1.1,13.2-.2*i,.42,(150,150,150)) for i in range(3)]; k.box(33.6,3.6,1.5,2.4,(146,104,66))
k.plug(33,11.2); k.cast(35.,9.6); k.num(20.6,3.6,2); k.path([(8,5),(8.6,7),(10.,9.4),(12.4,7.6),(15.8,6.4),(19,5.4),(23,5.2),(26,5.2),(31.4,9.6)])
# the hold, twice
def hold(y,title,sub,up):
    k=Deck(y,title,sub,-1 if up else 1); m=lambda v:16-v if up else v
    k.wall(14,(12.6,),() if up else (12.6,)); k.wall(24,(3.4,12.6)); k.wall(41,(11.6,)); k.stairs(10.4,3.2)
    d.polygon(k.P([(-.4,10.2),(1.3,10.8),(2.2,11.8),(1.2,12.4),(.8,13.6),(-.4,13.4)]),fill=(252,244,228),outline=INK,width=4)
    for x,v,t in((5,13,.1),(7,13.4,-.1),(9.6,13,.2)): k.bale(x,m(v) if not up else 16-v+.2,t)
    e=[(21.5,0),(21.9,2),(21.4,4),(21.8,6),(21.5,8),(21.9,10),(21.4,12),(21.8,14),(21.5,16)]; h=8-half(22)+.55; q=[(a,max(h,min(16-h,b))) for a,b in e]; k.poly(q+[(a+1.7+.2*(i%2),b) for i,(a,b) in reversed(list(enumerate(q)))])
    if up: [k.box(22.4,11.3+i*.62,2.6,.5,(206,232,242),.03*(i%3-1),(90,140,170),2) for i in range(5)]
    else: k.cast(22.4,8.6); k.cast(15.6,11.)
    for i in range(14): k.dot(15.3+(i%7)*.88,m(14.2-(i//7)*.95-.25*(i%2)),.5,((128,122,112),(150,142,130),(106,100,94))[i%3],w=2)
    k.dot(19,8,.9,(150,110,70)); [k.line([(18.5,7.6+i*.4),(19.5,7.6+i*.4)],(80,54,36),4) for i in range(3)]
    for x,v,t in((25.3,12.5,.15),(27.6,13.6,0),(30,13.2,.1),(32.2,13.6,-.1),(34.8,13.2,.05),(37.4,12.5,-.25),(39.7,11.5,-.5),(28.8,11.8,.3),(33.4,11.6,-.2)): k.bale(x,m(v),t,((222,208,176),(196,84,70),(160,126,90))[int(x*3)%3])
    k.box(44.4,8,.5,3.6,(120,80,50)); k.dot(44.4,6.2,.5,(150,44,36)); k.num(4.6,7.4,1); k.num(16.4,6.2,4); k.num(28,8.6 if up else 5.4,5) ; k.num(43.2,10.4 if up else 5.,6)
    if not up:                                                              # the moth, over her bales
        for a in(1,-1): d.polygon(k.P([(33,7),(31.2,7+a*3.1),(34.6,7+a*3.4),(35,7+a*.4)]),fill=(236,226,202),outline=INK,width=3); d.polygon(k.P([(34.4,7),(35.6,7+a*2.4),(37.2,7+a*1.5),(36,7)]),fill=(218,204,174),outline=INK,width=3); k.line([(32.4,7+a*1.4),(34.6,7+a*2)],(150,120,90),3)
        d.ellipse(k.P([(32.4,6.3),(36.4,7.7)]),fill=(244,238,222),outline=INK,width=3); k.dot(32.3,7,.45,(200,184,154),w=2)
        k.path([(1.4,11.6),(4,9.4),(7.6,7),(9.2,4.2)]); k.path([(19,7),(21.,3.8),(24,3.4),(29,3.8)])
    else: k.path([(19,9),(21.4,12),(24,12.6),(33,12.4),(41,11.6),(43,9)]); k.path([(18,9),(16.6,11.8),(14,12.6),(8,12.4),(3.4,11.8)])
    k.low(up)
hold(1380,'La bodega, como la encuentras','Los fardos tapan la puerta del freno',0)
hold(2010,'La bodega, con las piedras al otro lado','Se abre el freno, y un atajo a la salida',1)
# legend
x0=X+50*U+110; y=70; d.text((X,H-70),'La Galana mide por dentro lo mismo que por fuera: 50 × 16 casillas',font=F(27),fill=(110,92,80))
for n,(a,b) in enumerate((('La bodega rota','Entras por el agujero del casco'),('Literas y cocina','Los gusanos ruedan: ponte tras un tabique'),('La cubierta','Mueve el mástil y se inclina el carro'),('El lastre','Las piedras deciden hacia dónde descansa'),('La bodega grande','La polilla, con los fardos sueltos'),('El freno','Lo que Gudmar dejó escrito')),1):
    d.ellipse([x0,y,x0+50,y+50],fill=(168,28,36),outline=(255,255,255),width=4); d.text((x0+25,y+25),str(n),font=F(30),fill=(255,255,255),anchor='mm'); d.text((x0+70,y-6),a,font=F(36),fill=INK); d.text((x0+70,y+40),b,font=F(27),fill=(110,92,80)); y+=112
for i in range(5): d.ellipse([x0+i*14,y+16,x0+10+i*14,y+26],fill=(196,40,40))
d.text((x0+84,y),'Por dónde vas',font=F(32),fill=INK); d.polygon([(x0+33+r*math.cos(i*math.pi/4-math.pi/2),y+130+r*math.sin(i*math.pi/4-math.pi/2)) for i in range(8) for r in [(27,13)[i%2]]],fill=(96,70,190)); d.ellipse([x0+27,y+124,x0+39,y+136],fill=(255,255,255)); d.text((x0+84,y+108),'Aquí se conjura',font=F(32),fill=INK); d.line([(x0+4,y+76),(x0+64,y+76)],fill=(150,44,36),width=10); d.text((x0+84,y+54),'Atrancada por el otro lado',font=F(32),fill=INK)
# cut across
def cut(cx,cy,a,title,sub):
    R=lambda q:[(cx+(u*math.cos(a)-v*math.sin(a))*34,cy+(u*math.sin(a)+v*math.cos(a))*34) for u,v in q]; L=lambda q,c,w:d.line(R(q),fill=c,width=w)
    d.polygon([(cx-190,cy+250),(cx-90,cy+176),(cx+10,cy+150),(cx+110,cy+182),(cx+200,cy+250)],fill=(128,122,112),outline=INK,width=4)
    q=[(-7,-4),(7,-4),(6.4,1),(4.2,4.6),(-4.2,4.6),(-6.4,1)]; d.polygon(R(q),fill=(214,178,130)); L(q+[q[0]],DARK,15); L([(-6.8,-.6),(6.8,-.6)],DARK,10); L([(0,-8),(0,-4)],(110,72,44),20)
    s=1 if a>0 else -1
    for i,(u,v) in enumerate(((3.3,4.),(2.3,4.1),(4.2,3.1),(3.2,3.),(1.3,4.1))): x,y=R([(s*u,v)])[0]; d.ellipse([x-18,y-18,x+18,y+18],fill=(128,122,112),outline=INK,width=3)
    for u in(5.4,3.7): d.polygon(R([(s*u-.8,-2.),(s*u+.8,-2.),(s*u+.8,-.8),(s*u-.8,-.8)]),fill=(176,62,54),outline=INK,width=3)
    for p in((-2.4,-3.8),(-1.6,-.3)): x,y=R([p])[0]; d.line([(x,y),(x,y+44)],fill=INK,width=3); d.ellipse([x-11,y+38,x+11,y+62],fill=(250,206,96),outline=INK,width=3)
    d.text((x0,cy-360),title,font=F(34),fill=INK); d.text((x0,cy-316),sub,font=F(27),fill=(110,92,80))
cut(x0+390,1380,.3,'Cortada, como la encuentras','La lámpara cuelga recta: así ves cuánto se inclina'); cut(x0+390,2040,-.3,'Cortada, con las piedras al otro lado','Todo lo suelto se va con ellas')
im.save(sys.argv[1],quality=92); print(im.size)
