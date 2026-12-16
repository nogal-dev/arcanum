import type { El, Form, MId, ElementDef, FormDef, ComboDef, Stat, Mile } from '../types';

// Element tree: base elements on the compass points, derived ones between their parents.
export const ELEMENTS: Record<El, ElementDef> = {
  fire: { id: 'fire', name: 'Fire', c: '#ff7a3d', kind: 'base', ang: -90, status: 'Burning', tag: 'Raw, relentless damage', desc: 'Each hit adds a stack of burning: up to 3 at first, more as fire mastery grows.', miles: [
    [3, 'Kindling', 'Burning lasts 50% longer.', 'Flashpoint', 'Each fire hit adds 2 stacks of burning instead of 1.', 'Burning lasts 50% longer, and each fire hit adds 2 stacks.'],
    [6, 'Stoke', 'Burning stacks 3 more times.', 'Inferno', 'Each stack of burning is 60% stronger.', 'Burning stacks 3 more times, and each stack is 60% stronger.'],
    [10, 'Combustion', 'Burning enemies explode when they die.', 'Backdraft', 'Every fifth fire hit on a burning enemy makes it explode.', 'Burning enemies explode when they die, and every fifth fire hit on one explodes it too.'],
    [15, 'Wildfire', 'Burning spreads to a nearby enemy every 2 seconds.', 'Embers', 'When burning ends, it jumps to two nearby enemies.', 'Burning spreads every 2 seconds, and jumps to two enemies when it ends.'],
    [20, 'Searing', 'Burning enemies take 20% more fire damage.', 'Cauterize', 'Fire hits on burning enemies have +25% critical chance.', 'Burning enemies take 20% more fire damage, and fire crits on them 25% more often.']] },
  steel: { id: 'steel', name: 'Steel', c: '#a9bccf', kind: 'derived', parents: ['fire', 'earth'], ang: -45, status: 'Sundered', desc: 'Enemies take 10% more damage from every hit.', miles: [
    [3, 'Honed', 'Steel hits deal 20% more damage to enemies at full health.', 'Keen edge', 'Steel hits have +15% critical chance.', 'Steel hits are 20% stronger on fresh enemies and crit 15% more often.'],
    [6, 'Shrapnel', 'Steel hits also strike a nearby enemy for 30%.', 'Piercing', 'Steel projectiles pass through one more enemy.', 'Steel pierces one more enemy and throws shrapnel at another.'],
    [10, 'Sunder', 'Sundered enemies take 30% more damage instead of 10%.', 'Rend', 'Sundered enemies bleed over time.', 'Sundered enemies take 30% more damage and bleed.'],
    [15, 'Magnetic', 'Steel projectiles curve toward enemies.', 'Lodestone', 'Steel hits pull nearby enemies toward the target.', 'Steel projectiles home in, and their hits pull enemies together.'],
    [20, 'Bladestorm', 'A sundered enemy that dies bursts into four blades.', 'Guillotine', 'Steel hits finish off enemies below 15% health (not bosses).', 'Steel executes weakened enemies, and sundered ones burst into blades.']] },
  earth: { id: 'earth', name: 'Earth', c: '#c99a66', kind: 'base', ang: 0, status: 'Staggered', tag: 'Heavy blows that stop enemies cold', desc: 'Hits 30% harder and briefly stuns.', miles: [
    [3, 'Heavy', 'Staggers stun 50% longer.', 'Anchor', 'Staggered enemies are slowed by 40%.', 'Staggers stun 50% longer, and staggered enemies are slowed by 40%.'],
    [6, 'Aftershock', 'Hitting a staggered enemy hits it again half a second later for 40%.', 'Quake', 'Hitting a staggered enemy shakes the ground around it for 30%.', 'Hitting a staggered enemy shakes the ground around it, then hits it again half a second later.'],
    [10, 'Tremor', 'Staggering an enemy also stuns the enemies next to it.', 'Crush', 'Earth deals 40% more damage to stunned and frozen enemies.', 'Staggers also stun the enemies around the target, and earth deals 40% more to stunned and frozen enemies.'],
    [15, 'Fault line', 'A staggered enemy that dies cracks the ground toward the next one.', 'Boulder', 'Every fourth earth hit deals triple damage.', 'Staggered enemies crack the ground when they die, and every fourth earth hit deals triple damage.'],
    [20, 'Petrify', 'Enemies staggered three times in five seconds turn to stone for 2 seconds.', 'Mountain', 'Staggered enemies take 25% more damage from everything.', 'Staggered enemies take 25% more damage, and three staggers in five seconds turn them to stone.']] },
  plant: { id: 'plant', name: 'Plant', c: '#6cc96a', kind: 'derived', parents: ['earth', 'water'], ang: 45, status: 'Rooted', desc: 'Roots enemies in place.', miles: [
    [3, 'Thorns', 'Rooted enemies take damage over time.', 'Bramble', 'Rooted enemies take 20% more damage.', 'Rooted enemies take damage over time and 20% more from everything.'],
    [6, 'Overgrowth', 'Roots last 50% longer.', 'Creep', 'Plant hits also root the nearest other enemy.', 'Roots last 50% longer and spread to the nearest enemy.'],
    [10, 'Sap', 'Hitting a rooted enemy heals you a little.', 'Bloom', 'A rooted enemy that dies heals you for 4%.', 'Rooted enemies heal you when hit and when they die.'],
    [15, 'Spores', 'A rooted enemy that dies roots everyone nearby.', 'Photosynthesis', 'Plant spells cost 30% less mana.', 'Plant spells cost 30% less, and rooted enemies spread spores when they die.'],
    [20, 'Grove', 'A rooted enemy that dies leaves a sapling that fights for you.', 'Strangle', 'Plant deals 40% more damage to rooted enemies.', 'Plant crushes rooted enemies, and saplings grow where they fall.']] },
  water: { id: 'water', name: 'Water', c: '#3f8cff', kind: 'base', ang: 90, status: 'Soaked', tag: 'A tide that builds to a crash', desc: 'Each hit soaks. At 3 layers, your next water hit crashes.', miles: [
    [3, 'Drench', 'Soaked lasts twice as long.', 'Splash', 'Water hits also soak enemies next to the target.', 'Soaked lasts twice as long, and water hits soak enemies next to the target.'],
    [6, 'Undertow', 'Soaked enemies are slowed by 25%.', 'Current', 'Water hits pull enemies toward you.', 'Soaked enemies are slowed by 25%, and water hits pull them toward you.'],
    [10, 'Conductive', 'Soaked enemies take 15% more damage from every element.', 'Pressure', 'Water crashes at 2 layers of soak instead of 3.', 'Soaked enemies take 15% more from everything, and water crashes at 2 layers.'],
    [15, 'Tidal', 'Every fifth water hit releases a wave around the target.', 'Geyser', 'Every seventh water hit erupts under the target for 150%.', 'Every fifth water hit releases a wave, and every seventh erupts as a geyser.'],
    [20, 'Riptide', 'A soaked enemy that dies soaks everyone nearby.', 'Healing tide', 'Defeating a soaked enemy heals you for 3% of your health.', 'Soaked enemies soak everyone nearby when they die, and heal you for 3%.']] },
  frost: { id: 'frost', name: 'Frost', c: '#8fdcff', kind: 'derived', parents: ['water', 'wind'], ang: 135, status: 'Chilled', desc: 'Slows enemies by 25%.', miles: [
    [3, 'Chill', 'Chilled enemies are slowed by 40% instead.', 'Numb', 'Chilled enemies attack 25% less often.', 'Chilled enemies are slowed by 40% and attack 25% less often.'],
    [6, 'Brittle', 'Chilled enemies take 25% more earth damage.', 'Shiver', 'Chilled enemies take 15% more damage from everything.', 'Chilled enemies take 15% more from everything and 25% more from earth.'],
    [10, 'Deep freeze', 'Chilling an enemy three times freezes it solid.', 'Flash freeze', 'Frost critical hits freeze the target for a second.', 'Three chills or one critical hit freeze an enemy solid.'],
    [15, 'Frostbite', 'Frozen enemies take damage over time.', 'Permafrost', 'Deep freeze and Flash freeze last 50% longer.', 'Deep freeze and Flash freeze last longer, and frozen enemies take damage over time.'],
    [20, 'Glacial', 'A frozen enemy that dies shatters into icy shards.', 'Absolute zero', 'Every tenth frost hit freezes everything near the target.', 'Every tenth frost hit freezes a crowd, and frozen enemies shatter when they die.']] },
  wind: { id: 'wind', name: 'Wind', c: '#dfe9ee', kind: 'base', ang: 180, status: 'Swept', tag: 'Fast, sharp and hard to pin down', desc: 'Faster, sharper spells that push enemies away.', miles: [
    [3, 'Gust', 'The push of wind\'s status on every hit is 60% stronger.', 'Gale', 'Wind spells fly and spread 25% faster.', 'Wind\'s status pushes 60% harder, and wind spells are 25% faster.'],
    [6, 'Tailwind', 'Casting wind gives you 20% movement speed for 2 seconds.', 'Draft', 'Each wind cast speeds up your other spells\' cooldowns by a fifth of a second.', 'Wind casts make you faster and speed up your other cooldowns.'],
    [10, 'Vortex', 'Wind hits pull nearby enemies toward the impact.', 'Updraft', 'Swept enemies are lifted off their feet, stunned for 0.4 seconds.', 'Wind pulls enemies together and lifts them off their feet.'],
    [15, 'Razor', 'Wind projectiles pierce one more enemy.', 'Shear', 'Wind hits have +20% critical chance.', 'Wind projectiles pierce one more enemy, and wind crits 20% more often.'],
    [20, 'Cyclone', 'Every tenth wind cast leaves a tornado.', 'Tempest', 'Every tenth wind cast releases a gale that hurls everything around you away for 200%.', 'Every tenth wind cast leaves a tornado and releases a gale.']] },
  lightning: { id: 'lightning', name: 'Lightning', c: '#ffe45c', kind: 'derived', parents: ['wind', 'fire'], ang: -135, status: 'Shocked', desc: 'Enemies take 25% more damage.', miles: [
    [3, 'Spark', 'Lightning hits jump to a nearby enemy for 30%.', 'Static', 'Lightning hits have +15% critical chance.', 'Lightning sparks to a nearby enemy and crits 15% more often.'],
    [6, 'Charged', 'Shock lasts 50% longer.', 'Jolt', 'Shocking an already shocked enemy stuns it briefly.', 'Shock lasts longer, and shocking it again stuns.'],
    [10, 'Conduit', 'Shocked enemies take 50% more damage instead of 25%.', 'Arc flash', 'Lightning hits on a soaked enemy jump to every soaked enemy nearby.', 'Shocked enemies take 50% more, and lightning races through soaked enemies.'],
    [15, 'Thunderclap', 'Every fifth lightning hit calls a bolt down from the sky.', 'Surge', 'Every fifth lightning cast is free and starts no cooldown.', 'Every fifth lightning hit calls a bolt, and every fifth cast is free.'],
    [20, 'Storm', 'Shocked enemies near each other zap one another.', 'Discharge', 'A shocked enemy that dies explodes in lightning.', 'Shocked enemies zap each other and explode when they die.']] },
  steam: { id: 'steam', name: 'Steam', c: '#f2c9c0', kind: 'derived', parents: ['fire', 'water'], ang: 0, status: 'Scalded', desc: 'Burns over time and weakens enemy attacks.', miles: [
    [3, 'Haze', 'Scalding lasts 50% longer.', 'Humid', 'Scalded enemies are soaked too.', 'Scalding lasts 50% longer and soaks its target.'],
    [6, 'Blister', 'Scalding deals 40% more damage over time.', 'Searing mist', 'Scalded enemies take 15% more fire and water damage.', 'Scalding burns 40% hotter, and scalded enemies take more fire and water damage.'],
    [10, 'Blind', 'A third of scalded enemies\' attacks fizzle.', 'Choke', 'Scalded enemies move 25% slower.', 'Scalded enemies are slowed, and a third of their attacks fizzle.'],
    [15, 'Cloudburst', 'Every sixth steam hit bursts into a scalding cloud around the target.', 'Lingering cloud', 'A scalded enemy that dies scalds everything near it.', 'Steam bursts every sixth hit, and scalded enemies spread it when they die.'],
    [20, 'Whiteout', 'Steam hits scald every enemy near the target.', 'Superheated', 'Steam deals 30% more damage to scalded enemies.', 'Steam scalds crowds and hits scalded enemies 30% harder.']] },
  sand: { id: 'sand', name: 'Sand', c: '#e0c48a', kind: 'derived', parents: ['earth', 'wind'], ang: 0, status: 'Scoured', desc: 'Enemies take 10% more damage and slow down.', miles: [
    [3, 'Grit', 'Scouring lasts 50% longer.', 'Dust', 'Sand hits also scour enemies next to the target.', 'Scouring lasts 50% longer and spreads to enemies beside the target.'],
    [6, 'Abrasion', 'Scoured enemies take damage over time.', 'Sandblast', 'Sand hits have +15% critical chance.', 'Scoured enemies are worn down over time, and sand crits 15% more often.'],
    [10, 'Quicksand', 'Scoured enemies are slowed by 40% instead.', 'Bury', 'Scouring an already scoured enemy stuns it briefly.', 'Scoured enemies are slowed by 40% and stunned when scoured again.'],
    [15, 'Dust devil', 'Every eighth sand cast leaves a whirling dust devil.', 'Dune', 'Every eighth sand cast also sends a wave of sand rolling forward.', 'Every eighth sand cast leaves a dust devil and sends a dune rolling.'],
    [20, 'Erosion', 'Every hit on a scoured enemy makes it take 5% more damage, up to 30%.', 'Sandglass', 'A scoured enemy that dies scours everything near it.', 'Scoured enemies erode with every hit and spread their scouring when they die.']] },
};
export const ELS = Object.keys(ELEMENTS) as El[];
export const BASE_ELS: El[] = ['fire', 'earth', 'water', 'wind'];

