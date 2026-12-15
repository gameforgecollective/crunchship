class_name TitleScreen
extends Control




signal start_requested(archetype: String)
signal how_to_requested
signal hall_requested
signal licenses_requested
signal language_requested

const BG:= preload("res://assets/art/scene/title_bg.jpg")
const LOGO_PATH:= "res://assets/art/ui/logo_devloop.png"
const CARD:= Vector2(116, 132)

var selected:= "generalist"
var reduced_motion:= false
var _cards: Dictionary = {}
var _stats_label: Label
var _start_button: Button
var _start_art: Control
var _desc_label: Label
var _logo: Control
var _fx: Control
var _motes: CPUParticles2D
var _t:= 0.0
var _rocket_timer:= 2.5

var rules_tier:= 0
var _rules_panel: Control
var _tier_label: Label
var _mult_chip: PanelContainer
var _mult_label: Label
var _rule_line: Label
var _badges: Array = []
var _tier_prev: Button
var _tier_next: Button
const RULE_DIR:= "res://assets/art/rules/"


func _ready() -> void :
	DL.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg:= TextureRect.new()
	bg.name = "KeyArt"
	bg.texture = BG
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DL.full_rect(bg)
	add_child(bg)
	var vignette:= TextureRect.new()
	var grad:= GradientTexture2D.new()
	grad.fill = GradientTexture2D.FILL_LINEAR
	grad.fill_from = Vector2(0.35, 0.5)
	grad.fill_to = Vector2(1.0, 0.5)
	var ramp:= Gradient.new()
	ramp.set_color(0, Color(0.05, 0.04, 0.12, 0.0))
	ramp.set_color(1, Color(0.05, 0.04, 0.12, 0.55))
	grad.gradient = ramp
	vignette.texture = grad
	vignette.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DL.full_rect(vignette)
	add_child(vignette)
	_fx = Control.new()
	_fx.name = "TitleFx"
	_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DL.full_rect(_fx)
	add_child(_fx)
	_build_motes()
	_build_logo()
	_build_picker()
	_build_rules()
	_build_buttons()


func _build_motes() -> void :
	_motes = CPUParticles2D.new()
	_motes.texture = FX.tex("light_01")
	_motes.amount = 26
	_motes.lifetime = 7.0
	_motes.preprocess = 7.0
	_motes.position = Vector2(640, 740)
	_motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_motes.emission_rect_extents = Vector2(660, 10)
	_motes.direction = Vector2(0, -1)
	_motes.spread = 20.0
	_motes.gravity = Vector2(0, -6)
	_motes.initial_velocity_min = 18.0
	_motes.initial_velocity_max = 42.0
	_motes.scale_amount_min = 0.03
	_motes.scale_amount_max = 0.09
	_motes.color = Color(1.0, 0.8, 0.45, 0.55)
	var add:= CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_motes.material = add
	_fx.add_child(_motes)


func _build_logo() -> void :
	var holder:= Control.new()
	holder.name = "Logo"
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.position = Vector2(795, 2)
	holder.size = Vector2(330, 238)
	holder.pivot_offset = Vector2(165, 210)
	add_child(holder)
	_logo = holder
	var glow:= TextureRect.new()
	glow.texture = FX.tex("flare_01")
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var add:= CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = add
	glow.modulate = Color(1, 0.6, 0.3, 0.28)
	glow.position = Vector2(-50, -34)
	glow.size = Vector2(430, 306)
	holder.add_child(glow)
	var logo:= DL.label("CRUNCH\n&\nSHIP", 48, Color("fff1d6"), "title")
	logo.add_theme_color_override("font_outline_color", Color("2a1446"))
	logo.add_theme_constant_override("outline_size", 16)
	logo.add_theme_color_override("font_shadow_color", Color("ff8a2e"))
	logo.add_theme_constant_override("shadow_offset_x", 5)
	logo.add_theme_constant_override("shadow_offset_y", 6)
	logo.add_theme_constant_override("shadow_outline_size", 4)
	logo.add_theme_constant_override("line_spacing", 0)
	logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	logo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	logo.size = holder.size
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(logo)
	var tagline:= DL.label(I18n.t("title.tagline"), 20, Color("fff1d6"), "title")
	tagline.add_theme_color_override("font_outline_color", Color("2a1446"))
	tagline.add_theme_constant_override("outline_size", 9)
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tagline.position = Vector2(700, 236)
	tagline.size = Vector2(520, 28)
	tagline.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tagline)


