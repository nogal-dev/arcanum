# The Grand Master's round house and the other half of the spell, on its ceiling: python tools/planos/colegio_techo.py out.jpg
import os,sys
src=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'colegio_entrada.py'),encoding='utf-8').read(); exec(src[:src.index('options(sys.argv')])
W,H=1700,1250; new(W,H); T(36,44,'La casa de Solenne y la otra mitad del hechizo',36)
def glow(shape,c,r=8,k=1.6):
    global d
    m=Image.new('L',im.size); shape(ImageDraw.Draw(m)); im.paste(c,(0,0),m.filter(ImageFilter.GaussianBlur(r*Z)).point(lambda v:min(255,int(v*k)))); d=ImageDraw.Draw(im)
k=8; cx,g=436,850; q=lambda x,y:(cx+x*k,g-y*k); X0,X1,Y0,Y1=36,836,84,950
d.rectangle([X0*Z,Y0*Z,X1*Z,Y1*Z],fill=(52,58,96)); ringfront(q,k*.7,.95); d.rectangle([X0*Z,g*Z,X1*Z,Y1*Z],fill=(92,108,70))
poly([q(*p) for p in shell()],(178,168,148)); hall=[(-31,0),(-27,8)]+[(x,max(5.2,y-1.6)) for x,y in bowl()[::-1]]+[(27,8),(31,0)]; poly([q(*p) for p in hall],(246,232,200)); line([q(*p) for p in bowl()],(222,178,70),4)
poly([q(-1.6,0),q(-1.6,6.2),q(1.6,6.2),q(1.6,0)],(214,200,172)); [person(*q(x,0),ROBES[i],1.2) for i,x in enumerate((-17,-9,8,19))]
# the conclave under the house, and the house like a stopper
A=lambda r,a:q(r*math.sin(a),35+r*math.cos(a)); n=16
poly([A(43.5,-.3+.6*i/n) for i in range(n+1)]+[A(31,.3-.6*i/n) for i in range(n+1)],(240,214,128)); [disc(*A(38,(i-4.5)*.05),4.6,(150,34,34),INK,1) for i in range(10)]
dome=[(9.4*math.cos(math.pi*i/20),86.4+3.6*math.sin(math.pi*i/20)) for i in range(21)]
poly([q(-7,78.6),q(-7,80),q(-10,80),q(-9.4,86.4)]+[q(-x,y) for x,y in dome][::1][::-1][::-1]+[q(9.4,86.4),q(10,80),q(7,80),q(7,78.6)],(214,200,172))
ins=[(8.2*math.cos(math.pi*i/20),85.8+3*math.sin(math.pi*i/20)) for i in range(21)]
poly([q(-8.4,80.5)]+[q(-x,y) for x,y in ins]+[q(8.4,80.5)],(250,226,170)); poly([q(-6.6,80.5),q(-6.6,82),q(-2.8,82),q(-2.8,80.5)],(150,66,54)); person(*q(3.6,80.5),(236,226,240),1.1)
top=[(int(q(x,y)[0]*Z),int(q(x,y)[1]*Z)) for x,y in ins[2:-2]]; bot=[(int(q(x,max(5.2,y-1.6))[0]*Z),int(q(x,max(5.2,y-1.6))[1]*Z)) for x,y in bowl() if abs(x)<14]
# what runs between the two halves
bl=(110,205,255); a,b=q(-7,87.6),q(7,87.6); c_,e_=q(13,6.8),q(-13,6.8)
m=Image.new('L',im.size); ImageDraw.Draw(m).polygon([(x*Z,y*Z) for x,y in(a,b,c_,e_)],fill=70); im.paste(bl,(0,0),m.filter(ImageFilter.GaussianBlur(10*Z))); d=ImageDraw.Draw(im)
for p in(top,bot): glow(lambda e,p=p:e.line(p,fill=255,width=9*Z,joint='curve'),(70,190,255),7,2.2); d.line(p,fill=(230,250,255),width=5*Z,joint='curve')
for s,c in((1,(255,206,90)),(-1,(255,206,90))):
    p=[q(s*37*math.sin(t*math.pi/40),35-37*math.cos(t*math.pi/40)*s) for t in range(9,33)]; line(p,INK,9); line(p,c,6); (x,y),(u,v)=p[-1],p[-3]; t=math.atan2(y-v,x-u); poly([(x+18*math.cos(t),y+18*math.sin(t)),(x+12*math.cos(t+2.2),y+12*math.sin(t+2.2)),(x+12*math.cos(t-2.2),y+12*math.sin(t-2.2))],c)
