"""The city of ice, from above: python tools/planos/zonas/hielo.py <out.jpg>   (CLEAN=1: no numbers, labels or frame)
The glacier goes down from west to east, a little each year, and the city goes with it: houses are cut at the upper end and break off at the front.
The fire stands on rock, and does not move; it melts the hole over it, which the ice carries on and closes little by little. One square is 1.5 m."""
import sys,os,math,random
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
MW,MH,S=250,170,9; SZ=(MW*S,MH*S); CLEAN=os.environ.get('CLEAN')
F=lambda s:ImageFont.truetype('C:/Windows/Fonts/seguisb.ttf',s) if s<40 else ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',s)
INK=(40,34,30); mix=lambda a,b,t:tuple(int(x+(y-x)*t) for x,y in zip(a,b)); P=lambda q:[(x*S,y*S) for x,y in q]; L=lambda:Image.new('L',SZ)
def sm(p,n=14):
    o=[]; q=[p[0]]+list(p)+[p[-1]]
    for a,b,c,d in zip(q,q[1:],q[2:],q[3:]):
        for k in range(n): t=k/n; o.append(tuple(.5*(2*b[i]+(c[i]-a[i])*t+(2*a[i]-5*b[i]+4*c[i]-d[i])*t*t+(3*b[i]-a[i]-3*c[i]+d[i])*t**3) for i in range(len(b))))
    return o+[p[-1]]
def blob(x,y,r,g,n=16,k=.16,sq=1): return [(x+r*(1+g.uniform(-k,k))*math.cos(a*2*math.pi/n),y+r*sq*(1+g.uniform(-k,k))*math.sin(a*2*math.pi/n)) for a in range(n)]
def inside(x,y,q):
    c=False
    for (a,b),(e,f) in zip(q,q[1:]+q[:1]):
        if (b>y)!=(f>y) and x<(e-a)*(y-b)/(f-b)+a: c=not c
    return c
NE=sm([(-4,22),(30,20),(62,26),(96,36),(130,36),(160,38),(186,48),(200,54)]); SE=sm([(202,112),(190,124),(166,134),(136,140),(104,132),(66,116),(32,110),(-4,118)])
FRONT=[(200,54),(203,60),(199,66),(205,72),(201,79),(206,85),(200,92),(204,98),(199,105),(202,112)]; GL=NE+FRONT+SE
ss=lambda v:(lambda t:t*t*(3-2*t))(max(0,min(1,v))); EXT=lambda x:(11+10*ss((x-82)/14)*(1-ss((x-166)/14)))*ss((x-27)/15)                      # how deep the walls are cut
CAVE=sm([(29,67,.6),(38,65,4),(50,64,6),(68,66,8),(88,74,11),(108,84,16),(126,88,20),(146,86,17),(166,83,14),(186,82,15),(204,83,17)],16)           # the floor: x, y, half its width
LAKE=sm([(196,50),(204,38),(220,30),(234,40),(240,62),(238,88),(242,110),(230,130),(214,138),(200,128),(192,116)],8)
RS=[(213,136),(209,146),(212,156),(206,174)]; RN=[(222,32),(224,22),(216,12),(218,-4)]                                                       # to Rimewater, and to the capital
STREAM=sm([(44,64),(62,62),(84,66),(104,72),(122,72),(140,74),(162,76),(184,76),(207,77)]); FIRE=(125,90); HOLE=(126,88)
def tear(k=1): return [(FIRE[0]+10*k*math.cos(a),FIRE[1]-1+10*k*math.sin(a)) for a in(math.pi*(.42+1.16*i/14) for i in range(15))]+[(139,87-7.4*k),(152,85-4.4*k),(163,83.6),(152,85+4*k),(139,87+7*k)]
WAY=[([(199,174),(198,162),(190,150),(181,142),(178,134)],2.2),([(178,134),(177,120),(174,108),(173,103)],2.4),([(190,150),(160,152),(120,153),(84,150),(56,140)],1.6),([(170,80),(176,66),(184,50),(196,36),(214,28)],1.8),([(170,136),(150,133),(120,133),(90,119),(62,106),(36,98),(28,82),(35,68)],1.4)]
GRAVES=(62,145); LAIR=(203,142)
ang=lambda p,i:math.atan2(p[min(i+1,len(p)-1)][1]-p[max(i-1,0)][1],p[min(i+1,len(p)-1)][0]-p[max(i-1,0)][0])
def houses():                                                              # (x, y, which way it opens, age: 0 just cut, 1 at the edge; storey)
    o=[]
    for s in(-1,1):
        for tier in(0,1):
            last=None
            for i,(x,y,w) in enumerate(CAVE):
                if tier and not 92<x<172: continue
                a=ang(CAVE,i); k=w+4.6+tier*10.4; X,Y=x-s*k*math.sin(a),y+s*k*math.cos(a)
                if last and math.dist(last,(X,Y))<7.9: continue
                if x>197 or x<42 or any(min(math.dist((X,Y),q) for q in sm(p))<5.6 for p,_ in(WAY[1],WAY[3])): continue
                last=(X,Y); o.append((X,Y,a+(math.pi/2 if s<0 else -math.pi/2),(x-40)/160,tier))
    return o