func _build_picker() -> void :
	var start_x:= 960.0 - (CARD.x * 4 + 12 * 3) * 0.5
	for index: int in DevContent.ARCHETYPE_ORDER.size():
		var archetype: String = DevContent.ARCHETYPE_ORDER[index]
		var card:= Button.new()
		card.name = "Archetype_" + archetype
		card.flat = true
		card.focus_mode = Control.FOCUS_ALL
		card.toggle_mode = true
		card.position = Vector2(start_x + index * (CARD.x + 12), 268)
		card.size = CARD
		card.pivot_offset = CARD * 0.5
		for style: String in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
			card.add_theme_stylebox_override(style, StyleBoxEmpty.new())
		add_child(card)
		var frame:= Panel.new()
		frame.name = "Frame"
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.size = CARD
		card.add_child(frame)
		var clip:= Control.new()
		clip.clip_contents = true
		clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip.position = Vector2(5, 5)
		clip.size = CARD - Vector2(10, 34)
		card.add_child(clip)
		var prefix:= "dev" if archetype == "generalist" else archetype
		var portrait:= TextureRect.new()
		portrait.name = "Portrait"
		portrait.texture = load("res://assets/art/character/%s_happy.png" % prefix) as Texture2D
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
		portrait.position = Vector2(-14, -2)
		portrait.size = Vector2(clip.size.x + 28, clip.size.x + 28)
		clip.add_child(portrait)
		var lock:= ColorRect.new()
		lock.name = "Lock"
		lock.color = Color(0.05, 0.06, 0.16, 0.62)
		lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lock.size = clip.size
		clip.add_child(lock)
		var lock_label:= DL.label(I18n.t("title.locked"), 12, Color.WHITE, "title")
		lock_label.add_theme_color_override("font_outline_color", Color("1a1030"))
		lock_label.add_theme_constant_override("outline_size", 5)
		lock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lock_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lock_label.size = clip.size
		lock.add_child(lock_label)
		var name_label:= DL.label(Loc.archetype_name(archetype), 15, Color.WHITE, "title")
		name_label.name = "Name"
		name_label.add_theme_color_override("font_outline_color", Color("1a1030"))
		name_label.add_theme_constant_override("outline_size", 5)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.position = Vector2(0, CARD.y - 30)
		name_label.size = Vector2(CARD.x, 26)
		card.add_child(name_label)
		card.pressed.connect(_select.bind(archetype))
		card.mouse_entered.connect(_hover_card.bind(card, true))
		card.mouse_exited.connect(_hover_card.bind(card, false))
		card.focus_entered.connect(_hover_card.bind(card, true))
		card.focus_exited.connect(_hover_card.bind(card, false))
		AudioDirector.register_button(card)
		_cards[archetype] = card
	_desc_label = DL.label("", 14, Color("f3e9ff"), "bold")
	_desc_label.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.18, 0.95))
	_desc_label.add_theme_constant_override("outline_size", 5)
	_desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_label.position = Vector2(660, 404)
	_desc_label.size = Vector2(600, 22)
	_desc_label.size = Vector2(540, 22)
	_desc_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_desc_label)


func _glossy_button(text: String, pos: Vector2, button_size: Vector2, tint: Color, font_size: int, text_color: Color, outline: Color) -> Button:
	var button:= Button.new()
	button.flat = true
	button.focus_mode = Control.FOCUS_ALL
	button.position = pos
	button.size = button_size
	button.pivot_offset = button_size * 0.5
	for style: String in ["normal", "hover", "pressed", "disabled"]:
		button.add_theme_stylebox_override(style, StyleBoxEmpty.new())
	button.add_theme_stylebox_override("focus", DL.box(Color.TRANSPARENT, Color(1, 1, 1, 0.8), int(button_size.y * 0.5), 3, 0))
	add_child(button)
	var art:= TextureRect.new()
	art.name = "Art"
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
	button.mouse_entered.connect(_hover_button.bind(button, true))
	button.mouse_exited.connect(_hover_button.bind(button, false))
	button.button_down.connect( func() -> void :
		if not reduced_motion:
			FX.squash(button))
	return button


