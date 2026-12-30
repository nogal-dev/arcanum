# The building at the foot of the Aro: python tools/planos/colegio_entrada.py options.jpg inside.jpg
# In squares: the Aro's outer radius is 45, its corridor's inner wall 29, its middle 35 over the ground; the ring that turns sweeps a ball of 28.
import sys,math,random
from PIL import Image,ImageDraw,ImageFont,ImageFilter
Z=2; INK=(48,36,34); PAPER=(251,244,226); RED=(170,36,34); SKY=(176,204,222); GRASS=(142,160,92); STONE=(206,196,176); LIT=(250,224,140)
F=lambda z,b='b': ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',int(z*Z))
def new(w,h):
    global im,d; im=Image.new('RGB',(w*Z,h*Z),PAPER); d=ImageDraw.Draw(im)
def T(x,y,t,z=20,b='b',c=INK,an='lm'): d.multiline_text((x*Z,y*Z),t,font=F(z,b),fill=c,anchor=an,align='center' if an[0]=='m' else 'left',spacing=4*Z)
def poly(p,f,o=INK,w=2):
    p=[(x*Z,y*Z) for x,y in p]; d.polygon(p,fill=f)
    if o: d.line(p+[p[0]],fill=o,width=int(w*Z),joint='curve')
def line(p,c=INK,w=2): d.line([(x*Z,y*Z) for x,y in p],fill=c,width=int(w*Z),joint='curve')
def disc(x,y,r,f,o=INK,w=2): d.ellipse([(x-r)*Z,(y-r)*Z,(x+r)*Z,(y+r)*Z],fill=f,outline=o,width=int(w*Z) if o else 0)
def num(x,y,n,r=14): disc(x,y,r,RED,(255,250,236),2); T(x,y-1,str(n),r*1.15,c=(255,255,255),an='mm')
BH,TH,TOP=36,25,17        # half the base, half the top, height
bowl=lambda n=24:[(x,35-math.sqrt(29*29-x*x)) for x in [22.6-45.2*i/n for i in range(n+1)]]
def shell(): return [(-BH,0),(-TH,TOP)]+bowl()[::-1]+[(TH,TOP),(BH,0)]
def ringfront(q,k,ang,low=False):
    def band(R,r,sx,c,n=72):
        for i in range(n):
            a,b=2*math.pi*i/n,2*math.pi*(i+1)/n; P=lambda r,a:q(r*math.sin(a)*sx,35-r*math.cos(a)); poly([P(R,a),P(R,b),P(r,b),P(r,a)],c if i%2 else tuple(int(v*.95) for v in c),None)
            if i%2==0: x,y=P((R+r)/2,(a+b)/2); disc(x,y,k*.62,LIT,INK,1)
        for rr in(R,r): line([q(rr*math.sin(2*math.pi*i/90)*sx,35-rr*math.cos(2*math.pi*i/90)) for i in range(91)],INK,2)
    band(28,19,math.cos(ang),(120,146,196)); band(45,29,1,(226,216,194))
def person(x,y,c,s=1): poly([(x-4*s,y),(x+4*s,y),(x+2*s,y-10*s),(x-2*s,y-10*s)],c,INK,1); disc(x,y-13*s,3*s,(232,196,160),INK,1)
ROBES=[(60,80,150),(150,66,54),(70,116,80),(206,160,60),(120,80,150)]
def door(q,s=1,c=(66,44,36)):
    p=[q(-3.2*s,0),q(-3.2*s,5*s)]+[q(-3.2*s*math.cos(t*math.pi/8),5*s+2.6*s*math.sin(t*math.pi/8)) for t in range(1,8)]+[q(3.2*s,5*s),q(3.2*s,0)]; poly(p,c)
    p=[q(-2.2*s,0),q(-2.2*s,4.6*s),q(0,6.4*s),q(2.2*s,4.6*s),q(2.2*s,0)]; poly(p,(250,206,120),(120,70,40),1)
