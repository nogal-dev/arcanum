// The one way this repo starts Chromium through Playwright. Every script uses it, never chromium.launch() directly.
//
// Why: each Chromium launch makes a profile folder in the system temp, and a run that is killed or crashes leaves it
// there for good. On the owner's machine that once grew to 280 GB in another project. So here:
// - Profiles go in test/.pw-tmp/<pid>/ inside the repo (git-ignored), not in %TEMP%. Each launch removes the folders
//   of runs that are no longer alive, and its own on exit, so nothing piles up even after a kill.
// - Nothing is ever downloaded: it uses the Chromium Playwright already has, or the newest one installed in
//   ms-playwright. If there is none, it stops and says so. Never run `npx playwright install` from a script.
// - The browser is closed on exit, Ctrl+C and uncaught errors.
const fs = require('node:fs');
const path = require('node:path');

const BASE = path.resolve(__dirname, '..', 'test', '.pw-tmp');
// <pid>-<time>: Windows reuses process ids, so the pid alone could make a new run adopt a dead run's folder
const MINE = path.join(BASE, `${process.pid}-${Date.now()}`);
// Chromium holds its files for a moment after closing on Windows, so removal retries
const rm = d => { try { fs.rmSync(d, { recursive: true, force: true, maxRetries: 10, retryDelay: 200 }); } catch {} };

function alive(pid) { try { process.kill(pid, 0); return true; } catch (e) { return e.code === 'EPERM'; } }

function sweep() {
  if (!fs.existsSync(BASE)) return;
  for (const d of fs.readdirSync(BASE)) {
    const pid = Number(d.split('-')[0]);
    if (path.join(BASE, d) === MINE || (pid && alive(pid))) continue;
    rm(path.join(BASE, d));
  }
}

/** Chromium for this run: profiles kept inside the repo, no downloads, closed whatever happens. */
async function launch(opts = {}) {
  sweep();
  fs.mkdirSync(MINE, { recursive: true });
  // os.tmpdir() reads these on every call, and Chromium inherits them: its profile and scratch files land in MINE
  process.env.TEMP = process.env.TMP = process.env.TMPDIR = MINE;
  process.env.PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD = '1';
  const { chromium } = require('playwright');
  let browser;
  try { browser = await chromium.launch(opts); } catch (e) {
    if (!/Executable doesn't exist/i.test(String(e.message))) throw e;
    const root = path.join(process.env.LOCALAPPDATA || path.join(require('node:os').homedir(), '.cache'), 'ms-playwright');
    const have = fs.existsSync(root) ? fs.readdirSync(root) : [];
    const shell = have.filter(d => d.startsWith('chromium_headless_shell-')).sort().pop();
    const full = have.filter(d => /^chromium-\d+$/.test(d)).sort().pop();
    const exe = shell ? path.join(root, shell, 'chrome-headless-shell-win64', 'chrome-headless-shell.exe')
      : full ? path.join(root, full, 'chrome-win', 'chrome.exe') : null;
    if (!exe || !fs.existsSync(exe)) throw new Error('No Chromium for Playwright is installed, and scripts here never download one. Ask the owner before installing.');
    browser = await chromium.launch({ ...opts, executablePath: exe });
  }
  // browser.close() also removes this run's folder, so scripts just close as usual
  const shut = browser.close.bind(browser);
  const close = async () => { try { await shut(); } catch {} rm(MINE); };
  browser.close = close;
  // on a plain exit the browser can't be awaited: the next launch sweeps what is left
  process.once('exit', () => { try { shut(); } catch {} });
  for (const sig of ['SIGINT', 'SIGTERM']) process.once(sig, async () => { await close(); process.exit(130); });
  process.once('uncaughtException', async e => { console.error(e); await close(); process.exit(1); });
  process.once('unhandledRejection', async e => { console.error(e); await close(); process.exit(1); });
  return browser;
}

module.exports = { launch };
