"""What the plans of the western plains share: ground, ways, rock, woods, things with their shadow, and the sheet with its numbers."""
import math,random
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
S=8; X0,Y0=40,90; INK=(44,34,30); EDGE=(56,42,34)
F=lambda z:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z)
mix=lambda a,b,t:tuple(int(a[i]+(b[i]-a[i])*t) for i in range(3)); P=lambda p:[(x*S,y*S) for x,y in p]
def sm(p,n=24):
    o=[]; q=[p[0]]+list(p)+[p[-1]]
    for a,b,c,d in zip(q,q[1:],q[2:],q[3:]):
        for k in range(n): t=k/n; o.append(tuple(.5*(2*b[i]+(c[i]-a[i])*t+(2*a[i]-5*b[i]+4*c[i]-d[i])*t*t+(3*b[i]-a[i]-3*c[i]+d[i])*t**3) for i in(0,1)))
    return o+[p[-1]]
def rough(p,seed,amp=1.1,step=4,shut=True):
    r=random.Random(seed); q=[]
    for a,b in zip(p,p[1:]+(p[:1] if shut else [])): n=max(1,int(math.dist(a,b)/step)); q+=[(a[0]+(b[0]-a[0])*i/n+r.uniform(-amp,amp)*(i>0),a[1]+(b[1]-a[1])*i/n+r.uniform(-amp,amp)*(i>0)) for i in range(n)]
    return q
def every(l,st):
    o=[]; acc=st
    for a,b in zip(l,l[1:]):
        acc+=math.dist(a,b)
        if acc>=st: acc=0; o.append((b,math.atan2(b[1]-a[1],b[0]-a[0])))
    return o
