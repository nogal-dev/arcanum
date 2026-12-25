class_name CrossData
## Conjuring out in the world (v0.80): the places a road or a wall of nature stops you and magic answers. First the
## three crossings: a river, a river of lava and a chasm. The tables are the ones the owner approved
## (docs/conjurar-en-el-mundo.md): every element does something at every place. World/crossing.gd plays them.

## path: the middle of the water, lava or gap (from the map's own stroke, in units); w: its width; wood: the map's own
## bridge over it (nothing is conjured on top of it); most: how many crossings it holds before the oldest comes undone.
const SITES := {
	"marsh": {"id": "saltriver", "kind": "river", "w": 144.0, "most": 2, "wood": [2260, 1172],
		"path": [[2400, 0], [2392, 153], [2407, 308], [2427, 465], [2340, 607], [2214, 743], [2220, 898], [2256, 1056], [2260, 1208], [2267, 1360], [2349, 1485], [2456, 1602], [2526, 1731], [2565, 1872], [2592, 2016], [2568, 2162], [2496, 2297], [2459, 2440], [2411, 2580], [2377, 2724], [2400, 2880]]},
	"cinder": {"id": "cinderflow", "kind": "lava", "w": 144.0, "most": 2, "wood": [3442, 1466],
		"path": [[3456, 0], [3445, 151], [3400, 299], [3295, 442], [3310, 595], [3426, 758], [3420, 909], [3360, 1056], [3342, 1211], [3356, 1356], [3451, 1477], [3537, 1601], [3574, 1740], [3617, 1876], [3648, 2016], [3630, 2161], [3483, 2284], [3521, 2439], [3597, 2600], [3556, 2741], [3504, 2880]]},
	"crag": {"id": "stormgap", "kind": "chasm", "w": 72.0, "most": 2, "wood": [1523, 1536],
		"path": [[1440, 0], [1437, 152], [1424, 303], [1375, 450], [1312, 597], [1307, 748], [1347, 904], [1344, 1056], [1354, 1199], [1373, 1340], [1480, 1459], [1552, 1587], [1546, 1734], [1569, 1874], [1584, 2016], [1522, 2154], [1464, 2292], [1517, 2449], [1561, 2604], [1497, 2741], [1440, 2880]]},
	# the quarry's flooded cut (v0.120): between the bank and the islet. Its water is made of triangles ("cut"), and only this corner of the map has a shore ("box")
	"quarry": {"id": "floodedcut", "kind": "river", "w": 112.0, "most": 1, "wood": [0, 0], "cut": true, "box": [3408, 3648, 912, 720],
		"path": [[3560, 3862], [3818, 3828]]},
	# Stoneheart Deep's track (v0.89): the trestle carries rails, not feet
	"deep1": {"id": "deepgap", "kind": "chasm", "w": 144.0, "most": 3, "wood": [4512, 3552],
		"path": [[4512, 2621], [4498, 2784], [4522, 3048], [4512, 3360], [4512, 3744], [4531, 4032], [4502, 4512]]},
}

const KINDS := {"river": "Rivers", "lava": "Lava", "chasm": "Chasms"}
const HERE := {"river": "The river", "lava": "The lava", "chasm": "The chasm"}  # on the wheel of what to conjure
const KIND_COLORS := {"river": "#3f8cff", "lava": "#ff7a2a", "chasm": "#8a84b0"}

## What each element does. fit: how well it solves the place (perfect, good, works), "none" (something shows, nothing
## changes) or "worse". as: the crossing it leaves (LOOKS). do: what else happens (crossing.gd, _do).
const DOES := {
	"river": {
		"create": {
			"earth": {"fit": "perfect", "as": "stone", "line": "Rocks rise from the riverbed, one after another."},
			"steel": {"fit": "perfect", "as": "steel", "line": "The river's iron climbs into a bridge."},
			"plant": {"fit": "good", "as": "roots", "line": "Roots reach out from both banks and braid together."},
			"frost": {"fit": "works", "as": "ice", "line": "The river freezes from your bank to the other. It won't last."},
			"sand": {"fit": "works", "as": "sandbar", "line": "A sandbar rises. The current is already taking it."},
			"fire": {"fit": "none", "do": "steam", "line": "The water hisses and steams, and flows on."},
			"wind": {"fit": "none", "do": "foam", "line": "The wind whips up foam and ripples."},
			"steam": {"fit": "none", "do": "fog", "line": "A low mist settles on the water."},
			"lightning": {"fit": "none", "do": "zap", "line": "The river crackles from bank to bank. Fish leap."},
			"water": {"fit": "worse", "do": "flood", "line": "The river swells and floods its banks."}},
		"absorb": {"water": {"fit": "good", "do": "ford", "line": "The river sinks into its bed. You can wade it, for now."}}},
	"lava": {
		"create": {
			"water": {"fit": "perfect", "as": "obsidian", "line": "The lava cools from the edge into black glass."},
			"earth": {"fit": "good", "as": "slabs", "line": "Slabs of stone float on the lava, sinking slowly."},
			"sand": {"fit": "good", "as": "glass", "line": "The sand melts into a path of glass."},
			"frost": {"fit": "works", "as": "icecrust", "line": "A crust forms, already cracking. Quick!"},
			"steel": {"fit": "none", "do": "melt", "line": "The steel melts and sinks."},
			"lightning": {"fit": "none", "do": "sparks", "line": "Sparks dance over the lava."},
			"steam": {"fit": "none", "do": "fog", "line": "A jet of steam hides the lava for a moment."},
			"fire": {"fit": "worse", "do": "grow", "line": "The lava swells and creeps over its banks."},
			"wind": {"fit": "worse", "do": "spit", "line": "The wind fans the lava, and it spits fire."},
			"plant": {"fit": "worse", "do": "climb", "line": "The roots catch fire, and it climbs up the bank."}},
		"absorb": {"fire": {"fit": "perfect", "as": "cooled", "line": "The heat leaves the lava, and it sets as stone."}}},
	"chasm": {
		"create": {
			"earth": {"fit": "perfect", "as": "scar", "line": "The ground groans shut. Only a scar is left."},
			"steel": {"fit": "good", "as": "steel", "line": "A walkway of steel locks into both edges."},
			"plant": {"fit": "good", "as": "vines", "line": "Vines throw themselves from edge to edge."},
			"frost": {"fit": "works", "as": "ice", "line": "Ice arches over the gap. It won't last."},
			"wind": {"fit": "works", "as": "updraft", "line": "A wind rises from below, strong enough to carry you."},
			"fire": {"fit": "none", "do": "fall", "line": "The fire falls, a spark, and then the dark again."},
			"water": {"fit": "none", "do": "fall", "line": "The water falls. A long time later, you hear it land."},
			"sand": {"fit": "none", "do": "fall", "line": "The sand pours into nothing."},
			"lightning": {"fit": "none", "do": "sparks", "line": "For an instant you see the bottom. It is very far."},
			"steam": {"fit": "none", "do": "fog", "line": "A column of steam rises from the depths."}},
		"absorb": {}},
}

