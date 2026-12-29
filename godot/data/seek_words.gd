class_name SeekWords
## What Agda, Fitch, Osgood and those round them say (v0.179; the game is world/seek.gd). The papers themselves are in AdventurerWords.

const WHO := {
	"agda": {"id": "agda", "name": "Agda", "role": "Waits for the boats", "c": "#a8b8d8", "portrait": "agda", "x": 0, "y": 0},
	"fitch": {"id": "fitch", "name": "Fitch", "role": "Owes money", "c": "#d8b868", "portrait": "fitch", "x": 0, "y": 0},
	"osgood": {"id": "osgood", "name": "Osgood", "role": "Collects plants", "c": "#98c898", "portrait": "osgood", "x": 0, "y": 0},
	"pair": {"id": "pair", "name": "Crake and Mudge", "role": "Old friends of Fitch's", "c": "#c89878", "portrait": "collector1", "x": 0, "y": 0},
}
const P := {"agda": "[{key}] Talk to Agda", "fitch": "[{key}] Talk to Fitch", "pair": "[{key}] Talk to the two of them", "osgood": "[{key}] Talk to Osgood", "barrel": "[{key}] Knock on the barrel"}

const SHORT := {
	"agda": ["Look for Agda after dark, at the old jetty in the grass, in Hollowmere", "Look for Agda after dark, at the old jetty in the grass, in Hollowmere", "Look for Agda after dark, at the old jetty in the grass, in Hollowmere"],
	"fitch": ["Look for Fitch near the coach stop, in the quarry", "Look for Fitch near the coach stop, on the Cinder Road", "Look for Fitch near the coach stop, in the Galecrag"],
	"osgood": ["Look for Osgood on the monks' island of reeds, in the marsh", "Look for Osgood by the crack in the meadow, in the Galecrag", "Look for Osgood by the flooded cut, in the quarry"],
}
const SHORT_WAIT := "Wait with Agda"
const SHORT_HOME := "Walk Agda home"
const SHORT_COACH := "Take Fitch to the coach"
const SHORT_HIDE := "Tell the two of them that Fitch isn't here"
const SHORT_WAY := "Make Osgood a way out"
const SHORT_TALK := "Talk to Osgood"
## What the paper adds: where each was seen this time.
const LAST := {
	"fitch": ["He was seen getting off the coach at the quarry.", "He was seen getting off the coach on the Cinder Road.", "He was seen getting off the coach in the Galecrag."],
	"osgood": ["He asked how one gets to the monks' island.", "He asked how deep the crack in the Galecrag's meadow is.", "He asked if anything grows on the rock in the flooded cut."],
}

# ---------------------------------------------------------------- Agda

const A_MEET := ["Mind the third board, it gives. You've come about the boats? You're early. They light the lamps when they turn for home, and you see them from here.",
	"You again. Good. The last one who stood with me coughed the whole time.",
	"Somebody has moved the bank. It used to be nearer. Never mind: they know the way in."]
const Q_WAIT := "I'll wait with you"
const Q_LAKE := "Agda, there's no lake"
const Q_COME := "It's late. Come home"
const A_COME := "And who'd catch the rope?"
const A_SCARED := ["No lake? But then what is it that ... Who are you? I don't know you. Let go of my sleeve.", "You're one of those. They said that to my mother too. Go away."]
const A_GONE := "She has gone off into the dark. She won't have gone far."
const A_ENOUGH := "I want to go home now. No, not with you."
const A_WAITS := [["Four went out tonight. You count the lamps, and then you put the water on.", "There. One. Two. That's the Heron in front, he always has to be in front.", "Three. ... The fourth has stopped out there, over where Pell ploughs. He does that. He says it's where the big ones are."],
	["It smells of rain, and it won't rain. It hasn't for a long time, have you noticed?", "There they come. They don't make a sound, do they? They used to sing.", "Three. I'll leave the lamp lit for the other one."],
	["He asked me on this board. I said I'd tell him when he came in. I wanted him to think about it out there.", "One. Two. Three.", "It doesn't matter. I know what I'm going to say to him. I've had time to think of it."]]
const A_RAIN := "It rained on us the other day. The bank will be coming nearer now, you'll see."      # (once the bird has flown: Skies)
const A_BACK := ["Well. He isn't in tonight's. Give me your arm, the ground isn't what it was.", "That's all of them that are coming. Shall we?", "Tomorrow, then. Home. It's that way, I haven't lost my head."]
const A_ALONE := "Go on, then. Somebody has to stay."
const A_WALK := ["Slower. I've only the two legs.", "That's Pell's light. He was such a small boy.", "You didn't tell me I was wrong. They all tell me I'm wrong."]
const A_DOOR := ["Good night. If you see a lamp out there, shout.", "Wipe your feet. Oh, you're not coming in. Good night.", "Same time tomorrow. I'll save you the good board."]
const A_DAWN := "It's light. They'll have gone in somewhere else."
const A_IN := "Agda is home. Tell Odile."

# ---------------------------------------------------------------- Fitch, and the two

const EMPTY := ["Empty. It smells of herring.", "Empty. There was a cat in it."]
const HIC := "hic"
const F_MEET := ["Occupied! ... Oh. Are you with them? You're not with them. It was a horse. It was a very good horse, everybody said so, and it stopped to look at a bird.",
	"Not again. ... It's you! It was dice, this time. I'd have won it all back, I only needed another twenty-five.",
	"I know what you're going to say. It was a sure thing. There were two people selling it."]
