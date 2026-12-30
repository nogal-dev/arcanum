# The building at the foot of the Aro: python tools/planos/colegio_entrada.py outside.jpg inside.jpg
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
def ringfront(q,k,ang,back=False):
    def band(R,r,sx,c,n=72,back=False):
        for i in range(n):
            a,b=2*math.pi*i/n,2*math.pi*(i+1)/n; P=lambda r,a:q(r*math.sin(a)*sx,35-r*math.cos(a)); poly([P(R,a),P(R,b),P(r,b),P(r,a)],c if i%2 else tuple(int(v*.95) for v in c),None)
            if i%2==0 and not back: x,y=P((R+r)/2,(a+b)/2); disc(x,y,k*.62,LIT,INK,1)
        for rr in(R,r): line([q(rr*math.sin(2*math.pi*i/90)*sx,35-rr*math.cos(2*math.pi*i/90)) for i in range(91)],INK,2)
    band(28,19,math.cos(ang),(120,146,196)); band(45,29,1,(206,196,174) if back else (226,216,194),back=back)
def person(x,y,c,s=1): poly([(x-4*s,y),(x+4*s,y),(x+2*s,y-10*s),(x-2*s,y-10*s)],c,INK,1); disc(x,y-13*s,3*s,(232,196,160),INK,1)
ROBES=[(60,80,150),(150,66,54),(70,116,80),(206,160,60),(120,80,150)]
def door(q,s=1,c=(66,44,36)):
    p=[q(-3.2*s,0),q(-3.2*s,5*s)]+[q(-3.2*s*math.cos(t*math.pi/8),5*s+2.6*s*math.sin(t*math.pi/8)) for t in range(1,8)]+[q(3.2*s,5*s),q(3.2*s,0)]; poly(p,c)
    p=[q(-2.2*s,0),q(-2.2*s,4.6*s),q(0,6.4*s),q(2.2*s,4.6*s),q(2.2*s,0)]; poly(p,(250,206,120),(120,70,40),1)
def moss(q,k,rnd):
    # green that climbs the back of the ring that never moves, from the ground up, thinner the higher
    for s in(-1,1):
        n=26; hi=math.radians(118); e=[(45,0)]; inn=[]
        for t in range(n+1):
            a=.6+(hi-.6)*t/n; f=(1-t/n)**.8; inn.append((max(29.2,45-16*f*(.86+.3*rnd.random())),a))
        poly([q(s*45*math.sin(.6+(hi-.6)*t/n),35-45*math.cos(.6+(hi-.6)*t/n)) for t in range(n+1)]+[q(s*r*math.sin(a),35-r*math.cos(a)) for r,a in inn[::-1]],(116,142,76),(78,100,50),1.5)
        for _ in range(150):
            t=rnd.random()**1.5; a=.6+(hi-.6)*t; r=45-16*(1-t)**.8*rnd.random()*.92; x,y=q(s*r*math.sin(a),35-r*math.cos(a)); disc(x,y,rnd.uniform(1.5,4),rnd.choice(((92,120,58),(136,160,88),(104,132,66))),None)
        for _ in range(26):     # loose tufts and hanging strands higher up
            a=rnd.uniform(1.2,2.35); r=rnd.uniform(33,44.5); x,y=q(s*r*math.sin(a),35-r*math.cos(a)); disc(x,y,rnd.uniform(2,5),(116,142,76),(78,100,50),1); line([(x,y),(x+rnd.uniform(-2,2),y+rnd.uniform(8,20))],(96,122,60),1.6)
