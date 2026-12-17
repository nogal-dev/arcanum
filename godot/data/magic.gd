class_name Magic
## The helper functions of src/data/magic.ts (the tables themselves are in magic_data.gd).

## Every element and form, in the browser's order.
static var ALL_IDS: Array = MagicData.ELEMENTS.keys() + MagicData.FORMS.keys()


static func is_el(id: String) -> bool: return MagicData.ELEMENTS.has(id)


## An element's or a form's definition.
static func def(id: String) -> Dictionary:
	return MagicData.ELEMENTS[id] if is_el(id) else MagicData.FORMS[id]


static func color(id: String) -> Color:
	return Color(MagicData.ELEMENTS[id].c) if is_el(id) else Color("#b9a8ff")


## Base mastery cap; the skipped choice of level L unlocks at L + DEEP, up to the deep cap.
static func base_max(id: String) -> int: return 20 if is_el(id) else 30
static func deep_max(id: String) -> int: return base_max(id) + MagicData.DEEP


static func milestone_levels(id: String) -> Array:
	return def(id).miles.map(func(m): return int(m[0]))


## The options of a milestone: one or two [name, description] pairs.
static func mile_opts(m: Array) -> Array:
	return [[m[1], m[2]], [m[3], m[4]]] if m.size() == 6 else [[m[1], m[2]]]


## Levels that offer a small choice: every level below the base cap that has no milestone.
static func choice_levels(id: String) -> Array:
	var ms := milestone_levels(id)
	var out := []
	for L in range(1, base_max(id)):
		if not ms.has(L): out.append(L)
	return out


## The two small options offered at level L, with their labels.
static func options(id: String, L: int) -> Array:
	var i := choice_levels(id).find(L)
	var pool: Array = MagicData.EL_POOL if is_el(id) else (MagicData.SHIELD_POOL if id == "shield" else MagicData.FORM_POOL)
	var dd := def(id)
	# the status as a name ({S}: "Eroded duration") or inside a sentence ({s}: "damage to eroded enemies")
	var S: String = TranslationServer.translate(MagicData.ELEMENTS[id].status) if is_el(id) else ""
	var s := S.to_lower()
	var nm := TranslationServer.translate(dd.name)
	var out := []
	for o in pool[i % pool.size()]:
		var v: float = o[0]
		var label := "%s%d%% %s" % ["+" if v > 0 else "", roundi(v * 100), TranslationServer.translate(String(o[2])).replace("{n}", nm).replace("{s}", s).replace("{S}", S)]
		out.append({"v": v, "stat": o[1], "label": label})
	return out


## The combo between two base elements, if any.
static func combo_for(a: String, b: String) -> Variant:
	for c in MagicData.COMBOS:
		if (c.a == a and c.b == b) or (c.a == b and c.b == a): return c
	return null


## "Fire Ball": the element's name and the form's, in the player's language (spellName in spells.ts).
static func spell_name(el: String, form: String) -> String:
	return TranslationServer.translate("{el} {form}").format({"el": TranslationServer.translate(MagicData.ELEMENTS[el].name), "form": TranslationServer.translate(MagicData.FORMS[form].name)})