func _build_buttons() -> void :
	_start_button = _glossy_button(I18n.t("title.start"), Vector2(722, 584), Vector2(476, 68), Color("ff9a2e"), 34, Color("fff4dc"), Color("7a2a00"))
	_start_button.name = "StartButton"
	_start_button.pressed.connect( func() -> void :
		AudioDirector.play_cue("sfx.launch")
		if not reduced_motion:
			FX.burst(_fx, _start_button.get_global_rect().get_center(), "confetti", Color.WHITE, 1.2)
			FX.burst(_fx, _start_button.get_global_rect().get_center(), "sparkle", Color(1, 0.85, 0.4), 1.0)
		SaveStore.set_last_rules(rules_tier)
		start_requested.emit(selected))
	AudioDirector.register_button(_start_button)
	_start_art = _start_button.get_node("Art")
	var how:= _glossy_button(I18n.t("title.how_to"), Vector2(740, 656), Vector2(212, 42), Color("3b5bd6"), 16, Color.WHITE, Color("141c52"))
	how.name = "HowToButton"
	how.pressed.connect( func() -> void : how_to_requested.emit())
	AudioDirector.register_button(how)
	var hall:= _glossy_button(I18n.t("title.hall"), Vector2(968, 656), Vector2(212, 42), Color("3b5bd6"), 16, Color.WHITE, Color("141c52"))
	hall.name = "HallButton"
	hall.pressed.connect( func() -> void : hall_requested.emit())
	AudioDirector.register_button(hall)
	_stats_label = DL.label("", 12, Color(1, 1, 1, 0.78), "bold")
	_stats_label.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.12, 0.9))
	_stats_label.add_theme_constant_override("outline_size", 4)
	_stats_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stats_label.position = Vector2(690, 701)
	_stats_label.size = Vector2(540, 18)
	_stats_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stats_label)
	var licenses:= DL.button(I18n.t("title.licenses"), "ghost", 11)
	licenses.name = "OpenSourceLicensesButton"
	DL.place(licenses, Vector2(14, 686), Vector2(170, 26))
	licenses.pressed.connect( func() -> void : licenses_requested.emit())
	add_child(licenses)

	var language:= _glossy_button(I18n.t("title.language"), Vector2(1136, 18), Vector2(128, 42), Color("2a8f7a"), 16, Color.WHITE, Color("0c3a31"))
	language.name = "LanguageButton"
	language.tooltip_text = I18n.t("title.language_tooltip")
	language.pressed.connect( func() -> void : language_requested.emit())
	AudioDirector.register_button(language)


func refresh() -> void :
	var unlocked:= SaveStore.unlocked_archetypes()
	if selected not in unlocked:
		selected = SaveStore.get_last_archetype()
	for archetype: String in _cards:
		var card: Button = _cards[archetype]
		var is_unlocked:= archetype in unlocked
		var is_selected:= archetype == selected
		card.disabled = not is_unlocked
		card.button_pressed = is_selected
		card.tooltip_text = Loc.archetype_desc(archetype) if is_unlocked else I18n.t("title.unlock", {"how": Loc.archetype_unlock(archetype)})
		var frame:= card.get_node("Frame") as Panel
		var style:= DL.box(Color("22306e") if not is_selected else Color("3a2a10"), 
			Color("ffc94a") if is_selected else Color("8fa6ff", 0.8), 14, 4 if is_selected else 2, 0)
		if is_selected:
			style.shadow_color = Color(1, 0.75, 0.2, 0.6)
			style.shadow_size = 14
		frame.add_theme_stylebox_override("panel", style)
		(card.find_child("Lock", true, false) as CanvasItem).visible = not is_unlocked
		var portrait:= card.find_child("Portrait", true, false) as CanvasItem
		portrait.modulate = Color.WHITE if is_unlocked else Color(0.55, 0.6, 0.8)
		(card.get_node("Name") as Label).add_theme_color_override("font_color", Color("ffe08a") if is_selected else Color.WHITE)
	_desc_label.text = I18n.t("title.archetype_line", {"name": Loc.archetype_name(selected), "desc": Loc.archetype_desc(selected)})
	rules_tier = clampi(rules_tier if _rules_panel.has_meta("touched") else SaveStore.get_last_rules(), 0, SaveStore.rules_unlocked())
	_refresh_rules(false)
	var best:= int(SaveStore.get_stat("best_score"))
	var rank:= str(SaveStore.get_stat("best_rank"))
	if int(SaveStore.get_stat("runs")) == 0:
		_stats_label.text = I18n.t("title.first_jam")
	else:
		_stats_label.text = I18n.t("title.stats", {"best": DL.fmt_int(best), 
			"rank": I18n.t("title.stats_rank", {"rank": rank}) if not rank.is_empty() else "", 
			"ships": int(SaveStore.get_stat("ships")), "runs": int(SaveStore.get_stat("runs"))})




