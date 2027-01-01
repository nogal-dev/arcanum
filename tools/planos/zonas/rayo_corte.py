# The city of lightning from the side, cut open below the salt: python tools/planos/zonas/rayo_corte.py out.jpg
# Everything stands where the plan (rayo.py) has it from west to east, seen from the south, and up and down are on the same scale.
import math,random,sys
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
src=open('tools/planos/zonas/rayo.py',encoding='utf8').read(); R={'__name__':'plan'}; exec(src[:src.index('if CLEAN:')],R); R['draw']('day'); TW,OUT,seg=R['TW'],R['draw'].out,list(zip(R['TW'],R['TW'][1:])); mix=R['mix']
S=24; W,UP,DN=190,80,80; HT=[24,28,32,36,40,64]; DECK=1.6; CR=2; NEON=R['NEON']   # heights in squares of a metre and a half
def scene(dark=False):
    m=Image.new('RGB',(W*S,(UP+DN)*S)); d=ImageDraw.Draw(m); T=lambda x,z:(x*S,(UP-z)*S); P=lambda q:[T(*v) for v in q]; g=random.Random(3)
    for z in range(UP*S): d.line([0,z,W*S,z],fill=mix((30,30,74),(104,70,122),(z/UP/S)**1.6))
    d.rectangle([0,UP*S,W*S,(UP+DN)*S],fill=(22,20,30)); halo=[]; solid=Image.new('L',m.size); sl=ImageDraw.Draw(solid); glow=Image.new('RGB',m.size); gl=ImageDraw.Draw(glow)
    for _ in range(260): x,z=g.uniform(0,W),g.uniform(6,UP); r=g.choice((1,2,3)); d.ellipse([x*S-r,(UP-z)*S-r,x*S+r,(UP-z)*S+r],fill=(214,214,250))
    cl=Image.new('L',m.size); e=ImageDraw.Draw(cl)
    for _ in range(46): x,z,w=g.uniform(-5,W),g.uniform(66,82),g.uniform(8,22); e.ellipse([(x-w)*S,(UP-z-w*.2)*S,(x+w)*S,(UP-z+w*.2)*S],fill=170)
    m.paste((58,52,92),(0,0),cl.filter(ImageFilter.GaussianBlur(40))); d=ImageDraw.Draw(m)
    def box(a,b,c,z,**k): d.rectangle([T(a,z)[0],T(a,z)[1],T(b,c)[0],T(b,c)[1]],**k)
    def lamp(x,z,r,c): gl.ellipse([(x-r)*S,(UP-z-r)*S,(x+r)*S,(UP-z+r)*S],fill=c)
    # the sierra in the west, the shore in the east
    d.polygon(P([(-1,0),(-1,46),(4,38),(6,40),(9,24),(11,22),(13,9),(17,0)]),fill=(52,46,66),outline=(34,30,46)); d.polygon(P([(166,0),(172,.9),(180,1.3),(191,1.6),(191,-4),(166,-4)]),fill=(120,116,92))
    for x in(178,182.5,187): box(x-1.2,x+1.2,1.3,4.6,fill=((178,84,58),(70,126,122),(214,200,170))[int(x)%3],outline=(50,36,32),width=3)
    # under the street there is only salt, except at the far end
    for z in range(60): box(12,169,-z-1,-z,fill=mix((150,154,190),(22,20,30),min(1,(z/46)**.7)))
    for _ in range(170): x,z=g.uniform(14,167),g.uniform(-34,-3); d.regular_polygon((*T(x,z),g.uniform(.4,1.2)*S),6,rotation=g.uniform(0,60),outline=mix((176,180,212),(40,38,54),min(1,-z/34)),width=3)
    # the hollow under the salt
    CAVE=[(18,-CR),(16,-20),(13,-40),(17,-58),(22,-70),(36,-75),(48,-66),(58,-58),(64,-44),(70,-30),(77,-18),(78,-CR)]
    r=random.Random(8); q=[]
    for a,b in zip(CAVE,CAVE[1:]): n=max(1,int(math.dist(a,b)/3)); q+=[(a[0]+(b[0]-a[0])*i/n+r.uniform(-.8,.8)*(i>0),a[1]+(b[1]-a[1])*i/n+r.uniform(-.8,.8)*(i>0)) for i in range(n)]
    d.polygon(P(q+[CAVE[-1]]),fill=(28,44,66),outline=(74,84,112)); d.line(P(q+[CAVE[-1]]),fill=(86,96,124),width=8)
    for _ in range(150): x,z=g.uniform(0,W),g.uniform(-79,-4); k=g.uniform(.4,1.4); d.regular_polygon((*T(x,z),k*S),6,rotation=g.uniform(0,60),fill=(34,32,46)) if z<-50 and m.getpixel(tuple(int(v) for v in T(x,z)))==(22,20,30) else None
    TEAL=(130,255,224)
    def tower(n,low):
        if low and n<4: return
        x,y=TW[n]; h=HT[n]; big=n==5; r0=9 if big else 4.2; s=-1 if low else 1; z0=-CR if low else 0; r=lambda z:r0*(1-.46*z/h); c=(44,62,86) if low else (66,60,96); ed=(18,26,40) if low else (30,26,44)
        d.polygon(P([(x-r0,z0),(x+r0,z0),(x+r(h),z0+s*h),(x-r(h),z0+s*h)]),fill=c,outline=ed); d.polygon(P([(x+r0*.35,z0),(x+r0,z0),(x+r(h),z0+s*h),(x+r(h)*.35,z0+s*h)]),fill=mix(c,(0,0,0),.18)); d.line(P([(x-r0,z0),(x-r(h),z0+s*h),(x+r(h),z0+s*h),(x+r0,z0)]),fill=ed,width=5)
        low or sl.polygon(P([(x-r0,z0),(x+r0,z0),(x+r(h),z0+h),(x-r(h),z0+h)]),fill=255)
        for z in(h-2,h-4,h-6): d.line(P([(x-r(z)-.5,z0+s*z),(x+r(z)+.5,z0+s*z)]),fill=(206,150,90) if not low else (96,150,150),width=8)
        if big:                                                                # cut open: one stair from top to bottom
            w=lambda z:r(z)-1.2; d.polygon(P([(x-w(0),z0),(x+w(0),z0),(x+w(h-8),z0+s*(h-8)),(x-w(h-8),z0+s*(h-8))]),fill=(28,24,40) if not low else (14,32,42))
            fl=list(range(0,h-9,7))
            for i,z in enumerate(fl):
                b=z if not low else z+7; d.line(P([(x-w(b),z0+s*b),(x+w(b),z0+s*b)]),fill=(150,112,76) if not low else (80,120,120),width=7); zz=z0+s*b; up=4.2
                for k in range(-3,4):
                    X=x+k*w(b)*.27
                    if abs(k)<1 or i==len(fl)-1 and low: continue
                    if low: box(X-.55,X+.55,zz+.3,zz+2.6,fill=(60,150,146),outline=(160,255,236),width=3); d.ellipse([*T(X-.25,zz+2.2),*T(X+.25,zz+1.7)],fill=(226,216,196)); box(X-.25,X+.25,zz+.6,zz+1.7,fill=(196,190,176)); lamp(X,zz+1.4,1.6,(8,60,54))
                    elif i<4: box(X-.6,X+.6,zz+.2,zz+1.1,fill=(122,84,56)); i==0 or dark or (d.ellipse([*T(X-.3,zz+2),*T(X+.3,zz+1.1)],fill=(255,206,104)),lamp(X,zz+1.6,1.6,(90,56,16)))
                    else: box(X-.5,X+.5,zz+.2,zz+3,fill=(150,136,246),outline=(226,220,255),width=3); lamp(X,zz+1.6,2,(54,46,120))
            box(x-.8,x+.8,-CR if not low else z0-h+10,h-8 if not low else z0,fill=(20,18,30) if not low else (12,26,34))
            zA,zB=(0,h-8) if not low else (-CR-h+10,-CR); k=zA
            while k<zB: d.line(P([(x-.8,k),(x+.8,k)]),fill=(226,178,96),width=5); k+=.8
            d.line(P([(x-.8,zA),(x-.8,zB)]),fill=(226,178,96),width=5); d.line(P([(x+.8,zA),(x+.8,zB)]),fill=(226,178,96),width=5)
        else:
            for i in range(1,int((h-8)/3)): z=z0+s*i*3; on=(i*3+n)%5<3 and not dark; t=low and (i+n)%3; box(x-.5,x+.5,z-.6,z+.6,fill=(TEAL if t else (24,34,48)) if low else ((255,206,110) if on else (30,26,40))); (lamp(x,z,2,(10,80,70)) if t else None) if low else (lamp(x,z,1.8,(84,52,16)) if on else None)
        k=2.9 if big else 1.7; z=z0+s*(h+k*.8); d.ellipse([*T(x-k,z+k),*T(x+k,z-k)],fill=(70,64,96) if dark and not low else (236,230,255) if not low else (96,104,160),outline=(214,160,92),width=8); dark or lamp(x,z,k*3.4,(92,78,180) if not low else (16,26,60))
        if big and not low:                                                    # the winged ones' landing, just under the light
            box(x-10,x+10,h-9,h-8.2,fill=(142,102,64),outline=(50,36,32),width=4); d.line(P([(x-10,h-9),(x-5.6,h-13)]),fill=(110,78,50),width=10); d.line(P([(x+10,h-9),(x+5.6,h-13)]),fill=(110,78,50),width=10)
    def street(a,b,i):
        x0,x1=sorted((a[0],b[0])); k=x0
        while k<x1: box(k,k+.35,0,DECK,fill=(74,52,40)); k+=2.4
        box(x0,x1,DECK-.35,DECK+.15,fill=(150,108,68),outline=(56,38,30),width=2); n=5
        za=zb=8.5; p=[(x0+(x1-x0)*j/n,8.2) for j in range(n+1)]
        for u,v in zip(p,p[1:]):                                               # strings of bulbs
            q=[(u[0]+(v[0]-u[0])*k/8,8.2-1.1*math.sin(k/8*math.pi)) for k in range(9)]; d.line(P(q),fill=(50,36,34),width=4,joint='curve')
            for X,Z in q: d.ellipse([*T(X-.2,Z+.2),*T(X+.2,Z-.2)],fill=(84,74,70) if dark else (255,234,180)); dark or lamp(X,Z,1,(70,50,20))
        for u in p[1:-1]: box(u[0]-.12,u[0]+.12,DECK,8.4,fill=(66,46,40))
    def house(o,far,low,k):
        x,y,w,h,t,c,sd,kind,lit=o; old=kind=='old'; kind=None if old else kind; i_,dd=R['near'](x,y)
        if low and (i_<3 or i_==3 and dd>34): return
        w=abs(w*math.cos(t))+abs(h*math.sin(t)); fl=dict(game=6,game2=5,show=6,inn=6,inn2=5,mart=4,tav=3,hire=4,guild=4).get(kind,3) if kind else 1+(k%3>0); H=fl*2.1; s=-1 if low else 1; z0=-CR if low else DECK
        if low and i_==3:                                                      # still being built
            for u in(-w/2,0,w/2): d.line(P([(x+u,-CR),(x+u,-CR-H)]),fill=(170,124,76),width=5)
            for z in range(fl+1): d.line(P([(x-w/2,-CR-z*2.1),(x+w/2,-CR-z*2.1)]),fill=(170,124,76),width=5)
            return
        c=mix(mix(c,(36,64,76),.7) if low else mix(c,(40,34,58),.22),(70,52,98) if not low else (26,42,62),far*.45); ed=mix(c,(0,0,0),.5)
        if not low: [box(x+u-.15,x+u+.15,0,DECK,fill=(60,42,36)) for u in(-w/2+.3,0,w/2-.3)]
        box(x-w/2,x+w/2,min(z0,z0+s*H),max(z0,z0+s*H),fill=c,outline=ed,width=3); (k%4 and not kind) or not low and box(x-w/2,x+w/2,z0+H,z0+H+1.3,fill=mix(c,(255,255,255),.1),outline=ed,width=3)
        if k%4 and not kind: d.polygon(P([(x-w/2-.4,z0+s*H),(x,z0+s*(H+1.7)),(x+w/2+.4,z0+s*H)]),fill=mix(c,(20,16,30),.3),outline=ed)
        low or (sl.rectangle([*T(x-w/2,z0+H+(0 if k%4 else 1.3)),*T(x+w/2,0)],fill=255),sl.polygon(P([(x-w/2-.4,z0+H),(x,z0+H+1.7),(x+w/2+.4,z0+H)]),fill=255) if k%4 else None)
        for f in range(fl):
            for j in range(max(1,int(w/2.2))):
                X=x-w/2+(j+.5)*w/max(1,int(w/2.2)); Z=z0+s*(f*2.1+1.05)
                if low and (f+j+k)%3: box(X-.42,X+.42,Z-.8,Z+.8,fill=(22,40,50),outline=(74,120,122),width=2)   # a bed still waiting
                elif low: box(X-.42,X+.42,Z-.8,Z+.8,fill=(62,150,146),outline=(150,246,226),width=2); d.ellipse([*T(X-.2,Z+.55),*T(X+.2,Z+.15)],fill=(220,212,194)); box(X-.2,X+.2,Z-.6,Z+.15,fill=(180,178,168)); lamp(X,Z,1.2,(6,44,40))
                else: on=lit and (j+f+k)%3 and not dark; box(X-.35,X+.35,Z-.45,Z+.45,fill=(255,206,110) if on else (34,28,40)); on and lamp(X,Z,1.2,(60,38,10))
        if kind and not low: pass
        if lit and not low and not old:                                                    # the signs: glass tubes with a bolt inside
            r=random.Random(k*7+3); ne=NEON[R['LOOK'][kind][1]] if kind else r.choice(NEON); cc=mix(ne,(40,36,50),.8) if dark else ne; Z=z0+H+1.3; qs=[]
            if kind in('game','game2'):                                        # the wheel, standing up over the door
                u=3.6 if kind=='game' else 2.8; c0=(x,Z+u+.6); n=12
                for a in range(n): cw_=((206,44,54),(34,26,34))[a%2] if kind=='game' else ((214,150,54),(70,34,40))[a%2]; d.pieslice([*T(c0[0]-u,c0[1]+u),*T(c0[0]+u,c0[1]-u)],a*30,a*30+30,fill=mix(cw_,(30,26,40),.7) if dark else cw_)
                sl.ellipse([*T(c0[0]-u,c0[1]+u),*T(c0[0]+u,c0[1]-u)],fill=255); box(x-.3,x+.3,Z,Z+.8,fill=ed); qs=[[(c0[0]+u*v*math.cos(a*math.pi/16),c0[1]+u*v*math.sin(a*math.pi/16)) for a in range(33)] for v in(1,.45)]
            elif kind=='show': qs=[[(x,Z)]+[(x+w*.42*v*math.cos(a*math.pi/12),Z+6*v*math.sin(a*math.pi/12)) for a in range(13)]+[(x,Z)] for v in(1,.6)]+[[(x,Z),(x+w*.42*math.cos(a),Z+6*math.sin(a))] for a in(.6,1.1,1.57,2.04,2.54)]
            elif kind in('inn','inn2'): qs=[[(x-w*.34,Z),(x-w*.34,Z+2.4),(x,Z+4),(x+w*.34,Z+2.4),(x+w*.34,Z),(x-w*.34,Z)],[(x-w*.2,Z+1),(x+w*.2,Z+1)]]
            elif kind=='mart': qs=[[(x-w*.44,Z),(x-w*.3,Z+2.6),(x+w*.3,Z+2.6),(x+w*.44,Z),(x-w*.44,Z)]]; box(x-w*.28,x+w*.28,Z+.4,Z+2.2,fill=(60,56,90) if dark else (150,136,246))
            elif kind=='tav': qs=[[(x-1,Z+.3),(x-1,Z+2.6),(x+1,Z+2.6),(x+1,Z+.3),(x-1,Z+.3)],[(x+1,Z+2.1),(x+1.9,Z+2.1),(x+1.9,Z+.9),(x+1,Z+.9)]]
            elif kind: qs=[[(x-w*.3,Z+.3),(x-w*.3,Z+2),(x+w*.3,Z+2),(x+w*.3,Z+.3),(x-w*.3,Z+.3)]]
            elif k%5==0: qs=[[(x-w/2-.3,z0+H+.1),(x,z0+H+1.8),(x+w/2+.3,z0+H+.1)]]
            elif k%5==1: qs=[[(x-w/2,z0+2.1),(x+w/2,z0+2.1)]]
            if kind: qs+=[[(u,z0+.4),(u,z0+H+.8)] for u in(x-w/2+.3,x+w/2-.3)]+[[(x-w/2,z0+2.2),(x+w/2,z0+2.2)]]
            for q in qs:
                sl.line(P(q),fill=255,width=12 if kind else 7,joint='curve'); d.line(P(q),fill=cc,width=12 if kind else 7,joint='curve'); dark or d.line(P(q),fill=mix(ne,(255,255,255),.65),width=4,joint='curve')
            if not dark and qs: halo.append((x,Z+2 if kind else z0+H,(6+w*.4) if kind else 6,mix((0,0,0),ne,.55 if kind else .2)))
    # what is farther north goes first
    todo=[(TW[n][1],0,n) for n in range(6)]+[((a[1]+b[1])/2,1,(a,b,i)) for i,(a,b) in enumerate(seg)]+[(o[1],2,(o,k)) for k,o in enumerate(OUT)]
    for low in(True,False):
        for y,kind,v in sorted(todo,key=lambda t:t[0]):
            far=max(0,min(1,(100-y)/60))
            if kind==0: tower(v,low)
            elif kind==2: house(v[0],far,low,v[1])
            elif not low: street(*v)
            elif low and v[2]>2: a,b,i=v; x0,x1=sorted((a[0],b[0])); x1=min(x1,67); box(x0,x1,-CR-7.3,-CR-6.9,fill=(112,92,70),outline=(40,40,48),width=2)
        if low:                                                                # the salt: hard as glass, with a finger of water on top
            cr=Image.new('L',m.size); ImageDraw.Draw(cr).rectangle([*T(12,0),*T(169,-CR)],fill=205); m.paste((188,194,226),(0,0),cr); d=ImageDraw.Draw(m)
            for x in range(14,169,5): d.line(P([(x,0),(x+g.uniform(-.8,.8),-CR)]),fill=(150,156,200),width=3)
    x,r6=TW[5][0],7.8                                                          # the great tower goes through it
    box(x-r6,x+r6,-CR,0,fill=(28,24,40)); CAGE=-9; box(x-.8,x+.8,-CR,.1,fill=(20,18,30)); [d.line(P([(x-.8,-k*.7),(x+.8,-k*.7)]),fill=(226,178,96),width=5) for k in range(3)]; [d.line(P([(x+u,-CR),(x+u,0)]),fill=(226,178,96),width=5) for u in(-.8,.8)]
    box(x-.95,x+.95,CAGE-1.3,CAGE+1.5,fill=(122,84,56),outline=(240,196,120),width=5); d.line(P([(x,CAGE+1.5),(x,HT[5]-8)]),fill=(250,214,140),width=3); box(x-.7,x+.7,CAGE-.9,CAGE-.3,fill=(206,200,186),outline=(60,40,34),width=2)   # the lift, with somebody lying on it
    d.line(P([(12,.05),(169,.05)]),fill=(120,150,214),width=7)
    for i,(a,b) in enumerate(seg):
        (xa,za),(xb,zb)=(a[0]-1.5,HT[i]-3),(b[0]+(1.5 if i<4 else 5.6),HT[i+1]-3 if i<4 else 48); sag=5
        for o in(0,-1.6): q=[(xa+(xb-xa)*k/24,za+(zb-za)*k/24+o-sag*math.sin(k/24*math.pi)) for k in range(25)]; d.line(P(q),fill=(44,30,30),width=13,joint='curve'); d.line(P(q),fill=(226,146,78),width=7,joint='curve')
        if not dark and i in(1,2,4): r=random.Random(i); z=[(u,v+1.6+r.uniform(-.5,.5)) for u,v in q]; gl.line(P(z),fill=(130,112,236),width=70,joint='curve'); d.line(P(z),fill=(176,160,255),width=15,joint='curve'); d.line(P(z),fill='white',width=7,joint='curve')
    # the map-maker's hut with its wire; people, and the one out alone with a rod
    box(46.5,51.5,1,3.4,fill=(112,104,98),outline=(44,30,28),width=3); [box(u,u+.3,0,1,fill=(60,42,36)) for u in(46.8,51)]; d.line(P([(51.5,3.2),(53.4,2.6),(53.9,0),(53.9,-CR)]),fill=(244,156,80),width=6,joint='curve')
    def man(x,z,c): d.polygon(P([(x-.38,z),(x+.38,z),(x+.16,z+.85),(x-.16,z+.85)]),fill=c,outline=(30,20,24)); d.ellipse([*T(x-.2,z+1.2),*T(x+.2,z+.8)],fill=(232,190,150),outline=(30,20,24))
    for x in(66,70,88,91,113,117,130,133.5,152,156): man(x,DECK+.15,g.choice(((150,60,50),(70,96,140),(170,130,70),(90,120,90))))
    man(163.6,.05,(176,40,40)); man(15.2,.05,(170,130,70)); d.line(P([(15.5,.8),(16.6,3.6)]),fill=(244,190,110),width=6)
    for a,b,sd in() if dark else (((62,82),(55,HT[4]+2.4),2),((22,82),(30,HT[5]+5),7),((120,82),(112,HT[2]+2),11)):
        r=random.Random(sd); n=12; z=[(a[0]+(b[0]-a[0])*i/n+r.uniform(-1.6,1.6)*(0<i<n),a[1]+(b[1]-a[1])*i/n) for i in range(n+1)]
        gl.line(P(z),fill=(110,92,210),width=60,joint='curve'); d.line(P(z),fill=(160,142,255),width=20,joint='curve'); d.line(P(z),fill='white',width=9,joint='curve')
    m0=m; sl.rectangle([*T(0,-CR),*T(W,-DN)],fill=255)
    for o in(0,1,2):
        gw=Image.new('RGB',m.size); e=ImageDraw.Draw(gw); [e.ellipse([*T(x-k,z+k),*T(x+k,z-k)],fill=c) for x,z,k,c in halo[o::3]]; m=ImageChops.screen(m,gw.filter(ImageFilter.GaussianBlur(70)))
    m=Image.composite(Image.blend(m0,m,.22),m,solid)
    return ImageChops.screen(m,glow.filter(ImageFilter.GaussianBlur(34)))
