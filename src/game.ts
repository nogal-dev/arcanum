import { updateTroubles, leaveTroubles } from './troubles';
import { preloadAround } from './render';
import { ZONES } from './data/world';
import { S, save, maxHp, maxMana, charStat, toast, insightBonus, gain, M, zoneLevels, raceFx } from './state';
import { W, blankEnt, txt, ZOOM, worldView } from './world';
import { castSlot, updateSpells, holdSlot, release } from './spells';
import { HELD } from './data/magic';
import { updateEnemies, populate } from './enemies';
import { speedFactor, tickStatus, tickWorldEffects, lavaBurn } from './combat';
import { pushOut, onIce } from './solids';

export function enterZone(id: string, x: number, y: number): void {
  S.zone = id; S.px = x; S.py = y;
  const P = W.P;
  P.x = x; P.y = y; P.kx = 0; P.ky = 0; W.slide.x = W.slide.y = 0;
  leaveTroubles();
  populate(id);
  const z = ZONES[id];
  W.banner = { name: z.name, sub: z.safe ? 'You are safe here' : `Creature level ${zoneLevels(id)[0]} to ${zoneLevels(id)[1]}`, t: 3.2 };
  W.fade = 1;
  preloadAround(id);
  save();
}

export function resetPlayer(): void {
  Object.assign(W.P, blankEnt(), { hp: maxHp(), max: maxHp(), mana: maxMana(), maxMana: maxMana(), iframes: 0 });
}

/** Screen-space mouse to world-space. */
export const aim = (): [number, number] => [W.mouse.x / ZOOM + W.cam.x, W.mouse.y / ZOOM + W.cam.y];

let lastSealMsg = -9;

const onPlatform = (x: number, y: number): boolean => (ZONES[S.zone].platforms || []).some(([px, py, pw, ph]) => x > px && x < px + pw && y > py && y < py + ph);
export const tideSlows = (): boolean => ZONES[S.zone].hazard === 'tide' && W.tide.high && !onPlatform(W.P.x, W.P.y);

/** The dungeon itself attacks with its element. */
function hazards(dt: number): void {
  const z = ZONES[S.zone], P = W.P, dmg = 10 * Math.pow(1.12, zoneLevels(S.zone)[1]);
  const ring = (x: number, y: number, r: number, t: number, el: 'earth' | 'fire') =>
    W.TE.push({ kind: 'ring', x, y, x2: 0, y2: 0, r, w: 0, t, total: t, el, form: 'ball', dmg, hazard: true });
  if (z.hazard === 'rockfall' || z.hazard === 'eruption') {
    W.hazT -= dt;
    if (W.hazT > 0) return;
    W.hazT = (z.boss ? 1.7 : 2.4) * (.8 + Math.random() * .4);
    const a = Math.random() * Math.PI * 2, r = Math.random() * 150, x = P.x + Math.cos(a) * r, y = P.y + Math.sin(a) * r;
    if (z.hazard === 'rockfall') ring(x, y, 55, 1.1, 'earth');
    else {
      // The forge floor erupts in a line of three vents.
      const b = Math.random() * Math.PI;
      for (let k = -1; k <= 1; k++) ring(x + Math.cos(b) * k * 120, y + Math.sin(b) * k * 120, 58, 1.2 + (k + 1) * .15, 'fire');
    }
  } else if (z.hazard === 'tide') {
    // The tide rises every 14 seconds for 4: off the platforms you are soaked and slowed.
    W.tide.phase = (W.tide.phase + dt) % 14;
    const was = W.tide.high;
    W.tide.high = W.tide.phase >= 10;
    if (!was && W.tide.high) toast('The tide rises. Get onto a platform.', '#3f8cff');
    if (W.tide.high && !onPlatform(P.x, P.y)) { P.st.water = Math.max(P.st.water, .5); gain('water', .5 * dt); }
  } else if (z.hazard === 'gust') {
    // Gusts sweep the spire: a warning, then a strong push. The pits are a long way down.
    const gs = W.gust;
    gs.t -= dt;
    if (gs.t <= 0 && gs.warn <= 0) { const a = Math.random() * Math.PI * 2; gs.dx = Math.cos(a); gs.dy = Math.sin(a); gs.warn = 1.2; }
    if (gs.warn > 0) { gs.warn -= dt; if (gs.warn <= 0) { gs.t = 5 + Math.random() * 2; gain('wind', 1); } }
    else if (gs.t > 4.2) { P.kx += gs.dx * 1500 * dt; P.ky += gs.dy * 1500 * dt; for (const e of W.E) { e.kx += gs.dx * 1500 * dt; e.ky += gs.dy * 1500 * dt; } }
    for (const [x, y, r] of z.pits || []) {
      if (Math.hypot(P.x - x, P.y - y) < r - 4) {
        P.hp -= P.max * .12; P.x = 700; P.y = 860; P.kx = P.ky = 0;
        toast('You fell through a gap in the spire floor.', '#dfe9ee');
      }
      for (const e of W.E) if (e.tier !== 'boss' && Math.hypot(e.x - x, e.y - y) < r - 4) { e.hp = 0; txt(x, y - 20, 'Fell', '#dfe9ee'); }
    }
  }
}

