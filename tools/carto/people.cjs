// Render the game's people (villagers and the player's mage) with the Dungeon Cartographer's export mode (v880+).
// Usage: node tools/carto/people.cjs <path to cartografo.html> [out dir, default src/assets]
// Writes person-<name>.png: 140 x 140 px (70 px per square), seen from above, facing up, body centred, with real
// transparency and its shadow. The mage is the Cartographer's wizard without hat or beard, short dark hair, in each
// robe colour, for each race you can play; render.ts tints the staff gem (GEM there says where it is for each race).
// For Godot (an out dir under godot/), the mage comes without staff (Cartographer v899+), in three poses with three
// variants each: book (the grimoire floats over one hand), cast (the other hand forward, where the spell leaves) and
// run (the hands swinging), as mage-[race-]<robe>-<pose><variant>.png, the book in the right hand (the game mirrors
// the sprite for a left-handed mage). palms.json says where both hands are in each race's poses, in sprite pixels.
// With 'hands' after the out dir (v0.98, Cartographer v997+): only the poses with both hands on something, push (three
// variants) and carry (two), in every race, robe and cloak, added to what is there.
// With 'rest' (v0.107): only the mage with nothing in hand (the wizard's plain pose), as ...-rest1.png.
// With 'walk' [race] (v0.113.1): the calm walk and the two idle shifts, man and woman; with 'hips': where the belt is, in palms.json.
// With 'ground' [race | hired] (v0.199, Cartographer v1186+): sitting cross-legged on the ground, and on the way down.
// With 'women' (v0.110.1): the mage as a woman, everything there is of the man (portraits, poses, hands, rest, cloaks),
// as mage-f-[race-]<robe>...png (Cartographer v1022+). A race after it draws only that one, so the five can run side by side.
// With 'whole' [race] (Cartographer v1134+): the mage from the front down to the feet, man and woman, every robe and cloak, in
// whole/, all in one frame and at one scale; whole.json there says where the soles, the crown and the middle are.
const path = require('path');
const { openCarto, savePng } = require('./carto.cjs');
const [app, outDir = 'src/assets', ONLY, NAME] = process.argv.slice(2);  // ONLY 'portraits': only the dialogue portraits; 'foes': only FOES; 'guild': only GUILD; 'ash': only ASH; 'folk': only the villagers; 'quarry': only QUARRY; 'returned': only RETURNED; 'town': only TOWN and PASSERS (and a name after it: only that one); 'cloaks': only the mage in the Order's cloaks
if (!app) { console.error('Usage: node tools/carto/people.cjs <cartografo.html> [out dir]'); process.exit(1); }

