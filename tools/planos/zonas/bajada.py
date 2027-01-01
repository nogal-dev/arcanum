"""The long slope from the Galecrag's snow to the mills' wheat, where carts went down under sail: python tools/planos/zonas/bajada.py <sheet.jpg>
With CLEAN=<folder> it writes only the clean plan there (bajada.jpg). 268 x 402 squares; the pass and the quarry cover two of its corners."""
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from trazos import *
import carretera as C
CLEAN=os.environ.get('CLEAN'); W,H=268,402; K=C.rock; oval=C.oval; WOOD=(150,112,74); SAIL=(238,228,204); ROADC=(182,154,112)
def rock(p,*a): C.W,C.H=p.w,p.h; K(p,*a)
MID=[(90,314),(92,288),(95,258),(103,214),(113,168),(124,122),(132,88),(135,72)]
OX=[(47,341),(49,328),(48,312),(34,299),(33,283),(58,270),(70,257),(44,246),(31,232),(54,217),(72,203),(50,191),(34,177),(58,163),(84,148),(62,133),(42,119),(64,105),(88,94),(85,80),(86,62),(90,45),(100,36),(112,33),(130,34.5),(146,34),(172,33),(204,30),(228,22),(241,10),(244,-6)]
def ground(u,v):
    s=(178,180,160); hi=(160,158,136); mid=(146,150,92); low=(178,166,92); q=((0,low),(.2,low),(.48,mid),(.68,hi),(.82,s),(1,(150,148,100)))
    for (a,x),(b,y) in zip(q,q[1:]):
        if a<=v<=b: return mix(x,y,(v-a)/(b-a))
    return low
def side(l,o): return [(x-o*math.sin(t),y+o*math.cos(t)) for (x,y),t in every(l,1.2)]
def cart(p,x,y,t,n=9,w=3.4,sail=SAIL,up=True):                              # a hull on four wheels, its bow along t, and the sail across it
    c,s=math.cos(t),math.sin(t); at=lambda u,v:(x+u*c-v*s,y+u*s+v*c)
    for u in(-n*.3,n*.27):
        for v in(-w*.62,w*.62): a,b=at(u-1.1,v),at(u+1.1,v); p.line([a,b],(52,40,34),11)
    q=[at(-n/2,-w*.42),at(n*.2,-w/2),at(n*.38,-w*.34),at(n/2,0),at(n*.38,w*.34),at(n*.2,w/2),at(-n/2,w*.42)]; p.shade(q,1.4); p.poly(q,WOOD,EDGE,4); [p.line([at(-n*.44,v),at(n*.3,v)],mix(WOOD,(40,30,24),.35),2) for v in(-w*.2,0,w*.2)]
    if up: z=[at(n*.02,-w*1.15),at(n*.3,-w*.5),at(n*.36,0),at(n*.3,w*.5),at(n*.02,w*1.15),at(n*.14,0)]; p.shade(z,2.2); p.poly(z,sail,EDGE,4)
    else: p.line([at(-n*.36,0),at(n*.34,0)],(92,66,46),9); p.line([at(-n*.2,.3),at(n*.2,.3)],sail,8)
    p.free(x,y,n*.6)
