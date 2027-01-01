"""The great tree of the city of plant from the front, as you see it from a ship in the gulf, to scale: python tools/planos/zonas/planta_perfil.py <out.jpg>"""
import sys,math,random
from PIL import Image,ImageDraw,ImageFilter,ImageChops,ImageFont
S=4.6; W,H=560,452; GY=386; SS=(int(W*S),int(H*S)); CX=272                 # metres; GY: where the ground is
F=lambda s:ImageFont.truetype('C:/Windows/Fonts/seguisb.ttf',s) if s<46 else ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',s)
INK=(40,34,30); mix=lambda a,b,t:tuple(int(x+(y-x)*t) for x,y in zip(a,b)); T=lambda x,z:(x*S,(GY-z)*S); P=lambda q:[T(*v) for v in q]
g=random.Random(5)
def sm(p,n=14):
    o=[]; q=[p[0]]+list(p)+[p[-1]]
    for a,b,c,d in zip(q,q[1:],q[2:],q[3:]):
        for k in range(n): t=k/n; o.append(tuple(.5*(2*b[i]+(c[i]-a[i])*t+(2*a[i]-5*b[i]+4*c[i]-d[i])*t*t+(3*b[i]-a[i]-3*c[i]+d[i])*t**3) for i in range(len(b))))
    return o+[p[-1]]
def blob(x,z,r,n=16,k=.13,sq=.82): return [(x+r*(1+g.uniform(-k,k))*math.cos(a*2*math.pi/n),z+r*sq*(1+g.uniform(-k,k))*math.sin(a*2*math.pi/n)) for a in range(n)]
def sky(size,hz):
    im=Image.new('RGB',size); d=ImageDraw.Draw(im)
    for y in range(size[1]): t=min(1,y/hz); d.line([0,y,size[0],y],fill=mix((118,176,206),(244,232,200),t**1.6))
    return im
im=sky(SS,GY*S); d=ImageDraw.Draw(im)
def cloud(x,z,w,c=(250,246,232),a=150):
    global im,d
    e=Image.new('L',SS); ed=ImageDraw.Draw(e)
    for _ in range(9): u,r=x+g.uniform(-w/2,w/2),g.uniform(w*.06,w*.13); ed.ellipse([*T(u-r*1.8,z+r*.6),*T(u+r*1.8,z-r*.6)],fill=a)
    im.paste(c,(0,0),e.filter(ImageFilter.GaussianBlur(9))); d=ImageDraw.Draw(im)
for v in((60,330,90),(500,300,110),(40,210,70),(530,180,80)): cloud(*v)
def line(p,w0,w1,c,ed=None,hi=None):                                       # a limb: thick at its start
    n=len(p)
    for o,(col,k) in enumerate((((ed or mix(c,(20,14,12),.6)),1.0),(c,0))):
        for i,(x,z) in enumerate(p): r=(w0+(w1-w0)*i/(n-1))/2+(.7 if o==0 else 0); d.ellipse([*T(x-r,z+r),*T(x+r,z-r)],fill=col)
    if hi: d.line(P([(x,z+(w0+(w1-w0)*i/(n-1))*.24) for i,(x,z) in enumerate(p)]),fill=hi,width=max(3,int((w0+w1)*.22*S*.35)),joint='curve')
# far off: the old forest in the east, the stumps in the west
d.polygon(P([(0,0)]+[(x,9+5*math.sin(x*.05)+g.uniform(-2,3)+(x>430)*6) for x in range(0,565,4)]+[(560,0)]),fill=(150,178,150))
LIT=[]; WIN=[]
def clump(x,z,r,c,n=6):
    q=blob(x,z,r); d.polygon(P([(a+1,b-2.2) for a,b in q]),fill=mix(c,(10,34,30),.55)); d.polygon(P(q),fill=c,outline=mix(c,(10,34,30),.35))
    for _ in range(n): a=g.uniform(.3,2.6); u=r*g.uniform(.15,.62); d.polygon(P(blob(x+u*math.cos(a),z+u*.8*math.sin(a),r*g.uniform(.16,.28),9)),fill=mix(c,(206,220,120),g.uniform(.12,.32)))
def crown(cs,c0,c1):
    for x,z,r in sorted(cs,key=lambda v:-v[1]): t=max(0,min(1,(z-120)/230)); clump(x,z,r,mix(c0,c1,t))
