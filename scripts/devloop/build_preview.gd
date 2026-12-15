class_name BuildPreview
extends Control




const TILES:= preload("res://assets/catalog/kenney-pixel-platformer/Tilemap/tilemap_packed.png")
const CHARS:= preload("res://assets/catalog/kenney-pixel-platformer/Tilemap/tilemap-characters_packed.png")
const BGS:= preload("res://assets/catalog/kenney-pixel-platformer/Tilemap/tilemap-backgrounds_packed.png")

const T:= 18.0
const C:= 24.0
const VIEW:= Vector2(270, 135)
const GROUND_Y:= 108.0
const LOOP_TILES:= 48
const WATER_RANGE:= Vector2i(38, 42)

var features: Array = []
var known_bugs:= 0
var hidden_bugs:= 0
var polish:= 0
var attract:= false
var speed_scale:= 1.0
var reduced_motion:= false

var _t:= 0.0
var _hero_x:= 3.0 * T
var _loop_cache: Dictionary = {}
var _glitch_left:= 0.0
var _glitch_cooldown:= 3.0
var _glitch_seed:= 0
var _flicker:= 0.0
var _hurt:= 0.0
var _hearts:= 3
var _shake:= 0.0
var _was_air:= false
var _coins:= 0
var _last_loop:= -1


func _ready() -> void :
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_build(complete_ids: Array, known: int, hidden: int, stars: int) -> void :
	var changed:= complete_ids.size() != features.size()
	if not changed:
		for feature_id: Variant in complete_ids:
			if feature_id not in features:
				changed = true
	features = complete_ids.duplicate()
	known_bugs = known
	hidden_bugs = hidden
	polish = stars
	if changed:
		_loop_cache.clear()
	queue_redraw()


func has(feature_id: String) -> bool:
	return feature_id in features


func _process(delta: float) -> void :
	_t += delta
	if has("player"):
		_hero_x += delta * 42.0 * speed_scale * (0.75 if _in_water(_hero_x) else 1.0)
	var loop:= int(floor(_hero_x / (LOOP_TILES * T)))
	if loop != _last_loop:
		_last_loop = loop
		_coins = 0
		if _loop_cache.size() > 6:
			_loop_cache.clear()
	_hurt = maxf(0.0, _hurt - delta)
	_shake = maxf(0.0, _shake - delta)
	_update_glitch(delta)
	_update_collisions()
	queue_redraw()


func _update_glitch(delta: float) -> void :
	if _glitch_left > 0.0:
		_glitch_left -= delta
	else:
		_glitch_cooldown -= delta
		if known_bugs > 0 and _glitch_cooldown <= 0.0:
			_glitch_left = 0.12 if reduced_motion else randf_range(0.14, 0.3)
			_glitch_seed = randi()
			_glitch_cooldown = maxf(0.6, 5.0 / float(known_bugs)) * randf_range(0.7, 1.3)
	_flicker = maxf(0.0, _flicker - delta)
	if hidden_bugs > 0 and randf() < delta * 0.12 * hidden_bugs and not reduced_motion:
		_flicker = 0.05




func _in_water(world_x: float) -> bool:
	if not has("water"):
		return false
	var local:= int(floor(posmod(world_x, LOOP_TILES * T) / T))
	return local >= WATER_RANGE.x and local < WATER_RANGE.y


