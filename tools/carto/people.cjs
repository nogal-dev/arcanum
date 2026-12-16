// Render the game's people (villagers and the player's mage) with the Dungeon Cartographer's export mode (v880+).
// Usage: node tools/carto/people.cjs <path to cartografo.html> [out dir, default src/assets]
// Writes person-<name>.png: 140 x 140 px (70 px per square), seen from above, facing up, body centred, with real
// transparency and its shadow. The mage is the Cartographer's wizard without hat or beard, short dark hair, in each
// robe colour, for each race you can play; render.ts tints the staff gem (GEM there says where it is for each race). For Godot, run tools/carto/unstaff.py afterwards: the staff is taken out (the grimoire floats over a hand instead).
const path = require('path');
const { openCarto, savePng } = require('./carto.cjs');
const [app, outDir = 'src/assets'] = process.argv.slice(2);
if (!app) { console.error('Usage: node tools/carto/people.cjs <cartografo.html> [out dir]'); process.exit(1); }

const PEOPLE = [
  ['tobin', { t: 'npcCaptainTop', col: 'blue' }], ['maren', { t: 'npcElderWomanTop', col: 'blue' }], ['ysolde', { t: 'npcTavernMaidTop', col: 'red' }],
  ['pell', { t: 'npcFarmerTop' }], ['harl', { t: 'npcGuardTop', col: 'red' }], ['bram', { t: 'npcBoyTop', col: 'ochre' }],
];
const ROBES = { purple: '#6b4aa8', blue: '#3d6fb0', red: '#a83a3a', green: '#3d7a4a', teal: '#2f8a8a', black: '#2e2836', white: '#d8d2c4', gold: '#b48a3e' };
const RACES = ['human', 'elf', 'dwarf', 'halfling', 'orc'];
const MAGE = { t: 'npcWizardTop', hat: 'off', beard: 'none', hairs: 'short', hairc: '#4a3020' };
for (const r of RACES) for (const [k, col] of Object.entries(ROBES))
  PEOPLE.push([`mage-${r === 'human' ? '' : r + '-'}${k}`, { ...MAGE, col, ...(r === 'human' ? {} : { race: r }), ...(r === 'orc' ? { skin: 'green' } : {}) }]);

(async () => {
  const c = await openCarto(app);
  try {
    for (const [name, spec] of PEOPLE) {
      const png = await c.call((C, s) => C.person(s, { px: 70 }), spec);
      const out = path.join(outDir, `person-${name}.png`); savePng(png, out); console.log('wrote', out);
    }
  } catch (e) { console.error(String(e.message || e)); process.exitCode = 2; }
  finally { await c.close(); }
})();
