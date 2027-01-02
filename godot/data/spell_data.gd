class_name SpellData
## The names of the spells and what is said when you make one (v0.105, docs/nombres-hechizos.md). A form gets its names
## when its ten effects are designed, and not before (owner): until then its spells are called by their element and form.

const NAMES := {
	"orb": {"fire": "Fireball", "water": "Sea Pearl", "earth": "Hurled Rock", "wind": "Wind Top", "lightning": "Ball Lightning",
		"steel": "Flying Blade", "plant": "Bramble Seed", "frost": "Ice Shard", "sand": "Desert Rose", "steam": "Boiling Bubble",
		"light": "Firefly", "dark": "Hollow Heart"},
	"lance": {"fire": "Pyric Dragon", "water": "Tidal Ram", "earth": "Earthen Fangs", "wind": "Wind Hook", "lightning": "Opposite Poles",
		"steel": "Transmuted Edge", "plant": "Hemlock Path", "frost": "Icicle", "sand": "Scourge of the Dunes", "steam": "Smoking Rift",
		"light": "Sun Standard", "dark": "Ebony Stake"},
	"nova": {"fire": "Ember Harvest", "water": "Whirlpool", "earth": "Giant's Stomp", "wind": "Four Winds", "lightning": "Crown of Lightning", "steel": "Circle of Blades", "plant": "Tangle", "frost": "Ice Coffin", "sand": "Prison of Sand", "steam": "Creeping Mist",
		"light": "Lighthouse Beam", "dark": "Midnight"},
	"shield": {"fire": "Backfire", "water": "Standing Wave", "earth": "Tombstone", "wind": "Airy Sidestep", "lightning": "Thunderous Reprisal", "steel": "Steel Fan", "plant": "Rose Garden",
		"frost": "Winter Glass", "sand": "Loyal Sand", "steam": "Steam Curtain", "light": "Stained Glass", "dark": "Guardian Shade"},
	"channel": {"fire": "Solar Gaze", "water": "River Mouth", "earth": "Raging Earth", "wind": "Hand of the Hurricane", "lightning": "Shared Current", "steel": "Skypiercer", "plant": "Weeds", "frost": "Blizzard's Breath", "sand": "Desert Requiem", "steam": "Runaway Boiler",
		"light": "Choir of Lights", "dark": "Shadow Thief"},
	"chain": {"fire": "Live Fuse", "water": "Undertow", "earth": "Mother Rock", "wind": "Half Moon", "lightning": "Chain Lightning", "steel": "Forged Links", "plant": "Travelling Ivy", "frost": "Wintry Kiss", "sand": "Mirage", "steam": "Boiling Point",
		"light": "Constellation", "dark": "Shared Fate"},
	"orbit": {"fire": "Will-o'-the-Wisp Dance", "water": "Ebb and Flow", "earth": "Wandering Boulder", "wind": "Full Sail", "lightning": "Electric Swarm", "steel": "Waltz of Swords", "plant": "Flower Crown", "frost": "Snow Carousel", "sand": "Sands of Time", "steam": "Nebula",
		"light": "Candelabra", "dark": "Sinister Double"},
	"wave": {"fire": "Burning Gorge", "water": "Steed of Foam", "earth": "Rock Stampede", "wind": "Squall", "lightning": "Storm Front", "steel": "Executioner's Scythe", "plant": "Rolling Bramble", "frost": "Glacial Avalanche", "sand": "Walking Dune", "steam": "Fog Bank",
		"light": "Aurora", "dark": "Tide of Nightmares"},
	"beam": {"fire": "Powder Trail", "water": "Sky Cascade", "earth": "Stone Penance", "wind": "Hurricane Cannon", "lightning": "Thunder Loom", "steel": "Reaper's Thread", "plant": "Spring Slumber", "frost": "Frozen Frontier", "sand": "Voracious Wear", "steam": "Geyser",
		"light": "Inner Radiance", "dark": "Hands of the Abyss"},
	"barrier": {"fire": "Cradle of the Phoenix", "water": "Jellyfish Embrace", "earth": "Ancient Tortoise", "wind": "Vacuum Bell", "lightning": "Plasma Sphere", "steel": "Thundering Toll", "plant": "Guardian of the Forest", "frost": "Polar Refuge",
		"sand": "Alcazar of Sand", "steam": "Maddened Balloon", "light": "Iridescent Prism", "dark": "Cloak of Bats"},
	"ring": {"fire": "Heirs of the Sun", "water": "Jailer Bubbles", "earth": "Lunar Gravity", "wind": "Whirls of Escape", "lightning": "Galvanic Trinity", "steel": "Dancing Shields", "plant": "Fleeting Orchard", "frost": "Razor Flakes",
		"sand": "Claws of the Oasis", "steam": "Furious Cauldrons", "light": "Halos of Mercy", "dark": "Masks of Discord"},
	"armour": {"fire": "Blazing Avatar", "water": "Ocean Serpent", "earth": "Granite Golem", "wind": "Weightless Step", "lightning": "Living Lightning", "steel": "Alchemical Brother", "plant": "Blossoming Antlers", "frost": "Arctic Majesty",
		"sand": "Buried Beast", "steam": "Pressurised Body", "light": "Seraphic Wings", "dark": "Tenebrous Guest"},
	"trap": {"fire": "Sleeping Volcano", "water": "Bottomless Puddle", "earth": "Buried Fist", "wind": "Lurking Wind", "lightning": "Uneasy Calm", "steel": "Iron Jaws", "plant": "Hungry Roots", "frost": "Treacherous Ice", "sand": "Thirsty Throat", "steam": "Fumarole",
		"light": "False Dawn", "dark": "Wolf's Maw"},
	"aura": {"fire": "Soul of the Hearth", "water": "Leviathan", "earth": "Weight of the World", "wind": "Eye of the Typhoon", "lightning": "Ionized Cage", "steel": "Iron Urchin", "plant": "Poison Garden", "frost": "Frost Retinue", "sand": "Drought", "steam": "Overpressure",
		"light": "Heartbeat of Dawn", "dark": "Dark Feast"},
}
const MAX := 24          # letters in a name of yours

