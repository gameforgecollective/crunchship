class_name FX
extends RefCounted




const DIR:= "res://assets/fx/"
const CONFETTI_COLORS:= [Color("ff5c8a"), Color("ffd166"), Color("3ddc97"), Color("6ea8ff"), Color("c792ff"), Color("ff9f43")]

static var reduced:= false
static var _textures: Dictionary = {}
static var _fade_curves: Dictionary = {}


static func tex(name: String) -> Texture2D:
	if not _textures.has(name):
		_textures[name] = load(DIR + name + ".png") as Texture2D
	return _textures[name]


static func _shrink_curve(grow: bool = false) -> Curve:
	var key:= "grow" if grow else "shrink"
	if not _fade_curves.has(key):
		var curve:= Curve.new()
		if grow:
			curve.add_point(Vector2(0.0, 0.45))
			curve.add_point(Vector2(1.0, 1.0))
		else:
			curve.add_point(Vector2(0.0, 1.0))
			curve.add_point(Vector2(0.7, 0.75))
			curve.add_point(Vector2(1.0, 0.0))
		_fade_curves[key] = curve
	return _fade_curves[key]


static func _fade_ramp(color: Color) -> Gradient:
	var ramp:= Gradient.new()
	ramp.set_color(0, color)
	ramp.set_color(1, Color(color, 0.0))
	ramp.add_point(0.65, Color(color, color.a * 0.85))
	return ramp




static func burst(parent: Node, pos: Vector2, preset: String, color: Color = Color.WHITE, amount_scale: float = 1.0) -> CPUParticles2D:
	if parent == null or not is_instance_valid(parent) or not parent.is_inside_tree():
		return null
	var p:= CPUParticles2D.new()
	p.one_shot = true
	p.explosiveness = 0.92
	p.position = pos
	p.local_coords = false
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 6.0
	p.spread = 180.0
	p.direction = Vector2(0, -1)
	p.scale_amount_curve = _shrink_curve()
	p.color_ramp = _fade_ramp(color)
	var amount:= 14
	var life:= 0.7
	match preset:
		"sparkle", "stars":
			p.texture = tex("star_06" if preset == "sparkle" else "star_04")
			amount = 16
			p.initial_velocity_min = 90.0
			p.initial_velocity_max = 260.0
			p.gravity = Vector2(0, 160)
			p.scale_amount_min = 0.16
			p.scale_amount_max = 0.38
			p.angular_velocity_min = -240.0
			p.angular_velocity_max = 240.0
			p.damping_min = 60.0
			p.damping_max = 120.0
			life = 0.85
		"confetti":
			amount = 46
			p.direction = Vector2(0, -1)
			p.spread = 70.0
			p.initial_velocity_min = 260.0
			p.initial_velocity_max = 620.0
			p.gravity = Vector2(0, 620)
			p.damping_min = 40.0
			p.damping_max = 90.0
			p.scale_amount_min = 5.0
			p.scale_amount_max = 9.0
			p.angular_velocity_min = -500.0
			p.angular_velocity_max = 500.0
			p.scale_amount_curve = null
			var ramp:= Gradient.new()
			ramp.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
			ramp.remove_point(1)
			ramp.set_color(0, CONFETTI_COLORS[0])
			for i: int in range(1, CONFETTI_COLORS.size()):
				ramp.add_point(float(i) / CONFETTI_COLORS.size(), CONFETTI_COLORS[i])
			p.color_ramp = null
			p.color_initial_ramp = ramp
			var fade:= Gradient.new()
			fade.set_color(0, Color.WHITE)
			fade.add_point(0.8, Color.WHITE)
			fade.set_color(fade.get_point_count() - 1, Color(1, 1, 1, 0))
			p.color_ramp = fade
			life = 1.6
		"smoke":
			p.texture = tex("smoke_04")
			amount = 10
			p.initial_velocity_min = 30.0
			p.initial_velocity_max = 110.0
			p.gravity = Vector2(0, -30)
			p.scale_amount_min = 0.5
			p.scale_amount_max = 0.95
			p.scale_amount_curve = _shrink_curve(true)
			p.damping_min = 40.0
			p.damping_max = 80.0
			p.angular_velocity_min = -60.0
			p.angular_velocity_max = 60.0
			life = 0.9
		"splat":
			p.texture = tex("dirt_02")
			amount = 14
			p.initial_velocity_min = 120.0
			p.initial_velocity_max = 300.0
			p.gravity = Vector2(0, 420)
			p.scale_amount_min = 0.12
			p.scale_amount_max = 0.3
			life = 0.6
		"zap":
			p.texture = tex("spark_01")
			amount = 12
			p.initial_velocity_min = 180.0
			p.initial_velocity_max = 360.0
			p.scale_amount_min = 0.14
			p.scale_amount_max = 0.3
			p.damping_min = 200.0
			p.damping_max = 300.0
			life = 0.4
		"flame":
			p.texture = tex("flame_03")
			amount = 12
			p.spread = 35.0
			p.initial_velocity_min = 60.0
			p.initial_velocity_max = 170.0
			p.gravity = Vector2(0, -120)
			p.scale_amount_min = 0.2
			p.scale_amount_max = 0.42
			life = 0.7
		"steam":
			p.texture = tex("smoke_07")
			amount = 8
			p.spread = 20.0
			p.explosiveness = 0.3
			p.initial_velocity_min = 30.0
			p.initial_velocity_max = 60.0
			p.gravity = Vector2(0, -40)
			p.scale_amount_min = 0.25
			p.scale_amount_max = 0.45
			p.scale_amount_curve = _shrink_curve(true)
			life = 1.4
		"bubbles":
			p.texture = tex("circle_05")
			amount = 12
			p.spread = 50.0
			p.initial_velocity_min = 60.0
			p.initial_velocity_max = 160.0
			p.gravity = Vector2(0, -80)
			p.scale_amount_min = 0.08
			p.scale_amount_max = 0.2
			life = 0.9
		"dust":
			p.texture = tex("light_01")
			amount = 8
			p.initial_velocity_min = 20.0
			p.initial_velocity_max = 70.0
			p.scale_amount_min = 0.1
			p.scale_amount_max = 0.22
			life = 0.8
		"magic":
			p.texture = tex("magic_02")
			amount = 10
			p.initial_velocity_min = 60.0
			p.initial_velocity_max = 180.0
			p.gravity = Vector2(0, -40)
			p.scale_amount_min = 0.18
			p.scale_amount_max = 0.36
			p.angular_velocity_min = -180.0
			p.angular_velocity_max = 180.0
			life = 0.9
		"twirl":
			p.texture = tex("twirl_02")
			amount = 6
			p.initial_velocity_min = 20.0
			p.initial_velocity_max = 90.0
			p.scale_amount_min = 0.3
			p.scale_amount_max = 0.55
			p.angular_velocity_min = 180.0
			p.angular_velocity_max = 360.0
			life = 0.7
		_:
			p.texture = tex("spark_04")
			p.initial_velocity_min = 80.0
			p.initial_velocity_max = 200.0
			p.scale_amount_min = 0.15
			p.scale_amount_max = 0.3
	p.lifetime = life
	p.amount = maxi(2, int(round(amount * amount_scale * (0.35 if reduced else 1.0))))
	var material:= CanvasItemMaterial.new()
	material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD if preset in ["sparkle", "stars", "zap", "flame", "bubbles", "dust", "magic", "twirl"] else CanvasItemMaterial.BLEND_MODE_MIX
	p.material = material
	parent.add_child(p)
	p.emitting = true
	p.get_tree().create_timer(life + 0.4, true, false, true).timeout.connect(p.queue_free)
	return p



