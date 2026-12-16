// Open the Dungeon Cartographer in its export mode (v880 or later) and hand back window.CARTO.
// The export mode has no start screen and saves nothing: open cartografo.html?export&lang=en and wait for CARTO.
// Full reference: the "Export mode" section of the Cartographer's README (code in src/js/55b-export-api.ts there).
const { launch } = require('../pw.cjs');  // profiles kept in the repo, no downloads (see tools/pw.cjs)
const fs = require('fs'), path = require('path');

/** Open the app; returns { page, close, call } where call(fn, ...args) runs fn(CARTO, ...args) in the page. */
async function openCarto(app) {
  if (!app || !fs.existsSync(app)) throw new Error(`Cartographer not found: ${app}`);
  const browser = await launch();
  const page = await browser.newPage();
  page.setDefaultTimeout(120000);
  await page.goto('file://' + path.resolve(app) + '?export&lang=en');
  try { await page.waitForFunction(() => !!window.CARTO, null, { timeout: 60000 }); }
  catch (e) { await browser.close(); throw new Error('window.CARTO never appeared: the Cartographer must be v880 or later'); }
  // the app throws errors with a plain English message; pass them on as they are
  const call = (fn, ...args) => page.evaluate(([src, a]) => (0, eval)('(' + src + ')')(window.CARTO, ...a), [fn.toString(), args]);
  return { page, call, close: () => browser.close() };
}
/** Save a PNG data URL to a file. */
function savePng(dataUrl, out) {
  fs.mkdirSync(path.dirname(path.resolve(out)), { recursive: true });
  fs.writeFileSync(out, Buffer.from(String(dataUrl).split(',')[1], 'base64'));
}
module.exports = { openCarto, savePng };
