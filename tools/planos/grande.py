"""The continent grown: every zone at its own size, further apart, with new land in between: python tools/planos/grande.py docs/mundo-con-dibujos.jpg [docs/zonas/bosques.jpg]
Places are those of tools/planos/base/continente-junto.jpg seen at 1500 pixels; one of those pixels is 1.28 squares."""
import sys,math
import numpy as np
import random
from PIL import Image,ImageDraw,ImageFont,ImageFilter
sys.path.insert(0,'tools/planos'); import poblacion as PO
Image.MAX_IMAGE_PIXELS=None; F=lambda z:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z); SQ=1.28
def warp(b):                                                               # stretches: (up to, how much)
    k=[(0,0)]
    for to,s in b: k.append((to,k[-1][1]+(to-k[-1][0])*s))
    return lambda v:float(np.interp(v,[a for a,_ in k],[c for _,c in k]))
fx=warp([(306,1),(407,1.46),(547,1),(650,1.46),(847,1),(1160,2.35),(1500,2)]); fy=warp([(480,1),(670,2.5),(803,1),(888,1.55),(988,1),(1066,1.6),(1500,1)])
# zone: its box, and how it travels (own: its middle moves; cap: with the capital; stretch: it grows, being a place of passage and only a plan)
Z={'Hollowmere':(407,888,547,988,'own'),'La cantera':(407,670,547,803,'own'),'El Risco':(196,771,306,947,'own'),'Rimewater':(108,947,265,1061,'own'),'El camino de ceniza':(649,888,847,977,'own'),'La marisma':(407,1066,571,1215,'own'),
 'Las peñas':(407,803,547,888,'stretch'),'Las cuestas':(306,873,407,988,'stretch'),'El último bosque':(547,881,649,988,'stretch'),'Los prados bajos':(407,988,571,1066,'stretch'),'El valle del río':(265,988,407,1137,'stretch'),
 'Las rodadas':(548,670,712,887,'own'),'El bosque de la horca':(407,1215,571,1410,'own'),'El Risco de la Horca':(407,1410,594,1500,'own'),'La Punta Verde':(571,1294,682,1474,'own'),
 'Los molinos':(252,626,407,773,'cap'),'El campo de batalla':(263,459,458,625,'cap'),'El camino de la piedra':(458,459,668,669,'cap'),'El Alto':(437,315,609,459,'cap'),'El Colegio':(437,131,715,315,'cap'),'La capital':(609,259,834,484,'cap'),
 'Rayo':(193,131,340,262,'own'),'Planta':(886,164,1143,365,'own'),'Agua':(899,369,1112,550,'own'),'Hielo':(20,519,214,650,'own'),'Tierra':(712,662,876,864,'own'),'Fuego':(892,861,1055,1007,'own'),'Arena':(1197,835,1383,974,'own'),'La feria':(978,725,1133,860,'own'),'La travesía':(1056,861,1197,977,'own'),'Los desterrados':(1255,647,1410,788,'own')}
CAP=(fx(721.5)-721.5+70,fy(371)-371)
def put(n):
    a,b,c,e,k=Z[n]
    if k=='stretch': return fx(a),fy(b),fx(c),fy(e)
    dx,dy=CAP if k=='cap' else (fx((a+c)/2)-(a+c)/2,fy((b+e)/2)-(b+e)/2)
    if n=='El Risco de la Horca' or n=='La Punta Verde': q=put('El bosque de la horca'); dx,dy=q[0]-407,q[1]-1215
    if n=='Agua': return 1129.5,439.5,1342.5,620.5                            # by hand, in the middle of the gulf
    return a+dx,b+dy,c+dx,e+dy
