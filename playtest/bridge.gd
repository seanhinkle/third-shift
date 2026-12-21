extends Node
## Loaded only in the staged --playtest export, never in the release project.
var _callback: JavaScriptObject
var _api: JavaScriptObject
var _open := false
var _was_paused := false
var _clock := 0.0
var _last_event := ""
var _events: Array[Dictionary] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not OS.has_feature("web") or not OS.has_feature("playtest"):
		return
	JavaScriptBridge.eval("""
	window.ThirdShiftPlaytest = {
	 pending: new Map(), serial: 0, native: null,
	 install(fn) { this.native = fn; },
	 capture() {
	  return new Promise((resolve, reject) => {
	   const id = ++this.serial;
	   const timer = setTimeout(() => { this.pending.delete(id); reject(new Error('The game did not capture a frame. Try again.')); }, 8000);
	   this.pending.set(id, {resolve, reject, timer});
	   this.native('capture', id);
	  });
	 },
	 complete(id, json) {
	  const p = this.pending.get(id); if (!p) return;
	  clearTimeout(p.timer); this.pending.delete(id);
	  p.resolve(JSON.parse(json));
	 },
	 resume() { this.native('resume', 0); },
	 requestPanel() { window.parent.postMessage({type:'third-shift:feedback'}, window.location.origin); }
	};
	""")
	_callback = JavaScriptBridge.create_callback(_on_browser)
	_api = JavaScriptBridge.get_interface("ThirdShiftPlaytest")
	_api.install(_callback)

func _process(delta: float) -> void:
	if _open:
		return
	_clock += delta
	if _clock < 0.25:
		return
	_clock = 0.0
	var state := context()
	if state.is_empty():
		return
	var shift: Dictionary = state.get("shift", {})
	var event := {
		"at_ms": Time.get_ticks_msec(), "screen": state.get("screen", ""),
		"feedback": state.get("daily", {}).get("feedback", ""),
		"shift_feedback": shift.get("feedback", ""),
		"parts": shift.get("completed_parts", 0), "active_bolt": shift.get("active_bolt", -1),
		"shift_phase": shift.get("phase", "")
	}
	var signature := event.duplicate()
	signature.erase("at_ms")
	var serialized := JSON.stringify(signature)
	if serialized != _last_event:
		_last_event = serialized
		_events.append(event)
		if _events.size() > 30:
			_events.pop_front()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F8 and _api != null:
		get_viewport().set_input_as_handled()
		_api.requestPanel()

func _on_browser(args: Array) -> void:
	if args.is_empty():
		return
	if str(args[0]) == "resume":
		set_feedback_open(false)
	elif str(args[0]) == "capture" and args.size() > 1:
		var captured := context()
		set_feedback_open(true)
		await RenderingServer.frame_post_draw
		var png := get_viewport().get_texture().get_image().save_png_to_buffer()
		_api.complete(int(args[1]), JSON.stringify({"context": captured, "screenshot": Marshalls.raw_to_base64(png)}))

func set_feedback_open(value: bool) -> void:
	if value == _open:
		return
	if value:
		_was_paused = get_tree().paused
		_open = true
		get_tree().paused = true
	else:
		# Typing or releasing Space in the panel cannot finish an old wrench hold.
		var scene := get_tree().current_scene
		if scene != null:
			var station: Variant = scene.get("station")
			if is_instance_valid(station):
				station.model.cancel_hold()
				station.source = ""
		_open = false
		get_tree().paused = _was_paused

func context() -> Dictionary:
	var scene := get_tree().current_scene
	if scene == null or scene.get("daily") == null:
		return {}
	var daily: Variant = scene.get("daily")
	var result := {
		"schema_version": 1,
		"captured_at": Time.get_datetime_string_from_system(true) + "Z",
		"engine": Engine.get_version_info().string,
		"screen": daily.phase_title(), "screen_key": daily.PHASE_KEYS[daily.phase],
		"description": daily.phase_description(), "daily": daily.snapshot(),
		"choices": daily.choices(), "recent_events": _events.duplicate(true)
	}
	if FileAccess.file_exists("res://playtest/build.json"):
		result["build"] = JSON.parse_string(FileAccess.get_file_as_string("res://playtest/build.json"))
	if scene.has_method("detail_context"):
		result["scene_details"] = scene.detail_context()
	var station: Variant = scene.get("station")
	if is_instance_valid(station):
		var m: Variant = station.model
		result["shift"] = {
			"phase": ["READY", "WORK", "BREAK", "RESULTS"][m.phase], "paused": m.paused,
			"remaining": m.remaining, "duration": m.duration,
			"focus": m.focus, "health": m.health, "completed_parts": m.completed_parts,
			"correct_bolts": m.correct_bolts, "shipped_bolts": m.shipped_bolts,
			"bolts": m.bolts.duplicate(), "active_bolt": m.active_bolt, "held_seconds": m.held_seconds,
			"break_used": m.break_used, "break_remaining": m.break_remaining,
			"feedback": m.feedback, "break_dialogue": m.break_dialogue,
			"result": m.result(), "selected": station.selected
		}
	return result

func _exit_tree() -> void:
	if _open:
		get_tree().paused = _was_paused