const PEOPLE = [
  ['tobin', { t: 'npcCaptainTop', col: 'blue' }], ['maren', { t: 'npcElderWomanTop', col: 'blue' }], ['ysolde', { t: 'npcTavernMaidTop', col: 'red' }],
  ['pell', { t: 'npcFarmerTop' }], ['harl', { t: 'npcGuardTop', col: 'red' }], ['bram', { t: 'npcBoyTop', col: 'ochre' }],
  ['corbin', { t: 'npcMerchantTop', col: 'ochre' }], ['wenna', { t: 'npcFisherTop', col: 'green' }], ['ilse', { t: 'npcInnkeeperTop', col: 'blue' }],
  ['odo', { t: 'npcBardTop', col: 'red' }],
];
// People you fight (v0.65, Cartographer v931): seen from above and from the front, in foes/.
const FOES = [
  ['bandit', { t: 'npcBanditTop' }], ['thug', { t: 'npcThugTop' }], ['archer', { t: 'npcBanditArcherTop' }],
  ['assassin', { t: 'npcAssassinTop' }], ['chief', { t: 'npcBanditChiefTop' }], ['cultist', { t: 'npcCultistTop' }],
  // the night at the pit (v0.118): the one with a lantern, and Rook, who was a stonecutter and still wears the apron
  ['lookout', { t: 'npcBanditLookoutTop' }], ['rook', { t: 'npcQuarrymanTop', age: 'mature', beard: 'short', hairc: 'grey', hairs: 'long', qcap: 'scarfRed', tcol: 'green', held: 'none' }],
];
// Sitting on the ground (by a fire, or tied up), with empty hands; and the poses of those two.
const FOE_POSES = [
  ...FOES.map(([n]) => [n, 'sit', { npose: 'sit', held: 'none' }]),
  ...['1', '2'].map(v => ['lookout', `walk${v}`, { wpose: 'walk', wvar: v }]),
  ...[['walk1', 'walk', '1'], ['walk2', 'walk', '2'], ['pick1', 'pick', '1'], ['pick2', 'pick', '2'], ['cower', 'cower', '1']].map(([n, p, v]) => ['rook', n, { wpose: p, wvar: v }]),
];
// The stonecutters of Greystone Quarry (v0.117, Cartographer v1047+), in quarry/, each in every pose: walking, pushing, with
// the pick on the shoulder and coming down, a stone held back and let go, crouched with the arms over the head, and fallen.
// palms.json there says where the hand with the stone is. 'quarry' [name].
const QUARRY = [
  ['thora', { t: 'npcQuarrymanTop', sex: 'f', age: 'mature', hairs: 'bun', qcap: 'scarf', tcol: 'blue' }],
  ['dunstan', { t: 'npcQuarrymanTop', beard: 'big', hairc: 'black' }],
  ['jory', { t: 'npcQuarryApprenticeTop' }],
  ['berit', { t: 'npcQuarrymanTop', sex: 'f', age: 'old', hairs: 'bun', hairc: 'white', qcap: 'scarfRed', tcol: 'red' }],
  ['ansel', { t: 'npcQuarrymanTop', age: 'old', beard: 'big', hairc: 'white' }],
  ['roald', { t: 'npcQuarrymanTop', race: 'dwarf', beard: 'long', hairc: 'red' }],
  ['merrin', { t: 'npcQuarrymanTop', sex: 'f', race: 'halfling', qcap: 'scarfOchre', tcol: 'green' }],
  ['aila', { t: 'npcQuarrymanTop', sex: 'f', age: 'young', hairc: 'black', hairs: 'long', tcol: 'ochre' }],
  ['hauler', { t: 'npcQuarrymanTop', age: 'mature', beard: 'short', hairc: 'brown', tcol: 'green' }],      // (v0.119: takes the cart out, once there is stone to take)
];
// Those who come back to live in the row (v0.118): standing, and from the front. 'returned'.
const RETURNED = [
  ['hedda', { t: 'npcQuarrymanTop', sex: 'f', age: 'young', hairs: 'bun', hairc: 'red', tcol: 'green' }],
  ['wilmot', { t: 'npcQuarrymanTop', age: 'mature', beard: 'short', hairc: 'brown', tcol: 'blue' }],
  ['gerda', { t: 'npcShepherdTop', sex: 'f', age: 'old', hairc: 'white' }],      // (v0.120: the shepherd of the hill)
];
// The people of the Saltmarsh, in the Cartographer's own art since v0.127 (v1060+; Halla is a stand-in until hers arrives), in marsh/, in
// the poses the quests take, with their hands free; and those who stand about the village with their tools, beside the others. All with
// their portraits. 'marsh' [name].
const MARSH = [
  ['tilde', { t: 'npcSaltWorkerTop', sex: 'f' }], ['marl', { t: 'npcSaltWorkerTop', beard: 'big' }], ['perkin', { t: 'npcLanternBoyTop', age: 'young' }],
  ['gil', { t: 'npcCapitalCarterTop', age: 'young' }], ['nessa', { t: 'npcMarshFolkTop', sex: 'f', age: 'old' }], ['sanna', { t: 'npcMarshElderTop' }],
  ['wystan', { t: 'npcMarshBoatmanTop', mbuild: 'broad' }], ['abel', { t: 'npcLighthouseKeeperTop', age: 'old' }],
  ['corbin', { t: 'npcMerchantTop', col: 'ochre' }], ['lisle', { t: 'npcSmugglerChiefTop' }], ['smuggler', { t: 'npcMarshSmugglerTop' }],
  ['halla', { t: 'npcMarshWitchTop', wlamp: 'none' }],
];
const MARSH_STAND = [['sanna', {}], ['wystan', {}], ['abel', {}], ['shipmate', { t: 'npcSailorTop' }],
  ['cuthbert', { t: 'npcMarshMonkTop', age: 'old' }], ['bede', { t: 'npcMarshMonkTop', beard: 'big' }], ['odell', { t: 'npcMarshMonkTop', age: 'young' }]];      // (v0.128: the three of the hermitage)