FREE={3:(220,1138),12:(398,352),13:(950,204),14:(937,240),15:(1013,324),20:(900.5,652)}                 # those out in the new land are put by hand
def move(p):                                                               # a village goes with the zone it is in
    x,y=((p[0]-90)*2.4+1466.9)/3.072,((p[1]-64)*2.4+2882.6)/3.072
    for n in reversed(list(Z)):
        a,b,c,e,_=Z[n]
        if a<=x<=c and b<=y<=e and not(n=='La capital' and x>822): q=put(n); return q[0]+(x-a)/(c-a)*(q[2]-q[0]),q[1]+(y-b)/(e-b)*(q[3]-q[1])
    return fx(x),fy(y)
NEAR=[((1224,236),'El pueblo de los leñadores','El campo de tocones. Es el lado abierto: por aquí se entra'),((1290,346),'El puerto de la ciudad','El otro lado abierto, hacia el golfo'),((1334,248),'El gran árbol y su bosque','Con la ciudad; vale el plano que ya había'),
 ((1290,108),'El bosque viejo, por el norte','Más estrecho, entre el árbol y el mar'),((1560,204),'El bosque viejo, hondo','Cuanto más al este, más viejo y más oscuro'),((1530,370),'El bosque viejo, al sureste','Aquí acaba el huerto abandonado de la ciudad'),((1672,304),'La mazmorra','En lo más hondo, lejos de las dos entradas'),((1602,62),'Las raíces','Cruzan el bosque y se meten en el mar')]
def near(out):
    u=3.2; x0,y0,x1,y1=1122,0,1790,478; m=draw(None,u).crop([int(v*u) for v in(x0,y0,x1,y1)]); W,H=m.size; O=Image.new('RGB',(W+1010,H+130),(252,244,228)); O.paste(m,(30,100)); d=ImageDraw.Draw(O); d.text((30,14),'El bosque de los elfos, con el viejo alrededor',font=F(58),fill=(44,34,30)); y=110
    for i,((a,b),n,t) in enumerate(NEAR):
        for cx,cy in((30+(a-x0)*u,100+(b-y0)*u),(W+90,y+34)): d.ellipse([cx-31,cy-31,cx+31,cy+31],fill=(196,52,44),outline=(255,255,255),width=5); d.text((cx,cy-2),str(i+1),font=F(36),fill=(255,255,255),anchor='mm')
        d.text((W+146,y-4),n,font=F(38),fill=(44,34,30)); d.text((W+146,y+42),t,font=F(28),fill=(96,80,66)); y+=128
    O.save(out,quality=90); print(O.size)
NEW=[
 ('El tendido', 'Entre la ciudad del rayo y el Colegio', (340, 131, 261, 181)),
 ('Los llanos altos', 'Entre el hielo y el campo de batalla', (214, 472, 213, 301)),
 ('La bajada del Risco', 'Del Risco a Los molinos', (262, 773, 210, 314)),
 ('La carretera vieja', 'De la cantera al pueblo de la luz', (583, 681, 180, 264)),
 ('La costa del norte', 'Con el puerto y las afueras de la capital', (879, 131, 231, 241)),
 ('El camino de los elfos', 'El bosque que ya no está, hasta los leñadores', (1110, 96, 96, 275.6)),
 ('La orilla del golfo', 'El camino largo al este, con su pueblo', (831.8, 615, 228.2, 332)),
 ('La salida del fuego', 'De la ciudad del fuego a La travesía', (1327, 1192, 194, 137)),
 ('Las dunas', 'De La travesía a la ciudad de la arena', (1674, 1176, 163, 135)),
 ('Las caravanas', 'Cruce de la feria, la arena y los desterrados', (1556, 984, 377, 169)),
 ('El puerto', 'El paso de montaña, junto al Risco', (306, 1040, 147, 156))]   # the new land, shared out: name, where, and its box