# how far the crown goes, height by height: lopsided, as in the plan (longest to the east, lowest in the west)
def reach(z): t=max(0,min(1,(z-118)/232)); k=math.sqrt(max(0,1-((t-.30)/.72)**2)) if t>.30 else math.sqrt(max(0,1-((.30-t)/.44)**2)); return 196*k*(1+.05*math.sin(z*.11)),204*k*(1+.05*math.sin(z*.13+2))
back=[]; front=[]
for _ in range(1500):
    z=g.uniform(122,346); a,b=reach(z); x=CX+g.uniform(-a,b); r=g.uniform(13,24)
    if all(math.dist((x,z),v[:2])>(r+v[2])*.42 for v in back): back.append((x,z,r))
crown(back,(38,84,66),(74,120,76))
# the three trunks, plaited: each goes behind and in front of the others as it climbs
def strand(k):
    o=[]
    for i in range(61): z=i*3.3; a=k*2*math.pi/3+z/196*2*math.pi*1.08+.5; am=17+ (1-min(1,z/46))**2*26; o.append((CX+am*math.cos(a),z,math.sin(a),33-7*z/198+(1-min(1,z/30))**2*10))
    return o
ST=[strand(k) for k in range(3)]; BARK=(126,92,64)
for x0,x1,w in((CX-20,150,20),(CX+18,404,18),(CX-6,212,17),(CX+8,338,16)):  # the roots, like hills
    line(sm([(x0,20),(x0+(x1-x0)*.35,11),(x0+(x1-x0)*.7,6),(x1,0)]),w*1.5,3,(112,84,62),hi=(142,110,80))
# the limbs of the crown
for p,a,b in(([(CX-8,186),(CX-46,226),(CX-96,244),(CX-150,240)],20,5),([(CX+8,186),(CX+50,216),(CX+104,232),(CX+162,218)],20,5),([(CX-4,190),(CX-26,250),(CX-62,296)],17,4),([(CX+4,190),(CX+22,256),(CX+70,300)],17,4),([(CX,190),(CX+2,262),(CX-6,330)],18,4),([(CX-14,160),(CX-70,176),(CX-136,170)],15,4),([(CX+14,158),(CX+78,168),(CX+146,158)],15,4)): line(sm(p),a,b,BARK,hi=(164,124,86))
seg=sorted((s[i][2],k,i) for k,s in enumerate(ST) for i in range(60))
for dep,k,i in seg:
    s=ST[k]; (x,z,_,w),(u,v,_,w2)=s[i],s[i+1]; c=mix(mix(BARK,(44,34,34),.45),mix(BARK,(226,178,120),.18),(dep+1)/2)
    d.polygon(P([(x-w/2-.8,z-.4),(u-w2/2-.8,v+.4),(u+w2/2+.8,v+.4),(x+w/2+.8,z-.4)]),fill=(44,32,26)); d.polygon(P([(x-w/2,z-.6),(u-w2/2,v+.6),(u+w2/2,v+.6),(x+w/2,z-.6)]),fill=c)
    for f,cc in((-.34,.2),(-.16,-.25),(.04,.14),(.2,-.3),(.36,-.18)): d.line(P([(x+w*f,z-.6),(u+w2*f,v+.6)]),fill=mix(c,(240,200,140) if cc>0 else (36,26,24),abs(cc)),width=6)
# the nobles, in white flowers that open on the high limbs
def flower(x,z,s):
    for k in range(7): a=math.pi*(.02+.96*k/6); d.polygon(P([(x,z),(x+6*s*math.cos(a-.26),z+6*s*math.sin(a-.26)),(x+9.4*s*math.cos(a),z+9.4*s*math.sin(a)),(x+6*s*math.cos(a+.26),z+6*s*math.sin(a+.26))]),fill=(246,240,222) if k%2 else (226,214,190),outline=(122,110,86))
    d.polygon(P([(x-4*s,z-1.4*s),(x+4*s,z-1.4*s),(x+5.6*s,z+1.4*s),(x-5.6*s,z+1.4*s)]),fill=(76,146,140),outline=(36,74,74)); [d.ellipse([*T(x+u*s-.9,z+3.4*s+.9),*T(x+u*s+.9,z+3.4*s-.9)],fill=(255,220,120)) for u in(-2.4,0,2.4)]; LIT.append((x,z+3*s,11*s))
front=[]
for _ in range(900):
    z=g.uniform(130,344); a,b=reach(z); x=CX+g.uniform(-a,b)*.96; r=g.uniform(10,19)
    hole=any(abs(x-u)<w and -12<z-v<h for u,v,w,h in((CX-150,246,24,26),(CX-96,250,24,26),(CX+104,238,24,26),(CX+160,224,22,24),(CX-62,302,22,24),(CX+70,306,22,24),(CX-5,330,26,24))) or (abs(x-CX)<52 and z<178) or(z<192 and abs(x-CX)<150 and g.random()<.55)
    if not hole and all(math.dist((x,z),v[:2])>(r+v[2])*.55 for v in front): front.append((x,z,r))