// The farm on the Cinder Road (v0.133), in farm/, with the poses of the quarry's, and standing beside the others (Wenna's too, over the old one of 'folk'); stand-ins until the Cartographer has farm people that move. 'farm' [name].
const FARM = [
  ['wenna', { t: 'npcAshFarmerTop', sex: 'f', age: 'mature', hairs: 'bun', tcol: 'green' }], ['wat', { t: 'npcAshFarmerTop', beard: 'big', hairc: 'brown', fhat: 'straw' }],
  ['nell', { t: 'npcAshFarmerTop', sex: 'f', age: 'young', hairs: 'long' }], ['bess', { t: 'npcAshFarmerTop', sex: 'f', age: 'old', fhat: 'scarf' }], ['bryn', { t: 'npcAshFarmerTop', age: 'young', beard: 'short' }],
  // the ash gatherers (v0.134), whose faces are seen in their portraits only (their kerchief down)
  ['tansy', { t: 'npcAshGathererTop', sex: 'f', age: 'mature', tcol: 'red' }], ['odger', { t: 'npcAshGathererTop', age: 'old', beard: 'big', tcol: 'blue' }], ['joss', { t: 'npcAshGathererTop', age: 'young', hairc: 'black', tcol: 'green' }],
  // the foreman, under the buried village (v0.135)
  ['aldous', { t: 'npcForgeForemanTop' }],
];
// La Calma, over the Galecrag's cloud, in calma/, in the Cartographer's own art since v0.220 (v1158+), with the quarry's poses and their own. 'calma' [name].
const CALMA = [
  ['hesper', { t: 'npcCalmaElderTop' }], ['corin', { t: 'npcCalmaRoperTop' }], ['mirrie', { t: 'npcCalmaChildTop', sex: 'f', csize: 'nine', cdye: '0' }], ['isa', { t: 'npcCalmaChildTop', sex: 'f', csize: 'six', cdye: '5' }],
  ['wren', { t: 'npcCalmaWrenTop' }], ['dagny', { t: 'npcCalmaOldestTop' }], ['tove', { t: 'npcCalmaFolkTop', sex: 'f', age: 'mature', hairs: 'bun', hairc: 'brown', cdye: '1' }],
  ['ansgar', { t: 'npcCalmaFolkTop', age: 'mature', beard: 'big', hairc: 'blond', cdye: '2' }], ['brill', { t: 'npcCalmaFolkTop', sex: 'f', age: 'young', hairs: 'long', hairc: 'black', cdye: '5' }],
];
const C_POSES = [['haul1', { wpose: 'haul', wvar: '1' }], ['haul2', { wpose: 'haul', wvar: '2' }], ['tie', { npose: 'kneel', wpose: 'tie' }], ['twist', { wpose: 'twist' }], ['reach', { wpose: 'reach' }], ['hug', { npose: 'sit', wpose: 'hug' }], ['lap', { npose: 'sit', wpose: 'lap' }], ['kite', { wpose: 'kite' }]];
// Rimewater, at the foot of the frozen flood (v0.155), beside the others; stand-ins until the Cartographer has its people. 'rime' [name].
const RIME = [
  ['eskil', { t: 'npcQuarrymanTop', age: 'old', qcap: 'none', beard: 'big', tcol: 'blue' }], ['leif', { t: 'npcQuarrymanTop', age: 'mature', qcap: 'none', beard: 'short', hairc: 'red', tcol: 'green' }],
  ['gro', { t: 'npcMarshFolkTop', sex: 'f', age: 'old', tcol: 'blue' }], ['anders', { t: 'npcAshFarmerTop', age: 'mature', beard: 'big', hairc: 'blond', tcol: 'ochre' }],
  ['sunniva', { t: 'npcAshFarmerTop', sex: 'f', age: 'mature', hairs: 'bun', hairc: 'blond', tcol: 'red' }], ['ragna', { t: 'npcAshGathererTop', sex: 'f', age: 'mature', hairc: 'black', tcol: 'blue' }],
  // those who were in the ice (v0.156)
  ['solveig', { t: 'npcAshFarmerTop', sex: 'f', age: 'mature', hairs: 'bun', hairc: 'brown', tcol: 'blue' }], ['yrsa', { t: 'npcAshFarmerTop', sex: 'f', age: 'young', hairs: 'long', hairc: 'red', tcol: 'green' }],
  ['hemming', { t: 'npcAshFarmerTop', age: 'mature', beard: 'big', hairc: 'brown', fhat: 'straw', tcol: 'ochre' }],
  // the one who was missing, and Ragna's two lads (v0.157)
  ['torvald', { t: 'npcAshFarmerTop', age: 'young', hairc: 'blond', tcol: 'blue' }], ['hauler1', { t: 'npcAshGathererTop', age: 'young', hairc: 'brown', tcol: 'ochre' }], ['hauler2', { t: 'npcQuarrymanTop', age: 'mature', qcap: 'none', beard: 'short', hairc: 'black', tcol: 'blue' }],
];
const M_POSES = [['tied', { npose: 'sit', wpose: 'tied' }], ['held', { wpose: 'tied' }], ['water', { npose: 'water' }], ['sit', { npose: 'sit' }], ['seize1', { wpose: 'seize', wvar: '1' }], ['seize2', { wpose: 'seize', wvar: '2' }], ['raise', { wpose: 'raise' }], ['lantern', { mheld: 'lantern' }], ['pole1', { wpose: 'pole', wvar: '1' }], ['pole2', { wpose: 'pole', wvar: '2' }]];
const Q_POSES = [['', {}], ...['1', '2', '3'].flatMap(v => [[`walk${v}`, { wpose: 'walk', wvar: v }], [`push${v}`, { wpose: 'push', wvar: v }]]), ['idle2', { wpose: 'idle', wvar: '2' }],
  ['pick1', { wpose: 'pick', wvar: '1' }], ['pick2', { wpose: 'pick', wvar: '2' }], ['throw1', { wpose: 'throw', wvar: '1' }], ['throw2', { wpose: 'throw', wvar: '2' }], ['cower', { wpose: 'cower' }], ['down', { npose: 'down' }]];
