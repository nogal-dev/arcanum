# The double Aro, moving: python tools/planos/colegio_aro.py <day | fire> out.gif [frame out.png]
import sys,math
from PIL import Image,ImageDraw,ImageFont,ImageFilter
Z=2; W,H=720,540; TW=300; CX,GY=340,452; INK=(52,40,36); F=lambda z: ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z)
HC=178; OUT=(232,192,24); INN=(170,138,17)                       # the rings' middle over the ground; outer radius, inner radius, half their depth
def pr(x,y,z): s=900/(900-z); return ((CX+x*s)*Z,(GY-y*s+z*.2)*Z)
def back():
    im=Image.new('RGB',(W*Z,H*Z)); d=ImageDraw.Draw(im)
    for y in range(H*Z): t=min(1,y/(430*Z)); d.line([(0,y),(W*Z,y)],fill=tuple(int(a+(b-a)*t) for a,b in zip((112,158,202),(238,228,202))))
    for i in range(12): h=16+24*math.sin(i/11*math.pi); d.rectangle([(596+i*10)*Z,(418-h)*Z,(604+i*10)*Z,430*Z],fill=(172,180,188))
    d.polygon([(0,424*Z),(200*Z,414*Z),(480*Z,424*Z),(W*Z,418*Z),(W*Z,H*Z),(0,H*Z)],fill=(142,160,92))
    a,b=pr(0,0,0); d.ellipse([a-268*Z,b-54*Z,a+268*Z,b+66*Z],fill=(196,186,164),outline=(120,110,98),width=2*Z); d.ellipse([a-150*Z,b-26*Z,a+150*Z,b+36*Z],outline=(150,140,124),width=2*Z)
    for x,y in((40,440),(76,470),(20,500),(690,470),(660,510)):
        d.rectangle([(x-2)*Z,(y-14)*Z,(x+2)*Z,y*Z],fill=(98,72,50)); d.ellipse([(x-14)*Z,(y-42)*Z,(x+14)*Z,(y-10)*Z],fill=(84,116,64),outline=(42,62,38),width=Z)
    return im
def faces(ring,ang,col,n=56):
    R,r,e=ring; c,s=math.cos(ang),math.sin(ang); out=[]
    def pt(q,a,z): x,y=q*math.cos(a),HC+q*math.sin(a); return (x*c+z*s,y,-x*s+z*c)
    for i in range(n):
        a,b=2*math.pi*i/n,2*math.pi*(i+1)/n; m=(a+b)/2
        if HC+R*math.sin(m)<1: continue
        for k,(q,nm) in enumerate(((((R,a,e),(R,b,e),(r,b,e),(r,a,e)),(s,0,c)),(((R,a,-e),(R,b,-e),(r,b,-e),(r,a,-e)),(-s,0,-c)),(((R,a,e),(R,b,e),(R,b,-e),(R,a,-e)),(math.cos(m)*c,math.sin(m),-math.cos(m)*s)),(((r,a,e),(r,b,e),(r,b,-e),(r,a,-e)),(-math.cos(m)*c,-math.sin(m),math.cos(m)*s)))):
            p=[pt(*t) for t in q]; mid=[sum(t[j] for t in p)/4 for j in range(3)]; v=(-mid[0],200-mid[1],900-mid[2])
            if sum(v[j]*nm[j] for j in range(3))<=0: continue
            l=max(0,nm[0]*-.35+nm[1]*.62+nm[2]*.7); sh=.52+.5*l; out.append((mid[2],[pr(*t) for t in p],tuple(min(255,int(x*sh*(1 if i%2 else .96))) for x in col),k<2 and i%2==0,pr(*mid)))
    return out
def rings(d,ang,only=False):
    f=faces(INN,ang,(120,146,196)); f=f if only else f+faces(OUT,0,(232,222,200))
    for _,p,c,win,m in sorted(f,key=lambda t:t[0]):
        d.polygon(p,fill=c); d.line(p+[p[0]],fill=tuple(int(v*.6) for v in c),width=1)
        if win: d.ellipse([m[0]-3.4*Z,m[1]-4*Z,m[0]+3.4*Z,m[1]+4*Z],fill=(250,224,140),outline=INK)
