class_name DoorWords
## What is said in "The open door" (v0.118). Translations in i18n/door.csv.

const NAME := "The open door"
const STEPS := {
	"night": "Get to the mine unseen: what no light falls on, they don't see. Somebody has opened its door, and at dawn they leave with a crate.",
	"charge": "Stay by the quarrymen: whoever falls with nobody near doesn't get up. The outlaws have seen you, and they have come down for you.",
	"rook": "Decide what happens to the one by the door. Nobody is left standing, and he is sitting on his crate, waiting for what you have to say.",
	"asking": "Decide what happens to whoever has given up. Nobody is left standing.",
	"deal": "Thora is at the barrier, waiting to hear what there was. You have given Rook three nights.",
	"over": "Thora wants a word. It is over.",
}
const NOT_NOW := "Eight people are holding their breath at the barrier. Not now."
const NOT_IN := "Not with them at your back."
const SHUT := "Blocks from side to side, and two iron staples in each. It was shut from this side."
const DAWN := "Dawn"
const BACK := "You wake behind the barrier. They went down for you, and nobody saw them."

# ---- before
const D_CALL := ["Mage. Come here a moment.", "Come and look at this. Down there."]
const T_ASK_HIM := "Dunstan hasn't moved from the stakes since the sun came up. Ask him what he sees. He won't tell me."
const D_LOOK := "Look down there. Go on. ... Not one. I've been at it since the sun came up, and there isn't one left. They're stone, mage. They go where it's warm. If they aren't out here, it's because they've been able to get in."
const Q_IN := "Get in where?"
const Q_DOOR := "There's a front door in your barrier."
const D_IN := "The mine. We shut that door ourselves, twenty years back. Eleven blocks, and two staples in each, as long as my arm. I drove half of them. Stone doesn't take staples out. ... Stay until it's dark. If somebody's at it, he'll need a light to work by."
const D_IN_BEEN := "The mine. You've been in, I know; I saw you come out. I thought it was you who had opened it. It wasn't, was it? ... We shut that door ourselves, twenty years back. Two staples in each block, as long as my arm. Stone doesn't take staples out. Stay until it's dark. If somebody's at it, he'll need a light to work by."
const Q_STAY := "I'll stay."

# ---- the night, seen from the barrier
const V_LIGHT := "A light. By the wall."
const V_COUNT := {true: "Three fires. And seven of them. I count seven.", false: "Three fires. And twelve of them. I count twelve."}
const V_OPEN := "That's the door. They've got it open."
const T_NIGHT := "They've a crate loaded. By dawn they'll be gone, and that door stays open behind them, with whatever comes out of it. In the dark we'd break our necks on the ramp, and they'd hear us doing it. You, they might not."
const T_KNOW_YOU := "They're the ones you threw out of their camp. They know your face."
const T_FRIEND := "They say you drink with them. Then go down and drink with them, and come back with that door shut."
const Q_HOW := "How do I do that?"
const T_HOW := "What no light falls on, they don't see. So keep out of it. Don't run: down there a dropped nail sounds like a cart. A fire can be put out, and one of them will come and light it, and he'll have his back to you while he does. And if it goes wrong, shout. We're eight, and we've got picks."
const Q_GO := "I'm going down."
const WAIT := {
	"thora": ["Whenever you like. Before dawn, if you like."],
	"dunstan": ["If it's who I think it is... No. Nothing. Go."],
	"jory": ["I'm not shaking. It's the cold. Tonight it is the cold."],
	"berit": ["I've put the soup on. So that somebody comes back to something."],
	"ansel": ["You don't have to take the ramp. You can drop from this step wherever it's dark, all the way round. It's one step. I've done it drunk. They'll hear you land, if they're near."],
	"roald": ["If you shout, I'll hear you. And if I shout, they'll hear me in Hollowmere."],
	"merrin": ["Two at the foot of the ramp. Two at each fire. One walking about, and one up on our step, along the edge. One on a block, with the big lamp. And one at the door, by himself."],
	"aila": ["They're looking at the fire. Then they look at the dark, and there's nothing there. Have you noticed? I notice those things."],
}
const M_SEVEN := "One at each fire. One walking about, and one up on our step, along the edge. One on a block, with the big lamp. And one at the door, by himself. Nobody on the ramp."

