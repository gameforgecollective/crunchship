class_name ModalHost
extends Control



signal picked(kind: String, index: int)

const TOOL_ICON_DIR:= "res://assets/art/icons/"
const EVENT_DIR:= "res://assets/art/events/"

var kind:= ""
var reduced_motion:= false
var fx_layer: Control
var _dim: ColorRect
var _center: CenterContainer
var _panel: Control
var _hotkeys: Array = []


func _ready() -> void :
	DL.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	_dim = ColorRect.new()
	_dim.color = Color(0.03, 0.035, 0.06, 0.72)
	DL.full_rect(_dim)
	add_child(_dim)
	_center = CenterContainer.new()
	DL.full_rect(_center)
	_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_center)
	visible = false


func is_open() -> bool:
	return visible


func close() -> void :
	kind = ""
	_hotkeys = []
	if _panel != null:
		_panel.queue_free()
		_panel = null
	_stage = null
	_stage_cards = []
	_picking = false
	_dim.modulate.a = 1.0
	visible = false


func _open(new_kind: String, width: float) -> VBoxContainer:
	close()
	kind = new_kind
	_dim.color = Color(0.03, 0.035, 0.06, 0.72)
	_panel = DL.panel(Color(0.09, 0.105, 0.155, 0.98), Color("3a4666"), 20, 26)
	_panel.custom_minimum_size = Vector2(width, 0)
	_center.add_child(_panel)
	var content:= DL.vbox(14)
	_panel.add_child(content)
	visible = true
	if not reduced_motion:
		_panel.modulate.a = 0.0
		_panel.pivot_offset = Vector2(width * 0.5, 200)
		_panel.scale = Vector2(0.96, 0.96)
		var tween:= create_tween().set_parallel(true)
		tween.tween_property(_panel, "modulate:a", 1.0, 0.16)
		tween.tween_property(_panel, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return content


func _header(content: VBoxContainer, eyebrow: String, title: String, subtitle: String = "") -> void :
	content.add_child(DL.label(eyebrow, 13, DL.ORANGE, "bold"))
	content.add_child(DL.label(title, 30, DL.TEXT, "heading"))
	if not subtitle.is_empty():
		content.add_child(DL.wrap(DL.label(subtitle, 15, DL.MUTED)))


func _emit_later(pick_kind: String, index: int) -> void :
	picked.emit(pick_kind, index)


func _unhandled_key_input(event: InputEvent) -> void :
	if not visible or not event is InputEventKey or not event.pressed or event.echo:
		return
	var key:= (event as InputEventKey).physical_keycode
	var number:= -1
	if key >= KEY_1 and key <= KEY_9:
		number = key - KEY_1
	if number >= 0 and number < _hotkeys.size():
		var button: Button = _hotkeys[number]
		if is_instance_valid(button) and not button.disabled:
			get_viewport().set_input_as_handled()
			button.emit_signal("pressed")





const CARD_SIZE:= Vector2(230, 352)
const BOARD_TARGET:= Vector2(1120, 300)
const GEAR_TARGET:= Vector2(150, 390)
var _stage: Control
var _stage_cards: Array = []
var _picking:= false


static func pill(text: String, color: Color, font_size: int = 11) -> PanelContainer:
	var chip:= PanelContainer.new()
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style:= DL.box(color, color.darkened(0.35), 10, 2, 0)
	style.content_margin_left = 9
	style.content_margin_right = 9
	style.content_margin_top = 2
	style.content_margin_bottom = 2
	chip.add_theme_stylebox_override("panel", style)
	var label:= DL.label(text, font_size, Color.WHITE, "title")
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_outline_color", color.darkened(0.5))
	label.add_theme_constant_override("outline_size", 3)
	chip.add_child(label)
	return chip


func _open_stage(new_kind: String, headline: String, subline: String) -> Control:
	close()
	kind = new_kind
	_picking = false
	_stage_cards = []
	_stage = Control.new()
	_stage.name = "Stage"
	DL.full_rect(_stage)
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)
	_panel = _stage
	visible = true
	_dim.color = Color(0.03, 0.035, 0.07, 0.84)
	var glow:= TextureRect.new()
	glow.texture = FX.tex("flare_01")
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var add:= CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = add
	glow.modulate = Color(1, 0.7, 0.35, 0.35)
	glow.position = Vector2(240, 60)
	glow.size = Vector2(800, 640)
	_stage.add_child(glow)
	var title:= DL.label(headline, 44, Color("fff4d6"), "title")
	title.add_theme_color_override("font_outline_color", Color("3a1a5c"))
	title.add_theme_constant_override("outline_size", 14)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(0, 26)
	title.size = Vector2(1280, 60)
	title.pivot_offset = Vector2(640, 30)
	_stage.add_child(title)
	var sub:= DL.label(subline, 15, Color("e8def5"), "bold")
	sub.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.2, 0.9))
	sub.add_theme_constant_override("outline_size", 5)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.position = Vector2(140, 90)
	sub.size = Vector2(1000, 24)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_stage.add_child(sub)
	if not reduced_motion:
		title.scale = Vector2(0.6, 0.6)
		title.modulate.a = 0.0
		var tween:= title.create_tween().set_parallel(true)
		tween.tween_property(title, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(title, "modulate:a", 1.0, 0.2)
		_dim.modulate.a = 0.0
		var dim_tween:= _dim.create_tween()
		dim_tween.tween_property(_dim, "modulate:a", 1.0, 0.2)
	return _stage


func _card_slots(count: int) -> Array:
	var gap:= 34.0
	var total:= count * CARD_SIZE.x + (count - 1) * gap
	var start:= (1280.0 - total) * 0.5
	var slots: Array = []
	for i: int in count:
		var center_offset:= float(i) - (count - 1) * 0.5
		slots.append({"pos": Vector2(start + i * (CARD_SIZE.x + gap), 150.0 + absf(center_offset) * 18.0), 
			"rot": center_offset * 0.07})
	return slots


func _stage_card(index: int, slot: Dictionary, accent: Color, holo: bool) -> Button:
	var card:= Button.new()
	card.name = "StageCard%d" % index
	card.flat = true
	card.focus_mode = Control.FOCUS_ALL
	card.size = CARD_SIZE
	card.custom_minimum_size = CARD_SIZE
	card.pivot_offset = CARD_SIZE * 0.5
	for style: String in ["normal", "hover", "pressed", "disabled"]:
		card.add_theme_stylebox_override(style, StyleBoxEmpty.new())
	card.add_theme_stylebox_override("focus", DL.box(Color.TRANSPARENT, Color(1, 0.85, 0.3, 0.9), 16, 3, 0))
	card.position = slot.pos
	card.rotation = float(slot.rot)
	card.set_meta("slot", slot)
	_stage.add_child(card)
	if holo:
		var aura:= Panel.new()
		aura.name = "Aura"
		aura.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var aura_style:= DL.box(Color(1, 0.85, 0.35, 0.9), Color(1, 0.95, 0.6), 18, 3, 0)
		aura_style.shadow_color = Color(1, 0.75, 0.2, 0.75)
		aura_style.shadow_size = 26
		aura.add_theme_stylebox_override("panel", aura_style)
		aura.position = Vector2(-5, -5)
		aura.size = CARD_SIZE + Vector2(10, 10)
		card.add_child(aura)
		if not reduced_motion:
			var pulse:= aura.create_tween().set_loops()
			pulse.tween_property(aura, "modulate:a", 0.55, 0.7).set_trans(Tween.TRANS_SINE)
			pulse.tween_property(aura, "modulate:a", 1.0, 0.7).set_trans(Tween.TRANS_SINE)
	var base:= TextureRect.new()
	base.texture = DL.tex("res://assets/art/ui/card_base.png")
	base.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	base.stretch_mode = TextureRect.STRETCH_SCALE
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	base.size = CARD_SIZE
	card.add_child(base)
	if holo:
		var sheen:= ColorRect.new()
		sheen.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sheen.position = Vector2(8, 8)
		sheen.size = CARD_SIZE - Vector2(16, 16)
		sheen.color = Color(1, 0.9, 1, 0.0)
		card.add_child(sheen)
		if not reduced_motion:
			var shimmer:= sheen.create_tween().set_loops()
			shimmer.tween_property(sheen, "color", Color(0.85, 0.7, 1.0, 0.16), 1.0)
			shimmer.tween_property(sheen, "color", Color(0.6, 1.0, 0.95, 0.12), 1.0)
			shimmer.tween_property(sheen, "color", Color(1, 0.9, 0.6, 0.0), 1.0)
	var banner:= Panel.new()
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var banner_style:= DL.box(accent, accent.darkened(0.35), 10, 2, 0)
	banner.add_theme_stylebox_override("panel", banner_style)
	banner.position = Vector2(12, 12)
	banner.size = Vector2(CARD_SIZE.x - 24, 46)
	card.add_child(banner)
	var key:= DL.label(str(index + 1), 12, Color(1, 1, 1, 0.85), "title")
	key.position = Vector2(20, 2)
	card.add_child(key)
	card.mouse_entered.connect(_on_card_hover.bind(card, true))
	card.mouse_exited.connect(_on_card_hover.bind(card, false))
	card.focus_entered.connect(_on_card_hover.bind(card, true))
	card.focus_exited.connect(_on_card_hover.bind(card, false))
	_stage_cards.append(card)
	return card


func _card_title(card: Control, text: String, accent: Color) -> void :
	var title:= DL.label(text, 20 if text.length() <= 15 else (16 if text.length() <= 20 else 13), Color.WHITE, "title")
	title.add_theme_color_override("font_outline_color", accent.darkened(0.55))
	title.add_theme_constant_override("outline_size", 7)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.clip_text = true
	title.position = Vector2(16, 14)
	title.size = Vector2(CARD_SIZE.x - 32, 42)
	card.add_child(title)


func _art_window(card: Control, accent: Color, rect: Rect2) -> Control:
	var window:= Control.new()
	window.mouse_filter = Control.MOUSE_FILTER_IGNORE
	window.clip_contents = true
	window.position = rect.position
	window.size = rect.size
	card.add_child(window)
	var grad:= GradientTexture2D.new()
	grad.fill_from = Vector2(0.5, 0.0)
	grad.fill_to = Vector2(0.5, 1.0)
	var ramp:= Gradient.new()
	ramp.set_color(0, Color("1d1a45"))
	ramp.set_color(1, accent.darkened(0.25))
	grad.gradient = ramp
	var bg:= TextureRect.new()
	bg.texture = grad
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.size = rect.size
	window.add_child(bg)
	for i: int in 9:
		var dot:= ColorRect.new()
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dot.color = Color(1, 1, 1, 0.35 + 0.1 * (i % 3))
		dot.size = Vector2(2, 2)
		dot.position = Vector2(fmod(i * 47.0, rect.size.x - 6.0) + 3.0, fmod(i * 29.0, rect.size.y * 0.6) + 4.0)
		window.add_child(dot)
	var frame:= Panel.new()
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_theme_stylebox_override("panel", DL.box(Color.TRANSPARENT, accent.darkened(0.4), 10, 3, 0))
	frame.position = rect.position
	frame.size = rect.size
	card.add_child(frame)
	return window


func _stat_cell(parent: Control, pos: Vector2, icon_name: String, label: String, value: String, color: Color) -> void :
	var cell:= DL.vbox(0)
	cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.position = pos
	cell.size = Vector2(64, 60)
	cell.alignment = BoxContainer.ALIGNMENT_CENTER
	parent.add_child(cell)
	if not icon_name.is_empty():
		var holder:= CenterContainer.new()
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(DL.icon(DL.tex(TOOL_ICON_DIR + icon_name + ".png"), 20))
		cell.add_child(holder)
	var head:= DL.label(label, 9, Color("7a6a55"), "bold")
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cell.add_child(head)
	var val:= DL.label(value, 19, color, "title")
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cell.add_child(val)


func _burst_badge(card: Control, text: String, pos: Vector2) -> void :
	var holder:= Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.position = pos
	holder.size = Vector2(78, 78)
	holder.pivot_offset = Vector2(39, 39)
	holder.rotation = 0.18
	card.add_child(holder)
	for i: int in 2:
		var ray:= Panel.new()
		ray.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ray.add_theme_stylebox_override("panel", DL.box(Color("ffb000"), Color("8a4b00"), 10, 2, 0))
		ray.size = Vector2(62, 62)
		ray.position = Vector2(8, 8)
		ray.pivot_offset = Vector2(31, 31)
		ray.rotation = PI * 0.25 * i
		holder.add_child(ray)
	var disc:= Panel.new()
	disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	disc.add_theme_stylebox_override("panel", DL.box(Color("ffd23f"), Color("8a4b00"), 34, 3, 0))
	disc.size = Vector2(66, 66)
	disc.position = Vector2(6, 6)
	holder.add_child(disc)
	var label:= DL.label(text, 12, Color("4a2300"), "title")
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.size = Vector2(78, 78)
	holder.add_child(label)
	if not reduced_motion:
		var wobble:= holder.create_tween().set_loops()
		wobble.tween_property(holder, "scale", Vector2(1.1, 1.1), 0.5).set_trans(Tween.TRANS_SINE)
		wobble.tween_property(holder, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_SINE)


func _deal_cards() -> void :
	for index: int in _stage_cards.size():
		var card: Button = _stage_cards[index]
		var slot: Dictionary = card.get_meta("slot")
		if reduced_motion:
			continue
		card.position = Vector2(640 - CARD_SIZE.x * 0.5, 760)
		card.rotation = -0.6 + index * 0.4
		card.scale = Vector2(0.6, 0.6)
		var tween:= card.create_tween().set_parallel(true)
		tween.tween_property(card, "position", slot.pos, 0.42).set_delay(index * 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(card, "rotation", float(slot.rot), 0.42).set_delay(index * 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(card, "scale", Vector2.ONE, 0.42).set_delay(index * 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		card.get_tree().create_timer(index * 0.09 + 0.05).timeout.connect( func() -> void :
			AudioDirector.play_cue("sfx.deal", 0.95 + index * 0.08))
	if not _stage_cards.is_empty():
		(_stage_cards[0] as Button).call_deferred("grab_focus")


func _on_card_hover(card: Button, entered: bool) -> void :
	if _picking or not is_instance_valid(card):
		return
	var slot: Dictionary = card.get_meta("slot")
	var tween:= card.create_tween().set_parallel(true)
	if entered:
		AudioDirector.play_cue("ui.hover", randf_range(0.95, 1.1))
		card.z_index = 5
		tween.tween_property(card, "scale", Vector2(1.07, 1.07), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(card, "rotation", 0.0, 0.14)
		tween.tween_property(card, "position:y", float(slot.pos.y) - 16.0, 0.14)
		if fx_layer != null and not reduced_motion:
			FX.burst(fx_layer, card.get_global_rect().get_center() + Vector2(0, - CARD_SIZE.y * 0.4), "stars", Color(1, 0.95, 0.7), 0.35)
	else:
		card.z_index = 0
		tween.tween_property(card, "scale", Vector2.ONE, 0.14)
		tween.tween_property(card, "rotation", float(slot.rot), 0.14)
		tween.tween_property(card, "position:y", float(slot.pos.y), 0.14)


func _pick_card(pick_kind: String, index: int, target: Vector2) -> void :
	if _picking:
		return
	if index < 0 or reduced_motion or index >= _stage_cards.size():
		if index >= 0:
			AudioDirector.play_cue("sfx.pick")
		_emit_later(pick_kind, index)
		return
	_picking = true
	AudioDirector.play_cue("sfx.pick")
	var chosen: Button = _stage_cards[index]
	var center:= chosen.get_global_rect().get_center()
	if fx_layer != null:
		FX.burst(fx_layer, center, "sparkle", Color(1, 0.9, 0.5), 1.2)
		FX.burst(fx_layer, center, "confetti", Color.WHITE, 0.6)
		FX.ring(fx_layer, center, Color(1, 0.9, 0.5, 0.9), 180.0, 0.4)
	for other: Button in _stage_cards:
		if other != chosen:
			var fade:= other.create_tween().set_parallel(true)
			fade.tween_property(other, "modulate:a", 0.0, 0.2)
			fade.tween_property(other, "position:y", other.position.y + 80.0, 0.25)
	var tween:= chosen.create_tween()
	tween.tween_property(chosen, "scale", Vector2(1.18, 1.18), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.08)
	tween.set_parallel(true)
	tween.tween_property(chosen, "position", target - CARD_SIZE * 0.5, 0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(chosen, "scale", Vector2(0.2, 0.2), 0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(chosen, "rotation", 0.6, 0.36)
	tween.tween_property(_dim, "modulate:a", 0.0, 0.36)
	tween.set_parallel(false)
	tween.tween_callback( func() -> void :
		if fx_layer != null:
			FX.burst(fx_layer, target, "stars", Color(1, 0.9, 0.5), 1.0)
			FX.ring(fx_layer, target, Color(1, 0.9, 0.5, 0.9), 90.0, 0.3)
		_dim.modulate.a = 1.0
		_emit_later(pick_kind, index))




func show_pitch(sim: JamSim, item: Dictionary) -> void :
	var options: Array = item.options
	var first:= bool(item.get("first", false))
	_open_stage("pitch", I18n.t("pitch.first") if first else I18n.t("pitch.next"), 
		I18n.t("pitch.subtitle", {"theme": sim.theme_name(), "blurb": Loc.theme_blurb(sim.theme_id)}))
	_hotkeys = []
	var slots:= _card_slots(options.size())
	for index: int in options.size():
		var feature_id:= str(options[index])
		var data:= DevContent.feature(feature_id)
		var accent: Color = DevContent.TAG_COLORS.get(str(data.tags[0]), DL.ORANGE)
		var on_theme:= sim.matches_theme(feature_id)
		var card:= _stage_card(index, slots[index], accent, on_theme)
		_card_title(card, Loc.feature_name(feature_id), accent)
		var window:= _art_window(card, accent, Rect2(18, 66, CARD_SIZE.x - 36, 118))
		var holder:= CenterContainer.new()
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.size = window.size
		holder.add_child(DL.feature_sprite(feature_id, 84))
		window.add_child(holder)
		if on_theme:
			_burst_badge(card, I18n.t("pitch.on_theme"), Vector2(CARD_SIZE.x - 66, 40))
		var tags:= HBoxContainer.new()
		tags.alignment = BoxContainer.ALIGNMENT_CENTER
		tags.add_theme_constant_override("separation", 5)
		tags.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tags.position = Vector2(12, 192)
		tags.size = Vector2(CARD_SIZE.x - 24, 22)
		for tag: String in data.tags:
			tags.add_child(pill(Loc.tag_name(tag).to_upper(), (DevContent.TAG_COLORS[tag] as Color).darkened(0.15), 11))
		card.add_child(tags)
		var desc:= DL.label(Loc.feature_desc(feature_id), 11, Color("5a4a3a"), "medium")
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		desc.position = Vector2(18, 216)
		desc.size = Vector2(CARD_SIZE.x - 36, 40)
		desc.max_lines_visible = 2
		card.add_child(desc)
		var divider:= ColorRect.new()
		divider.color = Color(0.45, 0.35, 0.25, 0.3)
		divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
		divider.position = Vector2(20, 258)
		divider.size = Vector2(CARD_SIZE.x - 40, 1)
		card.add_child(divider)
		var codes:= int(ceil(float(data.work) / 2.0))
		var risk:= float(data.risk)
		var risk_text:= I18n.t("pitch.risk_low") if risk < 0.18 else (I18n.t("pitch.risk_med") if risk < 0.32 else I18n.t("pitch.risk_high"))
		var risk_color:= Color("1f9d55") if risk < 0.18 else (Color("c98a00") if risk < 0.32 else Color("d8343f"))
		_stat_cell(card, Vector2(14, 262), "stat_clock", I18n.t("pitch.work"), I18n.t("pitch.hours", {"n": codes * 2}), Color("2c5fb8"))
		_stat_cell(card, Vector2(83, 262), "stat_hype", I18n.t("pitch.fun"), str(int(data.fun)), Color("c2336a"))
		_stat_cell(card, Vector2(152, 262), "act_debug", I18n.t("pitch.risk"), risk_text, risk_color)
		var preview:= sim.synergy_preview(feature_id)
		if int(preview.have) >= 1:
			var tag_name:= str(preview.tag)
			var syn:= pill(I18n.t("pitch.synergy", {"tag": Loc.tag_name(tag_name).to_upper(), "n": mini(3, int(preview.have) + 1)}), Color("1f9d55"), 12)
			syn.position = Vector2(CARD_SIZE.x * 0.5 - 80, CARD_SIZE.y - 16)
			syn.custom_minimum_size = Vector2(160, 0)
			card.add_child(syn)
		DL.ignore_mouse(card)
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.tooltip_text = Loc.feature_desc(feature_id)
		card.pressed.connect(_pick_card.bind("pitch", index, BOARD_TARGET))
		_hotkeys.append(card)
	var skip:= DL.button(I18n.t("pitch.skip"), "secondary", 15)
	skip.name = "SkipPitch"
	skip.custom_minimum_size = Vector2(340, 48)
	skip.position = Vector2(470, 640)
	skip.size = Vector2(340, 48)
	skip.pressed.connect(_pick_card.bind("pitch", -1, Vector2.ZERO))
	AudioDirector.register_button(skip, true)
	_stage.add_child(skip)
	var hint:= DL.label(I18n.t("pitch.hint", {"n": options.size()}), 12, Color(1, 1, 1, 0.6), "medium")
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.position = Vector2(340, 694)
	hint.size = Vector2(600, 18)
	_stage.add_child(hint)
	_deal_cards()




func show_tool(sim: JamSim, item: Dictionary) -> void :
	var options: Array = item.options
	_open_stage("tool", I18n.t("gear.title"), I18n.t("gear.subtitle", {"clock": Loc.clock(sim.clock_label())}))
	_hotkeys = []
	var slots:= _card_slots(options.size())
	for index: int in options.size():
		var tool_id:= str(options[index])
		var data: Dictionary = DevContent.TOOLS[tool_id]
		var accent:= Color("3f7fe0")
		var card:= _stage_card(index, slots[index], accent, false)
		_card_title(card, Loc.tool_name(tool_id), accent)
		var window:= _art_window(card, accent, Rect2(18, 66, CARD_SIZE.x - 36, 150))
		var holder:= CenterContainer.new()
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.size = window.size
		holder.add_child(DL.icon(DL.tex(TOOL_ICON_DIR + str(data.icon) + ".png"), 116))
		window.add_child(holder)
		var desc:= DL.label(Loc.tool_desc(tool_id), 13, Color("4a3a2a"), "medium")
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		desc.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		desc.position = Vector2(20, 226)
		desc.size = Vector2(CARD_SIZE.x - 40, 108)
		card.add_child(desc)
		DL.ignore_mouse(card)
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.pressed.connect(_pick_card.bind("tool", index, GEAR_TARGET))
		_hotkeys.append(card)
	_deal_cards()






const CAM_TARGET:= Vector2(250, 100)
const BUDDY_ACCENTS:= {"artist": Color("e8793a"), "composer": Color("8a55e0"), "tester": Color("1fa37a")}


func show_buddy(_sim: JamSim, item: Dictionary) -> void :
	var options: Array = item.get("options", DevContent.BUDDIES)
	_open_stage("buddy", I18n.t("buddy.title"), I18n.t("buddy.subtitle"))
	_hotkeys = []
	var slots:= _card_slots(options.size())
	for index: int in options.size():
		var buddy_id:= str(options[index])
		var accent: Color = BUDDY_ACCENTS.get(buddy_id, DL.ORANGE)
		var card:= _stage_card(index, slots[index], accent, false)
		card.name = "BuddyCard_" + buddy_id
		_card_title(card, Loc.buddy_label(buddy_id), accent)
		var window:= _art_window(card, accent, Rect2(18, 66, CARD_SIZE.x - 36, 150))
		var portrait:= TextureRect.new()
		portrait.texture = DL.tex("res://assets/art/buddy/%s_happy.png" % buddy_id)
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
		portrait.position = Vector2(12, 0)
		portrait.size = Vector2(window.size.x - 24, window.size.y)
		window.add_child(portrait)
		var role:= pill(Loc.buddy_role(buddy_id).to_upper(), accent.darkened(0.1), 12)
		role.position = Vector2(CARD_SIZE.x * 0.5 - 50, 206)
		role.custom_minimum_size = Vector2(100, 0)
		card.add_child(role)
		var desc:= DL.label(Loc.buddy_desc(buddy_id), 12, Color("4a3a2a"), "medium")
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		desc.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		desc.position = Vector2(18, 234)
		desc.size = Vector2(CARD_SIZE.x - 36, 72)
		card.add_child(desc)
		var morale:= DL.label(I18n.t("buddy.morale_note"), 10, Color("a0433a"), "bold")
		morale.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		morale.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		morale.position = Vector2(18, 308)
		morale.size = Vector2(CARD_SIZE.x - 36, 32)
		card.add_child(morale)
		DL.ignore_mouse(card)
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.tooltip_text = Loc.buddy_desc(buddy_id)
		card.pressed.connect(_pick_card.bind("buddy", index, CAM_TARGET))
		_hotkeys.append(card)
	var solo:= DL.button(I18n.t("buddy.solo", {"n": options.size() + 1}), "secondary", 15)
	solo.name = "GoSolo"
	solo.custom_minimum_size = Vector2(360, 48)
	solo.position = Vector2(460, 640)
	solo.size = Vector2(360, 48)
	solo.pressed.connect( func() -> void :
		if not _picking:
			AudioDirector.play_cue("sfx.pick")
			_emit_later("buddy", options.size()))
	AudioDirector.register_button(solo, true)
	_stage.add_child(solo)
	_hotkeys.append(solo)
	var hint:= DL.label(I18n.t("buddy.hint", {"n": options.size()}), 12, Color(1, 1, 1, 0.6), "medium")
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.position = Vector2(340, 694)
	hint.size = Vector2(600, 18)
	_stage.add_child(hint)
	_deal_cards()


func show_event(sim: JamSim, item: Dictionary) -> void :
	var event_id:= str(item.id)
	var data: Dictionary = DevContent.EVENTS[event_id]
	var content:= _open("event", 900.0)
	var style:= DL.box(Color("f4ead2"), Color("c9a86a"), 18, 3, 22)
	style.shadow_color = Color(0, 0, 0, 0.55)
	style.shadow_size = 18
	_panel.add_theme_stylebox_override("panel", style)
	var row:= DL.hbox(24)
	content.add_child(row)
	var frame:= PanelContainer.new()
	frame.add_theme_stylebox_override("panel", DL.box(Color(0, 0, 0, 0.3), Color("5a4632"), 12, 3, 0))
	frame.clip_contents = true
	var art_path:= EVENT_DIR + str(data.image) + ".jpg"
	var art_ready:= ResourceLoader.exists(art_path)
	var art:= DL.icon(load(art_path) as Texture2D if art_ready else null, 0)
	art.custom_minimum_size = Vector2(420, 280)
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	frame.add_child(art)
	if not art_ready:
		_stream_event_art(frame, art, art_path)
	row.add_child(frame)
	frame.rotation = -0.02
	var side:= DL.vbox(12)
	side.custom_minimum_size = Vector2(408, 0)
	row.add_child(side)
	var eyebrow:= DL.chip(I18n.t("event.eyebrow", {"clock": Loc.clock(sim.clock_label()).to_upper()}), Color("d6336c"), 12)
	eyebrow.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	side.add_child(eyebrow)
	side.add_child(DL.wrap(DL.label(Loc.event_title(event_id), 30, Color("2b2230"), "heading")))
	side.add_child(DL.wrap(DL.label(Loc.event_text(event_id), 16, Color("5a4a52"))))
	side.add_child(DL.spacer(false))
	_hotkeys = []
	var choices: Array = data.choices
	for index: int in choices.size():
		var choice: Dictionary = choices[index]
		var button:= Button.new()
		button.custom_minimum_size = Vector2(408, 66)
		DL.style_button(button, "primary" if index == 0 else "secondary")
		AudioDirector.register_button(button)
		var inner:= DL.vbox(2)
		DL.full_rect(inner)
		inner.offset_left = 16
		inner.offset_top = 10
		inner.offset_right = -12
		var fg:= Color("1b1320") if index == 0 else DL.TEXT
		inner.add_child(DL.label("%d  %s" % [index + 1, Loc.event_choice_label(event_id, index)], 17, fg, "bold"))
		inner.add_child(DL.label(Loc.event_choice_hint(event_id, index), 13, Color(fg, 0.72)))
		button.add_child(inner)
		DL.ignore_mouse(inner)
		button.pressed.connect(_emit_later.bind("event", index))
		button.mouse_entered.connect( func() -> void :
			if not reduced_motion:
				button.pivot_offset = button.size * 0.5
				var tween:= button.create_tween()
				tween.tween_property(button, "scale", Vector2(1.03, 1.03), 0.1))
		button.mouse_exited.connect( func() -> void :
			var tween:= button.create_tween()
			tween.tween_property(button, "scale", Vector2.ONE, 0.1))
		side.add_child(button)
		_hotkeys.append(button)
	if fx_layer != null and not reduced_motion:
		FX.flash(fx_layer, Color(1, 0.4, 0.7, 0.18), 0.3)
	(_hotkeys[0] as Button).call_deferred("grab_focus")




func show_dialog(tag: String, eyebrow: String, title: String, body_lines: Array, buttons: Array, width: float = 560.0) -> void :
	var content:= _open(tag, width)
	_header(content, eyebrow, title)
	for line: Variant in body_lines:
		if line is Control:
			content.add_child(line)
		else:
			content.add_child(DL.wrap(DL.label(str(line), 15, DL.MUTED)))
	var row:= DL.hbox(12)
	row.alignment = BoxContainer.ALIGNMENT_END
	content.add_child(row)
	_hotkeys = []
	for index: int in buttons.size():
		var spec: Array = buttons[index]
		var button:= DL.button(str(spec[0]), str(spec[1]), 16)
		button.custom_minimum_size = Vector2(150, 48)
		AudioDirector.register_button(button, str(spec[1]) == "ghost")
		button.pressed.connect(_emit_later.bind(tag, index))
		row.add_child(button)
		_hotkeys.append(button)
	if not _hotkeys.is_empty():
		(_hotkeys[0] as Button).call_deferred("grab_focus")


func show_menu(tag: String, title: String, subtitle: String, items: Array, width: float = 420.0) -> void :
	var content:= _open(tag, width)
	_header(content, I18n.t("pause.eyebrow"), title, subtitle)
	_hotkeys = []
	for index: int in items.size():
		var spec: Array = items[index]
		var button:= DL.button(str(spec[0]), str(spec[1]), 17)
		button.custom_minimum_size = Vector2(0, 52)
		AudioDirector.register_button(button, str(spec[1]) == "ghost")
		button.pressed.connect(_emit_later.bind(tag, index))
		content.add_child(button)
		_hotkeys.append(button)
	(_hotkeys[0] as Button).call_deferred("grab_focus")


func show_how_to_play() -> void :
	var content:= _open("howto", 860.0)
	_header(content, I18n.t("howto.title"), I18n.t("howto.subtitle"))
	var grid:= GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 28)
	grid.add_theme_constant_override("v_separation", 14)
	content.add_child(grid)
	var sections:= [
		["act_code", I18n.t("howto.build.title"), I18n.t("howto.build.body")], 
		["stat_energy", I18n.t("howto.energy.title"), I18n.t("howto.energy.body")], 
		["act_debug", I18n.t("howto.bugs.title"), I18n.t("howto.bugs.body")], 
		["act_polish", I18n.t("howto.polish.title"), I18n.t("howto.polish.body")], 
		["act_ship", I18n.t("howto.ship.title"), I18n.t("howto.ship.body")], 
		["act_post", I18n.t("howto.social.title"), I18n.t("howto.social.body")], 
		["stat_clock", I18n.t("howto.controls.title"), I18n.t("howto.controls.body")], 
	]
	for section: Array in sections:
		var row:= DL.hbox(12)
		row.custom_minimum_size = Vector2(390, 0)
		row.add_child(DL.icon(load("res://assets/art/icons/%s.png" % section[0]) as Texture2D, 48))
		var text:= DL.vbox(2)
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text.add_child(DL.label(str(section[1]), 17, DL.TEXT, "bold"))
		var body:= DL.wrap(DL.label(str(section[2]), 13, DL.MUTED))
		body.custom_minimum_size = Vector2(320, 0)
		text.add_child(body)
		row.add_child(text)
		grid.add_child(row)
	var close_button:= DL.button(I18n.t("howto.close"), "primary", 16)
	close_button.custom_minimum_size = Vector2(160, 46)
	close_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	AudioDirector.register_button(close_button)
	close_button.pressed.connect(_emit_later.bind("howto", 0))
	content.add_child(close_button)
	_hotkeys = [close_button]
	close_button.call_deferred("grab_focus")


func show_hall_of_fame(rows: Array) -> void :
	var content:= _open("hall", 720.0)
	_header(content, I18n.t("hall.title"), I18n.t("hall.subtitle"), I18n.t("hall.local"))
	if rows.is_empty():
		content.add_child(DL.label(I18n.t("hall.empty"), 16, DL.MUTED))
	for index: int in rows.size():
		var row_data: Dictionary = rows[index]
		var line:= DL.hbox(14)
		var rank:= str(row_data.rank)
		var badge:= DL.chip(rank, DL.rank_color(rank), 15)
		badge.custom_minimum_size = Vector2(36, 0)
		line.add_child(DL.label("#%d" % (index + 1), 15, DL.SUBTLE, "bold"))
		line.add_child(badge)
		var names:= DL.vbox(0)
		names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		names.add_child(DL.label(Loc.row_title(row_data), 16, DL.TEXT, "bold"))
		var archetype_name:= Loc.archetype_name(str(row_data.archetype))
		names.add_child(DL.label(I18n.t("hall.row", {"theme": Loc.row_theme(row_data), "archetype": archetype_name, "n": int(row_data.features)}), 12, DL.MUTED))
		line.add_child(names)
		if int(row_data.get("rules_tier", 0)) > 0:
			var tier_chip:= DL.chip(I18n.t("hall.tier", {"n": int(row_data.rules_tier)}), DL.YELLOW, 12)
			tier_chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			tier_chip.tooltip_text = I18n.t("results.rules_tip", {"tier": int(row_data.rules_tier)})
			line.add_child(tier_chip)
		line.add_child(DL.label(DL.fmt_int(int(row_data.score)), 20, DL.YELLOW, "bold"))
		content.add_child(line)
	var close_button:= DL.button(I18n.t("hall.close"), "secondary", 16)
	close_button.custom_minimum_size = Vector2(140, 44)
	close_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	AudioDirector.register_button(close_button, true)
	close_button.pressed.connect(_emit_later.bind("hall", 0))
	content.add_child(close_button)
	_hotkeys = [close_button]
	close_button.call_deferred("grab_focus")




func _stream_event_art(frame: Control, art: TextureRect, art_path: String) -> void :
	var holder:= Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.custom_minimum_size = Vector2(420, 280)
	frame.add_child(holder)
	var bg:= ColorRect.new()
	bg.color = Color("2b2f6e")
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DL.full_rect(bg)
	holder.add_child(bg)
	var box:= DL.vbox(10)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	DL.full_rect(box)
	holder.add_child(box)
	var icon:= DL.icon(load("res://assets/art/icons/stat_clock.png") as Texture2D, 64)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(icon)
	var label:= DL.label(I18n.t("event.art_loading"), 16, Color(1, 1, 1, 0.85), "bold")
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(label)
	if not reduced_motion:
		var pulse:= holder.create_tween().set_loops()
		pulse.tween_property(box, "modulate:a", 0.45, 0.6)
		pulse.tween_property(box, "modulate:a", 1.0, 0.6)
	ContentStream.demand("events")
	ContentStream.segment_ready.connect( func(id: String) -> void :
		if id != "events" or not is_instance_valid(art) or not ResourceLoader.exists(art_path):
			return
		art.texture = load(art_path) as Texture2D
		if is_instance_valid(holder):
			if reduced_motion:
				holder.queue_free()
			else:
				var fade:= holder.create_tween()
				fade.tween_property(holder, "modulate:a", 0.0, 0.35)
				fade.tween_callback(holder.queue_free)
	, CONNECT_ONE_SHOT)
