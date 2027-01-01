// Wenna's dry field (v0.205), from the Cartographer's drawing of it: node tools/carto/field.cjs <the Cartographer's encargos folder> [ending ...]
// Each ending (a folder name of its delivery, entrega/campo-seco) becomes, in godot/assets/field/:
//   <ending>.frames         what happens from the spell's arrival until it is over, as slide.cjs writes them (world/slide_film.gd)
//   <ending>-<layer>.webp   how it stays: ground, plants, over; <ending>.json says where (96 pixels a square)
//   <ending>-live-N.webp    the water of the furrows and of the headland, where there is any left running: 30 drawings each, twelve a second; the json says where
//   stuck-ground-N, stuck-plants-N   drier and drier (nobody helps)
// Ours: "deshielo", a frosted field thawed by fire; and what spells do to it, which is not what the book does: "helado" (frost), "barrido" (wind), "segado" (steel).
const fs = require('node:fs'), path = require('node:path');
const { launch } = require('../pw.cjs');
const [src, ...want] = process.argv.slice(2);
if (!src) { console.error("Usage: node tools/carto/field.cjs <the Cartographer's encargos folder> [ending ...]"); process.exit(1); }
const OUT = path.join(__dirname, '../../godot/assets/field'), FPS = 30, BLOCK = 32, PX = 96, LEVELS = 9, LIVE = [30, 12, 7], BOX = [10.4, 7], MID = [5.6, 3.3];
// ending: [its drawing, seconds of it, what runs in it for ever: the headland's spring or the gutter]
const KEYS = { agua: ['f_water', 5.1, 'spring'], acero: ['f_steel', 6.3, 'gutter'], viento: ['f_wind', 4.9], vapor: ['f_steam', 4.9], hielo: ['f_frost', 4.9], planta: ['f_plant', 4.9], tierra: ['f_earth', 4.3], rayo: ['f_bolt', 4.7], fuego: ['f_fire', 4.9], arena: ['f_sand', 4.7], absorber: ['f_take', 4.3], deshielo: ['f_thaw', 4.6], helado: ['f_hoar', 3.2], barrido: ['f_blow', 3.9], segado: ['f_slash', 3] };
const OURS = `
/* ---------- what frost leaves thrown over it: white ground, and needles on the leaves ---------- */
SOIL.rime=['#a9babf','#cbd9dd','#f4fafc','#82959d','#5f727b'];
const HOAR=['#86a3b3','#cfe2ec','#ffffff','#3d5a6b'], hoarT=(x,y)=>.1+.3*Math.hypot(x+2.3,(y-1.8)*.9);
const NDL5=(()=>{ const L=PLTf.map(p=>[p.x,p.y,p.sd,.17]); for(let i=0;i<110;i++) L.push([(rnd(i*3.1+4)-.5)*2*(FW-.15),(rnd(i*7.3+2)-.5)*2*(FH_-.12),100+i,.06+.07*rnd(i*5)]); return L; })();
function needles(g,f){ for(const [x,y,sd,r] of NDL5){ const u=f(x,y); if(u<=.02) continue; const n=sd<100?7:6; for(let i=0;i<n;i++){ const a=i*TAU/n+sd,l=r*u*(.6+.6*rnd(sd*3+i)),P=[0,.5,1].map(q=>[(x+Math.cos(a)*(.02+l*q))*C,(y+Math.sin(a)*(.02+l*q))*C]); rib(g,P,p=>(sd<100?2.3:1.7)*(1-p)*u+.5,'#7fa3b6'); rib(g,P,p=>(sd<100?1.5:1)*(1-p)*u+.25,'#ffffff'); } } }
const iced=(l,u)=>lfCol(l).map((c,i)=>mixc(c,HOAR[i],.8*u));
fieldScene('f_hoar',{el:'frost',L:4.3,to:null,S:s=>({life:p=>p.l0}), plant(p,s){ return {col:iced(p.l0,eio(seg(s,hoarT(p.x,p.y),hoarT(p.x,p.y)+.6)))}; },
  ground(g,s){ maskBed(g,'rime',(x,y)=>after(hoarT,.7)(x,y,s),3,.88); }, low(g,s){ needles(g,(x,y)=>eo(seg(s,hoarT(x,y)+.25,hoarT(x,y)+.8))); } });
/* ---------- and fire over that frost: a low flame that goes across, and the field drinks what it melts ---------- */
const thX=(y,s)=>lerp(-3.3,3.5,seg(s,.05,2.8))+.3*no1(y*1.4+2)+.1*no1(y*4), thT=(x,y)=>.05+2.75*(x+3.3-.3*no1(y*1.4+2)-.1*no1(y*4))/6.8, thawed=s=>(x,y)=>eio(seg(s,thT(x,y)-.3,thT(x,y)+.1));
fieldScene('f_thaw',{el:'fire',L:5.7,to:null,S:s=>({wet:(x,y)=>eio(seg(s,thT(x,y)-.1,thT(x,y)+.5)),life:drink((p,s)=>after(thT,1.2)(p.x,p.y,s),.8)}),
  plant(p,s){ const u=1-thawed(s)(p.x,p.y); return u>.01?{col:iced(p.l0,u)}:{}; },
  ground(g,s){ maskBed(g,'rime',(x,y)=>1-thawed(s)(x,y),3,.88); }, low(g,s){ needles(g,(x,y)=>1-seg(s,thT(x,y)-.25,thT(x,y)+.1)); },
  over(g,s,t){ const on=eo(seg(s,0,.3))*(1-seg(s,2.5,2.85)),L=[]; if(on>0) for(let i=0;i<24;i++){ const y=-2.05+4.1*(i+.5*rnd(i*3))/23.5,x=thX(y,s); if(Math.abs(x)<FW+.05) L.push([x,y,(.1+.06*rnd(i*7))*on,i*1.7]); } fire(g,L,t); for(let i=0;i<26;i++){ const x=(rnd(i*3.3+1)-.5)*2*FW*.95,y=(rnd(i*5.7+1)-.5)*2*FH_*.9; smokeUp(g,x,y,s-thT(x,y)-.1,1.3,.17,'#f1f7fb'); } } });
/* ---------- wind thrown at it: the good soil goes, and the plants with it ---------- */
const blT=(x,y)=>.2+.3*(x+FW)+.22*no1(y*1.9+x*.5), blown=p=>rnd(p.sd*23)<.5;
const STN5=Array.from({length:60},(_,i)=>[(rnd(i*3.9+7)-.5)*2*(FW-.15),(rnd(i*6.1+3)-.5)*2*(FH_-.1),.03+.055*rnd(i*9)**2,i]);
fieldScene('f_blow',{el:'wind',L:5,to:null,S:s=>({pale:(x,y)=>after(blT,.9)(x,y,s),life:(p,s)=>p.l0*(1-.75*seg(s,blT(p.x,p.y),blT(p.x,p.y)+.8))}),
  plant(p,s){ const T=blT(p.x,p.y)+.25; if(blown(p)) return s>T+.12?null:{}; const u=eo(seg(s,T,T+.5)); return {k:1-.4*u,dx:.05*u}; },
  ground(g,s){ for(let i=0;i<70;i++){ const x=(rnd(i*2.7+5)-.5)*2*(FW-.6),y=(rnd(i*8.3+1)-.5)*2*(FH_-.1),l=(.3+.55*rnd(i*5))*eo(seg(s,blT(x,y)+.2,blT(x,y)+.9)); if(l>.03) al(g,.6,()=>rib(g,Array.from({length:7},(_,j)=>[(x+l*j/6)*C,(y+.03*Math.sin(j*.9+i))*C]),p=>1.6*lens(p)+.2,i%3?'#efe2c8':'#937f60')); } for(const [x,y,r,i] of STN5){ const k=eo(seg(s,blT(x,y)+.3,blT(x,y)+1)); if(k<=.03) continue; clump(g,x+.02,y+.025,r*k+.012,i,'#6f5c44'); clump(g,x,y,r*k,i,['#948b80','#a89e92','#857a6c'][i%3]); clump(g,x-r*.25,y-r*.3,r*.45*k,i+2,'#cdc5ba'); } },
  over(g,s,t){ for(let i=0;i<46;i++){ const T=.05+2.5*rnd(i*3.7),u=(s-T)/.95; if(u<=0||u>=1) continue; const y=(rnd(i*5.3)-.5)*4.1,x0=lerp(-3.3,2.2,cl((T-.05)/2.5*.9+.25*(rnd(i*9)-.5))),x=x0+1.9*u,l=.9+.8*rnd(i*7); al(g,.5*lens(u),()=>rib(g,Array.from({length:12},(_,j)=>{ const v=j/11; return [(x-l*(1-v))*C,(y+.09*Math.sin(v*4+i+s*3))*C]; }),p=>(.03+.05*rnd(i))*C*lens(.03+.94*p),i%3?'#d9bd8c':'#efdcb4')); }
    for(let i=0;i<620;i++){ const T=.02+2.7*rnd(i*3.1),u=(s-T)/.6; if(u<=0||u>=1) continue; const y=(rnd(i*7.7)-.5)*4.1-.12*lens(u),x=lerp(-3,2.5,cl((T-.02)/2.7+.3*(rnd(i*5)-.5)))+1.5*u; al(g,lens(u),()=>rib(g,[[(x-.1)*C,y*C],[x*C,(y-.01)*C]],p=>(1+1.6*rnd(i))*(.2+.8*p),['#b28d5c','#8f6c43','#e0c08c'][i%3])); }
    for(const p of PLTf){ if(!blown(p)) continue; const u=(s-blT(p.x,p.y)-.25)/.9; if(u<=0||u>=1) continue; al(g,1-u*u*u,()=>{ for(let i=0;i<4;i++){ const a=p.sd+i*1.6+u*7,x=p.x+(1.1+.5*rnd(p.sd+i))*u,y=p.y+(rnd(p.sd*3+i)-.5)*.5*u-.25*lens(u); leafF(g,x,y,a,.17,.024,lfCol(p.l0),1.2); } }); }
    for(let i=0;i<6;i++) al(g,i%2?.8:.5,()=>{ g.save(); g.translate([-1.5,-.5,.4,-.9,.8,.1][i]*C,0); gustC(g,[1.3,-1.4,.3,-.6,1.7,-.1][i],seg(s,.05+.42*i,.95+.42*i),i*3+1); g.restore(); }); } });
/* ---------- steel thrown at it: each blade goes across and leaves its cut ---------- */
const CUT5=[[-2.6,1.5,2.3,.1],[-2.3,-1.7,2.5,-.3],[-2.55,-.2,1.5,1.9],[-.6,-1.95,2.6,1.5],[-2.6,-1.2,.9,1.1],[-1.5,2,1.7,-1.9],[-.2,1.9,2.6,.55]].map((q,i)=>({a:[q[0],q[1]],b:[q[2],q[3]],T:.1+.28*i,i}));
const cutAt=(x,y)=>{ let b=null; for(const q of CUT5){ const dx=q.b[0]-q.a[0],dy=q.b[1]-q.a[1],u=cl(((x-q.a[0])*dx+(y-q.a[1])*dy)/(dx*dx+dy*dy)),d=Math.hypot(x-q.a[0]-dx*u,y-q.a[1]-dy*u); if(d<.34&&!b) b=q.T+.16*u; } return b; }, CTP5=new Map(PLTf.map(p=>[p.sd,cutAt(p.x,p.y)]));
fieldScene('f_slash',{el:'steel',L:4.1,to:null,S:s=>({life:p=>p.l0*(CTP5.get(p.sd)===null?1:1-.8*seg(s,CTP5.get(p.sd),CTP5.get(p.sd)+.5))}),
  plant(p,s){ const T=CTP5.get(p.sd); return T===null||s<T?{}:{k:1-.5*eo(seg(s,T,T+.12))}; },
  ground(g,s){ for(const q of CUT5){ const u=eo(seg(s,q.T,q.T+.2)); if(u<=0) continue; const P=zig(...q.a,lerp(q.a[0],q.b[0],u),lerp(q.a[1],q.b[1],u),q.i*5,.008,16); rib(g,P.map(p=>[p[0]+1.5,p[1]+3]),p=>.034*C*Math.pow(lens(.02+.96*p),.5),'#ecd3a6'); rib(g,P,p=>.03*C*Math.pow(lens(.02+.96*p),.5),'#5d4229'); rib(g,P.map(p=>[p[0]+.5,p[1]-1]),p=>.013*C*Math.pow(lens(.02+.96*p),.5),'#33241a'); } },
  low(g,s){ for(const q of CUT5) for(let i=0;i<22;i++){ const v=rnd(i*3+q.i*7),T=q.T+.2*v,u=seg(s,T,T+.35); if(u<=0) continue; const w=(rnd(i*5+q.i)<.5?-1:1)*(.07+.2*rnd(i*9+q.i))*eo(u),dx=q.b[0]-q.a[0],dy=q.b[1]-q.a[1],l=Math.hypot(dx,dy),x=q.a[0]+dx*v-dy/l*w,y=q.a[1]+dy*v+dx/l*w-.15*lens(u),z=.02+.035*rnd(i*11+q.i); clump(g,x+.01,y+.015,z+.008,i,'#3a291b'); clump(g,x,y,z,i,i%2?'#8f6c43':'#cda672'); }
    for(const p of PLTf){ const T=CTP5.get(p.sd); if(T===null||s<T) continue; const u=eo(seg(s,T,T+.4)); for(let i=0;i<4;i++){ const a=p.sd*1.7+i*1.8,d=(.14+.15*rnd(p.sd*3+i))*u; leafF(g,p.x+Math.cos(a)*d,p.y+Math.sin(a)*d-.15*lens(u),a+u*2+i,.15,.026,lfCol(p.l0*.9),.9); } } },
  over(g,s){ for(const q of CUT5){ const u=(s-q.T+.02)/.3; if(u<=0||u>=1) continue; const h=eo(cl(u*1.5)),e=Math.max(0,h-.5*(1-u)),at=v=>[lerp(q.a[0],q.b[0],v)*C,lerp(q.a[1],q.b[1],v)*C],P=Array.from({length:12},(_,j)=>at(lerp(e,h,j/11))); for(const [w,c] of [[.085,'#2b3440'],[.062,'#9fb3c6'],[.03,'#ffffff']]) rib(g,P,p=>w*C*Math.pow(p,.8)*(p>.9?(1-p)/.1*.9+.1:1)*(1-.6*u),c); } } });
/* drier by the minute */
fieldScene('f_deep',{el:'fire',L:5,to:null,S:()=>({pale:(x,y)=>window.DEEP*(.75+.25*no1(x*1.7+y*2.3)),life:p=>p.l0*(1-.95*window.DEEP)}),
  plant(p){ const u=window.DEEP; return {k:1-(.15+.25*rnd(p.sd*3))*u,col:lfCol(p.l0*(1-u)).map((c,i)=>mixc(c,['#8d8171','#ab9f8b','#cbbfab','#4a3f33'][i],.75*u))}; }, ground(){} });
`;