# ---- the outlaws, by their fires
const CHATTER := [
	["He says one more staple.", "He said that an hour ago."],
	["Listen to it.", "I don't want to listen to it."],
	["Who's carrying the crate up?", "You. You lost."],
	["The ground's warm. Have you felt it?", "Don't tell me that."],
	["What do they want it for, in the city?", "It beats. They'll pay for anything that beats."],
	["Where's the lad with the bread?", "Up top. He'll be back before it gets light."],
	["He used to work here, you know.", "Then he knows why they shut it. I'd ask him. You ask him."],
]
const DOUSED := ["The fire! Who let it go out?", "That wind again, off the wall.", "Not again. I'm not getting up. ... I'm getting up."]
const RELIT := ["There. And don't touch it.", "Wet wood. Where does the wet come from, down here?", "There. I hate this place with the light off."]
const ALARM := ["Somebody's down here! Up! Everybody up!", "The mage! It's the mage! Up!", "There! In the dark, there! Up, all of you!"]

# ---- the charge
const NOW := "NOW! Everybody down! Everybody!"
const DOWN_IT := ["For the row!", "Mind the step! Mind the step!", "On the head! They've got heads, these!", "Get off our stone!"]
const TIED_ONE := ["Got this one. Hold still.", "I've tied up heavier things than you.", "Rope! Who's got the rope? ... I've got the rope."]
const FELL := "{name} is down. Go to them."
const DIED := "{name} is dead."
const THEY_SEE := {"thora": "Don't stop! Don't look, and don't stop!", "roald": "NO!", "jory": "Get up. Get up. Please get up."}
const TIPS := "If I don't get it, neither do they."

# ---- Rook
const ROOK_ROLE := "Outlaw, once a stonecutter"
const R_TAKEN := "Easy. I'm putting the bar down. There. ... You're the one who shut the mouths. Neat work, those wedges. I used to put wedges in this hill myself. Did they tell you that, up there? No. They wouldn't."
## (if the rock over the east mouth was broken to pieces, instead of split by its wedges)
const R_TAKEN_HALF := "Easy. I'm putting the bar down. There. ... You're the one who shut the mouths. You broke a good rock up there. All it wanted was water on the wedges. I used to put wedges in this hill myself. Did they tell you that? No. They wouldn't."
const R_FRIEND := "One of ours. They've told me about you. Hold the lamp a moment, will you? ... You come from up there. From the barrier. I was watching you all the way down the ramp. So say it, whatever they've sent you to say."
const Q_LISTEN := "What are you after?"
const R_OFFER := "Three nights. Give me three nights. I don't touch the slab; I'm not mad. Half of what comes out is yours, and nobody hears of it. And if you want to know how I know where every one of these staples goes, ask Dunstan."
const R_OFFER_BLOOD := "You've killed people of mine tonight, and here I am, still talking to you. Think what that's worth to me. Three nights. I don't touch the slab; I'm not mad. Half of what comes out is yours, and nobody hears of it. And if you want to know how I know where every one of these staples goes, ask Dunstan."
const Q_DEAL := "Three nights."
const R_DEAL := "Three. Not one more. ... Tell them there was nobody. They'll want to believe it, you'll see. Your half will be behind the old cart, by the wall."
const Q_FREE := "Go. And don't come back."
const Q_TIE := "Tie him up"
const Q_KILL := "Finish him"
const R_FREE := "Then I'll leave you the crate. It's too heavy to run with. Two whistles, and they'll follow me. They never ask."
const R_TIED := "The guards? From the capital? They'll be a week. ... Don't leave me with Dunstan. That's all I ask."
const R_SEEN := "Well. That was a lot of shouting for one crate. Half of it went down the hole, where it came from. ... I used to work here, did they tell you? No. They wouldn't. Go on, then. Say what it's going to be."
const R_WORK := "Three nights, mage. This is the first."
const TALK_ROOK := "Press {key} to talk"

