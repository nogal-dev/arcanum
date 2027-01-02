"""The battlefield of the western plains: python tools/planos/zonas/batalla.py <plan.jpg> [from the last mill.jpg]   (CLEAN=1: no numbers, labels or frame)
Two camps that seem to face each other. Every spell that is still going points at AIM, in the middle, and none goes past it."""
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from trazos import *
import carretera as C
CLEAN=os.environ.get('CLEAN'); W,H=250,214; AIM=(118,94); SUN=(38,88); ASH=(198,92)
GOLD,WHITE,BLACK,RUST=(214,166,62),(214,206,186),(62,54,58),(150,62,46)
ROAD=[(77,218),(92,207),(124,200),(160,196),(188,184),(202,163),(220,130),(231,88),(236,42),(239.6,-4)]; OLD=[(77,216),(84,190),(100,150),(118,94),(150,60),(196,26),(239,-2)]
STREAM=[(9,150),(30,158),(56,172),(92,180),(132,176),(170,162),(203,162),(228,166),(254,168)]
def to(a,r):                                                               # a point r squares from the middle, at angle a (degrees)
    t=math.radians(a); return AIM[0]+r*math.cos(t),AIM[1]+r*.9*math.sin(t)
SPELLS=[('fire',188,20,52),('ice',160,22,54),('bolt',214,20,50),('wind',236,24,58),('earth',133,24,56),('fire2',-8,20,50),('blades',20,22,54),('thorns',-34,22,52),('water',46,22,50),('steam',-58,24,50)]
def ground(u,v):
    a=mix((160,162,94),(150,163,92),u); b=mix((172,160,92),(138,142,84),u); return mix(a,b,v)