(async () => {
  const S = path.join(src, 'arcanum-conjuros/src'), H = path.join(src, 'arcanum-hechizos/src'), B = path.join(src, 'arcanum-conjuros/bg'), read = (d, f) => fs.readFileSync(path.join(d, f), 'utf8');
  const only = (s, a, b) => { if (s.split(a).length !== 2) throw new Error('not found once: ' + a.slice(0, 70)); return s.replace(a, () => b); };
  let js = [read(H, 'base.js'), read(H, 'braid.js'), ...['core.js', 'solids.js', 'soft.js', 'camp.js', 'lights.js', 'rocks.js', 'rocks2.js', 'cart.js', 'well.js', 'wellends.js', 'field.js'].map(f => read(S, f))].join('\n');
  js = only(js, 'C=112, W=7*C, H=4.3*C|0', `C=118, W=${BOX[0]}*C|0, H=${BOX[1]}*C|0`);
  js = only(js, 'const RO=[4.72,3.35], RA=-.13', `const RO=[${MID}], RA=0`);
  // nothing sways by itself: the whole field would change in every drawing
  js = only(js, 'sw=.05*Math.sin(t*1.5+p.sd)*(.3+u)', 'sw=0');
  let k = read(S, 'fieldends.js');
  k = only(k, 'a0=q.sd+.08*Math.sin(t*1.3+q.sd)', 'a0=q.sd');
  // the cloud gathers over one side and comes apart over the other, inside the sheet
  k = only(k, 'cloudX=s=>lerp(-5.2,5.6,seg(s,.15,4.9));', 'cloudX=s=>lerp(-2.9,3,seg(s,.15,4.9)), cloudK=s=>eo(seg(s,.05,.8))*(1-eio(seg(s,4.1,4.85)));');
  k = only(k, 'eio(seg(s,.15+4.75*(x-.9+5.2+.3*no1(y*3))/10.8,.95+4.75*(x-.9+5.2+.3*no1(y*3))/10.8))', 'eio(seg(s,.75+3.7*(x+2.8+.3*no1(y*3))/5.9,1.45+3.7*(x+2.8+.3*no1(y*3))/5.9))');
  k = only(k, 'cloudSh(g,cloudL(cloudX(s)),.3)', 'cloudSh(g,cloudL(cloudX(s),.3+.7*cloudK(s)),.3*cloudK(s))');
  k = only(k, '(x,y)=>1-Math.min(1,Math.abs(x-cx+.85)/1.75)**4,700)', '(x,y)=>cloudK(s)*(1-Math.min(1,Math.abs(x-cx+.85)/1.75)**4),700)');
  k = only(k, 'cloudG(g,t,cloudL(cx),1)', 'cloudG(g,t,cloudL(cx,.3+.7*cloudK(s)),cloudK(s))');
  // no flash over the whole sheet, which has an end
  k = only(k, "if(u<.1&&u>=0) al(g,.5*(1-u/.1),()=>{ g.fillStyle='#fffbe0'; g.fillRect(-9*C,-9*C,18*C,18*C); });", '');
  // the game knows where you are: the sand comes over the near edge, and what runs to your hands is the game's own
  k = only(k, 'x=lerp(YF[0],x1,u),y=lerp(YF[1]-.3,y1,u)', 'x=lerp(x1-1,x1,u),y=lerp(y1+.9,y1,u)');
  k = only(k, 'x2=lerp(YF[0],x1,u-.07),y2=lerp(YF[1]-.3,y1,u-.07)', 'x2=lerp(x1-1,x1,u-.07),y2=lerp(y1+.9,y1,u-.07)');
  k = only(k, 'over(g,s,t){ for(const p of PLTf) for(let m=0;m<1;m++)', 'over(g,s,t){ return; for(const p of PLTf) for(let m=0;m<1;m++)');
  const br = await launch();
  try {
    const p = await br.newPage(), errs = []; p.on('pageerror', e => errs.push(e.message));
    await p.evaluate(async L => { for (const [n, u] of L) { const i = new Image(); i.src = 'data:image/png;base64,' + u; await i.decode(); window[n] = i; } }, [['GRASS', 'dry.png'], ...fs.readdirSync(B).filter(f => f.startsWith('p-')).map(f => ['P_' + f.slice(2, -4), f])].map(([n, f]) => [n, fs.readFileSync(path.join(B, f)).toString('base64')]));
    await p.addScriptTag({ content: 'window.NOWJ={};window.BARE=1;' + js + '\n' + k + OURS + `
      const P_=${PX},Z_=P_/C,CW=Math.round(${BOX[0]}*P_),CH=Math.round(${BOX[1]}*P_);
      window.blob=(c,q)=>new Promise(r=>c.toBlob(async b=>{ const u=new Uint8Array(await b.arrayBuffer()); let s=''; for(let i=0;i<u.length;i+=32768) s+=String.fromCharCode(...u.subarray(i,i+32768)); r(btoa(s)); },'image/webp',q));
      const pic=(k,t,l)=>{ window.LAY=l; const c=mk(CW,CH),g=c.getContext('2d',{willReadFrequently:true}); ZM=Z_; g.scale(Z_,Z_); X[k].draw(g,t); window.LAY=null; return c; };
      window.FRAMES=async(k,a,b,n,B)=>{ const cols=Math.ceil(CW/B),rows=Math.ceil(CH/B),out=[]; for(let f=a;f<b;f++){ const c=pic(k,START+f/n+.0001,null),d=new Uint32Array(c.getContext('2d').getImageData(0,0,CW,CH).data.buffer),old=window.LAST_,L=[]; for(let y=0;y<rows;y++) for(let x=0;x<cols;x++){ let on=!old; for(let j=y*B;!on&&j<Math.min(CH,y*B+B);j++) for(let i=x*B;i<Math.min(CW,x*B+B);i++) if(d[j*CW+i]!==old[j*CW+i]){ on=1; break; } if(on) L.push(y*cols+x); } window.LAST_=d; if(!L.length){ out.push([[],'']); continue; }
        const m=mk(CW,CH),q=m.getContext('2d'); q.beginPath(); for(const i of L) q.rect((i%cols)*B-4,Math.floor(i/cols)*B-4,B+8,B+8); q.clip(); q.drawImage(c,0,0); out.push([L,await blob(m,.86)]); } return out; };
      const cut=async a=>{ const d=a.getContext('2d').getImageData(0,0,a.width,a.height).data; let x0=1e9,y0=1e9,x1=-1,y1=-1; for(let y=0;y<a.height;y++) for(let x=0;x<a.width;x++) if(d[(y*a.width+x)*4+3]>2){ x0=Math.min(x0,x); x1=Math.max(x1,x); y0=Math.min(y0,y); y1=Math.max(y1,y); } if(x1<0) return null; x0=Math.max(0,x0-2); y0=Math.max(0,y0-2); x1=Math.min(a.width-1,x1+2); y1=Math.min(a.height-1,y1+2); const c=mk(x1-x0+1,y1-y0+1); c.getContext('2d').drawImage(a,-x0,-y0); return [[+((x0+c.width/2)/P_).toFixed(3),+((y0+c.height/2)/P_).toFixed(3)],await blob(c,.92)]; };
      window.LAYER=(k,t,l)=>cut(pic(k,t,l));
      /* the water that runs for ever: n drawings that go round (the last ones turn into those before the first), each furrow by itself, and the headland cut by its own outline */
      window.LOOPS=async(k,t,n,fps,m,head)=>{ const p=v=>Math.round(v*P_),X0=p(${MID[0]}),Y0=p(${MID[1]}),R=FUR.map(f=>[p(-2.78),p(f-.13),p(5.5),p(.36),3]); R.push([p(-3.45),p(-1.72),p(.68),p(3.44),10]);
        const at=i=>pic(k,t+i/fps,'suelo'),A=[]; for(let i=-m;i<n;i++) A.push(at(i)); const out=[];
        for(const [q,[x,y,w,h,cols]] of R.entries()){ const c=mk(w*cols,h*Math.ceil(n/cols)),g=c.getContext('2d'); for(let i=0;i<n;i++){ const o=mk(w,h),z=o.getContext('2d'); if(q===5){ z.beginPath(); const hx=(head==='spring'?HEAD:GUT)*P_-x,hw=(head==='spring'?.14:.13)*P_,hl=(head==='spring'?1.42:1.6)*P_; z.roundRect(hx-hw,-y-hl,hw*2,hl*2,hw*.4); if(head==='spring'){ z.moveTo(hx-.05*P_+.33*P_,-y); z.arc(hx-.05*P_,-y,.33*P_,0,TAU); } z.clip(); }
          const u=Math.max(0,(i-(n-m)+1)/(m+1)); z.globalCompositeOperation='lighter'; z.globalAlpha=1-u; z.drawImage(A[i+m],-X0-x,-Y0-y); if(u>0){ z.globalAlpha=u; z.drawImage(A[i+m-n],-X0-x,-Y0-y); } g.drawImage(o,i%cols*w,Math.floor(i/cols)*h); }
          out.push([[+((X0+x+w/2)/P_).toFixed(4),+((Y0+y+h/2)/P_).toFixed(4),cols,Math.ceil(n/cols)],await blob(c,.9)]); } return out; };0` });
    if (errs.length) throw new Error(errs.join('\n'));
    fs.mkdirSync(OUT, { recursive: true });
    const put = (n, u) => fs.writeFileSync(path.join(OUT, n + '.webp'), Buffer.from(u, 'base64')), LAYS = { ground: 'suelo', plants: 'plantas', over: 'encima' };
    if (!want.length || want.includes('antes')) {
      const J = { ground: [], plants: [] };
      for (let i = 0; i < LEVELS; i++) for (const l of ['ground', 'plants']) { const [c, u] = await p.evaluate(a => { window.DEEP = a[0]; return LAYER('f_deep', START + 1, a[1]); }, [i / (LEVELS - 1), LAYS[l]]); J[l].push(c); put(`stuck-${l}-${i}`, u); }
      fs.writeFileSync(path.join(OUT, 'antes.json'), JSON.stringify(J)); console.log('stuck', LEVELS);
    }
    for (const [n, [k, secs, wet]] of Object.entries(KEYS)) {
      if (want.length && !want.includes(n)) continue;
      const J = {}, end = secs - 1 / FPS; await p.evaluate(() => { window.LAST_ = null; });
      for (const l in LAYS) { const a = await p.evaluate(a => LAYER(a[0], START + a[1], a[2]), [k, end, LAYS[l]]); if (a) { J[l] = a[0]; put(n + '-' + l, a[1]); } }
      if (wet) { J.loops = []; for (const [i, [at, u]] of (await p.evaluate(a => LOOPS(a[0], START + a[1], ...a[2], a[3]), [k, end, LIVE.slice(0, 1).concat(LIVE[1], LIVE[2]), wet])).entries()) { J.loops.push(at); put(`${n}-live-${i}`, u); } }
      const L = [], n_ = Math.round(secs * FPS); for (let f = 0; f < n_; f += 10) L.push(...await p.evaluate(a => FRAMES(...a), [k, f, Math.min(n_, f + 10), FPS, BLOCK]));
      while (L.length > 1 && !L[L.length - 1][0].length) L.pop();
      const buf = L.map(f => Buffer.from(f[1], 'base64')), wh = await p.evaluate(() => [CW, CH]);
      const head = Buffer.from(JSON.stringify({ fps: FPS, w: wh[0], h: wh[1], px: PX, block: BLOCK, sizes: buf.map(b => b.length), squares: L.map(f => f[0]) }) + '\n');
      fs.writeFileSync(path.join(OUT, n + '.frames'), Buffer.concat([head, ...buf])); J.secs = +(L.length / FPS).toFixed(2); J.live = !!wet;
      fs.writeFileSync(path.join(OUT, n + '.json'), JSON.stringify(J));
      console.log(n, J.secs, 's', (buf.reduce((a, b) => a + b.length, 0) / 1e6).toFixed(1), 'MB', Object.keys(J).join(' '));
    }
    if (errs.length) throw new Error(errs.join('\n'));
  } finally { await br.close(); }
})();
