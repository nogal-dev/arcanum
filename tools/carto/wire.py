"""The wire house's own things (v0.106), drawn by code in the Cartographer's manner, everything straight from above:
flat colours, a thin dark line, a short soft shadow. Writes godot/assets/wire/*.webp and art.json (each picture's place,
[left, top] from the thing's own middle, in game units; 3 px a unit).

  python tools/carto/wire.py [sheet.png]        the second one, to look at them all together
"""
import json,math,os,random,sys
from PIL import Image,ImageDraw,ImageFilter,ImageChops

K=3; S=5; Z=K*S                       # pixels a unit in the file, and how much bigger it is drawn first
OUT='godot/assets/wire'; art={}; pics={}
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

random.seed(4)
H=22                                                          # half a cart
MOUTH=(12.6,9.0,5.8); THROAT=(9.6,5.4,2.4); PLATE=9.0; TOP=20.0   # as in Wireworks

# ---- the boards, their rail and its two stops (from the corner of WireData.BOARDS)
bw,bh=1.2*48,3.45*48; p=Pic(-6,-8,bw+10,bh+16)
DECK=(122,95,66)
for i,(a,b) in enumerate(((-2.5,3),(3,-3),(-1,5))):                          # three loose boards laid on the floor, no two cut alike
    x=bw*i/3+.8; w=bw/3-1.6; y0=a; y1=bh+b
    p.rect(x,y0,w,y1-y0,DECK,.9,.7,(44,34,28)); p.planks(x,y0,w,y1-y0,1,DECK,21+i,'y')
    for y in (y0+4.6,y1-4.6): p.dot(x+w*.5-(4 if i==2 else 0),y,1.1,(58,46,38))
R=random.Random(9)
for _ in range(30):                                                          # (scuffed where so many have stood)
    x,y=R.gauss(bw*.32,8),R.gauss(bh*.55,24); a=R.uniform(-.5,.5)
    if 3<x<bw*.6 and 6<y<bh-8: p.line([(x,y),(x+4.5*math.cos(a),y+4.5*math.sin(a))],(92,71,50),.7)
rx=(98.72-97.75)*48; y0=(88.75-88.3)*48-16; y1=(91.4-88.3)*48+16
p.cap((rx,y0),(rx,y1),(116,121,134),2.6,1.2); p.line([(rx-.6,y0),(rx-.6,y1)],(190,194,206),.7)
for y in (y0,y1): p.rect(rx-6,y-4,12,8,IRON,1.2,1.2); p.bolt(rx-3,y,1.2); p.bolt(rx+3,y,1.2)
p.shade().save('boards')

# ---- the ring: a slider on the rail, and the hoop that stands on it. A lance passes between the two pictures
p=Pic(-16,-28,18,30); p.rect(-7.5,-19,15,38,(110,114,127),1.3,2.2); p.line([(-6,-17.6),(6,-17.6)],(176,180,192),.8)
p.rect(-7.5,-6,15,12,(66,68,78),0); 
for y in (-14.6,14.6):
    for x in (-4.6,4.6): p.bolt(x,y,1.1)
p.shade().save('slider')
def tube(p,x,w,h):                                            # (a tube lying along the string: its light runs along it)
    p.rect(x,-h,w,2*h,BRASS,1.3,1.2)
    for a,b,c in ((-1,-.78,(150,106,40)),(-.78,-.5,(190,140,54)),(-.5,-.2,(240,200,104)),(-.4,-.3,(255,240,196)),(.3,.6,(190,140,54)),(.6,1,(142,99,36))): p.rect(x+.2,a*h,w-.4,(b-a)*h,c)
def lip(p,x0,x1,h,s):                                         # an end cut on the slant, so that from above you see into it
    n=30; edge=[(x1+(x0-x1)*math.cos(t*math.pi/2/n)**.8 if t<n else x1,h*math.sin(t*math.pi/2/n)) for t in range(n+1)]
    q=[(x,-y) for x,y in reversed(edge)]+edge
    out=[(x1+s*3.4*math.cos(t*math.pi/2/n),h*math.sin(t*math.pi/2/n)) for t in range(n,-n-1,-1)]                 # (its lower lip, that comes out further)
    p.poly(q+out,(52,36,18),1.3); g=[(x0+(x-x0)*.7+s*2.2,y*.66) for x,y in q+out]; p.poly(g,(24,17,12)); p.line(out,BRASSD,1.5); p.line(q,BRASSL,1.7); p.line([(x-s*1.2,y) for x,y in q],INK,.7)
