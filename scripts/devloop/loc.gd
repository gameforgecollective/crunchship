class_name Loc
extends RefCounted











static func _i18n() -> Node:
	var tree:= Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return null
	return tree.root.get_node_or_null("I18n")


static func locale() -> String:
	var i18n:= _i18n()
	return str(i18n.call("get_locale")) if i18n != null else "en"


static func is_zh() -> bool:
	return locale() == "zh-CN"




static func t(key: String, args: Dictionary = {}, fallback: String = "") -> String:
	var i18n:= _i18n()
	var result:= key
	if i18n != null:
		result = str(i18n.call("t", key, args))
	if result == key and fallback != "":
		result = fallback
		for token: Variant in args:
			result = result.replace("{%s}" % str(token), str(args[token]))
	return result



static func plural(key: String, n: int, args: Dictionary = {}) -> String:
	var merged:= args.duplicate()
	merged["n"] = n
	return t("%s.%s" % [key, "one" if n == 1 else "other"], merged)



static func msg(message: Variant) -> String:
	if message is String or message is StringName:
		return str(message)
	if not message is Dictionary:
		return str(message)
	var m: Dictionary = message
	if not m.has("key"):
		return str(m.get("text", ""))
	var args:= {}
	var raw: Variant = m.get("args", {})
	if raw is Dictionary:
		for token: Variant in raw:
			args[token] = ref(raw[token])
	if m.has("n"):
		return plural(str(m.key), int(m.n), args)
	return t(str(m.key), args)



static func ref(value: Variant) -> String:
	if not (value is String or value is StringName):
		return str(value)
	var s:= str(value)
	if not s.begins_with("@"):
		return s
	var sep:= s.find(":")
	if sep < 0:
		return s
	var kind:= s.substr(1, sep - 1)
	var id:= s.substr(sep + 1)
	match kind:
		"feature":
			return feature_name(id)
		"tool":
			return tool_name(id)
		"theme":
			return theme_name(id)
		"title":
			return game_title(id)
		"archetype":
			return archetype_name(id)
		"tag":
			return tag_name(id)
		"tagup":
			return tag_name(id).to_upper()
		"buddy":
			return buddy_label(id)
		"rival":
			return rival_name(id)
	return s




static func _field(kind: String, id: String, field: String, english: Variant) -> String:
	return t("content.%s.%s.%s" % [kind, id, field], {}, str(english) if english != null else id)


static func feature_name(id: String) -> String:
	return _field("feature", id, "name", DevContent.feature(id).get("name", id))


static func feature_desc(id: String) -> String:
	return _field("feature", id, "desc", DevContent.feature(id).get("desc", ""))


static func theme_name(id: String) -> String:
	return _field("theme", id, "name", (DevContent.THEMES.get(id, {}) as Dictionary).get("name", id))


static func theme_blurb(id: String) -> String:
	return _field("theme", id, "blurb", (DevContent.THEMES.get(id, {}) as Dictionary).get("blurb", ""))


static func tool_name(id: String) -> String:
	return _field("tool", id, "name", (DevContent.TOOLS.get(id, {}) as Dictionary).get("name", id))


static func tool_desc(id: String) -> String:
	return _field("tool", id, "desc", (DevContent.TOOLS.get(id, {}) as Dictionary).get("desc", ""))


static func archetype_name(id: String) -> String:
	return _field("archetype", id, "name", (DevContent.ARCHETYPES.get(id, {}) as Dictionary).get("name", id))


static func archetype_desc(id: String) -> String:
	return _field("archetype", id, "desc", (DevContent.ARCHETYPES.get(id, {}) as Dictionary).get("desc", ""))


static func archetype_unlock(id: String) -> String:
	return _field("archetype", id, "unlock", (DevContent.ARCHETYPES.get(id, {}) as Dictionary).get("unlock", ""))


static func action_name(id: String) -> String:
	return _field("action", id, "name", (DevContent.ACTIONS.get(id, {}) as Dictionary).get("name", id))


static func action_hint(id: String) -> String:
	return _field("action", id, "hint", (DevContent.ACTIONS.get(id, {}) as Dictionary).get("hint", ""))


static func event_title(id: String) -> String:
	return _field("event", id, "title", (DevContent.EVENTS.get(id, {}) as Dictionary).get("title", id))


