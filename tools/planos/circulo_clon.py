# The ash double: what it does outside a fight (first ring) and in one (third): python tools/planos/circulo_clon.py out.jpg
import sys
src=open('tools/planos/circulo_unicos.py',encoding='utf-8').read(); exec(src[:src.index("t(W/2,46")].replace('W,H=1800,1286','W,H=1800,1290'))
ASH=[(150,140,136),(188,178,172),(112,104,102)]
def clone(x,y,a=0,s=1):
    G=random.Random(int(x+y))
    for i in range(46): q=G.uniform(0,6.3); k=G.uniform(22,56); o(x+k*math.cos(q),y+k*.9*math.sin(q),G.uniform(1.4,3.6),G.choice(ASH),None,0)
    o(x,y+4,30,ASH[2]); o(x,y,23,ASH[0]); pol([(x+15*math.cos(a),y+15*math.sin(a)),(x+9*math.cos(a+2.2),y+9*math.sin(a+2.2)),(x+9*math.cos(a-2.2),y+9*math.sin(a-2.2))],(255,150,80))
def tag(x,y,s,c=L): w=d.textlength(s,font=F(17,'b'))/Z/2+10; r(x-w,y-15,x+w,y+15,(34,24,30),c,1,6); t(x,y,s,17,'b',c,'mm')
t(W/2,46,'El clon de ceniza',38,'b',an='mm'); X=[30+n*590 for n in range(3)]
t(30,106,'Primer anillo',28,'b',GOLD); t(222,108,'Sale donde apuntas y anda por donde tú le digas. Quien lo ve cree que eres tú.',22,'',DIM); Y=136
for n,x in enumerate(X):
    ground(x,Y); r(x+250,Y+34,x+530,Y+176,(128,96,72),INK,4,3); [ln([(x+250,Y+34+i*24),(x+530,Y+34+i*24)],(104,76,58),2) for i in range(1,6)]; r(x+366,Y+162,x+414,Y+180,(70,44,32),INK,3,2)
    lamp=(x+470,Y+206); 
    if n<2: o(*lamp,24,(255,214,120),None,0)
    o(*lamp,9,(255,240,190) if n<2 else (90,84,84),INK,3)
man(X[0]+390,Y+220,1.57,c=(92,112,150)); you(X[0]+90,Y+100,.6); clone(X[0]+150,Y+320,-.4)
man(X[1]+270,Y+290,2.6,c=(92,112,150)); you(X[1]+330,Y+206,0); clone(X[1]+120,Y+346,2.8); tag(X[1]+250,Y+240,'¡Eh, tú!')
clone(X[2]+430,Y+226,-.8); you(X[2]+90,Y+100,.6); man(X[2]+220,Y+320,2.6,c=(92,112,150))
for x,a,b in zip(X,('Lo sacas','Se lleva al guardia','Hace cosas por ti'),('Fuera de las peleas, hasta a seis casillas.\nDura ocho segundos.','Van a por él, y tú estás en otro sitio.\nSi haces algo malo, juran que estabas allí.','Apaga una luz, llama a una puerta\no se lleva algo pequeño y te lo trae.')): t(x+280,Y+428,a,25,'b',GOLD,'mm'); t(x+280,Y+478,b,21,'',L,'mm')
t(30,702,'Tercer anillo',28,'b',HI); t(222,704,'Le das un hechizo. Cada siete segundos está listo, y sale cuando lanzas tú.',22,'',DIM); Y=732
for x in X: ground(x,Y)
def foes(x,dx=0): man(x+330,Y+130,2.6,c=(120,130,96)); man(x+392,Y+196,2.9,c=(120,130,96)); man(x+318,Y+232,3.3,c=(120,130,96))
def vines(x):
    cx,cy=x+346,Y+186
    for i in range(13): a=i*.483; ln([(cx+112*math.cos(a),cy+106*math.sin(a)),(cx+100*math.cos(a+.24),cy+94*math.sin(a+.24)),(cx+114*math.cos(a+.483),cy+108*math.sin(a+.483))],INK,12); ln([(cx+112*math.cos(a),cy+106*math.sin(a)),(cx+100*math.cos(a+.24),cy+94*math.sin(a+.24)),(cx+114*math.cos(a+.483),cy+108*math.sin(a+.483))],(96,170,70),7)
P=(X[0]+110,Y+310); foes(X[0]); G=random.Random(4)
for i in range(60): a=G.uniform(0,6.3); k=G.uniform(36,50); o(P[0]+k*math.cos(a),P[1]+k*.9*math.sin(a),G.uniform(1.6,3.6),G.choice(ASH+[(255,150,80)]),None,0)
you(*P,-.5)
P=(X[1]+110,Y+310); foes(X[1]); vines(X[1]); ln([(P[0]+34,P[1]-20),(X[1]+242,Y+246)],(150,220,110),4); you(*P,-.5); clone(X[1]+490,Y+66,2.4)
P=(X[2]+110,Y+310); cx,cy=X[2]+346,Y+186; o(cx,cy,104,(255,120,40),(120,40,20),4); o(cx,cy,74,(255,190,80),None,0); foes(X[2]); vines(X[2]); star(cx,cy,140); ln([(X[2]+470,Y+84),(X[2]+420,Y+126)],(255,170,80),6); clone(X[2]+490,Y+66,2.4); you(*P,-.5)
for x,a,b in zip(X,('1. Está listo','2. Lanzas tú','3. Lanza él'),('La ceniza te da vueltas a los pies.\nEsperas al momento bueno.','Los encierras. Él aparece al otro lado.','Medio segundo después, el suyo cae\nsobre los que tú tienes cogidos.')): t(x+280,Y+428,a,25,'b',HI,'mm'); t(x+280,Y+478,b,21,'',L,'mm')
im.resize((W,H),Image.LANCZOS).save(sys.argv[1],quality=91)
