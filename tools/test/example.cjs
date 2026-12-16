// Example check: load a save, enter the game, cast a spell at a test group, and report what happened.
// Usage: node tools/test/build-test.mjs && node tools/test/example.cjs
// The page is served from a fake http origin (page.route), not file://: on file:// the map pictures taint the
// canvas and the deed pictures (canvas snapshots) fail.
const { launch } = require('../pw.cjs'); const fs = require('fs'), path = require('path');  // launch: profiles kept in the repo, no downloads (tools/pw.cjs)
const DIR = path.resolve('test');
(async () => {
  const b = await launch(); const errs = [];
  const p = await b.newPage({ viewport: { width: 1366, height: 820 } }); p.on('pageerror', e => errs.push(e.message));
  await p.route('http://arcanum.test/**', r => { const f = path.join(DIR, new URL(r.request().url()).pathname); r.fulfill({ body: fs.readFileSync(f), contentType: f.endsWith('.html') ? 'text/html' : f.endsWith('.webp') ? 'image/webp' : 'application/octet-stream' }); });
  await p.goto('http://arcanum.test/test.html');
  // a save: mastery as raw experience per element/form (xp), slots, zone and position
  const save = { v: 2, started: true, name: 'Tess', race: 'human', first: 'water', xp: { water: 2000, ball: 2000, lance: 2000 }, picks: {}, off: [], lvl: 5, cxp: 0, nodes: [],
    slots: [{ el: 'water', form: 'lance' }, { el: null, form: null }, { el: null, form: null }, { el: null, form: null }], zone: 'crag', px: 2000, py: 1000,
    quests: {}, found: {}, lessons: [], kills: 0, seen: [], rested: 0, lastSeen: Date.now(), seals: [], played: 600, pinned: [], zoneVer: 5, robe: 'blue' };
  await p.evaluate(s => { localStorage.clear(); localStorage.setItem('arcanum-slot1', s); }, JSON.stringify(save));
  await p.reload(); await p.waitForTimeout(300); await p.click('[data-continue]'); await p.waitForTimeout(1500);
  const r = await p.evaluate(() => {
    const t = window.__t, W = t.W, P = W.P;
    W.E = [];
    for (let i = 0; i < 3; i++) { const e = t.makeEnemy('imp', P.x + 120 + i * 45, P.y, 3, 'normal'); e.hp = e.max = 9999; W.E.push(e); }
    W.cds[0] = 0; P.mana = 999; t.castSlot(0, P.x + 200, P.y);
    return 'cast';
  });
  await p.waitForTimeout(800);
  console.log(r, await p.evaluate(() => window.__t.W.E.map(e => ({ dx: Math.round(e.x - window.__t.W.P.x), dmg: Math.round(e.max - e.hp) }))));
  await p.screenshot({ path: 'test/example.png' });
  console.log('page errors:', errs); await b.close();
})();
