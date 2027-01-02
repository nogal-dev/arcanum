"""The second city from inside, La Cuna's dungeon: python tools/planos/zonas/cuna_dentro.py <out.jpg>
54 x 76 squares, its belfry to the south. Each thing you light to get on is one it lacked: breath, hands and feet; then the grille of its heart opens."""
import sys,math,random
import numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter
S=36; W,H=54,76; g=random.Random(5); dk=(42,36,38); im=Image.new('RGB',(W*S,H*S),(92,86,70)); d=ImageDraw.Draw(im)
mix=lambda a,b,t:tuple(int(x*(1-t)+y*t) for x,y in zip(a,b)); steel,rust,cop,brass,wood,teal=(118,112,110),(150,98,66),(184,118,70),(212,172,84),(150,110,72),(104,148,140)
P=lambda p:[(x*S,y*S) for x,y in p]
def rect(x,y,a,b,t=0): c,s=math.cos(t),math.sin(t); return [(x+u*a/2*c-v*b/2*s,y+u*a/2*s+v*b/2*c) for u,v in((-1,-1),(1,-1),(1,1),(-1,1))]
def poly(p,c,o=dk,l=5): d.polygon(P(p),fill=c); o and d.line(P(p+[p[0]]),fill=o,width=l,joint='curve')
def line(p,c,z): d.line(P(p),fill=c,width=max(1,int(z*S)),joint='curve')
def dot(x,y,r,c,o=dk,l=5): d.ellipse([(x-r)*S,(y-r)*S,(x+r)*S,(y+r)*S],fill=c,outline=o,width=l)
glow=[]; steam=[]
# the hull: all it is made of, sewn together
hull=[(2,6),(52,5),(53,40),(52,65),(2,66),(1,36)]; poly(hull,(74,66,64),dk,12)
for _ in range(420):
    x,y=g.uniform(3,51),g.uniform(7,64); poly(rect(x,y,g.uniform(1,4),g.uniform(.8,3),g.choice((0,0,.12,-.1,1.5))),mix(g.choice((steel,rust,cop,wood,teal)),(58,50,50),.62),(54,46,46),2)
def room(p,c,seam=2.0,t=0):
    for k in range(3): poly([(x+(.35 if k==0 else 0),y+(.5 if k==0 else 0)) for x,y in p],(30,26,30) if k==0 else (132,122,114) if k==1 else c,dk,14 if k==1 else 1)
    m=Image.new('L',im.size); ImageDraw.Draw(m).polygon(P(p),fill=255); q=Image.new('RGB',im.size,c); e=ImageDraw.Draw(q); k=0
    while k<max(W,H)+40: e.line(P([(k-20,0),(k-20+math.tan(t)*H,H)]),fill=mix(c,(30,24,24),.3),width=3); k+=seam
    for _ in range(260): x,y=g.uniform(0,W),g.uniform(0,H); z=g.uniform(.2,1.2); e.ellipse([(x-z)*S,(y-z*.6)*S,(x+z)*S,(y+z*.6)*S],fill=mix(c,g.choice(((150,96,62),(60,54,54),(190,178,160))),.16))
    im.paste(q,(0,0),m); d.line(P(p+[p[0]]),fill=dk,width=14,joint='curve')