# ---- when it is over
const COUNT := {true: "Seven. I make it seven. ... There were eight.", false: "Twelve. I make it twelve. ... There were thirteen."}
const COUNT_FREE := "That's them gone, up the rope. ... No. Wait. There's one still up there."
const UP_THERE := "There! Up there!"
const LET_HIM := "Let him run. Let him tell them there were eight of us."
const CUT := "He's cut the rope. ... He'll be going to tell somebody."
## (nobody saw you: by what you did with Rook)
const T_UNSEEN := {
	"tied": "They looked up from their fires, and there were eight of us standing round them with picks, and their Rook in a rope. Nobody even got up. I've never been so glad to be no use to anybody. ... Look at that crate. That's worth more than the whole row. Do you know what I can do with that? I can write two letters.",
	"free": "They went up that rope one after another, and they left the crate. Eight of us with a pick in our hands, waiting for a shout, and it didn't come. I've never been so glad to be no use to anybody. ... That crate is worth more than the whole row. Do you know what I can do with it? I can write two letters.",
	"dead": "They looked up from their fires, and there were eight of us standing round them with picks, and nobody at the door to tell them what to do. Nobody even got up. ... Look at that crate. That's worth more than the whole row. Do you know what I can do with that? I can write two letters.",
}
const T_SEEN := "Well. We came down. Twenty years without setting foot here, and we came down running. ... Half a crate. It's enough for one letter. There's a family that has been asking me for a year if they can come home."
const T_SEEN_DEAD := "Don't say anything. Not tonight. ... Half a crate. It's enough for one letter, to a family that has been asking me for a year if they can come home. The other letters I have to write are of another kind."
const T_ROOK := {
	"tied": "He stays with us until the guards come for him. Dunstan won't go near him. I haven't asked why.",
	"free": "And you let Rook go. I thought he was dead, you know. Twenty years I've thought so. ... He could always talk.",
	"dead": "Dunstan wants to bury the one by the door. Himself, he says. I've told him to sleep first.",
}
const T_DOOR := "The blocks go back tonight. All but one. Somebody will have to go in there one day and see what's making that noise, and it won't be any of us."
const Q_ROOK := "And the one by the door?"
const Q_TAKE := "Take the reward (+{xp} experience)"
const SHORT := {
	"dunstan": ["Nine blocks whole, and two broken. I know them. I know every one of them."],
	"jory": ["I'm standing at the bottom. Me. Look at the wall. Look how high it is."],
	"roald": ["It's a good floor. We cut it well, that floor."],
	"merrin": ["Don't talk to me now, I'm counting."],
	"aila": ["That was a good rope he cut."],
	"ansel": ["My knees know this place. They're telling me about it."],
}

# ---- the lie, and what came of it
const T_WELL := "Well?"
const Q_LIE := "There was nobody. Old fires."
const Q_TRUTH := "They're down there. Rook wants three nights."
const T_LIE := "Nobody. ... And the light?"
const Q_LIE2 := "A lamp somebody left burning. I put it out."
const T_LIE2 := "A lamp. ... Do you hear that? Nobody. Ansel, go to bed. Go on, all of you. Tonight we sleep."
const T_TRUTH := "Rook. ... Say that name again. No. Don't. ... Roald. Shout."
const HALF := "A lump of dark ore, wrapped in a quarryman's apron. It's warm. It beats."
const TAKE_HALF := "{key}  Pick it up"
const HALF_TOAST := "It beats in your pack, once every four seconds."
const LOOK := "Press {key} to look"

# ---- the piles of stones
const GRAVES := {
	"ansel": "ANSEL. He had chosen where to sit.",
	"roald": "ROALD. You could hear him from the road.",
	"merrin": "MERRIN. She counted us every night.",
	"aila": "AILA. She had a place to run to.",
}

