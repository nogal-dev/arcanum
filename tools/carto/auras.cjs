// The bodies of the auras (v0.215): node tools/carto/auras.cjs <the delivery's folder (entrega/auras)> [sheet ...]
// With the delivery's own code, into godot/assets/spells/auras: each a sheet of frames; what each frame is, in AuraFX (SHEETS). A few seconds; give names to draw only those.
// The pieces of ground that earth and sand lift: auras.py. The rest (fire, water, air, light, shadow...) is painted live: aura.gdshader.
const fs = require('node:fs'), path = require('node:path');
const { launch } = require('../pw.cjs');
const [src, ...only] = process.argv.slice(2);
if (!src) { console.error('Usage: node tools/carto/auras.cjs <the delivery (entrega/auras)> [sheet ...]'); process.exit(1); }
const OUT = process.env.OUT || path.join(__dirname, '../../godot/assets/spells/auras');
let js = ['base', 'orbs', 'braid', 'lances', 'lances2', 'body3d', 'novas', 'novas2', 'chan', 'chan2', 'shields', 'shields2', 'chains', 'chains2', 'orbit', 'orbit2', 'wave', 'wave2', 'wave3', 'beam', 'beam2', 'trap', 'bar', 'aura', 'aura2']
  // (what several forms share is not in it: it is in the barriers' folder, next to it)
  .map(f => [path.join(src, 'codigo', f + '.js'), path.join(src, '../barreras/codigo', f + '.js')].find(q => fs.existsSync(q))).map(f => fs.readFileSync(f, 'utf8')).join('\n;\n');
const swap = (a, b) => { const n = js.split(a).length - 1; if (n !== 1) throw new Error(n + ' times: ' + a); js = js.replace(a, () => b); };
swap('W=7*C, H=4.3*C|0', 'W=11*C, H=8.6*C|0');
swap("AUR.water={N:'Leviatán'", "window.A_water={spine,fishOver,splash}; AUR.water={N:'Leviatán'");
swap("AUR.plant={N:'Jardín", "window.A_plant={cap}; AUR.plant={N:'Jardín");
swap("AUR.frost={N:'Séquito", "window.A_frost={shatter}; AUR.frost={N:'Séquito");
swap("AUR.dark={N:'Festín", "window.A_dark={jaws}; AUR.dark={N:'Festín");
js += `
;const shT=(w,px,n,row,f)=>{ const a=Math.round(w*px),c=mk(a*Math.min(row,n),a*Math.ceil(n/row)),g=c.getContext('2d'); for(let i=0;i<n;i++){ const q=mk(a,a),h=q.getContext('2d'); h.translate(a/2,a/2); h.scale(px/C,px/C); f(h,i); g.drawImage(q,i%row*a,(i/row|0)*a); } return c.toDataURL('image/webp',.9); };
const M_=[5.5,4.3];
window.SHEETS={
  /* 0-19: from .4 s before it bites to .36 after, a twenty-fifth of a second apart; its bite in the middle, going right */
  fish:()=>shT(6.2,72,20,5,(g,i)=>{ const s=-.4+i*.04,wT=TAU/3,P=t=>{ const a=-Math.PI/2+wT*t,e=t/.36; return [M_[0]+Math.cos(a)*2.05,M_[1]+Math.sin(a)*2.05,Math.abs(e)<1?-.55+1.35*(1-e*e):-.55]; };
    g.translate(-M_[0]*C,-(M_[1]-2.05)*C); const jaw=s<-.20?eo(seg(s,-.40,-.28)):1-eio(seg(s,-.20,-.11)); A_water.fishOver(g,M_,A_water.spine(P,s+.10),jaw); }),
  foam:()=>shT(3.6,80,12,6,(g,i)=>{ g.translate(-M_[0]*C,-M_[1]*C); A_water.splash(g,M_,(i+.6)/12.4,1,3); }),
  /* four kinds, each from fresh to dry in five */
  cap:()=>shT(1,110,20,5,(g,i)=>{ const c=A_plant.cap(i/5|0,i%5/4),S=C*.95; g.drawImage(c,-S/2,-S/2,S,S); }),
  ice:()=>shT(3.4,80,12,6,(g,i)=>{ g.translate(-M_[0]*C,-M_[1]*C); window.w_glow=()=>{}; A_frost.shatter(g,M_,.02+i*.064,1.15,1); }),
  /* open to shut */
  jaws:()=>shT(2.6,96,9,9,(g,i)=>{ g.translate(-M_[0]*C,-M_[1]*C); const d=A_dark.jaws(g,M_,0,1,1-i/8,1); d&&d(); }),
};`;
(async () => {
  fs.mkdirSync(OUT, { recursive: true });
  const names = [...js.slice(js.indexOf('window.SHEETS={')).matchAll(/^  (\w+):\(\)=>shT/gm)].map(m => m[1]).filter(n => !only.length || only.includes(n));
  const b = await launch();
  try {
    await Promise.all([0, 1, 2].map(async k => {
      const p = await b.newPage(); const bad = [];
      p.on('pageerror', e => bad.push(String(e)));
      await p.addScriptTag({ content: js });
      if (bad.length) throw new Error(bad.join('\n'));
      for (let i = k; i < names.length; i += 3) {
        const url = await p.evaluate(n => SHEETS[n](), names[i]).catch(e => { throw new Error(names[i] + ': ' + e); });
        fs.writeFileSync(path.join(OUT, names[i] + '.webp'), Buffer.from(url.split(',')[1], 'base64'));
      }
    }));
  } finally { await b.close(); }
  console.log(names.length + ' sheets');
})().catch(e => { console.error(e); process.exit(1); });
