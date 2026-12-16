import { troubleTalk } from './troubles';
import type { El, Enemy, MId } from './types';
import { QUESTS, VILLAGER_LINES, ZONES } from './data/world';
import { ELEMENTS, BASE_ELS, FORMS } from './data/magic';
import { S, toast, gainCharXp, save, unlocked, levelOf, xpForLevel } from './state';

export interface DialogOption { label: string; fn: () => void }
export interface Dialog { name: string; text: string; options: DialogOption[] }

export function questKill(e: Enemy): void {
  for (const q of QUESTS) {
    const st = S.quests[q.id];
    if (!st || st.state !== 'active') continue;
    const has = (v: string | string[], x: string) => Array.isArray(v) ? v.includes(x) : v === x;
    if (q.goal.kind === 'kills' && has(q.goal.zone, S.zone)) st.n++;
    // A boss goal can name several bosses: any one of them, or n different ones.
    if (q.goal.kind === 'boss' && has(q.goal.enemy, e.def.id)) { st.got = [...new Set([...(st.got || []), e.def.id])]; st.n = st.got.length; }
    const target = q.goal.kind === 'kills' ? q.goal.n : q.goal.n || 1;
    if (st.n >= target) {
      // Finished: the reward waits with whoever gave the quest.
      st.state = 'ready';
      toast(`Quest completed: ${q.name}. Go to ${giverName(q.giver)} to get your reward.`, '#ffd76a', q.id);
      save();
    }
  }
}
/** The name of the person who gives a quest (a villager in Hollowmere). */
export const giverName = (id: string): string => ZONES.hub.npcs.find(n => n.id === id)?.name || id;
/** Finished quests whose reward is waiting, for one giver or for all. */
export const questsReady = (giver?: string) => QUESTS.filter(q => S.quests[q.id]?.state === 'ready' && (!giver || q.giver === giver));
export const questProgress = (id: string): string => {
  const q = QUESTS.find(x => x.id === id)!, st = S.quests[id];
  if (!st) return '';
  if (q.goal.kind === 'kills') return `${Math.min(st.n, q.goal.n)}/${q.goal.n}`;
  if (q.goal.n && q.goal.n > 1) return `${Math.min(st.n, q.goal.n)}/${q.goal.n}`;
  return st.state === 'done' ? 'done' : 'not yet';
};

function setLevel(id: MId, L: number): void { S.xp[id] = Math.max(S.xp[id], xpForLevel(id, L) + .01); }

export function talk(npc: string, close: () => void, reopen: () => void): Dialog {
  if (npc === 'tobin') {
    const ready = questsReady('tobin')[0];
    if (ready) return {
      name: 'Warden Tobin', text: `${ready.name}: well done. The valley owes you. Here is what I promised.`,
      options: [{ label: `Take the reward (+${ready.xp} experience)`, fn: () => {
        S.quests[ready.id].state = 'done'; S.pinned = S.pinned.filter(id => id !== ready.id);
        gainCharXp(ready.xp); toast(`Reward: +${ready.xp} experience.${ready.reward ? ' ' + ready.reward : ''}`, '#ffd76a'); save(); reopen();
      } }],
    };
    const active = QUESTS.find(q => S.quests[q.id]?.state === 'active');
    const next = QUESTS.find(q => !S.quests[q.id] && (!q.requires || S.quests[q.requires]?.state === 'done'));
    if (active) return { name: 'Warden Tobin', text: `${active.desc} Progress: ${questProgress(active.id)}.`, options: [{ label: 'On my way', fn: close }] };
    if (next) return {
      name: 'Warden Tobin', text: `${next.name}. ${next.desc}${next.reward ? ' ' + next.reward : ''}`,
      options: [{ label: 'Accept', fn: () => { S.quests[next.id] = { state: 'active', n: 0 }; S.pinned = S.pinned.filter(x => ['active', 'ready'].includes(S.quests[x]?.state)); if (S.pinned.length < 3 && !S.pinned.includes(next.id)) S.pinned.push(next.id); toast(`New quest: ${next.name}.`, '#ffd76a'); save(); close(); } }, { label: 'Not now', fn: close }],
    };
    return { name: 'Warden Tobin', text: 'You have done more for this valley than I could ask. Out there, it all grows wilder with every dungeon that falls; take care.', options: [{ label: 'Farewell', fn: close }] };
  }
  // People remember the troubles you dealt with: thanks, a memory of how, or a door slammed in your face.
  const mem = troubleTalk(npc);
  if (mem) { const n = ZONES.hub.npcs.find(x => x.id === npc); if (n) return { name: mem.refuse ? `${n.name}, shouting from the door` : `${n.name}, ${n.role.toLowerCase()}`, text: mem.text, options: [{ label: mem.refuse ? 'Leave' : 'Farewell', fn: close }] }; }
  if (VILLAGER_LINES[npc]) {
    const lines = VILLAGER_LINES[npc], n = ZONES.hub.npcs.find(x => x.id === npc)!;
    return { name: `${n.name}, ${n.role.toLowerCase()}`, text: lines[Math.floor(Math.random() * lines.length)], options: [{ label: 'Farewell', fn: close }] };
  }
  // Old Maren teaches forms and, after any road guardian falls (quest 2), a second element.
  const opts: DialogOption[] = [];
  const lesson = (id: 'nova' | 'lance' | 'shield') => {
    if (unlocked(id) || S.lessons.includes(id) || levelOf('ball') < 5) return;
    opts.push({ label: `Learn the ${FORMS[id].name.toLowerCase()} form`, fn: () => { setLevel(id, 3); S.lessons.push(id); toast(`Maren taught you ${FORMS[id].name}. Put it in a spell slot from the spellbook (T).`, '#b9a8ff'); save(); reopen(); } });
  };
  lesson('nova'); lesson('lance'); lesson('shield');
  if (S.seals.length && !unlocked('channel') && !S.lessons.includes('channel')) opts.push({ label: 'Learn to channel', fn: () => {
    setLevel('channel', 3); S.lessons.push('channel'); if (!S.seen.includes('channel')) S.seen.push('channel');
    toast('Maren taught you Channel: hold the button and the spell keeps flowing while your mana lasts.', '#b9a8ff'); save(); reopen(); } });
  if (S.quests.q2?.state === 'done' && !S.lessons.includes('element')) {
    for (const el of BASE_ELS.filter(e => !unlocked(e))) opts.push({
      label: `Learn ${ELEMENTS[el].name}`, fn: () => { setLevel(el as El, 1); S.lessons.push('element'); toast(`Maren taught you ${ELEMENTS[el].name}.`, ELEMENTS[el].c); save(); reopen(); },
    });
  }
  const text = opts.length
    ? 'Magic is learned by using it and by facing it. But an old woman can save you some bruises. What would you learn?'
    : levelOf('ball') < 5 && !S.lessons.length
      ? 'Come back when your ball reaches mastery 5, and I will show you new shapes for your magic. Or learn them the hard way: let the creatures out there show you.'
      : 'Go and use what you know. Enemies who use other magic will teach you more than I can.';
  return { name: 'Old Maren', text, options: [...opts, { label: 'Farewell', fn: close }] };
}
