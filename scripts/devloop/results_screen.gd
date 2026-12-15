class_name ResultsScreen
extends Control





signal again_requested
signal title_requested



const STAGE_PATH:= "res://assets/art/scene/results_stage.jpg"
const CRT_BEZEL_PATH:= "res://assets/art/ui/crt_bezel.png"
const STAMP_PATH:= "res://assets/art/ui/rank_stamp_white.png"
const CRT_POS:= Vector2(18, 30)
const CRT_SIZE:= Vector2(360, 232)

var reduced_motion:= false
var _fx: Control
var _shake_root: Control
var _preview: BuildPreview
var _game_title: Label
var _portrait: TextureRect
var _bezel: TextureRect
var _sign: TextureRect
var _bg: TextureRect
var _chips_row: Control
var _stamp: Control
var _stamp_letter: Label
var _stamp_ribbon: Label
var _info: Label
var _notes: Label
var _critic_row: Control
var _review_card: Control
var _unlock: Label
var _best_badge: Control
var _again: Button
var _title_button: Button
var _result: Dictionary = {}
var _steps: Array = []
var _clock:= 0.0
var _running:= false
var _instant:= false
var _total_label: Label
var _running_total:= 0.0
var _crowd_timer:= 0.0
var _standings: Control
var _team: Control


func _ready() -> void :
	DL.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_STOP

	ContentStream.segment_ready.connect( func(id: String) -> void :
		if id == "results" and visible:
			_apply_segment_art()
	)
	var bg:= TextureRect.new()
	_bg = bg
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DL.full_rect(bg)
	add_child(bg)
	_shake_root = Control.new()
	_shake_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DL.full_rect(_shake_root)
	add_child(_shake_root)
	_build_crt()
	_portrait = TextureRect.new()
	_portrait.texture = DL.tex("res://assets/art/character/dev_celebrate.png")
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait.position = Vector2(-30, 300)
	_portrait.size = Vector2(380, 420)
	_portrait.pivot_offset = Vector2(190, 420)
	_shake_root.add_child(_portrait)
	_sign = TextureRect.new()
	_sign.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_sign.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_sign.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sign.position = Vector2(470, -6)
	_sign.size = Vector2(360, 216)
	_sign.pivot_offset = Vector2(180, 0)
	_shake_root.add_child(_sign)
	_chips_row = Control.new()
	_chips_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chips_row.position = Vector2(372, 226)
	_chips_row.size = Vector2(890, 120)
	_shake_root.add_child(_chips_row)
	_info = _outlined("", 15, Color("fff1d6"), 5)
	_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_info.position = Vector2(380, 346)
	_info.size = Vector2(880, 22)
	_shake_root.add_child(_info)
	_notes = _outlined("", 12, Color(1, 0.9, 0.8, 0.85), 4)
	_notes.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notes.position = Vector2(380, 368)
	_notes.size = Vector2(880, 18)
	_shake_root.add_child(_notes)
	_critic_row = Control.new()
	_critic_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_critic_row.position = Vector2(372, 392)
	_critic_row.size = Vector2(890, 222)
	_shake_root.add_child(_critic_row)
	_build_stamp()
	_standings = Control.new()
	_standings.name = "RivalStandings"
	_standings.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_standings.position = Vector2(834, 14)
	_standings.size = Vector2(206, 208)
	_standings.pivot_offset = Vector2(103, 104)
	_shake_root.add_child(_standings)
	_team = Control.new()
	_team.name = "TeamRibbon"
	_team.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_team.position = Vector2(1062, 640)
	_team.size = Vector2(212, 66)
	_team.pivot_offset = Vector2(106, 33)
	_shake_root.add_child(_team)
	_unlock = _outlined("", 15, Color("7dffc8"), 6)
	_unlock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_unlock.position = Vector2(380, 616)
	_unlock.size = Vector2(880, 22)
	_shake_root.add_child(_unlock)
	_again = _glossy(I18n.t("results.new_jam"), Vector2(560, 642), Vector2(260, 62), Color("ffb020"), 26, Color("fff6e0"), Color("7a3a00"))
	_again.name = "NewJamButton"
	_again.pressed.connect( func() -> void :
		_skip()
		again_requested.emit())
	AudioDirector.register_button(_again)
	_title_button = _glossy(I18n.t("results.title_button"), Vector2(846, 646), Vector2(210, 56), Color("3b4f9c"), 22, Color.WHITE, Color("141c52"))
	_title_button.name = "TitleButton"
	_title_button.pressed.connect( func() -> void :
		_skip()
		title_requested.emit())
	AudioDirector.register_button(_title_button, true)
	_fx = Control.new()
	_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DL.full_rect(_fx)
	add_child(_fx)
	visible = false




