class_name BugBash
extends Control





signal hit_requested(index: int, at: Vector2)
signal finished(hits: int)

const GLITCH_PATH:= "res://assets/art/ui/glitch_bug.png"
const BUG_SIZE:= 58.0
const HIT_RADIUS:= 40.0

var reduced_motion:= false

var frozen:= false
var fx_layer: Control
var _bugs: Array = []
var _count:= 0
var _hits:= 0
var _time_left:= 0.0
var _duration:= 1.0
var _active:= false
var _banner: Label
var _timer_bar: ProgressBar
var _timer_label: Label
var _hud: Control
var _gen:= 0


func _ready() -> void :
	name = "BugBash"
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_CROSS
	visible = false


func is_active() -> bool:
	return _active


func start(count: int, seconds: float) -> void :
	_clear()
	_gen += 1
	_count = count
	_hits = 0
	_duration = seconds * (1.5 if reduced_motion else 1.0)
	_time_left = _duration
	_active = true
	visible = true
	_build_hud()
	var tex:= DL.tex(GLITCH_PATH)
	for i: int in count:
		var bug:= TextureRect.new()
		bug.name = "GlitchBug%d" % i
		bug.texture = tex
		bug.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bug.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		bug.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bug.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bug.size = Vector2(BUG_SIZE, BUG_SIZE)
		bug.pivot_offset = Vector2(BUG_SIZE, BUG_SIZE) * 0.5
		var ghost:= TextureRect.new()
		ghost.name = "Ghost"
		ghost.texture = tex
		ghost.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ghost.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ghost.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ghost.size = bug.size
		ghost.modulate = Color(0.3, 1.0, 1.0, 0.45)
		ghost.show_behind_parent = true
		bug.add_child(ghost)
		var side:= -1.0 if i % 2 == 0 else 1.0
		var start_pos:= Vector2(size.x * 0.5 + side * randf_range(90, 200), randf_range(size.y * 0.35, size.y * 0.8))
		bug.position = start_pos - bug.size * 0.5
		var speed:= randf_range(150.0, 200.0) * (0.55 if reduced_motion else 1.0)
		var angle:= randf_range(0, TAU)
		bug.set_meta("vel", Vector2.from_angle(angle) * speed)
		bug.set_meta("speed", speed)
		bug.set_meta("turn", randf_range(0.4, 0.9))
		bug.set_meta("alive", true)
		add_child(bug)
		_bugs.append(bug)
		if not reduced_motion:
			bug.scale = Vector2(0.2, 0.2)
			bug.create_tween().tween_property(bug, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_update_banner()


func _build_hud() -> void :
	_hud = VBoxContainer.new()
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.alignment = BoxContainer.ALIGNMENT_BEGIN
	_hud.add_theme_constant_override("separation", 4)
	add_child(_hud)
	var banner_panel:= PanelContainer.new()
	banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style:= DL.box(Color(0.05, 0.03, 0.18, 0.88), Color("59e8ff"), 10, 3, 6)
	style.content_margin_left = 22
	style.content_margin_right = 22
	style.shadow_color = Color(0.9, 0.2, 1.0, 0.6)
	style.shadow_size = 10
	banner_panel.add_theme_stylebox_override("panel", style)
	_hud.add_child(banner_panel)
	_banner = DL.outlined("", 30, Color.WHITE, "title", Color("7a1fa8"))
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_panel.add_child(_banner)
	var timer_panel:= PanelContainer.new()
	timer_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	timer_panel.add_theme_stylebox_override("panel", DL.box(Color(0.05, 0.05, 0.14, 0.85), Color(1, 1, 1, 0.5), 12, 2, 4))
	timer_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_hud.add_child(timer_panel)
	var row:= DL.hbox(8)
	timer_panel.add_child(row)
	_timer_label = DL.label("", 15, Color.WHITE, "title")
	row.add_child(_timer_label)
	_timer_bar = DL.bar(Color("d24dff"), 12, 190)
	_timer_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_timer_bar)
	var hint:= DL.outlined(I18n.t("hud.bash.hint"), 12, Color("c9f6ff"), "bold", Color(0.05, 0.03, 0.18, 0.95))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hud.add_child(hint)
	_hud.reset_size()
	_hud.position = Vector2((size.x - _hud.size.x) * 0.5, 8)
	if not reduced_motion:
		_hud.pivot_offset = _hud.size * 0.5
		_hud.scale = Vector2(1.6, 1.6)
		_hud.modulate.a = 0.0
		var tween:= _hud.create_tween().set_parallel(true)
		tween.tween_property(_hud, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(_hud, "modulate:a", 1.0, 0.12)


func _update_banner() -> void :
	if _banner != null:
		_banner.text = I18n.t("hud.bash.banner", {"hits": _hits, "count": _count})
		_hud.reset_size()
		_hud.position.x = (size.x - _hud.size.x) * 0.5


func _process(delta: float) -> void :
	if not _active or frozen:
		return
	_time_left -= delta
	_timer_bar.value = 100.0 * clampf(_time_left / _duration, 0.0, 1.0)
	_timer_label.text = "00:%02d" % int(ceil(maxf(0.0, _time_left)))
	var bounds:= Rect2(Vector2(10, 70), size - Vector2(20 + BUG_SIZE, 80 + BUG_SIZE))
	var t:= Time.get_ticks_msec() / 1000.0
	for bug: TextureRect in _bugs:
		if not bool(bug.get_meta("alive")):
			continue
		var vel: Vector2 = bug.get_meta("vel")
		vel = vel.rotated(sin(t * 3.0 + bug.get_index()) * float(bug.get_meta("turn")) * delta * 3.0)
		var pos:= bug.position + vel * delta
		if pos.x < bounds.position.x or pos.x > bounds.end.x:
			vel.x = - vel.x
		if pos.y < bounds.position.y or pos.y > bounds.end.y:
			vel.y = - vel.y
		bug.position = pos.clamp(bounds.position, bounds.end)
		bug.set_meta("vel", vel)
		bug.rotation = vel.angle() + PI * 0.5 if absf(vel.x) > 1.0 else bug.rotation
		var ghost:= bug.get_node("Ghost") as Control
		ghost.position = Vector2(randf_range(-5, 5), 0) if ( not reduced_motion and randf() < 0.25) else Vector2(-3, 0)
	if _time_left <= 0.0:
		_finish()


func _gui_input(event: InputEvent) -> void :
	if not _active:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		var at: Vector2 = event.position
		var best:= -1
		var best_d:= HIT_RADIUS
		for i: int in _bugs.size():
			var bug: TextureRect = _bugs[i]
			if not bool(bug.get_meta("alive")):
				continue
			var d:= (bug.position + bug.size * 0.5).distance_to(at)
			if d < best_d:
				best_d = d
				best = i
		if best >= 0:
			hit_requested.emit(best, get_global_transform() * (_bugs[best].position + _bugs[best].size * 0.5))
		else:
			_miss(at)
	elif event is InputEventScreenTouch and event.pressed:
		accept_event()



func hit_lead() -> void :
	for i: int in _bugs.size():
		var bug: TextureRect = _bugs[i]
		if bool(bug.get_meta("alive")):
			hit_requested.emit(i, get_global_transform() * (bug.position + bug.size * 0.5))
			return



func confirm_hit(index: int) -> void :
	if index < 0 or index >= _bugs.size():
		return
	var bug: TextureRect = _bugs[index]
	if not bool(bug.get_meta("alive")):
		return
	bug.set_meta("alive", false)
	_hits += 1
	_update_banner()
	var tween:= bug.create_tween().set_parallel(true)
	if not reduced_motion:
		tween.tween_property(bug, "scale", Vector2(1.6, 0.3), 0.12)
	tween.tween_property(bug, "modulate:a", 0.0, 0.2)
	tween.chain().tween_callback(bug.queue_free)
	if alive_count() == 0:
		get_tree().create_timer(0.45).timeout.connect(_finish)



func reject_hit(index: int) -> void :
	if index < 0 or index >= _bugs.size():
		return
	var bug: TextureRect = _bugs[index]
	bug.set_meta("alive", false)
	var tween:= bug.create_tween()
	tween.tween_property(bug, "modulate:a", 0.0, 0.2)
	tween.tween_callback(bug.queue_free)
	if alive_count() == 0:
		_finish()


func alive_count() -> int:
	var n:= 0
	for bug: TextureRect in _bugs:
		if is_instance_valid(bug) and bool(bug.get_meta("alive")):
			n += 1
	return n


func _miss(at: Vector2) -> void :
	if fx_layer == null:
		return
	var global_at:= get_global_transform() * at
	FX.burst(fx_layer, global_at, "dust", Color(0.6, 0.9, 1.0, 0.8), 0.4)
	FX.popup(fx_layer, I18n.t("hud.bash.miss"), global_at + Vector2(0, -16), Color("9fb6d8"), 16, 30.0, 0.3)
	AudioDirector.play_cue("ui.hover", 0.7)


func _finish() -> void :
	if not _active:
		return
	_active = false
	for bug: TextureRect in _bugs:
		if is_instance_valid(bug) and bool(bug.get_meta("alive")):
			bug.set_meta("alive", false)
			var tween:= bug.create_tween()
			var exit:= Vector2(-120.0 if bug.position.x < size.x * 0.5 else size.x + 60.0, bug.position.y)
			tween.tween_property(bug, "position", exit, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tween.tween_callback(bug.queue_free)
	var hits:= _hits
	if _hud != null:
		var fade:= _hud.create_tween()
		fade.tween_interval(0.3)
		fade.tween_property(_hud, "modulate:a", 0.0, 0.25)
		fade.tween_callback( func() -> void :
			if not _active:
				visible = false
				_clear())
	finished.emit(hits)



func cancel() -> void :
	_gen += 1
	_active = false
	visible = false
	_clear()


func _clear() -> void :
	for child: Node in get_children():
		child.queue_free()
	_bugs.clear()
	_hud = null
	_banner = null
