# Las rodadas after each ending of the city's great quest, side by side: python tools/planos/zonas/rodadas_despues.py
import math,random
from PIL import Image,ImageDraw,ImageFont
SRC=open('tools/planos/zonas/rodadas.py',encoding='utf-8').read(); S=8
F=lambda z:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z)
def base(fin):
    n={'CLEAN':True,'FIN':fin}; exec(SRC,n); return n
def pin(d,x,y,t): X,Y=x*S,y*S; d.ellipse([X-46,Y-46,X+46,Y+46],fill=(166,28,34),outline='white',width=7); d.text((X,Y-3),t,font=F(56),fill='white',anchor='mm')
def flock(d,q,seed):
    r=random.Random(seed)
    for x,y in q:
        for _ in range(7):
            a,b=x+r.uniform(-6,6),y+r.uniform(-4,4); d.ellipse([(a-1)*S,(b-.7)*S,(a+1)*S,(b+.7)*S],fill=(240,236,222),outline=(104,96,84),width=2); d.ellipse([(a+.7)*S,(b-.4)*S,(a+1.5)*S,(b+.4)*S],fill=(70,62,58))
def lejos():
    n=base('lejos'); m=n['m']; d=n['d']=ImageDraw.Draw(m); box=n['box']; P=n['P']; q=n['sm']([(205,214),(180,215),(148,209),(117,192),(96,160),(86,136),(84,120),(84,80),(84,62)],20)
    for w,c in((5.4,(112,96,72)),(4.4,(150,130,98))):
        for x,y in q: d.ellipse(P([(x-w/2,y-w/2),(x+w/2,y+w/2)]),fill=c)
    # a small gate cut in each great door
    box(84,61.5,7,5.6,0,(38,34,36)); box(198.5,215,7,5.6,90,(38,34,36))
    import importlib.util; sp=importlib.util.spec_from_file_location('convoy','tools/planos/zonas/convoy.py'); co=importlib.util.module_from_spec(sp); sp.loader.exec_module(co)
    c=co.camp(24).resize((co.W*S,co.H*S),Image.LANCZOS); m.paste(c,(64*S,80*S),c); d=n['d']=ImageDraw.Draw(m)
    flock(d,((128,96),(128,190),(168,176),(118,128)),3)
    box(171,176,7,5,38,(150,96,60),(70,46,34),5); box(171,176,7,.6,38,(110,70,46)); house(n)
    return m
def house(n):
    box=n['box']; box(150,118,10,7.4,-20,(120,104,92),(52,44,40),6); box(147.6,118.6,4.6,6.6,-20,(150,102,74)); box(152,116.6,3,5.6,-20,(104,110,114)); n['cog'](157,112,2.6,teeth=9)
def medias():
    n=base('medias'); m=n['m']; d=n['d']; box=n['box']; P=n['P']; import importlib.util
    sp=importlib.util.spec_from_file_location('fort','tools/planos/zonas/fort.py'); fo=importlib.util.module_from_spec(sp); sp.loader.exec_module(fo)
    q=fo.fort(S); m.paste(q,(int(57*S),int(64*S)),q); d=n['d']=ImageDraw.Draw(m)
    # two of its four furnaces are out
    for x in(70.7,79.4): d.ellipse(P([(x-3.2,82.8),(x+3.2,89.2)]),fill=(44,38,40),outline=(30,26,28),width=5)
    # the engine, a furnace at a time, on its way to the other end
    for x,y,a in((134,84,62),(133,128,106)):
        box(x,y,9,9,a,(74,68,70),(40,34,34),6); d.ellipse(P([(x-3,y-3),(x+3,y+3)]),fill=(236,140,54),outline=(120,58,34),width=8)
    for a,b in(((140,71),(135,80)),((140,139),(134,132))): d.line(P([a,b]),fill=(40,36,36),width=8)
    house(n); return m
