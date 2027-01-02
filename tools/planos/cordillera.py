"""The western range, whole: what it is made of, where it is climbed and where never: python tools/planos/cordillera.py <sheet.jpg>
Places are the grown continent's (grande.py), one unit being 1.28 squares. relief() is a field of heights in the game's own levels, lit from the north-west; the zones
that lean on the range take their rock from it, so that it goes on from one to the next. CLEAN=1 writes only the picture, without signs."""
import sys,os,math,random; sys.path.insert(0,'tools/planos')
import numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter
U=3; X0,Y0,X1,Y1=0,640,470,1522
RISCO=(142,1087,306,1288); RIME=(69,1288,265,1402); HIELO=(20,676,214,807)
# the two crests, and the valley between them: (x, y, level)
OUT=[(8,560,24),(14,650,26),(10,740,24),(6,830,27),(22,900,25),(12,980,28),(30,1060,25),(18,1140,29),(26,1210,26),(8,1290,25),(14,1370,24),(34,1440,26),(60,1510,23),(70,1600,22)]
IN=[(232,640,17),(238,700,19),(234,770,20),(226,836,22),(214,900,24),(196,960,25),(176,1020,27),(146,1076,26),(126,1130,28),(120,1186,26),(114,1236,24),(112,1270,19),(136,1290,14)]
MID=[(96,560,22),(112,640,21),(104,700,20),(110,790,21),(104,860,23),(92,920,20),(74,970,17)]; MID2=[(200,1600,20),(150,1540,19),(110,1510,19)]   # between the two crests, north of the valley's bend; and south
SIDE=[(226,836,22),(244,880,19),(246,960,18),(238,1030,18),(246,1072,15)]                # the spur behind La bajada
SUR=[(60,1510,23),(110,1452,21),(150,1430,20),(200,1432,18),(244,1470,16),(262,1520,14)]   # the south side of Rimewater, down to the river's valley
CAVE=[(204,1300,9),(224,1290,14),(250,1288,19),(278,1294,23),(302,1292,20),(326,1292,15)]; CAVE2=[(278,1294,23),(290,1316,18),(306,1330,13)]           # the mountain with the caves: between the Galecrag, Rimewater, Las cuestas and the river's valley
EAST=[(324,1128,15),(312,1142,19),(308,1166,20),(314,1190,18),(320,1212,13)]; EASTN=[(322,1066,14),(312,1086,12)]; BACK=[(226,1020,20),(210,1052,21),(222,1078,17)]
VALE=[(206,560,8),(200,620,9.5),(190,676,11.6),(186,740,12.4),(188,796,12.4),(186,842,12),(168,900,11.6),(140,960,11.2),(108,1020,10.8),(84,1080,10.5),(76,1140,10.2),(70,1200,9.9),(58,1260,9.5),(46,1304,9.2),(50,1334,9),(72,1338,8.6)]
def sm(p,n=12):
    o=[]
    for i in range(len(p)-1):
        a,b,c,d=p[max(0,i-1)],p[i],p[i+1],p[min(len(p)-1,i+2)]
        for k in range(n): t=k/n; o.append(tuple(.5*(2*b[j]+(c[j]-a[j])*t+(2*a[j]-5*b[j]+4*c[j]-d[j])*t*t+(3*b[j]-a[j]-3*c[j]+d[j])*t**3) for j in range(len(b))))
    return o+[tuple(p[-1])]
def noise(w,h,cell,seed):
    r=np.random.default_rng(seed); return np.asarray(Image.fromarray(r.random((int(h/cell)+4,int(w/cell)+4)).astype('float32')).resize((int((int(w/cell)+4)*cell),int((int(h/cell)+4)*cell)),Image.BICUBIC))[:h,:w]
