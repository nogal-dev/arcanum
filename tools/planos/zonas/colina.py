# The hill of the Zenith College, from close: python tools/planos/zonas/colina.py out.jpg (from the root).
# hill(im,q,ox,oy) paints it on any plan (colegio.py uses it), with its middle at CX, CY less ox, oy.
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
    for a in(262,300): x,y=at((17.4,14.9),a); box(x,y,5.6,3.8,(72,96,140),a+90 if a<270 else a-270)
    x,y=at((18.2,15.6),1); box(x,y,5,7.4,(150,84,58)); box(x+.4,y-2,1.4,1.4,(90,80,76),ridge=False)
    box(61.2,75.6,7,4.4,(132,96,66),-12)
    rnd=random.Random(5)
    for i in range(5):
        for j in range(2):
            x,y=at((25+j*3,22+j*3),302+i*8.5); ell(x,y,1.35,1.35,fill=rnd.choice([(86,128,62),(100,140,66)]),outline=(46,70,38),width=L); ell(x+.4,y-.3,.3,.3,fill=(200,60,46)); ell(x-.5,y+.4,.3,.3,fill=(200,60,46))
    for i in range(3): x,y=at((26.6,23.6),352+i*8); box(x,y,3.4,1.9,(118,92,60),80,False)
    x,y=at((18.4,15.8),148); ell(x,y,1.5,1.5,fill=(150,144,134),outline=(60,52,46),width=L); ell(x,y,.9,.9,fill=(70,120,160))
    for x in(35.2,37.6): a,b=P(x-.7,38.5); c,e=P(x+.7,39.6); d.rectangle([a,b,c,e],fill=(30,26,26),outline=(226,150,70),width=L)
    # the shadow at half past ten, and the stones of the hours: eleven it reaches, and the one in the south
    sh=Image.new('RGBA',im.size,(0,0,0,0)); s=ImageDraw.Draw(sh); m=math.radians(225); u,v=math.cos(m),math.sin(m); e=at((21.2,18.2),225)
    s.polygon([P(CX-v*5,CY-1+u*5),P(e[0]-v*1,e[1]+u*1),P(e[0]+v*1,e[1]-u*1),P(CX+v*5,CY-1-u*5)],fill=(24,28,50,95)); im.paste(sh,(0,0),sh); d=ImageDraw.Draw(im)
    for h in range(7,18): x,y=at((21.2,18.2),180+(h-6)*15); ell(x,y,.85,.85,fill=(226,222,208),outline=(50,44,42),width=max(2,q//7))
    ell(CX,66.3,1.5,1.0,fill=(122,226,196),outline=(30,60,60),width=max(2,q//6))
    t=Image.open('godot/assets/tower/tower-outside.png').convert('RGBA'); w=int(19.5*q); t=t.resize((w,w),Image.LANCZOS); a,b=P(CX,CY-1); im.paste(t,(int(a-w/2),int(b-w*265/630)),t)
    x,y=at((18,15.4),181)          # the lessons in the open: steps in a half round
    for k in(3.4,2.5,1.6): a,b=P(x-k,y-k); c,e=P(x+k,y+k); d.pieslice([a,b,c,e],80,280,fill=(196,188,168),outline=(90,80,70),width=L)
if __name__=='__main__':
    import subprocess,os,tempfile
    q=16; X0,Y0,WW,HH=136,98,72,84; tmp=os.path.join(tempfile.gettempdir(),'colegio16.png')          # the zone's plan, twice as big, and its middle
    subprocess.run([sys.executable,os.path.join(os.path.dirname(os.path.abspath(__file__)),'colegio.py'),tmp],env={**os.environ,'CLEAN':'1','Q':'16'},check=True)
    im=Image.open(tmp).convert('RGB').crop((X0*q,Y0*q,(X0+WW)*q,(Y0+HH)*q)); os.remove(tmp); W,H=im.size; d=ImageDraw.Draw(im); P=lambda x,y:((x+170-CX-X0)*q,(y+140-CY-Y0)*q)
    N=[('La escalera','siempre abierta: nadie pregunta quién eres hasta la torre',28.5,79),
       ('Las diez plazas','una por elemento: aquí practican, y puedes medirte con ellos',4.4,48),
       ('La cuadra y la cuesta de los carros','los sacos suben por aquí',56.6,72.6),
       ('La cocina','hace cena para treinta y se quedan veinticuatro',58.4,49),
       ('Las casas de los que duermen aquí','maestros y gente de lejos. Al entrar, una cama es tuya',46.4,38.4),
       ('El aula al aire libre','las clases se dan fuera si no llueve',21.6,50),
       ('El reloj','la sombra de la torre da la hora en once piedras',27.4,28.4),
       ('La piedra del sur','la número doce, donde la sombra no llega nunca (secreto)',38,66.6),
       ('La torre','la de hoy, algo más ancha. Arriba, el mirador de la capital',43.5,45),
       ('Los respiraderos','sale aire templado, y una vez alguien tose',34.4,41.6),
       ('La escalera de atrás','al puerto y al mar',38,20),
       ('Los frutales y la huerta','de los alumnos',55.6,29)]
    for i,(a_,b_,x,y) in enumerate(N): a,b=P(x,y); d.ellipse([a-25,b-25,a+25,b+25],fill=(158,34,34),outline=(255,248,232),width=4); d.text((a,b),str(i+1),font=F(30),fill='white',anchor='mm')
    LG=len(N)*82+40; o=Image.new('RGB',(W+80,H+130+LG),(251,244,226)); o.paste(im,(40,100)); d=ImageDraw.Draw(o); ink=(48,36,34)
    d.rectangle([37,97,43+W,103+H],outline=(90,72,58),width=5); d.text((40,20),'La colina del Colegio, de cerca',font=F(52),fill=ink)
    for i,(t,s,_,_) in enumerate(N):
        y=H+130+i*82; d.ellipse([44,y,96,y+52],fill=(158,34,34)); d.text((70,y+26),str(i+1),font=F(30),fill='white',anchor='mm'); d.text((114,y-6),t,font=F(32),fill=ink); d.text((114,y+32),s,font=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',28),fill=(92,74,64))
    o.save(sys.argv[1],quality=90); print(o.size)
