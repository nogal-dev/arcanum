// The bookcase beside it: the wall, the case and its plain books (each marked one leaves its place empty), and the nine
// marked ones apart, in their place and pulled out. shelf(what): "case", or one of them ({k, out}).
let SPOTS={};
function shelf(what){ const base=what==='case';
 const r=rng(77), W1='#5a3b24',W2='#7a5232',DARK='#1a110c';
 const X0=120,X1=1800,T0=78,FL=1000; // the case: its sides, its cornice, the floor
 const COL=['#6e3a34','#3b5266','#6b5a34','#41583f','#574260','#7b6c50','#365957','#4c3a2c','#6a4a3a','#51555a','#80705a','#5b2f3a'];
 const SPC={cup:'#a03a34',horns:'#2f5f96',goblet:'#a98030',moon:'#3c7a48',moonback:'#6d3f92',moondot:'#8d8168',fork:'#23797c',forkbar:'#9a5526',forkdown:'#7a3558'};
 const book=(x,y,w,h,c,k,tilt=0,wet=0)=>at(x,y,()=>{ // (x: its left foot, on the board)
  if(tilt)g.rotate(tilt);
  const swell=wet?5:0;const b=P(p=>{p.moveTo(-swell/2,0);p.quadraticCurveTo(-swell,-h/2,0,-h+4);p.quadraticCurveTo(w/2,-h-5,w,-h+4);p.quadraticCurveTo(w+swell,-h/2,w+swell/2,0);p.closePath()});
  sh(b,grad(0,0,w,0,dk(c,.28),lt(c,.12),c,dk(c,.34)),5);
  sv(()=>{g.clip(b);const style=k%6,G='#c9a04c';
   if(style<4)for(const q of[.1,.86])sh(P(p=>p.rect(-6,-h*(1-q)-3,w+12,style==1?9:5)),style==2?dk(c,.45):G,0);
   if(style==1||style==3)for(const q of[.34,.5,.66]){ln(poly([[-6,-h*q],[w+6,-h*q]],false),dk(c,.45),6);ln(poly([[-6,-h*q-4],[w+6,-h*q-4]],false),lt(c,.2),2.5)}
   if(style==0&&w>30){sh(RR(w*.18,-h*.74,w*.64,h*.24,3),'#d8c79c',3);for(let i=0;i<3;i++)ln(poly([[w*.3,-h*.7+i*9+4],[w*.7,-h*.7+i*9+4]],false),'#6b5638',2.5)}
   if(style==4){ln(poly([[w/2,-h*.8],[w/2,-h*.2]],false),G,2.5);for(const q of[.8,.5,.2])sh(P(p=>p.arc(w/2,-h*q,5,0,7)),G,0)}
   if(style==5){g.fillStyle='rgba(230,214,180,.28)';g.fill(blob(w/2,-h+6,w*.7,14,r,8));g.fill(blob(w*.2,-4,w*.4,9,r,8))}
   if(wet){g.fillStyle=grad(0,-h*.6,0,0,'rgba(40,74,58,0)','rgba(36,72,56,.7)');g.fillRect(-10,-h,w+20,h);for(let i=0;i<4;i++){g.fillStyle='rgba(120,170,130,.35)';g.fill(blob(r()*w,-r()*h*.35,5+r()*8,3+r()*5,r,8))}}})});
 const marked=(k,x,y,w,h,on,out)=>at(x,y,()=>{const c=SPC[k];
  if(out){g.fillStyle='rgba(0,0,0,.55)';g.fill(RR(-8,-h+34,w+44,h-20,8));g.translate(-7,16);g.scale(1.13,1.06)}
  if(on){g.fillStyle=rad(w/2,-h/2,30,190,'rgba(255,214,120,.55)','rgba(255,214,120,0)');g.fillRect(-190,-h-120,w+380,h+240)}
  if(out)sh(poly([[2,-h+4],[10,-h-26],[w-10,-h-26],[w-2,-h+4]]),'#e9dcb8',5),[.3,.5,.7].forEach(q=>ln(poly([[w*q-2,-h-22],[w*q+(q-.5)*8,-h]],false),'#b6a478',2.5));
  sh(RR(0,-h,w,h,7),grad(0,0,w,0,dk(c,.3),lt(c,.14),c,dk(c,.34)),on?7:5,on?'#ffd772':INK);
  for(const q of[.07,.14,.86,.93])sh(P(p=>p.rect(3,-h*q-3,w-6,5)),'#dcb257',0);
  sh(P(p=>p.ellipse(w/2,-h*.52,w*.44,w*.44,0,0,7)),dk(c,.45),4,'#dcb257');sig(k,w/2,-h*.52,w*.29,'#ffe3a0',4.6);
  ln(poly([[9,-h+14],[9,-14]],false),lt(c,.32),3)});
 if(!base){const s=SPOTS[what.k];return marked(what.k,s.at,s.y,72,s.h,false,what.out)}
 // the wall and the floor of the baths; behind the case, a line of cold air says there is something
 tiles(0,-60,1920,1200,60,14,['#8f9a8e','#aab09d'],'#5d655c');g.fillStyle='rgba(12,22,34,.5)';g.fillRect(0,-60,1920,1200);
 sh(P(p=>p.rect(-10,FL,1940,160)),'#7d8076',7);for(let i=-60;i<1960;i+=92)ln(poly([[i,FL],[i-60+(i-960)*.18,1145]],false),'#565a52',4);ln(poly([[0,1044],[1920,1044]],false),'#565a52',4);ln(poly([[0,1100],[1920,1100]],false),'#565a52',4);
 for(let i=0;i<6;i++)ln(P(p=>{p.moveTo(1210+i*9,1016+i*8);p.bezierCurveTo(1450,1012+i*9,1700,1014+i*8,1905-i*20,1022+i*8)}),`rgba(232,232,214,${.6-.07*i})`,4-i*.3); // it has been moved, more than once
 g.fillStyle='rgba(6,8,16,.55)';g.fillRect(X0-24,T0,X1-X0+66,FL-T0+18);
 g.fillStyle=grad(X1+4,0,X1+44,0,'#04060a','rgba(4,6,10,0)');g.fillRect(X1,T0+20,44,FL-T0-20);
 // the case
 sh(P(p=>p.rect(X0,T0,X1-X0,FL-T0)),W1,8);
 const wood=(x,y,w,h,c,v)=>{sh(P(p=>p.rect(x,y,w,h)),c,6);sv(()=>{g.beginPath();g.rect(x,y,w,h);g.clip();for(let i=0;i<(v?h:w)/70;i++){const a=x+r()*w,b=y+r()*h,l=50+r()*150;v?ln(P(p=>{p.moveTo(a,b);p.quadraticCurveTo(a+5,b+l/2,a,b+l)}),dk(c,.3),2.5):ln(P(p=>{p.moveTo(a,b);p.quadraticCurveTo(a+l/2,b+4,a+l,b)}),dk(c,.3),2.5)}})};
 const midx=960,side=44,rows=4,top=T0+56,bot=FL-52,rh=(bot-top)/rows,bd=24;
 const bays=[[X0+side,midx-18],[midx+18,X1-side]];
 for(const [a,b] of bays)for(let i=0;i<rows;i++){const y=top+i*rh;sh(P(p=>p.rect(a,y,b-a,rh-bd)),grad(0,y,0,y+rh-bd,'#0d0806','#26190f'),0);for(let x=a+70;x<b;x+=130)ln(poly([[x,y],[x,y+rh-bd]],false),'rgba(90,60,36,.25)',3)}
 // ---- what is on it
 // the marked ones are spread about: row, bay, how far along
 const PLACE={moon:[0,0,.6],cup:[0,1,.3],forkdown:[1,0,.2],goblet:[1,1,.73],moonback:[2,0,.78],horns:[2,1,.42],fork:[3,1,.12],moondot:[3,0,.3],forkbar:[1,0,.86]};
 const things={ // what else the monks left, in place of a few books: [row, bay, from, width, how]
  hour:[0,1,.74,92,(w)=>{for(const y of[0,-112])sh(RR(4,y-14,w-8,14,4),'#a07838',5);for(const x of[14,w-14])ln(poly([[x,-14],[x,-112]],false),INK,10),ln(poly([[x,-14],[x,-112]],false),'#a07838',4);sh(P(p=>{p.moveTo(24,-14);p.bezierCurveTo(24,-52,w/2-5,-54,w/2-4,-63);p.bezierCurveTo(w/2-5,-72,24,-76,24,-112);p.lineTo(w-24,-112);p.bezierCurveTo(w-24,-76,w/2+5,-72,w/2+4,-63);p.bezierCurveTo(w/2+5,-54,w-24,-52,w-24,-14);p.closePath()}),'rgba(180,214,216,.75)',5);sh(P(p=>{p.moveTo(28,-17);p.quadraticCurveTo(w/2,-52,w-28,-17);p.closePath()}),'#d9b46a',0)}],
  scrolls:[1,0,.52,190,()=>{const s=(x,y,c)=>{sh(P(p=>p.arc(x,y,27,0,7)),c,5);ln(P(p=>{p.arc(x,y,15,0,5);}),'#8d7348',3.5);sh(P(p=>p.arc(x,y,4,0,7)),'#5b4526',0)};s(32,-29,'#e2d2a4');s(92,-29,'#d3bf8d');s(152,-29,'#e2d2a4');s(62,-79,'#dccb9b');s(122,-79,'#cbb684');sh(P(p=>{p.moveTo(140,-60);p.lineTo(158,-22);p.lineTo(146,-20);p.closePath()}),'#8f2f2b',4)}],
  skull:[2,1,.72,120,()=>{sh(P(p=>{p.moveTo(28,-4);p.lineTo(28,-34);p.bezierCurveTo(-6,-56,4,-118,60,-118);p.bezierCurveTo(116,-118,126,-56,92,-34);p.lineTo(92,-4);p.closePath()}),grad(0,-110,0,0,'#e8dfc4','#b5a884'),6);for(const x of[40,80])sh(P(p=>p.ellipse(x,-60,13,15,0,0,7)),'#2a1c16',0);sh(poly([[60,-46],[53,-32],[67,-32]]),'#2a1c16',0);for(const x of[44,60,76])ln(poly([[x,-22],[x,-6]],false),'#7d6f52',4);sh(P(p=>{p.moveTo(46,-118);p.lineTo(48,-140);p.lineTo(68,-142);p.lineTo(72,-116);p.bezierCurveTo(84,-104,78,-92,72,-104);p.bezierCurveTo(62,-94,56,-108,46,-118);p.closePath()}),'#e6dcc0',5)}],
  globe:[1,1,.14,130,()=>{sh(RR(28,-14,74,14,5),'#7a5226',5);ln(P(p=>p.arc(65,-74,58,.5,3.7)),INK,15);ln(P(p=>p.arc(65,-74,58,.5,3.7)),'#b98a35',7);sh(P(p=>p.arc(65,-74,46,0,7)),'#4f7f86',5);sv(()=>{g.beginPath();g.arc(65,-74,43,0,7);g.clip();for(const q of[[44,-92,24,16],[86,-66,20,24],[52,-46,20,10]]){g.fillStyle='#a6a066';g.fill(blob(...q,r,9))}})}],
  ink:[3,0,.6,100,()=>{sh(P(p=>{p.moveTo(8,0);p.lineTo(8,-34);p.quadraticCurveTo(12,-48,34,-50);p.lineTo(34,-66);p.lineTo(66,-66);p.lineTo(66,-50);p.quadraticCurveTo(88,-48,92,-34);p.lineTo(92,0);p.closePath()}),'#2c3a52',5);ln(poly([[18,-8],[18,-32]],false),'#8fa8c4',5);sh(P(p=>{p.moveTo(50,-62);p.quadraticCurveTo(70,-120,118,-146);p.quadraticCurveTo(112,-96,58,-60);p.closePath()}),'#d9dccf',5)}],
 };
  let kk=3;
 bays.forEach(([a,b],bi)=>{for(let ro=0;ro<rows;ro++){const y=top+(ro+1)*rh-bd,H=rh-bd,wet=ro===3;
  const fix=[];for(const k in PLACE){const q=PLACE[k];if(q[0]===ro&&q[1]===bi)fix.push([a+q[2]*(b-a),72,'mark',k])}
  for(const k in things){const q=things[k];if(q[0]===ro&&q[1]===bi)fix.push([a+q[2]*(b-a),q[3],'thing',q[4]])}
  fix.sort((p,q)=>p[0]-q[0]);fix.push([b-6,0]);let x=a+8;
  for(const f of fix){while(x<f[0]-20){const room=f[0]-x,roll=r();
    if(roll<.07&&room>150){ // a pile lying down
      const n=2+Math.floor(r()*3);let yy=y;for(let i=0;i<n;i++){const h=24+r()*14,w=108+r()*30;const c=COL[Math.floor(r()*COL.length)];sh(RR(x+4+r()*10,yy-h,w,h,5),grad(0,yy-h,0,yy,lt(c,.12),dk(c,.25)),5);ln(poly([[x+30,yy-h+5],[x+30,yy-5]],false),'#c9a04c',4);ln(poly([[x+w-16,yy-h+5],[x+w-16,yy-5]],false),'#c9a04c',4);yy-=h}x+=152;continue}
    if(roll<.12&&room>110){x+=26+r()*34;continue} // a gap
    if(roll<.24&&room>130&&x>a+20){const w=30+r()*12,h=H*(.66+r()*.1),q=.17+r()*.08;x+=h*.8*Math.sin(q);book(x,y,w,h,COL[Math.floor(r()*COL.length)],kk++,-q,wet);x+=w+3;continue}
    let w=Math.min(26+r()*34,room);if(room-w<22)w=room;if(w>66)w=room/2;const h=H*(.6+r()*.3);book(x,y,w,h,COL[Math.floor(r()*COL.length)],kk++,0,wet);x+=w+1}
   if(f[2]==='mark'){x=Math.max(x,f[0]);f[0]=x;x+=f[1]+4}
   else if(f[2]==='thing'){x=Math.max(x,f[0])+6;at(x,y,()=>f[3](f[1]));x+=f[1]+6}}
  // light falls short of the back of each shelf
  g.fillStyle=grad(0,y-H,0,y-H+46,'rgba(4,2,2,.75)','rgba(4,2,2,0)');g.fillRect(a,y-H,b-a,46);
  for(const f of fix)if(f[2]==='mark'){SPOTS[f[3]]={y,at:f[0],h:H*.9};}
 }});
 // the boards, over the feet of the books; the wet one gone green
 for(const [a,b] of bays)for(let i=1;i<=rows;i++){const y=top+i*rh-bd;wood(a-4,y,b-a+8,bd,i===4?'#4a4a32':W2);ln(poly([[a,y+5],[b,y+5]],false),lt(i===4?'#5c6242':W2,.22),3)}
 for(const x of[X0,X1-side])wood(x,T0,side,FL-T0,W2,true);wood(midx-18,T0+40,36,FL-T0-40,W2,true);
 for(const x of[X0+side/2,midx,X1-side/2])for(let i=0;i<4;i++)sh(P(p=>p.arc(x,top+i*rh+rh-bd/2,6,0,7)),'#c79a45',3.5);
 // cornice and plinth, with the monks' wave cut in them
 wood(X0-22,T0-46,X1-X0+44,30,lt(W2,.1));wood(X0-8,T0-18,X1-X0+16,66,W1);for(let i=X0+34;i<X1-30;i+=64)at(i,T0+16,()=>{const w=P(p=>{p.moveTo(-32,14);p.bezierCurveTo(-8,14,-10,-15,10,-14);p.bezierCurveTo(28,-13,26,8,12,6);p.bezierCurveTo(3,4,6,-5,13,-4)});ln(w,dk(W1,.55),9);ln(w,'#b98a4e',4)});
 wood(X0-14,FL-46,X1-X0+28,50,'#463722');for(let i=0;i<34;i++){g.fillStyle='rgba(98,140,96,.42)';g.fill(blob(X0+r()*(X1-X0),FL-8-r()*r()*50,18+r()*40,5+r()*10,r,9))}
 // cobwebs in the high corners
 for(const [x,s] of[[X0+side,1],[X1-side,-1]])at(x,top,()=>{for(const a of[.08,.45,.85,1.25,1.5])ln(poly([[0,0],[Math.cos(a)*120,Math.sin(a)*120]],false),'rgba(230,236,236,.4)',2.2);for(const R of[36,66,96])ln(P(p=>{const A=[.08,.45,.85,1.25,1.5];A.forEach((a,i)=>{const X=Math.cos(a)*R,Y=Math.sin(a)*R;if(!i)p.moveTo(X,Y);else{const m=(a+A[i-1])/2;p.quadraticCurveTo(Math.cos(m)*R*.84,Math.sin(m)*R*.84,X,Y)}})}),'rgba(230,236,236,.4)',2.2)},0,s,1);
}
