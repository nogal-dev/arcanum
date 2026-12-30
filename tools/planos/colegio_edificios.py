# Four main buildings for the College that aren't a tower, from the front and from above: python tools/planos/colegio_edificios.py out.jpg
import sys,math,random
from PIL import Image,ImageDraw,ImageFont,ImageFilter
Z=2; FW,FH,TW=980,600,440; random.seed(8); INK=(48,36,34)
F=lambda z,b='b': ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',z)
ST,ST2,ST3=(206,196,176),(176,166,148),(120,110,98); BL,RD,GOLD=(62,86,140),(150,78,56),(236,196,96)
EL=[(214,92,50),(74,132,196),(130,96,62),(206,220,220),(146,152,166),(86,150,72),(170,214,228),(228,196,70),(178,204,198),(214,184,116)]
class D:
    def __init__(s,w,h): s.w,s.h=w,h; s.im=Image.new('RGB',(w*Z,h*Z)); s.d=ImageDraw.Draw(s.im)
    def p(s,pts,f,o=INK,w=2): q=[(x*Z,y*Z) for x,y in pts]; s.d.polygon(q,fill=f); (o and s.d.line(q+[q[0]],fill=o,width=w*Z,joint='curve'))
    def r(s,x,y,X,Y,f,o=INK,w=2): s.d.rectangle([x*Z,y*Z,X*Z,Y*Z],fill=f,outline=o,width=w*Z)
    def e(s,x,y,a,b,f,o=INK,w=2): s.d.ellipse([(x-a)*Z,(y-b)*Z,(x+a)*Z,(y+b)*Z],fill=f,outline=o,width=w*Z)
    def l(s,pts,f,w=2): s.d.line([(x*Z,y*Z) for x,y in pts],fill=f,width=int(w*Z),joint='curve')
    def glow(s,x,y,a,b,c,al,bl=14):
        m=Image.new('L',s.im.size); ImageDraw.Draw(m).ellipse([(x-a)*Z,(y-b)*Z,(x+a)*Z,(y+b)*Z],fill=al); s.im.paste(c,(0,0),m.filter(ImageFilter.GaussianBlur(bl*Z))); s.d=ImageDraw.Draw(s.im)
    def man(s,x,y,c=(60,70,120),k=1): s.p([(x-4*k,y),(x+4*k,y),(x+2*k,y-11*k),(x-2*k,y-11*k)],c,None); s.e(x,y-13*k,2.6*k,2.6*k,(232,196,160),None)
    def out(s): return s.im.resize((s.w,s.h),Image.LANCZOS)
def sky(ground=430):
    s=D(FW,FH)
    for y in range(FH*Z): t=min(1,y/(ground*Z)); s.d.line([(0,y),(FW*Z,y)],fill=tuple(int(a+(b-a)*t) for a,b in zip((120,166,206),(236,226,200))))
    for x,y,k in((130,90,1),(760,70,1.3),(560,130,.8)):
        for i in range(5): s.e(x+i*26*k,y+(i%2)*7,28*k,13*k,(250,248,240),None)
    # the capital, far off
    for i in range(16): x=710+i*16; h=14+22*math.sin(i/15*math.pi)+random.random()*8; s.r(x,ground-14-h,x+13,ground,(176,184,190),None)
    s.p([(0,ground-6),(200,ground-16),(500,ground-6),(820,ground-14),(FW,ground-4),(FW,FH),(0,FH)],(150,166,100),None); return s
def top():
    s=D(TW,FH); s.r(0,0,TW,FH,(146,162,96),None)
    for i in range(24):
        x,y=random.choice([(random.uniform(0,TW),random.uniform(0,60)),(random.uniform(0,TW),random.uniform(545,FH))]); s.e(x,y,9,9,(80,112,62),(42,62,38),1)
    return s