def hundida():
    n=base(''); m=n['m']; d=n['d']=ImageDraw.Draw(m); box=n['box']; P=n['P']; r=random.Random(5)
    for i in range(210):
        x,y=r.uniform(188,209),r.uniform(186,244)
        if x<194+4*math.sin(y/5): continue
        z=r.uniform(1.4,4.2); d.regular_polygon((x*S,y*S,z*S),6,rotation=r.uniform(0,60),fill=r.choice(((112,106,102),(96,90,88),(130,122,114))),outline=(58,52,50))
    d.ellipse(P([(190.4,212),(195.4,217)]),fill=(28,24,26),outline=(126,88,54),width=9)
    # the great door of the old tunnel, on the ground: the names are cut in it
    box(176,196,24,5,64,(122,116,112),(48,42,42),6)
    for i in range(-7,8): t=math.radians(64); box(176+i*1.5*math.cos(t),196+i*1.5*math.sin(t),.5,3.4,64,(74,66,64),None,1)
    # those who came out: roofs of hull plates and sail cloth
    for x,y,a in((150,204,8),(158,212,-14),(146,216,20),(137,205,-6),(154,224,4),(140,226,-18),(128,215,12),(165,222,30)):
        c=r.choice(((150,102,74),(112,116,120),(86,136,132),(186,160,112))); box(x,y,6.4,4.6,a,c,(56,46,42),4); box(x,y,6.4,.6,a,tuple(int(v*.72) for v in c))
    for x,y in((148,210),(158,218),(135,214)): d.ellipse(P([(x-1.4,y-1.4),(x+1.4,y+1.4)]),fill=(236,130,44),outline=(70,60,54),width=5)
    # its smoke, still finding a way out of the mountain
    q=Image.new('RGBA',m.size,(0,0,0,0)); e=ImageDraw.Draw(q)
    for x,y in((204,176),(207,160),(203,258)):
        for i in range(9): z=1.2+i*.5; a=x-i*1.6+math.sin(i)*1.2; b=y-i*3; e.ellipse([(a-z)*S,(b-z)*S,(a+z)*S,(b+z)*S],fill=(216,210,204,120-i*11))
    m.paste(q,(0,0),q); d=n['d']=ImageDraw.Draw(m); box(84,61.5,40,5.4,0,(30,26,28)); return m
WHAT=(('Se instala lejos',lejos,(((57,94),'El campamento de los convoyes, donde\nparaba ella: tres días sí y tres no'),((140,190),'Hierba en los surcos, y un rebaño'),((182,168),'La caseta de Gerda'),((164,106),'El chatarrero ya tiene casa'),((102,64),'Los túneles, abiertos a pie'))),
 ('Cambia la ruta a medias',medias,(((84,48),'El túnel nuevo, cerrado: tu pueblo\nya no tiembla'),((148,90),'El apartadero, otra vez en marcha:\nllevan el motor a la otra punta'),((112,176),'Se queda más días, y más barro'),((164,120),'El chatarrero vende más que nunca'))),
 ('Se hunde con el túnel',hundida,(((182,226),'La boca, tapada, con un agujero\npor donde cabe una persona'),((126,200),'Los que han salido'),((168,184),'La puerta caída, con los nombres'),((192,170),'El humo sigue saliendo del monte'),((84,48),'El túnel nuevo, abierto y vacío'))))
w,h=210*4,280*4; G=50; im=Image.new('RGB',(G+3*(w+G),150+h+420),(252,244,228)); D=ImageDraw.Draw(im)
for i,(t,fn,pins) in enumerate(WHAT):
    m=fn(); d=ImageDraw.Draw(m)
    for j,((x,y),_) in enumerate(pins): pin(d,x,y,str(j+1))
    X=G+i*(w+G); im.paste(m.resize((w,h),Image.LANCZOS),(X,120)); D.rectangle([X,120,X+w,120+h],outline=(66,48,38),width=5); D.text((X,38),t,font=F(50),fill=(44,34,30)); y=120+h+26
    for j,(_,s) in enumerate(pins):
        D.ellipse([X,y,X+46,y+46],fill=(166,28,34)); D.text((X+23,y+21),str(j+1),font=F(28),fill='white',anchor='mm'); D.multiline_text((X+62,y+1),s,font=F(33),fill=(74,60,50),spacing=4); y+=62+42*s.count('\n')
im.save('docs/zonas/rodadas-despues.jpg',quality=88); print(im.size)
