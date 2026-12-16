import { S, save, toasts, flights, FLIGHT, dropToast, applyAway, initSlots } from './state';
import { W, VW, VH } from './world';
import { update, enterZone, resetPlayer, respawn } from './game';
import { draw } from './render';
import { ZONES } from './data/world';
import { setHandlers, openTitle, openDeed, openBook, openChar, openJournal, openTalk, openPause, back, menuOpen, dialogKey, grimKey, render } from './ui';

const cv = document.getElementById('c') as HTMLCanvasElement;

function resume(): void { if (W.mode === 'menu') W.mode = 'play'; }
/** A slot has just been loaded into S: continue it where it was left, or begin a new one in the village. */
function play(): void {
  W.bossDown = {};
  applyAway(); resetPlayer();
  // A save from before this zone's map was replaced: its position belongs to the old map, so start at the spawn.
  const z = ZONES[S.zone];
  if (!z) enterZone('hub', ...ZONES.hub.spawn!);
  else if ((S.zoneVer || 0) !== (z.ver || 0)) z.spawn ? enterZone(S.zone, ...z.spawn) : enterZone('hub', ...ZONES.hub.spawn!);
  else enterZone(S.zone, S.px, S.py);
  W.mode = 'play';
}
setHandlers(resume, play);

let last = performance.now(), saveT = 0;
function loop(now: number): void {
  const dt = Math.min(.05, (now - last) / 1000);
  last = now;
  if (W.mode === 'play') { update(dt); S.played = (S.played || 0) + dt; }
  // a deed was just written: after a moment of celebration, the book opens on it
  if (W.openDeed && W.mode === 'play') { W.openDeed.t -= dt; if (W.openDeed.t <= 0) { const id = W.openDeed.id; W.openDeed = null; openDeed(id); } }
  else if (W.mode === 'dead') { W.deadT -= dt; if (W.deadT <= 0) { respawn(); W.mode = 'play'; } }
  if (W.mode !== 'menu') {
    for (const t of toasts) t.t -= dt;
    while (toasts.length && toasts[0].t <= 0) dropToast();
    for (const f of flights) f.age += dt;
    while (flights.length && flights[0].age >= FLIGHT) flights.shift();
    W.banner.t = Math.max(0, W.banner.t - dt); W.fade = Math.max(0, W.fade - dt * 2.5); W.shake = Math.max(0, W.shake - dt);
  }
  saveT += dt;
  if (saveT > 5 && W.mode === 'play') { saveT = 0; save(); }
  if (W.mode !== 'start') draw();
  requestAnimationFrame(loop);
}

function pos(e: PointerEvent): void {
  const r = cv.getBoundingClientRect();
  W.mouse.x = (e.clientX - r.left) * VW / r.width;
  W.mouse.y = (e.clientY - r.top) * VH / r.height;
}
/** Clicks on the HUD's buttons (pending choices, points, pause) do not cast. */
function hudClick(): boolean {
  const b = W.hudBtns.find(h => W.mouse.x >= h.x && W.mouse.x <= h.x + h.w && W.mouse.y >= h.y && W.mouse.y <= h.y + h.h);
  if (!b || W.mode !== 'play') return false;
  if (b.act === 'card') { W.card = null; return true; }
  if (b.act === 'book') openBook(); else if (b.act === 'char') openChar(); else if (b.act === 'journal') openJournal(); else openPause();
  return true;
}
cv.addEventListener('pointermove', e => {
  pos(e);
  cv.style.cursor = W.hudBtns.some(h => W.mouse.x >= h.x && W.mouse.x <= h.x + h.w && W.mouse.y >= h.y && W.mouse.y <= h.y + h.h) ? 'pointer' : 'crosshair';
});
cv.addEventListener('pointerdown', e => { pos(e); if (e.button === 0 && hudClick()) return; if (e.button === 0) W.mouse.l = true; if (e.button === 2) W.mouse.r = true; });
addEventListener('pointerup', e => { if (e.button === 0) W.mouse.l = false; if (e.button === 2) W.mouse.r = false; });
cv.addEventListener('contextmenu', e => e.preventDefault());
addEventListener('blur', () => { for (const k in W.keys) W.keys[k] = false; W.mouse.l = W.mouse.r = false; });
addEventListener('resize', () => render());

addEventListener('keydown', e => {
  const k = e.key.toLowerCase();
  // typing in a text field (your name) is not a game key
  if ((e.target as HTMLElement)?.tagName === 'INPUT' && k !== 'escape') { if (k === 'enter') (e.target as HTMLInputElement).blur(); return; }
  if (k === 'tab') e.preventDefault();
  if (menuOpen()) {
    if (k === 'escape') back();
    else if (W.mode === 'start') return;
    else if (dialogKey(k)) return;
    else if (grimKey(k)) return;
    else if (k === 'tab') back();
    else if (k === 't') openBook(); else if (k === 'c') openChar(); else if (k === 'j') openJournal();
    return;
  }
  if (W.mode !== 'play') return;
  if (k === 'escape') { openPause(); return; }
  if (k === 't' || k === 'tab') { openBook(); return; }
  if (k === 'c') { openChar(); return; }
  if (k === 'j') { openJournal(); return; }
  if (k === 'e' && W.talkTo) { openTalk(W.talkTo); return; }
  W.keys[k] = true;
  if (k.startsWith('arrow') || k === ' ') e.preventDefault();
});
addEventListener('keyup', e => { W.keys[e.key.toLowerCase()] = false; });

// Make sure the canvas can draw with the embedded fonts.
for (const f of ['700 12px Cinzel', '400 12px "Alegreya Sans"', '700 12px "Alegreya Sans"', 'italic 400 12px "Alegreya Sans"']) document.fonts?.load(f).catch(() => {});
initSlots();
openTitle();
requestAnimationFrame(loop);
