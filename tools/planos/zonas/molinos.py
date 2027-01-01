"""The mills, the southern half of the western plains: python tools/planos/zonas/molinos.py <plan.jpg>   (CLEAN=1: no numbers, labels or frame)"""
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from trazos import *
CLEAN=os.environ.get('CLEAN'); W,H=200,190
ROAD=[(48,196),(47,172),(53,152),(70,132),(94,114),(111,90),(109,60),(99,32),(96,10),(98,-4)]
MILLS=[(38,118),(45,94),(43,69),(50,45),(62,16)]; HILL=[(26,136),(44,133),(57,119),(62,98),(59,76),(66,55),(60,38),(41,33),(30,46),(25,70),(23,100),(20,122)]; LAST=[(62,2.5),(51,4),(47,13),(51,24),(64,29),(76,23),(79,11),(74,4)]; STILL=(158,112)
def ground(u,v):
    n=mix((172,160,92),(138,142,84),min(1,max(0,(200*u-15)/250))); s=mix((158,150,92),(146,136,88),u); c=mix(n,s,v); e=max(0,(u-.8)/.2)*min(1,v*2); return mix(c,(140,130,86),e*.8)
def draw(wind=True):
    p=Plano(W,H,ground,((178,174,100),(146,150,82),(190,172,104),(150,136,90)),9); g=random.Random(8)
    p.way(ROAD,2.4,(190,162,116)); p.way(ROAD[:4],2.6,(150,140,122),2,lambda t:max(0,1-t*1.15)); p.way([(92.5,-4),(94,10),(98,26)],2.2,(176,156,116),1,lambda t:.5)
    way=lambda q,w=1.6:p.way(q,w,(190,166,120),1.4)
    way([(70,132),(58,140),(44,140),(36,128),(38,122),(44,108),(49,94),(47,82),(47,69),(53,58),(54,47)]); way([(99,34),(90,38),(78,36),(70,30)]); way([(111,90),(126,86),(140,84)]); way([(105,48),(118,44),(128,42)]); way([(140,84),(150,96),(154,106)],1.1)
    for x,y in((30,140),(60,148),(40,160),(57,166),(39,178),(56,182),(44,150)): p.soft(rough(ring(x,y,g.uniform(3,5.5),9),g.randint(0,99),1.2,3),(228,234,238),3,.9)
    # mountains on both sides of the way in, and round the corner nobody owns yet
    p.rock([(37,196),(36,180),(33,164),(28,150),(14,142),(9,122),(12,96),(6,70),(13,44),(10,22),(19,-6)],[(-6,-6),(-6,196)],(112,108,104),60,5)
    p.rock([(62,196),(61,178),(65,162),(78,152),(96,150),(118,158),(142,154),(164,163),(184,170),(206,172)],[(206,196)],(116,110,100),26,6)
    p.rock([(195,-6),(190,12),(196,30),(189,46),(192,62),(206,68)],[(206,-6)],(118,112,92),0,7); p.rock([(206,80),(195,84),(191,100),(194,116),(206,123)],[(206,100)],(112,110,84),0,8)
    # the height of the mills, and that of the last one by itself
    for q in(HILL,LAST): l=sm(q+q[:1],10); p.soft(l,(186,180,106),6,.55); p.step(l,(150,134,90),2.4); p.k.line(l,fill=255,width=4)
    for x,y,t in((36,133,.1),(71,27.4,-.4)):
        if x==36: p.box(x,y,4,5.6,t,(196,172,124),0); [p.line([(x-1.8,y-2.2+i*1.1),(x+1.8,y-2.2+i*1.1)],(140,116,80),3) for i in range(5)]
        else: [p.dot(x+g.uniform(-4,4),y+g.uniform(-1,3),g.uniform(.5,1.4),(160,148,124),(96,86,74),2,.6) for _ in range(20)]        # the last one's slope, brought down
    # the wind in the grass: fronts that cross everything, from the bird's mountain to the north-east
    a=math.radians(-38); N=(math.cos(a),math.sin(a)); M_=(-N[1],N[0])
    if wind:
        for k in range(7):
            for i in range(-60,61,1):
                u=-20+k*36+7*math.sin(i*.075+k); x,y=40+N[0]*u+M_[0]*i*2,150+N[1]*u+M_[1]*i*2
                if p.taken(x,y) or math.dist((x,y),STILL)<9: continue
                n=g.uniform(1.8,4.6); p.line([(x,y),(x+N[0]*n,y+N[1]*n)],(222,214,142),4); p.line([(x+N[0]*n,y+N[1]*n),(x+N[0]*(n+2.4),y+N[1]*(n+2.4))],(132,130,68),4)
    for x,y,_ in [(g.uniform(0,W),g.uniform(0,H),0) for _ in range(2600)]:
        if not p.taken(x,y) and (not wind or math.dist((x,y),STILL)<9 or g.random()<.4): p.line([(x,y),(x+(.7 if wind and math.dist((x,y),STILL)>9 else 0),y-1.2)],g.choice(((126,126,64),(200,190,116))),3)
    # the mills: round, of stone, their sails seen from above as a blade that crosses the cap
    for i,(x,y) in enumerate(MILLS):
        p.free(x,y,8); p.dot(x,y,3.6,(206,196,172),EDGE,4,3); p.dot(x,y,2.5,(132,78,56) if i<4 else (92,72,64),EDGE,3); t=math.radians(52); c,s=math.cos(t),math.sin(t); ox,oy=x+3.5*math.cos(t+1.57+3.14),y+3.5*math.sin(t+1.57+3.14)
        for d in(-1,1): q=[(ox+c*d*1,oy+s*d*1),(ox+c*d*8.4,oy+s*d*8.4)]; b=(1.7*s,-1.7*c); p.shade(q+[(q[1][0]+b[0],q[1][1]+b[1]),(q[0][0]+b[0],q[0][1]+b[1])],3); p.poly([q[0],q[1],(q[1][0]+b[0],q[1][1]+b[1]),(q[0][0]+b[0],q[0][1]+b[1])],(236,226,200) if i<4 else (176,150,128),EDGE,3); p.line(q,(96,68,48),8)
        p.line([(x,y),(ox,oy)],(96,68,48),9); p.dot(ox,oy,.8,(96,68,48),EDGE,2)
        if wind and i!=2: p.then(lambda d,ox=ox,oy=oy:[d.arc(P([(ox-r,oy-r),(ox+r,oy+r)]),u,u+38,fill=(250,246,226),width=5) for r,u in((9.6,20),(9.6,200))])
    for x,y in((55,20),(58,25),(70,21)): p.box(x,y,3.4,1.2,g.uniform(-.5,.5),(170,144,100),.8)                # sacks, for a wall; a fire, a flag
    p.dot(68,10,1,(238,140,46),(90,50,30),4); p.box(72,13,4.4,3.2,.3,(122,96,70),1.4); p.line([(74,20),(74,15)],(70,52,40),5); p.poly([(74,15),(78,15.8),(74,17.6)],(150,40,40),EDGE,2)
    # the inn of the road: two houses, a stable, a well, a yard; and the travellers' strip
    p.soft(rect(126,24,34,26),(190,168,122),6); p.k.rectangle([108,10,146,38],fill=255); p.house(122,16,14,8,0,(150,70,52)); p.house(136,27,7,11,0,(150,70,52)); p.house(117,31,12,6,0,(122,98,72)); p.dot(127,26,1.3,(96,146,168),(110,104,92),6,.8); p.box(113,22.5,2.4,1.2,0,(150,110,70),.8); way([(104,40),(109,30),(113,25),(122,25)],1.8)
    p.soft(rect(146,47,44,9,.04),(188,170,124),7); p.k.rectangle([122,40,170,55],fill=255); [p.box(130+i*8,46.4+i*.3,5,2.6,.04,(WH,RD,TL)[i%3],1) for i in(0,2,3)]; p.dot(147,51.4,.9,(96,86,78),EDGE,4)
    # the millers' hamlet, its fields between stone walls, its pond
    for x,y,w,h,t in((137,78,8,5.6,.1),(147,82,7,5,-.2),(141,91,6.4,5,.05),(152,90,8,4.4,.3)): p.house(x,y,w,h,t,(158,92,62) if w!=8 else (134,104,74))
    p.poly(rough(ring(160,80,4.2,12),4,.5,2),(96,146,168),(84,110,90),5); p.free(160,80,6)
    for x,y,w,h,t in((168,62,26,13,.05),(171,94,20,16,.02),(132,106,22,14,-.1),(132,64,18,11,.05)):
        p.free(x,y,w*.55); q=rect(x,y,w,h,t); p.poly(q,(214,182,92),(128,118,100),7); [p.line([(x+u*math.cos(t)-(-h/2+1)*math.sin(t),y+u*math.sin(t)+(-h/2+1)*math.cos(t)),(x+u*math.cos(t)-(h/2-1)*math.sin(t),y+u*math.sin(t)+(h/2-1)*math.cos(t))],(184,150,68),3) for u in [-w/2+1+i*1.8 for i in range(int((w-1)/1.8))]]
    # the place where the grass keeps still, and the old wall that lies on the way in
    p.soft(ring(*STILL,8,16),(168,166,94),5,.8); p.dot(*STILL,1.3,(150,142,124),(104,98,84),3); [p.dot(STILL[0]+3.4*math.cos(i),STILL[1]+3.4*math.sin(i),.35,(150,142,124),None) for i in(.4,1.3,2.6,4.1,5.2)]; p.free(*STILL,8)
    p.soft(rect(197,134,14,20),(206,182,138),9,.8)
    def wood(x,y,r):
        k=.5*(x>184)*(y>56)+.35*(y>140)*(x>40)*(x<62)+.14*(y<36)*(x>150)+.02
        if r.random()<k: p.tree(x,y,r.uniform(1.,1.9),r.choice(((84,112,56),(70,100,54),(112,126,60))))
        elif r.random()<.1: p.dot(x,y,r.uniform(.3,.8),r.choice(((154,148,128),(176,168,146))),(96,92,64),2)
    p.scatter(700,12,wood); return p.done()