DONE={'Los surcos del mar':('tools/planos/base/surcos.jpg',(1060,670,1291.25,880.2),(1176,864)),'La Cuna':('tools/planos/base/cuna.jpg',(1060,880,1291.25,1111.25),(1176,1096)),0:('tools/planos/base/sierra-golfo.jpg',(757.5,669,832.5,948)),'La orilla del golfo':('tools/planos/base/golfo.jpg',(831.8,615,1060,947),(960,905)),'El camino de los elfos':('tools/planos/base/elfos.jpg',(1110,96,1206,371.6),(1158,300)),'La costa del norte':('tools/planos/base/costa.jpg',(878.8,131,1110,371.6),(1036,250)),'El tendido':('tools/planos/base/tendido.jpg',(340,131,600.8,312),(470,296)),'El paso del río':('tools/planos/base/paso.jpg',(214,262,426.8,472),(330,455)),'La ciudad de Hielo':('tools/planos/base/hielo.jpg',(20,676,214,807),(117,798)),'Los llanos altos':('tools/planos/base/llanos.jpg',(214,472,426.8,773),(330,640)),'Las rodadas':('tools/planos/base/rodadas-nueva.jpg',(593.5,955,805.8,1219.8),(716,1130)),'Rimewater':('tools/planos/base/rimewater-nueva.jpg',(69,1288,265,1402),(196,1392)),'La bajada del Risco':('tools/planos/base/bajada.jpg',(262,773,472,1087),(360,1030)),'La carretera vieja':('tools/planos/base/carretera.jpg',(558,669,758,955)),'El Risco':('tools/planos/base/risco-nuevo.jpg',(142,1087,306,1288),(250,1266)),'El puerto':('tools/planos/base/puerto.jpg',(306,1040,453,1196)),'El valle escondido':('tools/planos/base/valle-escondido.jpg',(472,773,558,956)),
 'Los molinos':('tools/planos/base/molinos.jpg',(415.8,626,570.8,773)),'El campo de batalla':('tools/planos/base/batalla.jpg',(426.8,312,621.8,625),(513,612)),'El camino de la piedra':('tools/planos/base/camino.jpg',(621.8,459,831.8,669)),'':('tools/planos/base/hueco.jpg',(570.8,625,621.8,669))}   # new land that has its plan already: its clean picture (CLEAN=1) and where it goes
COAST=[(1120,154),(1150,146),(1172,118),(1206,104),(1222,74),(1262,70),(1282,44),(1326,52),(1352,26),(1400,22),(1424,44),(1462,34),(1496,26),(1524,52),(1512,74),(1552,78),(1590,70),(1618,100),(1612,128),(1656,134),(1682,168),(1672,200),(1706,222),(1722,262),(1694,288),(1698,322),(1660,344),(1664,378),(1622,388),(1596,420),(1560,408),(1536,438),(1498,428),(1490,396),(1466,384),(1461,354)]   # round the two woods; the harbour's shore is in the city's own plan
ROOTS=[[(1390,210),(1404,150),(1376,104),(1398,62),(1386,8)],[(1430,230),(1486,206),(1512,150),(1566,128),(1586,74),(1618,58)],[(1430,262),(1510,252),(1560,282),(1640,262),(1690,284),(1744,272)],[(1410,300),(1478,328),(1504,368),(1556,388),(1564,434),(1590,462)],[(1330,210),(1322,150),(1286,122),(1276,76),(1244,40)],
 [(1512,150),(1500,104),(1470,70),(1478,14)],[(1560,282),(1594,326),(1640,340),(1690,372)],[(1640,262),(1660,222),(1700,196),(1722,176)],[(1326,170),(1286,126),(1250,128),(1200,121.5)]]   # the last three branch off
def smooth(P,shut=False,n=3):
    for _ in range(n):
        Q=[] if shut else [P[0]]
        for a,b in zip(P,P[1:]+(P[:1] if shut else [])): Q+=[(a[0]*.75+b[0]*.25,a[1]*.75+b[1]*.25),(a[0]*.25+b[0]*.75,a[1]*.25+b[1]*.75)]
        P=Q if shut else Q+[P[-1]]
    return P