static func event_text(id: String) -> String:
	return _field("event", id, "text", (DevContent.EVENTS.get(id, {}) as Dictionary).get("text", ""))


static func _event_choice(id: String, index: int) -> Dictionary:
	var choices: Array = (DevContent.EVENTS.get(id, {}) as Dictionary).get("choices", [])
	return choices[index] if index >= 0 and index < choices.size() else {}


static func event_choice_label(id: String, index: int) -> String:
	return _field("event", id, "c%d.label" % index, _event_choice(id, index).get("label", ""))


static func event_choice_hint(id: String, index: int) -> String:
	return _field("event", id, "c%d.hint" % index, _event_choice(id, index).get("hint", ""))


static func rank_title(rank: String) -> String:
	var english:= ""
	for row: Dictionary in DevContent.RANKS:
		if str(row.rank) == rank:
			english = str(row.title)
	return _field("rank", rank, "title", english)


static func tag_name(tag: String) -> String:
	return t("content.tag.%s" % tag, {}, tag)


static func critic_name(id: String) -> String:
	return _field("critic", id, "name", _critic(id).get("name", id))


static func critic_role(id: String) -> String:
	return _field("critic", id, "role", _critic(id).get("role", ""))


static func critic_quote(id: String, tier: int) -> String:
	var quotes: Array = JamSim.CRITIC_QUOTES.get(id, [])
	var english:= str(quotes[tier]) if tier >= 0 and tier < quotes.size() else ""
	return _field("critic", id, "q%d" % tier, english)


static func _critic(id: String) -> Dictionary:
	for row: Dictionary in JamSim.CRITICS:
		if str(row.id) == id:
			return row
	return {}



static func game_title(code: String) -> String:
	var parts:= code.split("|")
	if parts.size() != 4:
		return t("content.title.untitled", {}, "Untitled Prototype")
	var tag:= parts[0]
	var adj_i:= int(parts[1])
	var noun_id:= parts[2]
	var suffix_i:= int(parts[3])
	var adjectives: Array = DevContent.TITLE_ADJECTIVES.get(tag, ["?"])
	var adj:= t("content.title.adj.%s.%d" % [tag, adj_i], {}, str(adjectives[clampi(adj_i, 0, adjectives.size() - 1)]))
	var noun:= t("content.title.noun.%s" % noun_id, {}, str(DevContent.TITLE_NOUNS.get(noun_id, "Hero")))
	var suffixes: Array = DevContent.TITLE_SUFFIXES
	var suffix:= t("content.title.suffix.%d" % suffix_i, {}, str(suffixes[clampi(suffix_i, 0, suffixes.size() - 1)]))
	return t("content.title.format", {"adj": adj, "noun": noun, "suffix": suffix}, "{adj} {noun} {suffix}")



static func row_title(row: Dictionary) -> String:
	var code:= str(row.get("title_code", ""))
	return game_title(code) if code != "" else str(row.get("title", ""))


static func row_theme(row: Dictionary) -> String:
	var id:= str(row.get("theme_id", ""))
	return theme_name(id) if id != "" else str(row.get("theme", ""))



static func day_name(abbr: String) -> String:
	return t("hud.day." + abbr, {}, abbr.to_upper())



static func clock(label: String) -> String:
	var parts:= label.split(" ")
	if parts.size() != 2:
		return label
	return "%s %s" % [day_name(parts[0]), parts[1]]


static func buddy_role(id: String) -> String:
	return t("content.buddy.%s.role" % id, {}, id.capitalize())


static func buddy_name(id: String) -> String:
	return str(DevContent.BUDDY_NAMES.get(id, id))



static func buddy_label(id: String) -> String:
	return t("content.buddy.label", {"role": buddy_role(id), "name": buddy_name(id)}, "%s %s" % [buddy_role(id), buddy_name(id)])


static func buddy_desc(id: String) -> String:
	return t("content.buddy.%s.desc" % id)


static func rival_name(id: String) -> String:
	return t("content.rival.%s.name" % id, {}, str(DevContent.RIVALS.get(id, {}).get("name", id)))


static func rival_style(id: String) -> String:
	return t("content.rival.%s.style" % id)


static func rule_name(id: String) -> String:
	return t("content.rule.%s.name" % id, {}, id)


static func rule_desc(id: String) -> String:
	return t("content.rule.%s.desc" % id)