def options(out):
    new(1560,930); T(36,44,'La entrada del Aro: gradería delante, loma detrás',36)
    k=7.4
    for i,(n,a) in enumerate((('Por delante, según llegas de la ciudad','Escalones de lado a lado, y los cristales de las clases mirando a la capital.'),('Por detrás, hacia el muelle','Hierba, y el verde ya se está subiendo por el Aro. Por aquí no hay cristales.'))):
        x0=36+i*756; X1=x0+732; cx=x0+366; g=770; q=lambda x,y:(cx+x*k,g-y*k); rnd=random.Random(i+3)
        d.rectangle([x0*Z,84*Z,X1*Z,850*Z],fill=SKY)
        ringfront(q,k,.75,i==1)
        if i: moss(q,k,rnd)
        d.rectangle([x0*Z,g*Z,X1*Z,850*Z],fill=GRASS)
        dm=[q(9*math.cos(math.pi*t/16),86+3.6*math.sin(math.pi*t/16)) for t in range(17)]; poly([q(-6.6,79),q(-6.6,80.6),q(-9.6,80.6)]+dm[::-1]+[q(9.6,80.6),q(6.6,80.6),q(6.6,79)],(214,200,172)); [disc(*q(u*5,84),5,LIT,INK,1.5) for u in(-1,0,1)]
        s=[q(*p) for p in shell()]
        if i==0:
            poly(s,(212,200,176))
            for j in range(1,13):
                yy=j*TOP/13; w=BH-(BH-TH)*yy/TOP; b=0 if yy<6 else math.sqrt(max(0,841-(35-yy)**2))
                for u in(-1,1): poly([q(u*b,yy),q(u*w,yy),q(u*w,yy-.42),q(u*b,yy-.42)],(162,148,124),None); line([q(u*b,yy),q(u*w,yy)],INK,1)
            for _ in range(46):
                j=rnd.randint(0,12); yy=j*TOP/13; w=BH-(BH-TH)*yy/TOP-2; b=max(6.5,math.sqrt(max(0,841-(35-yy-2.6)**2)) if yy+2.6>6 else 0)+.8
                if w>b: x,y=q(rnd.choice((-1,1))*rnd.uniform(b,w),yy); person(x,y,rnd.choice(ROBES),1.1)
            poly([q(-5,0),q(-5,5.4),q(5,5.4),q(5,0)],(190,178,156)); line([q(*p) for p in bowl()],(222,178,70),6); door(q,.72)
            x,y=q(-11.5,-3.4); poly([(x-12,y+10),(x+12,y+10),(x+12,y-5),(x-12,y-5)],(150,142,130)); person(x,y-5,(188,182,170),1.7); line([(x+5,y-20),(x+19,y-24)],(188,182,170),4); x+=40; poly([(x-12,y+10),(x+12,y+10),(x+12,y-3),(x-12,y-3)],(150,142,130))
        else:
            poly(s,(122,148,78))
            for _ in range(300):
                yy=rnd.uniform(.6,TOP-1); w=BH-(BH-TH)*yy/TOP-1.2; b=(math.sqrt(max(0,841-(35-yy-1.6)**2)) if yy+1.6>6 else 0)+.4
                if w>b: x,y=q(rnd.choice((-1,1))*rnd.uniform(b,w),yy); line([(x-2,y-5),(x,y),(x+3,y-6)],(92,118,58),1.4) if rnd.random()<.84 else disc(x,y,3,rnd.choice(((240,226,120),(236,236,240),(210,120,140))),INK,1)
            for u,xx,yy in((-1,25,8),(1,24,8.6),(1,29,3)): x,y=q(u*xx,yy); d.rectangle([(x-3)*Z,(y-6)*Z,(x+3)*Z,(y+10)*Z],fill=(98,72,50)); disc(x,y-20,20,(84,116,64))
            line([q(*p) for p in bowl()],(222,178,70),6); x,y=q(-15,0)
            poly([q(-19,0),q(-18.4,5.2),q(-12.6,5.2),q(-12,0)],(170,158,136)); poly([q(-17.4,0),q(-17.4,4),q(-13.6,4),q(-13.6,0)],(104,76,52))
            x,y=q(-23.5,-2.6); poly([(x-26,y),(x+26,y),(x+22,y-16),(x-22,y-16)],(150,108,72)); [disc(x+u,y-18,8,(196,150,84)) for u in(-12,2,14)]; [disc(x+u,y+3,8,(98,72,50)) for u in(-15,15)]; person(x+42,y+6,ROBES[3],1.3)
            person(*q(12,3),ROBES[2],1.1); person(*q(15,4.4),ROBES[4],1.1)
        for m,xx in enumerate((-33,8,17.5,29)): x,y=q(xx,-6-m%2*2.4); person(x,y,ROBES[(m+i)%5],1.4)
        d.rectangle([(X1+1)*Z,84*Z,(X1+24)*Z,852*Z],fill=PAPER); d.rectangle([x0*Z,84*Z,X1*Z,850*Z],outline=INK,width=3*Z); T(x0+6,876,n,25); T(x0+6,906,a,18,'')
    im.resize((1560,930),Image.LANCZOS).save(out,quality=91)
