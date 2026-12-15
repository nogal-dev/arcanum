// Generate a map with the Dungeon Cartographer's generator and save its map file (.json).
// Usage: node tools/carto/generate.cjs <cartografo.html> <generator card text> "<description>" <out.json> [screenshot.png]
// Example: node tools/carto/generate.cjs cartografo.html "A stretch of outdoors" "a road through burnt land with lava" maps/cinder.carto.json
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
const [app, card, desc, out, shot] = process.argv.slice(2);
if (!app || !card || !desc || !out) { console.error('Usage: node tools/carto/generate.cjs <cartografo.html> <card text> "<description>" <out.json> [shot.png]'); process.exit(1); }
(async () => {
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 1440, height: 900 } }); p.setDefaultTimeout(90000);
  // The map file export falls back to the clipboard when downloads are not available; keep what it writes.
  await p.addInitScript(() => { try { Object.defineProperty(navigator, 'clipboard', { value: { writeText: t => { window.__json = t; return Promise.resolve(); } }, configurable: true }); } catch (e) {} });
  await p.goto('file://' + path.resolve(app)); await p.getByText("I'm the GM").waitFor({ timeout: 120000 }); await p.waitForTimeout(1500);
  await p.getByText("I'm the GM").click(); await p.waitForTimeout(800);
  await p.getByText('Each map its own').click(); await p.waitForTimeout(1200);
  await p.getByText('An adventure, a map or a monster').click(); await p.waitForTimeout(1200);
  await p.getByText(card).first().click(); await p.waitForTimeout(1200);
  const box = p.locator('textarea').filter({ visible: true }).first(); if (await box.count()) await box.fill(desc);
  const cont = p.getByRole('button', { name: /Continue/ }).filter({ visible: true }).first(); if (await cont.count()) { await cont.click(); await p.waitForTimeout(1000); }
  const now = p.getByRole('button', { name: /Generate now/ }).filter({ visible: true }).first(); if (await now.count()) { await now.click(); await p.waitForTimeout(6000); }
  const nb = p.getByText('Not now').filter({ visible: true }); if (await nb.count()) await nb.first().click();
  if (shot) await p.screenshot({ path: shot });
  await p.click('#btn-export'); await p.waitForTimeout(300); await p.click('#export-menu [data-act="json"]'); await p.waitForTimeout(3000);
  const json = await p.evaluate(() => window.__json || null);
  if (!json) { console.error('no map file came out'); process.exit(2); }
  fs.writeFileSync(out, json); const d = JSON.parse(json); console.log('generated', out, d.name, d.w + 'x' + d.h);
  await b.close();
})();
