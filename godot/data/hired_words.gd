class_name HiredWords
## Whoever you pay to go with you (v0.169): what is said. The game is world/hired.gd.

# ---------------------------------------------------------------- in the guild's hall
const Q_COME := "Come with me."
const ASK := {
	"hobb": "Forty a day, and a day is a day out there, not in here. I stand in front. I don't kill much, so don't stand behind me waiting.",
	"lisbet": "Forty a day. You hit it, I hit it after you, and it doesn't get to you. That's the whole trade.",
	"brida": "Eighty. I stand between you and it, and nothing gets past me in a straight line. Throw a spell by my shield and I'll keep a bit of it for later.",
	"gorm": "Eighty. Freeze it or stun it or crack it. I do the rest.",
	"bastian": "Eighty, and I bring my own thread. I'll patch you as we go, and if you fall, I'll get you up. Once a day. After that you're a different trade's business.",
}
const ASK_OWN := {"brida": "Half, for you. The other half I'd spend here anyway.", "gorm": "Forty. For the soup."}
const ASK_LESS := "For you, half. And don't tell Odile, she'd write it down."
const ASK_MORE := "Double. You know why."
const DAY := "One day · {c}"
const DAYS := "{n} days · {c}"
const NO_MONEY := "That isn't enough, I'm afraid."
const HIRED := {
	"hobb": "Right. I'll fall in behind you on the road. If I go down, you pick me up. That's the only thing in the contract.",
	"lisbet": "Good. I'll catch you up outside. I don't walk through towns with this strung.",
	"brida": "Then we're off. Outside, I go in front. In the street, you do.",
	"gorm": "Good.",
	"bastian": "Let me get my bag. The big one.",
}
const Q_MORE := "Stay some days more."
const Q_ALONE := "I'll go on alone."
const PAID := {
	"hobb": "Paid is paid. {t} left, and none of it runs while we're sitting here.",
	"lisbet": "You've {t} of me left. In here it doesn't count.",
	"brida": "{t} left. It doesn't run while I'm sitting down.",
	"gorm": "{t}. I'm not in a hurry.",
	"bastian": "{t} of me left, and most of the thread.",
}
const SURE := "What's paid isn't given back. You know that."
const Q_SURE := "I know."
const BYE := {"hobb": "Suit yourself. Mind your back, then.", "lisbet": "As you like.", "brida": "Your road. Look behind you, then.", "gorm": "All right.", "bastian": "As you wish. Keep it clean."}
const OTHER := {"hobb": "You've got Lisbet. One's enough. Two and we trip over each other.", "lisbet": "You're with Hobb. I don't shoot past Hobb. He moves.", "brida": "You're already with somebody. I don't share a road by halves.", "gorm": "You've got one.", "bastian": "You've somebody already. If they come back in pieces, then you come to me."}
const HURT := {"hobb": "Not today. I had to be sewn. Ask me tomorrow.", "lisbet": "I can't draw it. Tomorrow, maybe.", "brida": "Bastian says tomorrow. Bastian has tied me to the bench.", "gorm": "Tomorrow. It itches.", "bastian": "I had to do it myself, with a mirror. Tomorrow."}
const SOUR := {"hobb": "I saw what you did. Find somebody else.", "lisbet": "No. I've got eyes, it's what I live off.", "brida": "I know that kind of thing. I grew up with it. Get away from this table.", "gorm": "I did that for a living once. I don't do it any more, and I don't watch it.", "bastian": "I mend people. I saw what you do with them. No."}