def rect(x,y,w,h,t=0): return [(x+u*math.cos(t)-v*math.sin(t),y+u*math.sin(t)+v*math.cos(t)) for u,v in((-w/2,-h/2),(w/2,-h/2),(w/2,h/2),(-w/2,h/2))]
def ring(x,y,r,n=18): return [(x+r*math.cos(i*6.2832/n),y+r*math.sin(i*6.2832/n)) for i in range(n)]
class Plano:
    def __init__(s,w,h,ground,blobs,seed=1,n=420):                         # ground(u,v) gives the colour at each place, from 0 to 1
        s.w,s.h=w,h; s.sz=(w*S,h*S); g=random.Random(seed); q=Image.new('RGB',(w,h)); px=q.load()
        for y in range(h):
            for x in range(w): px[x,y]=ground(x/w,y/h)
        m=q.resize(s.sz,Image.BICUBIC); d=ImageDraw.Draw(m)
        for _ in range(n): x,y,r=g.uniform(0,w),g.uniform(0,h),g.uniform(4,13); c=px[min(w-1,int(x)),min(h-1,int(y))]; d.ellipse(P([(x-r,y-r*.8),(x+r,y+r*.8)]),fill=mix(c,g.choice(blobs),.3))
        s.m=m.filter(ImageFilter.GaussianBlur(22)); s.d=ImageDraw.Draw(s.m); s.keep=Image.new('L',(w,h)); s.k=ImageDraw.Draw(s.keep); s.sh=Image.new('L',s.sz); s.sd=ImageDraw.Draw(s.sh); s.late=[]
    L=lambda s:Image.new('L',s.sz)
    def free(s,x,y,r): s.k.ellipse([x-r,y-r,x+r,y+r],fill=255)
    def taken(s,x,y): return not(0<=x<s.w and 0<=y<s.h) or s.keep.getpixel((int(x),int(y)))>0
    def way(s,p,w,c,free=2,al=None):
        l=sm(p,110)
        if al:
            a=s.L(); e=ImageDraw.Draw(a); [e.ellipse(P([(x-w/2,y-w/2),(x+w/2,y+w/2)]),fill=int(255*al(i/len(l)))) for i,(x,y) in enumerate(l)]; s.m.paste(c,(0,0),a.filter(ImageFilter.GaussianBlur(3)))
        else: [s.d.ellipse(P([(x-w/2,y-w/2),(x+w/2,y+w/2)]),fill=c) for x,y in l]
        s.k.line(l,fill=255,width=int(w+free*2)); return l
    def soft(s,q,c,b=10,t=1.): a=s.L(); ImageDraw.Draw(a).polygon(P(q),fill=int(255*t)); s.m.paste(c,(0,0),a.filter(ImageFilter.GaussianBlur(b)))
    def rock(s,line,close,c=(104,98,88),snow=0,seed=3):                    # a mountain nobody climbs: dark, high, with its ridges going in
        l=rough(sm(line,8),seed,.5,3,False); a=s.L(); ImageDraw.Draw(a).polygon(P(l+close),fill=255); t=Image.new('RGB',s.sz,c); d=ImageDraw.Draw(t); r=random.Random(seed); cx=sum(x for x,_ in close)/len(close); cy=sum(y for _,y in close)/len(close)
        for k,cc in((.14,mix(c,(40,36,36),.3)),(.3,mix(c,(40,36,36),.12)),(.48,mix(c,(210,200,184),.16))): d.polygon(P(rough([(x+(cx-x)*k,y+(cy-y)*k) for x,y in l[::3]],seed+int(k*50),1.2,5)+close),fill=cc)
        for _ in range(snow): x,y,u=r.uniform(0,s.w),r.uniform(0,s.h),r.uniform(1.5,6); d.polygon(P(rough(ring(x,y,u,7),r.randint(0,999),1,4)),fill=(226,232,238))
        s.sd.polygon(P([(x+2.4,y+2.8) for x,y in l]+close),fill=170); s.late.append((s._rock,(t,a,l))); s.k.polygon(l+close,fill=255); s.k.line(l,fill=255,width=5)
    def _rock(s,d,t,a,l): s.m.paste(t,(0,0),a); s.d.line(P(l),fill=(50,44,42),width=15); s.d.line(P([(x,y+.5) for x,y in l]),fill=(176,166,148),width=5)
    def step(s,q,c,h=1.2): s.d.line(P([(x+.3,y+h) for x,y in q]),fill=mix(c,(40,32,26),.5),width=int(h*1.9*S),joint='curve'); s.d.line(P(q),fill=mix(c,(255,248,214),.5),width=4,joint='curve')   # one you will go up when you learn to
    def shade(s,q,l=1.2):
        for i in range(7): t=i/6*l; s.sd.polygon(P([(x+t,y+t*1.1) for x,y in q]),fill=255)
    def then(s,f,*a): s.late.append((f,a))
    def box(s,x,y,w,h,t=0,c=(150,120,90),sh=1.2,o=EDGE,lw=3): q=rect(x,y,w,h,t); sh and s.shade(q,sh); s.then(lambda d:d.polygon(P(q),fill=c,outline=o,width=lw))
    def dot(s,x,y,r,c,o=EDGE,w=3,sh=0): sh and s.shade(ring(x,y,r,10),sh); s.then(lambda d:d.ellipse(P([(x-r,y-r),(x+r,y+r)]),fill=c,outline=o,width=w if o else 0))
    def line(s,q,c,w): s.then(lambda d:d.line(P(q),fill=c,width=w,joint='curve'))
    def poly(s,q,c,o=EDGE,w=3,sh=0): sh and s.shade(q,sh); s.then(lambda d:d.polygon(P(q),fill=c,outline=o,width=w))
    def house(s,x,y,w,h,t=0,c=(150,74,56)):
        q=rect(x,y,w,h,t); s.shade(q,1.8); a,b=q[0],q[1]; z=[((q[0][0]+q[3][0])/2,(q[0][1]+q[3][1])/2),((q[1][0]+q[2][0])/2,(q[1][1]+q[2][1])/2)]
        s.then(lambda d:(d.polygon(P(q),fill=c),d.polygon(P([q[0],q[1],z[1],z[0]]),fill=mix(c,(255,230,200),.2)),d.line(P(z),fill=mix(c,(30,20,16),.5),width=4),d.line(P(q+q[:1]),fill=EDGE,width=4))); s.free(x,y,max(w,h)*.7)
    def tree(s,x,y,r,c,sh=1.3): s.dot(x,y,r,c,mix(c,(20,30,16),.45),2,sh); s.dot(x-r*.25,y-r*.25,r*.5,mix(c,(210,220,140),.22),None)
    def scatter(s,n,seed,f):                                               # f(x,y,r) draws something there, or nothing
        g=random.Random(seed)
        for _ in range(n):
            x,y=g.uniform(0,s.w),g.uniform(0,s.h)
            if not s.taken(x,y): f(x,y,g)
    def done(s,sh=(40,36,34),a=120):
        s.m.paste(sh,(0,0),s.sh.filter(ImageFilter.GaussianBlur(3)).point(lambda v:v*a//255)); s.d=ImageDraw.Draw(s.m)
        for f,q in s.late: f(s.d,*q)
        s.late=[]; s.sh=Image.new('L',s.sz); s.sd=ImageDraw.Draw(s.sh); return s.m
def sheet(m,title,nums,signs,legend,beasts=(),extra=0,right=880,gap=None):
    d=ImageDraw.Draw(m); [d.ellipse(P([(x-1.3,y-1.3),(x+1.3,y+1.3)]),fill=(140,40,40),outline='white',width=3) for x,y in beasts]
    im=Image.new('RGB',(X0+m.width+right,Y0+m.height+40+extra),(252,244,228)); im.paste(m,(X0,Y0)); d=ImageDraw.Draw(im); d.rectangle([X0,Y0,X0+m.width,Y0+m.height],outline=(66,48,38),width=6); d.text((X0,16),title,font=F(50),fill=INK)
    for i,(x,y) in enumerate(nums): X,Y=X0+x*S,Y0+y*S; d.ellipse([X-26,Y-26,X+26,Y+26],fill=(166,28,34),outline='white',width=4); d.text((X,Y-2),str(i+1),font=F(30),fill='white',anchor='mm')
    for x,y,t,a in signs: X,Y=X0+x*S,Y0+y*S; b=d.textbbox((X,Y),t,font=F(28),anchor=a); d.rectangle([b[0]-10,b[1]-8,b[2]+10,b[3]+10],fill=(252,246,228),outline=(92,70,48),width=2); d.text((X,Y),t,font=F(28),fill=INK,anchor=a)
    X=X0+m.width+70; Y=Y0+8; g=gap or min(108,(m.height-60)//len(legend))
    for i,(a,b) in enumerate(legend): d.ellipse([X-27,Y,X+27,Y+54],fill=(166,28,34),outline='white',width=3); d.text((X,Y+25),str(i+1),font=F(29),fill='white',anchor='mm'); d.text((X+48,Y-8),a,font=F(35),fill=INK); d.text((X+48,Y+38),b,font=F(28),fill=(96,80,66)); Y+=g
    if beasts: d.ellipse([X-11,Y+12,X+11,Y+34],fill=(140,40,40),outline='white',width=3); d.text((X+48,Y),'Criaturas',font=F(30),fill=INK)
    return im
