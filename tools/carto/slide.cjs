// Dunstan's rockslide (v0.202), from the Cartographer's drawing of it: node tools/carto/slide.cjs <the Cartographer's encargos folder> [ending ...]
// Each ending (a folder name of its delivery, entrega/derrumbe) becomes, in godot/assets/slide/:
//   <ending>.frames  what happens from the spell's arrival until it is over, 30 a second: a line of JSON (fps, w, h, how long each picture is, which
//                    squares of BLOCK pixels change in each one) and then the pictures (webp), one after another. Read by world/slide_film.gd.
//   <ending>.webp    how it stays: the ground, what goes on top and every loose stone with the map of its faces, all in one sheet; <ending>.json says where (sheets at 96 pixels a square, places in squares).
// Three are ours, made with its own stones and mud: "lodo" (a water spell that washes the road clear), "cae" (the hill that comes down by itself) and
// "escarcha" (the stones white with frost and nothing else, which is what fire on frost begins from). Two names joined: one conjuring after another.
const fs = require('node:fs'), path = require('node:path');
const { launch } = require('../pw.cjs');
const [src, ...want] = process.argv.slice(2);
if (!src) { console.error("Usage: node tools/carto/slide.cjs <the Cartographer's encargos folder> [ending ...]"); process.exit(1); }
const OUT = path.join(__dirname, '../../godot/assets/slide'), FPS = 30, BLOCK = 32, PX = 96;
// ending: [its drawing, seconds of it, when to take how it stays (nothing: at its end)]
const KEYS = { antes: ['r_sand', 0, 0], tierra: ['r_earth', 4.6], hielo: ['r_ice', 2.3, 6.5], rayo: ['r_bolt', 2.4], planta: ['r_root', 3.3], acero: ['r_winch', 4.1], arena: ['r_sand', 3.2], fuego: ['r_fire', 5.0], agua: ['r_water', 4.3], viento: ['r_wind', 2.7], vapor: ['r_steam', 4.4], absorber: ['r_take', 3.5], lodo: ['r_wash', 3.6], cae: ['r_fall', 2.7], escarcha: ['r_rime', 2.2],
  'agua-planta': ['r_xplant', 6.2], 'hielo-fuego': ['r_xfire', 5.8], 'fuego-hielo': ['r_xice', 5.8] };
