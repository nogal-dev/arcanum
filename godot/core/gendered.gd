class_name Gendered
extends Translation
## Words that change with your mage's gender (v0.67.1). A translation may write both forms as "[Brother|Sister]" or
## "[bienvenido|bienvenida]": the first is said to a man, the second to a woman (Save.d.gender, "m" or "f"). Save wraps
## every loaded translation in one of these when the game starts, so tr() answers with the right form everywhere.

var base: Translation
## Set while drawing another mage than the one being played (a save slot in the list), then cleared.
static var force := ""
static var _re := RegEx.create_from_string("\\[([^\\[\\]|]*)\\|([^\\[\\]|]*)\\]")


static func wrap_all() -> void:
	# (there is more than one table for each language: the bestiary has its own)
	for t: Translation in TranslationServer.get_translations():
		if t is Gendered: continue
		var g := Gendered.new()
		g.base = t
		g.locale = t.locale
		TranslationServer.remove_translation(t)
		TranslationServer.add_translation(g)


## Back to the plain tables, as the game closes: the engine frees them once scripts are already shut down, and one of these among them
## broke it on the way out.
static func unwrap_all() -> void:
	for t: Translation in TranslationServer.get_translations():
		if not t is Gendered: continue
		TranslationServer.remove_translation(t)
		TranslationServer.add_translation(t.base)


## Pick the form for the mage being played.
static func pick(s: String) -> String:
	if s.find("|") < 0: return s
	var f: bool = (force if force != "" else Save.d.get("gender", "m")) == "f"
	var out := ""
	var at := 0
	for m in _re.search_all(s):
		out += s.substr(at, m.get_start() - at) + m.get_string(2 if f else 1)
		at = m.get_end()
	return out + s.substr(at)


func _get_message(src_message: StringName, context: StringName) -> StringName:
	var m := base.get_message(src_message, context)
	return StringName(pick(String(m))) if m != &"" else m


func _get_plural_message(src_message: StringName, src_plural_message: StringName, n: int, context: StringName) -> StringName:
	return StringName(pick(String(base.get_plural_message(src_message, src_plural_message, n, context))))
