"""The exiles' village as it is seen from the point across the cove: python tools/planos/zonas/desterrados_frente.py <out.jpg>"""
import sys,math,random
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
W,H=2400,1560; X0,Y0=40,90; INK=(44,34,30); F=lambda z:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z); g=random.Random(5)
mix=lambda a,b,t:tuple(int(a[i]+(b[i]-a[i])*t) for i in range(3))
m=Image.new('RGB',(W,H)); d=ImageDraw.Draw(m)
for y in range(H): d.line([0,y,W,y],fill=mix((118,170,214),(222,234,232),min(1,y/300)))
def soft(f,c,r,a=255): q=Image.new('L',(W,H)); f(ImageDraw.Draw(q)); global d; m.paste(c,(0,0),q.filter(ImageFilter.GaussianBlur(r)).point(lambda v:v*a//255)); d=ImageDraw.Draw(m)
LIP=lambda x:150+14*math.sin(x/170)+9*math.sin(x/61+1); FOOT=lambda x:1270+12*math.sin(x/130)
wall=[(0,LIP(0))]+[(x,LIP(x)) for x in range(0,W+1,20)]+[(x,FOOT(x)) for x in range(W,-1,-20)]
# the wall: pale bands, sheer
mk=Image.new('L',(W,H)); ImageDraw.Draw(mk).polygon(wall,fill=255); rk=Image.new('RGB',(W,H),(206,192,162)); rd=ImageDraw.Draw(rk); y=120
while y<1320:
    h=g.uniform(20,58); c=g.choice(((214,202,174),(200,186,156),(190,174,146),(220,208,182),(206,188,154))); q=[(x,y+8*math.sin(x/190+y*.02)+5*math.sin(x/57+y)) for x in range(0,W+1,24)]; rd.polygon(q+[(W,y+h+30),(0,y+h+30)],fill=c); rd.line(q,fill=mix(c,(110,92,76),.35),width=3); y+=h
for _ in range(210): x,y=g.uniform(0,W),g.uniform(230,1240); l=g.uniform(14,60); rd.line([(x,y),(x+g.uniform(-8,8),y+l*.5),(x+g.uniform(-10,10),y+l)],fill=(166,148,122),width=3)
m.paste(rk,(0,0),mk); d=ImageDraw.Draw(m)
soft(lambda q:[q.polygon([(0,0),(300-i*40,0),(200-i*40,H),(0,H)],fill=50+i*20) for i in range(5)],(96,80,76),60,150); soft(lambda q:[q.polygon([(W,0),(2150+i*40,0),(2260+i*30,H),(W,H)],fill=50+i*20) for i in range(5)],(96,80,76),60,130)   # the cove closes round on both sides
# the lip: grass, and the hollow under it that hides them from above
soft(lambda q:q.rectangle([180,196,2120,300],fill=255),(92,76,68),26,190)
for x in range(0,W+1,6): d.line([(x,LIP(x)-10),(x,LIP(x)+20+7*math.sin(x/23))],fill=(158,176,104),width=7)
for _ in range(900): x=g.uniform(0,W); l=g.uniform(14,34); d.line([(x,LIP(x)-4),(x-l*.8,LIP(x)-4-l*.7)],fill=g.choice(((150,168,96),(190,186,120),(128,152,84))),width=4)
# the cleft, with the gardens in it
d.polygon([(1180,LIP(1180)+4),(1268,LIP(1268)+4),(1290,420),(1276,700),(1306,1000),(1170,1000),(1196,700),(1160,420)],fill=(84,70,64),outline=(70,56,50))
for y in range(300,1000,74):
    d.rectangle([1180,y,1280,y+14],fill=(126,92,64),outline=(70,50,40),width=3)
    for x in range(1190,1276,17): r=g.uniform(8,14); d.ellipse([x-r,y-r*1.5,x+r,y+4],fill=g.choice(((104,156,78),(128,172,86),(88,138,72))),outline=(56,88,48),width=2)
    for x in range(1196,1276,30): d.ellipse([x-4,y-14,x+4,y-6],fill=g.choice(((214,84,62),(236,186,76))))
# three ledges
LED=[(250,1120,520),(1340,2010,560),(330,1110,790),(1350,1900,840),(420,1120,1040)]
for a,b,y in LED:
    soft(lambda q:q.rounded_rectangle([a-10,y-172,b+10,y],40,fill=255),(104,86,76),12,200); d.polygon([(a-34,y),(b+34,y),(b+12,y+26),(b-60,y+40),(a+70,y+40),(a-10,y+24)],fill=(188,172,142),outline=(96,80,68)); d.line([a-34,y,b+34,y],fill=(238,228,200),width=6)
COL=((196,104,76),(82,138,142),(214,170,84),(146,112,154),(118,148,98)); PL=((240,230,206),(232,216,184),(224,206,176),(244,236,218))
def house(x,y,w,h,c,i):
    d.pieslice([x,y-h-w*.22,x+w,y-h+w*.26],180,360,fill=mix(c,(255,240,220),.1),outline=(86,62,50),width=4); d.rectangle([x,y-h,x+w,y],fill=PL[i%4],outline=(86,62,50),width=4); d.rectangle([x,y-h-3,x+w,y-h+9],fill=c,outline=(86,62,50),width=3)
    u=x+w*(.2 if i%2 else .6); d.pieslice([u,y-76,u+36,y-40],180,360,fill=c,outline=(70,50,42),width=3); d.rectangle([u,y-58,u+36,y],fill=c,outline=(70,50,42),width=3); d.ellipse([u+25,y-34,u+30,y-29],fill=(246,222,150))
    v=x+w*(.62 if i%2 else .16); d.rectangle([v,y-66,v+30,y-34],fill=(255,216,122),outline=(86,62,50),width=4); d.line([v+15,y-66,v+15,y-34],fill=(86,62,50),width=3)
def who(x,y,c,s=1.15,wings=0):
    if wings: [d.polygon([(x,y-17*s),(x+k*30*s,y-36*s),(x+k*40*s,y-20*s),(x+k*22*s,y-10*s)],fill='white',outline=(90,80,90)) for k in(-1,1)]
    d.polygon([(x-7*s,y),(x-4*s,y-16*s),(x+4*s,y-16*s),(x+7*s,y)],fill=c,outline=(60,44,44)); d.ellipse([x-5*s,y-27*s,x+5*s,y-16*s],fill=(222,170,136),outline=(60,44,44),width=2); d.line([(x+2*s,y-27*s),(x+7*s,y-34*s)],fill=(250,246,236),width=5)   # a feather in the hair, all of them
i=0
for a,b,y in(LED[0],LED[2],LED[3],LED[1]):
    x=a+12
    while x<b-96:
        w=g.randrange(92,128)
        if not(y==520 and x<470 and x+w>376) and not(y==840 and x<1590 and x+w>1530) and not(y==790 and 640<x+w/2<860) and not(y==560 and x>1790): house(x,y,w,g.randrange(96,124),COL[i%5],i); i+=1
        x+=w+g.randrange(16,38)
# the meeting place, in a great hollow
d.pieslice([650,636,852,880],180,360,fill=(70,52,46),outline=(90,70,58),width=5); d.rectangle([652,758,850,789],fill=(70,52,46)); soft(lambda q:q.ellipse([690,690,812,800],fill=255),(255,176,84),18,200); d.polygon([(736,788),(751,746),(766,788)],fill=(250,150,60)); [who(x,789,COL[k%5]) for k,x in enumerate((690,712,792,818))]
# where the wings are made
def wing(x,y,s,c,old=False):
    for k in(-1,1):
        q=[(x,y),(x+k*34*s,y-26*s),(x+k*96*s,y-18*s),(x+k*76*s,y+6*s),(x+k*52*s,y+2*s),(x+k*34*s,y+14*s),(x,y+12*s)]; d.polygon(q,fill=c,outline=(104,72,50),width=max(2,int(4*s))); [d.line([(x,y+2*s),p],fill=(132,92,62),width=max(2,int(4*s))) for p in q[1:5]]
    if old: d.rectangle([x-26*s,y+18*s,x+26*s,y+36*s],fill=(206,178,128),outline=(90,64,46),width=2); d.line([x-17*s,y+27*s,x+17*s,y+27*s],fill=(90,64,46),width=3)
d.rectangle([470,900,1080,1039],fill=(112,84,66),outline=(80,58,48),width=5); d.polygon([(450,904),(1100,904),(1060,876),(490,876)],fill=(178,126,84),outline=(80,58,48)); d.rectangle([500,1000,760,1012],fill=(186,138,92),outline=(80,58,48),width=3); d.rectangle([820,1000,1050,1012],fill=(186,138,92),outline=(80,58,48),width=3)
wing(630,958,1.05,(244,234,206)); wing(930,962,1,(226,206,166)); [who(x,1039,COL[k%5]) for k,x in enumerate((520,790,1066))]
# the wings of those who didn't come back, each with its name
d.line([(1800,388),(1900,404),(2010,402),(2130,386)],fill=(90,64,46),width=5);
for x,y,c in((1846,420,(214,204,182)),(1940,434,(196,182,158)),(2042,424,(222,214,194))): wing(x,y,.44,c,True)
d.line([(1800,388),(1800,560)],fill=(110,78,54),width=9); d.line([(2130,386),(2130,600)],fill=(110,78,54),width=9)
# the ramp, and one who tries it; it is drawn in when the shadow comes
d.polygon([(1830,560),(2260,498),(2264,516),(1830,584)],fill=(176,130,86),outline=(84,60,46)); [d.line([(1830+k*36,560-k*5.2),(1832+k*36,582-k*5.5)],fill=(104,74,52),width=4) for k in range(12)]; d.line([(1900,574),(2000,700)],fill=(110,78,54),width=10); d.line([(2070,548),(2000,700)],fill=(110,78,54),width=10)
wing(2290,372,1.0,(246,238,214)); who(2290,396,(196,104,76),1.3); [d.arc([2180+k*50,640+k*60-v,2240+k*50,900+k*60-v],200,320,fill='white',width=5) for k in range(3) for v in(0,150)]; who(1960,542,(82,138,142)); who(2040,530,(146,112,154))
# ladders, rope bridges
def ladder(x,a,b): [d.line([(x+u,a),(x+u,b)],fill=(112,80,56),width=6) for u in(-13,13)]; [d.line([(x-13,y),(x+13,y)],fill=(140,102,70),width=5) for y in range(int(a)+10,int(b),17)]
def bridge(a,b):
    q=[(a[0]+(b[0]-a[0])*t/20,a[1]+(b[1]-a[1])*t/20+34*math.sin(math.pi*t/20)) for t in range(21)]; d.line(q,fill=(110,78,54),width=8); d.line([(x,y-34) for x,y in q],fill=(150,116,80),width=4); [d.line([(x,y),(x,y-34)],fill=(150,116,80),width=3) for x,y in q[::2]]
ladder(606,540,790); ladder(1010,812,1040); ladder(1560,584,840); ladder(880,1064,FOOT(880)+14); bridge((1120,520),(1340,560)); bridge((1110,790),(1350,840))
# the dry well: the way down from above
d.rectangle([404,LIP(404)+6,446,520],fill=(72,58,54),outline=(110,92,78),width=4); ladder(425,LIP(425)+4,520); d.rectangle([386,LIP(404)-34,464,LIP(404)+6],fill=(190,178,152),outline=(90,76,64),width=5); who(425,404,(118,148,98))
# the watcher's bell: its cord comes down from the lip
d.line([(212,LIP(212)+20),(262,372),(330,388)],fill=(112,84,60),width=4); d.line([(330,388),(330,519)],fill=(110,78,54),width=9); d.line([(330,390),(368,390)],fill=(110,78,54),width=8); d.pieslice([350,394,384,436],180,360,fill=(222,178,84),outline=(96,70,40),width=4); d.polygon([(350,415),(384,415),(390,428),(344,428)],fill=(222,178,84),outline=(96,70,40)); d.ellipse([362,426,373,437],fill=(120,88,50))
# the beach and what the island throws away
q=Image.new('L',(W,H)); e=ImageDraw.Draw(q); e.polygon([(x,FOOT(x)-6) for x in range(0,W+1,20)]+[(x,1408+14*math.sin(x/150)) for x in range(W,-1,-20)],fill=255); m.paste((230,214,170),(0,0),q); d=ImageDraw.Draw(m)
for _ in range(120):
    x,y=g.uniform(160,2240),g.uniform(1290,1384); w,h=g.uniform(14,52),g.uniform(8,22); a=g.uniform(-.5,.5); c=g.choice(((118,132,176),(150,110,74),(216,208,190),(132,112,168),(96,150,152),(170,126,84))); d.polygon([(x+u*math.cos(a)-v*math.sin(a),y+u*math.sin(a)+v*math.cos(a)) for u,v in((-w/2,-h/2),(w/2,-h/2),(w/2,h/2),(-w/2,h/2))],fill=c,outline=(84,68,58))
d.polygon([(420,1380),(470,1288),(520,1380)],fill=(118,132,176),outline=(64,60,84)); d.rectangle([436,1378,504,1392],fill=(236,230,218),outline=(84,68,58))
d.rounded_rectangle([1180,1322,1246,1368],8,fill=(206,60,54),outline=(80,30,30),width=4); d.line([1213,1322,1213,1368],fill=(250,236,200),width=6); d.line([1180,1344,1246,1344],fill=(250,236,200),width=6); who(1290,1372,(146,112,154),1.3); who(900,1376,(214,170,84),1.2)
for k in range(8): y=1404+k*21; d.polygon([(x,y+9*math.sin(x/(90+k*9)+k*2)) for x in range(0,W+1,20)]+[(W,H),(0,H)],fill=mix((150,196,206),(70,126,160),k/7)); d.line([(x,y+9*math.sin(x/(90+k*9)+k*2)) for x in range(0,W+1,20)],fill=(232,242,240) if k==0 else mix((190,218,222),(96,150,178),k/7),width=7 if k==0 else 3)
# life: who sits out, a child who flies, and jars that go up by themselves
for a,b,y,n in((280,1100,520,7),(360,620,790,4),(880,1090,790,3),(1380,1880,840,6),(1370,1760,560,5)): [who(g.uniform(a,b),y,g.choice(COL)) for _ in range(n)]
who(1450,700,(214,170,84),1.05,1); who(1620,720,(196,104,76),.95,1)
for x,y,a in((950,420,0),(980,392,1),(1016,414,2)): soft(lambda q:q.ellipse([x-22,y-22,x+22,y+22],fill=255),(190,240,246),8,190); d.ellipse([x-12,y-12,x+12,y+14],fill=((190,112,76),(92,140,140),(214,176,96))[a],outline=(70,50,42),width=3); d.rectangle([x-6,y-20,x+6,y-11],fill=((190,112,76),(92,140,140),(214,176,96))[a],outline=(70,50,42),width=2)
for x,y in((500,400),(740,400),(1480,440),(560,670)):
    soft(lambda q:[q.ellipse([x-10-k*9+math.sin(k)*6,y-k*26-14,x+12-k*5+math.sin(k)*6+k*5,y-k*26+14],fill=230-k*24) for k in range(8)],(246,244,238),7,150)
for x in range(1470,1740,38): d.line([(x,662),(x+30,664)],fill=(110,84,64),width=3)
d.line([(1400,648),(1560,664),(1740,650)],fill=(110,84,64),width=3); [d.polygon([(x,660),(x+24,660),(x+22,690),(x+2,692)],fill=c,outline=(90,66,54)) for x,c in zip(range(1660,1730,30),COL)]
im=Image.new('RGB',(W+900,H+130),(252,244,228)); im.paste(m,(X0,Y0)); d=ImageDraw.Draw(im); d.rectangle([X0,Y0,X0+W,Y0+H],outline=(66,48,38),width=6); d.text((X0,14),'Lo que ves desde el mirador: el pueblo, de frente',font=F(54),fill=INK)
def N(x,y,t): X,Y=X0+x,Y0+y; d.ellipse([X-29,Y-29,X+29,Y+29],fill=(166,28,34),outline='white',width=4); d.text((X,Y-2),t,font=F(34),fill='white',anchor='mm')
for q in((352,230,'1'),(1700,250,'2'),(1222,252,'3'),(1060,392,'4'),(752,660,'5'),(1120,930,'6'),(2060,612,'7'),(1750,420,'8'),(1530,742,'9'),(1222,1290,'10'),(270,436,'11')): N(*q)
X=X0+W+66; Y=Y0+20
for i,(a,b) in enumerate((('El pozo seco','Por aquí se entra'),('El borde','Sobresale, y los tapa desde arriba'),('Los huertos','En la grieta. La luz entra por arriba'),('Las jarras que suben solas','Creen que están mal hechos. Es magia,\ny tienen muchísima'),('El fuego','Aquí se juntan. Lo apagan cuando pasa\nla sombra'),('Donde hacen las alas','De madera y tela'),('El salto','El viento del mar los levanta. Se recoge\ncuando viene la isla'),('Los que no volvieron','Sus alas de repuesto, con su nombre'),('Los hijos que vuelan','Con la sombra encima, no los dejan salir'),('El paquete','Cae uno en cada vuelta. Alguien de arriba\nse acuerda'),('La campanilla','Una cuerda llega hasta la caseta del\nvigilante: un tirón, y todos a casa'))):
    d.ellipse([X-27,Y,X+27,Y+54],fill=(166,28,34),outline='white',width=3); d.text((X,Y+25),str(i+1),font=F(29),fill='white',anchor='mm'); d.text((X+46,Y-8),a,font=F(38),fill=INK); d.multiline_text((X+46,Y+42),b,font=F(30),fill=(96,80,66),spacing=6); Y+=122+38*b.count('\n')
im.save(sys.argv[1],quality=90); print(im.size)