def woods(m,u):                                                            # the elves' wood with the old one round it, open to the west and at the harbour
    W,H=m.size; x0=int(1120*u); x1=int(2340*u); y1=int(440*u); a=np.asarray(m).copy(); top=int(366*u); sea=a[int(20*u),x0].astype(float); foot=a[y1,x0:x1].astype(float); side=a[:y1,x0-2].astype(float); near=side.copy(); near[int(149*u):int(250*u)]=(154,188,198); near[int(250*u):int(359*u)]=(154,188,198)
    k=np.clip((np.arange(y1)-top)/(y1-top),0,1)[:,None,None]; t=np.clip(1-np.arange(x1-x0)/(150*u),0,1)[None,:,None]*np.ones((y1,1,1)); b0,b1=int(112*u),int(386*u); t[b0:b1]=np.clip(1-np.arange(x1-x0)/(45*u),0,1)[None,:,None]; t[int(330*u):b1]=np.where((np.arange(x1-x0)<100*u)[None,:,None],1,t[int(330*u):b1]); far=sea*(1-k)+foot[None]*k; a[:y1,x0:x1]=(far*(1-t)+near[:,None]*t).astype('uint8'); m.paste(Image.fromarray(a))
    c=smooth(COAST); land=Image.new('L',(W,y1+int(60*u)),0); dl=ImageDraw.Draw(land); S=lambda P:[(x*u,y*u) for x,y in P]
    dl.polygon(S(c+[(1461,354),(1120,354)]),fill=255); dl.rectangle([1040*u,154*u,1121*u,354*u],fill=255); box=(x0,0,int(1740*u),land.size[1])
    def grown(px): return Image.fromarray(((np.asarray(land.resize((land.size[0]//4,land.size[1]//4)).filter(ImageFilter.GaussianBlur(px*u/4)))>40)*255).astype('uint8')).filter(ImageFilter.GaussianBlur(1)).resize(land.size,Image.BICUBIC)
    for px,col in((27,(138,175,193)),(12,(154,188,198))): m.paste(col,box,grown(px).crop(box))
    m.paste((166,193,138),box,land.crop(box)); d=ImageDraw.Draw(m); rnd=random.Random(5)
    old=smooth([(1206,40),(1214,104),(1240,150),(1270,190),(1300,372),(1461,372),(1461,480),(1760,480),(1760,0),(1196,0)],True,2); mo=Image.new('L',land.size,0); ImageDraw.Draw(mo).polygon(S(old),fill=255); mo=Image.fromarray(np.minimum(np.asarray(mo),np.asarray(land)))
    d.polygon(S([(1204,106),(1224,82),(1262,74),(1262,166),(1204,166)]),fill=(176,160,114)); m.paste((74,110,66),box,mo.crop(box)); L=mo.load()
    d.line(S(smooth([(1000,258),(1060,250),(1130,266),(1207,269)])),fill=(206,182,134),width=int(4*u))
    d.line(S(c),fill=(120,102,76),width=int(3*u),joint='curve'); d.line(S([(1118,354),(1207,354)]),fill=(135,119,93),width=int(3*u))
    under=Image.new('L',(W,land.size[1]),0); du=ImageDraw.Draw(under)
    for ri,R in enumerate(ROOTS):                                          # the great tree's roots come out through the wood and go into the sea
        P=smooth(R); n=len(P); Q=[]
        for i in range(n-1):
            for t in range(10): f=(i+t/10)/(n-1); x=P[i][0]+(P[i+1][0]-P[i][0])*t/10; y=P[i][1]+(P[i+1][1]-P[i][1])*t/10; Q.append((x+math.sin(f*23+ri)*2.2,y+math.cos(f*19+ri)*2.2,((7.2-5.9*f) if ri<5 else 2.7 if ri==8 else (3.6-2.7*f))+math.sin(f*41+ri)*.35))
        for off,sh,col in((1.3,0,(54,42,32)),(0,0,(112,88,62)),(-1.4,-1,(140,113,80))):
            for x,y,z in Q:
                z=z*(1 if sh==0 else .5)+(off if sh==0 else 0); d.ellipse([(x-z+sh)*u,(y-z+sh)*u,(x+z+sh)*u,(y+z+sh)*u],fill=col)
        for x,y,z in Q:
            if math.sin(x*.085+y*.06+ri*2)<.45: du.ellipse([(x-z-3)*u,(y-z-3)*u,(x+z+3)*u,(y+z+3)*u],fill=255)
    for px in range(7200):                                                 # crowns, darker and bigger the deeper in
        x,y=rnd.uniform(1125,1715),rnd.uniform(20,440); q=(int(x*u),int(y*u))
        if q[1]>=land.size[1] or not land.getpixel(q): continue
        deep=min(1,max(0,(math.hypot((x-1334)/1.25,y-240)-110)/190)); o=L[q]>0
        if not o: continue                                                 # all the open side has been cut
        z=rnd.uniform(3,5)+deep*rnd.uniform(1,5) if o else rnd.uniform(2.4,3.8); g=int(112-deep*52+rnd.uniform(-9,9)) if o else int(138+rnd.uniform(-9,9)); col=(int(g*.56),g,int(g*.55)) if o else (int(g*.72),g,int(g*.56))
        edge=all(land.getpixel((min(W-1,int((x+dx*z*1.1)*u)),max(0,min(land.size[1]-1,int((y+dy*z*1.1)*u))))) for dx,dy in((1,0),(-1,0),(0,1),(0,-1)))
        if edge and not under.getpixel(q): d.ellipse([(x-z+1)*u,(y-z+1.4)*u,(x+z+1)*u,(y+z+1.4)*u],fill=(int(col[0]*.6),int(col[1]*.62),int(col[2]*.62))); d.ellipse([(x-z)*u,(y-z)*u,(x+z)*u,(y+z)*u],fill=col); d.ellipse([(x-z*.6)*u,(y-z*.7)*u,(x+z*.25)*u,(y+z*.1)*u],fill=tuple(min(255,v+13) for v in col))
def draw(out,u=1.6,names=True):
    w,h=fx(1500),fy(1500); W,H=int(w*u),int(h*u); base=np.asarray(Image.open('tools/planos/base/base.png').convert('RGB')); g=np.linspace(0,1500,6001)
    X=np.interp((np.arange(W)+.5)/u,[fx(v) for v in g],g)*1.2; Y=np.interp((np.arange(H)+.5)/u,[fy(v) for v in g],g)*1.2
    m=Image.fromarray(base[Y.astype(int).clip(0,1799)][:,X.astype(int).clip(0,1799)]); m=Image.blend(m,Image.new('RGB',m.size,(250,244,226)),.18); src=Image.open('tools/planos/base/continente-junto.jpg').convert('RGB'); d=ImageDraw.Draw(m)
    woods(m,u)
    d.polygon([(x*u,y*u) for x,y in [(627, 1402), (656, 1404), (758, 1405), (812, 1456), (870, 1443), (870, 1896), (611, 1896), (611, 1402)]],fill=m.getpixel((int(W*.62),int(H*.96))))           # the sea comes up to the marsh, as in the zones' own maps
    for i,(n,_,(x,y,ww,hh)) in enumerate(NEW if u==1.6 else []):
        if n in DONE or n=='Hielo': continue
        o=m.crop([int(v*u) for v in(x,y,x+ww,y+hh)]); m.paste(Image.blend(o,Image.new('RGB',o.size,(120,232,150)),.55),(int(x*u),int(y*u))); d.rectangle([x*u,y*u,(x+ww)*u,(y+hh)*u],outline=(20,110,60),width=5); d.text(((x+ww/2)*u,(y+hh*(.7 if i==9 else .3))*u),chr(65+i),font=F(46),fill=(14,80,44),anchor='mm')
    for n,(f_,q,*at) in DONE.items(): t=Image.open(f_).convert('RGB').resize((round((q[2]-q[0])*u),round((q[3]-q[1])*u)),Image.LANCZOS); m.paste(t,(round(q[0]*u),round(q[1]*u))); n and d.rectangle([v*u for v in q],outline=(255,246,214),width=3); d.text((at[0][0]*u,at[0][1]*u) if at else ((q[0]+q[2])/2*u,(q[3]-9)*u),n or '',font=F(int(min(14,(q[2]-q[0])/max(1,len(n or ''))/.56)*u)),fill=(255,222,120),stroke_width=int(2.4*u),stroke_fill=(40,28,20),anchor='ms')
    for n in list(Z):
        if n in DONE or n=='Hielo': continue
        a,b,c,e,k=Z[n]; q=put(n); t=src.crop([int(v*3.072) for v in(a,b,c,e)]).resize((round((q[2]-q[0])*u),round((q[3]-q[1])*u)),Image.LANCZOS); m.paste(t,(round(q[0]*u),round(q[1]*u))); d.rectangle([v*u for v in q],outline=(255,246,214) if k!='stretch' else (255,206,84),width=4)
    clear=m.copy(); t=Image.open('tools/planos/base/monte.png').resize((round(156*u),round(88*u)),Image.LANCZOS); m.paste(t,(round(196*u),round(1258*u)),t)                                  # the mountain that four zones share (zonas/monte.py), over the corners of them all
    if names:                                                              # (names that were there stay on top)
        q=[int(v*u) for v in(326,1293,436,1313)]; a=np.asarray(clear.crop(q)).astype(int); k=Image.fromarray(((np.abs(a-(255,222,120)).sum(2)<90)*255).astype('uint8')).filter(ImageFilter.MaxFilter(int(2.6*u)//2*2+1)).filter(ImageFilter.GaussianBlur(.6)); m.paste(clear.crop(q),q[:2],k); d.text((250*u,1266*u),'El Risco',font=F(int(14*u)),fill=(255,222,120),stroke_width=int(3*u),stroke_fill=(40,28,20),anchor='ms')
    for i,v in enumerate(PO.V if u==1.6 else []): x,y=FREE.get(i+1) or move(v[2]); x*=u; y*=u; d.ellipse([x-17,y-17,x+17,y+17],fill=(255,255,255),outline=(30,24,22),width=4); d.text((x,y-1),str(i+1),font=F(19),fill=(30,24,22),anchor='mm')
    if u!=1.6: return m
    O=Image.new('RGB',(W+1120,H+120),(252,244,228)); O.paste(m,(30,90)); d=ImageDraw.Draw(O); d.text((30,14),'El continente',font=F(54),fill=(44,34,30)); x=W+80; y=90
    d.text((x,y),'Tierra nueva',font=F(42),fill=(44,34,30)); y+=70
    for i,(a,b,q) in enumerate(NEW): d.rounded_rectangle([x,y,x+56,y+56],8,fill=(244,222,150) if a in DONE else (160,228,180),outline=(20,110,60),width=4); d.text((x+28,y+27),chr(65+i),font=F(34),fill=(14,80,44),anchor='mm'); d.text((x+76,y-9),a,font=F(35),fill=(44,34,30)); d.text((x+76,y+33),b,font=F(27),fill=(96,80,66)); y+=98
    d.rectangle([x,y+8,x+52,y+46],outline=(255,180,40),width=6); d.text((x+76,y-2),'Zonas de paso que crecen un poco',font=F(33),fill=(44,34,30)); y+=100
    d.text((x,y),'Corriendo con todas las mejoras',font=F(42),fill=(44,34,30)); y+=66; d.text((x+660,y),'Hoy',font=F(28),fill=(96,80,66)); d.text((x+830,y),'Así',font=F(28),fill=(96,80,66)); y+=44
    now=lambda n:((Z[n][0]+Z[n][2])/2,(Z[n][1]+Z[n][3])/2); mid=lambda n:((put(n)[0]+put(n)[2])/2,(put(n)[1]+put(n)[3])/2); f=lambda s:f'{round(s)} s' if s<60 else f'{int(s/60)} min {int(round(s%60/5)*5)} s'
    for a,b in(('Hollowmere','La cantera'),('Hollowmere','La marisma'),('Hollowmere','La capital'),('El Risco','Los molinos'),('La capital','Planta'),('La capital','Rayo'),('Fuego','Arena'),('Hollowmere','Arena'),('El Risco de la Horca','Planta')):
        s0,s1=(math.dist(g_(a),g_(b))*SQ*1.25/8.45 for g_ in(now,mid)); d.text((x,y),f'De {a} a {b}'.replace('De El ','Del ').replace(' a El ',' al ').replace('Planta','los elfos').replace('a Rayo','al rayo').replace('De Fuego','Del fuego').replace('a Arena','a la arena').replace('La ','la '),font=F(31),fill=(44,34,30)); d.text((x+660,y),f(s0),font=F(31),fill=(96,80,66)); d.text((x+830,y),f(s1),font=F(31),fill=(20,110,60)); y+=52
    d.text((x,y+14),'De centro a centro, sin contar el impulso',font=F(26),fill=(96,80,66)); y+=80
    d.text((x,y),'Pueblos',font=F(42),fill=(44,34,30)); y+=66
    for i,v in enumerate(PO.V): cx=x+22+(i//10)*520; cy=y+20+(i%10)*56; d.ellipse([cx-22,cy-22,cx+22,cy+22],fill=(255,255,255),outline=(30,24,22),width=4); d.text((cx,cy-1),str(i+1),font=F(23),fill=(30,24,22),anchor='mm'); d.text((cx+36,cy-2),v[0],font=F(28),fill=(44,34,30),anchor='lm')
    return O
if __name__=='__main__':
    R=4.158; u=1.5; w,h=fx(1500),fy(1500); print('continente',round(w),round(h),'veces',round(w*h/2.25e6,2)); V=[(v[0],FREE.get(i+1) or move(v[2]),v[3]) for i,v in enumerate(PO.V)]; cities=[c for c in('Rayo','La capital','Planta','Hielo','Tierra','Fuego','Arena')]; D=[]
    for i,(n,p,_) in enumerate(V):
        o=min((math.dist(p,q[1]),q[0]) for j,q in enumerate(V) if j!=i); c=min((math.hypot(max(b[0]-p[0],0,p[0]-b[2]),max(b[1]-p[1],0,p[1]-b[3])),k) for k in cities for b in [put(k)] if not(k=='Planta' and i==15)); s=min(o[0],c[0] or 9e9)*SQ*1.25; D.append(s); print(i+1,n,'ini',round(s/5.54),'max',round(s/8.45),o[1],c[1])
    far=[x for i,x in enumerate(D) if i+1 not in(6,7,14,15)]; print('sin las afueras de la capital',round(sum(far)/len(far)/5.54),round(sum(far)/len(far)/8.45))
    print('media',round(sum(D)/len(D)/5.54),round(sum(D)/len(D)/8.45))
    for n in Z:
        for k in Z:
            a,b=put(n),put(k)
            if n<k and min(a[2],b[2])-max(a[0],b[0])>2 and min(a[3],b[3])-max(a[1],b[1])>2: print('PISA',n,k,round(min(a[2],b[2])-max(a[0],b[0])),round(min(a[3],b[3])-max(a[1],b[1])))
    O=draw(sys.argv[1]); O.save(sys.argv[1],quality=88); print(O.size)
    if len(sys.argv)>2: near(sys.argv[2])