func _build_rules() -> void :
	_rules_panel = Panel.new()
	_rules_panel.name = "JamRules"
	_rules_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style:= DL.box(Color(0.1, 0.09, 0.28, 0.9), Color("8fa6ff"), 18, 3, 0)
	style.shadow_color = Color(0.1, 0.05, 0.3, 0.6)
	style.shadow_size = 14
	_rules_panel.add_theme_stylebox_override("panel", style)
	_rules_panel.position = Vector2(662, 432)
	_rules_panel.size = Vector2(596, 144)
	add_child(_rules_panel)
	var head:= DL.outlined(I18n.t("title.rules"), 22, Color("fff1d6"), "title", Color("2a1446"))
	head.position = Vector2(18, 6)
	_rules_panel.add_child(head)
	var stepper:= Panel.new()
	stepper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stepper.add_theme_stylebox_override("panel", DL.box(Color(0.05, 0.05, 0.18, 0.85), Color("6f86e8"), 16, 2, 0))
	stepper.position = Vector2(222, 8)
	stepper.size = Vector2(170, 32)
	_rules_panel.add_child(stepper)
	_tier_prev = _step_button("<", Vector2(4, 1))
	_tier_prev.name = "TierPrev"
	_tier_prev.pressed.connect( func() -> void : _set_tier(rules_tier - 1))
	stepper.add_child(_tier_prev)
	_tier_next = _step_button(">", Vector2(136, 1))
	_tier_next.name = "TierNext"
	_tier_next.pressed.connect( func() -> void : _set_tier(rules_tier + 1))
	stepper.add_child(_tier_next)
	_tier_label = DL.label("", 16, Color.WHITE, "title")
	_tier_label.name = "TierLabel"
	_tier_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tier_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tier_label.position = Vector2(34, 0)
	_tier_label.size = Vector2(102, 32)
	stepper.add_child(_tier_label)
	_mult_chip = PanelContainer.new()
	_mult_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var chip_style:= DL.box(Color("f0b429"), Color("fff1a8"), 14, 2, 0)
	chip_style.content_margin_left = 12
	chip_style.content_margin_right = 12
	chip_style.content_margin_top = 3
	chip_style.content_margin_bottom = 3
	chip_style.shadow_color = Color(1, 0.75, 0.2, 0.5)
	chip_style.shadow_size = 8
	_mult_chip.add_theme_stylebox_override("panel", chip_style)
	_rules_panel.add_child(_mult_chip)
	_mult_label = DL.outlined("", 15, Color("fff8e0"), "title", Color("7a4a00"))
	_mult_label.name = "RulesMult"
	_mult_chip.add_child(_mult_label)
	for index: int in DevContent.RULES.size():
		var rule_id: String = DevContent.RULES[index]
		var badge:= Button.new()
		badge.name = "Rule_" + rule_id
		badge.flat = true
		badge.focus_mode = Control.FOCUS_NONE
		badge.position = Vector2(14 + index * 115, 44)
		badge.size = Vector2(108, 76)
		badge.pivot_offset = Vector2(54, 30)
		for state: String in ["normal", "hover", "pressed", "disabled", "focus"]:
			badge.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		var glow:= TextureRect.new()
		glow.name = "Glow"
		glow.texture = FX.tex("flare_01")
		glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var add:= CanvasItemMaterial.new()
		add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		glow.material = add
		glow.position = Vector2(14, -16)
		glow.size = Vector2(80, 80)
		glow.modulate = Color(1, 0.8, 0.35, 0.0)
		badge.add_child(glow)
		var icon:= TextureRect.new()
		icon.name = "Icon"
		icon.texture = DL.tex(RULE_DIR + str(DevContent.RULE_ICONS[rule_id]) + ".png")
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.position = Vector2(26, -2)
		icon.size = Vector2(56, 56)
		icon.pivot_offset = Vector2(28, 28)
		badge.add_child(icon)
		var name_pill:= PanelContainer.new()
		name_pill.name = "Pill"
		name_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.add_child(name_pill)
		var name_label:= DL.label(Loc.rule_name(rule_id), 11, Color.WHITE, "title")
		name_label.name = "Name"
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.clip_text = true
		name_label.custom_minimum_size = Vector2(92, 0)
		name_pill.add_child(name_label)
		name_pill.position = Vector2(4, 54)
		var lock:= DL.outlined(I18n.t("title.locked"), 10, Color("dfe4ff"), "title", Color("141030"))
		lock.name = "Lock"
		lock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lock.position = Vector2(0, 36)
		lock.size = Vector2(108, 16)
		badge.add_child(lock)
		badge.pressed.connect(_on_badge.bind(index))
		badge.mouse_entered.connect( func() -> void :
			_rule_line.text = _rule_text(index)
			if not reduced_motion:
				FX.punch(icon, 0.1))
		badge.mouse_exited.connect( func() -> void : _refresh_rules(false))
		AudioDirector.register_button(badge)
		_rules_panel.add_child(badge)
		_badges.append(badge)
	_rule_line = DL.label("", 12, Color("d8dcff"), "bold")
	_rule_line.name = "RuleLine"
	_rule_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rule_line.clip_text = true
	_rule_line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_rule_line.position = Vector2(12, 122)
	_rule_line.size = Vector2(572, 18)
	_rules_panel.add_child(_rule_line)


