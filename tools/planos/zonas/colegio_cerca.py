# Four places round the Aro, from close: python tools/planos/zonas/colegio_cerca.py out.jpg (from the root). It cuts them out of colegio.py's plan and capital.py's.
import sys,os,subprocess,tempfile
from PIL import Image,ImageDraw,ImageFont
F=lambda n,b='b': ImageFont.truetype(f'C:/Windows/Fonts/segoeui{b}.ttf',n); q=16; tmp=tempfile.gettempdir(); here='tools/planos/zonas/'
a,b=os.path.join(tmp,'cerca1.png'),os.path.join(tmp,'cerca2.png')
R=[subprocess.Popen([sys.executable,here+'colegio.py',a],env={**os.environ,'CLEAN':'1','FULL':'1'}),subprocess.Popen([sys.executable,here+'capital.py',b,'whole'])]
assert not any(p.wait() for p in R)
im=Image.open(a).convert('RGB'); c=Image.open(b).convert('RGB').crop((0,0,136*8,72*8)).resize((136*q,72*q),Image.LANCZOS); im.paste(c,(220*q,163*q)); os.remove(a); os.remove(b)
C=[('El pueblo de los alumnos',(181,143,92,69),[('La plaza',250,184),('La posada',241.4,178.4),('El puente de la capital',263,197),('El paseo al Colegio',231,148)]),
   ('El puerto',(88,14,92,69),[('La taberna',146,57.4),('La lonja',130.6,60),('El que hace barcas',106.6,50.8),('El faro',158,24),('Sube al Colegio',176,42.5)]),
   ('La rueda',(272,61,83,72),[('La plaza',319,97),('Los diez patios',319,78),('Las gradas',319,67),('Los dos pasillos',300,97)]),
   ('El jardín de Alquimia',(176,124,56,42),[('El invernadero',195.5,145.6),('Los bancales',198,155),('Las calderas',210,143.4),('El paseo',227,148)]),
   ('La casa de los posos',(80,118,82,69),[('El fondo queda debajo',112,150),('Una pila por elemento',112,135),('Los carros de restos',129,165),('Quien la cuida',96,133)])]
PW,G,INK=1240,40,(48,36,34); H=[round(PW*b[3]/b[2]) for _,b,_ in C]; LEG=lambda n:((n+1)//2)*62+30
rowh=[max(H[i]+LEG(len(C[i][2])) for i in r)+74 for r in((0,1),(2,3),(4,))]; o=Image.new('RGB',(PW*2+G*3,110+sum(rowh)+20),(251,244,226)); d=ImageDraw.Draw(o); d.text((G,16),'Alrededor del Aro, de cerca',font=F(60),fill=INK)
for i,(t,(x,y,w,h),N) in enumerate(C):
    X,Y=G+i%2*(PW+G),110+sum(rowh[:i//2]); d.text((X,Y),t,font=F(46),fill=INK); Y+=66; o.paste(im.crop((x*q,y*q,(x+w)*q,(y+h)*q)).resize((PW,H[i]),Image.LANCZOS),(X,Y)); d.rectangle([X-3,Y-3,X+PW+2,Y+H[i]+2],outline=(90,72,58),width=5)
    for j,(s,u,v) in enumerate(N):
        for A,B in((X+(u-x)*PW/w,Y+(v-y)*PW/w),(X+26+j%2*610,Y+H[i]+42+j//2*62)): d.ellipse([A-24,B-24,A+24,B+24],fill=(158,34,34),outline=(255,248,232),width=4); d.text((A,B),str(j+1),font=F(30),fill='white',anchor='mm')
        d.text((A+38,B),s,font=F(36,''),fill=INK,anchor='lm')
o.save(sys.argv[1],quality=88); print(o.size)