crown(front,(58,112,70),(136,172,84))
for x,z,s in((CX-150,246,1),(CX-96,251,1.15),(CX+104,239,1.15),(CX+160,225,1),(CX-62,302,1.1),(CX+70,307,1.1),(CX-5,334,1.7)): flower(x,z,s)
# the avenues: low limbs on the tree's children, with houses grown from them
def pod(x,z,t,l,w,c):
    R=lambda u,v:(x+u*math.cos(t)-v*math.sin(t),z+u*math.sin(t)+v*math.cos(t)); q=[R(l*k/8,w/2*math.sin(math.pi*(k/8)**.8)) for k in range(9)]+[R(l*k/8,-w/2*math.sin(math.pi*(k/8)**.8)) for k in range(8,-1,-1)]; d.polygon(P(q),fill=c,outline=mix(c,(30,30,20),.6)); d.line(P([R(0,0),R(l,0)]),fill=mix(c,(255,255,220),.5),width=2)
    for f in(.3,.55): a,b=R(l*f,0); d.ellipse([*T(a-.55,b+.55),*T(a+.55,b-.55)],fill=(255,222,130),outline=(80,52,30)); LIT.append((a,b,3.4))
COL=((206,214,126),(236,214,158),(222,156,124),(172,198,116),(240,230,196),(188,150,176)); AV=[sm([(CX-16,64),(CX-60,58),(CX-104,38),(CX-150,28),(CX-182,3)]),sm([(CX+16,64),(CX+58,45),(CX+108,50),(CX+162,31),(CX+196,4)])]
def small(x,h,c,r): d.polygon(P([(x-.7,0),(x-.4,h*.7),(x+.4,h*.7),(x+.7,0)]),fill=(86,66,50)); q=blob(x,h*.72,r,11,.16,1.1); d.polygon(P(q),fill=c,outline=mix(c,(12,30,24),.5)); d.polygon(P(blob(x-r*.2,h*.72+r*.3,r*.5,8)),fill=mix(c,(206,220,130),.24))
for x in range(64,556,4):                                                  # the forest behind
    u=x+g.uniform(-2,2); under=90<u<470; small(u,g.uniform(15,23),mix((84,128,86),(58,100,78),g.random()) if not under else mix((50,90,76),(40,76,70),g.random()),g.uniform(3.4,5.4))
# the highest limb, the north-eastern one, which never comes down: houses by the trunk, then moss, and at its tip the cartographer's
HI=sm([(CX+12,82),(CX+48,91),(CX+92,106),(CX+132,102)]); line(HI,12,4,(128,94,64),hi=(184,146,100))
for i in range(8,len(HI)-3,2):
    x,z=HI[i]; w=(12-8*i/len(HI))/2
    if x-CX<62: pod(x,z+w*.7,1.57+g.uniform(-.5,.5),g.uniform(6,8),g.uniform(3.8,4.8),g.choice(COL))
    else: d.polygon(P(blob(x,z+w*.7,g.uniform(1.5,2.8),9,.25)),fill=mix((74,116,58),(112,142,66),g.random()),outline=(44,70,40))
x,z=HI[-1]; pod(x-1,z+1,1.5,11,8,(206,214,140)); d.polygon(P([(x+1,z+1.4),(x+6,z+1.4),(x+6,z+6),(x+1,z+7)]),fill=(196,150,96),outline=(70,46,30)); LIT.append((x+1,z+5,13))
for p in AV:
    for i in(20,31,42,51):
        x,z=p[i]
        if z>12: line(sm([(x+g.uniform(-3,3),0),(x+1,z*.5),(x,z)]),5,3.4,(108,82,60)); 
        clump(x,z+5,g.uniform(8,10),(92,146,74),5)
    line(p,15,4,(140,104,70),hi=(198,160,110))
    for i in range(7,len(p)-5,2):
        x,z=p[i]; w=(15+(4-15)*i/len(p))/2
        if abs(x-CX)>100:                                                  # past the lanterns: moss and nests
            d.polygon(P(blob(x,z+w*.7,g.uniform(1.6,3.2),9,.25)),fill=mix((74,116,58),(112,142,66),g.random()),outline=(44,70,40))
            if i%10==1: d.pieslice([*T(x-3.4,z+w+4),*T(x+3.4,z+w-1.6)],0,180,fill=(112,82,54),outline=(54,38,28)); [d.ellipse([*T(x+u-.8,z+w+2.6),*T(x+u+.8,z+w+.8)],fill=(226,232,214)) for u in(-1.2,1)]
            continue
        if g.random()<.95: pod(x,z+w*.7,1.57+g.uniform(-.6,.6),g.uniform(7,9.6),g.uniform(4.4,5.6),g.choice(COL))
        if i%4==1: d.line(P([(x,z-w),(x,z-w-3)]),fill=(60,44,34),width=2); d.ellipse([*T(x-.9,z-w-2.4),*T(x+.9,z-w-4.4)],fill=(255,214,110),outline=(110,66,30)); LIT.append((x,z-w-3.4,5))
