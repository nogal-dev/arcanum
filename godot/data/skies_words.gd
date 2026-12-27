class_name SkiesWords
## What is said once the bird of the Galecrag has flown, been nailed to her rock or been left with no wind (v0.147; world/skies.gd).

## The first thing each of them says of it, once, by how it ended; then they go on with their own things.
const FIRST := {
	"rain": {
		"wenna": "It rained, and I stood in the middle of the field with my mouth open, like a calf. ... I've sown outside the wall. My mother never once dared to sow outside the wall.",
		"wat": "I went out to bring the washing in. Then I left it there. It has never been so clean.",
		"nell": "It smells of something when it stops. Nobody here knows what it's called. Do you?",
		"bess": "In Vegahonda there was a gutter over every door, and we children used to ask what they were for. Now you know what they're for, I said to the wall. There was nobody else to tell.",
		"bryn": "Water. Sixty years too late, but water.",
		"tansy": "Wet ash weighs three times as much, and it won't go through the sieve. We'll have to learn to do something else. ... Don't look at me like that. I'm not complaining.",
		"joss": "The goats got under the sledges, all of them, and looked at me as if I'd done it. Then they found the grass by the road. They don't look at me at all now.",
		"odger": "The spouts hiss when it falls on them. I've been listening to them for forty years, and that's a word I didn't know.",
		"aldous": "I heard it on the roof. I thought it was more ash, but ash doesn't knock.",
		"ysolde": "They come in dripping and sit down by my fire and don't leave. Best week I've had. I ought to send that bird a jug of something.",
		"pell": "It falls straight down. I'd got so used to it coming sideways that I'd planted everything leaning.",
		"harl": "Rain from the west, every few days, as if somebody had given it back. I've had to oil the gate.",
	},
	"late": {
		"ysolde": "They pay me with rope. I've told them they don't have to pay. The old one sits by the window when it rains, and doesn't cry, and that's worse.",
		"harl": "They came down from the crag with what they had on. I let them in. They asked me if you'd been this way, and I said I hadn't seen you.",
	},
	"nailed": {
		"odo": "Fog, every evening. I went round the same pine four times. The fourth time I said good evening to it.",
		"wenna": "Grey, as always. My aunt says it used to rain here. She says it as you'd say that there used to be kings.",
	},
	"sold": {
		"odo": "I go round the long way now. Up there it's so low and so thick that I met a cart coming the other way, and it was mine.",
		"wenna": "The ash comes down straight now. It used to blow over to somebody else. I sweep the field in the morning, and in the evening I sweep it again.",
		"bess": "There was always a bit of air in the evening. I hadn't noticed it until it wasn't there.",
		"tansy": "It doesn't blow away any more. It falls, and there it stays. We've never gathered so much. I ought to be pleased.",
		"odger": "The steam goes straight up, like a post. I don't like it. Nothing alive goes straight up.",
		"pell": "I throw the grain up to clean it, and it comes down in the same place, with the chaff and everything. I've been at it for three days.",
		"harl": "That flag hasn't moved since I don't know when. I go up and shake it myself, so that people don't get frightened.",
		"ysolde": "The smoke won't leave the chimney. We cook with the door open. Even the smoke has stopped wanting to go anywhere.",
	},
}
## The farm, when it is under the black and grass comes up through it.
const BLACK := {
	"wenna": "The house is under there. And there's grass coming up over it. ... I don't know if I should pull it up or kneel down.",
	"wat": "I've put a few seeds in, where the kitchen was. In a crack. They've taken.",
	"nell": "It's green where my bed was.",
	"bess": "It took Vegahonda sixty years, and it still isn't green. Here it's taken a week. It's the water. It was always only the water.",
}

