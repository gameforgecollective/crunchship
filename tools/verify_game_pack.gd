extends SceneTree
## Release-PCK verification for Crunch & Ship. Runs inside the exported pack.

var _failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_verify")


func _verify() -> void:
	_check(ProjectSettings.get_setting("application/config/name") == "Crunch & Ship", "exported identity")
	for path: String in [
		"res://assets/art/scene/title_bg.jpg",
		"res://assets/art/ui/sign_jam_review.png",
		"res://assets/art/ui/sign_jam_review_zh.png",
		"res://assets/art/critics/critic_cat.png",
		"res://assets/art/critics/critic_robot.png",
		"res://assets/art/critics/critic_wizard.png",
		"res://assets/art/critics/critic_punk.png",
		"res://assets/art/buddy/artist_happy.png",
		"res://assets/art/ui/bug_critter.png",
		"res://assets/audio/music/jam.ogg",
		"res://assets/template/fonts/display/Sora-VF.subset.woff2",
	]:
		_check(ResourceLoader.exists(path), "pack resource: " + path)
	# Source runs still have the test scene/tools on disk; only assert exclusions in a PCK.
	if not ResourceLoader.exists("res://test/test_suite.tscn"):
		_check(not ResourceLoader.exists("res://captures/roles/title_and_selection.png"), "capture evidence excluded")
		_check(not ResourceLoader.exists("res://tools/capture_native.gd"), "tooling excluded")
	for locale: String in ["en", "zh-CN"]:
		_check(FileAccess.file_exists("res://localization/%s.json" % locale), "exported locale: " + locale)
	var stream := root.get_node_or_null("ContentStream")
	_check(stream != null and bool(stream.call("all_ready")), "embedded content ready")
	var packed := load("res://scenes/main.tscn") as PackedScene
	_check(packed != null, "exported main scene")
	if packed != null:
		var main := packed.instantiate()
		root.add_child(main)
		await process_frame
		await process_frame
		_check(bool((main.get("_title_screen") as Control).visible), "pack boots to title")
		_check(not main.has_method("_open_tuning"), "release tuning entry point excluded")
		main.call("_start_new_run")
		await process_frame
		_check(main.get("_sim") != null and str(main.get("_screen")) == "jam", "pack starts gameplay")
		main.queue_free()
		await process_frame
	_test_jam_run()
	if _failures.is_empty():
		print("[game-pack] PASS: identity, resources, locales, embedded content, exclusions, boot, gameplay, jam loop")
		quit(0)
	else:
		for failure: String in _failures:
			push_error("[game-pack] " + failure)
		quit(1)


func _test_jam_run() -> void:
	var sim := JamSim.new()
	sim.setup(424242, "generalist")
	sim.choose_pitch(0)
	var guard := 0
	while not sim.shipped and guard < 400:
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
		elif bool(sim.can_act("code").ok):
			sim.perform("code")
		elif bool(sim.can_act("sleep").ok):
			sim.perform("sleep")
		else:
			break
	var result: Dictionary = sim.ship()
	_check(str(result.get("outcome")) == "shipped", "jam must ship")
	_check(int(result.get("score", 0)) > 0, "jam must score")
	_check((result.get("critics") as Array).size() == 4, "four critics must review")


func _check(condition: bool, context: String) -> void:
	if not condition and context not in _failures:
		_failures.append(context)
