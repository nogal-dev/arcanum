"""What is left for you on the mantelpiece of your room at the inn (v0.114), drawn by code in the Cartographer's manner
(draw.py), straight from above: one thing from each work you have done in the capital. Writes godot/assets/homes/.

  python tools/carto/keepsakes.py [sheet.png]
"""
import math,os,random,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from draw import *
out('godot/assets/homes')
B=9.5
def pic(): return Pic(-B,-B,B,B)

p=pic(); p.rect(-6,-4.2,12,8.4,(120,44,38),1,1.6); p.rect(-6,-4.2,12,2.6,(158,66,54),0,1.4); p.rect(-3.6,-1.6,7.2,3.8,(214,178,110),.4,.6)      # the match tin, its label, and the match
p.line([(-2.4,.4),(1.8,.4)],(96,60,34),.7); p.dot(2.2,.4,.75,(170,52,36)); p.shade().save('tin')
p=pic(); p.dot(0,0,5.8,(176,122,48),1); p.dot(-.3,-.3,4.6,(214,160,76)); p.dot(-.6,-.6,3,(238,196,116)); p.arc(0,0,5.2,.3,1.7,(130,84,34),.6)      # the thimble bell
p.dot(0,0,1.5,(120,78,32),.6); p.dot(-.3,-.4,.7,(250,222,160)); p.shade().save('bell')
p=pic(); p.oval(.6,.4,5.4,3.6,.5,(120,178,186),.8,(52,86,98)); p.oval(.2,0,4.2,2.5,.5,(168,218,220)); p.dot(1.6,1.1,1.1,(214,244,244),.35,(92,140,150)); p.oval(-2,-1.5,1.2,.6,.5,(250,255,255))      # the drop and its bubble
p.shade(k=.3).save('drop')
p=pic(); p.poly([(-7.5,-1.2),(-3,-2.8),(4.5,-2.2),(7.8,.4),(3.4,2),(-2.6,2.6),(-6,1.4)],WOODD,1); p.poly([(-7,-1),(-3,-2.3),(4.3,-1.7),(6.4,0),(-2,.4)],WOOD)      # the splinter
for k,x in enumerate((-2.4,-1.2,0,1.2)): p.line([(x,-.7),(x+.1,1.3)],INK,.5)
p.line([(-3,.9),(1.8,-.5)],INK,.5); p.shade().save('splinter')
p=pic()                                                                                                              # the coil of wire
for r in (5.9,4.9,3.9): p.arc(0,0,r,0,math.tau,INK,1.5)
for r,c in ((5.9,(196,110,58)),(4.9,(226,146,84)),(3.9,(188,100,52))): p.arc(0,0,r,0,math.tau,c,.75)
p.line([(4.1,4.1),(7.2,5),(8.2,3.6)],INK,1.4); p.line([(4.1,4.1),(7.2,5),(8.2,3.6)],(226,146,84),.7); p.shade(k=.3).save('coil')
p=pic(); p.rect(-4.8,-4.8,9.6,9.6,(170,84,58),1,1.8); p.rect(-4.8,-4.8,9.6,2.2,(200,112,80),0,1.6); p.oval(.2,.4,2.5,3.2,.25,(132,60,42)); p.oval(.4,.7,1.9,2.5,.25,(152,72,50))      # the tile and the thumb
for r in (.7,1.3): p.arc(.4,.8,r,-2.6,.4,(120,54,38),.35)
p.shade().save('tile')
done((96,92,90))

# --- those who run with buckets when the bell rings three (people.cjs draws them as milkmaids): water instead of milk, and
# the heads of other townspeople on some of them
from PIL import Image,ImageDraw
D='godot/assets/people/town/'; HEAD=(70,72); R=16.5
for i,head in ((1,None),(2,None),(3,None),(4,None),(5,'villager'),(6,'sailor'),(7,'carpenter')):
    m=Image.open(f'{D}runner{i}.png').convert('RGBA'); q=m.load()
    for y in range(30,64):
        for x in range(78,106):
            r,g,b,a=q[x,y]
            if (x-91)**2+(y-48)**2<115 and a and min(r,g,b)>120 and max(r,g,b)-min(r,g,b)<40: k=min(r,g,b)/255; q[x,y]=(int(70*k),int(150*k),int(196*k),a)
    if head:
        h=Image.open(f'{D}{head}.png').convert('RGBA'); k=Image.new('L',(140*4,)*2,0); ImageDraw.Draw(k).ellipse([(HEAD[0]-R)*4,(HEAD[1]-R)*4,(HEAD[0]+R)*4,(HEAD[1]+R)*4],fill=255)
        k=k.resize((140,140),Image.LANCZOS); m=Image.composite(Image.alpha_composite(m,h),m,k)
    m.save(f'{D}runner{i}.png')
