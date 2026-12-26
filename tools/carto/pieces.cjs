// The Cartographer's loose pieces for the quests out in the zones (v0.131; its instructions/quarry-*.md, capital-threshold.md,
// witch-house.md and marsh-boats.md): each in its own picture, 64 pixels a square, centred on its frame. What moves or turns comes
// without its shadow, and the game draws it from its outline.
// Writes godot/assets/quarry/*.webp and godot/assets/marsh/*.webp. Usage: node tools/carto/pieces.cjs <cartografo.html> [name ...]
const { openCarto, savePng } = require('./carto.cjs');
const bare = { shadow: false };
const each = (list, key, o = {}) => Object.fromEntries(list.map(s => [s, { ...o, [key]: s }]));
const Q = {
  sill: ['capitalThreshold', each(['broken', 'new', 'old', 'ancient', 'cracked'], 'stage')],
  patched: ['quarryBarrierPatched', { '': bare }],
  blanket: ['quarryDoorBlanket', { '': { width: 1 } }],
  grave: ['quarryGrave', each(['hammer', 'pick', 'bucket'], 'stage')],
  bar: ['quarryBarredDoor', each(['barred', 'shut'], 'stage', bare)],
  beam: ['quarryDoorBar', { '': bare }],
  tags: ['quarryTagBoard', { three: { stage: 'three', missing: 1 }, four: { stage: 'four' } }],
  signe: ['quarrySigne', each(['lamp', 'nolamp'], 'stage')],
  ladder: ['quarryRopeLadder', each(['hanging', 'cut'], 'stage')],
  canary: ['quarryCanary', { still: { pose: 'still', size: 'big', px: 128 }, sing: { pose: 'sing', size: 'big', px: 128 }, 'still-belt': { pose: 'still', size: 'belt', px: 256 }, 'sing-belt': { pose: 'sing', size: 'belt', px: 256 } }],
  heartbeat: ['quarryHeartbeat', { body: { part: 'body', size: 'big', px: 128 }, light: { part: 'light', size: 'big', px: 128 }, 'body-belt': { part: 'body', size: 'belt', px: 256 }, 'light-belt': { part: 'light', size: 'belt', px: 256 } }],
  still: ['quarryStone', each(['slab', 'dome', 'lean', 'cleft', 'broken'], 'shape', bare)],
  walker: ['quarryWalker', { 1: { pose: 1, ...bare }, 2: { pose: 2, ...bare }, 3: { pose: 3, ...bare }, 4: { pose: 4, ...bare } }],
  hollow: ['quarryWalkerHollow', { '': {} }],
  centre: ['quarryRingCentre', { closed: { stage: 'closed' }, slab: { stage: 'open', part: 'slab' }, pit: { stage: 'open', part: 'pit' }, turf: { stage: 'open', part: 'turf' } }],
  flock: ['quarrySheep', each(['still', 'walk'], 'stage', bare)],
};
const M = {
  punt: ['marshPunt', { hull: { part: 'hull', ...bare }, stripe: { part: 'stripe', ...bare }, pole: { part: 'pole', ...bare }, lantern: { part: 'lantern', ...bare }, beached: { part: 'hull', stage: 'beached', ...bare } }],
  lowen: ['lowenPunt', each(['open', 'covered'], 'stage')],
  'tides-front': ['tideTableFront', { '': { px: 256 } }],
  char: ['burnedReeds', Object.fromEntries([1, 2, 3, 4].flatMap(v => ['standing', 'fallen'].map(s => [`${s}-${v}`, { variant: v, stage: s, px: 128 }])))],
  spike: ['witchIceSpike', Object.fromEntries(['small', 'big'].flatMap(z => ['whole', 'blunt', 'broken'].map(s => [`${z}-${s}`, { size: z, stage: s }])))],
  plan: ['witchPlan', { '': { px: 128 } }],
  shelf: ['witchShelf', each(['full', 'gaps'], 'stage', { px: 128 })],
};

(async () => {
  const c = await openCarto(process.argv[2]), only = process.argv.slice(3), seen = {};
  try {
    const v = await c.call(C => C.info().build);
    if (!(+v.slice(1) >= 1067)) throw new Error(`needs Cartographer v1067 or newer (this is ${v})`);
    for (const [dir, list] of [['quarry', Q], ['marsh', M]]) for (const [name, [piece, kinds]] of Object.entries(list)) {
      if (only.length && !only.includes(name)) continue;
      for (const [k, o] of Object.entries(kinds)) {
        const [s, at] = await c.call(async (C, p, o) => {
          const i = new Image(); i.src = await C.stamp(p, o); await i.decode();
          const q = document.createElement('canvas'); q.width = i.width; q.height = i.height; q.getContext('2d').drawImage(i, 0, 0);
          if (o.stage === 'old') {      // (the game paints its own number: this one's goes, under what the stone is like in its other half)
            const g = q.getContext('2d'), a = g.getImageData(0, 0, q.width, q.height), d = a.data, s = d.slice(), W = q.width, H = q.height, red = n => s[n] - s[n + 1] > 26;
            for (let y = 3; y < H - 3; y++) for (let x = 3; x < W - 3; x++) {
              let hit = false; for (let v = -3; v <= 3 && !hit; v++) for (let u = -3; u <= 3; u++) if (red(((y + v) * W + x + u) * 4)) { hit = true; break; }
              if (hit) for (let c = 0; c < 3; c++) d[(y * W + x) * 4 + c] = s[((H - 1 - y) * W + x) * 4 + c];
            }
            g.putImageData(a, 0, 0);
          }
          return [q.toDataURL('image/webp', .92), { size: [i.width, i.height], where: C.where ? C.where(p, o) : null }];
        }, piece, { px: 64, ...o });
        savePng(s, `godot/assets/${dir}/${name}${k && '-' + k}.webp`); seen[`${name}${k && '-' + k}`] = at;
      }
      console.log(name);
    }
    require('fs').writeFileSync('test/pieces.json', JSON.stringify(seen, null, 1));
  } finally { await c.close(); }
})().catch(e => { console.error(e); process.exit(1); });