// Form tree: the ball starts everything; derived forms sit between their parents.
export const FORMS: Record<Form, FormDef> = {
  ball: { id: 'ball', name: 'Ball', kind: 'start', ang: -90, desc: 'A projectile that strikes the first enemy in its path.', miles: [
    [3, 'Swift', 'Balls fly 30% faster.', 'Pierce', 'Balls pass through one enemy.', 'Fast balls that pass through one enemy.'],
    [8, 'Split', 'Balls split in two on impact.', 'Scatter', 'Balls split into three in midair.', 'Balls split into three in midair, and each piece splits again on impact.'],
    [14, 'Ricochet', 'Balls bounce to another enemy once at full damage.', 'Bounce', 'Balls bounce three times, losing 25% each time.', 'Balls bounce three times at full damage.'],
    [21, 'Volley', 'Cast three balls in a fan.', 'Barrage', 'Cast five balls in a fan at 80% damage.', 'Cast six balls in a fan at full damage.'],
    [30, 'Meteor', 'Every sixth ball is huge and hits three times as hard.', 'Rapid', 'Ball cooldown is 25% shorter.', 'Every fourth ball is a meteor, and the cooldown is 25% shorter.']] },
  chain: { id: 'chain', name: 'Chain', kind: 'derived', parents: ['ball', 'lance'], ang: -30, desc: 'Strikes the enemy nearest your aim, then jumps to two more.', miles: [
    [3, 'Arc', 'Jumps to one more enemy.', 'Long arc', 'Jumps reach 40% further.', 'Jumps to one more enemy and reaches 40% further.'],
    [8, 'Fork', 'The first jump splits in two.', 'Double strike', 'The chain strikes its first target twice.', 'The first target is struck twice and the first jump splits.'],
    [14, 'Return', 'The chain comes back to its first target.', 'Leech', 'Each enemy the chain hits gives back 1 mana.', 'The chain returns to its first target and feeds you mana.'],
    [21, 'Overcharge', 'Each jump hits harder instead of weaker.', 'Storm chain', 'Two more jumps.', 'Two more jumps, each hitting harder than the last.'],
    [30, 'Web', 'Chained enemies share 20% of the damage any of them takes.', 'Static web', 'Chained enemies are stunned for 0.3 seconds.', 'Chained enemies share damage and are stunned.']] },
  lance: { id: 'lance', name: 'Lance', kind: 'base', ang: 30, desc: 'A line that grows from your gem toward your aim, piercing everything in its path.', miles: [
    [3, 'Reach', 'Lances are 30% longer.', 'Thrust', 'The first enemy hit takes 25% more damage.', 'Lances are 30% longer, and the first enemy hit takes 25% more.'],
    [8, 'Impale', 'The first enemy hit is pinned for a moment.', 'Skewer', 'Each enemy pierced makes the lance 15% stronger for the next.', 'The first enemy is pinned, and each enemy pierced strengthens the lance.'],
    [14, 'Twin', 'Fires two parallel lances at 75% damage.', 'Triple', 'Fires three parallel lances at 55% damage.', 'Fires three parallel lances at 75% damage.'],
    [21, 'Linger', 'The line hits again after a second, at half damage.', 'Recall', 'The lance snaps back along its line, hitting again at 70%.', 'The lance snaps back for 70%, then the line hits again after a second.'],
    [30, 'Sweep', 'Three lances sweep across an arc, each at 60% damage.', 'Seeker', 'Two extra lances, at 60% damage, fly at the nearest other enemies.', 'Three lances sweep across an arc and two more seek out other enemies, all at 60% damage.']] },
  wave: { id: 'wave', name: 'Wave', kind: 'derived', parents: ['lance', 'nova'], ang: 90, desc: 'A wide arc that rolls forward from you.', miles: [
    [3, 'Broad', 'Waves are 30% wider.', 'Swift wave', 'Waves travel 40% faster.', 'Waves are 30% wider and 40% faster.'],
    [8, 'Momentum', 'Waves carry enemies along with them.', 'Erode', 'Waves apply their status twice as long.', 'Waves carry enemies and leave long-lasting statuses.'],
    [14, 'Double', 'A second wave follows the first.', 'Fan', 'Waves roll out in three directions at 60% damage.', 'Three waves roll out, each followed by a second.'],
    [21, 'Crash', 'Waves burst when they reach the end of their path.', 'Rebound', 'Waves roll back toward you, hitting again for 60%.', 'Waves burst at the end, then roll back.'],
    [30, 'Tsunami', 'Waves grow larger the farther they travel.', 'Maelstrom', 'Waves leave a whirlpool where they end.', 'Waves grow as they travel and leave a whirlpool.']] },
  nova: { id: 'nova', name: 'Nova', kind: 'base', ang: 150, desc: 'A ring that spreads out from you, hitting everything it reaches.', miles: [
    [3, 'Wide', 'Radius is 25% larger.', 'Dense', 'Nova deals 25% more damage.', 'Radius is 25% larger and nova deals 25% more damage.'],
    [8, 'Echo', 'A second, weaker nova follows half a second later.', 'Recoil', 'Nova throws enemies away from you.', 'Nova throws enemies back, and a second nova follows.'],
    [14, 'Implode', 'Pulls enemies inward before it hits.', 'Shockwave', 'Nova stuns enemies for 0.4 seconds.', 'Nova pulls enemies in, then stuns them.'],
    [21, 'Ripple', 'Radius is 40% larger again.', 'Edge', 'Enemies near the edge of the nova take 50% more damage.', 'Radius is 40% larger, and the edge hits 50% harder.'],
    [30, 'Pulse', 'A weak nova pulses around you every 3 seconds on its own.', 'Supernova', 'Every fourth nova is twice as large and twice as strong.', 'Novas pulse on their own, and every fourth one is a supernova.']] },
  channel: { id: 'channel', name: 'Channel', kind: 'base', ang: 0, desc: 'Hold to pour a continuous stream of magic into the enemy you aim at. Drains mana while held.', miles: [
    [3, 'Steady', 'The stream reaches 20% further.', 'Focus point', 'The stream deals 20% more damage.', 'The stream reaches 20% further and hits 20% harder.'],
    [8, 'Intensify', 'The stream grows 10% stronger every second you hold it, up to 50%.', 'Siphon', 'Each stream hit gives back 2% of your mana.', 'The stream grows stronger as you hold it and feeds your mana.'],
    [14, 'Split stream', 'The stream also strikes a second enemy near the first.', 'Penetrate', 'The stream passes through its first target to the one behind.', 'The stream pierces its target and splits to another nearby.'],
    [21, 'Efficient', 'Every held spell (channel, orbit, beam, aura) drains 30% less mana.', 'Fluid', 'You move 30% faster while channelling.', 'Every held spell drains 30% less, and you move 30% faster while channelling.'],
    [30, 'Torrent', 'Every 3 seconds held, the stream surges for 300%.', 'Unbroken', 'While channelling, your other spells recover 30% faster.', 'The stream surges every 3 seconds, and your other spells recover faster.']] },
  shield: { id: 'shield', name: 'Shield', kind: 'base', ang: 0, desc: 'Raise a shield in front of you for a moment to block what is coming. Time it well; you cannot cast while it is up.', miles: [
    [3, 'Wide', 'The shield is 40% wider.', 'Lasting', 'The shield stays up 50% longer.', 'The shield is 40% wider and stays up 50% longer.'],
    [8, 'Reflect', 'Blocked projectiles fly back at enemies.', 'Absorb', 'Each block restores 3 mana.', 'Blocked projectiles fly back, and each block restores 3 mana.'],
    [14, 'Thorns', 'Enemies touching the shield take its damage.', 'Quick', 'The shield\'s cooldown is 30% shorter.', 'The shield hurts enemies touching it and its cooldown is 30% shorter.'],
    [21, 'Retort', 'After a block, your next spell deals 30% more.', 'Shatter', 'When the shield drops, it bursts for damage around it.', 'Blocks empower your next spell, and the shield bursts when it drops.'],
    [30, 'Aegis', 'When the shield drops, it flies forward as a wave.', 'Sanctuary', 'A perfect block makes you take 30% less damage for 3 seconds.', 'The shield flies forward when it drops, and perfect blocks protect you for 3 seconds.']] },
  orbit: { id: 'orbit', name: 'Orbit', kind: 'derived', parents: ['ball', 'channel'], ang: 0, desc: 'Hold to keep balls circling you; they strike every enemy they touch.', miles: [
    [3, 'Satellite', 'One more ball circles you.', 'Heavy orbit', 'Circling balls hit 30% harder.', 'One more ball, and all of them hit 30% harder.'],
    [8, 'Wide orbit', 'Balls circle 30% further out.', 'Twin rings', 'A second ring of balls circles the other way, closer in.', 'Two rings of balls, the outer one 30% wider.'],
    [14, 'Fling', 'Letting go hurls the circling balls outward.', 'Collapse', 'Letting go pulls nearby enemies toward you.', 'Letting go pulls enemies in, then hurls the balls at them.'],
    [21, 'Swift orbit', 'Balls circle 40% faster.', 'Shield', 'Circling balls destroy enemy projectiles they touch.', 'Faster balls that also block enemy projectiles.'],
    [30, 'Planetary', 'Circling balls are twice as large and hit twice as hard.', 'Gravity', 'Circling balls pull nearby enemies toward you.', 'Huge, heavy balls that pull enemies into their path.']] },
  beam: { id: 'beam', name: 'Beam', kind: 'derived', parents: ['lance', 'channel'], ang: 0, desc: 'Hold to fire a continuous ray toward your aim that pierces everything in its path.', miles: [
    [3, 'Focus', 'The beam deals 20% more damage.', 'Wide beam', 'The beam is 50% wider.', 'The beam is 50% wider and 20% stronger.'],
    [8, 'Long beam', 'The beam is 30% longer.', 'Ignite', 'The beam applies its status twice as long.', 'A longer beam that leaves long-lasting statuses.'],
    [14, 'Prism', 'The beam splits in two at its end.', 'Twin rays', 'Two parallel rays at 60% damage.', 'Two parallel rays at full damage, each splitting at its end.'],
    [21, 'Burn-in', 'Enemies kept in the beam take more damage the longer they stay, up to double.', 'Overheat', 'Every 2 seconds held, the beam flares along its whole line for 200%.', 'The beam builds up on its targets and flares every 2 seconds.'],
    [30, 'Sunbeam', 'The beam is three times as wide.', 'Lens', 'Beam hits have +25% critical chance.', 'A beam three times as wide that crits 25% more often.']] },
  aura: { id: 'aura', name: 'Aura', kind: 'derived', parents: ['nova', 'channel'], ang: 0, desc: 'Hold to surround yourself with a field that pulses against every enemy inside.', miles: [
    [3, 'Wider aura', 'The aura is 25% larger.', 'Potent', 'The aura deals 25% more damage.', 'The aura is 25% larger and 25% stronger.'],
    [8, 'Fast pulse', 'The time between aura pulses is 30% shorter.', 'Mana well', 'Each enemy a pulse hits gives back 1 mana.', 'Faster pulses that feed your mana.'],
    [14, 'Repel', 'Each pulse pushes enemies out.', 'Gravity well', 'Each pulse pulls enemies in.', 'Pulses alternate between pulling enemies in and throwing them out.'],
    [21, 'Ward', 'You take 15% less damage while holding an aura.', 'Swiftness', 'You move 20% faster while holding an aura.', 'While holding an aura you take 15% less damage and move 20% faster.'],
    [30, 'Sanctum', 'Each pulse heals you for 1% of your health.', 'Release', 'Letting go of the aura releases a nova for 300%.', 'Pulses heal you, and letting go releases a great nova.']] },
  trap: { id: 'trap', name: 'Trap', kind: 'derived', parents: ['ball', 'nova'], ang: 210, desc: 'Marks the ground at your aim; it erupts after a short delay.', miles: [
    [3, 'Quick', 'Traps erupt 40% sooner.', 'Wide trap', 'Traps are 30% larger.', 'Traps erupt sooner and cover 30% more ground.'],
    [8, 'Lie in wait', 'Traps wait up to 8 seconds for an enemy to step on them.', 'Afterburst', 'Traps erupt a second time for half damage.', 'Traps wait up to 8 seconds for an enemy to step on them, and erupt twice.'],
    [14, 'Pair', 'Place two traps per cast.', 'Triad', 'Place three traps around your aim at 60% damage.', 'Place three traps per cast at full damage.'],
    [21, 'Chain reaction', 'An eruption sets off nearby traps.', 'Imprinted', 'Trap eruptions apply their status twice as long.', 'Eruptions set off nearby traps and leave long-lasting statuses.'],
    [30, 'Minefield', 'Up to five traps wait for enemies, for up to a minute.', 'Trap storm', 'Every fourth trap cast also places traps under up to three enemies.', 'Traps wait up to a minute, and every fourth cast seeds traps under enemies.']] },
};
export const FORM_IDS = Object.keys(FORMS) as Form[];
/** Held forms run while you hold the button, draining mana each second instead of having a cooldown. */
export const HELD: Form[] = ['channel', 'orbit', 'beam', 'aura'];

