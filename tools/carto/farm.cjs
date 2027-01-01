// Pell's farmhouse on fire (v0.208), from the Cartographer's drawing of it: node tools/carto/farm.cjs <the Cartographer's encargos folder> [ending ... | roof]
// Each ending (a folder name of its delivery, entrega/granja) becomes, in godot/assets/farm/:
//   <ending>.frames, <ending>-top.frames   what happens under the flames and over them, as slide.cjs writes them (world/slide_film.gd)
//   <ending>-ground.webp, -roof.webp, -over.webp   what stays; <ending>-live.webp, sixteen drawings of what goes on burning outside the roof
//   <ending>.json   where each goes (70 pixels a square, as the house's pictures), and how the fire goes, twenty times a second: see LIVE
//   roof.frames     how crooked the edge of the fire is, place by place: a line [wide, high], and four bytes each (x, y, depth, how far in from the walls)
// Neither the fire nor what it has burnt is in them: world/farm_char.gdshader, farm_fire.gdshader and farm_smoke.gdshader paint them live, of any size.
const fs = require('node:fs'), path = require('node:path');
const { launch } = require('../pw.cjs');
const [src, ...want] = process.argv.slice(2);
if (!src) { console.error("Usage: node tools/carto/farm.cjs <the Cartographer's encargos folder> [ending ... | roof]"); process.exit(1); }
const OUT = process.env.OUT || path.join(__dirname, '../../godot/assets/farm'), FPS = 30, BLOCK = 32, PX = 70, BOX = [13.9, 12.55], MID = [6.1, 5.45];
// ending: [its drawing, seconds of it, when what is over it is laid (none: it goes), does it go on burning]
const KEYS = { arena: ['h_sand', 5.5, 5.5], agua: ['h_water', 5.9, 8], tierra: ['h_earth', 5.7, 5.7], hielo: ['h_frost', 5.9, 5.9], acero: ['h_steel', 6.3, 6.3], vapor: ['h_steam', 5.9], absorber: ['h_take', 5.5],
  viento: ['h_wind', 5.3], fuego: ['h_fire', 5.1, 0, 1], rayo: ['h_bolt', 4.9], planta: ['h_plant', 5.9, 5.9, 1],
  'vapor-hielo': ['h_xfrost', 6.1] };      // (two names: a pair of conjurings)

