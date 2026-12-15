extends Control




const OpenSourceLicenses = preload("res://scripts/manus/open_source_licenses.gd")


const BACKDROP_PATH:= "res://assets/art/scene/workstation_bg.jpg"
const CORKBOARD_PATH:= "res://assets/art/scene/corkboard.jpg"
const JAM_ART_SEGMENT:= "jam_art"
const UI_DIR:= "res://assets/art/ui/"
const ICON_DIR:= "res://assets/art/icons/"
const ACTION_COLORS:= {
	"code": Color("ff8a3d"), "debug": Color("3fa9ff"), "playtest": Color("37d67a"), "polish": Color("b06bff"), 
	"coffee": Color("ffc53d"), "nap": Color("4d7cff"), "sleep": Color("6a5cff"), "post": Color("22c7c7"), 
}
const KEY_W:= 76.0
const KEY_STEP:= 79.5
const BASH_SECONDS:= 5.0

const CHAT_POOLS:= {
	"ambient": 12, "code": 4, "bug": 5, "bash": 4, "bash_win": 3, "feature": 4, "post": 4, "roast": 4, 
	"sleep": 3, "coffee": 3, "buddy": 3, "buddy_quit": 2, "rival": 3, "crunch": 3, "polish": 2, 
}
const NOTE_COLORS:= {
	"Action": Color("ffb09a"), "Explore": Color("9ee8df"), "Art": Color("f7a8d8"), 
	"Tech": Color("a9c8ff"), "Cozy": Color("ffe28a"), "Chaos": Color("c9b3ff"), 
}
const GLYPHS:= ["</>", "{ }", "fn()", "++", "=>", "if", "[ ]", ";;", "0x1", "&&"]

const COACH_STEPS:= [
	{"target": "backlog"}, {"target": "actions"}, {"target": "screen"}, 
	{"target": "topbar"}, {"target": "ship"}, 
]

var _sim: JamSim
var _screen:= "title"
var _run_recorded:= false
var _coach_step:= -1
var _selected_archetype:= "generalist"
var _reduced:= false
var _t:= 0.0
var _display_hours:= 0.0
var _display_energy:= 100.0
var _last_hover_ms:= 0
var _crunch_on:= false
var _note_signature:= ""
var _gear_signature:= ""
var _last_log_count:= 0

var _backdrop: TextureRect
var _tod_tint: ColorRect
var _backdrop_dim: ColorRect
var _title_screen: TitleScreen
var _jam_screen: Control
var _results: ResultsScreen
var _modal: ModalHost
var _fx_layer: Control
var _gate: LoadingGate
var _stream_chip: Label
var _stream_chip_hide_at:= -1.0
var _cast_hint_for:= ""
var _coach: Control
var _vignette: TextureRect
var _lights: Array = []


var _topbar: Control
var _clock_root: Control
var _clock_hands: HudWidgets.ClockHands
var _day_label: Label
var _clock_label: Label
var _hours_label: Label
var _time_bar: ProgressBar
var _battery: HudWidgets.Battery
var _energy_label: Label
var _hype_root: Control
var _hype_label: Label
var _hype_flame: CPUParticles2D
var _jar_root: Control
var _jar_bugs: Control
var _bugs_label: Label
var _smell_label: Label
var _stink: CPUParticles2D
var _theme_root: Control
var _theme_sticker: TextureRect
var _theme_label: Label
var _theme_tags: HBoxContainer

var _cam_panel: PanelContainer
var _portrait: TextureRect
var _live_dot: Panel
var _mood_label: Label
var _mood_sub: Label
var _status_row: HBoxContainer
var _gear_row: HBoxContainer
var _score_card: PanelContainer
var _estimate_label: Label
var _estimate_rank: Label
var _combo_panel: PanelContainer
var _chat: LiveChat
var _buddy_cam: BuddyCam
var _synergy_row: HBoxContainer
var _rival_strip: RivalStrip
var _bash: BugBash
var _chat_next:= 0.0
var _chat_last_handle:= -1

var _crt: TextureRect
var _crt_glow: TextureRect
var _screen_area: Control
var _preview: BuildPreview
var _empty_label: Label
var _bug_layer: Control
var _build_label: Label
var _toast: TextureRect
var _toast_label: Label
var _streak_badge: PanelContainer
var _streak_label: Label
var _actions_row: Control
var _action_buttons: Dictionary = {}
var _hint_label: Label
var _log_box: VBoxContainer

var _board: Control
var _backlog_count: Label
var _backlog_list: GridContainer
var _ship_button: Button
var _ship_cap: TextureRect
var _ship_note: Label


func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	_backdrop = TextureRect.new()
	_backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DL.full_rect(_backdrop)
	add_child(_backdrop)
	_tod_tint = ColorRect.new()
	_tod_tint.color = Color(0.1, 0.1, 0.35, 0.0)
	_tod_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DL.full_rect(_tod_tint)
	add_child(_tod_tint)
	_backdrop_dim = ColorRect.new()
	_backdrop_dim.color = Color(0.04, 0.05, 0.1, 0.0)
	_backdrop_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DL.full_rect(_backdrop_dim)
	add_child(_backdrop_dim)
	_title_screen = TitleScreen.new()
	add_child(_title_screen)
	_title_screen.start_requested.connect(_on_start_requested)
	_title_screen.how_to_requested.connect(_on_how_to_requested)
	_title_screen.hall_requested.connect(_on_hall_requested)
	_title_screen.licenses_requested.connect( func() -> void : OpenSourceLicenses.open(self))
	_title_screen.language_requested.connect(_on_language_requested)
	_results = ResultsScreen.new()
	add_child(_results)
	_results.again_requested.connect(_start_new_run)
	_results.title_requested.connect(_show_title)
	_vignette = TextureRect.new()
	var vignette_tex:= GradientTexture2D.new()
	vignette_tex.fill = GradientTexture2D.FILL_RADIAL
	vignette_tex.fill_from = Vector2(0.5, 0.5)
	vignette_tex.fill_to = Vector2(1.05, 1.05)
	var ramp:= Gradient.new()
	ramp.set_color(0, Color(1, 0.1, 0.15, 0.0))
	ramp.add_point(0.55, Color(1, 0.1, 0.15, 0.0))
	ramp.set_color(ramp.get_point_count() - 1, Color(1, 0.12, 0.18, 0.55))
	vignette_tex.gradient = ramp
	vignette_tex.width = 256
	vignette_tex.height = 256
	_vignette.texture = vignette_tex
	_vignette.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_vignette.stretch_mode = TextureRect.STRETCH_SCALE
	_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DL.full_rect(_vignette)
	_vignette.visible = false
	add_child(_vignette)
	_fx_layer = Control.new()
	_fx_layer.name = "FxLayer"
	DL.full_rect(_fx_layer)
	_fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fx_layer)
	_build_coach()
	_modal = ModalHost.new()
	add_child(_modal)
	_modal.picked.connect(_on_modal_picked)
	_modal.fx_layer = _fx_layer
	_gate = LoadingGate.new()
	add_child(_gate)
	_build_stream_chip()


	ContentStream.heat_probe = _content_heat
	get_tree().create_timer(0.5).timeout.connect(ContentStream.start)
	TuningStore.value_changed.connect(_on_tuning_changed)
	_apply_tuning()
	_show_title()


func _process(delta: float) -> void :
	_t += delta
	_update_stream_ui()
	if _screen != "jam" or _sim == null or not _jam_screen.visible:
		return
	_display_hours = lerpf(_display_hours, _sim.hours, clampf(delta * 5.0, 0.0, 1.0))
	_display_energy = lerpf(_display_energy, maxf(0.0, _sim.energy), clampf(delta * 6.0, 0.0, 1.0))
	_clock_hands.hour_value = fmod(float(JamSim.START_HOUR_OF_DAY) + _display_hours, 24.0)
	_clock_hands.queue_redraw()
	_battery.level = _display_energy / maxf(1.0, _sim.max_energy)
	_battery.blink = _sim.energy < 25.0
	_battery.queue_redraw()
	_live_dot.modulate.a = 0.35 + 0.65 * absf(sin(_t * 2.6))
	_theme_sticker.modulate = Color.from_hsv(fmod(_t * 0.05, 1.0), 0.12, 1.0)
	for index: int in _lights.size():
		var bulb: Sprite2D = _lights[index]
		bulb.modulate.a = 0.55 + 0.45 * sin(_t * (1.3 + (index % 5) * 0.37) + index)
	if _crunch_on and not _reduced:
		_vignette.modulate.a = 0.55 + 0.35 * sin(_t * 4.0)
		_clock_root.rotation = sin(_t * 30.0) * 0.05 if fmod(_t, 2.0) < 0.35 else 0.0
	if not _reduced:
		for bug: Node in _jar_bugs.get_children():
			var critter:= bug as Control
			if critter != null and critter.has_meta("home"):
				var seed_value:= float(critter.get_meta("seed", 0.0))
				critter.position = (critter.get_meta("home") as Vector2) + Vector2(sin(_t * 3.0 + seed_value) * 2.5, cos(_t * 2.4 + seed_value) * 2.0)
	_crt_glow.modulate.a = 0.45 + 0.1 * sin(_t * 1.7)
	_tick_chat()
	_bash.frozen = _modal.is_open() or _coach.visible
	if _sim.complete_count() >= 3 and not _reduced and not _ship_button.is_hovered():
		var pulse:= 1.0 + 0.025 * sin(_t * 4.0)
		_ship_cap.scale = Vector2(pulse, pulse)







func _on_language_requested() -> void :
	I18n.toggle_locale()
	SaveStore.set_last_archetype(_title_screen.selected)
	get_tree().call_deferred("reload_current_scene")






func _await_cjk_font() -> bool:
	if not ContentStream.needs_cjk_font():
		return true
	_gate.reduced_motion = _reduced
	_gate.open(ContentStream.CJK_SEGMENT, I18n.t("loading.cjk_title"), I18n.t("loading.use_english"))
	var ok: bool = await _gate.finished
	if ok:
		return _screen == "title"
	I18n.set_locale("en")
	SaveStore.set_last_archetype(_title_screen.selected)
	get_tree().call_deferred("reload_current_scene")
	return false


func _on_how_to_requested() -> void :
	if _gate.visible or not await _await_cjk_font():
		return
	_modal.show_how_to_play()


func _on_hall_requested() -> void :
	if _gate.visible or not await _await_cjk_font():
		return
	_modal.show_hall_of_fame(SaveStore.get_history())


func _show_title() -> void :
	_screen = "title"
	_modal.close()
	if _bash != null:
		_bash.cancel()
	_coach.visible = false
	if _jam_screen != null:
		_jam_screen.visible = false
	_results.visible = false
	_vignette.visible = false
	_crunch_on = false
	_title_screen.visible = true
	_backdrop.visible = false
	_tod_tint.color.a = 0.0
	_backdrop_dim.color = Color(0.04, 0.05, 0.1, 0.0)
	_title_screen.refresh()
	_title_screen.call_deferred("focus_start")
	_play_music("music.title")


func _on_start_requested(archetype: String) -> void :
	if _gate.visible:
		return
	_selected_archetype = archetype
	if not await _await_cjk_font():
		return

	if archetype != "generalist" and SaveStore.is_unlocked(archetype) and not ContentStream.is_ready("cast"):
		_gate.reduced_motion = _reduced
		_gate.open("cast", I18n.t("loading.cast_title"), I18n.t("loading.back"))
		var ok: bool = await _gate.finished
		if not ok or _screen != "title":
			_title_screen.call_deferred("focus_start")
			return

	if not ContentStream.is_ready(JAM_ART_SEGMENT):
		_gate.reduced_motion = _reduced
		_gate.open(JAM_ART_SEGMENT, I18n.t("loading.jam_title"), I18n.t("loading.back"))
		var desk_ok: bool = await _gate.finished
		if not desk_ok or _screen != "title":
			_title_screen.call_deferred("focus_start")
			return
	_start_new_run()


func _start_new_run() -> void :
	AudioDirector.unlock_audio()
	_ensure_jam_screen()
	TuningStore.end_run()
	TuningStore.begin_run(false)
	_sim = JamSim.new()
	var archetype:= _selected_archetype if SaveStore.is_unlocked(_selected_archetype) else SaveStore.get_last_archetype()
	_sim.setup(int(Time.get_ticks_usec() % 2147483647) ^ randi(), archetype, {
		"jam_hours": float(TuningStore.get_value("gameplay.jam.hours", 48.0)), 
		"start_energy": float(TuningStore.get_value("gameplay.energy.start", 100.0)), 
		"bug_rate": float(TuningStore.get_value("gameplay.bugs.rate", 1.0)), 
		"event_chance": float(TuningStore.get_value("gameplay.events.chance", 0.3)), 
		"rules": SaveStore.get_last_rules(), 
	})
	SaveStore.note_run_started()
	_run_recorded = false
	_coach_step = -1
	_screen = "jam"
	_crunch_on = false
	_vignette.visible = false
	_clock_root.rotation = 0.0
	_note_signature = ""
	_gear_signature = ""
	_last_log_count = 0
	_display_hours = 0.0
	_display_energy = _sim.energy
	for child: Node in _bug_layer.get_children():
		child.queue_free()
	_bash.cancel()
	_buddy_cam.show_buddy("", false)
	_rival_strip.setup(_sim.rivals)
	_chat_next = _t + 2.5
	for i: int in 2:
		_chat_say("ambient")
	_title_screen.visible = false
	_results.visible = false
	_backdrop.visible = true
	_jam_screen.visible = true
	_backdrop_dim.color = Color(0.04, 0.05, 0.1, 0.35)
	_refresh()
	_play_music("music.gameplay")
	if not _reduced:
		_jam_screen.modulate.a = 0.0
		var tween:= _jam_screen.create_tween()
		tween.tween_property(_jam_screen, "modulate:a", 1.0, 0.35)
	_advance_flow()


func _advance_flow() -> void :
	if _sim == null or _screen != "jam":
		return
	if _sim.shipped:
		_finish_run()
		return

	if _bash != null and _bash.is_active():
		return
	var item:= _sim.current_pending()
	if item.is_empty():
		if _modal.kind in ["pitch", "tool", "event", "buddy"]:
			_modal.close()
		if not SaveStore.is_tutorial_completed() and _coach_step < 0:
			_start_coach()
		return
	match str(item.type):
		"pitch":
			AudioDirector.play_cue("sfx.deal")
			_modal.show_pitch(_sim, item)
		"tool":
			AudioDirector.play_cue("sfx.tool")
			_modal.show_tool(_sim, item)
		"event":
			AudioDirector.play_cue("sfx.event")
			_modal.show_event(_sim, item)
		"buddy":
			AudioDirector.play_cue("sfx.deal")
			_modal.show_buddy(_sim, item)