def seg(H,X,Y,a,b,slope,u,box):                                            # a stretch of ridge: it falls away to both sides
    reach=max(a[2],b[2])/slope+16; x0,x1=sorted((a[0],b[0])); y0,y1=sorted((a[1],b[1])); i0,i1=int((y0-reach-box[1])*u),int((y1+reach-box[1])*u)+1; j0,j1=int((x0-reach-box[0])*u),int((x1+reach-box[0])*u)+1; i0,j0=max(0,i0),max(0,j0)
    if i1<=i0 or j1<=j0: return
    x,y=X[i0:i1,j0:j1],Y[i0:i1,j0:j1]; dx,dy=b[0]-a[0],b[1]-a[1]; t=np.clip(((x-a[0])*dx+(y-a[1])*dy)/(dx*dx+dy*dy+1e-6),0,1); d=np.hypot(x-a[0]-t*dx,y-a[1]-t*dy); H[i0:i1,j0:j1]=np.maximum(H[i0:i1,j0:j1],a[2]+(b[2]-a[2])*t-d*slope)
def near(P,X,Y):                                                           # how far from a line, and its level there
    D=np.full(X.shape,1e9,'float32'); L=np.zeros(X.shape,'float32')
    for a,b in zip(P,P[1:]):
        dx,dy=b[0]-a[0],b[1]-a[1]; t=np.clip(((X-a[0])*dx+(Y-a[1])*dy)/(dx*dx+dy*dy),0,1); d=np.hypot(X-a[0]-t*dx,Y-a[1]-t*dy); k=d<D; D[k]=d[k]; L[k]=(a[2]+(b[2]-a[2])*t)[k]
    return D,L
def ground(X,Y):                                                           # the low country, before any mountain: 3, and down to the sea
    g=np.full(X.shape,3.,'float32'); g-=np.clip((Y-1402)/70,0,2); return g
def inside(X,Y):                                                           # the heart of the range, high even between the crests: nobody crosses it
    i=Image.new('L',(400,1100),0); ImageDraw.Draw(i).polygon([(-9,-9),(228,-9),(226,190),(214,260),(190,330),(140,400),(122,470),(112,560),(104,640),(60,660),(40,760),(70,850),(150,850),(230,880),(262,1099),(-9,1099)],fill=255)
    a=np.asarray(i); return a[np.clip(Y-600,0,1099).astype(int),np.clip(X,0,399).astype(int)]>0
def relief(box=(X0,Y0,X1,Y1),u=U,seed=7):
    w,h=int((box[2]-box[0])*u),int((box[3]-box[1])*u); yy,xx=np.mgrid[0:h,0:w].astype('float32'); X,Y=xx/u+box[0],yy/u+box[1]
    # noise is laid on the whole range and a window of it taken, so that any window gives the same rock
    fw,fh=int((X1+200-X0)*u),int((Y1+200-Y0)*u); oy,ox=int((box[1]-Y0)*u),int((box[0]-X0)*u); cut=lambda c,s:noise(fw,fh,c*u,s)[oy:oy+h,ox:ox+w]
    wx=X+(cut(26,1)-.5)*17+(cut(9,2)-.5)*7+(cut(3.4,3)-.5)*2.6; wy=Y+(cut(26,4)-.5)*17+(cut(9,5)-.5)*7+(cut(3.4,6)-.5)*2.6
    H=np.zeros((h,w),'float32'); g=random.Random(seed)
    for R,s,sp in((OUT,.5,50),(IN,.62,40),(MID,.6,36),(MID2,.6,30),(SIDE,.72,24),(SUR,.55,32),(CAVE,.72,20),(CAVE2,.8,12),(BACK,.7,18),(EAST,.74,15),(EASTN,.8,9)):
        P=sm(R,8 if R in(OUT,IN,SUR,MID) else 5); P=[(x+g.uniform(-3,3)*(z>16),y,z*((1.06,.9,.78,.9)[i%4]+g.uniform(-.06,.06))) for i,(x,y,z) in enumerate(P)]   # a peak, and the saddle to the next
        for a,b in zip(P,P[1:]): seg(H,wx,wy,a,b,s,u,box)
        for i in range(1,len(P)-1,2):                                      # spurs, by turns to one side and the other
            t=math.atan2(P[i+1][1]-P[i-1][1],P[i+1][0]-P[i-1][0])
            for side in(1,-1):
                if g.random()<.08: continue
                v=t+side*math.pi/2+g.uniform(-.5,.5); n=sp*g.uniform(.6,1.15); q=P[i-i%4 if i%4<2 else min(len(P)-1,i-i%4+4)]
                for _ in range(3): e=(q[0]+math.cos(v)*n/3,q[1]+math.sin(v)*n/3,q[2]*.76); seg(H,wx,wy,q,e,s*1.12,u,box); q=e; v+=g.uniform(-.45,.45)
    G=ground(X,Y); G=np.where(inside(X+(cut(20,14)-.5)*14,Y+(cut(20,15)-.5)*14),11+(cut(14,16)-.5)*4,G); H=np.maximum(H,G); H+=((cut(5,8)-.5)*1.1+(cut(1.8,9)-.5)*.35)*np.clip((H-3)/8,0,1)
    D,L=near(sm(VALE,8),X+(cut(18,11)-.5)*12,Y+(cut(18,12)-.5)*12); k=np.clip((D-19)/17,0,1); k=k*k*(3-2*k); ice=(D<17)&(Y>640); H=np.where((Y>640),H*k+np.maximum(L+(cut(7,13)-.5)*.5,0)*(1-k),H)
    return H,X,Y,ice