func _outlined(text: String, font_size: int, color: Color, outline: int = 6) -> Label:
	var label:= DL.label(text, font_size, color, "title")
	label.add_theme_color_override("font_outline_color", Color("1d0f33"))
	label.add_theme_constant_override("outline_size", outline)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _glossy(text: String, pos: Vector2, button_size: Vector2, tint: Color, font_size: int, text_color: Color, outline: Color) -> Button:
	var button:= Button.new()
	button.flat = true
	button.focus_mode = Control.FOCUS_ALL
	button.position = pos
	button.size = button_size
	button.pivot_offset = button_size * 0.5
	for style: String in ["normal", "hover", "pressed", "disabled"]:
		button.add_theme_stylebox_override(style, StyleBoxEmpty.new())
	button.add_theme_stylebox_override("focus", DL.box(Color.TRANSPARENT, Color(1, 1, 1, 0.8), int(button_size.y * 0.5), 3, 0))
	var art:= TextureRect.new()
	art.texture = load("res://assets/art/ui/glossy_pill.png") as Texture2D
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_SCALE
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.modulate = tint
	art.size = button_size
	button.add_child(art)
	var label:= DL.label(text, font_size, text_color, "title")
	label.add_theme_color_override("font_outline_color", outline)
	label.add_theme_constant_override("outline_size", maxi(4, font_size / 4))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.size = button_size - Vector2(0, 4)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(label)
	button.mouse_entered.connect( func() -> void :
		if not reduced_motion:
			AudioDirector.play_cue("ui.hover", randf_range(0.95, 1.1))
			var tween:= button.create_tween()
			tween.tween_property(button, "scale", Vector2(1.06, 1.06), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))
	button.mouse_exited.connect( func() -> void :
		var tween:= button.create_tween()
		tween.tween_property(button, "scale", Vector2.ONE, 0.12))
	_shake_root.add_child(button)
	return button


func _build_crt() -> void :
	var glow:= TextureRect.new()
	glow.texture = FX.tex("flare_01")
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var add:= CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = add
	glow.modulate = Color(0.4, 0.65, 1.0, 0.4)
	glow.position = CRT_POS - Vector2(140, 120)
	glow.size = CRT_SIZE + Vector2(280, 240)
	_shake_root.add_child(glow)
	var hole:= Rect2(CRT_POS + Vector2(CRT_SIZE.x * 0.123, CRT_SIZE.y * 0.1125), 
		Vector2(CRT_SIZE.x * (0.871 - 0.123), CRT_SIZE.y * (0.8234 - 0.1125)))
	var screen_bg:= ColorRect.new()
	screen_bg.color = Color("0b1020")
	screen_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen_bg.position = hole.position - Vector2(5, 5)
	screen_bg.size = hole.size + Vector2(10, 10)
	_shake_root.add_child(screen_bg)
	var area:= Control.new()
	area.clip_contents = true
	area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	area.position = hole.position - Vector2(3, 3)
	area.size = hole.size + Vector2(6, 6)
	_shake_root.add_child(area)
	_preview = BuildPreview.new()
	DL.full_rect(_preview)
	area.add_child(_preview)
	var scan:= HudWidgets.Scanlines.new()
	DL.full_rect(scan)
	area.add_child(scan)
	var bezel:= TextureRect.new()
	_bezel = bezel
	bezel.texture = DL.tex(CRT_BEZEL_PATH)
	bezel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bezel.stretch_mode = TextureRect.STRETCH_SCALE
	bezel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bezel.position = CRT_POS
	bezel.size = CRT_SIZE
	_shake_root.add_child(bezel)
	_game_title = _outlined("", 14, Color("ffe38a"), 5)
	_game_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_game_title.clip_text = true
	_game_title.position = Vector2(hole.position.x + 8, hole.position.y + 4)
	_game_title.size = Vector2(hole.size.x - 16, 20)
	_shake_root.add_child(_game_title)


func _build_stamp() -> void :
	_stamp = Control.new()
	_stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stamp.position = Vector2(1046, 8)
	_stamp.size = Vector2(220, 224)
	_stamp.pivot_offset = Vector2(110, 112)
	_stamp.rotation = 0.14
	_shake_root.add_child(_stamp)
	var art:= TextureRect.new()
	art.name = "Art"
	art.texture = DL.tex(STAMP_PATH)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.size = _stamp.size
	_stamp.add_child(art)
	_stamp_letter = DL.label("A", 104, Color("d42a2a"), "title")
	_stamp_letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stamp_letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_stamp_letter.position = Vector2(0, -8)
	_stamp_letter.size = _stamp.size
	_stamp_letter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stamp.add_child(_stamp_letter)
	var ribbon:= Panel.new()
	ribbon.name = "Ribbon"
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ribbon.position = Vector2(-18, 164)
	ribbon.size = Vector2(256, 44)
	ribbon.pivot_offset = Vector2(128, 22)
	ribbon.rotation = -0.22
	_stamp.add_child(ribbon)
	_stamp_ribbon = DL.label("", 18, Color.WHITE, "title")
	_stamp_ribbon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stamp_ribbon.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_stamp_ribbon.clip_text = true
	_stamp_ribbon.size = ribbon.size
	_stamp_ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ribbon.add_child(_stamp_ribbon)
	_best_badge = ModalHost.pill(I18n.t("results.new_best"), Color("e0356e"), 15)
	_best_badge.position = Vector2(1060, 236)
	_best_badge.custom_minimum_size = Vector2(170, 30)
	_best_badge.rotation = 0.06
	_shake_root.add_child(_best_badge)