// The guild of light in its tower (v0.66, Cartographer v927+): in guild/, portraits beside the others.
const GUILD = [
  ['porter', { t: 'npcDoorkeeperTop' }], ['healer', { t: 'npcArcaneHealerTop' }], ['archivist', { t: 'npcArchivistTop' }],
  ['master', { t: 'npcSchoolMasterTop' }], ['apprentice', { t: 'npcGuildApprenticeTop' }], ['artificer', { t: 'npcArtificerTop' }],
  ['grandmaster', { t: 'npcGrandMasterTop' }], ['astronomer', { t: 'npcAstronomerTop' }], ['guardian', { t: 'npcGuardianTop' }],
];
// The dark guild's people (v0.67): the Circle of Ash, in its catacombs under the ruined keep on Gallows Crag.
const ASH = [
  ['contact', { t: 'npcGuildContactTop' }], ['dark_apprentice', { t: 'npcDarkApprenticeTop' }], ['necromancer', { t: 'npcNecromancerTop' }],
  ['warlock', { t: 'npcWarlockTop' }], ['blood_sorcerer', { t: 'npcBloodSorcererTop' }], ['illusionist', { t: 'npcIllusionistTop' }],
  ['summoner', { t: 'npcSummonerTop' }], ['archmage', { t: 'npcDarkArchmageTop' }], ['blade', { t: 'npcArcaneBladeTop' }],
];
// The capital's people (v0.95): in town/, those you can talk to with a portrait beside the others.
const TOWN = [
  ['gate_sergeant', { t: 'npcCommanderTop' }], ['town_guard', { t: 'npcGuardTop', col: 'blue' }], ['innkeep', { t: 'npcInnkeeperTop', col: 'red' }], ['lamplighter', { t: 'npcElderManTop' }],
  ['town_baker', { t: 'npcBakerTop' }], ['herbalist', { t: 'npcApothecaryTop' }], ['town_smith', { t: 'npcSmithTop' }], ['bookseller', { t: 'npcLibrarianTop' }], ['tailor', { t: 'npcTailorTop' }],
  ['grocer', { t: 'npcMerchantTop', col: 'green' }], ['weigher', { t: 'npcScribeTop' }], ['bath_keeper', { t: 'npcHealerTop' }], ['carter', { t: 'npcCoachmanTop' }], ['bell_ringer', { t: 'npcMonkTop' }],
  ['fishwife', { t: 'npcFisherTop', col: 'blue' }], ['butcher', { t: 'npcButcherTop' }], ['juggler', { t: 'npcJesterTop' }], ['urchin', { t: 'npcUrchinTop' }],
  // the workshops' (v0.99)
  ['founder', { t: 'npcSmithTop', race: 'dwarf' }], ['wiredrawer', { t: 'npcMinerTop' }], ['potter', { t: 'npcVillagerFTop', col: 'red' }], ['glassblower', { t: 'npcSmithTop', race: 'elf' }],
  ['prover', { t: 'npcMercenaryTop' }], ['wheel_master', { t: 'npcArtificerTop' }], ['wheel_apprentice', { t: 'npcGuildApprenticeTop' }], ['bargemaster', { t: 'npcShipCaptainTop' }],
  ['dyer', { t: 'npcVillagerFTop', col: 'blue' }], ['weaver', { t: 'npcElderWomanTop' }], ['joiner', { t: 'npcCarpenterTop' }], ['tanner', { t: 'npcCobblerTop' }],
  ['toolseller', { t: 'npcMerchantTop', col: 'red' }], ['canteen_cook', { t: 'npcCookTop' }], ['cutler', { t: 'npcVillagerTop', col: 'blue' }],
  // the foundry's (v0.100)
  // (held 'none', v1037+: empty hands, for those who work with them)
  ['foundry_lad', { t: 'npcBoyTop', col: 'red', held: 'none' }], ['patternmaker', { t: 'npcElderWomanTop', col: 'green' }],
  // the glassworks' (v0.102)
  ['glass_girl', { t: 'npcGirlTop', col: 'blue', held: 'none' }],
  // the proving house's (v0.103)
  ['proof_hand', { t: 'npcVillagerTop', col: 'red' }],
  // the adventurers' (v0.168); stand-ins until the Cartographer has its own
  ['marshal', { t: 'npcWoodcutterTop', age: 'old', hairc: 'grey' }], ['odile', { t: 'npcScribeTop', sex: 'f', col: 'green' }], ['hobb', { t: 'npcMercenaryTop', col: 'red' }], ['lisbet', { t: 'npcHunterTop', sex: 'f' }],
  // (v0.171) the two who go up to rank C with you, and the house's surgeon
  ['brida', { t: 'npcMercenaryTop', sex: 'f', col: 'blue' }], ['gorm', { t: 'npcThugTop', race: 'orc', skin: 'green' }], ['bastian', { t: 'npcApothecaryTop', sex: 'm' }],
  ['garrod', { t: 'npcBountyHunterTop' }], ['corwen', { t: 'npcScribeTop', sex: 'm', col: 'brown' }], ['roswitha', { t: 'npcVillagerFTop', col: 'blue' }],
  // who drives Rusk's coaches out on the roads (v0.169)
  ['driver_f', { t: 'npcCapitalCarterTop', sex: 'f' }], ['driver_m', { t: 'npcCapitalCarterTop', age: 'young', beard: 'short' }],
  // those whose carts you see safe along the road (v0.174)
  ['bertil', { t: 'npcBakerTop', age: 'old', hairc: 'grey' }], ['hazel', { t: 'npcCapitalCarterTop', sex: 'f', age: 'old', hairc: 'grey' }], ['tobbe', { t: 'npcMerchantTop', age: 'young', col: 'blue' }],
  // those somebody is looking for, and the two who look for Fitch (v0.179)
  ['agda', { t: 'npcElderWomanTop', col: 'blue' }], ['fitch', { t: 'npcVillagerTop', age: 'young', col: 'ochre' }], ['osgood', { t: 'npcApothecaryTop', sex: 'm', age: 'old', col: 'green' }],
  ['collector1', { t: 'npcThugTop' }], ['collector2', { t: 'npcMercenaryTop', col: 'ochre' }],
  // the shut mill's (v0.111)
  ['osanna', { t: 'npcDairyTop', col: 'green' }],
  // Nit when he works at the glassworks or sweeps the foundry
  ['urchin_work', { t: 'npcUrchinTop', held: 'none' }],
];
const PASSERS = [
  ['villager', { t: 'npcVillagerTop', col: 'ochre' }], ['villager_f', { t: 'npcVillagerFTop', col: 'green' }], ['elder', { t: 'npcElderWomanTop' }], ['mother', { t: 'npcMotherBabyTop' }], ['courier', { t: 'npcCourierTop' }],
  // (those who come running with a bucket when the bell rings three, v0.114; keepsakes.py puts water in their buckets and other heads on three of them)
  ...['blue', 'ochre', 'green', 'red', 'green', 'blue', 'red'].map((col, i) => [`runner${i + 1}`, { t: 'npcDairyTop', col }]),
  ['monk', { t: 'npcMonkTop' }], ['noble', { t: 'npcNobleTop' }], ['sailor', { t: 'npcSailorTop' }], ['girl', { t: 'npcGirlTop' }], ['carpenter', { t: 'npcCarpenterTop' }],
];
const ROBES = { purple: '#6b4aa8', blue: '#3d6fb0', red: '#a83a3a', green: '#3d7a4a', teal: '#2f8a8a', black: '#2e2836', white: '#d8d2c4', gold: '#b48a3e' };
const RACES = ['human', 'elf', 'dwarf', 'halfling', 'orc'];
const MAGE = { t: 'npcWizardTop', hat: 'off', beard: 'none', hairs: 'short', hairc: '#4a3020' };
for (const r of RACES) for (const [k, col] of Object.entries(ROBES))
  PEOPLE.push([`mage-${r === 'human' ? '' : r + '-'}${k}`, { ...MAGE, col, ...(r === 'human' ? {} : { race: r }), ...(r === 'orc' ? { skin: 'green' } : {}) }]);