def light(H,u=U,low=None):                                                 # colour by height and slope, lit from the north-west
    gy,gx=np.gradient(H*1.5,1/u); n=np.sqrt(gx*gx+gy*gy+1); sh=(gx*.62+gy*.62+.5)/n; sh=np.clip(.46+sh*.62,.16,1.22); slope=np.hypot(gx,gy)
    def c(*v): return np.array(v,'float32')
    k=lambda a,b:np.clip((H-a)/(b-a),0,1)[...,None]
    o=c(150,158,90)*(1-k(3,6))+c(128,122,102)*k(3,6); o=o*(1-k(8,14))+c(122,120,120)*k(8,14)
    s=(np.clip((H-9)/5,0,1)*np.clip(1.75-slope*.62,0,1))[...,None]; s=np.clip(s*1.7,0,1); o=o*(1-s)+c(238,243,249)*s; o*=sh[...,None]**.9
    o+=np.clip(.62-sh,0,1)[...,None]*c(6,14,34); return np.clip(o,0,255)
STEPS=[(1236,4),(1222,5),(1200,6),(1186,7),(1172,8),(1158,9)]                # where each step of the Galecrag begins, and its level; above the last, the sea of cloud and the snow
def galecrag(H,X,Y,u):                                                     # its steps, the cloud, and the snow at the top: only the range's side of it, for its own plan to go on from
    n=random.Random(3); wy=Y+np.sin(X/9+1)*2+np.sin(X/4.3)*.9+np.sin(X/23)*2.4; k=(X>138)&(X<250)&(Y>1080)&(Y<1262); T=np.full(H.shape,3.,'float32')
    for y,l in STEPS: T+=np.clip((y-wy)/1.6,0,1)
    T[:]=np.where(wy<1146,7.2,T); top=((X-226)/27)**2+((wy-1106)/25)**2<1; T=np.where(top,11.5,T)
    for x,y,a in((176,1126,8),(194,1132,9),(212,1137,9),(184,1139,7),(160,1120,6),(232,1138,7),(170,1100,6)): T=np.maximum(T,np.where(((X-x)/a)**2+((Y-y)/(a*.62))**2<1,9.,0))
    rock=np.maximum(H,0); f=(X>=249)&(X<273)&(Y>1080)&(Y<1236); s=np.clip((273-X)/24,0,1); s=np.where(s>.62,s,np.where(s>.46,.46,s)); H=np.where(f,np.maximum(H,3+np.interp(Y,[1080,1122,1160,1190,1236],[9,8.4,6,3.4,0])*s),H); out=np.where(k,np.maximum(T,np.where(H>T+1.2,H,0)),H); cloud=k&(out<7.4)&(wy<1146); return out,cloud,k&(out<=T+.01)
