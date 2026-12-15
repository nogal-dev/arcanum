import { ELEMENTS, SHAPES } from './data';
import { S, ownedShapes, maxhp, cdm } from './state';
import { world as w, W, H } from './world';

const cv = document.getElementById('c') as HTMLCanvasElement;
const ctx = cv.getContext('2d')!;

function circle(x: number, y: number, r: number): void { ctx.beginPath(); ctx.arc(x, y, r, 0, Math.PI * 2); }

export function draw(): void {
  const P = w.P;
  ctx.fillStyle = '#12102a'; ctx.fillRect(0, 0, W, H);
  ctx.strokeStyle = 'rgba(255,255,255,.04)'; ctx.lineWidth = 1;
  for (let x = 0; x < W; x += 40) { ctx.beginPath(); ctx.moveTo(x, 0); ctx.lineTo(x, H); ctx.stroke(); }
  for (let y = 0; y < H; y += 40) { ctx.beginPath(); ctx.moveTo(0, y); ctx.lineTo(W, y); ctx.stroke(); }

  // pending runes
  for (const r of w.RU) {
    const c = ELEMENTS[r.el].c;
    ctx.strokeStyle = c; ctx.lineWidth = 2; ctx.setLineDash([6, 6]);
    circle(r.x, r.y, 70); ctx.stroke(); ctx.setLineDash([]);
    ctx.globalAlpha = .25; ctx.fillStyle = c; circle(r.x, r.y, 70 * (1 - r.t / .7)); ctx.fill(); ctx.globalAlpha = 1;
  }

  for (const e of w.E) {
    ctx.fillStyle = e.st.frost > 0 ? '#8fc3e6' : e.c; circle(e.x, e.y, e.r); ctx.fill();
    if (e.st.fire > 0) { ctx.strokeStyle = ELEMENTS.fire.c; ctx.lineWidth = 3; ctx.stroke(); }
    if (e.st.bolt > 0) {
      ctx.strokeStyle = ELEMENTS.bolt.c; ctx.setLineDash([3, 3]); ctx.lineWidth = 2;
      circle(e.x, e.y, e.r + 4); ctx.stroke(); ctx.setLineDash([]);
    }
    if (e.st.earth > 0) {
      ctx.strokeStyle = ELEMENTS.earth.c; ctx.lineWidth = 3;
      ctx.beginPath(); ctx.arc(e.x, e.y, e.r + 7, Math.PI * .15, Math.PI * .85); ctx.stroke();
    }
    ctx.fillStyle = '#0008'; ctx.fillRect(e.x - e.r, e.y - e.r - 8, e.r * 2, 3);
    ctx.fillStyle = '#6f6'; ctx.fillRect(e.x - e.r, e.y - e.r - 8, e.r * 2 * Math.max(0, e.hp / e.max), 3);
  }

  for (const p of w.PR) {
    const c = ELEMENTS[p.el].c;
    ctx.globalAlpha = .3; ctx.fillStyle = c; circle(p.x, p.y, 11); ctx.fill(); ctx.globalAlpha = 1;
    circle(p.x, p.y, 6); ctx.fill();
  }

  for (const f of w.FX) {
    const a = f.t / f.life;
    ctx.globalAlpha = a; ctx.strokeStyle = f.c;
    if (f.type === 'ring') { ctx.lineWidth = 4; circle(f.x, f.y, f.r * (1.1 - a * .3)); ctx.stroke(); }
    else { ctx.lineWidth = f.w; ctx.beginPath(); ctx.moveTo(f.x, f.y); ctx.lineTo(f.x2, f.y2); ctx.stroke(); }
    ctx.globalAlpha = 1;
  }

  if (w.mode === 'play') {
    ctx.strokeStyle = '#ffffff22'; ctx.setLineDash([4, 6]);
    ctx.beginPath(); ctx.moveTo(P.x, P.y); ctx.lineTo(w.mouse.x, w.mouse.y); ctx.stroke(); ctx.setLineDash([]);
  }
  ctx.fillStyle = '#b9a8ff'; circle(P.x, P.y, P.r); ctx.fill();
  ctx.strokeStyle = '#fff'; ctx.lineWidth = 2; ctx.stroke();

  ctx.textAlign = 'center';
  for (const t of w.TX) {
    ctx.font = t.big ? 'bold 18px Georgia' : 'bold 13px Georgia';
    ctx.globalAlpha = Math.min(1, t.t * 2); ctx.fillStyle = t.c; ctx.fillText(t.s, t.x, t.y); ctx.globalAlpha = 1;
  }
  ctx.textAlign = 'left';

  // HUD: health, wave, spell slots
  ctx.fillStyle = '#0008'; ctx.fillRect(10, 10, 200, 12);
  ctx.fillStyle = '#e0546a'; ctx.fillRect(10, 10, 200 * Math.max(0, P.hp / maxhp()), 12);
  ctx.fillStyle = '#fff'; ctx.font = '13px Georgia';
  const left = w.spawnLeft + w.E.length;
  ctx.fillText(`Wave ${S.wave}  ·  ${left ? left + ' left' : 'cleared'}  ·  ${S.gold} gold`, 10, 40);

  const shapes = ownedShapes().filter(s => S.loadout[s]);
  const sw = 138, gap = 8, x0 = W / 2 - (shapes.length * (sw + gap) - gap) / 2;
  shapes.forEach((s, i) => {
    const el = S.loadout[s]!, x = x0 + i * (sw + gap), cd = w.cds[s] / (SHAPES[s].cd * cdm());
    ctx.fillStyle = '#000a'; ctx.fillRect(x, H - 40, sw, 30);
    ctx.fillStyle = ELEMENTS[el].c; ctx.globalAlpha = cd > 0 ? .35 : 1;
    ctx.fillRect(x, H - 40, sw * (1 - cd), 4); ctx.globalAlpha = 1;
    ctx.fillStyle = '#fff';
    ctx.fillText(`${SHAPES[s].key}  ${ELEMENTS[el].name} ${SHAPES[s].name}`, x + 8, H - 19);
  });

  if (w.mode === 'dead') {
    ctx.fillStyle = '#000b'; ctx.fillRect(0, 0, W, H);
    ctx.fillStyle = '#fff'; ctx.textAlign = 'center';
    ctx.font = '28px Georgia'; ctx.fillText(`You fell on wave ${w.diedAt}`, W / 2, H / 2);
    ctx.textAlign = 'left';
  }
}
