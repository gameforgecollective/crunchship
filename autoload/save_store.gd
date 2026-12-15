extends Node



const SAVE_PATH:= "user://devloop_save.json"
const TEMP_PATH:= "user://devloop_save.tmp"
const SAVE_VERSION:= 1
const TUTORIAL_VERSION:= 1
const MAX_HISTORY_ROWS:= 10
const RANKS:= ["S", "A", "B", "C", "D", "F"]

var _data: Dictionary = {}


func _ready() -> void :
	_load()


func _default_data() -> Dictionary:
	return {
		"version": SAVE_VERSION, 
		"tutorial_version": 0, 
		"runs": 0, 
		"ships": 0, 
		"best_score": 0, 
		"best_rank": "", 
		"unlocked": ["generalist"], 
		"last_archetype": "generalist", 
		"history": [], 
		"locale": "", 


		"rules_unlocked": 1, 
		"last_rules": 0, 
	}


func _load() -> void :
	_data = _default_data()
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file:= FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary:
		return
	var candidate: Dictionary = parsed
	if int(candidate.get("version", 0)) != SAVE_VERSION:
		return
	_data.tutorial_version = clampi(int(candidate.get("tutorial_version", 0)), 0, TUTORIAL_VERSION)
	_data.runs = maxi(0, int(candidate.get("runs", 0)))
	_data.ships = maxi(0, int(candidate.get("ships", 0)))
	_data.best_score = clampi(int(candidate.get("best_score", 0)), 0, 999999999)
	var best_rank:= str(candidate.get("best_rank", ""))
	_data.best_rank = best_rank if best_rank in RANKS else ""
	var unlocked: Array = ["generalist"]
	var raw_unlocked: Variant = candidate.get("unlocked", [])
	if raw_unlocked is Array:
		for value: Variant in raw_unlocked:
			if str(value) in DevContent.ARCHETYPE_ORDER and str(value) not in unlocked:
				unlocked.append(str(value))
	_data.unlocked = unlocked
	var last:= str(candidate.get("last_archetype", "generalist"))
	_data.last_archetype = last if last in unlocked else "generalist"
	var rows: Array = []
	var raw_rows: Variant = candidate.get("history", [])
	if raw_rows is Array:
		for row: Variant in raw_rows:
			if row is Dictionary:
				rows.append(_sanitize_row(row))
	_data.history = rows
	var locale:= str(candidate.get("locale", ""))
	_data.locale = locale if locale in ["en", "zh-CN"] else ""

	_data.rules_unlocked = clampi(int(candidate.get("rules_unlocked", 1)), 1, DevContent.RULES.size())
	_data.last_rules = clampi(int(candidate.get("last_rules", 0)), 0, int(_data.rules_unlocked))
	_sort_and_trim()


func save() -> bool:
	var file:= FileAccess.open(TEMP_PATH, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(_data, "  "))
	file.close()
	var temporary:= ProjectSettings.globalize_path(TEMP_PATH)
	var destination:= ProjectSettings.globalize_path(SAVE_PATH)
	if FileAccess.file_exists(SAVE_PATH):
		var remove_error:= DirAccess.remove_absolute(destination)
		if remove_error != OK:
			return false
	return DirAccess.rename_absolute(temporary, destination) == OK



func get_locale() -> String:
	return str(_data.get("locale", ""))



func set_locale(locale: String) -> void :
	if locale not in ["en", "zh-CN"]:
		return
	_data.locale = locale
	save()


func is_tutorial_completed(version: int = TUTORIAL_VERSION) -> bool:
	return int(_data.get("tutorial_version", 0)) >= version


func set_tutorial_completed(completed: bool, version: int = TUTORIAL_VERSION) -> void :
	_data.tutorial_version = clampi(version, 0, TUTORIAL_VERSION) if completed else 0
	save()


func get_stat(key: String) -> Variant:
	return _data.get(key)


func unlocked_archetypes() -> Array:
	return (_data.get("unlocked", ["generalist"]) as Array).duplicate()


func is_unlocked(archetype: String) -> bool:
	return archetype in unlocked_archetypes()


func get_last_archetype() -> String:
	return str(_data.get("last_archetype", "generalist"))


func set_last_archetype(archetype: String) -> void :
	if is_unlocked(archetype):
		_data.last_archetype = archetype
		save()


func rules_unlocked() -> int:
	return int(_data.get("rules_unlocked", 1))


func get_last_rules() -> int:
	return clampi(int(_data.get("last_rules", 0)), 0, rules_unlocked())


func set_last_rules(tier: int) -> void :
	var value:= clampi(tier, 0, rules_unlocked())
	if value != int(_data.get("last_rules", 0)):
		_data.last_rules = value
		save()