def draw():
    p=Plano(W,H,ground,((150,150,96),(176,166,100),(168,166,142)),17,760); g=random.Random(11)
    for _ in range(150):                                                     # the snow, whole above and in patches lower down
        y=min(396,max(190,g.gauss(312,34))); x=g.uniform(10,232); p.soft(rough(ring(x,y,g.uniform(3,10),10),g.randrange(999),1.8,3),(231,236,241),6,.9) if math.dist((x,y),(122,346))>46 and g.random()<(.85 if y>270 else .5) else None
    for x,y in((238,26),(252,30),(236,40)): p.soft(rough(ring(x,y,3.6,9),int(x),1.1,3),(228,234,238),4,.85)
    for x,y,w,h,t in((172,52,26,16,.1),(203,50,22,15,-.05),(66,62,26,17,.12),(60,38,28,15,-.04),(88,24,17,13,.05),(128,16,20,13,-.06),(160,14,22,12,.04)):
        q=rect(x,y,w,h,t); p.soft(q,(214,180,84),2); [p.d.line(P([rect(x,y,w,h,t)[0] and (x+(k-w/2)*math.cos(t)+h/2*math.sin(t),y+(k-w/2)*math.sin(t)-h/2*math.cos(t)),(x+(k-w/2)*math.cos(t)-h/2*math.sin(t),y+(k-w/2)*math.sin(t)+h/2*math.cos(t))]),fill=(190,152,66),width=3) for k in [i*1.3+.6 for i in range(int(w/1.3))]]; p.k.polygon(rect(x,y,w+2,h+2,t),fill=255)
    # how it goes down: steps on both sides of the lanes, that the oxen's way climbs in turns
    for y,a,b in((292,16,74),(262,18,76),(238,16,80),(210,18,84),(184,16,90),(155,14,94),(126,12,104),(98,12,108)): q=rough(sm([(a-6,y+3),((a+b)/2,y-2),(b,y+2)],10),y,.5,3,False); p.step(q,(140,134,100),1.3)
    for y,a,b in((286,118,186),(252,124,216),(216,132,226),(172,146,230),(140,152,230),(104,160,232)): q=rough(sm([(a,y+2),((a+b)/2,y-3),(b+6,y+1)],10),y,.5,3,False); p.step(q,(140,134,100),1.3)
    path=lambda q,w=1.5,c=ROADC:p.way(q,w,c,1.6)
    path(OX,2.4); path([(17,410),(19,390),(26,368),(36,350),(54,336),(74,328),(90,327),(106,329),(118,336),(121,350)],2.6); path([(90,327),(90,321)],2.)
    path([(123,50),(123,42),(121,34)],2.); path([(86,62),(98,61),(110,64)],2.2); path([(112,33),(106,14),(104,-6)],2.2); path([(72,203),(92,202),(124,203),(146,205),(158,203)]); path([(84,148),(104,144),(132,142),(152,136),(168,130)]); path([(70,257),(76,249),(78,243)],1.3)
    # the lanes: three, straight down, each between two kerbs of stone
    mid=sm(MID,40)
    for o in(-10,0,10):
        l=side(mid,o); p.soft([*side(l,-3.6),*reversed(side(l,3.6))],(172,160,112),3,.8); p.k.line(l,fill=255,width=11)
        for r in(-1.5,1.5): p.d.line(P(side(l,r)),fill=(132,116,82),width=5)
        for e in(-4.4,4.4):
            for (x,y),t in every(side(l,e),2.2): g.random()<.88 and p.d.polygon(P(rect(x,y,1.5,.9,t+g.uniform(-.1,.1))),fill=mix((206,200,184),(160,154,138),g.random()),outline=(100,94,82))
    # one pair of ruts that leaves its lane, and where it ends
    l=sm([(103,262),(124,262),(150,262),(178,255),(199,243),(208,236)],30); [p.d.line(P(side(l,r)),fill=(128,112,84),width=5) for r in(-1.2,1.2)]; p.k.line(l,fill=255,width=5)
    q=rough([(206,222),(214,228),(217,240),(214,254),(206,262),(203,252),(206,240),(203,230)],4,.9,3); p.poly(q,(52,46,48),(36,30,30),6); p.poly(rough(oval(210.5,241,3.6,7),6,.4,2),(120,112,98),(40,34,32),3); cart(p,210.5,241,1.35,8,3,(226,216,190)); p.k.polygon(q,fill=255)
    # mountains: the range on the west, the spur between the two ways in, the long wall on the east, the corner by the mills
    rock(p,[(4,410),(8,390),(7,366),(12,342),(18,320),(14,298),(20,276),(13,252),(18,228),(11,204),(17,180),(10,156),(14,132),(7,108),(11,84),(5,60),(9,36),(3,14),(6,-8)],[(-8,-8),(-8,410)],(112,110,110),5)
    rock(p,[(46,410),(48,386),(54,366),(64,350),(78,341),(92,338),(100,346),(102,360),(101,410)],[],(114,110,102),8)
    rock(p,[(142,410),(141,352),(148,336),(164,324),(184,314),(200,300),(208,282),(224,270),(234,252),(230,232),(238,212),(232,190),(238,168),(231,146),(240,124),(234,102),(244,82),(240,62),(252,46),(258,26),(257,8),(260,-8)],[(276,-8),(276,410)],(112,108,98),12)
    rock(p,[(188,-8),(192,4),(202,13),(216,15),(228,9),(234,-8)],[],(112,108,100),14)
    for i in range(120):
        w=i%2; y=g.uniform(236,398); x=g.uniform(0,13) if w else g.uniform(212,266) if y>284 else g.uniform(240,266); p.then(lambda d,q=rough(ring(x,y,g.uniform(1.2,4.4),8),i,.6,3):d.polygon(P(sm(q+q[:1],5)),fill=(229,234,240)))
    # above: where they were loaded, the boards to start from, a winch, the ice house
    p.free(90,317,15)
    for o in(-10,0,10): x=90+o; p.box(x,317,6.4,9,0,(168,134,92),.6); [p.line([(x-3.1,313+i*1.1),(x+3.1,313+i*1.1)],(120,90,60),3) for i in range(1,8)]
    p.house(66,320,11,7,-.1,(118,96,82)); p.house(116,314,8,6,.08,(128,98,72)); p.box(104,320,3,3,0,(150,118,80),1.4); p.dot(104,320,1,(90,66,48),EDGE,3); cart(p,80,304,1.57+3.14,9,3.4,SAIL,False)
    # the signalman's tower, and the two crossings with their bell and flag
    p.free(80,240,6); p.box(80,240,5,5,.1,(176,166,146),4); p.box(80,240,3,3,.1,(122,84,60),0); p.line([(80,240),(86,235)],(86,62,46),6); p.poly([(84,236.6),(86,235),(89.4,237),(87,238.6)],(196,54,48),EDGE,3)
    for x,y in((86,199),(125,199.6),(97,141),(136,138.4)): p.free(x,y,2); p.dot(x,y,1,(206,164,78),EDGE,3,1.2); p.poly([(x,y),(x+4,y-2.4),(x+3.4,y+.3)],(196,54,48),EDGE,3)
    # the oxen's stable halfway; oxen on the way, pulling one with its mast down
    p.house(40,202,13,7,.05,(134,92,64)); p.soft(rect(40,209,15,6),(160,142,100),4); [p.dot(x,y,1,(178,132,92),EDGE,2,.6) for x,y in((36,209),(41,210.4),(45,208.6))]
    cart(p,55.5,163.4,2.9,8,3,SAIL,False); [p.dot(x,y,1.05,(226,214,194),EDGE,2,.7) for x,y in((49,166),(50,168.2))]
    # two that are going down, if the bird flies
    cart(p,110,222,-1.3); cart(p,112,135,-1.3,9,3.4,(206,92,70))
    # the Galana: the biggest there ever was, over on her side across the slope
    p.soft([(119,232),(150,222),(164,206),(150,196),(140,210),(117,222)],(128,106,78),8,.75); t=-.42; c,s=math.cos(t),math.sin(t); at=lambda u,v:(180+u*c-v*s,193+u*s+v*c); hull=sm([at(-21,-5),at(-12,-8),at(4,-8.6),at(16,-5.6),at(24,0),at(16,5.6),at(4,8.4),at(-12,8),at(-21,5),at(-21,-5)],10)
    p.shade(hull,4); p.poly(hull,(122,86,58),EDGE,7); q=sm([at(-19,-2),at(-10,-3.2),at(4,-3.6),at(15,-2),at(21,1),at(15,4.4),at(4,6.8),at(-10,6.4),at(-19,4),at(-19,-2)],10); p.poly(q,(170,132,90),EDGE,4); [p.line([at(-18,v),at(17,v*.8)],(126,92,62),3) for v in(-1,1,3,5)]
    for u,w in((-13,5),(-3,6),(8,5)): p.poly([at(u-w/2,0),at(u+w/2,0),at(u+w/2,3.4),at(u-w/2,3.4)],(38,30,30),EDGE,4)
    for u in(-15,-5,5,14): a=at(u,-10.4); p.dot(*a,2.4,(104,76,54),EDGE,5,2); p.dot(*a,.7,(60,46,38),EDGE,2)
    p.line([at(-2,5),at(7,27)],(104,74,50),15); p.line([at(3.4,16),at(9.5,13.5)],(104,74,50),9); p.poly([at(1,13),at(9,14),at(13,24),at(6,26)],(222,210,182),EDGE,3); p.poly([at(24,0),at(29,-1.4),at(29.6,.6)],(206,164,78),EDGE,3); p.free(180,193,25)
    # the wood of masts: those that the first gusts threw, stuck where they fell
    for i in range(44):
        x,y=g.uniform(158,222),g.uniform(106,142); a=g.uniform(-1.1,.5); n=g.uniform(4,9); e=(x+n*math.cos(a),y+n*math.sin(a)); p.sd.line(P([(x,y),(x+n*.9,y+n*.5)]),fill=150,width=9); p.line([(x,y),e],(98,72,52),9); p.dot(x,y,.8,(84,60,44),EDGE,2); p.free(x,y,2)
        if i%3==0: p.poly([(x+n*.4*math.cos(a),y+n*.4*math.sin(a)),e,(e[0]-1.4,e[1]+3.2)],mix(SAIL,(170,150,120),g.random()*.7),EDGE,2)
        if i%7==0: cart(p,x-3,y+3,g.uniform(0,6),7,2.8,SAIL,False)
    # the harbour with no sea: quays of boards, carts tied up, the sail loft, the lamp at the end
    p.soft(rough(oval(136,66,31,15),5,1,4),(188,172,124),6); p.k.ellipse([104,48,168,82],fill=255)
    p.box(136,52,54,4.4,0,(164,128,86),.9); [p.line([(x,49.9),(x,54.1)],(116,86,58),3) for x in range(111,163,2)]
    for i,x in enumerate((112,121,148,159)): p.box(x,61,3,14,0,(164,128,86),.9); [p.line([(x-1.4,55+k*1.6),(x+1.4,55+k*1.6)],(116,86,58),3) for k in range(8)]
    for x,y,u,c_ in((116.5,61,True,(222,206,172)),(125.4,62,False,SAIL),(153.5,61,False,SAIL),(163.4,62,False,SAIL)): cart(p,x,y,-1.57,9,2.9,c_,u)
    for x,y,w,h,c_ in((112,42,11,7,(150,82,60)),(137,44,15,8,(92,112,128)),(156,44,9,6.4,(134,92,64)),(98,52,8,6.4,(150,82,60)),(176,70,9,6.4,(134,92,64)),(96,70,9,6.6,(122,98,72))): p.house(x,y,w,h,g.uniform(-.08,.08),c_)
    for i,c_ in enumerate((SAIL,(206,92,70),SAIL)): p.poly([(146.6+i*3,38),(149+i*3,38),(149+i*3,43),(146.6+i*3,42)],c_,EDGE,2,.6)
    p.dot(168.5,56,1.8,(200,190,170),EDGE,3,2.4); p.dot(168.5,56,.8,(246,206,112),EDGE,2); p.dot(128,46.6,1.3,(150,150,150),EDGE,3,.8)
    # water from the eastern wall, its pool; the travellers' field
    l=sm([(238,122),(226,112),(218,98),(206,86),(198,80)],20); p.way([(238,122),(226,112),(218,98),(206,86),(198,80)],1.5,(104,152,176),1); p.poly(rough(oval(193,77,8,5),3,.8,3),(104,152,176),(80,104,90),5); p.free(193,77,10)
    p.soft(rect(212,37,34,8,-.12),(190,170,116),5,.9); p.k.polygon(rect(212,37,38,11,-.12),fill=255); p.dot(212,37,.9,(90,82,76),EDGE,3)
    def grow(x,y,r):
        k=.02 if y>300 else .05 if y>230 else .09 if y>90 else .07
        if x<30 or x>206: k*=2.4
        if r.random()<k: p.tree(x,y,r.uniform(1,2),r.choice(((50,98,66),(60,108,70),(196,154,52),(74,104,56))) if y>130 else r.choice(((74,116,62),(92,128,64),(110,134,66))))
        elif r.random()<.12 and y>110: p.dot(x,y,r.uniform(.3,1.2),r.choice(((168,164,154),(186,182,170))),(98,94,86),2,.4)
        elif r.random()<(.55 if y<290 else .1): p.line([(x,y),(x+.5,y-1.4)],r.choice(((126,128,68),(206,192,112))),3)
    p.scatter(5200,3,grow); return p.done()
