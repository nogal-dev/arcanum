# The city of earth, the part below the ground: python tools/planos/zonas/tierra_abajo.py out.jpg
import math,random,sys
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
S=9; MW,MH=190,172; X0,Y0=40,90; g=random.Random(5); SZ=(MW*S,MH*S)
F=lambda z:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z)
mix=lambda a,b,t:tuple(int(a[i]+(b[i]-a[i])*t) for i in range(3)); P=lambda p:[(x*S,y*S) for x,y in p]; L=lambda:Image.new('L',SZ)
def sm(p,n=16):
    o=[]; q=[p[0]]+p+[p[-1]]
    for i in range(1,len(q)-2):
        for k in range(n): t=k/n; o.append(tuple(.5*(2*q[i][j]+(q[i+1][j]-q[i-1][j])*t+(2*q[i-1][j]-5*q[i][j]+4*q[i+1][j]-q[i+2][j])*t*t+(3*q[i][j]-q[i-1][j]-3*q[i+1][j]+q[i+2][j])*t**3) for j in(0,1)))
    return o+[p[-1]]
m=Image.new('RGB',SZ,(44,35,31)); d=ImageDraw.Draw(m)
for _ in range(700): x,y,r=g.uniform(0,MW),g.uniform(0,MH),g.uniform(2,7); d.regular_polygon((x*S,y*S,r*S),6,rotation=g.uniform(0,60),fill=mix((44,35,31),g.choice(((30,24,23),(66,52,44))),g.uniform(.15,.5)))
m=m.filter(ImageFilter.GaussianBlur(4))
def blob(x,y,a,b,s,am=.07):
    r=random.Random(s); f=[r.uniform(0,6.3) for _ in range(3)]
    return [(x+a*k*math.cos(t),y+b*k*math.sin(t)) for t in [i*math.tau/90 for i in range(90)] for k in [1+am*math.sin(3*t+f[0])+am*.7*math.sin(5*t+f[1])+am*.4*math.sin(11*t+f[2])]]
# halls: x, y, half width, half height, floor
H=dict(plaza=(95,56,27,25,(128,102,74)),enanos=(41,44,29,24,(120,92,68)),goliats=(38,99,28,21,(112,110,112)),gemas=(150,43,28,21,(124,98,84)),huertos=(94,104,22,15,(82,66,56)),fraguas=(92,147,34,14,(110,72,54)),carga=(152,137,23,18,(118,96,76)),frente=(27,147,21,16,(104,80,60)),vieja=(163,90,17,13,(116,92,56)))
W_=[([(95,56),(68,48),(41,44)],5),([(95,56),(122,46),(150,43)],5),([(95,56),(72,82),(38,99)],5),([(95,70),(94,104)],5),([(38,99),(66,106),(94,104)],4),([(94,104),(90,126),(92,147)],5),([(92,147),(124,146),(152,137)],7),([(38,99),(26,122),(27,147)],4),([(27,147),(58,152),(92,147)],4),([(150,43),(160,66),(163,90)],2.6),([(163,90),(166,112),(152,137)],2.6),([(41,44),(30,72),(38,99)],4),([(176,90),(183,84),(187,76)],2.6)]
fl=L(); df=ImageDraw.Draw(fl); col=Image.new('RGB',SZ,(108,84,64)); dc=ImageDraw.Draw(col)
for p,w in W_: q=sm(p); [df.ellipse(P([(x-w/2,y-w/2),(x+w/2,y+w/2)]),fill=255) for x,y in q]
for i,(x,y,a,b,c) in enumerate(H.values()): q=P(blob(x,y,a,b,i+2)); df.polygon(q,fill=255); dc.polygon(P(blob(x,y,a+3,b+3,i+2)),fill=c)
col=col.filter(ImageFilter.GaussianBlur(16)); dc=ImageDraw.Draw(col)
for _ in range(1500): x,y,r=g.uniform(0,MW),g.uniform(0,MH),g.uniform(.4,1.6); c=col.getpixel((int(x*S)%SZ[0],int(y*S)%SZ[1])); dc.regular_polygon((x*S,y*S,r*S),6,rotation=g.uniform(0,60),fill=mix(c,g.choice(((60,46,38),(176,150,118))),.16))
inv=ImageChops.invert(fl); m.paste(col,(0,0),fl); m.paste((22,17,16),(0,0),ImageChops.multiply(ImageChops.offset(inv,0,14),fl)); m.paste((78,62,50),(0,0),ImageChops.multiply(ImageChops.offset(inv,0,9),fl))
m.paste((18,14,14),(0,0),ImageChops.multiply(inv,ImageChops.invert(inv.filter(ImageFilter.MinFilter(9)))))
glow=Image.new('RGB',SZ); dg=ImageDraw.Draw(glow)
def lit(x,y,r,c): dg.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=c)
d=ImageDraw.Draw(m)
# the lava, along the south, under the forges
lv=sm([(-4,168),(24,170),(48,167),(70,163),(96,165),(122,163),(140,166),(166,170),(194,167)])
for w,c in((15,(70,28,20)),(12,(206,70,24)),(7,(244,132,40)),(2.6,(255,214,110))): [d.ellipse(P([(x-w/2,y-w/2),(x+w/2,y+w/2)]),fill=c) for a,b in zip(lv,lv[1:]) for x,y in(a,((a[0]+b[0])/2,(a[1]+b[1])/2))]
dg.line(P(lv),fill=(150,60,16),width=20*S)
# the vein: one trunk that opens into finer and finer branches
def vein(p,w,s,k=0):
    r=random.Random(s); j=(.9,.34,.16)[k]; q=sm(p,(8,6,4)[k]); q=[(x+r.uniform(-j,j),y+r.uniform(-j,j)) for x,y in q]
    dg.line(P(q),fill=(96,58,8),width=int((w+5)*S)); d.line(P(q),fill=(120,72,20),width=int((w+.9)*S),joint='curve'); d.line(P(q),fill=(238,178,54),width=int(w*S),joint='curve'); d.line(P(q),fill=(255,236,160),width=max(2,int(w*.35*S)),joint='curve')
    if k<2:
        for i in range(6 if k==0 else 3,len(q)-2,8 if k==0 else 4):
            a=math.atan2(q[i+2][1]-q[i][1],q[i+2][0]-q[i][0])+r.choice((-1,1))*r.uniform(.6,1.1); n=r.uniform(6,13)/(k+1); x,y=q[i]; vein([(x,y),(x+n*.5*math.cos(a),y+n*.5*math.sin(a)),(x+n*math.cos(a+.3),y+n*math.sin(a+.3))],w*.45,s*7+i,k+1)
