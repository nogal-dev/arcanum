// Runs a Godot test (godot/tests/<name>.gd) in a window placed off screen, prints its output, and fails if any check
// failed or Godot reported a script error (the pageerror of the browser tests).
// Usage: node tools/godot/test.mjs <name> [--show] [args for the test]   (--show puts the window on screen)
// It imports first, so new scripts and classes are known; a script that fails to parse stops the run at once
// (otherwise the game would sit waiting with no main script).
import { spawn, spawnSync } from 'node:child_process';
import fs from 'node:fs';

const name = process.argv[2] || 'skeleton', show = process.argv.includes('--show');
const extra = process.argv.slice(3).filter(a => a !== '--show');
const tools = 'C:/Tools/Godot', exe = fs.existsSync(tools) && fs.readdirSync(tools).find(f => /^Godot.*console\.exe$/.test(f));
const godot = process.env.GODOT || (exe ? `${tools}/${exe}` : 'godot');
const imp = spawnSync(godot, ['--headless', '--path', 'godot', '--import'], { encoding: 'utf8', timeout: 120000 });
const impErr = ((imp.stdout || '') + (imp.stderr || '')).split(/\r?\n/).filter(l => /SCRIPT ERROR|^ERROR/.test(l));
if (impErr.length) { console.log(impErr.join('\n')); console.log(`\n${impErr.length} error line(s) from Godot's import.`); process.exit(1); }

const p = spawn(godot, ['--path', 'godot', ...(show ? [] : ['--position', '4000,4000']), '--', '--test', name, ...extra]);
let out = '';
const timer = setTimeout(() => { out += '\nTimed out after 10 minutes.'; p.kill(); }, 600000);
const watch = d => { out += d; if (/Failed to load script "res:\/\/main\.gd"|Parse Error/.test(out)) p.kill(); };
p.stdout.on('data', watch); p.stderr.on('data', watch);
p.on('close', code => {
  clearTimeout(timer);
  const lines = out.split(/\r?\n/).filter(l => l.trim() && !/^Godot Engine|^OpenGL API|^\s+at: |GDScript backtrace|^\s+\[\d+\]/.test(l));
  // leaks reported while the engine shuts down are noise, not failures
  const errors = lines.filter(l => /SCRIPT ERROR|^ERROR|USER ERROR|Timed out/.test(l) && !/still in use at exit/.test(l));
  console.log(lines.join('\n'));
  if (errors.length) console.log(`\n${errors.length} error line(s) from Godot.`);
  process.exit(code || (errors.length ? 1 : 0));
});