WH,RD,TL=(222,214,194),(150,62,46),(70,118,120)
if __name__=='__main__':
    if CLEAN: draw().save(sys.argv[1]); sys.exit()
    im=sheet(draw(),'Los molinos',((55,172),(30,112),(50,76),(64,38),(84,16),(128.5,20),(174,47),(145,98),(166,118),(104,76)),((98,6,'Al campo de batalla','lm'),(50,186,'Al Risco','lm')),
      (('La entrada','Entre dos paredes, con la última nieve'),('Los molinos','Cuatro trabajan para medio reino'),('El que no gira','Alguien lo ha parado, o se ha atascado'),('El salto','Le tiraron la cuesta: se sube por las aspas'),('El último molino','Bandidos. Y la vista a la batalla'),('La posada del camino','Dos casas, una cuadra y todos los rumores'),('El campo de los viajeros','Junto a la posada'),('La aldea de los molineros','Trigo entre muros de piedra'),('Donde la hierba no se mueve','Pasa la racha y ahí no'),('El camino de siempre','El viento se ve venir por la hierba')),
      ((88,140),(120,136),(96,52),(176,142),(74,92),(150,20)),600)
    d=ImageDraw.Draw(im); Y=Y0+H*S+50; q=draw(False).resize((int(W*2.9),int(H*2.6)),Image.LANCZOS); im.paste(q,(X0,Y+56)); d.rectangle([X0,Y+56,X0+q.width,Y+56+q.height],outline=(66,48,38),width=5); d.text((X0,Y),'Si le diste la cría a Corin',font=F(36),fill=INK)
    X=X0+q.width+60; [d.text((X,Y+90+i*56),t,font=F(31),fill=c) for i,(t,c) in enumerate((('No vuelve a haber viento en el Risco, ni aquí.',INK),('Los molinos se paran y la hierba se queda quieta.',(96,80,66)),('En la aldea saben de dónde venía el viento,',(96,80,66)),('pero no por qué se ha acabado.',(96,80,66)),('Al último molino se sube entonces con tu propio viento.',INK)))]
    im.save(sys.argv[1],quality=88); print(im.size)