vein([(95,30),(83,24),(66,20),(44,16),(18,18)],1.5,1); vein([(104,30),(118,20),(140,14),(172,18)],1.5,2); vein([(116,66),(124,82),(120,104),(124,122),(120,134)],1.8,3); vein([(72,64),(62,72),(66,90),(64,114),(52,128),(48,140),(58,164)],2,4); vein([(44,132),(30,128),(12,130),(4,144)],1.3,5); vein([(124,96),(136,92),(146,94)],1.4,8); vein([(6,60),(6,84),(8,104)],1,9)
# houses cut in the rock or built, with their doors lit
def hut(x,y,w,h,a,c):
    a=math.radians(a); f=lambda u,v:((x+u*math.cos(a)-v*math.sin(a))*S,(y+u*math.sin(a)+v*math.cos(a))*S)
    d.polygon([(p[0]+5,p[1]+9) for p in(f(-w/2,-h/2),f(w/2,-h/2),f(w/2,h/2),f(-w/2,h/2))],fill=(40,30,26)); q=[f(-w/2,-h/2),f(w/2,-h/2),f(w/2,h/2),f(-w/2,h/2)]; d.polygon(q,fill=c); d.polygon([f(-w/2,0),f(w/2,0),f(w/2,h/2),f(-w/2,h/2)],fill=mix(c,(20,14,12),.22)); d.line(q+q[:2],fill=(34,25,22),width=4); d.line([f(-w/2,0),f(w/2,0)],fill=mix(c,(255,230,190),.3),width=3)
    u=f(0,h/2+.4); d.ellipse([u[0]-6,u[1]-6,u[0]+6,u[1]+6],fill=(255,214,120)); lit(u[0]/S,u[1]/S,3,(92,60,18))
CU=((176,106,60),(158,92,54),(188,122,72),(120,96,84)); GL=((118,128,140),(104,114,128),(134,142,150)); GN=((150,86,92),(98,110,136),(176,130,70),(108,126,96))
def around(n,a,b,cx,cy,w,h,cs,t0=0,skip=()):
    for i in range(n):
        if i in skip: continue
        t=t0+i*math.tau/n; hut(cx+a*math.cos(t),cy+b*math.sin(t),w,h,math.degrees(math.atan2(b*math.sin(t),a*math.cos(t)))+90,g.choice(cs))
