// The mirror of the Drowned Archive's baths, seen from the front, in layers: the wall, what the glass reflects (your
// mage goes over it), what is on the glass itself, and the frame with the stone shelf over all of it.
const X=230,Y=112,W=1460,H=700,F=84, gx=X+F,gy=Y+F,gw=W-2*F,gh=H-2*F; // the frame's outer edge, how thick it is, and the glass
const onGlass=f=>sv(()=>{g.clip(RR(gx,gy,gw,gh,8));f()});
const MIRROR={
wall(){const r=rng(11);
 tiles(0,-60,1920,1200,60,14,['#8f9a8e','#aab09d'],'#5d655c');
 g.fillStyle='rgba(12,22,34,.34)';g.fillRect(0,-60,1920,1200);
 sh(P(p=>p.rect(-10,-10,1940,74)),'#2f5560',6);sh(P(p=>p.rect(-10,56,1940,12)),'#7a6a44',4);
 for(let i=-20;i<1940;i+=92)ln(P(p=>{p.moveTo(i,46);p.bezierCurveTo(i+34,46,i+34,8,i+62,10);p.bezierCurveTo(i+86,12,i+82,38,i+64,34);p.bezierCurveTo(i+54,30,i+60,20,i+68,24)}),'#9db7ae',5);
 for(const [x,y,a,b] of [[90,300,130,240],[1810,180,150,170],[1700,760,170,130],[240,900,190,90]]){g.fillStyle='rgba(40,70,58,.22)';g.fill(blob(x,y,a,b,r,13));g.fillStyle='rgba(40,70,58,.18)';g.fill(blob(x,y+20,a*.6,b*.6,r,11))}
 // copper pipes: they come down both sides to two taps, long dry
 for(const s of[0,1])at(s?1920:0,0,()=>{const d=P(p=>{p.moveTo(90,-80);p.lineTo(90,820);p.quadraticCurveTo(90,862,136,862);p.lineTo(420,862)});ln(d,INK,46);ln(d,'#8a4f2c',34);ln(P(p=>{p.moveTo(81,-80);p.lineTo(81,820);p.quadraticCurveTo(84,853,136,853);p.lineTo(420,853)}),'#c07a48',7);
  for(const y of[96,430,700]){sh(RR(58,y,64,30,6),'#6d3b20',6);sh(P(p=>p.arc(70,y+15,4,0,7)),'#d49a64',0);sh(P(p=>p.arc(110,y+15,4,0,7)),'#d49a64',0)}
  for(const [x,y,w,h] of[[90,240,9,40],[92,560,10,56],[90,790,11,24],[280,866,40,8]]){g.fillStyle='rgba(98,176,146,.75)';g.fill(blob(x,y,w,h,r))}},0,s?-1:1,1);
 // the mirror's shadow on the wall
 g.fillStyle='rgba(6,8,16,.45)';g.fill(RR(X+14,Y+26,W+6,H+10,26))},
reflection(){onGlass(()=>{
  // what it shows: the room behind you
  tiles(gx,gy-20,gw,gh+40,38,8,['#5c6b6a','#6c7a76'],'#3d4a4a');
  g.fillStyle=grad(0,gy,0,gy+gh,'rgba(14,30,40,.55)','rgba(14,30,40,.2)');g.fillRect(gx,gy,gw,gh);
  sh(P(p=>{p.moveTo(1235,gy+gh+20);p.lineTo(1235,gy+200);p.arc(1330,gy+200,95,Math.PI,0);p.lineTo(1425,gy+gh+20);p.closePath()}),'#0d141b',14,'#33403f');
  sh(P(p=>{p.moveTo(1235,gy+gh+20);p.lineTo(1235,gy+200);p.arc(1330,gy+200,95,Math.PI,0);p.lineTo(1425,gy+gh+20)}),null,4,'#7d8a83');
  g.fillStyle=rad(1330,gy+330,10,120,'rgba(255,180,90,.35)','rgba(255,180,90,0)');g.fillRect(1200,gy+180,260,360);
  // the tub, far behind
  sh(RR(470,gy+gh-150,330,190,34),'#8b9490',7);sh(RR(456,gy+gh-166,358,40,18),'#a9b0a8',7);ln(poly([[760,gy+gh-166],[760,gy+gh-250],[700,gy+gh-250]],false),INK,22);ln(poly([[760,gy+gh-166],[760,gy+gh-250],[700,gy+gh-250]],false),'#8a4f2c',13);
  g.fillStyle='rgba(16,34,44,.4)';g.fillRect(gx,gy,gw,gh);
})},
glass(){onGlass(()=>{
  // the shine, and the silver gone at the edges
  for(const [x,w] of[[520,60],[610,18],[1290,90],[1410,24]]){g.fillStyle='rgba(225,245,245,.11)';g.fill(poly([[x+170,gy],[x+170+w,gy],[x-90+w,gy+gh],[x-90,gy+gh]]))}
  const q=rng(5);
  for(let i=0;i<150;i++){const s=Math.floor(q()*4),t=q(),m=q()*q()*34;const x=s<2?gx+t*gw:(s==2?gx+m:gx+gw-m),y=s<2?(s?gy+m:gy+gh-m):gy+t*gh;g.fillStyle=`rgba(24,26,24,${.25+.4*q()})`;g.fill(blob(x,y,4+q()*20,3+q()*13,q,8))}
  // a crack at one corner
  const C=[gx+gw,gy+gh-120];for(const a of[[[-46,20],[-80,70],[-70,130]],[[-60,-16],[-130,4],[-190,70],[-200,130]],[[-46,20],[-110,48],[-140,125]]])ln(poly([C,...a.map(d=>[C[0]+d[0],C[1]+d[1]])],false),'rgba(240,250,250,.75)',2.5);
  // the frame's shadow on the glass
  g.fillStyle=grad(0,gy,0,gy+34,'rgba(6,8,14,.6)','rgba(6,8,14,0)');g.fillRect(gx,gy,gw,34);g.fillStyle=grad(gx,0,gx+26,0,'rgba(6,8,14,.5)','rgba(6,8,14,0)');g.fillRect(gx,gy,26,gh)
})},
frame(){const r=rng(11);
 // ---- the frame, band by band
 const band=(i,w,c)=>{const p=P(p=>{p.roundRect(X+i,Y+i,W-2*i,H-2*i,Math.max(3,24-i/3));p.roundRect(X+i+w,Y+i+w,W-2*(i+w),H-2*(i+w),Math.max(3,20-i/3))});g.fillStyle=c;g.fill(p,'evenodd');g.lineWidth=5;g.strokeStyle=INK;g.stroke(p)};
 band(0,16,grad(0,Y,0,Y+H,'#e0b758','#a87a2c'));band(16,46,grad(0,Y,0,Y+H,'#8a6426','#6d4c1c'));band(62,22,grad(0,Y,0,Y+H,'#d8ae4e','#94692a'));
 // running waves along the hollow band; beads on the inner one
 const sides=(inset,step,f)=>{const w=W-2*inset,h=H-2*inset;for(const [L,x,y,a] of[[w,X+inset,Y+inset,0],[h,X+W-inset,Y+inset,Math.PI/2],[w,X+W-inset,Y+H-inset,Math.PI],[h,X+inset,Y+H-inset,-Math.PI/2]]){const n=Math.floor((L-130)/step),o=(L-n*step)/2;for(let i=0;i<n;i++)at(x,y,()=>at(o+(i+.5)*step,0,()=>f(i)),a)}};
 sides(39,64,()=>{const w=P(p=>{p.moveTo(-32,15);p.bezierCurveTo(-8,15,-10,-16,10,-15);p.bezierCurveTo(28,-14,26,8,12,6);p.bezierCurveTo(3,4,6,-5,13,-4)});ln(w,INK,13);ln(w,'#e6bf62',7)});
 sides(73,27,()=>{sh(P(p=>p.arc(0,0,7.5,0,7)),'#f0cf7c',3.5);sh(P(p=>p.arc(-2,-2.5,2.4,0,7)),'#fff3c9',0)});
 // corners: a shell on a boss
 const shell=(s,n=7)=>{const R=s;const f=P(p=>{p.moveTo(-R*.26,R*.5);for(let i=0;i<n;i++){const a0=-Math.PI+.12+(Math.PI-.24)*i/n,a1=-Math.PI+.12+(Math.PI-.24)*(i+1)/n,am=(a0+a1)/2;p.lineTo(Math.cos(a0)*R*.93,Math.sin(a0)*R*.93);p.quadraticCurveTo(Math.cos(am)*R*1.16,Math.sin(am)*R*1.16,Math.cos(a1)*R*.93,Math.sin(a1)*R*.93)}p.lineTo(R*.26,R*.5);p.closePath()});sh(f,grad(0,-R,0,R*.5,'#f3d37f','#b07f30'),6);
  for(let i=1;i<n;i++){const a=-Math.PI+.12+(Math.PI-.24)*i/n;ln(poly([[Math.cos(a)*R*.12,R*.38],[Math.cos(a)*R*.86,Math.sin(a)*R*.86]],false),'#7a5520',4)}
  sh(RR(-R*.36,R*.4,R*.72,R*.24,R*.1),'#d9ad4c',5)};
 for(const [x,y,a] of[[X+38,Y+38,-Math.PI/4],[X+W-38,Y+38,Math.PI/4],[X+W-38,Y+H-38,Math.PI*.75],[X+38,Y+H-38,-Math.PI*.75]])at(x,y,()=>{sh(P(p=>p.arc(0,4,58,0,7)),'#7d591f',6);at(0,6,()=>shell(48,6))},a);
 // the crest: two fish about an open book, over a wave
 const fish=()=>{sh(P(p=>{p.moveTo(-150,14);p.bezierCurveTo(-120,-56,-30,-58,22,-14);p.bezierCurveTo(52,8,86,6,104,-34);p.bezierCurveTo(128,-22,136,8,118,34);p.bezierCurveTo(96,54,52,48,14,40);p.bezierCurveTo(-50,58,-124,56,-150,14);p.closePath()}),grad(0,-50,0,50,'#efcb72','#a4752b'),6);
  ln(P(p=>p.arc(-84,4,34,-1.1,1.1)),'#7a5520',5);sh(P(p=>p.arc(-108,-8,7,0,7)),INK,0);for(const [x,y] of[[-30,-14],[-6,-2],[-34,12],[-8,22],[18,14]])ln(P(p=>p.arc(x,y,12,-1.2,1.2)),'#7a5520',4);sh(P(p=>{p.moveTo(-60,-40);p.quadraticCurveTo(-30,-78,8,-56);p.lineTo(10,-20);p.closePath()}),'#c8983d',5)};
 for(const s of[-1,1])at(960+s*225,Y+4,fish,s*.07,-s*-.98*(1),.98);
 at(960,Y+16,()=>shell(104,9));
 at(960,Y+28,()=>{for(const s of[-1,1])at(0,0,()=>sh(P(p=>{p.moveTo(0,-24);p.quadraticCurveTo(30,-44,66,-30);p.lineTo(66,24);p.quadraticCurveTo(30,12,0,30);p.closePath()}),'#ead9a8',5),0,s,1);for(const s of[-1,1])for(const y of[-14,0])ln(poly([[s*14,y-4],[s*52,y-8]],false),'#a98b52',3.5)});
 // the foot: a plaque worn smooth
 at(960,Y+H-30,()=>{sh(P(p=>{p.moveTo(-150,-20);p.quadraticCurveTo(0,-44,150,-20);p.lineTo(176,10);p.lineTo(150,38);p.quadraticCurveTo(0,58,-150,38);p.lineTo(-176,10);p.closePath()}),grad(0,-40,0,50,'#e2b957','#9a6e2a'),6);for(let i=0;i<5;i++)at(-96+i*46,14,()=>ln(P(p=>{p.moveTo(-22,12);p.bezierCurveTo(-4,12,-6,-14,10,-13);p.bezierCurveTo(24,-12,22,6,11,5);p.bezierCurveTo(4,4,6,-3,12,-3)}),'#7a5520',5));ln(P(p=>{p.moveTo(-110,-10);p.quadraticCurveTo(0,-28,110,-10)}),'#fbe6a6',4)});
 // verdigris: in the hollows, and running down from them
 const v=rng(21);sv(()=>{g.clip(P(p=>{p.roundRect(X,Y,W,H,24);p.roundRect(gx,gy,gw,gh,8)}),'evenodd');for(let k=0;k<46;k++){const c=[[X+40,Y+200],[X+40,Y+470],[X+300,Y+38],[X+W-40,Y+320],[X+W-40,Y+H-170],[X+330,Y+H-38],[X+W-340,Y+H-38],[X+W-250,Y+38]][k%8],x=c[0]+(v()-.5)*90,y=c[1]+(v()-.5)*90;g.fillStyle=`rgba(${88+v()*50|0},${166+v()*36|0},${142+v()*30|0},.5)`;g.fill(blob(x,y,4+v()*15,3+v()*9,v,9));if(v()<.35)ln(poly([[x,y],[x,y+12+v()*30]],false),'rgba(96,178,150,.45)',4)}});
 // ---- the stone shelf and what they left on it
 g.fillStyle='rgba(6,8,16,.4)';g.fillRect(166,958,1590,40);
 sh(RR(150,880,1620,74,10),grad(0,880,0,954,'#c2beaa','#8d8a7a'),7);ln(poly([[166,898],[1756,898]],false),'rgba(255,250,225,.5)',5);
 for(const x of[430,960,1500])ln(poly([[x,884],[x-5,950]],false),'#6c685c',4);ln(poly([[690,952],[704,926],[694,908]],false),'#6c685c',3.5);
 for(const x of[250,1670])sh(P(p=>{p.moveTo(x-44,956);p.lineTo(x+44,956);p.quadraticCurveTo(x+36,1010,x,1040);p.quadraticCurveTo(x-36,1010,x-44,956);p.closePath()}),'#9d9988',7);
 const cand=(x,h)=>{sh(P(p=>p.ellipse(x,882,44,10,0,0,7)),'#b88a3a',5);sh(P(p=>{p.moveTo(x-22,880);p.lineTo(x-20,880-h);p.quadraticCurveTo(x-6,868-h,x+8,882-h);p.lineTo(x+20,876-h);p.lineTo(x+24,880);p.closePath()}),'#e6dcc0',5);ln(poly([[x+2,878-h],[x+7,862-h]],false),INK,5);ln(poly([[x-11,870],[x-11,896-h]],false),'#fffbe8',5)};
 cand(216,86);cand(290,46);cand(1706,64);
 at(1590,880,()=>{sh(P(p=>{p.moveTo(-40,0);p.bezierCurveTo(-74,-44,-44,-84,-22,-96);p.lineTo(-26,-122);p.lineTo(30,-122);p.lineTo(22,-96);p.bezierCurveTo(44,-84,74,-44,40,0);p.closePath()}),grad(-60,0,60,0,'#7fa0a6','#4f6d76'),6);ln(P(p=>{p.moveTo(30,-112);p.bezierCurveTo(84,-112,76,-40,54,-34)}),INK,18);ln(P(p=>{p.moveTo(30,-112);p.bezierCurveTo(84,-112,76,-40,54,-34)}),'#5f7f88',8);ln(P(p=>{p.moveTo(-50,-46);p.quadraticCurveTo(0,-30,50,-46)}),'#d9e3dc',5)});
 at(440,880,()=>{sh(RR(-66,-26,132,26,8),'#d8cfb8',5);sh(RR(-60,-48,124,24,8),'#c0a98e',5);ln(poly([[-54,-13],[60,-13]],false),'#a59a80',3);sh(RR(-22,-68,58,22,10),'#cbb7a0',5)});
 at(1350,872,()=>{shell(40,7);sh(P(p=>p.ellipse(0,14,46,10,0,0,7)),'#b07f30',5)});at(1255,880,()=>sh(RR(-34,-22,68,22,11),'#dccdb0',5));
}};
