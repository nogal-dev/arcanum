import type { MId } from './types';
import { ICON_PATHS } from './data/icons';
import { ELEMENTS, FORM_BASE, HELD, ELS, FORM_IDS, def } from './data/magic';
import { ZONES, QUESTS } from './data/world';
import { S, maxHp, charNeed, totalPending, pending, pointsFree, toasts, unlocked, slotInfusion, settings, hudScale } from './state';
import { W, VW, VH } from './world';
import { cooldownOf, spellName } from './spells';
import { questProgress } from './quests';
import { armourOpen } from './combat';

const cv = document.getElementById('c') as HTMLCanvasElement;
const ctx = cv.getContext('2d')!;
const TAU = Math.PI * 2;
const circle = (x: number, y: number, r: number) => { ctx.beginPath(); ctx.arc(x, y, r, 0, TAU); };

const PATHS = new Map<string, Path2D>();
/** Mouse button prompts (Kenney input prompts) for the first two spell slots. */
const MOUSE = ['asset:mouse-left.svg', 'asset:mouse-right.svg'].map(src => { const im = new Image(); im.src = src; return im; });
/** Draw an element or form icon centred on (x, y), s units across. */
export function glyph(id: MId, x: number, y: number, s: number, c: string): void {
  let p = PATHS.get(id);
  if (!p) { p = new Path2D(ICON_PATHS[id]); PATHS.set(id, p); }
  ctx.save(); ctx.translate(x - s / 2, y - s / 2); ctx.scale(s / 512, s / 512); ctx.fillStyle = c; ctx.fill(p); ctx.restore();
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
  ctx.save();
  if (W.shake > 0 && settings.shake) { const m = W.shake * 22; ctx.translate((Math.random() - .5) * m, (Math.random() - .5) * m); }
  ctx.translate(-cx, -cy);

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
    if (sign) { ctx.font = `700 14px ${FB}`; ctx.textAlign = 'center'; ctx.fillStyle = '#000a'; const w = ctx.measureText(sign).width + 14; ctx.fillRect(hx + hw / 2 - w / 2, hy - 34, w, 20); ctx.fillStyle = '#f0e2c0'; ctx.fillText(sign, hx + hw / 2, hy - 19); }
  }
  for (const ex of z.exits) {
    const shut = ex.sealed && W.E.length > 0;
    ctx.fillStyle = shut ? '#55505033' : '#b9a8ff22'; ctx.fillRect(ex.x, ex.y, ex.w, ex.h);
    ctx.strokeStyle = shut ? '#6a6460' : '#b9a8ff'; ctx.lineWidth = 2; ctx.strokeRect(ex.x, ex.y, ex.w, ex.h);
    if (ex.w > ex.h) { ctx.fillStyle = shut ? '#9a948c' : '#e8e2ff'; ctx.font = `14px ${FB}`; ctx.textAlign = 'center'; ctx.fillText(shut ? `${ex.label} · sealed` : ex.label, ex.x + ex.w / 2, ex.y < 50 ? ex.y + ex.h + 18 : ex.y - 8); continue; }
    ctx.fillStyle = '#e8e2ff'; ctx.font = `14px ${FB}`;
    if (ex.x < 50) { ctx.textAlign = 'left'; ctx.fillText(`← ${ex.label}`, ex.x + ex.w + 8, ex.y + ex.h / 2 + 4); }
    else { ctx.textAlign = 'right'; ctx.fillText(`${ex.label} →`, ex.x - 8, ex.y + ex.h / 2 + 4); }
  }
  for (const n of z.npcs) {
    ctx.fillStyle = '#0006'; circle(n.x + 3, n.y + 4, 14); ctx.fill();
    ctx.fillStyle = n.c; circle(n.x, n.y, 14); ctx.fill();
    ctx.fillStyle = '#fff'; ctx.textAlign = 'center'; ctx.font = `700 14px ${FB}`; ctx.fillText(n.name, n.x, n.y - 24);
    ctx.font = `13px ${FB}`; ctx.fillStyle = '#cfc9ef'; ctx.fillText(n.role, n.x, n.y + 30);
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
  for (const r of W.TR) {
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
    glyph(a.form, e.x, e.y, e.r * 1.25, '#ffffffcc');
    let si = 0;
    for (const k in e.st) if (e.st[k as keyof typeof e.st] > 0) { ctx.fillStyle = ELEMENTS[k as keyof typeof ELEMENTS].c; circle(e.x - e.r + si * 8, e.y + e.r + 6, 3); ctx.fill(); si++; }
    // Burning stacks: small embers on the left above the health bar.
    if (e.st.fire > 0) for (let k = 0; k < e.burnStacks; k++) { ctx.fillStyle = ELEMENTS.fire.c; circle(e.x - e.r + 3 + k * 6, e.y - e.r - 15, 2.4); ctx.fill(); }
    // Soak layers: small drops above the health bar; the third means the next water hit crashes.
    if (e.st.water > 0 && e.soak > 0) for (let k = 0; k < e.soak; k++) { ctx.fillStyle = e.soak >= 3 ? '#9fd0ff' : ELEMENTS.water.c; circle(e.x + e.r - 4 - k * 8, e.y - e.r - 15, 3); ctx.fill(); }
    ctx.fillStyle = '#0009'; ctx.fillRect(e.x - e.r, e.y - e.r - 9, e.r * 2, 4);
    ctx.fillStyle = e.tier === 'boss' ? '#ff5d73' : '#7ee07e'; ctx.fillRect(e.x - e.r, e.y - e.r - 9, e.r * 2 * Math.max(0, e.hp / e.max), 4);
    if (e.def.armored) { const open = armourOpen(e); ctx.strokeStyle = open ? '#ffd76a' : '#5a5048'; ctx.lineWidth = 5; ctx.setLineDash(open ? [] : [10, 6]); circle(e.x, e.y, e.r + 6); ctx.stroke(); ctx.setLineDash([]); }
    if (e.tier !== 'normal') { ctx.fillStyle = '#fff'; ctx.textAlign = 'center'; ctx.font = `700 13px ${FB}`; ctx.fillText(`${e.name} · ${e.lvl}`, e.x, e.y - e.r - 14); }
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
  if (P.st.water > 0 && P.soak > 0) for (let k = 0; k < P.soak; k++) { ctx.fillStyle = P.soak >= 3 ? '#9fd0ff' : ELEMENTS.water.c; circle(P.x - 8 + k * 8, P.y - 22, 3); ctx.fill(); }
  for (const k in P.st) if (P.st[k as keyof typeof P.st] > 0) { ctx.fillStyle = ELEMENTS[k as keyof typeof ELEMENTS].c; circle(P.x - 10 + si * 8, P.y + 20, 3); ctx.fill(); si++; }

  ctx.textAlign = 'center';
  for (const t of W.TX) {
    if (!settings.dmgNumbers && /^\d+$/.test(t.s)) continue; ctx.font = t.big ? `700 19px ${FB}` : `700 14px ${FB}`; ctx.globalAlpha = Math.min(1, t.t * 2); ctx.fillStyle = t.c; ctx.fillText(t.s, t.x, t.y); ctx.globalAlpha = 1; }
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
    ctx.globalAlpha = 1; ctx.font = `700 17px ${FB}`; ctx.textAlign = 'center'; ctx.fillText('Gust!', cxs, cys + 78);
  }
  if (W.fade > 0) { ctx.fillStyle = `rgba(5,4,12,${Math.min(1, W.fade)})`; ctx.fillRect(0, 0, VW, VH); }
  hud();
}

