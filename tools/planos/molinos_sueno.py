"""The mills' quest: what you see in the dream, and how you take over the shield: python tools/planos/molinos_sueno.py docs/zonas/molinos-sueno.jpg"""
import sys,math,random
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
F=lambda z:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z); INK=(44,34,30); SOFT=(96,80,66); mix=lambda a,b,t:tuple(int(a[i]+(b[i]-a[i])*t) for i in range(3))
GOLD,WHITE,BLACK,RUST,VIO=(222,172,70),(222,214,196),(50,42,52),(140,56,46),(146,104,190); EDGE=(30,22,24); HOR=330; CX=1150
def glow(im,box,c,b,a=255):
    q=Image.new('L',im.size); ImageDraw.Draw(q).ellipse(box,fill=a); im.paste(c,(0,0),q.filter(ImageFilter.GaussianBlur(b)))
def dream(w=2000,h=760):
    r=random.Random(4); im=Image.new('RGB',(w,h)); d=ImageDraw.Draw(im)
    for y in range(h): d.line([0,y,w,y],fill=mix((58,42,60),(196,128,92),y/HOR) if y<HOR else mix((134,112,72),(74,66,44),(y-HOR)/(h-HOR)))
    for _ in range(26): x,y=r.uniform(0,w),r.uniform(-10,230); q=Image.new('L',(w,h)); ImageDraw.Draw(q).ellipse([x-220,y-22,x+220,y+26],fill=90); im.paste((44,34,46),(0,0),q.filter(ImageFilter.GaussianBlur(20)))
    d=ImageDraw.Draw(im); d.polygon([(0,HOR+4)]+[(x,HOR-16-22*abs(math.sin(x*.004+1))) for x in range(0,w+20,20)]+[(w,HOR+4)],fill=(104,76,72))
    # every spell goes to the same place
    for x0,y0,c,k in((820,300,(255,140,50),26),(900,120,(250,226,110),0),(1010,60,(150,216,255),16),(1330,90,(190,120,230),18),(1470,210,(130,200,90),14),(1530,300,(255,120,40),24)):
        n=34; p=[(x0+(CX-x0)*i/n,y0+(HOR-30-y0)*i/n-90*math.sin(i/n*math.pi)*(k>0)+(r.uniform(-16,16) if not k else 0)) for i in range(n+1)]
        q=Image.new('RGB',(w,h)); e=ImageDraw.Draw(q); e.line(p,fill=c,width=22 if k else 14,joint='curve'); im=ImageChops.screen(im,q.filter(ImageFilter.GaussianBlur(12))); d=ImageDraw.Draw(im); d.line(p,fill=mix(c,(255,255,255),.5),width=8 if k else 6,joint='curve')
    # the mills, as they stand from there: the first right at your left hand
    d.polygon([(0,470),(0,392),(120,372),(330,362),(560,352),(760,346),(860,356),(880,372),(700,392),(420,424),(180,452)],fill=(112,98,58)); d.line([(880,372),(700,392),(420,424),(180,452),(0,470)],fill=(66,54,38),width=12)
    for i,(x,y,s) in enumerate(((193,392,1.1),(325,384,1.12),(446,376,1.04),(578,370,.98),(736,362,.9))):
        d.polygon([(x-27*s,y),(x-18*s,y-92*s),(x+18*s,y-92*s),(x+27*s,y)],fill=(190,166,140),outline=EDGE,width=3); d.polygon([(x+4*s,y),(x+4*s,y-92*s),(x+18*s,y-92*s),(x+27*s,y)],fill=(128,100,88)); d.polygon([(x-23*s,y-90*s),(x,y-122*s),(x+23*s,y-90*s)],fill=(126,62,48),outline=EDGE,width=3)
        o=(x,y-94*s); t=.3+i*.5
        for j in range(4): a=t+j*math.pi/2; c,z=math.cos(a),math.sin(a); e=(o[0]+c*70*s,o[1]+z*70*s); k=(-z*15*s,c*15*s); d.polygon([(o[0]+c*16*s,o[1]+z*16*s),e,(e[0]+k[0],e[1]+k[1]),(o[0]+c*16*s+k[0],o[1]+z*16*s+k[1])],fill=(226,206,172),outline=EDGE,width=2); d.line([o,e],fill=(70,48,38),width=5)
        d.ellipse([o[0]-6,o[1]-6,o[0]+6,o[1]+6],fill=(70,48,38))
    # both armies, mixed, all with their backs to you and their eyes on one place
    S=sorted([(z,CX+(r.uniform(-1,1))*(330+620*z)) for z in [r.random()**1.3 for _ in range(330)]],key=lambda v:v[0])
    for z,x in S:
        y=HOR+12+168*z; u=(13+64*z)
        if x<560 and y<440 or abs(x-1254)<190 and y>452 or x>1560 and z>.5: continue
        side=r.random()<.5; c=(WHITE,GOLD)[r.random()<.3] if side else (BLACK,RUST)[r.random()<.3]; c=mix((190,140,104),c,.35+.65*z); o=mix((150,110,90),EDGE,z); l=max(1,int(1+2*z))
        lean=(CX-x)*.02; sp=(CX-x)/700
        if r.random()<.6: d.line([(x+u*.34,y-u*.3),(x+u*.34+sp*u*.9,y-u*1.9)],fill=o,width=max(1,int(u*.06)))
        d.polygon([(x-u*.3,y),(x-u*.24+lean*.3,y-u*.72),(x+u*.24+lean*.3,y-u*.72),(x+u*.3,y)],fill=c,outline=o,width=l); d.line([(x+lean*.2,y-u*.66),(x,y-2)],fill=mix(c,o,.4),width=l); d.ellipse([x-u*.16+lean*.4,y-u*1.02,x+u*.16+lean*.4,y-u*.68],fill=mix(c,(150,142,134),.5),outline=o,width=l)
        if r.random()<.05 and z>.2: d.line([(x-u*.4,y),(x-u*.4,y-u*2.5)],fill=o,width=max(2,int(u*.06))); d.polygon([(x-u*.4,y-u*2.5),(x+u*.4,y-u*2.36),(x+u*.16,y-u*2.1),(x+u*.4,y-u*1.86),(x-u*.4,y-u*1.8)],fill=c,outline=o,width=l)
    # the pond straight ahead
    d.ellipse([1090,478,1420,546],fill=(112,112,104),outline=(62,56,40),width=7); d.ellipse([1120,486,1390,528],fill=(206,178,150))
    for _ in range(620): x,y=r.uniform(0,w),r.uniform(520,h); z=(y-500)/260; d.line([(x,y),(x-6-16*z,y-10-26*z)],fill=r.choice(((110,96,54),(152,130,78),(88,80,46))),width=int(2+2*z))
    # the middle: it can't be looked at
    for R,a,b in((330,70,90),(200,150,60),(110,255,34)): glow(im,[CX-R*1.3,HOR-24-R*.8,CX+R*1.3,HOR-24+R*.8],(255,250,238),b,a)
    # the shield, half of each, and where it is being pushed in
    q=Image.new('L',(w,h)); ImageDraw.Draw(q).ellipse([330,40,1790,1260],fill=26); ImageDraw.Draw(q).ellipse([372,80,1748,1260],fill=10); im.paste((240,232,250),(0,0),q); ov=Image.new('RGB',(w,h)); e=ImageDraw.Draw(ov)
    for R,wd in((0,16),(26,5)):
        P=[]
        for i in range(181):
            a=math.pi+math.pi*i/180; x,y=1060+(730-R)*math.cos(a),650+(610-R)*math.sin(a); k=math.exp(-((x-CX)/130)**2); y+=60*k+6*math.sin(i*.9)*k; P.append((x,y))
        for i,(a,b) in enumerate(zip(P,P[1:])): e.line([a,b],fill=mix((255,206,104),(186,130,240),min(1,max(0,(i-78)/24))),width=wd)
    im=ImageChops.screen(im,ov.filter(ImageFilter.GaussianBlur(14))); im=ImageChops.screen(im,ov); d=ImageDraw.Draw(im)
    # Thyra, at your right hand
    def part(p,c,lw=6): d.polygon(p,fill=c); d.line(p+p[:1],fill=EDGE,width=lw,joint='curve')
    part([(1560,h+10),(1600,560),(1640,450),(1700,404),(1790,410),(1856,470),(1900,600),(1930,h+10)],(66,54,70)); part([(1700,408),(1786,412),(1850,480),(1890,620),(1916,h+10),(1800,h+10),(1770,560)],(48,38,52),4)
    part([(1664,440),(1560,412),(1470,352),(1452,386),(1530,466),(1640,530)],(78,62,82)); part([(1480,360),(1452,330),(1444,286),(1454,284),(1464,318),(1462,272),(1473,270),(1480,314),(1484,270),(1495,272),(1496,318),(1506,284),(1516,288),(1510,344),(1522,330),(1530,340),(1508,376)],(214,164,132),4)
    part([(1690,420),(1678,370),(1650,362),(1652,340),(1634,328),(1650,300),(1652,262),(1690,226),(1750,222),(1796,262),(1800,330),(1776,390),(1770,420)],(214,164,132)); d.polygon([(1656,258),(1690,214),(1756,208),(1812,252),(1822,340),(1800,430),(1752,440),(1760,360),(1738,300),(1712,262)],fill=(74,42,40)); d.line([(1656,258),(1690,214),(1756,208),(1812,252),(1822,340),(1800,430),(1752,440),(1760,360),(1738,300),(1712,262),(1656,258)],fill=EDGE,width=6,joint='curve')
    d.line([(1658,298),(1676,294)],fill=EDGE,width=6); d.line([(1654,284),(1680,276)],fill=(60,34,32),width=6); d.line([(1652,346),(1670,344)],fill=(130,70,62),width=5); d.line([(1700,300),(1712,332),(1704,352)],fill=(150,40,36),width=6)
    # your own hands: an old sleeve of the Order
    for s,x in((1,760),(-1,1010)):
        M=lambda p:[(x+s*u,v) for u,v in p]
        part(M([(-110,h+10),(-34,610),(44,590),(70,620),(20,h+10)]),(222,212,190)); part(M([(-40,618),(44,592),(58,616),(-26,646)]),GOLD,5); part(M([(-24,614),(-30,560),(-50,500),(-36,494),(-16,540),(-22,462),(-6,460),(4,532),(10,452),(26,453),(24,534),(42,466),(56,470),(46,544),(72,528),(80,542),(44,594)]),(204,156,122),5)
    q=Image.new('L',(w,h),150); ImageDraw.Draw(q).ellipse([-120,-90,w+120,h+90],fill=0); im.paste((40,26,34),(0,0),q.filter(ImageFilter.GaussianBlur(90))); return im
