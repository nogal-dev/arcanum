# The double Aro, moving: python tools/planos/colegio_aro.py <day | night | fire> out.gif [frames.png], or ranks out.jpg
import sys,math
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
Z=2; W,H=720,540; TW=300; CX,GY=340,452; INK=(52,40,36); PAP=(251,244,226); F=lambda z: ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z)
HC=192; OUT=(232,192,24); INN=(190.4,156,17)                       # the rings' middle over the ground; outer radius, inner radius, half their depth
def pr(x,y,z): s=.9*900/(900-z); return ((CX+x*s)*Z,(GY-y*s+z*.18)*Z)
def back():
    im=Image.new('RGB',(W*Z,H*Z)); d=ImageDraw.Draw(im)
    for y in range(H*Z): t=min(1,y/(430*Z)); d.line([(0,y),(W*Z,y)],fill=tuple(int(a+(b-a)*t) for a,b in zip((112,158,202),(238,228,202))))
    for i in range(12): h=16+24*math.sin(i/11*math.pi); d.rectangle([(596+i*10)*Z,(418-h)*Z,(604+i*10)*Z,430*Z],fill=(172,180,188))
    d.polygon([(0,424*Z),(200*Z,414*Z),(480*Z,424*Z),(W*Z,418*Z),(W*Z,H*Z),(0,H*Z)],fill=(142,160,92))
    a,b=pr(0,0,0); d.ellipse([a-268*Z,b-54*Z,a+268*Z,b+66*Z],fill=(196,186,164),outline=(120,110,98),width=2*Z); d.ellipse([a-150*Z,b-26*Z,a+150*Z,b+36*Z],outline=(150,140,124),width=2*Z)
    for x,y in((40,440),(76,470),(20,500),(690,470),(660,510)):
        d.rectangle([(x-2)*Z,(y-14)*Z,(x+2)*Z,y*Z],fill=(98,72,50)); d.ellipse([(x-14)*Z,(y-42)*Z,(x+14)*Z,(y-10)*Z],fill=(84,116,64),outline=(42,62,38),width=Z)
    return im
def faces(ring,ang,col,n=56,tip=0):       # tip: lying down at night, its back (the floor) going under
    R,r,e=ring; c,s=math.cos(ang),math.sin(ang); out=[]; tc,ts=math.cos(tip),math.sin(tip)
    def lie(x,y,z): return (x,y*tc+z*ts,-y*ts+z*tc)
    def pt(q,a,z): x,y=q*math.cos(a),HC+q*math.sin(a); x,y,z=x*c+z*s,y-HC,-x*s+z*c; x,y,z=lie(x,y,z); return (x,y+HC-z*.28*ts,z)          # lying, drawn as if seen from a little higher, or it would be a line
    for i in range(n):
        a,b=2*math.pi*i/n,2*math.pi*(i+1)/n; m=(a+b)/2
        if HC+R*math.sin(m)<1: continue
        for k,(q,nm) in enumerate(((((R,a,e),(R,b,e),(r,b,e),(r,a,e)),(s,0,c)),(((R,a,-e),(R,b,-e),(r,b,-e),(r,a,-e)),(-s,0,-c)),(((R,a,e),(R,b,e),(R,b,-e),(R,a,-e)),(math.cos(m)*c,math.sin(m),-math.cos(m)*s)),(((r,a,e),(r,b,e),(r,b,-e),(r,a,-e)),(-math.cos(m)*c,-math.sin(m),math.cos(m)*s)))):
            nm=lie(*nm); p=[pt(*t) for t in q]; mid=[sum(t[j] for t in p)/4 for j in range(3)]; v=(-mid[0],380-mid[1],900-mid[2])
            if sum(v[j]*nm[j] for j in range(3))<=0: continue
            l=max(0,nm[0]*-.35+nm[1]*.62+nm[2]*.7); sh=.52+.5*l; out.append((mid[2],[pr(*t) for t in p],tuple(min(255,int(x*sh*(1 if i%2 else .96))) for x in col),k<2 and i%2==0,pr(*mid)))
    return out