def tilt(a,slide):                                                          # the Galana cut across, leaning: what was floor is wall
    k=Image.new('RGBA',(520,520),(0,0,0,0)); d=ImageDraw.Draw(k); q=[(90,160),(430,160),(410,300),(340,372),(180,372),(110,300)]; d.polygon(q,fill=(206,176,130),outline=EDGE); d.line(q+q[:1],fill=(92,64,44),width=16,joint='curve')
    d.line([(104,262),(214,262)],fill=(92,64,44),width=11); d.line([(292,262),(418,262)],fill=(92,64,44),width=11); d.line([(260,160),(260,212)],fill=(92,64,44),width=11); d.line([(240,262),(240,366)],fill=(140,104,70),width=6); d.line([(262,262),(262,366)],fill=(140,104,70),width=6); [d.line([(240,y),(262,y)],fill=(140,104,70),width=5) for y in range(276,366,16)]
    d.rectangle([250,62,270,160],fill=(92,64,44)); d.rectangle([384,214,412,256],fill=(44,34,32))                                                                                 # the door, high on one side
    x={-1:128,0:330,1:372}[slide]; d.rectangle([x-4,218,x+40,256],fill=(176,92,60),outline=EDGE,width=5); x={-1:204,0:212,1:286}[slide]; d.ellipse([x,322,x+38,360],fill=(150,150,156),outline=EDGE,width=5)
    return k.rotate(a,Image.BICUBIC)