def panel(k,w=476,h=470):
    r=random.Random(7); im=Image.new('RGB',(w,h),(150,148,84)); d=ImageDraw.Draw(im); q=Image.new('L',(w,h)); e=ImageDraw.Draw(q); [e.ellipse([x-60,y-40,x+60,y+40],fill=90) for x,y in [(r.uniform(0,w),r.uniform(0,h)) for _ in range(14)]]; im.paste((130,136,74),(0,0),q.filter(ImageFilter.GaussianBlur(24))); d=ImageDraw.Draw(im); X,Y,R=238,262,128
    for _ in range(900):
        x,y=r.uniform(0,w),r.uniform(0,h); ok=math.hypot(x-X,y-Y)<R and k<3; f=.5+.5*math.sin((x*.6+y*1.1)/38); c=(212,206,132) if f>.62 and not ok else (112,116,58); d.line([(x,y),(x,y-13)] if ok else [(x,y),(x+12+8*f,y-8)],fill=c,width=3)
    def arc(R,a,b,c,wd,sh=1.,cy=Y):
        o=Image.new('RGB',(w,h)); e=ImageDraw.Draw(o); e.arc([X-R,cy-R*.92*sh,X+R,cy+R*.92*sh],a,b,fill=c,width=wd); return o
    def light(im,o): return ImageChops.screen(ImageChops.screen(im,o.filter(ImageFilter.GaussianBlur(9))),o)
    def man(d,x,y,c,up=1,dust=0,hair=(74,42,40)):
        z=lambda a:mix(a,(186,180,160),.55*dust+.25); o=z(EDGE) if dust else mix(EDGE,(120,110,100),.3); d.ellipse([x-27,y-13,x+27,y+31],fill=z(c),outline=o,width=4); [d.line([(x+s*18,y-2),(x+s*13,y-33)],fill=o,width=15) or d.line([(x+s*18,y-2),(x+s*13,y-33)],fill=z(c),width=9) or d.ellipse([x+s*13-6,y-42,x+s*13+6,y-30],fill=z((214,164,132)),outline=o,width=3) for s in(-1,1) if up]; d.ellipse([x-14,y-17,x+14,y+11],fill=z(hair),outline=o,width=4)
    me=Image.open('godot/assets/people/mage-blue-push1.png').convert('RGBA').resize((118,118),Image.LANCZOS)
    if k==0: pass
    if k in(1,2):
        d=ImageDraw.Draw(im); man(d,X-34,Y+10,WHITE,k==1); man(d,X+34,Y+10,(78,62,82),k==1); im=light(im,arc(104,188,270,(255,200,90),11)) if k==1 else im; im=light(im,arc(104,270,352,(180,120,240),11)) if k==1 else im
    if k==2:
        o=Image.new('RGB',(w,h)); e=ImageDraw.Draw(o)
        for i in range(3): y=118-i*44; e.polygon([(X-70+i*10,y-16),(X,y+26),(X+70-i*10,y-16),(X+46-i*8,y-26),(X,y+4),(X-46+i*8,y-26)],fill=mix((255,250,238),(150,140,120),i*.3))
        im=light(im,o)
    if k==3:
        for _ in range(150): t=r.random(); x=X+r.choice((-34,34))+r.uniform(-20,20)+t*120; y=Y+20+r.uniform(-16,22)-t*84; s=r.uniform(2,6)*(1-t*.6); ImageDraw.Draw(im).ellipse([x-s,y-s,x+s,y+s],fill=mix((226,214,184),(200,196,140),t))
        d=ImageDraw.Draw(im); d.ellipse([X-62,Y+2,X-10,Y+44],fill=(128,120,72)); d.ellipse([X+10,Y+2,X+62,Y+44],fill=(128,120,72)); d.ellipse([X-44,Y+12,X-30,Y+26],fill=GOLD,outline=EDGE,width=3); d.ellipse([X+30,Y+12,X+44,Y+26],fill=BLACK,outline=EDGE,width=3)
    at={0:(X,Y+150),1:(X,Y+74),2:(X,Y+72),3:(X,Y+92)}[k]; im.paste(me,(at[0]-59,at[1]-59),me)
    if k in(1,2): im=light(im,arc(134 if k==1 else 128,214,326,(110,190,255),13))
    return im
