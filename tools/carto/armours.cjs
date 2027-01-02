// The armours' drawings (v0.224): node tools/carto/armours.cjs <folder of its code (armaduras/codigo)> [sheet ...]
// With the delivery's own code, into godot/assets/spells/armours: each a sheet of frames, eight a row; what each frame is, in ArmourFX (SHEETS). Under a minute; give names to draw only those.
// Fire, wind, lightning, the serpent's body, the red-hot robe and the shadow are painted live by ArmourFX. `icons` copies the twelve icons instead.
const fs = require('node:fs'), path = require('node:path');
const { launch } = require('../pw.cjs');
const [src, ...only] = process.argv.slice(2);
if (!src) { console.error('Usage: node tools/carto/armours.cjs <folder of its code (armaduras/codigo)> [sheet ...]'); process.exit(1); }
const OUT = path.join(__dirname, '../../godot/assets/spells/armours');
let js = ['base', 'orbs', 'braid', 'lances', 'lances2', 'body3d', 'novas', 'novas2', 'chan', 'chan2', 'shields', 'shields2', 'chains', 'chains2', 'orbit', 'orbit2', 'wave', 'wave2', 'wave3', 'beam', 'beam2', 'trap', 'bar', 'bar2', 'bar3', 'bar4', 'bar5', 'ring', 'ring2', 'ring3', 'arm', 'arm2', 'arm3']
  .map(f => fs.readFileSync(path.join(src, f + '.js'), 'utf8')).join('\n;\n');