B=[(9,67),(36,66),(36.4,74),(9,75)]; HUB=[(19,45),(35.5,44.4),(36,63.6),(18.6,64)]; ST=[(4,24),(16,24.4),(16.4,61),(4,61.6)]; FU=[(38.4,24),(50.6,23.6),(50.4,61),(38.6,61)]; TR=[(4,8),(50.6,7.6),(50.4,20.6),(4,21)]; HE=[(20,26),(34.6,26),(37,33),(34.6,41),(20,41),(17.8,33)]
room(B,(176,158,130),1.5,.1); room(HUB,(150,136,116),2.4,.03); room(ST,(108,128,122),2); room(FU,(122,98,86),2); room(TR,(112,106,104),3); room(HE,(146,104,74),1.6)
def door(x,y,a,b,c=(188,168,134)): poly(rect(x,y,a,b),c,dk,5)
for a in((24,65.2,3,3.6),(17.5,54,3.6,3),(37.2,55,3.6,3),(10,22.6,3,3.8),(44,22.4,3,3.8),(27,23.4,3.4,5.6),(5.4,64.5,0,0)): a[2] and door(*a)
# 1 the belfry lying down: its stairs run along the wall, its windows are in the floor
for k in range(5): poly(rect(13+k*4.4,70.6-k*.15,1.7,2.6),(120,166,178),dk,5); line([(12.2+k*4.4,70.6-k*.15),(13.8+k*4.4,70.6-k*.15)],(84,70,58),.1)
line([(10,73.4),(14,68.4),(18,73.2),(22,68.2),(26,73),(30,68)],(128,98,68),.5)
dot(33,70.2,2.5,brass,dk,8); dot(33,70.2,1.7,mix(brass,(90,60,30),.35),None); dot(33,70.2,.6,(86,62,40)); poly([(36.4,65.6),(45,70),(36.4,74.6)],(86,120,160),dk,10)
# 2 the street on its back: the doors are in the floor
for x,y,t,c in((21.7,49,.1,(128,66,50)),(32.6,48.4,-.12,(74,128,122)),(21.6,55,-.06,(208,168,76)),(32.8,55,.14,(86,120,160)),(22,60.8,.05,(150,98,140)),(32.4,60.8,-.08,(184,120,70))):
    poly(rect(x,y,4.6,4,t),c,dk,7); poly(rect(x,y,3.4,2.8,t),(206,188,154),dk,4); poly(rect(x-.7,y,1,1.6,t),(40,32,34) if c[0] in(128,86) else (120,82,56),dk,4); poly(rect(x+.8,y-.3,.9,.8,t),(150,196,206),dk,3)
