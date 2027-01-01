# A first share-out of the College as a real school, over the continent's sheet: python tools/planos/zonas/colegio_reparto.py out.jpg (from the root).
# Only which part goes where, to talk it over; the zone's own plan (colegio.py) is drawn again once it is settled.
import sys,math,random
import numpy as np
from PIL import Image,ImageDraw,ImageFont
Image.MAX_IMAGE_PIXELS=None; random.seed(4)
OX,OY,S=1300,350,1.5; F=lambda z,b='b': ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',z)
im=Image.open('tools/planos/base/continente-junto.jpg').convert('RGB').crop((OX,OY,OX+1080,OY+740)); im=im.resize((round(1080*S),round(740*S)),Image.LANCZOS)
P=lambda x,y:((x-OX)*S,(y-OY)*S); q=2.4*S
# the new ground, east of the hill as far as the capital's middle
(x0,y0),(x1,y1)=map(lambda p:tuple(map(round,p)),(P(1870,434),P(2196,791))); w,h=x1-x0,y1-y0
n=np.random.default_rng(3).normal(size=(12,12)); n=np.asarray(Image.fromarray(((n+3)/6*255).clip(0,255).astype('uint8')).resize((w,h),Image.BICUBIC)).astype(float)/255-.5
im.paste(Image.fromarray(np.stack([146+n*34,162+n*22,96+n*26],-1).clip(0,255).astype('uint8')),(x0,y0)); d=ImageDraw.Draw(im)
def way(p,k):
    for c,e in(((150,118,78),.8),((190,160,112),0)):
        for a,b in zip(p,p[1:]): d.line([P(*a),P(*b)],fill=c,width=round((k+e)*q))
        for a in p: x,y=P(*a); r=(k+e)*q/2; d.ellipse([x-r,y-r,x+r,y+r],fill=c)
def house(x,y,a,b,t,c):
    X,Y=P(x,y); co,si=math.cos(t),math.sin(t); f=lambda u,v:(X+(u*co-v*si)*q,Y+(u*si+v*co)*q)
    d.polygon([f(-a/2,-b/2),f(a/2,-b/2),f(a/2,b/2),f(-a/2,b/2)],fill=c,outline=(58,38,32),width=2); d.line([f(-a/2,0),f(a/2,0)] if a>b else [f(0,-b/2),f(0,b/2)],fill=(58,38,32),width=2)
BLUE,RED,SL=(72,96,140),(150,84,58),(104,110,124)
way([(1790,737),(1850,722),(1925,712),(1978,716)],2.6); way([(1925,712),(1945,790),(1962,836),(1964,866)],3); way([(1925,712),(1925,640),(1925,560),(1925,506)],2); way([(1978,716),(2070,706),(2110,690)],2); way([(1978,716),(2030,640),(2060,580)],2); way([(1866,508),(1925,506),(2196,498)],2)
a,b=P(1925,712); d.rectangle([a-17*q,b-11*q,a+17*q,b+11*q],fill=(196,188,170),outline=(92,82,72),width=3); d.ellipse([a-4*q,b-4*q,a+4*q,b+4*q],fill=(92,142,176),outline=(58,96,124),width=3)
house(1925,678,36,7,0,BLUE); house(1876,712,7,24,0,BLUE); house(1974,712,7,24,0,BLUE); house(1900,748,14,6,0,BLUE); house(1954,748,12,6,0,RED)      # round the great court
X_,Y_=P(1880,616); d.ellipse([X_-13*q,Y_-13*q,X_+13*q,Y_+13*q],fill=SL,outline=(58,38,32),width=3); d.ellipse([X_-7*q,Y_-7*q,X_+7*q,Y_+7*q],fill=(150,176,190),outline=(58,38,32),width=2)
for i in range(4): house(2010+i*32,600-i*10,11,18,.1*i-.1,RED if i%2 else BLUE)
for i,c in enumerate(((226,96,48),(84,140,206),(128,94,60),(214,226,226),(150,156,168),(92,160,74),(190,226,236),(236,206,76),(196,220,212),(222,190,120))):
    x,y=P(2068+i%5*25,682+i//5*32); d.ellipse([x-4.4*q,y-4.4*q,x+4.4*q,y+4.4*q],fill=(170,158,134),outline=(92,82,72),width=2); d.ellipse([x-3*q,y-3*q,x+3*q,y+3*q],fill=c)
for i in range(3): house(1965+i*34,470,11,7,0,(150,196,176))
for i in range(5): x=1938+i*7; house(1956+i*7+(16 if i%2 else -14),772+i*13,8,5.4,.9,(RED,BLUE,(150,110,66))[i%3])
for i in range(46):
    x,y=random.gauss(2150,22),random.gauss(560,26)
    if 2100<x<2190 and y>510 and not(x<2130 and y<620): X_,Y_=P(x,y); r=random.uniform(1.7,2.7)*q; d.ellipse([X_-r,Y_-r,X_+r,Y_+r],fill=random.choice([(74,104,58),(86,116,62),(66,96,56)]),outline=(42,62,38))
# its edge, as in the owner's picture but squared
E=[P(*p) for p in((1342,402),(2196,402),(2196,793),(1870,793),(1870,965),(1342,965),(1342,402))]; d.line(E,fill=(60,200,40),width=8,joint='curve')
N=[('La torre','arriba del todo: los maestros y el cónclave',1712,690),('El patio grande','aulas a los tres lados',1925,742),('La biblioteca','redonda, entre la torre y las aulas',1838,602),('El comedor','la mesa de todos',1990,764),('Las residencias','para quien viene de lejos',2050,628),('Los campos de práctica','uno por elemento, lejos de los tejados',2118,742),('Los invernaderos','plantas para las clases',2000,445),('La calle de los alumnos','baja hasta el puente de la ciudad',1930,815),('El bosque y el prado de los fallos','lo salvaje sigue al oeste',1560,705),('El puerto','llegan alumnos de todo el continente',1690,520)]
for i,(_,_,x,y) in enumerate(N): X_,Y_=P(x,y); d.ellipse([X_-23,Y_-23,X_+23,Y_+23],fill=(158,34,34),outline=(255,248,232),width=4); d.text((X_,Y_),str(i+1),font=F(27),fill='white',anchor='mm')
o=Image.new('RGB',(im.width+80,im.height+130+5*86+20),(251,244,226)); o.paste(im,(40,100)); d=ImageDraw.Draw(o); ink=(48,36,34); d.text((40,18),'El Colegio, de colegio de verdad: tamaño y reparto',font=F(50),fill=ink)
for i,(t,s,_,_) in enumerate(N):
    x=44+(i//5)*830; y=im.height+130+i%5*86; d.ellipse([x,y,x+52,y+52],fill=(158,34,34)); d.text((x+26,y+26),str(i+1),font=F(29),fill='white',anchor='mm'); d.text((x+70,y-6),t,font=F(33),fill=ink); d.text((x+70,y+34),s,font=F(28,''),fill=(92,74,64))
o.save(sys.argv[1],quality=90); print(o.size)