def draw(quiet=False):
    p=Plano(W,H,ground,((134,142,80),(186,176,108),(150,134,90),(124,146,80)),5); g=random.Random(4)
    if quiet: p.soft([to(a,64) for a in range(0,360,20)],(142,164,86),60,.8)
    else: p.soft([to(a,62+6*math.sin(a)) for a in range(0,360,20)],(132,118,88),60,.9)
    p.way(STREAM,4.6,(70,110,132)); p.way(STREAM,3.2,(96,146,168)); p.way(OLD,2.2,(176,156,116),1,lambda t:.25 if .24<t<.6 else .7); p.way(ROAD,2.4,(190,162,116))
    p.way([(46,64),(70,44),(100,37),(118,38.5),(140,38),(170,48),(190,66)],1.8,(180,160,118),1,lambda t:.75)                                     # the track that joins both camps
    C.W,C.H=W,H; C.rock(p,[(0,20),(9,40),(5,70),(11,100),(6,126),(13,146),(7,170),(12,196),(4,214)],[(-6,214),(-6,20)],(112,108,98),3)
    C.rock(p,[(184,220),(192,207),(206,203),(222,205),(238,201),(256,204)],[(256,220)],(112,108,98),8)
    p.free(*AIM,15)
    # ---- what each spell left, from its caster to just short of the middle
    for n,a,r0,r1 in SPELLS:
        q=[to(a-3.2,r0),to(a+3.2,r0),to(a+8,r1),to(a-8,r1)]; pts=[to(a+g.uniform(-7,7)*(.4+.6*t),r0+(r1-r0)*t) for t in [g.random() for _ in range(46)]]; p.k.polygon([to(a-7,r0-3),to(a+7,r0-3),to(a+11,r1+3),to(a-11,r1+3)],fill=255); al=.35 if quiet else 1; z=sorted(pts,key=lambda c:c[1]); up=math.radians(a)+math.pi
        if quiet: p.soft(q,(150,146,84),9,.6); continue
        if n in('fire','fire2'):
            p.soft(q,(58,44,38),9); p.soft([to(a-2.4,r0+1),to(a+2.4,r0+1),to(a+6,r1-3),to(a-6,r1-3)],(196,82,34),9,.8)
            for x,y in z: u=g.uniform(1.1,2.3); p.poly([(x-u*.6,y),(x-u*.35,y-u),(x,y-u*1.9),(x+u*.4,y-u*.9),(x+u*.6,y)],(238,140,46),(170,62,28),2); p.poly([(x-u*.25,y),(x,y-u),(x+u*.25,y)],(255,226,130),None,0)
        elif n=='ice':
            p.soft(q,(214,232,240),9)
            for i in range(5):
                for j in range(4): x,y=to(a-5+j*3.4,r0+5+i*6); p.box(x,y,2.1,2.5,0,(168,208,226),1.6,(92,136,162)); p.dot(x,y-.2,.65,(226,242,248),(92,136,162),2); p.line([(x,y),(x+2.6*math.cos(up),y+2.6*math.sin(up))],(92,136,162),4)   # each with its spear toward the middle
        elif n=='bolt':
            p.soft(q,(96,86,92),9); c=[to(a,r1-4),to(a+5,40),to(a-4,34),to(a+4,28),to(a-2,24),to(a,r0)]; p.line(c,(250,222,96),22); p.line(c,(255,252,222),9); [p.line([c[i],(c[i][0]+g.uniform(-5,5),c[i][1]+g.uniform(-5,5))],(250,222,96),6) for i in(1,2,3,4)]
        elif n=='wind':
            p.soft(q,(190,200,170),9,.7)
            for r in(r0+4,r0+15,r0+28): x,y=to(a,r); w=2.6+(r-r0)*.07; [p.then(lambda d,x=x,y=y,i=i,w=w:d.arc(P([(x-w*(1-i*.2),y-w*.8*(1-i*.2)),(x+w*(1-i*.2),y+w*.8*(1-i*.2))]),40+i*70,300+i*70,fill=(236,244,232),width=7)) for i in range(4)]
        elif n=='earth':                                                   # a wave of it, stopped as it was about to fall
            for i in range(4): r=r1-i*9; l=[to(a+b*1.3,r+2.5*math.cos(b*.28)) for b in range(-6,7)]; k=[to(a+b*1.3,r-5-i*.7+2.5*math.cos(b*.28)) for b in range(-6,7)]; p.poly(l+k[::-1],mix((132,98,68),(168,130,90),i/3),(84,60,44),4,1.8); p.line(k,(206,172,122),7)
        elif n=='blades':
            p.soft(q,(120,116,112),9,.7)
            for x,y in z[:34]: u=g.uniform(2,3.6); e=(x+u*math.cos(up),y+u*math.sin(up)); o=(.45*math.sin(up),-.45*math.cos(up)); p.poly([(x+o[0],y+o[1]),e,(x-o[0],y-o[1])],(188,196,204),(74,78,88),2,1)
        elif n=='thorns':
            p.soft(q,(84,96,56),9,.8)
            for b in(-5,-1,3,6): l=sm([to(a+b+3*math.sin(i*1.5+b),r1-(r1-r0)*i/6) for i in range(7)],8); p.line(l,(62,70,40),13); p.line(l,(106,124,62),6); [p.line([c,(c[0]+1.5*math.cos(t+1.4),c[1]+1.5*math.sin(t+1.4))],(62,70,40),4) for c,t in every(l,2.6)]
        elif n=='water':                                                   # a whole wave in drops, hanging in the air
            p.soft(q,(118,136,104),9,.8)
            for x,y in z: u=g.uniform(.5,1.7); p.dot(x,y,u,(110,178,204),(54,112,146),3,2.6); p.dot(x-u*.3,y-u*.3,u*.3,(228,246,250),None)
        else: p.soft(q,(228,230,224),26,.95); p.soft([to(a-4,r0+6),to(a+4,r0+6),to(a+6,r1-8),to(a-6,r1-8)],(244,244,238),18,.9)
    # ---- the middle: nothing grows, and nothing that was thrown goes in
    p.soft(ring(*AIM,13.5,24),(176,168,150),7); p.soft(ring(*AIM,10,24),(198,190,172),9)
    for i in range(11): t=i*.571+.2; p.line([(AIM[0]+r*math.cos(t+.1*math.sin(r)),AIM[1]+r*.9*math.sin(t+.1*math.sin(r))) for r in(3,5.5,8,10.5)],(142,132,116),4)
    p.d.ellipse(P([(AIM[0]-2.6,AIM[1]-2.3),(AIM[0]+2.6,AIM[1]+2.3)]),fill=(120,110,100))
    # ---- the camp of the sun: a small fort of pale stone, half of it on the ground
    x0,y0=SUN; p.free(x0,y0,27); p.soft(ring(x0,y0,24,14),(170,152,112),16,.8)
    for a,b,n_ in((-76,-34,3),(-20,8,2),(26,70,3),(104,150,3),(168,236,4)):      # what still stands of the wall
        l=[(x0+20*math.cos(math.radians(a+(b-a)*i/8)),y0+21*math.sin(math.radians(a+(b-a)*i/8))) for i in range(9)]; p.shade(l+[(u+.1,v+.1) for u,v in l[::-1]],2.4); p.line(l,(70,62,56),30); p.line(l,(196,188,168),21); [p.dot(u,v,.55,(222,214,194),(120,110,96),2) for (u,v),_ in every(l,2.4)]
    for i in range(54): a=g.choice((-27,17,87,159,-106))+g.uniform(-9,9); r=g.uniform(17,26); p.dot(x0+r*math.cos(math.radians(a)),y0+r*1.04*math.sin(math.radians(a)),g.uniform(.4,1.2),g.choice(((196,188,168),(170,162,146))),(110,100,88),2,.6)
    for a,ok in((-55,1),(0,0),(48,1),(128,1),(200,0)):
        x,y=x0+20*math.cos(math.radians(a)),y0+21*math.sin(math.radians(a)); q=ring(x,y,4,8) if ok else ring(x,y,4,8)[:5]+[(x-1,y+1),(x+1,y-.6)]; p.poly(q,(204,196,176),EDGE,4,3 if ok else 1.4); p.poly([(x+(u-x)*.6,y+(v-y)*.6) for u,v in q],(150,140,124),EDGE,2)
    p.box(x0-5,y0-3,11,8.4,.06,(206,198,178),2.4); p.box(x0-5,y0-3,8,5.6,.06,(132,122,108),0); p.poly([(x0-8,y0-5),(x0-3,y0-5.6),(x0-5,y0-1)],(186,140,70),EDGE,2); p.dot(x0+7,y0+2,1.6,(96,84,74),EDGE,4)
    TENT=[]
    def tent(x,y,t,c,torn):
        w,h=5.2,3.8; q=rect(x,y,w,h,t); z=((q[0][0]+q[3][0])/2,(q[0][1]+q[3][1])/2),((q[1][0]+q[2][0])/2,(q[1][1]+q[2][1])/2); p.free(x,y,3.6)
        if torn: p.poly(q,mix(c,(110,96,76),.5),EDGE,2,.4); p.line([q[0],z[1],q[3]],(104,78,54),6); p.poly([z[0],((q[0][0]+x)/2,(q[0][1]+y)/2),(x,y),((q[3][0]+x)/2+.6,(q[3][1]+y)/2)],mix(c,(70,58,48),.5),None,0)
        else: p.poly(q,c,EDGE,3,1.6); p.poly([q[0],q[1],z[1],z[0]],mix(c,(255,250,235),.3),None,0); p.line(z,(104,78,54),4)
    for i in range(3):
        for j in range(3): tent(24+i*7.2,117+j*6,.05,(206,192,150) if (i+j)%3 else GOLD,(i*3+j)%4 in(1,2))
    for x,y in((50,110),(60,76),(30,62)): p.line([(x,y),(x,y-5)],(84,62,46),6); p.poly([(x,y-5),(x+3.4,y-4.6),(x+2.2,y-3.4),(x+3,y-2.4),(x,y-2.2)],GOLD,EDGE,2); p.dot(x+1.2,y-3.6,.5,(250,232,170),None)
    # ---- and the camp of ash: a bank of earth with a palisade, burnt and fallen in
    x0,y0=ASH; p.free(x0,y0,26); p.soft(ring(x0,y0,23,14),(120,106,92),16,.9)
    for a0,a1 in((112,176),(190,262),(280,330),(-14,62)):
        l=[(x0+(20+1.2*math.sin(a*.2))*math.cos(math.radians(a)),y0+19*math.sin(math.radians(a))) for a in range(a0,a1+1,4)]; p.line(l,(92,76,62),34); p.line([(x0+(u-x0)*.93,y0+(v-y0)*.93) for u,v in l],(124,104,82),10)
        for i,((u,v),t) in enumerate(every(l,1.25)): (i*7+a0)%6 and (p.dot(u,v,.72,(66,54,50),(34,28,28),2,1.8)) or p.line([(u,v),(u+2.6*math.cos(t+1),v+2.6*math.sin(t+1))],(66,54,50),9)
    for a in(184,-84,86): x,y=x0+20*math.cos(math.radians(a)),y0+19*math.sin(math.radians(a)); p.box(x,y,5.6,5.6,math.radians(a),(84,68,58),3); [p.line([(x-2.2,y-2+i*1.3),(x+2.2,y-2+i*1.3)],(54,42,38),3) for i in range(4)]
    p.poly([(x0-2,y0-7),(x0+7,y0-5),(x0+8,y0+3),(x0+1,y0+6),(x0-5,y0+1)],(70,58,64),EDGE,4,2.4); p.line([(x0-2,y0-7),(x0+2,y0),(x0+8,y0+3)],(104,86,92),5); p.line([(x0+7,y0-5),(x0+2,y0),(x0+1,y0+6)],(104,86,92),5); p.dot(x0-9,y0+6,2,(66,58,56),EDGE,4,.6); p.dot(x0-9,y0+6,1.1,(150,138,130),None)
    for i in range(3):
        for j in range(3): tent(193+i*7,46+j*6,-.06,BLACK if (i+j)%3 else RUST,(i+j*2)%4 in(0,3))
    for x,y in((182,112),(178,72),(214,118)): p.line([(x,y),(x,y-5)],(44,36,34),6); p.poly([(x,y-5),(x+3.4,y-4.4),(x+2,y-3.5),(x+3.2,y-2.2),(x,y-2.2)],BLACK,(24,20,22),2); p.dot(x+1.3,y-3.6,.5,(206,196,190),None)
    # engines and trenches, on both sides, and every one of them faces the middle
    for a,r,c in((176,62,0),(200,63,0),(147,62,0),(8,61,1),(-20,62,1),(34,62,1)):
        x,y=to(a,r); t=math.atan2(AIM[1]-y,AIM[0]-x); p.free(x,y,4); w=(128,96,68) if not c else (78,64,58); p.box(x,y,6,2.8,t,w,1.6); p.line([(x-2.6*math.cos(t),y-2.6*math.sin(t)),(x+4.6*math.cos(t),y+4.6*math.sin(t))],mix(w,(20,16,14),.4),9); [p.dot(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t),.9,mix(w,(20,16,14),.3),EDGE,3) for u in(-1.9,1.9) for v in(-1.9,1.9)]
    for a0,a1,r in((166,204,57),(138,154,60),(-24,-12,57),(0,26,57)): l=[to(a+(a1-a0)*0,r+1.1*(i%2)) for i,a in enumerate(range(a0,a1+1,3))]; p.d.line(P(l),fill=(150,128,92),width=30,joint='curve'); p.d.line(P(l),fill=(82,66,52),width=15,joint='curve'); p.k.line(l,fill=255,width=5)
    # between the two, on the track: one hospital, with the beds of both, and one table with two chairs
    x,y=118,29; p.free(x,y,13); p.box(x,y,21,9.5,0,(216,206,182),2); [p.box(x-8+i*4,y-2,2,3.4,0,(WHITE,BLACK)[i%2],0,EDGE,2) for i in range(5)]; [p.box(x-8+i*4,y+2.3,2,3.4,0,(BLACK,WHITE)[i%2],0,EDGE,2) for i in range(5)]; p.poly([(x-10.5,y-4.8),(x-3,y-4.8),(x-6,y-1),(x-10.5,y+1)],(180,166,140),EDGE,3); p.poly([(x+10.5,y+4.8),(x+4,y+4.8),(x+8,y),(x+10.5,y-1)],(180,166,140),EDGE,3)
    x,y=150,26; p.free(x,y,6); p.poly([(x-4.4,y-3),(x+4,y-3.6),(x+4.6,y+3),(x-4,y+3.4)],(150,120,84),EDGE,3,1.4); p.box(x,y,3.8,2,0,(176,134,88),0); p.box(x-2.9,y,1,1.2,0,GOLD,0); p.box(x+2.9,y,1,1.2,0,BLACK,0)
    for i in range(9):                                                     # the graves, white and black by turns
        for j in range(3): x,y=82+i*3.1,10+j*3.8; p.box(x,y,1.2,.9,0,(224,218,202) if (i+j)%2 else (74,68,72),.9,EDGE,2)
    p.k.rectangle([78,6,112,22],fill=255)
    # craters, shields, wheels
    def junk(x,y,r):
        if math.dist((x,y),AIM)>70: return
        k=r.random()
        if k<.16: u=r.uniform(1.4,3); p.d.ellipse(P([(x-u,y-u*.8),(x+u,y+u*.8)]),fill=(122,106,80)); p.d.ellipse(P([(x-u*.7,y-u*.5),(x+u*.7,y+u*.62)]),fill=(92,78,62)); p.free(x,y,u)
        elif k<.55: c=r.choice((GOLD,WHITE) if x<AIM[0] else (BLACK,RUST)); p.dot(x,y,.8,c,EDGE,2,.5)
        elif k<.8: t=r.uniform(0,3); p.line([(x-1.5*math.cos(t),y-1.5*math.sin(t)),(x+1.5*math.cos(t),y+1.5*math.sin(t))],(96,76,58),4)
        else: p.then(lambda d:d.ellipse(P([(x-1.1,y-1.1),(x+1.1,y+1.1)]),outline=(92,70,52),width=4)); p.line([(x-1.1,y),(x+1.1,y)],(92,70,52),3)
    p.scatter(330,7,junk)
    # ---- the farm that gains ground, its fields, the bridge and the field of the travellers
    FI=[(150,142,20,13,.06,1),(172,143,17,12,.1,1),(127,143,15,11,-.08,quiet)]+([(96,136,22,13,.1,1),(84,58,17,14,.1,1),(156,70,18,14,.2,1),(160,116,18,12,.1,1),(70,120,18,13,-.2,1),(150,98,16,10,0,1)] if quiet else [])
    for x,y,w,h,t,ok in FI:
        p.free(x,y,w*.62); q=rect(x,y,w,h,t); p.poly(q,(214,182,92) if ok else (132,108,74),(122,104,58),4); [p.line([(x+u*math.cos(t)-(-h/2+.8)*math.sin(t),y+u*math.sin(t)+(-h/2+.8)*math.cos(t)),(x+u*math.cos(t)-(h/2-.8)*math.sin(t),y+u*math.sin(t)+(h/2-.8)*math.cos(t))],(184,150,68) if ok else (106,84,58),3) for u in [-w/2+1+i*1.8 for i in range(int((w-1)/1.8))]]
    p.house(188,142,8,5.4,.1); p.house(190,150,5,4,.1,(124,96,70)); p.box(202.5,163,4,7.4,.5,(150,118,82),1); [p.line([(200.4+i*.9,166.6-i*1.6),(203.6+i*.9,168.2-i*1.6)],(106,80,56),3) for i in range(5)]
    p.soft(rect(226,186,42,9,-.05),(188,170,124),7); p.k.rectangle([200,178,250,194],fill=255); [p.box(210+i*8,186.8-i*.4,5,2.6,-.05,(WHITE,RUST,(70,118,120),GOLD,WHITE)[i],1) for i in(0,1,4)]; p.dot(228,191.6,.9,(96,86,78),EDGE,4)
    p.way([(206,166),(214,176),(220,184)],1.6,(190,162,116))
    # woods: toward El Alto, and thin everywhere but where they fought
    def wood(x,y,r):
        k=min(1,max(0,(x-150)/70))*min(1,max(0,(70-y)/50))+min(1,max(0,(x-212)/30))*.55+min(1,max(0,(30-y)/26))*.5+min(1,max(0,(y-186)/20))*.16+.03
        if math.dist((x,y),AIM)<74 and not quiet: k*=.12
        if r.random()<k: p.tree(x,y,r.uniform(1.1,2.1),r.choice(((84,112,56),(70,100,54),(104,126,62))))
        elif r.random()<.14: p.dot(x,y,r.uniform(.3,.8),r.choice(((140,140,72),(154,148,128),(122,132,66))),(96,92,64),2)
    p.scatter(1000,11,wood); p.dot(9.5,150,2.2,(96,146,168),(110,104,92),6)
    return p.done()
