class_name ColossusWords
## What is said in "A heap of stones" (v0.119) and with the quarry at work. Translations in i18n/quarry.csv.

const NAME := "A heap of stones"
const STEPS := {
	"down": "Go down to the bottom of the pit with the quarrymen.",
	"up": "Their stones open a crack across its back; when it glows, hit it there. From the front, its arms cover it.",
	"kneel": "It is on its knees: cover whoever is driving in the wedge. With your shield, with a blow when it raises its arm, or by standing where it looks.",
	"dry": "Wet the wedge before it gets up: water, steam or frost. Or cover whoever brings the bucket.",
	"over": "It is over, and Thora wants a word.",
}
const COUNT := "Wedges in it: {n} of 3."
const BACK := "You wake behind the barrier. They carried you up, and it didn't follow."
const LATER := "Later"

# ---- before
const T_CALL := ["Mage! We're going down. All of us.", "Come here. I've something to say, and I want to say it once."]
const T_FIRST := {
	"unseen": "I've been looking at that floor from up here for twenty years. There's nothing on it this morning. No beasts, no lanterns. Eight of us, and it's OURS. We're going down. All of us, Berit too, she's shut the house. ... Come with us. In case.",
	"seen": "We went down at night, running, and I didn't see a thing. I want to see it by daylight. My own floor. We're going down, all of us. ... Come with us. In case.",
	"dead": "We paid for that floor. I'm not going to leave it lying there. Today we're going down by daylight, those of us who are left, and we're going to cut stone. ... Come with us. In case.",
	"turned": "There's something walking about down there. Since yesterday. Bigger than the mouth it came out of. Merrin thought it was a heap of stones. ... I'm not waiting for that one behind a row of stakes. I waited once. We're going down today. Berit isn't coming. She hasn't come out of the house since Ansel.",
}
const Q_GO := "I'm coming with you."
const Q_READY := "What are you taking?"
const T_READY := "What we've got. Picks, wedges and a bucket. It's what we've always gone down with."
const T_AGAIN := "It's still down there, and so are the wedges we put in it. Whenever you can stand."
const Q_AGAIN := "Let's go down."

# ---- the heap
const V_LOOK := "Look at this! Squared, all of it! And with our marks on!"
const V_NEVER := {
	"dunstan": "We never stacked any there.",
	"thora": "Who stacked that there?",
}
const V_PICK := "Well, somebody did. It's good stone."
const V_UP := "Back! Everybody get back!"
const V_SAME := "There! Where the pick went in! Everybody at the same place!"
const V_SAME_UP := "It's got a crack across the back! Everybody at the same place!"
const NOTHING := "Stone against stone. Your magic does nothing to it."
const ARMS := "Its arms are in the way"
const OPEN := ["It's open! Hit it there!", "Look at that light! Now, mage!", "There! There! It's open!"]
const RUNS := ["I'm going! Cover me!", "Out of the way! I've got the wedge!", "Hold it there! I'm going in!"]
const IN := ["It's in! Water! WATER!", "It's in to the head! Wet it!"]
const BUCKET := "Coming! Mind the bucket!"
const NO_BERIT := "The bucket! Who's got the bucket?"
const J_BUCKET := "Berit isn't here. ... I'll go. I'll go!"
const LOST := "It has shaken the wedge out."
const SWELLS := ["One in. It has felt that.", "Two. Listen to it creak.", "Three. Everybody get back."]
const COVERED := "Covered!"
const STOPPED := "Stopped!"
const SPLIT := "It's going! Get away from it!"

# ---- when it is over
const T_OVER := {
	"all": "Eight. Merrin says eight, and I've counted them as well. ... Do you know what it was made of? Ours. All of it. Every block we ever left down here. It had got up and gone for a walk with our marks on its back. ... Well. Somebody get a cart. That's three weeks' work, and it's already squared.",
	"some": "That's all of us who came down, on our feet. ... Do you know what it was made of? Ours. All of it. Every block we ever left down here, with our marks on. Some of those marks are Ansel's, and Roald's, and people's you never met. ... Get a cart, somebody. Not one of those stones is staying down here.",
	"lost": "Give me a moment. ... It was made of our own stone. All of it, with our marks on. We've been killed by our own work. ... No. Don't say you're sorry. We came down because I said so. And we're staying down, because if we go back up now, I've lost somebody for nothing.",
}
const Q_NOW := "And now?"
const T_NOW := "Now the barrier goes in front of that door, and not one pace further. We clear the incline, and Aila gets the wagon running, she's been wanting to since she was six. And you, if you ever go in there: you needn't climb out on foot any more."
const T_NOW_NO_AILA := "Now the barrier goes in front of that door, and not one pace further. We clear the incline and get the wagon running. Aila had been wanting to since she was six. And you, if you ever go in there: you needn't climb out on foot any more."
const DAYS := "Six days later"

# ---- the quarry at work: what each has to say, and what else they say if somebody was lost in it
const AT_WORK := {
	"thora": ["Three carts out this week. I've had to look for the book to write it down in.", "Listen. ... That's a quarry. I'd forgotten what one sounds like.", "We work with our backs to that door. Somebody always has one eye on it. We take turns."],
	"dunstan": ["That block has my father's mark. He cut it, and it's been walking about on its own.", "The rails held. Twenty years under a hill of rubble, and they held. We laid them well."],
	"jory": ["Thora says I'm not an apprentice any more. She says it's because there's nobody else. But she said it.", "I drove one of those wedges in my head every night for a week. Now I sleep."],
	"berit": ["They come up white from head to foot, and they sit on my chairs. I'd missed it.", "I went down there with a bucket. At my age. Don't you dare tell me it was brave."],
	"ansel": ["I've been given a chair and a hammer. I hit the chair more than the stone.", "Hear that one? That's Roald. He's always half a beat late."],
	"roald": ["GOOD STONE, I SAID! I SAID IT WAS GOOD STONE!", "I put a pick in its back and it got up. I still say good morning to them now, before I hit them."],
	"merrin": ["Forty-one blocks, it had in it. Nineteen have gone. I'll be happy at none.", "Two carts today. Two. I'd run out of things to count, and now look."],
	"aila": ["Get in. Go on. It only brakes at the bottom, but it does brake.", "I had a place to run to. Now it's got rails going past it."],
}
const LOST_ONE := {
	"thora": ["I've got a page in the book for the carts, and another for them. The other one I don't open much."],
	"berit": ["One plate too many. I can't get it right, and it's only a sum."],
	"jory": ["I left the pick where it was. Somebody will tell me when I can move it."],
	"merrin": ["The blocks go down and down, and that's good. There's another number that doesn't move."],
	"roald": ["I was the one who said good stone."],
	"ansel": ["I sharpen all the picks. Even the one nobody uses. That one more than any."],
}
const B_SHUT := ["They tell me it's broken. Good. ... Good.", "I didn't go down. I couldn't look at that floor. Jory took my bucket. He brought it back clean."]
const GET_IN := "{key}  Get in"
const CALL := "{key}  Ring for the wagon"
const CLEAR := "The wagon won't start with creatures about."
