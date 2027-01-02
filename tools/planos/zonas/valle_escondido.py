"""The valley that is on no map, where the great beasts go to die: python tools/planos/zonas/valle_escondido.py <sheet.jpg>
Two of it side by side: as you find it, and once you have walked there with the last one. With CLEAN=<folder>, only the first, clean.
110 x 234 squares, between La bajada, Los molinos, La carretera vieja and the quarry."""
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from trazos import *
import carretera as C
CLEAN=os.environ.get('CLEAN'); W,H=110,234; BONE,MOSS=(214,208,186),(112,134,74)
STREAM=[(-4,123),(8,123),(17,126),(26,134),(34,146),(44,154),(52,160)]
def oval(x,y,a,b,t=0,n=22): return [(x+a*math.cos(i*6.2832/n)*math.cos(t)-b*math.sin(i*6.2832/n)*math.sin(t),y+a*math.cos(i*6.2832/n)*math.sin(t)+b*math.sin(i*6.2832/n)*math.cos(t)) for i in range(n)]
def rock(p,*a): C.W,C.H=W,H; C.rock(p,*a)
def seen(p,x,y,r,g): p.tree(x,y,r,g.choice(((74,104,56),(66,98,54),(82,112,60))),1.8)   # the tree of the islet, in La carretera vieja
def rib(p,spine,tip,bow,w,g):                                               # an arch of white stone: thick at the back, and moss over it
    l=sm([spine,((spine[0]+tip[0])/2,(spine[1]+tip[1])/2+bow),tip],16); n=len(l)
    for i,(x,y) in enumerate(l): p.sd.ellipse(P([(x+2.2-w*.4,y+3-w*.4),(x+2.2+w*.4,y+3+w*.4)]),fill=190)
    for grow,c in((.34,EDGE),(0,BONE)): p.then(lambda d,grow=grow,c=c:[d.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=c) for i,(x,y) in enumerate(l) for r in [w*(.62-.36*i/n)+grow]])
    for i in range(0,n,2):
        if g.random()<.6: x,y=l[i]; r=w*g.uniform(.2,.42); p.dot(x+g.uniform(-.3,.3),y-.2,r,mix(MOSS,(146,160,90),g.random()),None)
