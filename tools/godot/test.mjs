// Runs a Godot test (godot/tests/<name>.gd) in a window placed off screen, prints its output, and fails if any check
// failed or Godot reported a script error (the pageerror of the browser tests).
// Usage: node tools/godot/test.mjs <name> [--show]   (--show puts the window on screen)
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';

const name = process.argv[2] || 'skeleton', show = process.argv.includes('--show');
const tools = 'C:/Tools/Godot', exe = fs.existsSync(tools) && fs.readdirSync(tools).find(f => /^Godot.*console\.exe$/.test(f));
const godot = process.env.GODOT || (exe ? `${tools}/${exe}` : 'godot');
const r = spawnSync(godot, ['--path', 'godot', ...(show ? [] : ['--position', '4000,4000']), '--', '--test', name], { encoding: 'utf8', timeout: 300000 });
const out = (r.stdout || '') + (r.stderr || '');
const lines = out.split(/\r?\n/).filter(l => l.trim() && !/^Godot Engine|^OpenGL API|^\s+at: |GDScript backtrace|^\s+\[\d+\]/.test(l));
const errors = lines.filter(l => /SCRIPT ERROR|^ERROR|USER ERROR/.test(l));
console.log(lines.join('\n'));
if (errors.length) console.log(`\n${errors.length} error line(s) from Godot.`);
process.exit(r.status || (errors.length ? 1 : 0));
