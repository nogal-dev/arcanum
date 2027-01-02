"""The old road, shut at both ends for twenty years: python tools/planos/zonas/carretera.py <plan.jpg>   (CLEAN=1: no numbers, labels or frame)"""
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from trazos import *
CLEAN=os.environ.get('CLEAN'); W,H=256,366
ROAD=[(16,372),(17,350),(22,322),(32,290),(46,258),(66,224),(92,194),(118,168),(137,138),(150,104),(158,70),(163,36),(164.5,10),(163.5,-6)]
BED=(76,92); STONE=(186,180,166); HEAD=(53,247)
def ground(u,v):
    n=(140,138,86); s=(160,138,96); c=mix(n,s,v); return mix(c,(150,146,92),.5*abs(u-.5))
def oval(x,y,a,b,t=0,n=40): return [(x+a*math.cos(i*6.2832/n)*math.cos(t)-b*math.sin(i*6.2832/n)*math.sin(t),y+a*math.cos(i*6.2832/n)*math.sin(t)+b*math.sin(i*6.2832/n)*math.cos(t)) for i in range(n)]
def rock(p,line,close,c,seed):                                            # a mountain by heights: each band goes round inside the last
    l=rough(sm(line,8),seed,.5,3,False); a=p.L(); ImageDraw.Draw(a).polygon(P(l+close),fill=255); pad=40; k=4; z=Image.new('L',(W*S//k+2*pad,H*S//k+2*pad)); z.paste(a.resize((W*S//k,H*S//k)),(pad,pad)); g=random.Random(seed)
    e=z.load(); ww,hh=z.size                                                # past the border it goes on being mountain
    for i in range(pad): z.paste(z.crop((pad,0,pad+1,hh)),(i,0)); z.paste(z.crop((ww-pad-1,0,ww-pad,hh)),(ww-1-i,0))
    for i in range(pad): z.paste(z.crop((0,pad,ww,pad+1)),(0,i)); z.paste(z.crop((0,hh-pad-1,ww,hh-pad)),(0,hh-1-i))
    n=Image.new('L',(ww//9,hh//9)); n.putdata([g.randrange(256) for _ in range((ww//9)*(hh//9))]); n=n.resize(z.size,Image.BICUBIC).filter(ImageFilter.GaussianBlur(5)); t=Image.new('RGB',p.sz,c)
    for w_,cc in((5,mix(c,(200,190,170),.16)),(13,mix(c,(44,40,40),.16)),(24,mix(c,(44,40,40),.3)),(38,mix(c,(210,200,184),.1)),(56,mix(c,(44,40,40),.24))):
        b=ImageChops.add(z.filter(ImageFilter.GaussianBlur(w_*1.1)),n,2,0) if w_>5 else z.filter(ImageFilter.GaussianBlur(w_)); m=b.point(lambda v,q=(205 if w_>5 else 200):255 if v>q-22 else 0).filter(ImageFilter.GaussianBlur(1)).crop((pad,pad,ww-pad,hh-pad)).resize(p.sz,Image.BICUBIC); t.paste(mix(cc,(20,18,18),.25),(0,0),m); t.paste(cc,(0,6),m)
    d=ImageDraw.Draw(t); [d.polygon(P(rough(ring(g.uniform(0,W),g.uniform(0,H),g.uniform(.8,2.4),7),g.randrange(999),.4,2)),fill=mix(c,g.choice(((190,182,164),(50,46,44))),.28)) for _ in range(420)]
    p.sd.polygon(P([(x+2.4,y+2.8) for x,y in l]+close),fill=170); p.late.append((p._rock,(t,a,l))); p.k.polygon(l+close,fill=255); p.k.line(l,fill=255,width=5)
def draw():
    p=Plano(W,H,ground,((170,150,96),(140,142,84),(176,160,110),(150,128,88)),21,620); g=random.Random(4); l=sm(ROAD,110)
    near=lambda x,y:min(range(0,len(l),12),key=lambda i:math.dist(l[i],(x,y)))
    # where she lay down: one hollow as long as a street, her side pressed deepest, the lake at the bottom
    for a,b,c,k in((57,35,(128,128,76),3),(51,30,(112,120,70),5),(44,25,(98,112,68),5)): p.soft(rough(oval(*BED,a,b,-.32),k,.8,5),c,7)
    q=rough(oval(*BED,52,31,-.32),9,.6,5); p.step(q+q[:1],(120,112,76),1.6); lake=rough(oval(BED[0]+4,BED[1]+2,33,16,-.32),6,1.3,5); p.poly(lake,(84,138,160),(70,100,84),6); p.poly(rough(oval(BED[0]+6,BED[1]+3,22,9,-.32),3,.8,4),(62,112,142),None); p.k.polygon(oval(*BED,55,33,-.32),fill=255)
    for i in range(70): t=g.uniform(0,6.28); c=oval(BED[0]+4,BED[1]+2,35.5,18,-.32,60)[int(t/6.2832*60)%60]; p.line([(c[0],c[1]),(c[0]+.4,c[1]-2)],(112,134,66),4)
    p.poly(rough(oval(BED[0]-14,BED[1]+8,4.4,2.6,-.3,12),2,.5,2),(122,130,74),EDGE,3); p.tree(BED[0]-14,BED[1]+7,2,(74,104,56))
    # the road: broken slabs, and the stretch somebody still sweeps
    p.way(ROAD,8.4,(140,128,98),3); p.way(ROAD,6,(150,146,134),3)
    a,b=near(76,210),near(146,116); marks=every(l,2.1)
    for (x,y),t in marks:
        i=near(x,y); good=a<=i<=b
        for s_ in(-2,0,2):
            if not good and g.random()<.24: continue
            jx,jy=(0,0) if good else (g.uniform(-.35,.35),g.uniform(-.35,.35)); c=mix((204,200,186),(186,182,168),g.random()) if good else mix((166,160,144),(140,136,118),g.random()); q=rect(x-s_*math.sin(t)+jx,y+s_*math.cos(t)+jy,1.9,1.8,t+(0 if good else g.uniform(-.18,.18))); p.d.polygon(P(q),fill=c,outline=(112,106,92))
        if good:
            for s_ in(-3.5,3.5): p.d.ellipse(P([(x-s_*math.sin(t)-.5,y+s_*math.cos(t)-.5),(x-s_*math.sin(t)+.5,y+s_*math.cos(t)+.5)]),fill=(236,232,220),outline=(112,106,92),width=2)
        elif g.random()<.55: p.line([(x+g.uniform(-3,3),y+g.uniform(-1,1))]*1+[(x+g.uniform(-3,3),y-1.6)],(118,132,66),4)
    # the smugglers' way, that goes round both falls
    path=lambda q,w=1.5,al=None:p.way(q,w,(184,158,114),1.4,al)
    path([(18,326),(9,338),(6,352),(5,372)]); path([(163,36),(156,24),(155,10),(155,-6)]); path([(-4,63),(10,63),(22,62),(34,52),(60,34),(104,28),(140,32),(160,40)],1.3,lambda t:max(.25,.95-t))
    # the step: the mills' meadow is one level higher, and ends here; only on foot is there a way up
    for q in([(24,6),(22,20),(17,34),(20,46),(18,58)],[(17,67),(21,76),(19,90),(21,98)]):
        e=rough(sm(q,10),len(q),.5,3,False); p.d.line(P([(x+1.5,y+.6) for x,y in e]),fill=(104,90,62),width=24,joint='curve'); p.d.line(P([(x+2.7,y+.9) for x,y in e]),fill=(78,68,50),width=7,joint='curve'); p.d.line(P(e),fill=(206,200,140),width=6,joint='curve'); p.k.line(e,fill=255,width=5)
    for i in range(4): p.box(15.6+i*1.5,62.4,1.1,3.2,.08,(168,158,136),.3,lw=2)
    # her footprints, one each twenty squares and on one side and the other, up to where she lay down and on from there
    pr=[]; acc=0; side=1
    for u,v in zip(l[::-1] if False else l,l[1:]):
        acc+=math.dist(u,v)
        if acc>=20:
            acc=0; t=math.atan2(v[1]-u[1],v[0]-u[0]); x,y=v[0]-side*11*math.sin(t),v[1]+side*11*math.cos(t); side=-side
            if 8<y<H-4 and math.dist((x,y),BED)>58: pr.append((x,y,t))
    for i,(x,y,t) in enumerate(pr):
        q=rough(oval(x,y,5.4,5.1,t,16),i,.35,2); p.soft(q,(104,104,66),4,.8); p.step(q+q[:1],(112,100,70),.8); p.free(x,y,6)
        for k in(-.5,0,.5): tx,ty=x+6*math.cos(t+k),y+6*math.sin(t+k); p.soft(ring(tx,ty,1.5,8),(104,104,66),2,.9)
        if i%3==0: p.poly(rough(oval(x,y,3.8,3.5,t,12),i,.3,2),(92,146,160),(84,104,80),4)
        elif i%3==1: [p.line([(x+g.uniform(-3.5,3.5),y+g.uniform(-3,3.5))]+[(0,0)][:0]+[(x+g.uniform(-3.5,3.5),y+g.uniform(-4,2))],(98,130,62),4) for _ in range(16)]
    # the mountain, from wall to wall
    rock(p,[(1,372),(0,356),(3,336),(8,312),(14,284),(20,262),(20,240),(14,214),(10,186),(14,158),(20,136),(18,118),(21,104),(19,92),(11,82),(-8,78)],[(-8,372)],(112,106,90),5)
    rock(p,[(-8,12),(8,14),(24,11),(46,13),(84,15),(126,8),(146,13),(152,4),(152,-8)],[(-8,-8)],(112,106,90),7)
    EAST=[(179,-8),(181,10),(200,20),(222,36),(233,64),(228,98),(220,128),(213,152),(197,166),(200,180),(220,190),(229,208),(222,228),(203,238),(182,236),(160,244),(136,262),(108,280),(80,296),(58,314),(42,332),(31,350),(26,372)]
    rock(p,EAST,[(264,372),(264,-8)],(108,102,92),9)
    # the city's second tunnel, inside it: nothing is seen of it from here
    p.then(lambda d:[d.line(P([c,e]),fill=(74,66,62),width=7) for L_ in([(168,366),(180,328),(206,290),(256,258)],[(228,366),(234,350),(256,332)]) for i,(c,e) in enumerate(zip(sm(L_,14),sm(L_,14)[1:])) if i%3<2])
    # the two falls
    for (x0,y0,x1,y1),n in(((11,336,30,360),230),((149,2,182,15),190)):
        R=sorted([(g.uniform(x0,x1),g.uniform(y0,y1),g.uniform(.7,2.5)) for _ in range(n)],key=lambda r:r[1])
        for x,y,r in R: p.poly(rough(ring(x,y,r,7),g.randint(0,999),r*.16,3),mix((170,164,148),(134,128,114),g.random()),(70,64,56),3,.9)
        p.k.rectangle([x0-2,y0-2,x1+2,y1+2],fill=255)
    # the convoy: wagons as they stopped, and what each carried
    def wagon(x,y,t,load=None,down=False):
        p.free(x,y,6); p.box(x,y,8.4,4.2,t,(118,90,62),.5 if down else 1.4)
        for u in(-2.8,2.8):
            for v in(-2.6,2.6):
                if not(down and v>0): p.box(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t),2.2,.7,t,(70,52,40),.2)
        if load: load(x,y,t)
    R=lambda x,y,t,q:[(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t)) for u,v in q]
    hand=lambda x,y,t:[p.poly(R(x,y,t,rough(oval(-1.2,0,2.4,2,0,12),1,.1,2)),STONE,EDGE,3,.9)]+[p.poly(R(x,y,t,rect(2.2,-1.5+i,3.2,.8)),STONE,EDGE,2,.5) for i in range(4)]
    boot=lambda x,y,t:p.poly(R(x,y,t,[(-3,-1.4),(1,-1.4),(3.4,-.6),(3.4,1),(-3,1.4)]),STONE,EDGE,3,1)
    cape=lambda x,y,t:[p.poly(R(x,y,t,rect(0,0,7,3.4)),STONE,EDGE,3,1.2)]+[p.line(R(x,y,t,[(-3,v),(3,v+.3)]),(138,132,118),3) for v in(-1,-.2,.6)]
    wagon(23,325,-1.3,cape); wagon(27,309,-1.25,boot); wagon(36,297,-.6,boot,True); wagon(35,281,-1.15,cape); wagon(43,268,-1.1,hand)
    for i in range(9): x,y=70+i%5*3,272+i//5*4.4; p.box(x-4,y-2,1.1,1.5,0,(196,190,176),.8,lw=2)
    p.free(72,272,10)
    # the head, on its side across the road: crown, hair, and where the face was, a door
    x,y=HEAD; t=-.62; p.free(x,y,13); M=lambda q:R(x,y,t,q)
    p.poly(M(rough(oval(0,0,9.4,7.6,0,30),5,.12,3)),STONE,EDGE,5,3.4); p.poly(M([(-9.6,-6.5),(-13.6,-7.8),(-11.8,-4),(-15.2,-2.6),(-12.2,0),(-15.2,2.6),(-11.8,4),(-13.6,7.8),(-9.6,6.5),(-7.6,3.4),(-7.2,0),(-7.6,-3.4)]),(206,186,120),EDGE,4,2)
    [p.line(M([(-6.6,v),(-1+abs(v)*.2,v*1.06)]),(146,140,126),4) for v in(-5,-3.4,-1.7,0,1.7,3.4,5)]; p.poly(M(rough([(3.6,-5.8),(8,-3.6),(9.4,0),(8,3.6),(3.6,5.8),(2.6,2.6),(3.2,0),(2.6,-2.6)],8,.5,1.4)),(150,142,126),(84,76,64),4); p.poly(M(rect(8.4,.2,1.6,2.8)),(104,64,42),EDGE,3)
    for a_,b_,r in((11.6,-5.6,1.1),(10,6.6,1.3),(7.4,8.6,.8),(8.4,-8,.7)): q=M([(a_,b_)])[0]; p.poly(rough(ring(*q,r,7),int(a_*9),.15,2),STONE,EDGE,3,.6)
    p.dot(*M([(-2.4,-4.4)])[0],.9,(70,58,50),EDGE,3)                                      # its chimney
    # the roadwoman's: house, kitchen garden, well, goats, and the brooms
    hx,hy=146,178; p.soft(rect(hx,hy,30,22),(180,160,112),6); p.free(hx,hy,17); path([(113,173),(126,172),(138,179)]); p.house(145,171,11,7,.08,(156,82,58)); p.house(158,175,6,5,.1,(122,98,72)); p.dot(136,184,1.2,(96,146,168),(110,104,92),6,.8)
    p.poly(rect(149,186,15,7,.05),(122,98,66),(120,104,80),5); [p.dot(143+i*2,184+j*2,.55,(92,132,60),None) for i in range(7) for j in range(3)]; [p.box(161+i*2.6,186+i%2*2,1.8,1,g.uniform(-1,1),(232,226,212),.5,lw=2) for i in range(3)]
    # cracks the dust comes out of
    for x,y in((86,201),(95,190),(106,180)): p.line(rough([(x-5,y+1),(x-2,y-.6),(x+1,y+.5),(x+4.6,y-1)],int(x),.5,1.5,False),(62,54,48),6); p.soft(ring(x,y,3.6,10),(206,198,180),5,.45)
    # the mine: a yard behind a fold of the mountain, pipes, boiler, lift, and the mouth
    p.soft([(186,172),(202,174),(220,194),(224,208),(216,226),(200,232),(184,228),(180,200)],(134,120,98),5); p.k.rectangle([180,168,228,238],fill=255); path([(118,168),(130,197),(158,206),(184,206)],1.1,lambda t:.55 if t<.75 else .9)
    p.poly([(170,186),(177,181),(183,188),(184,198),(179,199),(172,195)],(118,110,96),(56,50,46),5,2.6); p.poly([(174,214),(181,213),(185,220),(182,232),(174,230),(169,222)],(118,110,96),(56,50,46),5,2.6)
    p.box(217,207,9,11,0,(30,27,28),0,(20,18,18),5); p.box(211.6,207,2,13,0,(108,92,78),1.4); [p.line([(184,207+v),(216,207+v)],(92,80,72),5) for v in(-1.1,1.1)]; [p.line([(186+i*2.6,205.2),(186+i*2.6,208.8)],(110,82,58),4) for i in range(10)]
    p.box(196,207,4.4,3,0,(96,90,88),1); [p.dot(195+i,206.6+i%2*.8,.7,(216,150,60),EDGE,2) for i in range(3)]
    p.dot(204,188,3.6,(156,92,58),EDGE,4,2.4); p.dot(204,188,1.5,(238,150,60),EDGE,3); p.line([(204,191.6),(204,198),(212,198),(212,202)],(176,110,66),9); p.line([(200.4,188),(192,188),(192,181)],(176,110,66),9); [p.dot(x,y,.9,(214,148,84),EDGE,2) for x,y in((204,198),(192,188),(212,198))]
    for x,y,w_ in((191,177,9),(194,218,9),(206,219,8)): p.box(x,y,w_,5.4,.03,(112,96,88),1.7); p.line([(x-w_/2+.6,y),(x+w_/2-.6,y)],(70,58,54),4); p.dot(x+w_/2-1.4,y-1.4,.7,(244,206,120),EDGE,2)
    p.soft(ring(207,182,5,10),(236,232,226),9,.55); p.soft(ring(211,176,4,10),(236,232,226),9,.4)
    # where the travellers will stop once it is open again
    p.soft(rect(161,139,11,42,.42),(178,160,114),6,.8); p.k.polygon(rect(161,139,13,44,.42),fill=255)
    def grow(x,y,r):
        k=.05+.16*(y<60)+.1*(x>160)*(y<165)+.07*(x<50)*(y>120)
        if r.random()<k: p.tree(x,y,r.uniform(1.1,2.3),r.choice(((94,116,58),(78,104,54),(122,128,62),(106,112,60))))
        elif r.random()<.13: p.dot(x,y,r.uniform(.35,1.2),r.choice(((164,158,140),(182,176,158),(148,142,124))),(96,90,70),2,.4)
        elif r.random()<.5: p.line([(x,y),(x+.4,y-1.4)],r.choice(((126,128,66),(186,172,106))),3)
    p.scatter(2600,31,grow); return p.done()
if __name__=='__main__':
    if CLEAN: draw().save(sys.argv[1]); sys.exit()
    im=sheet(draw(),'La carretera vieja',((36,344),(38,312),(70,262),(86,281),(122,141),(162,164),(103,196),(76,66),(217,207),(198,168),(222,312),(190,8),(174,143)),((16,362,'A la cantera','lm'),(150,-1,'A tu pueblo de la luz','rm')),
      (('El derrumbe del sur','El que ya se ve desde la cantera'),('El convoy','Los carros, donde se pararon, con la estatua a trozos'),('La cabeza del rey','La cara, picada. Dentro vive el escultor'),('Las tumbas','Los del convoy que murieron aquella noche'),('La carretera barrida','El único trozo perfecto en veinte años'),('La casa de la caminera','Huerto, cabras y una escoba en cada puerta'),('Las grietas','Cada mañana, polvo nuevo. Debajo está la mina'),('La cama de la bestia','Aquí se tumbó. Nadie te dice qué es'),('La mina','Escondida tras dos peñas: el ascensor baja'),('El campamento de la cuadrilla','Calderas, tuberías y farolas de vapor'),('El túnel de la ciudad de acero','Va por dentro de la montaña: no se ve'),('El derrumbe del norte','La primera obra de tu pueblo'),('El campo de los viajeros','Vacío hasta que se abra el camino')),
      ((30,232),(44,218),(178,120),(196,92),(172,60),(60,40),(100,34),(36,160),(160,226)),0,1010)
    im.save(sys.argv[1],quality=88); print(im.size)