def pillar(x,y,r): d.ellipse(P([(x-r+.5,y-r+1),(x+r+.5,y+r+1)]),fill=(30,23,21)); d.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=(74,59,50),outline=(24,18,17),width=5); d.ellipse(P([(x-r*.6,y-r*.6),(x+r*.6,y+r*.6)]),fill=(92,74,62))
around(17,23,18.5,41,44,4.6,3.8,CU,.18,(16,0,1,4,5)); 
for px,py in((33,42),(49,47)): pillar(px,py,3); around(6,6.4,6.2,px,py,3.4,3,CU,.3)
around(11,21,15,38,99,7.6,6,GL,.36,(0,1,9,10,5)); 
around(14,22.5,15.5,150,43,4,3.4,GN,.1,(3,7,6))
for i in range(5):
    x=138+i*6; hut(x,43+(i%2)*3,4.6,2.4,0,(110,80,58))
    for k in range(3): c=((230,70,96),(90,190,236),(120,220,130),(196,130,240),(255,206,90))[(i+k)%5]; d.regular_polygon(((x-1.4+k*1.4)*S,(42.6+(i%2)*3)*S,.75*S),6,fill=c,outline=(30,22,24)); lit(x-1.4+k*1.4,42.6+(i%2)*3,1.6,tuple(v//5 for v in c))
# under the Mouth: the round of daylight, the ramp, the fall
for r,c in((19,(146,118,86)),(16.6,(100,78,58)),(15.4,(158,130,96)),(12.4,(104,82,62)),(11.4,(176,150,112))): d.ellipse(P([(95-r,56-r*.92),(95+r,56+r*.92)]),fill=c,outline=(52,40,33),width=3)
for i in range(30): a=i*.2094; d.line(P([(95+16.8*math.cos(a),56+15.5*math.sin(a)),(95+18.8*math.cos(a),56+17.3*math.sin(a))]),fill=(84,66,52),width=3)
lit(95,56,11,(70,74,70)); d.ellipse(P([(88,53),(97,60)]),fill=(74,142,158),outline=(52,62,64),width=4); d.ellipse(P([(90,54),(94,57)]),fill=(214,238,240))
st=sm([(89,58),(80,72),(71,82),(56,91),(42,98),(34,106)]); d.line(P(st),fill=(52,86,98),width=15); d.line(P(st),fill=(96,166,184),width=8,joint='curve'); d.ellipse(P([(29,102),(39,109)]),fill=(82,150,170),outline=(56,68,74),width=4)
for i in range(9): t=.5+i*.7; x,y=95+23*math.cos(t),56+21*math.sin(t); d.rectangle(P([(x-1.3,y-1),(x+1.3,y+1)]),fill=g.choice(((184,64,50),(204,154,64),(70,120,124))),outline=(34,25,22),width=3); lit(x,y,3,(80,52,16))
# the beds of mushrooms
for j in range(4):
    for i in range(7):
        x,y=79+i*5,96+j*5.4
        if abs(x-94)<2.6 or fl.getpixel((int(x*S),int(y*S)))==0 or ((x-94)/19)**2+((y-104)/12.5)**2>1: continue
        d.rounded_rectangle(P([(x-2,y-1.7),(x+2,y+1.7)]),8,fill=(56,42,36),outline=(32,24,22),width=2)
        for _ in range(6): a,b=x+g.uniform(-1.5,1.5),y+g.uniform(-1.2,1.2); c=g.choice(((92,214,214),(122,170,240),(178,134,232))); r=g.uniform(.4,.75); d.ellipse(P([(a-r,b-r),(a+r,b+r)]),fill=c,outline=(34,36,48),width=1); lit(a,b,1.4,tuple(v//5 for v in c))
# the forges: a channel of lava each, and an anvil
for i in range(6):
    x=66+i*10.4; y=143 if i%2 else 147; d.line(P([(x+1.5,162),(x,y+3)]),fill=(70,28,20),width=20); d.line(P([(x+1.5,162),(x,y+3)]),fill=(250,140,44),width=10); lit(x,y+4,6,(120,52,12)); d.rectangle(P([(x-2.6,y-2.4),(x+2.6,y+2.4)]),fill=(84,74,72),outline=(28,22,22),width=4); d.ellipse(P([(x-1.4,y-1.2),(x+1.4,y+1.2)]),fill=(255,170,64)); d.rectangle(P([(x+3.4,y-.7),(x+5.4,y+.7)]),fill=(58,56,60),outline=(24,20,22),width=2)
# the loading hall: the lift's shaft, rails, heaps of ore
rail=sm([(122,148),(130,146),(140,142),(150,138)]); 
for a,b in zip(rail[::2],rail[1::2]): n=math.dist(a,b) or 1; u=((b[1]-a[1])/n,-(b[0]-a[0])/n); d.line(P([(a[0]-u[0]*1.3,a[1]-u[1]*1.3),(a[0]+u[0]*1.3,a[1]+u[1]*1.3)]),fill=(74,54,40),width=6)
for o in(-.8,.8): d.line(P([(x,y+o) for x,y in rail]),fill=(150,146,146),width=4)
d.rectangle(P([(149,129),(161,141)]),fill=(26,22,24),outline=(140,132,126),width=9); d.rectangle(P([(151,131),(159,139)]),fill=(112,92,70),outline=(66,56,52),width=4); d.line(P([(149,129),(161,141)]),fill=(96,92,92),width=4); d.line(P([(161,129),(149,141)]),fill=(96,92,92),width=4)
def heap(x,y,r,n):
    for _ in range(n): a,k=g.uniform(0,6.3),r*g.random()**.6; q=g.uniform(.6,1.1); u,v=x+k*math.cos(a),y+k*.8*math.sin(a); d.regular_polygon((u*S,v*S,q*S),6,rotation=g.uniform(0,60),fill=g.choice(((230,170,56),(196,138,44),(110,92,78),(255,216,110))),outline=(46,34,24))
    lit(x,y,r+2,(70,44,8))
heap(155,135,3,26); heap(139,130,4,34); heap(166,146,4,34); heap(142,147,3.4,26)
# the face: the vein opens like the veins of a leaf; ladders and picks
vein([(9,140),(18,144),(30,143),(42,137)],1.6,12); vein([(12,155),(24,151),(38,156)],1.2,14); heap(31,150,2.6,18); heap(18,150,2,12)
for i in range(3): d.line(P([(180.4+i*1.1,85.4-i*1.6),(183.6+i*1.1,87.6-i*1.6)]),fill=(150,112,74),width=12)
# the old hall: golden again, all of it
for i in range(11): a=i*.571; x,y=163+14*math.cos(a),90+10.6*math.sin(a); vein([(x,y),(163+8*math.cos(a+.2),90+6*math.sin(a+.2)),(163+3.4*math.cos(a+.1),90+2.6*math.sin(a+.1))],.9,40+i,1)
lit(163,90,15,(110,72,10)); d.rectangle(P([(158.6,74.6),(163.4,77.4)]),fill=(70,60,58),outline=(24,18,18),width=5)
glow=glow.filter(ImageFilter.GaussianBlur(26)); m=ImageChops.screen(m,glow.point(lambda v:min(255,int(v*1.25)))); d=ImageDraw.Draw(m)
im=Image.new('RGB',(X0+SZ[0]+840,Y0+SZ[1]+40),(252,244,228)); im.paste(m,(X0,Y0)); d=ImageDraw.Draw(im); d.rectangle([X0,Y0,X0+SZ[0],Y0+SZ[1]],outline=(66,48,38),width=6); INK=(44,34,30)
d.text((X0,14),'La ciudad de la tierra, por debajo',font=F(52),fill=INK)
def N(x,y,t): X,Y=X0+x*S,Y0+y*S; d.ellipse([X-26,Y-26,X+26,Y+26],fill=(166,28,34),outline='white',width=4); d.text((X,Y-2),t,font=F(31),fill='white',anchor='mm')
for q in((103,61,'1'),(41,31,'2'),(37,90,'3'),(150,32,'4'),(94,93.5,'5'),(92,137,'6'),(147,125,'7'),(24,136,'8'),(163,90,'9'),(180,76,'10')): N(*q)
X=X0+SZ[0]+70; Y=Y0+20
for i,(a,b) in enumerate((('La plaza honda','Al pie de la Boca. Un redondel de\ncielo, y el agua que cae de arriba'),('El barrio de los enanos','Casas en la roca y en los pilares.\nDe puerta en puerta, cobre y faroles'),('El barrio de los goliats','La sala más fresca. Todo te queda\ngrande: puertas, sillas, escalones'),('Las mesas de los gnomos','Tallan las gemas. Toda la sala\nbrilla de colores'),('Los huertos de setas','Lo que se come aquí. Alumbran\nde azul y de morado'),('Las fraguas','Encima de la lava. Cada una abre\nsu canal'),('La sala de carga','Aquí se ve lo que sale de verdad:\nel ascensor no para'),('El frente','Donde se pica. La veta se abre\ncada vez en más ramas'),('La sala vieja','Cerrada con llave. La vaciaron hace\ntrescientos años, y vuelve a ser de oro'),('La galería tapiada','Sube hasta una de las cuatro runas.\nAhí no se pica'))):
    d.ellipse([X-27,Y,X+27,Y+54],fill=(166,28,34),outline='white',width=3); d.text((X,Y+25),str(i+1),font=F(30),fill='white',anchor='mm'); d.text((X+48,Y-6),a,font=F(37),fill=INK); d.multiline_text((X+48,Y+42),b,font=F(29),fill=(96,80,66),spacing=6); Y+=150
im.save(sys.argv[1],quality=90); print(im.size)
