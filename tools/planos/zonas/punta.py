# The Punta Verde, the end of the land east of the hanging wood: python tools/planos/zonas/punta.py out.png  (CLEAN=1: no numbers or frame)
import math,random,os,sys
from PIL import Image,ImageDraw,ImageFont,ImageFilter
S=8; MW,MH=140,230; X0,Y0=40,80; g=random.Random(11); CLEAN=os.environ.get('CLEAN'); INK=(44,32,26)
F=lambda z:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z)
def sm(p,n=12):
    o=[]; q=[p[0]]+p+[p[-1]]
    for i in range(1,len(q)-2):
        for k in range(n):
            t=k/n; o.append(tuple(.5*(2*q[i][j]+(q[i+1][j]-q[i-1][j])*t+(2*q[i-1][j]-5*q[i][j]+4*q[i+1][j]-q[i+2][j])*t*t+(3*q[i][j]-q[i-1][j]-3*q[i+1][j]+q[i+2][j])*t**3) for j in(0,1)))
    return o+[p[-1]]
P=lambda p:[(x*S,y*S) for x,y in p]; C=(66,106)          # the stag's clearing
green=lambda x,y: max(0,min(1,1.12-math.hypot(x-C[0],(y-C[1])*.8)/66))*min(1,x/16)   # how green: none at the wood's border
m=Image.new('RGB',(MW*S,MH*S),(112,96,70)); d=ImageDraw.Draw(m)
for _ in range(420):
    x,y=g.uniform(0,MW),g.uniform(0,MH); r=g.uniform(4,11); c=g.choice(((104,92,58),(126,104,70),(110,88,72),(98,94,62))); k=green(x,y); e=g.choice(((98,136,64),(110,146,72),(88,126,66)))
    d.ellipse([(x-r)*S,(y-r)*S,(x+r)*S,(y+r)*S],fill=tuple(int(a+(b-a)*k) for a,b in zip(c,e)))
m=m.filter(ImageFilter.GaussianBlur(22)); d=ImageDraw.Draw(m)
def way(p,w,c):
    for x,y in sm(p,40): d.ellipse([(x-w/2)*S,(y-w/2)*S,(x+w/2)*S,(y+w/2)*S],fill=c)
# the brook, from the foot of the mountain to the hidden cove
N=[(0,2),(18,14),(34,30),(50,47),(66,64),(82,82),(91,91),(90,96),(85,99),(83,105),(87,111),(95,111),(100,105),(103,104),(110,111),(120,121),(130,136),(134,146)]; Z=[(131,154),(120,163),(104,173),(84,186),(66,197),(50,206),(30,219)]
bed=[(46,157),(52,146),(50,134),(58,122),(64,110),(74,104),(80,105),(86,105)]
way(bed,3.2,(58,100,136)); way(bed,2.2,(84,140,176)); d.ellipse([56*S,99*S,76*S,113*S],fill=(58,100,136)); d.ellipse([57*S,100*S,75*S,112*S],fill=(84,140,176))
coast=sm(N+Z); d.polygon(P(coast+[(0,230),(0,300),(300,300),(300,-40),(0,-40)]),fill=(48,92,136)); d.line(P(coast),fill=(228,216,176),width=16); d.line(P(coast),fill=(80,66,52),width=7)
d.line(P(sm([(84.6,102),(84.4,106),(87,109.4)])),fill=(224,206,160),width=20)
# the mountain that parts it from the crag, narrower toward the sea
top=sm([(0,116),(12,122),(24,132),(38,150),(50,162),(62,176),(72,192)]); low=sm([(30,178),(42,186),(52,196),(58,202)])
q=top+[(72,193.6),(66,197),(58,201.6)]+low[::-1]+[(0,148),(0,116)]
d.polygon(P(q),fill=(84,80,76)); d.line(P(top),fill=(52,48,46),width=9); d.line(P(low),fill=(52,48,46),width=9)
# the corner that is already the crag's map
if True:
    import subprocess,tempfile; t=os.path.join(tempfile.gettempdir(),'risco-c.png'); subprocess.run([sys.executable,'tools/planos/zonas/risco.py',t],env={**os.environ,'CLEAN':'1'},check=True)
    r=Image.open(t).convert('RGB'); os.remove(t); r=r.crop((210*S,0,240*S,(MH-148)*S)); m.paste(r,(0,148*S)); d=ImageDraw.Draw(m)