// ---------- HUD ----------
export const FT = '"Cinzel", "Trajan Pro", Georgia, serif', FB = '"Alegreya Sans", "Segoe UI", system-ui, sans-serif';
let ax = 0, ay = 0, sc = 1;
/** Draw the next HUD group anchored at screen point (x, y), scaled by the interface size option. */
function anchor(x: number, y: number): void { ax = x; ay = y; sc = hudScale(); ctx.setTransform(1, 0, 0, 1, 0, 0); fit(); ctx.translate(x, y); ctx.scale(sc, sc); }
function button(x: number, y: number, w: number, h: number, act: 'book' | 'char' | 'pause'): void { W.hudBtns.push({ x: ax + x * sc, y: ay + y * sc, w: w * sc, h: h * sc, act }); }
function rrect(x: number, y: number, w: number, h: number, r: number): void { ctx.beginPath(); ctx.roundRect(x, y, w, h, r); }
/** A framed panel: dark glass, a thin outer line, a faint gold inner line and small corner gems. */
function frame(x: number, y: number, w: number, h: number, accent = '#c9a65a'): void {
  ctx.fillStyle = '#0d0b1ce0'; rrect(x, y, w, h, 8); ctx.fill();
  ctx.strokeStyle = '#3a335f'; ctx.lineWidth = 1.5; ctx.stroke();
  ctx.strokeStyle = accent + '55'; ctx.lineWidth = 1; rrect(x + 3.5, y + 3.5, w - 7, h - 7, 5); ctx.stroke();
  ctx.fillStyle = accent;
  for (const [gx, gy] of [[x, y], [x + w, y], [x, y + h], [x + w, y + h]]) { ctx.beginPath(); ctx.moveTo(gx, gy - 4); ctx.lineTo(gx + 4, gy); ctx.lineTo(gx, gy + 4); ctx.lineTo(gx - 4, gy); ctx.fill(); }
}
function meter(x: number, y: number, w: number, h: number, f: number, c: string, c2: string, label = ''): void {
  ctx.fillStyle = '#05040c'; rrect(x, y, w, h, h / 2); ctx.fill();
  const fw = w * Math.max(0, Math.min(1, f));
  if (fw > 1) { const g = ctx.createLinearGradient(0, y, 0, y + h); g.addColorStop(0, c2); g.addColorStop(1, c); ctx.fillStyle = g; rrect(x, y, Math.max(h, fw), h, h / 2); ctx.fill(); ctx.fillStyle = '#ffffff30'; ctx.fillRect(x + h / 2, y + 1, Math.max(0, fw - h), h * .3); }
  ctx.strokeStyle = '#ffffff1a'; ctx.lineWidth = 1; rrect(x, y, w, h, h / 2); ctx.stroke();
  if (label) { ctx.fillStyle = '#fff'; ctx.font = `600 11px ${FB}`; ctx.textAlign = 'center'; ctx.fillText(label, x + w / 2, y + h - 3.5); }
}
function wrap(text: string, maxW: number): string[] {
  const out: string[] = []; let cur = '';
  for (const w of text.split(' ')) { const t = cur ? cur + ' ' + w : w; if (ctx.measureText(t).width > maxW && cur) { out.push(cur); cur = w; } else cur = t; }
  if (cur) out.push(cur);
  return out;
}