func _step_button(text: String, pos: Vector2) -> Button:
	var button:= Button.new()
	button.text = text
	button.flat = true
	button.focus_mode = Control.FOCUS_ALL
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	var font: Font = DL.font(DL.FONT_TITLE)
	if font != null:
		button.add_theme_font_override("font", font)
	button.add_theme_font_size_override("font_size", 20)
	for state: String in ["normal", "hover", "pressed", "disabled"]:
		var box:= StyleBoxEmpty.new()
		button.add_theme_stylebox_override(state, box)
	button.add_theme_stylebox_override("focus", DL.box(Color.TRANSPARENT, Color(1, 0.85, 0.3, 0.9), 14, 2, 0))
	button.position = pos
	button.size = Vector2(30, 30)
	button.custom_minimum_size = Vector2(30, 30)
	button.add_theme_color_override("font_color", Color("ffd66b"))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.2))
	AudioDirector.register_button(button)
	return button


func _rule_text(index: int) -> String:
	var rule_id: String = DevContent.RULES[index]
	if index + 1 > SaveStore.rules_unlocked():
		return I18n.t("title.rule_locked", {"rule": Loc.rule_name(rule_id), "tier": index})
	return "%s: %s" % [Loc.rule_name(rule_id), Loc.rule_desc(rule_id)]


var _grey: ShaderMaterial
func _grey_material() -> ShaderMaterial:
	if _grey == null:
		var shader:= Shader.new()
		shader.code = "shader_type canvas_item;\nvoid fragment() {\n\tvec4 c = texture(TEXTURE, UV) * COLOR;\n\tfloat g = dot(c.rgb, vec3(0.3, 0.59, 0.11));\n\tCOLOR = vec4(vec3(g), c.a);\n}\n"
		_grey = ShaderMaterial.new()
		_grey.shader = shader
	return _grey


func _on_badge(index: int) -> void :
	var tier:= index + 1
	if tier > SaveStore.rules_unlocked():
		AudioDirector.play_cue("ui.error")
		if not reduced_motion:
			FX.shake(_badges[index], 4.0, 0.2)
		return

	_set_tier(index if tier == rules_tier else tier)


