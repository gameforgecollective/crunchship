class_name LiveChat
extends PanelContainer




const LINES:= 5
const HEART_PATH:= "res://assets/art/ui/heart.png"
const CHAT_ICON:= "res://assets/art/icons/stat_chat.png"

var reduced_motion:= false
var _viewers_label: Label
var _lines_box: VBoxContainer
var _hearts_layer: Control
var _viewers:= 0
var _live_dot: Panel


func _ready() -> void :
	name = "LiveChat"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style:= DL.box(Color(0.07, 0.07, 0.15, 0.92), Color(0.62, 0.45, 0.95, 0.55), 14, 2, 9)
	style.shadow_color = Color(0.55, 0.3, 1.0, 0.18)
	style.shadow_size = 10
	add_theme_stylebox_override("panel", style)
	clip_contents = true
	var column:= DL.vbox(4)
	add_child(column)
	var head:= DL.hbox(6)
	column.add_child(head)
	_live_dot = Panel.new()
	_live_dot.custom_minimum_size = Vector2(11, 11)
	_live_dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_live_dot.add_theme_stylebox_override("panel", DL.box(Color("ff3b4e"), Color.TRANSPARENT, 6, 0, 0))
	head.add_child(_live_dot)
	head.add_child(DL.outlined(I18n.t("hud.chat.title"), 14, Color.WHITE))
	head.add_child(DL.spacer())
	var eye:= DL.icon(DL.tex(CHAT_ICON), 18)
	eye.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(eye)
	_viewers_label = DL.label(I18n.t("hud.chat.watching", {"n": 0}), 11, Color("d8d2ff"), "bold")
	_viewers_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(_viewers_label)
	_lines_box = DL.vbox(1)
	_lines_box.name = "ChatLines"
	_lines_box.custom_minimum_size = Vector2(0, LINES * 18)
	_lines_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(_lines_box)
	var input:= PanelContainer.new()
	input.mouse_filter = Control.MOUSE_FILTER_IGNORE
	input.add_theme_stylebox_override("panel", DL.box(Color(1, 1, 1, 0.05), Color(1, 1, 1, 0.12), 8, 1, 3))
	column.add_child(input)
	var input_row:= DL.hbox(6)
	input.add_child(input_row)
	input_row.add_child(DL.label("  " + I18n.t("hud.chat.placeholder"), 10, Color(1, 1, 1, 0.35), "medium"))
	_hearts_layer = Control.new()
	_hearts_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hearts_layer.set_anchors_preset(Control.PRESET_FULL_RECT)

	add_child(_hearts_layer)


func _process(_delta: float) -> void :
	if _live_dot != null and not reduced_motion:
		_live_dot.modulate.a = 0.55 + 0.45 * absf(sin(Time.get_ticks_msec() / 450.0))



func push(handle: String, color: Color, text: String) -> void :
	var row:= DL.hbox(5)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var who:= DL.label(handle, 11, color, "bold")
	who.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.6))
	who.add_theme_constant_override("outline_size", 3)
	row.add_child(who)
	var body:= DL.label(text, 11, Color("e9e6f5"), "medium")
	body.clip_text = true
	body.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(body)
	_lines_box.add_child(row)
	while _lines_box.get_child_count() > LINES:
		var old:= _lines_box.get_child(0)
		_lines_box.remove_child(old)
		old.queue_free()
	if not reduced_motion:
		row.modulate.a = 0.0
		var tween:= row.create_tween()
		tween.tween_property(row, "modulate:a", 1.0, 0.2)


func line_count() -> int:
	return _lines_box.get_child_count()


func set_viewers(value: int) -> void :
	if value == _viewers:
		return
	var before:= _viewers
	_viewers = value
	if reduced_motion or before == 0:
		_viewers_label.text = I18n.t("hud.chat.watching", {"n": value})
		return
	var tween:= create_tween()
	tween.tween_method( func(v: float) -> void :
		_viewers_label.text = I18n.t("hud.chat.watching", {"n": int(round(v))}), float(before), float(value), 0.6)
	if value > before:
		FX.punch(_viewers_label, 0.25)



func hearts(count: int) -> void :
	if reduced_motion:
		return
	var tex:= DL.tex(HEART_PATH)
	if tex == null:
		return
	for i: int in clampi(count, 1, 8):
		var heart:= TextureRect.new()
		heart.texture = tex
		heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		heart.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var s:= randf_range(14.0, 22.0)
		heart.size = Vector2(s, s)
		heart.pivot_offset = heart.size * 0.5
		heart.position = Vector2(size.x - 34 + randf_range(-10, 10), size.y - 30)
		heart.modulate.a = 0.0
		_hearts_layer.add_child(heart)
		var tween:= heart.create_tween().set_parallel(true)
		var delay:= i * 0.12
		tween.tween_property(heart, "modulate:a", 1.0, 0.15).set_delay(delay)
		tween.tween_property(heart, "position:y", 20.0 + randf_range(-10, 10), 1.3).set_delay(delay).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.tween_property(heart, "position:x", heart.position.x + randf_range(-18, 12), 1.3).set_delay(delay).set_trans(Tween.TRANS_SINE)
		tween.tween_property(heart, "rotation", randf_range(-0.4, 0.4), 1.3).set_delay(delay)
		tween.tween_property(heart, "modulate:a", 0.0, 0.35).set_delay(delay + 1.0)
		tween.chain().tween_callback(heart.queue_free)
