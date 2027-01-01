"""The glacier of the city of ice cut along its length, from its snow to the lake: python tools/planos/zonas/hielo_corte.py <out.jpg>"""
import sys,math,random
from PIL import Image,ImageDraw,ImageFilter,ImageChops,ImageFont
S=6.4; W,H=430,196; SS=(int(W*S),int(H*S)); g=random.Random(6)          # metres; the plan's squares are 1.5 m, and the cave is as long here as there
F=lambda s:ImageFont.truetype('C:/Windows/Fonts/seguisb.ttf',s) if s<46 else ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',s)
INK=(40,34,30); mix=lambda a,b,t:tuple(int(x+(y-x)*t) for x,y in zip(a,b)); T=lambda x,z:(x*S,(H-z)*S); P=lambda q:[T(*v) for v in q]
def sm(p,n=14):
    o=[]; q=[p[0]]+list(p)+[p[-1]]
    for a,b,c,d in zip(q,q[1:],q[2:],q[3:]):
        for k in range(n): t=k/n; o.append(tuple(.5*(2*b[i]+(c[i]-a[i])*t+(2*a[i]-5*b[i]+4*c[i]-d[i])*t*t+(3*b[i]-a[i]-3*c[i]+d[i])*t**3) for i in(0,1)))
    return o+[p[-1]]