def lookout(size=(1900,900)):                                              # the same ground from the last mill, by day and by night: the marks light up
    import numpy as np
    w,h=size; m=draw(); hor=int(h*.24); FAR=3.5; Y1=168; HALF=50; r=random.Random(3); dk=ImageChops.multiply(m,Image.new('RGB',m.size,(66,80,136))); gl=Image.new('RGB',m.size); e=ImageDraw.Draw(gl)
    C=dict(fire=(255,120,30),fire2=(255,120,30),ice=(120,200,255),bolt=(255,224,90),wind=(170,235,200),earth=(200,136,74),blades=(190,205,235),thorns=(130,200,70),water=(60,150,230),steam=(210,214,220))
    for n,a,r0,r1 in SPELLS: e.polygon(P([to(a-2,r0),to(a+2,r0),to(a+7,r1+2),to(a-7,r1+2)]),fill=C[n])
    dk=ImageChops.screen(dk,gl.filter(ImageFilter.GaussianBlur(30)).point(lambda v:int(v*.9)))
    zz=lambda y:1+(1-y/Y1)*(FAR-1)
    def at(x,y,up=0): z=zz(y); k=w/2/(HALF*z); return w/2+(x-AIM[0])*k,hor+(h-hor)/z-up*k*1.25
    def lay(im,top,bot):
        o=Image.new('RGB',(w,h)); d=ImageDraw.Draw(o); end=hor+int((h-hor)/FAR); [d.line([0,y,w,y],fill=mix(top,bot,y/end)) for y in range(end)]; out=np.asarray(o).copy(); src=np.asarray(im); X=np.arange(w)
        for i in range(end,h):
            z=(h-hor)/(i-hor); y=(1-(z-1)/(FAR-1))*Y1; sx=(AIM[0]+(X-w/2)/(w/2)*HALF*z)*S; n=im.width-1; sx=np.abs(sx); sx=np.where(sx>n,2*n-sx,sx).clip(0,n).astype(int); f=max(0,(z-1)/(FAR-1))*.34; out[i]=src[int(max(0,min(im.height-1,y*S)))][sx]*(1-f)+np.asarray(bot)*f
        return Image.fromarray(out.astype('uint8')),end
    res=[]
    for night in(0,1):
        o,end=lay(dk if night else m,(12,16,42) if night else (136,178,206),(56,62,104) if night else (214,214,186)); d=ImageDraw.Draw(o); N=lambda c:tuple(int(a*b/255) for a,b in zip(c,(74,86,140))) if night else c; O=(20,18,30) if night else EDGE
        if night: [d.ellipse([x,y,x+s,y+s],fill=(232,232,240)) for x,y,s in [(r.uniform(0,w),r.uniform(0,end-80),r.choice((2,2,3,4))) for _ in range(160)]]
        d.polygon([(0,end+2)]+[(x,end-20-38*abs(math.sin(x*.0052+1))-14*math.sin(x*.019)) for x in range(0,w+20,20)]+[(w,end+2)],fill=(32,38,70) if night else (146,162,158)); T=[]
        add=lambda y,f:T.append((y,f)); pol=lambda q,c,lw=3:(d.polygon(q,fill=c),d.line(q+q[:1],fill=O,width=lw,joint='curve'))
        def tower(x,y,rr,hh,c,cut): a,b=at(x-rr,y),at(x+rr,y); u,v=at(x-rr,y,hh),at(x+rr,y,hh-cut); pol([a,u,((u[0]+v[0])/2,(u[1]+v[1])/2+(6 if cut else 0)),v,b],N(c)); d.polygon([b,v,((u[0]+v[0])/2+4,(u[1]+v[1])/2+(6 if cut else 0)),((a[0]+b[0])/2+4,a[1])],fill=N(mix(c,(50,40,40),.3)))
        for a0,a1 in((-76,-34),(-20,8),(26,70),(104,150),(168,236)):                                                 # the white fort
            l=[(SUN[0]+20*math.cos(math.radians(a0+(a1-a0)*i/5)),SUN[1]+21*math.sin(math.radians(a0+(a1-a0)*i/5))) for i in range(6)]; H_=[r.uniform(3,5.6) for _ in l]
            for i in range(5): add((l[i][1]+l[i+1][1])/2,lambda i=i,l=l,H_=H_:pol([at(*l[i]),at(*l[i],H_[i]),at(*l[i+1],H_[i+1]),at(*l[i+1])],N((206,198,178))))
        for a,ok in((-55,1),(0,0),(48,1),(128,1),(200,0)): x,y=SUN[0]+20*math.cos(math.radians(a)),SUN[1]+21*math.sin(math.radians(a)); add(y+1,lambda x=x,y=y,ok=ok:tower(x,y,3.4,10 if ok else 4.6,(214,206,186),2.4 if ok else 3))
        add(86,lambda:tower(SUN[0]-5,86,5.5,7.5,(206,198,178),3.4))
        for a0,a1 in((112,176),(190,262),(280,330),(-14,62)):                                                         # the black palisade
            for a in range(a0,a1,4): x,y=ASH[0]+20*math.cos(math.radians(a)),ASH[1]+19*math.sin(math.radians(a)); hh=r.uniform(2.2,5.4); add(y,lambda x=x,y=y,hh=hh:pol([at(x-.8,y),at(x-.8,y,hh),at(x,y,hh+.9),at(x+.8,y,hh),at(x+.8,y)],N((72,58,54)),2))
        for a in(184,-84,86): x,y=ASH[0]+20*math.cos(math.radians(a)),ASH[1]+19*math.sin(math.radians(a)); add(y+1,lambda x=x,y=y:([d.line([at(x+u,y),at(x+u*.8,y,7)],fill=N((66,52,48)),width=7) for u in(-2.4,2.4)],pol([at(x-3.4,y,7),at(x-3,y,9.6),at(x+2.4,y,9),at(x+3.4,y,6.6)],N((92,74,64)))))
        add(ASH[1],lambda:pol([at(190,92),at(193,92,4),at(198,92,8.5),at(203,92,3.6),at(207,92)],N((78,64,72))))
        tc=[(24+i*7.2,117+j*6,(214,200,158) if (i+j)%3 else GOLD,(i*3+j)%4 in(1,2)) for i in range(3) for j in range(3)]+[(193+i*7,46+j*6,(84,72,78) if (i+j)%3 else RUST,(i+j*2)%4 in(0,3)) for i in range(3) for j in range(3)]
        for x,y,c,torn in tc: add(y,lambda x=x,y=y,c=c,torn=torn:pol([at(x-2.6,y),at(x-.3,y,1.4 if torn else 3.6),at(x+2.6,y)],N(c)) if torn else (pol([at(x-2.6,y),at(x-.6,y,3.8),at(x+.9,y,3.8),at(x+2.6,y)],N(c)),d.polygon([at(x-.5,y),at(x,y,2.4),at(x+.7,y)],fill=N((70,54,46)))))
        for x,y,c in((50,110,GOLD),(60,76,GOLD),(30,62,GOLD),(182,112,BLACK),(178,72,BLACK),(214,118,BLACK)): add(y,lambda x=x,y=y,c=c:(d.line([at(x,y),at(x,y,11)],fill=N((80,60,46)),width=5),pol([at(x,y,11),at(x+4.4,y,10.2),at(x+2.8,y,9),at(x+4.2,y,7.4),at(x,y,7.8)],N(c),2)))
        for a,rr in((176,62),(200,63),(147,62),(8,61),(-20,62),(34,62)): x,y=to(a,rr); s_=1 if x<AIM[0] else -1; add(y,lambda x=x,y=y,s_=s_:(pol([at(x-3,y,.8),at(x-3,y,2),at(x+3,y,2),at(x+3,y,.8)],N((116,88,66))),d.line([at(x-2.4*s_,y,1.6),at(x+3.4*s_,y,6.2)],fill=N((92,68,52)),width=8),[d.ellipse([at(x+u,y)[0]-9,at(x+u,y)[1]-14,at(x+u,y)[0]+9,at(x+u,y)[1]+4],fill=N((84,62,50)),outline=O,width=3) for u in(-2,2)]))
        add(33,lambda:(pol([at(107.5,33),at(109,33,4),at(118,33,5),at(127,33,4),at(128.5,33)],N((224,214,190))),))
        for n,a,r0,r1 in SPELLS:                                                                                     # the spells, standing, lit from within once it is dark
            c=C[n]; K=(lambda q:q) if night else N
            for i in range(30 if n in('fire','fire2','blades','water') else 20 if n=='ice' else 0):
                t=r.random(); x,y=to(a+r.uniform(-6.5,6.5)*(.4+.6*t),r0+(r1-r0)*t) if n!='ice' else to(a-5+(i%4)*3.4,r0+5+(i//4)*6)
                if 'fire' in n: u=r.uniform(2,5); add(y,lambda x=x,y=y,u=u:(d.polygon([at(x-u*.35,y),at(x-u*.1,y,u),at(x+u*.05,y,u*.7),at(x+u*.2,y,u*.85),at(x+u*.35,y)],fill=(240,136,42)),d.polygon([at(x-u*.15,y),at(x,y,u*.55),at(x+u*.16,y)],fill=(255,228,130))))
                elif n=='ice': add(y,lambda x=x,y=y:(pol([at(x-.9,y),at(x-.7,y,2.6),at(x,y,3.5),at(x+.7,y,2.6),at(x+.9,y)],(150,206,232) if night else (176,214,230),2),d.line([at(x+.4,y,1.8),at(x+3.4,y,2.6)],fill=(214,238,248),width=3)))
                elif n=='blades': u=r.uniform(3,6); add(y,lambda x=x,y=y,u=u:pol([at(x-.5,y),at(x-u*.5,y,u),at(x+.5,y)],(150,162,186) if night else (196,204,212),2))
                else: u=r.uniform(1,5.5); add(y,lambda x=x,y=y,u=u:d.ellipse([at(x,y,u)[0]-6,at(x,y,u)[1]-7,at(x,y,u)[0]+6,at(x,y,u)[1]+6],fill=(96,176,216),outline=(36,92,140),width=2))
            if n=='bolt': q=[to(a,r0),to(a,r0),to(a+4,31),to(a-3,39),to(a+4,46)]; z=[at(*q[0]),at(*q[1],5),at(*q[2],12),at(*q[3],13),at(*q[4],27)]; add(q[0][1],lambda z=z:(d.line(z,fill=(250,214,80),width=17,joint='curve'),d.line(z,fill=(255,253,228),width=7,joint='curve')))
            if n=='wind':
                for rr in(r0+4,r0+15,r0+28): x,y=to(a,rr); add(y,lambda x=x,y=y:[d.arc([at(x-.8-i*.42,y)[0],at(x,y,i*1.7)[1]-8,at(x+.8+i*.42,y)[0],at(x,y,i*1.7)[1]+8],10,330,fill=(176,226,206) if night else (238,246,236),width=4) for i in range(7)])
            if n=='earth':
                for i in range(4): rr=r1-i*9; l=[to(a+b*1.3,rr) for b in range(-6,7)]; add(l[6][1],lambda l=l,i=i:(pol([at(*q) for q in l]+[at(q[0]+2.4,q[1],6.4-i*.8-abs(b-6)*.34) for b,q in reversed(list(enumerate(l)))],N((150,112,76)) if not night else (104,74,62))))
            if n=='thorns':
                for b in(-5,-1,3,6): l=[to(a+b+3*math.sin(i*1.5+b),r1-(r1-r0)*i/12) for i in range(13)]; add(l[6][1],lambda l=l,b=b:(d.line([at(*q,2.4*abs(math.sin(i*.9+b))) for i,q in enumerate(l)],fill=(40,50,32) if night else (62,70,40),width=10,joint='curve'),d.line([at(*q,2.4*abs(math.sin(i*.9+b))) for i,q in enumerate(l)],fill=(106,150,66),width=5,joint='curve')))
        for _,f in sorted(T,key=lambda t:t[0]): f()
        x,y=to(-58,36); q=Image.new('L',(w,h)); e=ImageDraw.Draw(q); [e.ellipse([at(x+u,y,v)[0]-34,at(x+u,y,v)[1]-22,at(x+u,y,v)[0]+34,at(x+u,y,v)[1]+22],fill=215) for u,v in((-5,1),(0,3),(5,2),(2,6),(-3,5))]; o.paste((168,176,204) if night else (244,244,240),(0,0),q.filter(ImageFilter.GaussianBlur(13)))
        if night:
            q=Image.new('RGB',(w,h)); e=ImageDraw.Draw(q)
            for n,a,r0,r1 in SPELLS: e.polygon([at(*to(a-3,r0)),at(*to(a-7,r1)),at(*to(a-7,r1),4),at(*to(a+7,r1),4),at(*to(a+7,r1)),at(*to(a+3,r0))],fill=C[n])
            o=ImageChops.screen(o,q.filter(ImageFilter.GaussianBlur(26)).point(lambda v:int(v*.62)))
        d=ImageDraw.Draw(o); c,c2=((24,18,24),(60,58,80)) if night else ((122,86,58),(226,212,180)); a=(w-210,h+40); b=(w-20,40); t=math.atan2(b[1]-a[1],b[0]-a[0]); u=(math.sin(t),-math.cos(t)); pt=lambda k,j:(a[0]+(b[0]-a[0])*k-u[0]*j,a[1]+(b[1]-a[1])*k-u[1]*j); d.line([a,b],fill=c,width=22); q=[pt(.2,0),pt(.97,0),pt(.97,120),pt(.2,120)]; d.polygon(q,fill=c2); [d.line([pt(.2+.11*i,0),pt(.2+.11*i,120)],fill=c,width=8) for i in range(8)]; d.line(q+q[:1],fill=c,width=9); res.append(o)
    return res
if __name__=='__main__':
    if CLEAN: draw().save(sys.argv[1]); sys.exit()
    im=sheet(draw(),'El campo de batalla',((38,76),(198,78),(118,84),(74,97),(83,108),(148,110),(74,69),(118,40),(150,34),(96,26),(70,118),(160,132),(176,160),(226,178)),
      ((234,7,'Al Alto','rm'),(82,208,'A los molinos','lm'),(247,160,'El arroyo sigue','rm')),
      (('El fuerte blanco','De la Orden. Medio en el suelo'),('La empalizada negra','Del Círculo. Quemada'),('El redondel','No crece nada, y nadie sabe qué hubo'),('El fuego que aún arde','Hay otro igual, enfrente'),('Los soldados de hielo','No se derriten, y no están vivos'),('Las cuchillas','Un bosque de acero'),('El rayo clavado','Cayó y se quedó'),('El hospital','Camas de los dos bandos, mezcladas'),('Una mesa y dos sillas','Aquí se sentaban los dos que mandaban'),('Las tumbas','Blancas y negras, una sí y una no'),('La ola de tierra','Parada a medio caer'),('Los campos','Cada hechizo que apagas es tierra que se siembra'),('El puente','El camino da un rodeo para no pasar por medio'),('El campo de los viajeros','Al otro lado del arroyo')),
      ((60,40),(100,120),(140,60),(112,66),(160,104),(66,142),(30,40),(210,150)),620)
    d=ImageDraw.Draw(im); Y=Y0+H*S+50; q=draw(True).resize((int(W*2.8),int(H*2.45)),Image.LANCZOS); im.paste(q,(X0,Y+56)); d.rectangle([X0,Y+56,X0+q.width,Y+56+q.height],outline=(66,48,38),width=5); d.text((X0,Y),'Cuando los has apagado todos',font=F(36),fill=INK)
    X=X0+q.width+60; c=Image.open(sys.argv[1]) if 0 else im.crop((X0+78*S,Y0+2*S,X0+168*S,Y0+44*S)).resize((1080,504),Image.LANCZOS); im.paste(c,(im.width-1120,Y+56)); d.rectangle([im.width-1120,Y+56,im.width-40,Y+560],outline=(66,48,38),width=5); d.text((im.width-1120,Y),'De cerca',font=F(36),fill=INK); [d.text((X,Y+80+i*54),t,font=F(31),fill=INK if i%3==0 else (96,80,66)) for i,t in enumerate(('A primera vista, dos ejércitos uno enfrente del otro.','Pero los muros, las máquinas y las trincheras','de los dos miran al mismo sitio: al medio.','Y detrás, lo que no cuadra con una guerra:','un camino de un campamento al otro, un solo','hospital, una sola mesa y las tumbas juntas.','Se apagan uno a uno. El redondel no cambia.'))]
    im.save(sys.argv[1],quality=88); print(im.size)
    if len(sys.argv)>2:
        a,b=lookout(); w,h=a.size; o=Image.new('RGB',(w+80,2*h+330),(252,244,228)); d=ImageDraw.Draw(o); d.text((40,16),'Desde el último molino',font=F(50),fill=INK)
        for i,(q,t) in enumerate(((a,'De día: una batalla entre dos torres'),(b,'De noche: todos los hechizos van al mismo sitio'))): y=100+i*(h+110); d.text((40,y),t,font=F(36),fill=INK); o.paste(q,(40,y+54)); d.rectangle([40,y+54,40+w,y+54+h],outline=(66,48,38),width=6)
        o.save(sys.argv[2],quality=88); print(o.size)