p=Pic(-24,-22,30,26); tube(p,-13,30,12.5); lip(p,8,17,12.5,1); lip(p,-7,-13,12.5,-1)
for x in (-4,3): p.rect(x-1.6,-14.2,3.2,28.4,(170,120,44),1.1,1.2); p.rect(x-1.4,-6.6,2.8,3.4,(255,232,170))
for y in (-14.6,14.6): p.rect(-6.5,y-2.2,12.4,4.4,IRON,1.1,1); p.bolt(-3.6,y,1); p.bolt(3,y,1)
p.shade(1.5,2,1.1,.4).save('hoop')

# ---- the carts: a bed on wheels or bolted down, and over it two steel cheeks with their plate
def wheel(p,x,y):                                             # an iron tyre from above, with its tread
    p.rect(x-6.4,y-3,12.8,6,(58,56,60),1.2,1.6); p.line([(x-5.4,y-1),(x+5.4,y-1)],(118,116,122),1.4)
    for k in (-3.6,-1.2,1.2,3.6): p.line([(x+k,y-2.8),(x+k,y+2.8)],(38,36,40),.7)
p=Pic(-10,-10,10,10); wheel(p,0,0); p.save('wheel')
def bed(bolted,wheels=False):
    p=Pic(-44,-44,44,44)
    for s in (-1,1):
        for v in (-1,1):
            if bolted: x,y=s*14,v*25; p.rect(x-7,y-6,14,12,(106,110,122),1.3,1.4); p.bolt(x,y+v*1.4,2.3)
            elif wheels: wheel(p,s*13,v*23.4)
    p.rect(-H,-H,2*H,2*H,WOOD,1.4,1.6); p.planks(-H+.7,-H+.7,2*H-1.4,2*H-1.4,4,WOOD,5+bolted)
    for x in (-H+2.4,H-2.4): p.rect(x-1.7,-H+.6,3.4,2*H-1.2,WOODL,.5,.5,(70,46,26))
    return p
for name,b in (('bed',False),('bolted',True)):
    p=bed(b); p.save(name)
    if not b: p=bed(b,True); p.soft('cart-shadow',0,1.7,.45,(8,8,12))
    p.soft('glow' if not b else 'glow-bolted',6,4.2,.8,(255,206,96))
for z in range(3):
    m,t=MOUTH[z],THROAT[z]
    p=Pic(-26,-26,28,28)
    q=[(-H+.6,-m-.6),(-H+2.6,-m-.6),(PLATE,-t-.6),(H-.6,-t-.6),(H-.6,t+.6),(PLATE,t+.6),(-H+2.6,m+.6),(-H+.6,m+.6)]
    p.poly(q,(82,58,37))                                      # the way through: the cart's own boards, in the shade of the cheeks, open at both ends
    for y in (-H/2+.2,0,H/2-.2): 
        if abs(y)<t: p.line([(-H+1,y),(H-1,y)],(46,32,22),.8)
    dk=Image.new('RGBA',p.im.size,(16,12,14,0)); m1=Image.new('L',p.im.size,0); d1=ImageDraw.Draw(m1)
    d1.polygon(p.P([(-H+.6,-m-.6),(-H+2.6,-m-.6),(PLATE,-t-.6),(H-.6,-t-.6),(H-.6,-t+2.6),(PLATE,-t+2.6),(-H+.6,-m+5)]),fill=200); d1.rectangle([*p.P([(PLATE-9,-t)])[0],*p.P([(H-.6,t)])[0]],fill=90)
    dk.putalpha(ImageChops.multiply(m1.filter(ImageFilter.GaussianBlur(3*Z)),p.im.getchannel('A'))); p.im=Image.alpha_composite(p.im,dk)
    p.save(f'way{z}')
    for open_ in (False,True):
        p=Pic(-26,-26,28,28)
        for s in (-1,1):
            q=[(-H+2.6,s*m),(PLATE,s*t),(H-2.6,s*t),(H-2.6,s*TOP),(-H+2.6,s*TOP)]
            p.poly(q,STEEL if s<0 else (128,133,146),1.3)
            p.line([(-H+3.2,s*(TOP-.7)),(H-3.2,s*(TOP-.7))],PALE if s<0 else (92,96,108),.9)
            lip=[(-H+3,s*(m+1.3)),(PLATE,s*(t+1.3)),(H-3,s*(t+1.3))]; p.line(lip,(92,96,108) if s<0 else PALE,1.5)
            for x in (-H+7,H-5.4): 
                if s>0 or x>0: p.bolt(x,s*max(12.5,((m if x<0 else t)+TOP)/2+.6),1.5)
        for k in range(z+1): p.rect(-15.6+k*6.4,-18,3.6,4.3,(244,196,88),.9,.6)                                  # one bar, two, three
        cast=Image.new('L',p.im.size,0); cd=ImageDraw.Draw(cast); g=(3.5,2.6,1.75)[z]      # (the plate stands: its shadow falls on the way through and on the cheek)
        for a,b in (((-18,18),) if not open_ else ((-18,-g),(g,18))): cd.polygon(p.P([(PLATE,a),(PLATE+1.6,a),(PLATE+5.4,a+5),(PLATE+5.4,b+4),(PLATE,b)]),fill=130)
        dark=Image.new('RGBA',p.im.size,(10,9,14,0)); body=Image.new('L',p.im.size,0); bd=ImageDraw.Draw(body); bd.rectangle([*p.P([(-H,-H)])[0],*p.P([(H-1,H-1)])[0]],fill=255)
        if open_: bd.polygon(p.P([(-H,-m),(PLATE,-t),(H+2,-t),(H+2,t),(PLATE,t),(-H,m)]),fill=0)      # (what goes through the hole passes over it)
        dark.putalpha(ImageChops.multiply(cast.filter(ImageFilter.GaussianBlur(1.1*Z)),body)); p.im=Image.alpha_composite(p.im,dark); p.d=ImageDraw.Draw(p.im)
        for a,b in (((-18,18),) if not open_ else ((-18,-g),(g,18))):
            p.rect(PLATE-1.5,a,3,b-a,(178,183,195),1.1,.3); p.line([(PLATE-.8,a+.5),(PLATE-.8,b-.5)],(240,242,248),.9)
        p.save(f'funnel{z}'+('-open' if open_ else ''))