export const isEl = (id: MId): id is El => id in ELEMENTS;
export const def = (id: MId): ElementDef | FormDef => isEl(id) ? ELEMENTS[id] : FORMS[id as Form];
export const color = (id: MId): string => isEl(id) ? ELEMENTS[id].c : '#b9a8ff';

/** Base mastery cap; the skipped choice of level L unlocks at L + DEEP, up to the deep cap. */
export const DEEP = 10;
export const baseMax = (id: MId): number => isEl(id) ? 20 : 30;
export const deepMax = (id: MId): number => baseMax(id) + DEEP;
export const milestoneLevels = (id: MId): number[] => def(id).miles.map(m => m[0]);
/** The options of a milestone: one or two [name, description] pairs. */
export const mileOpts = (m: Mile): [string, string][] => m.length === 6 ? [[m[1], m[2]], [m[3], m[4]]] : [[m[1], m[2]]];
export function choiceLevels(id: MId): number[] {
  const ms = milestoneLevels(id), out: number[] = [];
  for (let L = 1; L < baseMax(id); L++) if (!ms.includes(L)) out.push(L);
  return out;
}

/** Using an element or form also teaches these, at SPILL of the rate. */
export const SPILL = .25;
export const NEIGH: Record<MId, MId[]> = {
  ball: ['lance', 'nova', 'chain', 'trap', 'orbit'], lance: ['ball', 'nova', 'chain', 'wave', 'beam'], nova: ['ball', 'lance', 'trap', 'wave', 'aura'],
  channel: ['orbit', 'beam', 'aura'], shield: ['nova', 'channel'],
  chain: ['ball', 'lance'], trap: ['ball', 'nova'], wave: ['lance', 'nova'], orbit: ['ball', 'channel'], beam: ['lance', 'channel'], aura: ['nova', 'channel'],
  fire: ['steel', 'lightning', 'steam'], earth: ['steel', 'plant', 'sand'], water: ['plant', 'frost', 'steam'], wind: ['frost', 'lightning', 'sand'],
  steel: [], plant: [], frost: [], lightning: [], steam: [], sand: [],
};
/** Understanding needed before a base form can be cast; derived ones need both parents at this level. */
export const FORM_FIRST = 3, DERIVED_NEED = 5;

