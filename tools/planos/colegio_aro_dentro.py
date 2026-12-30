# The Aro inside, its face seen as the floor plan it is: python tools/planos/colegio_aro_dentro.py out.jpg
import sys,math
from PIL import Image,ImageDraw,ImageFont
Z=2; W,H=1600,1010; INK=(48,36,34); PAPER=(251,244,226); F=lambda z,b='b': ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',z*Z)
im=Image.new('RGB',(W*Z,H*Z),PAPER); d=ImageDraw.Draw(im)
STONE=(206,196,176); HALL=(232,222,196); C=[(170,204,140),(142,184,226),(188,162,220),(238,182,122)]; DARK=(72,54,48)
cx,cy=480,540; R0,R1,R2=440,322,284          # outer wall, the classes' inner wall, the corridor's inner wall
P=lambda r,a:((cx+r*math.sin(a))*Z,(cy+r*math.cos(a))*Z)     # a: from the bottom up, to the right
def band(R,r,a,b,c,w=2):
    n=max(2,int(abs(b-a)*40)); d.polygon([P(R,a+(b-a)*i/n) for i in range(n+1)]+[P(r,b-(b-a)*i/n) for i in range(n+1)],fill=c); w and d.line([P(R,a+(b-a)*i/n) for i in range(n+1)]+[P(r,b-(b-a)*i/n) for i in range(n+1)]+[P(R,a)],fill=INK,width=w*Z,joint='curve')
def man(q,u,v,c,k,look=-1):    # from above: shoulders and head
    x,y=q(u,v); s=6.2*k*Z; ax,ay=q(u+1,v); t=math.atan2(ay-y,ax-x); co,si=math.cos(t),math.sin(t)
    d.polygon([(x+(s*math.cos(i*.4)*co-s*.62*math.sin(i*.4)*si),y+(s*math.cos(i*.4)*si+s*.62*math.sin(i*.4)*co)) for i in range(16)],fill=c,outline=INK); d.ellipse([x-s*.5,y-s*.5,x+s*.5,y+s*.5],fill=(112,76,52),outline=INK)
def rect(q,u,v,U,V,c,w=1): p=[q(u,v),q(U,v),q(U,V),q(u,V)]; d.polygon(p,fill=c); d.line(p+[p[0]],fill=INK,width=max(1,int(w*Z)))
def room(q,k,door=1):          # u across, v from the blackboard (0) to the back (100)
    rect(q,-17,1,13,6,(52,84,68),k); man(q,-3,19,(150,34,34),k)
    for r in range(3):
        for c in(-1,0,1): rect(q,c*19-7,33+r*22,c*19+7,40+r*22,(164,118,78),k*.6); man(q,c*19,46+r*22,(66,84,142),k)
