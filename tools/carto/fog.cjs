// Odo's caravan in the fog (v0.207), from the Cartographer's drawing of it: node tools/carto/fog.cjs <the Cartographer's encargos folder> [ending ... | bits]
// Each ending (a folder name of its delivery, entrega/niebla) becomes, in godot/assets/fog/:
//   <ending>.frames, <ending>-top.frames   what happens under the fog and over it, as slide.cjs writes them (world/slide_film.gd)
//   <ending>-ground.webp, <ending>-over.webp   what stays; <ending>.json where (84 pixels a square), and how the caravan goes, twenty times a second: cart and mule [x, y, turn], Odo [x, y]
//   <ending>.thick.frames    how thick the fog is, ten times a second: a line that says [wide, high, how many, squares a step, x, y of the first], and then a byte each (255 = 2)
//   bits: cart (4), mule (8), shafts, flame (12) and ball (24), the pieces that never keep still
// The fog itself is not in them: world/fog.gdshader paints it live. What guards the edge goes along the real lip of the crack (LIP), which is further off than in the drawing.
// An ending with two names is a pair of conjurings. Ours: "grietas" and "cuchillas", what earth and steel do thrown as spells, which is not what the book does.
const fs = require('node:fs'), path = require('node:path');
const { launch } = require('../pw.cjs');
const [src, ...want] = process.argv.slice(2);
if (!src) { console.error("Usage: node tools/carto/fog.cjs <the Cartographer's encargos folder> [ending ... | bits]"); process.exit(1); }
const OUT = process.env.OUT || path.join(__dirname, '../../godot/assets/fog'), FPS = 30, BLOCK = 32, PX = 84, BOX = [14.6, 11.8], MID = [7, 3.6], GRID = [56, 43, .5, -13.75, -9.75];
// ending: [its drawing, seconds of it, does its far edge melt away, is there anything over the fog, does what is over the fog stay]
const KEYS = { acero: ['b_steel', 5.9, 0, 1, 1], tierra: ['b_earth', 5.9, 0, 1, 1], planta: ['b_plant', 5.9, 0, 1, 1], viento: ['b_wind', 5.6, 0, 1], fuego: ['b_fire', 5.8, 0, 1], rayo: ['b_bolt', 5.6, 0, 1],
  hielo: ['b_frost', 5.7, 1, 1, 1], agua: ['b_water', 4.5, 0, 1], vapor: ['b_steam', 4.5, 0, 1], arena: ['b_sand', 4.5, 1, 1], absorber: ['b_take', 6.5], grietas: ['b_crack', 3], cuchillas: ['b_blade', 3],
  'arena-agua': ['b_xwater', 6.2, 1, 1], 'fuego-viento': ['b_xwind', 6.2, 0, 1] };
