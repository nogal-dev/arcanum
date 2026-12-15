import type { Form } from './types';
import { ELEMENTS, FORM_BASE, HELD } from './data/magic';
import { ZONES, QUESTS } from './data/world';
import { S, maxHp, charNeed, totalPending, pointsFree, toasts, unlocked, slotInfusion } from './state';
import { W, VW, VH } from './world';
import { cooldownOf, spellName } from './spells';
import { questProgress } from './quests';
import { armourOpen } from './combat';

const cv = document.getElementById('c') as HTMLCanvasElement;
const ctx = cv.getContext('2d')!;
const TAU = Math.PI * 2;
const circle = (x: number, y: number, r: number) => { ctx.beginPath(); ctx.arc(x, y, r, 0, TAU); };

/** A small glyph for a form, drawn at (x, y). */
function glyph(form: Form, x: number, y: number, s: number, c: string): void {
  ctx.strokeStyle = c; ctx.fillStyle = c; ctx.lineWidth = 2;
  ctx.beginPath();
  if (form === 'ball') { circle(x, y, s * .45); ctx.fill(); }
  else if (form === 'nova') { circle(x, y, s * .6); ctx.stroke(); }
  else if (form === 'lance') { ctx.moveTo(x - s * .6, y + s * .6); ctx.lineTo(x + s * .6, y - s * .6); ctx.stroke(); }
  else if (form === 'chain') { ctx.moveTo(x - s * .7, y + s * .4); ctx.lineTo(x - s * .25, y - s * .4); ctx.lineTo(x + s * .25, y + s * .4); ctx.lineTo(x + s * .7, y - s * .4); ctx.stroke(); }
  else if (form === 'rune') { ctx.moveTo(x, y - s * .6); ctx.lineTo(x + s * .5, y); ctx.lineTo(x, y + s * .6); ctx.lineTo(x - s * .5, y); ctx.closePath(); ctx.stroke(); }
  else if (form === 'channel') { ctx.moveTo(x - s * .7, y); ctx.lineTo(x + s * .7, y); ctx.lineWidth = 4; ctx.stroke(); }
  else if (form === 'beam') { ctx.moveTo(x - s * .7, y + s * .3); ctx.lineTo(x + s * .7, y - s * .3); ctx.lineWidth = 5; ctx.stroke(); }
  else if (form === 'orbit') { circle(x, y, s * .55); ctx.stroke(); ctx.beginPath(); circle(x + s * .55, y, s * .2); ctx.fill(); }
  else if (form === 'aura') { ctx.globalAlpha = .4; circle(x, y, s * .7); ctx.fill(); ctx.globalAlpha = 1; circle(x, y, s * .7); ctx.stroke(); }
  else { ctx.arc(x, y + s * .5, s * .7, Math.PI * 1.2, Math.PI * 1.8); ctx.stroke(); }
}

/** Match the canvas to its on-screen size and pixel density, so it stays sharp. The game still draws in 960x600 units. */
function fit(): void {
  const dpr = window.devicePixelRatio || 1, w = Math.round(cv.clientWidth * dpr), h = Math.round(w * VH / VW);
  if (w > 0 && (cv.width !== w || cv.height !== h)) { cv.width = w; cv.height = h; }
  ctx.setTransform(cv.width / VW, 0, 0, cv.height / VH, 0, 0);
}