# the sight on top of a plate: a little brass bar that lies along the string when the plate is well placed
p=Pic(-12,-6,12,6); p.cap((-4,0),(4,0),(150,112,48),1.8,1); p.line([(-3.6,-.4),(3.6,-.4)],(196,152,78),.7); p.save('sight')
p=Pic(-20,-16,20,16); p.cap((-4,0),(4,0),(255,226,122),2.2,1,(90,60,16)); p.line([(-3.8,-.4),(3.8,-.4)],(255,250,222),1); a=p.im.copy(); gl=Image.new('RGBA',p.im.size,(255,206,96,0)); gl.putalpha(p.alpha(3,2.6,.75)); p.im=Image.alpha_composite(gl,a); p.save('sight-lit')

# ---- the trestle that holds the bead, and the bead itself
def trestle(L):                                               # half as long as L; its arm holds the bead at the left
    p=Pic(-38,-38,38,38)
    for s in (-1,1):
        for v in (-1,1): p.cap((2,s*(L-5)),(2+v*12,s*(L+2)),WOODD,5,1.3)
    p.rect(-4.5,-L,13,2*L,WOOD,1.4,1.2); p.planks(-4,.5-L,12,2*L-1,1,WOODL,8,'y'); p.line([(-3.4,1-L),(7.4,1-L)],(206,160,104),.8)
    for y in (5-L,L-5): p.rect(-4.5,y-1.6,13,3.2,IRON,.8); p.bolt(2,y,1)
    p.cap((-17,0),(2,0),(122,126,138),2.6,1.2); p.line([(-16,-.5),(1,-.5)],(196,200,210),.7); p.bolt(2,0,2.6); return p
trestle(24).shade().save('trestle')
p=Pic(-24,-56,24,12)                                          # (one that stands beyond the bead: its rod comes out of its end)
for y in (-46,-24):
    for v in (-1,1): p.cap((0,y),(v*12,y+(-6 if y<-40 else 5)),WOODD,5,1.3)
p.rect(-5.5,-50,11,30,WOOD,1.4,1.2); p.planks(-5,-49.5,10,29,1,WOODL,8,'y'); p.line([(-4.4,-49),(4.4,-49)],(206,160,104),.8)
for y in (-45,-25): p.rect(-5.5,y-1.6,11,3.2,IRON,.8); p.bolt(0,y,1)
p.cap((0,-32),(0,0),(122,126,138),2.6,1.2); p.line([(-.5,-31),(-.5,-1)],(196,200,210),.7); p.bolt(0,-32,2.4); p.shade().save('trestle-up')
p=Pic(-12,-12,14,14); p.dot(0,0,5.6,BRASS,1.4); p.dot(-.7,-.8,4.1,(233,184,88)); p.dot(-1.8,-2,1.7,(255,243,208)); p.shade(1.5,2,1,.4).save('bead')