def at(q,x): return next(a[1]+(b[1]-a[1])*(x-a[0])/(b[0]-a[0]) for a,b in zip(q,q[1:]) if a[0]<=x<=b[0])
TOP=sm([(-6,172),(30,164),(70,152),(120,143),(180,136),(240,128),(290,118),(318,112)]); BED=sm([(-6,92),(40,74),(90,58),(150,49),(210,45),(270,41),(330,38)])
FL=sm([(52,78),(90,64),(150,55),(210,50),(262,47),(318,45)]); CE=sm([(52,84),(80,95),(120,112),(170,119),(210,116),(262,107),(318,99)]); FRONT=[(318,112),(323,104),(317,96),(324,84),(318,72),(325,60),(319,50),(322,38)]
HX,FX=196,196; WL=47                                                       # where the sun comes in, the fire, and the water of the lake
def scene(sun=None,night=False):
    im=Image.new('RGB',SS); d=ImageDraw.Draw(im); a,b=((26,34,66),(70,90,130)) if night else ((120,172,206),(232,236,226))
    for y in range(SS[1]): d.line([0,y,SS[0],y],fill=mix(a,b,min(1,y/SS[1]/.62)))
    for base,c in((150,(176,202,222)),(128,(150,180,204))):
        k=random.Random(base); q=[(x,base+24*abs(math.sin(x*.021+base))+k.uniform(-4,4)) for x in range(-5,440,13)]; d.polygon(P([(-5,0)]+q+[(440,0)]),fill=mix(c,(40,52,88),.6) if night else c)
    d.polygon(P([(300,0),(300,110),(352,86),(392,98),(436,120),(436,0)]),fill=mix((132,160,186),(30,40,70),.5) if night else (132,160,186))
    # the rock it slides on, and the lake with the way out of it, and the valley far below
    q=[(-6,0)]+BED+[(338,26),(360,22),(376,28),(384,43),(394,45),(400,34),(408,18),(418,6),(436,0)]; d.polygon(P(q),fill=(96,92,98)); d.line(P(q[1:]),fill=(58,54,62),width=8)
    for _ in range(190):
        x=g.uniform(0,400); z=g.uniform(0,at(BED,min(x,329))-5 if x<329 else 16); w=g.uniform(4,13); d.polygon(P([(x-w,z),(x-w*.3,z+w*.3),(x+w,z+w*.12),(x+w*.4,z-w*.25)]),fill=mix((96,92,98),g.choice(((78,74,82),(116,110,114))),.6))
    d.polygon(P([(320,WL),(386,WL),(380,36),(372,26),(360,23),(338,27),(320,39)]),fill=(70,128,164)); d.polygon(P([(384,WL+.5),(395,WL),(403,35),(411,19),(420,7),(428,5),(428,2),(416,3),(406,17),(398,33),(391,43),(384,43)]),fill=(120,180,206)); d.line(P([(320,WL),(390,WL)]),fill=(206,232,240),width=6)
    # the glacier
    body=TOP+FRONT+BED[::-1]; bm=Image.new('L',SS); ImageDraw.Draw(bm).polygon(P(body),fill=255); ice=Image.new('RGB',SS,(176,212,232)); e=ImageDraw.Draw(ice)
    for j in range(30):
        t=j/29; e.line(P([(x,at(TOP,min(x,317))*(1-t)+at(BED,min(x,329))*t+.7*math.sin(x*.07+j)) for x in range(-4,330,6)]),fill=mix(mix((226,240,247),(104,160,200),t),(255,255,255),g.uniform(0,.25)),width=int(4.6*S),joint='curve')
    if night: ice=Image.blend(ice,Image.new('RGB',SS,(34,52,96)),.45)
    im.paste(ice,(0,0),bm); d=ImageDraw.Draw(im); d.line(P(TOP),fill=(250,253,254),width=14,joint='curve')
    for x,l in((24,20),(44,26),(66,18),(96,15),(118,11),(250,10),(268,9),(284,8),(298,7),(309,8)): z=at(TOP,x); d.polygon(P([(x-1.6,z+.4),(x+1.6,z),(x+.8+l*.06,z-l)]),fill=(44,92,138))
    # the cave
    cave=FL+[(319,50),(325,60),(318,72),(324,84),(317,96)]+CE[::-1]; d.polygon(P(cave),fill=(50,86,130) if not night else (30,48,86)); cm=Image.new('L',SS); ImageDraw.Draw(cm).polygon(P(cave),fill=255); k=random.Random(3)
    for _ in range(300): x=k.uniform(54,316); z=k.uniform(at(FL,x),at(CE,x)); w=k.uniform(3,9); d.polygon(P([(x-w,z),(x-w*.2,z+w*.3),(x+w,z+.1),(x,z-w*.3)]),fill=mix((50,86,130),k.choice(((70,112,156),(42,74,116))),.5)) if inside(x,z,cave) and not night else None
    im2=Image.new('RGB',SS); im2.paste(im); im=Image.composite(im,im2,cm); d=ImageDraw.Draw(im)
    # the hole the fire melts: open over it, and closing as the ice carries it on, until only a seam is left
    for i in range(23):
        x=HX+24+i*4.4; c=mix((150,200,226),(206,228,240),i/22) if not night else mix((44,64,108),(70,92,134),i/22)
        if x<316: z0,z1=at(TOP,x)-.8,at(CE,x); y0=at(TOP,x+4.4)-.8; y1=at(CE,min(x+4.4,317)); d.polygon(P([(x,z0-i/23*(z0-z1)*.55),(x+4.4,y0-(i+1)/23*(y0-y1)*.55),(x+4.4,y1),(x,z1)]),fill=c)
    hole=[(HX-9,at(TOP,HX-9)+.5),(HX+22,at(TOP,HX+22)+.5),(HX+27,at(CE,HX+27)-1),(HX-13,at(CE,HX-13)-1)]; d.polygon(P(hole),fill=(176,214,232) if not night else (40,58,100)); d.line(P([hole[0],hole[3]]),fill=(240,248,252),width=8); d.line(P([hole[1],hole[2]]),fill=(240,248,252),width=8)
    gl=Image.new('RGB',SS); gd=ImageDraw.Draw(gl); glow=lambda x,z,r,c: gd.ellipse([*T(x-r,z+r),*T(x+r,z-r)],fill=c)
    # the houses on the far wall, as tall as giants need, older and older toward the lake
    for row in range(3):
        x=66+row*26
        while x<314-row*16:
            z=at(FL,x)+1+row*14; age=(x-60)/255; lit=(row,round(x)) in LITS
            if z+13<at(CE,x):
                d.polygon(P([(x-4.9,z-1),(x+4.9,z-1),(x+4.2,z-2.6),(x-4.2,z-2.6)]),fill=(190,220,236) if not night else (84,112,156))
                if age<.14: d.arc([*T(x-2.5,z+8.6),*T(x+2.5,z+3.6)],180,360,fill=(196,222,238),width=4); d.line(P([(x-2.5,z),(x-2.5,z+6)]),fill=(196,222,238),width=4); d.line(P([(x+2.5,z),(x+2.5,z+6)]),fill=(196,222,238),width=4)
                else:
                    fr=(212,232,242) if not night else (96,124,166); dk=(255,214,128) if lit else (22,40,72); d.pieslice([*T(x-3.3,z+9.4),*T(x+3.3,z+2.8)],180,360,fill=fr); d.rectangle([*T(x-3.3,z+6.2),*T(x+3.3,z)],fill=fr); d.pieslice([*T(x-2.3,z+8.3),*T(x+2.3,z+3.7)],180,360,fill=dk); d.rectangle([*T(x-2.3,z+6.1),*T(x+2.3,z)],fill=dk)
                    if lit: glow(x,z+4,8,(104,70,22)); d.rectangle([*T(x-1.3,z+5.4),*T(x-.3,z)],fill=(150,90,50))
                    if age>.72: [d.line(P([(x+g.uniform(-4,4),z+10-j*3.4+g.uniform(-1,1)) for j in range(5)]),fill=(20,46,88),width=int(3+age*3),joint='curve') for _ in range(int((age-.68)*11))]
            x+=10.4
    d.polygon(P([(FX+10,at(FL,FX+10)+2)]+[(x,at(FL,x)+1.3) for x in range(FX+18,FX+84,6)]+[(FX+88,at(FL,FX+88)-.5),(FX+10,at(FL,FX+10)-2)]),fill=(96,92,98),outline=(52,48,56))
    for x in(FX+22,FX+38,FX+54,FX+70): d.polygon(P([(x-.8,at(FL,x)+1.7),(x+.8,at(FL,x)+1.7),(x+.8,at(FL,x)-.6),(x-.8,at(FL,x)-.6)]),fill=(224,80,58))
    fz=at(FL,FX); d.polygon(P([(FX-15,fz-7),(FX-10,fz+2.5),(FX-4,fz+5),(FX+5,fz+4.6),(FX+11,fz+2),(FX+16,fz-7)]),fill=(96,92,98),outline=(52,48,56)); d.polygon(P([(FX-15,fz-6),(FX-20,at(BED,FX-20)-2),(FX+22,at(BED,FX+22)-2),(FX+16,fz-6)]),fill=(96,92,98))
    for w,h,c in((4.6,13,(206,74,36)),(3.3,10,(246,142,48)),(1.9,6,(255,224,124))): d.polygon(P([(FX-w,fz+4.6),(FX-w*.9,fz+4.6+h*.4),(FX-w*.3,fz+4.6+h*.66),(FX,fz+4.6+h),(FX+w*.45,fz+4.6+h*.6),(FX+w*.95,fz+4.6+h*.35),(FX+w,fz+4.6)]),fill=c)
    glow(FX,fz+10,34,(70,34,10)); glow(FX,fz+9,17,(120,62,18))
    def man(x,z,h,c,w=.3,stick=True): d.polygon(P([(x-h*w,z),(x+h*w,z),(x+h*.17,z+h*.76),(x-h*.17,z+h*.76)]),fill=c,outline=(34,30,36)); d.ellipse([*T(x-h*.13,z+h),*T(x+h*.13,z+h*.74)],fill=(176,190,202),outline=(34,30,36)); stick and d.line(P([(x+h*.36,z),(x+h*.36,z+h*.9)]),fill=(84,58,42),width=5)
    for x,c in((FX-24,(112,92,78)),(FX-31,(92,78,98)),(FX+24,(84,98,112)),(FX+76,(104,86,72))): man(x,at(FL,x),4.4,c)
    x=FX+32; z=at(FL,x); d.polygon(P([(x-.9,z),(x+.9,z),(x+.3,z+2.2),(x-.3,z+2.2)]),fill=(168,46,58)); d.polygon(P([(x-1.1,z+2.5),(x+1.1,z+2.5),(x,z+4)]),fill=(110,34,48))
    x=78; z=at(FL,x); d.line(P([(x-3,z+.5),(x+1.5,z+6)]),fill=(120,84,54),width=9); d.line(P([(x-1.4,z+7),(x+3.8,z+4.4)]),fill=(66,70,84),width=11)
    # the front breaking, and what floats
    d.line(P(FRONT[:5]),fill=(240,249,252),width=10)
    for x,z,r,t in((340,WL+1,7,.2),(356,WL,5,-.3),(372,WL,4,.5),(332,57,3.4,.6)):
        R=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),z+u*math.sin(t)+v*math.cos(t)); d.polygon(P([R(-r,-r*.5),R(-r*.8,r*.7),R(r*.1,r),R(r*.9,r*.5),R(r,-r*.6)]),fill=(224,240,247),outline=(110,158,192)); r>4.5 and (d.polygon(P([R(-r*.36,-r*.2),R(-r*.36,r*.35),R(0,r*.62),R(r*.36,r*.35),R(r*.36,-r*.2)]),fill=(22,40,72),outline=(150,190,214)))
    d.line(P([(322,WL),(388,WL)]),fill=(206,232,240),width=5)
    for x in(383,386,389,392): d.polygon(P([(x-1.6,WL-.8),(x-.6,WL+1.8),(x+1.3,WL+1.2),(x+1.7,WL-1)]),fill=(232,244,249),outline=(120,164,194))
    man(397.5,45,4.4,(112,92,78),stick=False); d.line(P([(395.4,49.5),(390.4,46.8)]),fill=(84,58,42),width=6)
    if sun is not None:                                                    # the sun's way in, at its hour
        ray=Image.new('L',SS); rd=ImageDraw.Draw(ray); x0,x1=HX-9,HX+9; far=sun; zf=at(FL,far)+(24 if abs(far-HX)>40 else 0); rd.polygon(P([(x0,at(TOP,HX)),(x1,at(TOP,HX)),(far+17,zf+(9 if far>HX else -3)),(far-17,zf-(3 if far>HX else -9))]),fill=108); rd.ellipse([*T(far-20,zf+13),*T(far+20,zf-9)],fill=150)
        c=Image.new('L',SS); ImageDraw.Draw(c).polygon(P(cave),fill=255); ImageDraw.Draw(c).polygon(P([(HX-9,138),(HX+22,138),(HX+27,108),(HX-13,112)]),fill=255); im.paste((255,242,190),(0,0),ImageChops.multiply(ray.filter(ImageFilter.GaussianBlur(14)),c))
    if night: glow(FX,fz+18,60,(40,20,8))
    return ImageChops.screen(im,gl.filter(ImageFilter.GaussianBlur(26)))
