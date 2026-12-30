# The night of the duel with Solenne, on top of the ring that lies down: python tools/planos/colegio_duelo.py out.jpg
import sys,math,random
from PIL import Image,ImageDraw,ImageFont,ImageFilter
Z=2; W,H=1860,1400; random.seed(11); INK=(26,24,40); F=lambda z,b='b': ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',z*Z)
im=Image.new('RGB',(W*Z,H*Z),(30,34,62)); d=ImageDraw.Draw(im); cx,cy=690,730; K=1.33
A,B,Ro,E=400*K,196*K,474*K,40*K
for _ in range(260): x,y=random.randrange(1340*Z),random.randrange(H*Z); d.ellipse([x,y,x+3,y+3],fill=(120,128,170))
def P(r,a): return ((cx+r*math.cos(a))*Z,(cy+r*math.sin(a))*Z)
def circ(r,f,o=INK,w=2,x=cx,y=cy): d.ellipse([(x-r)*Z,(y-r)*Z,(x+r)*Z,(y+r)*Z],fill=f,outline=o,width=w*Z)
def band(R,r,a,b,c,o=INK,w=1):
    n=max(2,int(abs(b-a)*40)); p=[P(R,a+(b-a)*i/n) for i in range(n+1)]+[P(r,b-(b-a)*i/n) for i in range(n+1)]; d.polygon(p,fill=c); o and d.line(p+[p[0]],fill=o,width=w*Z)
def man(x,y,c,r=6): d.ellipse([x-r*Z,y-r*Z,x+r*Z,y+r*Z],fill=c,outline=INK,width=Z); q=r*.5*Z; d.ellipse([x-q,y-q,x+q,y+q],fill=random.choice(((112,76,52),(70,50,40),(196,160,96),(150,146,140))))
circ(A,(112,122,158),w=4); circ(A-9,(134,144,180),w=1)
circ(B,(40,48,84),w=4)
# the field of mana, the light it throws on the first rows
g=Image.new('L',im.size,0); q=ImageDraw.Draw(g); q.ellipse([(cx-B*1.25)*Z,(cy-B*1.25)*Z,(cx+B*1.25)*Z,(cy+B*1.25)*Z],fill=120); im=Image.composite(Image.new('RGB',im.size,(120,206,250)),im,g.filter(ImageFilter.GaussianBlur(40*Z))); d=ImageDraw.Draw(im)
circ(B-10,(112,190,232),(206,244,255),5)
for k in range(6): circ((B-26)*(k+1)/7+8,None,(140,210,244),1)
for r in(B*.8,B*.68): circ(r,None,(84,160,214),2)
for a in range(0,360,20): u=math.radians(a); d.line([P(B*.69,u),P(B*.79,u+.08)],fill=(84,160,214),width=2*Z)
G=[((112,120,132),(180,120,70)),((70,130,150),(96,160,150)),((196,96,50),(96,120,60)),((230,190,90),(200,90,70)),((190,214,232),(120,150,190)),((150,120,80),(110,140,90)),((150,60,60),(90,70,110)),((70,150,90),(120,180,110)),((60,60,70),(170,60,50)),((210,150,210),(80,170,190))]
num=[]
# ten stands, five and five, between the two trapdoors
for i in range(10):
    s=i%5; base=0 if i<5 else math.pi; span=math.radians(136)/5; a0=base+math.radians(22)+s*span; a1=a0+span; m=(a0+a1)/2
    for k,r in enumerate((B+44,B+88,B+132)):
        band(r+12,r-12,a0+.045,a1-.045,(164,118,78)); n=int((span-.12)*r/15)
        for j in range(n):
            if i==4 and k==0 and j==n//2: x,y=P(r,a0+.07+(span-.14)*j/(n-1)); d.rectangle([x-3*Z,y-7*Z,x+3*Z,y+7*Z],fill=(244,238,220),outline=INK); d.ellipse([x-4*Z,y-16*Z,x+4*Z,y-6*Z],fill=(255,206,90)); continue
            if random.random()<.12: continue
            x,y=P(r,a0+.07+(span-.14)*j/(n-1)); man(x,y,random.choice(G[i]))
    num.append((m,i+1))
    # a stall at the outer edge behind every stand, with a striped awning
    c=((206,70,60),(70,140,190),(90,160,90),(226,170,60),(150,90,170))[i%5]
    for t in range(6): u=m-.105+.035*t; band(A-24,A-66,u,u+.035,c if t%2 else (244,238,224))
    x,y=P(A-80,m-.05); man(x,y,random.choice(G[(i+3)%10])); x,y=P(A-80,m+.06); man(x,y,random.choice(G[(i+6)%10]))
    x,y=P(A-14,m-.17); d.ellipse([x-5*Z,y-5*Z,x+5*Z,y+5*Z],fill=(255,220,120),outline=INK,width=Z)
# the trapdoors: the roof opened in two leaves, stairs between
for sg in(-1,1):
    x=cx+sg*(B+A)/2; d.rectangle([(x-46)*Z,(cy-62)*Z,(x+46)*Z,(cy+62)*Z],fill=(250,214,130),outline=INK,width=2*Z)
    for t in range(7): y=cy-54+t*17; d.line([((x-44)*Z,y*Z),((x+44)*Z,y*Z)],fill=(150,112,70),width=2*Z)
    for h in(-1,1): d.polygon([((x-46)*Z,(cy+h*62)*Z),((x+46)*Z,(cy+h*62)*Z),((x+54)*Z,(cy+h*92)*Z),((x-54)*Z,(cy+h*92)*Z)],fill=(92,100,136),outline=INK)
    for u,v in((-20,-22),(16,8),(-10,36)): man((x+u)*Z,(cy+v)*Z,random.choice(random.choice(G)))