(async () => {
  const S = path.join(src, 'arcanum-conjuros/src'), H = path.join(src, 'arcanum-hechizos/src'), read = (d, f) => fs.readFileSync(path.join(d, f), 'utf8');
  const only = (s, a, b) => { if (s.split(a).length !== 2) throw new Error('not found once: ' + a.slice(0, 70)); return s.replace(a, () => b); };
  let js = [read(H, 'base.js'), read(H, 'braid.js'), ...['core.js', 'solids.js', 'soft.js', 'camp.js', 'lights.js', 'rocks.js', 'rocks2.js', 'cart.js', 'well.js', 'wellends.js', 'field.js', 'fieldends.js'].map(f => read(S, f))].join('\n');
  js = only(js, 'C=112, W=7*C, H=4.3*C|0', `C=64, W=${BOX[0]}*C|0, H=${BOX[1]}*C|0`);
  js = only(js, 'const RO=[4.72,3.35], RA=-.13', `const RO=[${MID}], RA=0`);
  // no flash over the whole sheet, which has an end
  const k = read(S, 'farm.js') + '\n' + only(read(S, 'farmworse.js'), "if(u<.1) al(g,.5*(1-u/.1),()=>{ g.fillStyle='#fffbe0'; g.fillRect(-9*C,-9*C,20*C,20*C); });", '') + '\n' + read(S, 'rain.js') + '\n' + only(read(S, 'farmpair.js'), 'Math.hypot(x-YH[0],y-YH[1])<.7?0:on(x,y)', 'on(x,y)');
  const br = await launch();
  try {
    const p = await br.newPage(), errs = []; p.on('pageerror', e => errs.push(e.message));
    await p.addScriptTag({ content: 'window.NOWJ={};window.BARE=1;' + js.replace(/const steam=/, 'let steam=').replace(/const glowC=/, 'let glowC=') + '\n' + k + `
      /* the layers of each drawing are let go as soon as it is done, or the page runs out of memory */ const make=document.createElement.bind(document); for(const q of Object.values(X)){ const d=q.draw; q.draw=(g,t)=>{ const L=[]; document.createElement=n=>{ const e=make(n); if(n==='canvas') L.push(e); return e; }; d(g,t); document.createElement=make; for(const c of L) if(c.width===g.canvas.width&&c.height===g.canvas.height) c.width=c.height=0; }; }
      const P_=${PX},Z_=P_/C,CW=Math.round(${BOX[0]}*P_),CH=Math.round(${BOX[1]}*P_);
      window.blob=(c,q)=>new Promise(r=>c.toBlob(async b=>{ const u=new Uint8Array(await b.arrayBuffer()); let s=''; for(let i=0;i<u.length;i+=32768) s+=String.fromCharCode(...u.subarray(i,i+32768)); r(btoa(s)); },'image/webp',q));
      const shot=(k,t,l)=>{ const c=mk(CW,CH),g=c.getContext('2d',{willReadFrequently:true}); ZM=Z_; g.scale(Z_,Z_); for(const a of l){ window.LAY=a; g.save(); X[k].draw(g,t); g.restore(); } window.LAY=null; return c; };
      window.FRAMES=async(k,a,b,n,B,l)=>{ const cols=Math.ceil(CW/B),rows=Math.ceil(CH/B),out=[]; for(let f=a;f<b;f++){ const c=shot(k,START+f/n+.0001,l),d=new Uint32Array(c.getContext('2d').getImageData(0,0,CW,CH).data.buffer),old=window.LAST_,L=[]; for(let y=0;y<rows;y++) for(let x=0;x<cols;x++){ let on=!old; for(let j=y*B;!on&&j<Math.min(CH,y*B+B);j++) for(let i=x*B;i<Math.min(CW,x*B+B);i++) if(d[j*CW+i]!==old[j*CW+i]){ on=1; break; } if(on) L.push(y*cols+x); } window.LAST_=d; if(!L.length){ out.push([[],'']); continue; }
        const m=mk(CW,CH),q=m.getContext('2d'); q.beginPath(); for(const i of L) q.rect((i%cols)*B-4,Math.floor(i/cols)*B-4,B+8,B+8); q.clip(); q.drawImage(c,0,0); out.push([L,await blob(m,.82)]); } return out; };
      const boxOf=L=>{ let x0=1e9,y0=1e9,x1=-1,y1=-1; for(const a of L){ const d=a.getContext('2d').getImageData(0,0,a.width,a.height).data; for(let y=0;y<a.height;y++) for(let x=0;x<a.width;x++) if(d[(y*a.width+x)*4+3]>2){ x0=Math.min(x0,x); x1=Math.max(x1,x); y0=Math.min(y0,y); y1=Math.max(y1,y); } } if(x1<0) return null; x0=Math.max(0,x0-2); y0=Math.max(0,y0-2); return [x0,y0,Math.min(CW-1,x1+2)-x0+1,Math.min(CH-1,y1+2)-y0+1]; };
      const midOf=([x,y,w,h])=>[+((x+w/2)/P_).toFixed(3),+((y+h/2)/P_).toFixed(3)], STEAM_=steam, GLOW_=glowC, BURN_=burnG;
      steam=(...a)=>window.DULL||STEAM_(...a); glowC=(...a)=>window.DULL||GLOW_(...a); burnG=(...a)=>window.DULL||BURN_(...a);
      /* what is laid at the end: nothing in it that should be moving */
      window.LAYER=async(k,s,l)=>{ window.DULL=1; const a=shot(k,START+s,[l]); window.DULL=0; const b=boxOf([a]); if(!b) return null; const c=mk(b[2],b[3]); c.getContext('2d').drawImage(a,-b[0],-b[1]); return [midOf(b),await blob(c,.92)]; };
      /* what goes on burning outside the roof: sixteen drawings, the last ones turning into those before the first */
      window.LOOP=async(k,s)=>{ const n=16,r=5,one=i=>shot(k,START+s+i/12,['encima']),L=[]; for(let i=0;i<n;i++){ const u=Math.max(0,(i-(n-r)+1)/(r+1)),c=mk(CW,CH),g=c.getContext('2d'); g.globalCompositeOperation='lighter'; g.globalAlpha=1-u; g.drawImage(one(i),0,0); if(u>0){ g.globalAlpha=u; g.drawImage(one(i-n),0,0); } L.push(c); } const b=boxOf(L),o=mk(b[2]*4,b[3]*4),q=o.getContext('2d'); L.forEach((c,i)=>q.drawImage(c,b[0],b[1],b[2],b[3],(i%4)*b[2],Math.floor(i/4)*b[3],b[2],b[3])); return [midOf(b),await blob(o,.88)]; };
      const r3=v=>+(+v).toFixed(3);
      /* the fire, twenty times a second: [how alive each of the four is], [how hot its hole still is], [how much it has grown], what has been added [x, y, how far burnt], how far it leans, how much smoke, [where the smoke goes, how thick], how far in the water has come */
      window.LIVE=(k,secs)=>{ const o=X[k].o,J=[]; for(let i=0;i<=Math.round(secs*20);i++){ const s=Math.max(.0001,i/20),t=START+s,sm=o.smoke?o.smoke(s):{}; J.push([FRS.map(q=>r3(Math.max(0,o.F(q,s,t))*(k==='h_sand'?1-seg(s,sT(q)+.1,sT(q)+.5):1))),FRS.map(q=>r3(Math.max(0,1-(o.cold?.(q,s)??0)))),FRS.map(q=>r3(o.grow?o.grow(q,s):1)),(o.foci?o.foci(s,t):[]).map(a=>a.map(r3)),r3(o.lean?o.lean(s):0),r3(o.smk?o.smk(s):1),[r3(sm.dx??1),r3(sm.dy??-1.15),r3(sm.op??.58)],k==='h_water'?r3(WQ(s)):-1]); } return J; };
      window.ROOF=()=>{ const u=new Uint8Array(FGW*FGH*4); DEEPN.forEach(([x,y,n,e],c)=>{ const a=-RX+(c%FGW+.5)*FCELL,b=-RY+(Math.floor(c/FGW)+.5)*FCELL; [(x-a+.4)/.8,(y-b+.4)/.8,(n+.4)/.8,(e+1)/2.5].forEach((v,i)=>{ u[c*4+i]=Math.round(cl(v)*255); }); }); let s=''; for(let i=0;i<u.length;i+=32768) s+=String.fromCharCode(...u.subarray(i,i+32768)); return [FGW,FGH,btoa(s)]; };0` });
    if (errs.length) throw new Error(errs.join('\n'));
    fs.mkdirSync(OUT, { recursive: true });
    const put = (n, u) => fs.writeFileSync(path.join(OUT, n + '.webp'), Buffer.from(u, 'base64'));
    if (!want.length || want.includes('roof')) { const [w, h, u] = await p.evaluate(() => ROOF()); fs.writeFileSync(path.join(OUT, 'roof.frames'), Buffer.concat([Buffer.from(JSON.stringify([w, h]) + '\n'), Buffer.from(u, 'base64')])); fs.writeFileSync(path.join(OUT, 'antes.json'), '{}'); console.log('roof', w, h); }
    for (const [n, [k, secs, over, burns]] of Object.entries(KEYS)) {
      if (want.length && !want.includes(n)) continue;
      const J = { secs, fire: await p.evaluate(a => LIVE(...a), [k, secs]) }, end = secs - 1 / FPS; let mb = 0;
      for (const [l, name, s] of [['suelo', 'ground', end], ['tejado', 'roof', end], ...over ? [['encima', 'over', over]] : []]) { const a = await p.evaluate(a => LAYER(...a), [k, s, l]); if (a) { J[name] = a[0]; put(n + '-' + name, a[1]); } }
      if (burns) { const a = await p.evaluate(a => LOOP(...a), [k, secs]); J.live = a[0]; put(n + '-live', a[1]); }
      // (what is drawn out runs to your hands, wherever you are: that is the game's)
      for (const [file, l] of n === 'absorber' ? [['', []]] : [['', ['suelo', 'tejado']], ['-top', ['encima']]]) {
        await p.evaluate(() => { window.LAST_ = null; });
        const L = [], n_ = Math.round(secs * FPS); for (let f = 0; f < n_; f += 10) L.push(...await p.evaluate(a => FRAMES(...a), [k, f, Math.min(n_, f + 10), FPS, BLOCK, l]));
        const buf = L.map(f => Buffer.from(f[1], 'base64')), wh = await p.evaluate(() => [CW, CH]);
        const head = Buffer.from(JSON.stringify({ fps: FPS, w: wh[0], h: wh[1], px: PX, block: BLOCK, sizes: buf.map(b => b.length), squares: L.map(f => f[0]) }) + '\n');
        fs.writeFileSync(path.join(OUT, n + file + '.frames'), Buffer.concat([head, ...buf])); mb += buf.reduce((a, b) => a + b.length, 0) / 1e6;
      }
      fs.writeFileSync(path.join(OUT, n + '.json'), JSON.stringify(J));
      console.log(n, secs, 's', mb.toFixed(1), 'MB', Object.keys(J).join(' '));
    }
    if (errs.length) throw new Error(errs.join('\n'));
  } finally { await br.close(); }
})();