def paint(H,X,Y,ice,u=U):
    H,cloud,mine=galecrag(H,X,Y,u); m=light(H,u); L=lambda *v:np.array(v,'float32'); r=np.random.default_rng(2); c0=(noise(H.shape[1],H.shape[0],16*u,19)-.5)*5; fine=(noise(H.shape[1],H.shape[0],3*u,5)-.5)[...,None]; gy,gx=np.gradient(H,1/u); wall=np.hypot(gx,gy)>.35
    def over(k,c,a=1.): k=k[...,None]*a; m[:]=m*(1-k)+(L(*c)*(1+fine*.14))*k
    flat=mine&~wall
    for lo,hi,c in((2,3.5,(196,172,84)),(3.5,5.5,(132,146,76)),(5.5,7.5,(150,148,134)),(7.5,9.5,(206,190,128)),(9.5,13,(238,243,249))): over(flat&(H>lo)&(H<=hi),c,.9)
    over(cloud,(226,233,241)); D,_=near(sm([(250,1096,0),(253,1126,0),(249,1152,0),(252,1182,0),(249,1210,0),(246,1240,0)]),X,Y); over(D<3.2,(240,245,250),.95); gold=(H<3.6)&(X>=110)&(X<306)&(Y>1084)&(Y<=1284+c0*2); gk=np.clip((Y-1254+c0*3)/24,0,1)*np.clip((210-X+c0*3+(Y-1262)*.3)/20,0,1); m[:]=np.where(gold[...,None],(L(190,168,84)*(1+fine*.16))*(1-gk[...,None])+L(236,241,247)*gk[...,None],m)          # the frozen gully
    c=noise(H.shape[1],H.shape[0],14*u,9)*8
    over(ice,(178,214,232),.82); over(ice&(np.abs(((Y+c*.9+np.abs(X-np.interp(Y,[v[1] for v in VALE[:13]],[v[0] for v in VALE[:13]]))*.5)/11)%1-.5)<.045)&(noise(H.shape[1],H.shape[0],9*u,21)>.45),(244,250,254),.8)
    low=(H<4.2)&(X<268)&(Y>1284+c0*2)&(Y<1470); s=np.clip((217-X+c0*3)/34,0,1); gr=np.clip((Y-1284-c0*2)/44,0,1)[...,None]; gr=L(190,168,84)*(1-gr)+L(126,152,82)*gr; m[:]=np.where(low[...,None],L(236,241,247)*(1+fine*.05)*s[...,None]+gr*(1+fine*.16)*(1-s[...,None]),m)     # Rimewater: snow, and the grass far off
    flood=(X>62)&(X<134+np.cos((Y-1338)/34)*5)&(np.abs(Y-1336)<14+np.sin(np.clip((X-66)/66,0,1)*1.57)*30+np.sin(X/5)*.8); over(flood&(H<9.6),(104,172,204),.92); over(flood&(H<9.6)&(np.abs(((X+c)/9)%1-.5)<.09),(206,234,246),.7)
    edge=flood&(X>129+np.cos((Y-1338)/34)*5); over(edge,(240,249,253)); lake=((X-156)/25)**2+((Y-1362)/15)**2<1; riv=(X>172)&(X<266)&(np.abs(Y-(1364+np.sin(X/17)*2))<3.4); over(riv,(74,134,170)); over(lake,(120,176,204))
    return np.clip(m,0,255).astype('uint8'),H
F=lambda z,b='segoeuib':ImageFont.truetype(f'C:/Windows/Fonts/{b}.ttf',z)
def leaning(m):                                                            # the zones that lean on the range, as they are in their own plans
    import grande as G
    b=G.draw(None,U); d=ImageDraw.Draw(m)
    for n,q in(('La ciudad del hielo',G.put('Hielo')),('La bajada del Risco',G.DONE['La bajada del Risco'][1]),('El puerto',G.DONE['El puerto'][1]),('Las cuestas',G.put('Las cuestas')),('El valle del río',G.put('El valle del río')),('La cantera',G.put('La cantera')),('Las peñas',G.put('Las peñas')),('',G.put('Hollowmere')),('',G.put('Los prados bajos')),('',G.put('La marisma')),('',(472,773,558,956))):
        if n=='La bajada del Risco':                                       # its last strip passes behind the pass
            q=(262,773,472,1087)
        t=b.crop([int(v*U) for v in q]); m.paste(t,(int((q[0]-X0)*U),int((q[1]-Y0)*U))); d.rectangle([(q[0]-X0)*U,(q[1]-Y0)*U,(q[2]-X0)*U,(q[3]-Y0)*U],outline=(255,246,214),width=5)
    q=G.DONE['El puerto'][1]; t=b.crop([int(v*U) for v in q]); m.paste(t,(int((q[0]-X0)*U),int((q[1]-Y0)*U))); d.rectangle([(q[0]-X0)*U,(q[1]-Y0)*U,(q[2]-X0)*U,(q[3]-Y0)*U],outline=(255,246,214),width=5)
    t=Image.open('tools/planos/base/risco-nuevo.jpg').convert('RGB').resize((int((RISCO[2]-RISCO[0])*U),int((RISCO[3]-RISCO[1])*U)),Image.LANCZOS); m.paste(t,(int((RISCO[0]-X0)*U),int((RISCO[1]-Y0)*U)))
    t=Image.open('tools/planos/base/rimewater-nueva.jpg').convert('RGB').resize((int((RIME[2]-RIME[0])*U),int((RIME[3]-RIME[1])*U)),Image.LANCZOS); m.paste(t,(int((RIME[0]-X0)*U),int((RIME[1]-Y0)*U)))
    t=Image.open('tools/planos/base/monte.png').resize((int(156*U),int(88*U)),Image.LANCZOS); m.paste(t,(int((196-X0)*U),int((1258-Y0)*U)),t)
    return m