func _chip(parent: Control, pos: Vector2, chip_size: Vector2, color: Color, top: String, value: String, value_size: int) -> Control:
	var chip:= Panel.new()
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style:= DL.box(color, color.lightened(0.45), int(chip_size.y * 0.26), 4, 0)
	style.shadow_color = Color(color.darkened(0.3), 0.7)
	style.shadow_size = 12
	style.shadow_offset = Vector2(0, 4)
	chip.add_theme_stylebox_override("panel", style)
	chip.position = pos
	chip.size = chip_size
	chip.pivot_offset = chip_size * 0.5
	parent.add_child(chip)
	var gloss:= Panel.new()
	gloss.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gloss.add_theme_stylebox_override("panel", DL.box(Color(1, 1, 1, 0.22), Color.TRANSPARENT, int(chip_size.y * 0.2), 0, 0))
	gloss.position = Vector2(8, 6)
	gloss.size = Vector2(chip_size.x - 16, chip_size.y * 0.34)
	chip.add_child(gloss)
	var head:= DL.label(top, (11 if chip_size.x < 72 else 13) if chip_size.x < 120 else 16, Color.WHITE, "title")
	head.clip_text = true
	head.add_theme_color_override("font_outline_color", color.darkened(0.55))
	head.add_theme_constant_override("outline_size", 5)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.position = Vector2(0, 10)
	head.size = Vector2(chip_size.x, 20)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.add_child(head)
	var val:= DL.label(value, value_size, Color.WHITE, "title")
	val.name = "Value"
	val.add_theme_color_override("font_outline_color", color.darkened(0.6))
	val.add_theme_constant_override("outline_size", 8)
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	val.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	val.position = Vector2(0, 28)
	val.size = Vector2(chip_size.x, chip_size.y - 34)
	val.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.add_child(val)
	chip.modulate.a = 0.0
	return chip


func _sign_label(parent: Control, text: String, x: float) -> Label:
	var label:= _outlined(text, 30, Color("fff1d6"), 8)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = Vector2(x, 30)
	label.size = Vector2(26, 50)
	label.modulate.a = 0.0
	parent.add_child(label)
	return label




func show_result(result: Dictionary, newly_unlocked: Array, stars_total: int, is_best: bool = false) -> void :
	visible = true
	_apply_segment_art()
	_result = result
	_instant = reduced_motion
	_steps = []
	_clock = 0.0
	_running = true
	var outcome:= str(result.outcome)
	var shipped:= outcome == "shipped"
	var rank:= str(result.rank)
	_preview.reduced_motion = reduced_motion
	_preview.set_build(result.feature_ids, int(result.known), int(result.hidden), stars_total)
	_game_title.text = Loc.game_title(str(result.get("title_code", ""))).to_upper() if result.has("title_code") else str(result.title).to_upper()
	var prefix:= "dev" if str(result.archetype) == "generalist" else str(result.archetype)
	var mood:= "celebrate" if shipped and rank in ["S", "A", "B"] else ("happy" if shipped else "stressed")
	var path:= "res://assets/art/character/%s_%s.png" % [prefix, mood]
	if not ResourceLoader.exists(path):
		path = "res://assets/art/character/%s_happy.png" % prefix
	_portrait.texture = DL.tex(path)
	match outcome:
		"crashed":
			_info.text = I18n.t("results.crashed", {"n": int(result.known) + int(result.hidden)})
		"unplayable":
			_info.text = I18n.t("results.unplayable")
		_:
			_info.text = I18n.t("results.placed", {"place": int(result.placement), "entries": int(result.entries), "known": int(result.known), 
				"hidden": int(result.hidden), "hours": int(round(float(result.hours_used))), "streak": int(result.get("best_streak", 0))})
	_info.add_theme_color_override("font_color", Color("fff1d6") if shipped else Color("ff8080"))
	var note_lines: Array = []
	for note: Variant in result.notes:
		note_lines.append(Loc.msg(note))
	_notes.text = "  ·  ".join(note_lines)
	_unlock.text = ""
	if not newly_unlocked.is_empty():
		var names: Array = []
		var lines: Array = []
		for archetype: Variant in newly_unlocked:
			var id:= str(archetype)
			if id.begins_with("rules:"):
				var tier:= clampi(int(id.get_slice(":", 1)), 1, DevContent.RULES.size())
				lines.append(I18n.t("results.rules_unlocked", {"tier": tier, "rule": Loc.rule_name(str(DevContent.RULES[tier - 1]))}))
			else:
				names.append(Loc.archetype_name(id))
		if not names.is_empty():
			lines.push_front(I18n.t("results.unlocked", {"names": I18n.t("hud.list_sep").join(names)}))
		_unlock.text = "  ·  ".join(lines)
	_unlock.modulate.a = 0.0
	_best_badge.visible = false
	_best_badge.set_meta("show", is_best and shipped)
	_build_equation(result)
	_build_critics(result)
	_build_standings(result)
	_build_team(result)
	_prepare_stamp(rank, Loc.msg(result.rank_title))
	_queue_sequence(result, shipped)
	AudioDirector.play_music("music.results", 0.8)
	if _instant:
		_skip()
	_again.call_deferred("grab_focus")


