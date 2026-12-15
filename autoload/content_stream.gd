extends Node














signal segment_state_changed(id: String, state: String)
signal segment_ready(id: String)
signal progress_changed(id: String, received: int, total: int)

const MANIFEST:= "res://config/segments.json"
const MAX_AUTO_ATTEMPTS:= 3

const RETRY_MAX_SEC:= 8.0


const QUEUE_BREATHER_SEC:= 6.0



const RECOVER_BASE_SEC:= 15.0
const RECOVER_MAX_SEC:= 120.0
const DEMAND_RECOVER_SEC:= 5.0


const WARN_AFTER_SEC:= 30.0
const STALL_NOTICE_SEC:= 8.0
const STALL_ABORT_SEC:= 30.0


const HOT_FRAME_FLOOR:= 1.0 / 45.0
const HOT_FRAME_FACTOR:= 1.5
const BASELINE_TAU_SEC:= 8.0
const CALM_RESUME_SEC:= 1.0


const DEFAULT_ORDER:= ["jam_art", "title_audio", "jam_audio", "events", "crunch", "results", "cast"]




const CJK_SEGMENT:= "cjk_font"
const CJK_FULL:= "res://assets/template/fonts/NotoSansSC-VF.subset.woff2"
const CJK_VARIATIONS:= [
	"res://assets/template/fonts/noto_sans_sc_regular.tres", 
	"res://assets/template/fonts/noto_sans_sc_medium.tres", 
	"res://assets/template/fonts/noto_sans_sc_bold.tres", 
]


var heat_probe: Callable

var _segments: Dictionary = {}
var _order: Array = []
var _started:= false
var _active:= ""
var _http: HTTPRequest
var _demanded: Dictionary = {}
var _wanted: Dictionary = {}
var _frame_ema:= 0.0
var _baseline:= 0.0
var _hot:= false
var _calm_for:= 0.0
var _last_bytes:= 0
var _no_progress_for:= 0.0
var _retry_wait:= 0.0
var _headless:= false
var _cache_dir:= ""


func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	_headless = DisplayServer.get_name() == "headless"
	_cache_dir = "/tmp/gdg_segments/" if OS.has_feature("web") else OS.get_user_data_dir().path_join("segments")
	_load_manifest()
	_sync_cjk_font()
	I18n.locale_changed.connect( func(_locale: String) -> void : _sync_cjk_font())


func _load_manifest() -> void :
	_segments.clear()
	_order.clear()
	if not FileAccess.file_exists(MANIFEST):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
	if not parsed is Dictionary:
		push_warning("ContentStream: unreadable manifest")
		return
	for raw: Variant in (parsed as Dictionary).get("segments", []):
		if not raw is Dictionary:
			continue
		var seg: Dictionary = raw
		var id:= str(seg.get("id", ""))
		if id.is_empty():
			continue
		var files: Array = seg.get("files", [])
		var entry:= {
			"id": id, 
			"url": str(seg.get("url", "")), 
			"bytes": int(seg.get("bytes", 0)), 
			"sha256": str(seg.get("sha256", "")), 
			"files": files, 
			"state": "queued", 
			"received": 0, 
			"attempts": 0, 
			"stalled": false, 
			"error": "", 
			"on_demand": bool(seg.get("on_demand", false)), 
			"recover_in": 0.0, 
			"recoveries": 0, 
			"failing": false, 
			"failing_since": 0, 
			"warned": false, 
		}
		if _files_present(files):
			entry.state = "embedded"
			entry.received = entry.bytes
		_segments[id] = entry
	for id: String in DEFAULT_ORDER:
		if _segments.has(id):
			_order.append(id)
	for id: String in _segments:
		if not _order.has(id):
			_order.append(id)






func start() -> void :
	_started = true


func has_segment(id: String) -> bool:
	return _segments.has(id)




func is_ready(id: String) -> bool:
	if not _segments.has(id):
		return true
	return str(_segments[id].state) in ["embedded", "ready"]


func all_ready() -> bool:
	for id: String in _segments:
		if _counts(id) and not is_ready(id):
			return false
	return true