# ---- the days after, by how it ended: whoever has nothing here says what they always say
const AFTER := {
	"unseen": {
		"thora": ["Two letters went off with the miller's cart. I've counted the days three times.", "That gap in the door is for you. Nobody else here is going to use it."],
		"jory": ["They never saw you? Not one of them? I'd have sneezed.", "I went right up to the door. In daylight. With Roald. And then we came back up."],
		"berit": ["The soup had gone cold when they came up. Nobody left any.", "Somebody is living in the end house. I've lent them a pan. I want that pan back."],
		"ansel": ["I sat up all night waiting for a shout. It's the best night I've had in a year.", "There'll be twelve of us in the row. I'll have to learn names."],
		"roald": ["I had the shout ready. Right here. I've still got it.", "They'd lit their fires on good block. On GOOD BLOCK."],
		"merrin": ["Eight went down, and eight came up. That's the only sum I like.", "There's one I'm missing. He's walking about out there with my number."],
		"aila": ["If you had shouted, I'd have come. I want you to know that. Last, but I'd have come.", "He cut the ladder. Who cuts a good rope?"],
	},
	"seen": {
		"thora": ["One letter. It's more than I wrote last year.", "They came down behind me. All of them. I didn't look round until I got to the bottom, in case they hadn't."],
		"jory": ["I hit a man. With a stone. He sat down and said ow, like anybody.", "It isn't the same as the others. The stone ones don't say anything."],
		"berit": ["He went down that ramp with those knees. With THOSE knees. I've told him what I think.", "I held the gate. By myself. With a broom."],
		"ansel": ["I ran down that ramp. Berit hasn't spoken to me since. It's wonderful.", "At my age you don't run. Well. Once."],
		"roald": ["They heard me, eh? They heard me in the capital. ... Sorry. I'm still shouting.", "I'd never hit anybody. It's softer than stone. I didn't like it."],
		"merrin": ["Eight went down, and eight came up. I counted them on the ramp, and then again by the fire."],
		"aila": ["I got the knife out of the drawer. It can stay on my belt for a while.", "I ran. The other way round from how I'd always planned it."],
	},
	"deal": {
		"thora": ["Nobody. I've slept two nights running. The whole night.", "You looked, and there was nobody. That's good enough for me."],
		"dunstan": ["Old fires, you said. ... How old?"],
		"jory": ["Thora has given me the night off. She's given everybody the night off."],
		"berit": ["He's snoring again. A year without hearing him snore."],
		"ansel": ["I sleep like a stone. Berit says I've started snoring again.", "I still sit by the stakes a while, at dusk. Out of habit."],
		"roald": ["I've nothing to shout about. It's a strange feeling."],
		"merrin": ["There's a light down there. I told Thora. She says that you looked."],
		"aila": ["Quiet, isn't it? I hate the quiet."],
	},
	"turned": {
		"thora": ["They came up by the ramp, at night, all together. Ansel was at the stakes. ... The door was open. You couldn't have known.", "He asked me if he could go to bed, and I said yes. And he sat there a while longer, out of habit."],
		"dunstan": ["Old fires. I should have gone down myself. That's all I think about. I should have gone down."],
		"jory": ["I was asleep. We were all asleep. It was the first week that we slept."],
		"berit": ["He heard them first. He always heard them first. He went to wake the others, and he didn't wake me."],
		"roald": ["I didn't shout. There wasn't time to shout."],
		"merrin": ["Seven. I count it again, and it's seven."],
		"aila": ["I ran. I had a place to run to, and I ran to it. He didn't have one."],
	},
}
## What they say of whoever isn't there any more, before anything else; and Merrin's sums.
const DEAD := {
	"thora": ["I've put the name at the top of the list. I can't seem to move it.", "I told them to come down. It was me who told them."],
	"jory": ["There's a pick in the shed that nobody picks up."],
	"berit": ["It was a good night, they all say. They say it very low."],
	"ansel": ["They're younger than me. They were all younger than me."],
	"roald": ["I shouted. I shouted the name, I mean. As if that was any use."],
	"aila": ["I had a place to run to. I've stopped looking at it."],
	"merrin": ["Eight went down. I've counted them every way there is."],
}
const B_ALONE := ["Thirty-one years. He used to pretend he was asleep. He was very bad at it.", "I've put out two plates again. I'll stop. One day I'll stop."]
const D_ROOK := {
	"tied": ["I go round the long way to the well. It's good for the legs.", "Has he said anything? That one, by the cart. ... No. It's just that he talks a lot."],
	"free": ["He was a good hand with a wedge. That's all I'm going to say.", "He'll be far away by now. He was always quick."],
	"dead": ["I made it deep. He never slept well, that one.", "I buried him with his bar. It was his. I'd recognise it anywhere."],
}
const ROOK_TIED := ["Soup. As if I'd been away for a week.", "Ask Dunstan what three knocks and one mean. Go on. Ask him, and watch his hands.", "A week, I said. They'll be a month. Nobody hurries for the quarry."]
const HOMES := {
	"hedda": ["I was nine when we left. I remember the door being bigger.", "Thora wrote that there was work, and that the beasts were shut in. I've come to see which of the two was true."],
	"wilmot": ["We left with a cart, and we've come back with a cart. It's a better cart.", "Somebody has been sweeping our doorstep all these years. Nobody will tell me who."],
}
const LOOKS := {
	"old_dead": "One plate out, and two cups. The chair by the wall still has the cushion on it.",
	"thora_dead": "Three beds. One of them is made, and nobody has sat on it since.",
	"thora_two": "Three beds, and two of them are made. The blankets are folded the way she folds paper.",
	"dunstan_seen": "Four hooks for lamps beside the door, and not one lamp. There is no dust on the hooks any more: he has been holding on to them.",
}
