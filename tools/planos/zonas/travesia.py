"""The desert between the city of fire and the city of sand: python tools/planos/zonas/travesia.py <plan.jpg>   (CLEAN=1: no numbers, labels or frame)
The rule of the place: what isn't there throws no shadow. Everything real goes through shade(); mirages are drawn apart, in mirage()."""
import sys,os,math,random
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
CLEAN=os.environ.get('CLEAN'); S=8; MW,MH=180,150; SZ=(MW*S,MH*S); X0,Y0=40,90; INK=(44,34,30); EDGE=(70,46,32)
F=lambda z:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z); mix=lambda a,b,t:tuple(int(a[i]+(b[i]-a[i])*t) for i in range(3)); P=lambda p:[(x*S,y*S) for x,y in p]; L=lambda:Image.new('L',SZ)
RED,TEAL,OCH,LIME=(190,70,54),(58,136,134),(222,160,58),(238,228,204)
def sm(p,n=40):
    o=[]; q=[p[0]]+list(p)+[p[-1]]
    for a,b,c,d in zip(q,q[1:],q[2:],q[3:]):
        for k in range(n): t=k/n; o.append(tuple(.5*(2*b[i]+(c[i]-a[i])*t+(2*a[i]-5*b[i]+4*c[i]-d[i])*t*t+(3*b[i]-a[i]-3*c[i]+d[i])*t**3) for i in(0,1)))
    return o+[p[-1]]
def rough(p,seed,amp=1.1,step=4):
    r=random.Random(seed); q=[]
    for a,b in zip(p,p[1:]+p[:1]): n=max(1,int(math.dist(a,b)/step)); q+=[(a[0]+(b[0]-a[0])*i/n+r.uniform(-amp,amp)*(i>0),a[1]+(b[1]-a[1])*i/n+r.uniform(-amp,amp)*(i>0)) for i in range(n)]
    return q
def every(l,st):
    o=[]; acc=st
    for a,b in zip(l,l[1:]):
        acc+=math.dist(a,b)
        if acc>=st: acc=0; o.append((b,math.atan2(b[1]-a[1],b[0]-a[0])))
    return o
