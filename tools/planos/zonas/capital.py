# The capital as a square, for the continent's sheet: python tools/planos/zonas/capital.py out.png (from the root).
# city(): its round, six quarters and the Crown as in docs/capital/districts.png; a quarter that is built shows its own map, the rest a colour.
# When one is built, its window goes in BUILT (as in ZONES of tools/carto/city.py). Its corners: 288 x 288 squares with the river round the wall, the gulf, and country. the round's middle
# (it is at 136,152, its radius 136), so its west side touches El Alto and the College, and its south side the bay.
import sys,os,math,random
import numpy as np
from PIL import Image,ImageDraw,ImageChops
QUARTERS=[('market',151,209,(150,96,74)),('peoples',209,270,(128,146,96)),('old',270,330,(126,104,92)),('docks',-30,30,(108,132,150)),('gardens',30,90,(146,132,164)),('works',90,151,(160,116,84))]
PEOPLES='docs/capital/peoples-plain.jpg'
BUILT={'market':('capgate',148,67,116,134),'works':('workshops',118,-11,128,128)}
def city(S,g=9):
    """The round, S pixels a square, and its mask: 280 squares a side, with the middle in the middle."""
    n=280*g; c=n/2; im=Image.new('RGB',(n,n),(70,62,56)); d=ImageDraw.Draw(im); box=lambda r:[c-r*g,c-r*g,c+r*g,c+r*g]
    p=lambda r,t:(c+r*g*math.cos(math.radians(t)),c+r*g*math.sin(math.radians(t))); W_=(92,142,176); D_=(58,96,124); ST=(206,194,166)
    d.ellipse(box(136),fill=(96,88,78))
    for k,a,b,col in QUARTERS:
        for r,l in((131,0),(98,12),(60,24)): d.pieslice(box(r),a,b,fill=tuple(v+l for v in col))
        if k in BUILT:
            z,ox,oy,w,h=BUILT[k]; m=Image.new('L',(n,n)); ImageDraw.Draw(m).pieslice(box(134),a,b,fill=255); w2=Image.new('L',(n,n))
            t=Image.open(f'godot/assets/maps/{z}.webp').convert('RGB').resize((w*g,h*g),Image.LANCZOS); x,y=int(c-ox*g),int(c-oy*g)
            w2.paste(255,(x,y,x+t.width,y+t.height)); lay=Image.new('RGB',(n,n)); lay.paste(t,(x,y)); im.paste(lay,(0,0),ImageChops.multiply(m,w2)); d=ImageDraw.Draw(im)
    # streets, canals and the harbour of what isn't built
    for r in(117,88,69,53): d.arc(box(r+1.6),209,450,fill=ST,width=int(3.2*g))
    for r in(98,60): d.arc(box(r),209,450,fill=(92,82,72),width=int(1.2*g))
    for t in(209,270,330,30,90,151): d.line([p(36,t),p(131,t)],fill=ST,width=int(4.4*g))
    for col,e in((D_,1.4),(W_,0)):
        d.line([p(20,240),p(111.5,240)],fill=col,width=int((5.2+e)*g)); d.line([p(20,0),p(104,0)],fill=col,width=int((5.2+e)*g))
        d.arc(box(111.5+(5+e)/2),239,335,fill=col,width=int((5+e)*g)); d.arc(box(111.5+(5+e)/2),25,90,fill=col,width=int((5+e)*g)); d.arc(box(79.5+(3.8+e)/2),240,450,fill=col,width=int((3.8+e)*g))
    # the quarter of the peoples, designed and not built: its own plan (pueblos.py), whose window begins at 4,2 with the round's middle at 136,152
    if os.path.exists(PEOPLES) and not os.environ.get('BARE'):
        t=Image.open(PEOPLES); t=t.resize((154*g,136*g),Image.LANCZOS); m=Image.new('L',(n,n)); e=ImageDraw.Draw(m); e.pieslice(box(135),207.6,271.4,fill=255); e.ellipse(box(36),fill=0); w2=Image.new('L',(n,n)); x,y=int(c-132*g),int(c-150*g)
        w2.paste(255,(x,y,x+t.width,y+t.height)); lay=Image.new('RGB',(n,n)); lay.paste(t,(x,y)); im.paste(lay,(0,0),ImageChops.multiply(m,w2)); d=ImageDraw.Draw(im)
    d.ellipse(box(36),fill=(186,172,138),outline=(92,82,72),width=int(1.6*g)); d.line([p(8,0),p(37,0)],fill=W_,width=int(5.2*g)); d.line([p(8,240),p(37,240)],fill=W_,width=int(5.2*g)); d.line([p(8,120),p(37,120)],fill=W_,width=int(5.2*g))
    d.ellipse(box(11),fill=W_,outline=D_,width=int(1.2*g))
    d.ellipse(box(136),outline=(60,42,28),width=int(3.4*g))
    # the lowest terrace of the docks is water, and there the wall is open
    m=Image.new('L',(n,n)); e=ImageDraw.Draw(m); e.pieslice(box(141),-25,25,fill=255); e.ellipse(box(101),fill=0); im.paste((112,160,184),(0,0),m); d.arc(box(101),-25,25,fill=(140,112,76),width=int(3*g))
    for t in(-19,-12,-5,5,12,19): d.line([p(100,t),p(119,t)],fill=(128,94,60),width=int(2*g))
    for r,t in((112,-15.5),(116,-8.5),(113,8.5),(117,16),(126,1)):
        x,y=p(r,t); d.ellipse([x-4.4*g,y-1.7*g,x+4.4*g,y+1.7*g],fill=(110,70,44),outline=(58,38,32),width=g//2)
    for t in(-25,25): x,y=p(133,t); d.ellipse([x-5*g,y-5*g,x+5*g,y+5*g],fill=(104,98,92),outline=(50,44,40),width=g)
    m=Image.new('L',(n,n)); e=ImageDraw.Draw(m); e.ellipse(box(137),fill=255)
    for t in(-25,25): x,y=p(133,t); e.ellipse([x-5*g,y-5*g,x+5*g,y+5*g],fill=255)
    k=round(280*S); return im.resize((k,k),Image.LANCZOS),m.resize((k,k),Image.LANCZOS)
if __name__=='__main__':
    q=8; N=288; W=N*q; KX,KY,KR=136,152,136; random.seed(6)
    n=np.random.default_rng(3).normal(size=(28,28)); n=np.asarray(Image.fromarray(((n+3)/6*255).clip(0,255).astype('uint8')).resize((W,W),Image.BICUBIC)).astype(float)/255-.5
    im=Image.fromarray(np.stack([146+n*34,162+n*22,96+n*26],-1).clip(0,255).astype('uint8')); d=ImageDraw.Draw(im)
    def thick(p,c,w):
        for (x,y),(u,v) in zip(p,p[1:]):
            k=int(math.hypot(u-x,v-y)*2)+1
            for i in range(k+1): a,b=(x+(u-x)*i/k)*q,(y+(v-y)*i/k)*q; d.ellipse([a-w*q/2,b-w*q/2,a+w*q/2,b+w*q/2],fill=c)
    arc=lambda r,a,b:[(KX+r*math.cos(math.radians(t)),KY+r*math.sin(math.radians(t))) for t in range(a,b+1,2)]
    river=[(-4,88),(2,88)]+arc(KR+6.5,206,332)
    for c,w in(((58,96,124),13.4),((92,142,176),12)): thick(river,c,w)
    # the gulf: all the south-east, from the river's mouth to the beach by the stone road
    co=[(292,158),(287,150),(285,138),(285,122),(281,104),(272,88),(263,80)]+arc(KR-2,-31,104)+[(101,284),(96,292)]
    for k,c in((3.4,(226,206,150)),(1.4,(134,178,192))): thick(co,c,k*2)
    def sea(k): return [((x+k*.9)*q,(y+k)*q) for x,y in co]+[(W*2,W*2),(W*2,co[0][1]*q)]
    for k,c in((0,(134,178,192)),(5,(112,160,184)),(11,(96,142,168))): d.polygon(sea(k),fill=c)
    # the students' town and the bridge
    S=(190,160,112); E=(150,118,78); g=lambda r:(KX+r*math.cos(math.radians(232)),KY+r*math.sin(math.radians(232)))
    import campus; campus.town(im,q,220,163); d=ImageDraw.Draw(im)          # the students' town, half of it in the College's plan
    thick([g(KR+15),g(KR-2)],(70,50,36),4.8); thick([g(KR+15),g(KR-2)],(158,120,78),3.8)
    def tree(x,y,r):
        e=math.hypot(x-KX,y-KY)
        if e<KR+16 and (y<160 or x>200) or x>258 and y>74 or e<KR+4 or y>150 and x>100 or any(math.hypot(x+220-h[0],y+163-h[1])<r+4.6 for h in campus.HOUSES) or any(math.hypot(x+220-a,y+163-b)<r+2.6 for w,_ in campus.TOWNWAYS for a,b in w[::6]) or x<62 and y<56: return
        d.ellipse([(x-r)*q,(y-r)*q,(x+r)*q,(y+r)*q],fill=random.choice([(74,104,58),(86,116,62),(66,96,56)]),outline=(42,62,38),width=1)
    for x,y,s,m in((262,22,12,70),(276,60,8,40),(278,120,6,22),(14,4,8,12),(60,3,8,10),(12,262,9,46),(48,282,9,40),(6,226,3,8)):
        for i in range(m): tree(random.gauss(x,s),random.gauss(y,s),random.uniform(1.5,2.4))
    if len(sys.argv)>2: c,m=city(q); im.paste(c,((KX-140)*q,(KY-140)*q),m)          # (to look at it by itself)
    im.save(sys.argv[1]); print(im.size)
