# The College's two unique spells, step by step: python tools/planos/colegio_unicos.py out.jpg
import sys
src=open('tools/planos/circulo_unicos.py',encoding='utf-8').read(); exec(src[:src.index("t(W/2,46")])
X=[30+n*590 for n in range(3)]; EL=(255,226,110); PALE=(255,248,206); ICE=(150,216,240); IC2=(226,246,252); IC3=(84,160,204); FI=(255,120,40); FH=(255,214,120); GR=(120,130,96)
def ring(cx,cy,a,b,rot,k0=0,k1=1,w=11):  # a ring of brass seen tilted, with its lit marks
    p=[(cx+a*math.cos(u)*math.cos(rot)-b*math.sin(u)*math.sin(rot),cy+a*math.cos(u)*math.sin(rot)+b*math.sin(u)*math.cos(rot)) for u in [math.tau*(k0+(k1-k0)*i/72) for i in range(73)]]
    ln(p,INK,w+7); ln(p,(206,156,74),w); ln(p,(250,216,136),max(2,w*.3))
    for q in p[3::9]: o(*q,w*.42,EL,INK,2)
def ice(cx,cy,q,seed=3):
    G=random.Random(seed); p=[(cx+q*G.uniform(.86,1.1)*math.cos(i*.698),cy+q*G.uniform(.86,1.1)*math.sin(i*.698)) for i in range(9)]
    pol(p,IC3,INK,5); pol([(cx+(x-cx)*.84-2,cy+(y-cy)*.84-3) for x,y in p],ICE); pol([p[4],p[5],p[6],(cx,cy)],IC2); ln([p[1],(cx,cy),p[7]],IC2,3); ln([(cx,cy),p[3]],IC3,3)
def rock(cx,cy,q,seed=5):  # the comet's core, once the ice has gone: burning stone
    G=random.Random(seed); p=[(cx+q*G.uniform(.84,1.1)*math.cos(i*.628),cy+q*G.uniform(.84,1.1)*math.sin(i*.628)) for i in range(10)]
    pol(p,(74,50,46),INK,5); pol([(cx+(x-cx)*.8-3,cy+(y-cy)*.8-3) for x,y in p],(104,72,62))
    for a in((1,4),(4,7),(7,1)): m=(cx+G.uniform(-8,8),cy+G.uniform(-8,8)); ln([p[a[0]],m,p[a[1]]],(206,66,26),7); ln([p[a[0]],m,p[a[1]]],FH,3)
def bits(cx,cy,q0,q1,n,seed):  # ice coming off
    G=random.Random(seed)
    for i in range(n): a=G.uniform(0,6.3); k=G.uniform(q0,q1); x,y=cx+k*math.cos(a),cy+k*math.sin(a); e=G.uniform(5,11); pol([(x-e,y+e*.6),(x+e*.3,y-e),(x+e,y+e*.7)],G.choice((IC2,ICE)),INK,2)
def tail(x0,y0,x1,y1,w,seed=1):  # fire from the head (x0,y0) thinning out to (x1,y1)
    G=random.Random(seed); D=math.hypot(x1-x0,y1-y0); ux,uy=(x1-x0)/D,(y1-y0)/D
    for k,c in((1,(206,66,26)),(.68,FI),(.34,FH)):
        A=[];B=[]
        for i in range(15): s=i/14; h=w*k*(1-s)**.7*(1+(.22 if i%2 else -.1)); A.append((x0+(x1-x0)*s*(.6+.4*k)-uy*h,y0+(y1-y0)*s*(.6+.4*k)+ux*h)); B.append((x0+(x1-x0)*s*(.6+.4*k)+uy*h,y0+(y1-y0)*s*(.6+.4*k)-ux*h))
        pol(A+B[::-1],c)
def frozen(x,y,a):
    man(x,y,a,c=(150,196,216)); p=[(x+46*math.cos(i*1.047+.3),y+46*math.sin(i*1.047+.3)) for i in range(6)]; ln(p+[p[0],p[1]],INK,8); ln(p+[p[0],p[1]],IC2,4)
def caps(Y,c,T,B):
    for x,a,b in zip(X,T,B): t(x+280,Y+430,a,25,'b',c,'mm'); t(x+280,Y+480,b,21,'',L,'mm')
