// The circling shields' drawings (v0.217): node tools/carto/rings.cjs <folder of its code (escudos-que-giran/codigo)> [sheet ...]
// With the delivery's own code, into godot/assets/spells/rings: each a sheet of frames, eight a row; what each frame is, in RingFX (SHEETS). A minute or so; give names to draw only those.
// Lightning, the trails, the sparks and the shadows are painted live by RingFX. What breaks or bursts has its frames closer together at the beginning (EX).
const fs = require('node:fs'), path = require('node:path');
const { launch } = require('../pw.cjs');
const [src, ...only] = process.argv.slice(2);
if (!src) { console.error('Usage: node tools/carto/rings.cjs <folder of its code (escudos-que-giran/codigo)> [sheet ...]'); process.exit(1); }
const OUT = path.join(__dirname, '../../godot/assets/spells/rings');
let js = ['base', 'orbs', 'braid', 'lances', 'lances2', 'body3d', 'novas', 'novas2', 'chan', 'chan2', 'shields', 'shields2', 'chains', 'chains2', 'orbit', 'orbit2', 'wave', 'wave2', 'wave3', 'beam', 'beam2', 'trap', 'bar', 'bar2', 'bar3', 'bar4', 'bar5', 'ring', 'ring2', 'ring3']
  .map(f => fs.readFileSync(path.join(src, f + '.js'), 'utf8')).join('\n;\n');
