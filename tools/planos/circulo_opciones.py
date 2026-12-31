# Three ways the seat of the Circle of Ash could be, cut through the crag: python tools/planos/circulo_opciones.py out.jpg
import sys,math,random
from PIL import Image,ImageDraw,ImageFont,ImageFilter
Z=2; PW,PH,G=900,1080,40; W,H=PW*3+G*4,PH+320; INK=(34,26,32); LIT=(250,196,96); ASH=(150,142,146); rnd=random.Random(3)
F=lambda n,b='b': ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',n*Z)
def panel(sky):
    global im,d; im=Image.new('RGB',(PW*Z,PH*Z),sky); d=ImageDraw.Draw(im)
def poly(p,f,o=INK,w=3): d.polygon([(x*Z,y*Z) for x,y in p],fill=f); o and line(list(p)+[p[0]],o,w)
def line(p,c=INK,w=3): d.line([(x*Z,y*Z) for x,y in p],fill=c,width=int(w*Z),joint='curve')
def disc(x,y,r,f,o=INK,w=3): d.ellipse([(x-r)*Z,(y-r)*Z,(x+r)*Z,(y+r)*Z],fill=f,outline=o,width=int(w*Z) if o else 0)
def oval(x,y,a,b,f,o=INK,w=3): d.ellipse([(x-a)*Z,(y-b)*Z,(x+a)*Z,(y+b)*Z],fill=f,outline=o,width=int(w*Z) if o else 0)
def wob(p,k=5,n=6):
    r=[]
    for (x,y),(u,v) in zip(p,p[1:]):
        for i in range(n): t=i/n; r.append((x+(u-x)*t+rnd.uniform(-k,k),y+(v-y)*t+rnd.uniform(-k,k)))
    return r+[p[-1]]
def glow(x,y,r,c,a=120):
    global im,d; m=Image.new('L',im.size); ImageDraw.Draw(m).ellipse([(x-r)*Z,(y-r)*Z,(x+r)*Z,(y+r)*Z],fill=a); im.paste(c,(0,0),m.filter(ImageFilter.GaussianBlur(r*Z*.4))); d=ImageDraw.Draw(im)