func _counts(id: String) -> bool:
	return not bool(_segments[id].get("on_demand", false)) or _wanted.has(id) or _demanded.has(id)


func is_on_demand(id: String) -> bool:
	return bool(_segments.get(id, {}).get("on_demand", false))



func needs_cjk_font() -> bool:
	return I18n.get_locale().begins_with("zh") and not is_ready(CJK_SEGMENT)



func _sync_cjk_font() -> void :
	if not _segments.has(CJK_SEGMENT):
		return
	if is_ready(CJK_SEGMENT):
		_apply_cjk_font()
	elif I18n.get_locale().begins_with("zh"):
		_wanted[CJK_SEGMENT] = true
		demand(CJK_SEGMENT)




func _apply_cjk_font() -> bool:
	var full:= load(CJK_FULL) as FontFile
	if full == null:
		return false
	for path: String in CJK_VARIATIONS:
		var variation:= load(path) as FontVariation
		if variation != null and variation.base_font != full:
			variation.base_font = full
	return true


func state(id: String) -> String:
	return str(_segments.get(id, {}).get("state", "ready"))


func is_stalled(id: String) -> bool:
	return bool(_segments.get(id, {}).get("stalled", false))


func segment_for_path(path: String) -> String:
	for id: String in _segments:
		if (_segments[id].files as Array).has(path):
			return id
	return ""



func progress(id: String) -> Vector2i:
	if not _segments.has(id):
		return Vector2i(1, 1)
	var seg: Dictionary = _segments[id]
	return Vector2i(int(seg.received), maxi(1, int(seg.bytes)))



func total_progress() -> Vector2i:
	var got:= 0
	var total:= 0
	for id: String in _segments:
		if not _counts(id):
			continue
		var seg: Dictionary = _segments[id]
		total += int(seg.bytes)
		got += int(seg.bytes) if is_ready(id) else int(seg.received)
	return Vector2i(got, maxi(1, total))



func prioritize(id: String) -> void :
	if not _segments.has(id) or is_ready(id):
		return
	_order.erase(id)
	_order.push_front(id)

	if not _active.is_empty() and _active != id and not _demanded.has(_active):
		var seg: Dictionary = _segments[_active]
		if float(seg.received) < float(seg.bytes) * 0.5:
			_cancel_active("queued")




func demand(id: String) -> bool:
	if is_ready(id):
		return true
	_demanded[id] = true
	_started = true
	if state(id) == "failed":
		retry(id)
	prioritize(id)
	return false


func release_demand(id: String) -> void :
	_demanded.erase(id)



func retry(id: String) -> void :
	if not _segments.has(id) or is_ready(id):
		return
	var seg: Dictionary = _segments[id]
	seg.attempts = 0
	seg.error = ""
	seg.stalled = false
	seg.recover_in = 0.0
	seg.recoveries = 0
	_retry_wait = 0.0
	_set_state(id, "queued")


func is_hot() -> bool:
	return _hot




func evaluate_heat(delta: float, heat: float, frame_sec: float) -> bool:
	var hot_now:= heat >= 1.0 or frame_sec > maxf(_baseline * HOT_FRAME_FACTOR, HOT_FRAME_FLOOR)
	if hot_now:
		_hot = true
		_calm_for = 0.0
	elif _hot:
		_calm_for += delta
		if _calm_for >= CALM_RESUME_SEC:
			_hot = false
	return _hot




func _process(delta: float) -> void :
	if _segments.is_empty():
		return
	_frame_ema = lerpf(_frame_ema, delta, 0.1) if _frame_ema > 0.0 else delta
	var heat:= 0.0
	if heat_probe.is_valid():
		heat = float(heat_probe.call())

	var frame_sec:= 0.0 if _headless or delta > 0.5 else _frame_ema
	if frame_sec > 0.0:


		_baseline = frame_sec if _baseline <= 0.0 else lerpf(_baseline, frame_sec, clampf(delta / BASELINE_TAU_SEC, 0.0, 1.0))
	evaluate_heat(delta, heat, frame_sec)
	if _started:
		_tick_recovery(delta)
	if not _active.is_empty():
		_tick_active(delta)
		return
	if not _started:
		return
	if _retry_wait > 0.0:
		_retry_wait -= delta
		return
	var next:= _next_candidate()
	if next.is_empty():
		return
	if _hot and not _demanded.has(next):
		return
	_begin(next)