## The crossings: secs they last (0: they stay), how fast you walk on them, how long they take to form and to come
## undone, half their width, and the line when they are about to go.
const LOOKS := {
	"stone": {"secs": 0, "form": 2.2}, "steel": {"secs": 0, "form": 1.8}, "roots": {"secs": 0, "form": 2.2},
	"ice": {"secs": 180, "form": 1.6, "gone": "The ice is giving way!"},
	"sandbar": {"secs": 75, "form": 1.8, "slow": .55, "gone": "The current is taking the sandbar!"},
	"obsidian": {"secs": 0, "form": 2.0}, "cooled": {"secs": 0, "form": 2.4, "half": 110.0},
	"slabs": {"secs": 90, "form": 1.8, "gone": "The slabs are going under!"},
	"glass": {"secs": 0, "form": 2.0}, "icecrust": {"secs": 20, "form": 1.2, "gone": "The crust is breaking!"},
	"scar": {"secs": 0, "form": 2.2}, "vines": {"secs": 0, "form": 1.8},
	"updraft": {"secs": 25, "form": .8, "slow": 1.25, "gone": "The wind is dropping!"},
	# compound conjurings (MIX)
	"reinforced": {"secs": 0, "form": 1.4}, "glassbar": {"secs": 0, "form": 1.4}, "settled": {"secs": 0, "form": 1.4},
}
const HALF := 48.0
## Seconds before the end when it starts to give way (the line shows, the look frays).
const FRAY := 6.0
const UNDO := 1.4

## Compound conjurings: what a second element makes of a crossing that is already there ("" burns it away).
const MIX := {
	"ice": {"earth": {"as": "reinforced", "fit": "good", "line": "Rock grips the ice. It won't melt now."}},
	"sandbar": {"fire": {"as": "glassbar", "fit": "good", "line": "The sand melts and sets: a bar of glass."}},
	"slabs": {"frost": {"as": "settled", "fit": "good", "line": "The cold sets the slabs fast. They won't sink now."}},
	"roots": {"fire": {"as": "", "fit": "worse", "line": "The bridge goes up in flames!"}},
	"vines": {"fire": {"as": "", "fit": "worse", "line": "The bridge goes up in flames!"}},
}
## How the field notes tell a compound conjuring: "ice+earth" and so on.
const MIX_NAMES := {"ice+earth": "Ice bridge, then earth", "sandbar+fire": "Sandbar, then fire", "slabs+frost": "Floating slabs, then frost",
	"roots+fire": "Root bridge, then fire", "vines+fire": "Vine bridge, then fire"}

## How close to its edge you must stand, and how far along it a crossing may move to find clear banks.
const REACH := 190.0
const LOOK_ALONG := 300.0
const APART := 130.0
const NO_ROOM := "There is no clear bank here to land on."
## Solving a place for the first time teaches its element, less for each other element tried there first; discovering
## a compound conjuring teaches the second element (a share of the same).
const TRIES := [1.0, .6, .35, .15]
const MIX_SHARE := .5
## Absorbing here fills this much of your mana, once every so many seconds.
const DRINK := .5
const DRINK_AGAIN := 120.0
const DRUNK := "+{n} mana"

const FORD_SECS := 45.0
const FLOOD_SECS := 40.0
const FLOOD_WIDE := 140.0
const WADE := .55
const GROW_SECS := 30.0
const GROW_WIDE := 62.0
const PATCH_SECS := 9.0
const PATCH_R := 26.0
## A fall into the chasm, when what you stood on goes: a share of your health.
const FALL := .15
## Making a place worse once you know what it does.
const HARM := 2.0