WALK=[(182,1338),(156,1332),(142,1322),(138,1306),(132,1297),(120,1293),(106,1299),(92,1309),(78,1317),(64,1318),(52,1300),(54,1270),(62,1230),(72,1180),(78,1130),(88,1080),(112,1016),(144,956),(172,896),(188,842),(186,806)]   # the way that is walked, from Rimewater up to the glacier
WALK2=[(76,1142),(96,1134),(118,1130),(142,1132),(158,1122)]                 # from the Galecrag's last crag, through the cave
ROAD=[(262,1338),(236,1338),(206,1336),(182,1324),(174,1302),(174,1288),(182,1268),(198,1254),(226,1243),(262,1240),(306,1240)]
SIGNS=(('La ciudad del hielo','De su lago bajó la riada',(232,742)),('El valle de la riada','Nuevo. El hielo llenó todo el fondo',(150,920)),('La cascada parada','Por aquí se sube desde Rimewater',(58,1338)),('La espalda del Risco','Altísima. No se sube nunca',(118,1206)),('La boca de la cordillera','Una cueva une el Risco con el valle',(132,1118)),('El barranco del trineo','Baja por la ladera del Risco',(264,1172)),('El monte del este','El mismo que el del puerto',(296,1150)),('El monte de la cueva','Lo comparten cuatro zonas',(276,1304)),('El paso','Del Risco a Rimewater, entre dos montes',(190,1282)),('La cresta de fuera','El final del mapa. No se cruza',(22,1040)))
def cuts(d,x,y,w,H):                                                       # the range seen from the side, twice, with the heights of the map itself
    def one(y,t,pts,back,low,tags):
        d.text((x,y),t,font=F(42),fill=(44,34,30)); b=y+540; q=lambda a,l:(x+a*w,b-l*14.2)
        d.rectangle([x,y+64,x+w,b+34],fill=(214,228,236))
        if back: d.polygon([(x,b+34)]+[q(*v) for v in back]+[(x+w,b+34)],fill=(176,190,206))
        d.polygon([(x,b+34)]+[q(*v) for v in pts]+[(x+w,b+34)],fill=(112,106,104)); l=[q(*v) for v in pts]
        for u,v,(_,z) in zip(l,l[1:],pts): d.line([u,v],fill=(246,250,253) if z>9.8 or (tags[0][2].startswith('La ciudad') and (z>7 or (z==3 and v[0]<x+w*.9))) else (120,150,74) if z<4.5 else (74,68,66),width=9)
        for a,z,c,wd in low: d.rectangle([q(a,z),q(a+wd,z-1)],fill=c)
        for a,z,t in tags:
            for k,line in enumerate(t.split('|')): d.text((q(a,z)[0],q(a,z)[1]+k*38),line,font=F(34),fill=(44,34,30),stroke_width=5,stroke_fill=(238,243,246),anchor='mm')
    row=H[int((1130-Y0)*U),:int(300*U):6]; E=[(i*6/U/380,float(v)) for i,v in enumerate(row)]+[(302/380,5),(308/380,19),(316/380,16),(326/380,12),(334/380,8),(348/380,7),(362/380,8),(1,7)]
    one(y,'De oeste a este, a la altura de La Calma',E,None,[],[(.06,11,'La cresta|de fuera'),(.2,14.6,'El valle|de la riada'),(.33,11,'La espalda|del Risco'),(.51,13,'La Calma'),(.69,14,'El trineo'),(.735,1.2,'El camino'),(.82,22.5,'El monte|del este'),(.94,12.5,'El puerto')])
    ys=range(810,1516,4); f=lambda v:(v-810)/706; v=sm(VALE,10); fl=[(f(a),float(np.interp(a,[p[1] for p in v if p[1]<1330],[p[2] for p in v if p[1]<1330]))) for a in range(810,1318,8)]
    fl+=[(f(1322),9.1),(f(1332),8.2),(f(1344),7.4),(f(1350),7.2),(f(1351),3),(f(1400),3),(f(1430),2.6),(f(1470),1.6),(f(1516),.6)]; bk=[(f(a),float(H[int((a-Y0)*U),:int(70*U)].max())) for a in ys]
    one(y+640,'De norte a sur, bajando por el valle',fl,bk,[],[(.09,8,'La ciudad|del hielo'),(.4,12.6,'El valle de la riada'),(.72,14,'La cascada|parada'),(.83,5,'Rimewater'),(.95,4.4,'El río')])