func _tick_recovery(delta: float) -> void :
	for id: String in _segments:
		var seg: Dictionary = _segments[id]
		if str(seg.state) != "failed" or float(seg.get("recover_in", 0.0)) <= 0.0:
			continue
		if _demanded.has(id):
			seg.recover_in = minf(float(seg.recover_in), DEMAND_RECOVER_SEC)
		seg.recover_in = float(seg.recover_in) - delta
		if float(seg.recover_in) <= 0.0:
			seg.recover_in = 0.0
			seg.attempts = MAX_AUTO_ATTEMPTS - 1
			seg.error = ""
			_set_state(id, "queued")


func _next_candidate() -> String:

	for id: String in _order:
		if _demanded.has(id) and state(id) == "queued":
			return id
	for id: String in _order:
		if state(id) == "queued" and _counts(id):
			return id
	return ""


func _tick_active(delta: float) -> void :
	var seg: Dictionary = _segments[_active]
	var paused:= _hot and not _demanded.has(_active)
	if _http != null:


		_http.process_mode = Node.PROCESS_MODE_DISABLED if paused else Node.PROCESS_MODE_ALWAYS
		var got:= maxi(0, _http.get_downloaded_bytes())
		if got != int(seg.received):
			seg.received = got
			progress_changed.emit(_active, got, int(seg.bytes))
	if paused:
		if state(_active) != "paused":
			_set_state(_active, "paused")
		_no_progress_for = 0.0
		return
	if state(_active) == "paused":
		_set_state(_active, "loading")
	if int(seg.received) != _last_bytes:
		_last_bytes = int(seg.received)
		_no_progress_for = 0.0
		if bool(seg.stalled):
			seg.stalled = false
			segment_state_changed.emit(_active, state(_active))
		return
	_no_progress_for += delta
	if _no_progress_for >= STALL_NOTICE_SEC and not bool(seg.stalled):
		seg.stalled = true
		segment_state_changed.emit(_active, state(_active))
	if _no_progress_for >= STALL_ABORT_SEC:
		_fail_attempt(_active, "stalled")


func _begin(id: String) -> void :
	var seg: Dictionary = _segments[id]
	var url:= _absolute_url(str(seg.url))
	if url.is_empty():
		seg.attempts = MAX_AUTO_ATTEMPTS
		_fail_attempt(id, "no-url")
		return
	_active = id
	_last_bytes = 0
	_no_progress_for = 0.0
	seg.received = 0
	seg.stalled = false
	seg.attempts = int(seg.attempts) + 1
	_http = HTTPRequest.new()
	_http.name = "Fetch_" + id
	_http.use_threads = false
	_http.accept_gzip = false
	_http.download_chunk_size = 262144
	add_child(_http)
	_http.request_completed.connect(_on_completed.bind(id))
	var err:= _http.request(url)
	_set_state(id, "loading")
	if err != OK:
		_fail_attempt(id, "request-%d" % err)


func _absolute_url(path: String) -> String:
	if path.is_empty():
		return ""
	if path.begins_with("http://") or path.begins_with("https://"):
		return path
	if not OS.has_feature("web"):
		return ""
	var origin: Variant = JavaScriptBridge.eval("window.location.origin", true)
	if origin == null or str(origin).is_empty() or str(origin) == "null":
		return ""
	return str(origin) + path


