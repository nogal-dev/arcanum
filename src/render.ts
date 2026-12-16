import type { MId, El } from './types';
import { ICON_PATHS } from './data/icons';
import { ELEMENTS, FORM_BASE, HELD, CC_KINDS, CC_EL, CC_NAME, CONTROL } from './data/magic';
import { ZONES, QUESTS } from './data/world';
import { TROUBLES, KINDS } from './data/troubles';
import { ruined, aftermathLeft } from './troubles';
import { S, ROBES, maxHp, charNeed, totalPending, pointsFree, toasts, flights, FLIGHT, unlocked, slotInfusion, settings, hudScale, zoneLevels } from './state';
import { W, VW, VH, setViewWidth, ZOOM } from './world';
import { cooldownOf, spellName } from './spells';
import { questProgress, questsReady, giverName } from './quests';
import { armourOpen } from './combat';

const cv = document.getElementById('c') as HTMLCanvasElement;
const ctx = cv.getContext('2d')!;
const TAU = Math.PI * 2;
const circle = (x: number, y: number, r: number) => { ctx.beginPath(); ctx.arc(x, y, r, 0, TAU); };

const PATHS = new Map<string, Path2D>();
const ART = new Map<string, HTMLImageElement>();
/** Pictures that could not be found (index.html opened without its maps/ folder beside it). */
const ART_FAILED = new WeakSet<HTMLImageElement>();
/** Zone pictures are big, so only the last few used are kept: the zone you are in and the ones next to it. */
function artImage(src: string): HTMLImageElement {
  let im = ART.get(src);
  if (im) { ART.delete(src); ART.set(src, im); return im; }
  im = new Image(); im.decoding = 'async'; ART.set(src, im);
  const me = im; im.onerror = () => ART_FAILED.add(me);
  im.src = src;
  // decode ahead, so the first frame that draws it does not stall
  im.decode().catch(() => { /* drawn when it can */ });
  while (ART.size > 7) ART.delete(ART.keys().next().value!);
  return im;
}
/** Start loading a zone's picture and the pictures of every zone its exits lead to, so walking through is seamless. */
export function preloadAround(id: string): void {
  const z = ZONES[id]; if (!z) return;
  const ids = [id, ...z.exits.map(e => e.to).filter(t => t && ZONES[t])];
  for (const t of [...new Set(ids)].reverse()) { const a = ZONES[t].art; if (a) artImage(a); }
  if (z.art) artImage(z.art);
}
const artReady = (im: HTMLImageElement): boolean => im.complete && im.naturalWidth > 0;
const trail: [number, number][] = [];
// ---------- people: sprites rendered from the Dungeon Cartographer (tools: see README), seen from above, facing up ----------
export const PERSON_SRC: Record<string, string> = {
  tobin: 'asset:person-tobin.png', maren: 'asset:person-maren.png', ysolde: 'asset:person-ysolde.png', pell: 'asset:person-pell.png',
  harl: 'asset:person-harl.png', bram: 'asset:person-bram.png',
  'mage-purple': 'asset:person-mage-purple.png', 'mage-blue': 'asset:person-mage-blue.png', 'mage-red': 'asset:person-mage-red.png', 'mage-green': 'asset:person-mage-green.png', 'mage-teal': 'asset:person-mage-teal.png', 'mage-black': 'asset:person-mage-black.png', 'mage-white': 'asset:person-mage-white.png', 'mage-gold': 'asset:person-mage-gold.png',
  'mage-elf-purple': 'asset:person-mage-elf-purple.png', 'mage-elf-blue': 'asset:person-mage-elf-blue.png', 'mage-elf-red': 'asset:person-mage-elf-red.png', 'mage-elf-green': 'asset:person-mage-elf-green.png', 'mage-elf-teal': 'asset:person-mage-elf-teal.png', 'mage-elf-black': 'asset:person-mage-elf-black.png', 'mage-elf-white': 'asset:person-mage-elf-white.png', 'mage-elf-gold': 'asset:person-mage-elf-gold.png',
  'mage-dwarf-purple': 'asset:person-mage-dwarf-purple.png', 'mage-dwarf-blue': 'asset:person-mage-dwarf-blue.png', 'mage-dwarf-red': 'asset:person-mage-dwarf-red.png', 'mage-dwarf-green': 'asset:person-mage-dwarf-green.png', 'mage-dwarf-teal': 'asset:person-mage-dwarf-teal.png', 'mage-dwarf-black': 'asset:person-mage-dwarf-black.png', 'mage-dwarf-white': 'asset:person-mage-dwarf-white.png', 'mage-dwarf-gold': 'asset:person-mage-dwarf-gold.png',
  'mage-halfling-purple': 'asset:person-mage-halfling-purple.png', 'mage-halfling-blue': 'asset:person-mage-halfling-blue.png', 'mage-halfling-red': 'asset:person-mage-halfling-red.png', 'mage-halfling-green': 'asset:person-mage-halfling-green.png', 'mage-halfling-teal': 'asset:person-mage-halfling-teal.png', 'mage-halfling-black': 'asset:person-mage-halfling-black.png', 'mage-halfling-white': 'asset:person-mage-halfling-white.png', 'mage-halfling-gold': 'asset:person-mage-halfling-gold.png',
  'mage-orc-purple': 'asset:person-mage-orc-purple.png', 'mage-orc-blue': 'asset:person-mage-orc-blue.png', 'mage-orc-red': 'asset:person-mage-orc-red.png', 'mage-orc-green': 'asset:person-mage-orc-green.png', 'mage-orc-teal': 'asset:person-mage-orc-teal.png', 'mage-orc-black': 'asset:person-mage-orc-black.png', 'mage-orc-white': 'asset:person-mage-orc-white.png', 'mage-orc-gold': 'asset:person-mage-orc-gold.png',
};
/** Your mage's sprite: your race in your robe colour. */
export const mageSprite = (): string => 'mage-' + (S.race && S.race !== 'human' ? S.race + '-' : '') + (S.robe || 'purple');
/** Where each race holds the staff's gem in its sprite (x, y, radius): races differ in size and build. */
const GEM: Record<string, [number, number, number]> = { human: [41.4, 41.4, 4.6], elf: [43.1, 40.2, 4.6], dwarf: [37.5, 44.2, 4.6], halfling: [47.2, 47.2, 3.7], orc: [38.1, 40.4, 4.8] };
const PIMG = new Map<string, HTMLImageElement>();
/** Each sprite is 140 px for 2 map squares; the body's centre is at (71, 72) and the staff's gem at (41.4, 41.4). */
const SPR = 100 / 140;
/** Draw a person centred on (x, y), turned to face angle a. gem: a colour for the staff's gem (the mage). False if not loaded yet. */
function person(id: string, x: number, y: number, a: number, gem: string | null = null): boolean {
  let im = PIMG.get(id);
  if (!im) { im = new Image(); im.src = PERSON_SRC[id]; PIMG.set(id, im); }
  if (!im.complete || !im.naturalWidth) return false;
  ctx.save(); ctx.translate(x, y); ctx.rotate(a + Math.PI / 2); ctx.scale(SPR, SPR);
  ctx.drawImage(im, -71, -72);
  if (gem) {
    const [gx, gy, gr] = GEM[S.race || 'human'] || GEM.human;
    ctx.shadowColor = gem; ctx.shadowBlur = 14; ctx.fillStyle = gem; ctx.beginPath(); ctx.arc(gx - 71, gy - 72, gr, 0, TAU); ctx.fill();
    ctx.shadowBlur = 0; ctx.fillStyle = '#ffffffaa'; ctx.beginPath(); ctx.arc(40.2 - 71, 40.2 - 72, 1.6, 0, TAU); ctx.fill();
  }
  ctx.restore();
  return true;
}
/** Mouse button prompts (Kenney input prompts) for the first two spell slots. */
// (PNG, not SVG: an SVG drawn on the canvas would stop the game from taking pictures of it for your deeds)
const MOUSE = ['asset:mouse-left.png', 'asset:mouse-right.png'].map(src => { const im = new Image(); im.src = src; return im; });
/** Draw an element or form icon centred on (x, y), s units across. */
export function glyph(id: MId, x: number, y: number, s: number, c: string): void {
  let p = PATHS.get(id);
  if (!p) { p = new Path2D(ICON_PATHS[id]); PATHS.set(id, p); }
  ctx.save(); ctx.translate(x - s / 2, y - s / 2); ctx.scale(s / 512, s / 512); ctx.fillStyle = c; ctx.fill(p); ctx.restore();
}

/** Match the canvas to its on-screen size and pixel density, so it stays sharp. The game still draws in 960x600 units. */
function fit(): void {
  const dpr = window.devicePixelRatio || 1, w = Math.round(cv.clientWidth * dpr), h = Math.round(cv.clientHeight * dpr);
  if (w > 0 && h > 0) setViewWidth(VH * cv.clientWidth / cv.clientHeight);
  if (w > 0 && (cv.width !== w || cv.height !== h)) { cv.width = w; cv.height = h; }
  ctx.setTransform(cv.width / VW, 0, 0, cv.height / VH, 0, 0);
}