// Small upgrades offered two at a time at every non-milestone level. Cycled along the track.
type Opt = [number, Stat, string];
/** Each level's two options are the same kind of upgrade, so neither is the obvious pick:
 * raw power, status, how hits land, feel, and synergy. */
export const EL_POOL: [Opt, Opt][] = [
  [[.10, 'dmg', '{n} damage'], [.08, 'cdr', 'cooldown recovery with {n}']],
  [[.15, 'statusDur', '{s} duration'], [.10, 'statusStr', '{s} strength']],
  [[.10, 'crit', '{n} critical chance'], [.08, 'area', '{n} area']],
  [[-.06, 'mana', '{n} mana cost'], [.10, 'speed', '{n} spell speed']],
  [[.15, 'vsStatus', 'damage to {s} enemies'], [.10, 'combo', 'combo damage with {n}']],
];
export const FORM_POOL: [Opt, Opt][] = [
  [[.10, 'dmg', '{n} damage'], [.08, 'cdr', '{n} cooldown recovery']],
  [[.10, 'area', '{n} area'], [.10, 'range', '{n} range']],
  [[.10, 'crit', '{n} critical chance'], [.08, 'dmg', '{n} damage']],
  [[-.06, 'mana', '{n} mana cost'], [.10, 'speed', '{n} speed']],
  [[.08, 'crit', '{n} critical chance'], [.08, 'area', '{n} area']],
];
/** The shield only uses what a shield can use: recovery, width, mana, damage (Thorns, Shatter) and the status it leaves. */
export const SHIELD_POOL: [Opt, Opt][] = [
  [[.08, 'cdr', '{n} cooldown recovery'], [.10, 'area', '{n} width']],
  [[-.06, 'mana', '{n} mana cost'], [.10, 'dmg', '{n} damage']],
  [[.10, 'statusStr', 'strength of the status {n} leaves'], [.15, 'statusDur', 'duration of the status {n} leaves']],
  [[.06, 'cdr', '{n} cooldown recovery'], [.08, 'area', '{n} width']],
  [[.08, 'dmg', '{n} damage'], [-.05, 'mana', '{n} mana cost']],
];
export function options(id: MId, L: number): { v: number; stat: Stat; label: string }[] {
  const i = choiceLevels(id).indexOf(L), pool = isEl(id) ? EL_POOL : id === 'shield' ? SHIELD_POOL : FORM_POOL;
  const d = def(id), s = isEl(id) ? ELEMENTS[id].status.toLowerCase() : '';
  return pool[i % pool.length].map(([v, stat, t]) => ({ v, stat, label: `${v > 0 ? '+' : ''}${Math.round(v * 100)}% ${t.replace('{n}', d.name).replace('{s}', s)}` }));
}