tree=lambda s,x,y,k=1:(s.r(x-2*k,y-14*k,x+2*k,y,(98,72,50),None),s.e(x,y-24*k,13*k,15*k,(84,116,64),(42,62,38),1))
# 1 -------- the ring
def ring():
    s=sky(); cx,cy,R,r=430,268,232,186; g=440
    s.p([(0,g),(FW,g-4),(FW,FH),(0,FH)],(126,96,70),None); s.p([(0,g-8),(430,g-14),(FW,g-8),(FW,g+12),(0,g+12)],(142,160,92),None)
    P=lambda q,a:(cx+q*math.cos(a),cy+q*math.sin(a)); n=60
    for i in range(n):
        a,b=2*math.pi*i/n,2*math.pi*(i+1)/n; y=cy+R*math.sin((a+b)/2); deep=y>g+6
        s.p([P(R,a),P(R,b),P(r,b),P(r,a)],(92,74,62) if deep else (ST if i%2 else (198,188,168)),(70,54,46) if deep else ST3,1)
        m=(a+b)/2; w=P((R+r)/2,m); s.e(*w,5.5,5.5,(200,90,50) if deep and i%3==0 else (56,44,40) if deep else (250,220,140),INK,1)
    lo=math.asin((g-cy)/R)
    for q in(R,r): s.l([P(q,math.radians(t)) for t in range(int(180-math.degrees(lo)),int(360+math.degrees(lo)))],INK,3)
    # the conclave's room, at the very top, and its glass
    for k in(-1,0,1): pass
    s.p([P(R+16,math.radians(t)) for t in range(254,287,3)]+[P(r-12,math.radians(t)) for t in range(286,253,-3)],(150,190,214)); s.l([P(R+16,math.radians(270)),P(r-12,math.radians(270))],INK,2); s.l([P(R+16,math.radians(262)),P(r-12,math.radians(262))],INK,1.5); s.l([P(R+16,math.radians(278)),P(r-12,math.radians(278))],INK,1.5)
    for sg in(-1,1):          # its feet
        x=cx+sg*math.sqrt(((R+r)/2)**2-(g-cy)**2); s.p([(x-58,g+4),(x+58,g+4),(x+40,g-46),(x-40,g-46)],ST2); s.p([(x-13,g+4),(x-13,g-20),(x,g-32),(x+13,g-20),(x+13,g+4)],(70,48,38))
    s.glow(cx,g+2,86,9,(255,240,180),190,6)
    for x in(330,372,470,520,560): s.man(x,g+2,random.choice([BL,RD,(70,110,80)]))
    tree(s,120,g+2,1.3); tree(s,60,g,1); tree(s,760,g,1.2); tree(s,930,g+2,1.4)
    f=F(21*Z); s.d.text((cx*Z,545*Z),'lo que nadie cuenta: el aro sigue por debajo',font=f,fill=(250,226,180),anchor='mm'); s.d.text(((cx+90)*Z,24*Z),'el cónclave',font=f,fill=INK,anchor='lm')
    t=top(); x,y=TW/2,360; S=[(x+150*math.cos(math.radians(a)),y-16-165*max(0,math.sin(math.radians(a)))) for a in range(0,181,6)]; S2=[(x+118*math.cos(math.radians(a)),y-16-128*max(0,math.sin(math.radians(a)))) for a in range(180,-1,-6)]; t.p(S+S2,(112,128,76),None)
    t.glow(x,y-76,70,44,(250,240,180),120,16)
    t.r(x-172,y-20,x+172,y+24,ST)
    for i in range(1,16): t.l([(x-172+i*21.5,y-20),(x-172+i*21.5,y+24)],ST3,1)
    t.r(x-34,y-27,x+34,y+31,(150,190,214)); t.l([(x-34,y+2),(x+34,y+2)],INK,1.5)
    for sg in(-1,1): t.r(x+sg*150-34,y-36,x+sg*150+34,y+40,ST2,INK,2)
    return s.out(),t.out()