## Making one: the two runes come up, hang in the air, and meet (seconds).
const COME := .7
const HANG := .7
const MEET := .75
const POP := .4

const LEARNED := "You have learned"
const RENAME := "Rename"
const GO_ON := "Continue"
const CARRIED := "You carry four spells. Pick one to see what it does."
const EMPTY := "Choose one of the spells you have made, or make a new one."
const MAKE := "Make a spell"
const JOIN := "Join them"
const ALREADY := "You have already made it: {name}."
const CARRY := "Carry it"
const CHANGE := "Change"
const CHOOSE := "Choose"
const CHANGE_H := "Change spell"
const CHOOSE_H := "Choose a spell"
const CHANGE_HINT := "The spells you have made. You can carry the same one on several keys."
const MANY := {"": "All of them", "orb": "Orbs", "chain": "Chains", "lance": "Lances", "wave": "Waves", "nova": "Novas", "channel": "Streams",
	"shield": "Shields", "orbit": "Orbits", "beam": "Beams", "aura": "Auras", "trap": "Traps", "barrier": "Barriers", "ring": "Circling shields", "armour": "Armours"}
const NO_KEY := "On no key"
const WHERE := "Which one does it replace?"
const KEEP := "None for now"
const FIRST_NAME := "Its first name: {name}"
const ASK := "What do you call this spell?"
const ASK_YOU := "What is your name?"
const ORIGINAL := "First name"
const SAVE := "Save"
const CANCEL := "Cancel"
const SPACE := "Space"

## The keys on the screen, for those who play with a controller.
const KEYS := ["1234567890", "qwertyuiop", "asdfghjklñ", "zxcvbnm'-ç", "áéíóúüàèêô"]