// Combos between base elements. Where a pair has a derived element, the combo hints at it.
export const COMBOS: ComboDef[] = [
  { id: 'steam', name: 'Scald', a: 'fire', b: 'water', c: '#f2c9c0', desc: 'A burst of scalding steam that hurts everything around the target.' },
  { id: 'forge', name: 'Forge', a: 'fire', b: 'earth', c: '#a9bccf', desc: 'Superheated shrapnel bursts out and sunders nearby enemies.' },
  { id: 'overload', name: 'Overload', a: 'fire', b: 'wind', c: '#ffe45c', desc: 'A crackling explosion that hurls enemies away.' },
  { id: 'entangle', name: 'Entangle', a: 'water', b: 'earth', c: '#6cc96a', desc: 'Roots the target and enemies near it.' },
  { id: 'freeze', name: 'Freeze', a: 'water', b: 'wind', c: '#8fdcff', desc: 'Freezes the target solid for a moment.' },
  { id: 'sandstorm', name: 'Sandstorm', a: 'earth', b: 'wind', c: '#e0c48a', desc: 'Blinds nearby enemies so they stumble and stop attacking.' },
];
/** Discovering a combo reveals the derived element it hints at. */
export const COMBO_REVEALS: Record<string, El> = { steam: 'steam', forge: 'steel', overload: 'lightning', entangle: 'plant', freeze: 'frost', sandstorm: 'sand' };
export const comboFor = (a: El, b: El): ComboDef | undefined =>
  COMBOS.find(c => (c.a === a && c.b === b) || (c.a === b && c.b === a));

