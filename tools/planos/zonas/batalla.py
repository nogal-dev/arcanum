"""The battlefield of the western plains: python tools/planos/zonas/batalla.py <plan.jpg> [from the last mill.jpg]   (CLEAN=1: no numbers, labels or frame)
Two camps that seem to face each other, each on its own side of the continent and with a river behind it. Every spell that is still going
points at AIM, in the middle, and none goes past it. What came out there was one hand, but not one like ours: a round hollow with four thick fingers that face one another. It may be taken for a worm's mouth or the ditch of a fort. El Alto covers its north-east corner (x over 223, y under 188)."""
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from trazos import *
import carretera as C
CLEAN=os.environ.get('CLEAN'); W,H=250,400; AIM=(114,196); SUN=(104,72); ASH=(116,318)
WHITE_WALL=((-64,-26),(-8,22),(36,70),(110,146),(160,196),(208,244)); BLACK_WALL=((-166,-118),(-98,-62),(-40,16),(30,76),(104,160))
GOLD,WHITE,BLACK,RUST=(214,166,62),(214,206,186),(62,54,58),(150,62,46)
ROAD=[(77,406),(92,393),(124,387),(160,383),(188,371),(202,349),(216,312),(226,272),(232,232),(237,206),(239.6,180)]; SPUR=[(235,216),(216,172),(204,126),(168,94),(128,80)]; WEST=[(84,62),(62,50),(36,46),(-4,48)]
RIVER=[(-6,31),(40,33),(90,28),(140,25),(190,18),(228,15),(256,14)]; TRACK=[(84,80),(48,100),(26,126),(21,172),(20,224),(36,268),(66,298),(98,316)]
TENTS=[(132+i*7.2,62+j*6,0,i,j) for i in range(4) for j in range(3)]+[(50+i*7.2,62+j*6,0,i,j) for i in range(3) for j in range(3)]+[(143+i*7,312+j*6,1,i,j) for i in range(4) for j in range(3)]+[(66+i*7,318+j*6,1,i,j) for i in range(3) for j in range(3)]
FLAGS=[(88,96,0),(122,97,0),(104,46,0),(96,296,1),(138,298,1),(116,343,1)]; ENGINES=[(226,106,0),(241,105,0),(299,105,0),(314,106,0),(46,106,1),(61,105,1),(119,105,1),(134,106,1)]
FINGERS=[(45,51,6.4),(135,58,6.6),(226,53,7),(314,48,6.2)]                       # four, facing one another like a claw that shuts: where each points, how far it gets and half its width. One was dragged, one is shorter
STREAM=[(9,336),(30,345),(56,359),(92,367),(132,364),(170,350),(203,348),(228,352),(254,354)]
def to(a,r):                                                               # a point r squares from the middle, at angle a (degrees)
    t=math.radians(a); return AIM[0]+r*math.cos(t),AIM[1]+r*.9*math.sin(t)
SPELLS=[('steam',219,62,98),('ice',246,62,98),('bolt',270,58,98),('wind',294,60,98),('water',318,62,96),('blades',40,62,96),('thorns',64,62,96),('sand',90,60,97),('earth',115,66,100),('fire',141,66,97)]                       # the ten elements, once each
def ground(u,v):
    t=max(0,(v*400-186)/214); a=mix((160,162,94),(150,163,92),u); b=mix((172,160,92),(138,142,84),u); return mix(a,b,t)