# people live in the trunk itself, from the roots to above the square
for _ in range(400):
    z=g.uniform(8,128); i=int(z/3.3); k=max(range(3),key=lambda k:ST[k][i][2]); x0,_z,_d,w0=ST[k][i]; x=x0+g.uniform(-.36,.36)*w0
    if all(math.dist((x,z),q)>8.5 for q in WIN) and not(abs(x-CX)<14 and 50<z<88) and not(52<z<72): WIN.append((x,z))
for x,z in WIN: d.ellipse([*T(x-1.5,z+2),*T(x+1.5,z-2)],fill=(255,220,128),outline=(52,36,28),width=4); d.line(P([(x-2.4,z-2.3),(x+2.4,z-2.3)]),fill=(206,166,112),width=6); LIT.append((x,z,6))
# the square on the trunk, and the one door to the top
d.polygon(P([(CX-40,62),(CX+40,62),(CX+34,56),(CX-34,56)]),fill=(168,128,84),outline=(52,36,28)); d.line(P([(CX-40,62.4),(CX+40,62.4)]),fill=(214,176,124),width=6)
for i,x in enumerate((-32,-24,-16,16,24,32)): d.polygon(P([(CX+x-3,62),(CX+x-3.4,66),(CX+x,69),(CX+x+3.4,66),(CX+x+3,62)]),fill=((206,84,64),(232,190,84),(92,150,140))[i%3],outline=(60,40,30))
d.pieslice([*T(CX-8,80),*T(CX+8,64)],180,360,fill=(40,28,26)); d.rectangle([*T(CX-8,72),*T(CX+8,62.6)],fill=(40,28,26)); d.arc([*T(CX-9,81),*T(CX+9,63)],180,360,fill=(244,204,96),width=9); [d.line(P([(CX+u,72),(CX+u,62.6)]),fill=(244,204,96),width=9) for u in(-8.2,8.2)]; LIT.append((CX,71,16))
# the ground, little houses, and trees that look like grass beside it
d.rectangle([*T(0,1),*T(560,-12)],fill=(104,132,72)); d.rectangle([*T(0,1),*T(66,-12)],fill=(170,152,108))
for x in range(4,64,5): c=mix((146,140,130),(224,170,104),x/66); d.rectangle([*T(x,2.6),*T(x+1.8,0)],fill=c,outline=(90,70,50))
for i,x in enumerate((178,190,203,216,229,242,306,319,332,345,358,369)):
    d.pieslice([*T(x-4.4,4.4),*T(x+4.4,-4.4)],180,360,fill=(122,164,72),outline=(54,82,40)); c=((196,66,54),(62,116,150),(220,158,54))[i%3]; d.ellipse([*T(x-1.1,2.8),*T(x+1.1,.6)],fill=c,outline=(50,34,26)); d.ellipse([*T(x+1.9,2.8),*T(x+2.9,1.8)],fill=(255,222,130)); LIT.append((x,2,7))
