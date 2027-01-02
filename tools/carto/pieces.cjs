// The Cartographer's loose pieces for the quests out in the zones (v0.131; its instructions/quarry-*.md, capital-threshold.md,
// witch-house.md and marsh-boats.md): each in its own picture, 64 pixels a square, centred on its frame. What moves or turns comes
// without its shadow, and the game draws it from its outline.
// Writes godot/assets/quarry/*.webp, godot/assets/marsh/*.webp and godot/assets/ash/*.webp (the Cinder Road's: instructions/ash-*.md; it
// also has strips, a wall or a root along a line). Usage: node tools/carto/pieces.cjs <cartografo.html> [name ...]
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
  // (v0.152: v1069 to v1071; instructions/marsh-causeway.md, marsh-offerings.md and marsh-crab.md)
  board: ['causewayPlank', each(['1', '2', '3', '4', '5'], 'variant', { px: 96, wipe: true, ...bare })],
  flower: ['drownedFlower', each(['yellow', 'white', 'purple'], 'variant', { px: 128, wipe: true, ...bare })], candle: ['drownedCandle', { '': { stage: 'lit', px: 128, wipe: true, ...bare } }],
  belt: ['boatmanBelt', { '': { size: 'big', px: 192, wipe: true, ...bare } }],
  crab: ['hermitCrabBody', { '': { variant: 'bare', px: 96, ...bare }, bruised: { variant: 'bare', stage: 'bruised', px: 96, ...bare } }],
  crabclaw: ['hermitCrabClaw', each(['big', 'small'], 'size', { px: 96, ...bare })], crableg: ['hermitCrabLeg', each(['front', 'back'], 'variant', { px: 96, ...bare })],
  bow: ['hermitCrabShell', each(['worn', 'empty'], 'stage', { variant: 'bow', px: 80, ...bare })], roofshell: ['hermitCrabShell', { '': { variant: 'house', stage: 'worn', px: 80, ...bare } }],
  little: ['hermitCrabSmall', Object.fromEntries(['lantern', 'bucket', 'helmet'].flatMap(v => [1, 2].map(n => [`${v}-${n}`, { variant: v, stage: 'walk' + n, px: 128, ...bare }])))],
};
// the Cinder Road (v0.145)
const one = (o = {}) => ({ '': o }), PLUGS = ['rock', 'earth', 'ice', 'steel', 'roots'];
const A = {
  guard: ['ashGuardian', { body: { stage: 'stand', part: 'body', px: 80, ...bare }, 'body-1': { stage: 'stand', part: 'body', crack: 1, px: 80, ...bare }, 'body-2': { stage: 'stand', part: 'body', crack: 2, px: 80, ...bare }, ...each(['closed', 'kneel', 'broken'], 'stage', { px: 80, ...bare }) }],
  arm: ['ashGuardianArm', one({ px: 80, ...bare })],
  shard: ['ashGuardianShard', each(['1', '2', '3', '4', '5'], 'stage')],
  gate: ['ashValleyGate', each(['up', 'half', 'down'], 'stage', { side: 'in', px: 80, ...bare })],
  'gate-out': ['ashValleyGate', each(['up', 'down'], 'stage', { side: 'out', px: 80, ...bare })],
  gatewheel: ['ashGateWheel', each(['wheel', 'axle', 'chain'], 'part', bare)],
  forksluice: ['ashSluiceLeaf', one(bare)], forkwheel: ['ashSluiceWheel', one(bare)],
  bell: ['ashFarmBell', { post: { part: 'post' }, bell: { part: 'bell', px: 96, ...bare } }],
  prop: ['ashRockProp', each(['held', 'fallen'], 'stage', bare)],
  chest: ['ashChest', one()], pot: ['ashPot', one()], sack: ['ashSack', one()], roll: ['ashBlanketRoll', one()], hens: ['ashHenCage', one()],
  hides: ['ashHidePile', one()], table: ['ashLongTable', one()], fence: ['ashNewFence', { 2: { len: 2, ...bare } }],
 
  plug: ['ashPlug', each(PLUGS, 'stage', { px: 128, ...bare })], tub: ['ashTub', each(['water', 'empty'], 'stage')], hurdle: ['ashHurdle', each(['up', 'down'], 'stage', bare)],
  ...Object.fromEntries(['grey', 'dark', 'pale', 'old', 'kid'].map(g => ['goat-' + g, ['ashGoat', each(['stand', 'walk', 'jump', 'sick'], 'stage', { goat: g, px: 96, ...bare })]])),
  kid: ['ashKidArms', one({ px: 96, ...bare })], walkway: ['ashWalkway', { ground: { stage: 'ground', lying: true, ...bare } }],
  iron: ['ashBrandIron', { '': { px: 128, ...bare } }], stake: ['ashBoundaryStake', { '': { px: 128, ...bare } }], bellows: ['ashPocketBellows', { '': { px: 128, ...bare } }], warmstone: ['ashWarmStone', { '': { px: 128, ...bare } }],
  crust: ['ashCrustBank', each(['whole', 'broken'], 'stage')], bucket: ['ashFarmBucket', each(['empty', 'full'], 'stage', { px: 96, ...bare })],
  spring: ['ashSpring', each(['cracked', 'full'], 'stage', { px: 96 })], sprout: ['ashAppleSprout', each(['1', '2'], 'stage', { px: 96 })], apple: ['ashApple', one({ px: 256, ...bare })],
  post: ['ashRingPost', one({ px: 96 })], frontdoor: ['ashFarmersDoor', each(['closed', 'open'], 'stage')], letter: ['ashLetter', one({ px: 128 })],
  year: ['ashStake', { ...each(['new', 'old', 'hole'], 'stage', { px: 96 }), bare: { stage: 'old', px: 96, ...bare } }], lavastake: ['ashLavaStake', each(['whole', 'burned'], 'stage', { px: 96 })],
  pile: ['ashStonePile', each(['full', 'half', 'empty'], 'stage')], pegs: ['ashPegLine', one({ len: 7 })], sled: ['ashStoneSled', each(['empty', 'loaded'], 'stage', bare)],
  dog: ['ashDog', each(['asleep', 'standing', 'barking'], 'stage', { px: 96, ...bare })], bread: ['ashBreadCloth', one({ px: 96 })], cairn: ['ashCairn', one({ px: 96 })],
  fruit: ['ashFruitTree', Object.fromEntries(['1', '2', '3'].map(f => [f, { form: f, stage: 'fruit' }]))],
  sluice: ['ashForgeSluice', each(['closed', 'half', 'open'], 'stage')], sluicewheel: ['ashForgeSluiceWheel', one(bare)],
  block: ['ashCarvedBlock', one()], crustwall: ['ashCrustWall', each(['sound', 'cracked', 'broken'], 'stage')], shed: ['ashBurnedShed', one()],
};
// the Galecrag (v0.144.2): the bird of wind and her five mirrors
const G = {
  chick: ['stormChick', each(['fly1', 'fly2', 'fly3', 'fly4', 'sit', 'look', 'spread', 'walk', 'mirror', 'net'], 'stage', { px: 96, ...bare })],
  mirror: ['stormMirror', each(['vanity', 'oval', 'hand', 'barber', 'shard'], 'stage', { px: 96, ...bare })], stand: ['stormMirrorStand', one({ px: 96 })],
  // (v1100, v1101: her nest, in two, what holds her, and what she drops)
  nest: ['stormGreatNest', one({ px: 96 })], nestfront: ['stormGreatNestFront', one({ px: 96 })],
  chain: ['stormChain', each(['flat', 'edge'], 'stage', { px: 96, ...bare })], shackle: ['stormShackle', each(['closed', 'open'], 'stage', { px: 128, ...bare })],
  anchor: ['stormAnchor', each(['driven', 'loose'], 'stage', { px: 96 })], // (v1102, v1103: her, in the parts that turn, and lying down; awake, or dim)
  ...Object.fromEntries(['Body', 'Head', 'Tail', 'WingInL', 'WingInR', 'WingOutL', 'WingOutR', 'Leg'].map(k => ['mum' + k.toLowerCase(), ['stormBird' + k, each(['awake', 'dim'], 'stage', { px: 96, ...bare })]])),
  mumlies: ['stormBirdPerched', Object.fromEntries(['hunched', 'watching'].flatMap(s => ['awake', 'dim'].map(d => [s + '-' + d, { stage: s, stbd: d, px: 96, ...bare }])))],
  feather: ['stormFeather', each(['long', 'curved', 'broken'], 'stage', { px: 96 })],
  // (its secrets: the watchman's post and its roof, the hawks' nest, what she keeps, and the stone mage)
  hideout: ['stormHideout', one({ px: 96 })], hawknest: ['stormHawkNest', each(['eggs', 'empty'], 'stage', { px: 96 })],
  lookout: ['stormLookout', one({ px: 96 })], lookoutroof: ['stormLookoutRoof', one({ px: 96, ...bare })], magestone: ['stormMageFigure', one({ px: 96 })],
  // (v1105, v1107: Ivo, with his arms apart, and Hesper's ring)
  lord: ['stormLord', { ...each(['pull', 'brace'], 'stage', { px: 96, part: 'body', ...bare }), fallen: { stage: 'fallen', px: 96, ...bare } }],
  lordarm: ['stormLordArm', each(['right', 'left'], 'stage', { px: 96, ...bare })], ring: ['stormRing', one({ px: 200 })], ringclose: ['stormRingClose', one({ px: 200 })],
  // (v0.220; v1144+: the rope bridges, one for each in the order of the map, in the two parts that sway, what hangs off a broken one and the posts that hold them; flags; the
  // windbreaks, as long as StormData.NETS and KiteData.NETS; what the wind leaves of a roof, the size of a house: crag.py's)
  bridge: ['ropeBridge', Object.fromEntries([9, 8, 7, 8, 8, 10, 8, 9, 7].flatMap((len, i) => ['deck', 'rails'].map(part => [i + '-' + part, { len, part, seed: 5 + i * 3, px: 64, ...bare }])))],
  fallen: ['ropeBridgeFallen', each(['a', 'b'], 'stage', { px: 64, ...bare })], mooring: ['ropeMooring', { ...each(['firm', 'give'], 'stage', { px: 64, ...bare }), snow: { snow: 'some', px: 64, ...bare } }],
  pennants: ['ropePennants', each(['new', 'faded'], 'stage', { len: 11, px: 64, ...bare })], festpost: ['festPost', one({ px: 96, ...bare })],
  windnet: ['windNet', { ...Object.fromEntries(['up', 'slack', 'down'].flatMap(stage => [0, 1, 2, 3, 4].map(i => [stage + i, { stage, len: [11.2, 12.9, 12.9, 10.9, 8.3][i], seed: 2 + i, px: 64, ...bare }]))), ...Object.fromEntries([0, 1, 2, 3, 4].map(i => ['bed' + i, { stage: 'hammock', len: 3, seed: 2 + i, px: 64, ...bare }])) }],
  windpost: ['windPost', one({ px: 96, ...bare })], postanchor: ['postAnchor', each(['steel', 'roots'], 'stage', { px: 96, ...bare })], stake: ['mooringStake', each(['bare', 'wrapped'], 'stage', { px: 96, ...bare })],
  roofropes: ['roofRopes', Object.fromEntries([5.7, 6.7].flatMap(w => ['tight', 'loose'].map(stage => [Math.floor(w) + '-' + stage, { w, h: 4.7, stage, seed: 4, px: 64, ...bare }])))],
  blown: ['roofBlown', Object.fromEntries([5.7, 6.7].flatMap(w => ['a', 'b'].map(stage => [Math.floor(w) + '-' + stage, { w, h: 4.7, stage, roof: 'slab', seed: 4, px: 64, ...bare }])))], roofbit: ['roofBit', each(['1', '2', '3', '4', '5', '6'], 'stage', { px: 96, ...bare })],
  // (the night of the storm, and what is in the old cave)
  table: ['longTable', one({ length: 3.5, px: 96, ...bare })], bench: ['longBench', { '': { length: 3, px: 96, ...bare }, short: { length: 2.6, seed: 8, px: 96, ...bare } }],
  rail: ['capeRail', one({ px: 96, ...bare })], cape: ['childCape', { ...Object.fromEntries(['red', 'blue', 'ochre', 'green'].map(color => [color, { color, px: 96, ...bare }])), purple: { color: 'purple', stage: 'small', px: 96, ...bare } }],
  // (after it, the sled, and the last secrets)
  rainbarrel: ['rainBarrel', each(['full', 'empty'], 'stage', { px: 96, ...bare })], tuft: ['ashGrass', Object.fromEntries(['1', '2', '3', '4', '5', '6'].flatMap(stage => ['a', 'b', 'c'].map((v, i) => [stage + v, { stage, seed: 3 + i * 7, px: 64, ...bare }])))],
  bump: ['snowBump', each(['1', '2'], 'stage', { px: 96, ...bare })], finish: ['finishPost', one({ px: 96, ...bare })], lift: ['liftBasket', each(['rigged', 'slack'], 'stage', { px: 96, ...bare })],
  cornice: ['snowCornice', each(['whole', 'cracked'], 'stage', { px: 64, ...bare })], icecart: ['frozenCart', one({ px: 96, ...bare })], icecarter: ['frozenCarter', one({ px: 96, ...bare })], letter: ['sealedLetter', one({ px: 128, ...bare })],
  fence: ['oldFencePost', one({ px: 96, ...bare })], magesnow: ['mageSnow', one({ px: 96, ...bare })], logbook: ['logbook', one({ px: 128, ...bare })],
  coil: ['ropeCoil', Object.fromEntries(['madder', 'raw'].map(color => [color, { color, size: 1, px: 96, ...bare }]))], skein: ['skein', Object.fromEntries(['madder', 'indigo', 'ochre'].map(color => [color, { color, px: 96, ...bare }]))], ropewheel: ['ropeWheel', Object.fromEntries(['frame', 'wheel'].map(part => [part, { part, px: 96, ...bare }]))], ropewalk: ['ropeWalk', { '': { len: 6, stage: 'ropes', px: 64, ...bare } }],
};
// creatures of stone (v0.158; v1122+): facing north, all of one's postures on one frame with one middle
const F = {
  pebble: ['stoneGoblin', each(['idle', 'move1', 'move2', 'back', 'up', 'front', 'down', 'throw', 'regrow', 'fist'], 'stage', { px: 128, ...bare })],
  spiker: ['stoneMole', each(['idle', 'move1', 'move2', 'attack'], 'stage', { px: 128, ...bare })],
  brute: ['stoneBrute', each(['idle', 'move1', 'move2', 'attack'], 'stage', { px: 96, ...bare })],
  quaker: ['stoneToad', each(['idle', 'move1', 'move2', 'attack'], 'stage', { px: 96, ...bare })],
  // the marsh's (v0.161; v1131+): the lantern's rays are the game's
  wisp: ['marshWisp', each(['s0', 's1', 's2', 's3', 's4', 's5', 's6', 's7', 'pull', 'wind', 'fling', 'loose', 'fill'], 'stage', { px: 128, glow: false, ...bare })],
  lurker: ['marshPlant', each(['idle', 'breath', 'move1', 'move2', 'crack', 'half', 'attack'], 'stage', { px: 128, ...bare })],
  archer: ['marshArcher', each(['idle', 'move1', 'move2', 'reach', 'draw', 'attack', 'loose'], 'stage', { px: 128, ...bare })],
};
// (name_b: its second design, v0.212; v1178+ and v1180+)
for (const [n, design] of Object.entries({ pebble: 'slate', brute: 'ruin', spiker: 'clay', quaker: 'malachite', wisp: 'boat', lurker: 'lotus', archer: 'fox' }))
  F[n + '_b'] = [F[n][0], Object.fromEntries(Object.entries(F[n][1]).map(([k, o]) => [k, { ...o, design }]))];