if __name__=='__main__':
    m=draw()
    if CLEAN: m.save(CLEAN+'/bajada.jpg',quality=92); sys.exit()
    q=Image.open('tools/planos/base/puerto.jpg').convert('RGB').crop((0,0,188*S,61*S)); m.paste(Image.blend(q,Image.new('RGB',q.size,(252,244,228)),.3),(56*S,341*S)); d=ImageDraw.Draw(m); d.rectangle(P([(56,341),(244,402)]),outline=(252,244,228),width=10); d.text((150*S,394*S),'El puerto',font=F(44),fill=(255,236,170),stroke_width=9,stroke_fill=(44,30,24),anchor='mm')
    im=sheet(m,'La bajada del Risco',((90,330),(66,310),(70,236),(28,202),(84,192),(196,172),(224,246),(192,148),(136,69),(137,36),(224,44),(150,324)),
      ((27,397,'Al valle del Risco','mm'),(222,4,'A Los molinos','mm'),(104,5,'A los llanos altos (por pensar)','mm')),
      (('El embarcadero de arriba','Tablas para salir, y la nieve que se vendía'),('El camino de los bueyes','En zigzag y sin viento: por aquí se sube'),('La torre del banderero','Ve la cuesta entera (vista de frente)'),('El establo','A media subida, donde descansan'),('Los cruces','Campana y bandera: levantada, no pases'),('La Galana','La mazmorra: el carro más grande, sobre una roca'),('Las huellas que se van','El secreto: un carro entero, en una grieta'),('El bosque de mástiles','Los que tiraron las primeras rachas'),('El puerto sin mar','Muelles de tabla, y una lámpara al final'),('La casa de las velas','Una mujer las cose; su nieto nunca las ha visto navegar'),('El campo de los viajeros','Junto al camino de Los molinos'),('Las marmotas','En lo alto de la cuesta, que es su sitio')),
      ((44,360),(150,300),(168,290),(186,272),(56,232),(150,240),(136,180),(212,206),(176,122),(200,130),(214,116),(48,92),(28,140),(206,92)),0,980,112)
    d=ImageDraw.Draw(im); x0=X0+m.width+60; y0=1660; d.text((x0,y0),'La Galana, cortada: cada racha la inclina',font=F(38),fill=INK)
    for i,(a,s_,t) in enumerate(((0,0,'Quieta'),(-38,1,'Racha: la caja cae a un lado'),(38,-1,'Y al otro: se llega a la puerta'))): q=tilt(a,s_); im.paste(q,(x0-50,y0+40+i*440),q); d.text((x0+470,y0+40+i*440+230),t,font=F(32),fill=(96,80,66))
    im.save(sys.argv[1],quality=88); print(im.size)
