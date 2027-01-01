"""The city of wind, from above: python tools/planos/zonas/viento.py <out.jpg>   (CLEAN=1: no numbers, labels or frame)
Islands that fly like a flock, the great one ahead (to the right) and the rest behind, each at its own height. Made by people who fly: there are no streets. One square is 1.5 m."""
import sys,os,math,random
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
MW,MH,S=274,216,9; SZ=(MW*S,MH*S); CLEAN=os.environ.get('CLEAN')
F=lambda s:ImageFont.truetype('C:/Windows/Fonts/seguisb.ttf',s) if s<40 else ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',s)
INK=(40,34,30); mix=lambda a,b,t:tuple(int(x+(y-x)*t) for x,y in zip(a,b)); P=lambda q:[(x*S,y*S) for x,y in q]
def sm(p,n=14):
    o=[]; q=[p[0]]+list(p)+[p[-1]]
    for a,b,c,d in zip(q,q[1:],q[2:],q[3:]):
        for k in range(n): t=k/n; o.append(tuple(.5*(2*b[i]+(c[i]-a[i])*t+(2*a[i]-5*b[i]+4*c[i]-d[i])*t*t+(3*b[i]-a[i]-3*c[i]+d[i])*t**3) for i in(0,1)))
    return o+[p[-1]]
def inside(x,y,q):
    c=False
    for (a,b),(e,f) in zip(q,q[1:]+q[:1]):
        if (b>y)!=(f>y) and x<(e-a)*(y-b)/(f-b)+a: c=not c
    return c
def rim(cx,cy,a,b,seed,beak=0,n=30):                                       # an island's edge; the beak points the way it flies
    g=random.Random(seed); k=[g.uniform(.9,1.1) for _ in range(n)]
    return [(cx+a*math.cos(t)*k[i]*(1+beak*max(0,math.cos(t))**6),cy+b*math.sin(t)*k[i]*(1-.3*beak*max(0,math.cos(t)))) for i in range(n) for t in(i*2*math.pi/n,)]
BIG=(174,106); HOLE=(168,106); IS=dict(big=(rim(*BIG,60,45,4,.28),9,0),farm=(rim(84,44,32,20,7,.15),6,18),young=(rim(88,168,33,22,12,.15),6,-12),guest=(rim(30,22,20,13,9,.1),5,30),
    a=(rim(132,24,8,6,2),3,8),b=(rim(140,188,8,6,3),3,-6),c=(rim(52,106,7,6,5),3,4),d=(rim(38,192,11,8,6),4,-20),e=(rim(12,205,7,5,8),3,-26))    # edge, how thick it looks, how much higher than the great one
ROOF=((88,132,186),(120,160,204),(140,118,180),(92,160,172)); PATH=sm([(145,121),(139,125),(133,120),(127,123),(122,121)])
JUMP,HATCH,RULE,NETS=(119,121),(146,120),(226,104),(82,172)
def near(a,b): return min(((math.dist(p,q),p,q) for p in a for q in b))[1:]
def towers():
    g=random.Random(9); o=[]
    for nm,n,lo,hi in(('big',46,2.5,4.8),('young',9,2.2,3.6),('farm',5,2.2,3.2),('guest',2,2,2.6)):
        q=IS[nm][0]; xs=[p[0] for p in q]; ys=[p[1] for p in q]; k=t=0
        while k<n and t<9000:
            t+=1; x,y,r=g.uniform(min(xs),max(xs)),g.uniform(min(ys),max(ys)),g.uniform(lo,hi)
            if not all(inside(x+(r+2)*math.cos(a),y+(r+2)*math.sin(a),q) for a in(0,1,2,3,4,5,6)) or any(math.hypot(x-a,y-b)<r+c+2.2 for a,b,c,_ in o) or math.hypot(x-HOLE[0],y-HOLE[1])<26 or math.hypot(x-RULE[0],y-RULE[1])<16+r or min(math.hypot(x-a,y-b) for a,b in PATH)<r+3.4 or nm=='young' and math.hypot(x-NETS[0],y-NETS[1])<13+r or nm=='farm' and abs(y-44)<12+r and x<111 or nm=='guest' and x<36: continue
            o.append((x,y,r,g.randrange(4))); k+=1
    return o
