// Stoneheart Deep's mechanisms and creatures (Cartographer v996+, instructions/stoneheart-mine.md there): every piece in
// its own picture, centred on the piece, moving parts apart in their base's frame, so Godot (world/mine_art.gd) lays one
// on the other and turns it. What turns, tilts or swings comes without its shadow (BARE): the game draws it from its
// outline, always falling the same way. The rails are strips along the game's own paths (RAILS and TRACK in data/deep_data.gd).
// Writes godot/assets/deep/mine/*.webp and mine.json. Usage: node tools/carto/mine.cjs <cartografo.html>
const fs = require('fs'), path = require('path');
const { openCarto, savePng } = require('./carto.cjs');
const OUT = 'godot/assets/deep/mine', PX = 64;
const src = fs.readFileSync('godot/data/deep_data.gd', 'utf8').replace(/\r/g, '');
const data = n => JSON.parse(new RegExp(`const ${n} := (\\[.*\\])`).exec(src)[1]);
const RAILS = data('RAILS'), TRACK = data('TRACK'), DEAD = data('DEAD');

const stages = (list, o = {}) => Object.fromEntries(list.map(s => [s, { ...o, stage: s }]));
const PIECES = {
  cart: ['mineCart', { body: { part: 'body' }, ore: { part: 'ore', stage: 'ore' } }],
  trestle: ['mineTrestle', { '': {} }],
  switch: ['mineSwitch', { post: { part: 'post' }, arrow: { part: 'arrow' } }],
  buffer: ['mineBuffer', { '': {} }],
  hopper: ['mineHopper', stages(['closed', 'open'])],
  lever: ['mineLever', { base: { part: 'base' }, arm: { part: 'arm' } }],
  load: ['minePlatform', { '': { w: 5, h: 5 } }], lift: ['minePlatform', { '': { w: 5, h: 6 } }],
  wheel: ['mineWheel', { base: { part: 'base' }, wheel: { part: 'wheel' }, chain: { part: 'chain' } }],
  winch: ['mineWinch', stages(['held', 'free'])],
  prop: ['mineProp', stages(['whole', 'burning', 'broken'])],
  painted: ['mineProp', stages(['whole', 'burning', 'broken'], { painted: true })],
  ceiling: ['mineCeiling', stages(['1', '2', '3', 'fallen'])],
  plate: ['minePropPlate', stages(['up', 'down'])],
  weigh: ['mineGolemPlate', stages(['up', 'down'])],
  boulder: ['mineBoulder', stages(['0', '1', '2', '3', '4', '5', '6', '7'])],
  mouth: ['mineBoulderMouth', { '': {} }],
  basket: ['mineBasket', { pit: { part: 'pit' }, basket: { part: 'basket' } }],
  tank: ['mineSandTank', stages(['empty', 'half', 'full'])],
  arm: ['mineSandArm', { '': {} }], sack: ['mineSack', { '': {} }],
  door: ['mineSlideDoor', { frame: { part: 'frame' }, leaf: { part: 'leaf' } }],
  gangway: ['mineGangway', { '': {} }],
  lamp: ['mineLamp', { lit: { stage: 'lit', mount: 'floor' } }],
  rock: ['mineLooseRock', stages(['1', '2', '3'])],
  waystone: ['mineWaystone', stages(['dormant', 'awake'])],
  slab: ['mineSlab', { top: { part: 'slab', stage: 'top' }, glow: { part: 'glow', stage: 'top' }, under: { part: 'slab', stage: 'under' }, 'under-glow': { part: 'glow', stage: 'under' } }],
  pit: ['mineSlabPit', { '': {} }],
  broken: ['mineSlabBroken', { '': {} }],
  hook: ['mineFloorHook', stages(['whole', 'broken'])],
  golem: ['mineGolem', stages(['sleep', 'stand', 'strike', 'broken'])],
  called: ['mineCalledStone', stages(['1', '2', '3'])],
  heap: ['mineCeilingHeap', stages(['1', '2', '3'])],
  // the Stoneheart, by pose: its body, its armour and its heart, apart
  ...Object.fromEntries(['stand', 'raise', 'strike', 'call', 'fallen', 'broken'].map(pose => [`heart-${pose}`, ['mineStoneheart',
    pose === 'broken' ? { body: { pose, part: 'body', stage: 'open' } }
      : { ...(pose === 'stand' ? { whole: { pose, stage: 'closed' } } : {}), body: { pose, part: 'body', stage: 'closed' }, closed: { pose, part: 'armour', stage: 'closed' }, open: { pose, part: 'armour', stage: 'open' }, heart: { pose, part: 'heart', stage: 'open' } }]])),
};