x,y=q(0,35); T(x,y,'el maná\nda la vuelta\ny se vuelve\na usar',23,c=(255,255,255),an='mm')
d.rectangle([0,0,X0*Z,H*Z],fill=PAPER); d.rectangle([X0*Z,Y0*Z,X1*Z,Y1*Z],outline=INK,width=3*Z)
num(*q(13.4,85),1,16); num(*q(17.6,8.6),2,16); num(*q(8.8,1.6),3,16); num(*q(13.6,72.6),4,16)
L=[(1,'Tú, arriba: en su casa','Redonda, encaja como un tapón. Acabas\nel techo y le das maná.'),(2,'Las runas de abajo','La única mitad que se terminó.'),(3,'Solenne, abajo: en la entrada','Le da maná a la suya, a la vez que tú.'),(4,'El cónclave','Queda en medio, como todo lo demás.')]
for i,(n_,a_,b_) in enumerate(L): xx=52+(i%2)*400; yy=1000+(i//2)*96; num(xx+4,yy,n_,15); T(xx+32,yy-1,a_,21); T(xx+32,yy+18,b_,17,'',(92,74,64),'la')
# the ceiling, three times
def ceiling(x0,y0,R,st):
    global d
    rnd=random.Random(5); mask=Image.new('L',im.size); ImageDraw.Draw(mask).ellipse([(x0-R)*Z,(y0-R)*Z,(x0+R)*Z,(y0+R)*Z],fill=255)
    lay=Image.new('RGB',im.size,(38,48,104)); e=ImageDraw.Draw(lay); P=lambda r,a:((x0+R*r*math.cos(a))*Z,(y0+R*r*math.sin(a))*Z)
    nodes=[P(.86,i*math.pi/6) for i in range(12)]+[P(.6,i*math.pi/3+.26) for i in range(6)]+[P(.33,i*math.pi/3) for i in range(6)]
    # the painting: a night sky, and one woman holding a ring
    for r,c in((.98,(30,38,86)),(.7,(52,62,128)),(.44,(84,92,160))): e.ellipse([*P(r,math.pi+.0)[:1],(y0-R*r)*Z,(x0+R*r)*Z,(y0+R*r)*Z],fill=c)
    for i in range(12): e.line([nodes[i],nodes[(i+5)%12 if i%2 else (i+1)%12]],fill=(112,118,176),width=Z)
    for X,Y in nodes:
        for t in range(4): u=t*math.pi/4; s=(6 if t%2==0 else 3.4)*Z; e.line([(X-s*math.cos(u),Y-s*math.sin(u)),(X+s*math.cos(u),Y+s*math.sin(u))],fill=(250,232,170),width=int(1.6*Z))
    f=lambda u,v:((x0+R*u)*Z,(y0+R*v)*Z); e.polygon([f(-.04,-.02),f(.1,-.02),f(.2,.3),f(-.13,.3)],fill=(226,214,232),outline=INK); e.ellipse([*f(-.035,-.16),*f(.095,-.03)],fill=(232,196,160),outline=INK); e.line([f(.0,.04),f(-.17,-.1)],fill=(226,214,232),width=6*Z); e.line([f(.06,.04),f(.21,-.1)],fill=(226,214,232),width=6*Z); e.ellipse([*f(-.2,-.33),*f(.25,-.09)],outline=(236,196,84),width=4*Z)
    if st:     # the stone under the paint, and the runes on it
        stone=Image.new('RGB',im.size,(196,184,160)); s=ImageDraw.Draw(stone); done=st==2
        ink=(128,114,96)
        def cut(s,c,w,miss):
            for r in(.94,.78,.46,.22): s.ellipse([(x0-R*r)*Z,(y0-R*r)*Z,(x0+R*r)*Z,(y0+R*r)*Z],outline=c,width=w) if not miss or r!=.46 else s.arc([(x0-R*r)*Z,(y0-R*r)*Z,(x0+R*r)*Z,(y0+R*r)*Z],150,330,fill=c,width=w)
            for i in range(24):
                if miss and 1<i<9: continue
                a=i*math.pi/12; s.line([P(.81,a-.05),P(.91,a),P(.81,a+.05)] if i%3==0 else [P(.81,a),P(.91,a)] if i%3==1 else [P(.91,a-.05),P(.86,a),P(.91,a+.05)],fill=c,width=w)
            for i in range(6):
                if miss and i in(0,1,2): continue
                a=i*math.pi/3; s.line([P(.78,a),P(.78,a+2*math.pi/3)],fill=c,width=w)
        if done:
            m=Image.new('L',im.size); cut(ImageDraw.Draw(m),255,4*Z,False); stone.paste((70,190,255),(0,0),m.filter(ImageFilter.GaussianBlur(5*Z)).point(lambda v:min(255,v*2))); s=ImageDraw.Draw(stone); cut(s,(232,250,255),2*Z,False); lay=stone
        else:
            cut(s,ink,2*Z,True); hole=Image.new('L',im.size); h=ImageDraw.Draw(hole)
            for _ in range(60):
                a=rnd.uniform(-2.9,.7); r=rnd.uniform(.2,.98); X,Y=P(r,a); w=rnd.uniform(.09,.2)*R*Z; h.polygon([(X+w*rnd.uniform(.7,1.1)*math.cos(t*.9),Y+w*rnd.uniform(.7,1.1)*math.sin(t*.9)) for t in range(7)],fill=255)
            lay.paste(stone,(0,0),hole)
    im.paste(lay,(0,0),mask); d=ImageDraw.Draw(im); disc(x0,y0,R,None,(120,92,56),7)
for i,(n_,b_) in enumerate((('Lo que ves al principio','Un fresco enorme: el cielo de noche y la\nfundadora, ella sola, levantando el Aro.\nLas estrellas no son las de verdad.'),('Lo que hay debajo','La otra mitad del hechizo, sin acabar.\nSolenne lleva años quitando pintura,\npero no sabe qué trazos faltan.'),('Cuando lo acabas tú','Con el dibujo que él dejó en su cueva.\nMira de frente al círculo de abajo, y todo\nlo que hay en medio queda dentro.'))):
    y0=250+i*400; ceiling(1062,y0,168,i); T(1262,y0-78,n_,27); T(1262,y0-52,b_,20,'',(80,64,56),'la')
im.resize((W,H),Image.LANCZOS).save(sys.argv[1],quality=91)
