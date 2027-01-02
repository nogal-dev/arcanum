"""Every village on the continent and how long it is on foot to the nearest city and village: python tools/planos/poblacion.py <out.jpg>   (reads tools/planos/base/continente-junto.jpg)
Places are in squares from Hollowmere's corner. On foot, four squares a second."""
import sys,math
from PIL import Image,ImageDraw,ImageFont
Image.MAX_IMAGE_PIXELS=None
q=.5; W=lambda x,y:((1466.9+(x-90)*2.4)*q,(2882.6+(y-64)*2.4)*q); F=lambda z:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z)
px=lambda x,y:((x*3.072-1466.9)/2.4+90,(y*3.072-2882.6)/2.4+64)          # from a point of the map seen at 1500 pixels
box=lambda a,b,c,d:(*px(a,b),*px(c,d))
CITY={'Rayo':box(193,131,340,262),'la capital':box(609,273,819,483),'Planta':box(886,164,1143,365),'Agua':box(899,369,1112,550),'Hielo':box(20,519,214,650),'Tierra':box(712,662,876,864),'Fuego':box(892,861,1055,1007),'Arena':box(1197,835,1383,974)}
A,B,C=(255,255,255),(255,206,84),(120,232,150)                           # has its place, approved, new
V=[('Hollowmere','Donde empieza todo',(90,64),A),('La fila de la cantera','Canteros',(105,-128),A),('La Calma','Ocho casas sobre los riscos',px(240,805),A),('La aldea de Rimewater','Al pie de la riada helada',px(168,1010),A),('Los palafitos','Sal y pesca',px(490,1115),A),
 ('El pueblo del trigo','Da de comer a la capital',px(530,393),A),('Tu pueblo de la luz','Ninguna Parte, hasta que lo liberas',px(578,585),A),('Tu pueblo oscuro','Nace en la hoya del bosque',px(470,1290),A),('Los leñadores','En la linde del bosque de los elfos',px(905,255),A),('Los desterrados','Los que echó la isla del viento',px(1342,722),A),
 ('Los molineros','En mitad de los llanos',px(365,690),B),('El paso del río','Camino del salar del rayo',px(335,377),B),('El puerto del norte','Entre el Colegio y el bosque',px(800,143),B),('La aldea de la otra orilla','Afueras de la capital, al norte',px(752,222),B),('La aldea de los muelles','Afueras de la capital, al este',px(850,300),B),('El puerto de los pozos','Agua antes del desierto',px(1190,583),B),('El puerto del sur','Lo primero al salir vivo del vapor',px(1095,1135),B),('El puerto del río oscuro','Por donde comercia tu pueblo oscuro',px(398,1478),B),
 ('El pueblo de las caravanas','Cruce de feria, arena y desterrados',px(1196,742),C),('El pueblo del golfo','El único camino al este por la orilla',px(960,572),C)]
def near(i):
    x,y=V[i][2]; c=min(((math.hypot(max(b[0]-x,0,x-b[2]),max(b[1]-y,0,y-b[3])),n,(min(max(x,b[0]),b[2]),min(max(y,b[1]),b[3]))) for n,b in CITY.items() if n!='Agua' and(n,i)!=('Planta',15))); v=min((math.dist(V[i][2],o[2]),j) for j,o in enumerate(V) if j!=i); return c,v
