# Options for the College's arena, and where the glass house would go: python tools/planos/colegio_arena.py out.jpg (from the root)
import sys,os,math,random,runpy,tempfile
sys.path.insert(0,'tools/planos/zonas')
import campus
from campus import Pen,EL,YARDS,INK,PAVE,PEDGE
from PIL import Image,ImageDraw,ImageFont
F=lambda n,b='b': ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',n)
SAND,WALL=(218,198,150),(92,82,72); R0,R1,R2=11,26,32; CW=[(200,60,52),(70,90,160),(200,160,60),(70,120,80),(120,80,150)]
def pie(p,X,Y,r0,r1,a0,a1,c,o=WALL,w=2):
    A=[math.radians(a0+(a1-a0)*i/40) for i in range(41)]; p.d.polygon([p.P(X+r1*math.cos(a),Y+r1*math.sin(a)) for a in A]+[p.P(X+r0*math.cos(a),Y+r0*math.sin(a)) for a in A[::-1]],fill=c,outline=o,width=p.L*w)
def crowd(p,X,Y,r0,r1,n):
    rnd=random.Random(5)
    for i in range(n): a,r=rnd.uniform(0,6.283),rnd.uniform(r0,r1); abs(math.sin(a))>.2 and p.disc(X+r*math.cos(a),Y+r*math.sin(a),.6,fill=rnd.choice(CW),outline=(48,36,34),width=1)
