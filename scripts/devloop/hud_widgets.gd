class_name HudWidgets
extends RefCounted




class ClockHands extends Control:
	var hour_value:= 18.0
	var radius:= 20.0

	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void :
		var minutes:= fmod(hour_value, 1.0)
		var hour_angle:= (fmod(hour_value, 12.0) / 12.0) * TAU - PI * 0.5
		var minute_angle:= minutes * TAU - PI * 0.5
		draw_line(Vector2.ZERO, Vector2.from_angle(hour_angle) * radius * 0.55, Color("2a1c24"), 3.5, true)
		draw_line(Vector2.ZERO, Vector2.from_angle(minute_angle) * radius * 0.85, Color("2a1c24"), 2.2, true)
		draw_circle(Vector2.ZERO, 2.8, Color("e0314b"))



class Battery extends Control:
	var level:= 1.0
	var blink:= false
	var _t:= 0.0

	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void :
		_t += delta
		if blink:
			queue_redraw()

	func _draw() -> void :
		var body:= Rect2(Vector2(2, 2), Vector2(size.x - 14, size.y - 4))
		var shell:= StyleBoxFlat.new()
		shell.bg_color = Color(0.05, 0.06, 0.1, 0.95)
		shell.border_color = Color("e8ecf5")
		shell.set_border_width_all(3)
		shell.set_corner_radius_all(8)
		draw_style_box(shell, body)
		draw_rect(Rect2(Vector2(size.x - 12, size.y * 0.32), Vector2(8, size.y * 0.36)), Color("e8ecf5"))
		var color:= Color("37e07a")
		if level < 0.25:
			color = Color("ff4d5e")
		elif level < 0.5:
			color = Color("ffc53d")
		if blink and fmod(_t, 0.8) < 0.4:
			color = color.lightened(0.35)
		var cells:= 5
		var inner:= body.grow(-6)
		var gap:= 3.0
		var cell_w:= (inner.size.x - gap * (cells - 1)) / cells
		var filled:= level * cells
		for i: int in cells:
			var rect:= Rect2(inner.position + Vector2(i * (cell_w + gap), 0), Vector2(cell_w, inner.size.y))
			var amount:= clampf(filled - i, 0.0, 1.0)
			draw_rect(rect, Color(1, 1, 1, 0.06))
			if amount > 0.0:
				var fill:= Rect2(rect.position, Vector2(rect.size.x * amount, rect.size.y))
				draw_rect(fill, color)
				draw_rect(Rect2(fill.position, Vector2(fill.size.x, fill.size.y * 0.35)), Color(1, 1, 1, 0.28))



class Scanlines extends Control:
	var _t:= 0.0

	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void :
		_t += delta
		queue_redraw()

	func _draw() -> void :
		var y:= 0.0
		while y < size.y:
			draw_rect(Rect2(0, y, size.x, 1.0), Color(0, 0, 0, 0.16))
			y += 3.0
		var band_y:= fmod(_t * 40.0, size.y + 80.0) - 40.0
		draw_rect(Rect2(0, band_y, size.x, 26.0), Color(1, 1, 1, 0.035))
		for i: int in 6:
			var inset:= float(i) * 5.0
			draw_rect(Rect2(inset, inset, size.x - inset * 2.0, size.y - inset * 2.0), Color(0, 0, 0, 0.05), false, 5.0)



class Sweep extends Control:
	var _t:= 0.0
	const DURATION:= 1.1

	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void :
		_t += delta
		if _t >= DURATION:
			queue_free()
			return
		queue_redraw()

	func _draw() -> void :
		var center:= size * 0.5
		var radius:= size.length() * 0.6
		var angle:= _t / DURATION * TAU * 1.2 - PI * 0.5
		var alpha:= 1.0 - _t / DURATION
		for i: int in 14:
			var a0:= angle - i * 0.05
			var pts:= PackedVector2Array([center, center + Vector2.from_angle(a0) * radius, center + Vector2.from_angle(a0 - 0.05) * radius])
			draw_colored_polygon(pts, Color(0.3, 1.0, 0.55, 0.22 * alpha * (1.0 - i / 14.0)))
		draw_line(center, center + Vector2.from_angle(angle) * radius, Color(0.6, 1.0, 0.7, 0.8 * alpha), 2.0)
		for r: int in 3:
			draw_arc(center, (r + 1) * radius / 4.0, 0, TAU, 48, Color(0.4, 1.0, 0.6, 0.18 * alpha), 1.5)
