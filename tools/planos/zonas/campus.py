# What stands round the Aro, in the squares of the College's plan (colegio.py): the students' town, the fishing village, the grounds where they
# practise, the greenhouses and the house of dregs. The town lies half in the capital's plan, so capital.py draws it from here too (off by 220, 163).
import math,random
from PIL import ImageDraw
RED,BLUE,OCHRE,PLUM,SLATE,WOOD=(150,84,58),(72,96,140),(170,120,70),(120,84,120),(108,116,126),(150,96,62)
EARTH,EDGE,PAVE,PEDGE=(190,160,112),(150,118,78),(204,196,176),(140,128,108); INK=(58,38,32)
EL=[(222,92,46),(74,140,200),(140,104,66),(190,222,216),(150,156,168),(92,160,70),(170,214,236),(236,206,74),(222,218,222),(222,190,118)]
def curve(p):
    o=[]; p=[p[0]]+p+[p[-1]]
    for i in range(1,len(p)-2):
        for t in range(40): t/=40; o.append(tuple(.5*(2*p[i][j]+(p[i+1][j]-p[i-1][j])*t+(2*p[i-1][j]-5*p[i][j]+4*p[i+1][j]-p[i+2][j])*t*t+(3*p[i][j]-p[i-1][j]-3*p[i+1][j]+p[i+2][j])*t**3) for j in(0,1)))
    return o+[p[-1]]