func _set_tier(tier: int) -> void :
	var value:= clampi(tier, 0, SaveStore.rules_unlocked())
	if value == rules_tier:
		if tier != value:
			AudioDirector.play_cue("ui.error")
		return
	var rising:= value > rules_tier
	rules_tier = value
	_rules_panel.set_meta("touched", true)
	SaveStore.set_last_rules(rules_tier)
	AudioDirector.play_cue("sfx.pick", 0.9 + rules_tier * 0.08)
	_refresh_rules(true)
	if rising and not reduced_motion and rules_tier > 0:
		var badge: Control = _badges[rules_tier - 1]
		FX.burst(_fx, badge.get_global_rect().get_center() + Vector2(0, -8), "sparkle", Color(1, 0.85, 0.4), 0.8)
		FX.ring(_fx, badge.get_global_rect().get_center() + Vector2(0, -8), Color(1, 0.85, 0.4, 0.9), 50.0)


func _refresh_rules(animate: bool) -> void :
	var unlocked:= SaveStore.rules_unlocked()
	_tier_label.text = I18n.t("title.tier", {"n": rules_tier}) if rules_tier > 0 else I18n.t("title.tier_classic")
	_mult_label.text = I18n.t("title.rules_mult", {"mult": "%.2f" % DevContent.rules_mult(rules_tier)})
	_mult_chip.reset_size()
	_mult_chip.position = Vector2(_rules_panel.size.x - _mult_chip.size.x - 14, 9)
	_mult_chip.modulate = Color.WHITE if rules_tier > 0 else Color(1, 1, 1, 0.45)
	if animate and not reduced_motion:
		FX.punch(_mult_chip, 0.2)
	_tier_prev.disabled = rules_tier <= 0
	_tier_next.disabled = rules_tier >= unlocked
	for index: int in _badges.size():
		var badge: Button = _badges[index]
		var tier:= index + 1
		var lit:= tier <= rules_tier
		var open:= tier <= unlocked
		var icon:= badge.get_node("Icon") as CanvasItem
		icon.modulate = Color.WHITE if lit else (Color(0.7, 0.72, 0.86, 0.85) if open else Color(0.5, 0.5, 0.62, 0.75))
		(icon as TextureRect).material = null if open else _grey_material()
		(badge.get_node("Lock") as CanvasItem).visible = not open
		badge.tooltip_text = _rule_text(index)
		var pill:= badge.get_node("Pill") as PanelContainer
		var pill_style:= DL.box(Color("2f6fe0") if lit else Color(0.2, 0.22, 0.4, 0.9), Color("bcd0ff") if lit else Color(1, 1, 1, 0.15), 10, 2, 0)
		pill_style.content_margin_left = 4
		pill_style.content_margin_right = 4
		pill.add_theme_stylebox_override("panel", pill_style)
		(pill.get_node("Name") as Label).add_theme_color_override("font_color", Color.WHITE if lit else Color(1, 1, 1, 0.55))
		var glow:= badge.get_node("Glow") as CanvasItem
		glow.modulate.a = 0.55 if lit else 0.0
		if animate and lit and tier == rules_tier and not reduced_motion:
			FX.punch(icon, 0.3)
	if rules_tier == 0:
		_rule_line.text = I18n.t("title.rules_none")
	else:
		var names: Array = []
		for rule_id: String in DevContent.rules_for_tier(rules_tier):
			names.append(Loc.rule_name(rule_id))
		_rule_line.text = I18n.t("title.rules_active", {"list": I18n.t("hud.list_sep").join(names)})


func _unhandled_key_input(event: InputEvent) -> void :
	if not visible or not event is InputEventKey or not event.pressed or event.echo:
		return
	var focus:= get_viewport().gui_get_focus_owner()
	if focus != _tier_prev and focus != _tier_next:
		return
	var key:= (event as InputEventKey).keycode
	if key == KEY_LEFT:
		_set_tier(rules_tier - 1)
		get_viewport().set_input_as_handled()
	elif key == KEY_RIGHT:
		_set_tier(rules_tier + 1)
		get_viewport().set_input_as_handled()


