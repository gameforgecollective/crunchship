class_name BuddyCam
extends Control




const DIR:= "res://assets/art/buddy/"
const HEART_PATH:= "res://assets/art/ui/heart.png"
const RING_COLORS:= {"artist": Color("ffb46b"), "composer": Color("c9a2ff"), "tester": Color("7ee0c3")}
const CIRCLE_SHADER:= "\nshader_type canvas_item;\nuniform vec4 ring_color : source_color = vec4(1.0);\nuniform vec4 top_color : source_color = vec4(0.36, 0.25, 0.55, 1.0);\nuniform vec4 bottom_color : source_color = vec4(0.13, 0.12, 0.3, 1.0);\nuniform float grey = 0.0;\nuniform float zoom = 0.9;\nuniform vec2 shift = vec2(0.0, -0.04);\nvoid fragment() {\n\tvec2 d = UV - vec2(0.5);\n\tfloat r = length(d);\n\tvec2 uv = (UV - vec2(0.5)) * zoom + vec2(0.5) + shift;\n\tvec4 tex = texture(TEXTURE, clamp(uv, vec2(0.0), vec2(1.0)));\n\tvec4 bg = mix(top_color, bottom_color, UV.y);\n\tvec3 col = mix(bg.rgb, tex.rgb, tex.a);\n\tfloat lum = dot(col, vec3(0.3, 0.59, 0.11));\n\tcol = mix(col, vec3(lum) * 0.8, grey);\n\tfloat inner = 1.0 - smoothstep(0.425, 0.44, r);\n\tfloat outer = 1.0 - smoothstep(0.485, 0.5, r);\n\tvec3 final = mix(ring_color.rgb, col, inner);\n\tCOLOR = vec4(final, outer);\n}\n"























var reduced_motion:= false
var buddy_id:= ""
var _portrait: TextureRect
var _material: ShaderMaterial
var _glow: TextureRect
var _role_pill: PanelContainer
var _role_label: Label
var _hearts: Array = []
var _quit_stamp: Label
var _mood:= ""
var _shown_morale:= -1.0


func _ready() -> void :
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(84, 110)
	pivot_offset = Vector2(42, 36)
	_glow = TextureRect.new()
	_glow.texture = FX.tex("flare_01")
	_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glow.position = Vector2(-28, -34)
	_glow.size = Vector2(140, 140)
	var add:= CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow.material = add
	_glow.modulate = Color(1, 1, 1, 0.0)
	add_child(_glow)
	_portrait = TextureRect.new()
	_portrait.name = "BuddyPortrait"
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_SCALE
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait.position = Vector2(6, 0)
	_portrait.size = Vector2(72, 72)
	_portrait.pivot_offset = Vector2(36, 36)
	var shader:= Shader.new()
	shader.code = CIRCLE_SHADER
	_material = ShaderMaterial.new()
	_material.shader = shader
	_portrait.material = _material
	add_child(_portrait)
	_role_pill = PanelContainer.new()
	_role_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_role_pill)
	_role_label = DL.outlined("", 11, Color.WHITE, "bold")
	_role_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_role_pill.add_child(_role_label)
	var heart_tex:= DL.tex(HEART_PATH)
	for i: int in 5:
		var heart:= TextureRect.new()
		heart.texture = heart_tex
		heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		heart.mouse_filter = Control.MOUSE_FILTER_IGNORE
		heart.size = Vector2(15, 15)
		heart.position = Vector2(5 + i * 15, 94)
		heart.pivot_offset = Vector2(7.5, 7.5)
		add_child(heart)
		_hearts.append(heart)
	_quit_stamp = DL.outlined("", 18, Color("ff4d5e"), "title", Color("2a0610"))
	_quit_stamp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_quit_stamp.position = Vector2(-4, 24)
	_quit_stamp.size = Vector2(92, 24)
	_quit_stamp.pivot_offset = Vector2(46, 12)
	_quit_stamp.rotation = -0.25
	_quit_stamp.visible = false
	add_child(_quit_stamp)
	visible = false



func show_buddy(id: String, animate: bool) -> void :
	if id == buddy_id:
		return
	buddy_id = id
	_mood = ""
	_shown_morale = -1.0
	visible = id != ""
	if id == "":
		return
	var ring: Color = RING_COLORS.get(id, Color.WHITE)
	_material.set_shader_parameter("ring_color", ring)
	_material.set_shader_parameter("grey", 0.0)
	_role_pill.add_theme_stylebox_override("panel", DL.box(ring.darkened(0.45), ring.lightened(0.2), 9, 2, 0))
	var pill_style:= _role_pill.get_theme_stylebox("panel") as StyleBoxFlat
	pill_style.content_margin_left = 8
	pill_style.content_margin_right = 8
	pill_style.content_margin_top = 1
	pill_style.content_margin_bottom = 1
	_role_label.text = Loc.buddy_role(id)
	_role_label.add_theme_color_override("font_outline_color", ring.darkened(0.7))
	_quit_stamp.visible = false
	modulate = Color.WHITE
	call_deferred("_center_pill")
	if animate and not reduced_motion:
		scale = Vector2(0.1, 0.1)
		var tween:= create_tween()
		tween.tween_property(self, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _center_pill() -> void :
	_role_pill.reset_size()
	_role_pill.position = Vector2(42 - _role_pill.size.x * 0.5, 70)



func sync(morale: float, grumpy: bool, quit: bool) -> void :
	if buddy_id == "":
		return
	var mood:= "grumpy" if (grumpy or quit) else "happy"
	if mood != _mood:
		_mood = mood
		_portrait.texture = DL.tex(DIR + buddy_id + "_" + mood + ".png")
	_material.set_shader_parameter("grey", 0.85 if quit else 0.0)
	_quit_stamp.visible = quit
	if quit:
		_quit_stamp.text = I18n.t("hud.buddy.quit")
	if absf(morale - _shown_morale) < 0.01:
		return
	var before:= _shown_morale
	_shown_morale = morale
	for i: int in _hearts.size():
		var heart: TextureRect = _hearts[i]
		var fill:= clampf((morale - i * 20.0) / 20.0, 0.0, 1.0)
		if fill >= 0.75:
			heart.modulate = Color.WHITE
			heart.scale = Vector2.ONE
		elif fill >= 0.25:
			heart.modulate = Color(1, 1, 1, 0.75)
			heart.scale = Vector2(0.78, 0.78)
		else:
			heart.modulate = Color(0.35, 0.3, 0.45, 0.55)
			heart.scale = Vector2(0.7, 0.7)
	if before >= 0.0 and not reduced_motion:
		var index:= clampi(int(floor(minf(morale, before) / 20.0)), 0, _hearts.size() - 1)
		FX.punch(_hearts[index], 0.4, 0.25)



func pulse(color: Color) -> void :
	if buddy_id == "" or reduced_motion:
		return
	_glow.modulate = Color(color, 0.9)
	var tween:= _glow.create_tween()
	tween.tween_property(_glow, "modulate:a", 0.0, 0.6)
	FX.punch(_portrait, 0.14, 0.25)


func portrait_center() -> Vector2:
	return _portrait.get_global_rect().get_center()


func hearts_center() -> Vector2:
	return global_position + Vector2(42, 101)