export function draw(): void {
  fit();
  const z = ZONES[S.zone], P = W.P, cx = W.cam.x, cy = W.cam.y;
  ctx.fillStyle = '#0b0a16'; ctx.fillRect(0, 0, VW, VH);
  ctx.save(); ctx.translate(-cx, -cy);

  // ground with a fixed speckle pattern
  ctx.fillStyle = z.ground; ctx.fillRect(0, 0, z.w, z.h);
  ctx.fillStyle = z.speck;
  for (let gx = Math.floor(cx / 48) * 48; gx < cx + VW + 48; gx += 48) for (let gy = Math.floor(cy / 48) * 48; gy < cy + VH + 48; gy += 48) {
    const h = Math.sin(gx * 12.9898 + gy * 78.233) * 43758.5453, f = h - Math.floor(h);
    if (f < .35) ctx.fillRect(gx + f * 40, gy + (f * 97 % 1) * 40, 3, 3);
  }
  // village: paths, plaza and fountain, fields and fences
  ctx.lineCap = 'round'; ctx.lineJoin = 'round';
  for (const path of z.paths || []) {
    ctx.strokeStyle = '#3a3426'; ctx.lineWidth = 40; ctx.beginPath(); path.forEach(([x, y], i) => i ? ctx.lineTo(x, y) : ctx.moveTo(x, y)); ctx.stroke();
    ctx.strokeStyle = '#4a4230'; ctx.lineWidth = 30; ctx.stroke();
  }
  ctx.lineCap = 'butt';
  if (z.fountain) {
    const [fx, fy] = z.fountain;
    ctx.fillStyle = '#4a4230'; circle(fx, fy, 150); ctx.fill();
    ctx.strokeStyle = '#5a5240'; ctx.lineWidth = 2; for (let r = 40; r < 150; r += 22) { circle(fx, fy, r); ctx.stroke(); }
    ctx.fillStyle = '#8a8a90'; circle(fx, fy, 42); ctx.fill();
    ctx.fillStyle = '#3b6fb8'; circle(fx, fy, 34); ctx.fill();
    ctx.fillStyle = '#9fd0ff'; circle(fx, fy, 6 + Math.sin(W.time * 3) * 2); ctx.fill();
  }
  for (const [fx, fy, fw, fh] of z.fences || []) {
    ctx.fillStyle = '#2e3a20'; ctx.fillRect(fx, fy, fw, fh);
    ctx.strokeStyle = '#4b5a2a'; ctx.lineWidth = 3; for (let y = fy + 14; y < fy + fh; y += 18) { ctx.beginPath(); ctx.moveTo(fx + 10, y); ctx.lineTo(fx + fw - 10, y); ctx.stroke(); }
    ctx.strokeStyle = '#8a6a44'; ctx.lineWidth = 4; ctx.strokeRect(fx, fy, fw, fh);
    ctx.fillStyle = '#8a6a44'; for (let x = fx; x <= fx + fw; x += 30) { ctx.fillRect(x - 3, fy - 4, 6, 8); ctx.fillRect(x - 3, fy + fh - 4, 6, 8); }
  }
  for (const [rx, ry, rr] of z.rocks) {
    if (rx < cx - 60 || rx > cx + VW + 60 || ry < cy - 60 || ry > cy + VH + 60) continue;
    ctx.fillStyle = '#00000055'; circle(rx + 5, ry + 6, rr); ctx.fill();
    if (z.safe) { ctx.fillStyle = '#2f5a38'; circle(rx, ry, rr); ctx.fill(); ctx.fillStyle = '#3c7046'; circle(rx - rr * .25, ry - rr * .25, rr * .6); ctx.fill(); }
    else { ctx.fillStyle = z.speck; circle(rx, ry, rr); ctx.fill(); }
  }
  for (const [px, py, pw, ph] of z.platforms || []) {
    ctx.fillStyle = '#00000066'; ctx.fillRect(px + 6, py + 8, pw, ph);
    ctx.fillStyle = '#3a4a58'; ctx.fillRect(px, py, pw, ph); ctx.strokeStyle = '#6a8aa0'; ctx.lineWidth = 2; ctx.strokeRect(px, py, pw, ph);
  }
  for (const [qx, qy, qr] of z.pits || []) {
    const g = ctx.createRadialGradient(qx, qy, qr * .2, qx, qy, qr); g.addColorStop(0, '#000'); g.addColorStop(.8, '#05060c'); g.addColorStop(1, '#2a3048');
    ctx.fillStyle = g; circle(qx, qy, qr); ctx.fill();
  }
  if (z.hazard === 'tide' && W.tide.phase > 8.5) {
    // The water rises over everything that is not a platform.
    ctx.globalAlpha = W.tide.high ? .35 : (W.tide.phase - 8.5) / 1.5 * .2; ctx.fillStyle = '#2a6ab8'; ctx.fillRect(0, 0, z.w, z.h); ctx.globalAlpha = 1;
    for (const [px, py, pw, ph] of z.platforms || []) { ctx.fillStyle = '#3a4a58'; ctx.fillRect(px, py, pw, ph); ctx.strokeStyle = '#9fc8e8'; ctx.lineWidth = 2; ctx.strokeRect(px, py, pw, ph); }
  }
  for (const [hx, hy, hw, hh, roof, sign] of z.houses || []) {
    ctx.fillStyle = '#00000066'; ctx.fillRect(hx + 8, hy + 10, hw, hh);
    ctx.fillStyle = '#6b5a44'; ctx.fillRect(hx, hy + hh * .45, hw, hh * .55);
    ctx.fillStyle = '#3a2c20'; ctx.fillRect(hx + hw / 2 - 12, hy + hh - 30, 24, 30);
    ctx.fillStyle = '#e8c870aa'; ctx.fillRect(hx + 16, hy + hh * .6, 18, 14); ctx.fillRect(hx + hw - 34, hy + hh * .6, 18, 14);
    ctx.fillStyle = roof; ctx.beginPath(); ctx.moveTo(hx - 10, hy + hh * .5); ctx.lineTo(hx + hw / 2, hy - 6); ctx.lineTo(hx + hw + 10, hy + hh * .5); ctx.closePath(); ctx.fill();
    ctx.strokeStyle = '#00000044'; ctx.lineWidth = 2; ctx.stroke();
    if (sign) { ctx.font = 'bold 13px Georgia'; ctx.textAlign = 'center'; ctx.fillStyle = '#000a'; const w = ctx.measureText(sign).width + 14; ctx.fillRect(hx + hw / 2 - w / 2, hy - 34, w, 20); ctx.fillStyle = '#f0e2c0'; ctx.fillText(sign, hx + hw / 2, hy - 19); }
  }
  for (const ex of z.exits) {
    const shut = ex.sealed && W.E.length > 0;
    ctx.fillStyle = shut ? '#55505033' : '#b9a8ff22'; ctx.fillRect(ex.x, ex.y, ex.w, ex.h);
    ctx.strokeStyle = shut ? '#6a6460' : '#b9a8ff'; ctx.lineWidth = 2; ctx.strokeRect(ex.x, ex.y, ex.w, ex.h);
    if (ex.w > ex.h) { ctx.fillStyle = shut ? '#9a948c' : '#e8e2ff'; ctx.font = '13px Georgia'; ctx.textAlign = 'center'; ctx.fillText(shut ? `${ex.label} · sealed` : ex.label, ex.x + ex.w / 2, ex.y < 50 ? ex.y + ex.h + 18 : ex.y - 8); continue; }
    ctx.fillStyle = '#e8e2ff'; ctx.font = '13px Georgia';
    if (ex.x < 50) { ctx.textAlign = 'left'; ctx.fillText(`← ${ex.label}`, ex.x + ex.w + 8, ex.y + ex.h / 2 + 4); }
    else { ctx.textAlign = 'right'; ctx.fillText(`${ex.label} →`, ex.x - 8, ex.y + ex.h / 2 + 4); }
  }
  for (const n of z.npcs) {
    ctx.fillStyle = '#0006'; circle(n.x + 3, n.y + 4, 14); ctx.fill();
    ctx.fillStyle = n.c; circle(n.x, n.y, 14); ctx.fill();
    ctx.fillStyle = '#fff'; ctx.textAlign = 'center'; ctx.font = 'bold 13px Georgia'; ctx.fillText(n.name, n.x, n.y - 24);
    ctx.font = '12px Georgia'; ctx.fillStyle = '#cfc9ef'; ctx.fillText(n.role, n.x, n.y + 30);
    if (W.talkTo === n.id) { ctx.fillStyle = '#ffd76a'; ctx.fillText('Press E to talk', n.x, n.y + 46); }
  }

  // warnings for enemy attacks
  for (const t of W.TE) {
    const c = ELEMENTS[t.el].c, p = 1 - t.t / t.total;
    ctx.globalAlpha = .18 + .25 * p; ctx.fillStyle = c; ctx.strokeStyle = c;
    if (t.kind === 'line') { ctx.lineWidth = t.w * 2; ctx.lineCap = 'round'; ctx.beginPath(); ctx.moveTo(t.x, t.y); ctx.lineTo(t.x2, t.y2); ctx.stroke(); ctx.lineCap = 'butt'; }
    else if (t.kind === 'ring') { circle(t.x, t.y, t.r); ctx.fill(); }
    else { ctx.lineWidth = 2; ctx.setLineDash([5, 6]); circle(t.x, t.y, t.r); ctx.stroke(); ctx.setLineDash([]); }
    ctx.globalAlpha = 1;
  }
  for (const r of W.RU) {
    const c = ELEMENTS[r.el].c;
    ctx.strokeStyle = c; ctx.lineWidth = 2; ctx.setLineDash(r.trap ? [3, 7] : [7, 5]); circle(r.x, r.y, r.r); ctx.stroke(); ctx.setLineDash([]);
    ctx.globalAlpha = r.team === 'enemy' ? .25 : .15; ctx.fillStyle = c; circle(r.x, r.y, r.r); ctx.fill(); ctx.globalAlpha = 1;
  }
  for (const s of W.SU) {
    const c = ELEMENTS[s.el].c;
    if (s.kind === 'tornado') { ctx.strokeStyle = c; ctx.lineWidth = 2; for (let i = 0; i < 3; i++) { circle(s.x, s.y, 16 + i * 14 + (W.time * 40 % 14)); ctx.stroke(); } }
    else { ctx.fillStyle = c; circle(s.x, s.y, 9); ctx.fill(); ctx.fillStyle = '#2d5a2c'; ctx.fillRect(s.x - 2, s.y + 6, 4, 10); }
  }

  for (const e of W.E) {
    if (e.x < cx - 80 || e.x > cx + VW + 80 || e.y < cy - 80 || e.y > cy + VH + 80) continue;
    const a = e.def.attacks[e.atkIdx % e.def.attacks.length], ec = ELEMENTS[a.el].c;
    ctx.fillStyle = '#0006'; circle(e.x + 3, e.y + 4, e.r); ctx.fill();
    ctx.fillStyle = e.frozen > 0 ? '#bfe9ff' : e.stun > 0 ? '#9a94b8' : e.def.c; circle(e.x, e.y, e.r); ctx.fill();
    ctx.strokeStyle = ec; ctx.lineWidth = e.tier === 'normal' ? 2 : 4; ctx.stroke();
    glyph(a.form, e.x, e.y, e.r * .8, '#ffffffcc');
    let si = 0;
    for (const k in e.st) if (e.st[k as keyof typeof e.st] > 0) { ctx.fillStyle = ELEMENTS[k as keyof typeof ELEMENTS].c; circle(e.x - e.r + si * 8, e.y + e.r + 6, 3); ctx.fill(); si++; }
    ctx.fillStyle = '#0009'; ctx.fillRect(e.x - e.r, e.y - e.r - 9, e.r * 2, 4);
    ctx.fillStyle = e.tier === 'boss' ? '#ff5d73' : '#7ee07e'; ctx.fillRect(e.x - e.r, e.y - e.r - 9, e.r * 2 * Math.max(0, e.hp / e.max), 4);
    if (e.def.armored) { const open = armourOpen(e); ctx.strokeStyle = open ? '#ffd76a' : '#5a5048'; ctx.lineWidth = 5; ctx.setLineDash(open ? [] : [10, 6]); circle(e.x, e.y, e.r + 6); ctx.stroke(); ctx.setLineDash([]); }
    if (e.tier !== 'normal') { ctx.fillStyle = '#fff'; ctx.textAlign = 'center'; ctx.font = 'bold 12px Georgia'; ctx.fillText(`${e.name} · ${e.lvl}`, e.x, e.y - e.r - 14); }
  }

  for (const w of W.WV) {
    const width = w.w * (w.grow ? 1 + w.dist / 300 : 1), px = -w.dy, py = w.dx;
    ctx.strokeStyle = ELEMENTS[w.el].c; ctx.lineWidth = 6; ctx.globalAlpha = .85;
    ctx.beginPath(); ctx.moveTo(w.x + px * width, w.y + py * width);
    ctx.quadraticCurveTo(w.x + w.dx * 18, w.y + w.dy * 18, w.x - px * width, w.y - py * width); ctx.stroke(); ctx.globalAlpha = 1;
  }
  for (const o of W.EO) { const c = ELEMENTS[o.el].c; ctx.globalAlpha = .35; ctx.fillStyle = c; circle(o.x, o.y, 16); ctx.fill(); ctx.globalAlpha = 1; circle(o.x, o.y, 9); ctx.fill(); }
  for (const p of W.PR) {
    const c = ELEMENTS[p.el].c;
    ctx.globalAlpha = .3; ctx.fillStyle = c; circle(p.x, p.y, p.r + 5); ctx.fill(); ctx.globalAlpha = 1;
    circle(p.x, p.y, p.r); ctx.fill();
  }
  for (const f of W.FX) {
    const a = f.t / f.life; ctx.globalAlpha = a; ctx.strokeStyle = f.c;
    if (f.type === 'ring') { ctx.lineWidth = 4; circle(f.x, f.y, f.r * (1.1 - a * .3)); ctx.stroke(); }
    else { ctx.lineWidth = f.w; ctx.lineCap = 'round'; ctx.beginPath(); ctx.moveTo(f.x, f.y); ctx.lineTo(f.x2, f.y2); ctx.stroke(); ctx.lineCap = 'butt'; }
    ctx.globalAlpha = 1;
  }

  if (W.aura.r > 0) { const c = ELEMENTS[W.aura.el].c; ctx.globalAlpha = .12 + .05 * Math.sin(W.time * 8); ctx.fillStyle = c; circle(P.x, P.y, W.aura.r); ctx.fill(); ctx.globalAlpha = .6; ctx.strokeStyle = c; ctx.lineWidth = 2; circle(P.x, P.y, W.aura.r); ctx.stroke(); ctx.globalAlpha = 1; }
  for (const o of W.orbs) { const c = ELEMENTS[o.el].c; ctx.globalAlpha = .3; ctx.fillStyle = c; circle(o.x, o.y, o.r + 5); ctx.fill(); ctx.globalAlpha = 1; circle(o.x, o.y, o.r); ctx.fill(); }
  // the player
  ctx.fillStyle = '#0006'; circle(P.x + 3, P.y + 4, P.r); ctx.fill();
  ctx.globalAlpha = P.iframes > 0 ? .5 : 1;
  ctx.fillStyle = '#b9a8ff'; circle(P.x, P.y, P.r); ctx.fill(); ctx.strokeStyle = '#fff'; ctx.lineWidth = 2; ctx.stroke();
  ctx.globalAlpha = 1;
  let si = 0;
  for (const k in P.st) if (P.st[k as keyof typeof P.st] > 0) { ctx.fillStyle = ELEMENTS[k as keyof typeof ELEMENTS].c; circle(P.x - 10 + si * 8, P.y + 20, 3); ctx.fill(); si++; }

  ctx.textAlign = 'center';
  for (const t of W.TX) { ctx.font = t.big ? 'bold 18px Georgia' : 'bold 13px Georgia'; ctx.globalAlpha = Math.min(1, t.t * 2); ctx.fillStyle = t.c; ctx.fillText(t.s, t.x, t.y); ctx.globalAlpha = 1; }
  ctx.restore();
  if (z.dark) {
    // Dungeons are dark: only the area around you is lit.
    const sx = P.x - cx, sy = P.y - cy, g = ctx.createRadialGradient(sx, sy, 160, sx, sy, 520);
    g.addColorStop(0, '#00000000'); g.addColorStop(1, '#000000d0');
    ctx.fillStyle = g; ctx.fillRect(0, 0, VW, VH);
  }
  if (z.hazard === 'gust' && W.gust.warn > 0) {
    // A gust is coming: show which way it will blow.
    const cxs = VW / 2, cys = 120, dx = W.gust.dx, dy = W.gust.dy;
    ctx.strokeStyle = '#dfe9ee'; ctx.fillStyle = '#dfe9ee'; ctx.lineWidth = 5; ctx.globalAlpha = .6 + .4 * Math.sin(W.time * 12);
    ctx.beginPath(); ctx.moveTo(cxs - dx * 50, cys - dy * 50); ctx.lineTo(cxs + dx * 50, cys + dy * 50); ctx.stroke();
    ctx.beginPath(); ctx.moveTo(cxs + dx * 62, cys + dy * 62); ctx.lineTo(cxs + dx * 40 - dy * 14, cys + dy * 40 + dx * 14); ctx.lineTo(cxs + dx * 40 + dy * 14, cys + dy * 40 - dx * 14); ctx.fill();
    ctx.globalAlpha = 1; ctx.font = 'bold 16px Georgia'; ctx.textAlign = 'center'; ctx.fillText('Gust!', cxs, cys + 78);
  }
  hud();
}