func _build_equation(result: Dictionary) -> void :
	for child: Node in _chips_row.get_children():
		_chips_row.remove_child(child)
		child.queue_free()
	var fun_points:= int(round(float(result.get("fun_raw", result.fun)) * 10.0))
	var mults: Array = [
		[I18n.t("results.eq.theme"), float(result.get("theme_mult", 1.0)), Color("d8343f")], 
		[I18n.t("results.eq.synergy"), float(result.get("synergy_mult", 1.0)), Color("d8343f")], 
		[I18n.t("results.eq.stability"), float(result.stability), Color("d8343f")], 
		[I18n.t("results.eq.hype"), float(result.hype_mult), Color("d8343f")], 
	]
	var outcome:= str(result.outcome)
	if outcome != "shipped":
		mults.append([I18n.t("results.eq.crash") if outcome == "crashed" else I18n.t("results.eq.broken"), 0.25 if outcome == "crashed" else 0.3, Color("5a2030")])
	var early:= int(result.early_bonus)
	var rules_mult:= float(result.get("rules_mult", 1.0))
	var has_rules:= int(result.get("rules_tier", 0)) > 0
	var x:= 0.0
	var fun_chip:= _chip(_chips_row, Vector2(x, 6), Vector2(150, 104), Color("2f7df0"), I18n.t("results.eq.fun"), DL.fmt_int(fun_points), 34)
	fun_chip.set_meta("value", fun_points)
	x += 150
	var chips: Array = [fun_chip]
	var signs: Array = []
	var slots:= mults.size() + (1 if early > 0 else 0) + (1 if has_rules else 0)
	var mult_w:= minf(86.0, (890.0 - 150.0 - 170.0 - 30.0 * (slots + 1)) / slots)
	for row: Array in mults:
		signs.append(_sign_label(_chips_row, "x", x + 2))
		x += 30
		var chip:= _chip(_chips_row, Vector2(x, 14), Vector2(mult_w, 90), row[2], str(row[0]), "x%.2f" % float(row[1]), 22)
		chip.set_meta("mult", float(row[1]))
		chips.append(chip)
		x += mult_w
	if early > 0:
		signs.append(_sign_label(_chips_row, "+", x + 2))
		x += 30
		var bonus:= _chip(_chips_row, Vector2(x, 14), Vector2(mult_w, 90), Color("1f9d55"), I18n.t("results.eq.early"), "+%d" % early, 22)
		bonus.set_meta("add", early)
		chips.append(bonus)
		x += mult_w
	if has_rules:
		signs.append(_sign_label(_chips_row, "x", x + 2))
		x += 30
		var rules_chip:= _chip(_chips_row, Vector2(x, 14), Vector2(mult_w, 90), Color("d99a1a"), I18n.t("results.eq.rules"), "x%.2f" % rules_mult, 22)
		rules_chip.name = "RulesChip"
		rules_chip.set_meta("mult", rules_mult)
		rules_chip.tooltip_text = I18n.t("results.rules_tip", {"tier": int(result.get("rules_tier", 0))})
		chips.append(rules_chip)
		x += mult_w
	signs.append(_sign_label(_chips_row, "=", x + 2))
	x += 30
	var total_w:= clampf(890.0 - x, 160.0, 220.0)
	var total:= _chip(_chips_row, Vector2(x, 0), Vector2(total_w, 116), Color("f0a818"), I18n.t("results.eq.score"), "0", 40)
	_total_label = total.get_node("Value") as Label
	chips.append(total)
	_chips_row.set_meta("chips", chips)
	_chips_row.set_meta("signs", signs)
	_running_total = 0.0


