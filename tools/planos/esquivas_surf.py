"""The owner's two for the dodge of steel: surfing a sword, and a mine cart: python tools/planos/esquivas_surf.py <out.png>"""
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from esquivas_acero import *
def rider(c,x,y,k=1.,ghost=False):                                          # you from the side, standing on the blade, arms out
    a=100 if ghost else 255; u=lambda a_,b:(x+a_*k,y+b*k); c.oval(x+4*k,y+15*k,34*k,4*k,(18,18,22,130)); c.poly([u(-22,-3),u(32,-4),u(46,0),u(32,4),u(-22,3)],S+(a,),HIT+(a,),1.5); c.line([u(-22,-8),u(-22,8)],(214,176,92,a),3.6*k); c.line([u(-32,0),u(-24,0)],(120,84,54,a),4*k)
    c.poly([u(-12,-5),u(-7,-31),u(4,-33),u(11,-5)],ME+(a,),HIT+(a,),1.6); c.line([u(-4,-27),u(-17,-21)],ME+(a,),5*k); c.line([u(2,-28),u(16,-32)],ME+(a,),5*k); c.circ(*u(-1,-40),7.5*k,(244,206,170,a),HIT+(a,),1.5)
def fast(c,x,y,n=3,w=24): [c.line([(x-w+6*(i%2),y+i*9),(x,y+i*9)],(230,230,236,170),2) for i in range(n)]
def s1(c): fast(c,48,112); rider(c,90,132,1.05); c.arrow([(146,172),(108,152)],SHOT); c.arrow([(106,152),(84,178)],SHOT)
def s2(c): c.line([(178,128),(290,128)],(226,232,246,110),10); c.foe(224,126); c.line([(208,92),(242,160)],HIT,4.5); c.pow(224,126,20,HIT,8,8); rider(c,302,128,.95)
def cart(c,x,y): c.oval(x,y+22,32,5,(18,18,22,130)); c.poly([(x-26,y-12),(x+28,y-12),(x+21,y+14),(x-19,y+14)],(140,148,168),HIT,2); c.line([(x-28,y-12),(x+30,y-12)],S,4); [c.circ(x+a,y+17,6.5,(84,90,106),HIT,1.8) for a in(-11,13)]; c.circ(x,y-27,8,(244,206,170),HIT,1.5); c.poly([(x-10,y-13),(x-7,y-20),(x+7,y-20),(x+10,y-13)],ME,HIT,1.5)
def k1(c): fast(c,38,124); cart(c,70,136); c.foe(124,92); c.foe(132,166); c.arrow([(118,76),(106,62)]); c.arrow([(138,180),(146,190)])
def k2(c): fast(c,196,120); cart(c,228,134); c.foe(282,126); c.pow(282,126,18,HIT,9,9); c.arrow([(302,120),(334,106)],HIT,3)
if __name__=='__main__':
    sheet(['La esquiva de acero: tus dos ideas',[element('Acero','Surfeas una espada','La hoja desvía los disparos.','Lo cruzas, y el corte llega tarde.',s1,s2),element('Acero','Una vagoneta','Los apartas del camino.','Atropellas al que te pegó.',k1,k2)]],sys.argv[1])