TW=towers()
def draw(ground=True):
    g=random.Random(3); m=Image.new('RGB',SZ,(150,178,128)); d=ImageDraw.Draw(m)
    # the country far below, small and hazy
    for _ in range(330): x,y,w=g.uniform(-5,MW),g.uniform(-5,MH),g.uniform(3,10); t=g.uniform(-.3,.3); r=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t)); d.polygon(P([r(0,0),r(w,0),r(w,w*.7),r(0,w*.7)]),fill=g.choice(((166,188,126),(190,188,122),(130,164,112),(150,176,120),(178,170,118))))
    d.line(P(sm([(-4,150),(40,136),(90,150),(150,140),(200,160),(278,146)])),fill=(112,160,186),width=34); d.line(P(sm([(150,-4),(156,50),(140,110),(160,150),(150,220)])),fill=(206,190,150),width=12); d.line(P(sm([(-4,60),(70,70),(156,50),(278,70)])),fill=(206,190,150),width=9)
    for _ in range(420): x,y=g.choice(((40,90),(200,40),(70,190),(240,180),(120,80)));  x+=g.gauss(0,13); y+=g.gauss(0,9); d.ellipse(P([(x-.8,y-.8),(x+.8,y+.8)]),fill=(96,136,92))
    m=m.filter(ImageFilter.GaussianBlur(3)); m=Image.blend(m,Image.new('RGB',SZ,(176,206,222)),.34); sh=Image.new('L',SZ); sd=ImageDraw.Draw(sh)
    for q,_,h in IS.values(): o=20+h*.22; sd.polygon(P([(x+o,y+o*.9) for x,y in q]),fill=120)
    m.paste((52,76,84),(0,0),sh.filter(ImageFilter.GaussianBlur(14)))
    def clouds(seed,n,al,sc=1):
        nonlocal m
        g2=random.Random(seed); c=Image.new('L',SZ); cd=ImageDraw.Draw(c)
        for _ in range(n):
            x,y=g2.uniform(0,MW),g2.uniform(0,MH)
            for _ in range(8): u,v,r=x+g2.gauss(0,10*sc),y+g2.gauss(0,3*sc),g2.uniform(3,7)*sc; cd.ellipse(P([(u-r,v-r*.7),(u+r,v+r*.7)]),fill=al)
        m.paste((250,252,253),(0,0),c.filter(ImageFilter.GaussianBlur(20)))
    clouds(5,13,150)
    gl=Image.new('RGB',SZ); gd=ImageDraw.Draw(gl); d=ImageDraw.Draw(m)
    # the ropes that once tied more islands to the tail
    tail=IS['e'][0]
    for (x,y),(u,v) in(((7,207),(2,214)),((14,209),(18,216)),((20,24),(6,34)),((16,28),(8,42))): d.line(P(sm([(x,y),((x+u)/2+1.5,(y+v)/2),(u,v)])),fill=(96,70,50),width=9); d.line(P([(u,v),(u-1,v+1.2)]),fill=(96,70,50),width=4); d.line(P([(u,v),(u+1,v+1.3)]),fill=(96,70,50),width=4)
    for (p,q) in((IS['d'][0],IS['e'][0]),): a,b=near(p,q); d.line(P(sm([a,((a[0]+b[0])/2,(a[1]+b[1])/2+3),b])),fill=(96,70,50),width=10)
    # streams of wind, from one to the next
    for a,b,k in(((47,29),(58,38),-3),((114,38),(126,26),-4),((139,26),(160,58),8),((58,46),(50,100),-9),((58,110),(64,158),-7),((120,172),(134,186),4),((147,184),(168,154),8),((56,178),(48,188),-3)):
        nx,ny=(b[1]-a[1]),-(b[0]-a[0]); l=math.hypot(nx,ny)
        for o in(-1.6,0,1.6): q=sm([(a[0]+nx/l*o,a[1]+ny/l*o),((a[0]+b[0])/2+nx/l*(k+o),(a[1]+b[1])/2+ny/l*(k+o)),(b[0]+nx/l*o,b[1]+ny/l*o)],20); d.line(P(q[3 if o else 0:-3 if o else None]),fill=(240,250,253),width=6)
    def land(nm):
        q,h,_=IS[nm]
        for i in range(h*3,-1,-1): t=i/(h*3); k=1-.10*t; cx=sum(p[0] for p in q)/len(q); cy=sum(p[1] for p in q)/len(q); d.polygon(P([(cx+(x-cx)*k,cy+(y-cy)*k+i/3+.6) for x,y in q]),fill=mix((132,112,98),(74,62,62),t) if i%4 else (92,78,74))
        d.polygon(P(q),fill=(150,186,112),outline=(232,240,214),width=6); cx=sum(p[0] for p in q)/len(q); cy=sum(p[1] for p in q)/len(q); d.polygon(P([(cx+(x-cx)*.88,cy+(y-cy)*.88) for x,y in q]),fill=(170,200,126))
        gg=random.Random(nm); 
        for _ in range(int(h*h*3)): x,y=gg.uniform(min(p[0] for p in q),max(p[0] for p in q)),gg.uniform(min(p[1] for p in q),max(p[1] for p in q)); inside(x,y,q) and d.line(P([(x,y),(x+gg.uniform(-.5,.9),y-.9)]),fill=(128,168,96),width=3)
    for nm in('e','d','c','guest','a','b'): land(nm)
    for nm in('farm','young','big'): land(nm)
    # the bridges nobody explains, under feast-day cloth
    for o in('farm','young'):
        a,b=near(IS['big'][0],IS[o][0]); u=((b[0]-a[0]),(b[1]-a[1])); l=math.hypot(*u); u=(u[0]/l,u[1]/l); a=(a[0]-u[0]*2.4,a[1]-u[1]*2.4); l+=4.8; n=(-u[1]*2,u[0]*2); N=int(l/1.7)
        for i in range(N): s,e=l*i/N,l*(i+1)/N; d.polygon(P([(a[0]+u[0]*s+n[0],a[1]+u[1]*s+n[1]),(a[0]+u[0]*e+n[0],a[1]+u[1]*e+n[1]),(a[0]+u[0]*e-n[0],a[1]+u[1]*e-n[1]),(a[0]+u[0]*s-n[0],a[1]+u[1]*s-n[1])]),fill=((204,84,70),(244,226,180),(86,140,166),(236,182,86))[i%4],outline=(92,60,50),width=2)
    # a path worn in the grass, where nobody walks; its hatch, and the place they were thrown from
    d.line(P(PATH),fill=(190,176,124),width=15,joint='curve'); d.line(P(PATH),fill=(206,192,142),width=7,joint='curve'); x,y=HATCH; d.rectangle(P([(x-1.9,y-1.5),(x+1.9,y+1.5)]),fill=(112,80,58),outline=(54,40,34),width=5); d.line(P([(x,y-1.5),(x,y+1.5)]),fill=(54,40,34),width=3)
    x,y=JUMP; d.polygon(P([(x+6,y-2.6),(x-6,y-2),(x-6,y+2),(x+6,y+2.6)]),fill=(178,172,160),outline=(78,70,68),width=5); [d.ellipse(P([(x-3+i*1.7-.6,y-.6+(i%2)),(x-3+i*1.7+.6,y+.6+(i%2))]),fill=((226,96,112),(246,214,110),(240,240,244))[i%3]) for i in range(4)]
    # orchards, and the nets that drink from the clouds
    for i in range(5):
        for j in range(4):
            x,y=62+i*6.6,37+j*4.8
            if inside(x,y,IS['farm'][0]): d.ellipse(P([(x-1.7,y-1),(x+2.3,y+2.4)]),fill=(108,146,84)); d.ellipse(P([(x-1.9,y-1.9),(x+1.9,y+1.9)]),fill=(92,150,86),outline=(52,92,58),width=3); d.ellipse(P([(x+.2,y-.9),(x+1.1,y)]),fill=(232,120,84))
    for a,b in(((98,31),(108,36)),((100,55),(110,50)),((196,69),(206,75)),((196,140),(207,135))):
        d.line(P([(a[0]+1.5,a[1]+2),(b[0]+1.5,b[1]+2)]),fill=(116,150,92),width=14); d.line(P([a,b]),fill=(236,246,250),width=14); d.line(P([a,b]),fill=(150,190,206),width=3); [d.ellipse(P([(x-.9,y-.9),(x+.9,y+.9)]),fill=(110,80,58)) for x,y in(a,b)]
    d.ellipse(P([(102.5,39),(108.5,44)]),fill=(96,168,200),outline=(228,224,210),width=6)
    # where the young learn: a net over nothing
    x,y=NETS; d.ellipse(P([(x-11,y-8),(x+11,y+8)]),fill=(126,158,152),outline=(110,80,58),width=9)
    for i in range(-10,11,3): h=7.6*math.sqrt(max(0,1-(i/11)**2)); d.line(P([(x+i,y-h),(x+i,y+h)]),fill=(238,230,206),width=3)
    for i in range(-6,7,3): h=10.6*math.sqrt(max(0,1-(i/8)**2)); d.line(P([(x-h,y+i),(x+h,y+i)]),fill=(238,230,206),width=3)
    # the only house with a door on the ground
    x,y=24,22; d.polygon(P([(x-5,y-3.4),(x+6.6,y-2),(x+6.6,y+5.4),(x-3.4,y+5.4)]),fill=(124,156,94)); d.rectangle(P([(x-5,y-4),(x+5,y)]),fill=(196,110,82),outline=(70,50,44),width=4); d.rectangle(P([(x-5,y),(x+5,y+4)]),fill=(164,86,66),outline=(70,50,44),width=4); d.rectangle(P([(x-1,y+3.4),(x+1,y+5.2)]),fill=(240,214,140),outline=(70,50,44),width=3)
    shade=Image.new('L',SZ); e=ImageDraw.Draw(shade); ground_=Image.new('L',SZ); gr=ImageDraw.Draw(ground_); [gr.polygon(P(q),fill=255) for q,_,_ in IS.values()]
    AIDES=[(RULE[0]+12*math.cos(a),RULE[1]+11*math.sin(a),2.4) for a in(1.2,-1.2,3.9,2.4)]
    for x,y,r in [t[:3] for t in TW]+[(*RULE,9.5)]+AIDES: h=r*2.1; u=(.62,.5); w=r*.96; n=(-u[1]*w*1.25,u[0]*w*1.25); e.polygon(P([(x+n[0],y+n[1]),(x+n[0]+u[0]*h,y+n[1]+u[1]*h),(x-n[0]+u[0]*h,y-n[1]+u[1]*h),(x-n[0],y-n[1])]),fill=90); e.ellipse(P([(x+u[0]*h-w,y+u[1]*h-w),(x+u[0]*h+w,y+u[1]*h+w)]),fill=90)
    m.paste((58,92,62),(0,0),ImageChops.multiply(shade,ground_)); d=ImageDraw.Draw(m)
    def tower(x,y,r,c):
        
        o=lambda k,a0=22.5:[(x+r*k*math.cos(math.radians(a0+45*i)),y+r*k*math.sin(math.radians(a0+45*i))) for i in range(8)]; d.polygon(P(o(1)),fill=(246,242,232),outline=(84,78,84),width=4); q=o(.74)
        for i in range(8): d.polygon(P([(x,y),q[i],q[(i+1)%8]]),fill=mix(ROOF[c],(30,34,60) if i<4 else (255,255,255),.2 if i<4 else .12))
        d.polygon(P(q),outline=(62,66,92),width=3); d.ellipse(P([(x-.5,y-.5),(x+.5,y+.5)]),fill=(244,208,110))
    for t in sorted(TW,key=lambda t:t[1]): tower(*t)
    tower(*RULE,9.5,2); [tower(RULE[0]+12*math.cos(a),RULE[1]+11*math.sin(a),2.4,0) for a in(1.2,-1.2,3.9,2.4)]
    # the shaft through the rock, the heart in it and the baskets
    x,y=HOLE; w=lambda r,c,o=None,k=6: d.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=c,outline=o,width=k); w(18,(214,208,192),(110,98,92)); w(14.6,(92,78,74),(60,50,52)); w(12.6,(66,56,62)); w(11,(156,184,150)); d.chord(P([(x-11,y-11),(x+11,y+11)]),200,330,fill=(120,152,146))
    for a in range(0,360,30): u=(x+13.6*math.cos(math.radians(a)),y+13.6*math.sin(math.radians(a))); d.ellipse(P([(u[0]-.8,u[1]-.8),(u[0]+.8,u[1]+.8)]),fill=(250,206,120) if a%90 else (198,86,72))
    d.polygon(P([(x,y-5.4),(x+3.4,y-1.4),(x+2.2,y+4.6),(x-2.4,y+4.4),(x-3.4,y-1)]),fill=(160,246,240),outline=(40,112,124),width=5); d.polygon(P([(x,y-5.4),(x+3.4,y-1.4),(x+.2,y+.2)]),fill=(228,255,252)); d.polygon(P([(x+.2,y+.2),(x+2.2,y+4.6),(x-2.4,y+4.4)]),fill=(96,206,212)); gd.ellipse(P([(x-10,y-10),(x+10,y+10)]),fill=(46,110,116))
    for a in(150,30): u=(x+9*math.cos(math.radians(a)),y+9*math.sin(math.radians(a))); v=(x+17*math.cos(math.radians(a)),y+17*math.sin(math.radians(a))); d.line(P([v,u]),fill=(96,66,46),width=13); d.rectangle(P([(u[0]-1.7,u[1]-1.5),(u[0]+1.7,u[1]+1.5)]),fill=(198,146,84),outline=(84,56,36),width=4)
    for x,y,t,s in((122,70,-.5,1),(206,38,.3,1),(238,150,-2.7,1),(66,82,1,1),(118,146,2.4,.9),(150,34,.1,.8),(252,66,-.9,1),(190,172,-2.2,.9),(46,60,.4,.8),(92,196,-.2,.8),(188,92,.6,.8)):
        r=lambda u,v:(x+s*(u*math.cos(t)-v*math.sin(t)),y+s*(u*math.sin(t)+v*math.cos(t)))
        for k in(-1,1): d.polygon(P([r(1,.3*k),r(.2,3.2*k),r(-1.4,5.4*k),r(-1.2,2.6*k),r(-1,.3*k)]),fill=(250,250,246),outline=(96,104,126),width=3)
        d.ellipse(P([r(.1,0) and (r(.1,0)[0]-.9*s,r(.1,0)[1]-.9*s),(r(.1,0)[0]+.9*s,r(.1,0)[1]+.9*s)]),fill=(150,92,72),outline=(60,44,44),width=2)
    clouds(21,5,105,.8); return ImageChops.screen(m,gl.filter(ImageFilter.GaussianBlur(22)))