const LIP = `const LIP_=[[-12,8.2],[-5.8,7.1],[-2.4,7.4],[2.7,6.7],[7,7.5],[13.2,8.7]], eY0=x=>{ let i=0; while(i<LIP_.length-2&&LIP_[i+1][0]<x) i++; const [a,b]=[LIP_[i],LIP_[i+1]]; return lerp(a[1],b[1],(x-a[0])/(b[0]-a[0]))-.42; }, eY=x=>{ let y=0; for(let i=-3;i<=3;i++) y+=eY0(x+i*.16); return y/7+.03*Math.sin(x*1.1+1); }, eA=x=>Math.atan((eY(x+.1)-eY(x-.1))/.2), awayE=(x,T=1.35)=>Math.max(.05,.06+T*(x+5.2)/11);`;
const OURS = `
/* ---------- earth thrown at it: the ground cracks, and nobody dares take a step ---------- */
const CRK5=[[-2.3,-.3],[-.4,.5],[1.5,-.2],[3,.6],[.6,2.9],[-3.4,2.6]];
fogScene('b_crack',{el:'earth',L:4.2,to:null,A:s=>afraid(s,.5),D:(s,t)=>(x,y)=>D0+.8*eio(seg(s,.3,2.6)),
  ground(g,s){ for(const [i,[x,y]] of CRK5.entries()){ const T=.08*i,k=eo(seg(s,T,T+.35)); if(k<=0) continue; for(let b=0;b<4;b++){ const a=x*7+b*1.6,l=(.55+.5*rnd(b+x*3))*k,P=zig(x,y,x+Math.cos(a)*l,y+Math.sin(a)*l*.9,b+Math.round(x*9)+40,.14,6); rib(g,P,p=>.07*C*(1-p)+1.3,'#4a3520'); rib(g,P,p=>.045*C*(1-p)+.5,'#0f0906'); } clodsE(g,x,y,seg(s,T,T+.4),x*9+40,.34,9); } } });
/* ---------- steel thrown at it: blades that fall flat in the grass, where nobody will see them ---------- */
const BLD5=Array.from({length:15},(_,i)=>({x:-4.6+.68*i+.3*(rnd(i*3)-.5),y:i%3?1.55+1.5*rnd(i*7):-1.75-.7*rnd(i*5),a:rnd(i*9)*6.3,T:.05+.05*i,i}));
fogScene('b_blade',{el:'steel',L:4.2,to:null,A:s=>afraid(s,.5),D:(s,t)=>(x,y)=>D0+.7*eio(seg(s,.3,2.6)),
  ground(g,s){ for(const q of BLD5){ const u=seg(s,q.T,q.T+.16); if(u<=0) continue; const z=1+.5*(1-u),c=Math.cos(q.a),n=Math.sin(q.a),l=.3*z,w=.05*z,at=(a,b,o=0)=>[(q.x+a*c-b*n+o)*C,(q.y+a*n+b*c+o*.8)*C],SH=[at(-l,0),at(-l*.7,w),at(l*.6,w*.8),at(l,0),at(l*.6,-w*.8),at(-l*.7,-w)];
    al(g,.35*u,()=>poly(g,SH.map(p=>[p[0]+4,p[1]+4]),'#14100a')); al(g,u,()=>{ poly(g,SH,'#1b222b'); const IN=[at(-l*.9,0),at(-l*.66,w*.6),at(l*.56,w*.5),at(l*.9,0)]; poly(g,IN,'#8b9cae'); poly(g,[at(-l*.9,0),at(-l*.66,-w*.6),at(l*.56,-w*.5),at(l*.9,0)],'#e4edf4'); }); } } });
`;

