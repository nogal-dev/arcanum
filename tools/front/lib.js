// Stand-in art for the front views, drawn by code: the helpers and the signs (see export.cjs).
const INK='#1b1014'; let g;
const rng=s=>()=>{s|=0;s=s+0x6D2B79F5|0;let t=Math.imul(s^s>>>15,1|s);t=t+Math.imul(t^t>>>7,61|t)^t;return((t^t>>>14)>>>0)/4294967296};
const mix=(a,b,t)=>{const p=h=>[1,3,5].map(i=>parseInt(h.substr(i,2),16)),x=p(a),y=p(b);return '#'+x.map((v,i)=>Math.round(v+(y[i]-v)*t).toString(16).padStart(2,'0')).join('')};
const dk=(c,t)=>mix(c,'#0b0709',t), lt=(c,t)=>mix(c,'#fff4d8',t);
const P=(f)=>{const p=new Path2D();f(p);return p};
const RR=(x,y,w,h,r=0)=>P(p=>p.roundRect(x,y,w,h,r));
const poly=(pts,close=true)=>P(p=>{pts.forEach((q,i)=>i?p.lineTo(...q):p.moveTo(...q));close&&p.closePath()});
function sh(p,fill,lw=5,ink=INK){ if(fill){g.fillStyle=fill;g.fill(p)} if(lw){g.lineWidth=lw;g.lineJoin='round';g.lineCap='round';g.strokeStyle=ink;g.stroke(p)} }
const ln=(p,c,w)=>sh(p,null,w,c);
const sv=(f)=>{g.save();f();g.restore()};
const at=(x,y,f,a=0,sx=1,sy=sx)=>sv(()=>{g.translate(x,y);g.rotate(a);g.scale(sx,sy);f()});
const grad=(x0,y0,x1,y1,...s)=>{const q=g.createLinearGradient(x0,y0,x1,y1);s.forEach((c,i)=>q.addColorStop(i/(s.length-1),c));return q};
const rad=(x,y,r0,r1,...s)=>{const q=g.createRadialGradient(x,y,r0,x,y,r1);s.forEach((c,i)=>q.addColorStop(i/(s.length-1),c));return q};
function blob(x,y,rx,ry,r,n=11){const a=[];for(let i=0;i<n;i++){const t=i/n*6.283,k=.72+r()*.5;a.push([x+Math.cos(t)*rx*k,y+Math.sin(t)*ry*k])}
 return P(p=>{for(let i=0;i<n;i++){const A=a[i],B=a[(i+1)%n],m=[(A[0]+B[0])/2,(A[1]+B[1])/2];i?0:p.moveTo((a[n-1][0]+A[0])/2,(a[n-1][1]+A[1])/2);p.quadraticCurveTo(A[0],A[1],m[0],m[1])}p.closePath()})}
