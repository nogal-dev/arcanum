"""The continent grown: every zone at its own size, further apart, with new land in between: python tools/planos/grande.py <out.jpg>
Places are those of docs/mundo-con-dibujos.jpg seen at 1500 pixels; one of those pixels is 1.28 squares."""
import sys,math
import numpy as np
from PIL import Image,ImageDraw,ImageFont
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
    return a+dx,b+dy,c+dx,e+dy
FREE={12:(398,352),13:(1030,140),14:(938,222),15:(1052,330)}                 # those out in the new land are put by hand
def move(p):                                                               # a village goes with the zone it is in
    x,y=((p[0]-90)*2.4+1466.9)/3.072,((p[1]-64)*2.4+2882.6)/3.072
    for n in reversed(list(Z)):
        a,b,c,e,_=Z[n]
        if a<=x<=c and b<=y<=e and not(n=='La capital' and x>822): q=put(n); return q[0]+(x-a)/(c-a)*(q[2]-q[0]),q[1]+(y-b)/(e-b)*(q[3]-q[1])
    return fx(x),fy(y)
NEW=[
 ('El salar y el río', 'Entre la ciudad del rayo y el Colegio', (352, 152, 242, 180)),
 ('Los llanos altos', 'Entre el hielo y el campo de batalla', (268, 472, 146, 191)),
 ('La bajada del Risco', 'Del Risco a Los molinos', (268, 799, 177, 197)),
 ('La carretera vieja', 'De la cantera al pueblo de la luz', (583, 681, 180, 264)),
 ('La costa del norte', 'Con el puerto y las afueras de la capital', (887, 160, 158, 178)),
 ('El camino de los elfos', 'Campo abierto hasta los leñadores', (1050, 160, 150, 187)),
 ('La orilla del golfo', 'El camino largo al este, con su pueblo', (971, 700, 270, 93)),
 ('La salida del fuego', 'De la ciudad del fuego a La travesía', (1327, 1192, 194, 137)),
 ('Las dunas', 'De La travesía a la ciudad de la arena', (1674, 1176, 163, 135)),
 ('Las caravanas', 'Cruce de la feria, la arena y los desterrados', (1556, 984, 377, 169))]   # the new land, shared out: name, where, and its box
def draw(out):
    u=1.6; w,h=fx(1500),fy(1500); W,H=int(w*u),int(h*u); base=np.asarray(Image.open('tools/planos/base/base.png').convert('RGB')); g=np.linspace(0,1500,6001)
    X=np.interp((np.arange(W)+.5)/u,[fx(v) for v in g],g)*1.2; Y=np.interp((np.arange(H)+.5)/u,[fy(v) for v in g],g)*1.2
    m=Image.fromarray(base[Y.astype(int).clip(0,1799)][:,X.astype(int).clip(0,1799)]); m=Image.blend(m,Image.new('RGB',m.size,(250,244,226)),.18); src=Image.open('docs/mundo-con-dibujos.jpg').convert('RGB'); d=ImageDraw.Draw(m)
    d.polygon([(x*u,y*u) for x,y in [(627, 1402), (656, 1404), (758, 1405), (812, 1456), (870, 1443), (870, 1896), (611, 1896), (611, 1402)]],fill=m.getpixel((int(W*.62),int(H*.96))))           # the sea comes up to the marsh, as in the zones' own maps
    for i,(_,_,(x,y,ww,hh)) in enumerate(NEW):
        o=m.crop([int(v*u) for v in(x,y,x+ww,y+hh)]); m.paste(Image.blend(o,Image.new('RGB',o.size,(120,232,150)),.55),(int(x*u),int(y*u))); d.rectangle([x*u,y*u,(x+ww)*u,(y+hh)*u],outline=(20,110,60),width=5); d.text(((x+ww/2)*u,(y+hh*(.7 if i==9 else .3))*u),chr(65+i),font=F(46),fill=(14,80,44),anchor='mm')
    for n in list(Z):
        a,b,c,e,k=Z[n]; q=put(n); t=src.crop([int(v*3.072) for v in(a,b,c,e)]).resize((round((q[2]-q[0])*u),round((q[3]-q[1])*u)),Image.LANCZOS); m.paste(t,(round(q[0]*u),round(q[1]*u))); d.rectangle([v*u for v in q],outline=(255,246,214) if k!='stretch' else (255,206,84),width=4)
    for i,v in enumerate(PO.V): x,y=FREE.get(i+1) or move(v[2]); x*=u; y*=u; d.ellipse([x-17,y-17,x+17,y+17],fill=(255,255,255),outline=(30,24,22),width=4); d.text((x,y-1),str(i+1),font=F(19),fill=(30,24,22),anchor='mm')
    O=Image.new('RGB',(W+1120,H+120),(252,244,228)); O.paste(m,(30,90)); d=ImageDraw.Draw(O); d.text((30,14),'El continente, el doble de grande',font=F(54),fill=(44,34,30)); x=W+80; y=90
    d.text((x,y),'Tierra nueva',font=F(42),fill=(44,34,30)); y+=70
    for i,(a,b,q) in enumerate(NEW): d.rounded_rectangle([x,y,x+56,y+56],8,fill=(160,228,180),outline=(20,110,60),width=4); d.text((x+28,y+27),chr(65+i),font=F(34),fill=(14,80,44),anchor='mm'); d.text((x+76,y-9),a,font=F(35),fill=(44,34,30)); d.text((x+76,y+33),b,font=F(27),fill=(96,80,66)); y+=98
    d.rectangle([x,y+8,x+52,y+46],outline=(255,180,40),width=6); d.text((x+76,y-2),'Zonas de paso que crecen un poco',font=F(33),fill=(44,34,30)); y+=100
    d.text((x,y),'Corriendo con todas las mejoras',font=F(42),fill=(44,34,30)); y+=66; d.text((x+660,y),'Hoy',font=F(28),fill=(96,80,66)); d.text((x+830,y),'Así',font=F(28),fill=(96,80,66)); y+=44
    now=lambda n:((Z[n][0]+Z[n][2])/2,(Z[n][1]+Z[n][3])/2); mid=lambda n:((put(n)[0]+put(n)[2])/2,(put(n)[1]+put(n)[3])/2); f=lambda s:f'{round(s)} s' if s<60 else f'{int(s/60)} min {int(round(s%60/5)*5)} s'
    for a,b in(('Hollowmere','La cantera'),('Hollowmere','La marisma'),('Hollowmere','La capital'),('El Risco','Los molinos'),('La capital','Planta'),('La capital','Rayo'),('Fuego','Arena'),('Hollowmere','Arena'),('El Risco de la Horca','Planta')):
        s0,s1=(math.dist(g_(a),g_(b))*SQ*1.25/8.45 for g_ in(now,mid)); d.text((x,y),f'De {a} a {b}'.replace('De El ','Del ').replace(' a El ',' al ').replace('Planta','los elfos').replace('a Rayo','al rayo').replace('De Fuego','Del fuego').replace('a Arena','a la arena').replace('La ','la '),font=F(31),fill=(44,34,30)); d.text((x+660,y),f(s0),font=F(31),fill=(96,80,66)); d.text((x+830,y),f(s1),font=F(31),fill=(20,110,60)); y+=52
    d.text((x,y+14),'De centro a centro, sin contar el impulso',font=F(26),fill=(96,80,66)); return O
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
