"""What the sheets of spells are drawn with, one card for each element (docs/barreras.png, armaduras.png...): you are violet, they are red."""
import math,random
from PIL import Image,ImageDraw,ImageFont
K=3; CW,CH=358,288; BG,CARD,HEAD=(33,35,42),(47,49,58),(59,62,74); CREAM,TEXT,GREEN,LILAC=(250,236,208),(214,212,206),(164,240,176),(196,160,255)
COL={'Fuego':(245,140,56),'Agua':(74,146,224),'Tierra':(150,112,72),'Viento':(160,224,206),'Rayo':(250,222,84),'Acero':(196,202,216),'Planta':(124,200,98),'Hielo':(140,212,246),'Arena':(226,184,104),'Vapor':(226,230,236),'Luz':(255,236,150),'Oscuridad':(180,136,240)}
ME,FOE,HIT,SHOT,ICE=(104,72,196),(206,64,54),(255,255,255),(255,140,120),(196,236,255)
def F(n,b=False): return ImageFont.truetype('C:/Windows/Fonts/'+('segoeuib.ttf' if b else 'segoeui.ttf'),int(n*K))
class Card:
    def __init__(s,c=CARD): s.im=Image.new('RGBA',(CW*K,CH*K),c+(255,))
    def _on(s,f):                                                           # everything may be see-through
        t=Image.new('RGBA',s.im.size,(0,0,0,0)); f(ImageDraw.Draw(t)); s.im=Image.alpha_composite(s.im,t)
    def p(s,q): return [(x*K,y*K) for x,y in q]
    def circ(s,x,y,r,c=None,o=None,w=2): s._on(lambda d:d.ellipse(s.p([(x-r,y-r),(x+r,y+r)]),fill=c,outline=o,width=int(w*K)))
    def oval(s,x,y,a,b,c=None,o=None,w=2): s._on(lambda d:d.ellipse(s.p([(x-a,y-b),(x+a,y+b)]),fill=c,outline=o,width=int(w*K)))
    def poly(s,q,c=None,o=None,w=2): s._on(lambda d:((d.polygon(s.p(q),fill=c) if c else None),(d.line(s.p(q+q[:2]),fill=o,width=int(w*K),joint='curve') if o else None)))
    def line(s,q,c=HIT,w=2.5): s._on(lambda d:(d.line(s.p(q),fill=c,width=int(w*K),joint='curve'),[d.ellipse(s.p([(x-w/2,y-w/2),(x+w/2,y+w/2)]),fill=c) for x,y in(q if w>8 else(q[0],q[-1]))]))
    def curve(s,a,b,c,n=24): return [((1-t)**2*a[0]+2*t*(1-t)*b[0]+t*t*c[0],(1-t)**2*a[1]+2*t*(1-t)*b[1]+t*t*c[1]) for t in(i/n for i in range(n+1))]
    def arrow(s,q,c=HIT,w=2.5,h=8):
        s.line(q,c,w); (a,b),(x,y)=q[-2],q[-1]; t=math.atan2(y-b,x-a); s.line([(x-h*math.cos(t-.6),y-h*math.sin(t-.6)),(x,y),(x-h*math.cos(t+.6),y-h*math.sin(t+.6))],c,w)
    def dash(s,q,c,w=2.5): [s.line(q[i:i+3],c,w) for i in range(0,len(q)-2,5)]
    def me(s,x,y,ghost=False): a=90 if ghost else 255; s.circ(x,y,14.5,ME+(a,),HIT+(a,),2.6); s.circ(x,y,5.5,(232,222,255,a))
    def foe(s,x,y): s.circ(x,y,13,FOE,(26,22,24),2.6)
    def pow(s,x,y,r=19,c=HIT,n=8,l=7): [s.line([(x+r*math.cos(a),y+r*math.sin(a)),(x+(r+l)*math.cos(a),y+(r+l)*math.sin(a))],c,2.4) for a in(i*6.2832/n+.2 for i in range(n))]
    def star(s,x,y,a,b,n,c,o=None): s.poly([(x+(a if i%2 else b)*math.cos(i*math.pi/n),y+(a if i%2 else b)*math.sin(i*math.pi/n)) for i in range(2*n)],c,o,1.6)
    def flame(s,x,y,k=1): s.poly([(x-7*k,y),(x-8*k,y-8*k),(x-3*k,y-15*k),(x,y-25*k),(x+5*k,y-14*k),(x+8*k,y-7*k),(x+6*k,y)],(245,130,50)); s.poly([(x-3.5*k,y),(x-3*k,y-7*k),(x,y-13*k),(x+3.5*k,y-6*k),(x+3*k,y)],(255,226,140))
    def txt(s,x,y,t,n=15,c=TEXT,b=False,a='la'): s._on(lambda d:d.text((x*K,y*K),t,font=F(n,b),fill=c,anchor=a))
    def said(s,y,t,w=318,c=TEXT,n=15.5):
        l='' ; d=ImageDraw.Draw(s.im)
        for k in t.split()+[None]:
            if k is None or d.textlength((l+' '+k).strip(),font=F(n))>w*K: s.txt(16,y,l,n,c); y+=23; l=k or ''
            else: l=(l+' '+k).strip()
def element(name,what,one,two,left,right,tags=('Normal:','Perfecta:')):
    c=Card(); c.txt(16,13,name,18,COL[name],True); c.txt(CW-16,16,what,15,CREAM,True,'ra'); c.line([(154,56),(154,190)],(82,84,94),1.5); left(c); right(c)
    for y,t,k,b in((208,tags[0],GREEN,one),(235,tags[1],LILAC,two)): c.txt(16,y,t,15,k,True); c.txt(16+ImageDraw.Draw(c.im).textlength(t+' ',font=F(15,True))/K,y,b,15)
    for t,k in((tags[0]+one,0),(tags[1]+two,0)): assert ImageDraw.Draw(c.im).textlength(t,font=F(15.4))/K<CW-30,t
    return c
def sheet(rows,out):                                                        # rows: a title, or three cards
    h=sum(62 if isinstance(r,str) else CH+12 for r in rows)+10; im=Image.new('RGB',(1110*K,h*K),BG); d=ImageDraw.Draw(im); y=0; m=Image.new('L',(CW*K,CH*K)); ImageDraw.Draw(m).rounded_rectangle([0,0,CW*K-1,CH*K-1],10*K,fill=255)
    for r in rows:
        if isinstance(r,str): d.text((22*K,(y+18)*K),r,font=F(21,True),fill=CREAM); y+=62
        else: [im.paste(c.im.convert('RGB'),((6+i*370)*K,y*K),m) for i,c in enumerate(r)]; y+=CH+12
    im=im.resize((im.width*2//K,im.height*2//K),Image.LANCZOS); im.save(out); print(im.size)
