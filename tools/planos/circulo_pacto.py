# The pact: the ritual with an element and a form, and what it gives in a fight: python tools/planos/circulo_pacto.py out.jpg
import sys
src=open('tools/planos/circulo_unicos.py',encoding='utf-8').read(); exec(src[:src.index("t(W/2,46")].replace('W,H=1800,1286','W,H=1800,690'))
X=[30+n*590 for n in range(3)]; Y=92; FI,FH=(255,120,40),(255,214,120)
t(W/2,46,'El pacto de sangre',38,'b',an='mm')
def bar(x,y,free):  # four spells: which ones the pact covers
    for i,(c,n) in enumerate(((FI,'orbe'),((90,170,240),'lanza'),((150,226,240),'nova'),((120,190,80),'trampa'))):
        a=x+i*76; on=i in(0,2); r(a,y,a+66,y+66,(44,32,38),HI if on and free else (110,90,92),4 if on and free else 2,8)
        cx,cy=a+33,y+30
        if i==0: o(cx,cy,15,c,None,0); o(cx-4,cy-4,6,FH,None,0)
        if i==1: ln([(cx-15,cy+13),(cx+15,cy-13)],c,7)
        if i==2: o(cx,cy,17,None,c,5); o(cx,cy,5,c,None,0)
        if i==3: ln([(cx-16,cy+8),(cx-6,cy-10),(cx,cy+8),(cx+7,cy-10),(cx+16,cy+8)],c,5)
        s='gratis' if on and free else ('18','16','28','22')[i]; t(a+33,y+82,s,17,'b',HI if on and free else (150,190,240),'mm')
# the ritual
x=X[0]; r(x,Y,x+560,Y+400,(56,44,50),(120,86,80),2,8); cx,cy=x+280,Y+214
for i in range(7): ln([(x+4,Y+30+i*56),(x+556,Y+30+i*56)],(48,37,43),2)
for q,w in((168,7),(150,3)): o(cx,cy,q,None,RED,w)
for i in range(36): a=i*.1745; ln([(cx+152*math.cos(a),cy+152*math.sin(a)),(cx+(163 if i%3 else 158)*math.cos(a+.05),cy+(163 if i%3 else 158)*math.sin(a+.05))],HI if i%3==0 else RED,3)
for (a,b) in((cx-150,cy),(cx+150,cy)): o(a,b,36,(34,22,26),RED,5)
G=random.Random(2)
for k,c in((1,(226,84,30)),(.66,FI),(.34,FH)): pol([(cx-150+u*k,cy+14+v*k) for u,v in((-19,4),(-22,-12),(-10,-20),(-6,-40),(6,-24),(12,-30),(21,-10),(18,6),(0,12))],c)
o(cx+150,cy,19,None,HI,5); o(cx+150,cy,6,HI,None,0)
# the magic that answers: a figure of flame, holding out its hand
f=(cx,cy-66)
for k,c in((1,(206,70,28)),(.72,FI),(.4,FH)): pol([(f[0]+u*k,f[1]+v*k) for u,v in((-40,22),(-46,-6),(-30,-24),(-32,-48),(-12,-36),(0,-62),(12,-38),(30,-52),(30,-24),(46,-4),(40,22),(18,38),(-18,38))],c)
for s in(-1,1): o(f[0]+s*9,f[1]+2,3.4,(90,24,10),None,0)
ln([(cx+20,cy-34),(cx+17,cy+20)],FI,12); ln([(cx+20,cy-30),(cx+17,cy+18)],FH,5); you(cx,cy+66,-1.57); ln([(cx+18,cy+48),(cx+17,cy+24)],(24,14,30),15); ln([(cx+18,cy+46),(cx+17,cy+24)],(224,178,146),9); o(cx+17,cy+20,6,RED,None,0)
t(cx-150,cy+54,'fuego',19,'b',L,'mm'); t(cx+150,cy+54,'nova',19,'b',L,'mm')
# ready
x=X[1]; ground(x,Y); P=(x+130,Y+190); E=[(x+360,Y+90,2.7),(x+420,Y+200,3.1),(x+330,Y+262,3.5)]
for e in E: man(*e)
o(P[0],P[1],46,None,RED,4); d.arc([(P[0]-46)*Z,(P[1]-46)*Z,(P[0]+46)*Z,(P[1]+46)*Z],-90,269,fill=HI,width=6*Z); you(*P,0); bar(x+132,Y+296,True)
# cast
x=X[2]; ground(x,Y); P=(x+200,Y+190); o(P[0],P[1],150,None,(200,240,250),5); o(P[0],P[1],134,None,(110,200,226),9); o(P[0],P[1],112,None,(170,228,242),3)
E=[(x+330,Y+110,2.7),(x+450,Y+200,3.1),(x+330,Y+270,3.5)]
for i,e in enumerate(E): man(*e,c=(146,112,86) if i!=0 else (186,176,170))
e=E[0]; C=[(e[0]+(P[0]-e[0])*k+18*math.sin(k*3.1)*1.6,e[1]+(P[1]-e[1])*k-34*math.sin(k*3.14)) for k in [j/24 for j in range(3,22)]]
for w,cc in((13,INK),(8,(70,96,214)),(3,(170,196,255))): ln(C,cc,w)
you(*P,-.6); bar(x+132,Y+296,False)
for x,a,b in zip(X,('El ritual','Cada seis segundos, está listo','Le quitas el maná'),('Firmas con sangre un elemento y una\nforma. La magia te da la mano. Es para siempre.','Con enemigos cerca, lo siguiente que lances\nde fuego, o cualquier nova, te sale gratis.','Lo paga el enemigo más cercano.\nY vuelve a empezar la cuenta.')): t(x+280,Y+436,a,26,'b',HI,'mm'); t(x+280,Y+490,b,21,'',L,'mm')
im.resize((W,H),Image.LANCZOS).save(sys.argv[1],quality=91)