def mage(p,x,y,c): p.disc(x,y,1,fill=c,outline=(255,255,255),width=max(2,p.L))
SECT=[(a,a+32) for a in [10+32*i for i in range(5)]+[190+32*i for i in range(5)]]          # ten sectors, and two ways in left between them
def wheel(p,X,Y,openn=(),people=0):
    p.disc(X,Y,R2,fill=(214,206,186),outline=WALL,width=p.L*2)
    for r in(30.4,28.8,27.4): p.disc(X,Y,r,outline=(150,138,118),width=max(1,p.L-1))
    p.disc(X,Y,R1,fill=PAVE,outline=WALL,width=p.L*2)
    for s in(-1,1): pie(p,X,Y,0,R2+.6,(0 if s>0 else 180)-9,(0 if s>0 else 180)+9,SAND,PEDGE,1)
    for i,(a0,a1) in enumerate(SECT):
        pie(p,X,Y,R0,R1,a0,a1,YARDS[i][1]); m=math.radians((a0+a1)/2); YARDS[i][0](p,X+19.4*math.cos(m),Y+19.4*math.sin(m))
        pie(p,X,Y,R1-.1,R1+1.1,(a0+a1)/2-3.4,(a0+a1)/2+3.4,EL[i],INK,1)
    p.disc(X,Y,R0,fill=SAND,outline=PEDGE,width=p.L)
    for i,(a0,a1) in enumerate(SECT):
        if i in openn: pie(p,X,Y,R0-1.4,R0+1.6,a0+1.5,a1-1.5,tuple((u+v)//2 for u,v in zip(SAND,YARDS[i][1])),tuple((u+v)//2 for u,v in zip(SAND,YARDS[i][1])),1)
        else: pie(p,X,Y,R0-.6,R0+.7,a0,a1,EL[i],INK,1)
    p.disc(X,Y,3.6,outline=(150,128,90),width=p.L); crowd(p,X,Y,27.4,31,people)
def turning(p,X,Y,people=0):
    for i in range(10):
        a=math.radians(i*36+18); x,y=X+27*math.cos(a),Y+27*math.sin(a); p.d.line([p.P(X+9*math.cos(a),Y+9*math.sin(a)),p.P(x,y)],fill=INK,width=int(p.q*1.5)); p.d.line([p.P(X+9*math.cos(a),Y+9*math.sin(a)),p.P(x,y)],fill=EL[i],width=int(p.q*.9))
        p.disc(x,y,5.8,fill=YARDS[i][1],outline=WALL,width=p.L*2); YARDS[i][0](p,x,y)
    for r,c in((20,(150,138,118)),(18.8,(214,206,186)),(17.2,(196,186,164)),(15.8,(214,206,186))): p.disc(X,Y,r,fill=c,outline=(110,98,82),width=max(1,p.L-1))
    crowd(p,X,Y,16,19,people); p.disc(X,Y,14,fill=SAND,outline=WALL,width=p.L*2)
    for i,(u,v) in enumerate(((-7,-6),(7,5))): j=(1,2)[i]; p.disc(X+u,Y+v,5.2,fill=YARDS[j][1],outline=PEDGE,width=p.L); YARDS[j][0](p,X+u,Y+v)
def garden(p,x,y):
    d=p.d; d.rectangle([*p.P(x-14.5,y-9.6),*p.P(x+14.5,y+9.6)],fill=(158,176,98),outline=(92,112,62),width=p.L)
    G,O=(164,212,194),(52,84,76)
    def glass(x,y,w,h):
        d.rectangle([*p.P(x-w/2,y-h/2),*p.P(x+w/2,y+h/2)],fill=G,outline=O,width=p.L*2); n=int(max(w,h)/2)
        for j in range(1,n): d.line([p.P(x-w/2+w*j/n,y-h/2),p.P(x-w/2+w*j/n,y+h/2)] if w>h else [p.P(x-w/2,y-h/2+h*j/n),p.P(x+w/2,y-h/2+h*j/n)],fill=(92,138,122),width=max(1,p.L-1))
    glass(x-3,y-3.6,21,5.6); glass(x-3,y-3,6,12); p.disc(x-3,y-3.4,4.4,fill=(184,226,208),outline=O,width=p.L*2); p.disc(x-3,y-3.4,1.2,fill=(86,132,70),outline=(42,62,38),width=p.L); p.box(x+11.4,y-5.6,5,5.4,campus.RED,1.57)
    for i in range(5):
        X=x-11.6+i*3.7+(4.6 if i>1 else 0); d.rectangle([*p.P(X-1.5,y+2.8),*p.P(X+1.5,y+8.4)],fill=(120,92,64),outline=INK,width=max(1,p.L-1)); [p.disc(X+u,y+3.9+k*1.15,.45,fill=((96,150,70),(190,90,120),(230,200,90),(120,100,170),(220,130,70))[i]) for u in(-.7,.7) for k in range(4)]
if __name__=='__main__':
    out=sys.argv[1]; C=(319,97); q=16
    def grounds(im,q):
        p=Pen(im,q)
        for c,k in((PEDGE,.6),(PAVE,0)): p.way([(281,97),(292,97)],5+k,c)
        wheel(p,*C)
        for i in range(16): x,y=292+i%8*7.2,143+i//8*7.4; p.disc(x,y,2.1,fill=(100,140,66),outline=(46,70,38),width=p.L); [p.disc(x+u,y+v,.4,fill=(200,60,46)) for u,v in((.7,-.5),(-.8,.4),(.1,1))]
    campus.grounds=grounds; t=os.path.join(tempfile.gettempdir(),'arena.png'); os.environ.update(CLEAN='1',FULL='1'); keep=sys.argv; sys.argv=['colegio.py',t]
    try: runpy.run_path('tools/planos/zonas/colegio.py',run_name='__main__')
    except SystemExit: pass
    sys.argv=keep; z=Image.open(t).convert('RGB'); os.remove(t); GX,GY=201,148; p=Pen(z,q); p.way([(214,150),(232,150)],1.8); garden(p,GX,GY)
    PW,G=1180,44; o=Image.new('RGB',(PW*2+G*3,2790),(251,244,226)); d=ImageDraw.Draw(o); d.text((G,16),'La arena y los patios: propuesta',font=F(60),fill=INK)
    def cell(i,t,s,im):
        X,Y=G+i%2*(PW+G),112+i//2*1370; d.text((X,Y),t,font=F(44),fill=INK); d.text((X,Y+56),s,font=F(31,''),fill=(92,74,64)); Y+=108; im=im.resize((PW,PW),Image.LANCZOS); o.paste(im,(X,Y)); d.rectangle([X-3,Y-3,X+PW+2,Y+PW+2],outline=(90,72,58),width=5); return X,Y
    def view(f):
        im=Image.new('RGB',(74*q,74*q),(146,164,96)); f(Pen(im,q)); return im
    def tag(X,Y,x,y,s,S=PW/74):
        x,y=X+x*S,Y+y*S; w=d.textlength(s,font=F(30)); d.rectangle([x-w/2-10,y-21,x+w/2+10,y+23],fill=(251,244,226),outline=(120,88,60),width=3); d.text((x,y),s,font=F(30),fill=INK,anchor='mm')
    X,Y=cell(0,'A. La rueda, un día de clase','Las diez compuertas, cerradas: diez patios sueltos.',view(lambda p:(p.way([(0,37),(74,37)],3.4,SAND),wheel(p,37,37))))
    tag(X,Y,6.6,37,'Entrada'); tag(X,Y,67.4,37,'Entrada'); tag(X,Y,37,37,'La plaza'); tag(X,Y,37,8,'Gradas')
    def final(p): p.way([(0,37),(74,37)],3.4,SAND); wheel(p,37,37,(1,7),190); mage(p,32,42,(74,140,200)); mage(p,42,32,(236,206,74))
    X,Y=cell(1,'A. La rueda, la final del torneo','Baja la compuerta del elemento de cada uno, y su patio se une.',view(final))
    X,Y=cell(2,'B. La arena que cambia','Los patios, fuera. Por diez canales mandan lo suyo al suelo del centro.',view(lambda p:turning(p,37,37,120)))
    x0,y0,s=178,32,176; X,Y=cell(3,'Dónde irían la rueda y el invernadero','El Aro se queda donde está: la rueda cabe a su lado.',z.crop((x0*q,y0*q,(x0+s)*q,(y0+s)*q)))
    S=PW/s; tag(X,Y,319-x0,59-y0,'La rueda',S); tag(X,Y,GX-x0,GY-y0+13,'El invernadero',S); tag(X,Y,215-x0,86-y0,'El Aro',S); tag(X,Y,317-x0,157-y0,'El manzanar',S)
    o.save(out,quality=88); print(o.size)
