class_name DL
extends RefCounted


const BG:= Color("121622")
const PANEL:= Color(0.105, 0.125, 0.18, 0.94)
const PANEL_SOFT:= Color(0.14, 0.165, 0.235, 0.96)
const BORDER:= Color("2e3850")
const TEXT:= Color("eef1f7")
const MUTED:= Color("9aa3b8")
const SUBTLE:= Color("6b7489")
const ORANGE:= Color("ff9f43")
const TEAL:= Color("3ddc97")
const PINK:= Color("ff5c8a")
const YELLOW:= Color("ffd166")
const BLUE:= Color("6ea8ff")
const RED:= Color("ff4d5e")
const PURPLE:= Color("c792ff")

const FONT_TITLE:= "res://assets/template/fonts/display/generic_title.tres"
const FONT_HEADING:= "res://assets/template/fonts/display/generic_heading.tres"
const FONT_BOLD:= "res://assets/template/fonts/ui_bold.tres"
const FONT_MEDIUM:= "res://assets/template/fonts/ui_medium.tres"

static var _font_cache: Dictionary = {}


static func font(path: String) -> Font:
	if not _font_cache.has(path):
		_font_cache[path] = load(path) as Font
	return _font_cache[path]


static func box(bg: Color, border: Color = Color.TRANSPARENT, radius: int = 12, border_w: int = 0, pad: int = 12) -> StyleBoxFlat:
	var style:= StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(border_w)
	style.set_corner_radius_all(radius)
	style.content_margin_left = pad
	style.content_margin_right = pad
	style.content_margin_top = pad
	style.content_margin_bottom = pad
	style.anti_aliasing = true
	return style


static func panel(bg: Color = PANEL, border: Color = BORDER, radius: int = 14, pad: int = 12) -> PanelContainer:
	var node:= PanelContainer.new()
	var style:= box(bg, border, radius, 1, pad)
	style.shadow_color = Color(0, 0, 0, 0.35)
	style.shadow_size = 8
	style.shadow_offset = Vector2(0, 3)
	node.add_theme_stylebox_override("panel", style)
	return node


static func label(text: String, size: int = 14, color: Color = TEXT, kind: String = "regular") -> Label:
	var node:= Label.new()
	node.text = text
	node.add_theme_font_size_override("font_size", size)
	node.add_theme_color_override("font_color", color)
	match kind:
		"title":
			node.add_theme_font_override("font", font(FONT_TITLE))
		"heading":
			node.add_theme_font_override("font", font(FONT_HEADING))
		"bold":
			node.add_theme_font_override("font", font(FONT_BOLD))
		"medium":
			node.add_theme_font_override("font", font(FONT_MEDIUM))
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


static func wrap(node: Label) -> Label:
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return node



static func outlined(text: String, size: int, color: Color, kind: String = "title", outline: Color = Color(0.06, 0.04, 0.1, 0.95)) -> Label:
	var node:= label(text, size, color, kind)
	node.add_theme_color_override("font_outline_color", outline)
	node.add_theme_constant_override("outline_size", maxi(4, int(size * 0.3)))
	return node


static func button(text: String, kind: String = "primary", size: int = 16) -> Button:
	var node:= Button.new()
	node.text = text
	node.focus_mode = Control.FOCUS_ALL
	node.add_theme_font_size_override("font_size", size)
	node.add_theme_font_override("font", font(FONT_BOLD))
	style_button(node, kind)
	return node


static func style_button(node: Button, kind: String) -> void :
	var base: Color
	var fg:= TEXT
	match kind:
		"primary":
			base = ORANGE
			fg = Color("1b1320")
		"teal":
			base = TEAL
			fg = Color("0f2019")
		"danger":
			base = RED
		"ghost":
			base = Color(1, 1, 1, 0.0)
			fg = MUTED
		_:
			base = PANEL_SOFT
	var border:= base.lightened(0.25) if kind != "ghost" else Color(1, 1, 1, 0.12)
	if kind == "secondary":
		border = BORDER.lightened(0.2)
	var normal:= box(base, border, 12, 1, 10)
	var hover:= box(base.lightened(0.12) if kind != "ghost" else Color(1, 1, 1, 0.06), border.lightened(0.2), 12, 2, 10)
	var pressed:= box(base.darkened(0.15) if kind != "ghost" else Color(1, 1, 1, 0.1), border, 12, 2, 10)
	var disabled:= box(Color(base, 0.35) if kind != "ghost" else Color(1, 1, 1, 0), Color(border, 0.3), 12, 1, 10)
	var focus:= box(Color.TRANSPARENT, YELLOW, 12, 2, 10)
	node.add_theme_stylebox_override("normal", normal)
	node.add_theme_stylebox_override("hover", hover)
	node.add_theme_stylebox_override("pressed", pressed)
	node.add_theme_stylebox_override("disabled", disabled)
	node.add_theme_stylebox_override("focus", focus)
	node.add_theme_color_override("font_color", fg)
	node.add_theme_color_override("font_hover_color", fg)
	node.add_theme_color_override("font_pressed_color", fg)
	node.add_theme_color_override("font_focus_color", fg)
	node.add_theme_color_override("font_disabled_color", Color(fg, 0.45))