func _loop_objects(loop: int) -> Array:
	if _loop_cache.has(loop):
		return _loop_cache[loop]
	var base:= loop * LOOP_TILES * T
	var shift:= 0.0
	if has("procgen"):
		shift = float(posmod(loop * 5 + 3, 4)) * T
	var objects: Array = []
	if has("signs"):
		_push_obj(objects, base, shift, "sign", 2, 5)
	if has("coins"):
		for x: int in [5, 6, 7, 20, 21, 33, 34]:
			_push_obj(objects, base, shift, "coin", x, 4.2, {"collect": true})
	if has("procgen"):
		var extra_rng:= RandomNumberGenerator.new()
		extra_rng.seed = loop * 97 + 13
		for i: int in 3:
			_push_obj(objects, base, shift, "coin" if has("coins") else "crate", extra_rng.randi_range(8, 30), 3.2, {"collect": has("coins")})
	if has("gems"):
		_push_obj(objects, base, shift, "gem", 13.5, 2.6, {"collect": true})
		_push_obj(objects, base, shift, "gem", 43, 3.0, {"collect": true})
	if has("snow"):
		_push_obj(objects, base, shift, "snowman", 8.5, 5)
	if has("tileset"):
		for x: int in [4, 11, 19, 26, 35]:
			_push_obj(objects, base, shift, "decor", x, 5, {"tile": 126 if has("snow") else [124, 125, 127][x % 3]})
	if has("enemies"):
		_push_obj(objects, base, shift, "enemy", 10.5, 5, {"jump": true})
		_push_obj(objects, base, shift, "enemy", 30.5, 5, {"jump": true})
	if has("spikes"):
		_push_obj(objects, base, shift, "spikes", 17, 5, {"jump": true})
		_push_obj(objects, base, shift, "spikes", 23, 5, {"jump": true})
	if has("flags"):
		_push_obj(objects, base, shift, "flag", 1, 5, {"flag": true})
		_push_obj(objects, base, shift, "flag", 25, 5, {"flag": true})
	if has("ladders"):
		_push_obj(objects, base, shift, "ladder", 15, 4)
		_push_obj(objects, base, shift, "ladder", 15, 5)
		_push_obj(objects, base, shift, "ledge", 14, 3)
		_push_obj(objects, base, shift, "ledge", 15, 3)
		_push_obj(objects, base, shift, "ledge", 16, 3)
	if has("keys"):
		_push_obj(objects, base, shift, "key", 27, 4.1, {"collect": true})
		_push_obj(objects, base, shift, "door", 31.5, 4, {"door": true})
	if has("levers"):
		_push_obj(objects, base, shift, "lever", 29, 5, {"lever": true})
	if has("bats"):
		_push_obj(objects, base, shift, "bat", 12, 2.2)
		_push_obj(objects, base, shift, "bat", 36, 1.8)
	if has("platforms"):
		_push_obj(objects, base, shift, "platform", 44, 3.4)
	if has("boss"):
		_push_obj(objects, base, shift, "boss", 46, 4, {"jump": true, "big": true})
	_loop_cache[loop] = objects
	return objects


func _push_obj(objects: Array, base: float, shift: float, kind: String, tile_x: float, tile_y: float, extra: Dictionary = {}) -> void :
	var obj:= {"kind": kind, "x": base + tile_x * T + shift, "y": tile_y * T}
	obj.merge(extra)
	objects.append(obj)


func _near_objects() -> Array:
	var loop:= int(floor(_hero_x / (LOOP_TILES * T)))
	var result: Array = []
	for k: int in [loop - 1, loop, loop + 1]:
		result.append_array(_loop_objects(k))
	return result


func _hero_air(world_x: float) -> float:
	if not has("jump"):
		return 0.0
	var height:= 0.0
	for obj: Dictionary in _near_objects():
		if not bool(obj.get("jump", false)):
			continue
		var width:= (2.2 if bool(obj.get("big", false)) else 1.4) * T
		var start:= float(obj.x) + T * 0.5 - width
		var span:= width * 2.0
		if world_x >= start and world_x <= start + span:
			var peak:= (2.6 if bool(obj.get("big", false)) else 1.7) * T
			height = maxf(height, sin(PI * (world_x - start) / span) * peak)
	if has("water"):
		var local:= posmod(world_x, LOOP_TILES * T)
		var water_start:= WATER_RANGE.x * T - T * 0.6
		if local >= water_start and local <= water_start + 1.6 * T:
			height = maxf(height, sin(PI * (local - water_start) / (1.6 * T)) * T * 1.2)
	return height


func _update_collisions() -> void :
	var air:= _hero_air(_hero_x)
	if _was_air and air <= 0.01 and has("shake"):
		_shake = 0.0 if reduced_motion else 0.14
	_was_air = air > 0.01
	for obj: Dictionary in _near_objects():
		var dx:= absf(float(obj.x) + T * 0.5 - (_hero_x + T * 0.5))
		if bool(obj.get("jump", false)) and dx < T * 0.6 and air < T * 0.5 and _hurt <= 0.0 and has("player"):
			_hurt = 0.8
			if has("health"):
				_hearts = maxi(0, _hearts - 1)
				if _hearts == 0:
					_hearts = 3
		if bool(obj.get("flag", false)) and dx < T * 0.5:
			_hearts = 3
		if bool(obj.get("collect", false)) and dx < 2.0 and str(obj.kind) == "coin":
			pass
	_coins = 0
	for obj: Dictionary in _loop_objects(int(floor(_hero_x / (LOOP_TILES * T)))):
		if str(obj.kind) == "coin" and float(obj.x) < _hero_x:
			_coins += 1