# ---------------------------------------------------------------- out there
const TALK := {
	"hobb": ["{t} left on the day. Say when.", "Quiet. I don't like it quiet. {t} left."],
	"lisbet": ["{t} left. Which way?", "Something's been through here. Hours ago. {t} left."],
	"brida": ["{t}. Whenever you say.", "You walk too much in the middle of the road. {t} left."],
	"gorm": ["{t}.", "It's quiet. That's fine. {t}."],
	"bastian": ["Show me that arm. ... It's fine. {t} left.", "Drink some water. {t}."],
}
const Q_ON := "Let's go on."
const Q_WAIT := "Wait here."
const Q_COME_ON := "Come on."
const Q_HOME := "Go back to the guild."
const STAYS := {"hobb": "I'll be here. Shout.", "lisbet": "Here, then.", "brida": "I don't move from here.", "gorm": "Waiting.", "bastian": "I'll sit, then."}
const LINES := {
	"dare": {"hobb": ["Over here! This way, you ugly thing!", "Me! Look at me!", "Come on, then! COME ON!"]},
	"echo": {"brida": ["That one was yours!", "Have a bit of this!"]},
	"break": {"gorm": ["Mine.", "Hold still."]},
	"heal": {"bastian": ["Hold still a moment. There.", "It stings. Good, it stings."]},
	"raise": {"bastian": ["No, no, no. Up. Not today.", "Breathe. BREATHE. That's it. That was the one for today."]},
	"dry": {"hobb": ["I've no voice left!"], "lisbet": ["That was the last good one!"], "brida": ["My arm's gone to sleep!"], "gorm": ["Tired."], "bastian": ["I've run out of thread!"]},
	"falls": {"hobb": ["Ah... I'm down...", "That's... the leg..."], "lisbet": ["I'm hit...", "Mage... here..."], "brida": ["Behind... no. Not behind me..."], "gorm": ["Oh."], "bastian": ["My bag... the small one..."]},
	"up": {"hobb": ["Good. That's the contract.", "Up. Where is it?"], "lisbet": ["Thanks. Don't look at me.", "I'm all right. I said I'm all right."], "brida": ["Right. Where were we."], "gorm": ["Again."], "bastian": ["Badly done, but it'll hold. Thank you."]},
	"solo": {"hobb": ["This one's yours. I'll be on the road."], "lisbet": ["Better alone, this. I'll wait."], "brida": ["I'll keep the road."], "gorm": ["I'll sit."], "bastian": ["I'll boil some water, just in case."]},
	"back": {"hobb": ["There you are."], "lisbet": ["Done? Good."], "brida": ["Whole? Good."], "gorm": ["Back."], "bastian": ["Let me look at you."]},
	"late": {"hobb": ["My day's nearly out."], "lisbet": ["I'm nearly done for today."], "brida": ["My day's nearly over."], "gorm": ["Nearly time."], "bastian": ["I'm due back soon."]},
	"over": {"hobb": ["That's my time. You know where I sit."], "lisbet": ["That's the day. See you at the board."], "brida": ["That's the day. I'll be at the table."], "gorm": ["Time."], "bastian": ["That's my day. Change that bandage."]},
	"home": {"hobb": ["Right. Mind how you go."], "lisbet": ["As you like."], "brida": ["Your road, then."], "gorm": ["All right."], "bastian": ["Keep it dry."]},
	"evil": {"hobb": ["No. No, I don't work for that. And they'll hear about it."], "lisbet": ["I saw that. Everybody's going to know I saw that."], "brida": ["I left a whole town so as not to see that again."], "gorm": ["No. I've done enough of those."], "bastian": ["I can't sew that up. And I won't keep quiet about it."]},
}
const LEFT_YOU := "{name} has gone, and is going to tell what you did."
const WOUNDED := "{name} has been carried back to the guild, badly hurt. The days left are lost."
const DOWN_HERE := "{name} is still on the ground. If you go now, that's the end of {name}."
const DEAD := "{name} is dead. You left without looking back."
const STRUCK := "The guild has crossed your name out, and taken back your badge."
const ENDS := "{name}'s time with you is over."

# ---------------------------------------------------------------- the guild, afterwards
const M_ONE := "You went out with somebody and came back without. I said there was one rule. The chair stays there, and you'll look at it. For three days everybody here charges you double. If it happens again, I take that badge off you myself."
const M_OUT := "You come back with whoever you left with. Twice, I've said it to you. There's nothing on that board for you."
const O_OUT := "He's told me not to serve you. And I wouldn't have."
const H_EMPTY := {"hobb": "Hobb's chair. Nobody sits in it.", "lisbet": "That was Lisbet's place.", "brida": "Her shield is on the wall. Nobody has moved it.", "gorm": "His stool. Nobody moves away from it now.", "bastian": "His bag is still open."}

const PROMPT := "Press {key} to talk to {name}"
const NOTE := "Hired: {name}, {t} left."

# F1
const F1 := [["Hobb, one day", "hobb"], ["Lisbet, one day", "lisbet"], ["Hobb on the ground", "down"], ["One left to die", "left"], ["Money for it", "money"], ["Brida", "brida"], ["Gorm", "gorm"], ["Bastian", "bastian"]]
