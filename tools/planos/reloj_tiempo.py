# The hourglass turned: the world nearly stops and your spells wait in the air: python tools/planos/reloj_tiempo.py out.jpg
import sys,math,random
from PIL import Image,ImageDraw,ImageFont
Z=2; W,H=1800,860; L=(240,228,220); DIM=(190,172,166); GOLD=(244,196,92); g=random.Random(3)
im=Image.new('RGB',(W*Z,H*Z),(28,20,26)); d=ImageDraw.Draw(im); F=lambda z,b='': ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',int(z*Z))
def r(x,y,X,Y,f,o,w=2,k=12): d.rounded_rectangle([x*Z,y*Z,X*Z,Y*Z],k*Z,fill=f,outline=o,width=w*Z)
def t(x,y,s,z=20,b='',c=L,an='lm'): d.multiline_text((x*Z,y*Z),s,font=F(z,b),fill=c,anchor=an,spacing=5*Z,align='center' if an[0]=='m' else 'left')
def o(x,y,q,f,l=None,w=2): d.ellipse([(x-q)*Z,(y-q)*Z,(x+q)*Z,(y+q)*Z],fill=f,outline=l,width=w*Z)
def ln(p,c,w): d.line([(a*Z,b*Z) for a,b in p],fill=c,width=int(w*Z),joint='curve')
E=[((255,120,40),(255,214,120)),((90,170,240),(200,232,255)),((250,226,90),(255,255,220)),((150,226,240),(240,252,255)),((120,190,80),(214,240,160))]
def scene(x0,y0,n):
    grey=n==1; w,h=560,470; r(x0,y0,x0+w,y0+h,(92,90,94) if grey else (84,104,66),(120,86,80),2,8)
    for i in range(60): a,b=x0+g.uniform(12,w-12),y0+g.uniform(12,h-12); ln([(a,b),(a+3,b-7)],(108,106,110) if grey else (104,128,78),2)
    P=(x0+120,y0+330); B=(x0+420,y0+140)
    # the brute, seen from above, its club up in the first two and thrown back in the last
    q=(B[0]+(26 if n==2 else 0),B[1]-(14 if n==2 else 0)); body=(128,124,126) if grey else (142,116,96); dk=(84,80,84) if grey else (92,70,58)
    o(q[0],q[1],62,body,(30,22,24),4); o(q[0]-50,q[1]+44,24,body,(30,22,24),4); o(q[0]+52,q[1]-34,24,body,(30,22,24),4); o(q[0]-14,q[1]+12,27,dk,(30,22,24),4)
    c=(q[0]-50,q[1]+44); a=2.2 if n<2 else 4.0; ln([c,(c[0]+92*math.cos(a),c[1]+92*math.sin(a))],(30,22,24),24); ln([c,(c[0]+90*math.cos(a),c[1]+90*math.sin(a))],(120,116,118) if grey else (122,84,52),16)
    if n==1:
        for k in range(1,4): d.arc([(q[0]-78-k*9)*Z,(q[1]-78-k*9)*Z,(q[0]+78+k*9)*Z,(q[1]+78+k*9)*Z],200,250,fill=(150,148,152),width=2*Z)
    # spells
    for i,(m,l) in enumerate(E):
        a0=(P[0]+44+i*6,P[1]-108+i*42); dx,dy=B[0]-a0[0],B[1]-a0[1]; s=math.hypot(dx,dy); ux,uy=dx/s,dy/s
        if n==1:
            a0=(a0[0]+ux*18,a0[1]+uy*18); o(*a0,19,None,l,2); o(*a0,14,m); o(a0[0]-3,a0[1]-3,6,l); ln([(a0[0]+ux*26,a0[1]+uy*26),(a0[0]+ux*44,a0[1]+uy*44)],l,2)
        if n==2:
            k=.62+.07*(i%3); p=(a0[0]+dx*k,a0[1]+dy*k); ln([(p[0]-ux*120,p[1]-uy*120),p],m,5); ln([(p[0]-ux*60,p[1]-uy*60),p],l,4); o(*p,14,m); o(p[0]+2,p[1]-2,6,l)
    if n==2:
        for i in range(14): a=i*.449; ln([(B[0]+58*math.cos(a),B[1]+58*math.sin(a)),(B[0]+(88+18*(i%2))*math.cos(a),B[1]+(88+18*(i%2))*math.sin(a))],(255,226,140),4)
    # you
    if n<2:
        o(*P,52,None,(70,60,64),7); d.arc([(P[0]-52)*Z,(P[1]-52)*Z,(P[0]+52)*Z,(P[1]+52)*Z],-90,-90+(360 if n==0 else 130),fill=GOLD,width=7*Z)
    o(P[0],P[1]+4,30,(96,48,132),(24,14,30),4); o(*P,23,(122,66,164),(24,14,30),4); d.polygon([((P[0]+a)*Z,(P[1]+b)*Z) for a,b in((-9,-6),(9,-6),(0,-15))],fill=GOLD)
    if n==0:
        X,Y=P[0]+6,P[1]-92
        for up in(-1,1): d.polygon([(X*Z,Y*Z),((X-19)*Z,(Y+up*32)*Z),((X+19)*Z,(Y+up*32)*Z)],fill=(196,214,224),outline=(24,14,30)); r(X-24,min(Y+up*32,Y+up*39),X+24,max(Y+up*32,Y+up*39),GOLD,(90,60,20),1,2)
        d.polygon([(X*Z,Y*Z),((X-13)*Z,(Y-22)*Z),((X+13)*Z,(Y-22)*Z)],fill=(150,132,124))
        d.arc([(X-50)*Z,(Y-50)*Z,(X+50)*Z,(Y+50)*Z],-60,50,fill=GOLD,width=5*Z); a=math.radians(50); q=(X+50*math.cos(a),Y+50*math.sin(a)); d.polygon([((q[0]+u)*Z,(q[1]+v)*Z) for u,v in((-14,-4),(12,2),(-6,16))],fill=GOLD)
t(W/2,48,'El reloj de ceniza, al girarlo',38,'b',an='mm')
for n,(a,b) in enumerate((('1. Lo giras','La ceniza sube, y todo casi se para.\nTodo menos tú.'),('2. Tres segundos tuyos','Andas y lanzas a tu ritmo. Los hechizos\nsalen, pero se quedan esperando en el aire.'),('3. Vuelve el tiempo','Salen todos de golpe.'))):
    x=30+n*590; scene(x,100,n); t(x+280,612,a,28,'b',GOLD,'mm'); t(x+280,672,b,22,'',L,'mm')
r(30,738,W-30,H-24,(44,52,62),(130,146,160),2); t(W/2,787,'El aro del suelo es el tiempo que te queda. El color se va de todo menos de ti y de tus hechizos.',23,'',L,'mm')
im.resize((W,H),Image.LANCZOS).save(sys.argv[1],quality=91)
