import { world as w, W, H } from './world';
import { S, ownedEls } from './state';
import { update, resetRun } from './combat';
import { draw } from './render';
import { openTree, closeTree, setTreeHandlers } from './tree';
import { updatePanel } from './panel';

const cv = document.getElementById('c') as HTMLCanvasElement;

function go(): void {
  if (!ownedEls().length) return;
  closeTree();
  if (!w.inRun) resetRun(S.wave);
  w.mode = 'play';
  updatePanel(true);
}
const deathMsg = (): string => `You fell on wave ${w.diedAt}. Spend your gold, then try again from wave ${S.wave}.`;
setTreeHandlers(go, () => updatePanel(true));

let last = performance.now();
function loop(now: number): void {
  const dt = Math.min(.05, (now - last) / 1000);
  last = now;
  if (w.mode === 'play') update(dt);
  else if (w.mode === 'dead') {
    w.deadT -= dt;
    if (w.deadT <= 0) openTree(deathMsg());
  }
  draw();
  requestAnimationFrame(loop);
}

function pos(e: PointerEvent): void {
  const r = cv.getBoundingClientRect();
  w.mouse.x = (e.clientX - r.left) * W / r.width;
  w.mouse.y = (e.clientY - r.top) * H / r.height;
}
cv.addEventListener('pointermove', pos);
cv.addEventListener('pointerdown', e => {
  pos(e);
  if (w.mode === 'dead') openTree(deathMsg());
  else if (w.mode === 'play') w.mouseDown = true;
});
addEventListener('pointerup', () => { w.mouseDown = false; });
addEventListener('blur', () => { for (const k in w.keys) w.keys[k] = false; w.mouseDown = false; });
addEventListener('keydown', e => {
  const k = e.key.toLowerCase();
  if (k === 't') {
    if (w.mode === 'play') openTree();
    else if (w.mode === 'tree') go();
    return;
  }
  if (k === 'escape' && w.mode === 'tree' && w.inRun) { go(); return; }
  if (w.mode !== 'play') return;
  w.keys[k] = true;
  if (k.startsWith('arrow') || k === ' ') e.preventDefault();
});
addEventListener('keyup', e => { w.keys[e.key.toLowerCase()] = false; });
document.getElementById('open-tree')!.addEventListener('click', () => {
  if (w.mode === 'play') openTree();
  else if (w.mode === 'dead') openTree(deathMsg());
});

updatePanel(true);
setInterval(() => updatePanel(), 400);
openTree();
requestAnimationFrame(loop);
