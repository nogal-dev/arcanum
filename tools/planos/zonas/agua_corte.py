"""The city of water seen from the front, and two rooms of it: python tools/planos/zonas/agua_corte.py <out.jpg>"""
import sys,math,random
from PIL import Image,ImageDraw,ImageFilter,ImageChops,ImageFont
S=6.6; W,H=430,214; SS=(int(W*S),int(H*S)); g=random.Random(4)                          # metres; the plan's squares are 1.5 m
F=lambda s:ImageFont.truetype('C:/Windows/Fonts/seguisb.ttf',s) if s<46 else ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',s)
INK=(40,34,30); mix=lambda a,b,t:tuple(int(x+(y-x)*t) for x,y in zip(a,b)); T=lambda x,z:(x*S,(H-z)*S); P=lambda q:[T(*v) for v in q]
SEA,SH=184,118; CX,LIP=196,214                                                        # the surface, the shelf; the tower and the lip
FLOOR=[(-4,SH+2),(60,SH),(LIP,SH)]+[v for k in range(7) for v in((LIP+18*k,SH-7*(k+1)),(LIP+18*(k+1),SH-7*(k+1)))]+[(LIP+128,56),(LIP+134,30),(LIP+143,10),(434,6)]
def fl(x):
    for a,b in zip(FLOOR,FLOOR[1:]):
        if a[0]<=x<=b[0] and b[0]>a[0]: return a[1]+(b[1]-a[1])*(x-a[0])/(b[0]-a[0])
    return 0
gem=lambda h,w,t: [(CX-h,fl(CX-h)),(CX-h,SH+w),(CX-h*.46,SH+t),(CX+h*.46,SH+t),(CX+h,SH+w),(CX+h,fl(CX+h))]
HX=73; NOW,OLD=gem(HX,22,48),gem(157,28,59)
im=Image.new('RGB',SS); d=ImageDraw.Draw(im); gl=Image.new('RGB',SS); gd=ImageDraw.Draw(gl); glow=lambda x,z,r,c: gd.ellipse([*T(x-r,z+r),*T(x+r,z-r)],fill=c)
for y in range(SS[1]):
    z=H-y/S; d.line([0,y,SS[0],y],fill=mix((232,236,224),(126,180,212),min(1,(z-SEA)/30)) if z>SEA else mix((72,150,180),(8,22,42),min(1,(SEA-z)/150)**.8))
d.polygon(P([(-4,SEA),(0,SEA+7),(50,SEA+10),(92,SEA+4),(150,SEA)]),fill=(150,184,196))
ray=Image.new('L',SS); rd=ImageDraw.Draw(ray); [rd.polygon(P([(x,SEA),(x+w,SEA),(x+w*1.5-34,SH-10),(x-34,SH-10)]),fill=34) for x,w in((34,9),(80,15),(150,8),(210,18),(276,10),(330,7))]; im.paste((190,236,236),(0,0),ray.filter(ImageFilter.GaussianBlur(9))); d=ImageDraw.Draw(im)
# what lives below
b=Image.new('L',SS); bd=ImageDraw.Draw(b)
for i in range(240): t=i/239; x=426-94*t+16*math.sin(t*6.2); z=74-52*math.sin(t*2.9)+20*math.sin(t*6); r=13*math.sin(math.pi*min(1,.12+t*.9))+1; bd.ellipse([*T(x-r,z+r),*T(x+r,z-r)],fill=255)
im.paste((22,56,82),(0,0),b.filter(ImageFilter.GaussianBlur(7)).point(lambda v:int(v*.75))); d=ImageDraw.Draw(im); glow(372,34,12,(20,120,130)); glow(372,34,5,(80,230,230))
d.polygon(P(FLOOR+[(434,-4),(-4,-4)]),fill=(70,78,92)); d.line(P(FLOOR),fill=(132,148,152),width=8)
for _ in range(210):
    x=g.uniform(0,344); z=g.uniform(0,fl(x)-5) if fl(x)>8 else 0; w=g.uniform(4,12)
    if z>2 and fl(x+w)>z+4: d.polygon(P([(x-w,z),(x-w*.3,z+w*.3),(x+w,z+w*.12),(x+w*.4,z-w*.25)]),fill=mix((70,78,92),g.choice(((54,62,78),(88,98,110))),.7))
