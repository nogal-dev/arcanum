"""The Galecrag half as wide again, and the mountain pass beside it: python tools/planos/zonas/puerto.py <sheet.jpg>
With CLEAN=<folder> it writes the two of them clean there instead: risco-ancho.jpg (210 x 224) and puerto.jpg (188 x 200).
The Galecrag is the game's own map (tools/planos/base/risco-juego.jpg), 50 squares longer on the west and 20 wider in its eastern valley."""
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from trazos import *
import numpy as np, carretera as C
CLEAN=os.environ.get('CLEAN'); NL,NR,CUT=50,20,126; RW,RH,PW,PH=210,224,188,200; DX,DY=210,60
K=C.rock
def rock(p,*a): C.W,C.H=p.w,p.h; K(p,*a)
def wide():
    src=np.asarray(Image.open('tools/planos/base/risco-juego.jpg').convert('RGB')); out=np.zeros((RH*S,RW*S,3),'uint8'); out[:,NL*S:(NL+CUT)*S]=src[:,:CUT*S]; out[:,(NL+CUT+NR)*S:]=src[:,CUT*S:]
    fold=lambda u,a,b: a+(b-a)*(1-abs((u/(b-a))%2-1))                       # there and back along the same stretch, so nothing breaks
    # the valley, wider: patches of the grass beside the way, one over another
    r=np.random.default_rng(4); x0=(NL+CUT)*S; x1=x0+NR*S; yy,xx=np.mgrid[0:12*S,0:5*S]; soft=np.clip(1.6-np.hypot((yy-6*S)/(6*S),(xx-2.5*S)/(2.5*S))*1.6,0,1)[...,None]
    out[:,x0:x1]=src[:,[int(fold(u/S,124.6,128.8)*S) for u in range(NR*S)]]
    for _ in range(900):
        X,Y=int(r.integers(x0-2*S,x1-3*S)),int(r.integers(0,(182-12)*S)); a=int(r.uniform(124.3,125)*S); b=int(np.clip(Y+r.integers(-9*S,9*S),0,(178-12)*S)); t=out[Y:Y+12*S,X:X+5*S]; t[:]=(t*(1-soft)+src[b:b+12*S,a:a+5*S]*soft).astype('uint8')
    k=int(181*S); out[k:,(NL+130)*S:(NL+130+NR)*S]=src[k:,[int(min(139.8,fold(u/S,130,140))*S) for u in range(NR*S)]]; out[k:,NL*S:(NL+130)*S]=src[k:,:130*S]
    for i in range(4*S): w=i/(4*S); a=(NL+CUT)*S; out[k-4*S+i,a:x1]=(out[k-4*S+i,a:x1]*(1-w)+out[k+4*S-i,a:x1]*w).astype('uint8')
    # the steps, longer: the same stretch of each, there and back; and the snow by the way to Rimewater
    low,far=int(82.5*S),int(197*S); A=[int(fold((NL+22)-x/S,22,45)*S) for x in range((NL+22)*S)]; B=[int(fold((NL+10)-x/S,10,20)*S) for x in range((NL+10)*S)]
    out[low:far,:(NL+22)*S]=src[low:far,A]; out[far:,:(NL+10)*S]=src[far:,B]
    for i in range(5*S): w=i/(5*S); n=(NL+10)*S; out[far-5*S+i,:n]=(out[far-5*S+i,:n]*(1-w)+src[far-5*S+i,B]*w).astype('uint8')
    # and the sea of cloud
    for x in range(0,NL*S,7*S): w=min(7*S,NL*S-x); out[:low,x:x+w]=np.roll(src[:low,:w],(x*13)%300,0)
    m=Image.fromarray(out); q=Image.open('tools/planos/base/risco-juego.jpg').convert('RGB')
    def crag(box,x,y,flip=False):                                           # one more crag in the cloud, as those of the village
        t=q.crop([v*S for v in box]); t=t.transpose(Image.FLIP_LEFT_RIGHT) if flip else t; a=Image.new('L',t.size); ImageDraw.Draw(a).ellipse([6,6,t.width-7,t.height-7],fill=255); m.paste(t,(int(x*S),int(y*S)),a.filter(ImageFilter.GaussianBlur(3)))
    crag((9,51,31,66),37,65,True); crag((82,50,95,63),24,50); crag((9,51,31,66),26,8)
    p=Plano(RW,RH,lambda u,v:(0,0,0),((0,0,0),),1,0); p.m=m; p.d=ImageDraw.Draw(m); g=random.Random(5)
    rock(p,[(13,-6),(17,10),(13,26),(18,40),(14,56),(19,72),(15,86),(19,98),(14,110),(18,124),(15,138),(19,150),(14,166),(18,180),(13,196),(17,212),(14,232)],[(-8,232),(-8,-6)],(112,110,112),4)
    for _ in range(46): x,y_=g.uniform(0,13),g.uniform(0,RH); p.then(lambda d,x=x,y_=y_,r=g.uniform(1,3.6),k=g.randrange(999):d.polygon(P(sm((lambda q:q+q[:1])(rough(ring(x,y_,r,7),k,r*.25,3)),5)),fill=(226,232,238)))
    for x,y_,r in((20,212,7),(28,207,6),(37,210,8),(47,206,6),(56,211,8),(24,221,8),(40,221,9),(56,222,8)): p.soft(rough(ring(x,y_,r,10),x,1.5,3),(232,237,242),7,.95)
    # the fall that goes up: it leaves the range by the chasm, and each gust sends it back into the air
    p.then(lambda d:(d.polygon(P([(12,139),(19,141),(22,146),(20,149),(12,147)]),fill=(120,172,200),outline=(60,90,110)),[d.line(P([(18+i*.5,146-i*1.1),(22+i*1.5,138-i*3.3),(29+i*1.9,131-i*3.6)]),fill=(226,240,248),width=6) for i in range(6)],[d.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=(236,246,252)) for x,y,r in [(28+g.uniform(-4,11),121+g.uniform(-9,8),g.uniform(.3,1)) for _ in range(44)]]))
    for x,y_ in((36,150.5),(40,151)): p.dot(x,y_,1.5,(96,150,178),(70,90,96),3)
    # the bear's den, the stones that whistle, the cave behind the last crag and its bridge
    mouth=lambda x,y_,w:(p.poly(rough(ring(x,y_,w*1.35,10),int(x),.5,2),(128,122,112),(56,50,46),5,1.6),p.poly([(x-w*.1,y_-w*.7),(x+w*.9,y_-w*.5),(x+w*.9,y_+w*.6),(x-w*.1,y_+w*.8)],(26,22,24),(20,18,18),4))
    mouth(19.5,172,3.4); mouth(18.5,61,3)
    for i,(x,y_) in enumerate(((31,116),(35,119),(39.5,117.5),(43,121),(36,123))): p.poly(rough(ring(x,y_,2.1,8),i,.35,2),(164,160,150),(66,60,56),4,2.4); p.dot(x+.2,y_,.62,(44,40,42),(30,26,28),2)
    for a,b in(((21.5,60),(25,57.5)),((36,60),(40,68)),((58,72),(63,62))): dx,dy=b[0]-a[0],b[1]-a[1]; p.line([a,b],(92,66,44),20); [p.line([(a[0]+dx*t/9-dy*.1,a[1]+dy*t/9+dx*.1),(a[0]+dx*t/9+dy*.1,a[1]+dy*t/9-dx*.1)],(178,142,98),5) for t in range(10)]
    # in the valley: where the carts stopped to change beasts, and the way that goes up to the pass
    l=sm([(171,31),(178,29),(186,26),(194,24),(204,24),(212,24)],20); p.then(lambda d:[d.ellipse(P([(x-1,y-1),(x+1,y+1)]),fill=(176,140,92)) for x,y in l])
    p.house(182,36,9,6,.05,(128,98,72)); p.box(182,43,8,3.4,.02,(150,122,88),.8); return p.done()
