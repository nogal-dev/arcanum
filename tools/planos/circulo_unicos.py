# The Circle's two unique spells, step by step: python tools/planos/circulo_unicos.py out.jpg
import sys,math,random
from PIL import Image,ImageDraw,ImageFont
Z=2; W,H=1800,1286; L=(240,228,220); DIM=(190,172,166); GOLD=(244,196,92); RED=(196,30,44); HI=(255,96,92); DK=(112,12,26); INK=(26,18,22); TH=(255,236,190); g=random.Random(7)
im=Image.new('RGB',(W*Z,H*Z),(28,20,26)); d=ImageDraw.Draw(im); F=lambda z,b='': ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',int(z*Z))
def r(x,y,X,Y,f,o,w=2,k=12): d.rounded_rectangle([x*Z,y*Z,X*Z,Y*Z],k*Z,fill=f,outline=o,width=w*Z)
def t(x,y,s,z=20,b='',c=L,an='lm'): d.multiline_text((x*Z,y*Z),s,font=F(z,b),fill=c,anchor=an,spacing=5*Z,align='center' if an[0]=='m' else 'left')
def o(x,y,q,f,l=INK,w=4): d.ellipse([(x-q)*Z,(y-q)*Z,(x+q)*Z,(y+q)*Z],fill=f,outline=l,width=w*Z)
def ln(p,c,w): d.line([(a*Z,b*Z) for a,b in p],fill=c,width=int(w*Z),joint='curve')
def pol(p,f,l=None,w=3):
    q=[(a*Z,b*Z) for a,b in p]; d.polygon(q,fill=f)
    if l: d.line(q+[q[0]],fill=l,width=w*Z,joint='curve')
def ground(x,y): 
    r(x,y,x+560,y+400,(84,92,72),(120,86,80),2,8)
    for i in range(60): a,b=x+g.uniform(14,546),y+g.uniform(14,386); ln([(a,b),(a+3,b-7)],(100,110,84),2)
def you(x,y,a=0):
    o(x,y+4,30,(96,48,132)); o(x,y,23,(122,66,164)); pol([(x+15*math.cos(a),y+15*math.sin(a)),(x+9*math.cos(a+2.2),y+9*math.sin(a+2.2)),(x+9*math.cos(a-2.2),y+9*math.sin(a-2.2))],GOLD)
def man(x,y,a,arm=0,c=(146,112,86),wp=True,s=1):  # an enemy seen from above, looking toward a; arm: how far its blow has swung
    f=lambda u,v:(x+s*(u*math.cos(a)-v*math.sin(a)),y+s*(u*math.sin(a)+v*math.cos(a)))
    h=f(20,24); k=f(10,-28); e=a+arm
    if wp: q=(h[0]+58*s*math.cos(e),h[1]+58*s*math.sin(e)); ln([h,q],INK,13*s); ln([h,q],(196,200,206),7*s)
    o(*f(0,0),30*s,c); o(*h,10*s,c,INK,3); o(*k,10*s,c,INK,3); o(*f(5,0),15*s,tuple(int(v*.62) for v in c)); return h,k,f(0,0)
def threads(P,pts):
    for i,(a,b) in enumerate(pts):
        m=((P[0]+a)/2,(P[1]+b)/2-34+i*9); ln([((1-k)**2*P[0]+2*k*(1-k)*m[0]+k*k*a,(1-k)**2*P[1]+2*k*(1-k)*m[1]+k*k*b) for k in [j/16 for j in range(17)]],TH,2.4); o(a,b,4,TH,None,0)
def star(x,y,q,c=(255,226,140)):
    for i in range(12): a=i*.5236; ln([(x+q*.5*math.cos(a),y+q*.5*math.sin(a)),(x+q*(1 if i%2 else .75)*math.cos(a),y+q*(1 if i%2 else .75)*math.sin(a))],c,4)
def life(x,y,k,kk=None):
    r(x-52,y,x+52,y+13,(50,28,32),INK,2,3); r(x-50,y+2,x-50+100*(kk or k),y+11,HI if kk else RED,None,0,1)
    if kk: r(x-50,y+2,x-50+100*k,y+11,RED,None,0,1)
def pool(cx,cy,q,seed=1):
    G=random.Random(seed); ph=[G.uniform(0,6.3) for _ in range(3)]; f=lambda a:1+.07*math.sin(3*a+ph[0])+.05*math.sin(5*a+ph[1])+.03*math.sin(9*a+ph[2])
    E=lambda k:[(cx+q*k*f(a)*math.cos(a),cy+q*k*.86*f(a)*math.sin(a)) for a in [j*math.tau/80 for j in range(80)]]
    pol(E(1),DK,INK,4); pol(E(.93),RED)
    for i in range(9): a=G.uniform(0,6.3); s=G.uniform(.2,.75)*q; x,y=cx+s*math.cos(a),cy+s*.86*math.sin(a); d.arc([(x-16)*Z,(y-7)*Z,(x+16)*Z,(y+7)*Z],190,330,fill=HI,width=3*Z)