t=lambda s:f'{round(s/4)} s' if s<240 else f'{int(s/240)} min'+(f' {round(s/4%60/10)*10} s' if round(s/4%60/10)%6 else '')
if __name__=='__main__':
    m=Image.open('tools/planos/base/continente-junto.jpg').convert('RGB'); m=m.resize((int(m.width*q),int(m.height*q)),Image.LANCZOS); raw=m.copy(); m=Image.blend(m,Image.new('RGB',m.size,(40,44,54)),.42); d=ImageDraw.Draw(m)
    for n,b in CITY.items(): d.rectangle([*W(b[0],b[1]),*W(b[2],b[3])],outline=(226,90,80),width=6)
    rows=[]
    for i,(n,w,p,c) in enumerate(V):
        (s,cn,cp),(s2,j)=near(i); rows.append((s,cn,s2,V[j][0])); X,Y=W(*p)
        if s<420: d.line([(X,Y),W(*cp)],fill=(255,110,90) if s<100 else (236,226,200),width=5)
    for i,(n,w,p,c) in enumerate(V): X,Y=W(*p); d.ellipse([X-27,Y-27,X+27,Y+27],fill=c,outline=(30,24,22),width=5); d.text((X,Y-2),str(i+1),font=F(30),fill=(30,24,22),anchor='mm')
    H=m.height; im=Image.new('RGB',(m.width+1290,H+100),(252,244,228)); im.paste(m,(30,80)); d=ImageDraw.Draw(im); d.text((30,10),'Los pueblos del continente',font=F(50),fill=(44,34,30)); x=m.width+70; y=70
    d.text((x+760,y-44),'Andando desde',font=F(24),fill=(96,80,66))
    for c,tt in((A,'Con sitio ya'),(B,'Aprobados, sin colocar hasta hoy'),(C,'Nuevos, propuestos')):
        d.text((x,y),tt,font=F(36),fill=(44,34,30)); y+=58
        for i,(n,w,p,k) in enumerate(V):
            if k!=c: continue
            s,cn,s2,o=rows[i]; d.ellipse([x,y,x+50,y+50],fill=c,outline=(30,24,22),width=4); d.text((x+25,y+23),str(i+1),font=F(27),fill=(30,24,22),anchor='mm'); d.text((x+66,y-8),n,font=F(32),fill=(44,34,30)); d.text((x+66,y+30),w,font=F(25),fill=(96,80,66))
            d.text((x+760,y-4),f'{cn[0].upper()+cn[1:]}: {t(s)}' if s else 'En la linde de los elfos',font=F(28),fill=(190,40,36) if 0<s<100 else (44,34,30)); d.text((x+760,y+30),f'{o}: {t(s2)}',font=F(23),fill=(190,40,36) if s2<100 else (96,80,66)); y+=91
        y+=14
    d.rectangle([x,y+10,x+44,y+44],outline=(226,90,80),width=6); d.text((x+66,y+8),'Ciudad. En rojo, a menos de 25 segundos de ella',font=F(27),fill=(44,34,30)); d.text((x,y+56),'En línea recta: por el camino se tarda algo más',font=F(25),fill=(96,80,66))
    # the north coast, as it is and with MORE squares of land between the capital and the elves
    def coast(more):
        u=1.536; a,b,c,e=[int(v*u) for v in(600,105,1200,556)]; k=raw.copy(); dk=ImageDraw.Draw(k); dk.rectangle([752*u,160*u,884*u,184*u],fill=k.getpixel((int(790*u),int(200*u)))); dk.rectangle([835*u,466*u,896*u,494*u],fill=k.getpixel((int(866*u),int(458*u)))); cut=int(841*u); g=int(more*2.4*q)
        o=Image.new('RGB',(c-a+220,e-b)); o.paste(k.crop((a,b,cut,e)),(0,0)); g and o.paste(k.crop((cut,b,cut+3,e)).resize((g,e-b)),(cut-a,0)); o.paste(k.crop((cut,b,min(k.width,c+220-g),e)),(cut-a+g,0)); o=Image.blend(o,Image.new('RGB',o.size,(40,44,54)),.3); f=ImageDraw.Draw(o); L=(819*u-a,886*u-a+g); y=int(318*u)-b
        f.line([(L[0],y),(L[1],y)],fill=(255,110,90) if not g else (255,255,255),width=7); [f.line([(x_,y-16),(x_,y+16)],fill=(255,110,90) if not g else (255,255,255),width=7) for x_ in L]
        W_=(L[1]-L[0])/(2.4*q)/4; f.text(((L[0]+L[1])/2,y+34),f'{W_:.0f} s',font=F(36),fill='white',anchor='mm',stroke_width=4,stroke_fill=(30,24,22))
        for n_,x_,y_ in((13,800+(more*.6)/1.28,145),(14,752,222-(more>0)*26),(15,850+(more*.3)/1.28,300-(more>0)*26),(9,905+more/1.28,255)): X,Y=x_*u-a,y_*u-b; f.ellipse([X-27,Y-27,X+27,Y+27],fill=V[n_-1][3],outline=(30,24,22),width=5); f.text((X,Y-2),str(n_),font=F(30),fill=(30,24,22),anchor='mm')
        return o
    p1,p2=coast(0),coast(150); O=Image.new('RGB',(im.width,im.height+p1.height+120),(252,244,228)); O.paste(im,(0,0)); d=ImageDraw.Draw(O)
    for i,(o,tt) in enumerate(((p1,'La costa del norte, hoy'),(p2,'Con 150 casillas más de tierra'))): X=30+i*(p1.width+60); d.text((X,im.height+4),tt,font=F(40),fill=(44,34,30)); O.paste(o,(X,im.height+66)); d.rectangle([X,im.height+66,X+o.width,im.height+66+o.height],outline=(66,48,38),width=5)
    im=O; im.save(sys.argv[1],quality=88); print(im.size); [print(i+1,V[i][0],r) for i,r in enumerate(rows)]
