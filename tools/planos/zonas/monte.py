"""The mountain with the caves, which four zones share (docs/sierra.md): python tools/planos/zonas/monte.py rock | out <sheet.jpg>
rock: its rock alone, drawn once over the corners of the four, -> tools/planos/base/monte.png, which grande.py and cordillera.py lay on top of them. out: the sheet from outside, and inside <sheet.jpg>: the caves.
Places on this side are the grown continent's units (1.28 squares); pictures are at 8 pixels a square."""
import sys,os; sys.path[:0]=[os.path.dirname(os.path.abspath(__file__)),os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')]
from trazos import *
from trazos import rough,rect
import numpy as np, cordillera as K
BOX=(196,1258,352,1346); SEEN=(196,1236,352,1352); Q=S*1.28; V=lambda *v:np.array(v,'float32'); soft=lambda v:np.clip(v,0,1)
FOOT=[(199,1284),(207,1279),(217,1275),(228,1269.6),(242,1266.6),(256,1266),(272,1265.8),(290,1268),(305,1268.4),(318,1268),(330,1271),(341,1277),(345.6,1288),(344,1302),(341.6,1313),(337,1322),(329,1333),(322,1338.6),(312,1334),(300,1329.6),(284,1328),(267,1326.6),(256,1324),(243,1315.6),(230,1312.6),(219,1302),(210,1292)]
TOP=(279,1297,16.6,12.6)                                                      # the hollow on top: middle, and half its floor
MOUTHS=dict(risco=(282.6,1246.4),rime=(229.2,1313.8),cuestas=(331.5,1272),valle=(312,1335))
def field(box):
    w,h=round((box[2]-box[0])*Q),round((box[3]-box[1])*Q); Y,X=np.mgrid[0:h,0:w].astype('float32')/Q; X+=box[0]; Y+=box[1]
    def nz(c,seed): r=np.random.default_rng(seed); c=c/1.28; i=Image.fromarray(r.random((int(140/c)+4,int(200/c)+4)).astype('float32')).resize((int((int(200/c)+4)*c*Q),int((int(140/c)+4)*c*Q)),Image.BICUBIC); return np.asarray(i)[:h,:w]
    def away(p,cell=4):
        d=np.full((h//cell+2,w//cell+2),1e9,'float32'); y,x=np.mgrid[0:h//cell+2,0:w//cell+2]/(Q/cell); x=x+box[0]; y=y+box[1]
        for a,b in zip(p,p[1:]): dx,dy=b[0]-a[0],b[1]-a[1]; t=np.clip(((x-a[0])*dx+(y-a[1])*dy)/(dx*dx+dy*dy+1e-6),0,1); d=np.minimum(d,np.hypot(x-a[0]-t*dx,y-a[1]-t*dy))
        return np.asarray(Image.fromarray(d.astype('float32')).resize((d.shape[1]*cell,d.shape[0]*cell),Image.BICUBIC))[:h,:w]
    return w,h,X,Y,nz,away
def shut(p): return p+p[:1]
def rock():
    w,h,X,Y,nz,away=field(BOX); fine=nz(.35,1)-.5; mid=nz(2.4,2)-.5; big=nz(12,3)-.5; up=lambda a:np.asarray(Image.fromarray(a.astype('float32')).resize((w,h),Image.BICUBIC))
    rel=up(K.relief(BOX,S/2*1.28)[0]); vale=K.VALE; K.VALE=[(-9999,-9999,0),(-9990,-9999,0),(-9980,-9999,0)]; x0,y0=30,1110; top=up(K.relief((x0,y0,x0+BOX[2]-BOX[0],y0+BOX[3]-BOX[1]),S/2*1.28)[0]); K.VALE=vale
    i=Image.new('L',(w,h)); ImageDraw.Draw(i).polygon([((x-BOX[0])*Q,(y-BOX[1])*Q) for x,y in sm(shut(FOOT),8)],fill=255); k=np.asarray(i)>127; d=away(sm(shut(FOOT),8))*1.28; d=np.where(k,d,-d)+mid*1.6+big*1.6+(nz(5,4)-.5)*2.4
    e=np.clip(d,0,None); top=np.maximum(top,15+nz(13,66)*8); M=np.minimum(3+e*.86*(.62+nz(7,65)*.95),3+(top-3)*soft(.25+e/30)); M=np.maximum(M,np.minimum(rel,3+d*1.5))
    a,b,rx,ry=TOP; t=np.arctan2((Y-b)/ry,(X-a)/rx); r=np.hypot((X-a)/rx,(Y-b)/ry)+np.sin(t*3+1)*.05+np.sin(t*7)*.03+mid*.07; rim=18.6+1.4*np.sin(t*2+.6)+(nz(8,61)-.3)*7+(nz(3,6)-.5)*5+(nz(1.6,62)-.5)*2.4; M=np.maximum(M,rim+3.4*soft((r-1)/.34)-np.clip(r-1.3,0,9)*(13+nz(6,63)*16)-9*(r<1)); M=np.where(r<1,18+mid*.3,np.where(r<1.22,18+(np.maximum(M,23)-18)*soft((r-1)/.22),M))
    M=M+((nz(1.1,71)-.5)*.9+mid*1.1)*soft((M-4.5)/5)*(r>1); m=K.light(M,S); wm=soft((9-M)/5); m=m*(1-wm[...,None]*.5)+m*V(1.14,1.03,.74)*wm[...,None]*.5
    gy,gx=np.gradient(M,1/S); sn=soft((1.3-np.hypot(gx,gy))*1.4)*soft((M-9+big*5)/6)*soft((nz(4,77)-.28)*4); sh=np.clip(1.02+(gx*.5+gy*.5)/np.sqrt(gx*gx+gy*gy+1)*.95,.5,1.2); m=m*(1-sn[...,None]*.85)+V(240,245,251)*sh[...,None]*sn[...,None]*.85
    f=soft((1.02-r)*14)[...,None]; m=m*(1-f)+V(238,243,250)*(1+fine*.05+mid*.05)[...,None]*f; s=soft(1-(r-.7)/.3)*(r<1); shade=(soft((-(X-a)/rx-(Y-b)/ry)*.8-.15)*(r<1))[...,None]; m=m*(1-.3*shade); q=np.hypot((X-a-1)/(rx*.56),(Y-b+.3)/(ry*.56))+np.sin(t*4+2)*.06+mid*.1; l=soft((1-q)*12)[...,None]; m=m*(1-l)+(V(120,178,206)*(1+(nz(4,8)-.5)*.5)[...,None])*l; l=soft(1-np.abs(q-1)/.06)[...,None]*.7; m=m*(1-l)+V(250,253,255)*l
    al=Image.fromarray(((d>0)*255).astype('uint8')).resize((w//6,h//6)).filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.MinFilter(3)).resize((w,h),Image.BICUBIC).filter(ImageFilter.GaussianBlur(4)); al=((np.asarray(al).astype('float32')+mid*50+fine*40>128)*255).astype('uint8'); al=Image.fromarray(al); blur=np.asarray(al.filter(ImageFilter.GaussianBlur(13))).astype('float32'); off=np.pad(blur,((10,0),(12,0)),'edge')[:h,:w]*.55; al=np.asarray(al.filter(ImageFilter.GaussianBlur(1))).astype('float32')/255
    oa=off/255*(1-al); A=al+oa; C=(m*al[...,None]+V(26,28,40)*oa[...,None])/np.maximum(A,1e-3)[...,None]; o=Image.fromarray(np.dstack([np.clip(C,0,255),A*255]).astype('uint8'),'RGBA')
    import risco as R_
    T=lambda x,y:((x-BOX[0])*1.28,(y-BOX[1])*1.28); mo={k_:T(*v) for k_,v in MOUTHS.items()}; R_.w,R_.h=w,h; g=random.Random(4); u=Image.new('RGBA',(w,h)); d=ImageDraw.Draw(u); [d.ellipse([x*S-6,y*S-6,x*S+6,y*S+6],fill=(150,116,80)) for x,y in sm([T(*p) for p in((331.5,1274),(332,1268),(334,1262),(336,1257))],60)]; u.alpha_composite(o); o=u; i=R_.Ink()
    x,y=mo['rime']; i.mouth(x,y,2.5); i.poly(rect(x,y+.6,3.2,3.4),(176,222,238),(90,150,176),2); [i.line([(x-1+k*.7,y-1),(x-1.2+k*.8,y+2)],(236,248,252),2) for k in range(4)]
    x,y=mo['cuestas']; i.mouth(x,y,2.5); [i.stone(x+p,y+q,r_,g) for p,q,r_ in((-1.3,1.4,1),(.2,1.7,1.1),(1.5,1.3,.9),(-.5,.2,.9),(.9,.1,.9))]; x,y=mo['valle']; i.mouth(x,y,2.5); i.line([(x-2.2,y+2),(x+2.2,y+2)],(120,84,52),5)
    x,y=T(a+10.6,b-4.4); i.dot(x,y,1.9,(24,24,32),(150,156,168),4); x,y=T(a+1.6,b-.4); [i.dot(x,y,q,c,(70,124,156),2) for q,c in((2.6,(196,228,242)),(1.8,(222,242,250)),(.9,(150,200,224)))]
    o.alpha_composite(i.i.resize((w,h),Image.LANCZOS)); o.save('tools/planos/base/monte.png')
def lay(m,u,origin=(0,0)):                                                 # puts the rock on a picture of the continent drawn at u pixels a unit
    t=Image.open('tools/planos/base/monte.png').resize((round((BOX[2]-BOX[0])*u),round((BOX[3]-BOX[1])*u)),Image.LANCZOS); m.paste(t,(round((BOX[0]-origin[0])*u),round((BOX[1]-origin[1])*u)),t)
if __name__=='__main__' and sys.argv[1]=='rock': rock()
if __name__=='__main__' and sys.argv[1]=='out':
    import grande as G, risco as R_
    x0,y0,x1,y1=SEEN; w,h=round((x1-x0)*Q),round((y1-y0)*Q); NL=G.draw(None,4,False); m=NL.crop([int(v*4) for v in SEEN]).resize((w,h),Image.LANCZOS)
    for n in('El Risco','Rimewater'): f,q,*_=G.DONE[n]; t=Image.open(f).convert('RGB'); m.paste(t.resize((round((q[2]-q[0])*Q),round((q[3]-q[1])*Q)),Image.LANCZOS),(round((q[0]-x0)*Q),round((q[1]-y0)*Q)))
    d=ImageDraw.Draw(m); T=lambda x,y:((x-x0)*1.28,(y-y0)*1.28)
    z=(w-96,int((1279-y0)*Q),w,int((1295.6-y0)*Q)); o=m.crop(z); k=Image.new('L',o.size); ImageDraw.Draw(k).rectangle([16,16,999,o.size[1]-16],fill=255); m.paste(o,(w-96,int((1295.4-y0)*Q)),k.filter(ImageFilter.GaussianBlur(7)))                                           # (the name in the old picture, out)
    lay(m,Q,(x0,y0)); mo={k:T(*v) for k,v in MOUTHS.items()}; a,b,_,_=TOP
    for n,x,y in(('El Risco',226,1262),('Rimewater',212,1342),('Las cuestas',337,1246),('El valle del río',330,1347)): d.text([v*S for v in T(x,y)],n,font=F(46),fill=(255,222,120),stroke_width=7,stroke_fill=(40,28,20),anchor='mm')
    N=((mo['risco'][0]+9,mo['risco'][1]-1),(mo['rime'][0]-6,mo['rime'][1]),(mo['cuestas'][0]-6,mo['cuestas'][1]),(mo['valle'][0]-6.5,mo['valle'][1]-2),T(a-3,b-16),T(a+1.6,b-5),T(a+14,b-7.6))
    sheet(m,'El monte de la cueva, por fuera',N,(),(('La grieta del prado','Donde casi cae Odo. Se baja de un salto'),('La boca helada','Se cierra con cada latido'),('La boca de Las cuestas','Tapada por piedras'),('La boca del valle','Detrás de los bandidos'),('La cima','Un hoyo entre picos. Solo se sube por dentro'),('Capa sobre capa','En la laguna helada'),('La chimenea','Por aquí se sale arriba')),(),0,850).save(sys.argv[2],quality=88)

if __name__=='__main__' and sys.argv[1]=='in':
    import risco as R_
    O=(222,1240,340,1342); w,h,X,Y,nz,away=field(O); T=lambda x,y:((x-O[0])*1.28,(y-O[1])*1.28); g=random.Random(11); X,Y=(X-O[0])*1.28,(Y-O[1])*1.28; fine=nz(.4,1)-.5; mid=nz(2.6,2)-.5; big=nz(9,3)-.5
    ROOMS=((77,16,13.5,7.6),(36,88,12.5,9),(76,83,21.5,14.5),(87.5,65,5.6,5.6),(110,58,8,6),(106,111.5,10.5,7),(22,91.5,5,4.4))
    WAYS=([(77,20,3.4),(72,30,2.8),(70,38,3.8),(75,47,2.6),(74,55,3.2),(68,62,2.7),(69,72,4)],[(9.5,95,2.6),(16,93,2.4),(24,91,3)],[(46,90,3.2),(52,92,2.5),(57,88,3.4)],[(95,77,3.6),(102,70,2.6),(107,62,3.2)],[(115,57,3),(122,55,2.5),(128,49,3.6),(134,44,2.5),(139.6,42.5,2.7)],[(84,93,3.6),(91,100,2.6),(96,104,3.1),(101,109,3.4)],[(112,115,2.8),(115.2,120.6,2.7)],[(84,72,4),(87,66,4)])
    f=np.full((h,w),-99.,'float32')
    for a,b,c,e in ROOMS: q=np.hypot((X-a)/c,(Y-b)/e); f=np.maximum(f,(1-q)*min(c,e))
    for p in WAYS:
        for (x,y,u),(x2,y2,v) in zip(p,p[1:]): dx,dy=x2-x,y2-y; t=np.clip(((X-x)*dx+(Y-y)*dy)/(dx*dx+dy*dy),0,1); f=np.maximum(f,u+(v-u)*t-np.hypot(X-x-t*dx,Y-y-t*dy))
    f=f+mid*1.5+(nz(5,9)-.5)*1.8+fine*.3; fl=soft(f*5+.5)
    H=np.clip(-f,0,6)*.9+mid*2.2+(nz(1.2,12)-.5)*1.1+big*2; gy,gx=np.gradient(H,1/S); sh=np.clip(.5+(gx*.6+gy*.6+.45)/np.sqrt(gx*gx+gy*gy+1)*.62,.25,1.3); rk=V(106,102,104)*sh[...,None]*(.2+.8*np.exp(-np.clip(-f,0,99)/3.6))[...,None]+V(5,6,11)
    cold=soft((34-X)/26)[...,None]; ground=V(150,134,110)*(1-cold)+V(160,172,182)*cold; lit=1+fine*.16+mid*.2+big*.24; s_=np.asarray(Image.fromarray((fl*255).astype('uint8')).filter(ImageFilter.GaussianBlur(7))).astype('float32')/255; s_=np.pad(s_,((9,0),(8,0)),'edge')[:h,:w]; ground=ground*(lit*(.45+.55*soft((s_-.42)/.55)))[...,None]
    def glow(x,y,r,c,a): 
        global ground; k=(np.exp(-((X-x)**2+(Y-y)**2)/(r*r))*a)[...,None]; ground=ground*(1+k*V(*c))
    for z in((77,13,9,(1,.95,.7),.5),(87.5,65,7,(1,1,1.1),.7),(9,95,8,(.7,1,1.3),.5),(139,43,7,(1,.95,.7),.5),(115,121,7,(1,.95,.7),.5),(106,112,7,(1.2,.7,.3),.45)): glow(*z)
    q=np.hypot((X-70)/9,(Y-88)/4.6)+mid*.16+(nz(4,31)-.5)*.3; l=soft((1-q)*9)[...,None]; ground=ground*(1-l)+V(42,86,112)*(1+mid*.5)[...,None]*l; l=soft(1-np.abs(q-1)/.05)[...,None]*.6; ground=ground*(1-l)+V(150,190,205)*l
    m=Image.fromarray(np.clip(rk*(1-fl[...,None])+ground*fl[...,None],0,255).astype('uint8')); l=soft(1-np.abs(f)/.16)[...,None]; m=Image.fromarray((np.asarray(m)*(1-l*.75)+V(16,14,18)*l*.75).astype('uint8'))
    R_.w,R_.h=w,h; i=R_.Ink(); wood=(132,92,56); dk=(66,44,28)
    # the crack: light from above, the old cart and its rope; rubble of the roof that fell
    i.poly(rough(ring(77,12.4,1,16),3,.05,1),(240,232,196,0)); i.house(70.5,17.4,4.4,2.5,.16,(128,88,54)); [i.dot(x,y,.8,(96,66,42),(46,32,22),3) for x,y in((68.6,19.4),(73,20))]; i.line([(74,17.6),(76,18.6),(78,17.4),(79.4,18.4)],(206,180,128),3); [i.stone(76+g.uniform(-2,12),15+g.uniform(-4,4),g.uniform(.4,1.1),g) for _ in range(12)]
    # the frozen mouth, and the shepherds' hearth inside it
    i.poly(rough(rect(10.6,94.6,2.6,5,.2),4,.3,1),(178,222,240),(92,150,178),3); [i.line([(10+k*.6,92.8),(10.2+k*.6,96.4)],(240,250,253),2) for k in range(3)]; [i.stone(22+1.5*math.cos(t),91.4+1.5*math.sin(t),.5,g) for t in np.arange(0,6.2,.75)]; i.dot(22,91.4,.9,(52,42,38)); i.dot(22,91.4,.4,(226,130,54))
    # the fold: a low wall across it, and the marks of the herds along the north side
    for k in range(13):
        x,y=27.6+k*1.45,84.4-3.2*math.sin((k+1)/14*math.pi); i.poly(rect(x,y-1,1.1,1.4),(176,160,136),(96,82,68),2); [i.line([(x-.35+j*.24,y-1.5),(x-.35+j*.24,y-.5)],(184,44,34),2.4) for j in range(4)]
    for x in np.arange(27,46,1.05): (x<34.5 or x>38) and i.stone(x,92+math.sin(x*.4)*.5,.62,g)
    # the hall: pillars, bats
    for x,y,a in((62,78,1.7),(67,74,1.3),(83,77,1.9),(90,84,1.6),(81,91,1.5),(60,85,1.1)): i.stone(x,y,a,g,(178,164,142)); i.dot(x-.2,y-.2,a*.34,(214,202,180))
    for k in range(34): x,y=g.uniform(63,91),g.uniform(72,86); i.line([(x-.55,y-.25),(x-.2,y),(x,y-.12),(x+.2,y),(x+.55,y-.25)],(26,22,30),3.4)
    # the chimney: ledges in turn up the well, and the day at the top
    i.dot(87.5,64.6,3.5,(58,54,58),(30,28,32),3); i.dot(87.5,64.3,1.9,(226,238,246)); [i.poly(rect(87.5+2.7*math.cos(t),64.6+2.7*math.sin(t),1.5,1,t),(172,154,126),(74,62,50),2) for t in(.2,1.5,2.8,4.1,5.3)]
    # the landing: stone benches, a bell on a pole
    i.poly(rect(108,54.4,5,1.1,-.1),(170,160,146),(84,76,68),2); i.poly(rect(104.8,58.6,1.1,4,.1),(170,160,146),(84,76,68),2); i.line([(112,61),(112,57.6),(114,57.6)],wood,5); i.poly([(113.3,57.9),(114.7,57.9),(115,59.6),(113,59.6)],(206,166,72),(92,66,26),2)
    # Las cuestas' stones, with the one that holds them on the inner side
    [i.stone(x,y,a,g) for x,y,a in((138.6,41.4,1.5),(139.8,44.2,1.3),(137.6,43.8,1.2),(140.6,42.4,1.2))]; i.stone(135.6,43.6,1,g,(196,132,90))
    # the outlaws' store, and the boards they nailed up at the back
    [i.poly(rect(96.6+k*.72,105.4-k*.82,1.2,.8,.85),(150,106,64),dk,2) for k in range(-3,5)]; [(i.shade(rect(x,y,a,a,t),1),i.poly(rect(x,y,a,a,t),(158,112,66),dk,3),i.line([(x-a*.4,y-a*.4),(x+a*.4,y+a*.4)],dk,2)) for x,y,a,t in((105,107.4,1.8,.1),(107.4,107.2,1.6,-.2),(112.6,109.8,1.8,.3),(102.6,114.6,1.5,0),(104.6,115.4,1.7,.2))]; [i.dot(x,y,.8,(120,82,50),dk,3) for x,y in((110,107.4),(100.4,113),(112.8,112.2))]; i.dot(107.5,111.8,.5,(250,196,96),(90,60,30),2)
    [i.stone(x,y,g.uniform(.2,.6),g) for x,y in((g.uniform(4,147),g.uniform(6,124)) for _ in range(900)) if f[min(h-1,int(y*S)),min(w-1,int(x*S))]>.7 and np.hypot((x-70)/9,(y-88)/4.6)>1.25 and math.dist((x,y),(87.5,65))>5 and f[min(h-1,int(y*S)),min(w-1,int(x*S))]<2.2]
    m.paste((12,10,16),(0,0),i.s.resize((w,h),Image.LANCZOS).filter(ImageFilter.GaussianBlur(1.6)).point(lambda v:v*130//255)); t=i.i.resize((w,h),Image.LANCZOS); m.paste(t,(0,0),t)
    N=((92,11),(9.4,101),(133,37.5),(121.5,117),(97.5,87),(36,100.5),(118.6,107),(94.8,60),(103,50))
    sheet(m,'El monte de la cueva, por dentro',N,((77,3,'Al prado del Risco','mm'),(2,87,'A Rimewater','lm'),(149,49.6,'A Las cuestas','rm'),(121,126.6,'Al valle del río','mm')),(('La grieta','Un carro viejo con su cuerda, para volver a subir'),('La boca helada','Y el hogar de los pastores: encendido, no se cierra'),('Las piedras','Quitas la que las sujeta y caen todas'),('La boca del valle','Por aquí entran los bandidos'),('La sala grande','A oscuras, con una charca y murciélagos'),('El redil','Las marcas de los rebaños, una raya por año'),('El almacén de los bandidos','Con tablas al fondo: algo respira detrás'),('La chimenea','Repisas hasta la cima, y la luz del día'),('El descansillo','Nuevo: bancos de piedra y un cencerro colgado')),(),0,930).save(sys.argv[2],quality=88)
