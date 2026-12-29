# The convoys' camp, a small copy of the city that walks. camp(K) gives it from above at K pixels a square, on nothing;
# camp(K,True) is the same carts in a line, on the road. Run by itself it writes docs/zonas/rodadas-convoy.jpg and rodadas-convoy-viaje.jpg
import math,random
from PIL import Image,ImageDraw,ImageFont,ImageFilter
W,H=40,52
def camp(K,trip=False):
    W,H=(16,98) if trip else (40,52)
    im=Image.new('RGBA',(W*K,H*K),(0,0,0,0)); d=ImageDraw.Draw(im); r=random.Random(4); L=max(1,K//10)
    dark=lambda c,t=.7:tuple(int(v*t) for v in c)
    def P(p): return [(x*K,y*K) for x,y in p]
    def box(x,y,w,h,a,c,o=(48,38,34),l=None):
        a=math.radians(a); q=[((x+p*math.cos(a)-s*math.sin(a))*K,(y+p*math.sin(a)+s*math.cos(a))*K) for p,s in((-w/2,-h/2),(w/2,-h/2),(w/2,h/2),(-w/2,h/2))]
        d.polygon(q,fill=c)
        if o: d.line(q+q[:2],fill=o,width=l or L,joint='curve')
    def dot(x,y,z,c,o=(48,38,34)): d.ellipse(P([(x-z,y-z),(x+z,y+z)]),fill=c,outline=o,width=max(1,L//2) if o else 0)
    # trodden ground: the high street from end to end, and the square
    g=Image.new('RGBA',im.size,(146,130,92,0)); e=ImageDraw.Draw(g); trip or e.rounded_rectangle(P([(2.5,3),(37.5,49)]),5*K,fill=(142,126,88,210)); trip or e.rectangle(P([(17,0),(23,52)]),fill=(160,138,104,235)); trip or e.rounded_rectangle(P([(9.5,20),(30.5,33)]),2*K,fill=(160,138,104,235)); im.alpha_composite(g.filter(ImageFilter.GaussianBlur(K*.35))); d=ImageDraw.Draw(im)
    def cart(x,y,roof,kind,side):   # 5 by 9 on tracks; its side let down is the counter
        for s in(-1,1): box(x+s*2.6,y,1,9.4,0,(70,64,64)); [box(x+s*2.6,y-4.3+i*.8,1,.2,0,(98,90,86),None) for i in range(12)]
        box(x,y,4.6,8.6,0,dark(roof,.8)); box(x,y,3.6,7.6,0,roof)
        for i in range(1,5): d.line(P([(x-1.8,y-3.8+i*1.52),(x+1.8,y-3.8+i*1.52)]),fill=dark(roof,.86),width=max(1,L//2))
        if side: box(x+side*4,y,1.8,6,0,(150,112,74)); [dot(x+side*4+r.uniform(-.3,.3),y-2.3+i*.95,.3,c) for i,c in enumerate(r.sample([(184,60,54),(214,176,74),(88,132,164),(150,156,160),(108,146,88),(196,124,70)],6))]
        if kind=='forge': dot(x,y-1.6,1.4,(238,142,54),(90,44,30)); dot(x,y+2,.7,(44,40,42))
        if kind=='boiler': dot(x,y-1.2,1.7,(198,132,74)); dot(x,y-1.2,.7,(120,80,52)); dot(x,y+2.4,.6,(44,40,42))
    STEEL,STEAM=(152,88,64),(84,132,130)
    if not trip: cart(7,9,STEEL,'forge',1); cart(33,9,STEEL,'',-1); cart(7,43,STEAM,'boiler',0); cart(33,43,STEAM,'',-1)
    # the two that sleep them: longer, their engine always running. One is drawn with its roof off
    def sleeper(x,y,roof,open_):
        for s in(-1,1): box(x+s*3.4,y,1.1,15.4,0,(70,64,64)); [box(x+s*3.4,y-7.3+i*.8,1.1,.2,0,(98,90,86),None) for i in range(19)]
        box(x,y,6,14.6,0,dark(roof,.8)); box(x,y,5,13.6,0,(120,92,68) if open_ else roof)
        if open_:
            for i in range(6):
                for s in(-1,1): q=y-3.9+i*1.9; d.line(P([(x+s*.4,q),(x+s*2.4,q)]),fill=(60,48,40),width=L); d.ellipse(P([(x+s*1.4-.85,q-.55),(x+s*1.4+.85,q+.55)]),fill=((206,186,142),(172,112,92),(118,150,146))[i%3],outline=(60,48,40),width=max(1,L//2))
        else:
            for i in range(1,9): d.line(P([(x-2.5,y-6.8+i*1.52),(x+2.5,y-6.8+i*1.52)]),fill=dark(roof,.86),width=max(1,L//2))
        box(x,y-5.9,3.4,1.5,0,(84,78,78)); dot(x,y-5.9,.55,(238,142,54),(60,46,40))
        q=Image.new('RGBA',im.size,(0,0,0,0)); e=ImageDraw.Draw(q)
        for i in range(5): z=.5+i*.22; u,v=(x+i*.35,y-5.6+i*1.1) if trip else (x+i*.7,y-6.4-i*.75); e.ellipse(P([(u-z,v-z),(u+z,v+z)]),fill=(226,222,214,150-i*26))
        im.alpha_composite(q.filter(ImageFilter.GaussianBlur(K*.12)))
    def tent(x,y,w,h,a,c):
        box(x,y,w,h,a,c); t=math.radians(a); q=(math.cos(t),math.sin(t)); d.line(P([(x-q[0]*w/2,y-q[1]*w/2),(x+q[0]*w/2,y+q[1]*w/2)]),fill=dark(c),width=L)
        for i in range(1,5): u=-w/2+i*w/5; d.line(P([(x+q[0]*u+q[1]*h/2,y+q[1]*u-q[0]*h/2),(x+q[0]*u-q[1]*h/2,y+q[1]*u+q[0]*h/2)]),fill=dark(c,.88),width=max(1,L//2))
    if trip:
        X=8; COL=((130,64,58),(70,92,120),(108,96,70),(88,116,82),(150,120,80))
        # the machine that clears the way
        for s in(-1,1): box(X+s*.8,7.2,.45,2,0,(70,64,64))
        box(X,7.4,1.1,1.8,0,(116,110,104)); d.polygon(P([(X-1.2,6.6),(X+1.2,6.6),(X,5.2)]),fill=(134,126,118),outline=(48,38,34)); dot(X,7.2,.35,(255,220,110))
        for a,b in((14,18.4),(27.6,29.8),(44.4,47),(61.6,64.4),(73,75.4)): box(X,(a+b)/2,.35,b-a+2,0,(74,66,62))
        cart(X,14.4,STEEL,'forge',0); cart(X,25.4,STEEL,'',0); sleeper(X,39,STEEL,False); d=ImageDraw.Draw(im); sleeper(X,56,STEAM,False); d=ImageDraw.Draw(im); cart(X,70,STEAM,'',0); cart(X,81,STEAM,'boiler',0)
        # what the camp turns into: counters shut, tents rolled, table and tubs on the roofs
        for y,c in((22.8,(188,110,82)),(24.2,(110,164,158)),(25.6,(224,214,190))): box(X,y,3.4,1,0,c); [box(X+s,y,.18,1,0,(88,66,48),None) for s in(-1,1)]
        box(X,28,1,3,90,(156,114,72))
        for i,(a,b) in enumerate(((-.9,67.6),(.9,67.6),(0,69.6))): dot(X+a,b,1,(142,104,70)); dot(X+a,b,.65,(118,84,56),(80,58,40))
        for i in range(6): box(X-.9+(i%2)*1.8,71.6+(i//2)*1.1,1.5,.9,0,(198,192,176))
        # the lamp, hung between the two that sleep them
        q=Image.new('RGBA',im.size,(0,0,0,0)); e=ImageDraw.Draw(q); e.ellipse(P([(X-2.4,45.1),(X+2.4,49.9)]),fill=(255,224,130,120)); im.alpha_composite(q.filter(ImageFilter.GaussianBlur(K*.5))); d=ImageDraw.Draw(im); dot(X,47.5,.55,(255,236,150),(150,110,50))
        for x,y in((2.6,9.4),(13.4,10.2),(2.8,30),(13.2,45.4),(2.6,60),(13.4,66),(12.9,68),(2.9,84),(8,89.6)): dot(x,y,.5,r.choice(COL)); dot(x,y,.25,(90,64,48),None)
        return im
    sleeper(4.6,26.5,STEEL,True); d=ImageDraw.Draw(im); sleeper(35.6,26.5,STEAM,False); d=ImageDraw.Draw(im)
    # the smith's anvil and the tubs of hot water
    box(13.2,6,1.5,.8,0,(96,98,104)); dot(13.4,9.2,.7,(96,120,132)); box(13.4,12,2,1.2,20,(128,94,62))
    for x,y in((12.6,40),(12.6,44),(15.2,42)): dot(x,y,1.3,(142,104,70)); dot(x,y,1,(140,186,194),None)
    # the tavern: two tents sewn together, each with its own barrel, and one long table
    def tent(x,y,w,h,a,c):
        box(x,y,w,h,a,c); t=math.radians(a); q=(math.cos(t),math.sin(t)); d.line(P([(x-q[0]*w/2,y-q[1]*w/2),(x+q[0]*w/2,y+q[1]*w/2)]),fill=dark(c),width=L)
        for i in range(1,5): u=-w/2+i*w/5; d.line(P([(x+q[0]*u+q[1]*h/2,y+q[1]*u-q[0]*h/2),(x+q[0]*u-q[1]*h/2,y+q[1]*u+q[0]*h/2)]),fill=dark(c,.88),width=max(1,L//2))
    tent(28.3,17.2,4.6,5.6,90,(188,110,82)); 
    tent(28.3,22,5,5.6,90,(110,164,158)); d.line(P([(25.5,19.6),(31.1,19.6)]),fill=(244,232,200),width=L)
    dot(31.2,15.4,.5,(122,84,52)); dot(31.2,23.4,.5,(122,84,52)); box(24.2,19.4,1.2,7,0,(156,114,72))
    for y in(16.8,18.6,20.4,22): dot(23.1,y,.42,(118,82,52)); 
    for x,y in((26.6,28.6),(28.6,30.6)): dot(x,y,.9,(156,114,72)); [dot(x+math.cos(a)*1.4,y+math.sin(a)*1.4,.38,(118,82,52)) for a in(0,2.1,4.2)]
    # the square: the fire, and the lamp lit from the church's flame
    dot(20,29.6,1.5,(104,96,90)); dot(20,29.6,1,(238,142,54),(120,58,34))
    q=Image.new('RGBA',im.size,(0,0,0,0)); e=ImageDraw.Draw(q); e.ellipse(P([(12.4,22.4),(16.6,26.6)]),fill=(255,224,130,110)); im.alpha_composite(q.filter(ImageFilter.GaussianBlur(K*.5))); d=ImageDraw.Draw(im); box(14.5,24.5,1,1,45,(92,84,80)); dot(14.5,24.5,.5,(255,236,150),(150,110,50))
    # what they have bought from the quarry
    for i in range(7): box(25.6+(i%4)*1.6+(i//4)*.8,36.6+(i//4)*1.3,1.4,1.1,r.uniform(-5,5),(198,192,176))
    tent(13,17.4,4.4,4,0,(224,214,190)); box(10,17.4,1,3,0,(128,94,62)); [dot(10,16.4+i*.7,.32,c) for i,c in enumerate(((96,146,84),(178,120,160),(214,190,96),(96,146,84)))]
    # a string of lanterns over the street, and people
    for y in(13.6,38.6):
        d.line(P([(9.7,y),(30.3,y)]),fill=(74,60,50),width=max(1,L//2)); [dot(10.6+i*2.1,y,.28,(255,214,110),(120,84,40)) for i in range(10)]
    for x,y in((18.4,6),(21.6,10),(12.4,29.4),(18,26.6),(21.8,27),(22,32),(17.4,34.6),(22.2,43),(18.4,47),(29.6,9),(29,42.6),(30.6,28.6)): dot(x,y,.5,r.choice(((130,64,58),(70,92,120),(108,96,70),(88,116,82),(150,120,80)))); dot(x,y,.25,(90,64,48),None)
    return im
if __name__=='__main__':
    K=30; F=lambda z:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z); g=random.Random(2); w,h=(W+8)*K,(H+4)*K
    m=Image.new('RGB',(w,h),(126,140,84)); d=ImageDraw.Draw(m)
    for _ in range(500): x,y,z=g.uniform(0,w),g.uniform(0,h),g.uniform(40,130); d.ellipse([x-z,y-z,x+z,y+z],fill=g.choice(((122,138,80),(132,142,88),(138,140,92),(118,132,80))))
    m=m.filter(ImageFilter.GaussianBlur(30)); d=ImageDraw.Draw(m); d.rectangle([21*K,0,27*K,h],fill=(150,132,98))
    c=camp(K); s=Image.new('RGBA',c.size,(0,0,0,0)); m.paste(c,(4*K,2*K),c); d=ImageDraw.Draw(m)
    N=(((7,2.4),'La herrería','El carro del horno. Los del acero, delante,\ncomo en la ciudad'),((33.6,2.4),'Hojas y escudos',''),((27.6,14.2),'La taberna','Dos tiendas cosidas. En la ciudad hay una por\nbarrio; aquí solo cabe una, y la comparten'),((16.8,22.6),'La lámpara de la Vela','Encendida con la llama de la iglesia.\nLa velan por turnos'),((13,14.2),'La curandera',''),((16.8,30.4),'La plaza','Un fuego, gente de la cantera y la piedra\nque les han comprado'),((8.6,37),'El baño','Agua caliente del carro de la caldera'),((33.6,36.6),'Aparatos, y cosas de las otras paradas','Pescado del mar, vidrio del desierto'),((10.4,33),'Donde duermen','Dos carros largos, uno por barrio, llenos de\nhamacas. El motor no se apaga nunca y las\nmece: a los nacidos allí les marea estar quietos'))
    for i,((x,y),_,_) in enumerate(N): X,Y=(x+4)*K,(y+2)*K; d.ellipse([X-30,Y-30,X+30,Y+30],fill=(166,28,34),outline='white',width=4); d.text((X,Y-2),str(i+1),font=F(36),fill='white',anchor='mm')
    im=Image.new('RGB',(w+960,h+150),(252,244,228)); im.paste(m,(40,110)); D=ImageDraw.Draw(im); D.rectangle([40,110,40+w,110+h],outline=(66,48,38),width=5); D.text((40,26),'El campamento de los convoyes: la ciudad, en pequeño',font=F(54),fill=(44,34,30)); X=w+90; y=120
    for i,(_,a,b) in enumerate(N):
        D.ellipse([X,y,X+58,y+58],fill=(166,28,34)); D.text((X+29,y+27),str(i+1),font=F(34),fill='white',anchor='mm'); D.text((X+78,y),a,font=F(38),fill=(44,34,30)); y+=56
        if b: D.multiline_text((X+78,y),b,font=F(31),fill=(96,80,66),spacing=6); y+=44*(b.count('\n')+1)
        y+=46
    im.save('docs/zonas/rodadas-convoy.jpg',quality=88); print(im.size,y)
    # on the road, seen lying down: it goes to the right
    K=22; w,h=98*K,24*K; m=Image.new('RGB',(w,h),(126,140,84)); d=ImageDraw.Draw(m)
    for _ in range(420): x,y,z=g.uniform(0,w),g.uniform(0,h),g.uniform(30,100); d.ellipse([x-z,y-z,x+z,y+z],fill=g.choice(((122,138,80),(132,142,88),(138,140,92),(118,132,80))))
    m=m.filter(ImageFilter.GaussianBlur(24)); d=ImageDraw.Draw(m); d.rectangle([0,7.4*K,w,16.6*K],fill=(150,132,98))
    for a in(8.6,15.4): d.rectangle([0,(a-.55)*K,20*K,(a+.55)*K],fill=(126,106,80))
    c=camp(K,True).rotate(-90,expand=True); m.paste(c,(0,4*K),c); d=ImageDraw.Draw(m)
    N=((90.7,'El que limpia el camino'),(83.6,'El horno'),(72.6,'Las tiendas, enrolladas\nen el techo'),(59,'Duermen los del acero'),(50.5,'La lámpara, encendida'),(42,'Duermen los del vapor'),(28,'Los baños, boca abajo,\ny la piedra'),(17,'La caldera'))
    for i,(x,_) in enumerate(N): X,Y=x*K,3*K; d.line([X,Y,X,(10.6 if i in(0,4) else 8.2)*K],fill=(166,28,34),width=4); d.ellipse([X-28,Y-28,X+28,Y+28],fill=(166,28,34),outline='white',width=4); d.text((X,Y-2),str(i+1),font=F(34),fill='white',anchor='mm')
    im=Image.new('RGB',(w+80,h+440),(252,244,228)); im.paste(m,(40,110)); D=ImageDraw.Draw(im); D.rectangle([40,110,40+w,110+h],outline=(66,48,38),width=5); D.text((40,26),'El convoy, de viaje: los mismos carros, en fila',font=F(54),fill=(44,34,30))
    for i,(_,t) in enumerate(N): X=40+(i%4)*(w//4); Y=150+h+(i//4)*130; D.ellipse([X,Y,X+58,Y+58],fill=(166,28,34)); D.text((X+29,Y+27),str(i+1),font=F(34),fill='white',anchor='mm'); D.multiline_text((X+74,Y+4),t,font=F(36),fill=(44,34,30),spacing=4)
    im.save('docs/zonas/rodadas-convoy-viaje.jpg',quality=88); print(im.size)
