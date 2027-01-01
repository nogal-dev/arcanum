// Corbin's cart (v0.203), from the Cartographer's drawing of it: node tools/carto/cart.cjs <the Cartographer's encargos folder> [ending ...]
// Each ending (a folder name of its delivery, entrega/carro-barro) becomes, in godot/assets/cart/:
//   <ending>.frames     what happens from the spell's arrival until it is over, as slide.cjs writes them (world/slide_film.gd). Once the cart rolls it is the
//                       game's: from "hand" seconds on, the film no longer has it, nor the mule.
//   <ending>-<layer>.webp   how it stays: ground (what it casts a shade on, too), cart, mule, over; <ending>.json says where (96 pixels a square).
//   stuck-cart-N, stuck-mule-N   the same two, deeper and deeper (nobody helps); roll (the cart out of the mud, its wheels turning) and trot (the mule).
// Ours: fire and wind, which leave it half out, get it out in the end; and "quemado", the cart burnt by too much lightning.
const fs = require('node:fs'), path = require('node:path');
const { launch } = require('../pw.cjs');
const [src, ...want] = process.argv.slice(2);
if (!src) { console.error("Usage: node tools/carto/cart.cjs <the Cartographer's encargos folder> [ending ...]"); process.exit(1); }
const OUT = path.join(__dirname, '../../godot/assets/cart'), FPS = 30, BLOCK = 32, PX = 96, LEVELS = 9;
// ending: [its drawing, seconds of it, when the cart is the game's (it gets out)]
const KEYS = { antes: ['m_steel', 0], tierra: ['m_earth', 3.9, 3.5], hielo: ['m_ice', 3.7, 3.5], arena: ['m_sand', 3.7, 3.45], planta: ['m_plant', 4.5, 3.05], acero: ['m_steel', 5.5, 3.75], fuego: ['m_fire', 4.1, 3.8], viento: ['m_wind', 3.9, 3.6], absorber: ['m_take', 4.4, 4.2], agua: ['m_water', 3.1], rayo: ['m_bolt', 2.6], vapor: ['m_steam', 4.7], quemado: ['m_char', 2.6],
  'agua-hielo': ['m_xice', 5.5, 4.3], 'hielo-planta': ['m_xplant', 5.1, 3.1] };
const OURS = `
/* burnt: it strikes the cart itself, and what is left is black */
const BURNT_=(()=>{ const c=mk(CART.width,CART.height),g=c.getContext('2d'); g.drawImage(CART,0,0); g.globalCompositeOperation='source-atop'; g.fillStyle='rgba(24,19,17,.8)'; g.fillRect(0,0,c.width,c.height);
  const at=(i,a,b)=>a+(b-a)*rnd(i); for(let i=0;i<46;i++){ const x=at(i*3,170,670),y=at(i*5,170,410),r=at(i*7,8,34); g.beginPath(); for(let j=0;j<9;j++){ const a=j*TAU/9,q=r*(.7+.5*rnd(i*9+j)); g.lineTo(x+Math.cos(a)*q,y+Math.sin(a)*q*.8); } g.closePath(); g.fillStyle=i%3?'rgba(12,9,8,.85)':'rgba(92,84,80,.5)'; g.fill(); }
  for(let i=0;i<30;i++){ const x=at(i*11,180,660),y=at(i*13,175,405),l=at(i*17,10,34),a=rnd(i)*TAU; g.beginPath(); g.moveTo(x,y); g.lineTo(x+Math.cos(a)*l*.5,y+Math.sin(a)*l*.5+4); g.lineTo(x+Math.cos(a)*l,y+Math.sin(a)*l); g.lineWidth=3.2; g.strokeStyle='#d9622a'; g.stroke(); g.lineWidth=1.3; g.strokeStyle='#ffc45e'; g.stroke(); } return c; })();
const CART_0=CART;
X.m_char={L:X.m_bolt.L,draw(g,t){ const b=[...BO]; BO[0]=CX0; BO[1]=-.1; window.CART=t-START>.1?BURNT_:CART_0; X.m_bolt.draw(g,t); window.CART=CART_0; BO[0]=b[0]; BO[1]=b[1]; }};
/* stuck, deeper by the minute */
cartScene('m_deep',{el:'steel',L:5,to:null,V:()=>({sink:window.DEEP,rot:-.035-.13*seg(window.DEEP,.5,.95),msink:.28+.34*seg(window.DEEP,.5,.95)}),B:()=>({k:1+.08*seg(window.DEEP,.5,.95)})});
`;

