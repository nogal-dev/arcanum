class_name HushWords
## What is said in "The quarter that goes quiet" (v0.111, docs/capital-silencio.md), from Orsola's first words to what the
## quarter remembers. Who says it and when is in world/hush_talk.gd. Translations: i18n/hush.csv.

const STEPS := {
	"top": "Shut the key house on the top terrace. The Crown has sealed it: ask the avenue's guard, or break the seal yourself.",
	"mid": "Shut the key house on the middle terrace, by the avenue. Its wheel runs back when you let go.",
	"low": "Shut the last key house, on the low terrace. Orsola wants a word first.",
	"any": "Shut the key houses of the three terraces, from the top down.",
	"silent": "Something still sounds. Follow it.",
	"down": "The mill's floor has burst. Go down.",
	"calm": "Listen to the miller, and look at her book.",
	"yard": "They are all in front of the Wheel. The sergeant is waiting for you.",
}

# ---------- Orsola, at the Wheel
const EARLY := "The pipe under the lamps was cut with one of our tools. I know. Every tool in the city has our stamp on it. I don't know you well enough to say more. Do two jobs for anyone in the quarter, and come back."
const ASK := "Two jobs, and well done. Then I'll say what I can. Somebody here takes water from the spring. I signed a paper that says I won't give the name. It says nothing about you having ears."
const ASK_HOW := "What should I listen for?"
const HOW := "The spring reaches each terrace through a key house. Shut the three of them, from the top down, and the quarter stops. Whatever still sounds then doesn't use the keys. My people will leave you the doors open. Not the top one: that one has the Crown's seal."
const TAKE := "I'll shut the keys"
const KEYS_TOP := "Start at the top, up where the saws are. The seal on that door is the Crown's. Ask the avenue's guard, or don't ask."
const KEYS_MID := "The top is quiet. The next one is by the avenue. Its wheel runs back as soon as you let go. If you have nothing to hold it with, take Fenn."
const KEYS_LOW := "The last one is down by the wall. All the water that's left pushes there."
const WARN := "Wait, before you shut the last one. When it all stops, people will come out, and they'll want to hear what you say. With {n} jobs done here, they'll hear you. With four, they'd do what you asked of them. If you have something left to finish, finish it first."
const WARN_OK := "Before you shut the last one: when it all stops, people will come out, and they'll want to hear what you say. After all you've done here, they'd do what you asked of them. Think about what that is."
const READY := "I'm ready"
const LATER := "I'll finish something first"
const CALL_LOW := "Wait! A word before that one."

# ---------- the top key's seal
const SEAL := "{key}  Look at the seal"
const SEAL_WHO := "The Crown's seal"
const SEAL_ROLE := "lead, on a cord"
const SEAL_TEXT := "A lead seal with a tower on it, on a cord through both leaves of the door. The avenue's guard would know who can take it off."
const SEAL_BREAK := "Break it"
const SEAL_LEAVE := "Leave it"
const SEAL_BROKEN := "The seal gives way. Nobody has seen you. They will see the seal."
const GUARD_ASK := "The top key house? That's the Crown's seal, I can't touch it. The sergeant can. What do you want in there?"
const GUARD_WHY := "To hear who is stealing the water"
const GUARD_GOES := "She'll like that. I'll send for her. Go on up, she walks faster than you do."
const GUARD_WAIT := "The sergeant is on her way up to the top key house."
const ALDITH_SEAL := "The spring is the Crown's, and I've had lamps dying over it all year. If this finds me the thief, it's worth a bit of lead."
const ALDITH_BREAK := "Go ahead"
const ALDITH_DONE := "There. When you know who it is, I want to hear it from you."

# ---------- Fenn and the middle key
const FENN_HINT := "The middle wheel runs back on its own. It threw me across the room once. You need something that grips it: ice, roots, stone, sand, iron."
const FENN_OFFER := "The middle wheel? It runs back as soon as you let go. You turn it, and I'll hold it! Orsola never lets me hold anything."
const FENN_COME := "Come on, then"
const FENN_GO := "I know a short way!"
const FENN_HOLD := "I've got it! Go, go!"
const FENN_TIRED := "It's slipping!"
const FENN_PROUD := "I held it! Did you see me hold it?"

