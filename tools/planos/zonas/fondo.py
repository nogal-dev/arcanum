"""The floor of the gulf with the sea taken off, in three zones: python tools/planos/zonas/fondo.py <city.png> <out.jpg>   (city.png: CLEAN=1 python tools/planos/zonas/agua.py city.png)
Squares from the corner of the capital's harbour: (0,0) is unit (832,371) of grande.py, and a unit is 1.28 squares. Four pixels to a square."""
import sys,math,random
import numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter
K=4; X0,Y0,X1,Y1=-8,-30,668,452; W,H=(X1-X0)*K,(Y1-Y0)*K; g=random.Random(5)
F=lambda s:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf' if s>=36 else 'C:/Windows/Fonts/seguisb.ttf',s); INK=(40,34,30); dk=(22,34,44)
mix=lambda a,b,t:tuple(int(x+(y-x)*t) for x,y in zip(a,b))
def sm(p,n=20):
    o=[]; q=[p[0]]+list(p)+[p[-1]]
    for a,b,c,d in zip(q,q[1:],q[2:],q[3:]):
        for k in range(n): t=k/n; o.append(tuple(.5*(2*b[i]+(c[i]-a[i])*t+(2*a[i]-5*b[i]+4*c[i]-d[i])*t*t+(3*b[i]-a[i]-3*c[i]+d[i])*t**3) for i in(0,1)))
    return o+[tuple(p[-1])]