def rings(d,ang,only=False,tip=0):
    f=faces(INN,ang,(120,146,196),tip=tip); f=f if only else f+faces(OUT,0,(232,222,200))
    for _,p,c,win,m in sorted(f,key=lambda t:t[0]):
        d.polygon(p,fill=c); d.line(p+[p[0]],fill=tuple(int(v*.6) for v in c),width=1)
        if win: d.ellipse([m[0]-3.4*Z,m[1]-4*Z,m[0]+3.4*Z,m[1]+4*Z],fill=(250,224,140),outline=INK)
def runes(im,g):
    # the Grand Master's circle, cut in the ground right under the ring that turns: it also marks where nobody should stand
    x,y=pr(0,0,0); y+=4*Z; el=lambda d,k,c,w: d.ellipse([x-k*Z,y-k*.23*Z,x+k*Z,y+k*.23*Z],outline=c,width=w)
    def cut(d,c,w):
        el(d,106,c,w); el(d,82,c,w); el(d,40,c,w)
        for i in range(20):
            a=2*math.pi*i/20; q=lambda r,b:(x+r*math.cos(b)*Z,y+r*.23*math.sin(b)*Z)
            d.line([q(87,a-.05),q(101,a),q(87,a+.05)] if i%3==0 else [q(87,a),q(101,a)] if i%3==1 else [q(101,a-.06),q(94,a),q(101,a+.06)],fill=c,width=w)
        for i in range(5): a=2*math.pi*i/5+.3; b=a+4*math.pi/5; d.line([q0(82,a),q0(82,b)],fill=c,width=w)
    q0=lambda r,b:(x+r*math.cos(b)*Z,y+r*.23*math.sin(b)*Z)
    d=ImageDraw.Draw(im); d.ellipse([x-110*Z,y-25*Z,x+110*Z,y+25*Z],fill=(150,142,132),outline=(110,100,90),width=Z)
    m=Image.new('L',im.size); cut(ImageDraw.Draw(m),255,3*Z); im.paste((90,190,255),(0,0),m.filter(ImageFilter.GaussianBlur(5*Z)).point(lambda v:min(255,int(v*(1.3+1.6*g))))); cut(ImageDraw.Draw(im),(214,242,255),Z)
def scene(bg,ang,ghost=0,glow=0,beam=0,tip=0):
    im=bg.copy(); d=ImageDraw.Draw(im)
    runes(im,glow)
    rings(d,ang,tip=tip)
    x,y=pr(0,HC+232,0); d.rectangle([x-17*Z,y-17*Z,x+17*Z,y+3*Z],fill=(236,214,160),outline=INK,width=Z); d.polygon([(x-23*Z,y-17*Z),(x+23*Z,y-17*Z),(x,y-36*Z)],fill=(150,60,46),outline=INK); d.rectangle([x-4*Z,y-12*Z,x+4*Z,y-4*Z],fill=(250,224,140),outline=INK)     # the Grand Master's house
    for k in range(1,ghost+1): g=im.copy(); rings(ImageDraw.Draw(g),ang-k*.42); im=Image.blend(im,g,.42)
    for sg in(-1,1):
        x,y=pr(sg*146,0,0); d=ImageDraw.Draw(im); d.polygon([(x-32*Z,y+8*Z),(x+32*Z,y+8*Z),(x+25*Z,y-34*Z),(x-25*Z,y-34*Z)],fill=(180,170,152),outline=INK); d.polygon([(x-10*Z,y+8*Z),(x-10*Z,y-10*Z),(x,y-20*Z),(x+10*Z,y-10*Z),(x+10*Z,y+8*Z)],fill=(70,48,38))
    for i,x in enumerate((-215,-196,200,222,246)): a,b=pr(x,0,40); d.polygon([(a-4*Z,b),(a+4*Z,b),(a+2*Z,b-10*Z),(a-2*Z,b-10*Z)],fill=((60,80,140),(140,70,52),(70,110,80))[i%3]); d.ellipse([a-2.6*Z,b-15*Z,a+2.6*Z,b-10*Z],fill=(232,196,160))
    if glow or beam:
        x,y=pr(0,HC,0); L=Image.new('L',im.size); e=ImageDraw.Draw(L); r=(12+92*glow)*Z; e.ellipse([x-r,y-r,x+r,y+r],fill=int(235*min(1,glow*1.3)))
        if beam: tx,ty=652*Z,404*Z; w=26*Z*beam; e.polygon([(x,y-w),(x,y+w),(tx,ty+w*.3),(tx,ty-w*.3)],fill=255); e.ellipse([tx-40*Z*beam,ty-22*Z*beam,tx+40*Z*beam,ty+22*Z*beam],fill=255)
        im=Image.blend(im,Image.new('RGB',im.size,(34,32,62)),.42*min(1,glow+beam)); im.paste((255,214,120),(0,0),L.filter(ImageFilter.GaussianBlur(16*Z))); im.paste((255,252,232),(0,0),L.filter(ImageFilter.GaussianBlur(4*Z)).point(lambda v:int(max(0,v-90)*1.5)))
    return im.resize((W,H),Image.BILINEAR)