# 2 -------- the ten houses
def houses():
    s=sky(); g=452; s.p([(0,g-20),(FW,g-20),(FW,FH),(0,FH)],(142,160,92),None); s.e(470,g+10,420,62,ST2); s.e(470,g+4,404,54,ST); s.e(470,g+4,300,38,(150,140,124),ST3,2); s.e(470,g+4,286,35,ST,ST3,1)
    def one(i,x,b,k):
        c=EL[i]; W=lambda *a,**q:None
        w,h=62*k,[150,120,130,190,170,140,160,200,130,120][i]*k; dk=tuple(int(v*.7) for v in c)
        if i in(0,8): s.r(x-w/2,b-h*.7,x+w/2,b,(132,82,66) if i==0 else ST2); s.r(x+w*.1,b-h,x+w*.34,b-h*.65,dk); s.p([(x-w/2-5,b-h*.7),(x+w/2+5,b-h*.7),(x+w*.3,b-h*.86),(x-w*.3,b-h*.86)],c)
        elif i in(1,9): s.r(x-w/2,b-h*.6,x+w/2,b,ST if i==1 else (222,200,150)); s.d.pieslice([(x-w/2)*Z,(b-h*.95)*Z,(x+w/2)*Z,(b-h*.25)*Z],180,360,fill=c,outline=INK,width=2*Z)
        elif i==2: s.p([(x-w*.6,b),(x-w*.45,b-h*.8),(x-w*.1,b-h),(x+w*.4,b-h*.75),(x+w*.6,b)],c)
        elif i==5: s.r(x-w*.16,b-h*.6,x+w*.16,b,(112,82,56)); s.e(x,b-h*.72,w*.62,h*.3,c)
        elif i==6: s.p([(x-w*.5,b),(x-w*.38,b-h*.6),(x-w*.1,b-h),(x+w*.12,b-h*.7),(x+w*.3,b-h*.85),(x+w*.5,b)],c)
        elif i==3: s.r(x-w*.34,b-h*.7,x+w*.34,b,(232,232,226)); s.p([(x-w*.5,b-h*.7),(x+w*.5,b-h*.7),(x,b-h)],c); s.p([(x+w*.5,b-h*.78),(x+w*1.0,b-h*.9),(x+w*.5,b-h*.6)],(240,240,236))
        else: s.r(x-w*.42,b-h*.7,x+w*.42,b,c if i==4 else (120,112,130)); s.p([(x-w*.5,b-h*.7),(x+w*.5,b-h*.7),(x+w*.2,b-h*.84),(x-w*.2,b-h*.84)],dk); s.l([(x,b-h*.84),(x,b-h)],INK,3); s.e(x,b-h,5,5,c)
        s.r(x-6,b-20,x+6,b,(62,44,36),INK,1); s.r(x-w*.26,b-h*.45,x-w*.1,b-h*.33,(250,220,140),INK,1); s.r(x+w*.1,b-h*.45,x+w*.26,b-h*.33,(250,220,140),INK,1)
    for i,(x,b,k) in enumerate(((330,g-22,.9),(420,g-28,.88),(520,g-28,.88),(612,g-22,.9),(230,g-10,1),(710,g-10,1),(140,g+14,1.15),(800,g+14,1.15),(250,g+44,1.25),(690,g+44,1.25))): one((i*3)%10,x,b,k)
    s.e(470,g+16,44,8,(112,78,54)); [s.man(400+i*34,g+44,random.choice([BL,RD,(70,110,80)]),1.2) for i in range(5)]
    f=F(21*Z); s.d.text((470*Z,555*Z),'cada una, de su ciudad. Se mueven por raíles, despacio',font=f,fill=INK,anchor='mm')
    t=top()
    for cy_,rin,rout,tx in((165,68,104,'cada día'),(435,14,74,'cuando hay cónclave')):
        x=TW/2; t.e(x,cy_,114,114,ST); t.e(x,cy_,88 if rin>50 else 96,88 if rin>50 else 96,ST,ST3,1)
        for i in range(10):
            a=2*math.pi*i/10+(.1 if rin>50 else 0); h=.2 if rin>50 else .31; q=lambda r,b:(x+r*math.cos(b),cy_+r*math.sin(b)); t.p([q(rin,a-h*(1.1 if rin>50 else 1)),q(rout,a-h),q(rout,a),q(rout,a+h),q(rin,a+h*(1.1 if rin>50 else 1))],EL[i])
        t.d.text((x*Z,(cy_+130)*Z),tx,font=F(20*Z),fill=INK,anchor='mm')
    return s.out(),t.out()