m=scene(); off=scene(True)
F=lambda z:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z); INK=(44,34,30); X0,Y0=150,110; w,h=m.width//2,m.height//2
im=Image.new('RGB',(X0+w+40,Y0+h+860),(252,244,228)); im.paste(m.resize((w,h),Image.LANCZOS),(X0,Y0)); d=ImageDraw.Draw(im); d.rectangle([X0,Y0,X0+w,Y0+h],outline=(66,48,38),width=6); d.text((X0,20),'La ciudad del rayo, cortada de lado',font=F(54),fill=INK)
for k in(-90,-60,-30,0,30,60,90): y=Y0+(UP-k/1.5)*12; d.line([X0-22,y,X0,y],fill=INK,width=4); d.text((X0-28,y),f'{abs(k)} m',font=F(28),fill=INK,anchor='rm')
def tag(x,z,tx,tz,t,a='lm'):
    p,q=(X0+x*12,Y0+(UP-z)*12),(X0+tx*12,Y0+(UP-tz)*12); b=d.textbbox(q,t,font=F(30),anchor=a); d.line([p,q],fill=(255,226,150),width=4); d.ellipse([p[0]-8,p[1]-8,p[0]+8,p[1]+8],fill=(255,226,150)); d.rectangle([b[0]-12,b[1]-8,b[2]+12,b[3]+10],fill=(252,246,228),outline=(92,70,48),width=2); d.text(q,t,font=F(30),fill=INK,anchor=a)