# ---- over the canal: the bracket on the wall, the post on the other bank, the pulley and the basket
p=Pic(-14,-12,16,16); p.rect(-9,-5.5,18,11,(106,110,122),1.4,1.6); p.bolt(-6,0,1.4); p.bolt(6,0,1.4); p.dot(0,0,4,BRASS,1.3); p.dot(-1,-1.1,1.4,BRASSL); p.shade(1.4,2,1,.4).save('bracket')
p=Pic(-20,-20,34,44); p.dot(0,0,13,(118,120,128),1.4); p.arc(0,0,11.6,2.6,5.2,(168,171,180),1.1); p.dot(0,0,8.6,(158,110,62),1.2)
for r in (6.4,4,1.8): p.arc(0,0,r,0,math.tau,(116,78,42),.7)
for a in (.8,2.4,3.9,5.5): p.bolt(10.8*math.cos(a),10.8*math.sin(a),1.1)
p.dot(0,0,3.9,BRASS,1.2); p.dot(-1,-1.1,1.4,BRASSL)
long=Image.new('L',p.im.size,0); ld=ImageDraw.Draw(long); q=p.P([(0,0),(20,29)]); ld.line(q,fill=120,width=int(13*Z))
for x,y in q: ld.ellipse([x-6.5*Z,y-6.5*Z,x+6.5*Z,y+6.5*Z],fill=120)
sh=Image.new('RGBA',p.im.size,(8,8,12,0)); sh.putalpha(long.filter(ImageFilter.GaussianBlur(1.5*Z))); p.im=Image.alpha_composite(sh,p.im); p.save('post')      # (as tall as the wire: its shadow ends where the wire's does)
p=Pic(-26,-26,26,26); p.dot(0,0,18.5,(170,118,62),1.4)
for i in range(30):                                                          # (the plait of its rim)
    a=i*math.tau/30; b=a+.17; p.line([(14.4*math.cos(a),14.4*math.sin(a)),(18*math.cos(b),18*math.sin(b))],(214,166,100) if i%2 else (128,84,42),1.7)
p.dot(0,0,14,(74,49,28),.8); p.dot(.6,.9,13,(92,63,36))
p.poly([(-13,3),(-7,-6),(3,-12),(12,-6),(12.6,3),(7,11),(-5,12.4)],(231,223,205),.8,(120,108,92)); p.line([(4,-10),(7,-3),(12,1)],(198,188,166),.7); p.line([(-10,4),(-6,8),(-5,11)],(198,188,166),.7)
def at(a,r): return r*math.cos(math.radians(a)),r*math.sin(math.radians(a))
x,y=at(245,8.4); p.dot(x,y,5.4,(196,134,66),1); p.dot(x-.5,y-.6,4.3,(224,168,96)); p.line([(x-2.8,y-2),(x+2.6,y+2)],(250,226,176),1); p.line([(x-2.2,y+2.4),(x+2.2,y-2.8)],(250,226,176),1)      # a round loaf
x,y=at(338,8.8); p.dot(x,y,4.6,(200,52,44),1); p.dot(x-1.2,y-1.4,1.5,(246,156,138)); p.line([(x,y),(x+1.2,y-2.2)],(84,54,30),.9); p.oval(x+2.6,y-2.6,2,1,-.5,(104,150,64),.5)              # an apple
x,y=at(65,8.8); p.poly([(x-4.4,y-3),(x+4.4,y-1.6),(x-1.6,y+4.6)],(244,204,92),1,(120,84,24)); p.dot(x-1.6,y+.4,.9,(206,158,56)); p.dot(x+1,y-.8,.6,(206,158,56))                         # cheese
x,y=at(158,8.6); p.cap((x-1.6,y-3.4),(x+1.6,y+3.4),(158,74,56),4.6,1); p.cap((x-2.2,y-2.6),(x+.6,y+3),(206,118,92),1)                                                                      # a sausage
p.save('basket'); p.soft('basket-shadow',0,1.9,.42,(8,8,12))
p=Pic(-24,-24,24,24); p.cap((-18,0),(18,0),(150,102,56),2.6,1.1); p.line([(-17,-.5),(17,-.5)],(196,146,90),.7)
for s in (-1,1): p.dot(s*18,0,2,(110,72,38),.9)
p.save('handle')
p=Pic(-10,-10,10,10); p.rect(-6,-3.2,12,6.4,(122,126,138),1.2,2.6); p.line([(-4.6,-1.9),(4.6,-1.9)],(196,200,210),.8); p.dot(-3,0,1.2,(70,72,82)); p.dot(3,0,1.2,(70,72,82)); p.save('pulley')

json.dump(art,open(OUT+'/art.json','w'),separators=(',',':'))
if len(sys.argv)>1:
    o=Image.new('RGB',(1720,1240),(118,117,110)); x=y=h=0
    for n,im in pics.items():
        if x+im.width>o.width: x=0; y+=h; h=0
        o.paste(im,(x,y),im); x+=im.width+6; h=max(h,im.height+6)
    o.save(sys.argv[1])
print(len(art),'pictures')