# 3 -------- the tower that fell
def fallen():
    s=sky(); g=460; s.p([(0,g-24),(FW,g-24),(FW,FH),(0,FH)],(142,160,92),None)
    parts=[(70,250,150,0),(262,440,146,6),(452,640,140,-4),(652,800,132,5)]
    s.p([(20,g+16),(44,g-60),(66,g-20),(80,g+16)],ST2); s.p([(56,g+16),(70,g-96),(96,g+16)],ST3)
    for a,b,h,dy in parts:
        y0,y1=g+18-h+dy,g+18+dy; s.p([(a,y0),(b,y0),(b+8,(y0+y1)/2),(b,y1),(a,y1),(a-8,(y0+y1)/2)],ST)
        for x in range(a+26,b,30): s.l([(x,y0),(x+5,(y0+y1)/2),(x,y1)],ST2,1.5)
        for x in range(a+22,b-14,44): s.p([(x,y0+36),(x+22,y0+28),(x+22,y0+52),(x,y0+44)],(250,220,140),INK,1)
        m=(a+b)/2; s.r(m-12,y1-34,m+12,y1,(70,48,38)); s.p([(m-20,y1-34),(m+20,y1-34),(m,y1-50)],RD)
        for x in range(a+6,b-4,13): s.l([(x,y0),(x+random.uniform(-4,4),y0-random.uniform(6,14))],(96,130,66),2.5)
    for a,b in((250,262),(440,452),(640,652)): s.r(a-2,g-70,b+6,g+18,(128,94,62))
    s.p([(812,g-122),(812,g+26),(944,g-26)],BL); s.l([(944,g-26),(962,g-20)],GOLD,4); s.e(966,g-18,6,6,GOLD)
    tree(s,170,g-126,1); tree(s,560,g-116,1.2); s.r(330,g-152,372,g-122,(150,110,70)); s.p([(322,g-152),(380,g-152),(351,g-178)],RD)
    s.l([(400,g-124),(400,g+16)],(110,78,52),2.5); s.l([(412,g-124),(412,g+16)],(110,78,52),2.5); [s.l([(400,y),(412,y)],(110,78,52),2) for y in range(g-116,g+14,10)]
    for x in(210,300,480,520,700,880): s.man(x,g+44,random.choice([BL,RD,(70,110,80)]),1.2)
    s.man(480,g-120); s.man(500,g-120,RD)
    s.d.text((470*Z,555*Z),'se cayó hace trescientos años. Dentro cabía más gente, y así se quedó',font=F(21*Z),fill=INK,anchor='mm')
    t=top(); x=TW/2
    for a,b,w,dx in((470,540,50,-4),(360,462,48,3),(250,352,46,-3),(150,242,43,3)):
        t.p([(x-w+dx,a),(x+w+dx,a),(x+w+dx,b),(x-w+dx,b)],ST); [t.l([(x-w+dx,y),(x+w+dx,y)],ST2,1.5) for y in range(a+20,b,20)]; t.l([(x+dx,a),(x+dx,b)],(110,146,76),9)
        t.r(x+w+dx,(a+b)/2-9,x+w+dx+14,(a+b)/2+9,RD)
    t.p([(x-48,144),(x+48,144),(x+4,60)],BL); t.e(x+3,56,5,5,GOLD); t.e(x-60,556,24,10,ST3)
    return s.out(),t.out()