function bar(x: number, y: number, w: number, h: number, f: number, c: string, label: string): void {
  ctx.fillStyle = '#000a'; ctx.fillRect(x, y, w, h);
  ctx.fillStyle = c; ctx.fillRect(x, y, w * Math.max(0, Math.min(1, f)), h);
  ctx.fillStyle = '#fff'; ctx.font = '11px Georgia'; ctx.textAlign = 'left'; ctx.fillText(label, x + 6, y + h - 3);
}

function hud(): void {
  const P = W.P, z = ZONES[S.zone];
  bar(12, 12, 220, 15, P.hp / maxHp(), '#d9485f', `${Math.ceil(P.hp)} / ${maxHp()} health`);
  bar(12, 30, 220, 12, P.mana / P.maxMana, '#5a7dff', `${Math.floor(P.mana)} / ${P.maxMana} mana`);
  ctx.fillStyle = '#ecebf7'; ctx.font = 'bold 14px Georgia'; ctx.textAlign = 'left';
  ctx.fillText(`${z.name}${z.safe ? '' : `  ·  level ${z.lvl[0]}–${z.lvl[1]}`}`, 12, 62);
  if (S.rested > 0) { const m = Math.floor(S.rested / 60), s = Math.floor(S.rested % 60); ctx.fillStyle = '#9fe6b8'; ctx.font = '13px Georgia'; ctx.fillText(`Rested: double mastery and experience · ${m}:${String(s).padStart(2, '0')}${z.safe ? ' (paused in the village)' : ''}`, 12, 82); }

  // quest tracker
  const q = QUESTS.find(x => S.quests[x.id]?.state === 'active');
  ctx.textAlign = 'right'; ctx.font = '13px Georgia';
  if (q) { ctx.fillStyle = '#ffd76a'; ctx.fillText(q.name, VW - 12, 22); ctx.fillStyle = '#cfc9ef'; ctx.fillText(`${q.desc.split('.')[0]}. ${questProgress(q.id)}`, VW - 12, 40); }
  const pend = totalPending(), pts = pointsFree();
  let hy = q ? 60 : 22;
  if (pend) { ctx.fillStyle = '#ffd76a'; ctx.fillText(`${pend} mastery choice${pend > 1 ? 's' : ''} waiting · T`, VW - 12, hy); hy += 18; }
  if (pts > 0) { ctx.fillStyle = '#ffd76a'; ctx.fillText(`${pts} character point${pts > 1 ? 's' : ''} · C`, VW - 12, hy); }

  // spell slots
  const sw = 150, gap = 8, x0 = VW / 2 - (4 * sw + 3 * gap) / 2, y0 = VH - 62;
  S.slots.forEach((s, i) => {
    const x = x0 + i * (sw + gap), ok = s.el && s.form && unlocked(s.el) && unlocked(s.form);
    ctx.fillStyle = '#000b'; ctx.fillRect(x, y0, sw, 36);
    const key = ['LMB / 1', 'RMB / 2', '3', '4'][i];
    ctx.fillStyle = '#8f8cae'; ctx.font = '10px Georgia'; ctx.textAlign = 'left'; ctx.fillText(key, x + 6, y0 + 12);
    if (ok) {
      const c = ELEMENTS[s.el!].c, cd = W.cds[i] / cooldownOf(s.el!, s.form!);
      glyph(s.form!, x + 16, y0 + 25, 12, c);
      const inf = slotInfusion(i);
      ctx.fillStyle = '#fff'; ctx.font = '13px Georgia'; ctx.fillText(spellName(s.el!, s.form!), x + 30, y0 + 29);
      if (inf) { ctx.fillStyle = ELEMENTS[inf.inf].c; circle(x + sw - 10, y0 + 24, 5); ctx.fill(); }
      ctx.fillStyle = '#ffffff99'; ctx.font = '10px Georgia'; ctx.textAlign = 'right'; ctx.fillText(HELD.includes(s.form!) ? `hold · ${FORM_BASE[s.form!].mana} mana/s` : `${Math.round(FORM_BASE[s.form!].mana)} mana`, x + sw - 6, y0 + 12);
      ctx.fillStyle = c; ctx.globalAlpha = cd > 0 ? .4 : 1; ctx.fillRect(x, y0 + 33, sw * (1 - cd), 3); ctx.globalAlpha = 1;
    } else { ctx.fillStyle = '#5b5689'; ctx.font = '12px Georgia'; ctx.fillText('Empty, set in T', x + 30, y0 + 28); }
  });
  // experience
  bar(x0, VH - 20, 4 * sw + 3 * gap, 10, S.cxp / charNeed(S.lvl), '#c9a7ff', `Level ${S.lvl}`);

  // toasts
  ctx.textAlign = 'center'; ctx.font = '14px Georgia';
  toasts.forEach((t, i) => {
    const y = 96 + i * 26;
    ctx.globalAlpha = Math.min(1, t.t);
    const w = ctx.measureText(t.text).width + 24;
    ctx.fillStyle = '#0b0a18dd'; ctx.fillRect(VW / 2 - w / 2, y - 17, w, 24);
    ctx.fillStyle = t.c; ctx.fillText(t.text, VW / 2, y);
    ctx.globalAlpha = 1;
  });

  if (W.mode === 'dead') {
    ctx.fillStyle = '#000b'; ctx.fillRect(0, 0, VW, VH);
    ctx.fillStyle = '#fff'; ctx.textAlign = 'center'; ctx.font = '30px Georgia'; ctx.fillText('You fall.', VW / 2, VH / 2);
    ctx.font = '15px Georgia'; ctx.fillText('Everything you learned stays with you.', VW / 2, VH / 2 + 28);
  }
}