/** Base numbers per form. */
/** How fast each element's magic moves, as a change to spell speed: heavier elements move more mass and travel slower.
 * Wind is the fastest base element, then fire, water, and earth the slowest; each derived element sits between its two parents,
 * except lightning: made of the two fastest, it is the fastest of all.
 * Range stays the same: a slower spell just takes longer to get there. */
export const EL_SPEED: Record<El, number> = { wind: .15, fire: 0, water: -.12, earth: -.25,
  lightning: .25, frost: .015, steam: -.06, sand: -.05, steel: -.125, plant: -.185 };
export const FORM_BASE: Record<Form, { dmg: number; cd: number; mana: number }> = {
  // You start as a weak mage: firing nonstop empties your mana in about 10 seconds, so mana cost and regen choices matter.
  ball: { dmg: 14, cd: .8, mana: 9 }, lance: { dmg: 26, cd: 1.6, mana: 16 }, nova: { dmg: 16, cd: 3.5, mana: 20 },
  chain: { dmg: 13, cd: 1.2, mana: 12 }, trap: { dmg: 34, cd: 4, mana: 24 }, wave: { dmg: 18, cd: 2.2, mana: 16 },
  // Held forms: damage per tick, mana per second.
  // Shield: damage is for Thorns and Shatter; it lasts 0.6 s.
  shield: { dmg: 12, cd: 2, mana: 10 },
  channel: { dmg: 5, cd: 0, mana: 15 }, orbit: { dmg: 9, cd: 0, mana: 12 }, beam: { dmg: 7, cd: 0, mana: 20 }, aura: { dmg: 7, cd: 0, mana: 17 },
};

