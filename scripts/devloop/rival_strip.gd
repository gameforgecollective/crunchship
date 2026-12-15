class_name RivalStrip
extends Control




const DIR:= "res://assets/art/rivals/"
const POLAROID:= Vector2(74, 88)
const TILTS:= [-0.05, 0.03, -0.025]

var reduced_motion:= false
var _cards: Dictionary = {}
var _order: Array = []
var _signature:= ""
var _taunt: Control


func _ready() -> void :
	name = "RivalStrip"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(268, 96)



func setup(rivals: Array) -> void :
	var ids: Array = []
	for row: Dictionary in rivals:
		ids.append(str(row.id))
	var signature:= ",".join(ids)
	if signature == _signature:
		return
	_signature = signature
	for child: Node in get_children():
		child.queue_free()
	_cards.clear()
	_order = ids
	_taunt = null
	var ribbon:= PanelContainer.new()
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ribbon_style:= DL.box(Color("7a2436"), Color("ffcf6b"), 6, 2, 0)
	ribbon_style.content_margin_left = 10
	ribbon_style.content_margin_right = 10
	ribbon.add_theme_stylebox_override("panel", ribbon_style)
	ribbon.add_child(DL.outlined(I18n.t("hud.rivals.title"), 11, Color("fff1d6"), "title", Color("3a0d18")))
	ribbon.z_index = 2
	add_child(ribbon)
	ribbon.reset_size()
	ribbon.position = Vector2((size.x - ribbon.size.x) * 0.5, -6)
	for i: int in ids.size():
		var id:= str(ids[i])
		var card:= _polaroid(id, i)
		card.position = Vector2(8 + i * 86, 12)
		add_child(card)
		_cards[id] = card


func _polaroid(id: String, index: int) -> Control:
	var card:= PanelContainer.new()
	card.name = "Rival_" + id
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.tooltip_text = Loc.rival_name(id) + "\n" + Loc.rival_style(id)
	var paper:= DL.box(Color("f7f1e3"), Color("d9cfb8"), 3, 1, 4)
	paper.shadow_color = Color(0, 0, 0, 0.45)
	paper.shadow_size = 5
	paper.shadow_offset = Vector2(1, 3)
	card.add_theme_stylebox_override("panel", paper)
	card.custom_minimum_size = POLAROID
	card.size = POLAROID
	card.pivot_offset = POLAROID * 0.5
	card.rotation = TILTS[index % TILTS.size()]
	var column:= DL.vbox(0)
	card.add_child(column)
	var photo:= TextureRect.new()
	photo.name = "Photo"
	photo.texture = DL.tex(DIR + id + ".png")
	photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	photo.custom_minimum_size = Vector2(66, 44)
	photo.clip_contents = true
	photo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var photo_bg:= PanelContainer.new()
	photo_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	photo_bg.add_theme_stylebox_override("panel", DL.box(Color("3b3560"), Color.TRANSPARENT, 2, 0, 0))
	photo_bg.clip_contents = true
	photo_bg.add_child(photo)
	column.add_child(photo_bg)
	var name_label:= DL.label(Loc.rival_name(id), 9, Color("4a3b2a"), "bold")
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.clip_text = true
	name_label.custom_minimum_size = Vector2(66, 0)
	column.add_child(name_label)
	var score:= DL.label("0", 13, Color("2a2233"), "title")
	score.name = "Score"
	score.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(score)
	var bar:= DL.bar(DL.TEAL, 4, 66)
	bar.name = "Bar"
	column.add_child(bar)
	var pin:= TextureRect.new()
	pin.texture = DL.tex("res://assets/art/ui/push_pin.png")
	pin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pin.size = Vector2(18, 18)
	pin.position = Vector2(POLAROID.x * 0.5 - 13, -13)

	var pin_layer:= Control.new()
	pin_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(pin_layer)
	pin_layer.add_child(pin)
	return card



func sync(sim: JamSim, player_estimate: int) -> void :
	for row: Dictionary in sim.rivals:
		var card: Control = _cards.get(str(row.id))
		if card == null:
			continue
		var live:= sim.rival_live(row)
		var score:= card.find_child("Score", true, false) as Label
		var bar:= card.find_child("Bar", true, false) as ProgressBar
		score.text = DL.fmt_int(live)
		var ahead:= live > player_estimate
		score.add_theme_color_override("font_color", Color("c0283c") if ahead else Color("1f7a52"))
		bar.value = clampf(100.0 * float(live) / maxf(1.0, float(row.final)), 0.0, 100.0)
		DL.set_bar_color(bar, Color("ff5c6e") if ahead else DL.TEAL)


func center_of(id: String) -> Vector2:
	var card: Control = _cards.get(id)
	return card.get_global_rect().get_center() if card != null else get_global_rect().get_center()



func taunt(id: String, text: String) -> void :
	var card: Control = _cards.get(id)
	if card == null:
		return
	if _taunt != null and is_instance_valid(_taunt):
		_taunt.queue_free()
	var note:= TextureRect.new()
	note.name = "Taunt"
	note.texture = DL.tex("res://assets/art/ui/sticky_note.png")
	note.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	note.stretch_mode = TextureRect.STRETCH_SCALE
	note.modulate = Color("fff27a")
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	note.size = Vector2(112, 70)
	note.pivot_offset = Vector2(56, 10)
	note.z_index = 5
	var label:= DL.wrap(DL.label(text, 10, Color("3a2a10"), "bold"))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.position = Vector2(8, 10)
	label.size = Vector2(96, 52)
	note.add_child(label)
	var x:= clampf(card.position.x + POLAROID.x * 0.5 - 56, 0.0, size.x - 112)
	note.position = Vector2(x, POLAROID.y + 4)
	note.rotation = randf_range(-0.08, 0.08)
	add_child(note)
	_taunt = note
	FX.punch(card, 0.12)
	var tween:= note.create_tween()
	if not reduced_motion:
		note.scale = Vector2(0.2, 0.2)
		tween.tween_property(note, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(2.6)
	tween.tween_property(note, "modulate:a", 0.0, 0.4)
	tween.tween_callback(note.queue_free)