trail=[(0,46),(12,50),(22,58),(30,70),(40,82),(50,92),(58,99)]; out=[(78,112),(92,122),(106,130),(118,138),(125,146)]; side=[(72,96),(78,95),(83,97)]; dry=[(50,116),(42,124),(36,130)]
FL=((226,110,130),(240,214,110),(240,240,244),(150,120,210),(236,150,80))
beds=[(14,50,4),(31,71,5),(46,90,5),(92,122,4.4)]
T=[]; WAY=sm(trail)+sm(out)+sm(side)+sm(dry); big=[(48,102),(54,118),(76,89),(78,118),(66,92)]
busy=[(a,b,r+1.4) for a,b,r in beds]+[(66,106,15)]+[(a,b,5) for a,b in big]+[(122,146,9),(24,92,9),(86,97,4),(46,157,5)]
def clear(x,y): c=m.getpixel((max(0,min(MW*S-1,int(x*S))),max(0,min(MH*S-1,int(y*S))))); return not(c[2]>c[0] or max(c)-min(c)<14 or c[0]>200)
for _ in range(9000):
    x,y=g.uniform(1,139),g.uniform(1,206)
    if x<31.5 and y>146.5: continue
    if not all(clear(x+a,y+b) for a,b in((0,0),(2.6,0),(-2.6,0),(0,2.8),(0,-2.6))): continue
    if any(math.hypot(x-a,y-b)<r for a,b,r in busy) or any(math.hypot(x-a,y-b)<2.4 for a,b in WAY) or any(math.hypot(x-a,y-b)<2.7 for a,b in T): continue
    T.append((x,y))
def tree(x,y,r,c): X,Y=x*S,y*S; d.ellipse([X-r+5,Y-r+6,X+r+5,Y+r+6],fill=(56,54,40)); d.regular_polygon((X,Y,r),9,rotation=g.uniform(0,40),fill=c,outline=tuple(v-28 for v in c))
for x,y in sorted(T,key=lambda t:t[1]): tree(x,y,g.uniform(9,16),g.choice(((86,130,62),(104,150,70),(74,114,64),(124,160,78),(214,150,170)) if g.random()<green(x,y)*1.5 else ((98,66,92),(122,74,50),(142,96,48),(84,62,76),(112,84,48))))
def fl(x,y,r=3): d.ellipse([x*S-r,y*S-r,x*S+r,y*S+r],fill=g.choice(FL))
for p in(trail,out,side):
    for x,y in sm(p,14):
        for _ in range(3): fl(x+g.gauss(0,.8),y+g.gauss(0,.8))
for a,b,r in beds:                       # where it has slept: the shape pressed in the middle, flowers all round
    d.ellipse([(a-r)*S,(b-r*.8)*S,(a+r)*S,(b+r*.8)*S],fill=(122,158,80),outline=(84,116,58),width=3); d.ellipse([(a-r*.55)*S,(b-r*.4)*S,(a+r*.55)*S,(b+r*.4)*S],fill=(150,174,100))
    for i in range(70): t=g.uniform(0,6.3); k=g.uniform(.72,1.05); fl(a+r*k*math.cos(t),b+r*.8*k*math.sin(t),4)