const BARE = ['cart', 'boulder', 'golem', 'called', 'rock', 'switch', 'lever', 'basket', 'tank', 'load', 'lift', 'slab', 'wheel'];
const bare = name => BARE.includes(name) || name.startsWith('heart-') ? { shadow: false } : {};
// where the trestle carries the track over the chasm (CrossData.SITES.deep1)
const GAP = [4512 / 48, TRACK[3][1]];

(async () => {
  const c = await openCarto(process.argv[2]);
  try {
    const v = await c.call(C => C.info().build);
    if (!(+v.slice(1) >= 996)) throw new Error(`needs Cartographer v996 or newer (this is ${v})`);
    fs.mkdirSync(OUT, { recursive: true });
    const webp = async (fn, ...a) => c.call(fn, ...a);
    const toWebp = `async (s, cut) => { const i = new Image(); i.src = s; await i.decode(); const cv = document.createElement('canvas'); cv.width = i.width; cv.height = i.height; const g = cv.getContext('2d'); g.drawImage(i, 0, 0); if (cut) g.clearRect(...cut); return cv.toDataURL('image/webp', .92); }`;
    await c.page.evaluate(`window.__webp = ${toWebp}`);
    const out = { px: PX, parts: {}, rails: {} };
    for (const [name, [piece, list]] of Object.entries(PIECES)) {
      for (const [k, o] of Object.entries(list))
        savePng(await webp(async (C, p, o) => window.__webp(await C.stamp(p, o)), piece, { px: PX, seed: 7, ...bare(name), ...o }), path.join(OUT, `${name}${k === '' ? '' : '-' + k}.webp`));
      out.parts[name] = await c.call((C, p, o) => C.parts(p, o), piece, { ...Object.values(list)[0], part: undefined });
    }
    // the rails: the balance's as far as its platform, whose own rails go on; the track's with its two dead ends, cut
    // where the trestle carries them over the chasm
    const strip = async (name, o) => {
      const r = await c.call(async (C, o) => { const s = await C.strip('mineRail', o);
        return { ...s, png: await window.__webp(s.png, o.cut && [(o.cut[0] - s.x) * o.px, (o.cut[1] - s.y) * o.px, o.cut[2] * o.px, o.cut[3] * o.px]) };
      }, { px: PX, radius: 3, seed: 7, ...o });
      savePng(r.png, path.join(OUT, `${name}.webp`));
      delete r.png;
      out.rails[name] = r;
    };
    await strip('rail-balance', { path: [RAILS[0], RAILS[1], [RAILS[2][0], 21.9]] });
    await strip('rail-load', { path: [[RAILS[2][0], 21.8], [RAILS[2][0], 17.6]] });
    await strip('rail-track', { path: [...TRACK.slice(0, 5), [TRACK[5][0], TRACK[5][1] + .2]], cut: [GAP[0] - 1.95, GAP[1] - 1, 3.9, 2], branches: [[[TRACK[2][0] - 6, TRACK[2][1]], TRACK[2], [DEAD[0][0], DEAD[0][1] + .95]], [[DEAD[1][0], TRACK[4][1]], [DEAD[1][0], DEAD[1][1] + .95]]] });
    // two links of chain, cut through the middle of a flat one, so that they follow each other without a seam
    savePng(await c.call(async C => {
      const s = await C.strip('forgeChain', { px: 100, path: [[0, 0], [5.2, 0]], seed: 7, shadow: false }), i = new Image(), cv = document.createElement('canvas');
      i.src = s.png; await i.decode(); cv.width = 52; cv.height = 34;
      cv.getContext('2d').drawImage(i, -s.x * 100 + 208, -s.y * 100 - 17, 52, 34, 0, 0, 52, 34);
      return cv.toDataURL('image/webp', .95);
    }), path.join(OUT, 'chain.webp'));
    fs.writeFileSync(path.join(OUT, 'mine.json'), JSON.stringify(out, null, 1));
    console.log(v, JSON.stringify(out.parts), JSON.stringify(Object.fromEntries(Object.entries(out.rails).map(([k, r]) => [k, { ...r, lines: r.lines && r.lines.map(l => l.length) }]))));
  } catch (e) { console.error(String(e.stack || e)); process.exitCode = 2; }
  finally { await c.close(); }
})();