const Q_GUILD := "Come with me to the guild. They won't touch you there"
const Q_HIDE := "Stay in there. I'll say I haven't seen you"
const Q_HOW := "How much do you owe?"
const F_HOW := "Twenty-five crowns. It isn't the money, they say. It's always the money. If somebody paid them ... No, no. I wouldn't ask. I'm only saying it out loud."
const F_LED := ["Is it me they're looking at?", "Walk between us. A bit wider, if you can.", "hic"]
const F_COACH := "On the same coach? With them? On the same bench?"
const F_FREE := "Have they gone? hic. Then I was never here, and neither were you. I'll pay you back. I say that to everybody, but to you I'm saying it slowly."
const F_PAID := "You've paid it? All of it? Nobody has ever ... I haven't got anything to give you. I can sweep. I'm very good at sweeping."
const T_MEET := "We're looking for a friend. Thin, a cap, hiccups when he's nervous. He owes us twenty-five crowns, and we'd like to tell him not to worry."
const T_AGAIN := "Seen him? We've plenty of time. He hasn't."
const Q_NO := "He isn't here. He left on the last coach"
const Q_PAY := "Here are his twenty-five"
const Q_LOOK := "I'll keep an eye out"
const T_NO := "On the last coach. ... Mudge, did you see him get on? Neither did I. But a mage wouldn't lie over twenty-five crowns, would they? We'll look down the road."
const T_PAY := "Look at that, it's all here. You're a good friend to have. If you ever need anybody found, we're cheap."
const T_LED := ["There he is. No hurry, Fitch. We'll walk with you.", "To the guild! Very sensible. We'll wait at the door.", "He has to come out some time. Everybody eats."]
const T_COACH := "After you, Fitch."
const F_IN := "Fitch is on the coach to the guild, and so are the other two. Tell Odile."
const F_OUT := "They've gone. Tell Odile you found nobody."
const F_CLEAR := "Fitch owes nobody anything. Tell Odile."
const T_DOOR := ["We're not doing anything. We're standing.", "He's in there. We can hear him from here. hic, every little while.", "It's a public street, this."]
const F_HALL := ["If I stand here, I can see the door and they can't see me. I've measured it.", "The one with the counter says I can stay until tomorrow. She's counted the spoons.", "Are they still out there? Don't look. ... Did you look?"]
const F_SWEEP := ["Every morning, from there to there. She pays me in soup, and what she doesn't pay me I can't lose.", "They asked me to hold a bet for them yesterday. I held the broom instead.", "Twenty-five. I've got four. It's going to take me a while, but I'm writing it down."]

# ---------------------------------------------------------------- Osgood

const O_CALLS := ["Hello! I'm not stuck! I'm on this side!", "You, there! Take your time! I have a sandwich!", "I'd wave, but I'm holding something delicate!"]
const O_NOT := "That one won't hold until I'm across. I'm not quick."
const O_COMES := "Oh, that will do nicely. One moment, I'm wrapping it up."
const O_ACROSS := "You came all the way over? Then it holds. After you. No, after me, I'm the one who gets lost."
const O_BOAT := "There's room for one in that, and I've fallen out of better."
const O_MEET := {
	"marsh": "The monks brought me over, very kind, and I forgot to ask about going back. Look. Sundew. It's in tears all day long, and the flies come to see what's the matter with it.",
	"crag": "Getting down was easy. It nearly always is. Look: a fern with no roots. It lives on what the crack breathes out. I put my hand in front of it and it turned round to look at me.",
	"quarry": "There was a plank. There isn't now. Look at this moss: it only grows on stone that somebody has cut. Whoever made that islet has been dead for three hundred years, and it still knows.",
}
const O_NO_MONKS := "A salter brought me over, very kind, and I forgot to ask about going back. Look. Sundew. It's in tears all day long, and the flies come to see what's the matter with it."      # (the monks have left: Knell)
const O_AGAIN := "Third time you've got me out. I've named a grass after you. It's nothing much to look at, but you can't get rid of it."
const Q_PLANT := "And now, home"
const O_THANKS := "Yes, yes. Straight home. ... What's that growing up there?"
const O_IN := "Osgood is out. Tell Odile."
const HERE := "The crack"
const LINES := {
	"earth": "The ledge groans, and comes up with him on it.", "steel": "A ladder grows down the wall of the crack, rung by rung.",
	"plant": "Vines go down the wall and wait for him to take hold.", "frost": "A ramp of ice sets in the crack. He tries it with one foot.",
	"wind": "The wind picks him up. He holds on to his sandwich.",
}
const NO := "Osgood says thank you, but that it was already uncomfortable enough."

# ---------------------------------------------------------------- at the counter

const AT := {
	"agda": "Ysolde says she came in on somebody's arm and slept until noon. {c}. She'll be out there again tonight. She has been for forty years.",
	"given": "He's in that corner. I've told the other two that the doorstep belongs to the guild and the street doesn't. {c}.",
	"hid": "Nobody? In the whole zone? ... You've got straw on your sleeve. There's no money for nobody.",
	"paid": "They came for their paper themselves, very polite. So there's no money in it, not for you. He's asked me if I have a broom.",
	"osgood": "He's been in to show me a leaf. I've got it here, he forgot it. {c}.",
}