tag(40,55.4,64,66,'Donde se posan los alados'); tag(35,38,64,58.5,'El rayo guardado'); tag(69,31.6,84,54,'Los cables llevan cada rayo a la grande'); tag(163,26.5,172,42,'La más vieja: 36 m','mm')
tag(31,-9,80,-62,'El montacargas baja tanto como sube'); tag(44,-5,80,-52,'Gente dormida, y camas esperando'); tag(61,-6,80,-42,'Lo que están ampliando'); tag(125,-12,125,-26,'Aquí debajo solo hay sal','mm'); tag(163.6,.6,176,12,'Tú','mm')
Y=Y0+h+30; H=720; cw=(w-40)//2
def crop(src,x,z,ww,px,t,s):
    hh=ww*H/cw; c=src.crop((int(x*S),int((UP-z)*S),int((x+ww)*S),int((UP-z+hh)*S))).resize((cw,H),Image.LANCZOS); d.text((px,Y),t,font=F(36),fill=INK); d.text((px,Y+48),s,font=F(28),fill=(96,80,66)); im.paste(c,(px,Y+100)); d.rectangle([px,Y+100,px+cw,Y+100+H],outline=(66,48,38),width=5)
crop(m,96,34,62,X0,'La calle, de cerca','Los locales grandes, el doble de altos que las casas'); crop(off,12,24,78,X0+cw+40,'El apagón','Arriba se apaga todo. Abajo, no')
im.save(sys.argv[1],quality=90); print(im.size)
