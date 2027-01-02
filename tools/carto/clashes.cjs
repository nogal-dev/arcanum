// What two orbs of different elements do to each other in the air (v0.223): node tools/carto/clashes.cjs <the delivery's folder (arcanum-hechizos/entrega)> [sheet ...]
// With the Cartographer's own code, into godot/assets/spells/clashes: each a sheet of frames, eight a row; what each frame is, in ClashFX (SHEETS). Half a minute; give names to draw only those.
// The shared parts (orbes-choques/codigo/fx.js) are the same ones the other forms will use. Shadows, sparks and embers are painted live by ClashFX.
const fs = require('node:fs'), path = require('node:path');
const { launch } = require('../pw.cjs');
const [src, ...only] = process.argv.slice(2);
if (!src) { console.error("Usage: node tools/carto/clashes.cjs <the delivery's folder (arcanum-hechizos/entrega)> [sheet ...]"); process.exit(1); }
const OUT = path.join(__dirname, '../../godot/assets/spells/clashes');
const read = (d, f) => fs.readFileSync(path.join(src, d, 'codigo', f + '.js'), 'utf8');
let js = [...['base', 'orbs', 'braid', 'lances', 'lances2', 'body3d', 'novas', 'novas2', 'chan', 'chan2', 'shields', 'shields2', 'chains', 'chains2'].map(f => read('escudos-que-giran', f)),
  ...['arts', 'seek', 'fx', 'clash'].map(f => read('orbes-choques', f))].join('\n;\n');