// strips: the line it follows, in squares of the zone (the same as FavourData.SLANT, and ash.py's ROOTS and WALL)
const ROOTS = [[68, 81], [60, 88], [50, 95], [40, 90], [31.6, 87.4]];
const S = {
  roots: ['ashRoots', { wet: { path: ROOTS, px: 48 } }],
  slant: ['ashBlackWall', { whole: { path: [[53.4, 46], [48.4, 54.6]] }, half: { path: [[53.4, 46], [48.4, 54.6]] } }],
  finishcloth: ['finishCloth', { '': { path: [[0, 0], [6.2, 0]], dir: 'crag', trim: true } }],
  dry: ['ashDryWall', { whole: { path: [[46.6, 45.5], [46.6, 52.8]] }, half: { path: [[46.6, 45.5], [46.6, 52.8]] } }],
};
// and what the app already had, for what they carry out and what is hauled
const O = { hive: 'beehive', bale: 'haybale', chair: 'chair', sledge: 'glSled', haycart: 'trFarmCart' };
const R = { grave: 'graveOpen', pail: 'bucket' };      // (Rimewater, v0.155)
const B = { 'bowl-full': ['soupBowl', { meal: 'full' }], 'bowl-empty': ['soupBowl', { meal: 'empty' }] };      // (La Calma's supper, v0.220)
const W = { coach: 'trCoachTeam', cart: ['trFarmCart', { meal: 'empty' }], horse: 'trDraftHorse', barrel: 'barrel' };      // (Rusk's coaches, at their stops: v0.169; and the carts you go along with: v0.174)