def old(p,l,ribs,g,w=2.6):                                                  # one of the old ones: her back is a low ridge, grass and all
    l=sm(l,12); n=len(l); p.soft(rough([(x-8,y) for x,y in l]+[(x+8,y) for x,y in l[::-1]],3,1.2,4),(128,142,82),8,.8)
    for i in range(int(n*.1),int(n*.86),max(1,n//ribs)):
        x,y=l[i]; f=math.sin(3.1416*i/n)
        for s in(-1,1):
            if g.random()<.72: k=g.choice((1,1,.6)); rib(p,(x+s*3,y),(x+s*(9+13*f)*k,y+4*k+g.uniform(-1,1.5)),-3.4*f,w*(.75+.4*f),g)   # some broken, some gone
    p.then(lambda d:[d.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=mix(c,(40,52,30),.0)) for r,c in((3.5,(98,118,66)),(2.9,(124,142,80))) for x,y in l])   # the back, under the grass: a low ridge
    for i in range(0,n,max(1,n//24)):
        if math.sin(i*.16)>.25: x,y=l[i]; p.poly(rough(ring(x,y,1.7,8),i,.4,2),mix(BONE,MOSS,.3+.3*g.random()),EDGE,3,.6)
def skull(p,x,y):                                                           # the round cave: a dome, two holes at the top, the mouth to the south
    q=rough(sm([(x-11,y+2),(x-12,y-7),(x-7,y-15),(x+7,y-15),(x+12,y-7),(x+11,y+2),(x+7,y+12),(x+3,y+19),(x-3,y+19),(x-7,y+12),(x-11,y+2)],9),8,.3,3); p.shade(q,4); p.poly(q,mix(BONE,(150,152,112),.35),EDGE,7)
    p.poly(rough(sm([(x-10,y-5),(x-6,y-13.6),(x+6,y-13.6),(x+10,y-5),(x+4,y-4.6),(x-3,y-6),(x-10,y-5)],8),5,.7,3),(118,138,78),None); p.poly(rough(oval(x+1,y+8,5,5.4),9,.7,3),(122,142,82),None)
    for a,b,u,v in((-5.4,-.4,2.9,2),(5.2,-1.6,2.2,2.5)): p.poly(rough(oval(x+a,y+b,u,v,.3,14),int(u*9),.5,2),(44,40,36),EDGE,4)
    p.poly([(x-3.4,y+15),(x+3.4,y+15),(x+4.2,y+20.5),(x-4.2,y+20.5)],(34,30,28),EDGE,4)
    for a,b,r in((-8,-10,2.2),(3,-14,2),(9,-6,1.8),(-6,10,1.6),(5,9,1.5),(-10,-2,1.5)): p.dot(x+a,y+b,r,MOSS,None)
    for a,b,r in((-7,-9,1.9),(-3.6,-11,1.5),(4.6,-10,2.2),(8,-6,1.4),(2.6,9,1.5)): p.tree(x+a,y+b,r,(86,116,62),1)
def beast(p,g):                                                             # the last one, lying down: the wood on her back still green
    b=rough(sm([(50,82),(64,86),(74,100),(75,118),(68,132),(54,138),(42,132),(35,116),(37,98),(50,82)],12),3,.8,3); p.shade(b,6); p.poly(b,(112,104,84),EDGE,9)
    h=rough(sm([(50,138),(58,138),(64,145),(63,154),(56,159),(49,155),(46,146),(50,138)],9),4,.4,3); p.shade(h,4); p.poly(h,(122,114,92),EDGE,7); p.line([(50,148),(53,149.4)],(40,34,30),6); p.line([(58,149.4),(61,148)],(40,34,30),6)
    for x,y,t in((34,98,.3),(33,123,-.3),(75,98,-.3),(73,122,.3)): q=rough(oval(x,y,7,4.6,t,14),int(x+y),.3,3); p.shade(q,3); p.poly(q,(104,96,78),EDGE,6)
    p.poly(rough(oval(55,110,16,22),6,1,3),(96,120,66),None); [seen(p,55+15*r*math.cos(a),110+21*r*math.sin(a),g.uniform(1.6,3),g) for r,a in sorted(((g.random()**.6,g.uniform(0,6.28)) for _ in range(70)),key=lambda q:q[0]*math.sin(q[1]))]
def deer(p,x,y,a,c=(150,108,70)): p.poly(oval(x,y,1.5,.75,a,10),c,EDGE,2,.5); p.dot(x+1.9*math.cos(a),y+1.9*math.sin(a),.55,c,EDGE,2)
def draw(after=False):
    p=Plano(W,H,lambda u,v:mix(mix((122,146,82),(106,140,80),min(1,v*1.6)),(138,138,84),max(0,v-.72)*3.2),((96,132,74),(142,158,90),(118,150,92)),31,380); g=random.Random(7)
    # the hollow where the last of them will lie, and the two ways the beasts trod long ago
    for a,b,c,k in((31,34,(132,150,84),3),(26,29,(146,160,92),4)): p.soft(rough(oval(55,112,a,b,0),k,.9,5),c,9)
    if 1:
        for i,(x,y) in enumerate(((93,22),(79,33),(83,50),(68,57),(73,73),(59,79))): q=rough(oval(x,y,4.4,3.6,.4,14),i,.3,3); p.poly([(a+.3,b-.5) for a,b in q],(86,92,58),None); p.poly(q,(98,128,68) if i%3 else (96,146,160),(70,78,50),4); p.free(x,y,5)
    p.free(55,112,27)
    p.way(STREAM,2.2,(104,152,176),1); p.way([(70,170),(76,178),(80,188),(84,198)],1.6,(104,152,176),1)
    q=rough(sm([(48,158),(60,155),(72,160),(74,170),(64,176),(50,174),(44,166),(48,158)],10),9,.5,3); p.soft(q,(96,120,76),8); p.poly(q,(96,148,172),(66,92,84),6); p.poly([(60+(x-60)*.6,166+(y-166)*.6) for x,y in q],(74,122,154),None); p.free(60,166,17)
    p.poly(rough(oval(85,201,4,2.6,.5,14),3,.3,3),(40,44,48),EDGE,5); [p.dot(85+4.6*math.cos(i),201+3.4*math.sin(i),g.uniform(.6,1.2),(164,160,148),EDGE,2,.5) for i in range(7)]; p.free(85,201,6)
    rock(p,[(118,7),(96,6),(84,8),(72,11),(62,16),(52,17),(40,12),(26,17),(16,30),(12,48),(15,66),(10,84),(13,102),(9,114),(7,121)],[(-8,121),(-8,-8),(118,-8)],(112,108,98),6)
    rock(p,[(6,126),(10,134),(14,150),(10,168),(15,186),(22,202),(36,212),(54,210),(68,216),(78,222),(82,242)],[(-8,242),(-8,126)],(112,108,98),9)
    rock(p,[(118,38),(104,40),(98,52),(102,70),(97,90),(101,110),(96,130),(100,150),(95,170),(99,188),(95,204),(90,214),(89,224),(90,242)],[(118,242)],(112,108,98),4)
    # the low shoulder, worn smooth by those who came over it
    q=rough(sm([(97,6),(100,14),(99,24),(101,32),(98,41),(118,42),(118,4),(97,6)],8),2,.3,3); p.soft([(88,10),(100,8),(100,38),(90,36)],(140,136,98),8,.7); p.poly(q,(150,144,122),EDGE,8); [p.line(sm([(103+i*3.4,8+i*.3),(101.6+i*3.4,23),(103+i*3.4,39)],8),(172,166,144),5) for i in range(3)]; p.k.polygon(q,fill=255)
    # the mouth the water comes out of, and the cleft to the quarry
    p.poly(rough([(1,118),(8,118.5),(10,123),(8,128),(1,128.5)],3,.3,2),(34,34,38),EDGE,6); p.poly([(1,121.6),(10,121.8),(10,124.4),(1,124.6)],(86,134,158),None)
    path=[(85.5,240),(85.5,226),(86,214),(80,206),(74,196)]; p.way(path,1.2,(150,138,98),1)
    for x,y,r in((82,218,2),(88,210,1.6),(83,229,1.5),(88,221,1.4)): p.dot(x,y,r,(164,158,142),EDGE,3,1)
    if not after:                                                           # the stone on the lip, that only opens from in here
        q=rough(oval(85.4,221,4.4,3.7,.2,14),5,.5,3); p.shade(q,3); p.poly(q,(176,168,148),EDGE,6); p.line(sm([(82.6,219.4),(85,218.6),(87.6,220)],6),(206,198,176),4)
    else:                                                                   # the shoulder, broken under her weight: a ramp you can walk
        q=rough(sm([(118,13),(104,14),(94,17),(86,20),(87,31),(95,32),(104,33),(118,34),(118,13)],8),6,.6,3); p.soft(q,(150,140,104),6); p.poly(q,(158,148,112),(104,92,68),4); [p.line([(x,15.5+.4*(x%3)),(x-.8,31.5)],(182,172,136),4) for x in range(91,112,4)]; p.k.polygon(q,fill=255)
        for i in range(26): a=i%2; x=g.uniform(88,110); p.dot(x,(33.5 if a else 14.5)+g.uniform(-1.4,1.4),g.uniform(.5,1.5),(172,164,146),EDGE,3,1)
    old(p,[(36,26),(33,40),(36,56),(31,72),(27,84)],9,g); p.k.polygon([(14,24),(56,24),(54,70),(40,88),(16,88)],fill=255)
    for a,b,c in(((24,186),(40,182),-5),((27,194),(44,191),-4.4),((33,203),(46,201),-3)): rib(p,a,b,c,2.3,g)
    p.free(36,192,12)
    skull(p,82,142); p.free(82,144,17)
    if after: beast(p,g); p.k.ellipse([30,80,80,142],fill=255); p.free(55,148,13)
    for x,y in((20,96),(24,102),(18,108),(88,62),(92,70),(86,76),(58,26),(64,30),(60,36),(90,182),(24,150),(20,160),(28,168),(56,194),(62,200),(50,200),(90,100),(91,112)): seen(p,x+g.uniform(-1,1),y+g.uniform(-1,1),g.uniform(2.2,3.6),g); p.free(x,y,4)
    if after:                                                               # what comes with her, and after her
        for _ in range(60):
            x,y=g.uniform(14,96),g.uniform(20,206)
            if not p.taken(x,y): seen(p,x,y,g.uniform(1,2),g)
    herd=[(62,186,.3),(66,189,.8),(59,190,-.4),(44,140,2.6),(40,143,3.4),(70,48,1),(76,62,.2)]+([(84,90,2),(88,94,2.6),(80,168,.4),(30,142,1),(26,126,.4),(84,122,3),(66,70,1.2),(50,70,1.6),(22,136,.2),(70,194,3),(46,206,0)] if after else [])
    for x,y,a in herd: deer(p,x,y,a,g.choice(((150,108,70),(168,128,86))))
    def grow(x,y,r):
        k=r.random()
        if k<.035: p.tree(x,y,r.uniform(.8,1.6),r.choice(((96,134,72),(110,146,78))))
        elif k<(.3 if after else .16): p.dot(x,y,r.uniform(.25,.42),r.choice(((240,236,214),(232,206,104),(196,170,214))),None)
        elif k<.6: p.line([(x,y),(x+.5,y-1.4)],r.choice(((92,124,62),(156,170,98))),3)
    p.scatter(2600,3,grow); return p.done()
if __name__=='__main__':
    m=draw()
    if CLEAN: m.save(CLEAN+'/valle-escondido.jpg',quality=92); sys.exit()
    b=draw(True); gap=60; t=Image.new('RGB',(m.width*2+gap,m.height),(252,244,228)); t.paste(m,(0,0)); t.paste(b,(m.width+gap,0)); d=ImageDraw.Draw(t); d.rectangle([m.width+gap,0,t.width-1,m.height-1],outline=(66,48,38),width=6); d.rectangle([m.width,0,m.width+6,m.height],fill=(66,48,38))
    for x,s in((0,'Cuando lo encuentras'),(m.width+gap,'Si la acompañas')): d.text((x+m.width/2,42),s,font=F(44),fill=(255,236,170),stroke_width=9,stroke_fill=(44,30,24),anchor='mm')
    im=sheet(t,'El valle que no sale en ningún mapa',((18,123),(85,232),(33,48),(82,126),(55,112),(74,40),(107,23),(60,166),(92,201),(20,102)),((30,229,'A la cantera: se abre desde aquí','mm'),(30,114,'De La bajada, por el agua','mm')),
      (('La cueva del arroyo','Inundada: se abre con tierra o hielo'),('La grieta','Una piedra la tapa: se empuja desde dentro'),('Los arcos','Piedra blanca con musgo. Son costillas'),('La cueva redonda','Dos agujeros por los que mirar. Una calavera'),('El prado vacío','Aquí no crece nada alto. Es su sitio'),('Los hoyos','Un rastro viejo: sus pisadas'),('El hombro gastado','Por aquí entraban. Ella lo deja hecho rampa'),('La charca','Donde beben los ciervos, sin huir de ti'),('El sumidero','El agua se va bajo tierra, hacia la cantera'),('Los árboles raros','Los mismos de la islita de la cama')),(),0,900,150)
    im.save(sys.argv[1],quality=88); print(im.size)