def options(out):
    new(1800,770); T(36,44,'La entrada del Aro: tres maneras de taparle el pie',36)
    k=5.5
    for i,(n,a) in enumerate((('A. La cuna','De piedra, sobria. La puerta manda.'),('B. La gradería','Todo escalones: aquí se sienta el Colegio entero.'),('C. La loma','Hierba encima: el Aro parece salir de una colina.'))):
        x0=36+i*586; cx=x0+278; g=610; q=lambda x,y:(cx+x*k,g-y*k)
        d.rectangle([x0*Z,84*Z,(x0+556)*Z,680*Z],fill=SKY); ringfront(q,k,.75); d.rectangle([x0*Z,g*Z,(x0+556)*Z,680*Z],fill=GRASS); x,y=q(0,80); poly([(x-15,y+4),(x+15,y+4),(x+15,y-14),(x-15,y-14)],(236,214,160)); poly([(x-20,y-14),(x+20,y-14),(x,y-32)],(150,60,46))
        s=[q(*p) for p in shell()]; rnd=random.Random(i+3)
        if i==0:
            poly(s,(190,178,156))
            for yy in range(2,17,3): w=BH-(BH-TH)*yy/TOP-.4; b=0 if yy<6 else math.sqrt(max(0,841-(35-yy)**2)); [line([q(u*b,yy),q(u*w,yy)],(158,146,126),1) for u in(-1,1)]
            for u in(-1,1):
                for xx in(9,15.5,22): poly([q(u*(xx-1.4),1.5),q(u*(xx-1.4),4.6 if xx<10 else 7),q(u*xx,6 if xx<10 else 8.6),q(u*(xx+1.4),4.6 if xx<10 else 7),q(u*(xx+1.4),1.5)],LIT)
            line([q(*p) for p in bowl()],(222,178,70),5); door(q,.72)
        if i==1:
            poly(s,(212,200,176))
            for j in range(1,13):
                yy=j*TOP/13; w=BH-(BH-TH)*yy/TOP; b=0 if yy<6 else math.sqrt(max(0,841-(35-yy)**2))
                for u in(-1,1): poly([q(u*b,yy),q(u*w,yy),q(u*w,yy-.42),q(u*b,yy-.42)],(162,148,124),None); line([q(u*b,yy),q(u*w,yy)],INK,1)
            for _ in range(34):
                j=rnd.randint(0,12); yy=j*TOP/13; w=BH-(BH-TH)*yy/TOP-2; b=max(6.5,math.sqrt(max(0,841-(35-yy-2.6)**2)) if yy+2.6>6 else 0)+.8
                if w>b: x,y=q(rnd.choice((-1,1))*rnd.uniform(b,w),yy); person(x,y,rnd.choice(ROBES),.9)
            poly([q(-5,0),q(-5,5.4),q(5,5.4),q(5,0)],(190,178,156)); line([q(*p) for p in bowl()],(222,178,70),5); door(q,.72)
        if i==2:
            poly(s,(122,148,78)); 
            for _ in range(170):
                yy=rnd.uniform(.6,TOP-1); w=BH-(BH-TH)*yy/TOP-1.2; b=(math.sqrt(max(0,841-(35-yy-1.6)**2)) if yy+1.6>6 else 0)+.4
                if w>b: x,y=q(rnd.choice((-1,1))*rnd.uniform(b,w),yy); line([(x-2,y-4),(x,y),(x+2,y-5)],(92,118,58),1.4) if rnd.random()<.8 else disc(x,y,2.6,rnd.choice(((240,226,120),(236,236,240),(210,120,140))),INK,1)
            for u in(-1,1):
                x,y=q(u*24,8.6); disc(x,y-16,15,(84,116,64)); d.rectangle([(x-2)*Z,(y-3)*Z,(x+2)*Z,(y+8)*Z],fill=(98,72,50)); x,y=q(u*17,3); person(x,y,ROBES[0],.9); person(x+16,y+4,ROBES[1],.9)
            poly([q(-6.6,0),q(-5.6,5.5),q(5.6,5.5),q(6.6,0)],(190,178,156)); line([q(*p) for p in bowl()],(222,178,70),5); door(q,.72)
        for m,xx in enumerate((-31,-17,17.5,29)): x,y=q(xx,-6-m%2*2.4); person(x,y,ROBES[(m+i)%5],1.1)
        # the founder, and the plinth with nobody on it
        x,y=q(-11.5,-3.4); poly([(x-9,y+8),(x+9,y+8),(x+9,y-4),(x-9,y-4)],(150,142,130)); person(x,y-4,(188,182,170),1.35); line([(x+4,y-16),(x+15,y-19)],(188,182,170),3); x+=30; poly([(x-9,y+8),(x+9,y+8),(x+9,y-2),(x-9,y-2)],(150,142,130))
        d.rectangle([x0*Z,84*Z,(x0+556)*Z,680*Z],outline=INK,width=3*Z); T(x0+6,708,n,27); T(x0+6,740,a,19,'')
    im.resize((1800,770),Image.LANCZOS).save(out,quality=91)