def inside(out):
    global im,d
    W,H=1580,1390; new(W,H); T(36,44,'La entrada por dentro',36)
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
    T(36,44,'La entrada por dentro',36)
    for n,x,y in((1,-7.5,9.2),(2,3.6,2.6),(3,-29,3),(3,29,3),(4,0,-4.6)): num(*q(x,y),n,16)
    L=[(1,'El techo es la panza de un cuenco','El aro que gira barre una bola, y el tejado se\nhunde para dejarle sitio. Ahí van las runas:\nbrillan justo encima de quien entra.'),(2,'La escalera del centro','Sube al comedor. Es el único punto del aro\nque gira que no se mueve de sitio.'),(3,'Las dos curvas','El suelo se dobla y sube por la pared, y tú\nsigues andando. Al otro lado, las clases.'),(4,'Lo enterrado','Debajo del suelo que pisas.')]
    y=110
    for n,a,b_ in L: num(1066,y,n,16); T(1096,y-1,a,25); T(1096,y+24,b_,19,'',an='la'); y+=78+26*(b_.count('\n')+1)
    # the plan, from above
    T(36,734,'Desde arriba, como se juega',28); s=14; ox,oy=530,788; Dp=40
    P=lambda x,y:(ox+x*s,oy+y*s); hw=lambda y:26+8*y/Dp
    d.rectangle([36*Z,758*Z,1024*Z,1366*Z],fill=GRASS); 
    poly([P(-hw(0)-1.6,-.4),P(hw(0)+1.6,-.4),P(hw(33)+1.6,33.6),P(-hw(33)-1.6,33.6)],(150,138,118)); poly([P(-hw(0),1),P(hw(0),1),P(hw(33),32),P(-hw(33),32)],(232,220,192))
    for y in range(3,32,3): line([P(-hw(y),y),P(hw(y),y)],(214,200,170),1)
    wall=lambda *p:line([P(*u) for u in p],(110,98,84),6)
    # rooms at the back and the sides
    wall((-26.9,10),(-22,10)); wall((-18.6,10),(-8,10)); wall((-8,10),(-8,1)); wall((8,1),(8,10)); wall((8,10),(18.6,10)); wall((22,10),(26.9,10)); wall((-8,10),(-5.4,10)); wall((5.4,10),(8,10))
    poly([P(-hw(24.5),24.5),P(hw(24.5),24.5),P(hw(33),32),P(-hw(33),32)],(214,206,190)); line([P(-hw(24.5),24.5),P(hw(24.5),24.5)],(190,60,46),4)
    # runes, seen as the light they throw on the floor
    m=Image.new('L',im.size); e=ImageDraw.Draw(m); c0=P(0,17)
    for r in(11,8.6,4.2): e.ellipse([(c0[0]-r*s)*Z,(c0[1]-r*s*.9)*Z,(c0[0]+r*s)*Z,(c0[1]+r*s*.9)*Z],outline=255,width=3*Z)
    for i in range(20): a=i*math.pi/10; e.line([((c0[0]+u*s*math.cos(a+v))*Z,(c0[1]+u*s*.9*math.sin(a+v))*Z) for u,v in(((9.1,-.05),(10.5,0),(9.1,.05)) if i%2 else ((9.1,0),(10.5,0)))],fill=255,width=2*Z)
    im.paste((120,200,240),(0,0),m.filter(ImageFilter.GaussianBlur(4*Z))); im.paste((70,150,205),(0,0),m.point(lambda v:v*3//5)); d=ImageDraw.Draw(im)
    # stair in the middle
    disc(*c0,2.6*s,(206,192,164)); [line([c0,(c0[0]+2.6*s*math.cos(i*math.pi/6),c0[1]+2.6*s*math.sin(i*math.pi/6))],(130,112,94),1.5) for i in range(12)]; disc(*c0,.7*s,(150,132,110))
    # the two curves: the floor going up the wall
    for u in(-1,1):
        for i in range(7): x=u*(24.4+i*.9); poly([P(x,13),P(x+u*.9,13),P(x+u*.9,21),P(x,21)],tuple(int(v*(1-.07*i)) for v in(238,196,120)),(150,110,60),1)
        x,y=P(u*21.4,17); poly([(x+u*16,y),(x-u*8,y-12),(x-u*8,y+12)],(214,60,46),None)
    # door, courtyard, founder
    poly([P(-3.4,31.6),P(3.4,31.6),P(3.4,34),P(-3.4,34)],(250,206,120)); poly([P(-3.4,34),P(3.4,34),P(6,42.4),P(-6,42.4)],(206,196,176),(150,140,122),1)
    disc(*P(-12,38),1.7*s,(170,162,148)); disc(*P(-12,38),.8*s,(214,208,196)); line([P(-11.2,38),P(-9.4,38)],(214,208,196),5); disc(*P(-7.6,38),1.7*s,(170,162,148))
    # furniture
    def box(x,y,X,Y,c=(150,108,72)): poly([P(x,y),P(X,y),P(X,Y),P(x,Y)],c,INK,1.5)
    box(-15,23.4,15,25.6); [person(*P(x,23.2),(110,60,50),1.2) for x in(-8,8)]                 # admission, and its two gates
    for u in(-1,1): wall((u*15,24.5),(u*18,24.5)); wall((u*22.4,24.5),(u*31.4,24.5)); poly([P(u*18,24.1),P(u*22.4,24.1),P(u*22.4,24.9),P(u*18,24.9)],(236,196,84),INK,1.5)
    [box(u,28,u+6,29) for u in(-25,-15,9,19)]; [box(u+i*4.4,31.1,u+3.4+i*4.4,32,(196,160,90)) for u in(-25,8.4) for i in range(4)]
    box(-14,20.6,-5.6,21.3,(110,76,52)); [box(-13.6+i*1.4,20.7,-12.6+i*1.4,21.2,(246,236,212)) for i in range(6)]
    box(-5,8.6,5,10.2); box(-6.6,1.6,6.6,2.6,(110,76,52)); person(*P(0,8.2),(120,96,60),1.3); [box(-6+i*1.7,1.7,-4.8+i*1.7,2.5,(246,236,212)) for i in range(7)]
    [disc(*P(-25+i*1.8,2.4),7,LIT,INK,1) for i in range(8)]; [box(-25.6+i*1.8,7.6,-24.5+i*1.8,9,ROBES[i%5]) for i in range(2)]; [box(-17.8+i*1.5,7.6,-16.8+i*1.5,9,ROBES[(i+2)%5]) for i in range(6)]; box(-10.4,2,-9,7,(110,76,52))
    box(9.4,1.8,11.4,6.6,(150,108,72)); [disc(*P(13.2+i*1.9,2.4),10,(150,108,72)) for i in range(3)]; poly([P(20.6,2),P(24.8,2),P(24.8,6),P(20.6,6)],(58,44,40)); [line([P(21.2+i*.95,2),P(21.2+i*.95,6)],(150,150,156),2) for i in range(4)]
    poly([P(16,-1.2),P(19.4,-1.2),P(19.4,1),P(16,1)],(104,76,52))
    for i,(x,y) in enumerate(((-3,30),(12,27),(-19,26.8),(8,19),(-16,15),(17,15),(5,12.6),(-6,13),(-10,22.4))):
        X,Y=P(x,y); c=ROBES[i%5] if i>2 else (150,130,104); disc(X,Y,10,c); disc(X,Y,5,(112,76,52),INK,1)
    N=[(5,0,30),(6,0,24.5),(7,-29.2,22.6),(7,29.2,22.6),(8,-22.6,30),(8,24,30),(9,-4,20.9),(10,-2.6,5.4),(11,-17,5.2),(12,14.4,5.8),(13,22.7,7.6),(14,13.6,-.2),(2,3.8,17),(3,-29.4,11.6),(3,29.4,11.6),(15,-9.8,35.2)]
    for n,x,y in N: num(*P(x,y),n)
    d.rectangle([36*Z,758*Z,1024*Z,1366*Z],outline=INK,width=3*Z); d.rectangle([0,1368*Z,W*Z,H*Z],fill=PAPER)
    L=[(5,'La puerta','gris: hasta aquí entra cualquiera'),(6,'La admisión','larga; quien no es mago espera sentado'),(7,'Los dos pasos','solo magos y quien trabaja aquí'),(8,'Las promociones','un cuadro por año; en uno falta una cara'),(9,'El tablón','las notas: la tuya junto a la de tu amigo'),(10,'Los encargos','los da Barnaby'),(11,'Faroles y ropero','ocho ganchos: el día del torneo, tu túnica'),(12,'El almacén','lo que sube del muelle'),(13,'La reja','por ahí bajan bandejas de comida'),(14,'La puerta de atrás','da a la loma'),(15,'La fundadora, en el patio','')]
    y=770
    for n,a,b_ in L: num(1066,y,n,14); T(1094,y-8 if b_ else y-1,a,21); T(1094,y+14,b_,17,'',(92,74,64)); y+=55
    im.resize((W,H),Image.LANCZOS).save(out,quality=91)
options(sys.argv[1]); inside(sys.argv[2])