lo,hi=math.radians(26),math.radians(160); st=(hi-lo)/12
d.rectangle([20*Z,70*Z,940*Z,936*Z],fill=(176,204,222)); g=cy+R2+26; d.rectangle([20*Z,g*Z,940*Z,990*Z],fill=(126,96,70)); d.rectangle([20*Z,g*Z,940*Z,(g+8)*Z],fill=(142,160,92))
d.ellipse([(cx-277)*Z,(cy-277)*Z,(cx+277)*Z,(cy+277)*Z],fill=(120,146,196),outline=INK,width=2*Z); d.ellipse([(cx-226)*Z,(cy-226)*Z,(cx+226)*Z,(cy+226)*Z],fill=(176,204,222),outline=INK,width=2*Z)
band(R0+8,R2-4,0,2*math.pi,STONE,2); band(R1-2,R2+4,0,2*math.pi,HALL,1)
band(R0,R2+4,-lo,lo,DARK); [d.line([P(R0-4,lo*i/5),P(R1,lo*i/5)],fill=(140,120,108),width=3*Z) for i in range(-4,5)]
for sg in(-1,1):
    for i in range(12):
        a,b=lo+st*i,lo+st*(i+1); band(R0,R1,sg*(a+.008),sg*(b-.008),C[i//3],2); m=sg*(a+b)/2
        def q(u,v,m=m): r=R1+3+v*1.13; t=u*1.05; return ((cx+r*math.sin(m)+t*math.cos(m))*Z,(cy+r*math.cos(m)-t*math.sin(m))*Z)
        room(q,1); s=m+sg*.0; e=.078; band(R1+4,R1-5,m+e-.028,m+e+.022,(214,60,46),1)
        if i%3==0 and i: band(R1-2,R2+4,sg*(a-.012),sg*(a+.012),(236,196,84),1)
    band(R1-2,R2+4,sg*(lo-.012),sg*(lo+.012),(96,72,60),1)
    man(lambda u,v:P(303+v,sg*(lo+st*4.4)),0,0,(70,120,84),1.3)
band(R0+20,R2+4,hi,2*math.pi-hi,(240,214,128),2)
for i in range(10): man(lambda u,v:P(372+(12 if i in(0,9) else 0)+v,math.pi+(i-4.5)*.062+u*.003),0,0,(150,34,34),1.25)
man(lambda u,v:P(318+v,math.pi+u*.003),0,0,(236,226,240),1.6)
T=lambda x,y,t,z=20,b='b',c=INK,an='lm': d.text((x*Z,y*Z),t,font=F(z,b),fill=c,anchor=an)
T(24,34,'El Aro por dentro: visto de frente, es el plano',34)
T(cx,cy-20,'el que gira',30,an='mm'); T(cx,cy+18,'por aquí se ve el cielo',20,'',an='mm')
def lab(p,x,y,t,an='mm'): d.line([p,(x*Z,y*Z)],fill=INK,width=2*Z); w=d.textlength(t,font=F(19))/Z/2+10; d.rounded_rectangle([(x-w)*Z,(y-16)*Z,(x+w)*Z,(y+16)*Z],8*Z,fill=PAPER,outline=INK,width=2*Z); T(x,y-1,t,19,an='mm')
lab(P(380,math.pi-.3),812,112,'el cónclave'); lab(P(303,lo+st*8.2),cx+120,cy-120,'el pasillo'); lab(P(R1,-(lo+st*7.5)+.078),cx-110,cy-120,'las puertas'); lab(P(400,.12),cx+235,968,'lo enterrado')
lab(P(303,lo+st*3),cx+96,cy+126,'solo pasas si tienes el rango')
for y,c,t in((204,C[0],'Aspirante'),(170,C[1],'Discípulo'),(136,C[2],'Erudito'),(102,C[3],'Maestro')): d.rectangle([40*Z,(y-12)*Z,64*Z,(y+12)*Z],fill=c,outline=INK,width=2*Z); T(74,y-1,t,20,c=INK)
# one class, close
X,Y,S=980,120,3.3; T(X,92,'Una clase, como la ves tú jugando',25); d.rectangle([X*Z,Y*Z,(X+590)*Z,(Y+412)*Z],fill=STONE,outline=INK,width=3*Z); d.rectangle([(X+12)*Z,(Y+12)*Z,(X+578)*Z,(Y+66)*Z],fill=HALL,outline=INK,width=Z)
d.rectangle([(X+150)*Z,(Y+78)*Z,(X+440)*Z,(Y+400)*Z],fill=C[1],outline=INK,width=3*Z); q=lambda u,v:((X+295+u*S*1.25)*Z,(Y+82+v*3.12)*Z); room(q,2.5)
d.rectangle([(X+366)*Z,(Y+64)*Z,(X+418)*Z,(Y+82)*Z],fill=(214,60,46),outline=INK,width=2*Z); man(lambda u,v:((X+392+u)*Z,(Y+39+v)*Z),0,0,(70,120,84),2.5)
for bx in(X+12,X+452): d.rectangle([bx*Z,(Y+78)*Z,(bx+126)*Z,(Y+400)*Z],fill=C[1],outline=INK,width=2*Z); T(bx+63,Y+240,'otra clase',17,'',an='mm')
T(X+24,Y+38,'pasillo',19,''); T(X+590,Y+434,'la pizarra, hacia el centro del aro; el fondo, hacia fuera',18,'',an='rm')
# from the side
Y=640; T(X,Y-28,'Desde fuera, de lado: están así',25); d.rectangle([X*Z,Y*Z,(X+590)*Z,(Y+330)*Z],fill=(176,204,222),outline=INK,width=3*Z); d.rectangle([(X+2)*Z,(Y+286)*Z,(X+588)*Z,(Y+328)*Z],fill=(142,160,92))
bx=X+150; d.rectangle([(bx-16)*Z,(Y+14)*Z,(bx+130)*Z,(Y+290)*Z],fill=HALL,outline=INK,width=2*Z); d.rectangle([(bx-16)*Z,(Y+14)*Z,(bx+2)*Z,(Y+290)*Z],fill=(150,120,92),outline=INK,width=2*Z); d.rectangle([(bx+122)*Z,(Y+14)*Z,(bx+130)*Z,(Y+290)*Z],fill=(170,220,240),outline=INK,width=Z)
def lie(x,y,c): d.polygon([(x*Z,(y-10)*Z),(x*Z,(y+10)*Z),((x+38)*Z,(y+5)*Z),((x+38)*Z,(y-5)*Z)],fill=c,outline=INK); d.ellipse([(x+37)*Z,(y-8)*Z,(x+53)*Z,(y+8)*Z],fill=(232,196,160),outline=INK)
for i,y in enumerate((44,80,116)): lie(bx+2,Y+y,(66,84,142)); d.rectangle([(bx+2)*Z,(Y+y+15)*Z,(bx+24)*Z,(Y+y+20)*Z],fill=(164,118,78),outline=INK)
lie(bx+2,Y+156,(150,34,34)); d.rectangle([(bx+2)*Z,(Y+180)*Z,(bx+92)*Z,(Y+186)*Z],fill=(52,84,68),outline=INK); lie(bx+2,Y+232,(70,120,84))
yx=X+400; d.polygon([((yx-10)*Z,(Y+300)*Z),((yx+10)*Z,(Y+300)*Z),((yx+5)*Z,(Y+262)*Z),((yx-5)*Z,(Y+262)*Z)],fill=(70,120,84),outline=INK); d.ellipse([(yx-8)*Z,(Y+247)*Z,(yx+8)*Z,(Y+263)*Z],fill=(232,196,160),outline=INK)
T(yx+18,Y+272,'tú, en el patio',18,''); T(bx+142,Y+60,'cristal: su techo',18,''); T(X+12,Y+60,'su suelo',18,''); T(bx+142,Y+116,'ellos no lo notan: la magia les',18,''); T(bx+142,Y+140,'gira el peso. Dentro, todo es normal',18,'')
im.resize((W,H),Image.LANCZOS).save(sys.argv[1],quality=91)
