// The bodies of the barriers (v0.214): node tools/carto/barriers.cjs <folder of its code (barreras/codigo)> [sheet ...]
// With the delivery's own code, into godot/assets/spells/barriers: each a sheet of frames, eight a row; what each frame is, in BarrierFX (SHEETS). Under a minute; give names to draw only those.
// What has no body (wind, lightning, light, and what flies about) is painted live by BarrierFX.
const fs = require('node:fs'), path = require('node:path');
const { launch } = require('../pw.cjs');
const [src, ...only] = process.argv.slice(2);
if (!src) { console.error('Usage: node tools/carto/barriers.cjs <folder of its code (barreras/codigo)> [sheet ...]'); process.exit(1); }
const OUT = path.join(__dirname, '../../godot/assets/spells/barriers');
let js = ['base', 'orbs', 'braid', 'lances', 'lances2', 'body3d', 'novas', 'novas2', 'chan', 'chan2', 'shields', 'shields2', 'chains', 'chains2', 'orbit', 'orbit2', 'wave', 'wave2', 'wave3', 'beam', 'beam2', 'trap', 'bar', 'bar2', 'bar3', 'bar4', 'bar5']
  .map(f => fs.readFileSync(path.join(src, f + '.js'), 'utf8')).join('\n;\n');
const swap = (a, b) => { const n = js.split(a).length - 1; if (n !== 1) throw new Error(n + ' times: ' + a); js = js.replace(a, () => b); };
// nobody in the picture, and its state as asked
for (const n of ['bar_who', 'bar_crew', 'bar_shot', 'bar_dive', 'bar_burn', 'bar_bump', 'bar_mage']) swap('const ' + n + '=', 'var ' + n + '=');
swap('const bar_st=s=>', 'var bar_st=s=>window.ST||');
// what is inside each of them, to be called by itself
const open = (el, names) => swap(`BARS.${el}={N:${el === 'sand' ? "'Castillo" : ''}`, `window.B_${el}={${names}}; BARS.${el}={N:${el === 'sand' ? "'Castillo" : ''}`);
open('fire', 'nest,shell,bird'); open('earth', 'shellE,limbs'); open('water', 'bell,arms'); open('steel', 'bellS,yokeS');
open('frost', 'iglu,BITS'); open('sand', 'castle,topple,bank'); open('steam', 'bal'); open('dark', 'bat');
swap('/* scorched ground where it flew */ if(s>W0) wsoft(', 'if(0) wsoft('); swap('if(s>W0) for(let n=0;n<40;n++)', 'if(0) for(let n=0;n<40;n++)');
swap('    nest(g,c,eo(seg(s,BAR_T-.05', '    window.ONLY||nest(g,c,eo(seg(s,BAR_T-.05'); swap('if(s>W0){ const fin=', 'if(0){ const fin=');
swap('/* its prints */ if(wx>.1)', 'if(0)');
swap('/* the wet ground */ if(s>BAR_O)', "if(window.ONLY==='wet'&&s>BAR_O)"); swap('if(s>O1+.42) rim(', "if(window.ONLY==='wet'&&s>O1+.42) rim("); swap('/* it blows: jets with a wide foot in the crown, that tear into drops */ if(bl>0)', "if(window.ONLY!=='wet'&&bl>0)");
swap('if(s>BAR_T&&bl<.9){ const k=eo', "if(window.ONLY!=='wet'&&s>BAR_T&&bl<.9){ const k=eo"); swap('if(bl<1) bell(g,c,R', "if(window.ONLY!=='wet'&&bl<1) bell(g,c,R");
swap('    roots(g,c,eo(seg(s,BAR_T-.05', "    if(window.ONLY==='base') roots(g,c,eo(seg(s,BAR_T-.05"); swap('/* the shade of the crown */ if(s>BAR_T)', "if(window.ONLY==='base'&&s>BAR_T)");
swap('trunk(g,c,eo(seg(s,BAR_T,BAR_T+.4))*tk,s,ch,gp);', "if(window.ONLY==='base') trunk(g,c,eo(seg(s,BAR_T,BAR_T+.4))*tk,s,ch,gp);"); swap('if(s>BAR_T+.5&&s<BAR_O) for(let i=0;i<5;i++){ const e=((s-BAR_T-.5)', 'if(0) for(let i=0;i<5;i++){ const e=((s-BAR_T-.5)');
swap('for(let k=0;k<4;k++) branch(k); trunk(g,c,tk,s,ch,gp);', "if(window.ONLY==='crown') for(let k=0;k<4;k++) if(window.ARM==null||window.ARM===k) branch(k);"); swap('if(op<=0&&S_.see>0) wsoft(', 'if(0) wsoft(');
swap('lay.forEach(L=>L.length&&put(g,L));', "if(window.ONLY==='crown') lay.forEach((L,i)=>(window.ARM==null||i===window.ARM+1)&&L.length&&put(g,L));");
swap('an=i=>A0(i)+swp(s)+slap(i),bd=i=>', 'an=i=>window.ARM!=null?0:A0(i)+swp(s)+slap(i),bd=i=>window.ARM!=null?window.BEND:');
swap('const md=o.r<1.14?S_.see', 'const md=window.ARM==null&&o.r<1.14?0*S_.see');
swap('if(q.hh) { w_dust', 'if(0) { w_dust'); swap('if(s>SL+.04) w_dust', 'if(0) w_dust'); swap('if(s<h||s>=h+T) { shat(g,p,s,h+T,.6); return; }', 'if(window.ONLY) return; if(s<h||s>=h+T) { shat(g,p,s,h+T,.6); return; }');
swap('if(s>OP&&melt<1){ const gk', 'if(0){ const gk'); swap('for(let i=0;i<N;i++){ if(OUT.includes(i)) continue; const t=s-OP', 'for(let i=0;i<N;i++){ if(window.ONLY||OUT.includes(i)) continue; const t=s-OP');
js += `
;{ const nil=()=>{}; bar_who=bar_crew=bar_shot=bar_dive=bar_burn=bar_bump=bar_mage=bar_arrow=nil; }
const shT=(w,px,n,f)=>{ const a=Math.round(w*px),c=mk(a*Math.min(8,n),a*Math.ceil(n/8)),g=c.getContext('2d'); for(let i=0;i<n;i++){ const q=mk(a,a),h=q.getContext('2d'); h.translate(a/2,a/2); h.scale(px/C,px/C); f(h,i); g.drawImage(q,i%8*a,(i/8|0)*a); } return c.toDataURL('image/webp',.9); };
const sTill=()=>{ for(let i=0;i<3;i++) BAR_H[i]=-99; };
/* the delivery's own film of it, from its middle; off: where that is */
const fiLm=(el,s,o,st,off=BAR_C)=>g=>{ sTill(); window.ONLY=o; window.ST=st; g.save(); g.translate(-off[0]*C,-off[1]*C); BARS[el].draw(g,s); g.restore(); window.ONLY=window.ST=null; };
const St_=(k,n)=>({k,see:0,n,fl:0}), oO=[0,0];
window.SHEETS={
  /* 0-7 it closes; then four of its pulse for each number of blows */
  egg:()=>shT(5,76,24,(g,i)=>{ const n=i<8?0:(i-8)>>2; B_fire.shell(g,oO,i<8?0:((i-8)%4)/4*TAU/(4+3*n),St_(i<8?eio((i+1)/8):1,n),0); }),
  /* 0-7 it is gathered, 8-15 it goes to pieces */
  nest:()=>shT(6,64,16,(g,i)=>B_fire.nest(g,oO,i<8?eo((i+1)/8):1,1,i<8?0:(i-7)/8.5)),
  hatch:()=>shT(7,60,8,(g,i)=>fiLm('fire',BAR_O+.02+i*.065,'x',St_(1,3))(g)),
  phoenix:()=>shT(4.4,76,8,(g,i)=>B_fire.bird(g,oO,0,u=>[-.35-u*.05,0],i/8*TAU/13,1,1,.45)),
  /* 0-7 it opens over you, then four of its beat for each of 0 to 4 lights */
  bell:()=>shT(4.6,76,28,(g,i)=>B_water.bell(g,oO,1.98,i<8?0:((i-8)%4)/4*TAU/2,i<8?eio((i+1)/8):1,i<8?0:(i-8)>>2,0,1)),
  /* 0-3 its arms come out, 4-15 they wave (1.848 s) */
  arms:()=>shT(7,60,16,(g,i)=>B_water.arms(g,oO,1.98,(i<4?0:i-4)/12*TAU/3.4,i<4?(i+1)/5:1)),
  crown:()=>shT(11,50,10,(g,i)=>fiLm('water',BAR_O+.63+i*.068,'x',St_(1,3))(g)),
  wet:()=>shT(9,44,12,(g,i)=>fiLm('water',BAR_O+.7+i*.16,'wet',St_(1,3))(g)),
  /* 0-7 it closes, 8-11 with so many blows */
  tortoise:()=>shT(4.8,80,12,(g,i)=>B_earth.shellE(g,oO,0,St_(i<8?(i+1)/8:1,i<8?0:i-8))),
  /* 0-3 they come out, 4-15 it walks (2.99 squares) */
  limbs:()=>shT(7.4,64,16,(g,i)=>B_earth.limbs(g,oO,i<4?(i+1)/5:1,i<4?0:(i-4)/12*TAU/2.1,0)),
  crumble:()=>shT(7.4,60,12,(g,i)=>fiLm('earth',BAR_O+.55+1.75+.14+i*.115,'x',St_(1,3),[9.2,4.3])(g)),
  /* 0-7 swinging, from one side to the other (4 hangs still) */
  toll:()=>shT(5.8,72,9,(g,i)=>B_steel.bellS(g,oO,2,{k:1,see:0,tl:(i-4)/4*.35})),
  yoke:()=>shT(5,80,1,g=>B_steel.yokeS(g,oO,2)),
  broken:()=>shT(7.4,60,12,(g,i)=>fiLm('steel',5.77+i*.112,'x',St_(1,3))(g)),
  /* 0-7 it grows, 8-15 it opens, 16-23 its leaves fall */
  crownleaf:()=>shT(8.6,58,24,(g,i)=>fiLm('plant',i<8?1:i<16?BAR_O+.12+(i-7)/8*.5:6.75+(i-15)*.125,'crown',St_(i<8?(i+1)/8:1,0))(g)),
  /* 0-7 its roots and its trunk, 8-11 with so many blows, 12-15 it lets you out, 16-23 it is gone */
  trunk:()=>shT(6.6,66,24,(g,i)=>fiLm('plant',i<8?BAR_T+.02+i*.085:i<12?2:i<16?5.29+(i-11)*.09:6.75+(i-15)*.13,'base',St_(1,i<8?0:i<12?i-8:3))(g)),
  /* each of its four arms, bent from one side to the other in five */
  arm:()=>shT(6.6,56,20,(g,i)=>{ window.ARM=i/5|0; window.BEND=(i%5-2)*.45; fiLm('plant',5.0,'crown',St_(1,0),[BAR_C[0]+2.15,BAR_C[1]])(g); window.ARM=null; }),
  /* 0-9 it is built, 10 whole, 11 without the blocks at its foot */
  igloo:()=>shT(4.4,84,12,(g,i)=>B_frost.iglu(g,oO,{k:i<10?(i+1)/10.5:1,see:0,out:i===11?Array.from({length:12},(_,j)=>j):[]})),
  block:()=>shT(1.9,84,12,(g,i)=>{ const b=B_frost.BITS()[i],a=(i+.5)*TAU/12; rim(g,q=>bar_put(q,b,b.x-Math.cos(a)*1.77,b.y-Math.sin(a)*1.77,0,1),2,1,'#173a58'); }),
  top:()=>shT(8,54,12,(g,i)=>fiLm('frost',BAR_O+.4+.02+i*.125,'x',St_(1,3))(g)),
  /* 0-7 it rises, 8 whole, 9-15 it goes */
  castle:()=>shT(4.8,80,16,(g,i)=>B_sand.castle(g,oO,0,{k:i<8?eio((i+1)/8.5):1,T:[0,0,0],see:0,fall:i<9?0:(i-8)/7.6})),
  /* 0-9 over it goes, 10-15 it breaks up */
  tower:()=>shT(5,70,16,(g,i)=>B_sand.topple(g,[-1.35,0],0,i<10?i/9:1,3,i<10?0:(i-9)/6.6)),
  /* a bank of loose sand, from a little of it to all */
  bank:()=>shT(5.6,60,8,(g,i)=>B_sand.bank(g,[-1.25,0],0,2.25,[1.0,0],(i+1)/8,2)),
  /* 0-5 it is blown up, 6-13 it breathes */
  balloon:()=>shT(6.4,70,14,(g,i)=>B_steam.bal(g,oO,1.98,.95+Math.PI,(i<6?0:i-6)/8*TAU/2.6,{k:i<6?eio((i+1)/6.5):1,kn:1,see:0,nsh:1,nw:.2*Math.sin((i-6)/8*TAU)})),
  /* 0-7 tight, 8-15 with hardly any steam left */
  loose:()=>shT(4.6,72,16,(g,i)=>B_steam.bal(g,oO,1.2,0,i*.05,{el:.7,kn:0,nsh:1,nw:.55*Math.sin(i/8*TAU),sl:i<8?.1:.9,wob:t=>1+(i<8?.15:1)*(.075*Math.sin(t*3+i*.785)+.05*Math.sin(t*5-i*.785))})),
  bat:()=>shT(1.3,84,16,(g,i)=>rim(g,q=>B_dark.bat(q,oO,0,1,.55+.45*(.5+.5*Math.sin(i%8/8*TAU)),i<8?'#553494':'#33205c'),1.5,1,'#08050e')),
};`;
(async () => {
  fs.mkdirSync(OUT, { recursive: true });
  const names = [...js.slice(js.indexOf('window.SHEETS={')).matchAll(/^  (\w+):\(\)=>shT/gm)].map(m => m[1]).filter(n => !only.length || only.includes(n));
  const b = await launch();
  try {
    await Promise.all([0, 1, 2, 3].map(async k => {
      const p = await b.newPage(); const bad = [];
      p.on('pageerror', e => bad.push(String(e)));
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
