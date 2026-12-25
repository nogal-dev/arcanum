// The capital's quest pieces (Cartographer v1044+, instructions/capital-quests.md there; ordered in v0.116): the sips and the
// Great Gulp in layers, the bell's clay in its twelve pieces and what the pit holds, the lantern's glass and what each element
// leaves in it, the water keys, what holds things, the shut mill's boards and its cellar with its pump. Every picture is
// centred on its frame. What turns comes without its shadow: the game draws it from its outline, always falling the same way
// (world/quest_art.gd). The cellar's pipes and its crack are strips along the game's own paths (data/cellar_data.gd).
// Writes godot/assets/quests/*.webp and quests.json. Usage: node tools/carto/quests.cjs <cartografo.html> [name ...]
const fs = require('fs'), path = require('path');
const { openCarto, savePng } = require('./carto.cjs');
const OUT = 'godot/assets/quests', PX = 96, SIP = 160;
const src = fs.readFileSync('godot/data/cellar_data.gd', 'utf8').replace(/\r/g, '');
const pick = re => JSON.parse(re.exec(src)[1].replace(/,\s*\]/g, ']'));
const CRACK = pick(/const CRACK := (\[.*\])/), TAPS = pick(/const TAPS := (\[[\s\S]*?\n\])/);
const ELS = ['fire', 'water', 'wind', 'lightning', 'steam', 'earth', 'sand', 'frost', 'plant', 'steel'];

const parts = (names, o = {}) => Object.fromEntries(names.map(p => [p, { ...o, part: p }]));
const twelve = Array.from({ length: 12 }, (_, i) => i + 1);
const PIECES = {
  sip1: ['sorbo', parts(['body', 'inner1', 'inner2', 'rim', 'frozen'], { body: 1, px: SIP })], sip2: ['sorbo', parts(['body', 'inner1', 'inner2', 'rim', 'frozen'], { body: 2, px: SIP })],
  sip3: ['sorbo', parts(['body', 'inner1', 'inner2', 'rim', 'frozen'], { body: 3, px: SIP })], mouth: ['sorbo', parts(['closed', 'half', 'open', 'drink'], { px: SIP })],
  drop: ['sorboDrop', Object.fromEntries([1, 2, 3, 4].map(i => [i, { part: 'drop' + i, px: SIP }]))],
  gulp: ['granTrago', parts(['body', 'inner1', 'inner2', 'rim', 'grate', 'grateRim'], { px: SIP })], tongue: ['sorboTongue', { '': { part: 'tongue' }, gulp: { part: 'gulp' } }],
  clay: ['bellClay', { ...Object.fromEntries(twelve.map(i => [i, { part: 'piece' + i }])), ...Object.fromEntries(twelve.flatMap(i => ['a', 'b'].map(e => [i + e, { part: `edge${i}${e}` }]))), cap: { part: 'cap' } }],
  bit: ['clayBits', Object.fromEntries([1, 2, 3, 4, 5, 6].map(i => [i, { part: 'chunk' + i }]))],
  pit: ['castPit', { '': {} }], table: ['turnTable', { '': {} }], beam: ['pitBeam', { '': {} }], pulley: ['pitPulley', { '': {} }],
  glass: ['lanternGlass', { '': { part: 'glass' }, ...parts(ELS) }],
  tray: ['ashTray', { '': {} }], rest: ['pipeRest', { '': { shadow: false } }], cradle: ['windowCradle', { '': {} }],
  key: ['waterKey', parts(['ring', 'axle', 'arm'])],
  bolt: ['waterBolt', { base: { part: 'base', shadow: false }, rod: { part: 'rod' }, staples: { part: 'staples' }, lever: { part: 'lever' }, 'lever-open': { part: 'lever', stage: 'open' } }],
  hold: ['holdPlug', Object.fromEntries([['earth', 'earth'], ['frost', 'ice'], ['plant', 'plant'], ['steel', 'steel'], ['sand', 'sand']].flatMap(([el, kind]) => [1, 2, 3].map(v => [el + v, { kind, variant: v }])))],
  breach: ['millBreach', { burst: { stage: 'burst', shadow: false }, patched: { stage: 'patched', shadow: false } }],
  boards: ['doorBoards', { '': { door: 1, shadow: false } }], seal: ['leadSeal', { '': {} }], paper: ['nailedPaper', { '': { shadow: false } }],
  pump: ['cellarPump', { body: { part: 'body', shadow: false }, lever: { part: 'lever' } }], tap: ['cellarTap', { box: { part: 'box', shadow: false }, wheel: { part: 'wheel' } }],
  basin: ['stoneBasin', { '': { shadow: false } }], plate: ['workshopPlate', Object.fromEntries([['bell', 'bell'], ['glass', 'cup'], ['tiles', 'tile'], ['loom', 'loom'], ['wire', 'wire'], ['knives', 'knife']].map(([id, kind]) => [id, { kind }]))],
};