for x,y in big: tree(x,y,34,(84,126,62)); d.ellipse([x*S-9,y*S-9,x*S+9,y*S+9],fill=(110,78,50),outline=INK,width=3)
for _ in range(90): t=g.uniform(0,6.3); k=g.uniform(1.05,1.4); fl(66+10*k*math.cos(t),106+7*k*math.sin(t),4)
# the hunters' tents by the edge of the wood, with snares out toward the trail
way([(0,96),(10,95),(20,92)],1.5,(150,126,88))
for x,y in((20,89),(27,88),(29,95)): d.polygon([(x*S,(y-2.6)*S),((x+3)*S,(y+2)*S),((x-3)*S,(y+2)*S)],fill=(206,188,150),outline=(70,56,44),width=3)
d.ellipse([22.6*S,92*S,25.4*S,94.6*S],fill=(238,150,60),outline=INK,width=3)
for x,y in((34,79),(43,82),(38,92)): d.ellipse([(x-1.1)*S,(y-1.1)*S,(x+1.1)*S,(y+1.1)*S],outline=(50,46,48),width=5); d.line([(x-1.1)*S,y*S,(x+1.1)*S,y*S],fill=(50,46,48),width=4)
# the boat ring in the cove, the wood of antlers at the point, the spring
d.polygon(P([(88,102.6),(92,101),(94.6,102),(92.4,104),(88.4,104.6)]),fill=(112,80,54)); d.line(P([(88,102.6),(92,101),(94.6,102),(92.4,104),(88.4,104.6),(88,102.6)]),fill=INK,width=4)
for i in range(17):
    x,y=122+g.uniform(-6.5,6.5),146+g.uniform(-6,6)
    if not clear(x,y+1): continue
    X,Y=x*S,y*S
    for s in(-1,1): d.line([X,Y,X+s*7,Y-10,X+s*7,Y-21],fill=(232,220,190),width=4); d.line([X+s*7,Y-11,X+s*14,Y-17],fill=(232,220,190),width=3)
    if i%2: d.ellipse([X-8,Y-27,X+8,Y-13],fill=(112,158,74))
d.ellipse([43.4*S,154.6*S,48.6*S,159*S],fill=(28,26,30))
if CLEAN: m.save(sys.argv[1]); sys.exit()
for x,y in((34,44),(62,72),(86,136),(26,108)): d.ellipse([x*S-9,y*S-9,x*S+9,y*S+9],fill=(140,44,40),outline='white',width=3)
im=Image.new('RGB',(X0+MW*S+790,Y0+MH*S+40),(252,244,228)); im.paste(m,(X0,Y0)); d=ImageDraw.Draw(im); d.rectangle([X0-3,Y0-3,X0+MW*S+2,Y0+MH*S+2],outline=(70,52,40),width=5); d.text((X0,14),'La Punta Verde, el final de la tierra',font=F(44),fill=(46,34,34))
def B(x,y,t,a='mm'): X,Y=X0+x*S,Y0+y*S; k=d.textbbox((X,Y),t,font=F(28),anchor=a); d.rectangle([k[0]-8,k[1]-6,k[2]+8,k[3]+8],fill=(250,244,226),outline=(92,70,48),width=2); d.text((X,Y),t,font=F(28),fill=(50,38,28),anchor=a)
B(1.5,39,'Al bosque de la horca','lm'); B(100,40,'El mar'); B(1.5,186,'Aquí ya es el Risco','lm')
L=[('El rastro de flores','se entra por él, desde el bosque'),('Los lechos','un corro de flores donde ha dormido'),('Los cazadores','y sus cepos, camino del rastro'),('El claro','aquí está el Viejo Verde'),('La cala escondida','cinco nombres en la roca'),('El bosque de cuernos','el secreto, en la punta'),('La fuente','sale de la montaña'),('Montaña que no se sube','detrás queda el castillo')]
Q=[(5,55.5),(38,66),(22,100),(66,118),(97,96),(110,148),(53,160),(40,170)]
for i,(p,(t,s)) in enumerate(zip(Q,L)):
    X,Y=X0+p[0]*S,Y0+p[1]*S; d.ellipse([X-26,Y-26,X+26,Y+26],fill=(166,30,34),outline='white',width=4); d.text((X,Y-2),str(i+1),font=F(30),fill='white',anchor='mm')
    X,Y=X0+MW*S+60,Y0+50+i*120; d.ellipse([X-30,Y-30,X+30,Y+30],fill=(166,30,34),outline='white',width=4); d.text((X,Y-2),str(i+1),font=F(34),fill='white',anchor='mm'); d.text((X+52,Y-20),t,font=F(42),fill=(46,34,34),anchor='lm'); d.text((X+52,Y+24),s,font=F(31),fill=(116,92,76),anchor='lm')
Y=Y0+50+8*120; d.ellipse([X-11,Y-11,X+11,Y+11],fill=(140,44,40),outline='white',width=3); d.text((X+52,Y),'Criaturas',font=F(38),fill=(46,34,34),anchor='lm')
im.save(sys.argv[1]); print(im.size,len(T))