// How the mage wears her hair, by race.
const HER = { human: 'long', elf: 'long', dwarf: 'long', halfling: 'long', orc: 'bun' };
const CLOAKS = ['', 'order1', 'order2', 'order3', 'ash1', 'ash2', 'ash3'];

const GODOT = /godot/.test(outDir);
const POSES = ['book', 'cast', 'run'], VARS = ['1', '2', '3'];
const HANDS = [['push', '1'], ['push', '2'], ['push', '3'], ['carry', '1'], ['carry', '2']];

(async () => {
  const c = await openCarto(app);
  try {
    if (GODOT && (ONLY === 'foes' || ONLY === 'guild' || ONLY === 'ash' || ONLY === 'town' || ONLY === 'folk')) {
      const LIST = ONLY === 'folk' ? PEOPLE.filter(p => !p[0].startsWith('mage-')) : ONLY === 'foes' ? FOES : ONLY === 'ash' ? ASH : ONLY === 'town' ? [...TOWN, ...PASSERS] : GUILD;
      const fdir = ONLY === 'folk' ? outDir : path.join(outDir, ONLY), pdir = path.join(outDir, 'portraits');
      require('fs').mkdirSync(fdir, { recursive: true });
      for (const [name, spec] of LIST.filter(p => !NAME || p[0] === NAME)) {
        savePng(await c.call((C, s) => C.person(s, { px: 70 }), spec), path.join(fdir, `${name}.png`));
        if (PASSERS.some(p => p[0] === name) || /_work$/.test(name)) continue;
        savePng(await c.call((C, s) => C.person(s, { px: 640 }), { ...spec, t: spec.t.replace(/Top$/, 'Front'), face: 'on' }), path.join(pdir, `${name}.png`));
      }
      // (whoever you can hire, lying on the ground: v0.169)
      if (ONLY === 'town') for (const [name, spec] of TOWN.filter(p => ['hobb', 'lisbet', 'brida', 'gorm', 'bastian'].includes(p[0]) && (!NAME || p[0] === NAME))) savePng(await c.call((C, s) => C.person(s, { px: 70 }), { ...spec, npose: 'down' }), path.join(fdir, `${name}-down.png`));
      if (ONLY === 'foes') for (const [name, pose, o] of FOE_POSES.filter(p => !NAME || p[0] === NAME)) savePng(await c.call((C, s) => C.person(s, { px: 70 }), { ...FOES.find(p => p[0] === name)[1], ...o }), path.join(fdir, `${name}-${pose}.png`));
      console.log('wrote', LIST.length, ONLY);
      return;
    }
    if (GODOT && ONLY === 'marsh') {
      const front = async (name, spec) => savePng(await c.call((C, s) => C.person(s, { px: 640 }), { ...spec, t: spec.t.replace(/Top$/, 'Front'), face: 'on' }), path.join(outDir, 'portraits', `${name}.png`));
      for (const [name, spec] of MARSH.filter(p => !NAME || p[0] === NAME)) {
        for (const [pose, o] of [...Q_POSES, ...M_POSES]) savePng(await c.call((C, s) => C.person(s, { px: 70 }), { ...spec, held: 'none', mheld: 'none', ...o }), path.join(outDir, 'marsh', `${name}${pose ? '-' + pose : ''}.png`));
        await front(name, name === 'perkin' || name === 'wystan' ? spec : { ...spec, held: 'none', mheld: 'none' });
      }
      for (const [name, own] of MARSH_STAND.filter(p => !NAME || p[0] === NAME)) {
        const spec = { ...(MARSH.find(q => q[0] === name) || [])[1], ...own };
        savePng(await c.call((C, s) => C.person(s, { px: 70 }), spec), path.join(outDir, `${name}.png`));
        if (!MARSH.some(q => q[0] === name)) await front(name, spec);
      }
      console.log('wrote the marsh');
      return;
    }
    if (GODOT && ['farm', 'calma', 'rime'].includes(ONLY)) {
      for (const [name, spec] of ({ calma: CALMA, rime: RIME }[ONLY] || FARM).filter(p => !NAME || p[0] === NAME)) {
        const more = ONLY === 'farm' ? [['bar1', { wpose: 'bar', wvar: '1' }], ['bar2', { wpose: 'bar', wvar: '2' }], ['hide', { ahide: 'yes' }], ['hidebar1', { ahide: 'yes', wpose: 'bar', wvar: '1' }], ['hidebar2', { ahide: 'yes', wpose: 'bar', wvar: '2' }]] : [];
        if (ONLY === 'calma') more.push(...C_POSES.filter(q => q[0] !== 'kite' || name === 'wren'));
        const own = ONLY === 'calma' ? { held: 'none', cheld: 'none' } : { held: 'none' };
        if (ONLY !== 'rime') for (const [pose, o] of [...Q_POSES, ['sit', { npose: 'sit' }], ...more]) savePng(await c.call((C, s) => C.person(s, { px: 70 }), { ...spec, ...own, ...o }), path.join(outDir, ONLY, `${name}${pose ? '-' + pose : ''}.png`));
        savePng(await c.call((C, s) => C.person(s, { px: 70 }), { ...spec, held: 'none', ...(name === 'hesper' ? own : {}) }), path.join(outDir, `${name}.png`));
        savePng(await c.call((C, s) => C.person(s, { px: 640 }), { ...spec, held: 'none', t: spec.t.replace(/Top$/, 'Front'), face: 'on', ...(ONLY !== 'calma' ? { amask: 'neck' } : {}) }), path.join(outDir, 'portraits', `${name}.png`));
      }
      console.log('wrote them');
      return;
    }
    if (GODOT && ONLY === 'quarry') {
      const fs = require('fs'), dir = path.join(outDir, 'quarry'), file = path.join(dir, 'palms.json');
      fs.mkdirSync(dir, { recursive: true });
      const palms = fs.existsSync(file) ? JSON.parse(fs.readFileSync(file, 'utf8')) : {};
      for (const [name, spec] of QUARRY.filter(p => !NAME || p[0] === NAME)) {
        palms[name] = {};
        for (const [pose, o] of Q_POSES) {
          const full = { ...spec, held: 'none', ...o };
          savePng(await c.call((C, s) => C.person(s, { px: 70 }), full), path.join(dir, `${name}${pose ? '-' + pose : ''}.png`));
          if (/^(throw|pick)/.test(pose)) palms[name][pose] = (await c.call((C, s) => C.palms(s, { px: 70 }), full)).right;
        }
        if (name === 'jory' || name === 'berit') for (const [pose, o] of [['bucket', {}], ['bucket1', { wpose: 'walk', wvar: '1' }], ['bucket2', { wpose: 'walk', wvar: '2' }]])
          savePng(await c.call((C, s) => C.person(s, { px: 70 }), { ...spec, ...(name === 'berit' ? { held: 'none' } : {}), ...o }), path.join(dir, `${name}-${pose}.png`));
        if (name === 'dunstan') savePng(await c.call((C, s) => C.person(s, { px: 70 }), { ...spec, held: 'none' }), path.join(outDir, 'dunstan.png'));
        savePng(await c.call((C, s) => C.person(s, { px: 640 }), { ...spec, t: spec.t.replace(/Top$/, 'Front'), face: 'on' }), path.join(outDir, 'portraits', `${name}.png`));
      }
      fs.writeFileSync(file, JSON.stringify(palms, null, 1));
      console.log('wrote the quarry');
      return;
    }
    // whoever sat down behind the door of the covered gallery, twenty years ago (v0.120): in quarry/. 'signe'.
    if (GODOT && ONLY === 'signe') {
      savePng(await c.call((C, s) => C.person(s, { px: 70 }), { t: 'npcQuarrymanTop', sex: 'f', race: 'skeleton', qcap: 'scarf', tcol: 'blue', npose: 'sit', held: 'none' }), path.join(outDir, 'quarry', 'signe.png'));
      return;
    }
    if (GODOT && ONLY === 'returned') {
      for (const [name, spec] of RETURNED.filter(([n]) => !NAME || n === NAME)) {
        savePng(await c.call((C, s) => C.person(s, { px: 70 }), name === 'gerda' ? spec : { ...spec, held: 'none' }), path.join(outDir, `${name}.png`));
        savePng(await c.call((C, s) => C.person(s, { px: 640 }), { ...spec, t: spec.t.replace(/Top$/, 'Front'), face: 'on' }), path.join(outDir, 'portraits', `${name}.png`));
      }
      console.log('wrote those who came back');
      return;
    }
    if (GODOT && ONLY === 'women') {
      const only = process.argv[5], pdir = path.join(outDir, 'portraits');
      let n = 0;
      for (const [name0, spec0] of PEOPLE.filter(([n]) => n.startsWith('mage-'))) {
        const race = spec0.race || 'human';
        if (only && only !== race) continue;
        for (const cloak of CLOAKS) {
          const name = `${name0.replace('mage-', 'mage-f-')}${cloak ? '-' + cloak : ''}`;
          const spec = { ...spec0, sex: 'f', hairs: HER[race], staff: 'none', ...(cloak ? { cloak } : {}) };
          savePng(await c.call((C, s) => C.person(s, { px: 640 }), { ...spec, t: spec.t.replace(/Top$/, 'Front'), face: 'on' }), path.join(pdir, `${name}.png`));
          for (const end of ['', '-rest1']) savePng(await c.call((C, s) => C.person(s, { px: 70 }), spec), path.join(outDir, `${name}${end}.png`));
          for (const [pose, v] of [...POSES.flatMap(p => VARS.map(v => [p, v])), ...HANDS])
            savePng(await c.call((C, s) => C.person(s, { px: 70 }), { ...spec, wpose: pose, wvar: v, whand: 'right' }), path.join(outDir, `${name}-${pose}${v}.png`));
          n++;
        }
      }
      console.log('wrote', n, 'women', only || '');
      return;
    }
    if (GODOT && ONLY === 'whole') {
      const fs = require('fs'), only = process.argv[5], dir = path.join(outDir, 'whole'), PX = 320, frames = {};
      let n = 0;
      for (const [name0, spec0] of PEOPLE.filter(([n]) => n.startsWith('mage-'))) {
        const race = spec0.race || 'human';
        if (only && only !== race) continue;
        for (const cloak of CLOAKS) for (const her of [false, true]) {
          const name = `${her ? name0.replace('mage-', 'mage-f-') : name0}${cloak ? '-' + cloak : ''}`;
          const spec = { ...spec0, t: 'npcWizardFront', face: 'on', full: true, staff: 'none', ...(her ? { sex: 'f', hairs: HER[race] } : {}), ...(cloak ? { cloak } : {}) };
          savePng(await c.call((C, s, px) => C.person(s, { px }), spec, PX), path.join(dir, `${name}.png`));
          const at = `${race}-${her ? 'f' : 'm'}`;
          if (!frames[at]) frames[at] = await c.call((C, s, px) => C.personFrame(s, { px }), spec, PX);
          n++;
        }
      }
      fs.writeFileSync(path.join(dir, `frames-${only || 'all'}.json`), JSON.stringify(frames));
      console.log('wrote', n, 'whole mages', only || '');
      return;
    }
    // The mage with nothing in hand, arms by the sides (v0.107): the wizard's plain pose, in every race, robe and cloak.
    if (GODOT && ONLY === 'rest') {
      let n = 0;
      for (const [name0, spec0] of PEOPLE.filter(([n]) => n.startsWith('mage-'))) for (const cloak of ['', 'order1', 'order2', 'order3', 'ash1', 'ash2', 'ash3']) {
        savePng(await c.call((C, s) => C.person(s, { px: 70 }), { ...spec0, staff: 'none', ...(cloak ? { cloak } : {}) }), path.join(outDir, `${name0}${cloak ? '-' + cloak : ''}-rest1.png`));
        n++;
      }
      console.log('wrote', n, 'mages with free hands');
      return;
    }
    // The calm walk (three: step 1, 3, 2, 3) and the two ways of shifting a hand while standing (v0.113.1, Cartographer v1038+):
    // man and woman, every robe and cloak. A race after it draws only that one, so the five can run side by side.
    if (GODOT && ONLY === 'walk') {
      const only = process.argv[5];
      let n = 0;
      for (const [name0, spec0] of PEOPLE.filter(([n]) => n.startsWith('mage-'))) {
        const race = spec0.race || 'human';
        if (only && only !== race) continue;
        for (const cloak of CLOAKS) for (const her of [false, true]) {
          const name = `${her ? name0.replace('mage-', 'mage-f-') : name0}${cloak ? '-' + cloak : ''}`;
          const spec = { ...spec0, staff: 'none', whand: 'right', ...(her ? { sex: 'f', hairs: HER[race] } : {}), ...(cloak ? { cloak } : {}) };
          for (const [as, pose, v] of [['walk1', 'walk', '1'], ['walk2', 'walk', '2'], ['walk3', 'walk', '3'], ['rest2', 'idle', '2'], ['rest3', 'idle', '3']])
            { savePng(await c.call((C, s) => C.person(s, { px: 70 }), { ...spec, wpose: pose, wvar: v }), path.join(outDir, `${name}-${as}.png`)); n++; }
        }
      }
      console.log('wrote', n, 'walking mages', only || '');
      return;
    }
    // Sitting cross-legged on the ground (v0.199, Cartographer v1186+): the mage in every robe and cloak, man and woman, as ...-sit1..3 (where the
    // hands are) and ...-lower1..2 (on the way down). A race after it draws only that one; 'hired' instead, those who come with you for pay.
    if (GODOT && ONLY === 'ground') {
      const only = process.argv[5];
      let n = 0;
      if (only === 'hired') {
        for (const [name, spec] of TOWN.filter(p => ['hobb', 'lisbet', 'brida', 'gorm', 'bastian'].includes(p[0]))) for (const [as, npose] of [['sit', 'ground'], ['lower', 'lower']])
          { savePng(await c.call((C, s) => C.person(s, { px: 70 }), { ...spec, npose }), path.join(outDir, 'town', `${name}-${as}.png`)); n++; }
      } else for (const [name0, spec0] of PEOPLE.filter(([n]) => n.startsWith('mage-'))) {
        const race = spec0.race || 'human';
        if (only && only !== race) continue;
        for (const cloak of CLOAKS) for (const her of [false, true]) {
          const name = `${her ? name0.replace('mage-', 'mage-f-') : name0}${cloak ? '-' + cloak : ''}`;
          const spec = { ...spec0, staff: 'none', whand: 'right', ...(her ? { sex: 'f', hairs: HER[race] } : {}), ...(cloak ? { cloak } : {}) };
          for (const [as, pose, v] of [['sit1', 'rest', '1'], ['sit2', 'rest', '2'], ['sit3', 'rest', '3'], ['lower1', 'sitting', '1'], ['lower2', 'sitting', '2']])
            { savePng(await c.call((C, s) => C.person(s, { px: 70 }), { ...spec, wpose: pose, wvar: v }), path.join(outDir, `${name}-${as}.png`)); n++; }
        }
      }
      console.log('wrote', n, 'sitting', only || '');
      return;
    }
    // Where the hip is (the belt your grimoire hangs from), by race, into palms.json.
    if (GODOT && ONLY === 'hips') {
      const fs = require('fs'), file = path.join(outDir, 'palms.json'), palms = JSON.parse(fs.readFileSync(file, 'utf8'));
      for (const r of RACES) palms[r].hip = (await c.call((C, s) => C.palms(s, { px: 70 }), { ...MAGE, staff: 'none', ...(r === 'human' ? {} : { race: r }) })).hip;
      fs.writeFileSync(file, JSON.stringify(palms, null, 1));
      console.log('wrote the hips');
      return;
    }
    if (GODOT && ONLY === 'hands') {
      const fs = require('fs'), file = path.join(outDir, 'palms.json'), palms = JSON.parse(fs.readFileSync(file, 'utf8'));
      let n = 0;
      for (const [name0, spec0] of PEOPLE.filter(([n]) => n.startsWith('mage-'))) for (const cloak of ['', 'order1', 'order2', 'order3', 'ash1', 'ash2', 'ash3']) for (const [pose, v] of HANDS) {
        const spec = { ...spec0, staff: 'none', wpose: pose, wvar: v, whand: 'right', ...(cloak ? { cloak } : {}) };
        savePng(await c.call((C, s) => C.person(s, { px: 70 }), spec), path.join(outDir, `${name0}${cloak ? '-' + cloak : ''}-${pose}${v}.png`));
        const mine = palms[spec0.race || 'human'];
        if (!mine[pose + v]) mine[pose + v] = await c.call((C, s) => C.palms(s, { px: 70 }), spec);
        n++;
      }
      fs.writeFileSync(file, JSON.stringify(palms, null, 1));
      console.log('wrote', n, 'mages with their hands on something');
      return;
    }
    // The Sunward Order's cloak over the mage (v0.66.1, Cartographer v938): one per rank, in every race, robe and pose,
    // with its portrait: mage-<race->-<robe>-order<1..3>[-<pose><v>].png. With 'ash' after it, the Circle of Ash's (v941).
    if (GODOT && ONLY === 'cloaks') {
      const pdir = path.join(outDir, 'portraits');
      let n = 0;
      for (const [name0, spec0] of PEOPLE.filter(([n]) => n.startsWith('mage-'))) for (const cloak of (process.argv[5] === 'ash' ? ['ash1', 'ash2', 'ash3'] : ['order1', 'order2', 'order3'])) {
        const name = `${name0}-${cloak}`, spec1 = { ...spec0, cloak, staff: 'none' };
        savePng(await c.call((C, s) => C.person(s, { px: 640 }), { ...spec1, t: spec1.t.replace(/Top$/, 'Front'), face: 'on' }), path.join(pdir, `${name}.png`));
        savePng(await c.call((C, s) => C.person(s, { px: 70 }), spec1), path.join(outDir, `${name}.png`));
        for (const pose of POSES) for (const v of VARS)
          savePng(await c.call((C, s) => C.person(s, { px: 70 }), { ...spec1, wpose: pose, wvar: v, whand: 'right' }), path.join(outDir, `${name}-${pose}${v}.png`));
        n++;
      }
      console.log('wrote', n, 'cloaked mages');
      return;
    }
    if (GODOT) {
      const fs = require('fs'), palms = {};
      // The dialogue's portraits (v0.64): everyone seen from the front, the same model and clothes as from above, as big
      // as the Cartographer draws them (px up to 640 since v928); the mage without a staff, in every race and robe.
      const pdir = path.join(outDir, 'portraits');
      fs.mkdirSync(pdir, { recursive: true });
      for (const [name, spec] of PEOPLE) {
        const front = { ...spec, t: spec.t.replace(/Top$/, 'Front'), face: 'on', ...(name.startsWith('mage-') ? { staff: 'none' } : {}) };
        savePng(await c.call((C, s) => C.person(s, { px: 640 }), front), path.join(pdir, `${name}.png`));
      }
      console.log('wrote', PEOPLE.length, 'portraits');
      if (ONLY === 'portraits') return;
      for (const [name, spec] of PEOPLE.filter(([n]) => !n.startsWith('mage-'))) {
        const png = await c.call((C, s) => C.person(s, { px: 70 }), spec);
        savePng(png, path.join(outDir, `${name}.png`)); console.log('wrote', name);
      }
      for (const [name, spec0] of PEOPLE.filter(([n]) => n.startsWith('mage-'))) {
        const race = spec0.race || 'human';
        for (const pose of POSES) for (const v of VARS) {
          const spec = { ...spec0, staff: 'none', wpose: pose, wvar: v, whand: 'right' };
          savePng(await c.call((C, s) => C.person(s, { px: 70 }), spec), path.join(outDir, `${name}-${pose}${v}.png`));
          if (!palms[race]) palms[race] = {};
          if (!palms[race][pose + v]) palms[race][pose + v] = await c.call((C, s) => C.palms(s, { px: 70 }), spec);
        }
        console.log('wrote', name, 'in', POSES.length * VARS.length, 'poses');
      }
      fs.writeFileSync(path.join(outDir, 'palms.json'), JSON.stringify(palms, null, 1));
      return;
    }
    for (const [name, spec] of PEOPLE) {
      const png = await c.call((C, s) => C.person(s, { px: 70 }), spec);
      const out = path.join(outDir, `person-${name}.png`); savePng(png, out); console.log('wrote', out);
    }
  } catch (e) { console.error(String(e.message || e)); process.exitCode = 2; }
  finally { await c.close(); }
})();
