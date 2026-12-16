// Shared by export-data.mjs and check-data.mjs: loads the TypeScript data tables in Node.
import { build } from 'esbuild';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const HERE = path.dirname(fileURLToPath(import.meta.url));
/** Each data module and the GDScript class it becomes. */
export const MODULES = { magic: 'MagicData', world: 'WorldData', races: 'RaceData', names: 'NameData', troubles: 'TroubleData', icons: 'IconData' };

/** Bundle src/data with esbuild and import it. Returns { magic, world, ..., maps }. */
export async function loadData() {
  const maps = fs.readdirSync('src/data/maps').filter(f => f.endsWith('.ts')).map(f => f.slice(0, -3));
  const entry = path.join(HERE, '.entry.ts'), out = path.join(HERE, '.data.mjs');
  fs.writeFileSync(entry, Object.keys(MODULES).map(m => `export * as ${m} from '../../src/data/${m}';`).join('\n')
    + `\nexport const maps = {${maps.map(m => `${JSON.stringify(m)}: (await import('../../src/data/maps/${m}')).MAP`).join(', ')}};\n`);
  await build({ entryPoints: [entry], bundle: true, format: 'esm', platform: 'node', outfile: out, logLevel: 'error' });
  const D = await import(pathToFileURL(out).href + '?' + Date.now());
  fs.rmSync(entry); fs.rmSync(out);
  return D;
}

/** Zones keep their solids in godot/zones/<map>.json: the table names the map instead of repeating its shapes. */
export function splitZones(zones) {
  const out = {};
  for (const [id, z] of Object.entries(zones)) {
    const { solids, ...rest } = z;
    const map = z.art ? z.art.replace(/^map:/, '').replace(/\.webp$/, '') : null;
    if (map) { delete rest.art; rest.map = map; }
    else if (solids) rest.solids = solids;
    out[id] = rest;
  }
  return out;
}
