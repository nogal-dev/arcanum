class_name Spellbook
## The spells you have made (v0.105): an element and a form joined for the first time, in your book, make a spell, with
## a name you can change. Kept in Save.d.spells, "fire:orb" -> {name: yours, or "" for its first one}.

static func T(s: String) -> String: return TranslationServer.translate(s)
static func key(el: String, form: String) -> String: return el + ":" + form
static func rec(el: String, form: String) -> Dictionary: return Save.d.get("spells", {}).get(key(el, form), {})


## One you carry counts as made, however it got there.
static func made(el: String, form: String) -> bool:
	return not rec(el, form).is_empty() or Save.d.slots.any(func(s): return s.get("el") == el and s.get("form") == form)


static func make(el: String, form: String) -> void:
	if rec(el, form).is_empty(): Save.d.get_or_add("spells", {})[key(el, form)] = {"name": ""}


## A game from before: the spells it carries, and those with a rune on them, were made.
static func from_before(d: Dictionary) -> Dictionary:
	var out := {}
	for s in d.slots:
		if s.get("el") and s.get("form"): out[key(s.el, s.form)] = {"name": ""}
	for k in d.get("runes", {}).get("on", {}): out[k] = {"name": ""}
	return out


## What it is made of: "Fire Orb".
static func plain(el: String, form: String) -> String:
	return T("{el} {form}").format({"el": T(MagicData.ELEMENTS[el].name), "form": T(MagicData.FORMS[form].name)})


## Its first name: the one we thought of, or what it is made of.
static func first(el: String, form: String) -> String:
	return T(SpellData.NAMES[form][el]) if SpellData.NAMES.has(form) else plain(el, form)


static func yours(el: String, form: String) -> String: return rec(el, form).get("name", "")


static func title(el: String, form: String) -> String:
	var n := yours(el, form)
	return n if n != "" else first(el, form)


## In your notes on others: by its name if you have made it, by what it is made of if not.
static func noted(el: String, form: String) -> String: return title(el, form) if made(el, form) else plain(el, form)


## A name of yours; empty, or the first one, and it goes back to its first.
static func rename(el: String, form: String, to: String) -> void:
	make(el, form)
	to = to.strip_edges().left(SpellData.MAX)
	Save.d.spells[key(el, form)].name = "" if to == first(el, form) else to


## A name inside rich text: what you wrote is only text.
static func bb(name: String) -> String: return name.replace("[", "[lb]")