def inside(x,y,q):
    c=False
    for (a,b),(e,f) in zip(q,q[1:]+q[:1]):
        if (b>y)!=(f>y) and x<(e-a)*(y-b)/(f-b)+a: c=not c
    return c
xs=[[66+r*26+10.4*i for i in range(30)] for r in range(3)]; near=lambda r,x:(r,round(min(xs[r],key=lambda v:abs(v-x)))); LITS={near(0,164),near(0,175),near(1,150),near(1,222),near(0,232),near(2,232)}
raw=scene(142); X0,Y0=44,104; B=92; w=(SS[0]-60)//3; x0,x1=92,312; lo=int(w*((134-32)/(x1-x0))); sh=Image.new('RGB',(X0*2+SS[0],Y0+SS[1]+30+B+lo+36),(252,246,228)); sh.paste(raw,(X0,Y0)); d=ImageDraw.Draw(sh); d.rectangle([X0,Y0,X0+SS[0],Y0+SS[1]],outline=(66,48,38),width=6); d.text((X0,18),'El glaciar, cortado a lo largo',font=F(58),fill=INK); Q=lambda x,z:(X0+x*S,Y0+(H-z)*S)
def tag(x,z,u,v,t,a='lm'):
    p,q=Q(x,z),Q(u,v); b=d.textbbox(q,t,font=F(34),anchor=a); d.line([p,(min(max(p[0],b[0]),b[2]),q[1])],fill=(252,240,200),width=6); d.ellipse([p[0]-9,p[1]-9,p[0]+9,p[1]+9],fill=(252,240,200),outline=INK,width=3); d.rectangle([b[0]-12,b[1]-9,b[2]+12,b[3]+11],fill=(252,246,228),outline=(92,70,48),width=3); d.text(q,t,font=F(34),fill=INK,anchor=a)
