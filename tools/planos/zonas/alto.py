import sys,math,random,os
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from PIL import Image,ImageDraw,ImageFont,ImageFilter
q=8; W,H=220*q,185*q; random.seed(11)
F=lambda n: ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',n)
im=Image.new('RGB',(W,H),(150,166,96)); d=ImageDraw.Draw(im)
def curve(p):
    p=[(x*q,y*q) for x,y in p]; o=[]; p=[p[0]]+p+[p[-1]]
    for i in range(1,len(p)-2):
        for t in range(40):
            t/=40; o.append(tuple(.5*(2*p[i][j]+(p[i+1][j]-p[i-1][j])*t+(2*p[i-1][j]-5*p[i][j]+4*p[i+1][j]-p[i+2][j])*t*t+(3*p[i][j]-p[i-1][j]-3*p[i+1][j]+p[i+2][j])*t**3) for j in(0,1)))
    return o+[p[-1]]
def thick(p,c,w):
    for (x,y),(u,v) in zip(p,p[1:]):
        n=int(math.hypot(u-x,v-y)/3)+1
        for i in range(n):
            a,b=x+(u-x)*i/n,y+(v-y)*i/n; d.ellipse([a-w/2,b-w/2,a+w/2,b+w/2],fill=c)
def field(x,y,w,h,ang=0,kind='t'):
    c={'t':(226,194,96),'b':(176,168,112),'v':(150,140,84)}[kind]
    ca,sa=math.cos(ang),math.sin(ang); R=lambda a,b:((x+a*ca-b*sa)*q,(y+a*sa+b*ca)*q)
    d.polygon([R(-w/2,-h/2),R(w/2,-h/2),R(w/2,h/2),R(-w/2,h/2)],fill=c,outline=(104,116,62),width=6)
    m={'t':(204,168,74),'b':(162,154,100),'v':(92,116,62)}[kind]; s=1.1 if kind!='v' else 2
    a=-w/2+s
    while a<w/2-.3: d.line([R(a,-h/2+1),R(a,h/2-1)],fill=m,width=3 if kind!='v' else 7); a+=s
for f in [(82,30,34,18,-.06),(82,60,30,24,.05),(121,38,30,26,.04),(155,52,30,18,-.05),(121,112,34,26,-.05),(82,126,30,24,.06),(158,112,28,22,.05),(158,142,30,20,-.04),(120,143,32,20,.03),(190,66,24,16,.06),(192,138,26,20,.05),(118,64,24,14,0)]: field(*f)
for f in [(82,172,30,18,-.04),(120,172,32,18,.03),(163,171,30,18,-.03),(197,170,26,20,.05)]: field(*f)
for f in [(82,150,28,14,0),(152,28,20,12,0)]: field(*f,kind='b')
for f in [(50,132,24,10,.2),(46,146,24,10,.15)]: field(*f,kind='v')
river=curve([(-4,20),(30,13),(70,11),(120,16),(170,10),(226,18)])
thick(river,(58,96,124),92); thick(river,(92,142,176),78)
# colina de la torre
# (la torre está al otro lado del río: colegio.py)
road=curve([(15,190),(22,164),(28,140),(30,112),(40,90),(66,82),(100,88),(140,84),(180,82),(224,80)])
for p in (curve([(140,84),(139,60),(138,34),(136,17),(136,-4)]),curve([(148,84),(142,104),(140,130),(142,160),(142,190)]),curve([(30,118),(40,121)]),curve([(180,82),(196,100),(202,108)]),curve([(170,82),(178,60),(188,42)])): thick(p,(174,144,98),17)
thick(road,(150,118,78),36); thick(road,(190,160,112),26)
d.rectangle([133*q,8*q,139*q,24*q],fill=(150,112,72),outline=(70,50,36),width=5)
def tree(x,y,r=2.2):
    d.ellipse([(x-r)*q,(y-r)*q,(x+r)*q,(y+r)*q],fill=random.choice([(74,104,58),(86,116,62),(66,96,56)]),outline=(42,62,38),width=2)
for i in range(120):
    a,b=random.gauss(194,9),random.gauss(36,6)
    if math.hypot(a-191,b-37)>6 and 24<b<54 and a<222 and abs(a-(178+(60-b)*.55))>3: tree(a,b)
for i in range(46): tree(random.uniform(1,18),random.uniform(28,96),2)
for i in range(80):
    a,b=random.gauss(34,10),random.gauss(50,9)
    if a<60 and 27<b<72: tree(a,b)
def house(x,y,w,h,c=(150,84,58),a=0):
    ca,sa=math.cos(a),math.sin(a); R=lambda u,v:((x+u*ca-v*sa)*q,(y+u*sa+v*ca)*q)
    d.polygon([R(-w/2,-h/2),R(w/2,-h/2),R(w/2,h/2),R(-w/2,h/2)],fill=c,outline=(58,38,32),width=4); d.line([R(-w/2,0),R(w/2,0)],fill=(58,38,32),width=3)