def sheet(m,out,H_):
    k=1.0; W,H=m.size; O=Image.new('RGB',(W+980+60,H+150),(252,244,228)); O.paste(m,(30,110)); d=ImageDraw.Draw(O); P=lambda x,y:(30+(x-X0)*U,110+(y-Y0)*U); d.text((30,16),'La cordillera, de la ciudad del hielo a Rimewater',font=F(62),fill=(44,34,30))
    for q,c in((WALK,(255,206,40)),(WALK2,(255,206,40))):
        l=sm(q,26); z=0
        for a,b in zip(l,l[1:]):
            z+=math.dist(a,b)
            if z>4.2: x,y=P(*b); d.ellipse([x-8,y-8,x+8,y+8],fill=c,outline=(60,40,20),width=3); z=0
    for t,x,y in(('Los llanos altos',350,690),('El Risco',232,1275),('Rimewater',206,1392)): d.text(P(x,y),t,font=F(46),fill=(255,222,120),stroke_width=8,stroke_fill=(40,28,20),anchor='mm')
    def n(x,y,t): d.ellipse([x-34,y-34,x+34,y+34],fill=(196,34,40),outline=(255,255,255),width=5); d.text((x,y-3),t,font=F(40),fill='white',anchor='mm')
    y=150; x=W+90
    for i,(a,b,p) in enumerate(SIGNS): n(*P(*p),str(i+1)); n(x,y+40,str(i+1)); d.text((x+62,y),a,font=F(46),fill=(44,34,30)); d.text((x+62,y+56),b,font=F(36,'segoeui'),fill=(96,80,66)); y+=150
    y+=30; [d.ellipse([x-30+i*26,y+32,x-14+i*26,y+48],fill=(255,206,40),outline=(60,40,20),width=3) for i in range(4)]; d.text((x+92,y+10),'Por donde se anda',font=F(42),fill=(44,34,30)); y+=100
    O.save(out,quality=88); C=Image.new('RGB',(1700,1330),(252,244,228)); cuts(ImageDraw.Draw(C),40,30,1620,H_); C.save(out.replace('.jpg','-lado.jpg'),quality=88); print(O.size)
if __name__=='__main__':
    H,X,Y,ice=relief(); a,H=paint(H,X,Y,ice); m=Image.fromarray(a); d=ImageDraw.Draw(m); l=sm(ROAD,20); [d.ellipse([(x-X0-1)*U,(y-Y0-1)*U,(x-X0+1)*U,(y-Y0+1)*U],fill=(168,132,90)) for x,y in l]
    if os.environ.get('CLEAN'): m.save(sys.argv[1],quality=92)
    else: sheet(leaning(m),sys.argv[1],H)