(async () => {
  const S = path.join(src, 'arcanum-conjuros/src'), H = path.join(src, 'arcanum-hechizos/src'), B = path.join(src, 'arcanum-conjuros/bg'), read = (d, f) => fs.readFileSync(path.join(d, f), 'utf8');
  const only = (s, a, b) => { if (s.split(a).length !== 2) throw new Error('not found once: ' + a.slice(0, 70)); return s.replace(a, () => b); };
  let js = [read(H, 'base.js'), read(H, 'braid.js'), ...['core.js', 'solids.js', 'soft.js', 'camp.js', 'lights.js', 'rocks.js', 'rocks2.js', 'cart.js', 'well.js', 'wellends.js', 'field.js', 'fieldends.js'].map(f => read(S, f))].join('\n');
  js = only(js, 'C=112, W=7*C, H=4.3*C|0', `C=76, W=${BOX[0]}*C|0, H=${BOX[1]}*C|0`);
  js = only(js, 'const RO=[4.72,3.35], RA=-.13', `const RO=[${MID}], RA=0`);
  let k = read(S, 'fog.js');
  // the real lip, and what guards it all along
  k = k.replace(/const eY=x=>.*\n/, () => LIP + '\n');
  k = only(k, 'Array.from({length:12},(_,i)=>{ const x=-4.15+.92*i;', 'Array.from({length:14},(_,i)=>{ const x=-5.5+.92*i;');
  k = only(k, 'let x=-4.5; for(let i=0;x<5.6;i++)', 'let x=-5.6; for(let i=0;x<6.6;i++)');
  k = only(k, 'let x=-4.5; for(let i=0;x<5.7;i++)', 'let x=-5.6; for(let i=0;x<6.7;i++)');
  k = only(k, 'const x=-4.4+8.8*rnd(i*3.1),T=', 'const x=-5.5+12*rnd(i*3.1),T=');
  // the glaze and its rime reach as far as the edge
  k = only(k, 'Array.from({length:580},(_,i)=>({x:-4.6+10.3*rnd(i*3.13),y:-1.6+5.35*rnd(i*7.37)', 'Array.from({length:1100},(_,i)=>({x:-5.4+11.6*rnd(i*3.13),y:-2.6+9.6*rnd(i*7.37)');
  k = only(k, 'Array.from({length:26},(_,i)=>{ const x=-4.3+9.4*rnd(i*3.9+1),y=-1.3+4.4*rnd(i*7.1+2)', 'Array.from({length:48},(_,i)=>{ const x=-5+10.6*rnd(i*3.9+1),y=-2+8.4*rnd(i*7.1+2)');
  k = only(k, 'for(let i=0;i<16;i++) al(g,.3,()=>clumpy(g,-4.4+.62*i,-1+4*rnd(i*5.3)', 'for(let i=0;i<34;i++) al(g,.3,()=>clumpy(g,-5+.31*i,-2+8*rnd(i*5.3)');
  k = only(k, 'for(let i=0;i<15;i++){ const x=-4.3+.66*i,y=-1+3.9*rnd(i*7.7)', 'for(let i=0;i<26;i++){ const x=-4.8+.4*i,y=-1.8+7.4*rnd(i*7.7)');
  k = only(k, 'for(let x=-5;x<=6.5;x+=.25) g.lineTo(x*C', 'for(let x=-9;x<=9;x+=.25) g.lineTo(x*C');
  k = only(k, "g.fillRect(-9*C,-4*C,20*C,10*C); }); for(let i=0", "g.fillRect(-9*C,-4*C,20*C,14*C); }); for(let i=0");
  // (nothing shimmers or sways by itself: the whole sheet would change in every drawing)
  k = only(k, 'Math.sin(t*1.5-x*1.2)', 'Math.sin(1.3-x*1.2)');
  k = only(k, '+.05*Math.sin(t*1.6+q.sd+i); leafF', '; leafF');
  k = only(k, 'g.rect(-6*C,-4*C,14*C,(4+3.35)*C)', 'g.rect(-9*C,-4*C,18*C,10.6*C)');
  k = only(k, 'for(let i=0;i<110;i++){ const x=-4.4+9*rnd(i*3.7),y=-1.3+4.7*rnd(i*9.1)', 'for(let i=0;i<190;i++){ const x=-5.2+11*rnd(i*3.7),y=-2+8*rnd(i*9.1)');
  // the breeze comes in where the thread arrives; the ball of light is made where it arrives, and is the game's once it is there
  k = only(k, '[[-7.5,1.45],[-6.2,1.45],[-4.9,1.5],[-3.6,1.66]]', '[[-5.6,1.5],[-4.6,1.54],[-3.6,1.66]]');
  k = only(k, 'if(s<.46){ const a=[YG[0]+.5,YG[1]]', 'if(0){ const a=[YG[0]+.5,YG[1]]');
  // (your hands are wherever you are: the threads of fog that run to them are the game's)
  k = only(k, '||Math.hypot(x-YG[0],y-YG[1])<.7) continue;', ') continue;');
  // two conjurings: as far as our edge, and nothing later than the drawing lasts; the breeze comes in where the thread arrives, and nobody stands in the rain but you
  let two = read(S, 'fogpair.js');
  two = only(two, 'xrT=(x,y)=>.12+.31*Math.hypot(x-XR0[0],(y-XR0[1])*1.1)+.5*(fbm(x*.9+5,y*.9+2)-.5)', 'xrT=(x,y)=>Math.min(3.9,.12+.31*Math.hypot(x-XR0[0],(y-XR0[1])*1.1)+.5*(fbm(x*.9+5,y*.9+2)-.5))');
  two = only(two, 'Array.from({length:380},(_,i)=>{ const x=-4.6+10.2*rnd(i*3.13+1),y=-1.6+5.3*rnd(i*7.7+2)', 'Array.from({length:760},(_,i)=>{ const x=-5.6+12.2*rnd(i*3.13+1),y=-2.4+9.2*rnd(i*7.7+2)');
  two = only(two, 'Array.from({length:78},(_,i)=>{ const x=-4.7+10.3*((i%13)+.5+.9*(rnd(i*3)-.5))/13,y=-1.5+4.9*((i/13|0)+.5+.9*(rnd(i*7)-.5))/6', 'Array.from({length:240},(_,i)=>{ const x=-5.6+12*rnd(i*3.7+2),y=-2.3+9*((i*.618+.2)%1)');
  two = only(two, 'r:.3+.34*rnd(i*5),T:xrT(x,y)+.45}; }).filter(q=>', 'r:.3+.42*rnd(i*5),T:xrT(x,y)+.45}; }).filter(q=>XIN(q)&&');
  two = only(two, '}).filter(q=>q.y<eY(q.x)+.1);', '}).filter(q=>XIN(q)&&q.y<eY(q.x)+.1);');
  // (no square patch of mud: round, and uneven)
  two = 'const XIN=q=>((q.x-.4)/6.1)**2+((q.y-2.4)/5.2)**2+.9*(fbm(q.x*.7+4,q.y*.7+1)-.5)<.95;\n' + two;
  two = only(two, '[1.1,3.0,.34,.15]]', '[1.1,3.0,.34,.15],[-1.9,4.6,.5,.2],[3.2,4.4,.42,.18],[.4,5.5,.36,.14]]');
  two = only(two, 'Array.from({length:9},(_,i)=>{ const x=-4+1.02*i+.3*(rnd(i*3)-.5),y0=1.5+.7*rnd(i*7)', 'Array.from({length:11},(_,i)=>{ const x=-4.9+1.05*i+.3*(rnd(i*3)-.5),y0=4.1+.9*rnd(i*7)');
  two = only(two, 'g.rect(-6*C,-4*C,14*C,11*C); const N=72;', 'g.rect(-9*C,-5*C,19*C,15*C); const N=72;');
  two = only(two, 'for(;d<8;d+=.1)', 'for(;d<14;d+=.1)');
  two = only(two, 'rainG(g,t,{n:760,box:[-4.6,-1.6,5.8,5.3]', 'rainG(g,t,{n:1500,box:[-6.2,-2.9,6.9,7.4]');
  two = only(two, 'Math.hypot(x-YG[0],y-YG[1])<.55?0:seg(s,xrT', 'seg(s,xrT');
  two = only(two, 'const XWH=[YG[0]+.5,YG[1]], xwT=(x,y)=>.2+.27*Math.hypot(x-XWH[0],(y-XWH[1])*(y<XWH[1]?1.15:.9))+.34*(fbm(x*.9+11,y*.9+4)-.5)+.28*Math.max(0,y-2.6);', 'const XWH=[-5.5,1.5], xwT=(x,y)=>Math.min(3.9,.1+.25*Math.hypot(x-XWH[0],(y-XWH[1])*(y<XWH[1]?1.15:.9))+.34*(fbm(x*.9+11,y*.9+4)-.5)+.12*Math.max(0,y-2.6));');
  two = only(two, 'Array.from({length:46},', 'Array.from({length:76},');
  two = only(two, ':-3+8*((i*.618)%1),y=h?', ':-4.6+10.6*((i*.618)%1),y=h?');
  two = only(two, ':-1.3+4.5*rnd(i*7.3)', ':-2.1+8.2*rnd(i*7.3)');
  two = only(two, 'Array.from({length:110},(_,i)=>{ const x=-4+8.6*rnd(i*3.7),y=-1.5+4.6*rnd(i*8.3)', 'Array.from({length:210},(_,i)=>{ const x=-5+11*rnd(i*3.7),y=-2.2+8.6*rnd(i*8.3)');
  // the posts, the kerb and the hedge are seen through the fog while there is any: no less than that
  const br = await launch();
  try {
    const p = await br.newPage(), errs = []; p.on('pageerror', e => errs.push(e.message));
    await p.evaluate(async L => { for (const [n, u] of L) { const i = new Image(); i.src = 'data:image/png;base64,' + u; await i.decode(); window[n] = i; } }, [['GRASS', 'crag.png'], ['CART', 'cart.png'], ['MULE', 'mule.png'], ...fs.readdirSync(B).filter(f => f.startsWith('p-')).map(f => ['P_' + f.slice(2, -4), f])].map(([n, f]) => [n, fs.readFileSync(path.join(B, f)).toString('base64')]));
    await p.addScriptTag({ content: 'window.NOWJ={};window.BARE=1;' + js + '\n' + k + '\n' + read(S, 'rain.js') + '\n' + two + OURS + `
      /* the layers of each drawing are let go as soon as it is done, or the page runs out of memory */ const make=document.createElement.bind(document); for(const q of Object.values(X)){ const d=q.draw; q.draw=(g,t)=>{ const L=[]; document.createElement=n=>{ const e=make(n); if(n==='canvas') L.push(e); return e; }; d(g,t); document.createElement=make; for(const c of L) if(c.width===g.canvas.width&&c.height===g.canvas.height) c.width=c.height=0; }; }
      const P_=${PX},Z_=P_/C,CW=Math.round(${BOX[0]}*P_),CH=Math.round(${BOX[1]}*P_),CV_=caravan;
      window.blob=(c,q)=>new Promise(r=>c.toBlob(async b=>{ const u=new Uint8Array(await b.arrayBuffer()); let s=''; for(let i=0;i<u.length;i+=32768) s+=String.fromCharCode(...u.subarray(i,i+32768)); r(btoa(s)); },'image/webp',q));
      /* the sheet has an end: what fills it all melts away before it */
      const meltAway=c=>{ if(!window.SOFT_){ const w=CW/8|0,h=CH/8|0,m=mk(w,h),q=m.getContext('2d'),I=q.createImageData(w,h); for(let j=0;j<h;j++) for(let i=0;i<w;i++){ const x=(i+.5)*8/P_,y=(j+.5)*8/P_,d=Math.min(x,${BOX[0]}-x,y,(${BOX[1]}-y)*(window.KEY_==='b_frost'?9:1)),n=.9*(fbm(x*1.1,y*1.1+4)-.5); if(window.KEY_==='b_frost'){ /* ice: a shore of bays and points, round, and sharper */ const u=Math.abs(x-7.3)/7.3,v=y<5.5?(5.5-y)/5.5:0; I.data[(j*w+i)*4+3]=255*st(.3,.75,(1-Math.pow(u**2.6+v**2.6,1/2.6))*6+3.4*(fbm(x*.55+3,y*.55+8)-.5)+1.1*(fbm(x*2.3,y*2.3)-.5)-1.5*Math.max(0,u-.72)/.28); continue; } I.data[(j*w+i)*4+3]=255*st(.15,1.9,d+n); } q.putImageData(I,0,0); window.SOFT_=m; } const g=c.getContext('2d'); g.save(); g.setTransform(1,0,0,1,0,0); g.globalCompositeOperation='destination-in'; g.imageSmoothingQuality='high'; g.drawImage(window.SOFT_,0,0,CW,CH); g.restore(); return c; };
      const pic=(k,t,l)=>{ const c=mk(CW,CH),g=c.getContext('2d',{willReadFrequently:true}); ZM=Z_; g.scale(Z_,Z_); caravan=()=>{}; for(const a of l){ window.LAY=a; g.save(); X[k].draw(g,t); g.restore(); } window.LAY=null; caravan=CV_; return window.MELT?meltAway(c):c; };
      window.FRAMES=async(k,a,b,n,B,l)=>{ const cols=Math.ceil(CW/B),rows=Math.ceil(CH/B),out=[]; for(let f=a;f<b;f++){ const c=pic(k,START+f/n+.0001,l),d=new Uint32Array(c.getContext('2d').getImageData(0,0,CW,CH).data.buffer),old=window.LAST_,L=[]; for(let y=0;y<rows;y++) for(let x=0;x<cols;x++){ let on=!old; for(let j=y*B;!on&&j<Math.min(CH,y*B+B);j++) for(let i=x*B;i<Math.min(CW,x*B+B);i++) if(d[j*CW+i]!==old[j*CW+i]){ on=1; break; } if(on) L.push(y*cols+x); } window.LAST_=d; if(!L.length){ out.push([[],'']); continue; }
        const m=mk(CW,CH),q=m.getContext('2d'); q.beginPath(); for(const i of L) q.rect((i%cols)*B-4,Math.floor(i/cols)*B-4,B+8,B+8); q.clip(); q.drawImage(c,0,0); out.push([L,await blob(m,.84)]); } return out; };
      const cut=async a=>{ const d=a.getContext('2d').getImageData(0,0,a.width,a.height).data; let x0=1e9,y0=1e9,x1=-1,y1=-1; for(let y=0;y<a.height;y++) for(let x=0;x<a.width;x++) if(d[(y*a.width+x)*4+3]>2){ x0=Math.min(x0,x); x1=Math.max(x1,x); y0=Math.min(y0,y); y1=Math.max(y1,y); } if(x1<0) return null; x0=Math.max(0,x0-2); y0=Math.max(0,y0-2); x1=Math.min(a.width-1,x1+2); y1=Math.min(a.height-1,y1+2); const c=mk(x1-x0+1,y1-y0+1); c.getContext('2d').drawImage(a,-x0,-y0); return [[+((x0+c.width/2)/P_).toFixed(3),+((y0+c.height/2)/P_).toFixed(3)],await blob(c,.92)]; };
      window.LAYER=(k,t,l)=>cut(pic(k,t,l));
      const r3=v=>+(+v).toFixed(3), GLOW_=glowC; glowC=(...a)=>window.DULL||GLOW_(...a);
      window.MOVE=(k,secs)=>{ const J={cart:[],mule:[],odo:[]},g=mk(8,8).getContext('2d'); for(let i=0;i<=secs*20;i++){ window.SEE={}; CV_(g,START+i/20,i/20,i||X[k].o.pre?X[k].o.A(i/20,START+i/20):{},1); for(const n in J) J[n].push(SEE[n].map(r3)); } window.SEE=null; return J; };
      window.THICK=(k,secs,[w,h,d,x0,y0])=>{ const n=Math.round(secs*10)+1,u=new Uint8Array(w*h*n); for(let f=0;f<n;f++){ const D=X[k].o.D(f/10,START+f/10); for(let j=0;j<h;j++) for(let i=0;i<w;i++) u[(f*h+j)*w+i]=Math.round(cl(D(x0+i*d,y0+j*d)/2)*255); } let s=''; for(let i=0;i<u.length;i+=32768) s+=String.fromCharCode(...u.subarray(i,i+32768)); return [n,btoa(s)]; };
      /* the pieces that never keep still: n drawings in a strip of cols; round = the last ones turn into those before the first */
      window.STRIP=(n,w,h,cols,f,round=0)=>{ ZM=Z_; const c=mk(cols*w*P_,Math.ceil(n/cols)*h*P_),g=c.getContext('2d'),one=i=>{ const o=mk(w*P_,h*P_),q=o.getContext('2d'); q.scale(Z_,Z_); q.translate(w/2*C,h/2*C); f(q,i); return o; }; for(let i=0;i<n;i++){ const o=mk(w*P_,h*P_),q=o.getContext('2d'),u=Math.max(0,(i-(n-round)+1)/(round+1)); q.globalCompositeOperation='lighter'; q.globalAlpha=1-u; q.drawImage(one(i),0,0); if(u>0){ q.globalAlpha=u; q.drawImage(one(i-n),0,0); } g.drawImage(o,i%cols*w*P_,Math.floor(i/cols)*h*P_); } return blob(c,.92); };
      window.BITS_={cart:()=>{ cutCart(); return STRIP(4,3.2,2.4,4,(q,i)=>{ const v={x:0,y:0,sink:0,rot:0,up:0,clean:true,pic:CTB,spin:i/4*.17-CX0}; cartShade(q,v); v.spin=i/4*.17+CX0; cartG(q,v,MIRE,1); }); },
        mule:()=>STRIP(8,2.4,2,4,(q,i)=>muleG(q,0,0,i/8*TAU/10,{go:1,rot:0,head:.05*Math.sin(i/8*TAU)})),
        shafts:()=>STRIP(1,2.4,1.6,1,q=>{ q.translate(-(AXL+.05)*C,0); q.drawImage(CTS,-2*C,-1.5*C,4*C,3*C); }),
        flame:()=>STRIP(16,2.6,2.6,4,(q,i)=>{ const t=40+i/14; glowC(q,0,0,1.25,.34+.05*Math.sin(t*9)); flameTop(q,0,0,.37,t,1,{n:8,sd:5}); sparksTop(q,0,0,.3,t,1,{n:5,sd:3}); },6),
        ball:()=>STRIP(24,3.2,3.2,6,(q,i)=>{ q.translate(-BALL[0]*C,-BALL[1]*C); X.b_bolt.o.top(q,20+i/14,20+i/14+START); },8)};0` });
    if (errs.length) throw new Error(errs.join('\n'));
    fs.mkdirSync(OUT, { recursive: true });
    const put = (n, u) => fs.writeFileSync(path.join(OUT, n + '.webp'), Buffer.from(u, 'base64'));
    if (!want.length || want.includes('bits')) for (const n of ['cart', 'mule', 'shafts', 'flame', 'ball']) { put(n, await p.evaluate(n => window.BITS_[n](), n)); console.log(n); }
    for (const [n, [k, secs, soft, top, stays]] of Object.entries(KEYS)) {
      if (want.length && !want.includes(n)) continue;
      await p.evaluate(a => { window.MELT = a[1]; window.KEY_ = a[0]; window.SOFT_ = null; }, [k, soft]);
      const J = await p.evaluate(a => MOVE(...a), [k, secs]), end = secs - 1 / FPS; J.secs = secs; let mb = 0;
      // (fire's flames and the ball of light go on by themselves: bits)
      const a = await p.evaluate(a => { window.DULL = a[3]; const o = LAYER(a[0], START + a[1], a[2]); window.DULL = 0; return o; }, [k, end, n.startsWith('fuego') ? ['suelo'] : ['suelo', 'encima'], n.startsWith('fuego')]); if (a) { J.ground = a[0]; put(n + '-ground', a[1]); }
      if (stays) { const o = await p.evaluate(a => LAYER(a[0], START + a[1], a[2]), [k, end, ['arriba']]); if (o) { J.over = o[0]; put(n + '-over', o[1]); } }
      for (const [file, l] of [['', ['suelo', 'encima']], ...top ? [['-top', ['arriba']]] : []]) {
        await p.evaluate(() => { window.LAST_ = null; });
        const L = [], n_ = Math.round(secs * FPS); for (let f = 0; f < n_; f += 10) L.push(...await p.evaluate(a => FRAMES(...a), [k, f, Math.min(n_, f + 10), FPS, BLOCK, l]));
        const buf = L.map(f => Buffer.from(f[1], 'base64')), wh = await p.evaluate(() => [CW, CH]);
        const head = Buffer.from(JSON.stringify({ fps: FPS, w: wh[0], h: wh[1], px: PX, block: BLOCK, sizes: buf.map(b => b.length), squares: L.map(f => f[0]) }) + '\n');
        fs.writeFileSync(path.join(OUT, n + file + '.frames'), Buffer.concat([head, ...buf])); mb += buf.reduce((a, b) => a + b.length, 0) / 1e6;
      }
      const [many, u] = await p.evaluate(a => THICK(...a), [k, secs, GRID]);
      fs.writeFileSync(path.join(OUT, n + '.thick.frames'), Buffer.concat([Buffer.from(JSON.stringify([GRID[0], GRID[1], many, ...GRID.slice(2)]) + '\n'), Buffer.from(u, 'base64')]));
      J.top = !!top; fs.writeFileSync(path.join(OUT, n + '.json'), JSON.stringify(J));
      console.log(n, secs, 's', mb.toFixed(1), 'MB', Object.keys(J).join(' '));
    }
    if (errs.length) throw new Error(errs.join('\n'));
  } finally { await br.close(); }
})();