MAIN=sm([(-4,96.4),(14,95),(34,99),(56,98),(74,86),(96,79),(122,81),(150,73),(184,70)]); NORTH=sm([(96,79),(108,60),(124,38),(137,16),(141,-4)])
LIE=sm([(58,99),(72,109),(88,116),(104,119)]); MOTHER,MID=(26,25),(94,69); TURN=(80,60)
OLD=[(26,25),(35,31.5),(44,37.5),(53,43),(62,49),(71,54.5),(80,60),(94,69),(103,68),(112,66.5),(121,65),(130,63.5),(139,62),(148,60.5),(157,59)]
NEW=[(91,54),(102,48),(113,42),(124,36),(135,30),(146,24),(157,18),(168,12),(179,6)]
MAP_HOUSE=(145,55); GHOST=(57,27); BEASTS=((32,62),(118,20),(156,108)); CAMP=(112,93); LOST=(28,126); CITY=(128,124); CART=(104,126)
def draw(night=False):
    g=random.Random(21); m=Image.new('RGB',SZ); d=ImageDraw.Draw(m); G=((221,192,140),(221,194,141),(222,196,142),(222,197,143))
    for x in range(SZ[0]): t=min(2.99,x/SZ[0]*3); d.line([x,0,x,SZ[1]],fill=mix(G[int(t)],G[int(t)+1],t%1))
    for _ in range(330):
        x,y,r=g.uniform(0,MW),g.uniform(0,MH),g.uniform(4,11); c=m.getpixel((int(x*S)%SZ[0],int(y*S)%SZ[1])); d.ellipse(P([(x-r,y-r*.6),(x+r,y+r*.6)]),fill=mix(c,g.choice(((244,226,180),(206,176,122),(196,160,112))),.22 if x>30 else .28))
    m=m.filter(ImageFilter.GaussianBlur(18)); d=ImageDraw.Draw(m); keep=L(); k=ImageDraw.Draw(keep)
    for _ in range(430): x,y=g.uniform(0,MW),g.uniform(0,MH); w=g.uniform(2.5,5); d.arc(P([(x-w,y-1.3),(x+w,y+1.3)]),195,345,fill=(206,176,122),width=3)
    def soft(l,w,c,al):                                                    # a track, sanded over where al says so
        a=L(); e=ImageDraw.Draw(a)
        for i,(x,y) in enumerate(l): e.ellipse(P([(x-w/2,y-w/2),(x+w/2,y+w/2)]),fill=int(255*al(i/len(l))))
        m.paste(c,(0,0),a.filter(ImageFilter.GaussianBlur(3)))
    soft(MAIN,2.3,(236,216,168),lambda t:1 if t<.1 or t>.86 or .5<t<.66 else .42+.3*math.sin(t*44)); soft(MAIN[:22],2.3,(206,180,132),lambda t:1-t); soft(NORTH,1.9,(236,216,168),lambda t:.5+.35*math.sin(t*26))
    for l in(MAIN,NORTH): k.line(P(l),fill=255,width=5*S)
    d=ImageDraw.Draw(m)
    # dunes, lit to the north-west and dark behind the crest; those of the south are a wall
    def dune(x,y,w,h,tilt=0,seed=0):
        r=random.Random(seed or int(x*7+y)); n=26; c_,s_=math.cos(tilt),math.sin(tilt); R=lambda u,v:(x+u*c_-v*s_,y+u*s_+v*c_); a1,a2=r.uniform(0,6),r.uniform(0,6); top=[];crest=[];bot=[]
        for i in range(n+1):
            u=-1+2*i/n; q=math.sqrt(max(0,1-u*u)); wv=.16*math.sin(3*u+a1)+.08*math.sin(7*u+a2); top.append(R(u*w,-h*(q*(.62+wv)))); crest.append(R(u*w,-h*(q*(.3+wv*1.3)))); bot.append(R(u*w,h*(q*(.62-.3*wv))))
        a=L(); ImageDraw.Draw(a).polygon(P(top+bot[::-1]),fill=255); m.paste((241,222,174),(0,0),a.filter(ImageFilter.GaussianBlur(5)))
        a=L(); ImageDraw.Draw(a).polygon(P(top+crest[::-1]),fill=255); m.paste((200,164,110),(0,0),a.filter(ImageFilter.GaussianBlur(2))); e=ImageDraw.Draw(m); e.line(P(crest),fill=(252,240,206),width=5,joint='curve')
        for j in range(3): e.line(P([(a_[0]+(b_[0]-a_[0])*(.3+.22*j),a_[1]+(b_[1]-a_[1])*(.3+.22*j)) for a_,b_ in zip(crest[4:-4],bot[4:-4])]),fill=(226,202,150),width=2)
        k.polygon(P(top+bot[::-1]),fill=255)
    for q in((74,20,17,6,.05),(164,38,13,5,-.1),(14,74,11,4.4,.05),(62,76,15,5.5,-.06),(168,90,12,5,.05),(134,98,13,4.6,.05),(88,104,9,3.6,0),(170,118,12,5.5,0),(50,114,12,4.6,.05),(16,111,11,4.4,0),(100,12,13,4.6,.06),(154,46,9,3.4,0)): dune(*q)
    for i in range(7): dune(23.5+i*22.2,141+2*math.sin(i*1.9),21,8.5,.05*math.sin(i*2.3),i+90)
    d=ImageDraw.Draw(m)
    # ---- whatever is real throws a shadow
    sh=L(); sd=ImageDraw.Draw(sh)
    def shade(q,l=3.4):                                                    # the outline dragged away from the sun
        for i in range(13): t=i/12*l; sd.polygon(P([(x+t,y+t*.8) for x,y in q]),fill=255)
    ring=lambda x,y,r,n=18:[(x+r*math.cos(i*6.283/n),y+r*math.sin(i*6.283/n)) for i in range(n)]
    rect=lambda x,y,w,h,t=0:[(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t)) for u,v in((-w/2,-h/2),(w/2,-h/2),(w/2,h/2),(-w/2,h/2))]
    late=[]; later=lambda f,*a:late.append((f,a))                          # the things themselves go over every shadow
    def palm_sh(x,y,r): sd.line(P([(x,y),(x+3.6,y+2.9)]),fill=255,width=5); [sd.polygon(P([(x+3.6,y+2.9),(x+3.6+r*.7*math.cos(u-.25),y+2.9+r*.5*math.sin(u-.25)),(x+3.6+r*math.cos(u),y+2.9+r*.75*math.sin(u)),(x+3.6+r*.7*math.cos(u+.25),y+2.9+r*.5*math.sin(u+.25))]),fill=255) for u in [i*.9 for i in range(7)]]
    def palm(e,x,y,r,dry=False):
        for i in range(7): u=i*.9+x; c=((150,120,70),(168,138,84)) if dry else ((74,122,62),(98,148,74)); e.polygon(P([(x,y),(x+r*.7*math.cos(u-.24),y+r*.7*math.sin(u-.24)),(x+r*math.cos(u),y+r*math.sin(u)),(x+r*.7*math.cos(u+.24),y+r*.7*math.sin(u+.24))]),fill=c[i%2],outline=(52,72,40) if not dry else (110,84,50))
    def well(e,x,y,r,wet=True): e.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=(226,206,166),outline=(80,56,40),width=4); e.ellipse(P([(x-r*.6,y-r*.6),(x+r*.6,y+r*.6)]),fill=(62,136,160) if wet else (54,40,34),outline=(80,56,40),width=3)
    def post(e,x,y): e.line(P([(x,y+.9),(x,y-1.3)]),fill=(96,66,46),width=6); e.polygon(P([(x,y-1.4),(x+1.7,y-.9),(x,y-.4)]),fill=RED)
    def box(e,x,y,w,h,c,t=0): e.polygon(P(rect(x,y,w,h,t)),fill=c,outline=EDGE,width=3)
    def wagon(e,x,y,c,t=0): box(e,x,y,4.6,2.4,c,t); u=(math.cos(t),math.sin(t)); e.line(P([(x-1.4*u[0]-1.2*-u[1],y-1.4*u[1]-1.2*u[0]),(x-1.4*u[0]+1.2*-u[1],y-1.4*u[1]+1.2*u[0])]),fill=mix(c,(40,30,26),.4),width=3); e.line(P([(x+1.4*u[0]-1.2*-u[1],y+1.4*u[1]-1.2*u[0]),(x+1.4*u[0]+1.2*-u[1],y+1.4*u[1]+1.2*u[0])]),fill=mix(c,(40,30,26),.4),width=3)
    # the rocks of the north-west, last bones of the range, with the gallery's first well on top
    k.ellipse(P([(4,4),(48,48)]),fill=255)
    for i,(q,c) in enumerate((([(6,20),(12,9),(27,6),(41,12),(46,24),(40,36),(26,41),(12,34)],(150,116,88)),([(11,21),(16,12),(28,10),(38,15),(41,24),(36,32),(26,36),(15,31)],(176,140,104)),([(16,22),(20,16),(28,14),(34,18),(36,25),(31,30),(24,31),(18,28)],(202,168,126)))):
        q=rough(q,i+5,.8,3.4); i==0 and shade(q,5); later(lambda e,q=q,c=c:e.polygon(P(q),fill=c,outline=(104,76,56),width=4))
    later(lambda e:[e.line(P([(40-i*.9,37-i*1.5),(42.4-i*.9,35.6-i*1.5)]),fill=(232,206,160),width=4) for i in range(9)])
    shade(ring(*MOTHER,2.2),2); later(well,*MOTHER,2.2)
    # the line of mouths: a ring of dug earth round each. Dry from the middle well on
    for i,(x,y) in enumerate(OLD[1:]):
        if (x,y)==MID: continue
        k.ellipse(P([(x-4,y-4),(x+4,y+4)]),fill=255); shade(ring(x,y,1.9),1.5); dead=x>157
        later(lambda e,x=x,y=y:(e.polygon(P(rough(ring(x,y,2.1,9),int(x),.25,9)),fill=(196,158,110),outline=(150,114,76),width=3),e.ellipse(P([(x-1.1,y-1.1),(x+1.1,y+1.1)]),fill=(50,38,34),outline=(110,80,56),width=3),x<82 and e.ellipse(P([(x-.5,y-.5),(x+.5,y+.5)]),fill=(70,140,160))))
    # and the nobles' own, with lids under the sand: only a square that the wind has half bared
    for x,y in NEW: k.ellipse(P([(x-3,y-3),(x+3,y+3)]),fill=255); later(lambda e,x=x,y=y:(e.polygon(P(rect(x,y,2.5,2.5,.25)),fill=(206,172,122),outline=(168,132,90),width=3),e.line(P([(x-.9,y-.2),(x+.9,y+.3)]),fill=(168,132,90),width=3)))
    # the middle well, with its trough, its people, and the field beside it
    k.ellipse(P([(82,58),(106,82)]),fill=255); shade(ring(*MID,3.2),2.2); later(well,*MID,3.2); shade(rect(101.5,70.5,5,1.8),1.2); later(box,101.5,70.5,5,1.8,(176,142,104)); later(lambda e:e.rectangle(P([(99.6,70.1),(103.4,70.9)]),fill=(62,136,160)))
    shade(rect(85.6,69,5,4.4),3); later(box,85.6,69,5,4.4,(214,170,112)); later(box,85.6,69,2,1.4,TEAL)
    for x,y in((88.5,62),(100.5,62.6)): palm_sh(x,y,1.9); later(palm,x,y,1.9,x>95)
    for i in range(8): x,y=95.5+i*1.35,74.6+.6*math.sin(i); shade(ring(x,y,.5,8),1.3); later(lambda e,x=x,y=y,i=i:e.ellipse(P([(x-.55,y-.55),(x+.55,y+.55)]),fill=((206,150,96),(150,130,80),(226,190,140),(170,90,60))[i%4],outline=(56,38,30),width=2))
    a=L(); ImageDraw.Draw(a).rounded_rectangle(P([(94,86),(134,94)]),30,fill=255); m.paste((238,220,174),(0,0),a.filter(ImageFilter.GaussianBlur(6))); d=ImageDraw.Draw(m); k.rectangle(P([(92,84),(136,96)]),fill=255)
    for i in range(5): x=98.5+i*7.6; i in(0,1,3) and (shade(rect(x,90,4.6,2.4),1.6),later(wagon,x,90,(LIME,RED,TEAL,OCH,LIME)[i]))
    # the posts of the road
    for (x,y),_ in every(MAIN,8.5)[1:-1]:
        if math.dist((x,y),(97,79))>7: y-=1.9; sd.line(P([(x,y+.9),(x+2.6,y+3)]),fill=255,width=6); later(post,x,y)
    for (x,y),_ in every(NORTH,9)[1:-1]: x-=1.7; sd.line(P([(x,y+.9),(x+2.6,y+3)]),fill=255,width=6); later(post,x,y)
    # the first palm is real
    palm_sh(18,86,2.3); later(palm,18,86,2.3); k.ellipse(P([(12,78),(36,92)]),fill=255)
    # who draws maps by the stars: a house of clay with its table on the roof, beside the mouth where he sleeps
    x,y=MAP_HOUSE; k.ellipse(P([(x-8,y-7),(x+9,y+9)]),fill=255); shade(rect(x,y,6.4,5.4),3.4); later(box,x,y,6.4,5.4,(212,164,108)); later(box,x-1,y-.5,2.6,1.8,(246,238,214)); later(lambda e,x=x,y=y:(e.line(P([(x+1.5,y+1.6),(x+3,y-1.6)]),fill=(70,60,60),width=9),e.ellipse(P([(x+2.5,y-2.2),(x+3.5,y-1.2)]),fill=(160,200,210),outline=EDGE,width=2)))
    # a shadow with nothing over it: house, chimney and a line of washing
    x,y=GHOST; k.ellipse(P([(x-9,y-8),(x+13,y+12)]),fill=255)
    if not night: gq=[(u+2.4,v+2) for u,v in((x-4,y-3),(x+1,y-3),(x+1,y-4.6),(x+2.6,y-4.6),(x+2.6,y-3),(x+4,y-3),(x+4,y+3),(x-4,y+3))]; sd.polygon(P(gq),fill=255); sd.line(P([(x+6.4,y+3),(x+11.4,y+4)]),fill=255,width=3); [sd.polygon(P([(x+7+i*1.5,y+3.1+i*.3),(x+8+i*1.5,y+3.3+i*.3),(x+7.9+i*1.5,y+5+i*.3),(x+6.9+i*1.5,y+4.8+i*.3)]),fill=255) for i in range(3)]
    else: shade(rect(x,y,8,6),3); later(box,x,y,8,6,(206,160,108)); later(lambda e,x=x,y=y:e.rectangle(P([(x-.8,y+.4),(x+.8,y+2)]),fill=(255,206,110),outline=EDGE,width=3))
    # wells that are alive: the ring is right, the shadow has legs
    for x,y in BEASTS:
        k.ellipse(P([(x-6,y-5),(x+9,y+8)]),fill=255); shade(ring(x,y,2),1.9); cx,cy=x+1.9,y+1.5
        for u in(-.5,.15,.8,1.45,2.1): e1=(cx+3.4*math.cos(u),cy+3.1*math.sin(u)); sd.line(P([(cx,cy),e1,(e1[0]+1.3*math.cos(u+.9),e1[1]+1.3*math.sin(u+.9))]),fill=255,width=7,joint='curve')
        later(well,x,y,2)
    # the caravan of the year it stopped raining
    x,y=LOST; k.ellipse(P([(x-18,y-9),(x+20,y+9)]),fill=255)
    for i,(u,v,t) in enumerate(((-11,-1,.1),(-3,1.5,-.15),(5,0,.3),(12.5,2.4,.05))): shade(rect(x+u,y+v,4.6,2.4,t),.9); later(wagon,x+u,y+v,(150,122,92),t)
    for i in range(5): u,v=x-9+i*5,y-4.3+.8*math.sin(i*2); later(lambda e,u=u,v=v:[e.arc(P([(u-1.1+j*.8,v-.9),(u+.1+j*.8,v+.9)]),100,350,fill=(244,236,214),width=3) for j in range(3)])
    for i in range(7): u,v=x-10+i*3.6,y+5.2; shade(ring(u,v,.45,8),.8); later(lambda e,u=u,v=v:e.ellipse(P([(u-.5,v-.5),(u+.5,v+.5)]),fill=(182,96,66),outline=EDGE,width=2))
    later(lambda e,x=x,y=y:[e.polygon(P(rough([(x-15+j*10,y+1.6+(j%2)),(x-10+j*10,y+.4+(j%2)),(x-5+j*10,y+1.8+(j%2)),(x-10+j*10,y+4+(j%2))],j,.3,3)),fill=(232,210,160)) for j in range(3)])
    # the glass cart, and the rings it has driven
    x,y=CART; k.ellipse(P([(86,112),(122,138)]),fill=255)
    if True:
        for r in(8.6,10.2,12):
            for o in(0,1.2): d.ellipse(P([(x-r-o,y-(r+o)*.55),(x+r+o,y+(r+o)*.55)]),outline=(198,162,108),width=3)
        shade(rect(x-9.5,y-3.4,4.8,2.6,-.7),1.7); later(wagon,x-9.5,y-3.4,(120,176,172),-.7); later(lambda e,x=x,y=y:[e.ellipse(P([(x-10.6+j*.9,y-3+.0-j*.8),(x-9.8+j*.9,y-2.2-j*.8)]),fill=(214,244,240),outline=(60,110,110),width=2) for j in range(3)])
        for u,v,c in((-6.4,-6.6,RED),(-5.2,-5.6,TEAL)): shade(ring(x+u,y+v,.55,8),1.3); later(lambda e,u=u,v=v,c=c,x=x,y=y:e.ellipse(P([(x+u-.6,y+v-.6),(x+u+.6,y+v+.6)]),fill=c,outline=EDGE,width=2))
    # stones and bushes
    kp=keep.load()
    for _ in range(150):
        x,y=g.uniform(1,MW-1),g.uniform(1,133)
        if kp[int(x*S),int(y*S)]: continue
        r=g.uniform(.4,1.05); c=g.choice(((176,146,102),(150,146,86),(166,152,92))); n=g.choice((6,9)); shade(ring(x,y,r,8),.9); later(lambda e,x=x,y=y,r=r,c=c,n=n:e.regular_polygon((x*S,y*S,r*S),n,fill=c,outline=(120,98,66)))
    m.paste((96,68,62),(0,0),sh.filter(ImageFilter.GaussianBlur(1.5)).point(lambda v:v*(150 if not night else 60)//255)); d=ImageDraw.Draw(m)
    for f,a in late: f(d,*a)
    if night: return dark(m)
    # ---- and the mirages, without one
    def mirage(f,x,y,w,h):
        t=Image.new('RGBA',SZ); f(ImageDraw.Draw(t)); b=(int((x-w)*S),int((y-h)*S),int((x+w)*S),int((y+h)*S)); q=t.crop(b); o=Image.new('RGBA',q.size)
        for r in range(0,q.height,2): o.paste(q.crop((0,r,q.width,r+2)),(int(2.2*math.sin(r*.16)),r))
        a=L(); e=ImageDraw.Draw(a)
        for i in range(3): v=y+h*.62+i*1.1; e.ellipse(P([(x-w*(.85-.2*i),v-.3),(x+w*(.85-.2*i),v+.3)]),fill=230-i*45)
        m.paste((226,240,240),(0,0),a.filter(ImageFilter.GaussianBlur(1.6))); al=o.getchannel('A').point(lambda v:v*205//255); m.paste(Image.blend(o.convert('RGB'),Image.new('RGB',o.size,(232,240,232)),.2),b[:2],al)
    def false_palms(e): [palm(e,u,v,2.2) for u,v in((25,84.5),(30.5,86.5))]
    def oasis(e): e.ellipse(P([(118,105.5),(133,111)]),fill=(70,158,180),outline=(120,150,96),width=6); [palm(e,u,v,2.1) for u,v in((118,104),(124,102.6),(131,103.6),(134.6,107.4))]
    def town(e):
        x,y=CITY
        for i,(u,v,w,h) in enumerate(((-8,1,5,5),(-3,-1,4.6,7),(2,1.2,5,4.6),(7,-.4,4.6,6.4),(11.4,1.6,4,4))): box(e,x+u,y+v,w,h,((240,226,194),(214,170,112),(232,206,160))[i%3])
        for u,v in((-3,-5),(7,-4.2)): e.pieslice(P([(x+u-2.2,y+v-2),(x+u+2.2,y+v+2.4)]),180,360,fill=TEAL,outline=EDGE,width=3)
    mirage(false_palms,28,85,7,5); mirage(oasis,126,106,13,8); mirage(town,CITY[0]+1,CITY[1],17,9); mirage(lambda e:well(e,44,82-8,2),44,74,4,4)
    for (x,y),_ in every(LIE,8)[1:]: mirage(lambda e:post(e,x,y),x+.5,y,3,2.6)
    mirage(lambda e:[wagon(e,150+i*6,94+.5*i,(RED,LIME,TEAL)[i]) for i in range(3)],156,95,11,4)
    return m
def dark(m):
    o=ImageChops.multiply(m,Image.new('RGB',m.size,(92,116,190))); g=Image.new('RGB',m.size); e=ImageDraw.Draw(g)
    for x,y,r in((MAP_HOUSE[0],MAP_HOUSE[1],8),(MID[0]-6,MID[1]+2,11),(GHOST[0],GHOST[1]+2,7),(114,90,8),(CART[0]-8,CART[1]-5,6)): e.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=(150,104,50))
    return ImageChops.screen(o,g.filter(ImageFilter.GaussianBlur(26)))
def section(w,h):                                                          # the gallery seen from the side, from the rocks to the city
    K=w/180; im=Image.new('RGB',(w,h),(236,214,166)); d=ImageDraw.Draw(im); top=lambda x:int(h*(.30 if x>46 else .30-.17*math.exp(-((x-26)/13)**4))); [d.line([i,0,i,top(i/K)],fill=(190,216,222)) for i in range(w)]
    [d.line([i,top(i/K)+int(h*.07),i,h],fill=(196,152,104)) for i in range(w)]; r=random.Random(2)
    for _ in range(260): x,y=r.uniform(0,w),r.uniform(h*.42,h); d.arc([x-26,y-5,x+26,y+5],190,350,fill=(178,134,90),width=3)
    fl=lambda x:h*(.70+.0009*x); R=(66,48,42)
    d.polygon([(20*K,fl(20)-58),(160*K,fl(160)-58),(160*K,fl(160)),(20*K,fl(20))],fill=R)
    for i,(x,_) in enumerate(OLD):
        W=15 if i not in(0,7) else 24; gl=Image.new('L',(w,h)); ImageDraw.Draw(gl).polygon([(x*K-W,top(x)),(x*K+W,top(x)),(x*K+W+34,fl(x)),(x*K-W+12,fl(x))],fill=120); d.rectangle([x*K-W,top(x)-6,x*K+W,fl(x)-40],fill=R); im.paste((255,232,170),(0,0),gl.filter(ImageFilter.GaussianBlur(4))); d=ImageDraw.Draw(im); d.rectangle([x*K-W-9,top(x)-12,x*K-W,top(x)+10],fill=(150,114,76)); d.rectangle([x*K+W,top(x)-12,x*K+W+9,top(x)+10],fill=(150,114,76))
    d.polygon([(20*K,fl(20)-20),(83*K,fl(83)-20),(83*K,fl(83)),(20*K,fl(20))],fill=(62,140,166)); d.line([(20*K,fl(20)-20),(83*K,fl(83)-20)],fill=(170,220,226),width=4)
    d.rectangle([83*K,fl(83)-62,83*K+26,fl(83)+4],fill=(150,60,50),outline=(40,26,24),width=5); [d.line([83*K,fl(83)-62+j*16,83*K+26,fl(83)-62+j*16],fill=(90,36,32),width=3) for j in(1,2,3)]
    d.polygon([(83*K-34,fl(83)-36),(83*K,fl(83)-36),(83*K+78,h),(83*K+34,h)],fill=(62,140,166),outline=R); d.polygon([(83*K+78-50,h-46),(83*K+78,h-46),(83*K+66,h-14)],fill=(240,250,250))
    d.line([(86*K,fl(86)-3),(98*K,fl(98)-3)],fill=(90,160,176),width=6)
    x=139*K; d.rounded_rectangle([x-46,fl(139)-15,x+46,fl(139)-2],6,fill=TEAL,outline=(30,24,22),width=3); d.ellipse([x-52,fl(139)-26,x-30,fl(139)-6],fill=(224,176,128),outline=(30,24,22),width=3); d.rectangle([x+52,top(139)-52,x+150,top(139)+8],fill=(212,164,108),outline=EDGE,width=4); d.text((x+6,fl(139)-52),'z z z',font=F(24),fill=(240,226,190))
    d.polygon([(160*K-60,fl(160)),(160*K+2,fl(160)-60),(160*K+2,fl(160))],fill=(226,198,142))
    return im
if __name__=='__main__':
    m=draw()
    if CLEAN: m.save(sys.argv[1]); sys.exit()
    raw=m.copy(); d=ImageDraw.Draw(m)
    for x,y in((74,30),(12,54),(70,118),(150,122),(170,54),(126,52),(8,118)): d.ellipse(P([(x-1.3,y-1.3),(x+1.3,y+1.3)]),fill=(140,40,40),outline='white',width=3)
    W=X0+SZ[0]+900; im=Image.new('RGB',(W,Y0+SZ[1]+1330),(252,244,228)); im.paste(m,(X0,Y0)); d=ImageDraw.Draw(im); d.rectangle([X0,Y0,X0+SZ[0],Y0+SZ[1]],outline=(66,48,38),width=6); d.text((X0,16),'La travesía: lo que es mentira no da sombra',font=F(50),fill=INK)
    def N(x,y,t): X,Y=X0+x*S,Y0+y*S; d.ellipse([X-25,Y-25,X+25,Y+25],fill=(166,28,34),outline='white',width=4); d.text((X,Y-2),t,font=F(30),fill='white',anchor='mm')
    for q in((24,79,'1'),(66,87,'2'),(74,106,'3'),(94,63,'4'),(26,18,'5'),(62,43,'6'),(118,46,'7'),(151,50,'8'),(104,126,'9'),(136,116,'10'),(66,24,'11'),(112,20,'12'),(28,117,'13'),(114,97.5,'14'),(90,137,'15')): N(*q)
    def B(x,y,t,a='mm'): X,Y=X0+x*S,Y0+y*S; b=d.textbbox((X,Y),t,font=F(27),anchor=a); d.rectangle([b[0]-10,b[1]-8,b[2]+10,b[3]+10],fill=(252,246,228),outline=(92,70,48),width=2); d.text((X,Y),t,font=F(27),fill=INK,anchor=a)
    B(3,103,'A la ciudad del fuego','lm'); B(177,77,'A la ciudad de la arena','rm'); B(144,4,'A la feria','lm')
    X=X0+SZ[0]+70; Y=Y0+4
    for i,(a,b) in enumerate((('La primera palmera','Una es de verdad. Las otras dos, no'),('El camino de postes','La arena lo tapa a trozos'),('Los postes falsos','Te sacan del camino'),('El pozo de en medio','El único gratis, y se está secando'),('Las piedras','El primer pozo de la galería, y el mirador'),('Las bocas','Se puede bajar: por dentro se cruza a la sombra'),('Las tapas','Otra galería que nadie ha contado'),('La casa del cartógrafo','De día duerme en el fondo de la boca'),('El carro de vidrio','Da vueltas detrás de una ciudad'),('La ciudad que no está','El espejismo más grande. Encima, un oasis'),('Una sombra sin nada','Ahí vive alguien'),('Los pozos vivos','Tres. Mírales la sombra'),('La caravana de hace 40 años','Se fiaron de un pozo que no estaba'),('El campo de los viajeros','Junto al pozo'),('Las dunas altas','Por el sur no se pasa'))):
        d.ellipse([X-25,Y,X+25,Y+50],fill=(166,28,34),outline='white',width=3); d.text((X,Y+23),str(i+1),font=F(27),fill='white',anchor='mm'); d.text((X+46,Y-9),a,font=F(33),fill=INK); d.text((X+46,Y+34),b,font=F(26),fill=(96,80,66)); Y+=77
    d.ellipse([X-11,Y+12,X+11,Y+34],fill=(140,40,40),outline='white',width=3); d.text((X+46,Y),'Criaturas',font=F(30),fill=INK)
    Y=Y0+SZ[1]+40; d.text((X0,Y),'De noche: ni un espejismo, y la casa se ve',font=F(36),fill=INK); q=draw(True).resize((864,720),Image.LANCZOS); im.paste(q,(X0,Y+56)); d.rectangle([X0,Y+56,X0+864,Y+776],outline=(66,48,38),width=5)
    x=X0+910; d.text((x,Y),'Mírale la sombra',font=F(36),fill=INK)
    for i,((a,b),t,u) in enumerate((((44,74),'Espejismo','No tiene'),((94,69),'Pozo de verdad','Quieta'),((118,20),'Criatura','Respira, y tiene patas'),((58,27),'Casa escondida','La sombra, sin la casa'))):
        k=17; c=raw.crop((int((a-k/2+1)*S),int((b-6)*S),int((a+k/2+1)*S),int((b+8)*S))).resize((340,280),Image.LANCZOS); p=(x+(i%2)*720,Y+56+(i//2)*370); im.paste(c,p); d.rectangle([*p,p[0]+340,p[1]+280],outline=(66,48,38),width=5); d.text((p[0]+358,p[1]+84),t,font=F(33),fill=INK); d.text((p[0]+358,p[1]+130),u,font=F(27),fill=(96,80,66))
    Y+=810; d.text((X0,Y),'La galería, de lado',font=F(36),fill=INK); q=section(W-80,360); im.paste(q,(X0,Y+56)); d.rectangle([X0,Y+56,W-40,Y+416],outline=(66,48,38),width=5); K=(W-80)/180
    def T(x,y,t): b=d.textbbox((X0+x*K,Y+56+y),t,font=F(25),anchor='mm'); d.rectangle([b[0]-9,b[1]-6,b[2]+9,b[3]+8],fill=(252,246,228),outline=(92,70,48),width=2); d.text((X0+x*K,Y+56+y),t,font=F(25),fill=INK,anchor='mm')
    T(44,24,'Las piedras'); T(50,308,'Aquí aún corre el agua'); T(94,40,'El pozo de en medio'); T(103,326,'El muro y el desvío: a los nobles'); T(139,326,'Seco, y ahí duerme'); T(167,40,'Se hundió: sales por aquí')
    im.save(sys.argv[1],quality=90); print(im.size)