func _draw() -> void :
	clip_contents = true
	var scale_factor:= maxf(size.x / VIEW.x, size.y / VIEW.y)
	var offset:= (size - VIEW * scale_factor) * 0.5
	if _shake > 0.0:
		offset += Vector2(randf_range(-2, 2), randf_range(-2, 2)) * scale_factor * 0.5
	draw_rect(Rect2(Vector2.ZERO, size), Color("141821"))
	draw_set_transform(offset, 0.0, Vector2(scale_factor, scale_factor))
	var cam:= _hero_x - 4.0 * T
	_draw_background(cam)
	_draw_ground(cam)
	_draw_objects(cam, false)
	_draw_companions(cam)
	_draw_hero(cam)
	_draw_objects(cam, true)
	_draw_water(cam)
	_draw_weather()
	_draw_hud()
	if has("sunset"):
		draw_rect(Rect2(Vector2.ZERO, VIEW), Color(1.0, 0.55, 0.25, 0.1))
	_draw_glitch()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _bg_set() -> Array:
	if has("snow"):
		return [[0, 1, 2, 3], [8, 9, 10, 11], [16, 17, 18, 19]]
	if has("sunset"):
		return [[4, 5, 4, 5], [12, 13, 12, 13], [20, 21, 20, 21]]
	return [[6, 7, 6, 7], [14, 15, 14, 15], [22, 23, 22, 23]]


func _draw_background(cam: float) -> void :
	if not has("parallax"):
		var bands:= 12
		for b: int in bands:
			var t:= float(b) / float(bands - 1)
			draw_rect(Rect2(0, VIEW.y * b / bands, VIEW.x, VIEW.y / bands + 1.0), Color("27336b").lerp(Color("4a3a86"), t))
		var grid:= Color(0.55, 0.85, 1.0, 0.13)
		var off:= posmod( - cam * 0.5, 18.0)
		for i: int in 17:
			draw_line(Vector2(off + i * 18.0, 0), Vector2(off + i * 18.0, VIEW.y), grid, 1.0)
		for j: int in 8:
			draw_line(Vector2(0, j * 18.0), Vector2(VIEW.x, j * 18.0), grid, 1.0)
		for k: int in 5:
			var sx:= posmod(k * 67.0 - cam * 0.2, VIEW.x)
			draw_rect(Rect2(sx, 14 + (k * 23) % 50, 1.5, 1.5), Color(1, 1, 1, 0.5))
		return
	var rows:= _bg_set()
	var sky_col:= _bg_region(int(rows[0][0]))

	var horizon_y:= GROUND_Y - C * 2.0
	for layer: int in 3:
		var y:= horizon_y - C + layer * C
		if layer == 0:
			draw_texture_rect_region(BGS, Rect2(0, 0, VIEW.x, y + C), sky_col)
		var tiles: Array = rows[layer]
		var par:= cam * (0.3 if layer < 2 else 0.5)
		var start:= int(floor(par / C))
		for i: int in range(start, start + 13):
			var region:= _bg_region(int(tiles[posmod(i, 4)]))
			draw_texture_rect_region(BGS, Rect2(i * C - par, y, C, C), region)


func _draw_ground(cam: float) -> void :
	var start:= int(floor(cam / T))
	for i: int in range(start, start + 17):
		var x:= i * T - cam
		var local:= posmod(i, LOOP_TILES)
		if has("water") and local >= WATER_RANGE.x and local < WATER_RANGE.y:
			continue
		if has("tileset"):
			var top:= 82 if has("snow") else 2
			var below:= 102 if has("snow") else 22
			draw_texture_rect_region(TILES, Rect2(x, GROUND_Y, T, T), _tile_region(top))
			draw_texture_rect_region(TILES, Rect2(x, GROUND_Y + T, T, T), _tile_region(below))
		else:
			draw_rect(Rect2(x, GROUND_Y, T, 27), Color("8b93a7") if has("snow") == false else Color("c9d6e8"))
			draw_rect(Rect2(x, GROUND_Y, T, 27), Color("5b6275"), false, 1.0)


func _draw_water(cam: float) -> void :
	if not has("water"):
		return
	var start:= int(floor(cam / T))
	for i: int in range(start, start + 17):
		var local:= posmod(i, LOOP_TILES)
		if local < WATER_RANGE.x or local >= WATER_RANGE.y:
			continue
		var x:= i * T - cam
		var wave:= 0.0 if reduced_motion else sin(_t * 3.0 + i) * 1.0
		draw_texture_rect_region(TILES, Rect2(x, GROUND_Y + wave, T, T), _tile_region(33), Color(1, 1, 1, 0.85))
		draw_texture_rect_region(TILES, Rect2(x, GROUND_Y + T, T, T), _tile_region(53), Color(1, 1, 1, 0.9))