func _build_critics(result: Dictionary) -> void :
	for child: Node in _critic_row.get_children():
		_critic_row.remove_child(child)
		child.queue_free()
	var critics: Array = result.get("critics", [])
	var cards: Array = []
	for index: int in critics.size():
		var critic: Dictionary = critics[index]
		var card:= Panel.new()
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var style:= DL.box(Color("1b1740"), Color("c9a24a"), 14, 3, 0)
		style.shadow_color = Color(0, 0, 0, 0.5)
		style.shadow_size = 10
		card.add_theme_stylebox_override("panel", style)
		card.position = Vector2(index * 172.0, 0)
		card.size = Vector2(160, 214)
		card.pivot_offset = Vector2(80, 107)
		_critic_row.add_child(card)
		var clip:= Control.new()
		clip.clip_contents = true
		clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip.position = Vector2(6, 6)
		clip.size = Vector2(148, 136)
		card.add_child(clip)
		var sky:= ColorRect.new()
		sky.color = Color("2b2f6e")
		sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sky.size = clip.size
		clip.add_child(sky)
		var portrait:= TextureRect.new()
		portrait.texture = _load_if_present("res://assets/art/critics/%s.png" % str(critic.portrait))
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
		portrait.position = Vector2(-8, 4)
		portrait.size = Vector2(136, 136)
		clip.add_child(portrait)
		var score_card:= Panel.new()
		score_card.name = "ScoreCard"
		score_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		score_card.add_theme_stylebox_override("panel", DL.box(Color("fffaf0"), Color("2a2030"), 6, 3, 0))
		score_card.position = Vector2(100, 58)
		score_card.size = Vector2(52, 68)
		score_card.pivot_offset = Vector2(26, 68)
		score_card.rotation = 0.1
		card.add_child(score_card)
		var number:= DL.label(str(int(critic.score)), 38, Color("1d1320"), "title")
		number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		number.size = score_card.size
		number.mouse_filter = Control.MOUSE_FILTER_IGNORE
		score_card.add_child(number)
		var name_label:= _outlined("%s  ·  %s" % [Loc.critic_name(str(critic.id)).to_upper(), Loc.critic_role(str(critic.id)).to_upper()], 11, Color("ffe38a"), 4)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.clip_text = true
		name_label.position = Vector2(4, 146)
		name_label.size = Vector2(152, 16)
		card.add_child(name_label)
		var quote:= DL.label(I18n.t("results.quote", {"q": Loc.msg(critic.quote)}), 11, Color("e8e0ff"), "medium")
		quote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		quote.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		quote.max_lines_visible = 3
		quote.position = Vector2(8, 162)
		quote.size = Vector2(144, 48)
		quote.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(quote)
		card.set_meta("score", int(critic.score))
		card.modulate.a = 0.0
		cards.append(card)
	var review:= Panel.new()
	review.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hall:= bool(result.get("hall_of_fame", false))
	var rstyle:= DL.box(Color("15123a"), Color("ffc94a") if hall else Color("8fa6ff"), 14, 3, 0)
	if hall:
		rstyle.shadow_color = Color(1, 0.75, 0.2, 0.55)
		rstyle.shadow_size = 16
	review.add_theme_stylebox_override("panel", rstyle)
	review.position = Vector2(critics.size() * 172.0, 0)
	review.size = Vector2(maxf(170.0, 890.0 - critics.size() * 172.0), 214)
	review.pivot_offset = review.size * 0.5
	_critic_row.add_child(review)
	var head:= _outlined(I18n.t("results.review"), 20, Color("fff1d6"), 6)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.position = Vector2(0, 18)
	head.size = Vector2(review.size.x, 26)
	review.add_child(head)
	var total_label:= _outlined("%d/%d" % [int(result.get("review_total", 0)), critics.size() * 10], 48, Color("ffd23f"), 10)
	total_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	total_label.position = Vector2(0, 50)
	total_label.size = Vector2(review.size.x, 64)
	review.add_child(total_label)
	if hall:
		var banner:= ModalHost.pill(I18n.t("results.hall"), Color("d98a00"), 16)
		banner.position = Vector2(review.size.x * 0.5 - 78, 132)
		banner.custom_minimum_size = Vector2(156, 30)
		review.add_child(banner)
	var hint:= DL.label(I18n.t("results.hall_at", {"n": JamSim.HALL_OF_FAME_REVIEW}) if not hall else I18n.t("results.legendary"), 11, Color(1, 1, 1, 0.65), "bold")
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.position = Vector2(0, 176)
	hint.size = Vector2(review.size.x, 18)
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	review.add_child(hint)
	review.modulate.a = 0.0
	_review_card = review
	_critic_row.set_meta("cards", cards)


func _prepare_stamp(rank: String, title: String) -> void :
	var color:= _stamp_color(rank)
	(_stamp.get_node("Art") as CanvasItem).modulate = color.lightened(0.1)
	_stamp_letter.text = rank
	_stamp_letter.add_theme_color_override("font_color", color)
	_stamp_letter.add_theme_color_override("font_outline_color", Color(1, 1, 1, 0.85))
	_stamp_letter.add_theme_constant_override("outline_size", 6)
	var ribbon:= _stamp.get_node("Ribbon") as Panel
	ribbon.add_theme_stylebox_override("panel", DL.box(color, color.darkened(0.4), 6, 3, 0))
	_stamp_ribbon.text = title.to_upper()
	var ribbon_width:= title.length() * (2 if Loc.is_zh() else 1)
	_stamp_ribbon.add_theme_font_size_override("font_size", 18 if ribbon_width <= 14 else 14)
	_stamp_ribbon.add_theme_color_override("font_outline_color", color.darkened(0.55))
	_stamp_ribbon.add_theme_constant_override("outline_size", 5)
	_stamp.modulate.a = 0.0


static func _stamp_color(rank: String) -> Color:
	match rank:
		"S": return Color("e0a100")
		"A": return Color("d42a2a")
		"B": return Color("2f7df0")
		"C": return Color("8a44d8")
		"D": return Color("6b6b80")
	return Color("5a1a1a")


func _queue_sequence(result: Dictionary, shipped: bool) -> void :
	var t:= 0.25
	_steps.append([t, _step_intro])
	t += 0.45
	var chips: Array = _chips_row.get_meta("chips")
	var signs: Array = _chips_row.get_meta("signs")
	for index: int in chips.size():
		if index > 0 and index - 1 < signs.size():
			_steps.append([t - 0.08, _step_sign.bind(signs[index - 1])])
		if index == chips.size() - 1:
			_steps.append([t, _step_drumroll])
			t += 0.75
		_steps.append([t, _step_chip.bind(index)])
		t += 0.42 if index < chips.size() - 1 else 0.6
	_steps.append([t, _step_stamp.bind(shipped)])
	t += 0.7
	if _standings.has_meta("rows"):
		_steps.append([t, _step_standings])
		t += 0.5
	var cards: Array = _critic_row.get_meta("cards")
	for index: int in cards.size():
		_steps.append([t, _step_critic.bind(index)])
		t += 0.32
	_steps.append([t, _step_review.bind(shipped)])
	if _team.visible:
		_steps.append([t + 0.35, _step_team])


