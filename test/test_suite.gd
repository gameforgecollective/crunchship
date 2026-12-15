extends Node
## Game-specific verification for Crunch & Ship.
## Exercises the real JamSim loop (pitch, code, rest, auto-ship), the localized
## content catalogs and the embedded content-stream manifest.

var _failures := PackedStringArray()
var _checks := 0
var _i18n: Node
var _tuning: Node
var _save_store: Node
var _audio: Node
var _stream: Node
var _font_theme: Node
var _saved_save_file: Variant = null


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	var save_path: String = SaveStore.SAVE_PATH
	_saved_save_file = FileAccess.get_file_as_bytes(save_path) if FileAccess.file_exists(save_path) else null
	_i18n = get_tree().root.get_node_or_null("I18n")
	_tuning = get_tree().root.get_node_or_null("TuningStore")
	_save_store = get_tree().root.get_node_or_null("SaveStore")
	_audio = get_tree().root.get_node_or_null("AudioDirector")
	_stream = get_tree().root.get_node_or_null("ContentStream")
	_font_theme = get_tree().root.get_node_or_null("ManusFontTheme")
	for item: Array in [
		[_i18n, "I18n"], [_tuning, "TuningStore"], [_save_store, "SaveStore"],
		[_audio, "AudioDirector"], [_stream, "ContentStream"], [_font_theme, "ManusFontTheme"],
	]:
		_check(item[0] != null, "%s autoload must exist" % item[1])
	_i18n.call("set_locale", "en")
	_test_localization()
	_test_tuning_schema()
	_test_content_stream()
	_test_assets()
	_test_sim_determinism()
	_test_full_jam_run()
	_test_save_store()
	_audio.call("release_streams")
	await get_tree().process_frame
	_restore_save_file()
	if _failures.is_empty():
		print("[game-generic-tests] PASS: %d checks" % _checks)
		get_tree().quit(0)
		return
	for failure: String in _failures:
		push_error("[game-generic-tests] " + failure)
	print("[game-generic-tests] FAIL: %d failures across %d checks" % [_failures.size(), _checks])
	get_tree().quit(1)