if __name__=='__main__':
    if CLEAN: draw().save(sys.argv[1]); sys.exit()
    LIST=(('El hueco','Atraviesa la isla. Debajo se ve pasar el suelo'),('Lo que las hace volar','A todas, no solo a esta. Sin nombre todavía'),('Las cestas','Por aquí bajan a comerciar, y por aquí subes tú'),('Las torres','Sin puerta abajo: se entra volando'),('La torre de los que mandan','La más alta, delante del todo'),('Los puentes tapados','«Son adornos». ¿Y por qué tienen peldaños?'),('Las corrientes','Te llevan de una isla a otra'),('La senda en la hierba','Si todos vuelan, ¿quién la ha hecho?'),('La trampilla','Baja a las casas de los escondidos'),('El salto','Por aquí los echan todavía. Alguien deja flores'),('La isla de los huertos','Con redes que beben de las nubes'),('La isla de los pequeños','Una red sobre el vacío, para aprender a volar'),('La casa de los de fuera','La única con puerta en el suelo, y la más lejana'),('La cola','Islotes salvajes'),('Las amarras rotas','Aquí había más islas'))
    m=draw(); X0,Y0=44,96; im=Image.new('RGB',(X0+SZ[0]+850,Y0+SZ[1]+40),(252,246,228)); im.paste(m,(X0,Y0)); d=ImageDraw.Draw(im); d.rectangle([X0,Y0,X0+SZ[0],Y0+SZ[1]],outline=(66,48,38),width=6); d.text((X0,16),'La ciudad de Viento, desde arriba',font=F(54),fill=INK); q=near(IS['big'][0],IS['farm'][0]); z=near(IS['big'][0],IS['young'][0])
    AT=((168,87),(168,114),(181,117),(160.5,62),(226,90),((q[0][0]+q[1][0])/2+5,(q[0][1]+q[1][1])/2-3),(47,73),(126,128.5),(147.5,113.5),(113,127),(72,28),(82,186),(24,33),(38,181),(21,210))
    def Nn(x,y,t): X,Y=X0+x*S,Y0+y*S; d.ellipse([X-27,Y-27,X+27,Y+27],fill=(166,28,34),outline='white',width=4); d.text((X,Y-2),t,font=F(31),fill='white',anchor='mm')
    for x,y in((40,196),(33,189),(12,203),(50,105),(56,109),(132,22),(140,190)): X,Y=X0+x*S,Y0+y*S; d.ellipse([X-13,Y-13,X+13,Y+13],fill=(170,40,40),outline='white',width=4)
    for i,(x,y) in enumerate(AT): Nn(x,y,str(i+1))
    def B(x,y,t,a='mm'): X,Y=X0+x*S,Y0+y*S; b=d.textbbox((X,Y),t,font=F(32),anchor=a); d.rectangle([b[0]-10,b[1]-8,b[2]+10,b[3]+10],fill=(252,246,228),outline=(92,70,48),width=2); d.text((X,Y),t,font=F(32),fill=INK,anchor=a)
    x,y=X0+246*S,Y0+104*S; d.line([x+20,y,x+150,y],fill=(28,70,120),width=18); d.polygon([(x+200,y),(x+150,y-32),(x+150,y+32)],fill=(28,70,120)); B(271,95,'Hacia allí vuela','rm')
    for t,x,y in(('+30 m',30,6),('+18 m',88,20),('-12 m',108,186),('-20 m',54,198)): B(x,y,t)
    X=X0+SZ[0]+62; Y=Y0+8
    for i,(a,b) in enumerate(LIST): d.ellipse([X-28,Y,X+28,Y+56],fill=(166,28,34),outline='white',width=3); d.text((X,Y+26),str(i+1),font=F(30),fill='white',anchor='mm'); d.text((X+48,Y-9),a,font=F(36),fill=INK); d.text((X+48,Y+35),b,font=F(28),fill=(96,80,66)); Y+=112
    d.ellipse([X-13,Y+12,X+13,Y+38],fill=(170,40,40),outline='white',width=3); d.text((X+48,Y),'Criaturas',font=F(34),fill=INK); im.save(sys.argv[1],quality=90); print(im.size)