func _draw_objects(cam: float, foreground: bool) -> void :
	for obj: Dictionary in _near_objects():
		var sx:= float(obj.x) - cam
		if sx < -3.0 * T or sx > VIEW.x + T:
			continue
		var kind:= str(obj.kind)
		var is_fg:= kind in ["bat", "boss"]
		if is_fg != foreground:
			continue
		var y:= float(obj.y)
		if bool(obj.get("collect", false)) and float(obj.x) < _hero_x - 2.0:
			continue
		var bob:= 0.0 if reduced_motion else sin(_t * 4.0 + float(obj.x)) * 1.5
		match kind:
			"coin":
				_tile(151 if int(_t * 6.0 + obj.x) % 2 == 0 else 152, sx, y + bob)
			"crate":
				_tile(26, sx, y)
			"gem":
				_tile(67, sx, y + bob)
			"sign":
				_tile(86, sx, y)
			"snowman":
				_tile(145, sx, y)
			"decor":
				_tile(int(obj.tile), sx, y)
			"enemy":
				var patrol:= 0.0 if reduced_motion else sin(_t * 1.6 + float(obj.x)) * T * 0.4
				_char(15 if int(_t * 5.0) % 2 == 0 else 16, sx + patrol - 3.0, GROUND_Y - C, false)
			"spikes":
				_tile(68, sx, y)
			"flag":
				_tile(111 if int(_t * 3.0) % 2 == 0 else 112, sx, y)
			"ladder":
				_tile(71 if y >= 5.0 * T else 51, sx, y)
			"ledge":
				_tile(146, sx, y)
			"key":
				_tile(27, sx, y + bob)
			"door":
				var key_x:= float(obj.x) - 4.5 * T
				if _hero_x < key_x or not has("keys"):
					_tile(130, sx, y)
					_tile(150, sx, y + T)
				else:
					_tile(130, sx, y, Color(1, 1, 1, 0.25))
					_tile(150, sx, y + T, Color(1, 1, 1, 0.25))
			"lever":
				_tile(64 if _hero_x < float(obj.x) else 66, sx, y)
			"bat":
				var fy:= y + (0.0 if reduced_motion else sin(_t * 2.2 + float(obj.x)) * 8.0)
				var fx:= sx + (0.0 if reduced_motion else cos(_t * 1.3 + float(obj.x)) * 10.0)
				_char(24 if int(_t * 6.0) % 2 == 0 else 25, fx, fy, false)
			"platform":
				var py:= y + (0.0 if reduced_motion else sin(_t * 1.5) * 10.0)
				_tile(48, sx, py)
				_tile(49, sx + T, py)
				_tile(50, sx + 2.0 * T, py)
			"boss":
				var frame:= 21 if int(_t * 2.0) % 2 == 0 else 22
				draw_texture_rect_region(CHARS, Rect2(sx - 10.0, GROUND_Y - C * 2.0, C * 2.0, C * 2.0), _char_region(frame))


func _draw_companions(cam: float) -> void :
	if has("coop"):
		var cx:= _hero_x - 2.2 * T
		var air:= _hero_air(cx)
		_char(2 if int(_t * 7.0) % 2 == 0 else 3, cx - cam - 3.0, GROUND_Y - C - air + (6.0 if _in_water(cx) else 0.0), false)
	if has("pet"):
		var px:= _hero_x - 1.1 * T
		var hop:= 0.0 if reduced_motion else absf(sin(_t * 6.0)) * 4.0
		draw_texture_rect_region(CHARS, Rect2(px - cam, GROUND_Y - 16.0 - hop - _hero_air(px) * 0.8, 16, 16), _char_region(4 if int(_t * 4.0) % 2 == 0 else 5))


func _draw_hero(cam: float) -> void :
	var air:= _hero_air(_hero_x)
	var sink:= 6.0 if _in_water(_hero_x) and air <= 0.01 else 0.0
	var y:= GROUND_Y - C - air + sink
	var x:= _hero_x - cam - 3.0
	var frame:= 0
	if has("player"):
		frame = 0 if int(_t * 7.0) % 2 == 0 else 1
	var tint:= Color.WHITE
	if _hurt > 0.0 and int(_t * 20.0) % 2 == 0:
		tint = Color(1, 0.4, 0.4, 0.8)
	if _glitch_left > 0.0 and (_glitch_seed % 3) == 0:
		y += 8.0
	if not has("player"):

		draw_texture_rect_region(CHARS, Rect2(x, y, C, C), _char_region(0), Color(1, 1, 1, 0.55))
		return
	draw_texture_rect_region(CHARS, Rect2(x, y, C, C), _char_region(frame), tint)


