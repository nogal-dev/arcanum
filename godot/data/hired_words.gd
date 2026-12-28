class_name HiredWords
## Whoever you pay to go with you (v0.169): what is said. The game is world/hired.gd.

# ---------------------------------------------------------------- in the guild's hall
const Q_COME := "Come with me."
const ASK := {
	"hobb": "Forty a day, and a day is a day out there, not in here. I stand in front. I don't kill much, so don't stand behind me waiting.",
	"lisbet": "Forty a day. You hit it, I hit it after you, and it doesn't get to you. That's the whole trade.",
}
const ASK_LESS := "For you, half. And don't tell Odile, she'd write it down."
const ASK_MORE := "Double. You know why."
const DAY := "One day · {c}"
const DAYS := "{n} days · {c}"
const NO_MONEY := "That isn't enough, I'm afraid."
const HIRED := {
	"hobb": "Right. I'll fall in behind you on the road. If I go down, you pick me up. That's the only thing in the contract.",
	"lisbet": "Good. I'll catch you up outside. I don't walk through towns with this strung.",
}
const Q_MORE := "Stay some days more."
const Q_ALONE := "I'll go on alone."
const PAID := {
	"hobb": "Paid is paid. {t} left, and none of it runs while we're sitting here.",
	"lisbet": "You've {t} of me left. In here it doesn't count.",
}
const SURE := "What's paid isn't given back. You know that."
const Q_SURE := "I know."
const BYE := {"hobb": "Suit yourself. Mind your back, then.", "lisbet": "As you like."}
const OTHER := {"hobb": "You've got Lisbet. One's enough. Two and we trip over each other.", "lisbet": "You're with Hobb. I don't shoot past Hobb. He moves."}
const HURT := {"hobb": "Not today. I had to be sewn. Ask me tomorrow.", "lisbet": "I can't draw it. Tomorrow, maybe."}
const SOUR := {"hobb": "I saw what you did. Find somebody else.", "lisbet": "No. I've got eyes, it's what I live off."}

# ---------------------------------------------------------------- out there
const TALK := {
	"hobb": ["{t} left on the day. Say when.", "Quiet. I don't like it quiet. {t} left."],
	"lisbet": ["{t} left. Which way?", "Something's been through here. Hours ago. {t} left."],
}
const Q_ON := "Let's go on."
const Q_WAIT := "Wait here."
const Q_COME_ON := "Come on."
const Q_HOME := "Go back to the guild."
const STAYS := {"hobb": "I'll be here. Shout.", "lisbet": "Here, then."}
const LINES := {
	"dare": {"hobb": ["Over here! This way, you ugly thing!", "Me! Look at me!", "Come on, then! COME ON!"]},
	"dry": {"hobb": ["I've no voice left!"], "lisbet": ["That was the last good one!"]},
	"falls": {"hobb": ["Ah... I'm down...", "That's... the leg..."], "lisbet": ["I'm hit...", "Mage... here..."]},
	"up": {"hobb": ["Good. That's the contract.", "Up. Where is it?"], "lisbet": ["Thanks. Don't look at me.", "I'm all right. I said I'm all right."]},
	"solo": {"hobb": ["This one's yours. I'll be on the road."], "lisbet": ["Better alone, this. I'll wait."]},
	"back": {"hobb": ["There you are."], "lisbet": ["Done? Good."]},
	"late": {"hobb": ["My day's nearly out."], "lisbet": ["I'm nearly done for today."]},
	"over": {"hobb": ["That's my time. You know where I sit."], "lisbet": ["That's the day. See you at the board."]},
	"home": {"hobb": ["Right. Mind how you go."], "lisbet": ["As you like."]},
	"evil": {"hobb": ["No. No, I don't work for that. And they'll hear about it."], "lisbet": ["I saw that. Everybody's going to know I saw that."]},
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
const H_EMPTY := {"hobb": "Hobb's chair. Nobody sits in it.", "lisbet": "That was Lisbet's place."}

const PROMPT := "Press {key} to talk to {name}"
const NOTE := "Hired: {name}, {t} left."

# F1
const F1 := [["Hobb, one day", "hobb"], ["Lisbet, one day", "lisbet"], ["Hobb on the ground", "down"], ["One left to die", "left"], ["Money for it", "money"]]