class Pen:
    def __init__(s,im,q,ox=0,oy=0): s.d=ImageDraw.Draw(im); s.q=q; s.ox=ox; s.oy=oy; s.L=max(1,q//5)
    def P(s,x,y): return ((x-s.ox)*s.q,(y-s.oy)*s.q)
    def disc(s,x,y,r,**k): s.d.ellipse([*s.P(x-r,y-r),*s.P(x+r,y+r)],**k)
    def way(s,p,w,c=EARTH):
        for (x,y),(u,v) in zip(p,p[1:]):
            n=int(math.hypot(u-x,v-y)*3)+1
            for i in range(n+1): s.disc(x+(u-x)*i/n,y+(v-y)*i/n,w/2,fill=c)
    def box(s,x,y,w,h,c,a=0,ridge=True,o=INK):
        ca,sa=math.cos(a),math.sin(a); Z=lambda u,v:s.P(x+u*ca-v*sa,y+u*sa+v*ca); s.d.polygon([Z(-w/2,-h/2),Z(w/2,-h/2),Z(w/2,h/2),Z(-w/2,h/2)],fill=c,outline=o,width=s.L)
        if ridge: s.d.line([Z(-w/2,0),Z(w/2,0)],fill=o,width=max(1,s.L-1))
def line_up(ways,taken,ok,seed,cols,every=7.6,off=5.3):
    """Houses along both sides of the streets, each facing its own, where nothing else stands."""
    rnd=random.Random(seed); out=[]; road=[(p,w) for pts,w in ways for p in pts[::3]]
    for pts,w in ways:
        run=0
        for (x,y),(u,v) in zip(pts,pts[1:]):
            run+=math.hypot(u-x,v-y)
            if run<every: continue
            run=rnd.uniform(-.8,.4); a=math.atan2(v-y,u-x)
            for s in(-1,1):
                W,H=rnd.uniform(5.4,7),rnd.uniform(4.6,5.6); k=off+(w-3)/2+rnd.uniform(0,.5); X,Y=x-math.sin(a)*k*s,y+math.cos(a)*k*s
                if ok(X,Y) and all(math.hypot(X-p[0],Y-p[1])>z/2+2.9 for p,z in road) and all(math.hypot(X-b[0],Y-b[1])>(W+b[2])/2+.35 for b in out+taken): out.append((X,Y,W,H,rnd.choice(cols),a))
    return out
# --- the students' town: from the capital's bridge it spreads along the two roads
SQ=(250,184); BR=(263,196); RIV=(356,315)
MAIN=curve([SQ,(238,187),(224,188),(210,185),(196,181.6),(178,180)]); NORTH=curve([SQ,(251,174),(246,163),(236,152),(222,144),(215,139),(215,134)])
LANES=[curve([(229,188),(230,178),(238,170),(248.6,168)]),curve([(240,186.6),(241,196),(236,202),(226,204),(215,198),(212,185.6)]),curve([(251,174),(262,172),(272,176)]),curve([(230,178),(218,170),(204,169),(193,181.4)])]
TOWNWAYS=[(MAIN,3),(NORTH,3)]+[(l,2) for l in LANES]
BIG=[(241.4,178.4,9.4,7,PLUM,.05),(258.4,181,8,6.4,OCHRE,1.3),(251.6,193.6,6.4,5.4,BLUE,.1),(235,192.6,7.4,5.6,RED,-.1)]          # the inn, the robes, paper and candles, the herbalist
def dry(x,y): return math.hypot(x-RIV[0],y-RIV[1])>153
HOUSES=BIG+line_up(TOWNWAYS,BIG+[(*SQ,9,9,0,0),(257,188,5,5,0,0),(*BR,8,8,0,0)],lambda x,y: x>184 and y>161 and dry(x,y) and math.hypot(x-257,y-190)>5.4,4,[RED,RED,BLUE,OCHRE,OCHRE,PLUM])
def town(im,q,ox=0,oy=0):
    p=Pen(im,q,ox,oy)
    for c,k in((EDGE,.7),(EARTH,0)):
        for w,z in TOWNWAYS+[([SQ,(257,188),BR],3)]: p.way(w,z+k,c)
        p.disc(*SQ,6.2+k/2,fill=c)
    p.disc(*SQ,5.2,fill=PAVE,outline=PEDGE,width=p.L); p.disc(*SQ,1.8,fill=(92,142,176),outline=INK,width=p.L); p.disc(*SQ,.6,fill=PAVE)
    for h in HOUSES: p.box(*h)
    for i,(u,v) in enumerate(((-3.6,-2.4),(-3.2,2.8),(3,3.2))): p.box(SQ[0]+u,SQ[1]+v,1.9,1.4,(196,72,60) if i%2 else (222,190,118),.3*i,False)          # stalls
# --- the walk from the town up to the steps: nothing built there, trees and lanterns
def walk(im,q):
    p=Pen(im,q); pts=[a for a in NORTH if 137<a[1]<156]
    for i in range(6,len(pts)-4,13):
        (x,y),(u,v)=pts[i],pts[i+1]; a=math.atan2(v-y,u-x)
        for s in(-1,1): p.disc(x-math.sin(a)*4*s,y+math.cos(a)*4*s,1.7,fill=(86,116,62),outline=(42,62,38),width=p.L)
    for i in range(12,len(pts)-4,13):
        (x,y),(u,v)=pts[i],pts[i+1]; a=math.atan2(v-y,u-x)
        for s in(-1,1): p.disc(x-math.sin(a)*2.5*s,y+math.cos(a)*2.5*s,.55,fill=(250,214,120),outline=INK,width=max(1,p.L-1))
# --- the fishing village, with the road up to the Aro's back door
QUAY=curve([(98,39),(108,44),(118,50),(131,53),(144,50),(154,42),(160,36)]); UP=curve([(144,50),(156,51),(170,46),(182,39),(190,36.6)])
BACK=curve([(118,50),(116,60),(124,67),(140,66),(152,60),(156,51)]); PORTWAYS=[(QUAY,2.6),(UP,2.4),(BACK,2)]
PBIG=[(146,57.4,10,7.6,PLUM,-.12),(130.6,60,8.4,5.6,WOOD,0),(106.6,50.8,8,5,WOOD,.5)]          # the tavern, the fish hall, the boatbuilder
PORT=PBIG+line_up(PORTWAYS,PBIG+[(151.6,53.6,6,6,0,0)],lambda x,y: x<160 and y>(49.6 if 106<x<150 else 44) and 90<x,3,[SLATE,SLATE,(96,116,140),(132,122,112)],7.4,4.9)
def port(im,q):
    p=Pen(im,q); d=p.d
    for c,k in((EDGE,.7),(EARTH,0)):
        for w,z in PORTWAYS: p.way(w,z+k,c)
    p.box(153.4,55,5.4,5.4,(188,160,120),-.12,False)
    for u,v in((-1.4,-1.3),(1.3,-1),(-1,1.4),(1.5,1.3)): p.disc(153.4+u,55+v,.75,fill=(120,80,52),outline=INK,width=max(1,p.L-1))          # the tavern's tables
    for h in PORT: p.box(*h)
    for x,y0,y1 in((118,21,40),(131,18,45),(144,22,41)): d.rectangle([*p.P(x-1.1,y0),*p.P(x+1.1,y1)],fill=(150,112,72),outline=(70,50,36),width=p.L)
    d.rectangle([*p.P(131,18),*p.P(137.6,20.2)],fill=(150,112,72),outline=(70,50,36),width=p.L)
    for x,y,k in((114.6,31,1),(121.6,28,1),(126.6,34,1.1),(135.2,28,1.7),(140.4,32,1),(147.4,30,1),(134.6,38,1)): d.ellipse([*p.P(x-1.3*k,y-3*k),*p.P(x+1.3*k,y+3*k)],fill=(140,92,58),outline=(60,40,30),width=p.L)
    for x,y in((123,45.6),(126.4,46.6),(137,46.6),(140,45.6)):          # nets and fish drying on the sand
        d.rectangle([*p.P(x-1.2,y-.9),*p.P(x+1.2,y+.9)],outline=(120,90,60),width=max(1,p.L-1)); [d.line([p.P(x-1.2+j*.6,y-.9),p.P(x-1.2+j*.6,y+.9)],fill=(150,130,100),width=max(1,p.L-2)) for j in range(1,4)]
    p.disc(158,24,3,fill=(222,214,196),outline=INK,width=p.L); p.disc(158,24,1.5,fill=(250,204,110),outline=INK,width=p.L)          # the light at the mouth
# --- the school's grounds in the east: a walk from the yard, a walled court with its ten yards and the arena, and the garden with the great glass house
def fire(p,x,y): [(p.disc(x+u,y+v,.95,fill=(74,62,58),outline=INK,width=max(1,p.L-1)),p.disc(x+u,y+v,.55,fill=(250,170,60))) for u in(-3.4,3.4) for v in(-2.4,2.4)]
def water(p,x,y): p.d.ellipse([*p.P(x-4,y-3),*p.P(x+4,y+3)],fill=(86,146,190),outline=(58,96,124),width=p.L); p.disc(x,y,1.2,fill=PAVE,outline=INK,width=max(1,p.L-1))
def earth(p,x,y): [p.disc(x+u,y+v,r,fill=(128,112,92),outline=INK,width=max(1,p.L-1)) for u,v,r in((-3,-1.6,1.5),(0,2,1.9),(3.2,-.8,1.7),(.4,-2.6,1))]
def wind(p,x,y):
    for u in(-3.4,0,3.4): p.d.line([p.P(x+u,y+2.6),p.P(x+u,y-2),p.P(x+u+2.2,y-1.4)],fill=(90,80,70),width=p.L); p.d.polygon([p.P(x+u,y-2.2),p.P(x+u+2.4,y-1.4),p.P(x+u,y-.7)],fill=(236,240,236),outline=INK)
def steel(p,x,y):
    for u in(-3.6,0,3.6): p.disc(x+u,y-1,1.35,fill=(226,218,196),outline=INK,width=max(1,p.L-1)); p.disc(x+u,y-1,.6,fill=(178,60,48))
def plant(p,x,y): [p.box(x,y+v,8,1.1,(78,122,60),0,False,(42,62,38)) for v in(-2.8,0,2.8)]
def frost(p,x,y): p.d.ellipse([*p.P(x-4.2,y-3.2),*p.P(x+4.2,y+3.2)],fill=(214,236,246),outline=(130,170,196),width=p.L); p.d.line([p.P(x-2.4,y+1.6),p.P(x-.2,y-.6),p.P(x+2.6,y-1.4)],fill=(150,190,214),width=p.L)
def bolt(p,x,y): [(p.disc(x+u,y+v,.9,fill=(110,104,100),outline=INK,width=max(1,p.L-1)),p.disc(x+u,y+v,.35,fill=(250,226,110))) for u,v in((-3,-2),(3,-2),(0,0),(-3,2.2),(3,2.2))]
def steam(p,x,y): [(p.disc(x+u,y+v,1.3,fill=(240,240,240)),p.disc(x+u,y+v,.6,fill=(96,88,84),outline=INK)) for u,v in((-3,1.4),(0,-1.6),(3,1.6))]
def sand(p,x,y): [p.d.arc([*p.P(x+u-2,y+v-1),*p.P(x+u+2,y+v+1.6)],190,350,fill=(166,134,80),width=p.L) for u,v in((-2.4,-1.6),(2.2,-.4),(-1.6,2))]
YARDS=[(fire,(176,150,132)),(water,(196,190,172)),(earth,(172,150,116)),(wind,(168,182,116)),(steel,(182,180,174)),(plant,(146,164,96)),(frost,(196,204,206)),(bolt,(170,164,150)),(steam,(188,182,176)),(sand,(222,200,146))]
ARENA=(323,97)
def grounds(im,q):
    p=Pen(im,q); d=p.d; x0,y0,x1,y1=287,60,353,134
    for c,k in((PEDGE,.6),(PAVE,0)): p.way([(281,97),(291,97)],5+k,c)
    d.rectangle([*p.P(x0,y0),*p.P(x1,y1)],fill=(176,186,122),outline=(92,82,72),width=p.L*3)
    d.rectangle([*p.P(x0+.9,y0+.9),*p.P(x0+4.6,y1-.9)],fill=(150,84,58),outline=INK,width=p.L); [d.line([p.P(x0+.9,y),p.P(x0+4.6,y)],fill=(120,66,46),width=max(1,p.L-1)) for y in range(y0+4,y1-2,4)]          # the covered gallery
    for c,k in((PEDGE,.5),(PAVE,0)):
        p.way([(284,97),(310,97)],5+k,c); p.way([(297,97),(297,76.5),(349,76.5),(349,117.5),(297,117.5),(297,97)],2.6+k,c); p.way([(294,76.5),(294,57)],2.6+k,c); p.way([(297,76.5),(294,76.5)],2.6+k,c)
    for i,(f,c) in enumerate(YARDS):
        x,y=299.4+i%5*11.4,68 if i<5 else 126; x+=.6; d.rectangle([*p.P(x-5.1,y-6),*p.P(x+5.1,y+6)],fill=c,outline=(92,82,72),width=p.L*2); f(p,x,y); a=y+6 if i<5 else y-6; d.rectangle([*p.P(x-1.4,a-.5),*p.P(x+1.4,a+.5)],fill=EL[i],outline=INK,width=max(1,p.L-1))
    X,Y=ARENA          # the arena, with its steps all round and two ways in
    for r,c in((16.4,(150,138,118)),(15.4,(214,206,186)),(13.8,(196,186,164)),(12.2,(214,206,186)),(10.6,(196,186,164))): p.disc(X,Y,r,fill=c,outline=(110,98,82),width=max(1,p.L-1))
    rnd=random.Random(9)
    for i in range(34): a,r=rnd.uniform(0,6.283),rnd.choice((11.4,13,14.6)); p.disc(X+r*math.cos(a),Y+r*math.sin(a),.55,fill=rnd.choice([(70,90,160),(160,60,52),(200,160,60),(70,120,80),(120,80,150)]),outline=(48,36,34),width=1)
    p.disc(X,Y,9.2,fill=(218,198,150),outline=(92,82,72),width=p.L)
    for s in(-1,1): d.rectangle([*p.P(min(X+s*8.8,X+s*16.8),Y-1.7),*p.P(max(X+s*8.8,X+s*16.8),Y+1.7)],fill=(218,198,150),outline=(110,98,82),width=max(1,p.L-1))
    p.disc(X,Y,3.6,outline=(150,128,90),width=p.L)
    # the garden: the glass house, its beds, and the house where potions are boiled
    d.rectangle([*p.P(286,38.6),*p.P(353,57)],fill=(158,176,98),outline=(92,112,62),width=p.L)
    for c,k in((PEDGE,.5),(PAVE,0)): p.way([(294,60),(294,48),(303,48)],2.4+k,c)
    G,Gl=(164,212,194),(92,138,122)
    def glass(x,y,w,h):
        d.rectangle([*p.P(x-w/2,y-h/2),*p.P(x+w/2,y+h/2)],fill=G,outline=(52,84,76),width=p.L*2); n=int(max(w,h)/2)
        for j in range(1,n): (d.line([p.P(x-w/2+w*j/n,y-h/2),p.P(x-w/2+w*j/n,y+h/2)],fill=Gl,width=max(1,p.L-1)) if w>h else d.line([p.P(x-w/2,y-h/2+h*j/n),p.P(x+w/2,y-h/2+h*j/n)],fill=Gl,width=max(1,p.L-1)))
    glass(316,48,27,6.4); glass(316,48,7,16.4); p.disc(316,48,5.2,fill=(184,226,208),outline=(52,84,76),width=p.L*2); [d.line([p.P(316,48),p.P(316+5*math.cos(a*.785),48+5*math.sin(a*.785))],fill=Gl,width=max(1,p.L-1)) for a in range(8)]; p.disc(316,48,1.3,fill=(86,132,70),outline=(42,62,38),width=p.L)
    for i in range(8):
        x,y=335.6+i%4*4.6,43.6+i//4*8.6; d.rectangle([*p.P(x-1.8,y-3.2),*p.P(x+1.8,y+3.2)],fill=(120,92,64),outline=INK,width=max(1,p.L-1)); c=((96,150,70),(190,90,120),(230,200,90),(120,100,170),(150,190,90),(220,130,70),(80,130,90),(206,206,214))[i]
        for v in(-2.2,-.7,.8,2.2): [p.disc(x+u,y+v,.5,fill=c) for u in(-.8,.8)]
    p.box(291,43.4,7,5.6,RED); p.box(293,42,1.4,1.4,(90,80,76),0,False)
    for i in range(16):          # the apple trees that were on the hill, and a lawn to lie on
        x,y=292+i%8*7.2,143+i//8*7.4; p.disc(x,y,2.1,fill=(100,140,66),outline=(46,70,38),width=p.L); [p.disc(x+u,y+v,.4,fill=(200,60,46)) for u,v in((.7,-.5),(-.8,.4),(.1,1))]
# --- the house of dregs: ten basins round the sorting house, and what won't be parted goes down
PO=(112,150)
def dregs(im,q):
    p=Pen(im,q); d=p.d; X,Y=PO
    p.disc(X,Y,20.6,fill=(166,160,140),outline=(82,74,66),width=p.L*3); p.disc(X,Y,19.4,fill=(190,184,164))
    for c,k in((PEDGE,.6),(PAVE,0)): p.way([(X,Y),(X+22,Y-6)],4+k,c); p.way([(X,Y),(X-3,Y+22)],3+k,c)
    for i in range(10):
        a=math.radians(i*36+2); x,y=X+14.4*math.cos(a),Y+14.4*math.sin(a); d.line([p.P(X,Y),p.P(x,y)],fill=(82,74,66),width=int(q*1.5)); d.line([p.P(X,Y),p.P(x,y)],fill=EL[i],width=int(q*.8))
        p.disc(x,y,3.3,fill=(150,144,130),outline=INK,width=p.L); p.disc(x,y,2.4,fill=EL[i],outline=INK,width=p.L)
    p.disc(X,Y,8.4,fill=(128,120,116),outline=INK,width=p.L*2); [d.line([p.P(X+2.6*math.cos(a*.524),Y+2.6*math.sin(a*.524)),p.P(X+8*math.cos(a*.524),Y+8*math.sin(a*.524))],fill=(96,88,84),width=max(1,p.L-1)) for a in range(12)]
    p.disc(X,Y,2.6,fill=(46,40,48),outline=INK,width=p.L)
    p.box(X+17,Y+15.4,8,5,WOOD,-.75); p.box(X-15.4,Y-17,6.4,4.8,RED,-.75)          # the carts, and whoever looks after it