def scene(bg,ang,ghost=0,glow=0,beam=0):
    im=bg.copy(); d=ImageDraw.Draw(im)
    a,b=pr(0,0,0); d.ellipse([a-34*Z,b-8*Z,a+34*Z,b+12*Z],fill=(110,120,150),outline=INK,width=Z)
    x,y=pr(0,HC+181,0); d.rectangle([x-9*Z,y-14*Z,x+9*Z,y+14*Z],fill=(196,168,96),outline=INK,width=Z)
    rings(d,ang)
    for k in range(1,ghost+1): g=im.copy(); rings(ImageDraw.Draw(g),ang-k*.42); im=Image.blend(im,g,.42)
    for sg in(-1,1):
        x,y=pr(sg*146,0,0); d=ImageDraw.Draw(im); d.polygon([(x-46*Z,y+8*Z),(x+46*Z,y+8*Z),(x+34*Z,y-34*Z),(x-34*Z,y-34*Z)],fill=(180,170,152),outline=INK); d.polygon([(x-10*Z,y+8*Z),(x-10*Z,y-10*Z),(x,y-20*Z),(x+10*Z,y-10*Z),(x+10*Z,y+8*Z)],fill=(70,48,38))
    for i,x in enumerate((-95,-70,60,84,205)): a,b=pr(x,0,40); d.polygon([(a-4*Z,b),(a+4*Z,b),(a+2*Z,b-10*Z),(a-2*Z,b-10*Z)],fill=((60,80,140),(140,70,52),(70,110,80))[i%3]); d.ellipse([a-2.6*Z,b-15*Z,a+2.6*Z,b-10*Z],fill=(232,196,160))
    if glow or beam:
        x,y=pr(0,HC,0); L=Image.new('L',im.size); e=ImageDraw.Draw(L); r=(12+92*glow)*Z; e.ellipse([x-r,y-r,x+r,y+r],fill=int(235*min(1,glow*1.3)))
        if beam: tx,ty=652*Z,404*Z; w=26*Z*beam; e.polygon([(x,y-w),(x,y+w),(tx,ty+w*.3),(tx,ty-w*.3)],fill=255); e.ellipse([tx-40*Z*beam,ty-22*Z*beam,tx+40*Z*beam,ty+22*Z*beam],fill=255)
        im=Image.blend(im,Image.new('RGB',im.size,(34,32,62)),.42*min(1,glow+beam)); im.paste((255,214,120),(0,0),L.filter(ImageFilter.GaussianBlur(16*Z))); im.paste((255,252,232),(0,0),L.filter(ImageFilter.GaussianBlur(4*Z)).point(lambda v:int(max(0,v-90)*1.5)))
    return im.resize((W,H),Image.BILINEAR)
def above(ang):
    im=Image.new('RGB',(TW*Z,H*Z),(142,160,92)); d=ImageDraw.Draw(im); x,y,k=TW/2,280,.56; d.ellipse([(x-138)*Z,(y-138)*Z,(x+138)*Z,(y+138)*Z],fill=(196,186,164),outline=(120,110,98),width=2*Z)
    for h in range(12): a=math.pi*2*h/12; q=lambda r:((x+r*math.cos(a))*Z,(y+r*math.sin(a))*Z); u=q(124); d.ellipse([u[0]-6*Z,u[1]-6*Z,u[0]+6*Z,u[1]+6*Z],fill=(240,234,216),outline=INK,width=Z)
    def bar(R,e,t,c): co,si=math.cos(t),math.sin(t); d.polygon([((x+(u*co-v*si)*k)*Z,(y+(u*si+v*co)*k)*Z) for u,v in((-R,-e),(R,-e),(R,e),(-R,e))],fill=c,outline=INK)
    bar(170,17,ang,(120,146,196)); bar(232,24,0,(232,222,200)); bar(26,30,0,(150,190,214))
    for sg in(-1,1): bx=x+sg*146*k; d.rectangle([(bx-22)*Z,(y-20)*Z,(bx+22)*Z,(y+20)*Z],fill=(180,170,152),outline=INK,width=Z)
    d.text((x*Z,36*Z),'desde arriba',font=F(19*Z),fill=INK,anchor='mm'); d.text((x*Z,470*Z),'el de dentro es la aguja\nde un reloj',font=F(17*Z),fill=INK,anchor='mm',align='center'); return im.resize((TW,H),Image.LANCZOS)
bg=back(); fr=[]
if sys.argv[1]=='day':
    n=60
    for i in range(n): a=math.pi*i/n; o=Image.new('RGB',(W+TW+8,H),(251,244,226)); o.paste(scene(bg,a),(0,0)); o.paste(above(a),(W+8,0)); fr.append(o)
    dur=80
else:
    a=.5; n=84
    for i in range(n):
        t=i/60; v=.05+.62*min(1,t)**2; a+=v if i<66 else .5*max(0,1-(i-66)/18)+.04; g=max(0,min(1,(i-18)/42)) if i<66 else max(0,1-(i-66)/12); b=0 if i<58 else min(1,(i-58)/2) if i<68 else max(0,1-(i-68)/7)
        fr.append(scene(bg,a,min(3,int(v*6)) if i<72 else 0,g**1.3,b))
    dur=66
if len(sys.argv)>3: k=[0,len(fr)//5,len(fr)*2//5,len(fr)*3//5,len(fr)*3//4,len(fr)-6]; w,h=fr[0].size; s=Image.new('RGB',(w*2,h*3)); [s.paste(fr[j],((i%2)*w,(i//2)*h)) for i,j in enumerate(k)]; s.save(sys.argv[3])
pal=fr[len(fr)*2//3].quantize(200,dither=0) if sys.argv[1]=='day' else Image.new('RGB',(W,H*3)); 
if sys.argv[1]!='day': [pal.paste(fr[j],(0,i*H)) for i,j in enumerate((0,45,62))]; pal=pal.quantize(240,dither=0)
q=[f.quantize(palette=pal,dither=Image.Dither.FLOYDSTEINBERG if sys.argv[1]!='day' else 0) for f in fr]; q[0].save(sys.argv[2],save_all=True,append_images=q[1:],duration=dur,loop=0,optimize=False); print(len(q),fr[0].size)