for x in list(range(68,104,5))+list(range(106,172,7))+list(range(376,440,7))+list(range(440,556,5)): small(x+g.uniform(-1.5,1.5),g.uniform(14,21),mix((70,118,62),(104,142,72),g.random()),g.uniform(3.6,5.2))
# light comes down only where the crown lets it
ray=Image.new('L',SS); rd=ImageDraw.Draw(ray)
for x0,x1 in((CX-132,118),(CX+66,322),(CX+118,392)): rd.polygon(P([(x0-4,150),(x0+6,150),(x1+16,0),(x1-16,0)]),fill=74)
im.paste((255,240,170),(0,0),ray.filter(ImageFilter.GaussianBlur(7))); d=ImageDraw.Draw(im)
gl=Image.new('RGB',SS); gd=ImageDraw.Draw(gl)
for x,z,r in LIT: gd.ellipse([*T(x-r,z+r),*T(x+r,z-r)],fill=(74,52,18))
im=ImageChops.screen(im,gl.filter(ImageFilter.GaussianBlur(12))); d=ImageDraw.Draw(im)
# the shore and the gulf, with the tree in the water, and the ship you come on
d.rectangle([*T(0,-10),*T(560,-15)],fill=(212,196,146)); wy=int((GY+15)*S); wh=SS[1]-wy
re=im.crop((0,wy-int(wh*3.4),SS[0],wy)).transpose(Image.FLIP_TOP_BOTTOM).resize((SS[0],wh)); im.paste(Image.blend(re,Image.new('RGB',re.size,(58,116,146)),.62),(0,wy)); d=ImageDraw.Draw(im)
for _ in range(260): x,y=g.uniform(0,SS[0]),g.uniform(wy+4,SS[1]); w=g.uniform(12,60); d.line([x,y,x+w,y],fill=mix((120,176,190),(214,226,210),g.random()*.6),width=2)
def ship(x,z,s,c):
    d.polygon(P([(x-9*s,z+2.6*s),(x+10*s,z+3.2*s),(x+7*s,z-1.4*s),(x-6.6*s,z-1.4*s)]),fill=(120,82,54),outline=(50,34,26)); d.line(P([(x,z+2*s),(x,z+17*s)]),fill=(70,48,34),width=6); d.polygon(P([(x+.5*s,z+16*s),(x+8*s,z+8*s),(x+6.5*s,z+4*s),(x+.5*s,z+4*s)]),fill=c,outline=(90,76,60)); d.polygon(P([(x-.5*s,z+15*s),(x-6*s,z+5*s),(x-.5*s,z+4*s)]),fill=mix(c,(120,110,90),.2),outline=(90,76,60))
ship(286,-16,1,(226,214,170)); ship(324,-15,.9,(150,190,110)); ship(170,-44,1.5,(232,226,206)); d.ellipse([*T(168,-37.6),*T(169.6,-39.4)],fill=(232,190,150)); d.polygon(P([(167.6,-42),(168.8,-39.2),(170,-42)]),fill=(150,60,50))
# the sheet
X0,Y0=150,104; B=92; LO=880; sh=Image.new('RGB',(X0+SS[0]+44,Y0+SS[1]+30+2*(B+LO+30)+10),(252,246,228)); sh.paste(im,(X0,Y0)); raw=im; d=ImageDraw.Draw(sh); d.rectangle([X0,Y0,X0+SS[0],Y0+SS[1]],outline=(66,48,38),width=6); d.text((X0,18),'El árbol, desde el barco',font=F(58),fill=INK); Q=lambda x,z:(X0+x*S,Y0+(GY-z)*S)
for z in(0,100,200,300,350): y=Q(0,z)[1]; d.line([X0-20,y,X0,y],fill=INK,width=5); d.text((X0-28,y),f'{z} m',font=F(32),fill=INK,anchor='rm')
def tag(x,z,u,v,t,a='lm'):
    p,q=Q(x,z),Q(u,v); b=d.textbbox(q,t,font=F(34),anchor=a); d.line([p,(b[0] if a=='lm' else b[2],q[1])],fill=(252,240,200),width=6); d.ellipse([p[0]-9,p[1]-9,p[0]+9,p[1]+9],fill=(252,240,200),outline=INK,width=3); d.rectangle([b[0]-12,b[1]-9,b[2]+12,b[3]+11],fill=(252,246,228),outline=(92,70,48),width=3); d.text(q,t,font=F(34),fill=INK,anchor=a)