func _draw_weather() -> void :
	if not has("snow"):
		return
	var rng:= RandomNumberGenerator.new()
	rng.seed = 42
	for i: int in 26:
		var bx:= rng.randf_range(0, VIEW.x)
		var speed:= rng.randf_range(10, 22)
		var y:= posmod(rng.randf_range(0, VIEW.y) + (_t * speed if not reduced_motion else 0.0), VIEW.y)
		var x:= posmod(bx + sin(_t + i) * 4.0, VIEW.x)
		draw_rect(Rect2(x, y, 1.5, 1.5), Color(1, 1, 1, 0.85))


func _draw_hud() -> void :
	var x:= 4.0
	if has("health"):
		for i: int in 3:
			var region:= _tile_region(44 if i < _hearts else 46)
			draw_texture_rect_region(TILES, Rect2(x + i * 11.0, 4, 11, 11), region)
		x += 38.0
	if has("coins"):
		draw_texture_rect_region(TILES, Rect2(x, 4, 11, 11), _tile_region(151))
		_digits(_coins, x + 12.0, 5.0)
	if polish > 0 and has("parallax"):
		for i: int in mini(polish * 2, 12):
			var sx:= posmod(i * 47.0 + 13.0, VIEW.x)
			var sy:= 8.0 + posmod(i * 23.0, 40.0)
			var a:= 0.4 + 0.4 * sin(_t * 3.0 + i)
			draw_rect(Rect2(sx, sy, 1.5, 1.5), Color(1, 1, 0.8, a))


func _digits(value: int, x: float, y: float) -> void :
	var text:= str(value)
	for i: int in text.length():
		var d:= int(text.substr(i, 1))
		draw_texture_rect_region(TILES, Rect2(x + i * 8.0, y, 9, 9), _tile_region(160 + d))


func _draw_glitch() -> void :
	if _flicker > 0.0:
		draw_rect(Rect2(0, randf_range(0, VIEW.y), VIEW.x, 1), Color(1, 0.2, 0.8, 0.35))
	if _glitch_left <= 0.0:
		return
	var rng:= RandomNumberGenerator.new()
	rng.seed = _glitch_seed
	var stripes:= 2 if reduced_motion else 3 + mini(known_bugs, 5)
	for i: int in stripes:
		var y:= rng.randf_range(0, VIEW.y)
		var h:= rng.randf_range(1, 6)
		var col:= Color(1, 0.1, 0.75, 0.45) if i % 2 == 0 else Color(0.1, 0.95, 1, 0.4)
		draw_rect(Rect2(rng.randf_range(-20, 40), y, VIEW.x, h), col)
	if known_bugs >= 3:

		var bx:= rng.randf_range(20, VIEW.x - 40)
		var by:= rng.randf_range(20, GROUND_Y - 10)
		for cx: int in 4:
			for cy: int in 4:
				draw_rect(Rect2(bx + cx * 5, by + cy * 5, 5, 5), Color("ff00ff") if (cx + cy) % 2 == 0 else Color.BLACK)


func _tile(index: int, x: float, y: float, tint: Color = Color.WHITE) -> void :
	draw_texture_rect_region(TILES, Rect2(x, y, T, T), _tile_region(index), tint)


func _char(index: int, x: float, y: float, _flip: bool) -> void :
	draw_texture_rect_region(CHARS, Rect2(x, y, C, C), _char_region(index))


static func _tile_region(index: int) -> Rect2:
	return Rect2((index % 20) * T, int(index / 20.0) * T, T, T)


static func _char_region(index: int) -> Rect2:
	return Rect2((index % 9) * C, int(index / 9.0) * C, C, C)


static func _bg_region(index: int) -> Rect2:
	return Rect2((index % 8) * C, int(index / 8.0) * C, C, C)


static func sprite_region(sheet: String, index: int) -> Rect2:
	match sheet:
		"chars":
			return _char_region(index)
		"bg":
			return _bg_region(index)
	return _tile_region(index)


static func sprite_texture(sheet: String) -> Texture2D:
	match sheet:
		"chars":
			return CHARS
		"bg":
			return BGS
	return TILES
