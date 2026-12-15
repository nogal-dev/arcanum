// Render a Dungeon Cartographer map file (.json) to a clean image, using the Cartographer itself.
// Usage: node tools/carto/render.cjs <path to cartografo.html> <map.json> <out.png>
// Labels, the title scroll, exit markers and NPC tokens are stripped first: the game draws its own names, exits and characters.
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path'), os = require('os');
const [app, input, out] = process.argv.slice(2);
if (!app || !input || !out) { console.error('Usage: node tools/carto/render.cjs <cartografo.html> <map.json> <out.png>'); process.exit(1); }
const doc = JSON.parse(fs.readFileSync(input, 'utf8'));
doc.objects = doc.objects.filter(o => o.k !== 'l' && o.t !== 'exit' && (process.env.KEEP_NPC || !String(o.t || '').startsWith('npc')));  // KEEP_NPC=1 keeps people (for sprite sheets)
for (const o of doc.objects) delete o.lbl;
const tmp = path.join(os.tmpdir(), 'carto-clean-' + process.pid + '.json'); fs.writeFileSync(tmp, JSON.stringify(doc));
(async () => {
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 1440, height: 900 } }); p.setDefaultTimeout(90000);
  await p.goto('file://' + path.resolve(app)); await p.getByText("I'm the GM").waitFor({ timeout: 120000 }); await p.waitForTimeout(1500);
  await p.getByText("I'm the GM").click(); await p.waitForTimeout(800);
  await p.getByText('Each map its own').click(); await p.waitForTimeout(1200);
  // "Import a map" on the home screen opens a file picker; give it the cleaned map.
  // PATCH_JS: a snippet run in the app first, e.g. to draw a person without a hat (for sprite sheets).
  if (process.env.PATCH_JS) await p.evaluate(process.env.PATCH_JS);
  await p.getByText('Import a map', { exact: true }).click(); await p.waitForTimeout(1200);
  // Then pick "Cartographer map" (a .json exported before), which opens the file picker.
  const [chooser] = await Promise.all([p.waitForEvent('filechooser'), p.getByRole('button', { name: /^Cartographer map/ }).click()]);
  await chooser.setFiles(tmp); await p.waitForTimeout(5000);
  const pick = p.getByText(/Cartographer|\.json/).filter({ visible: true }); // some versions ask which kind of file it is
  if (!(await p.locator('#btn-export').isVisible())) { await p.screenshot({ path: path.join(os.tmpdir(), 'carto-stuck.png') }); if (await pick.count()) { await pick.first().click(); await p.waitForTimeout(4000); } }
  const nb = p.getByText('Not now').filter({ visible: true }); if (await nb.count()) await nb.first().click();
  await p.click('#btn-export'); await p.waitForTimeout(300); await p.click('#export-menu [data-act="png-nogrid"]');
  await p.waitForFunction(() => { const i = document.querySelector('#image-out'); return i && i.src && i.src.startsWith('blob:'); });
  const png = await p.evaluate(async () => { const r = await fetch(document.querySelector('#image-out').src); const bl = await r.blob(); return await new Promise(res => { const fr = new FileReader(); fr.onload = () => res(fr.result); fr.readAsDataURL(bl); }); });
  fs.writeFileSync(out, Buffer.from(png.split(',')[1], 'base64'));
  console.log('rendered', out); await b.close();
})();
