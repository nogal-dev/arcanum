// The Cartographer's new boulders (cut by planes, each face with its light) into the game: node tools/carto/stones.cjs <encargos folder>
// 1. The five big ones of Dunstan's rockslide, in every state of the trouble, in place of the old ones (run it after troubles.cjs scenes), with
//    which way each of their faces looks (godot/assets/rocks/slide-rockN-faces.png, for world/hit_marks.gd).
// 2. Forty of each size to choose from, for the rocks, stones and pebbles of the zones (test/stones/): then python tools/carto/rocks.py.
const fs = require('node:fs'), path = require('node:path');
const { launch } = require('../pw.cjs');
const [src] = process.argv.slice(2);
if (!src) { console.error("Usage: node tools/carto/stones.cjs <the Cartographer's encargos folder>"); process.exit(1); }
const ROOT = path.join(__dirname, '../..'), TR = path.join(ROOT, 'godot/assets/troubles'), ROCKS = path.join(ROOT, 'godot/assets/rocks'), PICK = path.join(ROOT, 'test/stones');
const SLIDE = [[21, .36], [12, .5], [3, .52], [5, .74], [8, .58]];      // rock0 to rock4: which one, and its radius in squares
const COUNT = 40, PX = 160;

(async () => {
  const S = path.join(src, 'arcanum-conjuros/src'), H = path.join(src, 'arcanum-hechizos/src'), read = (d, f) => fs.readFileSync(path.join(d, f), 'utf8');
  let js = [read(H, 'base.js'), read(H, 'braid.js'), ...['core.js', 'solids.js', 'soft.js', 'camp.js', 'lights.js', 'rocks.js'].map(f => read(S, f))].join('\n');
  const faces = read(path.join(src, 'arcanum-marcas/src'), 'faces.mjs');
  const face3 = faces.slice(faces.indexOf('const hex='), faces.indexOf('/* the ground with all that lies still'));
  if (!face3.includes('function face3')) throw new Error('the faces are not where they were');
  const b = await launch();
  try {
    const p = await b.newPage();
    const errs = []; p.on('pageerror', e => errs.push(e.message));
    await p.addScriptTag({ content: js + '\n' + face3 + `
/* one alone: px a square, n squares wide */
window.stone=(sd,r,px,n,o={})=>{ const c=mk(Math.round(px*n),Math.round(px*n)),g=c.getContext('2d'); g.scale(px/C,px/C); g.translate(n/2*C,n/2*C);
  if(o.faces){ face3(g,boulder(sd),0,0,r,r*.9,0); return c.toDataURL(); }
  if(!o.bare) shadeS(g,0,0,r*.97,0,.3);
  const pal=o.burnt?['#6a6058','#4d453f','#3a3430','#2b2624','#1f1b1a','#151212']:o.cold?['#cfd4de','#a8afbd','#838a98','#5f6573','#434955','#2c3038']:QR, v={pal,frost:o.frost||0,wet:o.wet||0,ink:o.ink};
  if(o.split){ const [A,B]=halves(sd,V3.n([1,.25,.1])); stone3(g,B,-.07,0,r,I3,v); stone3(g,A,.07,0,r,I3,v);
    for(const y of [-.35,.3]){ const P=[[-r-.12,y*r-.05],[-r-.12,y*r+.07],[-.1,y*r+.03],[-.1,y*r-.01]].map(q=>[q[0]*C,q[1]*C]); poly(g,P,'#c9d4e2'); g.lineWidth=2.4; g.lineJoin='round'; g.strokeStyle=INK; g.stroke(); } }
  else stone3(g,boulder(sd),0,0,r,I3,v);
  if(o.burnt) for(let i=0;i<3;i++){ const a=i*2.1+sd,d=r*.45*rnd(sd+i),x=Math.cos(a)*d,y=Math.sin(a)*d; line(g,[[x-.1,y-.05],[x-.02,y+.02],[x+.04,y-.01],[x+.12,y+.07]].map(q=>[q[0]*C,q[1]*C]),2,'#d9622a',.8*o.burnt); }
  return c.toDataURL(o.webp?'image/webp':'image/png',.95); };` });
    if (errs.length) throw new Error(errs.join('\n'));
    const put = (f, u) => { fs.mkdirSync(path.dirname(f), { recursive: true }); fs.writeFileSync(f, Buffer.from(u.split(',')[1], 'base64')); };
    const draw = (...a) => p.evaluate(a => stone(...a), a);
    const F = path.join(TR, 'art.json'), art = JSON.parse(fs.readFileSync(F, 'utf8')), sc = art.scenes.rockslide; let n = 0;
    for (const [key, look] of Object.entries(sc.looks)) {
      const [, state, el] = key.match(/^blocked-([a-z]*)-(?:c:)?([a-z]*)/), made = key.includes('c:'), k = made ? 1 : (+key.match(/(\d+)$/)?.[1] || 0) / 100;
      for (let i = 0; i < 5; i++) {
        const q = look.parts['rock' + i]; if (!q || !look['rock' + i]) continue;
        const o = { webp: 1, split: q.split };
        if (el === 'fire' && state !== 'frozen') o.burnt = k;
        if (state === 'frozen' && !el || el === 'frost' && !made) o.frost = state ? 1 : k;
        if (el === 'steam' || el === 'water') o.wet = k;
        if (o.burnt && o.burnt < .5) { delete o.burnt; o.wet = .6; }
        put(path.join(TR, look['rock' + i]), await draw(...SLIDE[i], sc.px || art.px || 70, 2, o)); n++;
        q.r = SLIDE[i][1]; q.rot = 0;      // (their light is painted on: they never turn)
      }
    }
    fs.writeFileSync(F, JSON.stringify(art, null, 1));
    for (let i = 0; i < 5; i++) put(path.join(ROCKS, `slide-rock${i}-faces.png`), await draw(...SLIDE[i], 70, 2, { faces: 1 }));
    for (let i = 0; i < COUNT; i++) { put(path.join(PICK, i + '.png'), await draw(100 + i, 1, PX, 2.5, { bare: 1 })); put(path.join(PICK, i + '-faces.png'), await draw(100 + i, 1, PX, 2.5, { faces: 1 })); }
    // the small ones, at their own size (their outline is as wide as the big ones'): loose stones, those that lie in the snow, and pebbles
    for (let i = 0; i < COUNT; i++) { put(path.join(PICK, 'small-' + i + '.png'), await draw(200 + i, .42, 320, 1.25, { bare: 1 })); put(path.join(PICK, 'cold-' + i + '.png'), await draw(300 + i, .42, 320, 1.25, { bare: 1, cold: 1 })); put(path.join(PICK, 'coldbig-' + i + '.png'), await draw(300 + i, .84, 160, 2.5, { bare: 1, cold: 1 })); put(path.join(PICK, 'bit-' + i + '.png'), await draw(400 + i, .118, 640, .375, { bare: 1, ink: 2.6 })); }
    console.log('wrote', n, 'pictures of the slide and', COUNT, 'to choose from');
  } finally { await b.close(); }
})();