(async () => {
  const c = await openCarto(process.argv[2]), only = process.argv.slice(3);
  try {
    const v = await c.call(C => C.info().build);
    if (!(+v.slice(1) >= 1044)) throw new Error(`needs Cartographer v1044 or newer (this is ${v})`);
    fs.mkdirSync(OUT, { recursive: true });
    const webp = (s, wipe = [], grey = false) => c.page.evaluate(async ([s, wipe, grey]) => {
      const i = new Image(); await new Promise((ok, no) => { i.onload = ok; i.onerror = no; i.src = s; });
      const k = document.createElement('canvas'); k.width = i.width; k.height = i.height; k.getContext('2d').drawImage(i, 0, 0);
      for (const q of wipe) k.getContext('2d').clearRect(...q);
      if (grey) { const g = k.getContext('2d'), d = g.getImageData(0, 0, k.width, k.height); for (let q = 0; q < d.data.length; q += 4) d.data[q] = d.data[q + 1] = d.data[q + 2] = Math.min(255, 1.35 * Math.max(d.data[q], d.data[q + 1], d.data[q + 2])); g.putImageData(d, 0, 0); }
      return k.toDataURL('image/webp', .92);
    }, [s, wipe, grey]);
    const WIPE = { 'bolt-rod': [[70, 0, 16, 13], [70, 20.5, 16, 40]] };       // (two bits of its keeper, which stays where it is, come with the rod; and the taps' wheels are painted by the game, red or blue)
    const save = async (file, s) => savePng(await webp(s, WIPE[file], file === 'tap-wheel'), path.join(OUT, file + '.webp'));
    const has = await c.call(C => C.info().pieces.waterBolt.parts);
    let n = 0;
    for (const [name, [piece, list]] of Object.entries(PIECES)) {
      if (only.length && !only.includes(name)) continue;
      for (const [k, o] of Object.entries(list)) {
        if (o.part === 'staples' && !has.includes('staples')) continue;      // (from v1045 on)
        await save(name + (k ? '-' + k : ''), await c.call((C, p, o) => C.stamp(p, o), piece, { px: PX, ...o })); n++;
      }
    }
    if (!only.length || only.includes('pages')) for (const [name, piece, o, mouths] of [['sip', 'sorbo', { body: 1 }, [[.5, .5, 1, 'open']]], ['gulp', 'granTrago', {}, null]]) {
      const three = await c.page.evaluate(async ([piece, o, mouths, px]) => {      // for the bestiary: the body, what it drank inside it (in grey) and its rim and mouths
        const C = window.CARTO, P = await C.parts(piece, o), S = P.size[0] * px;
        const im = async (n, q) => { const i = new Image(); await new Promise(ok => { i.onload = ok; i.src = C.stamp(n, { px, ...q }); }); return i; };
        const cv = () => { const k = document.createElement('canvas'); k.width = k.height = S; return [k, k.getContext('2d')]; };
        const [a, ga] = cv(), [b, gb] = cv(), [d, gd] = cv(), body = await im(piece, { ...o, part: 'body' });
        ga.drawImage(body, 0, 0); for (const n of ['inner1', 'inner2']) gb.drawImage(await im(piece, { ...o, part: n }), 0, 0);
        gb.globalCompositeOperation = 'destination-in'; gb.drawImage(body, 0, 0); gd.drawImage(await im(piece, { ...o, part: 'rim' }), 0, 0);
        for (const m of mouths || P.mouths.map(m => [m.x, m.y, m.scale, m.state])) { const i = await im('sorbo', { part: m[3] }), s = m[2] * px; gd.drawImage(i, m[0] * px - s / 2, m[1] * px - s / 2, s, s); }
        return [a, b, d].map(k => k.toDataURL());
      }, [piece, o, mouths, name === 'sip' ? 240 : 200]);
      for (const [i, k] of ['body', 'drank', 'top'].entries()) { await save(`page-${name}-${k}`, three[i]); n++; }
    }
    if (!only.length || only.includes('strips')) {
      const strip = async (file, kind, o) => {
        const s = await c.call(async (C, k, o) => C.strip(k, o), kind, { px: PX, ...o });
        await save(file, Object.values(s).find(q => String(q).startsWith('data:'))); n++;
        return [s.x, s.y];
      };
      const clay = await c.call(C => C.parts('bellClay', {}));
      const out = { px: PX, sip: SIP, crack: await strip('crack', 'floorCrack', { path: CRACK, seed: 3 }), pipes: {}, cracks: clay.cracks || clay.pieces.map(p => p.crack || p.cracks) };
      for (const t of TAPS) out.pipes[t.id] = await strip('pipe-' + t.id, 'groovePipe', { path: t.pipe, state: 'open' });
      out.belly = await c.page.evaluate(async ([px]) => {                    // how wide the glass is along it, 33 places, in squares
        const s = window.CARTO.stamp('lanternGlass', { part: 'glass', px }), i = new Image(); await new Promise(ok => { i.onload = ok; i.src = s; });
        const k = document.createElement('canvas'); k.width = i.width; k.height = i.height; const g = k.getContext('2d'); g.drawImage(i, 0, 0);
        const d = g.getImageData(0, 0, k.width, k.height).data, w = [];
        for (let q = 0; q <= 32; q++) { const x = Math.min(k.width - 1, Math.round((.05 + .02 + q / 32 * 1.36) * px)); let a = -1, b = -1; for (let y = 0; y < k.height; y++) if (d[(y * k.width + x) * 4 + 3] > 90) { if (a < 0) a = y; b = y; } w.push(+((b - a + 1) / 2 / px).toFixed(3)); }
        return w;
      }, [200]);
      fs.writeFileSync(path.join(OUT, 'quests.json'), JSON.stringify(out));
      console.log('crack points', JSON.stringify(out.cracks).slice(0, 400), '\nbelly', out.belly.join(' '));
    }
    console.log(n, 'pictures');
  } finally { await c.close(); }
})();