ROOMS=[(-36,36,(238,206,160)),(36,53,(214,150,120)),(53,80,(142,184,226)),(80,99,(226,240,232)),(99,126,(190,206,176)),(126,153,(238,182,122)),(153,180,(214,206,226)),(180,207,(236,206,150)),(207,234,(188,162,220)),(234,280,(214,184,146)),(280,307,(170,204,140)),(307,324,(206,176,196))]
def above(ang,tip=0):
    im=Image.new('RGB',(TW*Z,H*Z),(142,160,92)); d=ImageDraw.Draw(im); x,y,k=TW/2,280,.56; d.ellipse([(x-138)*Z,(y-138)*Z,(x+138)*Z,(y+138)*Z],fill=(196,186,164),outline=(120,110,98),width=2*Z)
    for h in range(12): a=math.pi*2*h/12; q=lambda r:((x+r*math.cos(a))*Z,(y+r*math.sin(a))*Z); u=q(124); d.ellipse([u[0]-6*Z,u[1]-6*Z,u[0]+6*Z,u[1]+6*Z],fill=(240,234,216),outline=INK,width=Z)
    def bar(R,e,t,c): co,si=math.cos(t),math.sin(t); d.polygon([((x+(u*co-v*si)*k)*Z,(y+(u*si+v*co)*k)*Z) for u,v in((-R,-e),(R,-e),(R,e),(-R,e))],fill=c,outline=INK)
    d.ellipse([(x-60)*Z,(y-60)*Z,(x+60)*Z,(y+60)*Z],fill=(150,142,132),outline=(120,206,255),width=2*Z); d.ellipse([(x-46)*Z,(y-46)*Z,(x+46)*Z,(y+46)*Z],outline=(120,206,255),width=Z)
    if tip:
        sy=max(.09,math.sin(tip)); q=lambda R,a:((x+R*k*math.sin(a))*Z,(y+R*k*math.cos(a)*sy)*Z)
        for a,b,c in ROOMS: a,b=math.radians(a),math.radians(b); n=12; p=[q(190,a+(b-a)*i/n) for i in range(n+1)]+[q(112,b-(b-a)*i/n) for i in range(n+1)]; d.polygon(p,fill=c); d.line(p+[p[0]],fill=INK,width=Z)
    else: bar(190,17,ang,(120,146,196))
    bar(232,24,0,(232,222,200)); d.polygon([((x-13)*Z,(y-15)*Z),((x+13)*Z,(y-15)*Z),((x+13)*Z,(y+15)*Z),((x-13)*Z,(y+15)*Z)],fill=(150,60,46),outline=INK)
    for sg in(-1,1): bx=x+sg*146*k; d.rectangle([(bx-22)*Z,(y-20)*Z,(bx+22)*Z,(y+20)*Z],fill=(180,170,152),outline=INK,width=Z)
    d.text((x*Z,36*Z),'desde arriba',font=F(19*Z),fill=INK,anchor='mm'); d.text((x*Z,470*Z),'de noche se tumba:\nse ve entero desde el cielo' if tip else 'el de dentro es la aguja\nde un reloj',font=F(17*Z),fill=INK,anchor='mm',align='center'); return im.resize((TW,H),Image.LANCZOS)