static func bar(fill: Color, height: int = 10, width: int = 140) -> ProgressBar:
	var node:= ProgressBar.new()
	node.show_percentage = false
	node.custom_minimum_size = Vector2(width, height)
	node.add_theme_stylebox_override("background", box(Color(0, 0, 0, 0.35), Color(1, 1, 1, 0.08), height / 2, 1, 0))
	node.add_theme_stylebox_override("fill", box(fill, Color.TRANSPARENT, height / 2, 0, 0))
	node.min_value = 0.0
	node.max_value = 100.0
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


static func set_bar_color(node: ProgressBar, fill: Color) -> void :
	var style:= node.get_theme_stylebox("fill") as StyleBoxFlat
	if style != null and style.bg_color != fill:
		var copy:= style.duplicate() as StyleBoxFlat
		copy.bg_color = fill
		node.add_theme_stylebox_override("fill", copy)




static func tex(path: String) -> Texture2D:
	return load(path) as Texture2D if ResourceLoader.exists(path) else null


static func icon(texture: Texture2D, size: float) -> TextureRect:
	var node:= TextureRect.new()
	node.texture = texture
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.custom_minimum_size = Vector2(size, size)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


static func sprite(sheet: String, index: int, size: float) -> TextureRect:
	var atlas:= AtlasTexture.new()
	atlas.atlas = BuildPreview.sprite_texture(sheet)
	atlas.region = BuildPreview.sprite_region(sheet, index)
	var node:= icon(atlas, size)
	node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return node


static func feature_sprite(feature_id: String, size: float) -> TextureRect:
	var ref: Array = DevContent.feature(feature_id).get("sprite", ["tiles", 10])
	return sprite(str(ref[0]), int(ref[1]), size)


static func chip(text: String, color: Color, size: int = 11) -> PanelContainer:
	var node:= PanelContainer.new()
	var style:= box(Color(color, 0.18), Color(color, 0.55), 8, 1, 0)
	style.content_margin_left = 7
	style.content_margin_right = 7
	style.content_margin_top = 1
	style.content_margin_bottom = 1
	node.add_theme_stylebox_override("panel", style)
	node.add_child(label(text, size, color.lightened(0.25), "bold"))
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


static func full_rect(node: Control) -> void :
	node.set_anchors_preset(Control.PRESET_FULL_RECT)
	node.offset_left = 0
	node.offset_top = 0
	node.offset_right = 0
	node.offset_bottom = 0


static func place(node: Control, pos: Vector2, size: Vector2) -> void :
	node.position = pos
	node.size = size
	node.custom_minimum_size = size


static func hbox(sep: int = 8) -> HBoxContainer:
	var node:= HBoxContainer.new()
	node.add_theme_constant_override("separation", sep)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


static func vbox(sep: int = 6) -> VBoxContainer:
	var node:= VBoxContainer.new()
	node.add_theme_constant_override("separation", sep)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


static func spacer(horizontal: bool = true) -> Control:
	var node:= Control.new()
	if horizontal:
		node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	else:
		node.size_flags_vertical = Control.SIZE_EXPAND_FILL
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


static func ignore_mouse(root: Node) -> void :
	for child: Node in root.get_children():
		if child is Control and not child is BaseButton and not child is ScrollContainer:
			(child as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		ignore_mouse(child)


static func fmt_int(value: int) -> String:
	var text:= str(absi(value))
	var out:= ""
	while text.length() > 3:
		out = "," + text.right(3) + out
		text = text.left(text.length() - 3)
	return ("-" if value < 0 else "") + text + out


static func rank_color(rank: String) -> Color:
	match rank:
		"S": return YELLOW
		"A": return TEAL
		"B": return BLUE
		"C": return PURPLE
		"D": return MUTED
	return RED


class StarRow extends Control:
	var count:= 0
	var total:= 3
	var star_size:= 14.0
	var on_color:= DL.YELLOW
	var off_color:= Color(1, 1, 1, 0.16)

	func _init(filled: int = 0, max_count: int = 3, px: float = 14.0) -> void :
		count = filled
		total = max_count
		star_size = px
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(total * (px + 3.0), px)

	func set_count(value: int) -> void :
		if value != count:
			count = value
			queue_redraw()

	func _draw() -> void :
		for i: int in total:
			var center:= Vector2(i * (star_size + 3.0) + star_size * 0.5, star_size * 0.5)
			var points:= PackedVector2Array()
			for p: int in 10:
				var radius:= star_size * (0.5 if p % 2 == 0 else 0.22)
				var angle:= - PI * 0.5 + p * PI / 5.0
				points.append(center + Vector2(cos(angle), sin(angle)) * radius)
			draw_colored_polygon(points, on_color if i < count else off_color)
