"""Three ways for the dodge of steel, and two of the others made clear: python tools/planos/esquivas_acero.py <out.png>"""
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from esquivas import *
S,SD=(206,212,226),(120,126,144)
def sword(c,x,y,t,k=1): u=lambda a,b:(x+(a*math.cos(t)-b*math.sin(t))*k,y+(a*math.sin(t)+b*math.cos(t))*k); c.poly([u(14,-4),u(42,-4),u(52,0),u(42,4),u(14,4)],S,HIT,1.4); c.line([u(14,-9),u(14,9)],(214,176,92),4)
def a1(c): c.me(26,128,True); [c.line([(46,y),(74,y)],(230,230,236,150),2) for y in(118,128,138)]; c.me(88,128); sword(c,88,128,0,.95); c.line([(146,112),(134,106)],SHOT,4); c.line([(146,144),(134,150)],SHOT,4)
def a2(c): c.me(178,124,True); c.line([(196,124),(312,124)],(230,236,250,120),6); c.foe(252,124); c.line([(236,92),(268,156)],HIT,4); c.pow(252,124,19,HIT,8,8); c.me(324,124); sword(c,324,124,-1.5,.9)
def spring(c,x,y,h,n=5): q=[(x+(13 if i%2 else -13),y-h*i/(2*n)) for i in range(2*n+1)]; c.line(q,SD,5); c.line(q,S,2.6); c.oval(x,y-h,17,5,S,HIT,1.4); c.oval(x,y+2,17,5,SD)
def b1(c): spring(c,36,172,38); c.arrow(c.curve((40,118),(72,58),(104,84))); c.me(120,98)
def b2(c): spring(c,216,178,62); c.foe(216,92); c.arrow([(200,82),(184,62)]); c.pow(216,92,17,HIT,8,6); c.me(322,110); c.arrow(c.curve((240,110),(270,70),(304,96)))
def suit(c,x,y,shut=True):
    if shut: c.poly([(x-20,y+36),(x-26,y-12),(x-14,y-24),(x+14,y-24),(x+26,y-12),(x+20,y+36)],(140,148,168),HIT,2); c.line([(x,y-24),(x,y+36)],(70,76,92),2)
    else: c.poly([(x-6,y+34),(x-34,y+28),(x-38,y-10),(x-8,y-24)],(140,148,168),HIT,2); c.poly([(x+6,y+34),(x+34,y+28),(x+38,y-10),(x+8,y-24)],(140,148,168),HIT,2)
    c.circ(x,y-36,13,(160,168,188),HIT,2); c.line([(x-7,y-37),(x+7,y-37)],(30,32,40),4)
def d1(c): c.circ(36,150,26,(40,70,110,120),(150,206,255),2); suit(c,36,126); c.arrow([(68,132),(102,114)]); c.me(122,102)
def d2(c): c.circ(222,150,34,(40,70,110,120),(150,206,255),2); c.foe(222,128); suit(c,222,128); c.foe(222,122); [c.line([(x,104),(x,162)],SD,4) for x in(212,222,232)]; c.me(326,106); c.arrow([(262,126),(304,112)])
if __name__=='__main__':
    X=[element('Acero',*q) for q in(('1. El corte','Partes en dos lo que te tiren.','Lo cruzas, y el corte llega tarde.',a1,a2),('2. El muelle','Te lanza por encima de ellos.','El que te pegó sale disparado.',b1,b2),('3. La armadura vacía','Sales de ella y se queda ahí.','Se cierra con él dentro.',d1,d2))]
    Y=[element('Viento','Como una hoja','Giras mientras vas.','Los dos siguientes te apartan.',v1,v2),element('Hielo','Patinas','Llegas mucho más lejos.','Dejas una estatua que congela.',h1,h2)]
    sheet(['La esquiva de acero: tres ideas',X,'Más claras',Y],sys.argv[1])