def breach(m):                                                              # the eastern ridge, opened where the way goes through it
    d=ImageDraw.Draw(m); l=sm([(184,27),(194,24),(204,24),(212,24)],20); [d.ellipse(P([(x-4.6,y-4.2),(x+4.6,y+4.2)]),fill=(146,134,84)) for x,y in l if x>186]; [d.ellipse(P([(x-1,y-1),(x+1,y+1)]),fill=(176,140,92)) for x,y in l]
    g=random.Random(8); [d.polygon(P(rough(ring(199+g.uniform(-4,4),24+g.uniform(-5,5),g.uniform(.7,2),7),i,.3,2)),fill=mix((170,164,150),(128,122,110),g.random()),outline=(64,58,52)) for i in range(42)]
    return m
WAY=[(183,206),(178,196),(164,188),(146,186),(130,178),(134,164),(150,154),(152,142),(136,134),(116,128),(104,116),(100,100),(94,86),(84,74),(72,62),(70,48),(78,34),(74,18),(66,4),(64,-6)]
def ground(u,v):
    low=mix((112,140,78),(140,146,84),u*.4); hi=(150,148,128); top=(160,156,96); t=1-abs(v-.47)/.34; c=mix(low if v>.47 else top,hi,max(0,min(1,t))); return c
def pas():
    p=Plano(PW,PH,ground,((150,146,104),(126,138,84),(168,162,136)),6,300); g=random.Random(12)
    for _ in range(40):                                                     # snow, from the height of the refuge up
        x,y=g.uniform(20,170),g.gauss(92,26)
        if 44<y<142: p.soft(rough(ring(x,y,g.uniform(2.5,7),9),g.randint(0,999),1.4,3),(230,235,240),4,.92)
    p.way(WAY,2.6,(176,148,108),2); path=lambda q,w=1.3:p.way(q,w,(170,142,104),1.2)
    path([(104,116),(88,116),(74,122),(64,132),(52,128),(44,116),(50,104),(42,94),(36,84)]); path([(72,62),(56,60),(38,65),(22,71),(8,81),(-4,84)]); path([(100,100),(112,96),(120,97)]); path([(94,86),(112,76),(126,70),(138,68)])
    rock(p,[(-4,77),(8,71),(22,62),(35,49),(44,30),(42,14),(46,-6)],[(-8,-8)],(116,112,100),3)
    rock(p,[(-4,92),(8,92),(17,98),(22,108),(26,116),(30,126),(40,142),(58,150),(78,150),(92,160),(104,176),(122,192),(150,200),(166,208)],[(-8,212),(-8,92)],(112,108,98),8)
    rock(p,[(86,-6),(92,12),(100,30),(104,46),(120,54),(138,58),(150,68),(150,82),(146,98),(156,112),(170,126),(174,142),(170,158),(172,172),(182,182),(196,190)],[(196,-8)],(110,106,98),11)
    for i in range(70):
        x,y=(g.uniform(0,16),g.uniform(102,190)) if i%2 else (g.uniform(122,186),g.uniform(0,120)); r=g.uniform(1.4,4.6); p.then(lambda d,q=rough(ring(x,y,r,8),i,r*.25,3),x=x,y=y:d.polygon(P(sm(q+q[:1],5)),fill=(228,233,239)) if not(x>128 and 50<y) or x>162 else None)
    # the mountain that is climbed: two steps and its top
    for q,c in(([(28,100),(34,86),(28,76),(40,72),(54,78),(62,92),(66,108),(72,118),(60,138),(44,132),(34,118)],(158,154,134)),([(29,88),(32,78),(41,75),(50,82),(53,94),(46,101),(36,98)],(196,198,196))): l=sm(q+q[:1],10); p.soft(l,c,5,.6); p.step(l,(132,124,106),1.5)
    for x,y,t in((68.6,126.4,-1.04),(50.5,101.5,-.5)): p.box(x,y,3.4,5,t,(192,170,126),0); [p.line([(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t)) for u in(-1.5,1.5)],(138,114,80),3) for v in(-1.9,-.95,0,.95,1.9)]
    p.poly(rough(ring(36,83,1.8,8),2,.3,1),(150,144,132),EDGE,3,1.4); p.free(37,84,6); p.line([(32,79.5),(44,77.5)],(104,78,54),8)            # a cairn and a rail: the lookout
    # the refuge of the Vigil: the flame in its window, the bell, the kennel, the pond, and those who weren't found in time
    p.soft(rect(116,100,34,26),(170,160,138),6); p.free(116,100,18); p.house(119,92,13,9,0,(104,92,88)); p.house(129.5,95,7,6,0,(122,98,72)); p.box(108,97.6,4.6,3.4,0,(150,108,70),1.1); p.dot(106.4,98,.75,(40,34,34),EDGE,2)
    p.then(lambda d:[d.ellipse(P([(113.4-r,98.2-r),(113.4+r,98.2+r)]),fill=c) for r,c in((2.5,(232,190,110)),(1.6,(250,214,120)),(.8,(255,246,206)))]); p.box(104,90,3.2,3.2,0,(140,132,120),2.2); p.dot(104,90,1,(206,164,78),EDGE,3)
    p.poly(rough(oval(124,108,8,4),3,.7,3),(158,196,212),(92,104,104),5); [p.box(134+i%4*2.6,104+i//4*3,1,1.4,0,(198,192,180),.8,lw=2) for i in range(7)]
    for x,y in((110.5,102),(113.2,103.4)): p.dot(x,y,.8,(150,104,64),EDGE,2); p.dot(x+.8,y-.3,.45,(236,226,206),EDGE,2)
    # the posts that say where the way is when it snows, with a little bell each
    for (x,y),t in every(sm(WAY,40),9)[1:]:
        if 20<y<178: a,b=x-2.6*math.sin(t),y+2.6*math.cos(t); p.line([(a,b),(a+1.1,b+1.3)],(90,80,70),4); p.dot(a,b,.5,(186,62,50),EDGE,2)
    # the cave beside the way, where snow was kept; a fallen cart; the travellers' field; goats
    p.poly(rough(ring(147,68,6,11),9,.8,3),(126,120,110),(56,50,46),6,2); p.poly([(140.6,64.6),(146,64),(147,72),(141,72.6)],(26,24,28),(20,18,20),5); p.free(145,68,8)
    p.box(141,139,6,3.2,.5,(120,92,64),.8); p.dot(145.4,142.4,1,(96,72,52),EDGE,3); p.free(142,140,4)
    p.soft(rect(146,170,36,8.6,-.1),(170,154,110),6,.85); p.k.polygon(rect(146,170,40,11,-.1),fill=255); p.dot(146,170,.9,(90,82,76),EDGE,3)
    for x,y in((58,88),(61,91),(57,94),(80,104),(126,148)): p.dot(x,y,.75,(236,230,216),EDGE,2,.5); p.dot(x+.7,y-.4,.35,(190,178,160),EDGE,1)
    # the slide that shuts the way to the Galecrag's valley: it only gives from this side
    for i in range(46): x,y,r=g.uniform(3,13),g.uniform(78,88),g.uniform(.7,2); p.poly(rough(ring(x,y,r,7),i,r*.18,2),mix((172,166,150),(130,124,112),g.random()),(66,60,54),3,.7)
    p.k.rectangle([0,74,18,92],fill=255)
    def grow(x,y,r):
        k=(.34 if y>150 else .12 if y>132 else .02 if y>40 else .1)
        if r.random()<k: p.tree(x,y,r.uniform(1,1.9),r.choice(((50,98,66),(60,108,70),(196,154,52),(74,104,56))))
        elif r.random()<.16: p.dot(x,y,r.uniform(.3,1.1),r.choice(((168,164,154),(186,182,170))),(98,94,86),2,.4)
        elif r.random()<.4: p.line([(x,y),(x+.4,y-1.2)],r.choice(((120,128,70),(184,174,112))),3)
    p.scatter(1700,3,grow); return p.done()
oval=C.oval
if __name__=='__main__':
    a,b=breach(wide()),pas()
    if CLEAN: a.save(CLEAN+'/risco-ancho.jpg',quality=92); b.save(CLEAN+'/puerto.jpg',quality=92); sys.exit()
    m=Image.new('RGB',((DX+PW)*S,(DY+RH)*S),(222,212,176)); m.paste(a,(0,DY*S)); m.paste(b,(DX*S,0)); j=Image.open('tools/planos/base/continente-junto.jpg').convert('RGB'); q=j.crop([int(v*3.072)+2 for v in(306,873,407,934.5)]).resize((PW*S,(DY+RH-PH)*S),Image.LANCZOS); d0=ImageDraw.Draw(q); w=sm([(183,-1),(181,2),(177,6),(172,11)],30); [d0.ellipse([(x-1.2)*S,(y-1.2)*S,(x+1.2)*S,(y+1.2)*S],fill=(160,126,92)) for x,y in w]; m.paste(Image.blend(q,Image.new('RGB',q.size,(252,244,228)),.42),(DX*S,PH*S)); d=ImageDraw.Draw(m)
    for q_ in([(DX,0),(DX,PH)],[(0,DY),(DX,DY)],[(DX,PH),(DX+PW,PH)],[(DX,PH),(DX,DY+RH)]): d.line(P(q_),fill=(252,244,228),width=12)
    for x in range(DY,DY+RH,6): d.line(P([(NL,x),(NL,x+3)]),fill=(200,36,40),width=7)
    for t,x,y,z in(('El Risco del Vendaval',105,66,46),('El puerto',DX+62,8,46),('Las cuestas',DX+94,DY+RH-36,44),('La bajada del Risco, por pensar',105,30,44)): d.text((x*S,y*S),t,font=F(z),fill=(255,236,170),stroke_width=9,stroke_fill=(44,30,24),anchor='mm')
    for t,x in(('50 casillas nuevas',NL/2+4),):d.text((x*S,(DY+RH-5)*S),t,font=F(30),fill=(255,255,255),stroke_width=7,stroke_fill=(166,28,34),anchor='mm')
    R=lambda x,y:(x,y+DY); U=lambda x,y:(x+DX,y)
    sheet(m,'El Risco, más ancho, y el puerto de montaña',(R(45,128),R(27,166),R(47,112),R(29,48),R(174,39),U(113,82),U(104,82),U(30,92),U(156,68),U(20,58),U(146,178),U(170,194)),(),
      (('La cascada que sube','La racha la devuelve al aire'),('La cueva de la osa','En el pinar. Mejor no despertarla'),('Las piedras que silban','En la nube, se va de oído'),('La boca de la cordillera','Escondida: un puente, y nadie la nombra'),('La casa de postas','Antes del paso, en el valle ancho'),('El refugio de la Vela','La llama en la ventana, y los perros'),('La campana','Suena cuando hay niebla'),('El monte que se sube','Arriba, una vista'),('La cueva del nevero','Pequeña, al lado del paso'),('El atajo al valle del Risco','Se abre por los dos lados'),('El campo de los viajeros','A mitad de cuesta'),('La entrada','De Las cuestas y de Las peñas')),(),0,800,112).save(sys.argv[1],quality=88)