def person(x,y,c=(70,50,72),s=1,up=1): poly([(x-5*s,y),(x+5*s,y),(x+2.5*s,y-13*s*up),(x-2.5*s,y-13*s*up)],c,INK,1.5); disc(x,y-16*s*up,3.6*s,(226,190,156),INK,1.5)
def boat(x,y,n=2): [person(x-14+i*20,y-4,rnd.choice([(70,50,72),(120,70,56)])) for i in range(n)]; poly([(x-38,y-8),(x+38,y-8),(x+26,y+7),(x-28,y+7)],(98,66,46))
def lamp(x,y): glow(x,y,20,LIT,110); disc(x,y,5,LIT,INK,1.5)
# the castle, in its own units: x from its middle, y up from its foot
def castle(q,stone,roof,lit=True,seed=2,wings=1):
    r=random.Random(seed); S=lambda c,k:tuple(max(0,min(255,int(v*k))) for v in c)
    def tower(x,w,h,k=1,spire=1.6):
        poly([q(x-w/2,0),q(x+w/2,0),q(x+w/2,h),q(x-w/2,h)],S(stone,k)); poly([q(x-w*.62,h),q(x+w*.62,h),q(x+w*.62,h+w*.22),q(x-w*.62,h+w*.22)],S(stone,k*.88)); poly([q(x-w*.6,h+w*.22),q(x+w*.6,h+w*.22),q(x,h+w*spire)],roof)
        for y in range(int(h//26)):
            for u in((0,) if w<44 else (-.25,.25)):
                if r.random()<.72: a,b=q(x+u*w-4,14+y*26); c,e=q(x+u*w+4,27+y*26); poly([(a,b),(c,b),(c,e),(a,e)],LIT if lit and r.random()<.7 else (44,36,46),INK,1.5)
    def wall(x0,x1,h,k=.9):
        poly([q(x0,0),q(x1,0),q(x1,h),q(x0,h)],S(stone,k)); n=int((x1-x0)//16)
        for i in range(0,n,2): u=x0+i*(x1-x0)/n; poly([q(u,h),q(u+(x1-x0)/n,h),q(u+(x1-x0)/n,h+9),q(u,h+9)],S(stone,k),INK,2)
    wall(-210,210,70,.8); tower(-120,56,190,.9); tower(120,62,160,.9); wall(-120,120,120,.94); tower(-200,46,112); tower(200,46,126); tower(-46,48,250,.97); tower(56,40,216,.95); tower(6,74,330,1.06,1.9)
def ruin(cx,y,k=1,c=(122,114,116)):
    P=lambda *p:[(cx+a*k,y-b*k) for a,b in p]
    poly(P((-150,0),(-150,58),(-136,70),(-126,48),(-112,62),(-104,30),(-70,24),(-56,0)),c); poly(P((40,0),(40,86),(52,112),(62,92),(78,104),(90,66),(100,70),(104,0)),c); poly(P((-30,0),(-28,38),(-12,46),(0,30),(20,34),(26,0)),(104,96,98)); poly(P((120,0),(124,30),(140,40),(150,18),(170,0)),c)
    for a,b in((60,50),(78,70),(-130,30)): poly(P((a-5,b),(a+5,b),(a+5,b+16),(a-5,b+16)),(40,34,40),INK,1.5)
SEA=770; ROCK=(92,84,86); ROCK2=(72,65,70)
def crag(top=(196,170,128)):          # the crag, grass and dead trees on top, the sea at its right
    poly([(780,SEA),(PW,SEA),(PW,PH),(780,PH)],(62,100,132),None); line([(790,SEA),(PW,SEA)],(150,186,204),4)
    e=wob([(0,330),(120,318),(250,268),(420,252),(600,262),(716,300),(770,380),(800,520),(790,660),(812,SEA),(836,900),(826,PH)],5); poly(e+[(0,PH)],ROCK); line([(x,y+3) for x,y in e[:36]],(124,104,72),9)
    for _ in range(90):
        x,y=rnd.uniform(10,760),rnd.uniform(380,PH-10); line([(x,y),(x+rnd.uniform(14,34),y+rnd.uniform(-7,7))],ROCK2,3)
    for x,y in((60,322),(150,304),(660,280),(716,304)): line([(x,y),(x,y-34)],(66,46,44),5); [line([(x,y-k),(x+s*16,y-k-16)],(66,46,44),3) for k,s in((16,1),(22,-1),(30,1))]
def cave(p,c): poly(wob(p,4,5),c,INK,5)
def label(x,y,t,a='mm',c=(255,248,232)):
    f=F(24); b=d.textbbox((x*Z,y*Z),t,font=f,anchor=a); d.rectangle([b[0]-14,b[1]-10,b[2]+14,b[3]+12],fill=(251,244,226),outline=(92,70,58),width=4); d.text((x*Z,y*Z),t,font=f,fill=INK,anchor=a)
def stairs(x0,y0,x1,y1,n): poly([p for i in range(n) for p in((x0+(x1-x0)*i/n,y0+(y1-y0)*i/n),(x0+(x1-x0)*(i+1)/n,y0+(y1-y0)*i/n))]+[(x1,y1)]+[p for i in range(n,0,-1) for p in((x0+(x1-x0)*i/n,y0+(y1-y0)*i/n-34),(x0+(x1-x0)*(i-1)/n,y0+(y1-y0)*(i-1)/n-34))],(52,44,54),None)
def bones(y,x0,x1): [disc(x,y,5,(214,206,186),INK,1.5) for x in range(x0,x1,17)]
out=Image.new('RGB',(W*Z,H*Z),(251,244,226))
def put(i,t,s):
    global d; x=G+i*(PW+G); out.paste(im,(x*Z,110*Z)); o=ImageDraw.Draw(out); o.rectangle([x*Z,110*Z,(x+PW)*Z,(110+PH)*Z],outline=INK,width=5*Z); o.text((x*Z,(PH+126)*Z),t,font=F(42),fill=INK); o.multiline_text((x*Z,(PH+184)*Z),s,font=F(28,''),fill=(92,74,64),spacing=6*Z)
DUSK=(196,170,176)
# 1. upside down, over a lake that is the sea's own water: boats come in under the crag
panel(DUSK); crag(); ruin(410,256); label(410,120,'Arriba, solo ruinas')
TOP,WL=368,SEA; C=wob([(90,410),(200,366),(420,360),(620,368),(712,410),(736,560),(738,690)],4,5)+[(838,700),(846,850),(742,856)]+wob([(738,880),(690,990),(420,1030),(150,990),(76,860),(66,620),(90,410)],4,5)
poly(C,(38,30,44),INK,5); mk=Image.new('L',im.size); ImageDraw.Draw(mk).polygon([(x*Z,y*Z) for x,y in C],fill=255); ImageDraw.Draw(mk).rectangle([824*Z,0,PW*Z,PH*Z],fill=0)
poly([(836,SEA+2),(PW,SEA+2),(PW,PH),(830,PH)],(62,100,132),None); 
for i in range(3): glow(412,540,220-i*50,(92,56,72),46)
poly([(396,256),(424,256),(424,TOP+4),(396,TOP+4)],(52,44,54)); bones(290,403,420); bones(332,403,420)
castle(lambda x,y:(412+x*1.12,TOP+y*.79),(112,100,112),(70,44,62))
for a0,a1,c,w in((180,360,(120,110,116),5),(0,180,(196,186,186),9)): d.arc([(412-150)*Z,(646-24)*Z,(412+150)*Z,(646+24)*Z],a0,a1,fill=c,width=w*Z)
[disc(412+150*math.cos(a)+rnd.uniform(-8,8),646+24*math.sin(a)+rnd.uniform(-8,8),rnd.uniform(1.5,4),(206,196,196),None) for a in [rnd.uniform(0,6.28) for _ in range(90)]]
m=im.crop((0,(WL-390)*Z,PW*Z,WL*Z)).transpose(Image.FLIP_TOP_BOTTOM).resize((PW*Z,300*Z)); m=Image.blend(m,Image.new('RGB',m.size,(20,26,46)),.5); im.paste(m,(0,WL*Z),mk.crop((0,WL*Z,PW*Z,(WL+300)*Z))); d=ImageDraw.Draw(im)
poly([(728,WL),(828,WL),(828,852),(738,856),(728,880)],(29,31,52),None)
for y in range(WL+14,980,16): x=rnd.uniform(150,520); line([(x,y),(x+rnd.uniform(40,130),y)],(74,80,108),2)
line([(74,WL),(830,WL)],(120,130,156),3)
poly([(70,WL-24),(210,WL-18),(216,WL+3),(68,WL+3)],(84,76,80)); lamp(202,WL-34); [person(x,WL-22,(70,50,72),1.3) for x in(116,144,172)]; boat(650,WL-2)
put(0,'1. El castillo del revés','Debajo de las ruinas cuelga el castillo entero, boca abajo, sobre\nun lago negro. En el agua se ve derecho. Cuanto más mandas,\nmás abajo vives.')
# 2. the ring laid down
panel(DUSK); crag(); ruin(410,256); label(410,120,'Arriba, solo ruinas')
cave([(70,640),(130,500),(270,416),(420,398),(580,416),(700,500),(750,650),(740,820),(640,960),(420,1010),(200,964),(96,840),(70,640)],(38,30,44)); poly([(396,256),(424,256),(424,410),(396,410)],(52,44,54)); bones(300,403,420); bones(350,403,420)
for i in range(4): glow(412,800,200-i*40,(200,80,40),60)
oval(412,790,150,54,(24,16,20)); oval(412,800,110,34,(226,104,48),None); oval(412,806,70,18,(250,186,96),None)
def flat(cy,R,r,c,lit,h):
    n=60
    for back in(1,0):
        for i in range(n):
            a,b=2*math.pi*i/n,2*math.pi*(i+1)/n; s=math.sin((a+b)/2)
            if (s<0)!=bool(back): continue
            P=lambda k,t,z=0:(412+k*math.cos(t),cy+k*.34*math.sin(t)+z)
            if back: poly([P(r,a),P(r,b),P(r,b,h),P(r,a,h)],tuple(int(v*.62) for v in c),INK,1.5)
            poly([P(R,a),P(R,b),P(r,b),P(r,a)],c if i%2 else tuple(int(v*.92) for v in c),INK,1.5)
            if not back: poly([P(R,a),P(R,b),P(R,b,h),P(R,a,h)],tuple(int(v*.72) for v in c),INK,1.5)
            if i%3==0 and lit: x,y=P(R if not back else r,(a+b)/2,h*.5); disc(x,y,5,LIT,INK,1.5)
for a in range(12):
    t=a*math.pi/6+.26; x,y=412+300*math.cos(t),660+102*math.sin(t); u=412+(300+60)*math.cos(t)*.86; line([(x,y),(u,440+abs(math.cos(t))*70)],(120,110,114),3)
flat(660,300,205,(150,138,136),1,36); flat(660,180,110,(108,92,98),0,24)
for t in(.5,1.1,1.9,2.6,3.6,5.4): person(412+252*math.cos(t),660+86*math.sin(t),(70,50,72))
[disc(412+rnd.gauss(0,70),rnd.uniform(480,760),rnd.uniform(1.5,3.5),(206,190,186),None) for _ in range(120)]
put(1,'2. El aro tumbado','Al irse del Colegio, Noctis levantó su propio aro, tumbado sobre\nun pozo de brasas. Subes de rango hacia dentro. Es el Colegio,\npero acostado y a oscuras.')
# 3. it rises at night
panel((44,40,66)); [disc(rnd.uniform(0,PW),rnd.uniform(0,240),rnd.uniform(1,2.4),(222,220,236),None) for _ in range(70)]; disc(770,110,38,(236,232,214)); disc(754,102,34,(44,40,66),None)
crag(); glow(410,160,190,(150,90,110),70); castle(lambda x,y:(410+x*.62,262-y*.47),(84,76,88),(54,38,54),seed=5); 
for _ in range(520):
    t=rnd.random(); x=410+rnd.gauss(0,150)*(1-t*.6); disc(x,266-t*250+rnd.uniform(-10,10),rnd.uniform(1.2,4),rnd.choice([(170,160,166),(120,110,118),(226,120,70)]),None)
cave([(200,470),(300,430),(420,420),(540,430),(630,470),(640,560),(560,610),(420,620),(270,608),(196,550),(200,470)],(38,30,44)); poly([(396,262),(424,262),(424,430),(396,430)],(52,44,54)); bones(320,403,420); bones(370,403,420); poly([(250,590),(590,590),(556,610),(280,610)],ASH); poly([(330,590),(420,540),(510,590)],(176,168,170)); [person(x,592,(70,50,72)) for x in(276,300,546)]; lamp(236,520); lamp(604,520)
x0,y0=70,680; poly([(x0,y0),(x0+520,y0),(x0+520,y0+340),(x0,y0+340)],(196,214,222),INK,5); poly([(x0+4,y0+230),(x0+110,y0+216),(x0+400,y0+212),(x0+516,y0+240),(x0+516,y0+336),(x0+4,y0+336)],ROCK); ruin(x0+260,y0+216,.95); label(x0+92,y0+34,'De día')
put(2,'3. El castillo de ceniza','De día, unas ruinas. Al ponerse el sol la ceniza sube y lo\nlevanta entero, con las ventanas encendidas. Al amanecer\nvuelve a caer.')
o=ImageDraw.Draw(out); o.text((G*Z,18*Z),'El Círculo de Ceniza: tres maneras de esconder un castillo',font=F(56),fill=INK); out=out.resize((W,H),Image.LANCZOS); out.save(sys.argv[1],quality=90); print(out.size)