DITCH=[(196,17),(199,50),(201,84),(198,118),(201,150),(207,178),(209,206),(200,214)]; CUT=[(207,180),(190,186),(166,194),(140,196)]   # Torunn's ditch, and what has to be dug to take the river to the hollow
def draw(quiet=False,end=None):                                            # end: lake, hole, lied, told, and the night of the water (the quest's endings: tools/planos/batalla_finales.py)
    quiet=quiet or end in('lake','hole')
    p=Plano(W,H,ground,((134,142,80),(186,176,108),(150,134,90),(124,146,80)),5); g=random.Random(4)
    if quiet: p.soft([to(a,106) for a in range(0,360,20)],(142,164,86),70,.8)
    else: p.soft([to(a,104+8*math.sin(a)) for a in range(0,360,20)],(132,118,88),70,.9)
    p.way(STREAM,4.6,(70,110,132)); p.way(STREAM,3.2,(96,146,168)); p.way(RIVER,15,(72,112,138)); p.way(RIVER,12.6,(88,140,176)); p.way(ROAD,2.4,(190,162,116)); p.way(SPUR,1.8,(184,160,116)); p.way(WEST,1.8,(184,160,116))
    wet=end in('lake','night'); dw=3.4 if wet else 1.5; p.way(DITCH,dw+1.1,(112,98,72)); p.way(DITCH,dw,(96,150,180)); p.box(196.5,26.5,4.6,1.6,0,(128,98,70),.8); p.box(198,118,3.6,dw+2,0,(150,118,82),.6)
    if wet: p.way(CUT,6,(112,98,72)); p.way(CUT,4.4,(96,150,180))
    for x,y,ww in((158,14,7),(157,21,3.4),(160,33,6)): p.box(x,y,4.4,ww,-.1,(168,152,122),.8); p.free(x,y,5)              # the bridge the Order came by, and cut behind it
    p.way(TRACK,1.8,(180,160,118),1,lambda t:.75)                                     # the track that joins both camps
    C.W,C.H=W,H; C.rock(p,[(-8,66),(2,70),(9,86),(6,112),(12,140),(6,168),(10,196),(9,226),(5,256),(11,286),(6,312),(13,332),(7,356),(12,382),(4,402)],[(-8,402)],(112,108,98),3)
    C.rock(p,[(184,406),(192,393),(206,389),(222,391),(238,387),(256,390)],[(256,406)],(112,108,98),8)
    p.free(*AIM,34); [p.k.line([AIM,to(a,r+3)],fill=255,width=22) for a,r,_ in FINGERS]
    # ---- what each spell left, from its caster to just short of the middle
    for n,a,r0,r1 in SPELLS:
        q=[to(a-3.2,r0),to(a+3.2,r0),to(a+8,r1),to(a-8,r1)]; pts=[to(a+g.uniform(-7,7)*(.4+.6*t),r0+(r1-r0)*t) for t in [g.random() for _ in range(92)]]; p.k.polygon([to(a-7,r0-3),to(a+7,r0-3),to(a+11,r1+3),to(a-11,r1+3)],fill=255); al=.35 if quiet else 1; z=sorted(pts,key=lambda c:c[1]); up=math.radians(a)+math.pi
        if quiet: p.soft(q,(150,146,84),9,.6); continue
        if n=='fire':
            p.soft(q,(58,44,38),9); p.soft([to(a-2.4,r0+1),to(a+2.4,r0+1),to(a+6,r1-3),to(a-6,r1-3)],(196,82,34),9,.8)
            for x,y in z: u=g.uniform(1.1,2.3); p.poly([(x-u*.6,y),(x-u*.35,y-u),(x,y-u*1.9),(x+u*.4,y-u*.9),(x+u*.6,y)],(238,140,46),(170,62,28),2); p.poly([(x-u*.25,y),(x,y-u),(x+u*.25,y)],(255,226,130),None,0)
        elif n=='sand':                                                    # a storm of it, held still: low crests, and the grains on their way to the middle
            p.soft(q,(216,186,120),9)
            for r in range(r0+4,r1,6): l=[to(a+b*(.5+.75*(r-r0)/(r1-r0)),r+1.3*math.sin(b*.9+r)) for b in range(-5,6)]; p.line(l,(168,130,72),8); p.line([(x,y-.5) for x,y in l],(240,216,154),5)
            for x,y in z: k=g.uniform(1,3); p.line([(x,y),(x+k*math.cos(up),y+k*math.sin(up))],g.choice(((250,232,180),(190,150,86))),5)
        elif n=='ice':
            p.soft(q,(214,232,240),9)
            for i in range(5):
                for j in range(5): x,y=to(a-5.4+j*2.7,r0+5+i*6.4); p.box(x,y,2.1,2.5,0,(168,208,226),1.6,(92,136,162)); p.dot(x,y-.2,.65,(226,242,248),(92,136,162),2); p.line([(x,y),(x+2.6*math.cos(up),y+2.6*math.sin(up))],(92,136,162),4)   # each with its spear toward the middle
        elif n=='bolt':
            p.soft(q,(96,86,92),9); c=[to(a,r1-3),to(a+4,88),to(a-4,81),to(a+4,74),to(a-3,67),to(a,r0)]; p.line(c,(250,222,96),22); p.line(c,(255,252,222),9); [p.line([c[i],(c[i][0]+g.uniform(-5,5),c[i][1]+g.uniform(-5,5))],(250,222,96),6) for i in(1,2,3,4)]
        elif n=='wind':
            p.soft(q,(190,200,170),9,.7)
            for r in(r0+4,r0+17,r0+32): x,y=to(a,r); w=3.4+(r-r0)*.1; [p.then(lambda d,x=x,y=y,i=i,w=w:d.arc(P([(x-w*(1-i*.2),y-w*.8*(1-i*.2)),(x+w*(1-i*.2),y+w*.8*(1-i*.2))]),40+i*70,300+i*70,fill=(236,244,232),width=7)) for i in range(4)]
        elif n=='earth':                                                   # a wave of it, stopped as it was about to fall
            for i in range(4): r=r1-i*9; l=[to(a+b*1.3,r+2.5*math.cos(b*.28)) for b in range(-5,6)]; k=[to(a+b*1.3,r-5-i*.7+2.5*math.cos(b*.28)) for b in range(-5,6)]; p.poly(l+k[::-1],mix((132,98,68),(168,130,90),i/3),(84,60,44),4,1.8); p.line(k,(206,172,122),7)
        elif n=='blades':
            p.soft(q,(120,116,112),9,.7)
            for x,y in z[:64]: u=g.uniform(2,3.6); e=(x+u*math.cos(up),y+u*math.sin(up)); o=(.45*math.sin(up),-.45*math.cos(up)); p.poly([(x+o[0],y+o[1]),e,(x-o[0],y-o[1])],(188,196,204),(74,78,88),2,1)
        elif n=='thorns':
            p.soft(q,(84,96,56),9,.8)
            for b in(-6,-2.5,1,4.5): l=sm([to(a+b+2*math.sin(i*1.5+b),r1-(r1-r0)*i/6) for i in range(7)],8); p.line(l,(62,70,40),13); p.line(l,(106,124,62),6); [p.line([c,(c[0]+1.5*math.cos(t+1.4),c[1]+1.5*math.sin(t+1.4))],(62,70,40),4) for c,t in every(l,2.6)]
        elif n=='water':                                                   # a whole wave in drops, hanging in the air
            p.soft(q,(118,136,104),9,.8)
            for x,y in z: u=g.uniform(.5,1.7); p.dot(x,y,u,(110,178,204),(54,112,146),3,2.6); p.dot(x-u*.3,y-u*.3,u*.3,(228,246,250),None)
        else: p.soft(q,(228,230,224),26,.95); p.soft([to(a-4,r0+6),to(a+4,r0+6),to(a+6,r1-8),to(a-6,r1-8)],(244,244,238),18,.9)
    # ---- the middle: nothing grows, and nothing that was thrown goes in
    p.soft([to(a,44) for a in range(0,360,15)],(176,168,150),16,.9); palm=ring(AIM[0],AIM[1],33,40); f=[]; bend=[]
    for a,r,wd in FINGERS:                                                 # blunt at the end; the one that was dragged thins out
        k0=math.radians(a); c,z=math.cos(k0),math.sin(k0)*.95; u=math.hypot(c,z); c,z=c/u,z/u; drag=r>52; at=lambda l,v:(AIM[0]+c*l-z*v,AIM[1]+z*l+c*v)
        tip=[(.95,-1),(1.06,-.86),(1.1,-.5),(1.1,.5),(1.06,.86),(.95,1)] if not drag else [(.8,-1),(.93,-.74),(1.1,-.42),(1.15,.1),(1.05,.6),(.85,1)]
        q=[at(8,-wd)]+[at(r*.72,-wd*1.04)]+[at(r*l,v*wd) for l,v in tip]+[at(r*.72,wd*1.02),at(8,wd)]; f.append(rough(q,int(a),.45,3)); bend.append([at(r*.74+1.1*(1-(v/wd)**2),v) for v in (-wd*.8,-wd*.4,0,wd*.4,wd*.8)])
    hole=p.L(); e=ImageDraw.Draw(hole); [e.polygon(P(q),fill=255) for q in f+[rough(palm,5,.3,3)]]; hole=hole.filter(ImageFilter.GaussianBlur(5)).point(lambda v:255 if v>127 else 0)
    deep=Image.new('RGB',p.sz,(150,141,124)); dd=ImageDraw.Draw(deep); [dd.ellipse(P([(x-u,y-u*.7),(x+u,y+u*.7)]),fill=mix((150,141,124),c,.25)) for x,y,u,c in [(AIM[0]+g.uniform(-60,60),AIM[1]+g.uniform(-55,55),g.uniform(1,4),g.choice(((110,100,88),(196,188,170)))) for _ in range(260)]]
    if wet: ImageDraw.Draw(hole).polygon(P(rough(ring(*AIM,9.5,22),4,.7,3)),fill=0)                 # what stays dry round the chapel
    if wet: deep=Image.new('RGB',p.sz,(74,134,166)); dd=ImageDraw.Draw(deep); [dd.line(P([(x,y),(x+u,y)]),fill=(126,178,200),width=3) for x,y,u in [(AIM[0]+g.uniform(-60,60),AIM[1]+g.uniform(-55,55),g.uniform(2,6)) for _ in range(130)]]
    wall=ImageChops.subtract(hole,ImageChops.offset(hole,int(1.5*S),int(2.1*S))); p.m.paste(deep,(0,0),hole); p.m.paste((92,82,70),(0,0),wall); p.m.paste((112,102,88),(0,0),ImageChops.multiply(hole,wall.filter(ImageFilter.GaussianBlur(14)).point(lambda v:min(255,int(v*.9)))))
    dd=ImageDraw.Draw(p.m); [dd.line(P(b),fill=(112,102,88) if not(end in('lake','night')) else (58,112,144),width=7,joint='curve') for b in bend]
    rim=ImageChops.subtract(hole,hole.filter(ImageFilter.MinFilter(7))); p.m.paste((206,198,178),(0,0),rim); p.d=ImageDraw.Draw(p.m)
    # ---- the chapel of the Vigil, in the very middle: low, pale, shut against the wind, and lit
    x,y=AIM; p.soft(ring(x,y,11),(232,196,120),16,.55); p.box(x,y,11.4,10.4,0,(188,180,160),.7); p.box(x,y,9,8,0,(222,214,194),2.6,EDGE,4); q=rect(x,y,9,8); [p.line([q[i],(x+(-1.2 if i in(0,3) else 1.2),y)],(150,140,122),5) for i in range(4)]; p.line([(x-1.2,y),(x+1.2,y)],(150,140,122),6)
    for u,v,w_,h_ in((-4.9,0,.8,1.6),(4.9,0,.8,1.6),(0,4.5,2.2,1)): p.box(x+u,y+v,w_,h_,0,(255,214,120),0,(150,110,60),2)
    p.dot(x,y,1.15,(255,224,140),(150,110,60),3,.8); p.dot(x,y,.5,(255,250,226),None)
    # ---- the camp of the sun: a small fort of pale stone, half of it on the ground
    x0,y0=SUN; p.free(x0,y0,27); p.soft(ring(x0,y0,24,14),(170,152,112),16,.8)
    for a,b in WHITE_WALL:      # what still stands of the wall
        l=[(x0+20*math.cos(math.radians(a+(b-a)*i/8)),y0+21*math.sin(math.radians(a+(b-a)*i/8))) for i in range(9)]; p.shade(l+[(u+.1,v+.1) for u,v in l[::-1]],2.4); p.line(l,(70,62,56),30); p.line(l,(196,188,168),21); [p.dot(u,v,.55,(222,214,194),(120,110,96),2) for (u,v),_ in every(l,2.4)]
    for i in range(54): a=g.choice((-27,17,87,159,-106))+g.uniform(-9,9); r=g.uniform(17,26); p.dot(x0+r*math.cos(math.radians(a)),y0+r*1.04*math.sin(math.radians(a)),g.uniform(.4,1.2),g.choice(((196,188,168),(170,162,146))),(110,100,88),2,.6)
    for a,ok in((-55,1),(0,0),(48,1),(128,1),(200,0)):
        x,y=x0+20*math.cos(math.radians(a)),y0+21*math.sin(math.radians(a)); q=ring(x,y,4,8) if ok else ring(x,y,4,8)[:5]+[(x-1,y+1),(x+1,y-.6)]; p.poly(q,(204,196,176),EDGE,4,3 if ok else 1.4); p.poly([(x+(u-x)*.6,y+(v-y)*.6) for u,v in q],(150,140,124),EDGE,2)
    p.box(x0-5,y0-3,11,8.4,.06,(206,198,178),2.4); p.box(x0-5,y0-3,8,5.6,.06,(132,122,108),0); p.poly([(x0-8,y0-5),(x0-3,y0-5.6),(x0-5,y0-1)],(186,140,70),EDGE,2); p.dot(x0+7,y0+2,1.6,(96,84,74),EDGE,4)
    def tent(x,y,t,c,torn):
        w,h=5.2,3.8; q=rect(x,y,w,h,t); z=((q[0][0]+q[3][0])/2,(q[0][1]+q[3][1])/2),((q[1][0]+q[2][0])/2,(q[1][1]+q[2][1])/2); p.free(x,y,3.6)
        if torn: p.poly(q,mix(c,(110,96,76),.5),EDGE,2,.4); p.line([q[0],z[1],q[3]],(104,78,54),6); p.poly([z[0],((q[0][0]+x)/2,(q[0][1]+y)/2),(x,y),((q[3][0]+x)/2+.6,(q[3][1]+y)/2)],mix(c,(70,58,48),.5),None,0)
        else: p.poly(q,c,EDGE,3,1.6); p.poly([q[0],q[1],z[1],z[0]],mix(c,(255,250,235),.3),None,0); p.line(z,(104,78,54),4)
    for x,y,_,i,j in [t for t in TENTS if not t[2]]: tent(x,y,.05,(206,192,150) if (i+j)%3 else GOLD,(i*3+j)%4 in(1,2))
    for x,y,_ in [t for t in FLAGS if not t[2]]: p.line([(x,y),(x,y-5)],(84,62,46),6); p.poly([(x,y-5),(x+3.4,y-4.6),(x+2.2,y-3.4),(x+3,y-2.4),(x,y-2.2)],GOLD,EDGE,2); p.dot(x+1.2,y-3.6,.5,(250,232,170),None)
    # ---- and the camp of ash: a bank of earth with a palisade, burnt and fallen in
    x0,y0=ASH; p.free(x0,y0,26); p.soft(ring(x0,y0,23,14),(120,106,92),16,.9)
    for a0,a1 in BLACK_WALL:
        l=[(x0+(20+1.2*math.sin(a*.2))*math.cos(math.radians(a)),y0+19*math.sin(math.radians(a))) for a in range(a0,a1+1,4)]; p.line(l,(92,76,62),34); p.line([(x0+(u-x0)*.93,y0+(v-y0)*.93) for u,v in l],(124,104,82),10)
        for i,((u,v),t) in enumerate(every(l,1.25)): (i*7+a0)%6 and (p.dot(u,v,.72,(66,54,50),(34,28,28),2,1.8)) or p.line([(u,v),(u+2.6*math.cos(t+1),v+2.6*math.sin(t+1))],(66,54,50),9)
    for a in(184,-84,86): x,y=x0+20*math.cos(math.radians(a)),y0+19*math.sin(math.radians(a)); p.box(x,y,5.6,5.6,math.radians(a),(84,68,58),3); [p.line([(x-2.2,y-2+i*1.3),(x+2.2,y-2+i*1.3)],(54,42,38),3) for i in range(4)]
    p.poly([(x0-2,y0-7),(x0+7,y0-5),(x0+8,y0+3),(x0+1,y0+6),(x0-5,y0+1)],(70,58,64),EDGE,4,2.4); p.line([(x0-2,y0-7),(x0+2,y0),(x0+8,y0+3)],(104,86,92),5); p.line([(x0+7,y0-5),(x0+2,y0),(x0+1,y0+6)],(104,86,92),5); p.dot(x0-9,y0+6,2,(66,58,56),EDGE,4,.6); p.dot(x0-9,y0+6,1.1,(150,138,130),None)
    for x,y,_,i,j in [t for t in TENTS if t[2]]: tent(x,y,-.06,BLACK if (i+j)%3 else RUST,(i+j*2)%4 in(0,3))
    for x,y,_ in [t for t in FLAGS if t[2]]: p.line([(x,y),(x,y-5)],(44,36,34),6); p.poly([(x,y-5),(x+3.4,y-4.4),(x+2,y-3.5),(x+3.2,y-2.2),(x,y-2.2)],BLACK,(24,20,22),2); p.dot(x+1.3,y-3.6,.5,(206,196,190),None)
    # engines and trenches, on both sides, and every one of them faces the middle
    for a,r,c in ENGINES:
        x,y=to(a,r); t=math.atan2(AIM[1]-y,AIM[0]-x); p.free(x,y,4); w=(128,96,68) if not c else (78,64,58); p.box(x,y,6,2.8,t,w,1.6); p.line([(x-2.6*math.cos(t),y-2.6*math.sin(t)),(x+4.6*math.cos(t),y+4.6*math.sin(t))],mix(w,(20,16,14),.4),9); [p.dot(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t),.9,mix(w,(20,16,14),.3),EDGE,3) for u in(-1.9,1.9) for v in(-1.9,1.9)]
    for a0,a1,r in((214,233,101),(236,258,101),(282,304,101),(307,330,101),(30,52,100),(55,78,100),(102,127,103),(130,152,101)): l=[to(a+(a1-a0)*0,r+1.1*(i%2)) for i,a in enumerate(range(a0,a1+1,3))]; p.d.line(P(l),fill=(150,128,92),width=30,joint='curve'); p.d.line(P(l),fill=(82,66,52),width=15,joint='curve'); p.k.line(l,fill=255,width=5)
    # between the two, on the track: one hospital, with the beds of both, and one table with two chairs
    x,y=44,172; p.free(x,y,13); p.box(x,y,21,9.5,0,(216,206,182),2); [p.box(x-8+i*4,y-2,2,3.4,0,(WHITE,BLACK)[i%2],0,EDGE,2) for i in range(5)]; [p.box(x-8+i*4,y+2.3,2,3.4,0,(BLACK,WHITE)[i%2],0,EDGE,2) for i in range(5)]; p.poly([(x-10.5,y-4.8),(x-3,y-4.8),(x-6,y-1),(x-10.5,y+1)],(180,166,140),EDGE,3); p.poly([(x+10.5,y+4.8),(x+4,y+4.8),(x+8,y),(x+10.5,y-1)],(180,166,140),EDGE,3)
    x,y=46,195; p.free(x,y,6); p.poly([(x-4.4,y-3),(x+4,y-3.6),(x+4.6,y+3),(x-4,y+3.4)],(150,120,84),EDGE,3,1.4); p.box(x,y,3.8,2,0,(176,134,88),0); p.box(x-2.9,y,1,1.2,0,GOLD,0); p.box(x+2.9,y,1,1.2,0,BLACK,0); p.box(x,y+2.1,1.5,.8,0,(222,214,194),0)                      # and a plain stool, for a third
    for i in range(9):                                                     # the graves, white and black by turns
        for j in range(4): x,y=31+i*3.1,211+j*3.8; p.box(x,y,1.2,.9,0,(224,218,202) if (i+j)%2 else (74,68,72),.9,EDGE,2)
    p.box(31+4*3.1,211+1*3.8,1.9,1.5,0,(232,206,142),1.1,EDGE,3); p.poly([(43,215.3),(43.4,213.7),(43.9,215.3)],(200,96,40),None,0)          # one with a flame cut in it
    p.k.rectangle([28,207,60,228],fill=255)
    # craters, shields, wheels
    def junk(x,y,r):
        if math.dist((x,y),AIM)>122: return
        k=r.random()
        if k<.16: u=r.uniform(1.4,3); p.d.ellipse(P([(x-u,y-u*.8),(x+u,y+u*.8)]),fill=(122,106,80)); p.d.ellipse(P([(x-u*.7,y-u*.5),(x+u*.7,y+u*.62)]),fill=(92,78,62)); p.free(x,y,u)
        elif k<.55: c=r.choice((GOLD,WHITE) if y<AIM[1] else (BLACK,RUST)); p.dot(x,y,.8,c,EDGE,2,.5)
        elif k<.8: t=r.uniform(0,3); p.line([(x-1.5*math.cos(t),y-1.5*math.sin(t)),(x+1.5*math.cos(t),y+1.5*math.sin(t))],(96,76,58),4)
        else: p.then(lambda d:d.ellipse(P([(x-1.1,y-1.1),(x+1.1,y+1.1)]),outline=(92,70,52),width=4)); p.line([(x-1.1,y),(x+1.1,y)],(92,70,52),3)
    p.scatter(950,7,junk)
    # ---- the farm that gains ground, its fields, the bridge and the field of the travellers
    gone=end in('hole','lied','told'); wild=end in('lied','told')
    FI=[(198,186,20,13,.06,1),(200,203,18,12,.1,1),(178,196,15,11,-.08,quiet)]+([(*to(a,80),24,15,.1*math.sin(a),1) for a in(220,246,270,294,318,40,64,90,115,141)] if quiet else [])
    if wet: FI=[f for f in FI if f[0] not in(178,198)]
    if end=='lake': FI=FI+[(178,210,18,11,.1,1),(236,200,16,16,.05,1),(176,226,20,13,.1,1)]
    for x,y,w,h,t,ok in FI:
        if wild: p.soft(rect(x,y,w,h,t),(150,146,88),9,.8); [p.dot(x+g.uniform(-w/2,w/2),y+g.uniform(-h/2,h/2),g.uniform(.3,.7),(122,134,70),(90,100,54),2) for _ in range(16)]; continue
        if end=='hole' and math.dist((x,y),(212,192))<36: continue
        p.free(x,y,w*.62); q=rect(x,y,w,h,t); p.poly(q,(214,182,92) if ok else (132,108,74),(122,104,58),4); [p.line([(x+u*math.cos(t)-(-h/2+.8)*math.sin(t),y+u*math.sin(t)+(-h/2+.8)*math.cos(t)),(x+u*math.cos(t)-(h/2-.8)*math.sin(t),y+u*math.sin(t)+(h/2-.8)*math.cos(t))],(184,150,68) if ok else (106,84,58),3) for u in [-w/2+1+i*1.8 for i in range(int((w-1)/1.8))]]
    if not gone: p.house(216,186,8,5.4,.1); p.house(217,194,5,4,.1,(124,96,70))
    if end=='lied': p.poly(rect(216,186,8,5.4,.1),(146,126,98),EDGE,4,1); p.box(214,185,3.4,2.4,.1,(150,74,56),.6); p.line([(213,188),(219,185)],(96,70,50),7); p.poly(rect(217,194,5,4,.1),(124,110,86),EDGE,3,.6)
    if end=='told':
        p.poly(rect(216,188,11,13,.1),(74,64,56),None,0); [p.line([(212+i*2.2,184+i),(214+i*2.2,190+i*.6)],(44,36,34),8) for i in range(4)]
        for i in range(30): a=i*12; p.dot(212+17*math.cos(math.radians(a)),190+13*math.sin(math.radians(a)),.55,(104,82,62),EDGE,2,1)
        for x,c in((200,GOLD),(224,BLACK)): p.line([(x,181),(x,175)],(70,54,44),6); p.poly([(x,175),(x+3.6,175.6),(x+2.2,176.8),(x+3.2,178),(x,178)],c,EDGE,2)
    if end=='hole':
        q=rough(C.oval(211,191,19,15,.2,30),9,.9,3); p.free(211,191,22); p.soft(ring(211,191,23),(118,98,74),12,.8); p.poly(q,(66,54,48),(206,190,160),5); p.poly([(211+(x-211)*.84,193+(y-191)*.8) for x,y in q],(38,30,30),None,0); p.poly([(211+(x-211)*.55,195+(y-191)*.5) for x,y in q],(20,15,18),None,0)
        p.poly(rect(197,181,4,3,.7),(150,74,56),EDGE,3); p.line([(199,203),(203,199)],(120,92,66),8); p.line([(220,203),(224,199)],(120,92,66),7)
    p.box(202.5,349,4,7.4,.5,(150,118,82),1); [p.line([(200.4+i*.9,352.6-i*1.6),(203.6+i*.9,354.2-i*1.6)],(106,80,56),3) for i in range(5)]
    p.soft(rect(226,372,42,9,-.05),(188,170,124),7); p.k.rectangle([200,364,250,380],fill=255); [p.box(210+i*8,372.8-i*.4,5,2.6,-.05,(WHITE,RUST,(70,118,120),GOLD,WHITE)[i],1) for i in(0,1,4)]; p.dot(228,377.6,.9,(96,86,78),EDGE,4)
    p.way([(206,352),(214,362),(220,370)],1.6,(190,162,116))
    # woods: toward El Alto, and thin everywhere but where they fought
    def wood(x,y,r):
        k=min(1,max(0,(x-165)/50))*min(1,max(0,(150-y)/90))*.8+min(1,max(0,(x-222)/24))*.55+(y<12)*.3+min(1,max(0,(y-372)/20))*.16+.06*(x<60)+.03
        if math.dist((x,y),AIM)<118 and not quiet: k*=.12
        if r.random()<k: p.tree(x,y,r.uniform(1.1,2.1),r.choice(((84,112,56),(70,100,54),(104,126,62))))
        elif r.random()<.14: p.dot(x,y,r.uniform(.3,.8),r.choice(((140,140,72),(154,148,128),(122,132,66))),(96,92,64),2)
    p.scatter(1900,11,wood); p.dot(9.5,336,2.2,(96,146,168),(110,104,92),6)
    return p.done()
