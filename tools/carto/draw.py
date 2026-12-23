"""What our own stand-in pieces are drawn with, in the Cartographer's manner, everything straight from above: flat colours,
a thin dark line, a short soft shadow. Used by wire.py and kilns.py: each calls out(folder) first and done(sheet) at the end.
A piece's picture is measured in game units from its own middle, 3 px a unit; art.json keeps each one's [left, top].
"""
import json,math,os,random,sys
from PIL import Image,ImageDraw,ImageFilter,ImageChops

K=3; S=5; Z=K*S                       # pixels a unit in the file, and how much bigger it is drawn first
OUT=''; art={}; pics={}
INK=(24,20,24); STEEL=(143,148,160); PALE=(205,209,218); DIM=(98,102,114); IRON=(84,86,96)
WOOD=(150,103,56); WOODL=(176,125,72); WOODD=(104,69,37); BRASS=(217,164,65); BRASSL=(255,232,170); BRASSD=(138,96,34)

class Pic:
    def __init__(s,l,t,r,b): s.l,s.t=l,t; s.w,s.h=r-l,b-t; s.im=Image.new('RGBA',(int(s.w*Z),int(s.h*Z)),(0,0,0,0)); s.d=ImageDraw.Draw(s.im)
    def P(s,q): return [((x-s.l)*Z,(y-s.t)*Z) for x,y in q]
    def poly(s,q,c,line=0,ink=INK):
        p=s.P(q)
        if line: s.d.line(p+[p[0],p[1]],fill=ink,width=int(line*2*Z),joint='curve')
        s.d.polygon(p,fill=c)
    def line(s,q,c,w): s.d.line(s.P(q),fill=c,width=max(1,int(w*Z)),joint='curve')
    def cap(s,a,b,c,w,line=0,ink=INK):                       # a bar with round ends
        for ww,cc in (((w+line*2,ink),) if line else ())+((w,c),):
            s.line([a,b],cc,ww)
            for x,y in (a,b): s.dot(x,y,ww/2,cc)
    def dot(s,x,y,r,c,line=0,ink=INK):
        if line: s.dot(x,y,r+line,ink)
        s.d.ellipse([*s.P([(x-r,y-r)])[0],*s.P([(x+r,y+r)])[0]],fill=c)
    def oval(s,x,y,a,b,rot,c,line=0,ink=INK,n=60):
        co,si=math.cos(rot),math.sin(rot)
        f=lambda a,b:[(x+a*math.cos(t*math.tau/n)*co-b*math.sin(t*math.tau/n)*si, y+a*math.cos(t*math.tau/n)*si+b*math.sin(t*math.tau/n)*co) for t in range(n)]
        if line: s.poly(f(a+line,b+line),ink)
        s.poly(f(a,b),c)
    def rect(s,x,y,w,h,c,line=0,r=0,ink=INK):
        if line: s.rect(x-line,y-line,w+line*2,h+line*2,ink,0,r+line if r else 0)
        s.d.rounded_rectangle([*s.P([(x,y)])[0],*s.P([(x+w,y+h)])[0]],radius=int(r*Z),fill=c)
    def arc(s,x,y,r,a,b,c,w): s.line([(x+r*math.cos(a+(b-a)*i/40),y+r*math.sin(a+(b-a)*i/40)) for i in range(41)],c,w)
    def bolt(s,x,y,r=1.7): s.dot(x,y,r,(70,72,82),.7); s.dot(x-.25*r,y-.3*r,r*.62,(214,217,226))
    def planks(s,x,y,w,h,n,c,seed,along='x'):                # n boards, each with its own tone and a little grain
        R=random.Random(seed)
        for i in range(n):
            t=R.uniform(-9,9); cc=tuple(int(v+t) for v in c); g=tuple(int(v-20) for v in cc)
            if along=='x':
                yy=y+i*h/n; s.d.rectangle([*s.P([(x,yy)])[0],*s.P([(x+w,yy+h/n)])[0]],fill=cc)
                for _ in range(2):
                    gx=x+R.uniform(1,w*.5); gy=yy+R.uniform(.25,.75)*h/n; s.line([(gx,gy),(gx+R.uniform(.2,.45)*w,gy+R.uniform(-.4,.4))],g,.4)
                if i: s.line([(x,yy),(x+w,yy)],(70,46,26),.8)
            else:
                xx=x+i*w/n; s.d.rectangle([*s.P([(xx,y)])[0],*s.P([(xx+w/n,y+h)])[0]],fill=cc)
                for _ in range(7):
                    gx=xx+R.uniform(.2,.8)*w/n; gy=y+R.uniform(1,h*.8); s.line([(gx,gy),(gx+R.uniform(-.5,.5),min(y+h-1.5,gy+R.uniform(8,26)))],g,.45)
                if i: s.line([(xx,y),(xx,y+h)],(70,46,26),.9)
    def alpha(s,grow,blur,k):                                # its silhouette, softened
        a=s.im.getchannel('A')
        if grow: a=a.filter(ImageFilter.GaussianBlur(grow*Z/2)).point(lambda v:min(255,v*8))
        return a.filter(ImageFilter.GaussianBlur(blur*Z)).point(lambda v:int(v*k))
    def shade(s,dx=2.4,dy=3.4,blur=1.6,k=.42):              # put its own shadow under it
        o=Image.new('RGBA',s.im.size,(0,0,0,0)); sh=Image.new('RGBA',s.im.size,(8,8,12,0)); sh.putalpha(s.alpha(0,blur,k))
        o.paste(sh,(int(dx*Z),int(dy*Z)),sh); s.im=Image.alpha_composite(o,s.im); s.d=ImageDraw.Draw(s.im); return s
    def save(s,name):
        im=s.im.resize((round(s.w*K),round(s.h*K)),Image.LANCZOS); im.save(f'{OUT}/{name}.webp',quality=94,method=6); art[name]=[s.l,s.t]; pics[name]=im
    def soft(s,name,grow,blur,k,c):                          # only the silhouette, in one colour
        im=Image.new('RGBA',s.im.size,c+(0,)); im.putalpha(s.alpha(grow,blur,k)); im=im.resize((round(s.w*K),round(s.h*K)),Image.LANCZOS); im.save(f'{OUT}/{name}.webp',quality=90); art[name]=[s.l,s.t]; pics[name]=im

def out(folder):
    global OUT
    OUT=folder; os.makedirs(folder,exist_ok=True)
def done(ground=(118,117,110)):
    """Writes art.json; with a file name as argument, all of them together on one sheet."""
    json.dump(art,open(OUT+'/art.json','w'),separators=(',',':'))
    if len(sys.argv)>1:
        o=Image.new('RGB',(1720,1240),ground); x=y=h=0
        for n,im in pics.items():
            if x+im.width>o.width: x=0; y+=h; h=0
            o.paste(im,(x,y),im); x+=im.width+6; h=max(h,im.height+6)
        o.save(sys.argv[1])
    print(len(art),'pictures')