def inside(out):
    global im,d
    W,H=1580,1390; new(W,H); T(36,44,'La entrada por dentro (vale para las tres)',36)
    # cut from the front
    k=11.5; cx,g=530,520; q=lambda x,y:(cx+x*k,g-y*k); X0,X1,Y0,Y1=36,1024,84,690
    d.rectangle([X0*Z,Y0*Z,X1*Z,Y1*Z],fill=SKY); d.rectangle([X0*Z,g*Z,X1*Z,Y1*Z],fill=(126,96,70)); d.rectangle([X0*Z,g*Z,X1*Z,(g+8)*Z],fill=GRASS)
    A=lambda r,a:q(r*math.sin(a),35-r*math.cos(a)); lay=im.copy(); 
    def band(R,r,a,b,c,w=2): n=30; poly([A(R,a+(b-a)*i/n) for i in range(n+1)]+[A(r,b-(b-a)*i/n) for i in range(n+1)],c,INK,w)
    band(28,19,-1.3,1.3,(120,146,196))
    band(45,29,-1.35,1.35,STONE); lo=math.radians(41)
    for s in(-1,1):
        band(33,29.4,s*lo,s*1.3,(232,222,196),1)
        for j in range(4): a=lo+j*.176; band(44.3,33.3,s*(a+.006),s*(a+.17),(170,204,140))
    # the building
    b=bowl(); poly([(q(*p)) for p in shell()],(190,178,156)); hall=[(-33,0),(-28,8)]+[(x,max(5.2,y-1.6) if abs(x)<30 else y) for x,y in b[::-1]]+[(28,8),(33,0)]; poly([q(*p) for p in hall],(246,232,200))
    # what is under the floor
    poly([A(45,-.6+1.2*i/30) for i in range(31)]+[q(23,-1),q(-23,-1)],(64,48,44)); 
    for i in range(-3,4): line([A(44,i*.16),q(35*math.tan(i*.16)*1.03,-1.8)],(140,120,108),3)
    # runes on the belly of the ceiling
    m=Image.new('L',im.size); e=ImageDraw.Draw(m); rp=[q(x,max(5.2,y-1.6)) for x,y in b if abs(x)<15]; e.line([(x*Z,y*Z) for x,y in rp],fill=255,width=9*Z,joint='curve'); im.paste((70,190,255),(0,0),m.filter(ImageFilter.GaussianBlur(9*Z)).point(lambda v:min(255,v*2))); d=ImageDraw.Draw(im); line(rp,(226,248,255),5)
    line([q(*p) for p in b],(222,178,70),5)
    # stair up the middle, and the two curves
    poly([q(-1.8,0),q(-1.8,6.4),q(1.8,6.4),q(1.8,0)],(214,200,172)); [line([q(-1.8,y),q(1.8,y+.6)],(120,100,84),2) for y in(.6,1.6,2.6,3.6,4.6)]
    for s in(-1,1): line([q(s*22.6,1),q(s*25,3),q(s*25.4,8),q(s*24.6,14.6)],(214,60,46),6); x,y=q(s*24.6,15); poly([(x-9,y+6),(x+9,y+6),(x,y-10)],(214,60,46),None)
    for i,xx in enumerate((-20,-15.5,-9,7,11.6,19)): x,y=q(xx,0); person(x,y,ROBES[i%5],1.7)
    # an arrow for the ring that turns
    T(*q(0,14.2),'el aro que gira',21,an='mm',c=(255,255,255))
    im.paste(im.crop((0,0,1,1)),(0,0)); d.rectangle([0,0,X0*Z,H*Z],fill=PAPER); d.rectangle([X1*Z,0,W*Z,H*Z],fill=PAPER); d.rectangle([0,0,W*Z,Y0*Z],fill=PAPER); d.rectangle([0,Y1*Z,W*Z,H*Z],fill=PAPER); d.rectangle([X0*Z,Y0*Z,X1*Z,Y1*Z],outline=INK,width=3*Z)
    T(36,44,'La entrada por dentro (vale para las tres)',36)
    for n,x,y in((1,-7.5,9.2),(2,3.6,2.6),(3,-29,3),(3,29,3),(4,0,-4.6)): num(*q(x,y),n,16)
    L=[(1,'El techo es la panza de un cuenco','El aro que gira barre una bola, y el tejado se\nhunde para dejarle sitio. Ahí van las runas:\nbrillan justo encima de quien entra.'),(2,'La escalera del centro','Sube al comedor. Es el único punto del aro\nque gira que no se mueve de sitio.'),(3,'Las dos curvas','El suelo se dobla y sube por la pared, y tú\nsigues andando. Al otro lado, las clases.'),(4,'Lo enterrado','Debajo del suelo que pisas.')]
    y=110
    for n,a,b_ in L: num(1066,y,n,16); T(1096,y-1,a,25); T(1096,y+24,b_,19,'',an='la'); y+=78+26*(b_.count('\n')+1)
    # the plan, from above
    T(36,734,'Desde arriba, como se juega',28); s=14; ox,oy=530,770; Dp=40
    P=lambda x,y:(ox+x*s,oy+y*s); hw=lambda y:26+8*y/Dp
    d.rectangle([36*Z,758*Z,1024*Z,1366*Z],fill=GRASS); 
    poly([P(-hw(0)-1.6,-.4),P(hw(0)+1.6,-.4),P(hw(33)+1.6,33.6),P(-hw(33)-1.6,33.6)],(150,138,118)); poly([P(-hw(0),1),P(hw(0),1),P(hw(33),32),P(-hw(33),32)],(232,220,192))
    for y in range(3,32,3): line([P(-hw(y),y),P(hw(y),y)],(214,200,170),1)
    wall=lambda *p:line([P(*u) for u in p],(110,98,84),6)
    # rooms at the back and the sides
    wall((-26.4,8),(-14,8)); wall((-14,8),(-14,5.4)); wall((-14,3),(-14,1)); wall((26.4,8),(14,8)); wall((14,8),(14,5.4)); wall((14,3),(14,1))
    wall((-31.6,24),(-18,24)); wall((-18,24),(-18,26.5)); wall((-18,29.6),(-18,32)); wall((31.6,24),(18,24)); wall((18,24),(18,26.5)); wall((18,29.6),(18,32))
    # runes, seen as the light they throw on the floor
    m=Image.new('L',im.size); e=ImageDraw.Draw(m); c0=P(0,16)
    for r in(11,8.6,4.2): e.ellipse([(c0[0]-r*s)*Z,(c0[1]-r*s*.9)*Z,(c0[0]+r*s)*Z,(c0[1]+r*s*.9)*Z],outline=255,width=3*Z)
    for i in range(20): a=i*math.pi/10; e.line([((c0[0]+u*s*math.cos(a+v))*Z,(c0[1]+u*s*.9*math.sin(a+v))*Z) for u,v in(((9.1,-.05),(10.5,0),(9.1,.05)) if i%2 else ((9.1,0),(10.5,0)))],fill=255,width=2*Z)
    im.paste((120,200,240),(0,0),m.filter(ImageFilter.GaussianBlur(4*Z))); im.paste((70,150,205),(0,0),m.point(lambda v:v*3//5)); d=ImageDraw.Draw(im)
    # stair in the middle
    disc(*c0,2.6*s,(206,192,164)); [line([c0,(c0[0]+2.6*s*math.cos(i*math.pi/6),c0[1]+2.6*s*math.sin(i*math.pi/6))],(130,112,94),1.5) for i in range(12)]; disc(*c0,.7*s,(150,132,110))
    # the two curves: the floor going up the wall
    for u in(-1,1):
        for i in range(7): x=u*(24.4+i*.9); poly([P(x,12),P(x+u*.9,12),P(x+u*.9,20),P(x,20)],tuple(int(v*(1-.07*i)) for v in(238,196,120)),(150,110,60),1)
        x,y=P(u*21.4,16); poly([(x+u*16,y),(x-u*8,y-12),(x-u*8,y+12)],(214,60,46),None)
    # door, courtyard, founder
    poly([P(-3.4,31.6),P(3.4,31.6),P(3.4,34),P(-3.4,34)],(250,206,120)); poly([P(-3.4,34),P(3.4,34),P(6,42.4),P(-6,42.4)],(206,196,176),(150,140,122),1)
    disc(*P(-12,38),1.7*s,(170,162,148)); disc(*P(-12,38),.8*s,(214,208,196)); line([P(-11.2,38),P(-9.4,38)],(214,208,196),5); disc(*P(-7.6,38),1.7*s,(170,162,148))
    # furniture
    def box(x,y,X,Y,c=(150,108,72)): poly([P(x,y),P(X,y),P(X,Y),P(x,Y)],c,INK,1.5)
    box(7,24.5,14,26.5); person(*P(10.5,24.3),(110,60,50),1.2)
    box(-24,2.6,-18,4.4); box(-26,6.4,-15,7.4,(110,76,52)); person(*P(-21,2.4),(60,80,150),1.2)
    [box(16.2+i*2.5,1.6,17.6+i*2.5,2.8,(230,190,90)) for i in range(4)]; [disc(*P(16.6+i*1.5,6.6),6,LIT,INK,1) for i in range(6)]
    [box(-32+i*1.6,30.4,-31+i*1.6,31.8,ROBES[i%5]) for i in range(8)]; box(-29,25,-20,26,(110,76,52))
    box(21,25,30,26.4,(110,76,52)); poly([P(23,28),P(27,28),P(27,31.4),P(23,31.4)],(58,44,40)); [line([P(23.6+i*.95,28),P(23.6+i*.95,31.4)],(150,150,156),2) for i in range(4)]
    [box(-11+i*3.2,1,-8.6+i*3.2,1.9,(196,160,90)) for i in range(8)]
    box(-14,24,-8,24.7,(110,76,52)); 
    for i,(x,y) in enumerate(((-3,28),(1.6,24),(-8,12),(8,20),(-16,17),(17,14),(5,7),(-5,6),(-11,26.2))):
        X,Y=P(x,y); disc(X,Y,10,ROBES[i%5]); disc(X,Y,5,(112,76,52),INK,1)
    N=[(5,0,30),(6,14.8,27.4),(7,-14.8,22.6),(8,0,3.6),(9,-20,5.6),(10,20.4,4.6),(11,-24,28.2),(12,20.6,29.6),(2,3.8,16),(3,-29,10.4),(3,29,10.4),(13,-9.8,35.2)]
    for n,x,y in N: num(*P(x,y),n)
    d.rectangle([36*Z,758*Z,1024*Z,1366*Z],outline=INK,width=3*Z); d.rectangle([0,1368*Z,W*Z,H*Z],fill=PAPER)
    L=[(5,'La puerta','abierta de día; de noche, el portero'),(6,'La portería','quién entra, y los recados'),(7,'El tablón','las notas: la tuya junto a la de tu amigo'),(8,'Las promociones','ocho por cuadro; en uno falta una cara'),(9,'El despacho de Edric','los encargos'),(10,'El cuarto de los faroles','para quien vive en la calle de los alumnos'),(11,'El ropero','ocho ganchos: el día del torneo, tu túnica'),(12,'El almacén','una reja, y bandejas de comida que bajan'),(13,'La fundadora, en el patio','con la mano tendida a un pedestal vacío')]
    y=776
    for n,a,b_ in L: num(1066,y,n,15); T(1096,y-9,a,23); T(1096,y+17,b_,18,'',(92,74,64)); y+=65
    im.resize((W,H),Image.LANCZOS).save(out,quality=91)
options(sys.argv[1]); inside(sys.argv[2])
