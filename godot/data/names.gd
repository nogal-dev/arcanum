class_name Names
## The name generator, ported by hand from src/data/names.ts (itself taken from the Dungeon Cartographer, English
## version). Only the peoples the races use are here: castilian (English names), northern, southern, elf, dwarf,
## halfling and orc. The Cartographer's original tables are Spanish; they could give Spanish mage names later.

const VOWELS := "aeiouáéíóúyæAEIOUÁÉÍÓÚYÆ"

const NGE := {
	"m": ["Robert", "William", "Thomas", "John", "Henry", "Edmund", "Walter", "Hugh", "Roger", "Simon", "Geoffrey", "Richard", "Gilbert", "Ralph", "Alan", "Adam", "Peter", "Stephen", "Nicholas", "Martin", "Oliver", "Ned", "Tom", "Will", "Jack", "Harry", "Bertram", "Osric", "Wilfred"],
	"f": ["Alice", "Matilda", "Emma", "Agnes", "Margery", "Joan", "Isabel", "Edith", "Maud", "Beatrice", "Cecily", "Eleanor", "Rose", "Mabel", "Juliana", "Avice", "Elena", "Sybil", "Amice", "Lucy", "Anne", "Mary", "Catherine", "Helen", "Margaret", "Clare", "Ida", "Hilda", "Ellen"],
	"plA": ["Ash", "Oak", "Elm", "Stone", "Mill", "Brook", "Black", "White", "Green", "Red", "Cold", "North", "South", "East", "West", "Long", "High", "Fair", "Thorn", "Wolf", "Raven", "Hart", "Fox", "Kings", "Bram", "Clay", "Wind", "Salt", "Old", "New"],
	"plB": ["ford", "ton", "bury", "wick", "ham", "field", "dale", "brook", "by", "stead", "well", "moor", "cliff", "hollow", "bridge", "worth", "combe", "gate", "vale", "haven", "ridge", "holm", "mere", "ley"],
	"elfA": ["Silver", "Dawn", "Moon", "Star", "Mist", "Wind", "Leaf", "Song", "Dew", "Frost", "River", "Shadow"], "elfB": ["leaf", "song", "breeze", "brook", "shade", "whisper", "bough", "light", "petal", "glade"],
	"dwA": ["Stone", "Iron", "Anvil", "Fire", "Copper", "Hammer", "Forge", "Axe", "Shield", "Rock", "Ember", "Grey"], "dwB": ["beard", "fist", "helm", "hammer", "forge", "arm", "shield", "foot", "brow", "heart"],
	"hfA": ["Bramble", "Honey", "Mushroom", "Wheat", "Apple", "Acorn", "Brook", "Hill", "Bread", "Nut", "Green", "Berry"], "hfB": ["bottom", "foot", "burrow", "field", "leaf", "hill", "barrel", "wood", "top", "dale"],
	"orc": ["Skullcrusher", "Brokentooth", "One-Eye", "Ironbiter", "Stonefist", "Blackblood", "Worldsplitter", "Cut-Ear", "Bonegnawer", "Longtusk"],
}
const SUR_EN := ["Smith", "Miller", "Cooper", "Fletcher", "Thatcher", "Baker", "Carter", "Turner", "Fisher", "Hayward", "Wright", "Brewer", "Mason", "Taylor", "Walker", "Ward", "Webb", "Hill", "Brook", "Thorne", "Ashby", "Fairfax", "Holt", "Marsh", "Wood", "Shepherd", "Tanner", "Chandler"]