func _process(delta: float) -> void :
	if not visible:
		return
	if _running:
		_clock += delta
		while not _steps.is_empty() and float(_steps[0][0]) <= _clock:
			var step: Array = _steps.pop_front()
			(step[1] as Callable).call()
		if _steps.is_empty():
			_running = false
	if not reduced_motion and str(_result.get("outcome", "")) == "shipped" and not _running:
		_crowd_timer -= delta
		if _crowd_timer <= 0.0:
			_crowd_timer = randf_range(0.6, 1.4)
			FX.burst(_fx, Vector2(randf_range(420, 1240), -10), "confetti", Color.WHITE, 0.5)
	if not reduced_motion:
		_portrait.scale = Vector2(1.0, 1.0 + sin(Time.get_ticks_msec() * 0.004) * 0.012)


func _gui_input(event: InputEvent) -> void :
	if _running and event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		_skip()
		accept_event()


func _unhandled_key_input(event: InputEvent) -> void :
	if visible and _running and event is InputEventKey and event.pressed and not event.echo:
		if (event as InputEventKey).keycode in [KEY_SPACE, KEY_ESCAPE]:
			_skip()
			get_viewport().set_input_as_handled()


func _skip() -> void :
	if not _running and not _steps.is_empty():
		return
	_instant = true
	while not _steps.is_empty():
		var step: Array = _steps.pop_front()
		(step[1] as Callable).call()
	_running = false
	_instant = reduced_motion




