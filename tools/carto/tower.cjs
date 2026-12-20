// The guild of light's tower (Cartographer v937+): the outside, a 'guildTower' scene of 8 x 8 squares with transparent
// ground to place in a zone, and the inside, a map of four floors linked by stairs (hall, study, workshop, observatory).
// Writes tower-outside.png and outside.json (parts and solids), and per floor tower-<i>.png (transparent outside the
// walls), with tower.json holding the map's size and each floor's layout (stairs, door, people's spots, furniture) and walls.
// Usage: node tools/carto/tower.cjs <cartografo.html>  → godot/assets/tower/
//        node tools/carto/tower.cjs <cartografo.html> ash  → godot/assets/ash/ash-<i>.png and lair.json: the dark guild's
//        catacombs (Cartographer v941, 'ashLair', three floors going down; its outside, the keep, comes from ash.cjs).
const fs = require('fs'), path = require('path');
const { openCarto, savePng } = require('./carto.cjs');
const ASH = process.argv[3] === 'ash';
const OUT = ASH ? 'godot/assets/ash' : 'godot/assets/tower', SCENE = ASH ? 'ashLair' : 'guildTower', PRE = ASH ? 'ash' : 'tower';
(async () => {
  const c = await openCarto(process.argv[2]);
  try {
    fs.mkdirSync(OUT, { recursive: true });
    if (!ASH) {
      savePng(await c.call((C) => C.stamp('guildTower', { px: 70 })), path.join(OUT, 'tower-outside.png'));
      const info = await c.call((C) => C.info().troubles.guildTower);
      const parts = await c.call((C) => C.parts('guildTower', {}));
      fs.writeFileSync(path.join(OUT, 'outside.json'), JSON.stringify({ w: info.w, h: info.h, px: 70, parts, solids: info.solids }, null, 1));
    }
    const r = await c.call((C, s) => C.generate(s, {}), SCENE);
    const map = r.map, layout = r.layout || map.layout;
    if (!layout || !layout.floors) throw new Error('no layout.floors in generate result: ' + Object.keys(r).join(', '));
    const out = { w: map.w, h: map.h, px: 70, floors: [] };
    for (let i = 0; i < layout.floors.length; i++) {
      savePng(await c.call((C, m, f) => C.render(m, { px: 70, floor: f, bg: 'none' }), map, i), path.join(OUT, `${PRE}-${i}.png`));
      const walls = await c.call((C, m, f) => C.solids(m, { floor: f }), map, i);
      out.floors.push({ ...layout.floors[i], walls });
      console.log('floor', i, layout.floors[i].name, 'walls', Array.isArray(walls) ? walls.length : Object.keys(walls));
    }
    fs.writeFileSync(path.join(OUT, ASH ? 'lair.json' : 'tower.json'), JSON.stringify(out, null, 1));
  } catch (e) { console.error(String(e.message || e)); process.exitCode = 2; }
  finally { await c.close(); }
})();