const swap = (a, b) => { const n = js.split(a).length - 1; if (n !== 1) throw new Error(n + ' times: ' + a); js = js.replace(a, () => b); };
for (const n of ['rg_sh', 'w_glow', 'am_body', 'am_top']) swap('const ' + n + '=', 'var ' + n + '=');
const open = (el, names) => swap(`ARMS.${el}={N:`, `window.A_${el}={${names}}; ARMS.${el}={N:`);
open('water', 'snake,PAL'); open('earth', 'rocks'); open('steel', 'plate,PL_,suit'); open('plant', 'antl,bark,hedge'); open('frost', 'crown,mantle,frost,cry'); open('sand', 'half_,arm,horn'); open('steam', 'jets,puff'); open('light', 'wing,feather'); open('dark', 'hands');
// loops that close, and one bush at a time, each its own
swap("for(let i=0;t<t1;t+=.02)", "for(let i=window.BUSH||0;t<t1;t+=.02)");
swap('m.a+b+.1*Math.sin(s*3+j)', 'm.a+b'); swap('.035*Math.sin(s*16+i*3+j)*f', '.035*Math.sin(s*16.336+i*3+j)*f');
swap('m.a+dir(i)+.03*Math.sin(s*4+i)', 'm.a+dir(i)+.03*Math.sin(s*3.4+i)');
js += `
;{ const nil=()=>{}; w_glow=rg_sh=nil; }
const shT=(w,px,n,f)=>{ const a=Math.round(w*px),c=mk(a*Math.min(8,n),a*Math.ceil(n/8)),g=c.getContext('2d'); for(let i=0;i<n;i++){ const q=mk(a,a),h=q.getContext('2d'); h.translate(a/2,a/2); h.scale(px/C,px/C); f(h,i); g.drawImage(q,i%8*a,(i/8|0)*a); } return c.toDataURL('image/webp',.9); };
const oO=[0,0], D16=i=>i%16*TAU/16, mm=(i,k=1)=>({p:[0,0],a:D16(i),k}), up=(i,n)=>eio((i+1)/n), B3=Math.PI/2;
/* antlers and their flowers look at the clock: long ago on, and only then in flower */
const full=c=>c?5.5:2.9;
window.SHEETS={
  /* its head: toward each side, shut; 16-31, open */
  serpent:()=>shT(1.0,140,32,(g,i)=>{ const a=D16(i),PAL=A_water.PAL,L=[],K=1.1,f=(u,v,z)=>[(Math.cos(a)*u-Math.sin(a)*v)*K,(Math.sin(a)*u+Math.cos(a)*v)*K,.4+z*K],ad=(p,q,r,t,mt)=>L.push([...f(...p),r*K,...f(...q),t*K,mt]),op=i>15?1:0;
    ad([-.03,0,.02],[.05,0,.03],.088,.08,0); ad([.05,0,.03+.03*op],[.17,0,.01+.05*op],.07,.042,0); for(const v of [-1,1]){ ad([.0,.05*v,.05],[.09,.045*v,.05],.045,.03,0); if(op) ad([.06,.05*v*(1+op),-.02],[.19,.035*v*(1+2.2*op),-.03],.03,.016,1); ad([.075,.058*v,.085],[.085,.06*v,.088],.021,.019,3); ad([-.04,.065*v,.03],[-.19,.12*v,.02],.034,.006,2); ad([-.07,.06*v,.02],[-.16,.17*v,0],.026,.005,2); }
    rim(g,q=>solid(q,0,0,L,PAL,{k:.03,cam:9,seam:0,ink:[18,48,92]}),1.8,1,'#12305c'); }),
  /* toward each side, four of its walking; 64-127, complete */
  rocks:()=>shT(1.7,112,128,(g,i)=>A_earth.rocks(g,mm((i%64)>>2),(i%4)*TAU/48,1,i>>6,{step:1})),
  /* toward each side, its shoulder ahead */
  ram:()=>shT(1.7,112,16,(g,i)=>A_earth.rocks(g,mm(i),0,1,1,{sh:1})),
  /* to the right: 0-9 it comes, 10-19 it falls */
  rocks_on:()=>shT(3.4,80,20,(g,i)=>i<10?A_earth.rocks(g,mm(0),0,(i+.7)/10,0):A_earth.rocks(g,mm(0),0,1,.5,{off:(i-9.6)/10})),
  /* L, R, B, F toward each side; each about its own middle */
  plate:()=>shT(.75,150,64,(g,i)=>A_steel.plate(g,mm(i),{...A_steel.PL_[i>>4],u:0,v:0},0,1)),
  /* toward each side: still, one hand halfway and out, the other halfway and out */
  suit:()=>shT(1.9,104,80,(g,i)=>A_steel.suit(g,oO,D16(i%16),.3,[{},{punch:.5},{punch:1},{punch2:.5},{punch2:1}][i>>4])),
  /* (facing you) it puts itself together */
  suit_on:()=>shT(2.2,96,12,(g,i)=>A_steel.suit(g,oO,B3,.3,{rise:(i+.8)/12})),
  /* toward each side; 16-31, complete; then to the right, it grows */
  bark:()=>shT(1.3,130,40,(g,i)=>i<32?A_plant.bark(g,mm(i),.4,1,i>>4,0):A_plant.bark(g,mm(0),.4,(i-31)/9,0,0)),
  antlers:()=>shT(1.9,120,40,(g,i)=>i<32?A_plant.antl(g,mm(i),full(i>>4),1,i>>4):A_plant.antl(g,mm(0),1.2+.1*(i-32),(i-31)/9,0)),
  /* six bushes: four of each as it grows, whole, three as it withers */
  bush:()=>shT(1.15,110,48,(g,i)=>{ const j=i%8,v=i>>3; window.BUSH=v; A_plant.hedge(g,10+[.25,.33,.42,.6,.6,.6,.6,.6][j],()=>oO,10,10.01,j<5?99:10.6-.045*v-.05*(v%3)-.45*[.45,.62,.78][j-5]); window.BUSH=0; }),
  mantle:()=>shT(1.5,126,40,(g,i)=>{ const m=mm(i<32?i:0),k=i<32?1:(i-31)/9,c=i<32?i>>4:0; A_frost.mantle(g,m,1,k,c); A_frost.crown(g,m,.5,k,c); }),
  rime:()=>shT(4.3,70,1,g=>A_frost.frost(g,oO,0,1.9,1)),
  /* frost that sticks out of the ice's edge */
  spike:()=>shT(.5,96,4,(g,i)=>rim(g,q=>A_frost.cry(q,{p:[-.1,0],a:0,k:1},0,0,.16+.05*i,.035),1.3,1,'#1c3f63')),
  /* toward each side, four of its sand; then to the right, it comes */
  half:()=>shT(1.4,120,72,(g,i)=>i<64?A_sand.half_(g,mm(i>>2),(i%4)*.14,1,1):A_sand.half_(g,mm(0),.2,(i-63)/9,.5)),
  paw:()=>shT(2.5,96,72,(g,i)=>{ const F=n=>j=>[.12+.16*Math.sin(n*1.1+j*1.4),.95-.2*Math.max(0,Math.sin(n*.9+j*2)),0]; if(i<64) A_sand.arm(g,mm(i>>2),(i%4)*.14,1,1,{fg:F(i%4)}); else A_sand.arm(g,mm(0),.2,(i-63)/9,.5,{fg:F(0)}); }),
  /* to the right: 0-1 drawn back, 2-5 out, 6-8 it shuts, 9-13 back */
  claw:()=>shT(4.4,90,14,(g,i)=>{ const out=[0,0,.3,.62,.88,1,1,1,.97,.8,.6,.4,.22,.08][i],back=[.5,1,.4,0,0,0,0,0,0,0,0,0,0,0][i],cu=[.6,.95,.5,0,-.12,-.12,.4,.95,1.1,1,.8,.6,.4,.2][i],wf=i>8?.4:1; A_sand.arm(g,mm(0),.15*i,1,1,{out,back,to:[1.24,0],fg:()=>[cu,wf,i>2&&i<6?1:0]}); }),
  horn:()=>shT(1.1,130,16,(g,i)=>A_sand.horn(g,mm(i),0,1,1)),
  /* (.3846 s) to the right */
  jet:()=>shT(2.6,68,12,(g,i)=>A_steam.jets(g,{p:[-1,0],a:0,k:1},i/12/2.6,[[0,0,1.25,1.2]],1)),
  blow:()=>shT(4.2,54,10,(g,i)=>A_steam.puff(g,[-.9,0],0,(i+.4)/10*.8,0,1.9,.55)),
  /* (1.848 s) to the right; 16-31, four of them; 32-39, they open */
  wings:()=>shT(3.0,92,40,(g,i)=>{ const s=(i%16)/16*TAU/3.4,m=mm(0),W=(c,k)=>{ const bt=Math.sin(s*3.4),sp=eo(cl(k*1.15)); if(c) for(const S of [-1,1]) A_light.wing(g,m,s-.25,S,.85+.1*Math.sin(s*3.4-.8),.68,0,.75,0); for(const S of [-1,1]) A_light.wing(g,m,s,S,sp*(.86+.1*bt),.82+.25*c,bt,0,0); }; if(i<32) W(i>>4,1); else W(0,(i-31)/9); }),
  feather:()=>shT(.7,130,1,g=>rim(g,q=>A_light.feather(q,[.26,0],Math.PI,.5,.07,.3),1.5,1,'#7a5410')),
  /* toward each side, four of their feeling about */
  hands:()=>shT(1.7,116,64,(g,i)=>A_dark.hands(g,mm(i>>2),(i%4)*TAU/16,1,.5)),
};`;
(async () => {
  fs.mkdirSync(OUT, { recursive: true });
  if (only[0] === 'icons') {
    for (const el of ['fire', 'water', 'earth', 'wind', 'lightning', 'steel', 'plant', 'frost', 'sand', 'steam', 'light', 'dark']) fs.copyFileSync(path.join(src, '../iconos', el + '_armour.png'), path.join(OUT, '..', el + '-armour.png'));
    return console.log('12 icons');
  }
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
