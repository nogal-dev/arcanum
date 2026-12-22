// The Ember Forge's pieces (Cartographer v983+, instructions/ember-forge.md there). Each floor's still part is baked
// into one picture: slabs, rubble, plates under the hammers, empty channels, pillars, slag and walls. The metal comes
// apart, in the channels' own frame, so Godot (world/forge.gd) shows as much of it as has run.
// The floors are read from godot/data/forge_data.gd; only the walls' lines are written here (WALLS), because rects that
// touch must be one line to turn their corners well: keep them matching the data's `walls`.
// Writes godot/assets/forge/*.webp and forge.json. Usage: node tools/carto/forge.cjs <cartografo.html>
const fs = require('fs'), path = require('path');
const { openCarto, savePng } = require('./carto.cjs');
const OUT = 'godot/assets/forge', PX = 56;
const src = fs.readFileSync('godot/data/forge_data.gd', 'utf8').replace(/\r/g, '');
const from = src.indexOf('const FLOORS := ') + 16;
const FLOORS = eval('(' + src.slice(from, src.indexOf('\n}\n', from) + 2).split('\n').filter(l => !/^\s*#/.test(l)).join('\n') + ')');
// the outer wall, two squares thick, all the way round
const round = (w, h) => [[10, 1], [w - 1, 1], [w - 1, h - 1], [1, h - 1], [1, 1], [10, 1]];
const line = (y, x, z) => ({ w: 1.5, path: [[x, y], [z, y]] });
const WALLS = {
  1: [line(28.75, 2, 24), line(28.75, 32, 46), line(28.75, 50, 54), { w: 2, path: [[26, 43], [1, 43], [1, 1], [55, 1], [55, 43], [30, 43]] }],
  2: [line(28.75, 2, 18), line(28.75, 31, 38), line(8.75, 44, 60), line(18.25, 44, 60),
    { w: 1.5, path: [[28.75, 2], [28.75, 7.75], [32, 7.75]] }, { w: 1.5, path: [[37.25, 2], [37.25, 7.75], [34, 7.75]] }, { w: 2, path: round(72, 48) }],
  // (a strip is 80 squares at most, its margin included: two halves)
  3: [line(38.75, 24, 36), line(38.75, 48, 60), { w: 2, path: [[40, 1], [1, 1], [1, 55], [40, 55]] }, { w: 2, path: [[40, 1], [79, 1], [79, 55], [40, 55]] }],
  4: [{ w: 1.5, path: [[20.75, 2], [20.75, 14.75], [28, 14.75]] }, { w: 1.5, path: [[39.25, 2], [39.25, 14.75], [32, 14.75]] },
    line(30.75, 8, 13), line(30.75, 47, 52), { w: 2, path: round(60, 60) }],
  5: [{ w: 3, path: [[8, 3.5], [3.5, 3.5], [3.5, 8]] }, { w: 3, path: [[36, 3.5], [40.5, 3.5], [40.5, 8]] },
    { w: 3, path: [[8, 40.5], [3.5, 40.5], [3.5, 36]] }, { w: 3, path: [[36, 40.5], [40.5, 40.5], [40.5, 36]] }, { w: 2, path: round(44, 44) }],
};
// The point d squares along a line.
const along = (p, d) => { for (let i = 0; i < p.length - 1; i++) { const L = Math.hypot(p[i + 1][0] - p[i][0], p[i + 1][1] - p[i][1]); if (d <= L) return [p[i][0] + (p[i + 1][0] - p[i][0]) * d / L, p[i][1] + (p[i + 1][1] - p[i][1]) * d / L]; d -= L; } return p[p.length - 1]; };

(async () => {
  const c = await openCarto(process.argv[2]);
  try {
    fs.mkdirSync(OUT, { recursive: true });
    const put = (src, file) => { savePng(src, path.join(OUT, file)); return file; };
    const webp = async (n, o, file) => put(await c.call(async (C, n, o) => {
      const i = new Image(); i.src = await C.stamp(n, o); await i.decode();
      const cv = document.createElement('canvas'); cv.width = i.width; cv.height = i.height; cv.getContext('2d').drawImage(i, 0, 0);
      return cv.toDataURL('image/webp', .92);
    }, n, { px: PX, ...o }), file);
    const out = { px: PX, floors: {} };
    for (const [n, f] of Object.entries(FLOORS)) {
      // (a channel with a missing piece starts after it; its metal is whole, for when the piece is put back)
      const lines = f.channels.map(ch => ch.gone ? [along(ch.pts, ch.gone), ...ch.pts.slice(1)] : ch.pts);
      const r = await c.call(async (C, n, f, lines, full, walls, px) => {
        const load = async s => { const i = new Image(); i.src = s; await i.decode(); return i; };
        const webp = cv => cv.toDataURL('image/webp', .9);
        const [W, H] = f.size;
        const cv = document.createElement('canvas'); cv.width = W * px; cv.height = H * px;
        const g = cv.getContext('2d');
        const stamp = async (name, o) => load(await C.stamp(name, { px, ...o }));
        const mid = (i, x, y) => g.drawImage(i, x * px - i.width / 2, y * px - i.height / 2);
        g.drawImage(await stamp('forgeSlabs', { w: W, h: H, seed: 10 + n }), 0, 0);
        // rough ground: under every slag heap, and in places along the walls
        const rough = (f.heaps || []).map(([x, y, r]) => [x, y, Math.round(r * 5 + 3), Math.round(r * 4 + 3)]);
        for (let x = 9, k = 0; x < W - 8; x += 17, k++) rough.push([x + (k * 5 % 7), k % 2 ? 3.5 : H - 3.5, 10, 6]);
        for (const [i, [x, y, w, h]] of rough.entries()) g.drawImage(await stamp('forgeRubble', { w, h, seed: n * 40 + i, fade: 'nesw' }), Math.round((x - w / 2) * px), Math.round((y - h / 2) * px));
        for (const [i, h] of (f.hammers || []).entries()) mid(await stamp('tripHammer', { part: 'plate', h: h.h, seed: n * 7 + i }), h.at[0], h.at[1]);
        // the chain from a lift's counterweight to its platform
        for (const m of f.moulds) if (m.makes === 'lift') { const s = await C.strip('forgeChain', { px, path: [m.at, f.down.at] }); g.drawImage(await load(s.png), s.x * px, s.y * px); }
        const opt = { px, path: lines[0], branches: lines.slice(1), seed: n };
        const ch = await C.strip('forgeChannel', { ...opt, state: 'empty', part: 'channel' });
        g.drawImage(await load(ch.png), ch.x * px, ch.y * px);
        for (const [i, h] of (f.heaps || []).entries()) mid(await stamp('slagHeap', { size: Math.min(3, Math.max(2, h[2] * 2)), stage: String(1 + i % 3) }), h[0], h[1]);
        // (what stands tall throws a soft shadow: walls and floor are the same stone, and it tells them apart)
        g.shadowColor = 'rgba(0,0,0,.75)'; g.shadowBlur = px * .45; g.shadowOffsetX = px * .16; g.shadowOffsetY = px * .24;
        for (const w of walls) { const s = await C.strip('forgeWall', { px, path: w.path, w: w.w, seed: n * 13 + w.path[0][0] }); g.drawImage(await load(s.png), s.x * px, s.y * px); }
        for (const p of f.pillars || []) mid(await stamp('forgePillar', {}), p[0], p[1]);
        const res = { floor: webp(cv), x: ch.x, y: ch.y, metal: {} };
        for (const state of ['live', 'cooling']) {
          const s = await C.strip('forgeChannel', { ...opt, branches: full.slice(1), state, part: 'metal' });
          if (s.x !== ch.x || s.y !== ch.y) throw new Error('the metal is not in the channel\'s frame');
          const i = await load(s.png), m = document.createElement('canvas'); m.width = i.width; m.height = i.height; m.getContext('2d').drawImage(i, 0, 0);
          res.metal[state] = webp(m);
        }
        return res;
      }, +n, f, lines, f.channels.map(ch => ch.pts), WALLS[n], PX);
      out.floors[n] = { floor: put(r.floor, `floor-${n}.webp`), x: r.x, y: r.y, live: put(r.metal.live, `metal-${n}-live.webp`), cooling: put(r.metal.cooling, `metal-${n}-cooling.webp`) };
      if (f.river) { await webp('lavaRiver', { w: f.river[2], h: f.river[3], seed: +n }, `river-${n}.webp`); for (const s of ['w', 'e']) await webp('lavaBank', { h: f.river[3], stage: s, seed: +n }, `bank-${n}-${s}.webp`); }
      console.log('floor', n);
    }
    for (const s of ['live', 'cooling', 'cold']) { await webp('metalTip', { stage: s }, `tip-${s}.webp`); await webp('metalSpill', { stage: s }, `spill-${s}.webp`); }
    for (const s of ['empty', 'full']) await webp('slagPit', { stage: s }, `pit-${s}.webp`);
    for (const s of ['cold', 'melting']) await webp('slagPlug', { stage: s }, `plug-${s}.webp`);
    await webp('brokenChannel', {}, 'channel-broken.webp');
    await webp('steelChannel', {}, 'channel-steel.webp');
    for (const s of ['hidden', 'open']) { await webp('forgeRock', { stage: s }, `rock-${s}.webp`); await webp('forgeRockDoor', { stage: s }, `rock-door-${s}.webp`); }
    // the machines, each moving part in its base's own frame (phase 2)
    const parts = async (file, piece, list) => { for (const [k, o] of Object.entries(list)) await webp(piece, o, `${file}-${k}.webp`); };
    await parts('furnace', 'forgeFurnace', { body: { part: 'body' }, dormant: { part: 'mouth', stage: 'dormant' }, hot: { part: 'mouth', stage: 'hot' }, pouring: { part: 'mouth', stage: 'pouring' } });
    await parts('feed', 'smallFurnace', { body: { part: 'body' }, empty: { part: 'mouth', stage: 'empty' }, fed: { part: 'mouth', stage: 'fed' } });
    await parts('lever', 'forgeLever', { base: { part: 'base' }, arm: { part: 'arm' } });
    await parts('gate', 'forgeGate', { base: { part: 'base' }, wheel: { part: 'wheel' } });
    await parts('bellows', 'forgeBellows', { open: { stage: 'open' }, half: { stage: 'half' }, closed: { stage: 'closed' } });
    await parts('hammer', 'tripHammer', { head: { part: 'head' } });
    for (const h of new Set(Object.values(FLOORS).flatMap(f => (f.hammers || []).map(h => h.h)))) await webp('tripHammer', { part: 'beam', h }, `hammer-beam-${Math.round(h * 10)}.webp`);
    await parts('hoist', 'forgeHoist', { pit: { part: 'pit' }, platform: { part: 'platform' }, held: { part: 'dogs', stage: 'held' }, free: { part: 'dogs', stage: 'free' } });
    await parts('waystone', 'forgeWaystone', { dormant: { stage: 'dormant' }, awake: { stage: 'awake' } });
    const metal = { mould: { part: 'mould' }, scrap: { part: 'metal', stage: 'scrap' }, red: { part: 'metal', stage: 'red' }, white: { part: 'metal', stage: 'white' }, solid: { part: 'metal', stage: 'solid' } };
    await parts('weight', 'weightMould', metal);
    await parts('bridge', 'bridgeMould', metal);
    await webp('castBridge', {}, 'bridge-cast.webp');
    for (const shape of ['star5', 'star6', 'moon', 'ring', 'drop']) {
      await parts(`shape-${shape}`, 'shapeMould', Object.fromEntries(Object.entries(metal).map(([k, o]) => [k, { ...o, shape }])));
      await webp('castShape', { shape }, `piece-${shape}.webp`);
      await webp('socketPlate', { shape, stage: 'empty' }, `socket-${shape}.webp`);
    }
    await parts('door', 'tripleDoor', { west: { part: 'west' }, east: { part: 'east' } });
    // the Forgemother, her hammer apart so the game can swing it, and her hall (phase 3); her shadow is the game's, as she turns
    const states = o => Object.fromEntries(['cold', 'hot', 'cracked'].map(stage => [stage, { ...o, stage, shadow: false }]));
    for (const pose of ['stand', 'raise']) await parts(`mother-${pose}`, 'motherForge', states({ pose }));
    await parts('mother-hammer', 'motherHammer', states({}));
    await webp('greatAnvil', {}, 'anvil.webp');
    await parts('pool', 'quenchPool', { full: { stage: 'full' }, dry: { stage: 'dry' } });
    for (const p of ['forgeRock', 'lavaBank', 'slagPit', 'metalSpill']) out[p] = await c.call((C, p) => C.parts(p, p === 'lavaBank' ? { h: 10 } : {}), p);
    fs.writeFileSync(path.join(OUT, 'forge.json'), JSON.stringify(out, null, 1));
    console.log(JSON.stringify([out.forgeRock, out.lavaBank, out.slagPit]));
  } catch (e) { console.error(String(e.stack || e)); process.exitCode = 2; }
  finally { await c.close(); }
})();