HS=houses(); LIT=sorted(range(len(HS)),key=lambda i:math.dist(HS[i][:2],(FIRE[0]-4,FIRE[1]+(6 if HS[i][1]>88 else 30))))[:6]
def draw(st='open'):
    g=random.Random(4); m=Image.new('RGB',SZ,(112,116,124)); d=ImageDraw.Draw(m)
    # the mountain: dark steps of rock with snow on them
    for _ in range(900):
        x,y,r=g.uniform(-4,MW+4),g.uniform(-4,MH+4),g.uniform(3,8); c=mix((112,116,124),g.choice(((92,98,110),(140,146,156),(232,240,246),(220,230,238),(204,216,228))),.8); d.polygon(P(blob(x,y,r,g,8,.3,.6)),fill=c)
    for q in([(-4,8),(40,6),(90,16),(140,14),(186,22),(204,10),(210,-4)],[(-4,136),(36,128),(80,134),(106,142),(126,143)],[(-4,164),(50,158),(110,164),(170,164),(194,174)],[(254,14),(238,22),(247,50),(246,90),(250,118),(238,142),(222,152),(224,174)]):
        q=sm(q); d.line(P(q),fill=(60,62,74),width=int(3.4*S),joint='curve'); d.line(P([(x,y-1.1) for x,y in q]),fill=(232,240,246),width=int(1.2*S),joint='curve')
    d.polygon(P(blob(167,155,1,g)),fill=(200,210,220))
    # water: the lake and its two ways out
    for p in(RS,RN): p=sm(p); d.line(P(p),fill=(74,82,96),width=int(9*S),joint='curve'); d.line(P(p),fill=(70,128,164),width=int(6.6*S),joint='curve'); d.line(P(p),fill=(128,182,204),width=int(1.2*S),joint='curve')
    cx,cy=218,86
    for k,c in((1.06,(74,82,96)),(1,(112,172,196)),(.9,(78,140,176)),(.72,(56,112,154))): d.polygon(P([(cx+(x-cx)*k,cy+(y-cy)*k) for x,y in LAKE]),fill=c)
    d.ellipse(P([(LAIR[0]-5,LAIR[1]-4),(LAIR[0]+5,LAIR[1]+4)]),fill=(70,74,88),outline=(160,170,184),width=5); d.ellipse(P([(LAIR[0]-3.4,LAIR[1]-2.4),(LAIR[0]+3.4,LAIR[1]+2.8)]),fill=(44,50,68))
    # the ways on rock
    def way(p,w,a=(188,186,180),b=(96,98,104)): p=sm(p); d.line(P(p),fill=b,width=int((w+.8)*S),joint='curve'); d.line(P(p),fill=a,width=int(w*S),joint='curve')
    way(*WAY[0]); way(*WAY[2]); way(*WAY[3])
    way([(212,25),(211,15),(217,11),(228,8.6),(240,7.4),(253,8)],2.2); q=[(212.6,8.4),(222.4,5.8),(224,11.6),(214.2,14.4)]; d.polygon(P(q),fill=(168,164,164),outline=(56,54,64),width=5); [d.line(P([(212.6+k*2.45,8.4-k*.65),(214.2+k*2.45,14.4-k*.7)]),fill=(110,108,116),width=3) for k in range(1,4)]   # the herd's road, over the canal and on to the door in Los llanos altos
    # the glacier, blue in its depths and white on top, lined by the way it goes
    e=L(); ImageDraw.Draw(e).polygon(P([(x+1.5,y+2.6) for x,y in GL]),fill=170); m.paste((30,40,60),(0,0),e.filter(ImageFilter.GaussianBlur(14))); ice=Image.new('RGB',SZ,(214,232,242)); q=ImageDraw.Draw(ice)
    for j in range(46):
        t=j/45; pts=[]
        for i in range(60): u=i/59; a=NE[int(u*(len(NE)-1))]; b=SE[::-1][int(u*(len(SE)-1))]; pts.append((a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t+.8*math.sin(u*14+j)))
        q.line(P(pts),fill=mix((214,232,242),g.choice(((160,198,222),(244,250,252),(184,214,232))),.55),width=int(g.uniform(.5,1.9)*S),joint='curve')
    gm=L(); ImageDraw.Draw(gm).polygon(P(GL),fill=255); m.paste(ice,(0,0),gm); d=ImageDraw.Draw(m); d.line(P(NE),fill=(128,160,184),width=8,joint='curve'); d.line(P(SE),fill=(128,160,184),width=8,joint='curve')
    full=[(x-(w+EXT(x))*math.sin(ang(CAVE,i))*s,y+(w+EXT(x))*math.cos(ang(CAVE,i))*s) for s in(-1,1) for i,(x,y,w) in(list(enumerate(CAVE)) if s<0 else list(enumerate(CAVE))[::-1])]
    for _ in range(2600 if st=='top' else 1500):                           # crevasses, across the way it goes, and most of them by its sides
        x,y=g.uniform(4,196),g.uniform(20,138); ed=min(min(math.dist((x,y),z) for z in NE[::4]),min(math.dist((x,y),z) for z in SE[::4]))
        if not inside(x,y,GL) or ed<4 or g.random()>(.16 if ed<22 else .03)+(.16 if x>176 else 0) or (st!='top' and inside(x,y,full)) or min(math.dist((x,y),z) for z in sm(WAY[4][0])[::3])<4 or math.dist((x,y),HOLE)<17: continue
        l=g.uniform(3,7.5); t=math.pi/2+.2+g.uniform(-.35,.35)+(.5 if y<80 else -.5); w=g.uniform(.5,1.1); dx,dy=math.cos(t),math.sin(t); d.polygon(P([(x-l*dx,y-l*dy),(x+w,y+g.uniform(-.6,.6)),(x+l*dx,y+l*dy),(x-w,y+g.uniform(-.6,.6))]),fill=(52,104,150),outline=(238,246,250),width=3)
    way(WAY[4][0],1.4,(246,250,252),(150,184,206))
    for j in range(6): x,y=168-j*.0,136.5-j*.9; d.line(P([(x-1.6,y),(x+2.6,y)]),fill=(120,150,176),width=3)
    def stake(x,y): d.line(P([(x,y+.8),(x,y-2.2)]),fill=(70,44,32),width=8); d.ellipse(P([(x-.7,y-2.9),(x+.7,y-1.5)]),fill=(208,70,54),outline=(80,30,26),width=2)
    for j in range(15):                                                    # a row of stakes that was set straight across
        y=30+j*7.6; x=82+17*math.sin(math.pi*max(0,min(1,(y-27)/100)))**1.3
        if st=='top' or not inside(x,y,full): stake(x,y)
    gl=Image.new('RGB',SZ); gd=ImageDraw.Draw(gl); glow=lambda x,y,r,c: gd.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=c)
    if st=='top':
        scar=sm([(160,83.8),(174,82),(188,82),(203,83)]); d.line(P(scar),fill=(172,206,226),width=int(3*S),joint='curve'); d.line(P(scar),fill=(108,154,190),width=int(.7*S),joint='curve'); q=sm(tear()+tear()[:1],6); d.polygon(P([(a,b) for a,b in q]),fill=(150,190,214),outline=(250,252,252),width=8); d.polygon(P([(HOLE[0]+(a-HOLE[0])*.82,HOLE[1]+(b-HOLE[1])*.82+.8) for a,b in q]),fill=(44,78,120)); d.ellipse(P([(FIRE[0]-3.4,FIRE[1]-3),(FIRE[0]+3.4,FIRE[1]+3.4)]),fill=(244,170,80)); glow(*FIRE,10,(130,76,22))
    else:
        # the cave, with the ice over it taken off: dark blue walls, ledges, and the floor
        whole=m.copy(); floor=[(x-s*w*math.sin(ang(CAVE,i)),y+s*w*math.cos(ang(CAVE,i))) for s in(-1,1) for i,(x,y,w) in(list(enumerate(CAVE)) if s<0 else list(enumerate(CAVE))[::-1])]
        e=L(); ImageDraw.Draw(e).polygon(P(full),fill=255); m.paste((92,142,184),(0,0),e); d=ImageDraw.Draw(m); d.line(P(full[:len(CAVE)]),fill=(246,251,253),width=12,joint='curve'); d.line(P(full[len(CAVE):]),fill=(246,251,253),width=12,joint='curve')
        for s in(-1,1):
            p=[(x-s*(w+10.4)*math.sin(ang(CAVE,i)),y+s*(w+10.4)*math.cos(ang(CAVE,i))) for i,(x,y,w) in enumerate(CAVE) if 88<x<176]; d.line(P(p),fill=(54,94,138),width=int(3.6*S),joint='curve'); d.line(P(p),fill=(188,218,234),width=int(2.4*S),joint='curve')
        d.polygon(P(floor),fill=(150,190,214),outline=(54,94,138),width=6)
        for _ in range(520):
            x,y=g.uniform(40,203),g.uniform(56,110)
            if inside(x,y,floor): d.polygon(P(blob(x,y,g.uniform(1,3.4),g,8,.25,.55)),fill=mix((150,190,214),g.choice(((176,210,228),(132,174,202),(196,222,236))),.5))
        # the houses, by their age
        for i,(x,y,t,a,tier) in enumerate(HS):
            R=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t)); lit=i in LIT; k=3.4                      # u toward the cave
            if a<.13: d.line(P([R(3.4,-2.6),R(1.2,-2.6),R(1.2,2.6),R(3.4,2.6)]),fill=(48,88,134),width=5,joint='curve'); continue    # only marked out, and left
            dep=3.4 if a>.22 else 1.4; q=[R(3.2,-k),R(-dep,-k),R(-dep,k),R(3.2,k)]; d.polygon(P(q),fill=(238,206,140) if lit else mix((60,100,146),(112,156,188),max(0,a-.5)*.8),outline=(36,66,104),width=5); d.line(P([R(3.3,-k),R(3.3,-1.3)]),fill=(226,240,247),width=10); d.line(P([R(3.3,1.3),R(3.3,k)]),fill=(226,240,247),width=10)
            if a>.22:
                d.polygon(P([R(-2.4,-2.6),R(-.6,-2.6),R(-.6,.4),R(-2.4,.4)]),fill=(172,84,62) if lit else (84,124,164),outline=(36,66,104),width=2); d.ellipse(P([(R(-1.4,2)[0]-.8,R(-1.4,2)[1]-.8),(R(-1.4,2)[0]+.8,R(-1.4,2)[1]+.8)]),fill=(150,104,66) if lit else (92,132,170),outline=(36,66,104),width=2)
                d.polygon(P([R(4,-1.4),R(5.6,-1.8),R(5.6,1.8),R(4,1.4)]),fill=(206,228,238))                                       # the swept bit before each door
            if lit: glow(*R(2,0),5.5,(110,70,22))
            if a>.78:
                for _ in range(2+int((a-.78)*22)): u,v=g.uniform(-4,3),g.uniform(-3.8,3.8); z=[R(u+c_*g.uniform(.8,1.9),v+g.uniform(-1.3,1.3)) for c_ in range(-2,3)]; d.line(P(z),fill=(28,62,106),width=5,joint='curve')
        d.line(P(STREAM),fill=(64,112,154),width=int(3.8*S),joint='curve'); d.line(P(STREAM),fill=(104,176,204),width=int(2.6*S),joint='curve'); d.line(P(STREAM),fill=(204,234,242),width=5,joint='curve')
        for x,y in((92,68.6),(134,73.4),(170,76)): d.polygon(P([(x-1.5,y-3.2),(x+1.5,y-3.2),(x+1.5,y+3.2),(x-1.5,y+3.2)]),fill=(222,236,244),outline=(70,108,146),width=4)
        for k in(1,): way([(x,y) for x,y in WAY[1][0]],3,(206,228,238),(54,94,138)); way([(173,74),(176,66),(181,54)],2.6,(206,228,238),(54,94,138))
        # a tongue of the same rock along the floor, with the lines of one family: where the door of their house was, each time a child was born
        q=sm([(131,86,3.4),(146,91,3.2),(162,90,2.8),(177,89,1)],12); tg=[(x,y-w) for x,y,w in q]+[(x,y+w) for x,y,w in q[::-1]]; d.polygon(P(tg),fill=(118,112,112),outline=(62,58,68),width=5)
        for x in(142,151,160,169): y,w=next((b,c) for a,b,c in q if a>=x); d.line(P([(x,y-w+.5),(x,y+w-.5)]),fill=(214,74,54),width=10)
        # the rock the ice goes round, and the fire on it
        x,y=FIRE; e=L(); ImageDraw.Draw(e).ellipse(P([(x-10,y-7),(x+12,y+10)]),fill=130); m.paste((40,70,110),(0,0),e.filter(ImageFilter.GaussianBlur(16))); d=ImageDraw.Draw(m)
        for r,c in((9.4,(66,62,70)),(8.2,(104,98,100)),(6.4,(126,118,114))): d.polygon(P(blob(x,y,r,random.Random(7),14,.1,.86)),fill=c)
        for k in range(12): a=k*.524; d.ellipse(P([(x+4.3*math.cos(a)-1,y+3.8*math.sin(a)-.9),(x+4.3*math.cos(a)+1,y+3.8*math.sin(a)+.9)]),fill=(70,64,66),outline=(40,36,40),width=3)
        for r,c in((3.4,(206,74,36)),(2.5,(246,142,48)),(1.5,(255,222,120))): d.polygon(P(blob(x,y,r,g,11,.2)),fill=c)
        glow(x,y,17,(96,48,12)); glow(x,y,8,(150,84,26))
        for a,w in((.55,9),(2.6,9)):                                       # tables for hundreds, and a handful of seats with a cloth
            u,v=x+12.6*math.cos(a),y+11*math.sin(a); d.polygon(P([(u-w/2,v-1.3),(u+w/2,v-1.3),(u+w/2,v+1.3),(u-w/2,v+1.3)]),fill=(132,98,70),outline=(60,42,34),width=4); [d.ellipse(P([(u-w/2+1+j*2.3-.7,v+s_*2.3-.7),(u-w/2+1+j*2.3+.7,v+s_*2.3+.7)]),fill=(178,74,56) if (j==1 and s_<0) else (100,76,60),outline=(50,36,30),width=2) for j in range(4) for s_ in(-1,1)]
        # the sun through the hole, lying on the wall as it lies at mid-morning
        sun=L(); sd=ImageDraw.Draw(sun); sd.polygon(P([(HOLE[0]-9,HOLE[1]-5),(HOLE[0]+6,HOLE[1]-9),(112,122),(94,112)]),fill=46); sd.polygon(P(blob(103,113,10.5,g,18,.08,.78)),fill=120); m.paste((255,244,196),(0,0),sun.filter(ImageFilter.GaussianBlur(16))); d=ImageDraw.Draw(m)
        q=sm(tear(1.06)+tear(1.06)[:1],6)
        q=[(a[0]+(b[0]-a[0])*k/20,a[1]+(b[1]-a[1])*k/20) for a,b in zip(q,q[1:]) for k in range(20)]; run=0
        for a,b in zip(q,q[1:]):
            run+=math.dist(a,b)
            if run%3.6<2.1: d.line(P([a,b]),fill=(255,250,222),width=6)
        for j,(x,y) in enumerate(((52,60.4),(57,59),(66,73.6),(59,71.6))): d.line(P([(x-1.6,y+1.2),(x+1.6,y-1.4)]),fill=(110,76,50),width=7); d.line(P([(x+.5,y-2.2),(x+2.6,y-.4)]),fill=(70,76,90),width=8)      # the picks, hung up and not touched
    if st!='top': m=Image.composite(m,whole,gm); d=ImageDraw.Draw(m)
    if st!='top':
        for p,t in(((178,132),0),((182.6,51),0)): d.polygon(P([(p[0]-3.4,p[1]-1.4),(p[0]+3.4,p[1]-1.4),(p[0]+3.4,p[1]+1.4),(p[0]-3.4,p[1]+1.4)]),fill=(96,74,58),outline=(50,36,30),width=4)
    # the front, and what has come off it: blocks with half a room still in them
    for (a,b),(c_,e_) in zip(FRONT,FRONT[1:]): d.line(P([(a,b),(c_,e_)]),fill=(40,92,140),width=int(1.8*S)); d.line(P([(a-.9,b),(c_-.9,e_)]),fill=(246,251,253),width=int(.9*S))
    for j,(x,y,r) in enumerate(((210,74,4.6),(215,88,5.6),(209,99,4),(221,100,3.4),(212,112,4.4),(224,78,3),(219,61,3.8),(212,124,3.6),(217,131,2.8),(229,92,2.2),(209,52,2.6),(224,116,2.6),(219,42,2.8),(223,34,2.2),(211,139,2.2),(226,62,2))):
        q=blob(x,y,r,g,8,.2); d.polygon(P([(a+.5,b+.9) for a,b in q]),fill=(38,88,128)); d.polygon(P(q),fill=(226,240,247),outline=(120,164,194),width=4)
        if r>3.7: t=j*1.3; R=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t)); d.polygon(P([R(-r*.55,-r*.4),R(r*.3,-r*.4),R(r*.3,r*.4),R(-r*.55,r*.4)]),fill=(70,112,156),outline=(36,66,104),width=4); d.polygon(P([R(-r*.4,-r*.25),R(-r*.1,-r*.25),R(-r*.1,r*.2),R(-r*.4,r*.2)]),fill=(132,98,70))
    # where the old ones break the ice each day
    for (x,y),(hx,hy) in(((212,140),(200.5,151)),((223,29),(211,22))):
        for _ in range(9): u,v=x+g.uniform(-3.4,3.4),y+g.uniform(-3,3); d.polygon(P(blob(u,v,g.uniform(.7,1.5),g,6,.3)),fill=(230,242,248),outline=(120,164,194),width=2)
        d.rectangle(P([(hx-3,hy-2.2),(hx+3,hy+2.2)]),fill=(150,140,136),outline=(60,58,66),width=4); d.rectangle(P([(hx-3,hy-2.2),(hx+3,hy-.2)]),fill=(228,236,242)); glow(hx,hy+1,4,(90,60,20))
    # their dead lie on rock, where nothing carries them off; the travellers' field
    for j in range(22): x,y=GRAVES[0]-12+(j%11)*2.9+g.uniform(-.5,.5),GRAVES[1]-2+(j//11)*4.4+.28*(j%11)+g.uniform(-.5,.5); d.ellipse(P([(x-1.1,y-.4),(x+1.1,y+1.1)]),fill=(168,172,180),outline=(70,72,82),width=2); d.line(P([(x,y+.2),(x,y-2.4)]),fill=(84,58,44),width=6)
    d.polygon(P([(132,147.4),(171,146.4),(172,157.6),(133,158.4)]),fill=(202,206,208),outline=(150,154,160),width=3)
    for i in range(5): d.rectangle(P([(135+i*7.2,149),(139.8+i*7.2,152.4)]),fill=((214,200,170),(178,84,58),(70,126,122))[i%3],outline=(60,42,32),width=3)
    way([(190,150),(180,152.6),(172,153)],1.8)
    m=ImageChops.screen(m,gl.filter(ImageFilter.GaussianBlur(20))); return m
if CLEAN: draw().save(sys.argv[1]); sys.exit()
LIST=(('La puerta','Un túnel en el costado, lejos de lo que se cae'),('La roca y el fuego','No se mueve. La ciudad lleva siglos pasando a su lado'),('El agujero del sol','Lo derrite el fuego. El hielo se lo lleva y lo va cerrando'),('Las casas con luz','Seis. Los viejos que quedan'),('Las casas vacías','Todas barridas, aunque nadie vaya a volver'),('La talla parada','Casas marcadas y sin hacer. Los picos, colgados'),('Las casas que van a caer','Agrietadas. Cada pocos años cae alguna'),('El lago','Con trozos de casa flotando'),('El canal del sur','A Aguaescarcha. Rompen el hielo cada día'),('El canal del norte','A la capital, que no sabe nada'),('El hueco liso','Algo enorme dormía aquí. Nadie sabe qué'),('Las estacas','Las clavaron en línea recta'),('Las grietas','Por encima de la ciudad. Aquí están las criaturas'),('Las tumbas','En la roca, para que el hielo no se las lleve'),('El campo de los viajeros','Hace años que no viene nadie'),('El arroyo','Cruza la ciudad y sale por la punta'),('Las rayas de la familia','Dónde estaba su puerta al nacer cada hijo'))
if __name__=='__main__':
    m=draw(); X0,Y0=44,96; W=1094; H=W*MH//MW; im=Image.new('RGB',(X0+SZ[0]+830,Y0+SZ[1]+30+92+H+34),(252,246,228)); im.paste(m,(X0,Y0)); d=ImageDraw.Draw(im); d.rectangle([X0,Y0,X0+SZ[0],Y0+SZ[1]],outline=(66,48,38),width=6); d.text((X0,16),'La ciudad de Hielo, con el techo quitado',font=F(54),fill=INK)
    AT=((184,133),(125,101),(146,80),(112,104),(96,92),(56,76),(190,98),(232,72),(218,146),(230,24),(194,142),(84,112),(40,110),(62,137),(153,155),(112,68),(156,97))
    def Nn(x,y,t): X,Y=X0+x*S,Y0+y*S; d.ellipse([X-27,Y-27,X+27,Y+27],fill=(166,28,34),outline='white',width=4); d.text((X,Y-2),t,font=F(31),fill='white',anchor='mm')
    for x,y in((18,50),(14,96),(48,40),(50,104),(74,34),(108,126),(146,136),(128,40),(24,70),(104,152),(232,118)): d.ellipse([X0+x*S-13,Y0+y*S-13,X0+x*S+13,Y0+y*S+13],fill=(170,40,40),outline='white',width=4)
    for i,(x,y) in enumerate(AT): Nn(x,y,str(i+1))
    def B(x,y,t,a='mm'): X,Y=X0+x*S,Y0+y*S; b=d.textbbox((X,Y),t,font=F(32),anchor=a); d.rectangle([b[0]-10,b[1]-8,b[2]+10,b[3]+10],fill=(252,246,228),outline=(92,70,48),width=2); d.text((X,Y),t,font=F(32),fill=INK,anchor=a)
    B(188,166,'A Aguaescarcha','rm'); B(208,5,'El río de la capital','rm')
    def arrow(x0,y0,x1,y1,t): d.line([X0+x0*S,Y0+y0*S,X0+x1*S,Y0+y1*S],fill=(28,70,120),width=16); d.polygon([(X0+(x1+4)*S,Y0+y1*S),(X0+x1*S,Y0+(y1-3)*S),(X0+x1*S,Y0+(y1+3)*S)],fill=(28,70,120)); B((x0+x1)/2,y0-5,t)
    arrow(10,64,26,64,'El hielo baja')
    X=X0+SZ[0]+62; Y=Y0+8
    for i,(a,b) in enumerate(LIST): d.ellipse([X-28,Y,X+28,Y+56],fill=(166,28,34),outline='white',width=3); d.text((X,Y+26),str(i+1),font=F(30),fill='white',anchor='mm'); d.text((X+48,Y-9),a,font=F(36),fill=INK); d.text((X+48,Y+35),b,font=F(28),fill=(96,80,66)); Y+=112
    d.ellipse([X-13,Y+12,X+13,Y+38],fill=(170,40,40),outline='white',width=3); d.text((X+48,Y),'Criaturas',font=F(34),fill=INK)
    def put_(x,y,q,a,b=''): im.paste(q,(x,y+92)); d.rectangle([x,y+92,x+q.width,y+92+q.height],outline=(66,48,38),width=5); d.text((x,y),a,font=F(34),fill=INK); d.text((x,y+44),b,font=F(28),fill=(96,80,66))
    Y=Y0+SZ[1]+30; put_(X0,Y,draw('top').resize((W,H),Image.LANCZOS),'Con el hielo encima','Por aquí arriba también se anda, y se mira la ciudad por el agujero'); k=78; x0,y0=138,56; put_(X0+W+62,Y,m.crop((x0*S,y0*S,(x0+k)*S,int((y0+k*MH/MW)*S))).resize((W,H),Image.LANCZOS),'La punta','Las casas más viejas se parten y caen al lago')
    im.save(sys.argv[1],quality=90); print(im.size)
