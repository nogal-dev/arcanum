class_name BanditData
## The outlaws (v0.65): people you fight, the first. Their camps, kinds, surrender and what each choice means.
## Physical attacks have no element (el ""): they hurt, but teach no magic. Only the cultist casts.

const FACTION := "outlaws"

## The kinds, with the same fields as WorldData.ENEMIES, plus person (sprite in assets/people/foes, portrait in
## assets/people/portraits) and faction. Forms of their own: strike (a short blow in front), shot (an arrow along a
## line, warned like a lance), stab (a lunge, then a blow).
const KINDS := {
	"bandit": {"id": "bandit", "name": "Bandit", "c": "#8a6a4a", "r": 13, "sp": 88, "hp": 40, "dmg": 9, "xp": 6, "person": "bandit", "faction": FACTION,
		"attacks": [{"el": "", "form": "strike", "cd": 1.6, "range": 60}]},
	"thug": {"id": "thug", "name": "Thug", "c": "#6a4a32", "r": 16, "sp": 66, "hp": 70, "dmg": 14, "xp": 7, "person": "thug", "faction": FACTION,
		"attacks": [{"el": "", "form": "strike", "cd": 2.3, "range": 72, "w": 30}]},
	"bandit_archer": {"id": "bandit_archer", "name": "Bandit archer", "c": "#5a7040", "r": 12, "sp": 74, "hp": 30, "dmg": 9, "xp": 6, "person": "archer", "faction": FACTION,
		"attacks": [{"el": "", "form": "shot", "cd": 2.1, "range": 430}]},
	"assassin": {"id": "assassin", "name": "Assassin", "c": "#3a3440", "r": 12, "sp": 122, "hp": 32, "dmg": 15, "xp": 8, "person": "assassin", "faction": FACTION, "hidden": true,
		"attacks": [{"el": "", "form": "stab", "cd": 2.4, "range": 170}]},
	"chief": {"id": "chief", "name": "Bandit chief", "c": "#7a3a2a", "r": 16, "sp": 82, "hp": 80, "dmg": 12, "xp": 16, "person": "chief", "faction": FACTION,
		"attacks": [{"el": "", "form": "strike", "cd": 1.4, "range": 66}, {"el": "", "form": "shot", "cd": 1.8, "range": 360}]},
	"cultist": {"id": "cultist", "name": "Cultist", "c": "#7a2a3a", "r": 12, "sp": 70, "hp": 34, "dmg": 10, "xp": 8, "person": "cultist", "faction": FACTION,
		"attacks": [{"el": "water", "form": "ball", "cd": 2.0, "range": 330}, {"el": "water", "form": "lance", "cd": 2.6, "range": 300}]},
}

## Camps: in a zone, one of its packs (by index) becomes a camp of people; the chief is its elite. A camp you break
## stays empty for BROKEN_DAYS days, then others move in. cult: the cultist's element.
const CAMPS := {
	"quarry": {"id": "quarry", "name": "The quarry camp", "pack": 7, "kinds": ["chief", "bandit", "thug", "bandit_archer", "bandit_archer"]},
	"marsh": {"id": "marsh", "name": "The reed camp", "pack": 8, "kinds": ["chief", "bandit", "assassin", "bandit_archer", "cultist"], "cult": "water"},
}
const BROKEN_DAYS := 3.0
## Where each stands when you arrive, by role: [squares from the fire, angle from the way in (the side facing the
## zone's entry)]. The chief by the fire, a sentry at the way in, archers on the edges, the assassin among the tents
## at the back, the cultist by a tent. The first bandit or thug keeps watch; others sit by the fire.
const SPOTS := {"fire": [1.0, 2.0], "watch": [4.2, 0.0], "edge": [3.4, 1.3], "tents": [2.8, 3.6], "tent": [2.4, PI]}
const ROLE := {"chief": "fire", "bandit_archer": "edge", "assassin": "tents", "cultist": "tent"}
## The sentry's shout: once one of the camp has seen you, the rest come ALARM_DELAY seconds later.
const ALARM_DELAY := 1.2
const ALARM_LINES := ["Intruder!", "To arms, lads!", "Mage on the road!"]

## Strike: how wide the blow is, and how long it warns. Shot: the arrow's line and warning. Stab: the lunge.
const STRIKE_W := 22.0
const STRIKE_T := .45
const SHOT_W := 7.0
const SHOT_T := .6
const STAB_PUSH := 640.0
const STAB_T := .3
## The assassin stays hidden (faint) until you are this near, or it strikes.
const HIDDEN_NEAR := 200.0

## Surrender: below YIELD_AT of their health, each may give up (YIELD_CHANCE, the chief less). While they yield,
## your magic doesn't touch them. Walk away (YIELD_LEAVE) and they slip off, nothing said.
const YIELD_AT := .3
const YIELD_CHANCE := .6
const YIELD_CHIEF := .35
const YIELD_LEAVE := 700.0
const SAY_SECS := 2.5
const YIELD_LINES := ["Enough! I yield!", "Mercy, mage, mercy!", "Don't kill me! I give up!"]
const YIELD_TALK := "Please... I've got nothing worth dying for. Let me go and you won't see me again. Or hand me in, if you must. Just don't..."
const CHIEF_TALK := "You've broken us. Fine. Do what you came to do, mage, but know the roads remember who was merciful."

## The three answers. Karma (what you are) and word (what people get to know), as in KarmaData.
## Let go: mercy. The folk of the roads like it a little less (it was a bandit), the outlaws like it.
## Hand in: tied up for the guards. Justice: the folk like it, the outlaws not.
## Finish: killing someone who gave up. Dark, and nobody likes it (word every faction takes as harm).
const SPARE := {"label": "Let them go", "karma": 3.0, "word": "good", "n": 12.0}
const BIND := {"label": "Tie them up for the guards", "karma": 1.0, "word": "bad", "n": 10.0}
const FINISH := {"label": "Finish them", "karma": -6.0, "word": "bad", "n": 18.0, "all": true}
const SPARE_LINE := "Thank you... thank you. I'm done with this, I swear."
const BIND_LINE := "{name} sits tied up, waiting for the guards."
const FINISH_TOAST := "You killed someone who had given up."

## Breaking a camp (its last fighter down, tied or gone): word of it, as harm to the outlaws, which the folk welcome.
const CAMP_WORD := 16.0
const CAMP_TOAST := "{camp} is broken."
## Outlaws who like you (their opinion where they are) leave you alone, until you strike one.
const FRIENDLY := "liked"
const FRIENDLY_BARKS := ["Easy, friend.", "One of ours. Go on.", "The chief speaks well of you."]