func _finish_run() -> void :
	if _screen == "results":
		return
	_modal.close()
	_coach.visible = false
	_bash.cancel()
	var result:= _sim.result
	var newly: Array = []
	var is_best:= false
	if not _run_recorded:
		_run_recorded = true
		is_best = int(result.score) > int(SaveStore.get_stat("best_score"))
		newly = SaveStore.record_result(result)
		TuningStore.end_run()
	_screen = "results"
	_refresh()
	var stars:= 0
	for entry: Dictionary in _sim.backlog:
		stars += int(entry.stars)
	_crunch_on = false
	_vignette.visible = false
	var shipped:= str(result.outcome) == "shipped"
	AudioDirector.stop_music(0.6)
	if not _reduced and is_inside_tree():
		AudioDirector.play_cue("sfx.launch" if shipped else "sfx.crash")
		_launch_rocket(shipped)
		_show_toast(I18n.t("toast.uploading") if shipped else I18n.t("toast.crashed"), DL.ORANGE if shipped else DL.RED)
		await get_tree().create_timer(1.3).timeout
	if _screen != "results":
		return


	if not ContentStream.is_ready("results"):
		_gate.reduced_motion = _reduced
		_gate.open("results", I18n.t("loading.results_title"), I18n.t("loading.skip"))
		await _gate.finished
		if _screen != "results":
			return
	_jam_screen.visible = false
	_backdrop.visible = false
	_results.show_result(result, newly, stars, is_best)


func _on_modal_picked(kind: String, index: int) -> void :
	match kind:
		"pitch":
			_apply_fx(_sim.choose_pitch(index).get("fx", []))
		"tool":
			_apply_fx(_sim.choose_tool(index).get("fx", []))
			if index >= 0:
				_celebrate_gear()
		"event":
			_apply_fx(_sim.choose_event(index).get("fx", []))
		"buddy":
			_apply_fx(_sim.choose_buddy(index).get("fx", []))
		"ship_confirm":
			_modal.close()
			if index == 0:
				_sim.ship(false)
		"pause":
			_modal.close()
			AudioDirector.set_game_paused(false)
			match index:
				1:
					_modal.show_how_to_play()
					return
				2:
					_modal.show_dialog("abandon", I18n.t("abandon.title"), I18n.t("abandon.question"), [I18n.t("abandon.body")], 
						[[I18n.t("abandon.confirm"), "danger"], [I18n.t("abandon.cancel"), "secondary"]], 480.0)
					return
				3:
					_start_coach(true)
		"abandon":
			_modal.close()
			if index == 0:
				TuningStore.end_run()
				_sim = null
				_show_title()
				return
		_:
			_modal.close()
	if _sim != null:
		_refresh()
		_advance_flow()