(async () => {
  const S = path.join(src, 'arcanum-conjuros/src'), H = path.join(src, 'arcanum-hechizos/src'), B = path.join(src, 'arcanum-conjuros/bg'), read = (d, f) => fs.readFileSync(path.join(d, f), 'utf8');
  const only = (s, a, b) => { if (s.split(a).length !== 2) throw new Error('not found once: ' + a.slice(0, 70)); return s.replace(a, () => b); };
  let js = [read(H, 'base.js'), read(H, 'braid.js'), ...['core.js', 'solids.js', 'soft.js', 'camp.js', 'lights.js', 'rocks.js', 'rocks2.js'].map(f => read(S, f))].join('\n');
  js = only(js, 'C=112, W=7*C, H=4.3*C|0', 'C=84, W=10.8*C|0, H=8.4*C|0');
  js = only(js, 'const RO=[4.72,3.35], RA=-.13', 'const RO=[4.6,3.7], RA=Math.PI/6');
  let k = read(S, 'cart.js');
  const on = 'const on=n=>!window.LAY||window.LAY===n, mine=!(window.HAND&&s>=window.HAND); ';
  k = only(k, 'quarry(g); castR(g,t,el);', on);
  k = only(k, 'o.ground&&act&&o.ground(', 'if(on("ground")){ o.ground&&act&&o.ground(');
  k = only(k, 'o.under(g,s,t,v,pal); cartShade(g,v); if(v.spit>0) spit(', 'o.under(g,s,t,v,pal); if(mine) cartShade(g,v); } if(on("ground")&&mine&&v.spit>0) spit(');
  k = only(k, 'if(!m.gone) muleG(', 'window.SEE={v,m}; if(on("mule")&&mine&&!m.gone) muleG(');
  k = only(k, 'cartG(g,v,pal,b.k); act&&o.over&&', 'if(on("cart")&&mine) cartG(g,v,pal,b.k); on("over")&&act&&o.over&&');
  k = only(k, "const go=o.step?o.step(s):null; mageR(g,t,YC[0],YC[1]+(go?go[0]:0),{go:go&&go[1]}); streamC(g,t,el,o.to||[-.5,1],o.back);", '');
  // it sets off and goes on, without stopping where the drawing stops
  k = only(k, 'const leave=(s,a,b,d=FAR,sink=SUNK)=>{', 'const EE=u=>u<.4?u*u:(u-.2)/.8; const leave=(s,a,b,d=FAR,sink=SUNK)=>{');
  k = only(k, 'u=seg(s,a,b),e=u*u*(3-2*u); return {x:CX0+d*e+r', 'u=seg(s,a,b),e=EE(u); return {x:CX0+d*e+r');
  k = only(k, 'u=seg(s,1.25,3.15),e=u*u*(3-2*u),h=seg(s,1.05,1.5)', 'u=seg(s,1.25,3.15),e=EE(u),h=seg(s,1.05,1.5)');
  k = k.replace('EE=u=>u<.4?u*u:(u-.2)/.8', 'EE=u=>u<.4?u*u*1.5625:.25+(u-.4)*1.25');
  // fire: all the way
  k = only(k, '...halfOut(s,2.35,3.5)', '...leave(s,2.35,3.9)');
  // wind: it lands half out, and goes on from there
  k = only(k, 'q=seg(s,1.6,1.95); return {x:CX0+1.4*e,', 'q=seg(s,1.6,1.95),w=seg(s,2.05,3.65),z=1-seg(s,2.0,2.5); return {x:CX0+1.4*e+(FAR-1.4)*EE(w),');
  k = only(k, 'u<1?SUNK*(1-cl(u*5)):x>0?0:.34),sink:u<1?SUNK*(1-cl(u*4)):.24,clean:u>0&&u<1,run:u>0&&u<1?1:0', 'u<1?SUNK*(1-cl(u*5)):x>0?0:.34*z),sink:u<1?SUNK*(1-cl(u*4)):.24*z,clean:u>0&&u<1,run:u>0&&u<1||w>0?1:0');
  k = only(k, 'pull:s>1.9?.4+.4*Math.sin(s*3):0', 'pull:s>1.9&&w<=0?.4+.4*Math.sin(s*3):0');
  // steel: the plates go as soon as it is off them
  k = only(k, 'E=4.05+.05*p.i', 'E=3.95+.05*p.i');
  // drawn out: the drops that run to your hands are the game's (it knows where you are)
  k = only(k, 'function takeW(g,s,near){', 'function takeW(g,s,near){ return;'); k = only(k, 'if(R>.015){', 'if(0){'); k = only(k, 'if(e>0&&e<1) for(let i=0;i<18', 'if(0) for(let i=0;i<18');
  // (the planks begin there: the roots that pull come up just before)
  k = only(k, '{K:[5.0,-1.0],', '{K:[4.2,-1.05],'); k = only(k, '{K:[4.95,.75],', '{K:[4.15,.95],');
  let two = read(S, 'cartpair.js');
  two = only(two, '{K:[5.0,-1.3],', '{K:[4.2,-1.05],'); two = only(two, '{K:[4.95,1.2],', '{K:[4.15,.95],');
  const br = await launch();
  try {
    const p = await br.newPage(), errs = []; p.on('pageerror', e => errs.push(e.message));
    await p.evaluate(async L => { for (const [n, u] of L) { const i = new Image(); i.src = 'data:image/png;base64,' + u; await i.decode(); window[n] = i; } }, [['GRASS', 'marsh.png'], ['CART', 'cart.png'], ['MULE', 'mule.png'], ...fs.readdirSync(B).filter(f => f.startsWith('p-')).map(f => ['P_' + f.slice(2, -4), f])].map(([n, f]) => [n, fs.readFileSync(path.join(B, f)).toString('base64')]));
    await p.addScriptTag({ content: 'window.NOWJ={};window.BARE=1;' + js + '\n' + k + '\n' + two + OURS + `
      window.blob=(c,q)=>new Promise(r=>c.toBlob(async b=>{ const u=new Uint8Array(await b.arrayBuffer()); let s=''; for(let i=0;i<u.length;i+=32768) s+=String.fromCharCode(...u.subarray(i,i+32768)); r(btoa(s)); },'image/webp',q));
      window.FRAMES=async(k,a,b,n,B)=>{ ZM=1; window.LAY=null; const cols=Math.ceil(W/B),rows=Math.ceil(H/B); const out=[]; for(let f=a;f<b;f++){ const c=mk(W,H),g=c.getContext('2d',{willReadFrequently:true}); X[k].draw(g,START+f/n+.0001); const d=new Uint32Array(g.getImageData(0,0,W,H).data.buffer),old=window.LAST_,L=[]; for(let y=0;y<rows;y++) for(let x=0;x<cols;x++){ let on=!old; for(let j=y*B;!on&&j<Math.min(H,y*B+B);j++) for(let i=x*B;i<Math.min(W,x*B+B);i++) if(d[j*W+i]!==old[j*W+i]){ on=1; break; } if(on) L.push(y*cols+x); } window.LAST_=d; if(!L.length){ out.push([[],'']); continue; }
          const m=mk(W,H),q=m.getContext('2d'); q.beginPath(); for(const i of L) q.rect((i%cols)*B-4,Math.floor(i/cols)*B-4,B+8,B+8); q.clip(); q.drawImage(c,0,0); out.push([L,await blob(m,.86)]); } return out; };
      const cut=async(a,P)=>{ const d=a.getContext('2d').getImageData(0,0,a.width,a.height).data; let x0=1e9,y0=1e9,x1=-1,y1=-1; for(let y=0;y<a.height;y++) for(let x=0;x<a.width;x++) if(d[(y*a.width+x)*4+3]>2){ x0=Math.min(x0,x); x1=Math.max(x1,x); y0=Math.min(y0,y); y1=Math.max(y1,y); } if(x1<0) return null; x0=Math.max(0,x0-2); y0=Math.max(0,y0-2); x1=Math.min(a.width-1,x1+2); y1=Math.min(a.height-1,y1+2); const c=mk(x1-x0+1,y1-y0+1); c.getContext('2d').drawImage(a,-x0,-y0); return [[+((x0+c.width/2)/P).toFixed(3),+((y0+c.height/2)/P).toFixed(3)],await blob(c,.92)]; };
      window.LAYER=async(k,t,l,P)=>{ window.LAY=l; const c=mk(Math.round(10.8*P),Math.round(8.4*P)),g=c.getContext('2d',{willReadFrequently:true}); ZM=P/C; g.scale(ZM,ZM); X[k].draw(g,t); window.LAY=null; return cut(c,P); };
      /* a strip of n, each w by h squares, lying as the road lies */
      window.STRIP=async(n,w,h,P,what)=>{ ZM=P/C; const c=mk(n*w*P,h*P),g=c.getContext('2d'); for(let i=0;i<n;i++){ const o=mk(w*P,h*P),q=o.getContext('2d'); q.scale(ZM,ZM); q.translate(w/2*C,h/2*C); q.rotate(RA); if(what==='mule') muleG(q,0,0,i/n*TAU/10,{go:1,rot:.035,head:.05*Math.sin(i/n*TAU)}); else { const v={x:0,y:0,sink:0,rot:0,up:0,spin:i/n*.17-CX0}; cartShade(q,v); v.spin=i/n*.17+CX0; cartG(q,v,MIRE,1); } g.drawImage(o,i*w*P,0); } return blob(c,.92); };0` });
    if (errs.length) throw new Error(errs.join('\n'));
    fs.mkdirSync(OUT, { recursive: true });
    const put = (n, u) => fs.writeFileSync(path.join(OUT, n + '.webp'), Buffer.from(u, 'base64'));
    if (!want.length || want.includes('antes')) {
      put('roll', await p.evaluate(a => STRIP(4, 4, 4, a, 'cart'), PX)); put('trot', await p.evaluate(a => STRIP(8, 3, 3, a, 'mule'), PX));
      const J = { cart: [], mule: [], ground: [] };
      for (let i = 0; i < LEVELS; i++) for (const l of ['cart', 'mule', 'ground']) { const [c, u] = await p.evaluate(a => { window.DEEP = a[0]; return LAYER('m_deep', START + 1, a[1], a[2]); }, [.5 + .45 * i / (LEVELS - 1), l, PX]); J[l].push(c); put(`stuck-${l}-${i}`, u); }
      fs.writeFileSync(path.join(OUT, 'antes.json'), JSON.stringify(J)); console.log('stuck', LEVELS);
    }
    for (const [n, [k, secs, hand]] of Object.entries(KEYS)) {
      if (n === 'antes' || want.length && !want.includes(n)) continue;
      const J = {}; await p.evaluate(h => { window.LAST_ = null; window.HAND = h; }, hand || 0);
      for (const l of ['ground', 'cart', 'mule', 'over']) { const a = await p.evaluate(a => LAYER(...a), [k, 1.0667 + secs - 1 / FPS, l, PX]); if (a) { J[l] = a[0]; put(n + '-' + l, a[1]); } }
      if (hand) J.hand = [hand, ...await p.evaluate(([k, t]) => { window.LAY = 'none'; X[k].draw(mk(8, 8).getContext('2d'), START + t - .0001); window.LAY = null; const { v, m } = SEE; return [...toW(v.x, v.y), ...toW(m.x, m.y), v.sink].map(q => +q.toFixed(3)); }, [k, hand])];
      const L = [], n_ = Math.round(secs * FPS); for (let f = 0; f < n_; f += 10) L.push(...await p.evaluate(a => FRAMES(...a), [k, f, Math.min(n_, f + 10), FPS, BLOCK]));
      while (L.length > 1 && !L[L.length - 1][0].length) L.pop();
      const buf = L.map(f => Buffer.from(f[1], 'base64')), wh = await p.evaluate(() => [W, H]);
      const head = Buffer.from(JSON.stringify({ fps: FPS, w: wh[0], h: wh[1], px: 84, block: BLOCK, sizes: buf.map(b => b.length), squares: L.map(f => f[0]) }) + '\n');
      fs.writeFileSync(path.join(OUT, n + '.frames'), Buffer.concat([head, ...buf])); J.secs = +(L.length / FPS).toFixed(2);
      fs.writeFileSync(path.join(OUT, n + '.json'), JSON.stringify(J));
      console.log(n, J.secs, 's', (buf.reduce((a, b) => a + b.length, 0) / 1e6).toFixed(1), 'MB', JSON.stringify(J.hand || ''));
    }
    if (errs.length) throw new Error(errs.join('\n'));
  } finally { await br.close(); }
})();