func focus_start() -> void :
	_start_button.grab_focus()


func _select(archetype: String) -> void :
	if SaveStore.is_unlocked(archetype):
		if archetype != selected and not reduced_motion:
			var card: Button = _cards[archetype]
			FX.burst(_fx, card.get_global_rect().get_center(), "stars", Color(1, 0.9, 0.5), 0.8)
			FX.punch(card, 0.14)
			AudioDirector.play_cue("sfx.pick", 1.1)
		selected = archetype
		SaveStore.set_last_archetype(archetype)
	else:
		AudioDirector.play_cue("ui.error")
		if not reduced_motion:
			FX.shake(_cards[archetype], 5.0, 0.25)
	refresh()


func _hover_card(card: Button, entered: bool) -> void :
	if reduced_motion:
		return
	var tween:= card.create_tween()
	tween.tween_property(card, "scale", Vector2(1.07, 1.07) if entered else Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if entered:
		AudioDirector.play_cue("ui.hover", randf_range(0.95, 1.1))


func _hover_button(button: Button, entered: bool) -> void :
	if reduced_motion:
		return
	var tween:= button.create_tween()
	tween.tween_property(button, "scale", Vector2(1.05, 1.05) if entered else Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if entered:
		AudioDirector.play_cue("ui.hover", randf_range(0.95, 1.1))
		FX.burst(_fx, button.get_global_rect().get_center() + Vector2(button.size.x * 0.4, - button.size.y * 0.3), "stars", Color(1, 0.95, 0.7), 0.35)


func _launch_rocket() -> void :
	var rocket:= TextureRect.new()
	rocket.texture = load("res://assets/art/ui/rocket.png") as Texture2D
	rocket.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rocket.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rocket.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rocket.size = Vector2(46, 46)
	rocket.pivot_offset = Vector2(23, 23)
	rocket.rotation = 0.6
	var from:= Vector2(randf_range(420, 560), 330)
	var to:= from + Vector2(randf_range(160, 260), -420)
	rocket.position = from
	_fx.add_child(rocket)
	var trail:= CPUParticles2D.new()
	trail.texture = FX.tex("flame_03")
	trail.amount = 24
	trail.lifetime = 0.5
	trail.position = Vector2(23, 40)
	trail.local_coords = false
	trail.direction = Vector2(0, 1)
	trail.spread = 14.0
	trail.initial_velocity_min = 40.0
	trail.initial_velocity_max = 80.0
	trail.scale_amount_min = 0.05
	trail.scale_amount_max = 0.1
	trail.color = Color(1, 0.6, 0.2, 0.8)
	var add:= CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	trail.material = add
	rocket.add_child(trail)
	var tween:= rocket.create_tween()
	tween.tween_property(rocket, "position", to, 2.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(rocket.queue_free)


func _pulse_badges() -> void :
	if reduced_motion or _badges.is_empty():
		return
	var t:= Time.get_ticks_msec() / 1000.0
	for index: int in mini(rules_tier, _badges.size()):
		var glow:= (_badges[index] as Control).get_node("Glow") as CanvasItem
		glow.modulate.a = 0.4 + 0.25 * sin(t * 2.4 + index * 0.8)


func _process(delta: float) -> void :
	_pulse_badges()
	if not visible:
		return
	_motes.emitting = not reduced_motion
	if reduced_motion:
		return
	_t += delta
	if _logo != null:
		_logo.position.y = 14.0 + sin(_t * 1.6) * 5.0
		_logo.rotation = sin(_t * 0.9) * 0.015
	if _start_art != null:
		var pulse:= 0.5 + 0.5 * sin(_t * 3.2)
		_start_art.modulate = Color("ff9a2e").lerp(Color("ffb84d"), pulse)
	_rocket_timer -= delta
	if _rocket_timer <= 0.0:
		_rocket_timer = randf_range(6.0, 9.0)
		_launch_rocket()
	if randf() < delta * 1.4:
		var spot:= Vector2(randf_range(40, 1240), randf_range(4, 70))
		FX.glow(_fx, spot, Color(1, 0.8, 0.4, 0.5), 40.0, 0.6)