// ---------- element signatures: each element has a role, and each element-form pair its own behaviour around it ----------
// Roles: fire burst, lightning chains, steel single target, earth impact control, sand holding, frost slowing to freezing,
// plant snaring, water grouping, wind moving enemies, steam lingering damage. Control elements hit softer; damage elements
// control nothing. The same element does not do the same thing on every form: each pair is designed by hand (ball first).
// The ball is the simplest expression of each element; the bigger effects come with later forms (the water nova's
// whirlpool, the sand nova's prison, the plant trap's bursting roots, frost's freezing field, steam's lingering cloud).
export type ZoneKind = 'whirl' | 'cloud' | 'ice' | 'seed' | 'steam' | 'dust' | 'puff' | 'flame' | 'vines' | 'steamwall';
export interface BallSig {
  /** Damage and speed against the plain ball; projectile size. */
  dmg: number; speed: number; r: number;
  /** Splash around the impact: radius (the plain ball is 30) and share of the damage. */
  splash: number; splashPct: number;
  /** Extra enemies passed through; knockback and stun on a direct hit; a jump to another enemy (share of the damage). */
  pierce?: number; knock?: number; stun?: number; chain?: number;
  /** A splash in a cone behind the target instead of around it (reach), and a stronger status on the target (frost: how hard it chills). */
  cone?: number; chill?: number;
  /** What it leaves on the ground where it lands (or where it ends its flight). */
  zone?: ZoneKind;
  /** For the spellbook. */
  desc: string;
}
export const BALL_SIG: Record<El, BallSig> = {
  fire: { dmg: 1, speed: 1, r: 7, splash: 70, splashPct: .7, desc: 'Explodes on impact, hurting everything around it; only the enemy it hits catches fire.' },
  lightning: { dmg: 1.05, speed: 1.15, r: 6, splash: 0, splashPct: 0, chain: .6, desc: 'Strikes, then jumps to the nearest other enemy.' },
  steel: { dmg: 1.35, speed: 1, r: 6, splash: 0, splashPct: 0, pierce: 1, desc: 'A heavy slug: hits hardest, and punches through one enemy.' },
  earth: { dmg: 1.1, speed: .72, r: 10, splash: 0, splashPct: 0, knock: 300, stun: .35, desc: 'Slow and heavy: knocks back and briefly stuns what it hits.' },
  wind: { dmg: .85, speed: 1.45, r: 6, splash: 20, splashPct: .3, knock: 420, desc: 'Fast, and blasts the enemy it hits away.' },
  water: { dmg: .9, speed: 1, r: 8, splash: 0, splashPct: .55, cone: 125, desc: 'Splashes on through, hitting enemies in a cone behind its target.' },
  sand: { dmg: .8, speed: 1, r: 8, splash: 0, splashPct: 0, zone: 'dust', desc: 'Bursts into a puff of dust that slows enemies inside for a moment.' },
  frost: { dmg: .85, speed: 1, r: 7, splash: 0, splashPct: 0, chill: 2, desc: 'Chills its target hard: twice the usual slow.' },
  plant: { dmg: .85, speed: 1, r: 7, splash: 0, splashPct: 0, desc: 'Roots the enemy it hits, briefly.' },
  steam: { dmg: .85, speed: 1, r: 8, splash: 0, splashPct: 0, zone: 'puff', desc: 'Leaves a small puff of steam that scalds anyone in it for a moment.' },
};