static func ring(parent: Node, pos: Vector2, color: Color, radius: float = 80.0, duration: float = 0.45) -> void :
	if parent == null or not parent.is_inside_tree():
		return
	var sprite:= Sprite2D.new()
	sprite.texture = tex("circle_05")
	sprite.position = pos
	sprite.modulate = color
	var material:= CanvasItemMaterial.new()
	material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	sprite.material = material
	var base:= radius * 2.0 / 96.0
	sprite.scale = Vector2.ONE * base * 0.2
	parent.add_child(sprite)
	var tween:= sprite.create_tween().set_parallel(true)
	tween.tween_property(sprite, "scale", Vector2.ONE * base, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(sprite, "modulate:a", 0.0, duration).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(sprite.queue_free)



static func glow(parent: Node, pos: Vector2, color: Color, size: float = 160.0, duration: float = 0.5) -> void :
	if parent == null or not parent.is_inside_tree():
		return
	var sprite:= Sprite2D.new()
	sprite.texture = tex("flare_01")
	sprite.position = pos
	sprite.modulate = color
	var material:= CanvasItemMaterial.new()
	material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	sprite.material = material
	var base:= size / 96.0
	sprite.scale = Vector2.ONE * base * 0.5
	parent.add_child(sprite)
	var tween:= sprite.create_tween().set_parallel(true)
	tween.tween_property(sprite, "scale", Vector2.ONE * base, duration * 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(sprite, "rotation", 0.6, duration)
	tween.tween_property(sprite, "modulate:a", 0.0, duration * 0.6).set_delay(duration * 0.4)
	tween.chain().tween_callback(sprite.queue_free)



static func popup(parent: Node, text: String, pos: Vector2, color: Color, size: int = 22, rise: float = 54.0, hold: float = 0.7) -> Label:
	if parent == null or not parent.is_inside_tree():
		return null
	var node:= DL.label(text, size, color, "title")
	node.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.08, 0.95))
	node.add_theme_constant_override("outline_size", maxi(6, int(size * 0.34)))
	node.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.5))
	node.add_theme_constant_override("shadow_offset_y", 3)
	parent.add_child(node)
	node.reset_size()
	node.position = pos - node.size * 0.5
	node.pivot_offset = node.size * 0.5
	var tween:= node.create_tween()
	if reduced:
		tween.tween_interval(hold + 0.3)
		tween.tween_property(node, "modulate:a", 0.0, 0.3)
	else:
		node.scale = Vector2(0.3, 0.3)
		node.rotation = randf_range(-0.12, 0.12)
		tween.tween_property(node, "scale", Vector2(1.18, 1.18), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(node, "scale", Vector2.ONE, 0.1)
		tween.set_parallel(true)
		tween.tween_property(node, "position:y", node.position.y - rise, hold + 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(node, "rotation", 0.0, 0.3)
		tween.tween_property(node, "modulate:a", 0.0, 0.3).set_delay(hold)
		tween.set_parallel(false)
	tween.tween_callback(node.queue_free)
	return node



static func punch(node: Variant, amount: float = 0.12, duration: float = 0.22) -> void :
	if not node is CanvasItem or not is_instance_valid(node) or reduced:
		return
	var item: CanvasItem = node
	if item is Control:
		(item as Control).pivot_offset = (item as Control).size * 0.5
	var tween:= item.create_tween()
	tween.tween_property(item, "scale", Vector2.ONE * (1.0 + amount), duration * 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(item, "scale", Vector2.ONE, duration * 0.65).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)



static func squash(node: Variant) -> void :
	if not node is Control or not is_instance_valid(node) or reduced:
		return
	var control: Control = node
	control.pivot_offset = control.size * Vector2(0.5, 1.0)
	var tween:= control.create_tween()
	tween.tween_property(control, "scale", Vector2(1.08, 0.86), 0.06)
	tween.tween_property(control, "scale", Vector2(0.96, 1.06), 0.08)
	tween.tween_property(control, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)



static func wiggle(node: Variant) -> void :
	if not node is Control or not is_instance_valid(node) or reduced:
		return
	var control: Control = node
	control.pivot_offset = control.size * 0.5
	var tween:= control.create_tween()
	for angle: float in [0.09, -0.08, 0.05, -0.03, 0.0]:
		tween.tween_property(control, "rotation", angle, 0.05)



static func shake(node: Variant, strength: float = 8.0, duration: float = 0.3) -> void :
	if not node is CanvasItem or not is_instance_valid(node) or reduced:
		return
	var item: CanvasItem = node
	if item.has_meta("fx_shaking"):
		return
	item.set_meta("fx_shaking", true)
	var origin: Vector2 = item.get("position")
	var tween:= item.create_tween()
	var steps:= maxi(4, int(duration / 0.035))
	for i: int in steps:
		var falloff:= 1.0 - float(i) / steps
		tween.tween_property(item, "position", origin + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * strength * falloff, 0.035)
	tween.tween_property(item, "position", origin, 0.04)
	tween.tween_callback( func() -> void : item.remove_meta("fx_shaking"))



static func flash(parent: Node, color: Color, duration: float = 0.35) -> void :
	if parent == null or not parent.is_inside_tree() or reduced:
		return
	var rect:= ColorRect.new()
	rect.color = color
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	DL.full_rect(rect)
	parent.add_child(rect)
	var tween:= rect.create_tween()
	tween.tween_property(rect, "modulate:a", 0.0, duration).set_ease(Tween.EASE_IN)
	tween.tween_callback(rect.queue_free)



static func fly(node: CanvasItem, from: Vector2, to: Vector2, duration: float, done: Callable = Callable(), arc: float = -80.0) -> void :
	var control:= node
	var mid:= (from + to) * 0.5 + Vector2(randf_range(-40, 40), arc)
	var tween:= control.create_tween()
	var mover:= func(t: float) -> void :
		var a:= from.lerp(mid, t)
		var b:= mid.lerp(to, t)
		var point:= a.lerp(b, t)
		if control is Control:
			(control as Control).position = point - (control as Control).size * 0.5
		else:
			control.set("position", point)
	tween.tween_method(mover, 0.0, 1.0, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.tween_callback( func() -> void :
		if done.is_valid():
			done.call()
		control.queue_free())



static func count(label: Label, from: int, to: int, duration: float, prefix: String = "", suffix: String = "", tick: Callable = Callable()) -> Tween:
	var tween:= label.create_tween()
	var last:= [from]
	var setter:= func(value: float) -> void :
		var shown:= int(round(value))
		label.text = prefix + DL.fmt_int(shown) + suffix
		if tick.is_valid() and absi(shown - int(last[0])) >= maxi(1, absi(to - from) / 14):
			last[0] = shown
			tick.call()
	if reduced or duration <= 0.0:
		setter.call(float(to))
		return tween
	tween.tween_method(setter, float(from), float(to), duration).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	return tween