house(150,75,15,9,(172,70,52))
for x,y,a in((132,76,.05),(126,93,-.05),(134,94,.02),(156,93,.05),(164,92,-.04),(163,74,0),(170,75,.05),(141,95,0)): house(x,y,6,5,a=a)
for x,y in((96,46),(98,134),(160,38),(174,126),(68,46)): house(x,y,7,5); house(x+6,y+5,4,4,(132,96,66))
house(120,22,6,5,(118,98,86)); d.ellipse([122.5*q,19*q,127.5*q,24*q],outline=(84,58,40),width=6)
house(52,120,12,8,(120,104,112)); house(61,121,5,9,(120,104,112))
house(191,37,10,7,(96,82,104)); house(208,90,6,5,(92,100,130))
for i in range(5):
    for j in range(3): d.rectangle([(200+i*3)*q,(108+j*3.4)*q,(201.2+i*3)*q,(110+j*3.4)*q],fill=(206,204,196),outline=(80,78,76),width=2)

d.polygon([(8*q,106*q),(18*q,103*q),(22*q,110*q),(15*q,116*q),(7*q,113*q)],fill=(170,164,150),outline=(76,70,62),width=6)
# campo de los viajeros
d.ellipse([58*q,90*q,92*q,106*q],fill=(190,172,118),outline=(140,122,80),width=4)
for i in range(5): house(64+i*5.4,101-abs(i-2)*.7,4,2.4,random.choice([(176,72,60),(70,110,130),(196,150,70)]))
# muralla
d.ellipse([220*q-5*q,(80-600)*q,220*q+1200*q,(80+600)*q],fill=(176,160,140),outline=(80,66,58),width=12)
d.rectangle([212*q,76*q,220*q,84*q],fill=(140,122,108),outline=(66,52,46),width=6)
# piedras
k=0; gone={1,3,9,10}
for i in range(-7,10):
    a=math.pi+i*math.tau/122; x,y=350+240*math.cos(a),80+240*math.sin(a)
    if not 0<y<185: continue
    X,Y=x*q,y*q
    if k in gone:
        g=Image.new('L',im.size,0); ImageDraw.Draw(g).ellipse([X-44,Y-44,X+44,Y+44],fill=235); g=g.filter(ImageFilter.GaussianBlur(7)); im.paste((50,40,36),(0,0),g); d=ImageDraw.Draw(im)
    else: d.ellipse([X-11,Y-11,X+11,Y+11],fill=(120,122,134),outline=(34,32,38),width=4)
    k+=1
if os.environ.get('CLEAN'): im.save(sys.argv[1]); sys.exit()
f=F(30)
def num(n,x,y):
    X,Y=x*q,y*q; d.ellipse([X-25,Y-25,X+25,Y+25],fill=(158,34,34),outline=(255,248,232),width=4); d.text((X,Y),str(n),font=f,fill='white',anchor='mm')
for n,x,y in((1,150,66),(2,36,52),(3,96,40),(4,124,28),(5,56,110),(6,191,28),(7,207,122),(8,14,98),(9,75,88),(10,200,92),(11,110,100),(12,82,150)): num(n,x,y)
L=560; o=Image.new('RGB',(W+80,H+130+L),(251,244,226)); o.paste(im,(40,100)); d=ImageDraw.Draw(o)
d.rectangle([37,97,43+W,103+H],outline=(90,72,58),width=5)
d.text((40,22),'El Alto y la campiña de la capital',font=F(50),fill=(48,36,34))
def tag(t,x,y,s=28):
    b=d.textbbox((x,y),t,font=F(s),anchor='mm'); d.rectangle([b[0]-10,b[1]-8,b[2]+10,b[3]+8],fill=(252,246,228),outline=(120,90,70),width=2); d.text((x,y),t,font=F(s),fill=(48,36,34),anchor='mm')
tag('Al Colegio y a la costa',40+154*q,100+4*q); tag('A los llanos y al Risco',40+40*q,100+181.5*q); tag('Al camino de la piedra',40+161*q,100+181.5*q); tag('La capital',40+209*q,100+72*q)
leg=['El pueblo del trigo, con el granero grande (se sube, y se ve todo de frente)','El bosque del oeste, con la manada','Las granjas: cinco, repartidas por el trigo','El molino de agua, junto al puente','El monasterio de las viñas','El pabellón de caza del rey, en su bosque','El cementerio, con su guarda despierto','La roca plana, con el cofre y la carta','El campo de los viajeros','La caseta del recaudador, en la puerta','La fila de piedras: gris, en su sitio; negro, sacada','Barbechos: campos sin trigo, donde pelear sin quemar nada']
for i,t in enumerate(leg):
    x=60+(i//6)*(W//2+20)-0; y=H+150+(i%6)*78
    d.ellipse([x,y,x+50,y+50],fill=(158,34,34)); d.text((x+25,y+25),str(i+1),font=f,fill='white',anchor='mm')
    s=28
    while d.textlength(t,font=F(s))>W//2-70: s-=1
    d.text((x+66,y+25),t,font=F(s),fill=(48,36,34),anchor='lm')
o.save(sys.argv[1]); print(o.size)