# ---------- the silence
const HUSHED := ["(They put a finger to their lips.)", "(They shake their head, and go on listening.)"]
const LINNET := "I haven't lost count, child. There's one that doesn't stop."
const DOWN := "{key}  Jump down"
const BURST := "The floor of the mill has burst!"

# ---------- the cellar
const TAP := "{key}  Open the tap"
const UP := "{key}  Climb out"
const LOOK := "{key}  Look at the book"
const CALLS := [
	[1.0, "Who are you? Never mind! If I stop, it all comes up!"],
	[6.0, "The taps! Open the taps! Give it somewhere to go!"],
	[24.0, "The crack! Put something in the crack!"],
]
const DRINK := "They would rather drink than bite. Now."
const WON := "The crack is quiet."
const BACK_IN := "Someone has dragged you out to the mill's doorstep."

const OSANNA_1 := "I thought it was the pipes. The Crown's pipes, old, losing water like everything the Crown has. Every night a bit more was missing. And it was that."
const OSANNA_1_ASK := "What is this place?"
const OSANNA_2 := "The Crown put up the price of the water three times in one year. Two workshops closed. When the third was about to, I went down one night with a saw and cut the pipe of the lamps. From here I share it out. Nobody looks at a mill that has stopped."
const OSANNA_2_ASK := "Who knows about it?"
const OSANNA_3 := "All of them. They all signed. It's in the book, on the desk. Look at it, go on. I'm not ashamed of the book. Of what came up through my floor, I am."
const OSANNA_3_END := "I'll look at it"
const OSANNA_READ := "The book is on the desk. It's all there."
const OSANNA_YARD := "They'll all be out there by now. What are you going to say?"
const OSANNA_YARD_ASK := "I don't know yet"

# ---------- the yard
const OUT_THERE := "The whole quarter is in front of the Wheel, and nobody is saying a word."
const ALDITH_ASK := "I was in the market when the hammers stopped. In eleven years I've never heard this quarter quiet."
const ALDITH_ASK_SEAL := {"aldith": "I broke a seal because you asked me to.", "me": "And there's a seal of the Crown's up there, on the ground. We'll come to that."}
const ALDITH_ASK_END := "So, mage. What is under that mill?"
const SAY := {
	"truth": "The whole truth: the cut pipe, and the paper they all signed",
	"osanna": "Osanna cut the pipe, on her own",
	"fix": "An old pipe has burst, and the Wheel is going to mend it",
}
const SAY_WAIT := "Give me a moment"
const NOT_YET := "The Wheel hasn't offered anything. It's a good thing to say, mage. But it isn't yours to promise. Not with {n} jobs done here."
const YARD_WAIT := "She didn't ask me. She asked you."
## What each says when you have spoken: [who, words, your button].
const ANSWERS := {
	"truth": [["gate_sergeant", "All of them.", "All of them"], ["gate_sergeant", "It can't have been easy to say that with them standing there. There will be a fine for every name on that paper. Nobody goes to a cell. That is as far as I can go, and I'm going that far because of you.", "Go on"], ["weaver", "I can't pay a fine, child. I could barely pay for the thread.", "Say nothing"]],
	"osanna": [["osanna", "That's right. Just me.", "Say nothing"], ["gate_sergeant", "One woman with a saw, and six workshops with water. If that's your word, I'll write it down. The mill stays shut, and she goes with me tonight.", "Go on"], ["wheel_master", "We all heard you, mage. We'll all remember it.", "Leave"]],
	"fix": [["gate_sergeant", "An old pipe. And the Wheel is paying for it?", "Look at Orsola"], ["wheel_master", "The Wheel is making the pipe. And lamps for the wall street, where there have never been enough. With our stamp on them, so that everyone knows whose they are.", "Go on"], ["gate_sergeant", "", "Farewell"]],
}
const FIX_ALDITH := {"aldith": "I broke a seal for you, mage, so I'd hear it from you. I've heard it. Burst. I'll remember the word.", "me": "And the seal up there burst too, I suppose. Good. I like it when things get mended."}
## Those who are still in the yard, right after.
const STILL_THERE := {
	"truth": ["Twelve names. That's all of us.", "Well. It's said.", "The hammers are back. That's something."],
	"osanna": ["We all heard you.", "I have work.", "She isn't even looking at us."],
	"fix": ["Old pipes burst. Everybody knows that.", "Did you see the sergeant's face? Don't look now. Did you see it?", "Listen. They're starting up again."],
}
const STILL_OSANNA := {"truth": "Don't look like that. I'd have said it myself, if I'd had any breath left.", "osanna": "Don't. It's all right.", "fix": "An old pipe. I've been called worse."}
const STILL_ALDITH := "I have what I came for. Good day, mage."
const STARTS := "The keys open again, from the top down."

