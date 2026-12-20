extends SceneTree
const DailyScene = preload("res://scenes/day_loop.tscn")
const Bridge = preload("res://playtest/bridge.gd")
var checks := 0
var failures := 0
func _initialize() -> void:
	call_deferred("_run")
func _check(value: bool, label: String) -> void:
	checks += 1
	if not value:
		failures += 1
		printerr("FAIL: ", label)
func _run() -> void:
	var screen: Control = DailyScene.instantiate()
	screen.saving_enabled = false
	root.add_child(screen)
	current_scene = screen
	var bridge := Bridge.new()
	root.add_child(bridge)
	await process_frame
	var before: Dictionary = screen.daily.snapshot()
	var captured := bridge.context()
	_check(captured["screen_key"] == "HOME" and captured["daily"] == before, "Capture describes the actual home screen")
	_check(captured["choices"].size() == 3 and captured["description"] == screen.daily.phase_description(), "Capture contains visible choices and dialogue")
	captured["daily"]["money"] = 99999
	_check(screen.daily.snapshot() == before, "Captured state is a copy and cannot mutate campaign values")
	bridge.set_feedback_open(true)
	_check(paused, "Feedback pauses the scene tree")
	bridge.set_feedback_open(true)
	bridge.set_feedback_open(false)
	_check(not paused and screen.daily.snapshot() == before, "Repeated opening restores the original pause and unchanged campaign")
	screen.choose_option("skip_prep")
	screen.choose_option("go_to_work")
	await process_frame
	var station: Control = screen.station
	station.model.start()
	station.model.begin_hold(0)
	station.model.advance(0.2)
	var remaining: float = station.model.remaining
	var held: float = station.model.held_seconds
	var focus: float = station.model.focus
	before = screen.daily.snapshot()
	captured = bridge.context()
	_check(captured["shift"]["phase"] == "WORK" and captured["shift"]["active_bolt"] == 0, "Capture includes the active assembly operation")
	_check(captured["shift"]["held_seconds"] == held and captured["shift"]["remaining"] == remaining, "Capture preserves exact hold and shift clock")
	bridge.set_feedback_open(true)
	await create_timer(0.12, true).timeout
	_check(station.model.remaining == remaining and station.model.focus == focus and station.model.held_seconds == held, "Typing time cannot consume shift, focus or torque time")
	var key := InputEventKey.new()
	key.keycode = KEY_SPACE
	key.pressed = false
	Input.parse_input_event(key)
	await process_frame
	_check(station.model.shipped_bolts == 0 and station.model.completed_parts == 0, "Panel key release cannot fasten a bolt")
	bridge.set_feedback_open(false)
	_check(not paused and station.model.active_bolt == -1 and station.source == "", "Resume safely cancels an unfinished hold")
	_check(screen.daily.snapshot() == before and station.model.remaining == remaining, "Feedback cannot grant pay, change condition or advance the campaign")
	station.model.set_paused(true)
	bridge.set_feedback_open(true)
	bridge.set_feedback_open(false)
	_check(station.model.paused, "An already manually paused station stays paused")
	for i in range(40):
		screen.daily.feedback = str(i)
		bridge._process(0.3)
	_check(bridge.context()["recent_events"].size() == 30, "Recent game events are bounded")
	bridge.set_feedback_open(true)
	bridge.queue_free()
	await process_frame
	_check(not paused, "Removing the test bridge releases its scene pause")
	screen.queue_free()
	await process_frame
	print("Playtest bridge: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