tag(78,at(FL,78)+4,16,40,'1. Aquí se tallaban las casas nuevas'); tag(FX,at(FL,FX)-3,150,20,'2. El fuego no se mueve'); tag(300,70,300,142,'3. Aquí se rompen las más viejas'); tag(HX+6,at(TOP,HX+6)-3,120,168,'El agujero lo derrite el fuego'); tag(HX+66,at(CE,HX+66)+5,270,160,'El hielo se lo lleva y lo va cerrando'); tag(FX+54,at(FL,FX+54),FX+66,22,'Dónde estaba la puerta de una familia'); tag(395,49,330,72,'Rompen el hielo cada día'); tag(418,9,300,10,'Aguaescarcha, muy abajo'); tag(FX+32,at(FL,FX+32)+2,FX+30,36,'Tú','rm')
def arrow(x,z,l): a,b=Q(x,z),Q(x+l,at(TOP,x+l)-(at(TOP,x)-z)); d.line([a,b],fill=(28,70,120),width=18); t=math.atan2(b[1]-a[1],b[0]-a[0]); d.polygon([(b[0]+36*math.cos(t),b[1]+36*math.sin(t)),(b[0]-22*math.sin(t),b[1]+22*math.cos(t)),(b[0]+22*math.sin(t),b[1]-22*math.cos(t))],fill=(28,70,120))
arrow(20,126,24); arrow(86,128,24); arrow(150,125,24); b=Q(22,140); d.text(b,'El hielo baja',font=F(34),fill=(20,50,96))
for i,(a,b,q) in enumerate((('Por la mañana','El sol da en la parte alta',scene(128)),('A mediodía','Cae justo sobre el fuego',scene(HX)),('Por la noche','Quedan seis ventanas',scene(None,True)))):
    X=X0+i*(w+30); Y=Y0+SS[1]+30; c=q.crop((int(x0*S),int((H-134)*S),int(x1*S),int((H-32)*S))).resize((w,lo),Image.LANCZOS); sh.paste(c,(X,Y+B)); d.rectangle([X,Y+B,X+w,Y+B+lo],outline=(66,48,38),width=5); d.text((X,Y),a,font=F(38),fill=INK); d.text((X,Y+48),b,font=F(30),fill=(96,80,66))
sh.save(sys.argv[1],quality=90); print(sh.size)