# ---------- what is left of it
const CLOSED := {"weaver": "Closed. A fine from the Crown is nailed to the door.", "cutler": "Closed. A fine from the Crown is nailed to the door."}
const MILL_SHUT := "Shut by order of the Crown."
const FLOODED := "The cellar is full of water. Osanna says it will take days to go down."

## Said once, the first time you speak to them after it all.
const ONCE := {
	"truth": {
		"wheel_master": "You could have asked us first. We'd have said no, I suppose. Your work is still welcome here. Give us time for the rest.",
		"weaver": "I wove to the sound of the wheels. Now I listen to them, and my hands don't know where to go.",
		"potter": "I signed for my three kilns. I'd sign again. Here's your fire, and mind the tiles.",
		"founder": "A fine! I've paid it. In bells, if they'd let me.",
		"glassblower": "I signed with my best handwriting. Now it's in the Crown's archive.",
		"prover": "You stood there and said it. I test things that stand. I don't have to like them.",
		"wiredrawer": "Thirty years pulling wire and never a fine. Well. Now I have one, I might frame it.",
		"canteen_cook": "Soup's the same price. It's the only thing that is.",
		"gate_sergeant": "They aren't talking to you, are they? They don't talk to me either. You get used to it. You did right.",
		"urchin": "Did you say everything? Even the bit about signing? I couldn't have.",
		"master": "The whole truth, with all of them in front of you. That is what the Order hoped to hear. It is not always a comfortable thing to have said.",
		"warlock": "You told the guard where the pipe was cut before you told us. Next time, do it the other way round.",
	},
	"osanna": {
		"wheel_master": "I have a paper with twelve names on it, and you gave them one. Your work is still welcome here. You'll understand if the rest isn't.",
		"weaver": "She used to come up on Sundays, when nobody was looking, and listen to me weave.",
		"potter": "Three kilns on that water. I should have put my hand up. I didn't. You didn't either.",
		"founder": "Osanna. My mother taught her to use that saw.",
		"glassblower": "I've stopped singing. You'll have noticed. Or not.",
		"prover": "One woman against the whole quarter. I know which of the two broke.",
		"wiredrawer": "I pulled the wire for her pump. Nobody has asked me about it. Nobody is going to.",
		"canteen_cook": "I still put out her bowl. Force of habit.",
		"gate_sergeant": "She hasn't said another name. Not one. I've asked her every night. Makes you wonder, doesn't it?",
		"urchin": "Everybody says it was her. Everybody said it was me, too.",
		"master": "One name. The Order had expected all of them from you. We will not ask about it a second time.",
		"warlock": "One name for the guard, and eleven who owe you their silence. That is worth something. Next time, tell us first.",
	},
	"fix": {
		"wheel_master": "Come here. You lied to the guard's face for us, and you did it badly. There's a chair for you in this house whenever you want it.",
		"weaver": "Hear that? That's the mill. I have to count to thirteen now. I like it.",
		"potter": "I'm making the tiles for the mill's roof. No charge. Don't tell Hollis.",
		"founder": "The new pipe was cast here. The seam doesn't show. Go and look at it. You can't, it's under the street!",
		"glassblower": "Glass for the lamps of the wall street. I've blown twice as many panes as they need, just in case.",
		"prover": "I hit the new pipe with the Grandmother. It didn't notice.",
		"wiredrawer": "They wanted wire for the lamps. I sent it straight.",
		"canteen_cook": "Osanna eats here now, at noon, like everyone. I'd been leaving her bowl at the mill for years.",
		"gate_sergeant": "There are new lamps on the wall street. I walked under them last night. I haven't asked about the pipe again.",
		"urchin": "Wick lets me light the new ones by myself. All of them!",
		"master": "The lamps burn, and nobody has paid for it. The Order would have liked the truth as well. Next time, bring us both.",
		"warlock": "You covered for a whole quarter. They owe you, all of them. And we'd have liked to know where the pipe was before the Wheel mended it.",
	},
}
## And now and then, afterwards.
const AFTER := {
	"truth": {
		"wheel_master": ["We've paid. Most of us have. The rest pay a little every month."],
		"weaver": ["The loom's still in there. I go in and dust it."],
		"wheel_apprentice": ["Orsola says I'm not to be rude to you. So, good day."],
		"joiner": ["If it's about work, say so. If it isn't, I have work."],
		"dyer": ["Blue has gone up. Ask the Crown why."],
		"tanner": ["Everyone's paying something. I'm paying in hides."],
		"toolseller": ["Sorrel sold me the last knives. I haven't put them out yet."],
		"bargemaster": ["Less to load these days. Two houses less."],
		"wguard": ["Quiet round here, for a place with so much hammering."],
	},
	"osanna": {
		"wheel_master": ["The hammers? They have their reasons for stopping."],
		"weaver": ["I've lost count again. I'll wait until you've gone by."],
		"wheel_apprentice": ["I'm not supposed to stop sweeping when you come. Nobody told the others."],
		"joiner": ["Yes? No? Then I'll get on."],
		"dyer": ["Go on by. The colours don't mind you."],
		"tanner": ["Smells bad here, doesn't it? You can go somewhere else."],
		"toolseller": ["Tools for sale. Conversation isn't."],
		"bargemaster": ["The mill's dark. I steer by the bank now."],
		"wguard": ["Have you noticed it goes quiet wherever you walk? I used to think it was me."],
	},
	"fix": {
		"wheel_master": ["Listen to that mill. Years since we had flour of our own."],
		"weaver": ["Thirteen. Every time. Lovely."],
		"wheel_apprentice": ["I'm on the ladder with Wick on Thursdays. For the lamps!"],
		"joiner": ["I've made the mill a new door. The water had taken the old one off its hinges."],
		"dyer": ["I've dyed a cloth for Osanna. Green. She only wears green."],
		"tanner": ["Good day, mage! Mind the hides."],
		"toolseller": ["The saw? Not for sale. That one hangs in the Wheel now."],
		"bargemaster": ["Mind the mill wheel when you come down. It turns now!"],
		"wguard": ["The sergeant came down to look at the mill. She looked for a long time. Then she bought flour."],
	},
}

# ---------- her book, from the front
const PAGES := 3
const TURN_PAGE := "Turn the page"
const TURN_BACK := "Back to the first page"
const BOOK_PRICE := "Price of the water, a bucket a day"
const BOOK_PRICES := [["Spring", "2 coppers"], ["Harvest", "3 coppers"], ["Midwinter", "5 coppers"]]
const BOOK_GONE := ["Tilda, soap. Closed.", "The brothers Aske, leather. Closed.", "Linnet says she can last until spring."]
const BOOK_NEVER := "Not a third one."
const BOOK_SHARE := "What each one takes, in buckets a night"
const BOOK_NAMES := {"bell": "The foundry", "glass": "The glassworks", "tiles": "The kilns", "wire": "The wire house", "loom": "Linnet", "knives": "Sorrel"}
const BOOK_SIGN := "We know where it comes from, and we'll say nothing."
const BOOK_NIGHT := "Night"
const BOOK_IN := "Comes in"
const BOOK_OUT := "Goes out"
const BOOK_LOST := "Missing"
const BOOK_WHY := "Always at night. Old pipes?"
const BOOK_MORE := "More every night. Where does it go?"
const BOOK_MINE := "She was feeding six workshops, and something else that never signed."