func rules_unlock_for(result: Dictionary) -> int:
	var tier:= int(result.get("rules_tier", 0))
	var shipped:= str(result.get("outcome", "")) == "shipped"
	if not shipped or DevContent.rank_value(str(result.get("rank", "F"))) < DevContent.rank_value("B"):
		return 0
	if tier < rules_unlocked() or rules_unlocked() >= DevContent.RULES.size():
		return 0
	return rules_unlocked() + 1


func note_run_started() -> void :
	_data.runs = int(_data.get("runs", 0)) + 1
	save()



func record_result(result: Dictionary) -> Array:
	if not result.has("score") or not result.has("outcome"):
		return []
	var newly: Array = []
	var shipped:= str(result.outcome) == "shipped"
	if shipped:
		_data.ships = int(_data.get("ships", 0)) + 1
	var score:= clampi(int(result.score), 0, 999999999)
	_data.best_score = maxi(int(_data.get("best_score", 0)), score)
	var rank:= str(result.get("rank", "F"))
	if DevContent.rank_value(rank) > DevContent.rank_value(str(_data.get("best_rank", ""))):
		_data.best_rank = rank
	var unlocked: Array = _data.get("unlocked", ["generalist"])
	var rules:= {
		"hacker": shipped, 
		"artist": shipped and DevContent.rank_value(rank) >= 3, 
		"designer": shipped and DevContent.rank_value(rank) >= 4, 
	}
	for archetype: String in ["hacker", "artist", "designer"]:
		if bool(rules[archetype]) and archetype not in unlocked:
			unlocked.append(archetype)
			newly.append(archetype)
	_data.unlocked = unlocked
	var next_tier:= rules_unlock_for(result)
	if next_tier > 0:
		_data.rules_unlocked = next_tier
		newly.append("rules:%d" % next_tier)
	var buddy: Dictionary = result.get("buddy", {}) if result.get("buddy", {}) is Dictionary else {}
	var rows: Array = _data.get("history", [])
	rows.append(_sanitize_row({
		"score": score, "rank": rank, "title": str(result.get("title", "Untitled")), 
		"title_code": str(result.get("title_code", "")), "theme_id": str(result.get("theme_id", "")), 
		"theme": str(result.get("theme", "")), "archetype": str(result.get("archetype", "generalist")), 
		"outcome": str(result.outcome), "features": int(result.get("features", 0)), 
		"rules_tier": int(result.get("rules_tier", 0)), "buddy": str(buddy.get("id", "")), 
		"buddy_quit": bool(buddy.get("quit", false)), "rivals_beaten": int(result.get("rivals_beaten", 0)), 
		"rivals_total": int(result.get("rivals_total", 0)), 
		"created_at": int(Time.get_unix_time_from_system()), 
	}))
	_data.history = rows
	_sort_and_trim()
	save()
	return newly


func get_history() -> Array:
	return (_data.get("history", []) as Array).duplicate(true)


func reset_all() -> void :
	var locale:= str(_data.get("locale", ""))

	_data = _default_data()
	_data.locale = locale
	save()


func _sort_and_trim() -> void :
	var rows: Array = _data.get("history", [])
	rows.sort_custom(_row_before)
	if rows.size() > MAX_HISTORY_ROWS:
		rows.resize(MAX_HISTORY_ROWS)
	_data.history = rows


func _row_before(a: Dictionary, b: Dictionary) -> bool:
	if int(a.get("score", 0)) != int(b.get("score", 0)):
		return int(a.get("score", 0)) > int(b.get("score", 0))
	return int(a.get("created_at", 0)) < int(b.get("created_at", 0))


func _sanitize_row(row: Dictionary) -> Dictionary:
	var rank:= str(row.get("rank", "F"))
	return {
		"score": clampi(int(row.get("score", 0)), 0, 999999999), 
		"rank": rank if rank in RANKS else "F", 
		"title": str(row.get("title", "Untitled")).left(40), 
		"title_code": str(row.get("title_code", "")).left(64), 
		"theme": str(row.get("theme", "")).left(40), 
		"theme_id": str(row.get("theme_id", "")).left(24), 
		"archetype": str(row.get("archetype", "generalist")).left(16), 
		"outcome": str(row.get("outcome", "shipped")).left(16), 
		"features": clampi(int(row.get("features", 0)), 0, 99), 
		"rules_tier": clampi(int(row.get("rules_tier", 0)), 0, DevContent.RULES.size()), 
		"buddy": str(row.get("buddy", "")) if str(row.get("buddy", "")) in DevContent.BUDDIES else "", 
		"buddy_quit": bool(row.get("buddy_quit", false)), 
		"rivals_beaten": clampi(int(row.get("rivals_beaten", 0)), 0, 9), 
		"rivals_total": clampi(int(row.get("rivals_total", 0)), 0, 9), 
		"created_at": maxi(0, int(row.get("created_at", 0))), 
	}