def spike(x,y,h,w=11,lean=0): b=[(x-w,y),(x+lean,y-h),(x+w,y)]; pol(b,RED,INK,3); pol([(x-w*.1,y-2),(x+lean,y-h+7),(x+w*.62,y-2)],HI)
t(W/2,46,'Los dos hechizos únicos del Círculo',38,'b',an='mm')
y=92; t(30,y+14,'Titiritero',30,'b',GOLD); t(186,y+17,'Manejas a un enemigo con hilos. Pega con lo suyo, y donde tú digas.',22,'',DIM)
X=[30+n*590 for n in range(3)]; Y=y+44
for x in X: ground(x,Y)
P=(X[0]+100,Y+300); man(X[0]+430,Y+90,2.5,c=(120,130,96)); man(X[0]+470,Y+280,3.0,c=(120,130,96)); h,k,c=man(X[0]+300,Y+180,2.5); threads((P[0]+20,P[1]-22),[h,k,c]); you(*P,-.6)
P=(X[1]+100,Y+300); q=(X[1]+440,Y+120); man(*q,2.7,c=(120,130,96)); man(X[1]+470,Y+300,3.3,c=(120,130,96)); a=math.atan2(q[1]-Y-190,q[0]-X[1]-330); h,k,c=man(X[1]+330,Y+190,a,-.5); threads((P[0]+20,P[1]-22),[h,k,c]); star(q[0]-14,q[1]+4,44); d.arc([(X[1]+290)*Z,(Y+100)*Z,(X[1]+450)*Z,(Y+260)*Z],20,75,fill=(255,250,236),width=5*Z); you(*P,-.6)
P=(X[2]+100,Y+300); c=(X[2]+320,Y+180); h,k,_=man(*c,.2,.2); 
for a in (h,k): ln([a,(a[0]-22,a[1]-30),(a[0]-14,a[1]-46)],TH,2.4)
man(X[2]+430,Y+110,2.6,c=(120,130,96)); man(X[2]+450,Y+270,3.6,c=(120,130,96)); star(c[0]+58,c[1]-34,34); star(c[0]+66,c[1]+52,34); you(*P,-.6)
for x,a,b in zip(X,('1. Lo coges','2. Pega por ti','3. Lo sueltas'),('Mantienes, y los hilos se le atan\na las manos. Va donde apuntas.','Cada pulsación, un golpe suyo\ncontra quien tenga delante.','Se le caen los brazos un momento,\ny los suyos se le echan encima.')): t(x+280,Y+430,a,25,'b',GOLD,'mm'); t(x+280,Y+480,b,21,'',L,'mm')
y=680; t(30,y+34,'Deuda de sangre',30,'b',HI); t(284,y+37,'Pones tu vida en el suelo, y te la devuelven los que haya encima.',22,'',DIM); Y=y+64
for x in X: ground(x,Y)
P=(X[0]+280,Y+220); pool(*P,96,2); man(X[0]+110,Y+110,.6); man(X[0]+460,Y+130,2.4); man(X[0]+450,Y+310,3.6); you(*P,0); life(P[0],P[1]-62,.72,.95)
P=(X[1]+280,Y+220); pool(*P,190,4); E=[(X[1]+150,Y+140,.6),(X[1]+410,Y+130,2.4),(X[1]+400,Y+310,3.6)]
for e in E:
    man(*e)
G=random.Random(9)
for px,py in sorted([(P[0]+s*math.cos(a),P[1]+s*.84*math.sin(a)) for a,s in [(i*.63+G.uniform(-.1,.1),G.choice([92,128,160])) for i in range(10)]]+[(e[0]+v,e[1]+22+abs(v)*.2) for e in E for v in(-30,0,30)],key=lambda q:q[1]): spike(px,py,G.uniform(48,78),lean=G.uniform(-8,8))
you(*P,0); life(P[0],P[1]-62,.72)
P=(X[2]+280,Y+220); E=[(X[2]+150,Y+140,.6),(X[2]+410,Y+130,2.4),(X[2]+400,Y+310,3.6)]
for e in E:
    man(*e); m=((e[0]+P[0])/2+(P[1]-e[1])*.25,(e[1]+P[1])/2-(P[0]-e[0])*.25); C=[((1-k)**2*e[0]+2*k*(1-k)*m[0]+k*k*P[0],(1-k)**2*e[1]+2*k*(1-k)*m[1]+k*k*P[1]) for k in [j/24 for j in range(3,22)]]
    for w,cc in((15,INK),(9,RED),(3,HI)): ln(C,cc,w)
    for a in C[3::5]: o(a[0]+G.uniform(-14,14),a[1]+G.uniform(-14,14),5,RED,INK,2)
you(*P,0); life(P[0],P[1]-62,.9)
for x,a,b in zip(X,('1. Pones la tuya','2. Se vuelve hierro','3. La cobras'),('Mantienes, y tu sangre se extiende.\nSin maná: gasta vida.','Sueltas, y el charco se levanta en púas\nbajo todos los que lo pisan.','Cada uno al que da te devuelve un trozo.\nCon tres o cuatro, estás en paz.')): t(x+280,Y+430,a,25,'b',HI,'mm'); t(x+280,Y+480,b,21,'',L,'mm')
im.resize((W,H),Image.LANCZOS).save(sys.argv[1],quality=91)