/** Lances: a line that grows from the gem and pierces everything; each element plays with that line (along it, at its tip, behind it). */
export const LANCE_SIG: Record<El, { dmg: number; desc: string }> = {
  fire: { dmg: 1, desc: 'Leaves a strip of burning ground along its line for a couple of seconds.' },
  water: { dmg: .85, desc: 'A high-pressure jet: shoves everything it hits to the far end, bunching them at the tip.' },
  earth: { dmg: .95, desc: 'Cracks run out along the ground and stone spikes burst up behind them, one after another, stunning whatever they catch.' },
  wind: { dmg: .85, desc: 'A vacuum line that drags the enemies it hits toward you.' },
  lightning: { dmg: 1.05, desc: 'Forks at its tip, jumping to up to two more enemies nearby.' },
  steel: { dmg: 1.15, desc: 'Transmutation: steel blades burst from the ground along the line, each blade further along it hitting 20% harder than the one before.' },
  frost: { dmg: .9, desc: 'An icicle that pins the first enemy in a short freeze, and chills the rest.' },
  plant: { dmg: .85, desc: 'Leaves a line of thorny vines for a few seconds: anyone crossing it is briefly rooted.' },
  sand: { dmg: .9, desc: 'A sandblast that scours everything in the line at double strength.' },
  steam: { dmg: .9, desc: 'Leaves a wall of scalding steam along its line for a couple of seconds.' },
};

// ---------- control on strong creatures ----------
/**
 * Kinds of control: stuns (and staggers), freezes, roots and holds, and pushes and pulls.
 * Elites and bosses take less of each, and resist each kind more every time it lands on them; the resistance fades
 * when that kind is left alone for a while. So a control mage can keep a boss locked down by mixing kinds (frost,
 * then roots, then a stun), but not forever with one, and never three enemies at once. Normal creatures take it all.
 */
export type CC = 'stun' | 'freeze' | 'root' | 'move';
export const CC_KINDS: CC[] = ['stun', 'freeze', 'root', 'move'];
export const CC_NAME: Record<CC, string> = { stun: 'Stun', freeze: 'Freeze', root: 'Root', move: 'Push' };
export const CC_EL: Record<CC, El> = { stun: 'earth', freeze: 'frost', root: 'plant', move: 'wind' };
/** take: share of the control that lands when fresh (pushes have their own); step: resistance added by each one that lands;
 *  cap: the most resistance it can build; decay: resistance lost per second. */
export const CONTROL: Record<'elite' | 'boss', { take: number; moveTake: number; step: number; cap: number; decay: number }> = {
  elite: { take: .8, moveTake: .7, step: .12, cap: .6, decay: .1 },
  boss: { take: .45, moveTake: .3, step: .2, cap: .85, decay: .07 },
};

// ---------- how fast magic travels from the gem ----------
/**
 * Nothing starts out instant: a lance grows from your gem toward your aim, a nova and an aura's pulse spread out from you,
 * a channel's stream and a beam reach out to their length, a chain jumps from one enemy to the next. Spell speed makes
 * all of it faster. (An instant lance or nova is something mastery could grant later, not where a spell starts.)
 * Units per second; chain: seconds between jumps.
 */
export const TRAVEL = { lance: 1400, nova: 650, aura: 520, channel: 1100, beam: 1600, chainJump: .07, trapArm: .9 };