const OURS = `
X.r_wash={L:5,draw(g,t){ const s=t-START, at=y=>.12+(2.1-y)*.26; road(g,g=>{ fan(g,1-.85*seg(s,.5,1.6),0);
  const blobs=(w,d)=>Array.from({length:40},(_,i)=>{ const v=(i+.5)/40,y=lerp(2.15,-2.45,v),x=(rnd(i*3+2)-.5)*2*w,u=eo(seg(s,at(y)-.05+d,at(y)+.55+d)); return [x*(.5+.5*u),y+.35*(1-u),(.36+.24*rnd(i*5))*Math.pow(u,.6),i*3]; }).filter(b=>b[2]>.03);
  if(s>.05){ const B=blobs(.95,.08); if(B.length) massG(g,B,MUD,g=>{ const ps=Math.min(s,2.4)*1.5; for(let i=0;i<60;i++){ const z=(rnd(i*3.1)+ps*(.25+.1*rnd(i*7)))%1,x=(rnd(i*5)-.5)*2.3,P=Array.from({length:14},(_,j)=>{ const y=2.2-4.8*cl(z+.16*(j/13-.5)); return [(x+.14*no1(y*1.3+i*3))*C,y*C]; }); al(g,Math.pow(lens(z),.5)*.9,()=>{ rib(g,P,p=>(2.5+4*rnd(i))*lens(.03+.94*p),i%3?MUD[3]:'#5b4529'); rib(g,P.map(p=>[p[0]-2.4,p[1]-1]),p=>(1.4+2*rnd(i*3))*lens(.03+.94*p),i%3?MUD[1]:'#b99c6c'); }); } }); }
  fall2(g,q=>{ if(s<=0) return {}; const u=eio(seg(s,at(q.y)-.05,at(q.y)+.6)); if(q.r>=.3&&TO[q.k]) return {...going(q,TO[q.k],u),wet:.45*u,sunk:.5*u}; return {...outOf(q,1.35*u),wet:.45*u,sunk:q.z>2?0:.8*u}; },{grv:p=>s>at(p[1])?null:p,mid:g=>{
    /* the water itself: one body that runs up the road, white in front, and thins out behind until only its mud is left */ const Q=Array.from({length:46},(_,i)=>{ const v=(i+.5)/46,y=lerp(2.2,-2.5,v),x=(rnd(i*3+5)-.5)*1.5,a=at(y)-.06,k=eo(seg(s,a,a+.2))*(1-eio(seg(s,a+.4,a+1.05))); return [x+.08*no1(y*2+s*5),y,(.3+.2*rnd(i*7))*k,i*5+1]; }).filter(b=>b[2]>.04); if(Q.length){ massG(g,Q,['#63b4f4','#3f96ea','#3585d6','#2361a8','#12305c'],g=>{ for(let i=0;i<54;i++){ const x=(rnd(i*3)-.5)*2.1,z=(rnd(i*7)+s*(.5+.25*rnd(i*5)))%1,y0=2.5-5.4*z,l=.5+.6*rnd(i*9),P=Array.from({length:12},(_,j)=>{ const y=y0+l*j/11; return [(x+.12*no1(y*1.6+i+s*2))*C,y*C]; }); rib(g,P,p=>(2+4.5*rnd(i*11))*lens(.03+.94*p),i%3?'rgba(143,204,255,.8)':i%2?'#2361a8':'#eaf8ff'); } });
      for(const q of Q){ const c=s-at(q[1])+.06; if(c>.3) continue; for(let i=0;i<5;i++){ const a=-2.5+.48*i+.3*rnd(i+q[3]); clump(g,q[0]+Math.cos(a)*q[2]*.95,q[1]+Math.sin(a)*q[2]*.95,(.045+.07*rnd(i*3+q[3]))*(1-c/.3),i+q[3],i%3?'#eaf8ff':'#b9defa'); } } } }}); }); }};
/* what a spell of frost or of plant does to it before it is over: glued together, or bound (laid over the stones, nothing else) */
X.r_frozen={L:1,draw(g,t){ road(g,g=>{ fall(g,9,q=>({frost:1})); }); }};
X.r_bound={L:1,draw(g,t){ road(g,g=>{ const Q=[]; [[-2.5,1.5,-1.4,-1.5],[-1.7,1.7,-.2,-1.55],[-.6,1.75,-1.9,-1.2],[.3,1.75,.9,-1.7],[1.3,1.6,.1,-1.5],[2.3,1.3,1.2,-1.65],[-2.7,.5,.2,.7],[-1.2,-.7,2.5,-.5],[.2,1.0,2.6,.5]].forEach(([x0,y0,x1,y1],k)=>{ const P=[],n=40; for(let j=0;j<=n;j++){ const u=j/n; P.push({x:(lerp(x0,x1,u)+.17*Math.sin(u*9+k*2)*lens(.1+.8*u)+.05*no1(u*14+k*5))*C,y:(lerp(y0,y1,u)+.13*Math.sin(u*7+k*3))*C,z:Math.sin(u*11+k*2)+k*.1,w:lerp(.1,.045,Math.abs(u-.4))*C*Math.min(1,(1-u)*6+.2),back:(1-u)*3*C,lx:u}); } Q.push(P); }); const SH=layerOf(g,q=>{ for(const P of Q) rib(q,P.map(p=>[p.x+4,p.y+7]),()=>.09*C,'#0d0a07'); }); inX(g,()=>{ g.globalAlpha=.3; g.drawImage(SH,0,0); }); weave(g,Q,RTN,2.1); Q.forEach((P,k)=>{ for(let m=0;m<4;m++){ const p=P[6+m*9],q=P[8+m*9],a=Math.atan2(q.y-p.y,q.x-p.x)+(m%2?1:-1)*1.1; leaf(g,p.x+Math.cos(a)*6,p.y+Math.sin(a)*6,a,.16+.05*rnd(k+m*3),k+m); } }); }); }};
X.r_rime={L:3,draw(g,t){ const s=t-START, O=[.05,1.7], R=3.9*Math.pow(seg(s,.02,1.6),.8); road(g,g=>{ fan(g,1,0);
  fall2(g,q=>({draw:(g,S,v)=>{ const one=o=>stone3(g,boulder(S.sd),v.x,v.y,S.r*(1+.18*v.up),v.M,o),far=Math.hypot(v.x-O[0],v.y-O[1]); if(s>1.6||far+S.r*1.2<R) return one({frost:1}); one({}); if(far-S.r*1.2>R) return; g.save(); g.beginPath(); for(let j=0;j<=60;j++){ const a=j*TAU/60,e=R*(1+.05*Math.sin(a*9+2)+.04*Math.sin(a*17+5))+.02*(j%2?1:-1); g[j?'lineTo':'moveTo']((O[0]+Math.cos(a)*e)*C,(O[1]+Math.sin(a)*e)*C); } g.closePath(); g.clip(); one({frost:1}); g.restore(); }}),{});
  /* needles at its front */ for(const [x,y,i] of XGRID) if(i%2===0){ const T=.02+1.58*Math.pow(Math.min(1,Math.hypot(x-O[0],y-O[1])/3.9),1.25),u=seg(s,T-.05,T+.45); if(u>0&&u<1) splinters(g,x,y,u,i); } }); }};
X.r_fall={L:X.r_wind.L,draw(g,t){ window.STILL=1; X.r_wind.draw(g,t); window.STILL=0; }};
`;

