// The campfire and the lights (v0.199), from what the Cartographer left for them: node tools/carto/hearth.cjs <delivery folder>
// Draws with the delivery's own code (codigo/), at 96 px a square, into godot/assets/hearth: each thing's strips, eight frames a row, twenty
// a second, and the loose pieces. Fire, sparks, breeze and the will-o'-wisp are left out of them: the game paints those itself
// (world/hearth_art.gd), so that they never repeat. What runs for ever has its end melted into its beginning. Sizes in pieces.json. Half a minute.
const fs = require('node:fs'), path = require('node:path');
const { launch } = require('../pw.cjs');
const [src] = process.argv.slice(2);
if (!src) { console.error('Usage: node tools/carto/hearth.cjs <delivery folder (hoguera)>'); process.exit(1); }
const OUT = path.join(__dirname, '../../godot/assets/hearth'), PX = 96;

(async () => {
  const code = path.join(src, 'codigo'), read = f => fs.readFileSync(path.join(code, f), 'utf8');
  const swap = (s, a, b) => { if (s.split(a).length !== 2) throw new Error('not once: ' + a); return s.replace(a, b); };
  let js = ['base.js', 'braid.js', 'core.js', 'solids.js', 'camp.js', 'lights.js'].map(read).join('\n');
  js = swap(js, 'C=112, W=7*C, H=4.3*C|0', 'C=80, W=8*C, H=6*C|0');
  js = swap(js, 'if(k<=.03) return; const {n=9,sw=0,sd=1', 'if(window.NOFIRE||k<=.03) return; const {n=9,sw=0,sd=1');
  js = swap(js, 'const {n=12,sw=0,sd=3,far=1}=o; if(k<=0) return;', 'const {n=12,sw=0,sd=3,far=1}=o; if(window.NOFIRE||k<=0) return;');
  js = swap(js, 'const em=seg(s,.75', 'const em=window.NOFIRE?0:seg(s,.75');
  const b = await launch();
  try {
    const p = await b.newPage();
    await p.addScriptTag({ content: js + `
;window.NOFIRE=1; const S=${PX}/C;
const one=(w,h,f)=>{ const c=mk(Math.round(w*${PX}),Math.round(h*${PX})),g=c.getContext('2d'); g.translate(c.width/2,c.height/2); g.scale(S,S); f(g); return c; };
/* n frames side by side; k: how many of the first ones come out of what would follow the last */
window.film=(w,h,n,f,k=0,fps=20)=>{ const a=Math.round(w*${PX}),b=Math.round(h*${PX}),c=mk(a*Math.min(8,n),b*Math.ceil(n/8)),g=c.getContext('2d'); for(let i=0;i<n;i++){ const x=i%8*a,y=(i/8|0)*b; if(i<k){ const q=mk(a,b),z=q.getContext('2d'); z.globalCompositeOperation='lighter'; z.globalAlpha=1-i/k; z.drawImage(one(w,h,g=>f(g,(n+i)/fps)),0,0); z.globalAlpha=i/k; z.drawImage(one(w,h,g=>f(g,i/fps)),0,0); g.drawImage(q,x,y); } else g.drawImage(one(w,h,g=>f(g,i/fps)),x,y); } return [c.toDataURL(),{n,w:a,h:b,fps}]; };
const up=f=>g=>{ g.translate(0,(FR0-.25)*C); g.rotate(-(FA+Math.PI/2)); f(g); }, sp=f=>g=>{ g.translate(-SP[0]*C,-SP[1]*C); f(g); };
/* the caught sparks let go */
const burst=(g,t,end)=>{ const z=.06*(1-end); circ(g,0,0,(z+.014)*C,'#e8a21c'); circ(g,0,0,z*C,'#fffef0'); for(let i=0;i<7;i++){ const A=i*TAU/7+.5*rnd(i),R=.18+.3*eo(end)*(.6+.8*rnd(i*3)),Q=Array.from({length:8},(_,j)=>{ const a=A+(j/7-.5)*.75*(1-end); return [Math.cos(a)*R*C,Math.sin(a)*R*C]; }); rib(g,Q,p=>(.014*(1-end)*lens(.1+.8*p)+.012)*C,'#8a5a10'); rib(g,Q,p=>(.014*(1-end)*lens(.1+.8*p)+.003)*C,'#fff3b4'); } for(let i=0;i<8;i++){ const A=i*2.4+.9*rnd(i),r0=.08+(.25+.5*rnd(i*5))*eo(end),z=(1-end)*(.5+rnd(i*3)); if(z>.05) bolt3(g,zig(Math.cos(A)*r0,Math.sin(A)*r0,Math.cos(A)*(r0+.2*z),Math.sin(A)*(r0+.2*z),Math.floor(t*13)*5+i,.25,3),.022*z+.004); } };
const SH=TAU/1.5;
window.F={
 'camp-born':[2.6,2.6,36,(g,t)=>hearth(g,t,t)], 'camp-end':[2,2,48,(g,t)=>hearth(g,t+7,t+7,t+.001)],
 'spring-born':[1.5,1.5,26,(g,t)=>sp(q=>spring(q,t,t))(g)], 'spring':[1.5,1.5,40,(g,t)=>sp(q=>spring(q,t+1.3,t+5))(g),10], 'spring-end':[1.5,1.5,28,(g,t)=>sp(q=>spring(q,t+7,t+7,t+.001))(g)],
 'fountain-born':[1.8,1.5,28,(g,t)=>up(q=>fountain(q,t,t))(g)], 'fountain':[1.8,1.5,40,(g,t)=>up(q=>fountain(q,t+1.4,t+5))(g),10], 'fountain-wind':[1.8,1.5,40,(g,t)=>up(q=>fountain(q,t+1.4,t+5,-1,0,1))(g),10], 'fountain-end':[1.8,1.5,18,(g,t)=>up(q=>fountain(q,t+7,t+7,t+.001))(g)],
 'stalk':[1.6,1.6,80,(g,t)=>stalk(g,t,t,seg(t,2.6,3.9))], 'stalk-falls':[3,2.4,50,(g,t)=>stalk(g,t+3.95,9,1,t/2.45)],
 'torch':[1.6,1.6,26,(g,t)=>torch(g,3.95,t+.001)], 'torch-out':[1.6,1.6,48,(g,t)=>torch(g,3.95,t+7,t+.001)],
 ...Object.fromEntries([0,1,2,3].flatMap(v=>[['shrooms-born-'+v,[1.2,1.2,30,(g,t)=>shrooms(g,t,t,v,1)]],['shrooms-'+v,[1.2,1.2,40,(g,t)=>shrooms(g,t/40*10*SH+1.5,9,v,1),0,10]]])),
 ...Object.fromEntries([0,1,2,3].flatMap(v=>[['rock-born-'+v,[2.4,2.4,26,(g,t)=>rock(g,t,t,v)]],['rock-breaks-'+v,[2.4,2.4,26,(g,t)=>rock(g,t+5,9,v,t+.001)]]])),
 'lantern':[.8,.8,40,(g,t)=>sparkBall(g,0,0,t+5,1)], 'lantern-weak':[.8,.8,24,(g,t)=>sparkBall(g,0,0,t+5,1,cl(t/1.2)*.99)], 'lantern-burst':[2,2,12,(g,t)=>burst(g,t,cl(t/.6+.05))],
};
window.P={ ...Object.fromEntries([0,1,2,3,4].map(v=>['wall-'+v,[1.3,1,g=>lay(g,wallS(v),0,0)]])), ...Object.fromEntries([0,1,2,3].map(v=>['rock-'+v,[1.6,1.6,g=>lay(g,rockS(v),0,0)]])) };
window.still=(w,h,f)=>one(w,h,f).toDataURL();` });
    fs.mkdirSync(OUT, { recursive: true });
    const save = (n, u) => fs.writeFileSync(path.join(OUT, n + '.png'), Buffer.from(u.split(',')[1], 'base64')), J = {};
    for (const k of await p.evaluate(() => Object.keys(F))) { const [u, o] = await p.evaluate(k => film(...F[k]), k); save(k, u); J[k] = o; }
    for (const k of await p.evaluate(() => Object.keys(P))) save(k, await p.evaluate(k => still(...P[k]), k));
    fs.writeFileSync(path.join(OUT, 'pieces.json'), JSON.stringify(J, null, 1) + '\n');
    console.log('wrote', Object.keys(J).length, 'strips');
  } finally { await b.close(); }
})();