t(W/2,46,'Los dos hechizos únicos del Colegio',38,'b',an='mm')
t(30,106,'Esfera armilar',30,'b',GOLD); t(256,109,'El Aro en pequeño, y es tuyo. Tres pulsaciones: órbita, nova y haz.',22,'',DIM); Y=136
for x in X: ground(x,Y)
P=(X[0]+250,Y+206); man(X[0]+430,Y+110,2.6,c=GR); man(X[0]+450,Y+300,3.6,c=GR); man(X[0]+70,Y+90,.7,c=GR)
ring(*P,112,46,.5,.5,1); ring(*P,88,36,-.75,.5,1); you(*P,0); ring(*P,112,46,.5,0,.5); ring(*P,88,36,-.75,0,.5); star(X[0]+340,Y+296,30)
P=(X[1]+250,Y+206); ring(*P,178,168,0,w=13); ring(*P,146,138,0,w=9)
for x,y,a in((476,96,2.6),(494,300,3.6),(54,64,.7)):
    man(X[1]+x,Y+y,a,c=GR); u=math.atan2(Y+y-P[1],X[1]+x-P[0])
    for s in(-.12,.12): ln([(P[0]+196*math.cos(u+s),P[1]+190*math.sin(u+s)),(P[0]+216*math.cos(u+s),P[1]+210*math.sin(u+s))],PALE,4)
you(*P,0)
P=(X[2]+66,Y+206); ring(X[2]+150,P[1],72,20,1.571,.25,.75); ring(X[2]+222,P[1],56,16,1.571,.25,.75)
for w,c in((62,INK),(52,EL),(26,PALE)): ln([(P[0]+34,P[1]),(X[2]+222,P[1])],c,w*.42); ln([(X[2]+222,P[1]),(X[2]+556,P[1])],c,w)
ring(X[2]+150,P[1],72,20,1.571,-.25,.25); ring(X[2]+222,P[1],56,16,1.571,-.25,.25)
man(X[2]+340,P[1]+6,3.0,c=(226,214,130)); man(X[2]+450,P[1]-8,3.3,c=(226,214,130)); star(X[2]+340,P[1]+6,54,PALE); star(X[2]+450,P[1]-8,54,PALE); man(X[2]+420,Y+70,2.6,c=GR); you(*P,0)
caps(Y,GOLD,('1. Giran','2. Se abren','3. Se ponen en fila'),('Los dos aros dan vueltas a tu alrededor.\nPegan a quien se acerca y paran flechas.','Pulsas otra vez y salen hacia fuera.\nLos echan a todos lejos de ti.','Pulsas, y tu magia sale por los dos.\nAtraviesa a todos los que pille.'))
t(30,702,'Cometa',30,'b',ICE); t(154,705,'Hielo y fuego. A la ida los congela; a la vuelta los parte.',22,'',DIM); Y=732
for x in X: ground(x,Y)
P=(X[0]+70,Y+206); ice(X[0]+158,P[1],50); o(X[0]+158,P[1],66,None,IC2,3)
for i in range(10): a=i*.628; ln([(X[0]+158+92*math.cos(a),P[1]+92*math.sin(a)),(X[0]+158+74*math.cos(a+.16),P[1]+74*math.sin(a+.16))],IC2,3)
man(X[0]+320,Y+180,2.9,c=GR); man(X[0]+420,Y+240,3.3,c=GR); man(X[0]+500,Y+180,3.0,c=GR); you(*P,0)
P=(X[1]+70,Y+206); r(X[1]+110,P[1]-34,X[1]+440,P[1]+34,(150,186,186),None,0,30)
for i in range(16): a,b=X[1]+g.uniform(120,420),P[1]+g.uniform(-28,28); ln([(a-6,b),(a+6,b)],IC2,2); ln([(a,b-6),(a,b+6)],IC2,2)
frozen(X[1]+240,Y+180,2.9); frozen(X[1]+350,Y+240,3.3); man(X[1]+520,Y+196,3.0,c=GR); rock(X[1]+446,P[1],40); G=random.Random(8)
for i in(0,2,3,5,7): a=i*.785; pol([(X[1]+446+k*math.cos(a+u),P[1]+k*math.sin(a+u)) for k,u in((30,-.3),(54,-.26),(57,.24),(32,.3))],ICE,INK,3)
bits(X[1]+400,P[1],40,84,9,6); you(*P,0)
P=(X[2]+70,Y+206); tail(X[2]+190,P[1],X[2]+545,P[1],62); 
for x,y in((300,180),(400,240),(490,184)):
    man(X[2]+x,Y+y,3,c=(96,72,62),wp=False); star(X[2]+x,Y+y,52); G=random.Random(x)
    for i in range(7): a=G.uniform(0,6.3); s=G.uniform(44,76); q=(X[2]+x+s*math.cos(a),Y+y+s*math.sin(a)); pol([(q[0]-8,q[1]+5),(q[0]+2,q[1]-10),(q[0]+9,q[1]+6)],IC2,INK,2)
rock(X[2]+190,P[1],44); bits(X[2]+450,P[1],40,92,10,12); you(*P,0)
caps(Y,ICE,('1. Lo haces crecer','2. Va','3. Vuelve'),('Mantienes, y el hielo se junta delante\nde ti. Cuanto más, más grande.','Sale recto y los congela. Por el camino\nva perdiendo el hielo, y asoma la roca.','El último hielo estalla y vuelve la roca\nardiendo. Los congelados revientan.'))
im.resize((W,H),Image.LANCZOS).save(sys.argv[1],quality=91)