const swap = (a, b) => { const n = js.split(a).length - 1; if (n !== 1) throw new Error(n + ' times: ' + a); js = js.replace(a, () => b); };
// nobody in the picture, and no shadows nor glows (the game lays its own)
for (const n of ['bar_who', 'bar_mage', 'rg_sh', 'rg_all', 'rg_heal', 'rg_arrow', 'rg_patch', 'w_glow']) swap('const ' + n + '=', 'var ' + n + '=');
const open = (el, names) => swap(`RINGS.${el}={N:`, `window.R_${el}={${names}}; RINGS.${el}={N:`);
open('fire', 'wall'); open('earth', 'moon'); open('steel', 'disc,broken'); open('sand', 'hand,fallG,fallS'); open('water', 'bub,pop'); open('wind', 'whirl'); open('plant', 'leaf,fruit,scraps,juice');
open('ice', 'flake,shard,chips'); open('steam', 'pot,cloud,sherds'); open('light', 'halo,broke'); open('dark', 'mask,pool,smoke,fist,bang');
// loops that close
swap('Math.sin(2*t+s*3.1+i)', 'Math.sin(2*t+s*3.1416+i)'); swap('Math.sin(3*t-s*4.3+i*2)', 'Math.sin(3*t-s*4.7124+i*2)'); swap('Math.cos(t-s*1.3-i*2)', 'Math.cos(t-s*1.5708-i*2)'); swap('Math.cos(s*.9),v*1.8+9+Math.sin(s*.9)', 'Math.cos(s*1.5708),v*1.8+9+Math.sin(s*1.5708)');
swap('P(s*2.3*sp+n*Math.PI', 'P(s*1.8*sp+n*Math.PI'); swap('Math.sin(s*3.1+n*2.3+i)', 'Math.sin(s*3.6+n*2.3+i)');
swap('const halo=(g,p,r,a,s,i,{fl=FL,k=1,z=.35,sp=1}={})=>{', 'const halo=(g,p,r,a,s,i,{fl=FL,k=1,z=.35,sp=1}={})=>{ if(window.ONLY) return;');
js += `
;{ const nil=()=>{}; bar_who=bar_mage=w_glow=rg_sh=rg_all=rg_heal=rg_arrow=nil; }
const shT=(w,px,n,f)=>{ const a=Math.round(w*px),c=mk(a*Math.min(8,n),a*Math.ceil(n/8)),g=c.getContext('2d'); for(let i=0;i<n;i++){ const q=mk(a,a),h=q.getContext('2d'); h.translate(a/2,a/2); h.scale(px/C,px/C); f(h,i); g.drawImage(q,i%8*a,(i/8|0)*a); } return c.toDataURL('image/webp',.9); };
const oO=[0,0], D16=i=>i%16*TAU/16, rgx_=(i,n,T)=>T*Math.pow((i+.5)/n,1.6);
const rgx_crumbs=(g,e,n,R,sp)=>{ rg_dust(g,oO,seg(e,0,.65),.8*R,2); for(let j=0;j<n;j++){ const a=sp?(j-(n-1)/2)*.42+.3*(rnd(j)-.5):(j%2?1:-1)*(.75+.28*(j>>1)+.2*rnd(j+9)),f=eo(seg(e,0,.58)),p=koff(oO,a,.12+(.4+.95*((j*.618)%1))*f*R),z=(.05+.14*Math.pow(rnd(j*5+1),2.2))*(1-eio(seg(e,1.0,1.5))); if(z>.02) krock(g,...kp(p),z,j+3,f*5*rnd(j)+j,f*4,j,['#d8cdb4','#b3a890','#8d8370','#665e50','#48423a'],.3*lens(f)); } };
const rgx_spores=(g,e)=>{ rg_spill(g,oO,.5,['#6a3c78','#9a68a8'],'#2a1430',e/.25,1-eio(seg(e,1.9,2.8)),4); for(let n=0;n<8;n++){ const b=n*2.4+.35*e,d=(n?.55+.75*rnd(n*3):0)*eo(seg(e,0,.55))+.12*e,f=eo(seg(e,.02*n,.45+.04*n))*(1-eio(seg(e,1.8+.1*n,2.4+.09*n))),q=koff(oO,b,d),gr=n%3===1,z=(.3+.14*rnd(n*7))*(gr?.55:1)*f*(1+.08*Math.sin(e*4+n*2)),L=[]; for(let m=0;m<5;m++){ const w=m*TAU/5+n+e*(n%2?.9:-.8); L.push([...koff(q,w,z*(.35+.65*rnd(n+m*3))),z*(.28+.7*rnd(n*5+m))]); } L.push([...q,z*.8]); rg_mass(g,L,gr?['#8f9a3c','#b9c552','#dbe58a']:['#7a5088','#9c70ac','#bb96c8'],gr?'#5f6a28':'#5a3668',.62,1.1); } };
const rgx_rime=(g,s)=>{ const k=eo(seg(s,0,.55)),z=1-eio(seg(s,1.5,2.2)); if(z>.02) wsoft(g,.9*z,q=>{ for(const [W_,c,o] of [[1,'#8fcdf2',0],[.55,'#e6f7ff',-.012]]) for(let n=0;n<17;n++){ const a=n*TAU/17+.22*rnd(n),l=(.85+.75*rnd(n*3))*k*(.35+.65*z),w=C*.075*W_,at_=u=>{ const p=koff(oO,a+.06*Math.sin(u*5+n),l*u); return [p[0]*C,(p[1]+o)*C]; }; rib(q,Array.from({length:9},(_,m)=>at_(m/8)),u=>w*(1.25-u)+.2,c); for(const [u,sd] of [[.38,1],[.5,-1],[.64,1],[.78,-1]]){ const [x,y]=at_(u),L_=C*.3*(1.15-u)*k; rib(q,[[x,y],[x+Math.cos(a+sd*.95)*L_*.5,y+Math.sin(a+sd*.95)*L_*.5],[x+Math.cos(a+sd*.95)*L_,y+Math.sin(a+sd*.95)*L_]],v=>w*.6*(1-v)+.2,c); } } }); };
window.SHEETS={
  /* facing right, sixteen of its boiling for each of three heats (and standing up by its foot) */
  wall:()=>shT(3.2,60,48,(g,i)=>R_fire.wall(g,[-.35,0],.66,(i%16)*.083,0,0,{hot:[0,.5,1][i>>4]})),
  fly:()=>shT(4.4,56,8,(g,i)=>R_fire.wall(g,[.55,0],.66,i*.083,2,0,{hot:1,bk:0,hg:1.8,wd:1.25})),
  blast:()=>shT(3.4,64,12,(g,i)=>rg_blast(g,oO,0,(i+.3)/12*.62,1)),
  /* (4 s) */
  bubble:()=>shT(1.15,92,32,(g,i)=>R_water.bub(g,oO,.45,i/8,0)),
  big:()=>shT(1.9,84,24,(g,i)=>R_water.bub(g,oO,.8,i/6,1,{j:.25})),
  pop:()=>shT(4.2,62,14,(g,i)=>R_water.pop(g,oO,.8,rgx_(i,14,1.65),0)),
  moon:()=>shT(.9,110,32,(g,i)=>R_earth.moon(g,oO,.37,.7,-i/32*TAU,0)),
  /* 0-11 on whoever struck, to the right; 12-23 all round */
  crumble:()=>shT(3.9,60,24,(g,i)=>rgx_crumbs(g,rgx_(i%12,12,1.5),i<12?8:12,1,i<12)),
  /* (1.708 s) */
  whirl:()=>shT(1.5,92,32,(g,i)=>R_wind.whirl(g,oO,.6,i/32*1.708,0)),
  waft:()=>shT(2.3,76,8,(g,i)=>R_wind.whirl(g,oO,.6,1.708+i*.05,0,1-(i+1)/9)),
  /* towards each of sixteen sides, four of its turning each; 64-79, upright */
  disc:()=>shT(1.0,92,80,(g,i)=>i<64?R_steel.disc(g,oO,.4,D16(i>>2),1.0,(i%4)*TAU/16):R_steel.disc(g,oO,.4,D16(i),1.32,.3)),
  spin:()=>shT(1.0,92,8,(g,i)=>R_steel.disc(g,oO,.4,0,0,i*TAU/32)),
  /* 0-11 struck from the right, 12-23 lying */
  broken:()=>shT(3.2,64,24,(g,i)=>R_steel.broken(g,oO,.36,2,rgx_(i%12,12,1.25),i<12?1:7,i<12?0:null)),
  /* towards each side, four of its sand */
  hand:()=>shT(1.9,66,64,(g,i)=>R_sand.hand(g,oO,D16(i>>2),.08,(i%4)*.11,{up:1.1})),
  /* to the right: 0-3 flying, 4-7 it shuts, 8-13 it comes apart; 14-19 open, it comes apart */
  grab:()=>shT(2.2,72,20,(g,i)=>i<4?R_sand.hand(g,oO,0,0,i*.11,{up:.5}):i<8?R_sand.hand(g,oO,0,.38*(i-3)/4,.5+i*.05,{up:lerp(.5,.1,(i-3)/4),sp:(i-3)/4}):i<14?R_sand.hand(g,oO,0,.38,.9+i*.05,{up:.1,sp:1,die:(i-7.4)/6.2}):R_sand.hand(g,oO,0,0,i*.05,{up:1.1,die:(i-13.4)/6.2})),
  falls:()=>shT(1.9,66,10,(g,i)=>{ R_sand.fallG(g,oO,rgx_(i,10,1.25),0,.45); R_sand.fallS(g,oO,rgx_(i,10,1.25),0,.45); }),
  /* towards each side: green, turning, ripe, going off, rotten */
  leaf:()=>shT(1.6,76,80,(g,i)=>R_plant.leaf(g,oO,.46,D16(i),.4,0,[0,.5,1,1.5,2][i>>4])),
  scraps:()=>shT(2.9,62,24,(g,i)=>R_plant.scraps(g,oO,rgx_(i%8,8,.93),0,i>>3,0,1.1)),
  /* green, ripe */
  juice:()=>shT(2.2,62,16,(g,i)=>R_plant.juice(g,oO,rgx_(i%8,8,1.05),0,i<8?['#8cc24a','#d8f08a']:['#f59a3c','#ffcf70'],i<8?'#2c4a1a':'#6a3410',.8)),
  spores:()=>shT(4.0,54,16,(g,i)=>rgx_spores(g,rgx_(i,16,2.95))),
  flake:()=>shT(1.4,88,24,(g,i)=>i<16?R_ice.flake(g,oO,.52,D16(i),.5,0):R_ice.flake(g,oO,.52,0,.5,0,{fl:.92,turn:-(i-16)*TAU/48})),
  shard:()=>shT(.95,92,3,(g,i)=>R_ice.shard(g,oO,0,1,i,0)),
  chips:()=>shT(2.6,64,8,(g,i)=>R_ice.chips(g,oO,(i+.4)/8*.54,0,.9)),
  rime:()=>shT(3.7,56,12,(g,i)=>rgx_rime(g,rgx_(i,12,2.15))),
  /* eight of each: whole, one blow, two, and red hot */
  pot:()=>shT(1.9,70,32,(g,i)=>{ const k=i>>3; R_steam.pot(g,oO,.38,0,(i%8)*.083,0,{sw:[0,.3,.63,1][k],ht:k===3?1:0,lid:[.25,.45,.6,.8][k]}); }),
  puff:()=>shT(4.2,48,10,(g,i)=>R_steam.cloud(g,oO,(i+.4)/10*1.28,0,1)),
  boom:()=>shT(4.4,54,12,(g,i)=>R_steam.cloud(g,oO,(i+.3)/12*1.28,0,1,1)),
  sherds:()=>shT(4.0,56,24,(g,i)=>R_steam.sherds(g,oO,rgx_(i%12,12,1.42),0,1.5,i<12?0:1)),
  /* (1.745 s) leaning, to the right; and lying */
  halo:()=>shT(1.8,84,16,(g,i)=>R_light.halo(g,oO,.5,0,i/16*1.7453,0)),
  hoop:()=>shT(4.3,56,16,(g,i)=>R_light.halo(g,oO,1.5,0,i/16*1.7453,0,{fl:1,z:0})),
  /* it opens, a square to your right, and goes into you */
  opens:()=>shT(3.0,76,12,(g,i)=>R_light.broke(g,[1,0],0,(i+.4)/12*.94,0,oO)),
  column:()=>shT(4.4,54,16,(g,i)=>{ window.ONLY=1; g.save(); g.translate(-8.7*C,-4.8*C); RINGS.light.draw(g,6.13+i*.09); g.restore(); window.ONLY=0; }),
  /* each of the three towards each side */
  mask:()=>shT(1.8,78,48,(g,i)=>R_dark.mask(g,oO,.48,D16(i),.3,i>>4)),
  /* to the right, six each: its mouth shuts and it sinks; and thrown */
  gulp:()=>shT(1.8,70,18,(g,i)=>{ const e=(i%6+.3)*.083; R_dark.mask(g,oO,.48*lerp(1.12,.12,eio(seg(e,.14,.5))),0,e,i/6|0,{op:1-eo(seg(e,0,.14)),rag:1-seg(e,.1,.3)}); }),
  thrown:()=>shT(3.0,66,18,(g,i)=>R_dark.mask(g,[.35,0],.48,0,(i%6)*TAU/78,i/6|0,{op:.25,rag:.8,x_:1})),
  worn:()=>shT(1.3,84,3,(g,i)=>R_dark.mask(g,oO,.34,0,.3,i,{fl:.7,rag:.6})),
  pool:()=>shT(1.5,70,12,(g,i)=>R_dark.pool(g,oO,.6,i/12*TAU)),
  fist:()=>shT(1.8,80,1,g=>R_dark.fist(g,oO,0,.9)),
  smoke:()=>shT(2.4,60,8,(g,i)=>R_dark.smoke(g,oO,(i+.5)/8*.74,0,.8)),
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
