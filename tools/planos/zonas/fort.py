# the walking fortress from above, front to the north: 46 wide, 66 of deck and the drill ahead
import math,random
from PIL import Image,ImageDraw,ImageFilter
def fort(S,seed=3,MID=True):
    W,H=54,84; im=Image.new('RGBA',(W*S,H*S)); d=ImageDraw.Draw(im); g=random.Random(seed); cx=27
    R=lambda x,y,w,h,c,o=(40,36,40),l=2:d.rectangle([x*S,y*S,(x+w)*S,(y+h)*S],fill=c,outline=o,width=max(1,int(l*S/8)))
    E=lambda x,y,r,c,o=(40,36,40),l=2:d.ellipse([(x-r)*S,(y-r)*S,(x+r)*S,(y+r)*S],fill=c,outline=o,width=max(1,int(l*S/8)))
    for x in(.6,47.4):
        for y0,y1 in((14,35),(37,58),(60,80)):
            R(x,y0,6,y1-y0,(62,58,60),l=3)
            for i in range(int((y1-y0)/1.5)): d.line([x*S,(y0+i*1.5)*S,(x+6)*S,(y0+i*1.5)*S],fill=(96,90,90),width=max(1,S//5))
    d.pieslice([5*S,1*S,49*S,33*S],180,360,fill=(96,98,108),outline=(40,36,40),width=max(2,S//3))
    for a in range(188,356,12):
        a=math.radians(a); d.line([(cx+math.cos(a)*7)*S,(17+math.sin(a)*5)*S,(cx+math.cos(a)*21.4)*S,(17+math.sin(a)*15.6)*S],fill=(150,154,164),width=max(2,S//2))
    E(cx,14,4,(132,136,146))
    R(4,17,46,64,(118,112,108),l=5); R(5.6,18.6,42.8,60.8,(150,140,126),l=1)
    # the engine
    R(8,18.6,38,8.4,(76,70,74),l=3)
    for x in(14,22.5,31.5,40): E(x,22.8,3,(120,60,36)); E(x,22.8,1.8,(250,150,54),(120,60,36))
    d.rectangle([25*S,27*S,29*S,79*S],fill=(172,160,140))
    ST=((92,84,86),(128,66,50),(104,92,88),(146,82,56)); VA=((74,128,122),(184,120,70),(104,148,140),(202,146,88)); MX=((180,72,62),(208,168,76),(86,120,160),(110,142,84),(150,98,140))
    def houses(y0,y1,P):
        for sx in(0,1):
            y=y0
            while y<y1-3.4:
                h=g.uniform(4,5.2); x=6.6 if sx==0 else 29.8; e=x+17.4
                while x<e-3.5:
                    w=min(g.uniform(4.6,6.4),e-x); c=g.choice(P); R(x+.25,y+.25,w-.5,h-.5,c)
                    d.line([(x+.4)*S,(y+h/2)*S,(x+w-.4)*S,(y+h/2)*S],fill=tuple(int(v*.72) for v in c),width=max(1,S//6)); x+=w
                y+=h+(1.3 if y+h+1.3<y1-3 else 0)
    houses(28.4,43,ST); houses(54,68,VA); houses(70.4,79,VA)
    # the square, with the hall on both sides of the line
    d.rectangle([5.8*S,43*S,48.2*S,53.6*S],fill=(186,174,150)); R(19,44.6,16,7.4,(150,134,92),l=4); E(cx,48.3,2.4,(214,184,96)); d.line([cx*S,44.6*S,cx*S,52*S],fill=(70,58,46),width=max(2,S//4))
    for x,c in((9,(170,70,58)),(13,(196,150,70)),(38.6,(76,130,124)),(43,(196,150,70))): R(x,45.4+g.uniform(0,3),2.6,2,c)
    if MID:
        for x,w in((6.4,11.4),(36.2,11.4)):
            R(x,43.6,w,9.6,(120,92,66))
            for i in range(2):
                for k_ in range(2): R(x+.5+i*5.3,44+k_*4.7,5,4.2,MX[(i+k_*2+(x>20))%5])
        for y in(45.4,50): R(17.8,y,18.4,1.1,(150,112,74),l=1)
    for x,y in((10,31),(44,36),(16,39)): E(x,y,1.7,(58,52,54)); E(x,y,1,(26,24,26))
    for x,y,r in((12,58,3.8),(41,64,3.8),(43,56.4,2.6)): E(x,y,r,(186,122,72),l=3); E(x-.6*r/3,y-.6*r/3,r*.55,(222,164,108),(222,164,108)); E(x,y,.8,(60,48,42))
    for x,y in((4,17),(50,17),(4,81),(50,81),(4,48),(50,48)): E(x,y,3,(126,120,118),l=4); E(x,y,1.6,(84,78,80))
    d.line([4*S,69.2*S,50*S,69.2*S],fill=(70,62,60),width=max(2,S//3))
    return im
if __name__=='__main__':
    import sys; f=fort(16); b=Image.new('RGB',f.size,(120,110,90)); b.paste(f,(0,0),f); b.save(sys.argv[1]+'/fort.png')
