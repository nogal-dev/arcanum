"""The chapel in the middle of the battlefield, from inside, and what three people left there: python tools/planos/batalla_capilla.py docs/zonas/batalla-capilla.jpg"""
import sys,os,math,random
ROOT=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,os.path.join(ROOT,'zonas'))
import batalla as B
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
from trazos import S,mix
F=lambda z:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',z); INK=(44,34,30); SOFT=(96,80,66); EDGE=(40,30,28)
TEN=((234,112,40),(74,150,214),(140,98,62),(196,226,206),(178,188,200),(104,160,62),(164,218,238),(250,214,84),(216,218,222),(224,182,104))
def inside(w=2000,h=980,out=(),blue=False,low=1.):                          # out: the stones that have gone dark; blue: the water holds them all; low: how tall the flame is
    r=random.Random(3); im=Image.new('RGB',(w,h),(176,166,146)); d=ImageDraw.Draw(im); cx=w//2
    for j in range(10):                                                    # the wall, in big pale blocks
        y=j*92-20; x=-r.uniform(0,160)
        while x<w: u=r.uniform(170,270); d.rectangle([x,y,x+u,y+92],fill=mix((196,186,164),(160,150,130),r.random()*.7),outline=(120,110,94),width=4); d.line([(x+6,y+6),(x+u-6,y+6)],fill=(216,208,188),width=4); x+=u
    d.rectangle([0,790,w,h],fill=(134,124,108)); d.line([0,790,w,790],fill=EDGE,width=7)
    for i in range(-9,10): d.line([(cx+i*120,790),(cx+i*250,h)],fill=(106,96,84),width=4)
    for y in(840,908): d.line([0,y,w,y],fill=(106,96,84),width=4)
    for s in(-1,1):                                                        # a slit at each side: the bare hollow, and a spell still going
        for k,x in enumerate((cx+s*640,cx+s*860)):
            q=[(x-52,620),(x-52,300),(x-46,246),(x-28,200),(x,168),(x+28,200),(x+46,246),(x+52,300),(x+52,620)]; m=Image.new('L',(w,h)); ImageDraw.Draw(m).polygon(q,fill=255); v=Image.new('RGB',(w,h)); e=ImageDraw.Draw(v)
            for y in range(160,520): e.line([x-60,y,x+60,y],fill=mix((34,40,84),(96,88,120),(y-160)/360))
            e.rectangle([x-60,500,x+60,630],fill=(84,80,92)); c=(TEN[0],TEN[6],TEN[7],TEN[5])[(s>0)*2+k]; e.ellipse([x-36,446,x+36,520],fill=c); v=ImageChops.screen(v,v.filter(ImageFilter.GaussianBlur(12))); im.paste(v,(0,0),m); d=ImageDraw.Draw(im); d.line(q+q[:1],fill=(224,216,196),width=20,joint='curve'); d.line(q+q[:1],fill=EDGE,width=6,joint='curve')
    lit=Image.new('RGB',(w,h)); le=ImageDraw.Draw(lit)
    for i,c in enumerate(TEN):                                             # ten stones in an arch over the flame, each lit while its spell is
        on=i not in out; c=(92,190,250) if blue else c if on else (62,58,62)
        a=math.pi*(1+(i+.5)/10); x,y=cx+390*math.cos(a),560+390*math.sin(a); d.ellipse([x-37,y-37,x+37,y+37],fill=(126,116,100),outline=EDGE,width=5); d.ellipse([x-26,y-26,x+26,y+26],fill=mix(c,(90,80,74),.12),outline=EDGE,width=4); on and le.ellipse([x-46,y-46,x+46,y+46],fill=mix(c,(0,0,0),.25)); d.ellipse([x-16,y-18,x-4,y-7],fill=mix(c,(255,255,255),.6 if on else .12))
    d.polygon([(cx-250,870),(cx-196,812),(cx+196,812),(cx+250,870)],fill=(28,22,30),outline=EDGE); d.line([(cx-190,820),(cx+190,820)],fill=(66,56,74),width=4)       # the black slab under it all
    d.rectangle([cx-150,640,cx+150,842],fill=(206,196,174),outline=EDGE,width=7); d.rectangle([cx+70,646,cx+146,838],fill=(168,156,136)); d.rectangle([cx-194,604,cx+194,654],fill=(224,216,196),outline=EDGE,width=7); d.line([(cx-186,614),(cx+186,614)],fill=(244,238,222),width=5)
    q=[(cx,690),(cx+26,742),(cx+22,782),(cx,800),(cx-22,782),(cx-26,742)]; d.polygon(q,fill=(170,158,138)); d.line(q+q[:1],fill=(120,108,92),width=6,joint='curve')
    pool=[(cx-96,604),(cx-84,584),(cx-50,578),(cx-44,520),(cx+40,520),(cx+48,574),(cx+78,580),(cx+104,604)]; d.polygon(pool+[(cx+100,640),(cx+88,612),(cx+60,668),(cx+46,612),(cx-38,612),(cx-54,700),(cx-70,612),(cx-88,634)],fill=(244,232,200)); d.line(pool,fill=EDGE,width=6,joint='curve')
    d.polygon([(cx-36,600),(cx-36,430),(cx-22,418),(cx+6,426),(cx+30,416),(cx+36,436),(cx+36,600)],fill=(246,236,208),outline=EDGE,width=6); d.polygon([(cx+12,596),(cx+12,430),(cx+32,426),(cx+32,596)],fill=(220,202,164)); d.line([(cx,424),(cx,402)],fill=(50,36,32),width=6)
    f=lambda k,c:d.polygon([(cx+x*k*(.5+.5*low),404+y*k*low) for x,y in((0,-118),(16,-74),(26,-40),(22,-12),(0,4),(-22,-12),(-26,-40),(-12,-78))],fill=c); f(1,(246,160,52)); f(.72,(255,214,104)); f(.42,(255,250,228))
    dk=ImageChops.multiply(im,Image.new('RGB',(w,h),(112,104,136))); g=Image.new('L',(w,h)); e=ImageDraw.Draw(g)
    for R,v in((820,70),(600,120),(420,180),(250,230),(130,255)): e.ellipse([cx-R,390-R*.82,cx+R,390+R*.82],fill=v)
    warm=ImageChops.multiply(im,Image.new('RGB',(w,h),(255,232,190))); im=Image.composite(warm,dk,g.point(lambda v:int(v*(.35+.65*low))).filter(ImageFilter.GaussianBlur(70))); im=ImageChops.screen(im,lit.filter(ImageFilter.GaussianBlur(24))); a=Image.new('RGB',(w,h)); ImageDraw.Draw(a).ellipse([cx-120,220,cx+120,460],fill=(150,98,36)); return ImageChops.screen(im,a.filter(ImageFilter.GaussianBlur(50)))
if __name__=='__main__':
    m=B.draw(); cut=lambda b,w,h:m.crop([int(v*S) for v in b]).resize((w,h),Image.LANCZOS)
    im=Image.new('RGB',(2080,1980),(251,245,228)); d=ImageDraw.Draw(im); d.text((40,24),'La capilla de la Vela',font=F(50),fill=INK); d.text((40,94),'Dentro: una vela que arde sola y diez piedras, cada una encendida mientras lo esté su hechizo',font=F(32),fill=INK); im.paste(inside(),(40,146)); d.rectangle([40,146,2040,1126],outline=(66,48,38),width=5)
    for i,(t,s,b) in enumerate((('En mitad del redondel','Baja, clara y cerrada al viento',(96,178,132,214)),('La mesa','Dos sillas, y un banquito para el tercero',(38,187,54,203)),('Las tumbas','Blancas, negras, y una con una llama',(32,206,56,230)))):
        x=40+i*680; d.text((x,1166),t,font=F(36),fill=INK); d.text((x,1214),s,font=F(28),fill=SOFT); im.paste(cut(b,640,640),(x,1264)); d.rectangle([x,1264,x+640,1904],outline=(66,48,38),width=5)
    im.save(sys.argv[1],quality=88); print(im.size)