export function update(dt: number): void {
  W.time += dt;
  const P = W.P, z = ZONES[S.zone], k = W.keys;
  P.max = maxHp(); P.maxMana = maxMana();

  // movement
  const mx = (k.d || k.arrowright ? 1 : 0) - (k.a || k.arrowleft ? 1 : 0);
  const my = (k.s || k.arrowdown ? 1 : 0) - (k.w || k.arrowup ? 1 : 0);
  const ml = Math.hypot(mx, my) || 1;
  const holding = (f: string) => W.chan.some((c, i) => c.on && S.slots[i].form === f);
  // Running (hold Shift while moving): 40% faster, more with Long stride; movement bonuses apply to it too. No casting while running.
  W.running = !!k.shift && !!(mx || my);
  const speed = (W.running ? 1.4 + charStat('run') * 1.4 : 1) * 190 * (1 + charStat('move') + (S.seals.includes('gales') ? .1 : 0) + (holding('channel') && M('channel', 'Fluid') ? .3 : 0) + (holding('aura') && M('aura', 'Swiftness') ? .2 : 0)) * (P.speedBuff > 0 ? 1.2 : 1) * speedFactor(P, false) * (tideSlows() ? .6 : 1);
  // On ice you keep sliding: your speed only slowly follows where you want to go, and pushes (and dashes) carry far.
  const ice = onIce(P.x, P.y), wx = mx / ml * speed, wy = my / ml * speed;
  if (ice) { const k = Math.min(1, 1.4 * dt); W.slide.x += (wx - W.slide.x) * k; W.slide.y += (wy - W.slide.y) * k; }
  else { W.slide.x = wx; W.slide.y = wy; }
  P.x += (W.slide.x + P.kx) * dt; P.y += (W.slide.y + P.ky) * dt;
  const decay = Math.exp((ice ? -1.6 : -7) * dt); P.kx *= decay; P.ky *= decay;
  pushOut(P);  // trees, rocks, walls, water: see solids.ts
  P.x = Math.max(P.r, Math.min(z.w - P.r, P.x)); P.y = Math.max(P.r, Math.min(z.h - P.r, P.y));

  // Lava burns whoever stands in it (not while dashing over it).
  lavaBurn(P, dt);

  // dash
  P.dashCd = Math.max(0, P.dashCd - dt); P.iframes = Math.max(0, P.iframes - dt); P.speedBuff = Math.max(0, P.speedBuff - dt);
  // Everyone can dash from the start; Blink makes it go further and keeps you untouchable longer.
  if (k[' '] && P.dashCd <= 0 && (mx || my)) { const f = 900 * (1 + .4 * charStat('dash')); P.kx += mx / ml * f; P.ky += my / ml * f; P.iframes = .25 + .1 * charStat('dash'); P.dashCd = 1.2 * (1 - charStat('dashCd')) * (1 + raceFx('dashCd')); }

  // regeneration
  P.mana = Math.min(P.maxMana, P.mana + (3 + P.maxMana * .04) * (1 + charStat('manaRegen') + insightBonus('manaRegen')) * dt);
  W.converge = Math.max(0, W.converge - dt);
  P.hp = Math.min(P.max, P.hp + (z.safe ? P.max * .2 : .6 + charStat('hpRegen')) * dt);
  tickStatus(P, dt, false);

  // casting: left mouse or 1 for slot 1, right mouse or 2 for slot 2, 3 and 4 for the rest
  const unbroken = W.chan.some((c, i) => c.on && S.slots[i].form === 'channel') && M('channel', 'Unbroken') ? 1.3 : 1;
  for (let i = 0; i < 4; i++) W.cds[i] = Math.max(0, W.cds[i] - dt * unbroken);
  if (W.running || W.shield.t > 0) for (let i = 0; i < 4; i++) release(i);
  else {
    // you can cast anywhere, the village included (it only teaches out in the world)
    const [ax, ay] = aim();
    const pressed = [W.mouse.l || !!k['1'], W.mouse.r || !!k['2'], !!k['3'], !!k['4']];
    pressed.forEach((down, i) => {
      const f = S.slots[i].form;
      if (f && HELD.includes(f)) { if (down) holdSlot(i, dt, ax, ay); else release(i); }
      else if (down) castSlot(i, ax, ay);
    });
  }

  updateSpells(dt);
  hazards(dt);
  updateEnemies(dt);
  updateTroubles(dt);
  tickWorldEffects(dt);
  for (const d of W.delayed) d.t -= dt;
  const due = W.delayed.filter(d => d.t <= 0); W.delayed = W.delayed.filter(d => d.t > 0);
  for (const d of due) d.fn();
  for (const f of W.FX) f.t -= dt;
  W.FX = W.FX.filter(f => f.t > 0);
  for (const t of W.TX) { t.t -= dt; t.y -= 24 * dt; }
  W.TX = W.TX.filter(t => t.t > 0);

  // exits and people
  for (const ex of z.exits) {
    const inside = P.x > ex.x - 10 && P.x < ex.x + ex.w + 10 && P.y > ex.y - 10 && P.y < ex.y + ex.h + 10;
    if (!inside) continue;
    // You only leave by walking into an exit, never by being pushed through it.
    const toward = ex.w > ex.h ? (ex.y < z.h / 2 ? my < 0 : my > 0) : (ex.x < z.w / 2 ? mx < 0 : mx > 0);
    if (!toward) { P.y += ex.w > ex.h ? (ex.y < z.h / 2 ? 12 : -12) : 0; P.x += ex.w > ex.h ? 0 : (ex.x < z.w / 2 ? 12 : -12); continue; }
    if (ex.sealed && W.E.length) { if (W.time - lastSealMsg > 3) { lastSealMsg = W.time; toast(`The way is sealed. Defeat every creature on this floor (${W.E.length} left).`, '#c99a66'); } P.y += (ex.y < z.h / 2 ? 1 : -1) * 20; break; }
    enterZone(ex.to, ex.tx, ex.ty); break;
  }
  W.talkTo = '';
  for (const n of z.npcs) if (Math.hypot(P.x - n.x, P.y - n.y) < 60) W.talkTo = n.id;

  W.secondWind = Math.max(0, W.secondWind - dt);
  if (charStat('secondWind') > 0 && P.hp > 0 && P.hp < P.max * .3 && W.secondWind <= 0) { P.hp += P.max * .25; W.secondWind = 60; toast('Second wind!', '#7ee07e'); }
  if (P.hp <= 0) { W.mode = 'dead'; W.deadT = 2.2; }

  const [vw, vh] = worldView();
  W.cam.x = Math.max(0, Math.min(z.w - vw, P.x - vw / 2));
  W.cam.y = Math.max(0, Math.min(z.h - vh, P.y - vh / 2));
  if (z.w < vw) W.cam.x = (z.w - vw) / 2;
  if (z.h < vh) W.cam.y = (z.h - vh) / 2;
  S.px = P.x; S.py = P.y;
  // The away bonus is only spent while adventuring, never in the village.
  if (!z.safe && S.rested > 0) S.rested = Math.max(0, S.rested - dt);
}

export function respawn(): void {
  resetPlayer();
  enterZone('hub', ...ZONES.hub.spawn!);
  toast('You wake up in Hollowmere. Nothing was lost.', '#cfc9ef');
}