## The invented syllables are without accents, as in the English version of the browser game.
const CULT := {
	"castilian": {"n": "Human (English)"},
	"northern": {"n": "Human (Northern)", "m": ["Bjarn", "Thor", "Ragn", "Eir", "Sig", "Hal", "Gunn", "Ulf", "Asg", "Ing", "Tor", "Arn", "Ketil", "Hrafn", "Leif", "Skeg", "Ottar", "Vig", "Brand", "Orm"], "mE": ["", "ar", "ulf", "mund", "rik", "geir", "vald", "ir", "i", "bjorn"],
		"f": ["Ast", "Sig", "Gud", "Ran", "Hild", "Ing", "Thor", "Frey", "Ylv", "Sol", "Ase", "Rag", "Eyd", "Gunn", "Lif", "Thyr"], "fE": ["hild", "run", "dis", "frid", "a", "veig", "ny", "borg", "gerd", "laug"]},
	"southern": {"n": "Human (Southern)", "P": ["Az", "Kar", "Mer", "Sa", "Ra", "Ha", "Ja", "Fa", "Na", "Ta", "Qa", "Za", "Ba", "Sha", "Da"], "M": ["li", "ri", "mi", "ra", "di", "si", "ha"], "mE": ["im", "ad", "ir", "an", "ul", "eb", "ar", "id", "un"], "fE": ["ara", "ira", "iya", "ena", "ima", "ah", "ina", "ela", "isha"]},
	"elf": {"n": "Elf", "P": ["Ae", "Ai", "Cae", "El", "Ela", "Fae", "Gal", "Ila", "Ith", "Lae", "Lia", "Lor", "Mae", "Mir", "Nae", "Nim", "Rae", "Sae", "Sil", "Tha", "Thal", "Vae", "Val", "Yl", "Ys", "Ero", "Iri", "Aru", "Elu", "Lua"], "M": ["la", "li", "lo", "ra", "ri", "re", "the", "tha", "va", "vi", "sa", "ne", "na", "el", "ya", "lu"],
		"mE": ["ar", "as", "orin", "il", "an", "en", "eth", "indel", "anis", "ith", "ion", "ael", "iros", "elen", "orn"], "fE": ["ira", "ielle", "wyn", "ae", "ia", "essa", "ara", "ith", "elle", "yra", "ane", "aris", "eth", "enya", "ylle"]},
	"dwarf": {"n": "Dwarf", "P": ["Bal", "Bor", "Brom", "Dag", "Dor", "Dur", "Gar", "Grun", "Hal", "Har", "Kar", "Mor", "Nor", "Ruk", "Tur", "Ul", "Vund", "Brak", "Drog", "Gund", "Thra", "Krag", "Bof", "Durn", "Ost", "Rag"], "M": ["ga", "ri", "du", "bo", "gri", "ra"],
		"mE": ["in", "ar", "ek", "rik", "dun", "grim", "bur", "nar", "rak", "dal", "urn", "ok", "ain"], "fE": ["a", "ra", "dis", "hild", "ia", "ga", "vi", "run", "na", "ka", "bera", "grid"]},
	"halfling": {"n": "Halfling", "P": ["Bar", "Bol", "Cas", "Fil", "Lin", "Mer", "Os", "Pez", "Rob", "Tob", "Wal", "Nan", "Pip", "Rol", "Tom", "Bru", "Cal", "Lu", "Dor", "Hob"], "M": ["i", "e", "o", "ar", "ol"],
		"mE": ["o", "in", "ito", "olo", "ardo", "ano", "iso", "uco"], "fE": ["a", "ita", "ina", "ela", "eta", "illa", "uca", "ia"]},
	"orc": {"n": "Orc", "P": ["Gr", "Kr", "Thr", "Uz", "Z", "Sk", "Dr", "M", "B", "Gh", "Ur", "Gor", "Mog", "Rok", "Vrag", "Shak", "Nar", "Bru"], "M": ["a", "u", "o", "ag", "ug", "ok"],
		"mE": ["ag", "uk", "ash", "osh", "urz", "gar", "nak", "rok", "zug", "ok", "ush", "gul"], "fE": ["a", "ka", "ga", "ra", "sha", "ukha", "ogga", "asha"]},
}


static func _pick(a: Array) -> String: return a[randi() % a.size()]
static func _cap(s: String) -> String: return s.left(1).to_upper() + s.substr(1)
static func _vowel(c: String) -> bool: return c != "" and VOWELS.contains(c)


## Joins two pieces without leaving three consonants or two equal vowels in a row.
static func _join(a: String, b: String) -> String:
	if a == "": return b
	if b == "": return a
	var la := a.right(1)
	var fb := b.left(1)
	if la.to_lower() == fb.to_lower() and _vowel(la): return a + b.substr(1)
	var before := a.substr(a.length() - 2, 1) if a.length() >= 2 else "a"
	if not _vowel(la) and not _vowel(fb) and not _vowel(before): return a.left(a.length() - 1) + b
	return a + b


static func _word(P: Array, M: Array, E: Array, n_mid: int) -> String:
	var w := _pick(P)
	for i in n_mid: w = _join(w, _pick(M))
	return _cap(_join(w, _pick(E)))


static func _place() -> String:
	var a := _pick(NGE.plA)
	var b := _pick(NGE.plB)
	if a.right(1) == b.left(1): b = b.substr(1)
	return a + b


static func _surname(cult: String, g: String) -> String:
	match cult:
		"castilian": return _pick(SUR_EN) if randf() < .7 else "of " + _place()
		"northern": return _pick(["Hal", "Bjarn", "Ulf", "Thor", "Ketil", "Orm", "Arn", "Leif", "Hrafn", "Brand"]) + ("sdóttir" if g == "f" else "sson")
		"southern": return _pick(["ibn ", "bin ", "al-"]) + _word(["Ka", "Ha", "Sa", "Ra", "Fa", "Ja", "Ma"], ["li", "ri", "si"], ["im", "ad", "ir", "an", "ul"], 0)
		"elf": return _pick(NGE.elfA) + _pick(NGE.elfB)
		"dwarf": return _pick(NGE.dwA) + _pick(NGE.dwB)
		"halfling": return _pick(NGE.hfA) + _pick(NGE.hfB)
		"orc": return _pick(NGE.orc)
	return ""


static func _person(cult: String, g: String, full: bool) -> String:
	var C: Dictionary = CULT.get(cult, CULT.castilian)
	if g != "m" and g != "f": g = "m" if randf() < .5 else "f"
	var first: String
	if cult == "castilian": first = _pick(NGE[g])
	elif C.has(g) and C.has(g + "E"): first = _cap(_join(_pick(C[g]), _pick(C[g + "E"])))
	else: first = _word(C.P, C.get("M", [""]), C[g + "E"], 1 if randf() < .45 else 0)
	if not full: return first
	return first + " " + _surname(cult, g)


## A random name for a mage: a person of the given people (or any), up to 24 letters.
static func mage_name(cult := "", g := "") -> String:
	var c := cult if CULT.has(cult) else _pick(CULT.keys())
	for i in 10:
		var n := _person(c, g, true)
		if n.length() <= 24: return n
		var f := _person(c, g, false)
		if f.length() <= 24: return f
	return _person(c, g, false).left(24)


## A name for a mage of this race, from one of its peoples.
## A name for your own mage: of your race and your gender (v0.67.1).
static func mine(race: String) -> String: return for_race(race, Save.d.get("gender", "m"))


static func for_race(race: String, g := "") -> String:
	return mage_name(_pick(RaceData.RACES[race].names), g)