(async () => {
  const S = path.join(src, 'arcanum-conjuros/src'), H = path.join(src, 'arcanum-hechizos/src'), B = path.join(src, 'arcanum-conjuros/bg'), read = (d, f) => fs.readFileSync(path.join(d, f), 'utf8');
  const only = (s, a, b) => { if (s.split(a).length !== 2) throw new Error('not found: ' + a.slice(0, 60)); return s.replace(a, () => b); };
  let js = [read(H, 'base.js'), read(H, 'braid.js'), ...['core.js', 'solids.js', 'soft.js', 'camp.js', 'lights.js', 'rocks.js', 'rocks2.js', 'rockpair.js'].map(f => read(S, f))].join('\n');
  js = only(js, 'C=112, W=7*C, H=4.3*C|0', 'C=84, W=9.2*C|0, H=7.02*C|0');
  js = only(js, 'function trickle(g,t,a=1){ ', 'function trickle(g,t,a=1){ return; ');
  js = only(js, 'const quarry=g=>', 'const quarry=g=>1||');
  js = only(js, 'function gust(g,Y,u,sd,w=1){ if(', 'function gust(g,Y,u,sd,w=1){ if(window.STILL||');
  js = only(js, 'if(u>0&&u<1) leaf(g,(3.6', 'if(!window.STILL&&u>0&&u<1) leaf(g,(3.6');
  // (no mage, no circle, no stream: the same as packr.mjs)
  for (const f of ['mageR', 'castR', 'flowR', 'walkOn', 'backOff']) { const n = js.length; js = js.replace(new RegExp(`const ${f}=(\\(g,[^=]*(?:=[^=)]*)*\\))=>`), (m, a) => `const ${f}=${a}=>1||`); js = js.replace(new RegExp(`function ${f}\\((.*?)\\)\\{`), m => m + ' return;'); if (js.length === n) throw new Error('not silenced: ' + f); }
  js = js.replace(/=>1\|\|\{/g, '=>{ return;');
  // (to cut out one stone, or only to know where they are, neither mud nor roots are needed: half an hour less)
  for (const f of ['massG', 'vineWall', 'vineFoot', 'arms', 'knot', 'stain', 'scar', 'fan']) { const n = js.length; js = js.replace(new RegExp(`(function ${f}\\((?:.*?)\\)\\{|const ${f}=\\([^=]*(?:=[^=)]*)*\\)=>\\{)`), m => m + ' if(window.QUICK) return;'); if (js.length === n) console.log('(always drawn: ' + f + ')'); }
  // how it takes the layers apart is its own (packr.mjs), word for word
  const pk = read(S, 'packr.mjs'), a = pk.indexOf('const Z=128/C'), b = pk.indexOf('};0`);', a), apart = ['list', 'only'].reduce((s, f) => only(s, ` ${f}=(k,t`, ` ${f}=(...a)=>{ window.QUICK=1; try{ return ${f}_(...a); } finally{ window.QUICK=0; } }, ${f}_=(k,t`), new Function('return `' + pk.slice(a, b + 2) + '`')());
  const ERRS = [], brs = [];
  // a page with it all in it; PAGES=4 shares out the frames of a slow ending among four
  const open = async br => {
    const p = await br.newPage(); p.on('pageerror', e => ERRS.push(e.message));
    await p.evaluate(async L => { for (const [n, u] of L) { const i = new Image(); i.src = 'data:image/png;base64,' + u; await i.decode(); window[n] = i; } }, [['GRASS', 'quarry.png'], ...fs.readdirSync(B).filter(f => f.startsWith('p-')).map(f => ['P_' + f.slice(2, -4), f])].map(([n, f]) => [n, fs.readFileSync(path.join(B, f)).toString('base64')]));
    await p.addScriptTag({ content: 'window.NOWJ={};window.BARE=1;' + js + OURS + '\n{' + apart + `
      /* the layers of each drawing are let go as soon as it is done: there are hundreds, and the page ran out of memory */ const make=document.createElement.bind(document); for(const q of Object.values(X)){ const d=q.draw; q.draw=(g,t)=>{ const L=[]; document.createElement=n=>{ const e=make(n); if(n==='canvas') L.push(e); return e; }; d(g,t); document.createElement=make; for(const c of L) if(c.width===g.canvas.width&&c.height===g.canvas.height) c.width=c.height=0; }; }
      window.blob=(c,q)=>new Promise(r=>c.toBlob(async b=>{ const u=new Uint8Array(await b.arrayBuffer()); let s=''; for(let i=0;i<u.length;i+=32768) s+=String.fromCharCode(...u.subarray(i,i+32768)); r(btoa(s)); },'image/webp',q));
      window.FRAMES=async(k,a,b,n,B)=>{ HK=null; ZM=1; const cols=Math.ceil(W/B),rows=Math.ceil(H/B); const out=[]; for(let f=a;f<b;f++){ const c=mk(W,H),g=c.getContext('2d',{willReadFrequently:true}); X[k].draw(g,START+f/n); const d=new Uint32Array(g.getImageData(0,0,W,H).data.buffer),old=window.LAST_,L=[]; for(let y=0;y<rows;y++) for(let x=0;x<cols;x++){ let on=!old; for(let j=y*B;!on&&j<Math.min(H,y*B+B);j++) for(let i=x*B;i<Math.min(W,x*B+B);i++) if(d[j*W+i]!==old[j*W+i]){ on=1; break; } if(on) L.push(y*cols+x); } window.LAST_=d; if(!L.length){ out.push([[],'']); continue; }
          /* only what changes, and a little round it so that the squares' edges are right */ const m=mk(W,H),q=m.getContext('2d'); q.beginPath(); for(const i of L) q.rect((i%cols)*B-4,Math.floor(i/cols)*B-4,B+8,B+8); q.clip(); q.drawImage(c,0,0); out.push([L,await blob(m,.86)]); } return out; };
      window.PICTURE=async(k,t,P,top)=>{ const A=APART(k,t),im=async u=>{ const i=new Image(); i.src=u; await i.decode(); return i; },z=P/128,pad=2; const S=[{n:'under',im:await im(A.under),at:[0,0]}]; if(A.over&&top) S.push({n:'over',im:await im(A.over.pic),at:A.over.rect}); for(const q of A.L){ S.push({n:'s',q,im:await im(q.pic),at:q.rect},{n:'f',im:await im(q.faces),at:q.rect}); }
        const WW=1792; let x=0,y=0,h=0; for(const s of S){ s.w=Math.ceil(s.im.width*z); s.h=Math.ceil(s.im.height*z); if(x+s.w>WW){ x=0; y+=h+pad; h=0; } s.x=x; s.y=y; x+=s.w+pad; h=Math.max(h,s.h); } const c=mk(WW,y+h),g=c.getContext('2d'); g.imageSmoothingQuality='high'; for(const s of S) g.drawImage(s.im,s.x,s.y,s.w,s.h);
        const r2=v=>+v.toFixed(2),J={stones:[]}; for(const s of S){ const R=[s.x,s.y,s.w,s.h],C_=[r2((s.at[0]+s.im.width/2)/128),r2((s.at[1]+s.im.height/2)/128)]; if(s.n==='s') J.stones.push({k:s.q.k,pic:R,c:C_,at:s.q.at,r:s.q.r}); else if(s.n==='f') J.stones[J.stones.length-1].faces=R; else J[s.n]={pic:R,c:C_}; } return [J,await blob(c,.92)]; }; }` });
    return p;
  };
  for (let i = 0; i < (+process.env.PAGES || 1); i++) brs.push(await launch());
  try {
    const errs = ERRS, pages = await Promise.all(brs.map(open)), p = pages[0];
    if (errs.length) throw new Error(errs.join('\n'));
    fs.mkdirSync(OUT, { recursive: true });
    for (const n of ['frozen', 'bound']) if (!want.length || want.includes(n)) fs.writeFileSync(path.join(OUT, n + '.webp'), Buffer.from(await p.evaluate(async ([k, P]) => { const c=mk(Math.round(9.2*P),Math.round(7.02*P)),g=c.getContext('2d'); HK=null; ZM=P/C; g.scale(ZM,ZM); X[k].draw(g,1); return blob(c,.92); }, ['r_' + n, PX]), 'base64'));
    for (const [n, [k, secs, still]] of Object.entries(KEYS)) {
      if (want.length && !want.includes(n)) continue;
      const t = still ?? await p.evaluate(k => X[k].L - .02, k);
      const t0 = Date.now(), [J, pic] = await p.evaluate(a => PICTURE(...a), [k, t, PX, n !== 'antes']); console.log(n, 'cut out,', Date.now() - t0, 'ms');
      fs.writeFileSync(path.join(OUT, n + '.webp'), Buffer.from(pic, 'base64'));
      let size = 0, n_ = Math.round(secs * FPS);
      if (n_) {
        const each = Math.ceil(n_ / pages.length), L = (await Promise.all(pages.map(async (p, i) => {
          const from = i * each, to = Math.min(n_, from + each), R = [];
          await p.evaluate(() => { window.LAST_ = null; }); if (from) await p.evaluate(a => FRAMES(...a), [k, from - 1, from, FPS, BLOCK]);
          for (let f = from; f < to; f += 10) R.push(...await p.evaluate(a => FRAMES(...a), [k, f, Math.min(to, f + 10), FPS, BLOCK])); return R; }))).flat();
        while (L.length > 1 && !L[L.length - 1][0].length) L.pop();
        const buf = L.map(f => Buffer.from(f[1], 'base64')), wh = await p.evaluate(() => [W, H]);
        const head = Buffer.from(JSON.stringify({ fps: FPS, w: wh[0], h: wh[1], px: 84, block: BLOCK, sizes: buf.map(b => b.length), squares: L.map(f => f[0]) }) + '\n');
        fs.writeFileSync(path.join(OUT, n + '.frames'), Buffer.concat([head, ...buf])); size = head.length + buf.reduce((a, b) => a + b.length, 0); J.secs = +(L.length / FPS).toFixed(2);
      }
      fs.writeFileSync(path.join(OUT, n + '.json'), JSON.stringify(J));
      console.log(n, J.stones.length, 'stones', J.secs || '', 's', (size / 1e6).toFixed(1), 'MB');
    }
    if (errs.length) throw new Error(errs.join('\n'));
  } finally { for (const b of brs) await b.close(); }
})();