const swap = (a, b) => { const n = js.split(a).length - 1; if (n !== 1) throw new Error(n + ' times: ' + a); js = js.replace(a, () => b); };
swap('/* ---- earth and fire: the rock', 'window.CLH={fire};\n/* ---- earth and fire: the rock');
// (the wind's streams without the fire, before and after it; and how far the glass flies)
swap("DEF('wind-fire',", 'window.CLW={way,R,K,tc,tl,V,T,L1,arc};\nDEF(\'wind-fire\',');
swap('X.rodBreak=(g,{B,a,L=1,h=.8},e,d,sh=0)=>{', 'X.rodBreak=(g,{B,a,L=1,h=.8},e,d,sh=0,far=1)=>{');
swap('l=C*(.3+1.0*rnd(i*5)*(.4+.6*u))*f,up=', 'l=far*C*(.3+1.0*rnd(i*5)*(.4+.6*u))*f,up=');
// (the sand as it melts, without who is there nor what it leaves)
swap('if(e>.2){ const k=foot*(1-ei(seg(s,HT+.75,HT+1.15)));', 'if(!window.MELT){ if(e>.2){ const k=foot*(1-ei(seg(s,HT+.75,HT+1.15)));');
swap('/* the grains that did not melt fall round it */', '} /* the grains that did not melt fall round it */');
js += `
;const shT=(w,px,n,f)=>{ const a=Math.round(w*px),c=mk(a*Math.min(8,n),a*Math.ceil(n/8)),g=c.getContext('2d'); for(let i=0;i<n;i++){ const q=mk(a,a),h=q.getContext('2d'); h.translate(a/2,a/2); h.scale(px/C,px/C); f(h,i); g.drawImage(q,i%8*a,(i/8|0)*a); } return c.toDataURL('image/webp',.92); };
const O0=[0,0], ROD={B:O0,a:-.95,L:1.2,h:.85};
/* the halves, as in its steel-earth: e seconds since the cut */
const halfA=(m,e)=>-m*(.74*eio(seg(e,.03,.44))-.12*lens(seg(e,.42,.58))), TR=[.4,-.55*13,0];
const halfD=(m,e,crack=0)=>z=>FX.rock(z,O0,.3,2,TR,{crack,cut:{n:[0,1,0],side:m},tip:{ax:[1,0,0],a:halfA(m,e)}});
const whirl=(g,i,n,fr)=>{ const {R,K,tc,tl}=CLW,s=lerp(tc-.01,tl+.29,(i+.5)/n),open=eo(seg(s,tc-.01,tc+.13)),k=1-eio(seg(s,tl-.08,tl+.17));
  rim(g,q=>{ for(let j=0;j<10;j++){ if((j%5===0)!==fr) continue; const off=seg(s,tl-.05+.06*rnd(j+2),tl+.14+.15*rnd(j*3+1)); if(off>.95) continue; const r=C*R*(.4+1.0*((j*.618)%1))*open,a0=j*2.1+(Math.min(s,tl)+Math.max(0,s-tl)*.3)*(17+4*rnd(j)),fly=C*.75*off*(.6+.6*rnd(j+4)),ln=(1.5+1.5*rnd(j+3))*(1-.72*off),o=eo(off),P=Array.from({length:26},(_,i)=>{ const u=i/25,w=1+o*(.25+.6*rnd(j)),cu=j%2?seg(u,.72,1):0,a=a0-ln*(1-u)/Math.sqrt(w)+cu*1.3,rr=r*w*(.82+.2*u)*(1-.3*cu*cu); return [Math.cos(a)*rr-Math.sin(a0)*fly,Math.sin(a)*rr+Math.cos(a0)*fly]; }); rib(q,P,u=>C*(.03+.03*rnd(j+6))*lens(Math.pow(u,1.3)*.94+.04)*(1-.9*ei(off)),WT[j%3===1?0:j%3===2?1:2]); } },1.8,.9,'#6d929c'); };
window.SHEETS={
  /* rolling to the right, sixteen of its turning for each of four heats */
  rock:()=>shT(.96,100,64,(g,i)=>FX.rock(g,O0,.3,2,[.4,(i%16)/16*TAU,0],{hot:[.25,.55,.8,1][i>>4]})),
  /* (.3 s) the fire it goes through, to the right */
  parted:()=>shT(3.4,64,12,(g,i)=>FX.part(g,[C*.6,0],0,.3,(i+.5)/12,.36+i*.025)),
  flare:()=>shT(2.6,64,8,(g,i)=>{ const e=(i+.5)/8; for(const m of [-1,1]) FX.flare(g,[-C*.05,m*C*.12],Math.PI-m*.75,.8,m>0?.4:.5,e,.36+e*.16,m>0?3:11,m>0?5:7); }),
  /* five pieces of it, eight heats each, from red-hot to warm */
  bit:()=>shT(.5,120,40,(g,i)=>{ const u=(i%8)/7; FX.rock(g,O0,.16,(i>>3)+3,[(i>>3)+eo(u*2)*3,eo(u*2)*2.4,0],{hot:1-u*.8}); }),
  /* any stone as it falls to gravel */
  gravel:()=>shT(1.5,80,10,(g,i)=>FX.crumble(g,O0,.3,(i+.5)/10,2)),
  /* the halves of a rock cut from left to right: 0-15 the upper, 16-31 the lower one, .58 s falling open */
  half:()=>shT(.96,110,32,(g,i)=>halfD(i<16?-1:1,(i%16)/15*.58)(g)),
  /* 0-7 the upper: four cracking, four opening; 8-15 the lower */
  cracks:()=>shT(1.1,110,16,(g,i)=>{ const m=i<8?-1:1,j=i%8; if(j<4) halfD(m,.6,eo((j+1)/4))(g); else FX.split(g,O0,.3,eo((j-3)/4),m>0?2:0,halfD(m,.6,1)); }),
  /* (.72 s, the first ones closer together: ((i+.5)/24)^1.4) the sand with the lightning in it, as it goes to ground; the middle, where they met */
  melt:()=>shT(4,66,24,(g,i)=>{ const V=9,MID=(1.6+8.5)/2,tc=.25+(MID-1.6)/V-.03,c=SKH.q2(MID,0); window.MELT=window.NOWALL=1; g.translate(-c[0],-c[1]); SK['clash-sand-lightning'].act(g,tc+.72*Math.pow((i+.5)/24,1.4)); window.MELT=window.NOWALL=0; }),
  /* where it is stuck is the middle: 0-7 it comes down (.21 s), 8-23 it goes cold (.61 s) */
  rod:()=>shT(2.9,76,24,(g,i)=>{ const e=i<8?.13+.21*(i+1)/8:.34+.61*(i-7)/16,cool=seg(e,.36,.95); FX.rod(g,{...ROD,t:e,grow:eio(seg(e,.13,.34)),hot:[1-seg(cool,.3,1),1-seg(cool,0,.6)]}); }),
  /* the sand round its foot: 0-7 it spreads, 8-15 it goes cold; then the lip before it, the same */
  foot:()=>shT(1.5,90,32,(g,i)=>{ const j=i%16,e=j<8?.2+.24*(j+1)/8:.44+.61*(j-7)/8; FX.rodFoot(g,ROD,eo(seg(e,.2,.44)),1-seg(e,.4,1.05),i>>4); }),
  stump:()=>shT(.8,100,1,g=>FX.rodStump(g,ROD,1)),
  /* (1.05 s) broken, eight frames toward each of eight sides; the last eight, by itself */
  broken:()=>shT(3.9,62,72,(g,i)=>{ const e=1.05*Math.pow((i%8+.5)/8,1.5),d=(i>>3)*TAU/8; if(i<64){ FX.rodBreak(g,ROD,e,d,1); FX.rodBreak(g,ROD,e,d); } else { FX.rodBreak(g,ROD,e,Math.PI/2,1,.3); FX.rodBreak(g,ROD,e,Math.PI/2,0,.3); } }),
  /* (.58 s) round the middle; the fire is what goes between the two */
  whirl:()=>shT(4.6,60,16,(g,i)=>whirl(g,i,16,false)),
  over:()=>shT(4.6,60,16,(g,i)=>whirl(g,i,16,true)),
  /* the fire as it is taken round (.28 s), come from the right; and let go, to the right, the middle its head (loops in .292 s) */
  round:()=>shT(3.6,66,14,(g,i)=>{ const {way,K,L1,arc,tc,tl,V,T}=CLW,d=L1+arc*(i+.5)/14,s=T+d/V,tw=eo(seg(s,tc,tl)); CLH.fire(g,b=>{ const q=way(d-b/C); return [(q[0]-K[0])*C,(q[1]-K[1])*C,q[2]]; },s,1,tw,1+.35*tw); }),
  twist:()=>shT(3.2,66,16,(g,i)=>CLH.fire(g,b=>[-b,0,0],i/16*.2922,1,.75,1.26)),
};`;
(async () => {
  fs.mkdirSync(OUT, { recursive: true });
  const names = [...js.slice(js.indexOf('window.SHEETS={')).matchAll(/^  (\w+):\(\)=>shT/gm)].map(m => m[1]).filter(n => !only.length || only.includes(n));
  const b = await launch();
  try {
    await Promise.all([0, 1, 2, 3].map(async k => {
      const p = await b.newPage(); const bad = [];
      p.on('pageerror', e => bad.push(String(e)));
      const fly = el => 'data:image/png;base64,' + fs.readFileSync(path.join(OUT, '..', `fly-${el}.png`)).toString('base64');
      await p.evaluate(P => Promise.all(Object.entries(P).map(async ([k, v]) => { const i = new Image(); i.src = v; await i.decode(); window[k] = i; })), { ROSE: fly('sand'), ORB_lightning: fly('lightning'), ORB_steel: fly('steel') });
      await p.addScriptTag({ content: js });
      if (bad.length) throw new Error(bad.join('\n'));
      for (let i = k; i < names.length; i += 4) {
        const url = await p.evaluate(n => SHEETS[n](), names[i]).catch(e => { throw new Error(names[i] + ': ' + e); });
        fs.writeFileSync(path.join(OUT, names[i] + '.webp'), Buffer.from(url.split(',')[1], 'base64'));
      }
    }));
  } finally { await b.close(); }
  console.log(names.length + ' sheets');
})().catch(e => { console.error(e); process.exit(1); });
