# The two bracelets and the four rings lined up at noon: python tools/planos/brazaletes.py out.jpg
import sys,math
from PIL import Image,ImageDraw,ImageFont,ImageFilter
Z=2; W,H=1700,1330; INK=(48,36,34); PAPER=(246,236,212); RED=(150,34,34); SOFT=(110,90,76); GOLD=(232,186,72); ASHC=(120,92,150)
im=Image.new('RGB',(W*Z,H*Z),(92,62,48)); d=ImageDraw.Draw(im)
F=lambda z,b: ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',z*Z)
def r(x,y,X,Y,f,o=INK,w=2,k=0): d.rounded_rectangle([x*Z,y*Z,X*Z,Y*Z],k*Z,fill=f,outline=o,width=w*Z)
def t(x,y,s,z=20,b='',c=INK,an='lm'): d.multiline_text((x*Z,y*Z),s,font=F(z,b),fill=c,anchor=an,spacing=6*Z,align='center' if an[0]=='m' else 'left')
S={'Mano':[[(5,10),(5,4)],[(1,0),(5,4),(9,0)],[(5,0),(5,4)]],'Hermano':[[(2,0),(2,10)],[(8,0),(8,10)],[(2,3),(8,7)],[(2,7),(8,3)]],
'Espejo':[[(5,0),(5,10)],[(1,2),(5,5),(1,8)],[(9,2),(5,5),(9,8)]],'Lejos':[[(0,9),(10,9)],[(5,9),(5,0)],[(2,3),(5,0),(8,3)]]}
def sign(D,n,x,y,s,c,w=4):
    for l in S[n]:
        p=[((x-s/2+a*s/10)*Z,(y-s/2+b*s/10)*Z) for a,b in l]; D.line(p,fill=c,width=int(w*Z),joint='curve')
        for a,b in p: D.ellipse([a-w,b-w,a+w,b+w],fill=c)
def ring(D,x,y,R,k,c,o=INK):
    D.ellipse([(x-R)*Z,(y-R)*Z,(x+R)*Z,(y+R)*Z],outline=o,width=int((k+4)*Z)); D.ellipse([(x-R+2)*Z,(y-R+2)*Z,(x+R-2)*Z,(y+R-2)*Z],outline=c,width=int(k*Z))