# 4 -------- the bowl
def bowl():
    s=sky(300); s.p([(0,300),(FW,300),(FW,FH),(0,FH)],(142,160,92),None); cx=470
    for i in range(7):
        a,b,y=430-i*56,150-i*20,390+i*20; s.e(cx,y-13,a,b,ST3); s.e(cx,y,a,b,ST if i%2 else (196,186,166))
        if i<6:
            for k in range(9 if i<4 else 5):
                t=math.pi*(1.08+.84*k/(8 if i<4 else 4)); x,Y=cx+(a-26)*math.cos(t),y+(b-9)*math.sin(t); s.p([(x-9,Y),(x-9,Y-15),(x,Y-22),(x+9,Y-15),(x+9,Y)],(74,54,44) if k%2 else (250,220,140),INK,1)
    s.e(cx,512,88,28,(92,142,176)); s.e(cx,510,34,11,GOLD); s.glow(cx,480,30,40,(255,240,180),130,12)
    for k in range(10): t=2*math.pi*k/10; s.e(cx+108*math.cos(t),512+35*math.sin(t),8,6,EL[k])
    s.l([(cx,250),(cx,378)],ST2,1)
    for x,y in((110,360),(180,430),(300,340),(640,342),(760,440),(830,372)): s.man(x,y,random.choice([BL,RD]))
    s.d.text((470*Z,580*Z),'cuanto más sabes, más abajo te sientas',font=F(21*Z),fill=INK,anchor='mm')
    t=top(); x,y=TW/2,300
    for i in range(7): t.e(x,y,196-i*26,196-i*26,ST if i%2 else (190,180,160),ST3,2)
    for a in range(0,360,45): q=lambda r:(x+r*math.cos(math.radians(a)),y+r*math.sin(math.radians(a))); t.l([q(48),q(196)],(150,140,124),5)
    for k in range(10): b=2*math.pi*k/10; t.e(x+34*math.cos(b),y+34*math.sin(b),7,7,EL[k])
    t.e(x,y,16,16,(92,142,176)); return s.out(),t.out()
O=[('A. El Aro',ring,['Un anillo de piedra enorme, de pie. Se entra por un pie y se anda por dentro.','Dentro, el suelo te sigue: nunca hay escaleras, y arriba estás boca abajo sobre el mundo.']),
   ('B. Las diez casas',houses,['Una casa por elemento, traída de cada ciudad, alrededor de un patio.','Cuando se reúne el cónclave, se juntan y forman un solo edificio.']),
   ('C. La torre caída',fallen,['Era la torre de siempre, y se cayó. Nadie la levantó.','Las ventanas dan al suelo y al cielo, y las habitaciones van en fila.']),
   ('D. El Ruedo',bowl,['Un hueco redondo de escalones con aulas. No sube: baja.','El cónclave se sienta en el fondo, y cualquiera puede mirar.'])]
CW=FW+TW+20; CH=FH+190; o=Image.new('RGB',(CW+80,CH*4+110),(251,244,226)); d=ImageDraw.Draw(o); d.text((40,14),'La casa de la élite de la magia: cuatro que no son una torre',font=F(46),fill=INK)
for i,(n,f,t) in enumerate(O):
    y=100+i*CH; d.text((40,y),n,font=F(40),fill=(150,34,34)); a,b=f(); o.paste(a,(40,y+58)); o.paste(b,(40+FW+20,y+58)); d.rectangle([40,y+58,40+FW,y+58+FH],outline=(90,72,58),width=3); d.rectangle([60+FW,y+58,60+FW+TW,y+58+FH],outline=(90,72,58),width=3)
    d.text((60+FW+10,y+64),'desde arriba',font=F(22),fill=(251,244,226),stroke_width=3,stroke_fill=INK); [d.text((40,y+64+FH+j*36),l,font=F(28,''),fill=(72,56,50)) for j,l in enumerate(t)]
o.save(sys.argv[1],quality=88); print(o.size)
