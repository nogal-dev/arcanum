# The hill of the Zenith College with the Aro on top, from close: python tools/planos/zonas/colina.py out.jpg (from the root).
# hill(im,q) paints it on the zone's plan (colegio.py), in that plan's squares. The Aro stands east to west and looks south, to the capital.
# Its sizes are those of tools/planos/colegio_entrada.py: 45 squares of radius, its middle 35 up; the building at its foot is 72 wide and 36 deep.
import sys,math,random
from PIL import Image,ImageDraw,ImageFont
F=lambda n,b='b': ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',int(n))
CX,CY=215,86; T1,T2=(66,47),(54,36); STONE=(215,116.6)          # the stone in the south is on the round of marked stones: 240 from (350,315)
SX,SY=-.314,.8                                                   # where a shadow falls at eleven, for each square of height
EL=[(222,92,46),(74,140,200),(140,104,66),(190,222,216),(150,156,168),(92,160,70),(170,214,236),(236,206,74),(222,218,222),(222,190,118)]
def hill(im,q):
    d=ImageDraw.Draw(im); P=lambda x,y:(x*q,y*q); L=max(1,q//6); rnd=random.Random(5)
    def ell(x,y,r,s=None,**k): s=s or r; d.ellipse([*P(x-r,y-s),*P(x+r,y+s)],**k)
    def way(pts,w,c=(196,170,122),e=(142,116,78)):
        for ww,cc in((w+.6,e),(w,c)):
            for (x,y),(u,v) in zip(pts,pts[1:]):
                n=int(math.hypot(u-x,v-y)*4)+1
                for i in range(n+1): ell(x+(u-x)*i/n,y+(v-y)*i/n,ww/2,fill=cc)
    def steps(x,y0,y1,w):
        d.rectangle([*P(x-w/2,y0),*P(x+w/2,y1)],fill=(206,198,180),outline=(84,74,64),width=L); y=y0+.5
        while y<y1: d.line([P(x-w/2,y),P(x+w/2,y)],fill=(120,108,94),width=max(1,L//2)); y+=.5
    for (r,s),top in((T1,(150,168,92)),(T2,(170,184,108))):
        ell(CX,CY+2.2,r+.4,s+.4,fill=(112,100,84),outline=(60,50,42),width=L)
        for i in range(0,181,2):
            a=math.radians(i); x,y=CX+r*math.cos(a),CY+s*math.sin(a); d.line([P(x,y),P(x,y+2.2)],fill=(84,74,62),width=max(1,L//2))
        ell(CX,CY,r,s,fill=top,outline=(222,216,190),width=max(2,q//5))
    ring=lambda r,s,a,b:[(CX+r*math.cos(math.radians(t)),CY+s*math.sin(math.radians(t))) for t in range(a,b+1,2)]
    way(ring(60,41.5,0,360),1.7)                                                       # round the lower step
    way([(222,69),(221,58),(213,48),(202,41),(190,36.6)],2.6)                          # what comes up from the harbour goes in at the back
    d.polygon([P(208,104),P(222,104),P(225,119),P(205,119)],fill=(204,196,176),outline=(140,128,108),width=L); way([(215,119),(215,134)],5.4,(204,196,176),(140,128,108))
    steps(CX,121.4,124.8,9); steps(CX,132.4,136,9)
    way([(222,112),(252,107),(268,100),(282,96.6)],1.7); way([(155.4,90),(149,92)],1.7)
    # its shadow at eleven: the light that comes through the middle falls on the stone of that hour
    sh=Image.new('L',im.size); s=ImageDraw.Draw(sh)
    def cast(r,t=0): return [P(CX+r*math.cos(a)*math.cos(t)+h*SX,CY+r*math.cos(a)*math.sin(t)-h*SY) for a in(math.radians(i) for i in range(0,360,3)) for h in[max(0,35+r*math.sin(a))]]
    TH=math.radians(-34)
    s.polygon(cast(45),fill=105); s.polygon(cast(29),fill=0); inn=Image.new('L',im.size); e=ImageDraw.Draw(inn); e.polygon(cast(28,TH),fill=105); e.polygon(cast(17,TH),fill=0)
    x,y=CX+86*SX,CY-86*SY; s.ellipse([*P(x-9,y-6),*P(x+9,y+6)],fill=105)
    from PIL import ImageChops; sh=ImageChops.lighter(sh,inn); hm=Image.new('L',im.size); ImageDraw.Draw(hm).ellipse([*P(CX-T1[0],CY-T1[1]),*P(CX+T1[0],CY+T1[1])],fill=255)
    im.paste((26,34,54),(0,0),ImageChops.multiply(sh,hm)); d=ImageDraw.Draw(im)
    for i,x in enumerate((-37,-22,-11,0,11,22,37)): X,Y=CX+x,CY-28; ell(X,Y,1.3,fill=(232,228,214),outline=(50,44,42),width=max(2,q//5))
    # the building at the foot: steps in front, a green hill behind
    a,b=CX-36,CX+36; d.polygon([P(CX-26,86),P(CX+26,86),P(b,104),P(a,104)],fill=(214,206,186),outline=(60,50,42),width=max(2,q//5))
    y=88
    while y<103.6: k=(y-86)/18; d.line([P(CX-26-10*k,y),P(CX+26+10*k,y)],fill=(150,138,118),width=max(1,L)); y+=1.25
    d.rectangle([*P(CX-3.4,99.4),*P(CX+3.4,104.6)],fill=(178,166,142),outline=(60,50,42),width=L); d.rectangle([*P(CX-2,102.6),*P(CX+2,104.6)],fill=(250,204,110),outline=(60,50,42),width=L)
    for i in range(46):
        y=rnd.uniform(91,102.4); k=(y-86)/18; x=CX+rnd.uniform(-1,1)*(24+10*k)
        if abs(x-CX)>4.4: ell(x,y,.6,fill=rnd.choice([(70,90,160),(160,60,52),(200,160,60),(70,120,80),(120,80,150)]),outline=(48,36,34),width=max(1,L//2))
    d.polygon([P(CX-26,86),P(CX+26,86),P(CX+31,68),P(CX-31,68)],fill=(122,152,76),outline=(60,72,44),width=max(2,q//5))
    for i in range(70): y=rnd.uniform(69,81); x=CX+rnd.uniform(-27,27); ell(x,y,.35,fill=rnd.choice([(240,240,230),(240,210,90),(210,120,140)]))
    for x,y,r in((-24,73,2.6),(-16,71.6,2.1),(20,74,2.7),(26,71.4,2)): ell(CX+x,y,r,fill=(78,112,60),outline=(42,62,38),width=L)
    d.rectangle([*P(CX+4.6,67),*P(CX+9.4,70.4)],fill=(104,72,50),outline=(48,36,34),width=L)
    # the ring that turns, and the one that stands still over it, with the round house on top
    def bar(l,w,t,c,o,n):
        R=lambda u,v:P(CX+u*math.cos(t)-v*math.sin(t),CY+u*math.sin(t)+v*math.cos(t)); d.polygon([R(-l,-w),R(l,-w),R(l,w),R(-l,w)],fill=c,outline=(48,36,34),width=max(2,q//4))
        for i in range(1,n): u=-l+2*l*i/n; d.line([R(u,-w+.3),R(u,w-.3)],fill=o,width=L)
        return R
    bar(28,4.2,TH,(118,144,196),(92,116,168),14); bar(45,4.6,0,(226,216,192),(196,184,160),30)
    for s_ in(-1,1):
        for i in range(60): u=1-abs(rnd.gauss(0,.22)); ell(CX+s_*45*u,CY-4.4+rnd.random()*4.2*max(.2,u-.35),rnd.uniform(.5,1.1),fill=rnd.choice([(104,140,70),(122,152,76),(88,122,62)]))
    ell(CX,CY,9.6,fill=(214,198,166),outline=(48,36,34),width=max(2,q//4)); ell(CX,CY,6.6,fill=(226,212,182),outline=(172,154,122),width=L); ell(CX,CY,1.6,fill=(250,214,120),outline=(48,36,34),width=L)
    for i in range(12): a=math.radians(i*30+15); d.line([P(CX+2*math.cos(a),CY+2*math.sin(a)),P(CX+9.2*math.cos(a),CY+9.2*math.sin(a))],fill=(172,154,122),width=max(1,L//2))
    # the yard: the founder beside an empty stand, the stone of the south and the slab next to it
    for x in(209.4,): ell(x,109.4,1.5,fill=(160,154,146),outline=(48,36,34),width=L); ell(x,109.4,.7,fill=(226,222,210),outline=(48,36,34),width=L); ell(x+3.4,109.4,1.5,fill=(160,154,146),outline=(48,36,34),width=L)
    d.rectangle([*P(STONE[0]+2.2,115.4),*P(STONE[0]+5.4,117.8)],fill=(188,180,160),outline=(96,86,74),width=L); ell(*STONE,1.6,fill=(122,226,196),outline=(30,60,60),width=max(2,q//5))
    for x,y in((176,104),(182,111),(191,116),(254,104),(247,112),(238,117),(170,96)): ell(x,y,2.1,fill=(100,140,66),outline=(46,70,38),width=L); [ell(x+u,y+v,.4,fill=(200,60,46)) for u,v in((.7,-.5),(-.8,.4),(.1,1))]
if __name__=='__main__':
    import os,tempfile,subprocess
    q=16; X0,Y0,WW,HH=145,14,140,128; tmp=os.path.join(tempfile.gettempdir(),'colegio16.png')
    subprocess.run([sys.executable,os.path.join(os.path.dirname(os.path.abspath(__file__)),'colegio.py'),tmp],env={**os.environ,'CLEAN':'1','FULL':'1'},check=True)
    im=Image.open(tmp).convert('RGB').crop((X0*q,Y0*q,(X0+WW)*q,(Y0+HH)*q)); os.remove(tmp); d=ImageDraw.Draw(im); W,H=im.size
    N=[('El Aro','de pie, mirando a la capital; encima, la casa de Solenne',173,79.4),('El que gira','da la vuelta despacio durante el día',240.5,66.5),('La gradería','aquí se sienta el Colegio; en medio, la puerta',188,97.5),
     ('La loma','hierba por detrás, y el musgo subiendo por el Aro',203,75),('La puerta de atrás','da al almacén; por aquí suben los carros del puerto',228.5,64),
     ('Las piedras de las horas','la luz que pasa por el hueco cae en la hora que es: las once',CX-11,51.6),('La fundadora','con el pedestal vacío al lado',207,113),('La piedra del sur','no marca ninguna hora; la losa de al lado se levanta',225,121)]
    for i,(_,_,x,y) in enumerate(N): X,Y=(x-X0)*q,(y-Y0)*q; d.ellipse([X-34,Y-34,X+34,Y+34],fill=(158,34,34),outline=(255,248,232),width=5); d.text((X,Y),str(i+1),font=F(42),fill='white',anchor='mm')
    rows=(len(N)+1)//2; o=Image.new('RGB',(W+80,H+150+rows*120+20),(251,244,226)); o.paste(im,(40,110)); d=ImageDraw.Draw(o); ink=(48,36,34)
    d.rectangle([37,107,43+W,113+H],outline=(90,72,58),width=5); d.text((40,14),'La colina del Colegio, de cerca, a las once de la mañana',font=F(62),fill=ink)
    for i,(t,s,_,_) in enumerate(N):
        x,y=44+i//rows*1130,H+146+i%rows*120; d.ellipse([x,y,x+68,y+68],fill=(158,34,34)); d.text((x+34,y+34),str(i+1),font=F(40),fill='white',anchor='mm'); d.text((x+90,y-8),t,font=F(44),fill=ink); d.text((x+90,y+48),s,font=F(37,''),fill=(92,74,64))
    o=o.resize((o.width*3//4,o.height*3//4),Image.LANCZOS); o.save(sys.argv[1],quality=88); print(o.size)