func _pop_in(node: Control, from_scale: float = 0.4) -> void :
	if _instant:
		node.modulate.a = 1.0
		node.scale = Vector2.ONE
		return
	node.scale = Vector2(from_scale, from_scale)
	var tween:= node.create_tween().set_parallel(true)
	tween.tween_property(node, "modulate:a", 1.0, 0.12)
	tween.tween_property(node, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _center(node: Control) -> Vector2:
	return node.get_global_rect().get_center()


func _step_intro() -> void :
	if _instant:
		return
	_sign.position.y = -230.0
	var tween:= _sign.create_tween()
	tween.tween_property(_sign, "position:y", -6.0, 0.55).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	_portrait.position.x = -420.0
	var slide:= _portrait.create_tween()
	slide.tween_property(_portrait, "position:x", -30.0, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	AudioDirector.play_cue("sfx.deal", 0.8)


func _step_sign(label: Label) -> void :
	_pop_in(label, 1.8)


func _step_drumroll() -> void :
	if not _instant:
		AudioDirector.play_cue("sfx.drumroll")


func _step_chip(index: int) -> void :
	var chips: Array = _chips_row.get_meta("chips")
	var chip: Control = chips[index]
	_pop_in(chip, 0.3)
	var last:= index == chips.size() - 1
	var previous:= _running_total
	if chip.has_meta("value"):
		_running_total = float(chip.get_meta("value"))
	elif chip.has_meta("mult"):
		_running_total *= float(chip.get_meta("mult"))
	elif chip.has_meta("add"):
		_running_total += float(chip.get_meta("add"))
	if last:
		var final_score:= int(_result.score)
		if _instant:
			_total_label.text = DL.fmt_int(final_score)
		else:
			FX.count(_total_label, int(previous), final_score, 0.45, "", "", func() -> void : AudioDirector.play_cue("sfx.score_tick", randf_range(1.0, 1.3)))
			chip.get_tree().create_timer(0.47).timeout.connect( func() -> void :
				AudioDirector.play_cue("sfx.mult", 0.8)
				FX.burst(_fx, _center(chip), "confetti", Color.WHITE, 1.3)
				FX.burst(_fx, _center(chip), "sparkle", Color(1, 0.85, 0.3), 1.4)
				FX.ring(_fx, _center(chip), Color(1, 0.85, 0.3, 0.9), 200.0, 0.45)
				FX.flash(_fx, Color(1, 0.9, 0.5, 0.25), 0.3)
				FX.punch(chip, 0.25)
				FX.shake(_shake_root, 7.0, 0.3))
		return
	if _instant:
		return
	var pitch:= 0.85 + index * 0.1
	var is_bad:= chip.has_meta("mult") and float(chip.get_meta("mult")) < 0.99
	if chip.has_meta("value"):
		AudioDirector.play_cue("sfx.score_tick", 1.0)
		FX.burst(_fx, _center(chip), "sparkle", Color(0.5, 0.8, 1.0), 1.0)
	else:
		AudioDirector.play_cue("sfx.mult" if not is_bad else "sfx.streak_break", pitch)
		FX.burst(_fx, _center(chip), "stars" if not is_bad else "smoke", Color(1, 0.6, 0.5) if not is_bad else Color(0.6, 0.6, 0.7), 0.9)
		FX.shake(_shake_root, 3.0 + index, 0.18)
	var popup:= "=%s" % DL.fmt_int(int(round(_running_total)))
	FX.popup(_fx, popup, _center(chip) + Vector2(0, -70), Color("ffe38a"), 18, 40.0, 0.45)
	_total_label.text = DL.fmt_int(int(round(_running_total)))
	chips[chips.size() - 1].modulate.a = maxf(0.35, chips[chips.size() - 1].modulate.a)


func _step_stamp(shipped: bool) -> void :
	if _best_badge.get_meta("show", false):
		_best_badge.visible = true
	if _instant:
		_stamp.modulate.a = 1.0
		_stamp.scale = Vector2.ONE
		return
	_stamp.scale = Vector2(3.2, 3.2)
	_stamp.modulate.a = 0.0
	var tween:= _stamp.create_tween().set_parallel(true)
	tween.tween_property(_stamp, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(_stamp, "modulate:a", 1.0, 0.12)
	_stamp.get_tree().create_timer(0.22).timeout.connect( func() -> void :
		AudioDirector.play_cue("sfx.stamp")
		AudioDirector.play_cue("game.victory" if shipped else "game.defeat")
		FX.shake(_shake_root, 14.0, 0.4)
		FX.burst(_fx, _center(_stamp), "smoke", Color(0.95, 0.9, 0.85), 1.6)
		FX.ring(_fx, _center(_stamp), Color(1, 1, 1, 0.8), 170.0, 0.4)
		if shipped:
			FX.burst(_fx, _center(_stamp), "stars", Color(1, 0.85, 0.3), 1.2)
		if _best_badge.visible:
			_pop_in(_best_badge, 0.2))


func _step_critic(index: int) -> void :
	var cards: Array = _critic_row.get_meta("cards")
	var card: Control = cards[index]
	if _instant:
		card.modulate.a = 1.0
		card.scale = Vector2.ONE
		return
	card.modulate.a = 1.0
	card.scale = Vector2(0.0, 1.0)
	var tween:= card.create_tween()
	tween.tween_property(card, "scale", Vector2(1.08, 1.08), 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(card, "scale", Vector2.ONE, 0.1)
	var score:= int(card.get_meta("score"))
	AudioDirector.play_cue("sfx.critic", 0.8 + score * 0.05)
	var score_card:= card.get_node("ScoreCard") as Control
	FX.punch(score_card, 0.3)
	if score >= 8:
		FX.burst(_fx, _center(card) + Vector2(40, -30), "confetti", Color.WHITE, 0.6)
	elif score <= 3:
		FX.burst(_fx, _center(card) + Vector2(40, -30), "smoke", Color(0.7, 0.7, 0.8), 0.6)


func _step_review(shipped: bool) -> void :
	_pop_in(_review_card, 0.5)
	if not _unlock.text.is_empty():
		_pop_in(_unlock, 1.4)
	if _instant:
		_review_card.modulate.a = 1.0
		_unlock.modulate.a = 1.0
		return
	var hall:= bool(_result.get("hall_of_fame", false))
	if hall:
		AudioDirector.play_cue("sfx.cheer")
		for i: int in 3:
			FX.burst(_fx, Vector2(420 + i * 400, 0), "confetti", Color.WHITE, 1.6)
		FX.burst(_fx, _center(_review_card), "sparkle", Color(1, 0.85, 0.3), 1.6)
	elif shipped and int(_result.get("review_total", 0)) >= 20:
		AudioDirector.play_cue("sfx.cheer", 1.1)
		FX.burst(_fx, _center(_review_card), "stars", Color(1, 0.85, 0.3), 1.0)
	else:
		AudioDirector.play_cue("sfx.aww")
	if not _unlock.text.is_empty():
		AudioDirector.play_cue("sfx.tool")
		FX.burst(_fx, _center(_unlock), "sparkle", Color(0.5, 1, 0.8), 1.0)





func _build_standings(result: Dictionary) -> void :
	for child: Node in _standings.get_children():
		_standings.remove_child(child)
		child.queue_free()
	_standings.remove_meta("rows")
	var rows: Array = result.get("standings", [])
	_standings.visible = rows.size() > 1
	if rows.size() <= 1:
		return
	var panel:= Panel.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style:= DL.box(Color(0.1, 0.07, 0.2, 0.92), Color("c9a24a"), 14, 3, 0)
	style.shadow_color = Color(0, 0, 0, 0.55)
	style.shadow_size = 12
	panel.add_theme_stylebox_override("panel", style)
	panel.position = Vector2(0, 16)
	panel.size = Vector2(206, 34 + rows.size() * 38)
	_standings.add_child(panel)
	var ribbon:= ModalHost.pill(I18n.t("results.standings"), Color("a8431f"), 14)
	ribbon.position = Vector2(18, 0)
	ribbon.custom_minimum_size = Vector2(170, 28)
	ribbon.rotation = -0.03
	_standings.add_child(ribbon)
	var row_nodes: Array = []
	var shipped:= str(result.get("outcome", "")) == "shipped"
	for index: int in rows.size():
		var row: Dictionary = rows[index]
		var you:= str(row.id) == "you"
		var line:= Panel.new()
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var line_style:= DL.box(Color("f0b429") if you else Color(1, 1, 1, 0.07), Color("fff1a8") if you else Color(1, 1, 1, 0.12), 9, 2 if you else 1, 0)
		line.add_theme_stylebox_override("panel", line_style)
		line.position = Vector2(8, 38 + index * 38)
		line.size = Vector2(190, 34)
		line.pivot_offset = line.size * 0.5
		panel.add_child(line)
		var ink:= Color("3a2208") if you else Color("f3ecff")
		var place:= DL.label("%d." % (index + 1), 14, ink, "title")
		place.position = Vector2(8, 7)
		line.add_child(place)
		var avatar:= TextureRect.new()
		avatar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		avatar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		avatar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		avatar.position = Vector2(30, 3)
		avatar.size = Vector2(28, 28)
		var avatar_path:= "res://assets/art/rivals/%s.png" % str(row.id)
		if you:
			var prefix:= "dev" if str(result.get("archetype", "generalist")) == "generalist" else str(result.archetype)
			avatar_path = "res://assets/art/character/%s_happy.png" % prefix
		avatar.texture = _load_if_present(avatar_path)
		line.add_child(avatar)
		var who:= DL.label(I18n.t("results.you") if you else Loc.rival_name(str(row.id)), 12, ink, "bold")
		who.clip_text = true
		who.position = Vector2(62, 8)
		who.size = Vector2(70, 18)
		line.add_child(who)
		var score:= DL.label(DL.fmt_int(int(row.score)), 15, ink, "title")
		score.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		score.position = Vector2(118, 6)
		score.size = Vector2(64, 22)
		line.add_child(score)
		line.modulate.a = 0.0
		row_nodes.append(line)
	var beaten:= int(result.get("rivals_beaten", 0))
	var total:= int(result.get("rivals_total", rows.size() - 1))
	if shipped and beaten > 0:
		var burst:= ModalHost.pill(I18n.t("results.beat_rivals", {"n": beaten, "total": total}), Color("e0356e") if beaten >= total else Color("2f7df0"), 15)
		burst.name = "BeatBurst"
		burst.position = Vector2(60, panel.position.y + panel.size.y - 12)
		burst.custom_minimum_size = Vector2(150, 30)
		burst.rotation = -0.12
		burst.modulate.a = 0.0
		_standings.add_child(burst)
		_standings.set_meta("burst", burst)
	elif _standings.has_meta("burst"):
		_standings.remove_meta("burst")
	_standings.set_meta("rows", row_nodes)



func _build_team(result: Dictionary) -> void :
	for child: Node in _team.get_children():
		_team.remove_child(child)
		child.queue_free()
	var buddy: Dictionary = result.get("buddy", {}) if result.get("buddy", {}) is Dictionary else {}
	var id:= str(buddy.get("id", ""))
	_team.visible = id != ""
	if id == "":
		return
	var quit:= bool(buddy.get("quit", false))
	var ribbon:= Panel.new()
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var color:= Color("5b6275") if quit else Color("2f6fe0")
	var style:= DL.box(color, Color("fff1d6"), 10, 3, 0)
	style.shadow_color = Color(0, 0, 0, 0.5)
	style.shadow_size = 8
	ribbon.add_theme_stylebox_override("panel", style)
	ribbon.position = Vector2(20, 6)
	ribbon.size = Vector2(192, 56)
	ribbon.rotation = -0.04
	_team.add_child(ribbon)
	var face:= TextureRect.new()
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.texture = _load_if_present("res://assets/art/buddy/%s_%s.png" % [id, "grumpy" if quit else "happy"])
	face.position = Vector2(0, 0)
	face.size = Vector2(62, 62)
	face.modulate = Color(0.75, 0.75, 0.8) if quit else Color.WHITE
	_team.add_child(face)
	var text:= I18n.t("results.team_quit" if quit else "results.team", {"buddy": Loc.buddy_label(id), "morale": int(buddy.get("morale", 0))})
	var label:= DL.wrap(DL.label(text, 12, Color.WHITE, "bold"))
	label.add_theme_color_override("font_outline_color", color.darkened(0.6))
	label.add_theme_constant_override("outline_size", 4)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.position = Vector2(48, 2)
	label.size = Vector2(136, 52)
	ribbon.add_child(label)
	_team.modulate.a = 0.0


func _step_standings() -> void :
	var rows: Array = _standings.get_meta("rows", [])
	var burst: Control = _standings.get_meta("burst") if _standings.has_meta("burst") else null
	if _instant:
		for line: Control in rows:
			line.modulate.a = 1.0
		if burst != null:
			burst.modulate.a = 1.0
		return
	FX.punch(_standings, 0.08)
	for index: int in rows.size():
		var line: Control = rows[index]
		var tween:= line.create_tween()
		tween.tween_interval(index * 0.07)
		tween.tween_property(line, "modulate:a", 1.0, 0.12)
	AudioDirector.play_cue("sfx.deal", 1.1)
	if burst != null:
		burst.get_tree().create_timer(0.35).timeout.connect( func() -> void :
			_pop_in(burst, 2.2)
			AudioDirector.play_cue("sfx.mult", 1.2)
			FX.burst(_fx, _center(burst), "stars", Color(1, 0.85, 0.3), 1.0)
			FX.burst(_fx, _center(burst), "confetti", Color.WHITE, 0.6))


func _step_team() -> void :
	_pop_in(_team, 0.3)
	if not _instant:
		FX.burst(_fx, _center(_team), "sparkle", Color(0.6, 0.8, 1.0), 0.6)


func _apply_segment_art() -> void :

	if _bezel.texture == null:
		_bezel.texture = DL.tex(CRT_BEZEL_PATH)
	var stamp_art:= _stamp.get_node_or_null("Art") as TextureRect
	if stamp_art != null and stamp_art.texture == null:
		stamp_art.texture = DL.tex(STAMP_PATH)
	if _bg.texture == null:
		_bg.texture = _load_if_present(STAGE_PATH)
	if _sign.texture == null:
		var sign_path:= "res://assets/art/ui/sign_jam_review_zh.png" if Loc.is_zh() else "res://assets/art/ui/sign_jam_review.png"
		_sign.texture = _load_if_present(sign_path)


func _load_if_present(path: String) -> Texture2D:
	return load(path) as Texture2D if ResourceLoader.exists(path) else null



func is_busy() -> bool:
	return visible and _running