if __name__=='__main__':
    O=Image.new('RGB',(2080,1560),(252,244,228)); d=ImageDraw.Draw(O); d.text((40,16),'Las botas en la puerta',font=F(50),fill=INK); d.text((40,92),'El sueño: lo que vio un soldado de la Orden',font=F(36),fill=INK); O.paste(dream(),(40,146)); d.rectangle([40,146,2040,906],outline=(66,48,38),width=6)
    d=ImageDraw.Draw(O)
    for x,t in((60,'El primer molino, justo a tu izquierda'),(1050,'La charca, delante'),(1700,'Thyra, del Círculo')): b=d.textbbox((x,864),t,font=F(28),anchor='lm'); d.rectangle([b[0]-10,b[1]-8,b[2]+10,b[3]+10],fill=(252,246,228),outline=(92,70,48),width=2); d.text((x,864),t,font=F(28),fill=INK,anchor='lm')
    d.text((40,926),'El relevo',font=F(36),fill=INK)
    for i,(a,b) in enumerate((('La hierba quieta','Pasa la racha, y ahí no'),('Levantas tu escudo','Y se enciende el de ellos'),('Ellos sueltan el suyo','El último golpe lo paras tú'),('¿Ha terminado?','Se deshacen, y entra el viento'))): x=40+i*508; O.paste(panel(i),(x,982)); d.rectangle([x,982,x+476,1452],outline=(66,48,38),width=5); d.text((x,1462),a,font=F(33),fill=INK); d.text((x,1506),b,font=F(26),fill=SOFT)
    O.save(sys.argv[1],quality=90); print(O.size)