(async () => {
  const c = await openCarto(process.argv[2]), only = process.argv.slice(3), seen = {};
  // (for the game: how many pixels a square each has; and a strip, where its corner is)
  const fs = require('fs'), book = d => `godot/assets/${d}/pieces.json`, read = d => fs.existsSync(book(d)) ? JSON.parse(fs.readFileSync(book(d), 'utf8')) : {}, ash = read('ash'), sizes = { ash, crag: read('crag'), rime: read('rime'), foes: read('foes'), road: read('road') };
  for (const d of ['crag', 'rime', 'foes', 'road']) fs.mkdirSync('godot/assets/' + d, { recursive: true });
  try {
    const v = await c.call(C => C.info().build);
    if (!(+v.slice(1) >= 1092)) throw new Error(`needs Cartographer v1092 or newer (this is ${v})`);
    for (const [dir, list] of [['quarry', Q], ['marsh', M], ['ash', A], ['crag', G], ['foes', F]]) for (const [name, [piece, kinds]] of Object.entries(list)) {
      if (only.length && !only.includes(name)) continue;
      for (const [k, o] of Object.entries(kinds)) {
        const [s, at] = await c.call(async (C, p, o) => {
          const i = new Image(); i.src = await C.stamp(p, o); await i.decode();
          const q = document.createElement('canvas'); q.width = o.lying ? i.height : i.width; q.height = o.lying ? i.width : i.height; { const g = q.getContext('2d'); if (o.lying) { g.translate(0, i.width); g.rotate(-Math.PI / 2); } g.drawImage(i, 0, 0); }
          if (o.stage === 'old') {      // (the game paints its own number: this one's goes, under what the stone is like in its other half)
            const g = q.getContext('2d'), a = g.getImageData(0, 0, q.width, q.height), d = a.data, s = d.slice(), W = q.width, H = q.height, red = n => s[n] - s[n + 1] > 26;
            for (let y = 3; y < H - 3; y++) for (let x = 3; x < W - 3; x++) {
              let hit = false; for (let v = -3; v <= 3 && !hit; v++) for (let u = -3; u <= 3; u++) if (red(((y + v) * W + x + u) * 4)) { hit = true; break; }
              if (hit) for (let c = 0; c < 3; c++) d[(y * W + x) * 4 + c] = s[((H - 1 - y) * W + x) * 4 + c];
            }
            g.putImageData(a, 0, 0);
          }
          if (o.shadow === false && o.clean) {      // (some of the Cinder Road's keep the shadow they were drawn with: black, and seen through)
            const g = q.getContext('2d'), a = g.getImageData(0, 0, q.width, q.height), d = a.data;
            for (let n = 0; n < d.length; n += 4) if (d[n + 3] < 165 && d[n] + d[n + 1] + d[n + 2] < 60) d[n + 3] = 0;
            g.putImageData(a, 0, 0);
          }
          return [q.toDataURL('image/webp', .92), { size: [i.width, i.height], where: C.parts ? (() => { try { return C.parts(p, o); } catch { return null; } })() : null }];
        }, piece, { px: 64, ...o, clean: (!!sizes[dir] && dir !== 'foes') || o.wipe });
        savePng(s, `godot/assets/${dir}/${name}${k && '-' + k}.webp`); seen[`${name}${k && '-' + k}`] = at; if (sizes[dir]) sizes[dir][`${name}${k && '-' + k}`] = [o.px || 64];
      }
      console.log(name);
    }
    for (const [dir, name, t] of [...Object.entries(O).map(q => ['ash', ...q]), ...Object.entries(R).map(q => ['rime', ...q]), ...Object.entries(W).map(q => ['road', ...q]), ...Object.entries(B).map(q => ['crag', ...q])]) {
      if (only.length && !only.includes(name)) continue;
      const s = await c.call(async (C, [t, o = {}]) => {
        const i = new Image(); i.src = await C.person({ t, bsh: 'no', ...o }, { px: 64 }); await i.decode();
        const q = document.createElement('canvas'); q.width = i.width; q.height = i.height; const g = q.getContext('2d'); g.drawImage(i, 0, 0);
        const a = g.getImageData(0, 0, q.width, q.height), d = a.data; for (let n = 0; n < d.length; n += 4) if (d[n + 3] < 165 && d[n] + d[n + 1] + d[n + 2] < 60) d[n + 3] = 0;
        g.putImageData(a, 0, 0); if (t === 'trFarmCart' && o.meal) g.drawImage(q, 98, 78, 32, 32, 98, 164, 32, 32);      // (planks over its own little barrel: what it carries is the game's)
        return q.toDataURL('image/webp', .92);
      }, [t].flat());
      savePng(s, `godot/assets/${dir}/${name}.webp`); sizes[dir][name] = [64]; console.log(name);
    }
    for (const [name, [strip, kinds]] of Object.entries(S)) {
      if (only.length && !only.includes(name)) continue;
      for (const [state, o] of Object.entries(kinds)) {
        const [s, at] = await c.call(async (C, p, o) => {
          const { trim, ...so } = o, r = C.strip(p, so), i = new Image(); i.src = r.png; await i.decode();
          const q = document.createElement('canvas'); q.width = i.width; q.height = i.height; q.getContext('2d').drawImage(i, 0, 0);
          if (o.trim) {      // (only what is drawn: the game lays it along a line of its own)
            const d = q.getContext('2d').getImageData(0, 0, q.width, q.height).data; let b = [1e9, 1e9, 0, 0];
            for (let y = 0; y < q.height; y++) for (let x = 0; x < q.width; x++) if (d[(y * q.width + x) * 4 + 3] > 8) b = [Math.min(b[0], x), Math.min(b[1], y), Math.max(b[2], x + 1), Math.max(b[3], y + 1)];
            q.width = b[2] - b[0]; q.height = b[3] - b[1]; q.getContext('2d').drawImage(i, -b[0], -b[1]);
          }
          return [q.toDataURL('image/webp', .92), { size: [i.width, i.height], x: r.x, y: r.y }];
        }, strip, { px: 64, seed: 3, ...(state && { state }), path: o.path, ...(o.px && { px: o.px }), ...(o.trim && { trim: true }) });
        const to = o.dir || 'ash', n = name + (state && '-' + state);
        savePng(s, `godot/assets/${to}/${n}.webp`); seen[n] = at; sizes[to][n] = [o.px || 64, at.x, at.y];
      }
      console.log(name);
    }
    for (const d in sizes) fs.writeFileSync(book(d), JSON.stringify(sizes[d]));
    // (the marsh's creatures say themselves where they are solid: hits.py measures that instead of the picture)
    const said = 'tools/carto/foe_hits.json', hits = fs.existsSync(said) ? JSON.parse(fs.readFileSync(said, 'utf8')) : {};
    for (const n in seen) if (/^(wisp|lurker|archer)-|^\w+_b-(?!fist)/.test(n) && seen[n].where) hits['foes/' + n] = { px: /^(brute|quaker)/.test(n) ? 96 : 128, hit: seen[n].where.hit, light: seen[n].where.light };
    fs.writeFileSync(said, JSON.stringify(hits));
    fs.writeFileSync('test/pieces.json', JSON.stringify(seen, null, 1));
  } finally { await c.close(); }
})().catch(e => { console.error(e); process.exit(1); });
