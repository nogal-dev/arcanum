# The hill of the Zenith College, a corner of El Alto: python tools/planos/zonas/colina.py out.jpg (from the root).
# hill(im,q,ox,oy) paints it on any plan of El Alto (alto.py uses it): squares are El Alto's own.
import sys,math,random
from PIL import Image,ImageDraw,ImageFont
F=lambda n: ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',int(n))
CX,CY=34,50; T1,T2,T3=(30,27),(22.5,19.5),(14.5,12)
EL=[(222,92,46),(74,140,200),(140,104,66),(190,222,216),(150,156,168),(92,160,70),(170,214,236),(236,206,74),(222,218,222),(222,190,118)]
def at(r,a,k=0): a=math.radians(a); return CX+(r[0]+k)*math.cos(a),CY+(r[1]+k)*math.sin(a)
def hill(im,q,ox=0,oy=0):
    d=ImageDraw.Draw(im); P=lambda x,y:((x-ox)*q,(y-oy)*q); L=max(1,q//6)
    def ell(x,y,r,s,**k): a,b=P(x-r,y-s); c,e=P(x+r,y+s); d.ellipse([a,b,c,e],**k)
    def way(pts,w,c=(196,170,122),e=(142,116,78)):
        for ww,cc in((w+.5,e),(w,c)):
            for (x,y),(u,v) in zip(pts,pts[1:]):
                n=int(math.hypot(u-x,v-y)*4)+1
                for i in range(n+1): ell(x+(u-x)*i/n,y+(v-y)*i/n,ww/2,ww/2,fill=cc)
    def box(x,y,w,h,c,a=0,ridge=True):
        a=math.radians(a); R=lambda u,v:P(x+u*math.cos(a)-v*math.sin(a),y+u*math.sin(a)+v*math.cos(a))
        d.polygon([R(-w/2,-h/2),R(w/2,-h/2),R(w/2,h/2),R(-w/2,h/2)],fill=c,outline=(58,38,32),width=max(2,q//5))
        if ridge: d.line([R(-w/2,0),R(w/2,0)],fill=(58,38,32),width=L)
    def steps(x,y0,y1,w):
        a,b=P(x-w/2,y0); c,e=P(x+w/2,y1); d.rectangle([a,b,c,e],fill=(206,198,180),outline=(84,74,64),width=L); y=y0
        while y<y1: d.line([P(x-w/2,y),P(x+w/2,y)],fill=(120,108,94),width=max(1,L//2)); y+=.45
    for (r,s),top in((T1,(146,162,90)),(T2,(164,178,104)),(T3,(184,194,126))):
        ell(CX,CY+1.7,r+.6,s+.6,fill=(112,100,84),outline=(60,50,42),width=L)
        for i in range(0,181,4):
            a=math.radians(i); x,y=CX+r*math.cos(a),CY+s*math.sin(a); d.line([P(x,y),P(x,y+1.9)],fill=(84,74,62),width=max(1,L//2))
        ell(CX,CY,r,s,fill=top,outline=(222,216,190),width=max(2,q//6))
    ring=lambda r,k,a,b,w: way([(CX+(r[0]-k)*math.cos(math.radians(t)),CY+(r[1]-k)*math.sin(math.radians(t))) for t in range(a,b+1,3)],w)
    ring(T1,3.6,51,90,1.1); ring(T1,3.6,36,51,1.8); way([(57,83),(54.6,76),(50.6,68.2)],1.9); ring(T1,3.6,90,250,1.1); ring(T1,3.6,250,272,1.1)          # carts to the east, feet to the west
    way([(CX,78),(CX,74)],2); way([at((26.4,23.4),38),at((21,18),30),at((18,15.5),14)],1.8)
    ring(T2,3.9,60,120,1.2); ring(T2,3.9,14,60,1.2); ring(T2,3.9,120,345,1.1)
    steps(CX,75.6,79.4,4.4); steps(CX,68.4,72,4); steps(CX,61,64,3.6)
    steps(CX,18.6,25,1.8); steps(CX,29,32,1.8)
    for i,c in enumerate(EL):
        x,y=at((26.3,23.3),121+i*13.4); ell(x,y,2.15,2.15,fill=(178,164,134),outline=(84,74,64),width=L); ell(x,y,1.25,1.25,fill=c,outline=(60,50,44),width=max(1,L//2))
    for a in(214,246,294,324): x,y=at((17.4,14.9),a); box(x,y,5.6,3.8,(72,96,140),a+90 if a<270 else a-270)
    x,y=at((18.2,15.6),1); box(x,y,5,7.4,(150,84,58)); box(x+.4,y-2,1.4,1.4,(90,80,76),ridge=False)
    box(61.2,75.6,7,4.4,(132,96,66),-12)
    rnd=random.Random(5)
    for i in range(5):
        for j in range(2):
            x,y=at((25+j*3,22+j*3),302+i*8.5); ell(x,y,1.35,1.35,fill=rnd.choice([(86,128,62),(100,140,66)]),outline=(46,70,38),width=L); ell(x+.4,y-.3,.3,.3,fill=(200,60,46)); ell(x-.5,y+.4,.3,.3,fill=(200,60,46))
    for i in range(3): x,y=at((26.6,23.6),352+i*8); box(x,y,3.4,1.9,(118,92,60),80,False)
    x,y=at((18.4,15.8),172); ell(x,y,1.5,1.5,fill=(150,144,134),outline=(60,52,46),width=L); ell(x,y,.9,.9,fill=(70,120,160))
    for x in(35.2,37.6): a,b=P(x-.7,38.5); c,e=P(x+.7,39.6); d.rectangle([a,b,c,e],fill=(30,26,26),outline=(226,150,70),width=L)
    # the shadow at half past ten, and the stones of the hours: eleven it reaches, and the one in the south
    sh=Image.new('RGBA',im.size,(0,0,0,0)); s=ImageDraw.Draw(sh); m=math.radians(247.5); u,v=math.cos(m),math.sin(m); e=at((21.2,18.2),247.5)
    s.polygon([P(CX-v*5,CY-1+u*5),P(e[0]-v*1,e[1]+u*1),P(e[0]+v*1,e[1]-u*1),P(CX+v*5,CY-1-u*5)],fill=(24,28,50,95)); im.paste(sh,(0,0),sh); d=ImageDraw.Draw(im)
    for h in range(7,18): x,y=at((21.2,18.2),180+(h-6)*15); ell(x,y,.85,.85,fill=(226,222,208),outline=(50,44,42),width=max(2,q//7))
    ell(CX,66.3,1.5,1.0,fill=(122,226,196),outline=(30,60,60),width=max(2,q//6))
    t=Image.open('godot/assets/tower/tower-outside.png').convert('RGBA'); w=int(19.5*q); t=t.resize((w,w),Image.LANCZOS); a,b=P(CX,CY-1); im.paste(t,(int(a-w/2),int(b-w*265/630)),t)
    a,b=P(CX-1.7,13.5); c,e=P(CX+1.7,19); d.rectangle([a,b,c,e],fill=(150,112,72),outline=(70,50,36),width=L)
if __name__=='__main__':
    q=16; X0,Y0,WW,HH=0,6,72,112; W,H=WW*q,HH*q; im=Image.new('RGB',(W,H),(150,166,96)); d=ImageDraw.Draw(im); P=lambda x,y:((x-X0)*q,(y-Y0)*q); random.seed(4)
    def curve(p):
        o=[]; p=[p[0]]+p+[p[-1]]
        for i in range(1,len(p)-2):
            for t in range(40): t/=40; o.append(tuple(.5*(2*p[i][j]+(p[i+1][j]-p[i-1][j])*t+(2*p[i-1][j]-5*p[i][j]+4*p[i+1][j]-p[i+2][j])*t*t+(3*p[i][j]-p[i-1][j]-3*p[i+1][j]+p[i+2][j])*t**3) for j in(0,1)))
        return o
    def thick(p,c,w):
        for x,y in p: a,b=P(x,y); d.ellipse([a-w*q/2,b-w*q/2,a+w*q/2,b+w*q/2],fill=c)
    for x,y,w,h in((82,30,34,18),(82,60,30,24),(82,126,30,24)):
        a,b=P(x-w/2,y-h/2); c,e=P(x+w/2,y+h/2); d.rectangle([a,b,c,e],fill=(226,194,96),outline=(104,116,62),width=8)
        for i in range(1,w): d.line([P(x-w/2+i,y-h/2+.6),P(x-w/2+i,y+h/2-.6)],fill=(204,168,74),width=4)
    r=curve([(-4,20),(30,13),(70,11),(120,16)]); thick(r,(58,96,124),11.5); thick(r,(92,142,176),10)
    r=curve([(22,164),(28,140),(30,112),(40,90),(66,82),(100,88)]); s=curve([(40,90),(36,84),(34,78)])
    thick(s,(150,118,78),2.6); thick(r,(150,118,78),4.4); thick(s,(190,160,112),2); thick(r,(190,160,112),3.4)
    hill(im,q,X0,Y0); d=ImageDraw.Draw(im)
    for i in range(170):
        x,y=random.uniform(0,20),random.uniform(24,117)
        if ((x-CX)/33)**2+((y-CY-1)/31)**2<1 or math.hypot(x-14.5,y-109.5)<11 or (y<100 and x>14) : continue
        a,b=P(x,y); z=random.uniform(1.4,2.1)*q; d.ellipse([a-z,b-z,a+z,b+z],fill=random.choice([(74,104,58),(86,116,62),(66,96,56)]),outline=(42,62,38),width=3)
    d.polygon([P(8,106),P(18,103),P(22,110),P(15,116),P(7,113)],fill=(170,164,150),outline=(76,70,62),width=8)
    for i in range(5): a,b=P(18.4+i*.5,105.5+i*.55); d.line([a,b,a+18,b-14],fill=(70,64,58),width=4)
    a,b=P(13,109); d.rectangle([a-13,b-9,a+13,b+9],fill=(140,96,52),outline=(50,34,26),width=4)
    for x,y in((7,90),(10,92.5),(6.5,94),(50,103),(54,105),(51.5,107)): a,b=P(x,y); d.ellipse([a-8,b-8,a+8,b+8],fill=(206,40,36),outline='white',width=2)
    N=[('El arco de abajo','siempre abierto, y nadie pregunta quién eres hasta la torre',28.5,79),
       ('Las diez plazas','una por elemento: aquí practican, y puedes medirte con ellos',4.7,50),
       ('La cuadra y la cuesta de los carros','los sacos suben por aquí, no por la escalera',56.6,72.6),
       ('La cocina','sube pan para treinta y comen veinticuatro',58.4,49),
       ('Las casas de los alumnos','cuatro; al entrar en el Colegio, una cama es tuya',44.8,38.4),
       ('El reloj','la sombra de la torre da la hora en once piedras',30.6,28.2),
       ('La piedra del sur','la número doce, donde la sombra no llega nunca (secreto)',38,66.6),
       ('La torre','la de hoy, algo más ancha. Arriba, el mirador de la capital',43.5,44),
       ('Los respiraderos','sale aire templado, y una vez alguien tose',36.4,35.6),
       ('El embarcadero y la escalera de atrás','atajo: se abre desde arriba',39,20),
       ('Los frutales y la huerta','de lo que viven, con el trigo de los vecinos',55,28),
       ('La roca plana','el cofre y la carta de Ysmay, como estaba',24.5,113.5),
       ('El bosque de la manada','la del encargo de Edric sale de aquí',11.5,88)]
    for i,(a_,b_,x,y) in enumerate(N): a,b=P(x,y); d.ellipse([a-25,b-25,a+25,b+25],fill=(158,34,34),outline=(255,248,232),width=4); d.text((a,b),str(i+1),font=F(30),fill='white',anchor='mm')
    LG=len(N)*82+40; o=Image.new('RGB',(W+80,H+130+LG),(251,244,226)); o.paste(im,(40,100)); d=ImageDraw.Draw(o); ink=(48,36,34)
    d.rectangle([37,97,43+W,103+H],outline=(90,72,58),width=5); d.text((40,20),'La colina del Colegio del Cénit',font=F(52),fill=ink)
    def tag(t,x,y,an='mm'): a,b=P(x,y); b0=d.textbbox((a+40,b+100),t,font=F(28),anchor=an); d.rectangle([b0[0]-10,b0[1]-8,b0[2]+10,b0[3]+8],fill=(252,246,228),outline=(120,90,70),width=2); d.text((a+40,b+100),t,font=F(28),fill=ink,anchor=an)
    tag('Al Risco',36,115.6); tag('Al pueblo del trigo y la capital',71,89,'rm'); tag('El río',61,11)
    a,b=P(4,8.5); d.line([a+40,b+190,a+40,b+118],fill=ink,width=6); d.polygon([(a+40,b+96),(a+26,b+124),(a+54,b+124)],fill=ink); d.text((a+66,b+130),'N',font=F(34),fill=ink,anchor='lm')
    for i,(t,s,_,_) in enumerate(N):
        y=H+130+i*82; d.ellipse([44,y,96,y+52],fill=(158,34,34)); d.text((70,y+26),str(i+1),font=F(30),fill='white',anchor='mm'); d.text((114,y-6),t,font=F(32),fill=ink); d.text((114,y+32),s,font=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',28),fill=(92,74,64))
    o.save(sys.argv[1],quality=90); print(o.size)