def nz(a,seed): r=np.random.default_rng(seed); i=Image.fromarray(r.random((int((Y1-Y0)/a)+4,int((X1-X0)/a)+4)).astype('float32')); return np.asarray(i.resize((int(i.width*a*K),int(i.height*a*K)),Image.BICUBIC))[:H,:W]
soft=lambda v:(lambda t:t*t*(3-2*t))(np.clip(v,0,1)); V=lambda c:np.array(c,'float32'); P=lambda q:[((x-X0)*K,(y-Y0)*K) for x,y in q]
def mask(p,r=0): i=Image.new('L',(W,H)); ImageDraw.Draw(i).polygon(P(p),fill=255); return np.asarray(i.filter(ImageFilter.GaussianBlur(r)) if r else i).astype('float32')/255
NORTH=[(150,-62),(186,-34),(212,-17),(250,-18),(300,-20),(356,-18),(420,-16),(479,-10),(560,-9),(690,-14)]; SOUTH=[(-20,338),(40,336),(90,340),(122,352),(140,372),(190,378),(236,394),(292,436),(340,440),(400,430),(470,416),(588,402),(690,396)]
CITY=(381,88); LIP=sm([(652,-40),(646,20),(633,88),(612,140),(602,186),(604,270),(620,322),(636,380),(650,440)])
Z12=[(104,138),(160,146),(212,152),(240,168),(290,180),(340,176),(372,166)]; Z23=[(372,166),(364,210),(362,270),(372,330),(380,380),(386,440)]; Z13=[(372,166),(372,110),(366,50),(364,-20)]
ROAD=[(188,16),(214,34),(238,62),(262,92),(276,130),(282,170),(290,206),(318,226),(350,216),(398,203)]; SUCK=[(330,330),(286,318),(236,322),(192,338),(160,352)]; FAST=[(226,20),(270,10),(318,20),(352,44),(392,60),(450,58),(520,44),(590,30)]; SLOW=[(20,180),(60,210),(110,216),(160,200),(210,206),(246,232)]
KELP=[(74,226,40),(118,256,36),(50,284,32),(166,262,40),(206,240,26),(228,284,42),(150,308,24),(286,262,34),(316,296,34),(326,354,34),(288,384,26),(338,244,20),(92,186,22),(150,178,18),(216,196,20),(330,200,18)]
def build(city,out):
    Yp,Xp=np.mgrid[0:H,0:W].astype('float32')/K; Yp+=Y0; Xp+=X0; fine,mid,big,wide=[nz(a,s)-.5 for a,s in((.6,1),(3,2),(14,3),(44,4))]
    land=np.maximum(mask(NORTH+[(700,-60),(212,-60)]),mask(SOUTH+[(700,500),(-20,500)])); c_=np.hypot(Xp-62,Yp-10); an=np.abs(np.arctan2(Yp-10,Xp-62)); quay=(((c_<132)&~((c_>98)&(an<.72)))|((Yp<-20)&(Xp<150))|((Xp<62)&(Yp<138))).astype('float32'); bay=mask([(-20,140),(6,150),(3,240),(8,334),(-20,340)])
    solid=np.maximum(np.maximum(land,quay),bay); sh=np.asarray(Image.fromarray((solid*255).astype('uint8')).resize((W//4,H//4)).filter(ImageFilter.GaussianBlur(24)).resize((W,H),Image.BICUBIC)).astype('float32')/255; sh=np.asarray(sh)
    abyss=mask(LIP+[(720,440),(720,-40)],5); deep=np.clip((Xp-250)/350+wide*.25-sh*.9+(Yp>150)*.05,0,1)                 # how far down the light is
    a=V((206,198,158)); b=V((92,138,146)); c=V((44,76,110)); t=soft(deep*1.9+.18)[...,None]; u=soft(deep*1.5-.55)[...,None]; m=(a*(1-t)+b*t)*(1-u)+c*u; m=m*(1+fine*.1+mid*.09+big*.16)[...,None]
    rp=np.sin((Xp*.35+Yp*.9+mid*5+big*16)*1.1)*soft(1-deep*2); m*=(1+rp*.035)[...,None]                                    # sand in ripples
    r=np.abs(nz(9,21)-.5)+np.abs(nz(5,22)-.5)*.6; k=soft((.05-r)*22)*soft(1-deep*2.1); m=m*(1-k[...,None]*.5)+V((240,246,214))*k[...,None]*.5                # the light that moves on it
    rock=soft((nz(20,41)-.63)*9)*(1-solid); m=m*(1-rock[...,None]*.26)+V((86,92,98))*rock[...,None]*.26*(1+mid*.5)[...,None]
    yy=soft((abyss-.1)*1.3)[...,None]; m=m*(1-yy)+V((7,13,30))*yy
    q=(solid>.5)[...,None]; grass=V((136,148,92))*(1+fine*.16+mid*.12+big*.2)[...,None]; sand=V((222,206,160))*(1+fine*.1)[...,None]; e=soft((sh-.56)*8)[...,None]; m=np.where(q&(quay<.5)[...,None],sand*(1-e)+grass*e,m); m=np.where((quay>.5)[...,None],V((150,142,128))*(1+fine*.1)[...,None],m)
    im=Image.fromarray(np.clip(m,0,255).astype('uint8')); sc=2; L=Image.new('RGBA',(W*sc,H*sc)); d=ImageDraw.Draw(L); S=Image.new('L',(W,H)); ds=ImageDraw.Draw(S); Q=lambda p:[(x*sc,y*sc) for x,y in P(p)]
    def poly(p,c,o=dk,lw=2): d.polygon(Q(p),fill=c); o and d.line(Q(p+p[:1]),fill=o,width=lw*sc,joint='curve')
    def line(p,c,lw): d.line(Q(p),fill=c,width=int(lw*sc),joint='curve')
    def dot(x,y,r,c,o=None,lw=2): (x,y),=P([(x,y)]); r*=K; d.ellipse([(x-r)*sc,(y-r)*sc,(x+r)*sc,(y+r)*sc],fill=c,outline=o,width=lw*sc if o else 0)
    def shade(p,l=3): ds.polygon(P([(x+l,y+l) for x,y in p]),fill=120)
    def rot(x,y,t,p): return [(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t)) for u,v in p]
    ring=lambda x,y,r,n=12,j=0:[(x+r*(1+g.uniform(-j,j))*math.cos(i*6.283/n),y+r*(1+g.uniform(-j,j))*math.sin(i*6.283/n)) for i in range(n)]
    # the quays of the capital, from below: a wall of stone, and the mouth of the sewer
    arc=lambda r,a,b,n=40:[(62+r*math.cos(a+(b-a)*i/n),10+r*math.sin(a+(b-a)*i/n)) for i in range(n+1)]; wall=arc(132,1.57,.72)+arc(98,.72,-.72)+arc(132,-.72,-.9); line(wall,dk,10); line(wall,(196,188,170),6)
    for t in(-.5,-.3,-.1,.1,.3,.5): line([(62+r*math.cos(t),10+r*math.sin(t)) for r in(98,122)],dk,15); line([(62+r*math.cos(t),10+r*math.sin(t)) for r in(98,121.6)],(140,104,72),11)
    for t in(-.76,.76): dot(62+131*math.cos(t),10+131*math.sin(t),6,(178,170,156),dk,3)
    poly([(119,118),(129,110),(135,118),(126,126)],(34,40,40),(196,188,170),4)
    line(sm([(130,119),(146,126),(166,128),(188,136)]),(112,110,70,110),22)
    # currents: strands of light
    for p,n,col in((FAST,9,(214,244,246)),(SLOW,6,(226,246,236)),(SUCK,11,(250,232,180))):
        s=sm(p,40)
        for j in range(n):
            o=(j-(n-1)/2)*2.3; z=[(x-math.sin(a)*o,y+math.cos(a)*o) for (x,y),a in((s[i],math.atan2(s[min(i+1,len(s)-1)][1]-s[max(i-1,0)][1],s[min(i+1,len(s)-1)][0]-s[max(i-1,0)][0])) for i in range(len(s)))]; i=g.randrange(14)
            while i<len(z)-8: k=g.randrange(14,34); line(z[i:i+k],col+(150,),2.4); i+=k+g.randrange(6,16)
        for f in(.3,.55,.8): i=int(f*len(s)); a=math.atan2(s[i+2][1]-s[i-2][1],s[i+2][0]-s[i-2][0]); poly(rot(*s[i],a,[(9,0),(-4,-7),(-1,0),(-4,7)]),col+(235,),dk,2)
    # the lit road of the water people
    s=sm(ROAD,60); line(s,(70,96,104),13); line(s,(168,178,160),9); run=0
    for (x,y),(u,v) in zip(s,s[1:]):
        run+=math.dist((x,y),(u,v))
        if run>11: run=0; a=math.atan2(v-y,u-x); [(dot(x-math.sin(a)*2.6*w,y+math.cos(a)*2.6*w,2.6,(120,255,226,60)),dot(x-math.sin(a)*2.6*w,y+math.cos(a)*2.6*w,.9,(206,255,240),dk,1)) for w in(-1,1)]
    # rocks, coral, weed
    bad=lambda x,y,r=6:min(math.dist((x,y),p) for p in s[::4])<r or not(X0<x<X1-4 and Y0<y<Y1-4) or solid[int((y-Y0)*K),int((x-X0)*K)]>.3 or abyss[int((y-Y0)*K),int((x-X0)*K)]>.2 or (CITY[0]-4<x<CITY[0]+276 and CITY[1]-4<y<CITY[1]+236)
    for _ in range(420):
        x,y=g.uniform(0,620),g.uniform(-16,436)
        if bad(x,y): continue
        r=g.choice((.7,.9,1.2,1.6,2.6)); p=ring(x,y,r,7,.2); shade(p,r*.8); poly(p,(92,98,102),dk,1); poly([(x+(u-x)*.66-r*.14,y+(v-y)*.66-r*.14) for u,v in p],(132,138,136),None)
    for _ in range(330):
        x,y=g.uniform(0,620),g.uniform(-16,436)
        if bad(x,y): continue
        if g.random()<.5: c=g.choice(((206,112,112),(214,160,96),(168,112,168),(226,190,130))); [dot(x+g.uniform(-1.4,1.4),y+g.uniform(-1.4,1.4),g.uniform(.5,1),c,dk,1) for _ in range(g.randrange(3,7))]
        else: [line(sm([(x+o*.6,y),(x+o*.7+.4,y-1.4),(x+o*.6-.2,y-3)],5),(74,128,96),3) for o in(-1.5,-.5,.5,1.5)]
    # drowned quarters that are farther out than the city's own map
    for _ in range(90):
        a=g.uniform(0,6.283); r=g.uniform(1.04,1.34); x,y=CITY[0]+125+math.cos(a)*118*r,CITY[1]+118+math.sin(a)*114*r
        if bad(x,y): continue
        t=g.choice((0,.1,-.1,.3)); w,h=g.uniform(4,6),g.uniform(3.4,5); p=rot(x,y,t,[(-w/2,-h/2),(w/2,-h/2),(w/2,h/2),(-w/2,h/2)]); shade(p,1.6); poly(p,g.choice(((92,112,122),(104,110,112),(84,104,120))),dk,2); g.random()<.6 and poly(rot(x,y,t,[(-w/4,-h/4),(w/4,-h/4),(w/4,h/4),(-w/4,h/4)]),(38,58,74),None); [dot(x+g.uniform(-w/2,w/2),y+g.uniform(-h/2,h/2),g.uniform(.5,1),g.choice(((170,100,120),(84,140,120),(190,150,110)))) for _ in range(4)]
    # the forest of weed: tall, leaning with the water, darker where it is thick
    lanes=[sm(q,30) for q in([(212,196),(190,222),(184,286),(200,330)],[(10,250),(90,244),(136,222),(186,232)],[(270,196),(262,240),(270,300),(300,330)],SUCK,SLOW)]; spots=((136,284,13),(252,250,10),(62,254,9),(306,326,10)); ks=[]
    for x,y,r in KELP: ks+=[(x+math.cos(a)*q,y+math.sin(a)*q*.86) for a,q in((g.uniform(0,6.283),r*math.sqrt(g.random())) for _ in range(int(r*r*.105)))]
    for x,y in sorted(ks,key=lambda p:p[1]):
        if bad(x,y,8) or any(min(math.dist((x,y),p) for p in l[::5])<6 for l in lanes[:3]) or any(min(math.dist((x,y),p) for p in l[::5])<10 for l in lanes[3:]) or any(math.dist((x,y),q[:2])<q[2] for q in spots): continue
        r=g.uniform(2.6,4.6); c=g.choice(((58,98,62),(70,110,64),(86,118,60),(50,90,70))); a0=g.uniform(0,6.28); shade(ring(x,y,r*.8),2.4); n=7
        for j in range(n): a=a0+j*6.283/n; e=(x+math.cos(a)*r+r*.35,y+math.sin(a)*r*.9); q=(x+math.cos(a+.5)*r*.55,y+math.sin(a+.5)*r*.55); l=sm([(x,y),q,e],6); line(l,mix(c,(10,26,30),.5),7); line(l,c,4.4)
        dot(x,y,.9,(168,172,92),dk,1)
    # a ship held up in the weed, and the herds' pen of the one who minds the lights
    def hull(x,y,t,L,B,c,open_=True):
        p=rot(x,y,t,[(-L,-B*.7),(-L*.5,-B),(L*.3,-B),(L*.8,-B*.5),(L,0),(L*.8,B*.5),(L*.3,B),(-L*.5,B),(-L,B*.7)]); shade(p,4); poly(p,c,dk,3); q=[(x+(u-x)*.8,y+(v-y)*.8) for u,v in p]; poly(q,mix(c,(20,30,34),.45) if open_ else mix(c,(230,200,150),.3),dk,2); [line(rot(x,y,t,[(f*L,-B*.8),(f*L,B*.8)]),mix(c,(230,200,150),.25),3) for f in(-.7,-.45,-.2,.05,.3,.52)]
    hull(136,284,.5,11,4,(112,84,62)); [line(sm([(136+a,284+b),(136+a*1.5+1,284+b*1.5),(136+a*1.9,284+b*2)],6),(78,116,62),6) for a,b in((-8,-5),(-3,-7),(6,-3),(9,4),(0,7),(-7,2))]
    poly(rot(262,206,.1,[(-4,-3),(4,-3),(4,3),(-4,3)]),(96,140,140)); poly(ring(252,250,8,14,.05),(0,0,0,0),(196,180,140),3); [poly(rot(250+a,250+b,t,[(-2,0),(-1,-1),(1,-1),(2,0),(1,1),(-1,1)]),(150,160,160),dk,1) for a,b,t in((-3,-2,.4),(2,1,2),(3,-4,1),(-2,4,3))]
    # what the capital lost: anchors, a cargo of statues, and what was thrown in by night
    for x,y,t in((236,18,.3),(250,30,1.1),(262,16,2),(246,6,.8),(274,34,2.6),(232,40,1.7)): line(rot(x,y,t,[(-5,0),(5,0)]),(70,74,80),6); line(rot(x,y,t,[(-5.4,-2),(-5.4,2)]),(70,74,80),4); line(sm(rot(x,y,t,[(3,-4),(5.4,-2),(6,0),(5.4,2),(3,4)]),6),(70,74,80),6); dot(*rot(x,y,t,[(-6.6,0)])[0],1.1,(0,0,0,0),(70,74,80),2); [dot(*rot(x,y,t,[(-8-j*1.5,math.sin(j)*1.2)])[0],.6,(0,0,0,0),(84,88,92),1) for j in range(8)]
    hull(318,92,-.5,14,5,(124,92,66)); [(shade(rot(x,y,t,[(-3,-1),(3,-1),(3,1),(-3,1)]),1.4),poly(rot(x,y,t,[(-3.4,-1.2),(1.6,-1.2),(1.6,1.2),(-3.4,1.2)]),(226,222,208)),dot(*rot(x,y,t,[(2.8,0)])[0],1.1,(226,222,208),dk,2)) for x,y,t in((302,110,.4),(312,114,1.8),(330,108,-.6),(296,98,2.6),(326,120,.1))]
    x,y=342,128; p=ring(x,y,4,10,.05); shade(p,3); poly(rot(x,y,.8,[(-9,-2.6),(5,-2.6),(5,2.6),(-9,2.6)]),(232,228,214),dk,3); dot(*rot(x,y,.8,[(8,0)])[0],2.8,(232,228,214),dk,3); [line(rot(x,y,.8,[(9.6,o),(12,o*1.3)]),(222,180,84),4) for o in(-2,-.7,.7,2)]
    for x,y in((240,76),(246,84),(236,88),(252,78),(250,92),(232,78)): dot(x,y,1.5,(150,128,96),dk,2); dot(x+1.2,y-.9,.5,(206,196,160)); dot(x+2.8,y+1.8,1,(112,112,112),dk,1); line([(x+.8,y+.8),(x+2.2,y+1.4)],(216,206,172),2)
    # three hulls going by overhead
    for x,y,t in((282,62,.6),(228,-4,1.3),(306,32,2.5)): ds.polygon(P(rot(x+9,y+12,t,[(-10,-3),(4,-3.4),(11,0),(4,3.4),(-10,3)])),fill=80); poly(rot(x,y,t,[(-10,-3),(4,-3.4),(11,0),(4,3.4),(-10,3)]),(150,112,78,120),(236,246,240,150),2); line(rot(x,y,t,[(-10,0),(10,0)]),(96,70,50,150),3)
    # the first bell, on its side with air in it; the mouths of the coast
    x,y=366,62; p=ring(x,y,6.4,18); shade(p,4); poly(p,(190,140,66),dk,3); poly(ring(x+1,y+1,4.6,16),(222,240,236),dk,2); line(sm([(x-6,y-3),(x-16,y-9),(x-26,y-6),(x-34,y-12)]),(96,84,66),5)
    for (x,y),t in(((126,354),.5),((400,428),0)): p=rot(x,y,t,[(-6,3),(-5,-3),(0,-5),(5,-3),(6,3)]); poly(p,(20,30,38),(160,150,130),4)
    for p in([(440,-22),(446,-2),(436,18),(444,36)],[(500,-22),(494,2),(506,24),(500,44)],[(548,-20),(556,6),(546,28)],[(470,-20),(472,0),(466,10)]): q=sm(p,10); [line(q[i:i+3],(70,52,40),16-i*.34) for i in range(len(q)-2)]; [line(q[i:i+3],(134,100,70),11-i*.26) for i in range(len(q)-2)]
    poly(ring(560,382,9,10,.18),(96,104,108),dk,3); poly(ring(560,382,4,10,.2),(16,26,40),None); [dot(560+g.uniform(-3,3),374-j*4,g.uniform(.6,1.5),(214,240,244,170),(240,250,250,190),1) for j in range(6)]
    im.paste((8,18,30),(0,0),S.filter(ImageFilter.GaussianBlur(3))); T=L.resize((W,H),Image.LANCZOS); im.paste(T,(0,0),T)
    c=Image.open(city).convert('RGB').resize((274*K,234*K),Image.LANCZOS); x=np.arange(c.width)/K; y=np.arange(c.height)/K; k=soft((x-4)/30)[None,:]*soft((y-1)/15)[:,None]*soft((233-y)/12)[:,None]; k=Image.fromarray((k*255).astype('uint8')); ca=np.asarray(c).astype('float32'); t=(1-soft((x-60)/120))[None,:,None]*.3; c=Image.fromarray((ca*(1-t)+(ca*V((.72,1.02,1.1)))*t).clip(0,255).astype('uint8')); im.paste(c,((CITY[0]-X0)*K,(CITY[1]-Y0)*K),k)
    d=ImageDraw.Draw(im)
    for p in(Z12,Z23,Z13):
        s=sm(p,40); run=0
        for a,b in zip(s,s[1:]):
            run+=math.dist(a,b)
            if run%9<5.4: d.line(P([a,b]),fill=(255,244,180),width=7)
    for x,y,t in((292,-4,'Lo que tira la capital'),(112,328,'El bosque de algas'),(500,64,'Los barrios de fuera')): d.text(P([(x,y)])[0],t,font=F(46),fill=(255,232,150),stroke_width=6,stroke_fill=(16,30,44),anchor='mm')
    for x,y,t in((62,10,'La capital'),(150,10,'El puerto'),(300,-25,'La costa del norte'),(510,-25,'Los elfos'),(36,394,'La orilla del golfo'),(440,444,'Los surcos del mar'),(30,164,'Tu pueblo de la luz'),(634,130,'El abismo')):
        x,y=P([(x,y)])[0]; x=min(x,W-90); b=d.textbbox((x,y),t,font=F(28),anchor='mm'); d.rectangle([b[0]-9,b[1]-6,b[2]+9,b[3]+7],fill=(252,246,226),outline=INK,width=2); d.text((x,y),t,font=F(28),fill=INK,anchor='mm')
    for x,y in((270,48),(298,136),(352,16),(40,214),(100,232),(190,300),(232,330),(300,290),(346,400),(440,360),(520,350),(580,330),(420,30),(540,16)): (x,y),=P([(x,y)]); d.ellipse([x-9,y-9,x+9,y+9],fill=(170,34,40),outline='white',width=3)
    O=Image.new('RGB',(W+1010,H+150),(252,244,228)); O.paste(im,(36,104)); e=ImageDraw.Draw(O); e.rectangle([36,104,36+W,104+H],outline=INK,width=6); e.text((36,16),'El fondo del golfo, con el mar quitado',font=F(60),fill=INK); y=110
    for i,(a,b,n,t) in enumerate(SITES):
        if i in HEAD: e.text((W+90,y),HEAD[i],font=F(40),fill=(150,40,40)); y+=62
        x0,y0=P([(a,b)])[0]
        for cx,cy in((x0+36,y0+104),(W+112,y+30)): e.ellipse([cx-25,cy-25,cx+25,cy+25],fill=(170,34,40),outline='white',width=4); e.text((cx,cy-2),str(i+1),font=F(29) if i>8 else F(33),fill='white',anchor='mm')
        e.text((W+156,y-4),n,font=F(36),fill=INK); e.text((W+156,y+38),t,font=F(28),fill=(96,80,66)); y+=90
    O.save(out,quality=88); print(O.size)
HEAD={0:'Lo que tira la capital',5:'El bosque de algas',12:'Los barrios de fuera'}
SITES=[(262,38,'El campo de anclas','Cortadas con prisa, o con la cadena rota'),(324,64,'Los barcos, por encima','Sus cascos te pasan sobre la cabeza'),(352,108,'El rey caído','Un barco de estatuas que no llegó'),(252,100,'Los sacos','Tirados de noche, con una piedra atada'),(146,140,'La boca de la cloaca','Lleva dentro de la capital'),
 (290,228,'El camino de las luces','De los muelles a la ciudad del agua'),(276,212,'La farolera','Las enciende todas las tardes'),(252,264,'El corral','Lo que crían los del agua'),(136,304,'El barco colgado','Las algas lo cogieron antes de tocar fondo'),(66,206,'La corriente mansa','Te lleva hacia dentro'),(244,304,'El tirón','Cuando la ciudad de acero bebe'),(146,366,'La cueva de la cala','Sale en La orilla del golfo'),
 (454,204,'La ciudad del agua','En su cúpula'),(376,82,'La primera campana','Volcada, con aire dentro. Se descansa'),(516,6,'Las raíces','Suben al puerto de los elfos'),(380,412,'La compuerta','El canal de Los surcos del mar'),(560,398,'La cueva con aire','Solo se entra por debajo'),(430,46,'La corriente fuerte','A favor, vuelas. En contra, no pasas'),(612,338,'El borde','Abajo se mueve algo')]
if __name__=='__main__': build(sys.argv[1],sys.argv[2])