r(16,16,W-16,H-16,PAPER,(60,40,32),4,14)
t(50,60,'Los cuatro aros',36,'b'); t(50,102,'A mediodía, cuando los dos aros del Colegio se alinean, miras a través de los brazaletes.',20,'',SOFT)
def scene(x0,on):
    w,h=790,640; s=Image.new('RGB',(w*Z,h*Z)); D=ImageDraw.Draw(s)
    for y in range(h*Z):
        f=y/(h*Z); D.line([(0,y),(w*Z,y)],fill=tuple(int(a+(b-a)*f) for a,b in zip((112,170,214),(222,232,226))))
    D.polygon([(a*Z,b*Z) for a,b in((0,520),(170,440),(330,500),(520,430),(790,510),(790,640),(0,640))],fill=(150,176,132))
    D.polygon([(a*Z,b*Z) for a,b in((0,580),(300,545),(790,570),(790,640),(0,640))],fill=(116,150,98))
    cx,cy=395,310
    for a,b in((-26,0),(26,0)): pass
    D.polygon([(a*Z,b*Z) for a,b in((cx-110,610),(cx-62,528),(cx+62,528),(cx+110,610))],fill=(188,172,146),outline=INK)
    ring(D,cx,cy,262,34,(214,204,184)); ring(D,cx,cy,208,34,(232,222,198))
    B=[(cx,cy,142,22,GOLD,'Espejo'),(cx,cy,92,22,ASHC,'Lejos')] if on else [(cx-150,cy+150,128,20,GOLD,'Espejo'),(cx+178,cy+112,84,20,ASHC,'Lejos')]
    if on:
        g=Image.new('L',s.size,0); G=ImageDraw.Draw(g)
        for R,k in((262,34),(208,34),(142,22),(92,22)): G.ellipse([(cx-R)*Z,(cy-R)*Z,(cx+R)*Z,(cy+R)*Z],outline=210,width=k*Z)
        G.ellipse([(cx-66)*Z,(cy-66)*Z,(cx+66)*Z,(cy+66)*Z],fill=150)
        s.paste((255,240,190),(0,0),g.filter(ImageFilter.GaussianBlur(16*Z))); D=ImageDraw.Draw(s); ring(D,cx,cy,262,34,(236,222,186)); ring(D,cx,cy,208,34,(246,234,200))
    c=RED if on else (120,106,92)
    sign(D,'Mano',cx,cy-243,24,c,2.4); sign(D,'Hermano',cx,cy-189,24,c,2.4)
    for x,y,R,k,col,n in B:
        sk=(204,154,116); q=-1 if n=='Espejo' else 1; a=math.radians(90-q*48)      # a hand from each lower corner
        X,Y=x+(R-k/2)*math.cos(a),y+(R-k/2)*math.sin(a); EX,EY=(30 if q<0 else w-30),h+40; L=math.hypot(EX-X,EY-Y); ux,uy=(EX-X)/L,(EY-Y)/L
        line=lambda a0,a1,c,wd: D.line([((X+ux*a0)*Z,(Y+uy*a0)*Z),((X+ux*a1)*Z,(Y+uy*a1)*Z)],fill=c,width=wd*Z)
        def blob(b,rad,c): D.ellipse([(X+ux*b-rad)*Z,(Y+uy*b-rad)*Z,(X+ux*b+rad)*Z,(Y+uy*b+rad)*Z],fill=c,outline=INK,width=2*Z)
        blob(20,25,sk); line(40,L,INK,64); line(43,L,(66,84,142),58); line(40,54,(232,186,72),60)
        ring(D,x,y,R,k,col)
        px,py=-uy,ux
        for m in(-15,-1,13): D.ellipse([(X+px*m+ux*4-8)*Z,(Y+py*m+uy*4-8)*Z,(X+px*m+ux*4+8)*Z,(Y+py*m+uy*4+8)*Z],fill=sk,outline=INK,width=2*Z)
        sign(D,n,x,y-R+k/2+2,17,(255,250,225) if not on or n=='Lejos' else RED,2)
    im.paste(s,(x0*Z,136*Z)); d.rectangle([x0*Z,136*Z,(x0+w)*Z,(136+h)*Z],outline=INK,width=3*Z)
scene(44,False); scene(866,True)
t(439,806,'Los mueves, los acercas y los alejas',22,'b',an='mm'); t(1261,806,'Mano · Hermano · Espejo · Lejos',24,'b',RED,'mm')
t(439,838,'hasta que los cuatro tienen el mismo centro',20,'',SOFT,'mm'); t(1261,840,'de fuera a dentro: se lee el verso y salta el conjuro guardado',20,'',SOFT,'mm')
C=[('El de la que se quedó','primero de Historia',GOLD,None,'Si llevas medio segundo quieto,\nlos golpes no te empujan ni te\ncortan, y hacen un tercio menos.'),
('El del que se fue','tercero de Historia',ASHC,None,'Al impulsarte dejas tu sombra atrás\nsegundo y medio, y las criaturas\nvan a por ella.'),
('Los dos en uno','cuarto de Historia',GOLD,ASHC,'Hace lo de los dos, la sombra dura\ntres segundos, y si te paras y pulsas\nimpulso, vuelves adonde está.')]
for i,(a,b,c1,c2,e) in enumerate(C):
    x=44+i*545; r(x,880,x+522,1284,(252,246,230) if not c2 else (250,232,180),(140,116,96),2,8)
    X=x+261; ring(d,X-(0 if not c2 else 0),964,54,18,c1); c2 and ring(d,X,964,32,14,c2)
    if not c2: sign(d,('Espejo','Lejos')[i],X,920,14,(255,250,225),1.6)
    t(X,1050,a,26,'b',an='mm'); t(X,1084,b,19,'',RED,'mm'); t(X,1170,e,21,'',an='mm')
    t(X,1256,'un hueco del cinturón' if not c2 else 'un solo hueco, en vez de dos',18,'i',SOFT,'mm')
t(577,964,'+',40,'b',SOFT,'mm'); t(1122,964,'=',40,'b',SOFT,'mm')
im.resize((W,H),Image.LANCZOS).save(sys.argv[1],quality=91)
