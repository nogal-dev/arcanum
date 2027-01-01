# Does a house or a deck stand on a road? python tools/planos/cruces.py tools/planos/zonas/<zone>.py   (zones drawn with trazos.py)
import sys,os,runpy,tempfile; from PIL import Image,ImageDraw
z=sys.argv[1]; sys.path.insert(0,os.path.dirname(os.path.abspath(z))); import trazos as t
ways=[]; things=[]; way,house,box=t.Plano.way,t.Plano.house,t.Plano.box
def w(s,p,wd,c,*a,**k): l=way(s,p,wd,c,*a,**k); ways.append((p,wd,l,c)); return l
def h(s,x,y,a,b,t_=0,*r,**k): things.append(('house',x,y,a,b,t_)); return house(s,x,y,a,b,t_,*r,**k)
def b(s,x,y,a,c,t_=0,*r,**k): a*c>8 and things.append(('box',x,y,a,c,t_)); return box(s,x,y,a,c,t_,*r,**k)
t.Plano.way,t.Plano.house,t.Plano.box=w,h,b
sys.argv=[z,os.path.join(tempfile.gettempdir(),'cruces.jpg')]; runpy.run_path(z,run_name='__main__')
bad=0
for p,wd,l,c in ways:
    if c[2]>c[0] or wd<1.2: continue                                          # water, threads
    for k,x,y,a,e,r in things:
        q=t.rect(x,y,a,e,r); i=Image.new('1',(int(a+e)*8+16,)*2); o=(x-i.width/16,y-i.width/16); ImageDraw.Draw(i).polygon([((u-o[0])*8,(v-o[1])*8) for u,v in q],fill=1)
        on=[n for n,(u,v) in enumerate(l) if 0<=(u-o[0])*8<i.width and 0<=(v-o[1])*8<i.width and i.getpixel((int((u-o[0])*8),int((v-o[1])*8)))]
        if on: end=on[0]<len(l)*.04 or on[-1]>len(l)*.96; bad+=not end; print('ends at' if end else 'CUT BY ',k,(round(x),round(y)),'the road from',p[0],'to',p[-1])
print('roads cut:',bad)