func _unhandled_input(event: InputEvent) -> void :
	AudioDirector.unlock_audio()
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		if _coach.visible:
			_end_coach()
		elif _modal.is_open():
			if _modal.kind in ["pause", "howto", "hall", "ship_confirm", "abandon"]:
				_on_modal_picked(_modal.kind, 1 if _modal.kind in ["ship_confirm", "abandon"] else 0)
		elif _screen == "jam":
			_open_pause()
		return
	if _screen != "jam" or _modal.is_open() or _coach.visible or _sim == null:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key:= (event as InputEventKey).physical_keycode
		if _bash.is_active() and key in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			get_viewport().set_input_as_handled()
			_bash.hit_lead()
			return
		if key >= KEY_1 and key < KEY_1 + DevContent.ACTION_ORDER.size():
			get_viewport().set_input_as_handled()
			_on_action(str(DevContent.ACTION_ORDER[key - KEY_1]))
			return
	if event.is_action_pressed("move_up"):
		_cycle_focus(-1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("move_down"):
		_cycle_focus(1)
		get_viewport().set_input_as_handled()


func _open_pause() -> void :
	AudioDirector.set_game_paused(true)
	_modal.show_menu("pause", I18n.t("pause.title"), I18n.t("pause.body"), 
		[[I18n.t("pause.resume"), "primary"], [I18n.t("pause.how_to"), "secondary"], [I18n.t("pause.abandon"), "danger"], [I18n.t("pause.tutorial"), "ghost"]])


func _cycle_focus(direction: int) -> void :
	if _sim.backlog.is_empty():
		return
	var index:= 0
	for i: int in _sim.backlog.size():
		if str(_sim.backlog[i].id) == _sim.focus_id:
			index = i
	index = posmod(index + direction, _sim.backlog.size())
	_on_focus_feature(str(_sim.backlog[index].id))


func _play_music(cue: String) -> void :
	if AudioDirector.current_music() != cue:
		AudioDirector.play_music(cue, 1.2)


func _hover_tick() -> void :
	var now:= Time.get_ticks_msec()
	if now - _last_hover_ms > 70:
		_last_hover_ms = now
		AudioDirector.play_cue("ui.hover", randf_range(0.95, 1.1))




func _on_action(action_id: String) -> void :
	if _sim == null or _sim.is_busy() or _screen != "jam":
		return
	var button: Control = _action_buttons.get(action_id)
	var check:= _sim.can_act(action_id)
	if not bool(check.ok):
		AudioDirector.play_cue("ui.error")
		_hint_label.text = Loc.msg(check.reason)
		_hint_label.add_theme_color_override("font_color", Color("ff8a95"))
		FX.wiggle(button)
		return
	var focus_before:= _sim.focus_id
	var known_before:= _sim.known_bugs()
	var hours_before:= _sim.hours

	_bash.cancel()
	_press_keycap(action_id)
	var result:= _sim.perform(action_id)
	var fx: Array = result.get("fx", [])
	_action_feedback(action_id, focus_before, known_before, fx)
	if _sim.hours - hours_before >= 0.49:
		AudioDirector.play_cue("sfx.tick", randf_range(0.95, 1.1))
		FX.punch(_clock_root, 0.12)
	_apply_fx(fx)
	_refresh()
	_advance_flow()


func _on_focus_feature(feature_id: String) -> void :
	if _sim == null or _sim.shipped or feature_id == _sim.focus_id:
		return
	if _sim.set_focus(feature_id):
		AudioDirector.play_cue("ui.select", randf_range(0.95, 1.1))
		_refresh()
		var note:= _card_for(feature_id)
		if note != null:
			FX.punch(note, 0.08)
			FX.burst(_fx_layer, _center_of(note), "dust", Color(1, 0.95, 0.7), 0.6)


func _on_cut_feature(feature_id: String) -> void :
	var note:= _card_for(feature_id)
	var at:= _center_of(note)
	var result:= _sim.cut_feature(feature_id)
	if not bool(result.ok):
		AudioDirector.play_cue("ui.error")
		_hint_label.text = str(result.get("reason", ""))
		return
	AudioDirector.play_cue("ui.cancel")
	FX.burst(_fx_layer, at, "smoke", Color(0.9, 0.85, 0.8, 0.8))
	FX.popup(_fx_layer, I18n.t("popup.cut"), at, DL.MUTED, 22)
	_apply_fx(result.get("fx", []))
	_refresh()
	_advance_flow()


func _on_ship_pressed() -> void :
	if _sim == null or _sim.is_busy():
		return
	FX.squash(_ship_cap)
	FX.burst(_fx_layer, _center_of(_ship_button), "sparkle", Color(1, 0.5, 0.4), 0.6)
	var unfinished:= 0
	for entry: Dictionary in _sim.backlog:
		if not bool(entry.complete) and float(entry.progress) > 0.0:
			unfinished += 1
	var lines: Array = []
	lines.append(I18n.t("ship.summary", {"done": _sim.complete_count(), "known": _sim.known_bugs(), "smell": I18n.t("hud.smell." + _bug_smell())}))
	if not _sim.is_complete("player"):
		lines.append(I18n.t("ship.no_player"))
	if unfinished > 0:
		lines.append(Loc.plural("ship.unfinished", unfinished))
	if _sim.complete_count() >= 3 and _sim.hours_left() >= 1.0:
		lines.append(I18n.t("ship.early", {"bonus": DL.fmt_int(int(floor(_sim.hours_left())) * 12), "hours": int(floor(_sim.hours_left()))}))
	var synergies:= _sim.active_synergies()
	if not synergies.is_empty():
		var parts: Array = []
		for row: Dictionary in synergies:
			parts.append("%s x%.2f" % [Loc.tag_name(str(row.tag)), float(row.mult)])
		lines.append(I18n.t("ship.synergies", {"list": I18n.t("hud.list_sep").join(parts)}))
	lines.append(I18n.t("ship.estimate", {"score": DL.fmt_int(_sim.estimate_score())}))
	_modal.show_dialog("ship_confirm", I18n.t("ship.title"), I18n.t("ship.question", {"title": Loc.game_title(_sim._game_title_code(_sim.complete_ids()))}), lines, 
		[[I18n.t("ship.confirm"), "primary"], [I18n.t("ship.cancel"), "secondary"]], 640.0)




func _center_of(node: Control) -> Vector2:
	if node == null or not is_instance_valid(node):
		return size * 0.5
	return node.get_global_rect().get_center()


func _screen_center() -> Vector2:
	return _screen_area.get_global_rect().get_center()


func _press_keycap(action_id: String) -> void :
	var button: Control = _action_buttons.get(action_id)
	if button == null:
		return
	FX.squash(button.get_node("Cap"))
	var color: Color = ACTION_COLORS[action_id]
	var at:= _center_of(button)
	FX.ring(_fx_layer, at, Color(color, 0.8), 60.0, 0.35)
	FX.burst(_fx_layer, at + Vector2(0, -20), "stars", color.lightened(0.3), 0.45)
	var glow:= button.get_node("Glow") as CanvasItem
	glow.modulate.a = 0.95
	var tween:= glow.create_tween()
	tween.tween_property(glow, "modulate:a", 0.25, 0.45)
	match action_id:
		"code":
			AudioDirector.play_cue("sfx.code", randf_range(0.95, 1.1))
		"debug":
			AudioDirector.play_cue("sfx.debug", randf_range(0.95, 1.05))
		"playtest":
			AudioDirector.play_cue("sfx.playtest")
		"polish":
			AudioDirector.play_cue("sfx.polish", randf_range(0.97, 1.05))
		"coffee":
			AudioDirector.play_cue("sfx.coffee")
		"nap":
			AudioDirector.play_cue("sfx.nap")
		"sleep":
			AudioDirector.play_cue("sfx.sleep")
		"post":
			AudioDirector.play_cue("sfx.playtest", 1.25)
	AudioDirector.play_cue("sfx.key", randf_range(0.9, 1.15))


func _action_feedback(action_id: String, focus_before: String, known_before: int, fx: Array) -> void :
	var screen_c:= _screen_center()
	match action_id:
		"code":
			var gained:= 1.0
			for item: Dictionary in fx:
				if str(item.get("kind", "")) == "progress":
					var progress_msg: Variant = item.get("text", {})
					if progress_msg is Dictionary:
						gained = float(str((progress_msg as Dictionary).get("args", {}).get("amount", "1")))
			var target:= _center_of(_card_for(focus_before))
			var count:= clampi(int(round(gained)) + 1, 2, 6)
			for i: int in count:
				_spawn_glyph(screen_c + Vector2(randf_range(-120, 120), randf_range(-60, 60)), target, i, ACTION_COLORS.code, focus_before)
			FX.burst(_fx_layer, screen_c, "bubbles", Color(0.6, 0.85, 1.0), 0.7)
		"debug":
			var jar:= _center_of(_jar_root)
			var fixed:= maxi(0, known_before - _sim.known_bugs())
			FX.burst(_fx_layer, jar, "zap", Color(0.55, 0.85, 1.0))
			FX.glow(_fx_layer, jar, Color(0.4, 0.75, 1.0, 0.8), 130.0)
			FX.shake(_jar_root, 5.0, 0.25)
			for i: int in fixed:
				_squash_from_jar(i)
		"playtest":
			var sweep:= HudWidgets.Sweep.new()
			DL.full_rect(sweep)
			_screen_area.add_child(sweep)
			FX.burst(_fx_layer, screen_c, "twirl", Color(0.4, 1.0, 0.6, 0.6), 0.8)
		"polish":
			var target:= _center_of(_card_for(focus_before))
			FX.burst(_fx_layer, target, "sparkle", Color(1, 0.9, 0.5))
			FX.burst(_fx_layer, target, "magic", Color(0.8, 0.6, 1.0))
			FX.glow(_fx_layer, target, Color(1, 0.85, 0.4, 0.8), 150.0)
			FX.flash(_screen_area, Color(1, 1, 1, 0.35), 0.3)
			FX.burst(_fx_layer, screen_c, "sparkle", Color(1, 0.95, 0.7), 0.8)
		"coffee":
			var cam:= _cam_panel.get_global_rect()
			FX.burst(_fx_layer, Vector2(cam.end.x - 60, cam.end.y - 60), "steam", Color(1, 1, 1, 0.8))
			FX.burst(_fx_layer, _center_of(_battery), "zap", Color(1, 0.85, 0.3))
			FX.shake(_portrait, 4.0, 0.4)
			FX.punch(_battery, 0.2)
		"nap", "sleep":
			var cam_c:= _center_of(_cam_panel)
			for i: int in (3 if action_id == "nap" else 5):
				var z:= FX.popup(_fx_layer, "Z" if i % 2 == 0 else "z", cam_c + Vector2(20 + i * 16, -30 - i * 10), Color("b9c6ff"), 22 + i * 4, 70.0, 0.6 + i * 0.12)
				if z != null and not _reduced:
					z.modulate.a = 0.0
					var tween:= z.create_tween()
					tween.tween_interval(i * 0.15)
					tween.tween_property(z, "modulate:a", 1.0, 0.1)
			FX.punch(_battery, 0.2)
			FX.burst(_fx_layer, _center_of(_battery), "sparkle", Color(0.5, 1.0, 0.7), 0.7)
			if action_id == "sleep":
				FX.flash(_fx_layer, Color(0.02, 0.02, 0.08, 0.85), 0.9)
				_chat_say("sleep")
		"post":
			var chat_c:= _center_of(_chat)
			var roast:= false
			for item: Dictionary in fx:
				if str(item.get("kind", "")) == "post" and str(item.get("mood", "")) == "roast":
					roast = true
			if roast:
				FX.burst(_fx_layer, chat_c, "smoke", Color(0.5, 0.45, 0.45, 0.8), 1.2)
				FX.burst(_fx_layer, chat_c, "flame", Color(1, 0.45, 0.2), 0.8)
				FX.shake(_chat, 6.0, 0.35)
				for i: int in 3:
					_chat_say("roast")
			else:
				FX.ring(_fx_layer, chat_c, Color(0.35, 0.95, 0.95, 0.9), 150.0, 0.5)
				FX.burst(_fx_layer, chat_c, "confetti", Color.WHITE, 0.6)
				FX.burst(_fx_layer, _center_of(_hype_root), "flame", Color(1, 0.6, 0.2), 1.2)
				_chat.hearts(6)
				for i: int in 3:
					_chat_say("post")
	if action_id == "coffee" and randf() < 0.5:
		_chat_say("coffee")
	elif action_id == "code" and randf() < 0.35:
		_chat_say("code")
	elif action_id == "polish":
		_chat_say("polish")


func _spawn_glyph(from: Vector2, to: Vector2, index: int, color: Color, feature_id: String) -> void :
	if _reduced:
		return
	var glyph:= DL.label(str(GLYPHS[randi() % GLYPHS.size()]), 18, Color.WHITE, "bold")
	glyph.add_theme_color_override("font_outline_color", color.darkened(0.3))
	glyph.add_theme_constant_override("outline_size", 8)
	_fx_layer.add_child(glyph)
	glyph.reset_size()
	glyph.position = from - glyph.size * 0.5
	glyph.pivot_offset = glyph.size * 0.5
	glyph.scale = Vector2(0.2, 0.2)
	var intro:= glyph.create_tween()
	intro.tween_interval(index * 0.07)
	intro.tween_property(glyph, "scale", Vector2(1.2, 1.2), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	intro.tween_callback( func() -> void :
		FX.fly(glyph, glyph.position + glyph.size * 0.5, to, 0.45 + index * 0.04, func() -> void :
			AudioDirector.play_cue("sfx.bubble", 0.9 + index * 0.09)
			FX.burst(_fx_layer, to, "stars", color.lightened(0.3), 0.35)
			FX.punch(_card_for(feature_id), 0.05, 0.14)
		, -90.0))


func _squash_from_jar(index: int) -> void :
	if _reduced:
		return
	var jar:= _center_of(_jar_root)
	var bug:= DL.icon(_ui("bug_critter"), 30)
	_fx_layer.add_child(bug)
	bug.position = jar - Vector2(15, 15)
	var target:= jar + Vector2(randf_range(-90, 90), randf_range(70, 130))
	var tween:= bug.create_tween()
	tween.tween_interval(index * 0.12)
	tween.tween_property(bug, "position", target - Vector2(15, 15), 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_callback( func() -> void :
		AudioDirector.play_cue("sfx.squash", randf_range(0.9, 1.15))
		FX.burst(_fx_layer, target, "splat", Color(0.55, 0.95, 0.4))
		FX.popup(_fx_layer, I18n.t("popup.minus_bug"), target + Vector2(0, -20), DL.TEAL, 18)
		bug.queue_free())


func _apply_fx(fx: Array) -> void :
	var offset:= 0
	var complete_seen:= false
	for item: Dictionary in fx:
		var kind:= str(item.get("kind", "info"))
		var color:= DL.TEXT
		var anchor:= _screen_center() + Vector2(0, -40)
		var feature:= str(item.get("feature", ""))
		var note:= _card_for(feature) if not feature.is_empty() and kind != "rival" else null
		match kind:
			"progress":
				continue
			"bash":
				_start_bash(int(item.get("count", 1)))
				continue
			"post":
				color = Color("7ef0f0") if str(item.get("mood", "")) != "roast" else DL.RED
				anchor = _center_of(_chat) + Vector2(0, -60)
			"rival":
				var rival_id:= str(item.get("rival", ""))
				_rival_strip.taunt(rival_id, Loc.msg(item.get("text", "")))
				FX.burst(_fx_layer, _rival_strip.center_of(rival_id), "stars", Color(1, 0.85, 0.4), 0.5)
				AudioDirector.play_cue("sfx.bubble", 0.8)
				if randf() < 0.6:
					_chat_say("rival", {"rival": Loc.rival_name(rival_id)})
				continue
			"buddy_hired":
				_buddy_cam.show_buddy(str(item.get("buddy", "")), true)
				_buddy_cam.sync(_sim.buddy_morale, _sim.buddy_grumpy, _sim.buddy_quit)
				var cam_at:= _buddy_cam.portrait_center()
				AudioDirector.play_cue("sfx.synergy")
				FX.burst(_fx_layer, cam_at, "confetti", Color.WHITE, 0.7)
				FX.burst(_fx_layer, cam_at, "sparkle", BuddyCam.RING_COLORS.get(str(item.get("buddy", "")), Color.WHITE))
				FX.ring(_fx_layer, cam_at, Color(1, 1, 1, 0.9), 70.0)
				_show_toast(Loc.msg(item.get("text", "")).to_upper(), DL.TEAL)
				_chat_say("buddy", {"buddy": Loc.buddy_name(str(item.get("buddy", "")))})
				continue
			"buddy_progress":
				_buddy_cam.pulse(Color("ffb46b"))
				var target:= _card_for(feature)
				if target != null:
					_spawn_glyph(_buddy_cam.portrait_center(), _center_of(target), 0, Color("ffb46b"), feature)
				continue
			"buddy_hype":
				_buddy_cam.pulse(Color("c9a2ff"))
				AudioDirector.play_cue("sfx.hype", 1.2)
				FX.burst(_fx_layer, _buddy_cam.portrait_center(), "magic", Color(0.8, 0.6, 1.0), 0.6)
				FX.punch(_hype_root, 0.12)
				color = Color("d9b8ff")
				anchor = _buddy_cam.portrait_center() + Vector2(0, 30)
			"buddy_found":
				_buddy_cam.pulse(Color("7ee0c3"))
				AudioDirector.play_cue("sfx.bug")
				_bugs_to_jar(1)
				color = Color("9ff0d8")
				anchor = _buddy_cam.portrait_center() + Vector2(0, 30)
				note = null
			"buddy_fixed":
				_buddy_cam.pulse(Color("7ee0c3"))
				_squash_from_jar(0)
				color = DL.TEAL
				anchor = _buddy_cam.portrait_center() + Vector2(0, 30)
			"buddy_crunch":
				color = Color("ff9fae")
				anchor = _buddy_cam.portrait_center() + Vector2(0, 30)
			"buddy_grumpy":
				AudioDirector.play_cue("sfx.streak_break")
				FX.burst(_fx_layer, _buddy_cam.portrait_center() + Vector2(0, -30), "smoke", Color(0.4, 0.4, 0.5, 0.9), 0.8)
				FX.shake(_buddy_cam, 5.0, 0.3)
				_show_toast(Loc.msg(item.get("text", "")).to_upper(), DL.ORANGE)
				continue
			"buddy_quit":
				AudioDirector.play_cue("sfx.crash")
				FX.burst(_fx_layer, _buddy_cam.portrait_center(), "smoke", Color(0.35, 0.35, 0.4, 0.95), 1.4)
				FX.shake(_jam_screen, 7.0, 0.35)
				_show_toast(Loc.msg(item.get("text", "")).to_upper(), DL.RED)
				_chat_say("buddy_quit", {"buddy": Loc.buddy_name(str(item.get("buddy", "")))})
				continue
			"morale_up", "morale_down":
				if kind == "morale_up" and not _reduced:
					FX.burst(_fx_layer, _buddy_cam.hearts_center(), "sparkle", Color(1, 0.55, 0.75), 0.4)
				continue
			"bug":
				color = DL.RED
				AudioDirector.play_cue("sfx.bug")
				FX.flash(_screen_area, Color(1, 0.2, 0.3, 0.3), 0.35)
				FX.shake(_crt, 5.0, 0.25)
				var bug_msg: Variant = item.get("text", {})
				var digits:= int((bug_msg as Dictionary).get("n", 1)) if bug_msg is Dictionary else 1
				_bugs_to_jar(maxi(1, digits))
				_chat_say("bug")
			"fresh_bug":
				_spawn_fresh_bugs()
				continue
			"fix":
				color = DL.TEAL
				anchor = _center_of(_jar_root) + Vector2(0, 60)
			"complete":
				complete_seen = true
				_celebrate_feature(feature)
				_chat.hearts(4)
				_chat_say("feature")
				continue
			"synergy":
				_celebrate_synergy(str(item.get("tag", "")), Loc.msg(item.get("text", "")))
				continue
			"streak":
				_streak_pop(int(item.get("value", 2)), bool(item.get("up", false)))
				continue
			"streak_break":
				AudioDirector.play_cue("sfx.streak_break")
				FX.burst(_fx_layer, _center_of(_streak_badge), "smoke", Color(0.7, 0.7, 0.75, 0.8))
				FX.popup(_fx_layer, I18n.t("popup.streak_lost"), _center_of(_streak_badge) + Vector2(0, -24), DL.MUTED, 18)
				continue
			"energy":
				color = DL.YELLOW
				anchor = _center_of(_battery) + Vector2(0, 50)
			"hype":
				color = Color("ffb347")
				anchor = _center_of(_hype_root) + Vector2(0, 54)
				AudioDirector.play_cue("sfx.hype")
				FX.burst(_fx_layer, _center_of(_hype_root) + Vector2(-56, 0), "flame", Color(1, 0.6, 0.2))
				FX.punch(_hype_root, 0.15)
			"polish":
				color = DL.YELLOW
			"warn":
				var warn_msg: Variant = item.get("text", {})
				if warn_msg is Dictionary and str((warn_msg as Dictionary).get("key", "")) == "sim.fx.final_stretch":
					_enter_crunch()
					_chat_say("crunch")
				_show_toast(Loc.msg(warn_msg).to_upper(), DL.ORANGE)
				continue
			"passout":
				AudioDirector.play_cue("sfx.passout")
				FX.flash(_fx_layer, Color(0, 0, 0, 0.92), 1.1)
				FX.shake(_jam_screen, 12.0, 0.5)
				_show_toast(I18n.t("toast.passout"), DL.RED)
				continue
			"bad":
				color = DL.RED
				FX.flash(_fx_layer, Color(1, 0.2, 0.3, 0.14), 0.35)
				FX.shake(_jam_screen, 6.0, 0.25)
			"good":
				color = DL.TEAL
				FX.burst(_fx_layer, anchor, "sparkle", Color(0.6, 1.0, 0.8), 0.5)
		if note != null:
			anchor = _center_of(note)
		FX.popup(_fx_layer, Loc.msg(item.get("text", "")), anchor + Vector2(0, - offset * 30), color, 22)
		offset += 1
	if complete_seen:
		AudioDirector.play_cue("sfx.complete")




func _start_bash(count: int) -> void :
	if count <= 0:
		return
	_bash.reduced_motion = _reduced
	_bash.start(count, BASH_SECONDS)
	AudioDirector.play_cue("sfx.bug_spawn", 1.1)
	FX.flash(_screen_area, Color(0.8, 0.3, 1.0, 0.35), 0.3)
	FX.shake(_crt, 4.0, 0.2)
	_chat_say("bash")


func _on_bash_hit_requested(index: int, at: Vector2) -> void :
	if _sim == null or not _sim.is_bashing():
		_bash.reject_hit(index)
		return
	if not _sim.bash_hit():
		_bash.reject_hit(index)
		return
	_bash.confirm_hit(index)
	AudioDirector.play_cue("sfx.squash", randf_range(0.95, 1.15))
	FX.burst(_fx_layer, at, "splat", Color(0.9, 0.35, 1.0), 1.3)
	FX.burst(_fx_layer, at, "zap", Color(0.4, 1.0, 1.0), 1.0)
	FX.burst(_fx_layer, at, "stars", Color(1, 1, 0.6), 0.6)
	FX.ring(_fx_layer, at, Color(0.9, 0.5, 1.0, 0.95), 70.0)
	FX.popup(_fx_layer, I18n.t("popup.bash_fixed"), at + Vector2(0, -34), Color("ffe36b"), 28)
	FX.shake(_crt, 4.0, 0.15)
	FX.punch(_jar_root, 0.15)
	_refresh()


func _on_bash_finished(hits: int) -> void :
	if _sim != null:
		_sim.end_bash()
	if hits > 0:
		AudioDirector.play_cue("sfx.complete", 1.2)
		_show_toast(I18n.t("toast.bash_done", {"n": hits}), DL.TEAL)
		_chat_say("bash_win")
		_chat.hearts(3)
	elif _screen == "jam":
		FX.popup(_fx_layer, I18n.t("popup.it_hid"), _screen_center(), Color("9be38a"), 18)
	_refresh()
	_advance_flow()





func _chat_say(pool: String, args: Dictionary = {}) -> void :
	if _chat == null or not CHAT_POOLS.has(pool):
		return
	var line:= I18n.t("hud.chat.%s.%d" % [pool, randi_range(1, int(CHAT_POOLS[pool]))], args)
	var index:= randi() % DevContent.CHAT_HANDLES.size()
	if index == _chat_last_handle:
		index = (index + 1) % DevContent.CHAT_HANDLES.size()
	_chat_last_handle = index
	var color:= Color(str(DevContent.CHAT_COLORS[index % DevContent.CHAT_COLORS.size()]))
	_chat.push(str(DevContent.CHAT_HANDLES[index]), color, line)


func _tick_chat() -> void :
	if _t < _chat_next or _modal.is_open() or _coach.visible:
		return
	var viewers:= _sim.viewers()

	_chat_next = _t + clampf(6.5 - viewers / 40.0, 2.5, 6.5) + randf_range(0.0, 2.0)
	_chat_say("ambient")
	if viewers > 60 and randf() < 0.3:
		_chat.hearts(1)


func _bugs_to_jar(count: int) -> void :
	if _reduced:
		return
	var jar:= _center_of(_jar_root)
	for i: int in clampi(count, 1, 6):
		var bug:= DL.icon(_ui("bug_critter"), 30)
		_fx_layer.add_child(bug)
		var from:= _screen_center() + Vector2(randf_range(-150, 150), randf_range(-80, 80))
		bug.position = from - Vector2(15, 15)
		var tween:= bug.create_tween()
		tween.tween_interval(0.1 + i * 0.1)
		tween.tween_callback( func() -> void :
			FX.fly(bug, from, jar, 0.55, func() -> void :
				AudioDirector.play_cue("sfx.key", 1.4)
				FX.punch(_jar_root, 0.12)
				FX.burst(_fx_layer, jar, "dust", Color(1, 0.4, 0.4), 0.5)
			, -120.0))


func _spawn_fresh_bugs() -> void :
	var window:= _sim.fresh_bug_window()
	AudioDirector.play_cue("sfx.bug_spawn", randf_range(0.95, 1.1))
	var area:= _screen_area.size
	for index: int in _sim.fresh_bugs.size():
		var critter:= Button.new()
		critter.name = "FreshBug%d" % index
		critter.flat = true
		critter.focus_mode = Control.FOCUS_NONE
		critter.custom_minimum_size = Vector2(56, 56)
		critter.size = Vector2(56, 56)
		for style: String in ["normal", "hover", "pressed", "focus"]:
			critter.add_theme_stylebox_override(style, StyleBoxEmpty.new())
		var art:= DL.icon(_ui("bug_critter"), 48)
		art.position = Vector2(4, 4)
		art.size = Vector2(48, 48)
		art.pivot_offset = Vector2(24, 24)
		critter.add_child(art)
		critter.tooltip_text = I18n.t("hud.bug_tooltip")
		var start:= Vector2(randf_range(area.x * 0.25, area.x * 0.75), randf_range(area.y * 0.3, area.y * 0.7))
		critter.position = start - Vector2(28, 28)
		_bug_layer.add_child(critter)
		critter.pressed.connect(_on_fresh_bug_pressed.bind(index, critter))
		var exit:= Vector2(-70.0 if randf() < 0.5 else area.x + 20.0, randf_range(0.0, area.y))
		var mid:= (start + Vector2(randf_range(-110, 110), randf_range(-70, 70))).clamp(Vector2(30, 30), area - Vector2(30, 30))
		critter.pivot_offset = Vector2(28, 28)
		var tween:= critter.create_tween()
		critter.set_meta("tween", tween)
		if not _reduced:
			critter.scale = Vector2(0.2, 0.2)
			tween.tween_property(critter, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(critter, "position", mid - Vector2(28, 28), window * 0.5).set_trans(Tween.TRANS_SINE)
		tween.tween_property(critter, "position", exit, window * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		tween.tween_callback(_on_fresh_bug_escaped.bind(critter))
		if not _reduced:
			var wobble:= art.create_tween().set_loops(int(window / 0.2) + 2)
			wobble.tween_property(art, "rotation", 0.25, 0.1)
			wobble.tween_property(art, "rotation", -0.25, 0.1)
	_show_toast(I18n.t("toast.bug_escaping"), DL.RED)


func _on_fresh_bug_pressed(index: int, critter: Button) -> void :
	if not is_instance_valid(critter) or critter.has_meta("dead"):
		return
	critter.set_meta("dead", true)
	var tween: Tween = critter.get_meta("tween")
	if tween != null and tween.is_valid():
		tween.kill()
	var at:= critter.get_global_rect().get_center()
	var ok:= _sim != null and _sim.squash_fresh(index)
	AudioDirector.play_cue("sfx.squash", randf_range(0.95, 1.1))
	FX.burst(_fx_layer, at, "splat", Color(0.55, 0.95, 0.4), 1.2)
	FX.burst(_fx_layer, at, "stars", Color(1, 1, 0.6), 0.6)
	FX.ring(_fx_layer, at, Color(0.6, 1, 0.5, 0.9), 60.0)
	FX.popup(_fx_layer, I18n.t("popup.squashed") if ok else I18n.t("popup.missed"), at + Vector2(0, -30), DL.TEAL if ok else DL.MUTED, 24)
	FX.shake(_crt, 4.0, 0.15)
	critter.queue_free()
	_refresh()


func _on_fresh_bug_escaped(critter: Button) -> void :
	if not is_instance_valid(critter) or critter.has_meta("dead"):
		return
	critter.set_meta("dead", true)
	var rect:= _screen_area.get_global_rect()
	var at:= critter.get_global_rect().get_center().clamp(rect.position + Vector2(50, 20), rect.end - Vector2(50, 20))
	FX.burst(_fx_layer, at, "smoke", Color(0.45, 0.7, 0.4, 0.7), 0.7)
	FX.popup(_fx_layer, I18n.t("popup.it_hid"), at, Color("9be38a"), 16)
	critter.queue_free()


func _celebrate_feature(feature_id: String) -> void :
	var at:= _center_of(_card_for(feature_id))
	FX.burst(_fx_layer, at, "confetti", Color.WHITE, 0.8)
	FX.burst(_fx_layer, at, "sparkle", Color(1, 0.95, 0.6))
	FX.glow(_fx_layer, at, Color(1, 0.9, 0.4, 0.9), 200.0, 0.6)
	FX.ring(_fx_layer, at, Color(1, 0.95, 0.6, 0.9), 110.0, 0.5)
	FX.flash(_screen_area, Color(1, 1, 1, 0.55), 0.4)
	FX.burst(_fx_layer, _screen_center(), "stars", Color(0.7, 0.9, 1.0))
	FX.shake(_jam_screen, 5.0, 0.2)
	_show_toast(I18n.t("toast.feature_complete", {"feature": Loc.feature_name(feature_id).to_upper()}), DL.TEAL)


func _celebrate_synergy(tag: String, text: String) -> void :
	var color: Color = DevContent.TAG_COLORS.get(tag, DL.PURPLE)
	var at:= _screen_center() + Vector2(0, 40)
	AudioDirector.play_cue("sfx.synergy")
	FX.burst(_fx_layer, at, "twirl", color)
	FX.burst(_fx_layer, at, "magic", color.lightened(0.3), 1.4)
	FX.glow(_fx_layer, at, Color(color, 0.8), 260.0, 0.7)
	var label:= FX.popup(_fx_layer, text, at, color.lightened(0.35), 34, 40.0, 1.3)
	if label != null:
		label.add_theme_color_override("font_outline_color", Color("1b1030"))


func _celebrate_gear() -> void :
	var at:= _gear_row.get_global_rect().get_center()
	FX.burst(_fx_layer, at, "sparkle", Color(0.6, 0.85, 1.0))
	FX.glow(_fx_layer, at, Color(0.5, 0.75, 1.0, 0.8), 180.0)


func _streak_pop(value: int, up: bool) -> void :
	AudioDirector.play_cue("sfx.streak", 1.0 + 0.1 * clampi(value - 2, 0, 4))
	_refresh_streak()
	FX.punch(_streak_badge, 0.25 if up else 0.12)
	FX.burst(_fx_layer, _center_of(_streak_badge), "flame", Color(1, 0.55, 0.15), 0.6 + 0.2 * value)
	if up:
		FX.popup(_fx_layer, I18n.t("popup.streak", {"n": value, "mult": "%.2f" % JamSim.streak_mult_for(value)}), _center_of(_streak_badge) + Vector2(60, -30), Color("ffb347"), 22)


func _enter_crunch() -> void :
	if _crunch_on:
		return
	_crunch_on = true
	_vignette.visible = true
	_vignette.modulate.a = 0.0
	AudioDirector.play_cue("sfx.crunch")
	_play_music("music.crunch")
	FX.shake(_jam_screen, 10.0, 0.5)
	FX.flash(_fx_layer, Color(1, 0.1, 0.1, 0.25), 0.6)


func _launch_rocket(shipped: bool) -> void :
	var from:= _center_of(_ship_button)
	var rocket:= DL.icon(_ui("rocket"), 90)
	_fx_layer.add_child(rocket)
	rocket.position = from - Vector2(45, 45)
	rocket.pivot_offset = Vector2(45, 45)
	FX.burst(_fx_layer, from, "smoke", Color(1, 1, 1, 0.9), 1.6)
	FX.burst(_fx_layer, from, "flame", Color(1, 0.6, 0.2), 1.5)
	FX.shake(_jam_screen, 10.0, 0.6)
	var tween:= rocket.create_tween().set_parallel(true)
	if shipped:
		tween.tween_property(rocket, "position", Vector2(from.x - 45 + 60, -160), 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.tween_property(rocket, "rotation", 0.25, 1.1)
	else:
		tween.tween_property(rocket, "position", from - Vector2(45, 220), 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(rocket, "rotation", 3.0, 0.9)
		tween.chain().tween_callback( func() -> void :
			FX.burst(_fx_layer, rocket.get_global_rect().get_center(), "smoke", Color(0.3, 0.3, 0.3, 0.9), 2.0)
			FX.burst(_fx_layer, rocket.get_global_rect().get_center(), "zap", Color(1, 0.5, 0.2), 1.5))
	tween.chain().tween_callback(rocket.queue_free)
	for i: int in 6:
		get_tree().create_timer(0.12 * (i + 1)).timeout.connect( func() -> void :
			if is_instance_valid(rocket):
				FX.burst(_fx_layer, rocket.get_global_rect().get_center() + Vector2(0, 40), "smoke", Color(1, 1, 1, 0.6), 0.4))


func _show_toast(text: String, color: Color) -> void :
	_toast_label.text = text
	_toast_label.add_theme_color_override("font_outline_color", color.darkened(0.6))
	_toast.visible = true
	_toast.modulate = Color.WHITE
	var area:= _screen_area.get_global_rect()
	_toast.position = Vector2(area.get_center().x - _toast.size.x * 0.5, area.position.y + 14)
	_toast.pivot_offset = _toast.size * 0.5
	if _toast.has_meta("tween"):
		var old: Tween = _toast.get_meta("tween")
		if old != null and old.is_valid():
			old.kill()
	var tween:= _toast.create_tween()
	_toast.set_meta("tween", tween)
	if not _reduced:
		_toast.scale = Vector2(1.5, 1.5)
		tween.tween_property(_toast, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(1.3)
	tween.tween_property(_toast, "modulate:a", 0.0, 0.35)
	tween.tween_callback( func() -> void : _toast.visible = false)




func _ui(name: String) -> Texture2D:
	return DL.tex(UI_DIR + name + ".png")


func _tex_rect(texture: Texture2D, pos: Vector2, rect_size: Vector2, parent: Node, stretch: int = TextureRect.STRETCH_SCALE) -> TextureRect:
	var node:= TextureRect.new()
	node.texture = texture
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = stretch
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.position = pos
	node.size = rect_size
	parent.add_child(node)
	return node


func _outlined(text: String, font_size: int, color: Color, kind: String = "title", outline: Color = Color(0.06, 0.04, 0.1, 0.95)) -> Label:
	var node:= DL.label(text, font_size, color, kind)
	node.add_theme_color_override("font_outline_color", outline)
	node.add_theme_constant_override("outline_size", maxi(4, int(font_size * 0.3)))
	return node


func _add_glow(pos: Vector2, glow_size: float, color: Color, parent: Node) -> TextureRect:
	var glow:= _tex_rect(FX.tex("flare_01"), pos - Vector2(glow_size, glow_size) * 0.5, Vector2(glow_size, glow_size), parent)
	var material:= CanvasItemMaterial.new()
	material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = material
	glow.modulate = color
	return glow


func _note_chip(text: String, color: Color) -> PanelContainer:
	var chip:= PanelContainer.new()
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.add_theme_stylebox_override("panel", DL.box(color, Color.TRANSPARENT, 5, 0, 0))
	var style:= chip.get_theme_stylebox("panel") as StyleBoxFlat
	style.content_margin_left = 4
	style.content_margin_right = 4
	style.content_margin_top = 0
	style.content_margin_bottom = 0
	chip.add_child(DL.label(text, 8, Color.WHITE, "bold"))
	return chip





func _ensure_jam_screen() -> void :
	if _jam_screen != null:
		return
	_backdrop.texture = DL.tex(BACKDROP_PATH)
	_build_jam_screen()
	move_child(_jam_screen, _backdrop_dim.get_index() + 1)
	_jam_screen.visible = false
	_apply_tuning()


func _build_jam_screen() -> void :
	_jam_screen = Control.new()
	_jam_screen.name = "JamScreen"
	DL.full_rect(_jam_screen)
	_jam_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_jam_screen)
	_build_ambient()
	_build_topbar()
	_build_lights()
	_build_left_column()
	_build_center()
	_build_backlog()


func _build_lights() -> void :
	var wire:= Line2D.new()
	wire.width = 2.0
	wire.default_color = Color(0.12, 0.09, 0.07, 0.95)
	var points:= PackedVector2Array()
	for i: int in 65:
		var x:= i * 20.0
		points.append(Vector2(x, 4.0 + 6.0 * absf(sin(x / 160.0 * PI))))
	wire.points = points
	_jam_screen.add_child(wire)
	var colors:= [Color("ffd27a"), Color("ff9fb0"), Color("9fe3ff"), Color("b6ffa8"), Color("ffcf6b")]
	for i: int in 32:
		var x:= 20.0 + i * 40.0
		var bulb:= Sprite2D.new()
		bulb.texture = FX.tex("light_01")
		bulb.position = Vector2(x, 9.0 + 6.0 * absf(sin(x / 160.0 * PI)))
		bulb.scale = Vector2(0.3, 0.3)
		var material:= CanvasItemMaterial.new()
		material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		bulb.material = material
		bulb.self_modulate = colors[i % colors.size()]
		_jam_screen.add_child(bulb)
		_lights.append(bulb)


func _build_topbar() -> void :
	_topbar = Panel.new()
	_topbar.name = "TopBar"
	var style:= DL.box(Color(0.06, 0.07, 0.13, 0.88), Color(0.45, 0.5, 0.75, 0.4), 18, 2, 0)
	style.shadow_color = Color(0, 0, 0, 0.45)
	style.shadow_size = 10
	_topbar.add_theme_stylebox_override("panel", style)
	_topbar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DL.place(_topbar, Vector2(12, 16), Vector2(1256, 70))
	_jam_screen.add_child(_topbar)

	_clock_root = Control.new()
	_clock_root.name = "AlarmClock"
	_clock_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DL.place(_clock_root, Vector2(18, 6), Vector2(66, 80))
	_jam_screen.add_child(_clock_root)
	_clock_root.pivot_offset = Vector2(33, 44)
	_tex_rect(_ui("alarm_clock"), Vector2.ZERO, Vector2(66, 80), _clock_root)
	_clock_hands = HudWidgets.ClockHands.new()
	_clock_hands.position = Vector2(33, 46)
	_clock_hands.radius = 20.0
	_clock_root.add_child(_clock_hands)
	var clock_text:= DL.vbox(1)
	DL.place(clock_text, Vector2(92, 20), Vector2(190, 60))
	_jam_screen.add_child(clock_text)
	var clock_line:= DL.hbox(8)
	clock_text.add_child(clock_line)
	_day_label = _outlined(Loc.day_name("Fri"), 14, Color("ffcf6b"))
	_day_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	clock_line.add_child(_day_label)
	_clock_label = _outlined("18:00", 24, DL.TEXT)
	clock_line.add_child(_clock_label)
	_time_bar = DL.bar(Color("4fd1ff"), 8, 184)
	clock_text.add_child(_time_bar)
	_hours_label = DL.label("", 11, Color("aeb6cc"), "medium")
	clock_text.add_child(_hours_label)

	var energy_root:= Control.new()
	energy_root.name = "EnergyGauge"
	energy_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DL.place(energy_root, Vector2(300, 22), Vector2(150, 62))
	_jam_screen.add_child(energy_root)
	_battery = HudWidgets.Battery.new()
	_battery.position = Vector2(0, 0)
	_battery.size = Vector2(118, 38)
	energy_root.add_child(_battery)
	_energy_label = _outlined(I18n.t("hud.energy", {"n": 100}), 13, DL.TEXT)
	_energy_label.position = Vector2(2, 40)
	energy_root.add_child(_energy_label)

	_hype_root = Control.new()
	_hype_root.name = "HypeMeter"
	_hype_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DL.place(_hype_root, Vector2(470, 20), Vector2(190, 60))
	_hype_root.pivot_offset = Vector2(95, 30)
	_jam_screen.add_child(_hype_root)
	var pill:= _tex_rect(_ui("glossy_pill"), Vector2(30, 4), Vector2(152, 52), _hype_root)
	pill.modulate = Color("ff9f43")
	_add_glow(Vector2(32, 32), 96.0, Color(1, 0.5, 0.15, 0.75), _hype_root)
	var flame_icon:= _tex_rect(DL.tex(ICON_DIR + "stat_hype.png"), Vector2(0, -2), Vector2(58, 58), _hype_root, TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	flame_icon.name = "FlameIcon"
	flame_icon.pivot_offset = Vector2(29, 50)
	if not _reduced:
		var flicker:= flame_icon.create_tween().set_loops()
		flicker.tween_property(flame_icon, "scale", Vector2(0.94, 1.08), 0.28).set_trans(Tween.TRANS_SINE)
		flicker.tween_property(flame_icon, "scale", Vector2(1.05, 0.95), 0.32).set_trans(Tween.TRANS_SINE)
	_hype_flame = CPUParticles2D.new()
	_hype_flame.texture = FX.tex("flame_03")
	_hype_flame.position = Vector2(32, 44)
	_hype_flame.amount = 16
	_hype_flame.lifetime = 0.7
	_hype_flame.direction = Vector2(0, -1)
	_hype_flame.spread = 16.0
	_hype_flame.gravity = Vector2(0, -60)
	_hype_flame.initial_velocity_min = 20.0
	_hype_flame.initial_velocity_max = 55.0
	_hype_flame.scale_amount_min = 0.22
	_hype_flame.scale_amount_max = 0.42
	var flame_ramp:= Gradient.new()
	flame_ramp.set_color(0, Color(1, 0.9, 0.4, 1))
	flame_ramp.set_color(1, Color(1, 0.25, 0.1, 0))
	_hype_flame.color_ramp = flame_ramp
	var flame_mat:= CanvasItemMaterial.new()
	flame_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_hype_flame.material = flame_mat
	_hype_root.add_child(_hype_flame)
	_hype_label = _outlined(I18n.t("hud.hype", {"n": 0}), 22, Color("fff4e0"), "title", Color("7a2e05"))
	_hype_label.position = Vector2(64, 14)
	_hype_root.add_child(_hype_label)

	_jar_root = Control.new()
	_jar_root.name = "BugJar"
	_jar_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DL.place(_jar_root, Vector2(684, 4), Vector2(50, 86))
	_jar_root.pivot_offset = Vector2(25, 43)
	_jam_screen.add_child(_jar_root)
	_tex_rect(_ui("bug_jar"), Vector2.ZERO, Vector2(50, 86), _jar_root)
	_jar_bugs = Control.new()
	_jar_bugs.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_jar_bugs.position = Vector2(6, 24)
	_jar_bugs.size = Vector2(38, 54)
	_jar_root.add_child(_jar_bugs)
	_stink = CPUParticles2D.new()
	_stink.texture = FX.tex("smoke_07")
	_stink.position = Vector2(25, 4)
	_stink.amount = 8
	_stink.lifetime = 1.6
	_stink.direction = Vector2(0, -1)
	_stink.spread = 25.0
	_stink.gravity = Vector2(0, -25)
	_stink.initial_velocity_min = 8.0
	_stink.initial_velocity_max = 20.0
	_stink.scale_amount_min = 0.14
	_stink.scale_amount_max = 0.28
	var stink_ramp:= Gradient.new()
	stink_ramp.set_color(0, Color(0.55, 0.95, 0.35, 0.6))
	stink_ramp.set_color(1, Color(0.55, 0.95, 0.35, 0.0))
	_stink.color_ramp = stink_ramp
	_stink.emitting = false
	_jar_root.add_child(_stink)
	var jar_text:= DL.vbox(0)
	DL.place(jar_text, Vector2(742, 22), Vector2(160, 60))
	_jam_screen.add_child(jar_text)
	_bugs_label = _outlined(I18n.t("hud.bugs", {"n": 0}), 24, DL.TEXT)
	jar_text.add_child(_bugs_label)
	_smell_label = DL.label(I18n.t("hud.smell", {"level": I18n.t("hud.smell.low")}), 12, DL.MUTED, "bold")
	jar_text.add_child(_smell_label)

	_theme_root = Control.new()
	_theme_root.name = "ThemeSticker"
	_theme_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DL.place(_theme_root, Vector2(906, 10), Vector2(282, 82))
	_jam_screen.add_child(_theme_root)
	_theme_sticker = _tex_rect(_ui("holo_sticker"), Vector2.ZERO, Vector2(282, 82), _theme_root)
	var theme_col:= DL.vbox(0)
	DL.place(theme_col, Vector2(26, 12), Vector2(232, 60))
	_theme_root.add_child(theme_col)
	var theme_line:= DL.hbox(6)
	theme_col.add_child(theme_line)
	theme_line.add_child(_outlined(I18n.t("hud.theme"), 12, Color("fff6c9"), "title", Color("2a1650")))
	_theme_tags = DL.hbox(4)
	theme_line.add_child(_theme_tags)
	_theme_label = _outlined("", 20, Color.WHITE, "title", Color("2a1650"))
	_theme_label.clip_text = true
	_theme_label.custom_minimum_size = Vector2(228, 0)
	theme_col.add_child(_theme_label)
	var pause:= DL.button("II", "secondary", 18)
	pause.name = "PauseButton"
	pause.tooltip_text = I18n.t("hud.menu_tooltip")
	DL.place(pause, Vector2(1204, 26), Vector2(50, 50))
	pause.pressed.connect(_open_pause)
	AudioDirector.register_button(pause)
	_jam_screen.add_child(pause)


func _build_left_column() -> void :
	_cam_panel = PanelContainer.new()
	_cam_panel.name = "Webcam"
	var frame_style:= DL.box(Color(0.05, 0.06, 0.12, 1.0), Color("7b88c9"), 16, 3, 0)
	frame_style.shadow_color = Color(0.3, 0.4, 1.0, 0.25)
	frame_style.shadow_size = 12
	_cam_panel.add_theme_stylebox_override("panel", frame_style)
	_cam_panel.clip_contents = true
	_cam_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DL.place(_cam_panel, Vector2(14, 100), Vector2(286, 236))
	_jam_screen.add_child(_cam_panel)
	var cam:= Control.new()
	cam.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cam.clip_contents = true
	_cam_panel.add_child(cam)
	var cam_grad:= GradientTexture2D.new()
	cam_grad.fill_from = Vector2(0, 0)
	cam_grad.fill_to = Vector2(0, 1)
	var cam_ramp:= Gradient.new()
	cam_ramp.set_color(0, Color("1c1f4a"))
	cam_ramp.set_color(1, Color("4a2a5e"))
	cam_grad.gradient = cam_ramp
	_tex_rect(cam_grad, Vector2(3, 3), Vector2(280, 230), cam)
	for i: int in 7:
		_add_glow(Vector2(30 + i * 38, 34 + (i * 37) % 80), 34.0 + (i % 3) * 16.0, Color.from_hsv(0.08 + i * 0.11, 0.5, 1.0, 0.4), cam)
	_portrait = _tex_rect(null, Vector2(28, 12), Vector2(230, 224), cam, TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	_portrait.pivot_offset = Vector2(115, 224)
	var live:= DL.hbox(6)
	live.position = Vector2(14, 12)
	cam.add_child(live)
	_live_dot = Panel.new()
	_live_dot.custom_minimum_size = Vector2(12, 12)
	_live_dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_live_dot.add_theme_stylebox_override("panel", DL.box(Color("ff3b4e"), Color.TRANSPARENT, 6, 0, 0))
	live.add_child(_live_dot)
	live.add_child(_outlined(I18n.t("hud.live"), 14, Color.WHITE))
	_status_row = DL.hbox(4)
	_status_row.position = Vector2(84, 12)
	cam.add_child(_status_row)
	_buddy_cam = BuddyCam.new()
	_buddy_cam.name = "BuddyCam"
	_buddy_cam.reduced_motion = _reduced
	_buddy_cam.position = Vector2(196, 8)
	cam.add_child(_buddy_cam)
	var band:= PanelContainer.new()
	band.add_theme_stylebox_override("panel", DL.box(Color(0.03, 0.03, 0.08, 0.8), Color.TRANSPARENT, 0, 0, 8))
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.position = Vector2(3, 180)
	band.size = Vector2(280, 53)
	band.custom_minimum_size = Vector2(280, 53)
	cam.add_child(band)
	var band_col:= DL.vbox(0)
	band.add_child(band_col)
	_mood_label = _outlined(I18n.t("hud.mood.focused.title"), 16, DL.TEXT)
	band_col.add_child(_mood_label)
	_mood_sub = DL.label("", 11, Color("c8cde0"), "medium")
	_mood_sub.clip_text = true
	_mood_sub.custom_minimum_size = Vector2(262, 0)
	band_col.add_child(_mood_sub)

	_gear_row = DL.hbox(9)
	_gear_row.name = "GearRow"
	DL.place(_gear_row, Vector2(16, 346), Vector2(282, 90))
	_jam_screen.add_child(_gear_row)

	_score_card = PanelContainer.new()
	_score_card.name = "EstimatePanel"
	var paper:= DL.box(Color("f4ead2"), Color("d9c9a3"), 6, 2, 10)
	paper.shadow_color = Color(0, 0, 0, 0.4)
	paper.shadow_size = 8
	paper.shadow_offset = Vector2(2, 4)
	_score_card.add_theme_stylebox_override("panel", paper)
	_score_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DL.place(_score_card, Vector2(22, 454), Vector2(270, 80))
	_score_card.rotation = -0.015
	_jam_screen.add_child(_score_card)
	var est_row:= DL.hbox(10)
	_score_card.add_child(est_row)
	var star:= DL.icon(FX.tex("star_06"), 46)
	star.modulate = Color("ffb400")
	star.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	est_row.add_child(star)
	var est_col:= DL.vbox(0)
	est_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	est_row.add_child(est_col)
	est_col.add_child(DL.label(I18n.t("hud.estimated_score"), 10, Color("8a7550"), "bold"))
	_estimate_label = DL.label("0", 30, Color("2a2233"), "title")
	est_col.add_child(_estimate_label)
	_estimate_rank = _outlined("", 20, DL.TEAL, "title", Color("2a2233"))
	_estimate_rank.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	est_row.add_child(_estimate_rank)
	var tapes:= Control.new()
	tapes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DL.place(tapes, Vector2(22, 454), Vector2(270, 80))
	_jam_screen.add_child(tapes)
	var tape_a:= _tex_rect(_ui("tape_strip"), Vector2(-24, 12), Vector2(64, 18), tapes)
	tape_a.rotation = -0.4
	var tape_b:= _tex_rect(_ui("tape_strip"), Vector2(222, -16), Vector2(70, 18), tapes)
	tape_b.rotation = 0.5


	_chat = LiveChat.new()
	_chat.reduced_motion = _reduced
	DL.place(_chat, Vector2(14, 542), Vector2(286, 168))
	_jam_screen.add_child(_chat)
	_combo_panel = _chat


func _build_center() -> void :
	var crt_pos:= Vector2(310, 92)
	var crt_size:= Vector2(652, 421)
	_crt_glow = _add_glow(crt_pos + crt_size * 0.5, 760.0, Color(0.35, 0.6, 1.0, 0.5), _jam_screen)
	var hole:= Rect2(crt_pos + Vector2(crt_size.x * 0.123, crt_size.y * 0.1125), 
		Vector2(crt_size.x * (0.871 - 0.123), crt_size.y * (0.8234 - 0.1125)))
	var screen_bg:= ColorRect.new()
	screen_bg.color = Color("0b1020")
	screen_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen_bg.position = hole.position - Vector2(6, 6)
	screen_bg.size = hole.size + Vector2(12, 12)
	_jam_screen.add_child(screen_bg)
	_screen_area = Control.new()
	_screen_area.name = "Screen"
	_screen_area.clip_contents = true
	_screen_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen_area.position = hole.position - Vector2(4, 4)
	_screen_area.size = hole.size + Vector2(8, 8)
	_jam_screen.add_child(_screen_area)
	_preview = BuildPreview.new()
	DL.full_rect(_preview)
	_screen_area.add_child(_preview)
	var scan:= HudWidgets.Scanlines.new()
	DL.full_rect(scan)
	_screen_area.add_child(scan)
	_empty_label = _outlined(I18n.t("hud.empty_project"), 17, Color(1, 1, 1, 0.92))
	_empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_empty_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	DL.full_rect(_empty_label)
	_empty_label.offset_top = -40
	_screen_area.add_child(_empty_label)
	_bug_layer = Control.new()
	_bug_layer.name = "BugLayer"
	DL.full_rect(_bug_layer)
	_bug_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen_area.add_child(_bug_layer)
	_bash = BugBash.new()
	DL.full_rect(_bash)
	_bash.fx_layer = _fx_layer
	_bash.hit_requested.connect(_on_bash_hit_requested)
	_bash.finished.connect(_on_bash_finished)
	_screen_area.add_child(_bash)
	_crt = _tex_rect(_ui("crt_bezel"), crt_pos, crt_size, _jam_screen)
	_crt.name = "CrtBezel"
	_crt.pivot_offset = crt_size * 0.5
	_build_label = DL.label("", 13, Color("5a4632"), "title")
	_build_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_build_label.clip_text = true
	DL.place(_build_label, Vector2(hole.position.x + 30, crt_pos.y + 16), Vector2(hole.size.x - 60, 20))
	_jam_screen.add_child(_build_label)

	_streak_badge = PanelContainer.new()
	_streak_badge.name = "StreakBadge"
	_streak_badge.add_theme_stylebox_override("panel", DL.box(Color("3a1405"), Color("ff9f43"), 16, 2, 5))
	_streak_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DL.place(_streak_badge, Vector2(328, 500), Vector2(136, 28))
	_jam_screen.add_child(_streak_badge)
	_streak_label = _outlined(I18n.t("hud.no_streak"), 13, Color("ffd9a0"))
	_streak_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_streak_badge.add_child(_streak_label)
	_synergy_row = DL.hbox(5)
	_synergy_row.name = "SynergyRow"
	DL.place(_synergy_row, Vector2(472, 502), Vector2(480, 24))
	_jam_screen.add_child(_synergy_row)

	var tray:= Panel.new()
	tray.add_theme_stylebox_override("panel", DL.box(Color(0.08, 0.08, 0.13, 0.94), Color(1, 1, 1, 0.12), 16, 2, 0))
	tray.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DL.place(tray, Vector2(312, 524), Vector2(648, 92))
	_jam_screen.add_child(tray)
	_actions_row = Control.new()
	_actions_row.name = "Keyboard"
	_actions_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DL.place(_actions_row, Vector2(320, 528), Vector2(634, 84))
	_jam_screen.add_child(_actions_row)
	for index: int in DevContent.ACTION_ORDER.size():
		var action_id:= str(DevContent.ACTION_ORDER[index])
		var button:= _keycap(action_id, index)
		button.position = Vector2(index * KEY_STEP, 0)
		_actions_row.add_child(button)
		_action_buttons[action_id] = button

	var log_panel:= PanelContainer.new()
	log_panel.name = "Devlog"
	var term:= DL.box(Color(0.02, 0.05, 0.05, 0.95), Color("2fbf8a"), 12, 2, 8)
	term.shadow_color = Color(0.2, 1.0, 0.6, 0.18)
	term.shadow_size = 10
	log_panel.add_theme_stylebox_override("panel", term)
	log_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DL.place(log_panel, Vector2(312, 622), Vector2(648, 90))
	_jam_screen.add_child(log_panel)
	var log_column:= DL.vbox(1)
	log_panel.add_child(log_column)
	var head:= DL.hbox(8)
	log_column.add_child(head)
	head.add_child(DL.label("> devlog.txt", 12, Color("6fffc0"), "bold"))
	_hint_label = DL.label("", 12, Color("9fd8c0"), "medium")
	_hint_label.clip_text = true
	_hint_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	head.add_child(_hint_label)
	_log_box = DL.vbox(0)
	log_column.add_child(_log_box)

	_toast = TextureRect.new()
	_toast.name = "Toast"
	_toast.texture = _ui("holo_sticker")
	_toast.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_toast.stretch_mode = TextureRect.STRETCH_SCALE
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast.size = Vector2(440, 72)
	_toast_label = _outlined("", 19, Color.WHITE, "title", Color("2a1650"))
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_toast_label.clip_text = true
	DL.full_rect(_toast_label)
	_toast_label.offset_left = 28
	_toast_label.offset_right = -28
	_toast.add_child(_toast_label)
	_toast.visible = false
	_jam_screen.add_child(_toast)


func _keycap(action_id: String, index: int) -> Button:
	var data: Dictionary = DevContent.ACTIONS[action_id]
	var color: Color = ACTION_COLORS[action_id]
	var button:= Button.new()
	button.name = "Action_" + action_id
	button.size = Vector2(KEY_W, 84)
	button.custom_minimum_size = Vector2(KEY_W, 84)
	button.focus_mode = Control.FOCUS_ALL
	button.flat = true
	for style: String in ["normal", "hover", "pressed", "disabled"]:
		button.add_theme_stylebox_override(style, StyleBoxEmpty.new())
	button.add_theme_stylebox_override("focus", DL.box(Color.TRANSPARENT, DL.YELLOW, 14, 2, 0))
	var glow:= _add_glow(Vector2(KEY_W * 0.5, 66), 110.0, color, button)
	glow.name = "Glow"
	glow.modulate.a = 0.25
	var cap:= Control.new()
	cap.name = "Cap"
	cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cap.position = Vector2(0, 2)
	cap.size = Vector2(KEY_W, 78)
	button.add_child(cap)
	var cap_tex:= _tex_rect(_ui("keycap_base"), Vector2.ZERO, Vector2(KEY_W, 78), cap)
	cap_tex.name = "CapTex"
	cap_tex.modulate = color.lightened(0.1)
	var key:= _outlined(str(index + 1), 12, Color.WHITE, "title", color.darkened(0.6))
	key.position = Vector2(12, 5)
	cap.add_child(key)
	var icon:= DL.icon(DL.tex(ICON_DIR + str(data.icon) + ".png"), 30)
	icon.name = "Icon"
	icon.position = Vector2(KEY_W * 0.5 - 15, 8)
	icon.size = Vector2(30, 30)
	cap.add_child(icon)
	var name_label:= _outlined(Loc.action_name(action_id).to_upper(), 11, Color.WHITE, "title", color.darkened(0.6))
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.position = Vector2(2, 38)
	name_label.size = Vector2(KEY_W - 4, 16)
	name_label.clip_text = true
	cap.add_child(name_label)
	var cost:= DL.label("", 10, Color(1, 1, 1, 0.95), "bold")
	cost.name = "Cost"
	cost.add_theme_color_override("font_outline_color", color.darkened(0.65))
	cost.add_theme_constant_override("outline_size", 4)
	cost.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cost.position = Vector2(2, 54)
	cost.size = Vector2(KEY_W - 4, 14)
	cap.add_child(cost)
	button.pressed.connect(_on_action.bind(action_id))
	button.mouse_entered.connect(_on_action_hover.bind(action_id, true))
	button.mouse_exited.connect(_on_action_hover.bind(action_id, false))
	button.focus_entered.connect(_on_action_hover.bind(action_id, true))
	button.focus_exited.connect(_on_action_hover.bind(action_id, false))
	return button


func _build_backlog() -> void :
	_board = Control.new()
	_board.name = "Corkboard"
	_board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DL.place(_board, Vector2(972, 98), Vector2(296, 456))
	_jam_screen.add_child(_board)
	_tex_rect(DL.tex(CORKBOARD_PATH), Vector2.ZERO, Vector2(296, 456), _board)
	var header:= DL.hbox(6)
	DL.place(header, Vector2(24, 18), Vector2(248, 30))
	_board.add_child(header)
	header.add_child(_outlined(I18n.t("hud.backlog"), 19, Color("fff1d6"), "title", Color("3a2412")))
	header.add_child(DL.spacer())
	_backlog_count = _outlined("", 12, Color("fff1d6"), "title", Color("3a2412"))
	_backlog_count.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(_backlog_count)
	_backlog_list = GridContainer.new()
	_backlog_list.name = "Notes"
	_backlog_list.columns = 2
	_backlog_list.add_theme_constant_override("h_separation", 8)
	_backlog_list.add_theme_constant_override("v_separation", 10)
	_backlog_list.mouse_filter = Control.MOUSE_FILTER_PASS
	_backlog_list.position = Vector2(20, 156)
	_board.add_child(_backlog_list)
	_rival_strip = RivalStrip.new()
	_rival_strip.reduced_motion = _reduced
	_rival_strip.position = Vector2(14, 50)
	_board.add_child(_rival_strip)

	_ship_button = Button.new()
	_ship_button.name = "ShipButton"
	_ship_button.flat = true
	_ship_button.focus_mode = Control.FOCUS_ALL
	for style: String in ["normal", "hover", "pressed", "disabled"]:
		_ship_button.add_theme_stylebox_override(style, StyleBoxEmpty.new())
	_ship_button.add_theme_stylebox_override("focus", DL.box(Color.TRANSPARENT, DL.YELLOW, 20, 2, 0))
	DL.place(_ship_button, Vector2(1018, 562), Vector2(212, 150))
	_ship_button.tooltip_text = I18n.t("hud.ship_tooltip")
	_jam_screen.add_child(_ship_button)
	_add_glow(Vector2(106, 60), 230.0, Color(1, 0.25, 0.2, 0.35), _ship_button).name = "ShipGlow"
	_ship_cap = _tex_rect(_ui("ship_button"), Vector2(6, 2), Vector2(200, 146), _ship_button)
	_ship_cap.pivot_offset = Vector2(100, 110)
	var ship_row:= DL.hbox(4)
	ship_row.alignment = BoxContainer.ALIGNMENT_CENTER
	DL.place(ship_row, Vector2(22, 20), Vector2(156, 48))
	_ship_cap.add_child(ship_row)
	var rocket:= DL.icon(_ui("rocket"), 30)
	rocket.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ship_row.add_child(rocket)
	ship_row.add_child(_outlined(I18n.t("hud.ship_it"), 26, Color.WHITE, "title", Color("6b0610")))
	_ship_note = DL.label("", 10, Color(1, 1, 1, 0.9), "bold")
	_ship_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ship_note.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_ship_note.add_theme_constant_override("outline_size", 4)
	DL.place(_ship_note, Vector2(16, 116), Vector2(168, 16))
	_ship_cap.add_child(_ship_note)
	_ship_button.pressed.connect(_on_ship_pressed)
	_ship_button.mouse_entered.connect( func() -> void :
		_hover_tick()
		if not _reduced:
			var tween:= _ship_cap.create_tween()
			tween.tween_property(_ship_cap, "scale", Vector2(1.06, 1.06), 0.12).set_trans(Tween.TRANS_BACK))
	_ship_button.mouse_exited.connect( func() -> void :
		var tween:= _ship_cap.create_tween()
		tween.tween_property(_ship_cap, "scale", Vector2.ONE, 0.12))
	AudioDirector.register_button(_ship_button)


func _build_ambient() -> void :
	var motes:= CPUParticles2D.new()
	motes.name = "DustMotes"
	motes.texture = FX.tex("light_01")
	motes.amount = 26
	motes.lifetime = 9.0
	motes.preprocess = 9.0
	motes.position = Vector2(640, 360)
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = Vector2(640, 360)
	motes.direction = Vector2(0.2, -1)
	motes.spread = 60.0
	motes.gravity = Vector2(0, -3)
	motes.initial_velocity_min = 4.0
	motes.initial_velocity_max = 14.0
	motes.scale_amount_min = 0.05
	motes.scale_amount_max = 0.12
	var ramp:= Gradient.new()
	ramp.set_color(0, Color(1, 0.9, 0.7, 0.0))
	ramp.add_point(0.5, Color(1, 0.9, 0.7, 0.35))
	ramp.set_color(ramp.get_point_count() - 1, Color(1, 0.9, 0.7, 0.0))
	motes.color_ramp = ramp
	var material:= CanvasItemMaterial.new()
	material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	motes.material = material
	_jam_screen.add_child(motes)




func _note_size(count: int) -> Vector2:
	var rows:= maxi(1, int(ceil(count / 2.0)))
	var height:= minf(118.0, (288.0 - (rows - 1) * 10.0) / rows)
	return Vector2(124, height)


func _feature_card(entry: Dictionary, index: int, note_size: Vector2) -> Button:
	var feature_id:= str(entry.id)
	var data:= DevContent.feature(feature_id)
	var focused:= feature_id == _sim.focus_id
	var complete:= bool(entry.complete)
	var card:= Button.new()
	card.name = "Card_" + feature_id
	card.custom_minimum_size = note_size
	card.size = note_size
	card.focus_mode = Control.FOCUS_NONE
	card.flat = true
	card.tooltip_text = Loc.feature_desc(feature_id)
	for style: String in ["normal", "hover", "pressed", "focus"]:
		card.add_theme_stylebox_override(style, StyleBoxEmpty.new())
	card.pressed.connect(_on_focus_feature.bind(feature_id))
	var paper:= Control.new()
	paper.name = "Paper"
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paper.size = note_size
	paper.pivot_offset = note_size * Vector2(0.5, 0.1)
	var tilt: float = 0.0 if focused else [-0.035, 0.03, 0.02, -0.025, 0.04, -0.015][index % 6]
	paper.rotation = tilt
	paper.set_meta("tilt", tilt)
	card.add_child(paper)
	card.mouse_entered.connect( func() -> void :
		_hover_tick()
		if not _reduced:
			var tween:= paper.create_tween().set_parallel(true)
			tween.tween_property(paper, "rotation", 0.0, 0.12)
			tween.tween_property(paper, "scale", Vector2(1.05, 1.05), 0.12).set_trans(Tween.TRANS_BACK))
	card.mouse_exited.connect( func() -> void :
		var tween:= paper.create_tween().set_parallel(true)
		tween.tween_property(paper, "rotation", float(paper.get_meta("tilt", 0.0)), 0.15)
		tween.tween_property(paper, "scale", Vector2.ONE, 0.15))
	if focused:
		var glow:= _add_glow(note_size * 0.5, note_size.x * 1.8, Color(1, 0.75, 0.3, 0.6), paper)
		glow.name = "FocusGlow"
	var tint: Color = NOTE_COLORS.get(str(data.tags[0]), Color("ffe28a"))
	if complete:
		tint = tint.lerp(Color("c9f7d8"), 0.5)
	var sticky:= _tex_rect(_ui("sticky_note"), Vector2.ZERO, note_size, paper)
	sticky.modulate = tint
	var pin:= _tex_rect(_ui("push_pin"), Vector2(note_size.x * 0.5 - 8, -10), Vector2(16, 24), paper)
	pin.modulate = (DevContent.TAG_COLORS.get(str(data.tags[0]), DL.RED) as Color).lightened(0.2)
	var ink:= Color("2b2230")
	var content:= DL.vbox(2)
	content.position = Vector2(8, 13)
	content.size = Vector2(note_size.x - 16, note_size.y - 18)
	paper.add_child(content)
	var top:= DL.hbox(4)
	content.add_child(top)
	top.add_child(DL.feature_sprite(feature_id, 24))
	var name_label:= DL.wrap(DL.label(Loc.feature_name(feature_id), 11, ink, "title"))
	name_label.custom_minimum_size = Vector2(note_size.x - 46, 0)
	top.add_child(name_label)
	var tag_row:= DL.hbox(3)
	content.add_child(tag_row)

	tag_row.visible = note_size.y >= 80.0
	if _sim.matches_theme(feature_id):
		tag_row.add_child(_note_chip(I18n.t("hud.chip_theme"), Color("b8860b")))
	for tag: String in data.tags:
		tag_row.add_child(_note_chip(Loc.tag_name(tag).to_upper(), (DevContent.TAG_COLORS[tag] as Color).darkened(0.35)))
	if complete:
		content.add_child(DL.StarRow.new(int(entry.stars), 3, 12.0))
	else:
		var bar:= DL.bar(Color("ff7a2f") if focused else Color("5a6bd6"), 7, int(note_size.x - 20))
		bar.name = "Progress"
		bar.add_theme_stylebox_override("background", DL.box(Color(0, 0, 0, 0.18), Color(0, 0, 0, 0.25), 4, 1, 0))
		bar.max_value = float(entry.work)
		bar.value = float(entry.progress)
		content.add_child(bar)
		var sub:= DL.hbox(4)
		content.add_child(sub)
		var progress_label:= DL.label("%s/%s" % [JamSim._fmt(float(entry.progress)), JamSim._fmt(float(entry.work))], 10, Color(ink, 0.85), "bold")
		progress_label.name = "ProgressLabel"
		sub.add_child(progress_label)
		sub.add_child(DL.spacer())
		if bool(data.get("core", false)):
			sub.add_child(_note_chip(I18n.t("hud.chip_core"), Color("c0392b")))
		elif focused:
			var cut:= DL.button(I18n.t("hud.cut"), "ghost", 9)
			cut.name = "Cut"
			cut.custom_minimum_size = Vector2(30, 16)
			cut.add_theme_color_override("font_color", Color("7a1f2b"))
			cut.add_theme_color_override("font_hover_color", Color("c0392b"))
			for style: String in ["normal", "hover", "pressed"]:
				var cut_style:= DL.box(Color(0, 0, 0, 0.08 if style == "normal" else 0.16), Color(0.5, 0.1, 0.15, 0.5), 5, 1, 0)
				cut_style.content_margin_left = 4
				cut_style.content_margin_right = 4
				cut.add_theme_stylebox_override(style, cut_style)
			cut.tooltip_text = I18n.t("hud.cut_tooltip", {"cost": I18n.t("hud.cut_free") if _sim.has_tool("git") else I18n.t("hud.cut_cost")})
			cut.pressed.connect(_on_cut_feature.bind(feature_id))
			sub.add_child(cut)
	if complete:
		var stamp:= _outlined(I18n.t("hud.done"), 14, Color("e0314b"), "title", Color(1, 1, 1, 0.9))
		stamp.rotation = -0.3
		stamp.position = Vector2(note_size.x - 54, note_size.y - 34)
		paper.add_child(stamp)
	var bugs:= int(entry.known)
	if bugs > 0:
		var badge:= DL.hbox(1)
		badge.name = "BugBadge"
		badge.position = Vector2(note_size.x - 40, note_size.y - 22)
		badge.add_child(DL.icon(_ui("bug_critter"), 16))
		badge.add_child(_outlined(str(bugs), 11, Color("ff5a6a"), "title", Color.WHITE))
		paper.add_child(badge)
	DL.ignore_mouse(paper)
	var cut_button:= paper.find_child("Cut", true, false) as Button
	if cut_button != null:
		cut_button.mouse_filter = Control.MOUSE_FILTER_STOP
	return card


func _card_for(feature_id: String) -> Control:
	if feature_id.is_empty() or _backlog_list == null:
		return null
	return _backlog_list.get_node_or_null("Card_" + feature_id) as Control


func _sync_backlog() -> void :
	var sim:= _sim
	var parts: Array = [sim.focus_id]
	for entry: Dictionary in sim.backlog:
		parts.append("%s:%d:%d:%d:%d" % [entry.id, int(bool(entry.complete)), int(entry.stars), int(entry.known), int(sim.matches_theme(str(entry.id)))])
	var signature:= "|".join(parts)
	var note_size:= _note_size(sim.backlog.size())
	if signature != _note_signature:
		_note_signature = signature
		for child: Node in _backlog_list.get_children():
			_backlog_list.remove_child(child)
			child.queue_free()
		for index: int in sim.backlog.size():
			_backlog_list.add_child(_feature_card(sim.backlog[index], index, note_size))
	else:

		for entry: Dictionary in sim.backlog:
			var card:= _card_for(str(entry.id))
			if card == null:
				continue
			var bar:= card.find_child("Progress", true, false) as ProgressBar
			if bar != null and not is_equal_approx(bar.value, float(entry.progress)):
				var tween:= bar.create_tween()
				tween.tween_interval(0.35)
				tween.tween_property(bar, "value", float(entry.progress), 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			var label:= card.find_child("ProgressLabel", true, false) as Label
			if label != null:
				label.text = "%s/%s" % [JamSim._fmt(float(entry.progress)), JamSim._fmt(float(entry.work))]
	_backlog_count.text = I18n.t("hud.backlog_count", {"done": sim.complete_count(), "total": sim.backlog.size()})


func _sync_gear() -> void :
	var signature:= ",".join(_sim.tools)
	if signature == _gear_signature and _gear_row.get_child_count() > 0:
		return
	_gear_signature = signature
	for child: Node in _gear_row.get_children():
		_gear_row.remove_child(child)
		child.queue_free()
	for slot: int in 3:
		var holder:= Control.new()
		holder.custom_minimum_size = Vector2(88, 88)
		holder.mouse_filter = Control.MOUSE_FILTER_PASS
		_gear_row.add_child(holder)
		_tex_rect(_ui("gear_slot"), Vector2.ZERO, Vector2(88, 88), holder)
		if slot < _sim.tools.size():
			var tool_id:= str(_sim.tools[slot])
			var tool_data: Dictionary = DevContent.TOOLS[tool_id]
			var tool_name:= Loc.tool_name(tool_id)
			holder.tooltip_text = "%s: %s" % [tool_name, Loc.tool_desc(tool_id)]
			_add_glow(Vector2(44, 44), 90.0, Color(0.5, 0.75, 1.0, 0.35), holder)
			var icon:= _tex_rect(DL.tex(ICON_DIR + str(tool_data.icon) + ".png"), Vector2(16, 12), Vector2(56, 56), holder, TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
			icon.name = "GearIcon"
			var short_name:= I18n.t("content.tool.%s.short" % tool_id)
			var name_label:= _outlined(short_name, 9, Color.WHITE)
			name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			name_label.clip_text = true
			name_label.position = Vector2(6, 66)
			name_label.size = Vector2(76, 14)
			holder.add_child(name_label)
		else:
			var marks: Array = []
			for mark: Variant in _sim.tool_marks:
				marks.append(int(mark))
			var next_mark:= "?" if slot - _sim.tools.size() >= marks.size() else I18n.t("hud.gear_at", {"hour": int(marks[slot - _sim.tools.size()])})
			holder.tooltip_text = I18n.t("hud.gear_empty")
			var q:= _outlined("?", 30, Color(1, 1, 1, 0.25))
			q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			q.position = Vector2(0, 14)
			q.size = Vector2(88, 40)
			holder.add_child(q)
			var when := DL.label(next_mark, 10, Color(1, 1, 1, 0.45), "bold")
			when .horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			when .position = Vector2(0, 60)
			when .size = Vector2(88, 14)
			holder.add_child( when )




func _bug_smell() -> String:
	var hidden:= _sim.hidden_bugs()
	if hidden <= 1:
		return "low"
	if hidden <= 4:
		return "medium"
	return "high"


func _portrait_for(mood: String) -> Texture2D:
	var arche:= _sim.archetype_id
	var prefix:= "dev" if arche == "generalist" else arche
	for candidate: String in [mood, "happy" if mood == "celebrate" else "focused", "focused"]:
		var path:= "res://assets/art/character/%s_%s.png" % [prefix, candidate]
		if ResourceLoader.exists(path):
			return load(path) as Texture2D
	return DL.tex("res://assets/art/character/dev_focused.png")


func _refresh() -> void :
	if _sim == null:
		return
	var sim:= _sim
	var clock:= sim.clock_label()
	_day_label.text = Loc.day_name(clock.get_slice(" ", 0))
	_clock_label.text = clock.get_slice(" ", 1) if clock.contains(" ") else clock
	_hours_label.text = I18n.t("hud.hours", {"hour": JamSim._fmt(sim.hours), "total": int(sim.jam_hours), "left": JamSim._fmt(sim.hours_left())})
	_time_bar.max_value = sim.jam_hours
	_time_bar.value = sim.hours
	DL.set_bar_color(_time_bar, DL.RED if sim.in_final_stretch() else Color("4fd1ff"))
	_energy_label.text = I18n.t("hud.energy", {"n": int(maxf(0.0, sim.energy))})
	_energy_label.add_theme_color_override("font_color", Color("ff8a95") if sim.energy < 25.0 else DL.TEXT)
	_hype_label.text = I18n.t("hud.hype", {"n": sim.hype})
	_hype_flame.emitting = sim.hype > 0
	_hype_flame.scale_amount_max = 0.3 + minf(0.4, sim.hype * 0.03)
	var known:= sim.known_bugs()
	_bugs_label.text = I18n.t("hud.bugs", {"n": known})
	_bugs_label.add_theme_color_override("font_color", Color("ff6b7a") if known >= 4 else DL.TEXT)
	var smell:= _bug_smell()
	_smell_label.text = I18n.t("hud.smell", {"level": I18n.t("hud.smell." + smell)})
	_smell_label.add_theme_color_override("font_color", DL.MUTED if smell == "low" else (DL.YELLOW if smell == "medium" else DL.RED))
	_stink.emitting = smell != "low"
	_stink.modulate.a = 0.6 if smell == "medium" else 1.0
	_sync_jar(known)
	_theme_label.text = sim.theme_name().to_upper()
	_theme_label.add_theme_font_size_override("font_size", 20 if _theme_label.text.length() <= 15 else (17 if _theme_label.text.length() <= 19 else 14))
	for child: Node in _theme_tags.get_children():
		child.queue_free()
	for tag: String in sim.theme_tags():
		_theme_tags.add_child(_note_chip(Loc.tag_name(tag).to_upper(), (DevContent.TAG_COLORS[tag] as Color).darkened(0.25)))

	var mood:= sim.mood()
	_portrait.texture = _portrait_for(mood)
	_mood_label.text = I18n.t("hud.mood.%s.title" % mood)
	_mood_sub.text = "%s  ·  %s" % [Loc.archetype_name(sim.archetype_id), I18n.t("hud.mood.%s.sub" % mood)]
	for child: Node in _status_row.get_children():
		child.queue_free()
	if sim.flow > 0:
		_status_row.add_child(DL.chip(I18n.t("hud.chip.flow", {"n": sim.flow}), DL.TEAL, 9))
	if sim.jitter > 0:
		_status_row.add_child(DL.chip(I18n.t("hud.chip.jittery", {"n": sim.jitter}), DL.YELLOW, 9))
	if sim.in_final_stretch():
		_status_row.add_child(DL.chip(I18n.t("hud.chip.crunch"), DL.RED, 9))
	var hour:= sim.hour_of_day()
	var tint:= Color(0.08, 0.1, 0.4, 0.32)
	if hour >= 5.0 and hour < 8.0:
		tint = Color(1.0, 0.55, 0.6, 0.12)
	elif hour >= 8.0 and hour < 17.0:
		tint = Color(1, 1, 0.9, 0.0)
	elif hour >= 17.0 and hour < 21.0:
		tint = Color(1.0, 0.5, 0.25, 0.14)
	var tint_tween:= _tod_tint.create_tween()
	tint_tween.tween_property(_tod_tint, "color", tint, 0.8)
	_sync_gear()

	var estimate:= sim.estimate_score()
	var old_estimate:= int(_estimate_label.get_meta("value", 0))
	_estimate_label.set_meta("value", estimate)
	if old_estimate != estimate and not _reduced:
		FX.count(_estimate_label, old_estimate, estimate, 0.6)
		if estimate > old_estimate:
			FX.punch(_score_card, 0.06)
	else:
		_estimate_label.text = DL.fmt_int(estimate)
	if not sim.is_complete("player"):
		_estimate_rank.text = I18n.t("hud.unplayable")
		_estimate_rank.add_theme_color_override("font_color", DL.RED)
		_estimate_rank.add_theme_font_size_override("font_size", 13)
	else:
		var rank:= DevContent.rank_for_score(estimate)
		_estimate_rank.text = I18n.t("hud.rank", {"rank": rank.rank})
		_estimate_rank.add_theme_color_override("font_color", DL.rank_color(str(rank.rank)))
		_estimate_rank.add_theme_font_size_override("font_size", 20)
	_refresh_streak()
	_refresh_combos()

	if _sim.buddy_id != "":
		_buddy_cam.show_buddy(_sim.buddy_id, false)
		_buddy_cam.sync(_sim.buddy_morale, _sim.buddy_grumpy, _sim.buddy_quit)
	_chat.set_viewers(_sim.viewers())
	_rival_strip.setup(_sim.rivals)
	_rival_strip.sync(_sim, estimate)

	var complete:= sim.complete_ids()
	var stars:= 0
	for entry: Dictionary in sim.backlog:
		stars += int(entry.stars)
	_preview.set_build(complete, known, sim.hidden_bugs(), stars)
	_empty_label.visible = complete.is_empty()
	_build_label.text = I18n.t("hud.build", {"v": complete.size(), "title": Loc.game_title(sim._game_title_code(complete))})

	for action_id: String in _action_buttons:
		var button: Button = _action_buttons[action_id]
		var check:= sim.can_act(action_id)
		var cap:= button.get_node("Cap") as Control
		cap.modulate = Color.WHITE if bool(check.ok) else Color(0.55, 0.55, 0.6, 0.75)
		var cost:= button.find_child("Cost", true, false) as Label
		var energy_delta:= int(sim.action_energy(action_id))
		cost.text = I18n.t("hud.key_cost", {"hours": JamSim._fmt(sim.action_hours(action_id)), "energy": "%s%d" % ["+" if energy_delta > 0 else "", energy_delta]})
	_hint_label.add_theme_color_override("font_color", Color("9fd8c0"))
	var focus_entry:= sim.get_entry(sim.focus_id)
	if not focus_entry.is_empty():
		var focus_name:= Loc.feature_name(sim.focus_id)
		if bool(focus_entry.complete):
			_hint_label.text = I18n.t("hud.focus_done", {"feature": focus_name})
		else:
			_hint_label.text = I18n.t("hud.focus", {"feature": focus_name, "gain": JamSim._fmt(sim.code_gain_preview()), "risk": int(round(sim.bug_chance(sim.focus_id) * 100.0))})
	_refresh_log()
	_sync_backlog()
	_ship_note.text = I18n.t("hud.ship_note", {"score": DL.fmt_int(estimate), "left": JamSim._fmt(sim.hours_left())})


func _sync_jar(known: int) -> void :
	var shown:= mini(known, 8)
	while _jar_bugs.get_child_count() > shown:
		var last:= _jar_bugs.get_child(_jar_bugs.get_child_count() - 1)
		_jar_bugs.remove_child(last)
		last.queue_free()
	while _jar_bugs.get_child_count() < shown:
		var index:= _jar_bugs.get_child_count()
		var critter:= DL.icon(_ui("bug_critter"), 15)
		var home:= Vector2(3 + (index % 2) * 17, 38 - (index / 2) * 11)
		critter.position = home
		critter.set_meta("home", home)
		critter.set_meta("seed", index * 1.7)
		_jar_bugs.add_child(critter)


func _refresh_streak() -> void :
	var value:= _sim.streak
	if value >= 2:
		_streak_label.text = I18n.t("hud.streak", {"n": value, "mult": "%.2f" % JamSim.streak_mult_for(value)})
		_streak_badge.modulate = Color.WHITE
	elif value == 1:
		_streak_label.text = I18n.t("hud.streak_one")
		_streak_badge.modulate = Color(1, 1, 1, 0.8)
	else:
		_streak_label.text = I18n.t("hud.no_streak")
		_streak_badge.modulate = Color(1, 1, 1, 0.5)


func _refresh_combos() -> void :
	for child: Node in _synergy_row.get_children():
		_synergy_row.remove_child(child)
		child.queue_free()
	var next:= _sim.next_streak()
	if next >= 2:
		_synergy_row.add_child(DL.chip(I18n.t("hud.next_code_short", {"mult": "%.2f" % JamSim.streak_mult_for(next)}), Color("ff9f43"), 10))
	for row: Dictionary in _sim.active_synergies():
		_synergy_row.add_child(DL.chip("%s x%.2f" % [Loc.tag_name(str(row.tag)).to_upper(), float(row.mult)], DevContent.TAG_COLORS[str(row.tag)], 10))
	if _sim.rules_tier > 0:
		_synergy_row.add_child(DL.chip(I18n.t("hud.rules_chip", {"tier": _sim.rules_tier, "mult": "%.2f" % _sim.rules_mult()}), DL.YELLOW, 10))


func _refresh_log() -> void :
	for child: Node in _log_box.get_children():
		_log_box.remove_child(child)
		child.queue_free()
	var lines: Array = _sim.log_lines.slice(maxi(0, _sim.log_lines.size() - 3))
	lines.reverse()
	var is_new:= _sim.log_lines.size() != _last_log_count
	_last_log_count = _sim.log_lines.size()
	for index: int in lines.size():
		var line_data: Dictionary = lines[index]
		var color:= Color("b9f5d8")
		match str(line_data.kind):
			"good": color = Color("6fffc0")
			"bad": color = Color("ff8a95")
			"rest": color = Color("ffe08a")
			"work": color = Color("a9c8ff")
		var line:= DL.hbox(8)
		line.add_child(DL.label("[%s]" % Loc.clock(str(line_data.clock)), 11, Color("4f8f76"), "medium"))
		var text:= DL.label(Loc.msg(line_data.get("msg", "")), 12, Color(color, 1.0 - index * 0.25), "medium")
		text.clip_text = true
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(text)
		_log_box.add_child(line)
		if index == 0 and is_new and not _reduced:
			text.visible_ratio = 0.0
			var tween:= text.create_tween()
			tween.tween_property(text, "visible_ratio", 1.0, clampf(text.text.length() * 0.012, 0.2, 0.6))


func _on_action_hover(action_id: String, entered: bool) -> void :
	var button: Control = _action_buttons.get(action_id)
	if button == null:
		return
	var cap:= button.get_node("Cap") as Control
	var glow:= button.get_node("Glow") as CanvasItem
	if not entered:
		if not _reduced:
			var out:= cap.create_tween().set_parallel(true)
			out.tween_property(cap, "position:y", 2.0, 0.1)
			out.tween_property(glow, "modulate:a", 0.25, 0.15)
		return
	_hover_tick()
	if not _reduced:
		var tween:= cap.create_tween().set_parallel(true)
		tween.tween_property(cap, "position:y", -4.0, 0.1).set_trans(Tween.TRANS_BACK)
		tween.tween_property(glow, "modulate:a", 0.7, 0.12)
	if _sim == null:
		return
	var data: Dictionary = DevContent.ACTIONS[action_id]
	var check:= _sim.can_act(action_id)
	if bool(check.ok):
		_hint_label.text = "%s: %s" % [Loc.action_name(action_id), Loc.action_hint(action_id)]
		_hint_label.add_theme_color_override("font_color", Color("9fd8c0"))
	else:
		_hint_label.text = "%s: %s" % [Loc.action_name(action_id), Loc.msg(check.reason)]
		_hint_label.add_theme_color_override("font_color", Color("ff8a95"))




func _build_coach() -> void :
	_coach = Control.new()
	_coach.name = "Coach"
	DL.full_rect(_coach)
	_coach.mouse_filter = Control.MOUSE_FILTER_STOP
	_coach.visible = false
	add_child(_coach)
	for index: int in 4:
		var shade:= ColorRect.new()
		shade.name = "Shade%d" % index
		shade.color = Color(0.02, 0.03, 0.06, 0.74)
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_coach.add_child(shade)
	var frame:= Panel.new()
	frame.name = "Frame"
	frame.add_theme_stylebox_override("panel", DL.box(Color.TRANSPARENT, DL.YELLOW, 16, 3, 0))
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coach.add_child(frame)
	var callout:= PanelContainer.new()
	callout.name = "Callout"
	var paper:= DL.box(Color("fff6d8"), Color("e9b949"), 10, 3, 18)
	paper.shadow_color = Color(0, 0, 0, 0.5)
	paper.shadow_size = 14
	callout.add_theme_stylebox_override("panel", paper)
	callout.custom_minimum_size = Vector2(380, 0)
	_coach.add_child(callout)
	var column:= DL.vbox(8)
	callout.add_child(column)
	var step:= DL.label("", 12, Color("c0392b"), "bold")
	step.name = "Step"
	column.add_child(step)
	var title:= DL.label("", 22, Color("2b2230"), "heading")
	title.name = "Title"
	column.add_child(title)
	var body:= DL.wrap(DL.label("", 15, Color("4a3f52")))
	body.name = "Body"
	body.custom_minimum_size = Vector2(344, 0)
	column.add_child(body)
	var row:= DL.hbox(10)
	row.alignment = BoxContainer.ALIGNMENT_END
	column.add_child(row)
	var skip:= DL.button(I18n.t("tut.skip"), "ghost", 13)
	skip.name = "SkipTutorial"
	skip.add_theme_color_override("font_color", Color("6b5a70"))
	skip.pressed.connect(_end_coach)
	AudioDirector.register_button(skip, true)
	row.add_child(skip)
	var next:= DL.button(I18n.t("tut.next"), "primary", 15)
	next.name = "Next"
	next.custom_minimum_size = Vector2(110, 40)
	next.pressed.connect(_coach_next)
	AudioDirector.register_button(next)
	row.add_child(next)


func _start_coach(_replay: bool = false) -> void :
	if _screen != "jam":
		return
	_coach_step = 0
	_coach.visible = true
	_show_coach_step()


func _coach_target_rect(target: String) -> Rect2:
	match target:
		"backlog":
			return _board.get_global_rect()
		"actions":
			return _actions_row.get_global_rect().grow(6)
		"screen":
			return _crt.get_global_rect().grow(-10)
		"topbar":
			return _topbar.get_global_rect().grow(6)
		"ship":
			return _ship_button.get_global_rect().grow(4)
	return Rect2(Vector2.ZERO, size)


func _show_coach_step() -> void :
	var data: Dictionary = COACH_STEPS[_coach_step]
	var rect:= _coach_target_rect(str(data.target)).grow(4)
	var view:= size
	var shades:= [
		Rect2(0, 0, view.x, rect.position.y), 
		Rect2(0, rect.end.y, view.x, view.y - rect.end.y), 
		Rect2(0, rect.position.y, rect.position.x, rect.size.y), 
		Rect2(rect.end.x, rect.position.y, view.x - rect.end.x, rect.size.y), 
	]
	for index: int in 4:
		var shade:= _coach.get_node("Shade%d" % index) as ColorRect
		shade.position = shades[index].position
		shade.size = shades[index].size
	var frame:= _coach.get_node("Frame") as Control
	frame.position = rect.position
	frame.size = rect.size
	var callout:= _coach.get_node("Callout") as PanelContainer
	(callout.find_child("Step", true, false) as Label).text = I18n.t("tut.step", {"n": _coach_step + 1, "total": COACH_STEPS.size()})
	(callout.find_child("Title", true, false) as Label).text = I18n.t("tut.%s.title" % str(data.target))
	(callout.find_child("Body", true, false) as Label).text = I18n.t("tut.%s.text" % str(data.target))
	(callout.find_child("Next", true, false) as Button).text = I18n.t("tut.lets_jam") if _coach_step == COACH_STEPS.size() - 1 else I18n.t("tut.next")
	callout.reset_size()
	var pos:= Vector2.ZERO
	match str(data.target):
		"backlog", "ship":
			pos = Vector2(rect.position.x - callout.size.x - 20, clampf(rect.get_center().y - callout.size.y * 0.5, 20, view.y - callout.size.y - 20))
		"actions":
			pos = Vector2(rect.get_center().x - callout.size.x * 0.5, rect.position.y - callout.size.y - 20)
		"screen":
			pos = Vector2(rect.end.x + 16, clampf(rect.get_center().y - callout.size.y * 0.5, 20, view.y - callout.size.y - 20))
			if pos.x + callout.size.x > view.x - 10:
				pos.x = rect.get_center().x - callout.size.x * 0.5
				pos.y = rect.end.y - callout.size.y - 30
		"topbar":
			pos = Vector2(rect.get_center().x - callout.size.x * 0.5, rect.end.y + 20)
	callout.position = pos
	if not _reduced:
		callout.pivot_offset = callout.size * 0.5
		callout.scale = Vector2(0.9, 0.9)
		var tween:= callout.create_tween()
		tween.tween_property(callout, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	FX.glow(_fx_layer, rect.get_center(), Color(1, 0.85, 0.3, 0.4), minf(rect.size.x, 400.0), 0.6)
	(callout.find_child("Next", true, false) as Button).call_deferred("grab_focus")


func _coach_next() -> void :
	_coach_step += 1
	if _coach_step >= COACH_STEPS.size():
		_end_coach()
	else:
		_show_coach_step()


func _end_coach() -> void :
	_coach.visible = false
	_coach_step = 99
	SaveStore.set_tutorial_completed(true)




func _on_tuning_changed(_id: String, _requested: Variant, _active: Variant) -> void :
	_apply_tuning()


func _apply_tuning() -> void :
	_reduced = bool(TuningStore.get_value("ui.reduced_motion", false))
	FX.reduced = _reduced
	var opacity:= float(TuningStore.get_value("ui.hud.opacity", 0.94))
	_modal.reduced_motion = _reduced
	_title_screen.reduced_motion = _reduced
	_results.reduced_motion = _reduced
	if _jam_screen == null:
		return
	_preview.reduced_motion = _reduced
	_preview.speed_scale = float(TuningStore.get_value("player.move.max_speed", 170.0)) / 170.0
	_buddy_cam.reduced_motion = _reduced
	_chat.reduced_motion = _reduced
	_rival_strip.reduced_motion = _reduced
	_bash.reduced_motion = _reduced
	for panel: Control in [_topbar, _combo_panel]:
		panel.modulate.a = clampf(opacity / 0.94, 0.5, 1.0)







func _content_heat() -> float:
	var heat:= float(_fx_layer.get_child_count()) / 8.0
	match _screen:
		"jam":
			if _bug_layer != null:
				heat += float(_bug_layer.get_child_count()) / 14.0
			if _bash != null and _bash.is_active():
				heat += 0.6
			if _crunch_on:
				heat += 0.45
		"results":
			if _results.is_busy():
				heat += 1.0
	return heat


func _build_stream_chip() -> void :
	_stream_chip = DL.label("", 13, Color(1, 1, 1, 0.8), "bold")
	_stream_chip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stream_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stream_chip.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.12, 0.9))
	_stream_chip.add_theme_constant_override("outline_size", 5)
	DL.place(_stream_chip, Vector2(390, 692), Vector2(500, 22))
	_stream_chip.visible = false
	_title_screen.add_child(_stream_chip)


func _update_stream_ui() -> void :
	if _screen == "title" and _title_screen != null:
		var sel:= str(_title_screen.selected)
		if sel != _cast_hint_for:
			_cast_hint_for = sel
			if sel != "generalist":
				ContentStream.prioritize("cast")
	if _stream_chip == null:
		return
	var total:= ContentStream.total_progress()
	if ContentStream.all_ready():
		if _stream_chip.visible and _stream_chip_hide_at < 0.0:
			_stream_chip.text = I18n.t("title.streaming_done")
			_stream_chip_hide_at = _t + 2.0
		if _stream_chip_hide_at >= 0.0 and _t >= _stream_chip_hide_at:
			_stream_chip.visible = false
		return
	_stream_chip.visible = true
	_stream_chip.text = I18n.t("title.streaming", {"pct": str(int(floor(100.0 * float(total.x) / float(total.y))))})