## Bram has a right to go on about it.
const BRAM := {
	"bird": ["I TOLD you! I told everybody! A bird made of wind! And she's sitting on the WELL!", "She let me touch her. Here. It's cold and then it's warm.", "Tobin says he always believed me. He did NOT."],
	"alone": ["I TOLD you! I told everybody! She went over so big that it was dark, and she took my hat. Nobody can say I haven't got proof!", "I'm not going to look for the hat. It's hers."],
	"late": ["I told them she was real, and nobody said well done. Wren won't play. She says you know why.", "Isa asked me if our roof comes off. I said no. Does it?"],
	"nailed": ["I saw a bird made of wind. ... It doesn't matter. Nobody believes me. Some days I don't believe me."],
	"sold": ["I used to see a bird made of wind. You could tell by what she knocked over. Nothing falls over any more.", "I climbed on the wall to look for her. There's just the sky."],
}
const ODO := {
	"ready": ["Not one fog! Now I get wet. I've bought umbrellas, and do you know how many I've sold? Two! In a place where it RAINS!", "In La Calma they put out bowls, buckets, hats. I tried to sell them a barrel. They'd made eight."],
	"late": ["Not one fog. Now I get wet. ... I used to sell to eight houses up there. There are three. I didn't ask, and they didn't tell me.", "I had buttons put by for the old one. She doesn't sew any more, she says. She hasn't got anywhere to sit."],
}

## Those who live in Hollowmere because their house isn't there. Only the youngest says anything.
const SILENT := {
	"tove": "(Tove looks at your sleeve, at its colour, and then at the ground. She doesn't look any higher.)",
	"corin": "(Corin goes on with his knot. When you don't leave, he picks up the rope and takes it somewhere else.)",
	"dagny": "(Old Dagny has heard you. She turns her chair round, slowly, a leg at a time, until you're behind her.)",
	"ansgar": "(Ansgar looks over your shoulder, at the roofs of Hollowmere, and counts something with his fingers.)",
	"wren": "(Wren walks straight past you. She has never lost at anything, and she isn't going to lose at this.)",
	"mirrie": "(Mirrie opens her mouth, looks at her father, and shuts it again.)",
}
const ISA := ["We're not allowed to talk to you. ... It rains here too. Did you know? It rains everywhere.", "Father says one day we'll go back. I've got a stone from my house. I'm not going to show you."]
const LEAVE := "Leave"
## And the two who stayed.
const LEFT := {
	"hesper": ["Three houses, and I'm the only one who keeps the fire in. They went down one morning, all together, with the pots on their backs.", "I hang a lamp up when it rains. In case one of them looks up from down there."],
	"brill": ["I lower the basket now, instead of raising it. Bread for them, buttons back. They always send something back.", "I still ladle out nine bowls. I put seven of them back in the pot."],
}

## La Calma, two nights after the wind stopped.
const FEAST := {
	"hesper": "They've asked me to sit at the end, where I can see everybody. Forty years without sleeping, they say, and now look at us. ... I'm looking.",
	"dagny": "Dance, dance. I'm not dancing. I'm sitting here till somebody tells me what it is we're so happy about.",
	"tove": "I hung them this morning, all of them, the best I have. Look at them. They look like washing.",
	"ansgar": "To the wind! ... Well. To whoever it was.",
	"brill": "There's more soup, there's more of everything. Why does nobody want any more?",
	"corin": "I've not danced since they were born. Sit down. Eat something. ... Please. If you go now they'll ask me why.",
	"mirrie": "If you blow on a flag it moves. I've done that one, and that one. I can't do them all.",
	"isa": "I stayed up! I stayed up the WHOLE night and nothing banged!",
	"wren": "They keep saying how quiet it is. Out loud. All the time.",
}
const FEASTING := "La Calma is dancing. It's the first night that nobody has listened for anything."

## The young one, on the rim of the well.
const P_BIRD := "{key} · hold out your hand"
const BIRD := ["{name} has a look at your hand, both sides. Nothing shiny. She leans on it all the same.", "{name} is looking at the other one that lives down there. When she tilts her head, so does it.", "{name} opens one wing. Every hat in Hollowmere goes up an inch, and comes down again.", "There's a button on the rim, and a spoon, and one of Bram's teeth. She pushes the spoon toward you."]

const P_FEATHER := "{key} · pick up the feather"
const FELL := "Something white is coming down, very slowly, where there's no wind to carry it."
const BARREL := "A gutter that wasn't there before, and a barrel under it, full to the brim. Somebody has written the date on it."
const P_BARREL := "{key} · look"
const RAINED := {"crag": "It's raining on the mountain.", "hub": "It's raining. In Hollowmere people stand in their doors and look at it.", "cinder": "It's raining on the ash."}
