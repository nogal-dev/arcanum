// Osanna's account book (docs/capital-silencio.md), drawn at the Cartographer's as a scene of its own: takes its layers
// from the folder where they were written and adds their places to front.json. Usage: node tools/front/ledger.cjs <out folder>
const fs = require('fs'), path = require('path');
const FROM = process.argv[2], OUT = 'godot/assets/front';
const at = JSON.parse(fs.readFileSync(path.join(FROM, 'ledger.json'), 'utf8'));
const places = JSON.parse(fs.readFileSync(path.join(OUT, 'front.json'), 'utf8'));
for (const name of ['table', 'book', 'props', 'leaf-right', 'leaf-left', 'flame'].map(k => 'ledger-' + k)) {
  fs.copyFileSync(path.join(FROM, name + '.webp'), path.join(OUT, name + '.webp'));
  places[name] = at[name];
}
fs.writeFileSync(path.join(OUT, 'front.json'), JSON.stringify(places, null, 1));
