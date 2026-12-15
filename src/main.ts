import { S, save, toasts, applyAway } from './state';
import { W, VW, VH } from './world';
import { update, enterZone, resetPlayer, respawn } from './game';
import { draw } from './render';
import { ZONES } from './data/world';
import { setHandlers, openStart, openBook, openChar, openJournal, openTalk, closeMenu, menuOpen } from './ui';

const cv = document.getElementById('c') as HTMLCanvasElement;

function resume(): void { W.mode = 'play'; }
setHandlers(resume, () => { resetPlayer(); enterZone('hub', ...ZONES.hub.spawn!); W.mode = 'play'; });

let last = performance.now(), saveT = 0;
function loop(now: number): void {
  const dt = Math.min(.05, (now - last) / 1000);
  last = now;
  if (W.mode === 'play') update(dt);
  else if (W.mode === 'dead') { W.deadT -= dt; if (W.deadT <= 0) { respawn(); W.mode = 'play'; } }
  for (const t of toasts) t.t -= dt;
  while (toasts.length && toasts[0].t <= 0) toasts.shift();
  saveT += dt;
  if (saveT > 5 && W.mode === 'play') { saveT = 0; save(); }
  draw();
  requestAnimationFrame(loop);
}

function pos(e: PointerEvent): void {
  const r = cv.getBoundingClientRect();
  W.mouse.x = (e.clientX - r.left) * VW / r.width;
  W.mouse.y = (e.clientY - r.top) * VH / r.height;
}
cv.addEventListener('pointermove', pos);
cv.addEventListener('pointerdown', e => { pos(e); if (e.button === 0) W.mouse.l = true; if (e.button === 2) W.mouse.r = true; });
addEventListener('pointerup', e => { if (e.button === 0) W.mouse.l = false; if (e.button === 2) W.mouse.r = false; });
cv.addEventListener('contextmenu', e => e.preventDefault());
addEventListener('blur', () => { for (const k in W.keys) W.keys[k] = false; W.mouse.l = W.mouse.r = false; });

addEventListener('keydown', e => {
  const k = e.key.toLowerCase();
  if (k === 'tab') e.preventDefault();
  if (W.mode === 'start') return;
  if (menuOpen()) {
    if (k === 'escape' || k === 'tab') closeMenu();
    else if (k === 't') openBook(); else if (k === 'c') openChar(); else if (k === 'j') openJournal();
    return;
  }
  if (W.mode !== 'play') return;
  if (k === 't' || k === 'tab') { openBook(); return; }
  if (k === 'c') { openChar(); return; }
  if (k === 'j') { openJournal(); return; }
  if (k === 'e' && W.talkTo) { openTalk(W.talkTo); return; }
  W.keys[k] = true;
  if (k.startsWith('arrow') || k === ' ') e.preventDefault();
});
addEventListener('keyup', e => { W.keys[e.key.toLowerCase()] = false; });

// Start: new players choose an element; returning players continue where they were.
if (!S.started) { W.mode = 'start'; openStart(); }
else { applyAway(); resetPlayer(); enterZone(S.zone, S.px, S.py); W.mode = 'play'; }
document.getElementById('menu')!.addEventListener('click', () => { if (W.mode === 'play') openBook(); });
requestAnimationFrame(loop);
