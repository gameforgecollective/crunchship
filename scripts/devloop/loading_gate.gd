class_name LoadingGate
extends Control








signal finished(ok: bool)

var reduced_motion:= false
var _segment:= ""
var _bar: ProgressBar
var _amount: Label
var _status: Label
var _retry: Button
var _alt: Button
var _spinner: TextureRect
var _done:= false


func _init() -> void :
	DL.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	z_index = 50



func open(segment: String, title_text: String, alt_text: String) -> void :
	for child: Node in get_children():
		child.queue_free()
	_segment = segment
	_done = false
	visible = true
	var dim:= ColorRect.new()
	dim.color = Color(0.03, 0.03, 0.08, 0.72)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DL.full_rect(dim)
	add_child(dim)
	var panel:= DL.panel(Color("1d1a33"), Color("f2b441"), 18, 26)
	panel.custom_minimum_size = Vector2(520, 0)
	add_child(panel)
	var box:= DL.vbox(14)
	panel.add_child(box)
	var head:= DL.hbox(14)
	box.add_child(head)
	_spinner = DL.icon(load("res://assets/art/icons/stat_clock.png") as Texture2D, 48)
	_spinner.pivot_offset = Vector2(24, 24)
	head.add_child(_spinner)
	var title:= DL.wrap(DL.label(title_text, 24, DL.TEXT, "heading"))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	_bar = DL.bar(Color("f2b441"), 14, 468)
	_bar.max_value = 1.0
	box.add_child(_bar)
	_amount = DL.label("", 14, Color(1, 1, 1, 0.75))
	box.add_child(_amount)
	_status = DL.wrap(DL.label("", 14, Color("ff8fa3")))
	_status.visible = false
	box.add_child(_status)
	var row:= DL.hbox(12)
	row.alignment = BoxContainer.ALIGNMENT_END
	box.add_child(row)
	_alt = DL.button(alt_text, "secondary", 15)
	_alt.custom_minimum_size = Vector2(150, 44)
	AudioDirector.register_button(_alt, true)
	_alt.pressed.connect(_finish.bind(false))
	row.add_child(_alt)
	_retry = DL.button(I18n.t("loading.retry"), "primary", 15)
	_retry.custom_minimum_size = Vector2(150, 44)
	_retry.visible = false
	AudioDirector.register_button(_retry)
	_retry.pressed.connect( func() -> void : ContentStream.retry(_segment))
	row.add_child(_retry)
	panel.position = Vector2(640 - 260, 250)
	if not reduced_motion:
		panel.modulate.a = 0.0
		create_tween().tween_property(panel, "modulate:a", 1.0, 0.18)
	ContentStream.demand(segment)
	_update()


func _process(delta: float) -> void :
	if not visible or _done:
		return
	if not reduced_motion and _spinner != null:
		_spinner.rotation += delta * 2.4
	_update()


func _update() -> void :
	if ContentStream.is_ready(_segment):
		_finish(true)
		return
	var p:= ContentStream.progress(_segment)
	var frac:= clampf(float(p.x) / float(p.y), 0.0, 1.0)
	_bar.value = frac
	_amount.text = I18n.t("loading.progress", {
		"done": "%.1f" % (p.x / 1000000.0), 
		"total": "%.1f" % (p.y / 1000000.0), 
		"pct": str(int(round(frac * 100.0))), 
	})
	var failed:= ContentStream.state(_segment) == "failed"
	_retry.visible = failed
	if failed:
		_status.text = I18n.t("loading.failed")
		_status.visible = true
	elif ContentStream.is_stalled(_segment):
		_status.text = I18n.t("loading.slow")
		_status.visible = true
	else:
		_status.visible = false


func _finish(ok: bool) -> void :
	if _done:
		return
	_done = true
	ContentStream.release_demand(_segment)
	visible = false
	finished.emit(ok)