# the ring that stands, far above: only its line
for s in(-1,1): xs=sorted((cx+s*Ro,cx+s*(A+4))); d.rectangle([xs[0]*Z,(cy-E)*Z,xs[1]*Z,(cy+E)*Z],fill=(226,216,192),outline=INK,width=2*Z)
for y in(cy-E,cy+E):
    for x in range(int(cx-A),int(cx+A),26): d.line([(x*Z,y*Z),((x+13)*Z,y*Z)],fill=(236,228,206),width=2*Z)
# you and Solenne
def spell(x0,y0,x1,y1,c):
    p=[(x0*Z,y0*Z)]+[((x0+(x1-x0)*t/7)*Z,(y0+(y1-y0)*t/7+random.uniform(-13,13))*Z) for t in range(1,7)]+[(x1*Z,y1*Z)]; d.line(p,fill=(255,255,255),width=11*Z,joint='curve'); d.line(p,fill=c,width=6*Z,joint='curve')
spell(cx-120,cy+6,cx-8,cy,(255,122,61)); spell(cx+120,cy-6,cx+8,cy,(150,110,240)); 
for r,c in((26,(255,255,255)),(17,(255,236,170))): circ(r,c,None,0)
for x,c in((cx-142,(70,150,90)),(cx+142,(236,232,240))): d.ellipse([(x-19)*Z,(cy-19)*Z,(x+19)*Z,(cy+19)*Z],fill=c,outline=INK,width=3*Z); d.ellipse([(x-9)*Z,(cy-9)*Z,(x+9)*Z,(cy+9)*Z],fill=(112,76,52) if x<cx else (214,206,190),outline=INK,width=Z)
T=lambda x,y,t,z=20,b='b',c=(244,238,222),an='lm': d.text((x*Z,y*Z),t,font=F(z,b),fill=c,anchor=an)
T(cx-142,cy+40,'tú',22,c=INK,an='mm'); T(cx+142,cy+40,'Solenne',22,c=INK,an='mm')
def tag(x,y,n,c=(178,38,34)): d.ellipse([(x-16)*Z,(y-16)*Z,(x+16)*Z,(y+16)*Z],fill=c,outline=(250,240,220),width=2*Z); T(x,y-1,str(n),18,an='mm')
for m,n in num: x,y=P(B+110,m-.0); tag(x/Z,y/Z,n)
T(30,44,'El duelo por ser el Cénit',38); T(30,84,'De noche, encima del aro tumbado, visto desde arriba',20,'',(190,196,224))
X=1390; T(X,150,'Quién viene a verlo',26); T(X,180,'según lo que hayas hecho en tu partida',17,'',(190,196,224))
for i,(n,t) in enumerate((('La cantera','Thora, Jory, Dunstan'),('La marisma','Wystan, Sanna y Halla'),('El Camino de Ceniza','la granja y las tiendas, juntas'),('La Calma','Wren, de pie en el banco'),('Rimewater','los que salieron del hielo'),('Hollowmere','Tobin, Maren y Pell'),('La capital','los talleres y el mercado'),('Tu pueblo','todos los que viven en él'),('Los aventureros','tu grupo, en primera fila'),('De muy lejos','las ciudades, y algún cartógrafo'))): y=226+i*56; tag(X+16,y,i+1); T(X+44,y-11,n,21); T(X+44,y+14,t,16,'',(190,196,224))
y=820; T(X,y,'Lo demás',26)
def item(y,dr,n,t): dr(X+20,y); T(X+50,y-11,n,21); T(X+50,y+14,t,16,'',(190,196,224))
item(866,lambda x,y:d.ellipse([(x-15)*Z,(y-15)*Z,(x+15)*Z,(y+15)*Z],fill=(112,190,232),outline=(206,244,255),width=3*Z),'El campo de maná','lo hace ella; donde solo había aire')
item(926,lambda x,y:d.rectangle([(x-15)*Z,(y-15)*Z,(x+15)*Z,(y+15)*Z],fill=(250,214,130),outline=INK,width=2*Z),'El techo, abierto','por aquí sube la gente')
item(986,lambda x,y:[d.rectangle([(x-15+t*7.5)*Z,(y-13)*Z,(x-7.5+t*7.5)*Z,(y+13)*Z],fill=((206,70,60),(244,238,224))[t%2]) for t in range(4)],'Los puestos','comida, apuestas y Odo con sus espejos')
item(1046,lambda x,y:[d.rectangle([(x-3)*Z,(y-7)*Z,(x+3)*Z,(y+13)*Z],fill=(244,238,220)),d.ellipse([(x-5)*Z,(y-18)*Z,(x+5)*Z,(y-6)*Z],fill=(255,206,90))],'Un sitio con una vela','por quien murió y habría venido')
item(1106,lambda x,y:[d.line([((x-16)*Z,(y+h)*Z),((x-4)*Z,(y+h)*Z)],fill=(236,228,206),width=2*Z) or d.line([((x+4)*Z,(y+h)*Z),((x+16)*Z,(y+h)*Z)],fill=(236,228,206),width=2*Z) for h in(-8,8)],'El aro que está de pie','pasa por encima, muy alto')
im.resize((W,H),Image.LANCZOS).save(sys.argv[1],quality=91)
