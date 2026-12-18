extends SceneTree
## Synthetic station event routing test; does not drive real hardware or render pixels.
## godot --headless --path . --script res://tests/test_station_input.gd
const StationScene = preload("res://scenes/station.tscn")
const Model = preload("res://scripts/shift_model.gd")

var station: Control
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: ", description)

func _key(code: Key, down: bool = true, repeated: bool = false) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = down
	event.echo = repeated
	station._input(event)

func _mouse(position: Vector2, down: bool = true) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = station.get_global_transform_with_canvas() * position
	event.pressed = down
	station._input(event)

func _run() -> void:
	station = StationScene.instantiate()
	root.add_child(station)
	station.set_process(false) # Advance the real model deterministically below.
	var model: Model = station.model
	_check(model.phase == Model.Phase.READY, "Root scene initially awaits clock-in")
	_mouse(Vector2(478, 384))
	_check(model.phase == Model.Phase.WORK, "Mouse clock-in starts shift")
	_mouse(Vector2(224, 242))
	_check(model.active_bolt == 0, "Mouse starts hold on the targeted bolt")
	_key(KEY_SPACE)
	_check(model.active_bolt == 0, "Mixed input cannot replace an active hold")
	_key(KEY_SPACE, false)
	_check(model.active_bolt == 0, "Keyboard release cannot finish mouse hold")
	model.advance(model.target_seconds())
	_mouse(Vector2(615, 70), false)
	_check(model.bolts[0] == 1, "Mouse releases original bolt when dragged away")
	for i in range(1, 4):
		_key(KEY_1 + i)
		_key(KEY_SPACE)
		model.advance(model.target_seconds())
		_key(KEY_SPACE, false)
	_check(model.completed_parts == 1 and model.correct_bolts == 4, "Keyboard finishes one accurate part")
	_key(KEY_SPACE)
	_check(model.active_bolt == 0, "Keyboard can start next component")
	_mouse(Vector2(800, 480))
	_check(model.paused and model.active_bolt == -1, "Mouse pause cancels unfinished hold")
	var remaining := model.remaining
	model.advance(2.0)
	_check(is_equal_approx(remaining, model.remaining), "Pause freezes clock")
	_key(KEY_ENTER)
	_check(not model.paused, "Enter resumes shift")
	_mouse(Vector2(800, 430))
	_check(model.phase == Model.Phase.BREAK and model.break_used, "Mouse break button starts break")
	_key(KEY_SPACE)
	_check(model.active_bolt == -1, "Assembly input cannot act during break")
	model.advance(model.break_remaining)
	_check(model.phase == Model.Phase.WORK, "Same model clock returns to work")
	model.advance(model.remaining)
	_check(model.phase == Model.Phase.RESULTS and model.completed_parts == 1, "Bell brings up stable results")
	_mouse(Vector2(480, 452))
	_check(model.phase == Model.Phase.WORK and model.completed_parts == 0 and not model.break_used, "Results restart resets shift")
	_key(KEY_SPACE)
	model.advance(model.target_seconds() * 0.5)
	station._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	_check(model.paused and model.active_bolt == -1 and station.source.is_empty(), "Losing application focus pauses and cancels input ownership")
	remaining = model.remaining
	model.advance(4.0)
	_check(is_equal_approx(remaining, model.remaining), "Focus loss freezes the shift clock")
	_key(KEY_SPACE, false)
	_check(model.bolts[0] == -1 and model.completed_parts == 0, "A stale release after focus loss cannot fasten a bolt")
	station._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	_check(model.paused, "Regaining focus requires explicit resume")
	_key(KEY_ENTER, true, true)
	_check(model.paused, "Key-repeat echo cannot resume a paused shift")
	_key(KEY_ENTER)
	_key(KEY_SPACE, true, true)
	_check(model.active_bolt == -1, "Key-repeat echo cannot begin a wrench hold")
	_key(KEY_SPACE)
	model.advance(model.target_seconds() * 0.5)
	var held := model.held_seconds
	_key(KEY_SPACE, true, true)
	_check(is_equal_approx(held, model.held_seconds), "Key-repeat echo cannot restart a wrench timer")
	model.advance(model.target_seconds() - model.held_seconds)
	_key(KEY_SPACE, false)
	_check(model.bolts[0] == 1, "Normal key release still fastens after ignored repeat input")
	_key(KEY_B)
	station._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	var break_remaining := model.break_remaining
	model.advance(2.0)
	_check(model.phase == Model.Phase.BREAK and model.paused and is_equal_approx(model.break_remaining, break_remaining), "Focus loss also freezes an in-progress smoke break")
	_key(KEY_ENTER)
	model.advance(break_remaining)
	_check(model.phase == Model.Phase.WORK and not model.paused, "An explicitly resumed break returns to work normally")
	print("Station input: %d checks, %d failures." % [checks, failures])
	station.queue_free()
	quit(0 if failures == 0 else 1)