# the air inside
hm=Image.new('L',SS); ImageDraw.Draw(hm).polygon(P(NOW+[v for v in FLOOR[::-1] if CX-HX<v[0]<CX+HX]),fill=255); im.paste((206,228,220),(0,0),hm.point(lambda v:int(v*.86))); d=ImageDraw.Draw(im)
inn=lambda x:abs(x-CX)<HX
def house(x,w,h,k,far=False):
    z=min(fl(x-w/2),fl(x+w/2)); dry=inn(x); c=((236,230,214),(150,196,186),(222,190,152),(130,178,182))[k%4]; r=((186,98,74),(84,132,142),(168,120,86),(96,150,146))[k%4]; t=0 if dry else .62+.05*max(0,(x-LIP)/22); dk=(40,90,116) if x<LIP+40 else (22,52,80); f=lambda v:mix(v,dk,min(.86,t+(.25 if far else 0))); o=f((66,54,52))
    d.rectangle([*T(x-w/2,z+h),*T(x+w/2,z)],fill=f(c),outline=o,width=4); d.polygon(P([(x-w/2-.8,z+h),(x,z+h+w*.36),(x+w/2+.8,z+h)]),fill=f(r),outline=o)
    for fl_ in range(int(h//3.2)):
        for u in(-.25,.25): a,b_=x+u*w,z+1.1+fl_*3.2; on=(int(x)*7+fl_*3+int(u*8))%5<2; d.rectangle([*T(a-.6,b_+1.5),*T(a+.6,b_)],fill=((255,214,128) if dry else (150,240,214)) if on else f((58,70,86))); on and glow(a,b_+.7,2.4,(80,56,20) if dry else (14,70,64))
for far in(1,0):
    x=42-far*4
    while x<338:
        w=g.uniform(7,9.6); k=g.randrange(4); x+=w/2+.8; ok=abs(x-CX)>17 and not(x+w/2>LIP and x-w/2<LIP) and (x<LIP or ((x-LIP)%18>w/2+.8 and (x-LIP)%18<18-w/2)) and abs(x-152)>(0 if far else 9) and abs(x-87)>19
        if ok and g.random()>.05: house(x,w,(g.choice((7,10)) if inn(x) else g.choice((4,7)))+far*4,k,far)
        x+=w/2+.5
# the street of water on its arches, with them swimming in it
for x in range(12,344,9):
    z=fl(x); h=SH+11; dry=inn(x); c=(214,206,186) if dry else mix((120,140,146),(40,70,96),max(0,min(1,(x-240)/90)))
    if abs(x-CX)>8: d.rectangle([*T(x-.8,h),*T(x+.8,z)],fill=c,outline=mix(c,(40,40,50),.5),width=2); d.arc([*T(x,h+1),*T(x+9,h-7)],180,360,fill=c,width=9)
for x in range(0,344,2): dry=inn(x); d.rectangle([*T(x,SH+14),*T(x+2,SH+10.6)],fill=(222,214,194) if dry else mix((128,150,154),(44,76,100),max(0,min(1,(x-240)/90)))); d.rectangle([*T(x,SH+13.6),*T(x+2,SH+11.6)],fill=(70,162,194) if dry else (58,128,158) if x<270 else (40,92,124))
def swim(x,z,t,k=1.0,c=(150,226,198)): r=lambda u,v:(x+k*(u*math.cos(t)-v*math.sin(t)),z+k*(u*math.sin(t)+v*math.cos(t))); d.polygon(P([r(2.3,0),r(.9,.75),r(-1.4,.3),r(-3,1.1),r(-2.6,0),r(-3,-1.1),r(-1.4,-.3),r(.9,-.75)]),fill=c,outline=(24,64,78),width=3)
for x,z,t,k in((48,140,.2,1.1),(30,128,-.3,1),(112,160,-.5,1.1),(290,128,2.8,1.1),(306,106,-.9,1.1),(276,152,.4,1.2),(146,SH+12.6,0,.8),(224,SH+12.6,3.14,.8),(262,SH+12.6,3.14,.8)): swim(x,z,t,k)
# the needle, its harbour, the pier and the bell going down
d.polygon(P([(62,SH),(68,142),(72,168),(70,SEA+4),(78,SEA+9),(92,SEA+8),(101,SEA+5),(99,166),(105,140),(112,SH)]),fill=(104,106,108),outline=(54,58,66)); d.polygon(P([(70,SEA+4),(78,SEA+9),(92,SEA+8),(101,SEA+5),(96,SEA+3)]),fill=(132,150,98)); d.line(P([(72,150),(80,140),(78,128)]),fill=(74,78,84),width=6)
for x,c in((80,(196,110,82)),(89,(214,170,120))): d.rectangle([*T(x-3.4,SEA+13),*T(x+3.4,SEA+8)],fill=(238,228,206),outline=(66,50,44),width=3); d.polygon(P([(x-4.2,SEA+13),(x,SEA+16.6),(x+4.2,SEA+13)]),fill=c,outline=(66,50,44))
for x in(104,113,122,131,140,149): d.line(P([(x,SEA+5),(x,SEA-(7 if x>108 else 12))]),fill=(84,58,42),width=9)
for x in(108,117,126,135,144): d.line(P([(x-3.6,SEA-6),(x+4,SEA+4)]),fill=(104,74,52),width=5)
d.rectangle([*T(98,SEA+6),*T(156,SEA+4.6)],fill=(150,106,70),outline=(66,46,36),width=3); d.line(P([(146,SEA+6),(146,SEA+15),(153,SEA+15),(146,SEA+10)]),fill=(84,58,42),width=9); BZ=SH+34; d.line(P([(153,SEA+15),(153,BZ+7)]),fill=(58,52,50),width=5)
d.polygon(P([(149,BZ),(150,BZ+5),(152,BZ+7.4),(154,BZ+7.4),(156,BZ+5),(157,BZ)]),fill=(206,150,66),outline=(84,56,28)); d.line(P([(149.4,BZ+1.6),(156.6,BZ+1.6)]),fill=(120,80,36),width=5); d.ellipse([*T(152,BZ+5),*T(154,BZ+3)],fill=(255,232,170),outline=(84,56,28),width=3); glow(153,BZ+3.6,7,(70,50,18))
for x,s in((46,1),(18,.8)): d.polygon(P([(x-7*s,SEA+2.4),(x+8*s,SEA+2.6),(x+5*s,SEA-1),(x-5*s,SEA-1)]),fill=(126,84,56),outline=(60,42,32)); d.line(P([(x,SEA+2),(x,SEA+14*s)]),fill=(70,50,38),width=6); d.polygon(P([(x+.8,SEA+13*s),(x+.8,SEA+3.6),(x+7.6*s,SEA+4)]),fill=(244,236,214),outline=(110,96,80))
d.line(P([(x,SEA+.5*math.sin(x*.9)) for x in range(-1,432)]),fill=(214,240,242),width=7)
# the tower, with the light the walls hang from
d.polygon(P([(CX-6,SH),(CX-4.6,SH+27),(CX+4.6,SH+27),(CX+6,SH)]),fill=(240,236,224),outline=(84,76,74)); d.rectangle([*T(CX-7,SH+29),*T(CX+7,SH+27)],fill=(222,214,196),outline=(84,76,74),width=4); [d.line(P([(CX+u,SH+29),(CX+u*.5,SH+35)]),fill=(180,170,152),width=8) for u in(-6,-3,0,3,6)]; [d.arc([*T(CX-2,SH+z+3.4),*T(CX+2,SH+z-1)],180,360,fill=(120,110,104),width=5) for z in(6,14,21)]
d.ellipse([*T(CX-2.6,SH+37),*T(CX+2.6,SH+31.8)],fill=(228,255,255)); glow(CX,SH+34.4,13,(60,120,124)); glow(CX,SH+34,40,(18,40,42))
for q in NOW[1:5]: d.line(P([(CX,SH+34.4),q]),fill=(206,248,252),width=3)
# the walls of water: faces that meet above; the right one trembles
fc=Image.new('L',SS); fd=ImageDraw.Draw(fc); fd.polygon(P([(CX-HX,SH),(CX-HX,SH+22),(CX-HX*.46,SH+48),(CX-HX/2,SH+22),(CX-HX/2,SH)]),fill=54); fd.polygon(P([(CX+HX,fl(CX+HX)),(CX+HX,SH+22),(CX+HX*.46,SH+48),(CX+HX/2,SH+22),(CX+HX/2,fl(CX+HX/2))]),fill=38); im.paste((130,210,228),(0,0),fc); d=ImageDraw.Draw(im)
for q in([(CX-HX/2,SH),(CX-HX/2,SH+22),(CX-HX*.46,SH+48)],[(CX+HX/2,SH-7),(CX+HX/2,SH+22),(CX+HX*.46,SH+48)],[(CX-HX,SH+22),(CX+HX,SH+22)]): d.line(P(q),fill=(188,232,238),width=3)
d.line(P(NOW[:5]),fill=(224,250,252),width=12,joint='curve'); a,b_=NOW[4],NOW[5]
for k in range(0,16,2): z=lambda t:a[1]+(b_[1]-a[1])*t; d.line(P([(a[0]+math.sin(k)*.7,z(k/16)),(a[0]+math.sin(k+1)*.7,z((k+1)/16))]),fill=(224,250,252),width=9)
for a,b_ in zip(OLD,OLD[1:]):
    n=max(2,int(math.dist(a,b_)/2.4)); [d.line(P([(a[0]+(b_[0]-a[0])*i/n,a[1]+(b_[1]-a[1])*i/n),(a[0]+(b_[0]-a[0])*(i+.9)/n,a[1]+(b_[1]-a[1])*(i+.9)/n)]),fill=(190,230,238),width=5) for i in range(0,n,2)]
im=ImageChops.screen(im,gl.filter(ImageFilter.GaussianBlur(18)))
# two rooms, close
RW,RH=(SS[0]-30)//2,760
def man(d,x,y,h,c,sit=False,skin=(226,184,150),hair=(90,64,48),hat=False):
    d.polygon([(x-h*.2,y),(x+h*.2,y),(x+h*.13,y-h*.66),(x-h*.13,y-h*.66)],fill=c,outline=INK,width=4); d.ellipse([x-h*.12,y-h*.92,x+h*.12,y-h*.64],fill=skin,outline=INK,width=4); d.pieslice([x-h*.13,y-h*.95,x+h*.13,y-h*.64],185,355,fill=hair,outline=INK,width=3)
def kitchen():
    q=Image.new('RGB',(RW,RH),(214,190,154)); d=ImageDraw.Draw(q); fy=RH-96; mx=RW//2+20
    for i in range(8): d.line([0,i*92+20,RW,i*92+20],fill=(200,174,138),width=4)
    d.rectangle([0,fy,RW,RH],fill=(150,112,80)); [d.line([x,fy,x-60,RH],fill=(122,88,62),width=5) for x in range(0,RW+90,120)]; d.line([0,fy,RW,fy],fill=(86,60,46),width=8)
    d.rectangle([60,fy-330,250,fy],fill=(150,120,104),outline=INK,width=5); d.polygon([(60,fy-330),(110,fy-520),(200,fy-520),(250,fy-330)],fill=(168,138,120),outline=INK); d.pieslice([90,fy-200,220,fy+110],180,360,fill=(50,36,34)); d.polygon([(118,fy),(132,fy-70),(150,fy-40),(164,fy-96),(184,fy-36),(196,fy)],fill=(244,148,52))
    for x in(330,1040): d.rectangle([x,150,x+230,174],fill=(122,84,58),outline=INK,width=4); [d.rectangle([x+18+i*54,150-h,x+56+i*54,150],fill=c,outline=INK,width=4) for i,(h,c) in enumerate(((52,(196,92,70)),(38,(222,206,164)),(60,(92,138,142)),(44,(206,160,84))))]
    d.rectangle([RW-170,210,RW-50,400],fill=(74,132,160),outline=(104,74,54),width=14); d.line([RW-110,210,RW-110,400],fill=(104,74,54),width=8)
    man(d,mx-270,fy-16,370,(176,84,66),hair=(226,222,214)); d.rectangle([mx-330,fy-90,mx-215,fy-72],fill=(122,84,58),outline=INK,width=4); [d.line([x,fy-72,x,fy],fill=(104,70,50),width=12) for x in(mx-322,mx-224)]
    d.rectangle([mx-190,fy-172,mx+190,fy-146],fill=(168,118,78),outline=INK,width=5); [d.rectangle([x-10,fy-146,x+10,fy],fill=(140,96,64),outline=INK,width=4) for x in(mx-168,mx+168)]
    d.ellipse([mx-120,fy-196,mx-50,fy-168],fill=(232,224,206),outline=INK,width=4); [d.line([mx-96+i*12,fy-204-10*(i%2),mx-90+i*12,fy-236-12*(i%2)],fill=(240,236,226),width=5) for i in range(3)]; d.ellipse([mx+60,fy-196,mx+130,fy-168],fill=(232,224,206),outline=INK,width=4)
    wet=Image.composite(Image.blend(q,Image.new('RGB',q.size,(36,108,148)),.56),q,Image.new('L',q.size,255)); q.paste(wet.crop((mx,0,RW,RH)),(mx,0)); d=ImageDraw.Draw(q)
    # the neighbour: she swims, and only comes to the table to talk
    x,y=mx+255,fy-210; d.polygon([(x-34,y-40),(x+44,y-30),(x+110,y+60),(x+168,y+150),(x+250,y+128),(x+206,y+186),(x+232,y+256),(x+160,y+200),(x+84,y+128),(x+4,y+74)],fill=(94,190,172),outline=(20,62,76),width=5); d.line([(x-20,y-4),(x-76,y+34),(x-104,y+20)],fill=(20,62,76),width=26); d.line([(x-20,y-4),(x-76,y+34),(x-104,y+20)],fill=(122,212,190),width=17); d.ellipse([x-48,y-128,x+40,y-30],fill=(122,212,190),outline=(20,62,76),width=5); d.polygon([(x+10,y-128),(x+80,y-150),(x+52,y-104),(x+104,y-92),(x+46,y-66),(x+84,y-34),(x+28,y-42)],fill=(52,142,142),outline=(20,62,76),width=4); d.ellipse([x-32,y-92,x-18,y-74],fill=(16,40,52))
    for a,b,r in((mx+80,110,9),(mx+110,70,14),(mx+420,180,10),(mx+396,130,15),(mx+560,420,11)): d.ellipse([a-r,b-r,a+r,b+r],outline=(206,242,246),width=4)
    for a,b in((mx+500,110),(mx+560,146)): d.polygon([(a-26,b),(a,b-13),(a+22,b),(a+38,b-14),(a+38,b+14),(a+22,b),(a,b+13)],fill=(244,182,86),outline=(74,52,42),width=3)
    for w,c in((30,(120,200,220)),(14,(222,250,252))): d.line([(mx+9*math.sin(y/46),y) for y in range(0,RH+20,16)],fill=c,width=w,joint='curve')
    return q
def watch():                                                                             # twelve pillars, one for each wall there was; who sleeps does it at the foot of the dead ones
    q=Image.new('RGB',(RW,RH),(40,52,82)); d=ImageDraw.Draw(q); fy=RH-96; n=Image.new('RGB',(RW,RH)); e=ImageDraw.Draw(n); cx=RW//2; w=RW/12; ON=(1,0,1,0,0,1,1,0,0,1,1,0); ALONE=6; cots=0
    d.rectangle([0,0,RW,70],fill=(30,40,66)); d.rectangle([0,fy,RW,RH],fill=(92,96,118)); d.line([0,fy,RW,fy],fill=(30,36,56),width=8); [d.line([cx+(x-cx)*.8,fy,x,RH],fill=(74,78,100),width=4) for x in range(-200,RW+260,110)]
    for i,o in enumerate(ON):
        x=int((i+.5)*w); al=i==ALONE; c=(184,214,220) if o and not al else (150,170,180) if o else (86,88,106); d.rectangle([x-30,250,x+30,fy],fill=c,outline=(24,30,50),width=5); d.rectangle([x-40,224,x+40,256],fill=mix(c,(30,36,60),.15),outline=(24,30,50),width=5); d.rectangle([x-40,fy-26,x+40,fy],fill=mix(c,(30,36,60),.2),outline=(24,30,50),width=5)
        for k in range(5): z=282+k*34; d.line([x-13,z,x+13,z+(10 if k%2 else -8)],fill=(70,200,216) if o else (62,64,82),width=6)
        if o: d.line([(x,232),(cx,112)],fill=(176,240,246) if not al else (126,168,184),width=9 if not al else 4); e.line([(x,232),(cx,112)],fill=(36,80,84) if not al else (14,26,30),width=26); e.rectangle([x-34,240,x+34,460],fill=(18,54,58) if not al else (6,20,24))
    e.ellipse([cx-150,-30,cx+150,262],fill=(70,130,134)); d.ellipse([cx-48,66,cx+48,162],fill=(226,255,255),outline=(120,196,206),width=5)
    for i,o in enumerate(ON):
        x=int((i+.5)*w); al=i==ALONE
        if o:
            h=196 if not al else 168; X=x+(0 if not al else 12); man(d,X,fy+14,h,(52,96,140) if not al else (168,58,58),hair=(196,196,200) if i%4==1 or al else (80,60,52)); [d.line([(X+s_*20,fy+14-h*.56),(X+s_*40,fy+14-h*.78),(x+s_*18,fy+14-h*(1.16 if not al else 1.02))],fill=INK,width=14,joint='curve') for s_ in(-1,1)]
        else:
            d.rectangle([x-25,466,x+25,500],fill=(198,170,104),outline=(50,40,40),width=4); [d.line([x-15,476+j*9,x+15-j*8,476+j*9],fill=(84,62,40),width=3) for j in range(2)]
            d.rectangle([x-54,fy+6,x+54,fy+22],fill=(122,90,68),outline=INK,width=4); [d.line([a,fy+22,a,fy+44],fill=(84,58,46),width=8) for a in(x-46,x+46)]; cots+=1
            if cots==4: d.rectangle([x-50,fy-6,x+50,fy+6],fill=(212,206,192),outline=INK,width=4); d.rectangle([x-18,fy-28,x+30,fy-6],fill=(176,66,62),outline=INK,width=4)
            else: d.ellipse([x-54,fy-30,x-20,fy+4],fill=(226,184,150),outline=INK,width=4); d.polygon([(x-24,fy+6),(x-14,fy-28),(x+26,fy-34),(x+54,fy-4),(x+54,fy+6)],fill=((92,136,150),(206,160,84),(128,106,150),0,(150,178,120),(196,112,84))[cots-1],outline=INK,width=4)
    return ImageChops.screen(q,n.filter(ImageFilter.GaussianBlur(20)))
X0,Y0=44,104; B=96; sh=Image.new('RGB',(X0*2+SS[0],Y0+SS[1]+30+B+RH+36),(252,246,228)); sh.paste(im,(X0,Y0)); d=ImageDraw.Draw(sh); d.rectangle([X0,Y0,X0+SS[0],Y0+SS[1]],outline=(66,48,38),width=6); d.text((X0,18),'La ciudad de Agua, mientras bajas en la campana',font=F(58),fill=INK); Q=lambda x,z:(X0+x*S,Y0+(H-z)*S)
def tag(x,z,u,v,t,a='lm'):
    p,q=Q(x,z),Q(u,v); b=d.textbbox(q,t,font=F(34),anchor=a); d.line([p,(min(max(p[0],b[0]),b[2]),q[1])],fill=(252,240,200),width=6); d.ellipse([p[0]-9,p[1]-9,p[0]+9,p[1]+9],fill=(252,240,200),outline=INK,width=3); d.rectangle([b[0]-12,b[1]-9,b[2]+12,b[3]+11],fill=(252,246,228),outline=(92,70,48),width=3); d.text(q,t,font=F(34),fill=INK,anchor=a)
tag(153,BZ+3,170,203,'Tú, en la campana'); tag(CX,SH+34,226,193,'La torre de los doce pilares'); tag(CX+157,SH+20,368,150,'Hasta aquí llegaba'); tag(CX+HX,SH+4,292,170,'La pared de uno solo'); tag(30,SH+12.6,14,160,'Calle de agua'); tag(117,SH+4,60,96,'Barrios de la gente del agua'); tag(296,fl(296)+5,206,62,'Las terrazas'); tag(372,40,366,82,'Algo enorme')
for i,(a,b,q) in enumerate((('La casa partida','La pared pasa por en medio de la cocina, y siguen comiendo juntos',kitchen()),('La sala de la torre, de noche','Seis pilares encendidos y seis apagados. Uno de los magos ya no tiene quien lo releve',watch()))):
    X=X0+i*(RW+30); Y=Y0+SS[1]+30; sh.paste(q,(X,Y+B)); d.rectangle([X,Y+B,X+RW,Y+B+RH],outline=(66,48,38),width=5); d.text((X,Y),a,font=F(40),fill=INK); d.text((X,Y+50),b,font=F(30),fill=(96,80,66))
sh.save(sys.argv[1],quality=90); print(sh.size)