def lookout(size=(1900,900)):                                              # the same ground from the last mill, by day and by night: the marks light up
    import numpy as np
    w,h=size; m=draw(); hor=int(h*.2); FAR=3.5; Y1=352; HALF=62; r=random.Random(3); dk=ImageChops.multiply(m,Image.new('RGB',m.size,(66,80,136))); gl=Image.new('RGB',m.size); e=ImageDraw.Draw(gl)
    C=dict(fire=(255,120,30),sand=(226,186,104),ice=(120,200,255),bolt=(255,224,90),wind=(170,235,200),earth=(200,136,74),blades=(190,205,235),thorns=(130,200,70),water=(60,150,230),steam=(210,214,220))
    for n,a,r0,r1 in SPELLS: e.polygon(P([to(a-2,r0),to(a+2,r0),to(a+7,r1+2),to(a-7,r1+2)]),fill=C[n])
    e.polygon(P([to(a,33) for a in range(0,360,12)]),fill=(70,76,104)); [e.line(P([AIM,to(a,r)]),fill=(70,76,104),width=int(k*2*S)) for a,r,k in FINGERS]
    dk=ImageChops.screen(dk,gl.filter(ImageFilter.GaussianBlur(30)).point(lambda v:int(v*.9)))
    zz=lambda y:1+(1-y/Y1)*(FAR-1)
    def at(x,y,up=0): z=zz(y); k=w/2/(HALF*z); return w/2+(x-AIM[0])*k,hor+(h-hor)/z-up*k*1.25
    def lay(im,top,bot):
        o=Image.new('RGB',(w,h)); d=ImageDraw.Draw(o); end=hor+int((h-hor)/FAR); [d.line([0,y,w,y],fill=mix(top,bot,y/end)) for y in range(end)]; out=np.asarray(o).copy(); src=np.asarray(im); X=np.arange(w)
        for i in range(end,h):
            z=(h-hor)/(i-hor); y=(1-(z-1)/(FAR-1))*Y1; sx=(AIM[0]+(X-w/2)/(w/2)*HALF*z)*S; n=im.width-1; sx=np.where(sx>n,2*n-sx,np.maximum(sx,4*S+np.abs(sx)%24)).clip(0,n).astype(int); f=max(0,(z-1)/(FAR-1))*.34; out[i]=src[int(max(0,min(im.height-1,y*S)))][sx]*(1-f)+np.asarray(bot)*f
        return Image.fromarray(out.astype('uint8')),end
    res=[]
    for night in(0,1):
        o,end=lay(dk if night else m,(12,16,42) if night else (136,178,206),(56,62,104) if night else (214,214,186)); d=ImageDraw.Draw(o); N=lambda c:tuple(int(a*b/255) for a,b in zip(c,(74,86,140))) if night else c; O=(20,18,30) if night else EDGE
        if night: [d.ellipse([x,y,x+s,y+s],fill=(232,232,240)) for x,y,s in [(r.uniform(0,w),r.uniform(0,end-80),r.choice((2,2,3,4))) for _ in range(160)]]
        d.polygon([(0,end+2)]+[(x,end-20-38*abs(math.sin(x*.0052+1))-14*math.sin(x*.019)) for x in range(0,w+20,20)]+[(w,end+2)],fill=(32,38,70) if night else (146,162,158)); T=[]
        add=lambda y,f:T.append((y,f)); pol=lambda q,c,lw=3:(d.polygon(q,fill=c),d.line(q+q[:1],fill=O,width=lw,joint='curve'))
        def tower(x,y,rr,hh,c,cut): a,b=at(x-rr,y),at(x+rr,y); u,v=at(x-rr,y,hh),at(x+rr,y,hh-cut); pol([a,u,((u[0]+v[0])/2,(u[1]+v[1])/2+(6 if cut else 0)),v,b],N(c)); d.polygon([b,v,((u[0]+v[0])/2+4,(u[1]+v[1])/2+(6 if cut else 0)),((a[0]+b[0])/2+4,a[1])],fill=N(mix(c,(50,40,40),.3)))
        for a0,a1 in(*WHITE_WALL,):                                                 # the white fort
            l=[(SUN[0]+20*math.cos(math.radians(a0+(a1-a0)*i/5)),SUN[1]+21*math.sin(math.radians(a0+(a1-a0)*i/5))) for i in range(6)]; H_=[r.uniform(3,5.6) for _ in l]
            for i in range(5): add((l[i][1]+l[i+1][1])/2,lambda i=i,l=l,H_=H_:pol([at(*l[i]),at(*l[i],H_[i]),at(*l[i+1],H_[i+1]),at(*l[i+1])],N((206,198,178))))
        for a,ok in((-55,1),(0,0),(48,1),(128,1),(200,0)): x,y=SUN[0]+20*math.cos(math.radians(a)),SUN[1]+21*math.sin(math.radians(a)); add(y+1,lambda x=x,y=y,ok=ok:tower(x,y,3.4,10 if ok else 4.6,(214,206,186),2.4 if ok else 3))
        add(SUN[1]-2,lambda:tower(SUN[0]-5,SUN[1]-2,5.5,7.5,(206,198,178),3.4))
        for a0,a1 in BLACK_WALL:                                                         # the black palisade
            for a in range(a0,a1,4): x,y=ASH[0]+20*math.cos(math.radians(a)),ASH[1]+19*math.sin(math.radians(a)); hh=r.uniform(2.2,5.4); add(y,lambda x=x,y=y,hh=hh:pol([at(x-.8,y),at(x-.8,y,hh),at(x,y,hh+.9),at(x+.8,y,hh),at(x+.8,y)],N((72,58,54)),2))
        for a in(184,-84,86): x,y=ASH[0]+20*math.cos(math.radians(a)),ASH[1]+19*math.sin(math.radians(a)); add(y+1,lambda x=x,y=y:([d.line([at(x+u,y),at(x+u*.8,y,7)],fill=N((66,52,48)),width=7) for u in(-2.4,2.4)],pol([at(x-3.4,y,7),at(x-3,y,9.6),at(x+2.4,y,9),at(x+3.4,y,6.6)],N((92,74,64)))))
        for y in range(74,352,14): k=at(3+4*math.sin(y*.05),y); v=[at(3-i*9,y,min(26,i*3.4)*(.8+.35*math.sin(i*1.7+y*.3))) for i in range(1,26)]; add(y-8,lambda k=k,v=v,y=y:(d.polygon([k]+v+[(v[-1][0],k[1])],fill=N(mix((126,120,110),(150,160,156),1-y/360))),d.line([k]+v,fill=O,width=3)))
        add(ASH[1],lambda:pol([at(ASH[0]+u,ASH[1],v) for u,v in((-8,0),(-5,4),(0,8.5),(5,3.6),(9,0))],N((78,64,72))))
        tc=[(x,y,((214,200,158) if (i+j)%3 else GOLD) if not b else (84,72,78) if (i+j)%3 else RUST,(i*3+j)%4 in(1,2) if not b else (i+j*2)%4 in(0,3)) for x,y,b,i,j in TENTS]
        for x,y,c,torn in tc: add(y,lambda x=x,y=y,c=c,torn=torn:pol([at(x-2.6,y),at(x-.3,y,1.4 if torn else 3.6),at(x+2.6,y)],N(c)) if torn else (pol([at(x-2.6,y),at(x-.6,y,3.8),at(x+.9,y,3.8),at(x+2.6,y)],N(c)),d.polygon([at(x-.5,y),at(x,y,2.4),at(x+.7,y)],fill=N((70,54,46)))))
        for x,y,c in [(x,y,BLACK if b else GOLD) for x,y,b in FLAGS]: add(y,lambda x=x,y=y,c=c:(d.line([at(x,y),at(x,y,11)],fill=N((80,60,46)),width=5),pol([at(x,y,11),at(x+4.4,y,10.2),at(x+2.8,y,9),at(x+4.2,y,7.4),at(x,y,7.8)],N(c),2)))
        for a,rr,_ in ENGINES: x,y=to(a,rr); s_=1 if x<AIM[0] else -1; add(y,lambda x=x,y=y,s_=s_:(pol([at(x-3,y,.8),at(x-3,y,2),at(x+3,y,2),at(x+3,y,.8)],N((116,88,66))),d.line([at(x-2.4*s_,y,1.6),at(x+3.4*s_,y,6.2)],fill=N((92,68,52)),width=8),[d.ellipse([at(x+u,y)[0]-9,at(x+u,y)[1]-14,at(x+u,y)[0]+9,at(x+u,y)[1]+4],fill=N((84,62,50)),outline=O,width=3) for u in(-2,2)]))
        add(176,lambda:(pol([at(33.5,176),at(35,176,4),at(44,176,5),at(53,176,4),at(54.5,176)],N((224,214,190))),))
        def chapel():
            x,y=AIM; y+=4; Z=(lambda c:mix(N(c),(226,190,130),.35)) if night else N
            pol([at(x-5,y),at(x-5,y,3),at(x+5,y,3),at(x+5,y)],Z((222,214,194)),4); pol([at(x-5.8,y,2.9),at(x-2,y-3,4.3),at(x+2,y-3,4.3),at(x+5.8,y,2.9)],Z((168,158,140)),4)
            a,b=at(x-1.1,y),at(x+1.1,y,2.5); d.polygon([(a[0],a[1]),(a[0],(a[1]+b[1])/2),((a[0]+b[0])/2,b[1]),(b[0],(a[1]+b[1])/2),(b[0],a[1])],fill=(255,222,130),outline=O,width=3); [d.line([at(x+u,y,.9),at(x+u,y,2.2)],fill=(255,214,120),width=5) for u in(-3.2,3.2)]
        add(AIM[1]+4,chapel)
        for n,a,r0,r1 in SPELLS:                                                                                     # the spells, standing, lit from within once it is dark
            c=C[n]; K=(lambda q:q) if night else N
            for i in range(54 if n in('fire','sand','blades','water') else 25 if n=='ice' else 0):
                t=r.random(); x,y=to(a+r.uniform(-6.5,6.5)*(.4+.6*t),r0+(r1-r0)*t) if n!='ice' else to(a-5.4+(i%5)*2.7,r0+5+(i//5)*6.4)
                if 'fire' in n: u=r.uniform(2,5); add(y,lambda x=x,y=y,u=u:(d.polygon([at(x-u*.35,y),at(x-u*.1,y,u),at(x+u*.05,y,u*.7),at(x+u*.2,y,u*.85),at(x+u*.35,y)],fill=(240,136,42)),d.polygon([at(x-u*.15,y),at(x,y,u*.55),at(x+u*.16,y)],fill=(255,228,130))))
                elif n=='sand': u=r.uniform(.3,3.4); add(y,lambda x=x,y=y,u=u:d.line([at(x,y,u),at(x+(AIM[0]-x)*.05,y-2.6,u+.3)],fill=(250,226,160) if not night else (236,200,130),width=4))
                elif n=='ice': add(y,lambda x=x,y=y:(pol([at(x-.9,y),at(x-.7,y,2.6),at(x,y,3.5),at(x+.7,y,2.6),at(x+.9,y)],(150,206,232) if night else (176,214,230),2),d.line([at(x+.4,y,1.8),at(x+3.4,y,2.6)],fill=(214,238,248),width=3)))
                elif n=='blades': u=r.uniform(3,6); add(y,lambda x=x,y=y,u=u:pol([at(x-.5,y),at(x-u*.5,y,u),at(x+.5,y)],(150,162,186) if night else (196,204,212),2))
                else: u=r.uniform(1,5.5); add(y,lambda x=x,y=y,u=u:d.ellipse([at(x,y,u)[0]-6,at(x,y,u)[1]-7,at(x,y,u)[0]+6,at(x,y,u)[1]+6],fill=(96,176,216),outline=(36,92,140),width=2))
            if n=='bolt': q=[to(a,r0),to(a,r0),to(a+4,70),to(a-3,80),to(a+4,90)]; z=[at(*q[0]),at(*q[1],5),at(*q[2],12),at(*q[3],13),at(*q[4],27)]; add(q[0][1],lambda z=z:(d.line(z,fill=(250,214,80),width=17,joint='curve'),d.line(z,fill=(255,253,228),width=7,joint='curve')))
            if n=='wind':
                for rr in(r0+4,r0+17,r0+32): x,y=to(a,rr); add(y,lambda x=x,y=y:[d.arc([at(x-.8-i*.42,y)[0],at(x,y,i*1.7)[1]-8,at(x+.8+i*.42,y)[0],at(x,y,i*1.7)[1]+8],10,330,fill=(176,226,206) if night else (238,246,236),width=4) for i in range(7)])
            if n=='sand':
                for rr in range(r0+4,r1,6): l=[to(a+b*(.5+.75*(rr-r0)/(r1-r0)),rr) for b in range(-5,6)]; add(l[5][1],lambda l=l,rr=rr:pol([at(*q) for q in l]+[at(q[0],q[1],.25+1.5*max(0,math.cos((b-5)*.3))*(.75+.25*math.sin(b*2.1+rr))) for b,q in reversed(list(enumerate(l)))],(214,178,108) if not night else (168,134,84),2))
            if n=='earth':
                for i in range(4): rr=r1-i*9; l=[to(a+b*1.3,rr) for b in range(-5,6)]; add(l[5][1],lambda l=l,i=i:(pol([at(*q) for q in l]+[at(q[0]+2.4,q[1],6.4-i*.8-abs(b-5)*.34) for b,q in reversed(list(enumerate(l)))],N((150,112,76)) if not night else (104,74,62))))
            if n=='thorns':
                for b in(-6,-2.5,1,4.5): l=[to(a+b+2*math.sin(i*1.5+b),r1-(r1-r0)*i/12) for i in range(13)]; add(l[6][1],lambda l=l,b=b:(d.line([at(*q,2.4*abs(math.sin(i*.9+b))) for i,q in enumerate(l)],fill=(40,50,32) if night else (62,70,40),width=10,joint='curve'),d.line([at(*q,2.4*abs(math.sin(i*.9+b))) for i,q in enumerate(l)],fill=(106,150,66),width=5,joint='curve')))
        for _,f in sorted(T,key=lambda t:t[0]): f()
        x,y=to(219,82); q=Image.new('L',(w,h)); e=ImageDraw.Draw(q); [e.ellipse([at(x+u,y,v)[0]-34,at(x+u,y,v)[1]-22,at(x+u,y,v)[0]+34,at(x+u,y,v)[1]+22],fill=215) for u,v in((-5,1),(0,3),(5,2),(2,6),(-3,5))]; o.paste((168,176,204) if night else (244,244,240),(0,0),q.filter(ImageFilter.GaussianBlur(13)))
        if night:
            q=Image.new('RGB',(w,h)); e=ImageDraw.Draw(q)
            for n,a,r0,r1 in SPELLS: e.polygon([at(*to(a-3,r0)),at(*to(a-7,r1)),at(*to(a-7,r1),4),at(*to(a+7,r1),4),at(*to(a+7,r1)),at(*to(a+3,r0))],fill=C[n])
            a_=at(AIM[0],AIM[1]+4,3); e.ellipse([a_[0]-90,a_[1]-60,a_[0]+90,a_[1]+60],fill=(255,186,84)); o=ImageChops.screen(o,q.filter(ImageFilter.GaussianBlur(26)).point(lambda v:int(v*.62)))
        d=ImageDraw.Draw(o); c,c2=((24,18,24),(60,58,80)) if night else ((122,86,58),(226,212,180)); a=(w-210,h+40); b=(w-20,40); t=math.atan2(b[1]-a[1],b[0]-a[0]); u=(math.sin(t),-math.cos(t)); pt=lambda k,j:(a[0]+(b[0]-a[0])*k-u[0]*j,a[1]+(b[1]-a[1])*k-u[1]*j); d.line([a,b],fill=c,width=22); q=[pt(.2,0),pt(.97,0),pt(.97,120),pt(.2,120)]; d.polygon(q,fill=c2); [d.line([pt(.2+.11*i,0),pt(.2+.11*i,120)],fill=c,width=8) for i in range(8)]; d.line(q+q[:1],fill=c,width=9); res.append(o)
    return res
if __name__=='__main__':
    if CLEAN: draw().save(sys.argv[1]); sys.exit()
    m=draw(); v=m.crop((223*S,0,W*S,188*S)); m.paste(Image.blend(v,Image.new('RGB',v.size,(252,244,228)),.62),(223*S,0)); ImageDraw.Draw(m).line(P([(223,0),(223,188),(250,188)]),fill=(66,48,38),width=5)
    im=sheet(m,'El campo de batalla',((104,104),(116,290),(131,214),(37,236),(97,132),(114,122),(55,202),(58,180),(64,211),(78,278),(190,218),(208,340),(226,362),(147,20),(207,70),(127,190)),
      ((236.5,90,'El Alto','mm'),(82,395,'A los molinos','lm'),(247,345,'Al camino de la piedra','rm'),(4,56,'Al paso del río','lm')),
      (('El fuerte blanco','De la Orden, al norte, con el río a la espalda'),('La empalizada negra','Del Círculo, al sur, con el arroyo detrás'),('El redondel','No crece nada. De él salen cuatro zanjas'),('El fuego que aún arde','Los diez elementos están, uno cada uno'),('Los soldados de hielo','No se derriten, y no están vivos'),('El rayo clavado','Cayó y se quedó'),('Una mesa, dos sillas y un banco','Aquí se sentaban los que mandaban'),('El hospital','Camas de los dos bandos, mezcladas'),('Las tumbas','Blancas y negras. Una lleva una llama'),('La ola de tierra','Parada a medio caer'),('Los campos','Cada hechizo que apagas es tierra que se siembra'),('El puente','El camino da un rodeo para no pasar por medio'),('El campo de los viajeros','Al otro lado del arroyo'),('El puente cortado','Por él vino la Orden. Lo cortó ella misma'),('La acequia de Torunn','Trae agua del río a la granja'),('La capilla de la Vela','Dentro, una vela que arde sola')),
      ((60,120),(190,150),(150,256),(170,300),(40,250),(204,90),(60,340),(214,250)),980,gap=131)
    d=ImageDraw.Draw(im); X=X0+W*S+70; Y=Y0+2260; q=draw(True).resize((int(W*3),int(H*2.1)),Image.LANCZOS) if 0 else None
    for i,t in enumerate(('A primera vista, dos ejércitos uno enfrente del otro.','Pero los muros, las máquinas y las trincheras','de los dos miran al mismo sitio: al medio.','Y a un lado, lo que no cuadra con una guerra:','un camino de un campamento al otro, un solo','hospital, una sola mesa y las tumbas juntas.','Andando solo ves zanjas. La forma del medio','se ve desde lo alto.')): d.text((X,Y+i*54),t,font=F(31),fill=INK if i%3==0 else (96,80,66))
    Y=Y0+H*S+50; q=draw(True); q=q.resize((int(W*3.6),int(H*2.25)),Image.LANCZOS) if 0 else q.resize((560,896),Image.LANCZOS); im.paste(q,(X0,Y+56)); d.rectangle([X0,Y+56,X0+q.width,Y+56+q.height],outline=(66,48,38),width=5); d.text((X0,Y),'Cuando los has apagado todos',font=F(36),fill=INK)
    for k,(t,b) in enumerate((('El medio, de cerca',(50,138,182,254)),('Lo que comparten',(14,144,96,232)))): c=im.crop((X0+b[0]*S,Y0+b[1]*S,X0+b[2]*S,Y0+b[3]*S)); c=c.resize((int(c.width*896/c.height),896),Image.LANCZOS); x=X0+620+k*1090; im.paste(c,(x,Y+56)); d.rectangle([x,Y+56,x+c.width,Y+952],outline=(66,48,38),width=5); d.text((x,Y),t,font=F(36),fill=INK)
    im.save(sys.argv[1],quality=88); print(im.size)
    if len(sys.argv)>2:
        a,b=lookout(); w,h=a.size; o=Image.new('RGB',(w+80,2*h+330),(252,244,228)); d=ImageDraw.Draw(o); d.text((40,16),'Desde el último molino',font=F(50),fill=INK)
        for i,(q,t) in enumerate(((a,'De día: una batalla entre dos torres'),(b,'De noche: todo apunta al medio, y en el medio hay una luz'))): y=100+i*(h+110); d.text((40,y),t,font=F(36),fill=INK); o.paste(q,(40,y+54)); d.rectangle([40,y+54,40+w,y+54+h],outline=(66,48,38),width=6)
        o.save(sys.argv[2],quality=88); print(o.size)
