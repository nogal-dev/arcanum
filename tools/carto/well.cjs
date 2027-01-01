// The frozen well (v0.204), from the Cartographer's drawing of it: node tools/carto/well.cjs <the Cartographer's encargos folder> [ending ...]
// Each ending (a folder name of its delivery, entrega/pozo-helado) becomes, in godot/assets/well/:
//   <ending>.frames         what happens from the spell's arrival until it is over, as slide.cjs writes them (world/slide_film.gd)
//   <ending>-<layer>.webp   how it stays: ground (with the rim and what is in the mouth), winch, over; <ending>.json says where (96 pixels a square)
//   <ending>-live.webp      the mouth when there is water in it, which never keeps still, and fuego-flame.webp its ember: 30 drawings, ten a row, twelve a second
//   stuck-ground-N, stuck-winch-N   the ice thicker and thicker (nobody helps)
// Ours: "chamusco", lightning that has not burst it yet; "reventado", the rim burst by too strong a blow of earth.
const fs = require('node:fs'), path = require('node:path');
const { launch } = require('../pw.cjs');
const [src, ...want] = process.argv.slice(2);
if (!src) { console.error("Usage: node tools/carto/well.cjs <the Cartographer's encargos folder> [ending ...]"); process.exit(1); }
const OUT = path.join(__dirname, '../../godot/assets/well'), FPS = 30, BLOCK = 32, PX = 96, LEVELS = 9, LIVE = [30, 12, 7], BOX = [7.2, 6.4], MID = [3.6, 3.3], MOUTH = 1.6, FLAME = [-.25, .24, 1.7];
// ending: [its drawing, seconds of it, is there water to see once it is over]
const KEYS = { fuego: ['w_fire', 4.9, 1], vapor: ['w_steam', 4.5, 1], acero: ['w_steel', 4.3, 0], 'absorber-hielo': ['w_takeice', 4.5, 1], tierra: ['w_earth', 4.5, 1], planta: ['w_plant', 4.5, 1], arena: ['w_sand', 3.9], hielo: ['w_frost', 4.3], agua: ['w_water', 4.7], viento: ['w_wind', 3.9], rayo: ['w_bolt', 3.7], chamusco: ['w_scorch', 3], reventado: ['w_burst', 3], 'absorber-agua': ['w_takewater', 4.7],
  'rayo-planta': ['w_xplant', 4.9, 1], 'acero-vapor': ['w_xsteam', 4.9, 1] };
const OURS = `
/* lightning on the crank, before it bursts the rim */
wellScene('w_scorch',{el:'lightning',L:4.8,to:null,S:s=>({...X.S_bolt(s),brk:0,rim:i=>({snow:1-.25*seg(s,.05,.3),soot:BRK.includes(i)?.4:0})}),
  ground(g,s,t){ window.NOBITS=1; X.w_boltO.ground(g,s,t); window.NOBITS=0; }, inside(g,s,t){ X.w_boltO.inside(g,s,t); }, over(g,s,t){ X.w_boltO.over(g,s,t); } });
/* burst by a rock: the same wreck, with no lightning in it */
wellScene('w_burst',{el:'earth',L:4.8,to:null,S:s=>{ const v=X.S_bolt(s),r=v.rim; delete v.hot; return {...v,rim:i=>({...r(i),soot:0})}; },
  ground(g,s,t){ window.NOSOOT=1; X.w_boltO.ground(g,s,t); window.NOSOOT=0; }, inside(g,s,t){ X.w_boltO.inside(g,s,t); }, over(g,s,t){ chips(g,.6,0,seg(s,.02,.7),22,1.3,2); chips(g,0,0,seg(s,.02,.6),14,1,5); } });
/* the ice thicker by the minute */
wellScene('w_deep',{el:'frost',L:5,to:null,S:()=>{ const u=window.DEEP; return {ice:1,white:.95*u,frost:1,fz:1+.24*u,snow:1+.5*u,beamSnow:1+.2*u,hook:.3,beamIce:.9*u}; },
  inside(g){ const u=window.DEEP; for(let i=0;i<19;i++){ const a=i*TAU/19+.3*(rnd(i*3)-.5),l=(.12+.4*rnd(i*5))*u; if(l<.03) continue; rib(g,[0,.35,.7,1].map(z=>wP(.68-l*z,a+.3*z*(rnd(i*7)-.5))),p=>.05*C*(1-.85*p)*u,'#ffffff'); } } });
`;