for k in range(7): line([(26.2,46.5+k*2.6),(28.2,46.5+k*2.6)],(120,106,90),.18)
dot(27.2,62.2,.8,(120,190,220),dk,5); glow.append((27.2,62.2,2.4,(120,200,240)))
poly(rect(27.3,43.2,6.4,3.2),(70,60,58),dk,7); [line([(24.6+k*.9,41.8),(24.6+k*.9,44.8)],(150,142,136),.22) for k in range(7)]                           # the grille: the heart, seen dark from the first moment
for k,(c,on) in enumerate((((220,232,232),1),((255,176,80),1),((170,170,176),0))): dot(24.9+k*2.4,45.9,.55,c if on else (64,58,58),dk,4)
# 3 steam: three valves and a gap
pit=[(4.6,40),(15.8,40),(15.9,45.6),(4.6,45.8)]; poly(pit,(30,28,34),dk,7)
for x,y in((7,42.8),(13,42.8)): poly(rect(x,y,2.6,3),steel,dk,6); steam.append((x,y+2.4,1.6))
line([(5.2,60),(5.2,26),(14.8,26),(14.8,60)],dk,1.4); line([(5.2,60),(5.2,26),(14.8,26),(14.8,60)],cop,1)
for x,y in((5.2,55),(14.8,50),(5.2,33)): dot(x,y,1.25,(196,76,60),dk,7); [line([(x-math.cos(a)*1.1,y-math.sin(a)*1.1),(x+math.cos(a)*1.1,y+math.sin(a)*1.1)],(110,40,34),.18) for a in(0,1.05,2.1)]
for x,y in((9.8,31),(9.8,36)): dot(x,y,1.7,cop,dk,7); dot(x-.3,y-.3,1.1,(214,154,102),None)
steam+=[(13.4,55,1.5),(7.2,49,1.5),(13,35,1.5)]
# 4 the cold furnace: light it, pour, cool, carry
poly(rect(44.4,28.6,8,7),(92,74,68),dk,9); dot(44.4,28.4,2,(255,160,70),dk,8); glow.append((44.4,28.4,4,(255,160,70))); line([(44.4,32),(44.4,39),(42,42)],dk,1.3); line([(44.4,32),(44.4,39),(42,42)],(255,172,84),.8); glow.append((44,38,3,(255,160,70)))
def cog(x,y,r,c,n=12): poly([(x+math.cos(a*math.pi/n)*(r if a%4<2 else r*.8),y+math.sin(a*math.pi/n)*(r if a%4<2 else r*.8)) for a in range(2*n)],c,dk,7); dot(x,y,r*.34,(60,52,54),dk,5)
poly(rect(41.6,44.4,5.4,5),(168,146,110),dk,7); cog(41.6,44.4,1.9,(255,186,104)); poly(rect(48,45,3.4,4.4),(84,136,156),dk,7); cog(45.6,55,2.3,steel); cog(42,58.4,1.7,rust); dot(48.4,57.8,1.9,(38,32,36),dk,7)
# 5 the feet: wheels that turn, and planks that go by over them
for k in range(6): cog(8+k*7.7,11.6 if k%2 else 17,3,steel if k%2 else rust,16)
for x in(4.8,49.8): poly(rect(x,14.3,1.4,12),(66,60,62),dk,5); [line([(x-.6,9+k*1.2),(x+.6,9+k*1.2)],(104,96,94),.14) for k in range(10)]
for x,y in((12,14.6),(20,13),(27.4,16.6),(35,13.2),(42.4,15)): poly(rect(x,y,3.2,1.6),wood,dk,5)
# 6 the heart, and the bolt
dot(27.2,33.4,5,cop,dk,11); dot(26.6,32.8,4,(206,146,94),None); dot(27.2,33.4,2.9,(255,190,92),dk,8); glow.append((27.2,33.4,7,(255,170,70))); poly(rect(27.2,33.4,1.1,4.6,.5),(206,206,212),dk,6); dot(27.2+1.2,33.4-2.2,1,(224,224,228),dk,6)
for a in range(0,360,30): a=math.radians(a); dot(27.2+math.cos(a)*6.6,33.4+math.sin(a)*6.2,.42,cop,dk,4); dot(27.2+math.cos(a)*6.6,33.4+math.sin(a)*6.2,.16,(255,214,110),None)
# the lift, and the chimney that throws you out
poly(rect(1.6,63.6,3.4,3.4),wood,dk,7); line([(3.3,63.4),(17,63.2),(19.4,62.2)],dk,1.5); line([(3.3,63.4),(17,63.2),(19.4,62.2)],(170,150,118),1); dot(35.2,46.4,1.5,(128,84,60),dk,8); dot(35.2,46.4,.9,(24,20,24),dk,4); steam+=[(36,45,1.6)]
L=Image.new('RGBA',im.size); e=ImageDraw.Draw(L)
def route(p,c,z=.34,dash=1.1):
    q=[]; [q.extend([(a[0]+(b[0]-a[0])*t/200,a[1]+(b[1]-a[1])*t/200) for t in range(200)]) for a,b in zip(p,p[1:])]; q.append(p[-1]); s=0
    for a,b in zip(q,q[1:]): s+=math.dist(a,b); s%(dash*1.6)<dash and e.line(P([a,b]),fill=c,width=int(z*S))
    a,b=q[-40],q[-1]; t=math.atan2(b[1]-a[1],b[0]-a[0]); e.polygon(P([(b[0]+math.cos(t)*1,b[1]+math.sin(t)*1),(b[0]+math.cos(t+2.3)*.9,b[1]+math.sin(t+2.3)*.9),(b[0]+math.cos(t-2.3)*.9,b[1]+math.sin(t-2.3)*.9)]),fill=c)