tag(CX+9,342,362,364,'El consejo de los nobles'); tag(CX-150,250,14,300,'Casas de los nobles'); tag(CX-8.5,74,112,92,'La única puerta a lo alto'); tag(CX-74,52,14,104,'Las avenidas'); tag(CX+34,66,404,80,'La plaza: aquí se cruzan todos'); tag(178,3,14,62,'Gnomos y medianos'); tag(CX+146,40,424,60,'Sin farolillos: lo salvaje'); tag(CX+135,108,424,120,'La casa del cartógrafo'); tag(498,16,424,40,'Árboles de 20 metros'); tag(168.8,-39,196,-50,'Tú')
def crop(x0,x1,z1,w): q=raw.crop((int(x0*S),int((GY-z1)*S),int(x1*S),int((GY-z1)*S+(x1-x0)*S*LO/w))); return q.resize((w,LO),Image.LANCZOS)
def put(x,q,a,b): Y=Y0+SS[1]+30; sh.paste(q,(x,Y+B)); d.rectangle([x,Y+B,x+q.width,Y+B+LO],outline=(66,48,38),width=5); d.text((x,Y),a,font=F(38),fill=INK); d.text((x,Y+48),b,font=F(30),fill=(96,80,66))
w=1268; put(X0,crop(96,258,92,w),'Donde se acaban los farolillos','Junto al tronco, la ciudad. Hacia la punta, nidos y caza')
far=sky((w,LO),LO*.62); fd=ImageDraw.Draw(far); hz=int(LO*.66); fd.rectangle([0,hz-4,w,LO],fill=(150,176,166))
k=.62; mask=Image.new('L',raw.size); md=ImageDraw.Draw(mask)
for x,z,r in back+front: md.polygon(P(blob(x,z,r)),fill=255)
for s in ST: md.polygon(P([(x-w_/2,z) for x,z,_,w_ in s]+[(x+w_/2,z) for x,z,_,w_ in reversed(s)]),fill=255)
t=mask.crop((int(40*S),0,int(500*S),int(GY*S))); ht=int(LO*.40); t=t.resize((int(t.width*ht/t.height),ht),Image.LANCZOS); far.paste((134,166,178),(w//2+40,hz-ht),t.point(lambda v:int(v*.8))); fd=ImageDraw.Draw(far)
for base,amp,c in((hz+6,26,(128,160,152)),(hz+60,34,(104,140,118)),(hz+130,40,(82,118,84))): fd.polygon([(0,LO)]+[(x,base-amp*(.5+.5*math.sin(x*.006+base))-amp*.3*math.sin(x*.021+base)) for x in range(0,w+8,8)]+[(w,LO)],fill=c)
fd.polygon([(0,LO),(0,LO-170),(150,LO-190),(300,LO-120),(430,LO-96),(520,LO)],fill=(70,64,66)); fd.polygon([(196,LO-168),(224,LO-250),(252,LO-166)],fill=(128,52,60)); fd.ellipse([206,LO-284,242,LO-246],fill=(226,186,148)); fd.polygon([(192,LO-262),(224,LO-310),(256,LO-262)],fill=(92,42,52))
put(X0+SS[0]-w,far,'Desde el Risco, el primer día','Nadie te dice qué es')
# the cartographer's house from close, as you come to the end of the limb
WW,HH=SS[0],LO; A=3; c=sky((WW*A//2,HH*A//2),HH*A//2*.72); q=A/2; d2=ImageDraw.Draw(c); g=random.Random(4); V=lambda p:[(x*q,y*q) for x,y in p]
def bb(x,y,r,n=18,k=.1,sq=1): return [(x+r*(1+g.uniform(-k,k))*math.cos(a*2*math.pi/n),y+r*sq*(1+g.uniform(-k,k))*math.sin(a*2*math.pi/n)) for a in range(n)]
def po(p,f,o=None,w=5): d2.polygon(V(p),fill=f); o and d2.line(V(list(p)+[p[0]]),fill=o,width=int(w*q),joint='curve')
def li(p,f,w): d2.line(V(p),fill=f,width=int(w*q),joint='curve'); [d2.ellipse([x*q-w*q/2,y*q-w*q/2,x*q+w*q/2,y*q+w*q/2],fill=f) for x,y in(p[0],p[-1])]
d2.rectangle([0,690*q,WW*q,HH*q],fill=(122,168,186)); po([(0,720)]+[(x,706+10*math.sin(x*.004)) for x in range(0,WW+40,40)]+[(WW,730)],(150,186,176))       # the gulf far below, and the land beyond
for y0,c0 in((770,(112,156,118)),(820,(84,132,92)),(872,(62,108,78))):
    for x in range(-20,WW+60,46): po(bb(x+g.uniform(-14,14),y0+g.uniform(-10,10)+70,g.uniform(38,62),12,.1),mix(c0,(20,50,50),g.random()*.2),mix(c0,(16,40,40),.4),2)
    d2.rectangle([0,min(HH-1,y0+80)*q,WW*q,HH*q],fill=mix(c0,(20,50,50),.15))
for _ in range(70): x=g.uniform(-60,WW+60); y=g.uniform(-60,40+70*math.sin(x*.0021)**2); k=mix((34,86,62),(74,128,74),g.random()); po(bb(x,y,g.uniform(70,130),14),k,mix(k,(10,34,30),.4),4); po(bb(x-20,y+20,g.uniform(18,34),9),mix(k,(200,216,120),.2))      # the crown, overhead
br=[(x*1.0,y) for x,y in sm([(-60,640),(420,600),(980,560),(1500,566),(1960,600),(2150,640)],20)]; n=len(br)
for o,cc in((7,(52,36,28)),(0,(134,98,66))):
    for i,(x,y) in enumerate(br): r=(150-112*i/n)/2+o; d2.ellipse([(x-r)*q,(y-r)*q,(x+r)*q,(y+r)*q],fill=cc)
for off,cc in((-.3,(178,138,94)),(.05,(104,74,50)),(.28,(96,68,46))): d2.line(V([(x,y+(150-112*i/n)*off) for i,(x,y) in enumerate(br)]),fill=cc,width=int(7*q),joint='curve')
top=lambda x:next(y-(150-112*i/n)/2 for i,(a,y) in enumerate(br) if a>=x)
for x in(60,150,260,330,470,560,690,1990,2060): k=mix((74,116,58),(124,154,72),g.random()); po(bb(x,top(x)+6,g.uniform(24,46),11,.2,.6),k,(44,70,40),3)
hx,hy=1470,top(1470)+20
pet=lambda a,l,w:[(hx+(l*t)*math.cos(a)-s*w*math.sin(math.pi*t**.8)*math.sin(a),hy+(l*t)*math.sin(a)+s*w*math.sin(math.pi*t**.8)*math.cos(a)) for s,ts in((1,range(0,13)),(-1,range(12,-1,-1))) for t in(v/12 for v in ts)]
for a,l,w,cc in((-2.55,300,64,(150,176,96)),(-.62,210,50,(150,176,96)),(-2.15,390,96,(178,198,112)),(-1.72,430,120,(206,214,140)),(-1.3,420,104,(194,206,126))): po(pet(a,l,w),cc,(70,84,44),6); d2.line(V([(hx,hy),(hx+l*.9*math.cos(a),hy+l*.9*math.sin(a))]),fill=mix(cc,(255,255,220),.5),width=int(5*q))
W0=[(hx+40,hy-10),(hx+286,hy+6),(hx+276,hy-214),(hx+70,hy-262)]; po(W0,(196,150,96),(70,46,30),7)        # the side that never closed: planks
for j in range(1,6): u=j/6; d2.line(V([(hx+40+30*u,hy-10-252*u),(hx+286-10*u,hy+6-220*u)]),fill=(128,88,54),width=int(5*q))
po([(hx+30,hy-250),(hx+150,hy-400),(hx+330,hy-200),(hx+180,hy-236)],(238,228,200),(110,92,68),6)            # and a sail for a roof
for p_ in(((hx+96,hy-300),(hx+148,hy-384)),((hx+200,hy-318),(hx+262,hy-226))): d2.line(V(p_),fill=(196,182,150),width=int(4*q))
po([(hx+212,hy-352),(hx+236,hy-352),(hx+236,hy-270),(hx+212,hy-262)],(92,84,82),(44,38,38),5); [d2.ellipse([(hx+224+i*16-r)*q,(hy-384-i*36-r)*q,(hx+224+i*16+r)*q,(hy-384-i*36+r)*q],fill=(226,226,216)) for i,r in enumerate((14,20,27))]
d2.ellipse([(hx-118)*q,(hy-196)*q,(hx+4)*q,(hy-2)*q],fill=(112,70,44),outline=(58,38,28),width=int(8*q)); d2.ellipse([(hx-30)*q,(hy-104)*q,(hx-16)*q,(hy-90)*q],fill=(240,200,100))
for x,y,r in((hx+170,hy-130,44),(hx-70,hy-280,30)): d2.ellipse([(x-r)*q,(y-r)*q,(x+r)*q,(y+r)*q],fill=(255,222,132),outline=(70,46,30),width=int(8*q)); d2.line(V([(x-r,y),(x+r,y)]),fill=(70,46,30),width=int(6*q)); d2.line(V([(x,y-r),(x,y+r)]),fill=(70,46,30),width=int(6*q))
def lad(a,b,dx,n):                                                         # what he has been building for years: stage on stage up to the crown, hidden under leaves, and nearly there
    for o in(0,dx): li([(a[0]+o,a[1]),(b[0]+o,b[1])],(70,46,30),15); li([(a[0]+o,a[1]),(b[0]+o,b[1])],(188,142,90),9)
    for j in range(1,n): u=j/n; x,y=a[0]+(b[0]-a[0])*u,a[1]+(b[1]-a[1])*u; li([(x-3,y),(x+dx+3,y)],(70,46,30),11); li([(x-3,y),(x+dx+3,y)],(206,162,104),6)
lx=1990; ly=top(lx)+10
for a,b in(((1930,ly-12),(1966,196)),((2112,ly+22),(2070,196)),((1938,470),(2092,330)),((2102,470),(1950,330))): li([a,b],(64,44,30),17); li([a,b],(146,104,66),10)
for y,a,b in((466,1916,2124),(326,1930,2106),(196,1944,2092)): po([(a,y),(b,y+5),(b,y+22),(a,y+17)],(188,142,90),(70,46,30),5); [d2.ellipse([(x-9)*q,(y-4)*q,(x+9)*q,(y+26)*q],outline=(226,206,160),width=int(5*q)) for x in(a+22,b-22)]
lad((1976,ly+2),(1962,470),42,5); lad((2040,466),(2050,328),38,5); lad((1972,326),(1984,198),36,5)
for x,y,r in((1912,462,34),(2128,470,40),(1922,330,30),(2112,322,32),(1940,186,34),(2098,192,36),(2126,410,22)): k=mix((52,106,66),(108,150,74),g.random()); po(bb(x,y,r,12,.18),k,(34,64,40),4); po(bb(x-r*.2,y-r*.25,r*.4,8),mix(k,(200,216,120),.25))
li([(2030,196),(2030,140)],(120,96,70),6)
s0,s1=(780,330),(hx-150,hy-250); li([(780,top(780)+10),(780,322)],(96,68,46),14); cat=[(s0[0]+(s1[0]-s0[0])*t,s0[1]+(s1[1]-s0[1])*t+70*math.sin(math.pi*t)) for t in(v/20 for v in range(21))]; d2.line(V(cat),fill=(70,56,44),width=int(5*q),joint='curve')   # maps drying on a line
for k,(i,w,h) in enumerate(((3,104,128),(8,130,104),(13,98,134),(17,76,96))):
    x,y=cat[i]; po([(x-w/2,y),(x+w/2,y+4),(x+w/2-4,y+h),(x-w/2+3,y+h-5)],(244,232,198),(116,94,66),4); d2.line(V([(x-w*.36+u*w*.18,y+h*(.34+.16*math.sin(u*1.7+k))) for u in range(5)]),fill=(76,126,150),width=int(5*q),joint='curve'); d2.line(V([(x-w*.3+u*w*.2,y+h*(.68+.1*math.sin(u*2+k))) for u in range(4)]),fill=(160,84,56),width=int(4*q),joint='curve'); [po([(x+e-4,y-9),(x+e+4,y-9),(x+e+4,y+13),(x+e-4,y+13)],(190,70,56)) for e in(-w*.36,w*.36)]
x,y=1830,top(1830); [li([(x,y-116),(x+e,y+6)],(84,58,40),9) for e in(-44,4,46)]; li([(x-66,y-96),(x+104,y-168)],(70,48,30),32); li([(x-64,y-97),(x+100,y-166)],(220,176,84),22)    # his spyglass
x,y=590,top(590)+6; po([(x-46,y),(x+46,y),(x+22,y-122),(x-22,y-122)],(150,60,62),(70,30,36),5); po([(x-22,y-112),(x-54,y-52),(x-36,y-44),(x-10,y-90)],(128,50,54),(70,30,36),4); d2.ellipse([(x-26)*q,(y-172)*q,(x+26)*q,(y-118)*q],fill=(232,190,150),outline=(90,60,44),width=int(4*q)); po([(x-58,y-146),(x+58,y-146),(x+20,y-162),(x+6,y-226),(x-20,y-162)],(104,44,54),(54,24,32),5)
gw=Image.new('RGB',c.size); gd2=ImageDraw.Draw(gw)
for x,y,r in((hx+170,hy-130,120),(hx-70,hy-280,90)): gd2.ellipse([(x-r)*q,(y-r)*q,(x+r)*q,(y+r)*q],fill=(92,64,22))
c=ImageChops.screen(c,gw.filter(ImageFilter.GaussianBlur(44))).resize((WW,HH),Image.LANCZOS); Y=Y0+SS[1]+60+B+LO; sh.paste(c,(X0,Y+B)); d.rectangle([X0,Y+B,X0+WW,Y+B+LO],outline=(66,48,38),width=5); d.text((X0,Y),'La casa del cartógrafo, al final de la rama más alta',font=F(38),fill=INK); d.text((X0,Y+48),'Crecía sola, a medias, y la terminó él. Lleva años construyendo a escondidas hacia la copa',font=F(30),fill=(96,80,66))
sh.save(sys.argv[1],quality=90); print(sh.size)