const ring=(cx,cy,rx,ry,a=0,z=6.2832,n=30)=>Array.from({length:n+1},(_,i)=>{const t=a+(z-a)*i/n;return[cx+Math.cos(t)*rx,cy+Math.sin(t)*ry]});
// nine signs in three families that look alike: the bowls, the moons, the tridents. The first stroke is what a breath shows
const cup=(rx,y0,ry)=>[[-rx,y0],...ring(0,y0+.25,rx,ry,Math.PI,0,20),[rx,y0]];
const moonS=(f)=>{const o=ring(.12,0,.78,.86,.95,5.33),n=ring(.5,0,.6,.62,4.42,1.86,24);return [...o,...n,o[0]].map(q=>[q[0]*f,q[1]])};
const page=f=>[[0,-.42],[.2*f,-.56],[.5*f,-.6],[.8*f,-.54],[1*f,-.42],[1*f,.5],[.8*f,.38],[.5*f,.34],[.2*f,.4],[0,.56]];
const SIG={
 book:[page(-1),page(1),[[0,-.42],[0,.56]],[[-.75,-.22],[-.3,-.24]],[[-.75,.06],[-.3,.04]],[[.3,-.24],[.75,-.22]],[[.3,.04],[.75,.06]]],
 cup:[cup(.62,-.75,1.0)],
 horns:[[[-1,-.72],[-.8,-.62],[-.58,-.62],[-.44,-.5],[-.46,-.34],...ring(0,.12,.66,.68,Math.PI*1.2,-.2*Math.PI,26),[.46,-.34],[.44,-.5],[.58,-.62],[.8,-.62],[1,-.72]]],
 goblet:[cup(.62,-.85,.75),[[0,.15],[0,.9]],[[-.4,.9],[.4,.9]]],
 moon:[moonS(1)], moonback:[moonS(-1)], moondot:[moonS(1),ring(.5,0,.12,.12)],
 fork:[cup(.66,-.8,.75),[[0,-.9],[0,.9]]],
 forkbar:[cup(.66,-.8,.75),[[0,-.9],[0,.9]],[[-.42,.52],[.42,.52]]],
 forkdown:[cup(.66,-.8,.75).map(q=>[q[0],-q[1]]),[[0,.9],[0,-.9]]]};
const sig=(k,x,y,r,c,w,only=99)=>at(x,y,()=>SIG[k].slice(0,only).forEach(s=>ln(poly(s.map(q=>[q[0]*r,q[1]*r]),false),c,w)));
// small tiles, uneven, some cracked or missing
function tiles(x,y,w,h,t,sd,cols,joint){const r=rng(sd);g.fillStyle=joint;g.fillRect(x,y,w,h);let row=0;for(let j=y;j<y+h;j+=t,row++)for(let i=x;i<x+w;i+=t){const k=r();if(k<.012){sh(RR(i+3,j+3,t-6,t-6,3),dk(joint,.45),0);continue}
 const c=mix(cols[0],cols[1],r());sh(RR(i+2,j+2,t-4,t-4,5),c,0);sh(RR(i+2,j+2,t-4,5,3),lt(c,.18),0);if(k>.975)ln(poly([[i+4,j+t*.3],[i+t*.45,j+t*.5],[i+t*.6,j+t*.85]],false),dk(c,.45),2.5)}}
// the grimoire, from the bottom edge up (y: its top), its pages blank; and the hands that hold it, sleeve and skin apart
const BW=430;
function grimoire(y){const cx=960;sh(P(p=>{p.moveTo(cx-BW-22,y+30);p.lineTo(cx+BW+22,y+30);p.lineTo(cx+BW+70,1220);p.lineTo(cx-BW-70,1220);p.closePath()}),'#4a2f7a',9);
 for(const s of[-1,1])at(cx,0,()=>{sh(P(p=>{p.moveTo(0,y+34);p.bezierCurveTo(90,y-22,300,y-18,BW,y+12);p.lineTo(BW+42,1220);p.lineTo(0,1220);p.closePath()}),'#f0e3c2',7);
  sh(P(p=>{p.moveTo(0,y+34);p.bezierCurveTo(30,y+12,60,y+4,90,y);p.lineTo(80,1220);p.lineTo(0,1220);p.closePath()}),'rgba(120,80,40,.28)',0)},0,s,1)}
const hands=f=>{for(const s of[-1,1])at(960+s*(BW+44),1030,f,0,s,1)};
const sleeves=()=>hands(()=>{sh(P(p=>{p.moveTo(-10,-30);p.lineTo(150,20);p.lineTo(150,260);p.lineTo(-10,260);p.closePath()}),'#ffffff',11);ln(poly([[12,-18],[14,250]],false),'rgba(0,0,0,.25)',7)});
const skins=()=>hands(()=>{sh(P(p=>p.ellipse(0,0,66,46,-.35,0,7)),'#ffffff',11);sh(P(p=>p.ellipse(-34,-20,30,17,-.5,0,7)),'#ffffff',9)});