(async () => {
  const S = path.join(src, 'arcanum-conjuros/src'), H = path.join(src, 'arcanum-hechizos/src'), B = path.join(src, 'arcanum-conjuros/bg'), read = (d, f) => fs.readFileSync(path.join(d, f), 'utf8');
  const only = (s, a, b) => { if (s.split(a).length !== 2) throw new Error('not found once: ' + a.slice(0, 70)); return s.replace(a, () => b); };
  let js = [read(H, 'base.js'), read(H, 'braid.js'), ...['core.js', 'solids.js', 'soft.js', 'camp.js', 'lights.js', 'rocks.js', 'rocks2.js', 'cart.js', 'well.js'].map(f => read(S, f))].join('\n');
  js = only(js, 'C=112, W=7*C, H=4.3*C|0', `C=118, W=${BOX[0]}*C|0, H=${BOX[1]}*C|0`);
  js = only(js, 'const RO=[4.72,3.35], RA=-.13', `const RO=[${MID}], RA=0`);
  let k = read(S, 'wellends.js');
  // the game knows where you are: what runs to your hands is its own, and the sand comes from above
  k = only(k, 'function motes(g,s,n,src,T0,T1,pal,near){', 'function motes(g,s,n,src,T0,T1,pal,near){ return;');
  k = only(k, 'x=lerp(YW[0],x1,e),y=lerp(YW[1]-.3,y1,e)', 'x=lerp(x1-.5,x1,e),y=lerp(y1-.8,y1,e)');
  // no flash over the whole sheet, which has an end
  k = only(k, "if(s<.1) al(g,.55*(1-s/.1),()=>{ g.fillStyle='#fffbe0'; g.fillRect(-9*C,-9*C,18*C,18*C); });", '');
  k = only(k, "wellScene('w_bolt',{", "wellScene('w_bolt',X.w_boltO={"); k = only(k, "s-.15-.28*i,1.5,.2,'#a9a6a2'); } });", "s-.15-.28*i,1.5,.2,'#a9a6a2'); } }); X.S_bolt=X.w_boltO.S;");
  k = only(k, "ground(g,s,t){ const k=eo(seg(s,.04,.3)); clumpy(g,1.42", "ground(g,s,t){ const k=window.NOSOOT?0:eo(seg(s,.04,.3)); if(k) clumpy(g,1.42");
  k = only(k, "clumpy(g,1.42,.04,.2*k,5,'#38383a',16,.3); clumpy(g,1.4,.03,.12*k,8,'#242322',14,.3); for(let i=0;i<22;i++){", "if(k) clumpy(g,1.42,.04,.2*k,5,'#38383a',16,.3); if(k) clumpy(g,1.4,.03,.12*k,8,'#242322',14,.3); if(!window.NOBITS) for(let i=0;i<22;i++){");
  const br = await launch();
  try {
    const p = await br.newPage(), errs = []; p.on('pageerror', e => errs.push(e.message));
    await p.evaluate(async L => { for (const [n, u] of L) { const i = new Image(); i.src = 'data:image/png;base64,' + u; await i.decode(); window[n] = i; } }, [['GRASS', 'snow.png'], ['CART', 'cart.png'], ['MULE', 'mule.png'], ...fs.readdirSync(B).filter(f => f.startsWith('p-')).map(f => ['P_' + f.slice(2, -4), f])].map(([n, f]) => [n, fs.readFileSync(path.join(B, f)).toString('base64')]));
    await p.addScriptTag({ content: 'window.NOWJ={};window.BARE=1;' + js + '\n' + k + '\n' + read(S, 'wellpair.js') + OURS + `
      const P_=${PX},Z_=P_/C,CW=Math.round(${BOX[0]}*P_),CH=Math.round(${BOX[1]}*P_);
      window.blob=(c,q)=>new Promise(r=>c.toBlob(async b=>{ const u=new Uint8Array(await b.arrayBuffer()); let s=''; for(let i=0;i<u.length;i+=32768) s+=String.fromCharCode(...u.subarray(i,i+32768)); r(btoa(s)); },'image/webp',q));
      const pic=(k,t,l)=>{ window.LAY=l; const c=mk(CW,CH),g=c.getContext('2d',{willReadFrequently:true}); ZM=Z_; g.scale(Z_,Z_); X[k].draw(g,t); window.LAY=null; return c; };
      window.FRAMES=async(k,a,b,n,B)=>{ const cols=Math.ceil(CW/B),rows=Math.ceil(CH/B),out=[]; for(let f=a;f<b;f++){ const c=pic(k,START+f/n+.0001,null),d=new Uint32Array(c.getContext('2d').getImageData(0,0,CW,CH).data.buffer),old=window.LAST_,L=[]; for(let y=0;y<rows;y++) for(let x=0;x<cols;x++){ let on=!old; for(let j=y*B;!on&&j<Math.min(CH,y*B+B);j++) for(let i=x*B;i<Math.min(CW,x*B+B);i++) if(d[j*CW+i]!==old[j*CW+i]){ on=1; break; } if(on) L.push(y*cols+x); } window.LAST_=d; if(!L.length){ out.push([[],'']); continue; }
        const m=mk(CW,CH),q=m.getContext('2d'); q.beginPath(); for(const i of L) q.rect((i%cols)*B-4,Math.floor(i/cols)*B-4,B+8,B+8); q.clip(); q.drawImage(c,0,0); out.push([L,await blob(m,.86)]); } return out; };
      const cut=async a=>{ const d=a.getContext('2d').getImageData(0,0,a.width,a.height).data; let x0=1e9,y0=1e9,x1=-1,y1=-1; for(let y=0;y<a.height;y++) for(let x=0;x<a.width;x++) if(d[(y*a.width+x)*4+3]>2){ x0=Math.min(x0,x); x1=Math.max(x1,x); y0=Math.min(y0,y); y1=Math.max(y1,y); } if(x1<0) return null; x0=Math.max(0,x0-2); y0=Math.max(0,y0-2); x1=Math.min(a.width-1,x1+2); y1=Math.min(a.height-1,y1+2); const c=mk(x1-x0+1,y1-y0+1); c.getContext('2d').drawImage(a,-x0,-y0); return [[+((x0+c.width/2)/P_).toFixed(3),+((y0+c.height/2)/P_).toFixed(3)],await blob(c,.92)]; };
      window.LAYER=(k,t,l)=>cut(pic(k,t,l));
      /* n drawings that go round: the last ones turn into those before the first */
      window.LOOP=async(k,t,l,x,y,w,n,fps,m,round)=>{ const s=Math.round(w*P_),c=mk(s*10,s*Math.ceil(n/10)),g=c.getContext('2d'),X0=Math.round((${MID[0]}+x-w/2)*P_),Y0=Math.round((${MID[1]}+y-w/2)*P_); for(let i=0;i<n;i++){ const o=mk(s,s),q=o.getContext('2d'); if(round){ q.beginPath(); q.arc(s/2,s/2,.735*P_,0,TAU); q.clip(); } const u=Math.max(0,(i-(n-m)+1)/(m+1)); q.globalCompositeOperation='lighter'; q.globalAlpha=1-u; q.drawImage(pic(k,t+i/fps,l),-X0,-Y0); if(u>0){ q.globalAlpha=u; q.drawImage(pic(k,t+(i-n)/fps,l),-X0,-Y0); } g.drawImage(o,i%10*s,Math.floor(i/10)*s); } return blob(c,.9); };0` });
    if (errs.length) throw new Error(errs.join('\n'));
    fs.mkdirSync(OUT, { recursive: true });
    const put = (n, u) => fs.writeFileSync(path.join(OUT, n + '.webp'), Buffer.from(u, 'base64')), LAYS = { ground: 'suelo', winch: 'torno', over: 'encima' };
    if (!want.length || want.includes('antes')) {
      const J = { ground: [], winch: [] };
      for (let i = 0; i < LEVELS; i++) for (const l of ['ground', 'winch']) { const [c, u] = await p.evaluate(a => { window.DEEP = a[0]; return LAYER('w_deep', START + 1, a[1]); }, [i / (LEVELS - 1), LAYS[l]]); J[l].push(c); put(`stuck-${l}-${i}`, u); }
      fs.writeFileSync(path.join(OUT, 'antes.json'), JSON.stringify(J)); console.log('stuck', LEVELS);
    }
    for (const [n, [k, secs, wet]] of Object.entries(KEYS)) {
      if (want.length && !want.includes(n)) continue;
      const J = {}, end = secs - 1 / FPS; await p.evaluate(() => { window.LAST_ = null; });
      for (const l in LAYS) { const a = await p.evaluate(a => LAYER(a[0], START + a[1], a[2]), [k, end, LAYS[l]]); if (a) { J[l] = a[0]; put(n + '-' + l, a[1]); } }
      if (wet) put(n + '-live', await p.evaluate(a => LOOP(a[0], START + a[1], 'suelo', 0, 0, a[2], ...a[3], 1), [k, end, MOUTH, LIVE]));
      if (n === 'fuego') put('fuego-flame', await p.evaluate(a => LOOP(a[0], START + a[1], 'encima', ...a[2], ...a[3], 0), [k, end, FLAME, LIVE]));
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