w_=(250,246,232,235); r_=(214,40,40,240)
route([(11,76),(11.4,71.4),(23.6,71),(24,64),(27.2,58),(18,54),(10,54),(10,24),(10,15.4),(26,14.8),(27,25)],w_); route([(28,57),(37,55),(44,52),(47.6,39),(47.6,24),(44,15.6),(30,14.6)],w_)
route([(30,27),(30.4,18.6),(46,18.4),(49.4,24),(49.4,50),(38,53.4),(35.2,48.6)],r_,.3,.7)
im.paste(L,(0,0),L); gl=Image.new('RGB',(W*6,H*6)); q=ImageDraw.Draw(gl); [q.ellipse([(x-r)*6,(y-r)*6,(x+r)*6,(y+r)*6],fill=tuple(int(v*.42) for v in c)) for x,y,r,c in glow]
a=np.asarray(im).astype('float32')+np.asarray(gl.filter(ImageFilter.GaussianBlur(9)).resize(im.size)).astype('float32'); im=Image.fromarray(np.clip(a,0,255).astype('uint8'))
st=Image.new('L',(W*6,H*6)); q=ImageDraw.Draw(st); [q.ellipse([(x+g.uniform(-.8,.8)*r-r*.6)*6,(y+g.uniform(-.8,.8)*r-r*.6)*6,(x+r*.6)*6,(y+r*.6)*6],fill=190) for x,y,r in steam for _ in range(4)]; im.paste((240,244,244),(0,0),st.filter(ImageFilter.GaussianBlur(4)).resize(im.size))
im=im.resize((W*22,H*22),Image.LANCZOS); F=lambda z,b=True:ImageFont.truetype('segoeuib.ttf' if b else 'segoeui.ttf',z); O=Image.new('RGB',(W*22+900,H*22+150),(252,244,228)); O.paste(im,(30,90)); d=ImageDraw.Draw(O); d.rectangle([28,88,30+W*22+1,90+H*22+1],outline=dk,width=4); d.text((30,22),'La segunda ciudad, por dentro',font=F(42),fill=(40,32,28))
R=((1,15.6,73.2,'El campanario tumbado','La entrada. Andas por la pared','y las ventanas están en el suelo'),(2,30.4,52,'La calle boca arriba','Cada puerta es un agujero. Al fondo,','la reja y el corazón apagado'),(3,11.8,58,'Las válvulas','Le das el aliento','(vapor)'),(4,41.6,51,'El horno frío','Le das las manos','(acero)'),(5,31.2,9.6,'Las ruedas','Le das los pies',''),(6,21.4,38.4,'El corazón','Aquí está el perno.','Lo sacas y se levanta'),(7,1.8,59.8,'El montacargas','El atajo, al foso',''),(8,33.2,43,'La chimenea','Por aquí sales volando',''))
for n,(k,x,y,t,a,b) in enumerate(R):
    X,Y=30+x*22,90+y*22; yy=110+n*150
    for u,v in((X,Y),(30+W*22+50,yy+26)): d.ellipse([u-24,v-24,u+24,v+24],fill=(168,26,36),outline='white',width=4); d.text((u,v-1),str(k),font=F(28),fill='white',anchor='mm')
    d.text((30+W*22+92,yy-4),t,font=F(38),fill=(40,32,28)); d.text((30+W*22+92,yy+44),a,font=F(30,False),fill=(90,76,64)); d.text((30+W*22+92,yy+82),b,font=F(30,False),fill=(90,76,64))
y=110+8*150+20
for c,t,z in(((250,246,232),'Lo que recorres (3 y 4, en el orden que quieras)',0),((214,40,40),'La huida, cuando se levanta',1)): d.rounded_rectangle([30+W*22+28,y+z*64,30+W*22+76,y+z*64+22],6,fill=c,outline=dk,width=3); d.text((30+W*22+92,y+z*64-10),t,font=F(28,False),fill=(60,50,44))
O.save(sys.argv[1],quality=88); print(O.size)
