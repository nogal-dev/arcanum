// The two bodies of the beams (v0.213) that come drawn: plant's flower and darkness's hands. node tools/carto/beams.cjs <folder of its code (barreras/codigo has it all)>
// With the delivery's own code, into godot/assets/spells/beams: each a sheet of frames, eight a row, turned to the right; sizes in BeamFX. Five seconds.
const fs = require('node:fs'), path = require('node:path');
const { launch } = require('../pw.cjs');
const [src] = process.argv.slice(2);
if (!src) { console.error('Usage: node tools/carto/beams.cjs <folder of its code (barreras/codigo has it all)>'); process.exit(1); }
const OUT = path.join(__dirname, '../../godot/assets/spells/beams'), PX = 160;
(async () => {
  const js = ['base', 'orbs', 'braid', 'lances', 'lances2', 'body3d', 'novas', 'novas2', 'chan', 'chan2', 'shields', 'shields2', 'chains', 'chains2', 'orbit', 'orbit2', 'wave', 'wave2', 'wave3', 'beam', 'beam2'].map(f => path.join(src, f + '.js')).map(f => fs.readFileSync(f, 'utf8')).join('\n;\n');
  const b = await launch();
  try {
    const p = await b.newPage(); const bad = [];
    p.on('pageerror', e => bad.push(String(e)));
    await p.addScriptTag({ content: js.replace(/const b_bell=/, 'var b_bell=').replace(/wsoft\(g,\.3,q=>\{ for\(const \{f\} of A\)/, '(()=>{})(g,.3,q=>{ for(const {f} of A)') + `
;window.sheet=(w,n,f)=>{ const a=Math.round(w*${PX}),c=mk(a*8,a*Math.ceil(n/8)),g=c.getContext('2d'); for(let i=0;i<n;i++){ const q=mk(a,a),h=q.getContext('2d'); h.translate(a/2,a/2); h.scale(${PX}/C,${PX}/C); f(h,i); g.drawImage(q,i%8*a,(i/8|0)*a); } return c.toDataURL('image/webp',.92); };
/* 0-7 it opens, 8-15 it leans, 16-27 it blows, over and over (.698 s) */
window.flower=()=>sheet(1.4,28,(g,i)=>b_bell(g,[0,0],0,i<8?eo((i+1)/8):1,i<16?0:(i-16)/12*TAU/9,i<16?0:1,i<8?0:i<16?.58*eio((i-7)/8):.58));
/* 0-7 they come up, 8-19 they hold, over and over (2.094 s) */
window.hands=big=>sheet(big?1.9:1.6,20,(g,i)=>k_grip(g,[-.025,-.04],i<8?0:(i-8)/12*TAU/3,i<8?eo((i+1)/8):1,0,big,1));` });
    fs.mkdirSync(OUT, { recursive: true });
    for (const [n, a] of [['flower', 'flower()'], ['hands', 'hands(0)'], ['hands3', 'hands(1)']]) {
      const url = await p.evaluate(a).catch(e => { throw new Error(bad.join('\n') || e); });
      fs.writeFileSync(path.join(OUT, n + '.webp'), Buffer.from(url.split(',')[1], 'base64'));
    }
  } finally { await b.close(); }
})().catch(e => { console.error(e); process.exit(1); });