func _restore_save_file() -> void:
	var save_path: String = SaveStore.SAVE_PATH
	if _saved_save_file == null:
		if FileAccess.file_exists(save_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
		return
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file:
		file.store_buffer(_saved_save_file)
		file.close()


func _check(condition: bool, message: String) -> void:
	_checks += 1
	if not condition:
		_failures.append(message)


func _load_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return data if data is Dictionary else {}


func _test_localization() -> void:
	var en := _load_json("res://localization/en.json")
	var zh := _load_json("res://localization/zh-CN.json")
	_check(en.size() > 500, "English catalog must stay complete (got %d keys)" % en.size())
	_check(zh.size() > 500, "Chinese catalog must stay complete (got %d keys)" % zh.size())
	var missing := 0
	for key: String in en.keys():
		if not zh.has(key):
			missing += 1
	_check(missing == 0, "every English key must exist in the Chinese catalog (missing %d)" % missing)
	_i18n.call("set_locale", "en")
	var en_start := str(_i18n.call("t", "title.start"))
	_i18n.call("set_locale", "zh-CN")
	var zh_start := str(_i18n.call("t", "title.start"))
	_check(en_start != "" and en_start != "title.start", "English title.start must resolve")
	_check(zh_start != "" and zh_start != "title.start", "Chinese title.start must resolve")
	_check(en_start != zh_start, "locales must produce distinct title labels")
	_check(str(_i18n.call("t", "title.tagline")) != "title.tagline", "title.tagline must resolve")
	_i18n.call("set_locale", "en")


func _test_tuning_schema() -> void:
	var settings: Array = _tuning.call("get_settings")
	_check(settings.size() > 0, "tuning schema must expose settings")
	var valid := true
	for row: Dictionary in settings:
		if str(row.get("id", "")) == "" or not row.has("default"):
			valid = false
			break
	_check(valid, "every tuning setting must have an id and a default")
	_tuning.call("reset_defaults")


func _test_content_stream() -> void:
	var manifest := _load_json("res://config/segments.json")
	var segments: Array = manifest.get("segments", [])
	_check(segments.size() >= 8, "segment manifest must list all streamed packs (got %d)" % segments.size())
	var files_present := true
	var checked_files := 0
	for row: Dictionary in segments:
		for path: String in row.get("files", []):
			checked_files += 1
			if not FileAccess.file_exists(path):
				files_present = false
	_check(checked_files >= 80, "segment manifest must cover the art/audio library (%d files)" % checked_files)
	_check(files_present, "all manifest files must ship with the game")
	_check(bool(_stream.call("all_ready")), "embedded content must be ready without network")


func _test_assets() -> void:
	for path: String in [
		"res://assets/art/scene/title_bg.jpg",
		"res://assets/art/ui/sign_jam_review.png",
		"res://assets/art/ui/sign_jam_review_zh.png",
		"res://assets/art/critics/critic_cat.png",
		"res://assets/art/critics/critic_robot.png",
		"res://assets/art/critics/critic_wizard.png",
		"res://assets/art/critics/critic_punk.png",
		"res://assets/audio/music/jam.ogg",
		"res://assets/template/fonts/display/Sora-VF.subset.woff2",
	]:
		_check(ResourceLoader.exists(path), "asset must load: %s" % path)


func _test_sim_determinism() -> void:
	var a := JamSim.new()
	a.setup(424242, "generalist")
	var b := JamSim.new()
	b.setup(424242, "generalist")
	_check(a.theme_id == b.theme_id, "same seed must roll the same theme")
	_check(a.current_pending().get("options") == b.current_pending().get("options"), "same seed must offer the same first pitch")
	_check(str(a.current_pending().get("type")) == "pitch", "a fresh jam must open with a pitch card")
	_check(a.hours_left() == 48.0, "a fresh jam must start with 48 hours")
	_check(a.complete_count() == 0, "a fresh jam must start with no complete features")
	_check(a.has_feature("player"), "the player controller core feature must exist from the start")
	var first_id := str((a.current_pending().get("options") as Array)[0])
	var pick: Dictionary = a.choose_pitch(0)
	_check(bool(pick.ok), "choosing the first pitch must succeed")
	_check(a.has_feature(first_id), "the chosen pitch must be added to the backlog")
	_check(a.backlog.size() == 2, "the pitch must add one feature on top of the core feature")
	_check(float(a.get_entry(first_id).get("progress", -1.0)) == 0.0, "a new feature must start at zero progress")


func _test_full_jam_run() -> void:
	var sim := JamSim.new()
	sim.setup(424242, "generalist")
	sim.choose_pitch(0)
	var guard := 0
	while not sim.shipped and guard < 500:
		guard += 1
		var item: Dictionary = sim.current_pending()
		if not item.is_empty():
			match str(item.get("type")):
				"pitch":
					sim.choose_pitch(0)
				"tool":
					sim.choose_tool(0)
				"event":
					sim.choose_event(0)
				"buddy":
					sim.choose_buddy(99)
				_:
					sim.choose_event(0)
			continue
		if sim.energy < 25.0 and bool(sim.can_act("sleep").ok):
			sim.perform("sleep")
		elif sim.known_bugs() >= 5 and bool(sim.can_act("debug").ok):
			sim.perform("debug")
		elif bool(sim.can_act("code").ok):
			sim.perform("code")
		elif bool(sim.can_act("polish").ok):
			sim.perform("polish")
		elif bool(sim.can_act("playtest").ok):
			sim.perform("playtest")
		elif bool(sim.can_act("sleep").ok):
			sim.perform("sleep")
		else:
			break
	_check(sim.hours > 0.0, "the jam must consume hours")
	var result: Dictionary = sim.ship()
	_check(str(result.get("outcome")) == "shipped", "a jam with a complete core feature must ship (got %s)" % result.get("outcome"))
	_check(int(result.get("score", 0)) > 0, "a shipped jam must earn a positive score")
	_check(str(result.get("rank", "")) in ["S", "A", "B", "C", "D", "F"], "rank must be a known grade")
	_check(str(result.get("title", "")) != "", "the shipped jam must get a generated title")
	var critics: Array = result.get("critics", [])
	_check(critics.size() == 4, "all four critics must review the jam")
	_check(int(result.get("review_total", -1)) >= 0 and int(result.get("review_total", 99)) <= 40, "review total must stay within 0..40")
	_check(int(result.get("placement", 0)) >= 1 and int(result.get("placement", 0)) <= int(result.get("entries", 0)), "placement must fall within the entry list")
	_check(int(result.get("features", 0)) >= 1, "the shipped jam must contain at least one feature")
	var you_rows := 0
	for row: Dictionary in result.get("standings", []):
		if str(row.get("id", "")) == "you":
			you_rows += 1
	_check(you_rows == 1, "the player must appear exactly once in the standings")
	var again: Dictionary = sim.ship()
	_check(int(again.get("score", -1)) == int(result.get("score", -2)), "shipping twice must return the frozen result")


func _test_save_store() -> void:
	_save_store.set("_data", _save_store.call("_default_data"))
	_save_store.call("set_tutorial_completed", true)
	_check(bool(_save_store.call("is_tutorial_completed")), "tutorial completion must persist in the save store")
	_save_store.call("set_last_archetype", "generalist")
	_check(str(_save_store.call("get_last_archetype")) == "generalist", "last archetype must persist in the save store")
	_save_store.call("set_last_archetype", "artist")
	_check(str(_save_store.call("get_last_archetype")) == "generalist", "locked archetypes must not become the saved default")