def ranks(out):
    # cut open, with a class in each stretch and a rank for each height
    w,h=1180,860; im=Image.new('RGB',(w*Z,h*Z),(251,244,226)); d=ImageDraw.Draw(im); cx,g,k=420,700,1.5; cy=g-192*k; P=lambda r,a:((cx+r*k*math.sin(a))*Z,(cy+r*k*math.cos(a))*Z)   # a: from the bottom up
    d.rectangle([0,60*Z,840*Z,g*Z],fill=(176,204,222)); d.rectangle([0,g*Z,840*Z,h*Z],fill=(126,96,70)); d.rectangle([0,g*Z,840*Z,(g+7)*Z],fill=(142,160,92))
    def band(R,r,a,b,c,o=INK): n=max(2,int(abs(b-a)*30)); d.polygon([P(R,a+(b-a)*i/n) for i in range(n+1)]+[P(r,b-(b-a)*i/n) for i in range(n+1)],fill=c,outline=o,width=2*Z)
    lo=math.radians(25); hi=math.radians(160); C=[(150,190,120),(120,166,214),(170,140,206),(226,160,96)]; st=(hi-lo)/4
    band(232,192,-lo,lo,(72,54,48))
    for i in range(-3,4): a=lo*i/4; p,q=P(230,a),P(194,a); d.line([p,q],fill=(150,130,116),width=3*Z)
    for sg in(-1,1):
        for i,c in enumerate(C):
            for j in range(3):
                a=lo+st*i+st*j/3; b=a+st/3; band(232,192,sg*a,sg*b,(206,196,176)); band(227,197,sg*(a+.012),sg*(b-.012),c)
                m=(a+b)/2
                for t in(-.05,.0,.05): f,e=P(226,sg*(m+t)),P(212,sg*(m+t)); d.line([f,e],fill=(60,56,90),width=4*Z); d.ellipse([e[0]-4*Z,e[1]-4*Z,e[0]+4*Z,e[1]+4*Z],fill=(240,206,170),outline=INK)
    band(236,188,hi,2*math.pi-hi,(236,206,110)); 
    for i in range(10): a=math.pi+(i-4.5)*.055; e=P(214,a); d.ellipse([e[0]-5*Z,e[1]-5*Z,e[0]+5*Z,e[1]+5*Z],fill=(150,34,34),outline=INK)
    d.ellipse([(cx-190.4*k)*Z,(cy-190.4*k)*Z,(cx+190.4*k)*Z,(cy+190.4*k)*Z],outline=INK,width=2*Z,fill=(120,146,196)); d.ellipse([(cx-156*k)*Z,(cy-156*k)*Z,(cx+156*k)*Z,(cy+156*k)*Z],outline=INK,width=2*Z,fill=(176,204,222))
    m=Image.new('L',im.size); ImageDraw.Draw(m).rectangle([(cx-76*k)*Z,(g-5)*Z,(cx+76*k)*Z,(g+5)*Z],fill=255); im.paste((90,200,255),(0,0),m.filter(ImageFilter.GaussianBlur(7*Z))); d=ImageDraw.Draw(im); d.rectangle([(cx-76*k)*Z,(g-2)*Z,(cx+76*k)*Z,(g+2)*Z],fill=(224,246,255))
    d.text((30*Z,14*Z),'El Aro por dentro: cuanto más rango, más arriba tienes clase',font=F(28*Z),fill=INK)
    d.text((cx*Z,(cy-14)*Z),'el que gira',font=F(26*Z),fill=INK,anchor='mm'); d.text((cx*Z,(cy+20)*Z),'lo mueve el Gran Maestro',font=F(18*Z),fill=INK,anchor='mm')
    def lab(r,a,y,t,u,c):
        p=P(r,a); d.line([p,(862*Z,y*Z)],fill=INK,width=2*Z); d.ellipse([p[0]-5*Z,p[1]-5*Z,p[0]+5*Z,p[1]+5*Z],fill=INK); d.rectangle([862*Z,(y-14)*Z,886*Z,(y+14)*Z],fill=c,outline=INK,width=2*Z); d.text((898*Z,(y-2)*Z),t,font=F(23*Z),fill=INK,anchor='lm'); d.text((898*Z,(y+22)*Z),u,font=F(16*Z),fill=(96,78,68),anchor='lm')
    lab(212,math.radians(171),100,'El cónclave','y el Gran Maestro, arriba del todo',(236,206,110))
    for i,(n,u) in reversed(list(enumerate((('Aspirante','los que acaban de llegar'),('Discípulo','segundo rango'),('Erudito','tercer rango'),('Maestro','cuarto rango'))))): lab(230,lo+st*(i+.5),(600,470,335,215)[i],n,u,C[i])
    p=((cx+70*k)*Z,g*Z); d.line([p,(862*Z,712*Z)],fill=INK,width=2*Z); d.rectangle([862*Z,698*Z,886*Z,726*Z],fill=(120,206,255),outline=INK,width=2*Z); d.text((898*Z,710*Z),'Círculo de runas',font=F(23*Z),fill=INK,anchor='lm'); d.text((898*Z,734*Z),'le ayuda a sostenerlo',font=F(16*Z),fill=(96,78,68),anchor='lm')
    lab(214,math.radians(9),805,'Lo enterrado','justo debajo de las runas',(72,54,48))
    im.resize((w,h),Image.LANCZOS).save(out,quality=90)