function hud(): void {
  const P = W.P, z = ZONES[S.zone];
  W.hudBtns = [];
  // --- health and mana, top left ---
  anchor(0, 0);
  const restH = S.rested > 0 ? 18 : 0;
  frame(12, 12, 270, 74 + restH);
  ctx.fillStyle = '#1b1638'; ctx.beginPath(); ctx.arc(44, 46, 23, 0, TAU); ctx.fill();
  const lf = S.cxp / charNeed(S.lvl);
  ctx.strokeStyle = '#2d2950'; ctx.lineWidth = 4; ctx.beginPath(); ctx.arc(44, 46, 23, 0, TAU); ctx.stroke();
  ctx.strokeStyle = '#c9a7ff'; ctx.beginPath(); ctx.arc(44, 46, 23, -Math.PI / 2, -Math.PI / 2 + TAU * lf); ctx.stroke();
  ctx.fillStyle = '#f1ecff'; ctx.textAlign = 'center'; ctx.font = `700 18px ${FT}`; ctx.fillText(String(S.lvl), 44, 52);
  meter(76, 24, 194, 16, P.hp / maxHp(), '#a3283e', '#ff6b81', `${Math.ceil(P.hp)} / ${maxHp()}`);
  meter(76, 44, 194, 12, P.mana / P.maxMana, '#2c47c9', '#7d9bff', `${Math.floor(P.mana)} / ${P.maxMana}`);
  ctx.textAlign = 'left'; ctx.fillStyle = '#e8e2ff'; ctx.font = `700 12px ${FT}`; ctx.fillText(z.name, 76, 74);
  if (!z.safe) { const w = ctx.measureText(z.name).width; ctx.fillStyle = '#a29dc8'; ctx.font = `12px ${FB}`; ctx.fillText(`level ${z.lvl[0]}–${z.lvl[1]}`, 82 + w, 74); }
  if (S.rested > 0) { const m = Math.floor(S.rested / 60), sec = Math.floor(S.rested % 60); ctx.fillStyle = '#9fe6b8'; ctx.font = `12px ${FB}`; ctx.fillText(`Rested ×2 · ${m}:${String(sec).padStart(2, '0')}${z.safe ? ' · paused in the village' : ''}`, 24, 92); }

  // --- notifications, a column under the health panel ---
  let ny = 100 + restH;
  ctx.font = `13px ${FB}`;
  for (const t of toasts) {
    const lines = wrap(t.text, 290).slice(0, 3), h = 12 + lines.length * 16;
    ctx.globalAlpha = Math.min(1, t.t * 1.5, (7 - t.t) * 4 + .2);
    ctx.fillStyle = '#0d0b1cd8'; rrect(12, ny, 316, h, 6); ctx.fill();
    ctx.fillStyle = t.c; rrect(12, ny, 4, h, 2); ctx.fill();
    ctx.textAlign = 'left'; ctx.fillStyle = t.c;
    lines.forEach((l, i) => ctx.fillText(l, 24, ny + 19 + i * 16));
    if (t.n > 1) { ctx.textAlign = 'right'; ctx.fillStyle = '#fff'; ctx.font = `700 12px ${FB}`; ctx.fillText(`×${t.n}`, 322, ny + 19); ctx.font = `13px ${FB}`; }
    ctx.globalAlpha = 1; ny += h + 6;
  }

  // --- quest card and badges, top right ---
  anchor(VW, 0);
  const q = QUESTS.find(x => S.quests[x.id]?.state === 'active');
  let ry = 12;
  if (q) {
    ctx.font = `13px ${FB}`;
    const lines = wrap(q.desc.split('.')[0] + '.', 236).slice(0, 2), h = 46 + lines.length * 16;
    frame(-272, ry, 260, h);
    ctx.textAlign = 'left'; ctx.fillStyle = '#ffd76a'; ctx.font = `700 13px ${FT}`; ctx.fillText(q.name, -258, ry + 22);
    ctx.textAlign = 'right'; ctx.fillStyle = '#fff'; ctx.font = `700 13px ${FB}`; ctx.fillText(questProgress(q.id), -24, ry + 22);
    ctx.textAlign = 'left'; ctx.fillStyle = '#cfc9ef'; ctx.font = `13px ${FB}`; lines.forEach((l, i) => ctx.fillText(l, -258, ry + 42 + i * 16));
    ry += h + 8;
  }
  const badge = (text: string, act: 'book' | 'char') => {
    ctx.font = `600 13px ${FB}`;
    const w = ctx.measureText(text).width + 38, x = -12 - w, pulse = .55 + .45 * Math.sin(W.time * 4);
    ctx.fillStyle = '#2a2240ee'; rrect(x, ry, w, 26, 13); ctx.fill();
    ctx.strokeStyle = `rgba(255,215,106,${pulse})`; ctx.lineWidth = 1.5; ctx.stroke();
    ctx.fillStyle = '#ffd76a'; ctx.beginPath(); ctx.moveTo(x + 14, ry + 7); ctx.lineTo(x + 20, ry + 13); ctx.lineTo(x + 14, ry + 19); ctx.lineTo(x + 8, ry + 13); ctx.fill();
    ctx.textAlign = 'left'; ctx.fillText(text, x + 26, ry + 17.5);
    button(x, ry, w, 26, act); ry += 32;
  };
  const pend = totalPending(), pts = pointsFree();
  if (pend) {
    // Name what can be upgraded rather than counting choices: at the start Fire and Ball each have one, which reads as one level-up.
    const ids = ([...ELS, ...FORM_IDS] as MId[]).filter(id => pending(id) > 0), names = ids.slice(0, 3).map(id => def(id).name).join(', ');
    badge(`Upgrade ready: ${names}${ids.length > 3 ? ` +${ids.length - 3}` : ''} · T`, 'book');
  }
  if (pts > 0) badge(`${pts} character point${pts > 1 ? 's' : ''} · C`, 'char');

  // --- boss bar, top centre ---
  const boss = W.E.find(e => e.tier === 'boss' && e.hp > 0 && e.aggro);
  if (boss) {
    // Sits just above the spell bar, where your eyes already are, and clear of the corner panels.
    anchor(VW / 2, VH);
    const c = ELEMENTS[boss.def.attacks[0].el].c, by = -172;
    frame(-220, by, 440, 50, c);
    ctx.fillStyle = '#fff'; ctx.textAlign = 'center'; ctx.font = `700 14px ${FT}`; ctx.fillText(boss.name, 0, by + 21);
    meter(-200, by + 29, 400, 11, boss.hp / boss.max, '#8a1f33', '#ff5d73');
    ctx.strokeStyle = '#0d0b1c'; ctx.lineWidth = 2; for (let k = 1; k < 4; k++) { ctx.beginPath(); ctx.moveTo(-200 + k * 100, by + 29); ctx.lineTo(-200 + k * 100, by + 40); ctx.stroke(); }
  }

  // --- zone banner ---
  if (W.banner.t > 0) {
    anchor(VW / 2, 0);
    const t = W.banner.t, a = Math.min(1, (3.2 - t) / .4, t / .8);
    ctx.globalAlpha = Math.max(0, a);
    ctx.fillStyle = '#e8e2ff'; ctx.textAlign = 'center'; ctx.font = `700 34px ${FT}`; ctx.fillText(W.banner.name, 0, 150);
    const w = ctx.measureText(W.banner.name).width / 2 + 24;
    const g = ctx.createLinearGradient(0, 0, 160, 0); g.addColorStop(0, '#c9a65a'); g.addColorStop(1, '#c9a65a00');
    ctx.strokeStyle = '#c9a65a'; ctx.lineWidth = 1.5;
    for (const sgn of [-1, 1]) { ctx.save(); ctx.scale(sgn, 1); ctx.strokeStyle = g; ctx.translate(w, 0); ctx.beginPath(); ctx.moveTo(0, 139); ctx.lineTo(160, 139); ctx.stroke(); ctx.restore(); }
    ctx.fillStyle = '#c9c2ec'; ctx.font = `italic 15px ${FB}`; ctx.fillText(W.banner.sub, 0, 174);
    ctx.globalAlpha = 1;
  }

  // --- spell bar and experience, bottom centre ---
  anchor(VW / 2, VH);
  const SZ = 58, GAP = 10, x0 = -(4 * SZ + 3 * GAP) / 2, y0 = -100;
  frame(x0 - 12, y0 - 10, 4 * SZ + 3 * GAP + 24, SZ + 52);
  let tip = '';
  S.slots.forEach((s, i) => {
    const x = x0 + i * (SZ + GAP), ok = s.el && s.form && unlocked(s.el) && unlocked(s.form);
    const c = ok ? ELEMENTS[s.el!].c : '#3a3666';
    ctx.fillStyle = ok ? c + '22' : '#0006'; rrect(x, y0, SZ, SZ, 9); ctx.fill();
    ctx.strokeStyle = c; ctx.lineWidth = ok ? 2 : 1; ctx.stroke();
    if (ok) {
      const held = HELD.includes(s.form!), on = held && W.chan[i].on;
      const cd = held ? 0 : Math.max(0, Math.min(1, W.cds[i] / cooldownOf(s.el!, s.form!)));
      const low = P.mana < FORM_BASE[s.form!].mana * (held ? .2 : 1);
      ctx.globalAlpha = low ? .35 : 1;
      glyph(s.form!, x + SZ / 2, y0 + SZ / 2, 34, c);
      ctx.globalAlpha = 1;
      if (cd > 0) {
        ctx.save(); rrect(x, y0, SZ, SZ, 9); ctx.clip();
        ctx.fillStyle = '#05040cb8'; ctx.beginPath(); ctx.moveTo(x + SZ / 2, y0 + SZ / 2);
        ctx.arc(x + SZ / 2, y0 + SZ / 2, SZ, -Math.PI / 2, -Math.PI / 2 + TAU * cd); ctx.closePath(); ctx.fill(); ctx.restore();
      }
      if (on) { ctx.strokeStyle = '#fff'; ctx.lineWidth = 2; ctx.globalAlpha = .5 + .5 * Math.sin(W.time * 10); rrect(x - 3, y0 - 3, SZ + 6, SZ + 6, 11); ctx.stroke(); ctx.globalAlpha = 1; }
      const inf = slotInfusion(i);
      if (inf) { const ic = ELEMENTS[inf.inf].c; ctx.fillStyle = ic; ctx.strokeStyle = '#0d0b1c'; ctx.lineWidth = 2; ctx.beginPath(); ctx.moveTo(x + SZ - 9, y0 + 2); ctx.lineTo(x + SZ - 2, y0 + 9); ctx.lineTo(x + SZ - 9, y0 + 16); ctx.lineTo(x + SZ - 16, y0 + 9); ctx.closePath(); ctx.stroke(); ctx.fill(); }
      if (held) { ctx.fillStyle = '#ffffffaa'; ctx.font = `600 9px ${FB}`; ctx.textAlign = 'right'; ctx.fillText('HOLD', x + SZ - 5, y0 + SZ - 5); }
      if (W.mouse.x >= ax + x * sc && W.mouse.x <= ax + (x + SZ) * sc && W.mouse.y >= ay + y0 * sc && W.mouse.y <= ay + (y0 + SZ) * sc)
        tip = `${spellName(s.el!, s.form!)}${inf ? ` · infused with ${ELEMENTS[inf.inf].name}` : ''} · ${held ? `${FORM_BASE[s.form!].mana} mana/s` : `${Math.round(FORM_BASE[s.form!].mana)} mana`}`;
    } else { ctx.fillStyle = '#5b5689'; ctx.font = `20px ${FT}`; ctx.textAlign = 'center'; ctx.fillText('+', x + SZ / 2, y0 + SZ / 2 + 7); }
    // key label
    if (i < 2 && MOUSE[i].complete && MOUSE[i].naturalWidth) { ctx.fillStyle = '#0d0b1c'; rrect(x + 3, y0 + 3, 18, 18, 4); ctx.fill(); ctx.drawImage(MOUSE[i], x + 2, y0 + 2, 20, 20); }
    else {
      const key = ['LMB', 'RMB', '3', '4'][i];
      ctx.font = `700 11px ${FB}`; const kw = ctx.measureText(key).width + 8;
      ctx.fillStyle = '#0d0b1c'; rrect(x + 3, y0 + 3, kw, 15, 4); ctx.fill(); ctx.fillStyle = '#cfc9ef'; ctx.textAlign = 'left'; ctx.fillText(key, x + 7, y0 + 14.5);
    }
  });
  // experience
  const bw = 4 * SZ + 3 * GAP;
  meter(x0, y0 + SZ + 12, bw, 6, lf, '#7d55d8', '#c9a7ff');
  ctx.fillStyle = '#a29dc8'; ctx.font = `11px ${FB}`; ctx.textAlign = 'center'; ctx.fillText(`Level ${S.lvl} · ${S.cxp} / ${charNeed(S.lvl)} experience`, 0, y0 + SZ + 32);
  if (tip) {
    ctx.font = `13px ${FB}`; const w = ctx.measureText(tip).width + 20;
    const ty = boss ? y0 - 112 : y0 - 40;
    ctx.fillStyle = '#0d0b1cf0'; rrect(-w / 2, ty, w, 26, 6); ctx.fill(); ctx.strokeStyle = '#3a335f'; ctx.lineWidth = 1; ctx.stroke();
    ctx.fillStyle = '#ecebf7'; ctx.fillText(tip, 0, ty + 18);
  }
  // menu button, bottom right
  anchor(VW, VH);
  ctx.fillStyle = '#0d0b1cd0'; rrect(-74, -40, 62, 28, 7); ctx.fill(); ctx.strokeStyle = '#3a335f'; ctx.lineWidth = 1.5; ctx.stroke();
  ctx.fillStyle = '#cfc9ef'; ctx.font = `600 12px ${FB}`; ctx.textAlign = 'center'; ctx.fillText('Menu', -43, -21.5);
  button(-74, -40, 62, 28, 'pause');

  // --- death ---
  ctx.setTransform(1, 0, 0, 1, 0, 0); fit();
  if (W.mode === 'dead') {
    const g = ctx.createRadialGradient(VW / 2, VH / 2, 80, VW / 2, VH / 2, 620); g.addColorStop(0, '#12060ccc'); g.addColorStop(1, '#3a0712f0');
    ctx.fillStyle = g; ctx.fillRect(0, 0, VW, VH);
    ctx.fillStyle = '#ffd9df'; ctx.textAlign = 'center'; ctx.font = `700 44px ${FT}`; ctx.fillText('You fall', VW / 2, VH / 2 - 10);
    ctx.fillStyle = '#d8b9c2'; ctx.font = `italic 17px ${FB}`; ctx.fillText('Everything you learned stays with you.', VW / 2, VH / 2 + 24);
    meter(VW / 2 - 100, VH / 2 + 50, 200, 4, 1 - W.deadT / 2.2, '#8a1f33', '#ff8fa0');
  }
}