export function draw(): void {
  fit();
  const z = ZONES[S.zone], P = W.P, cx = W.cam.x, cy = W.cam.y;
  // With the grimoire out, the world stays behind it but without any writing or interface: only the place and its people.
  const Q = W.quiet;
  // On the frame a trouble's picture is taken, speech bubbles are left out of it.
  const snapping = ((!!W.trouble && !W.trouble.snap && W.trouble.age > 2 && W.trouble.after < 0) || (!!W.snapAfter && W.snapAfter.t <= 0)) && !Q;
  ctx.fillStyle = '#0b0a16'; ctx.fillRect(0, 0, VW, VH);
  ctx.save();
  if (W.shake > 0 && settings.shake) { const m = W.shake * 22; ctx.translate((Math.random() - .5) * m, (Math.random() - .5) * m); }
  ctx.scale(ZOOM, ZOOM); ctx.translate(-cx, -cy);
  // In the world, the screen covers more ground than VW by VH.
  const WV = VW / ZOOM, WH = VH / ZOOM;

  // ground: a Cartographer picture, or plain ground with a fixed speckle pattern
  const art = z.art ? artImage(z.art) : null;
  if (art && !artReady(art)) {
    // The picture of this place is still on its way: a quiet loading screen, never half a world.
    ctx.restore(); ctx.fillStyle = '#0b0a16'; ctx.fillRect(0, 0, VW, VH);
    ctx.fillStyle = '#c9a65a'; ctx.textAlign = 'center'; ctx.font = `700 22px ${FT}`; inkText(z.name, VW / 2, VH / 2 - 14);
    ctx.fillStyle = '#a29dc8'; ctx.font = `15px ${FB}`;
    if (ART_FAILED.has(art)) {
      // Never an endless "Loading...": say what is missing and how to play anyway.
      inkText('The map pictures could not be found.', VW / 2, VH / 2 + 16);
      inkText('Keep the maps folder beside index.html, or open arcanum.html, which has them inside.', VW / 2, VH / 2 + 38);
    } else inkText('Loading' + '.'.repeat(1 + Math.floor(W.time * 2.5) % 3), VW / 2, VH / 2 + 16);
    W.hudBtns = []; return;
  }
  if (art) {
    ctx.fillStyle = z.ground; ctx.fillRect(0, 0, z.w, z.h);
    if (art.complete && art.naturalWidth) { // only the part on screen
      const k = art.naturalWidth / z.w, x0 = Math.max(0, cx - 30), y0 = Math.max(0, cy - 30), x1 = Math.min(z.w, cx + WV + 30), y1 = Math.min(z.h, cy + WH + 30);
      if (x1 > x0 && y1 > y0) ctx.drawImage(art, x0 * k, y0 * k, (x1 - x0) * k, (y1 - y0) * k, x0, y0, x1 - x0, y1 - y0);
    }
  }
  else {
  ctx.fillStyle = z.ground; ctx.fillRect(0, 0, z.w, z.h);
  ctx.fillStyle = z.speck;
  for (let gx = Math.floor(cx / 48) * 48; gx < cx + WV + 48; gx += 48) for (let gy = Math.floor(cy / 48) * 48; gy < cy + WH + 48; gy += 48) {
    const h = Math.sin(gx * 12.9898 + gy * 78.233) * 43758.5453, f = h - Math.floor(h);
    if (f < .35) ctx.fillRect(gx + f * 40, gy + (f * 97 % 1) * 40, 3, 3);
  }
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
  for (const [rx, ry, rr] of art ? [] : z.rocks) {
    if (rx < cx - 60 || rx > cx + WV + 60 || ry < cy - 60 || ry > cy + WH + 60) continue;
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
  for (const [sx, sy, text] of Q ? [] : z.signs || []) {
    // A small plaque over the building.
    ctx.font = `700 13px ${FT}`; const w = ctx.measureText(text).width / 2 + 10;
    ctx.fillStyle = '#0d0b1cd0'; ctx.beginPath(); ctx.roundRect(sx - w, sy - 12, w * 2, 24, 4); ctx.fill();
    ctx.strokeStyle = '#c9a65a'; ctx.lineWidth = 1.2; ctx.stroke(); ctx.fillStyle = '#f1e6c8'; inkText(text, sx, sy);
  }
  for (const [hx, hy, hw, hh, roof, sign] of art ? [] : z.houses || []) {
    ctx.fillStyle = '#00000066'; ctx.fillRect(hx + 8, hy + 10, hw, hh);
    ctx.fillStyle = '#6b5a44'; ctx.fillRect(hx, hy + hh * .45, hw, hh * .55);
    ctx.fillStyle = '#3a2c20'; ctx.fillRect(hx + hw / 2 - 12, hy + hh - 30, 24, 30);
    ctx.fillStyle = '#e8c870aa'; ctx.fillRect(hx + 16, hy + hh * .6, 18, 14); ctx.fillRect(hx + hw - 34, hy + hh * .6, 18, 14);
    ctx.fillStyle = roof; ctx.beginPath(); ctx.moveTo(hx - 10, hy + hh * .5); ctx.lineTo(hx + hw / 2, hy - 6); ctx.lineTo(hx + hw + 10, hy + hh * .5); ctx.closePath(); ctx.fill();
    ctx.strokeStyle = '#00000044'; ctx.lineWidth = 2; ctx.stroke();
    if (sign) { ctx.font = `700 14px ${FB}`; ctx.textAlign = 'center'; ctx.fillStyle = '#000a'; const w = ctx.measureText(sign).width + 14; ctx.fillRect(hx + hw / 2 - w / 2, hy - 34, w, 20); ctx.fillStyle = '#f0e2c0'; ctx.fillText(sign, hx + hw / 2, hy - 19); }
  }
  for (const ex of Q ? [] : z.exits) {
    const shut = ex.sealed && W.E.length > 0;
    ctx.fillStyle = shut ? '#55505033' : '#b9a8ff22'; ctx.fillRect(ex.x, ex.y, ex.w, ex.h);
    ctx.strokeStyle = shut ? '#6a6460' : '#b9a8ff'; ctx.lineWidth = 2; ctx.strokeRect(ex.x, ex.y, ex.w, ex.h);
    if (ex.w > ex.h) { ctx.fillStyle = shut ? '#9a948c' : '#e8e2ff'; ctx.font = `14px ${FB}`; ctx.textAlign = 'center'; // (a label at the top edge sits low enough to clear the zone name plaque)
      const top = ex.y < 50, t = shut ? `${ex.label} · sealed` : ex.label;
      wtext(top ? `↑ ${t}` : `↓ ${t}`, ex.x + ex.w / 2, top ? ex.y + ex.h + 78 : ex.y - 8); continue; }
    ctx.fillStyle = '#e8e2ff'; ctx.font = `14px ${FB}`;
    if (ex.x < 50) { ctx.textAlign = 'left'; wtext(`← ${ex.label}`, ex.x + ex.w + 8, ex.y + ex.h / 2 + 4); }
    else { ctx.textAlign = 'right'; wtext(`${ex.label} →`, ex.x - 8, ex.y + ex.h / 2 + 4); }
  }
  for (const n of z.npcs) {
    // Villagers are people from the Dungeon Cartographer, seen from above; they turn to face you when you come near.
    const near = Math.hypot(W.P.x - n.x, W.P.y - n.y) < 260, face = near ? Math.atan2(W.P.y - n.y, W.P.x - n.x) : Math.PI / 2;
    if (!person(n.id, n.x, n.y, face)) { ctx.fillStyle = '#0006'; circle(n.x + 3, n.y + 4, 14); ctx.fill(); ctx.fillStyle = n.c; circle(n.x, n.y, 14); ctx.fill(); }
    if (Q) continue;
    if (W.bubble && W.bubble.who === n.id && !snapping) bubble(n.x, n.y - 50, W.bubble.text, Math.min(1, W.bubble.t * 3));
    ctx.fillStyle = '#fff'; ctx.textAlign = 'center'; ctx.font = `700 14px ${FB}`; wtext(n.name, n.x, n.y - 30);
    ctx.font = `13px ${FB}`; ctx.fillStyle = '#cfc9ef'; wtext(n.role, n.x, n.y + 36);
    if (W.talkTo === n.id) { ctx.fillStyle = '#ffd76a'; wtext('Press E to talk', n.x, n.y + 52); }
    // A reward waiting with this person: a gold "!" bobbing over their name.
    if (questsReady(n.id).length) {
      const by = n.y - 60 + Math.sin(W.time * 4) * 3;
      ctx.fillStyle = '#1b1638'; circle(n.x, by, 11); ctx.fill(); ctx.strokeStyle = '#ffd76a'; ctx.lineWidth = 2; ctx.stroke();
      ctx.fillStyle = '#ffd76a'; ctx.font = `700 15px ${FT}`; inkText('!', n.x, by);
    }
  }

  drawTroubles(z.id, Q);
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
  // zones left on the ground by element signatures (under everything that moves)
  for (const z of W.ZN) {
    const fade = Math.min(1, z.t / .15, (z.life - z.t) / .4), c = ELEMENTS[z.el].c;
    ctx.save(); ctx.globalAlpha = Math.max(0, fade);
    if (z.kind === 'whirl') {
      ctx.fillStyle = 'rgba(40,110,200,.18)'; circle(z.x, z.y, z.r); ctx.fill();
      ctx.strokeStyle = c; ctx.lineWidth = 3;
      for (let i = 0; i < 3; i++) { const a = W.time * 5 + i * 2.1; ctx.beginPath(); ctx.arc(z.x, z.y, z.r * (.35 + i * .22), a, a + 2.2); ctx.stroke(); }
    } else if (z.kind === 'cloud') {
      for (let i = 0; i < 9; i++) { const a = i * .7 + W.time * .8, rr = z.r * (.25 + .5 * hash(i + 3)); ctx.fillStyle = 'rgba(216,190,128,.42)'; circle(z.x + Math.cos(a) * rr, z.y + Math.sin(a) * rr, z.r * .45); ctx.fill(); }
    } else if (z.kind === 'ice') {
      ctx.fillStyle = 'rgba(200,236,255,.42)'; circle(z.x, z.y, z.r); ctx.fill(); ctx.strokeStyle = 'rgba(255,255,255,.8)'; ctx.lineWidth = 2; ctx.stroke();
      ctx.lineWidth = 1.2; ctx.beginPath(); for (let i = 0; i < 6; i++) { const a = hash(i + z.x) * TAU; ctx.moveTo(z.x, z.y); ctx.lineTo(z.x + Math.cos(a) * z.r * .9, z.y + Math.sin(a) * z.r * .9); } ctx.stroke();
    } else if (z.kind === 'seed') {
      if (!z.sprout) { ctx.fillStyle = c; circle(z.x, z.y, 6); ctx.fill(); ctx.strokeStyle = c; ctx.lineWidth = 2; circle(z.x, z.y, z.r * (z.t / .7)); ctx.stroke(); }
      else { ctx.strokeStyle = '#3f8a3a'; ctx.lineWidth = 4; ctx.lineCap = 'round';
        for (let i = 0; i < 9; i++) { const a = i / 9 * TAU + hash(i + 9), L = z.r * (.6 + .4 * hash(i + 2)); ctx.beginPath(); ctx.moveTo(z.x, z.y); ctx.quadraticCurveTo(z.x + Math.cos(a + .5) * L * .5, z.y + Math.sin(a + .5) * L * .5, z.x + Math.cos(a) * L, z.y + Math.sin(a) * L); ctx.stroke(); }
        ctx.lineCap = 'butt'; }
    } else if (z.kind === 'flame' || z.kind === 'steamwall' || z.kind === 'vines') {
      // a strip along a lance's line
      const dx = z.x2! - z.x, dy = z.y2! - z.y, L = Math.hypot(dx, dy) || 1, n = Math.max(3, Math.round(L / 22));
      for (let i = 0; i <= n; i++) {
        const f = i / n, x = z.x + dx * f, y = z.y + dy * f;
        if (z.kind === 'flame') { const fl = .7 + .3 * Math.sin(W.time * 9 + i * 1.7), r = (9 + 6 * hash(i + 1)) * fl; ctx.fillStyle = 'rgba(255,120,40,.55)'; circle(x, y, r * 1.6); ctx.fill(); ctx.fillStyle = 'rgba(255,220,120,.8)'; circle(x, y - r * .3, r * .6); ctx.fill(); }
        else if (z.kind === 'steamwall') { const ph = (W.time * .6 + hash(i)) % 1; ctx.fillStyle = `rgba(242,214,208,${(.4 * (1 - ph)).toFixed(2)})`; circle(x, y - ph * 24, 12 + 10 * ph); ctx.fill(); }
        else { ctx.strokeStyle = '#3f8a3a'; ctx.lineWidth = 3; const px = -dy / L, py = dx / L, wv = Math.sin(i * 1.9) * 9; ctx.beginPath(); ctx.moveTo(x - px * wv, y - py * wv); ctx.lineTo(x + dx / n + px * wv, y + dy / n + py * wv); ctx.stroke(); ctx.fillStyle = '#7fbf5a'; circle(x + px * wv, y + py * wv, 2.5); ctx.fill(); }
      }
    } else if (z.kind === 'dust') {
      for (let i = 0; i < 6; i++) { const a = i * 1.05 + W.time * 1.2, rr = z.r * (.2 + .4 * hash(i + 3)); ctx.fillStyle = 'rgba(220,198,140,.32)'; circle(z.x + Math.cos(a) * rr, z.y + Math.sin(a) * rr, z.r * (.35 + .25 * z.t / z.life)); ctx.fill(); }
    } else if (z.kind === 'puff' || z.kind === 'steam') {
      for (let i = 0; i < 8; i++) { const ph = (W.time * .5 + i / 8) % 1, a = hash(i + 5) * TAU, rr = z.r * .6 * hash(i + 7); ctx.fillStyle = `rgba(242,214,208,${(.45 * (1 - ph)).toFixed(2)})`; circle(z.x + Math.cos(a) * rr, z.y + Math.sin(a) * rr - ph * 30, z.r * (.3 + .25 * ph)); ctx.fill(); }
    }
    ctx.restore();
  }
  for (const s of W.SU) {
    const c = ELEMENTS[s.el].c;
    if (s.kind === 'tornado') { ctx.strokeStyle = c; ctx.lineWidth = 2; for (let i = 0; i < 3; i++) { circle(s.x, s.y, 16 + i * 14 + (W.time * 40 % 14)); ctx.stroke(); } }
    else { ctx.fillStyle = c; circle(s.x, s.y, 9); ctx.fill(); ctx.fillStyle = '#2d5a2c'; ctx.fillRect(s.x - 2, s.y + 6, 4, 10); }
  }

  for (const e of W.E) {
    if (e.trouble) continue;
    if (e.x < cx - 80 || e.x > cx + WV + 80 || e.y < cy - 80 || e.y > cy + WH + 80) continue;
    const a = e.def.attacks[e.atkIdx % e.def.attacks.length], ec = ELEMENTS[a.el].c;
    ctx.fillStyle = '#0006'; circle(e.x + 3, e.y + 4, e.r); ctx.fill();
    ctx.fillStyle = e.frozen > 0 ? '#bfe9ff' : e.stun > 0 ? '#9a94b8' : e.def.c; circle(e.x, e.y, e.r); ctx.fill();
    ctx.strokeStyle = ec; ctx.lineWidth = e.tier === 'normal' ? 2 : 4; ctx.stroke();
    glyph(a.form, e.x, e.y, e.r * 1.25, '#ffffffcc');
    if (Q) continue;
    let si = 0;
    for (const k in e.st) if (e.st[k as keyof typeof e.st] > 0) { ctx.fillStyle = ELEMENTS[k as keyof typeof ELEMENTS].c; circle(e.x - e.r + si * 8, e.y + e.r + 6, 3); ctx.fill(); si++; }
    // Burning stacks: small embers on the left above the health bar.
    if (e.st.fire > 0) for (let k = 0; k < e.burnStacks; k++) { ctx.fillStyle = ELEMENTS.fire.c; circle(e.x - e.r + 3 + k * 6, e.y - e.r - 15, 2.4); ctx.fill(); }
    // Soak layers: small drops above the health bar; the third means the next water hit crashes.
    if (e.st.water > 0 && e.soak > 0) for (let k = 0; k < e.soak; k++) { ctx.fillStyle = e.soak >= 3 ? '#9fd0ff' : ELEMENTS.water.c; circle(e.x + e.r - 4 - k * 8, e.y - e.r - 15, 3); ctx.fill(); }
    ctx.fillStyle = '#0009'; ctx.fillRect(e.x - e.r, e.y - e.r - 9, e.r * 2, 4);
    ctx.fillStyle = e.tier === 'boss' ? '#ff5d73' : '#7ee07e'; ctx.fillRect(e.x - e.r, e.y - e.r - 9, e.r * 2 * Math.max(0, e.hp / e.max), 4);
    if (e.def.armored) { const open = armourOpen(e); ctx.strokeStyle = open ? '#ffd76a' : '#5a5048'; ctx.lineWidth = 5; ctx.setLineDash(open ? [] : [10, 6]); circle(e.x, e.y, e.r + 6); ctx.stroke(); ctx.setLineDash([]); }
    if (e.tier !== 'normal') { ctx.fillStyle = '#fff'; ctx.textAlign = 'center'; ctx.font = `700 13px ${FB}`; wtext(`${e.name} · ${e.lvl}`, e.x, e.y - e.r - 14); }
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
  // the raised shield: an arc in front of you, brightest during the perfect-block moment
  if (W.shield.t > 0) {
    const s = W.shield, c = ELEMENTS[s.el].c, perfect = s.age <= .2;
    ctx.globalAlpha = Math.min(1, s.t / .1) * (perfect ? 1 : .8);
    ctx.strokeStyle = c; ctx.lineWidth = perfect ? 9 : 6; ctx.lineCap = 'round';
    ctx.beginPath(); ctx.arc(P.x, P.y, s.R, s.ang - s.half, s.ang + s.half); ctx.stroke();
    ctx.globalAlpha *= .25; ctx.lineWidth = 22; ctx.stroke(); ctx.lineCap = 'butt'; ctx.globalAlpha = 1;
    if (perfect) { ctx.strokeStyle = '#fff'; ctx.lineWidth = 2; ctx.beginPath(); ctx.arc(P.x, P.y, s.R, s.ang - s.half, s.ang + s.half); ctx.stroke(); }
  }
  // the player (with a short trail while running)
  if (W.running) { trail.push([P.x, P.y]); if (trail.length > 8) trail.shift(); } else if (trail.length) trail.shift();
  const robe = ROBES[S.robe || 'purple'] || ROBES.purple;
  trail.forEach(([tx, ty], i) => { ctx.globalAlpha = (i + 1) / trail.length * .25; ctx.fillStyle = robe; circle(tx, ty, P.r * (.5 + i / trail.length * .5)); ctx.fill(); });
  ctx.globalAlpha = P.iframes > 0 ? .5 : 1;
  // You: a young mage in your robe colour, turned towards where you aim; the staff's gem glows with your last element.
  const aimA = Math.atan2(W.mouse.y / ZOOM + W.cam.y - P.y, W.mouse.x / ZOOM + W.cam.x - P.x);
  if (!person(mageSprite(), P.x, P.y, aimA, W.gemEl ? ELEMENTS[W.gemEl].c : null)) {
    ctx.fillStyle = '#0006'; circle(P.x + 3, P.y + 4, P.r); ctx.fill();
    ctx.fillStyle = robe; circle(P.x, P.y, P.r); ctx.fill(); ctx.strokeStyle = '#fff'; ctx.lineWidth = 2; ctx.stroke();
  }
  ctx.globalAlpha = 1;
  let si = 0;
  if (P.st.water > 0 && P.soak > 0) for (let k = 0; k < P.soak; k++) { ctx.fillStyle = P.soak >= 3 ? '#9fd0ff' : ELEMENTS.water.c; circle(P.x - 8 + k * 8, P.y - 22, 3); ctx.fill(); }
  for (const k in P.st) if (P.st[k as keyof typeof P.st] > 0) { ctx.fillStyle = ELEMENTS[k as keyof typeof ELEMENTS].c; circle(P.x - 10 + si * 8, P.y + 20, 3); ctx.fill(); si++; }

  // the aftermath picture for a deed: after you are drawn, before any floating text
  if (W.snapAfter && !Q) snapAftermath();
  ctx.textAlign = 'center';
  for (const t of Q ? [] : W.TX) {
    if (!settings.dmgNumbers && /^\d+$/.test(t.s)) continue; ctx.font = t.big ? `700 19px ${FB}` : `700 14px ${FB}`; ctx.globalAlpha = Math.min(1, t.t * 2); ctx.fillStyle = t.c; wtext(t.s, t.x, t.y, 3.5); ctx.globalAlpha = 1; }
  ctx.restore();
  if (z.dark) {
    // Dungeons are dark: only the area around you is lit.
    const sx = (P.x - cx) * ZOOM, sy = (P.y - cy) * ZOOM, g = ctx.createRadialGradient(sx, sy, 160 * ZOOM, sx, sy, 520 * ZOOM);
    g.addColorStop(0, '#00000000'); g.addColorStop(1, '#000000d0');
    ctx.fillStyle = g; ctx.fillRect(0, 0, VW, VH);
  }
  if (z.hazard === 'gust' && W.gust.warn > 0 && !Q) {
    // A gust is coming: show which way it will blow.
    const cxs = VW / 2, cys = 120, dx = W.gust.dx, dy = W.gust.dy;
    ctx.strokeStyle = '#dfe9ee'; ctx.fillStyle = '#dfe9ee'; ctx.lineWidth = 5; ctx.globalAlpha = .6 + .4 * Math.sin(W.time * 12);
    ctx.beginPath(); ctx.moveTo(cxs - dx * 50, cys - dy * 50); ctx.lineTo(cxs + dx * 50, cys + dy * 50); ctx.stroke();
    ctx.beginPath(); ctx.moveTo(cxs + dx * 62, cys + dy * 62); ctx.lineTo(cxs + dx * 40 - dy * 14, cys + dy * 40 + dx * 14); ctx.lineTo(cxs + dx * 40 + dy * 14, cys + dy * 40 - dx * 14); ctx.fill();
    ctx.globalAlpha = 1; ctx.font = `700 17px ${FB}`; ctx.textAlign = 'center'; ctx.fillText('Gust!', cxs, cys + 78);
  }
  if (W.fade > 0) { ctx.fillStyle = `rgba(5,4,12,${Math.min(1, W.fade)})`; ctx.fillRect(0, 0, VW, VH); }
  if (Q) { W.hudBtns = []; return; }
  hud();
}

// ---------- troubles: a fire on a building (see troubles.ts) ----------
const hash = (n: number): number => { const v = Math.sin(n * 12.9898) * 43758.5453; return v - Math.floor(v); };
function drawTroubles(zone: string, quiet: boolean): void {
  for (const d of TROUBLES) {
    if (d.zone !== zone) continue;
    const [ax, ay, aw, ah] = d.area, st = S.troubles?.[d.id], left = aftermathLeft(d.id);
    if (st?.state === 'done' && left > 0 && (W.trouble?.def !== d || W.trouble.after >= 0)) aftermath(d, st.el as El, st.scar || 0, left);
    if (ruined(d)) {
      // what is left after a fire: charred, with a few embers still glowing
      ctx.fillStyle = '#16100ecc'; ctx.fillRect(ax, ay, aw, ah);
      const hot = st?.razed && st.by === 'fire' ? 2.2 : 1;
      for (let i = 0; i < 7 * hot; i++) { const x = ax + hash(i + 1) * aw, y = ay + hash(i + 50) * ah, g = Math.min(1, (.4 + .3 * Math.sin(W.time * 2 + i)) * hot);
        ctx.fillStyle = `rgba(255,110,40,${g.toFixed(2)})`; circle(x, y, 3 * hot); ctx.fill(); }
      // razed with wind: ash blown in long streaks across the yard
      if (st?.razed && st.by === 'wind') for (let i = 0; i < 14; i++) { const x = ax + aw * (.6 + hash(i + 90) * .9), y = ay + ah * hash(i + 120);
        ctx.fillStyle = 'rgba(40,36,34,.45)'; ctx.beginPath(); ctx.ellipse(x, y, 40 + hash(i) * 70, 5 + hash(i + 3) * 6, -.08, 0, TAU); ctx.fill(); }
    }
  }
  const t = W.trouble; if (!t || t.def.zone !== zone) return;
  const [ax, ay, aw, ah] = t.def.area, k = KINDS[t.def.kind];
  if (t.after >= 0) {
    // put out: steam rises for a few seconds
    for (let j = 0; j < 10; j++) { const ph = (t.after * .35 + j / 10) % 1, x = ax + hash(j + 7) * aw, y = ay + ah * .6 - ph * 200;
      ctx.fillStyle = `rgba(235,240,245,${((1 - ph) * .35 * Math.max(0, 1 - t.after / 4)).toFixed(3)})`; circle(x, y, 16 + ph * 30); ctx.fill(); }
    return;
  }
  const f = t.v / 100, n = Math.round(4 + f * 20);
  // smoke first, then the flames over the roof, brighter as they grow
  for (let j = 0; j < 9; j++) { const ph = (W.time * .22 + j / 9) % 1, x = ax + aw * (.2 + .6 * hash(j + 3)) + ph * 40, y = ay + ah * .4 - ph * 260;
    ctx.fillStyle = `rgba(40,36,40,${((1 - ph) * .45 * (.3 + f)).toFixed(3)})`; circle(x, y, 22 + ph * 46); ctx.fill(); }
  ctx.save(); ctx.globalCompositeOperation = 'lighter';
  for (let i = 0; i < n; i++) {
    const x = ax + aw * (.08 + .84 * hash(i + 11)), y = ay + ah * (.12 + .8 * hash(i + 31)), fl = .75 + .25 * Math.sin(W.time * (6 + hash(i) * 5) + i * 1.7);
    const r = (16 + 14 * hash(i + 71)) * (.6 + .6 * f) * fl;
    const g = ctx.createRadialGradient(x, y, 0, x, y, r * 2.4); g.addColorStop(0, 'rgba(255,170,60,.55)'); g.addColorStop(1, 'rgba(255,80,20,0)');
    ctx.fillStyle = g; circle(x, y, r * 2.4); ctx.fill();
    ctx.fillStyle = 'rgba(255,120,40,.75)'; ctx.beginPath(); ctx.ellipse(x, y - r * .3, r * .55, r, 0, 0, TAU); ctx.fill();
    ctx.fillStyle = 'rgba(255,225,130,.8)'; ctx.beginPath(); ctx.ellipse(x, y - r * .1, r * .28, r * .55, 0, 0, TAU); ctx.fill();
  }
  ctx.restore();
  // a picture for your book, taken once it is well alight (before the bar and the interface are drawn over it)
  if (!t.snap && t.age > 2 && !quiet) snapTrouble(t);
  if (quiet) return;
  // the bar: how strong it is, and a countdown once it is at full strength
  const bw = 200, bx = t.def.x - bw / 2, by = ay - 56, danger = t.v >= 100;
  ctx.fillStyle = '#000a'; ctx.beginPath(); ctx.roundRect(bx - 2, by - 2, bw + 4, 14, 7); ctx.fill();
  ctx.fillStyle = danger ? (Math.sin(W.time * 10) > 0 ? '#ff4030' : '#ff9a40') : '#ff8a3a'; ctx.beginPath(); ctx.roundRect(bx, by, bw * f, 10, 5); ctx.fill();
  ctx.fillStyle = '#fff'; ctx.textAlign = 'center'; ctx.font = `700 14px ${FB}`;
  wtext(danger ? `${t.def.name} is burning down! ${Math.ceil(k.grace - t.down)}s` : `${k.bar} · ${t.def.name}`, t.def.x, by - 8);
}

/** Copy the scene around a trouble from the screen into a small picture (JPEG): '' if too much of it is out of view.
 * withYou: widen it to include your mage when you are near, so the picture shows you there. */
function snapArea(area: [number, number, number, number], withYou: boolean): string {
  const [ax, ay, aw, ah] = area, m = ctx.getTransform();
  let x0 = ax - 80, y0 = ay - 70, x1 = ax + aw + 80, y1 = ay + ah + 130;
  const P = W.P;
  if (withYou && Math.hypot(P.x - (ax + aw / 2), P.y - (ay + ah / 2)) < 700) { x0 = Math.min(x0, P.x - 70); y0 = Math.min(y0, P.y - 70); x1 = Math.max(x1, P.x + 70); y1 = Math.max(y1, P.y + 70); }
  const box = (a: number, b: number, c: number, d: number) => [m.a * a + m.e, m.d * b + m.f, m.a * (c - a), m.d * (d - b)];
  // the trouble itself must be mostly in view; the rest is kept as far as the screen goes
  const [ex, ey, ew, eh] = box(ax, ay, ax + aw, ay + ah);
  const vis = Math.max(0, Math.min(cv.width, ex + ew) - Math.max(0, ex)) * Math.max(0, Math.min(cv.height, ey + eh) - Math.max(0, ey));
  if (vis < ew * eh * .85) return '';
  const [fx, fy, fw, fh] = box(x0, y0, x1, y1);
  const sx = Math.max(0, fx), sy = Math.max(0, fy), sw = Math.min(cv.width, fx + fw) - sx, sh = Math.min(cv.height, fy + fh) - sy;
  const W2 = 360, H2 = Math.round(W2 * sh / sw), c2 = document.createElement('canvas'); c2.width = W2; c2.height = H2;
  c2.getContext('2d')!.drawImage(cv, sx, sy, sw, sh, 0, 0, W2, H2);
  try { return c2.toDataURL('image/jpeg', .72); } catch (e) { return ' '; }
}
function snapTrouble(t: NonNullable<typeof W.trouble>): void { const s = snapArea(t.def.area, false); if (s) t.snap = s; }
/** The aftermath picture of a deed, once it has settled. */
function snapAftermath(): void {
  const A = W.snapAfter!; if (A.t > 0) return;
  const d = TROUBLES.find(x => x.id === A.trouble), deed = (S.deeds || []).find(x => x.id === A.id);
  if (!d || !deed) { W.snapAfter = null; return; }
  const s = snapArea(d.area, true);
  if (s || ++A.tries > 60) { if (s) deed.snap2 = s; W.snapAfter = null; }
}
/** What is left on a building after a fire was put out: the mark of the element that did it, and scorch from a close call. */
function aftermath(d: (typeof TROUBLES)[number], el: El, scar: number, left: number): void {
  const [ax, ay, aw, ah] = d.area, age = (S.played || 0) - (S.troubles?.[d.id]?.at || 0);
  ctx.save(); ctx.globalAlpha = left;
  // a soft lump: lying nearly flat, lighter in the middle, so heaps read as heaps (not leaves)
  const blob = (i: number, x: number, y: number, rx: number, ry: number, c: string, rim = 'rgba(0,0,0,.18)') => {
    const g = ctx.createRadialGradient(x - rx * .25, y - ry * .35, 0, x, y, Math.max(rx, ry)); g.addColorStop(0, c); g.addColorStop(1, c.replace(/[\d.]+\)$/, m => `${(parseFloat(m) * .8).toFixed(2)})`));
    ctx.fillStyle = g; ctx.beginPath(); ctx.ellipse(x, y, rx, Math.min(ry, rx * .7), (hash(i) - .5) * .5, 0, TAU); ctx.fill(); ctx.strokeStyle = rim; ctx.lineWidth = 1.5; ctx.stroke(); };
  // scorch marks first: the closer the call, the more of them
  for (let i = 0; i < Math.round(scar * 9); i++) { const x = ax + aw * (.1 + .8 * hash(i + 200)), y = ay + ah * (.1 + .8 * hash(i + 230)), r = 28 + 34 * hash(i + 260);
    const g = ctx.createRadialGradient(x, y, 0, x, y, r); g.addColorStop(0, 'rgba(20,12,8,.75)'); g.addColorStop(1, 'rgba(20,12,8,0)'); ctx.fillStyle = g; circle(x, y, r); ctx.fill(); }
  // around the walls: puddles, drifts, heaps...
  const edge = (i: number): [number, number] => { const side = Math.floor(hash(i + 300) * 4), f = hash(i + 330);
    return side === 0 ? [ax + aw * f, ay - 14] : side === 1 ? [ax + aw * f, ay + ah + 14] : side === 2 ? [ax - 14, ay + ah * f] : [ax + aw + 14, ay + ah * f]; };
  if (el === 'water') {
    ctx.fillStyle = 'rgba(30,55,90,.32)'; ctx.fillRect(ax, ay, aw, ah);
    for (let i = 0; i < 12; i++) { const [x, y] = edge(i); const r = 14 + 18 * hash(i + 7); blob(i, x, y, r, r * .62, 'rgba(80,140,210,.5)', 'rgba(200,230,255,.45)'); }
    // drips off the eaves, and steam that thins out over the first two minutes
    for (let i = 0; i < 12; i++) { const ph = (W.time * .9 + hash(i + 40)) % 1, x = ax + aw * hash(i + 60); ctx.fillStyle = `rgba(150,200,255,${(.7 * (1 - ph)).toFixed(2)})`; circle(x, ay + ah + ph * 26, 2.4); ctx.fill(); }
    const steam = Math.max(0, 1 - age / 120);
    for (let j = 0; j < 8 && steam > 0; j++) { const ph = (W.time * .3 + j / 8) % 1; ctx.fillStyle = `rgba(235,240,245,${((1 - ph) * .3 * steam).toFixed(3)})`; circle(ax + aw * hash(j + 70), ay + ah * .5 - ph * 160, 16 + ph * 26); ctx.fill(); }
  } else if (el === 'sand') {
    ctx.fillStyle = 'rgba(214,186,124,.38)'; ctx.fillRect(ax, ay, aw, ah);
    for (let i = 0; i < 18; i++) blob(i, ax + aw * hash(i + 11), ay + ah * hash(i + 13), 20 + 26 * hash(i + 15), 14 + 14 * hash(i + 17), 'rgba(232,206,150,.85)', 'rgba(150,110,60,.35)');
    for (let i = 0; i < 16; i++) { const [x, y] = edge(i); blob(i + 5, x, y, 30 + 26 * hash(i + 19), 16 + 10 * hash(i + 21), 'rgba(226,198,138,.92)', 'rgba(150,110,60,.4)'); }
    ctx.fillStyle = 'rgba(170,130,70,.55)'; for (let i = 0; i < 90; i++) { circle(ax - 20 + (aw + 40) * hash(i + 400), ay - 20 + (ah + 40) * hash(i + 500), 1.6); ctx.fill(); }
  } else if (el === 'frost') {
    const melt = Math.max(.25, 1 - age / 400);
    ctx.fillStyle = `rgba(215,238,255,${(.45 * melt).toFixed(2)})`; ctx.fillRect(ax, ay, aw, ah);
    ctx.strokeStyle = `rgba(255,255,255,${(.6 * melt).toFixed(2)})`; ctx.lineWidth = 1.5;
    for (let i = 0; i < 18; i++) { const x = ax + aw * hash(i + 31), y = ay + ah * hash(i + 33), r = 10 + 14 * hash(i + 35); ctx.beginPath(); for (let k = 0; k < 3; k++) { const a = k * Math.PI / 3; ctx.moveTo(x - Math.cos(a) * r, y - Math.sin(a) * r); ctx.lineTo(x + Math.cos(a) * r, y + Math.sin(a) * r); } ctx.stroke(); }
    ctx.fillStyle = `rgba(225,245,255,${(.9 * melt).toFixed(2)})`;
    for (let i = 0; i < 16; i++) { const x = ax + aw * (i + .5) / 16, h = (8 + 12 * hash(i + 37)) * melt; ctx.beginPath(); ctx.moveTo(x - 4, ay + ah); ctx.lineTo(x + 4, ay + ah); ctx.lineTo(x, ay + ah + h); ctx.fill(); }
    for (let i = 0; i < 7; i++) { const [x, y] = edge(i + 3); const r = 14 + 16 * hash(i + 39); blob(i, x, y, r, r * .62, `rgba(200,235,255,${(.7 * melt).toFixed(2)})`, 'rgba(255,255,255,.6)'); }
  } else if (el === 'steam') {
    for (let i = 0; i < 12; i++) blob(i, ax + aw * hash(i + 51), ay + ah * hash(i + 53), 26 + 30 * hash(i + 55), 16 + 16 * hash(i + 57), 'rgba(40,40,46,.28)');
    const haze = Math.max(.3, 1 - age / 300);
    for (let j = 0; j < 7; j++) { const x = ax + aw * hash(j + 81) + Math.sin(W.time * .3 + j) * 20, y = ay + ah * hash(j + 83);
      const g = ctx.createRadialGradient(x, y, 0, x, y, 90); g.addColorStop(0, `rgba(240,240,245,${(.32 * haze).toFixed(3)})`); g.addColorStop(1, 'rgba(240,240,245,0)'); ctx.fillStyle = g; circle(x, y, 90); ctx.fill(); }
  } else if (el === 'earth') {
    ctx.fillStyle = 'rgba(80,56,34,.3)'; ctx.fillRect(ax, ay, aw, ah);
    for (let i = 0; i < 20; i++) blob(i, ax + aw * hash(i + 61), ay + ah * hash(i + 63), 12 + 20 * hash(i + 65), 10 + 14 * hash(i + 67), i % 3 ? 'rgba(104,74,46,.92)' : 'rgba(132,98,62,.92)', 'rgba(40,26,14,.5)');
    for (let i = 0; i < 12; i++) { const [x, y] = edge(i + 7); blob(i + 9, x, y, 26 + 20 * hash(i + 69), 15 + 10 * hash(i + 71), 'rgba(96,66,40,.92)', 'rgba(40,26,14,.5)'); }
  }
  ctx.restore();
}
/** The card that sums up a trouble: a title, what the person said, and one line per part of the reward. */
function drawCard(): void {
  const C = W.card!, big = C.big, w = big ? 520 : 440, rowH = big ? 26 : 23, head = big ? 92 : 74, h = head + C.rows.length * rowH + 22;
  const fade = Math.min(1, C.t / .3, (C.life - C.t) / .5), pop = 1 + .08 * Math.max(0, 1 - C.t / .25);
  anchor(VW / 2, VH * .2); ctx.globalAlpha = Math.max(0, fade); ctx.scale(pop, pop);
  const x = -w / 2, y = 0;
  frame(x, y, w, h, C.good ? '#ffd76a' : '#c07060');
  if (C.good && big) { const g = ctx.createRadialGradient(0, 30, 10, 0, 30, w * .55); g.addColorStop(0, C.c + '30'); g.addColorStop(1, C.c + '00'); ctx.fillStyle = g; ctx.fillRect(x, y, w, h); }
  ctx.textAlign = 'center'; ctx.fillStyle = C.good ? '#ffd76a' : '#e8b0a0'; ctx.font = `700 ${big ? 26 : 21}px ${FT}`; inkText(C.title, 0, y + (big ? 34 : 28), 3);
  ctx.fillStyle = '#c9c2ec'; ctx.font = `italic ${big ? 15 : 14}px ${FB}`; inkText(C.sub, 0, y + (big ? 64 : 52), 3);
  ctx.strokeStyle = '#c9a65a44'; ctx.lineWidth = 1; ctx.beginPath(); ctx.moveTo(x + 24, y + head - 10); ctx.lineTo(x + w - 24, y + head - 10); ctx.stroke();
  C.rows.forEach(([label, val, c], i) => {
    const ry = y + head + 6 + i * rowH;
    // each line arrives a moment after the one above it, so the player can follow the sum
    const a = Math.max(0, Math.min(1, (C.t - .35 - i * .18) / .2)); if (!a) return;
    ctx.globalAlpha = Math.max(0, fade) * a;
    ctx.textAlign = 'left'; ctx.fillStyle = '#dcd6ff'; ctx.font = `${big ? 15 : 14}px ${FB}`; ctx.fillText(label, x + 26, ry);
    ctx.textAlign = 'right'; ctx.fillStyle = c; ctx.font = `700 ${big ? 15 : 14}px ${FB}`; ctx.fillText(val, x + w - 26, ry);
  });
  ctx.globalAlpha = 1;
  button(x, y, w, h, 'card');
}
/** A speech bubble over someone, pointing down at them. */
function bubble(x: number, y: number, text: string, alpha: number): void {
  ctx.font = `700 14px ${FB}`; const lines = wrap(text, 230), w = Math.max(...lines.map(l => ctx.measureText(l).width)) + 22, h = lines.length * 18 + 12;
  ctx.globalAlpha = alpha;
  ctx.fillStyle = '#f6efdc'; ctx.strokeStyle = '#3a2c20'; ctx.lineWidth = 2;
  ctx.beginPath(); ctx.roundRect(x - w / 2, y - h, w, h, 8); ctx.moveTo(x - 7, y); ctx.lineTo(x, y + 9); ctx.lineTo(x + 7, y); ctx.fill(); ctx.stroke();
  ctx.fillStyle = '#f6efdc'; ctx.fillRect(x - 6, y - 2, 12, 3);
  ctx.fillStyle = '#3a2210'; ctx.textAlign = 'center'; ctx.textBaseline = 'middle';
  lines.forEach((l, i) => ctx.fillText(l, x, y - h + 15 + i * 18)); ctx.textBaseline = 'alphabetic';
  ctx.globalAlpha = 1;
}

// ---------- HUD ----------
export const FT = '"Cinzel", "Trajan Pro", Georgia, serif', FB = '"Alegreya Sans", "Segoe UI", system-ui, sans-serif';
let ax = 0, ay = 0, sc = 1;
/** Draw the next HUD group anchored at screen point (x, y), scaled by the interface size option. */
function anchor(x: number, y: number): void { ax = x; ay = y; sc = hudScale(); ctx.setTransform(1, 0, 0, 1, 0, 0); fit(); ctx.translate(x, y); ctx.scale(sc, sc); }
function button(x: number, y: number, w: number, h: number, act: 'book' | 'char' | 'pause' | 'journal' | 'card'): void { W.hudBtns.push({ x: ax + x * sc, y: ay + y * sc, w: w * sc, h: h * sc, act }); }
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

/** Draw text so its visible ink, not its character box, is centred on (cx, cy). */
function inkText(t: string, cx: number, cy: number, outline = 0): void {
  ctx.textAlign = 'left'; ctx.textBaseline = 'alphabetic';
  const m = ctx.measureText(t), x = cx - (m.actualBoundingBoxRight - m.actualBoundingBoxLeft) / 2, y = cy + (m.actualBoundingBoxAscent - m.actualBoundingBoxDescent) / 2;
  if (outline) { ctx.save(); ctx.lineJoin = 'round'; ctx.lineWidth = outline; ctx.strokeStyle = OUTLINE; ctx.strokeText(t, x, y); ctx.restore(); }
  ctx.fillText(t, x, y);
}
/** Text over the world gets a dark outline so it reads on any ground (snow, sand, lava…). */
const OUTLINE = 'rgba(6,4,14,.92)';
function wtext(t: string, x: number, y: number, w = 4): void {
  ctx.save(); ctx.lineJoin = 'round'; ctx.lineWidth = w; ctx.strokeStyle = OUTLINE; ctx.strokeText(t, x, y); ctx.restore();
  ctx.fillText(t, x, y);
}
const inside = (x: number, y: number, w: number, h: number): boolean => {
  const X = ax + x * sc, Y = ay + y * sc;
  return W.mouse.x >= X && W.mouse.x <= X + w * sc && W.mouse.y >= Y && W.mouse.y <= Y + h * sc;
};

/** Health and mana as an orb: liquid that drains with your health, mana as an arc on its right side. */
function orb(cx: number, cy: number, R: number): void {
  const P = W.P, f = Math.max(0, Math.min(1, P.hp / maxHp())), mf = Math.max(0, Math.min(1, P.mana / P.maxMana));
  // glass and liquid
  ctx.fillStyle = '#0a0612'; ctx.beginPath(); ctx.arc(cx, cy, R, 0, TAU); ctx.fill();
  ctx.save(); ctx.beginPath(); ctx.arc(cx, cy, R - 3, 0, TAU); ctx.clip();
  const top = cy + R - f * 2 * R;
  const g = ctx.createLinearGradient(0, cy - R, 0, cy + R); g.addColorStop(0, '#ff5d6e'); g.addColorStop(1, '#6e0f22');
  ctx.fillStyle = g; ctx.beginPath(); ctx.moveTo(cx - R, cy + R);
  for (let x = -R; x <= R; x += 4) ctx.lineTo(cx + x, top + Math.sin(x / 9 + W.time * 2.4) * (f > .02 && f < .98 ? 2.5 : 0));
  ctx.lineTo(cx + R, cy + R); ctx.closePath(); ctx.fill();
  ctx.restore();
  // shine and rim
  const sh = ctx.createRadialGradient(cx - R * .35, cy - R * .45, 2, cx - R * .35, cy - R * .45, R * .7);
  sh.addColorStop(0, '#ffffff40'); sh.addColorStop(1, '#ffffff00'); ctx.fillStyle = sh; ctx.beginPath(); ctx.arc(cx, cy, R - 3, 0, TAU); ctx.fill();
  ctx.strokeStyle = '#c9a65a'; ctx.lineWidth = 3; ctx.beginPath(); ctx.arc(cx, cy, R, 0, TAU); ctx.stroke();
  ctx.strokeStyle = '#3a335f'; ctx.lineWidth = 1.5; ctx.beginPath(); ctx.arc(cx, cy, R + 3, 0, TAU); ctx.stroke();
  // mana arc on the right, filling from the bottom up
  const a0 = Math.PI * .42, a1 = -Math.PI * .42, MR = R + 12;
  ctx.lineCap = 'round'; ctx.lineWidth = 8;
  ctx.strokeStyle = '#141032'; ctx.beginPath(); ctx.arc(cx, cy, MR, a1, a0); ctx.stroke();
  if (mf > 0) { ctx.strokeStyle = '#6f8cff'; ctx.beginPath(); ctx.arc(cx, cy, MR, a0 - (a0 - a1) * mf, a0); ctx.stroke(); }
  ctx.lineCap = 'butt';
  // numbers
  ctx.fillStyle = '#fff'; ctx.font = `700 15px ${FB}`; inkText(`${Math.ceil(P.hp)}`, cx, cy - 4);
  ctx.fillStyle = '#ffd3d9'; ctx.font = `12px ${FB}`; inkText(`/ ${maxHp()}`, cx, cy + 13);
  // mana as a bead threaded on the middle of its arc, so the number belongs to the bar
  { const t = `${Math.floor(P.mana)}`; ctx.font = `700 12px ${FB}`; const w = Math.max(28, ctx.measureText(t).width + 14), bx = cx + MR, by = cy;
    ctx.fillStyle = '#141032'; rrect(bx - w / 2, by - 10, w, 20, 10); ctx.fill(); ctx.strokeStyle = '#6f8cff'; ctx.lineWidth = 1.5; ctx.stroke();
    ctx.fillStyle = '#dfe6ff'; ctx.textAlign = 'center'; inkText(t, bx, by); }
  // level medal at the top left, clear of the mana arc
  const lx = cx - R * .74, ly = cy - R * .74;
  ctx.fillStyle = '#1b1638'; ctx.beginPath(); ctx.arc(lx, ly, 15, 0, TAU); ctx.fill();
  ctx.strokeStyle = '#c9a65a'; ctx.lineWidth = 2; ctx.stroke();
  ctx.fillStyle = '#f1ecff'; ctx.font = `700 14px ${FT}`; inkText(String(S.lvl), lx, ly);
}

/** Health and mana as bars, in a framed panel. */
function bars(x: number, y: number): void {
  const P = W.P;
  frame(x, y, 260, 62);
  ctx.fillStyle = '#1b1638'; ctx.beginPath(); ctx.arc(x + 32, y + 31, 20, 0, TAU); ctx.fill();
  ctx.strokeStyle = '#c9a65a'; ctx.lineWidth = 2; ctx.stroke();
  ctx.fillStyle = '#f1ecff'; ctx.font = `700 17px ${FT}`; inkText(String(S.lvl), x + 32, y + 31);
  meter(x + 62, y + 13, 186, 17, P.hp / maxHp(), '#a3283e', '#ff6b81', `${Math.ceil(P.hp)} / ${maxHp()}`);
  meter(x + 62, y + 35, 186, 13, P.mana / P.maxMana, '#2c47c9', '#7d9bff', `${Math.floor(P.mana)} / ${P.maxMana}`);
}

/** A small rolled parchment, the quests icon. */
function scrollIcon(x: number, y: number): void {
  ctx.save(); ctx.translate(x, y);
  ctx.fillStyle = '#e9d9ab'; ctx.strokeStyle = '#7a5a2a'; ctx.lineWidth = 1.4;
  rrect(-8, -10, 16, 20, 2); ctx.fill(); ctx.stroke();
  for (const yy of [-10, 10]) { ctx.fillStyle = '#d3bd84'; rrect(-11, yy - 3, 22, 6, 3); ctx.fill(); ctx.stroke(); }
  ctx.strokeStyle = '#8a6a3a'; ctx.lineWidth = 1; for (const yy of [-4, 0, 4]) { ctx.beginPath(); ctx.moveTo(-5, yy); ctx.lineTo(5, yy); ctx.stroke(); }
  ctx.restore();
}

function hud(): void {
  const P = W.P, z = ZONES[S.zone];
  W.hudBtns = [];
  const restText = S.rested > 0 ? `Rested ×2 · ${Math.floor(S.rested / 60)}:${String(Math.floor(S.rested % 60)).padStart(2, '0')}${z.safe ? ' · paused in the village' : ''}` : '';

  // --- bottom left: health and mana ---
  anchor(0, VH);
  let leftW: number;
  if (settings.health === 'orb') { orb(74, -92, 58); leftW = 170; }
  else { bars(12, -84); leftW = 284; }
  if (restText) { ctx.fillStyle = '#9fe6b8'; ctx.font = `12px ${FB}`; ctx.textAlign = 'left'; ctx.fillText(restText, 12, settings.health === 'orb' ? -164 : -94); }
  const leftEdge = leftW * sc;

  // --- bottom right: spell slots ---
  anchor(VW, VH);
  const SZ = 56, GAP = 8, sw = 4 * SZ + 3 * GAP, x0 = -14 - sw, y0 = -22 - SZ;
  frame(x0 - 10, y0 - 10, sw + 20, SZ + 20);
  let tip = '';
  if (W.running) ctx.globalAlpha = .4;
  S.slots.forEach((s, i) => {
    const x = x0 + i * (SZ + GAP), ok = s.el && s.form && unlocked(s.el) && unlocked(s.form);
    const c = ok ? ELEMENTS[s.el!].c : '#3a3666';
    ctx.fillStyle = ok ? c + '22' : '#0006'; rrect(x, y0, SZ, SZ, 9); ctx.fill();
    ctx.strokeStyle = c; ctx.lineWidth = ok ? 2 : 1; ctx.stroke();
    if (ok) {
      const held = HELD.includes(s.form!), on = held && W.chan[i].on;
      const cd = held ? 0 : Math.max(0, Math.min(1, W.cds[i] / cooldownOf(s.el!, s.form!)));
      const low = P.mana < FORM_BASE[s.form!].mana * (held ? .2 : 1);
      ctx.globalAlpha = low ? .35 : 1; glyph(s.form!, x + SZ / 2, y0 + SZ / 2, 32, c); ctx.globalAlpha = 1;
      if (cd > 0) {
        ctx.save(); rrect(x, y0, SZ, SZ, 9); ctx.clip();
        ctx.fillStyle = '#05040cb8'; ctx.beginPath(); ctx.moveTo(x + SZ / 2, y0 + SZ / 2);
        ctx.arc(x + SZ / 2, y0 + SZ / 2, SZ, -Math.PI / 2, -Math.PI / 2 + TAU * cd); ctx.closePath(); ctx.fill(); ctx.restore();
      }
      if (on) { ctx.strokeStyle = '#fff'; ctx.lineWidth = 2; ctx.globalAlpha = .5 + .5 * Math.sin(W.time * 10); rrect(x - 3, y0 - 3, SZ + 6, SZ + 6, 11); ctx.stroke(); ctx.globalAlpha = 1; }
      const inf = slotInfusion(i);
      if (inf) { ctx.fillStyle = ELEMENTS[inf.inf].c; ctx.strokeStyle = '#0d0b1c'; ctx.lineWidth = 2; ctx.beginPath(); ctx.moveTo(x + SZ - 9, y0 + 2); ctx.lineTo(x + SZ - 2, y0 + 9); ctx.lineTo(x + SZ - 9, y0 + 16); ctx.lineTo(x + SZ - 16, y0 + 9); ctx.closePath(); ctx.stroke(); ctx.fill(); }
      if (held) { ctx.fillStyle = '#ffffffaa'; ctx.font = `600 9px ${FB}`; ctx.textAlign = 'right'; ctx.fillText('HOLD', x + SZ - 5, y0 + SZ - 5); }
      if (inside(x, y0, SZ, SZ)) tip = `${spellName(s.el!, s.form!)}${inf ? ` · infused with ${ELEMENTS[inf.inf].name}` : ''} · ${held ? `${FORM_BASE[s.form!].mana} mana/s` : `${Math.round(FORM_BASE[s.form!].mana)} mana`}`;
    } else { ctx.fillStyle = '#5b5689'; ctx.font = `20px ${FT}`; inkText('+', x + SZ / 2, y0 + SZ / 2); }
    if (i < 2 && MOUSE[i].complete && MOUSE[i].naturalWidth) { ctx.fillStyle = '#0d0b1c'; rrect(x + 3, y0 + 3, 18, 18, 4); ctx.fill(); ctx.drawImage(MOUSE[i], x + 2, y0 + 2, 20, 20); }
    else { ctx.font = `700 11px ${FB}`; ctx.fillStyle = '#0d0b1c'; rrect(x + 3, y0 + 3, 16, 16, 4); ctx.fill(); ctx.fillStyle = '#cfc9ef'; inkText(['', '', '3', '4'][i], x + 11, y0 + 11); }
  });
  if (tip) {
    ctx.font = `13px ${FB}`; const w = ctx.measureText(tip).width + 20, tx = x0 + sw - w;
    ctx.fillStyle = '#0d0b1cf0'; rrect(tx, y0 - 46, w, 26, 6); ctx.fill(); ctx.strokeStyle = '#3a335f'; ctx.lineWidth = 1; ctx.stroke();
    ctx.fillStyle = '#ecebf7'; inkText(tip, tx + w / 2, y0 - 33);
  }
  ctx.globalAlpha = 1;
  if (W.running) { ctx.fillStyle = '#cfc9ef'; ctx.font = `600 12px ${FB}`; inkText('Running: no casting', x0 + sw / 2, y0 - 22); }
  const rightEdge = VW - (sw + 34) * sc;

  // --- experience: a thin line along the bottom, joining health and spells ---
  ctx.setTransform(1, 0, 0, 1, 0, 0); fit();
  const ex0 = leftEdge + 10, ex1 = rightEdge - 10, lf = Math.min(1, S.cxp / charNeed(S.lvl));
  if (ex1 > ex0 + 40) {
    // Purple experience line in 10 segments, one for each 10% of the level.
    meter(ex0, VH - 13, ex1 - ex0, 7, lf, '#7d55d8', '#c9a7ff');
    ctx.fillStyle = '#05040c'; for (let k = 1; k < 10; k++) ctx.fillRect(Math.round(ex0 + (ex1 - ex0) * k / 10) - 1, VH - 13, 2, 7);
    if (W.mouse.y > VH - 22 && W.mouse.x > ex0 && W.mouse.x < ex1) {
      const t = `Level ${S.lvl} · ${S.cxp} / ${charNeed(S.lvl)} experience`; ctx.font = `13px ${FB}`;
      const w = ctx.measureText(t).width + 20, tx = Math.min(ex1 - w, Math.max(ex0, W.mouse.x - w / 2));
      ctx.fillStyle = '#0d0b1cf0'; rrect(tx, VH - 44, w, 26, 6); ctx.fill(); ctx.fillStyle = '#ecebf7'; inkText(t, tx + w / 2, VH - 31);
    }
  }

  // --- top left: menu, upgrade badges, notifications ---
  anchor(0, 0);
  ctx.fillStyle = '#0d0b1cd0'; rrect(12, 12, 62, 28, 7); ctx.fill(); ctx.strokeStyle = '#3a335f'; ctx.lineWidth = 1.5; ctx.stroke();
  ctx.fillStyle = '#cfc9ef'; ctx.font = `600 12px ${FB}`; inkText('Menu', 43, 26);
  button(12, 12, 62, 28, 'pause');
  // Badges stack under Menu, leaving the top row clear for the zone name.
  let by = 50, bx = 12;
  const badge = (text: string, act: 'book' | 'char') => {
    ctx.font = `600 11px ${FB}`;
    const w = ctx.measureText(text).width + 30, H = 22, pulse = .55 + .45 * Math.sin(W.time * 4);
    ctx.fillStyle = '#2a2240ee'; rrect(bx, by, w, H, H / 2); ctx.fill();
    ctx.strokeStyle = `rgba(255,215,106,${pulse})`; ctx.lineWidth = 1.2; ctx.stroke();
    ctx.fillStyle = '#ffd76a'; ctx.beginPath(); ctx.moveTo(bx + 11, by + 6.5); ctx.lineTo(bx + 15.5, by + 11); ctx.lineTo(bx + 11, by + 15.5); ctx.lineTo(bx + 6.5, by + 11); ctx.fill();
    ctx.textAlign = 'left'; ctx.textBaseline = 'alphabetic'; const m = ctx.measureText(text);
    ctx.fillText(text, bx + 21, by + H / 2 + (m.actualBoundingBoxAscent - m.actualBoundingBoxDescent) / 2);
    button(bx, by, w, H, act); by += H + 6;
  };
  const pend = totalPending(), pts = pointsFree();
  // One mastery point per choice waiting (at the start Fire and Ball have one each).
  if (pend) badge(`${pend} mastery point${pend > 1 ? 's' : ''} · T`, 'book');
  if (pts > 0) badge(`${pts} character point${pts > 1 ? 's' : ''} · C`, 'char');

  // --- top centre: the zone you are in ---
  // A small title plaque: dark plate with a gold border, gold lines fading out to each side ending in diamonds.
  anchor(VW / 2, 0);
  ctx.font = `700 13px ${FT}`;
  const zw = ctx.measureText(z.name).width / 2 + 16;
  ctx.fillStyle = '#0d0b1cd8'; rrect(-zw, 9, zw * 2, 24, 4); ctx.fill();
  ctx.strokeStyle = '#c9a65a'; ctx.lineWidth = 1.2; ctx.stroke();
  // The side lines shorten on narrow screens so they never reach the quest cards.
  const LL = Math.max(0, Math.min(70, (VW / 2) / sc - 284 - zw - 12));
  if (LL > 12) for (const sgn of [-1, 1]) {
    const g = ctx.createLinearGradient(sgn * zw, 0, sgn * (zw + LL), 0); g.addColorStop(0, '#c9a65a'); g.addColorStop(1, '#c9a65a00');
    ctx.strokeStyle = g; ctx.beginPath(); ctx.moveTo(sgn * (zw + 4), 21); ctx.lineTo(sgn * (zw + LL), 21); ctx.stroke();
    ctx.fillStyle = '#c9a65a'; ctx.beginPath(); ctx.moveTo(sgn * (zw + 4), 17.5); ctx.lineTo(sgn * (zw + 7.5), 21); ctx.lineTo(sgn * (zw + 4), 24.5); ctx.lineTo(sgn * (zw + .5), 21); ctx.fill();
  }
  ctx.fillStyle = '#f1ecff'; inkText(z.name, 0, 21);
  if (!z.safe) { ctx.fillStyle = '#a29dc8'; ctx.font = `11px ${FB}`; inkText(`creature level ${zoneLevels(S.zone)[0]}–${zoneLevels(S.zone)[1]}`, 0, 44); }

  // --- top right: the quests icon (always there; opens the journal), then up to 3 pinned quests ---
  anchor(VW, 0);
  // Where each flying quest card lands, filled in below, in screen units.
  const landing: Record<string, [number, number]> = {};
  // A finished quest still showing at the bottom, or on its way up, hasn't reached its card or the icon yet.
  const flying = new Set([...flights.map(f => f.quest), ...toasts.filter(t => t.quest).map(t => t.quest!)]);
  {
    const ix = -50, iy = 12, IS = 38;
    ctx.fillStyle = '#0d0b1cd8'; rrect(ix, iy, IS, IS, 8); ctx.fill(); ctx.strokeStyle = '#c9a65a'; ctx.lineWidth = 1.5; ctx.stroke();
    scrollIcon(ix + IS / 2, iy + IS / 2 - 2);
    ctx.fillStyle = '#0d0b1c'; rrect(ix + IS - 15, iy + IS - 14, 13, 13, 3); ctx.fill();
    ctx.fillStyle = '#cfc9ef'; ctx.font = `700 9px ${FB}`; inkText('J', ix + IS - 8.5, iy + IS - 7.5);
    button(ix, iy, IS, IS, 'journal');
    const waiting = questsReady().filter(q => !flying.has(q.id) && !S.pinned.includes(q.id)).length;
    if (waiting) {
      const pulse = 1 + .08 * Math.sin(W.time * 5);
      ctx.fillStyle = '#ffd76a'; circle(ix + 2, iy + 2, 9 * pulse); ctx.fill(); ctx.strokeStyle = '#0d0b1c'; ctx.lineWidth = 2; ctx.stroke();
      ctx.fillStyle = '#1b1638'; ctx.font = `700 11px ${FB}`; inkText(String(waiting), ix + 2, iy + 2);
    }
    if (inside(ix, iy, IS, IS)) {
      const t = waiting ? `${waiting} quest${waiting > 1 ? 's' : ''} completed: rewards waiting · Journal (J)` : 'Quests · Journal (J)';
      ctx.font = `13px ${FB}`; const w = ctx.measureText(t).width + 20;
      ctx.fillStyle = '#0d0b1cf0'; rrect(ix + IS - w, iy + IS + 6, w, 26, 6); ctx.fill(); ctx.fillStyle = '#ecebf7'; inkText(t, ix + IS - w / 2, iy + IS + 19);
    }
    landing[''] = [ax + (ix + IS / 2) * sc, ay + (iy + IS / 2) * sc];
  }
  let ry = 58;
  for (const id of S.pinned.filter(id => ['active', 'ready'].includes(S.quests[id]?.state)).slice(0, 3)) {
    const q = QUESTS.find(x => x.id === id)!;
    // A finished quest's card changes once its notification has flown into it.
    const ready = S.quests[id].state === 'ready' && !flying.has(id);
    ctx.font = `13px ${FB}`;
    const text = ready ? `Quest completed! Go to ${giverName(q.giver)} to get your reward.` : q.desc.split('.')[0] + '.';
    const lines = wrap(text, 236).slice(0, 2), h = 40 + lines.length * 16;
    frame(-272, ry, 260, h, ready ? '#ffd76a' : undefined);
    ctx.textAlign = 'left'; ctx.fillStyle = '#ffd76a'; ctx.font = `700 13px ${FT}`; ctx.fillText(q.name, -258, ry + 22);
    ctx.textAlign = 'right'; ctx.fillStyle = '#fff'; ctx.font = `700 13px ${FB}`; ctx.fillText(ready ? '✓' : questProgress(q.id), -24, ry + 22);
    ctx.textAlign = 'left'; ctx.fillStyle = ready ? '#ffe7a3' : '#cfc9ef'; ctx.font = `13px ${FB}`; lines.forEach((l, i) => ctx.fillText(l, -258, ry + 40 + i * 16));
    landing[id] = [ax + -142 * sc, ay + (ry + h / 2) * sc];
    ry += h + 8;
  }

  // --- boss bar: bottom centre, in the gap between health and spells, just above the experience line ---
  const boss = W.E.find(e => e.tier === 'boss' && e.hp > 0 && e.aggro);
  if (boss) {
    ctx.setTransform(1, 0, 0, 1, 0, 0); fit();
    const gap = ex1 - ex0, bw = Math.min(400 * sc, gap - 20), bx = (ex0 + ex1) / 2;
    if (bw > 120) {
      ax = bx; ay = VH; sc = bw / 400; ctx.translate(ax, ay); ctx.scale(sc, sc);
      const c = ELEMENTS[boss.def.attacks[0].el].c;
      frame(-200, -96, 400, 62, c);
      ctx.fillStyle = '#fff'; ctx.font = `700 14px ${FT}`; inkText(boss.name, 0, -80);
      meter(-180, -67, 360, 11, boss.hp / boss.max, '#8a1f33', '#ff5d73');
      ctx.strokeStyle = '#0d0b1c'; ctx.lineWidth = 2; for (let k = 1; k < 4; k++) { ctx.beginPath(); ctx.moveTo(-180 + k * 90, -67); ctx.lineTo(-180 + k * 90, -56); ctx.stroke(); }
      // how much it resists each kind of control right now: the fuller the bar, the less of that control lands
      CC_KINDS.forEach((k, i) => {
        const v = boss.ccRes?.[k] || 0, x0 = -180 + i * 90, col = ELEMENTS[CC_EL[k]].c;
        ctx.globalAlpha = v > .01 ? 1 : .35;
        ctx.textAlign = 'left'; ctx.fillStyle = col; ctx.font = `11px ${FB}`; ctx.fillText(CC_NAME[k], x0 + 2, -42);
        ctx.fillStyle = '#0d0b1c'; ctx.fillRect(x0 + 40, -48, 44, 5);
        ctx.fillStyle = col; ctx.fillRect(x0 + 40, -48, 44 * v / CONTROL.boss.cap, 5);
        ctx.globalAlpha = 1;
      });
      ctx.textAlign = 'center';
    }
  }

  // --- notifications: bottom centre, above the experience line (and above the boss bar when there is one) ---
  // Two at most; the newest sits lowest.
  anchor(VW / 2, VH);
  {
    const base = boss ? -110 : -26, TW = 380;
    ctx.font = `13px ${FB}`;
    let ny = base;
    for (const t of [...toasts].reverse()) {
      const lines = wrap(t.text, TW - 36).slice(0, 3), h = 12 + lines.length * 16;
      ny -= h;
      ctx.globalAlpha = Math.max(0, Math.min(1, t.t * 2, (7 - t.t) * 4 + .2));
      ctx.fillStyle = '#0d0b1ce0'; rrect(-TW / 2, ny, TW, h, 6); ctx.fill();
      ctx.fillStyle = t.c; rrect(-TW / 2, ny, 4, h, 2); ctx.fill();
      if (t.quest) { ctx.strokeStyle = '#ffd76a88'; ctx.lineWidth = 1; rrect(-TW / 2, ny, TW, h, 6); ctx.stroke(); }
      ctx.textAlign = 'left'; ctx.fillStyle = t.c;
      lines.forEach((l, i) => ctx.fillText(l, -TW / 2 + 14, ny + 19 + i * 16));
      if (t.n > 1) { ctx.textAlign = 'right'; ctx.fillStyle = '#fff'; ctx.font = `700 12px ${FB}`; ctx.fillText(`×${t.n}`, TW / 2 - 8, ny + 19); ctx.font = `13px ${FB}`; }
      ctx.globalAlpha = 1; ny -= 6;
    }
    // Quest cards flying from here to the top right: into their pinned card, or into the quests icon.
    const fromX = ax, fromY = ay + (base - 30) * sc;
    ctx.setTransform(1, 0, 0, 1, 0, 0); fit();
    for (const f of flights) {
      const k = Math.min(1, f.age / FLIGHT), e = k * k * (3 - 2 * k), [tx, ty] = landing[f.quest] || landing[''];
      const x = fromX + (tx - fromX) * e, y = fromY + (ty - fromY) * e - Math.sin(Math.PI * e) * 40, s = 1 - .6 * e;
      ctx.save(); ctx.translate(x, y); ctx.scale(s * sc, s * sc); ctx.globalAlpha = 1 - .3 * e;
      ctx.fillStyle = '#1b1638f0'; rrect(-110, -16, 220, 32, 6); ctx.fill(); ctx.strokeStyle = '#ffd76a'; ctx.lineWidth = 1.5; ctx.stroke();
      ctx.fillStyle = '#ffd76a'; ctx.font = `700 13px ${FT}`; inkText('Quest completed', 0, 0);
      ctx.restore();
    }
  }

  // --- zone banner, centre ---
  if (W.banner.t > 0) {
    anchor(VW / 2, 0);
    const t = W.banner.t, a = Math.min(1, (3.2 - t) / .4, t / .8);
    ctx.globalAlpha = Math.max(0, a);
    ctx.fillStyle = '#e8e2ff'; ctx.font = `700 34px ${FT}`; inkText(W.banner.name, 0, 170, 6);
    const w = ctx.measureText(W.banner.name).width / 2 + 24;
    const g = ctx.createLinearGradient(0, 0, 160, 0); g.addColorStop(0, '#c9a65a'); g.addColorStop(1, '#c9a65a00');
    ctx.lineWidth = 1.5;
    for (const sgn of [-1, 1]) { ctx.save(); ctx.scale(sgn, 1); ctx.strokeStyle = g; ctx.translate(w, 0); ctx.beginPath(); ctx.moveTo(0, 170); ctx.lineTo(160, 170); ctx.stroke(); ctx.restore(); }
    ctx.fillStyle = '#c9c2ec'; ctx.font = `italic 15px ${FB}`; inkText(W.banner.sub, 0, 200, 4);
    ctx.globalAlpha = 1;
  }

  // --- a trouble's ending: the card with every part of the reward on its own line ---
  if (W.card) drawCard();

  // --- death ---
  ctx.setTransform(1, 0, 0, 1, 0, 0); fit();
  if (W.mode === 'dead') {
    const g = ctx.createRadialGradient(VW / 2, VH / 2, 80, VW / 2, VH / 2, 620); g.addColorStop(0, '#12060ccc'); g.addColorStop(1, '#3a0712f0');
    ctx.fillStyle = g; ctx.fillRect(0, 0, VW, VH);
    ctx.fillStyle = '#ffd9df'; ctx.font = `700 44px ${FT}`; inkText('You fall', VW / 2, VH / 2 - 22);
    ctx.fillStyle = '#d8b9c2'; ctx.font = `italic 17px ${FB}`; inkText('Everything you learned stays with you.', VW / 2, VH / 2 + 20);
    meter(VW / 2 - 100, VH / 2 + 46, 200, 4, 1 - W.deadT / 2.2, '#8a1f33', '#ff8fa0');
  }
}