if sys.argv[1]=='ranks': ranks(sys.argv[2]); sys.exit()
bg=back(); fr=[]
if sys.argv[1]=='day':
    n=60
    for i in range(n): a=math.pi*i/n; o=Image.new('RGB',(W+TW+8,H),(251,244,226)); o.paste(scene(bg,a),(0,0)); o.paste(above(a),(W+8,0)); fr.append(o)
    dur=80
elif sys.argv[1]=='night':
    import random; random.seed(3); st=[(random.randrange(W),random.randrange(300),random.random()) for _ in range(90)]; ease=lambda t:t*t*(3-2*t); n=96
    for i in range(n):
        t=0 if i<10 else ease((i-10)/28) if i<38 else 1 if i<62 else ease(1-(i-62)/26) if i<88 else 0
        o=Image.new('RGB',(W+TW+8,H),PAP); a=scene(bg,0,tip=t*math.pi/2+1e-4); b=above(0,t*math.pi/2+1e-4)
        m=Image.new('RGB',a.size,(16,22,58)); L=a.convert('RGB').split(); lit=Image.new('L',a.size,0); px=ImageChops.multiply(L[0].point(lambda v:255 if v>240 else 0),L[2].point(lambda v:255 if 95<v<190 else 0)); a2=Image.blend(a,m,.66*t); a2.paste((255,228,140),(0,0),px.filter(ImageFilter.GaussianBlur(1.6)).point(lambda v:int(min(255,v*1.6)*t))); d=ImageDraw.Draw(a2)
        for x,y,q in st:
            if t>.5 and a.getpixel((x,y))[2]>a.getpixel((x,y))[0]+22 and y<300 and abs(a.getpixel((x,y))[1]-a.getpixel((2,y))[1])<4: v=int(90+165*q*(t-.5)*2); d.ellipse([x-1,y-1,x+1,y+1],fill=(v,v,min(255,v+20)))
        o.paste(a2,(0,0)); o.paste(Image.blend(b,Image.new('RGB',b.size,(16,22,58)),.34*t),(W+8,0)); fr.append(o)
    dur=80
else:
    a=.5; n=84
    for i in range(n):
        t=i/60; v=.05+.62*min(1,t)**2; a+=v if i<66 else .5*max(0,1-(i-66)/18)+.04; g=max(0,min(1,(i-18)/42)) if i<66 else max(0,1-(i-66)/12); b=0 if i<58 else min(1,(i-58)/2) if i<68 else max(0,1-(i-68)/7)
        fr.append(scene(bg,a,min(3,int(v*6)) if i<72 else 0,g**1.3,b))
    dur=66
if len(sys.argv)>3: k=[0,len(fr)//5,len(fr)//4,len(fr)//2,len(fr)*3//4,len(fr)-6]; w,h=fr[0].size; s=Image.new('RGB',(w*2,h*3)); [s.paste(fr[j],((i%2)*w,(i//2)*h)) for i,j in enumerate(k)]; s.save(sys.argv[3])
pal=fr[len(fr)*2//3].quantize(200,dither=0) if sys.argv[1]=='day' else Image.new('RGB',(fr[0].width,H*3)); 
if sys.argv[1]!='day': [pal.paste(fr[j],(0,i*H)) for i,j in enumerate(((0,24,50) if sys.argv[1]=='night' else (0,45,62)))]; pal=pal.quantize(240,dither=0)
q=[f.quantize(palette=pal,dither=Image.Dither.FLOYDSTEINBERG if sys.argv[1]!='day' else 0) for f in fr]; q[0].save(sys.argv[2],save_all=True,append_images=q[1:],duration=dur,loop=0,optimize=False); print(len(q),fr[0].size)