func _on_completed(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray, id: String) -> void :
	if id != _active:
		return
	var seg: Dictionary = _segments[id]
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		_fail_attempt(id, "http-%d-%d" % [result, code])
		return
	if body.size() != int(seg.bytes) or _sha256(body) != str(seg.sha256):
		_fail_attempt(id, "integrity")
		return
	DirAccess.make_dir_recursive_absolute(_cache_dir)
	var path:= _cache_dir.path_join("%s-%s.pck" % [id, str(seg.sha256).left(12)])
	var f:= FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		_fail_attempt(id, "write")
		return
	f.store_buffer(body)
	f.close()
	body = PackedByteArray()
	if not ProjectSettings.load_resource_pack(path, false) or not _files_present(seg.files):
		_fail_attempt(id, "mount")
		return
	_clear_http()
	_active = ""
	seg.received = int(seg.bytes)
	_demanded.erase(id)
	_order.erase(id)
	seg.recover_in = 0.0
	seg.failing = false
	seg.failing_since = 0
	seg.warned = false
	if int(seg.get("recoveries", 0)) > 0 or int(seg.attempts) > 1:
		print("ContentStream: segment %s recovered on attempt %d" % [id, int(seg.attempts)])
	_set_state(id, "ready")
	if id == CJK_SEGMENT:
		_apply_cjk_font()
	progress_changed.emit(id, int(seg.bytes), int(seg.bytes))
	var audio:= get_node_or_null("/root/AudioDirector")
	if audio != null:
		audio.call("refresh_cues")
	segment_ready.emit(id)


func _fail_attempt(id: String, reason: String) -> void :
	var seg: Dictionary = _segments[id]
	var now:= Time.get_ticks_msec()
	if not bool(seg.get("failing", false)):
		seg.failing = true
		seg.failing_since = now
	var failing_sec:= float(now - int(seg.failing_since)) / 1000.0
	seg.error = reason
	seg.stalled = false
	if id == _active:
		_clear_http()
		_active = ""
	_publish_status()
	if int(seg.attempts) >= MAX_AUTO_ATTEMPTS:


		var permanent:= reason == "no-url"
		seg.recoveries = int(seg.get("recoveries", 0)) + 1
		seg.recover_in = -1.0 if permanent else minf(RECOVER_BASE_SEC * pow(2.0, float(seg.recoveries) - 1.0), RECOVER_MAX_SEC)
		_retry_wait = maxf(_retry_wait, QUEUE_BREATHER_SEC)
		if not bool(seg.get("warned", false)) and (permanent or failing_sec >= WARN_AFTER_SEC):


			seg.warned = true
			push_warning("ContentStream: segment %s unavailable for %.0fs (%s)%s" % [
				id, failing_sec, reason, "" if permanent else "; still retrying in the background"])
		else:
			print("ContentStream: segment %s paused after %d failures (%s); recovery in %.0fs" % [
				id, int(seg.recoveries) + MAX_AUTO_ATTEMPTS - 1, reason, 
				minf(float(seg.recover_in), DEMAND_RECOVER_SEC) if _demanded.has(id) else float(seg.recover_in)])
		_set_state(id, "failed")
	else:
		print("ContentStream: segment %s attempt %d failed (%s); retrying" % [id, int(seg.attempts), reason])
		_retry_wait = minf(pow(2.0, float(seg.attempts)), RETRY_MAX_SEC)
		_set_state(id, "queued")


func _cancel_active(new_state: String) -> void :
	if _active.is_empty():
		return
	var id:= _active
	_clear_http()
	_active = ""
	var seg: Dictionary = _segments[id]
	seg.received = 0
	seg.attempts = maxi(0, int(seg.attempts) - 1)
	_set_state(id, new_state)


func _clear_http() -> void :
	if _http != null:
		_http.cancel_request()
		_http.queue_free()
		_http = null


func _set_state(id: String, new_state: String) -> void :
	if str(_segments[id].state) == new_state:
		return
	_segments[id].state = new_state
	segment_state_changed.emit(id, new_state)
	_publish_status()




func _publish_status() -> void :
	if not OS.has_feature("web"):
		return
	var out:= {}
	for id: String in _segments:
		var seg: Dictionary = _segments[id]
		out[id] = {"state": seg.state, "received": seg.received, "bytes": seg.bytes, "attempts": seg.attempts, "error": seg.error}
	out["_hot"] = _hot
	JavaScriptBridge.eval("globalThis.__gdgSegments = " + JSON.stringify(out) + ";", true)


func _files_present(files: Array) -> bool:
	if files.is_empty():
		return false
	for f: Variant in files:
		if not ResourceLoader.exists(str(f)):
			return false
	return true


func _sha256(bytes: PackedByteArray) -> String:
	var ctx:= HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(bytes)
	return ctx.finish().hex_encode()
