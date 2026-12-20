extends SceneTree
## Integrated M2 scene/shift/save checkpoints. Synthetic events; no visual testing.
## Uses an isolated temporary save under user://, never the default player save.
const DailyScene = preload("res://scenes/day_loop.tscn")
const Daily = preload("res://scripts/daily_model.gd")
const Shift = preload("res://scripts/shift_model.gd")

var checks := 0
var failures := 0
var test_path := ""
var screen: Control

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: ", description)

func _key(target: Control, code: Key, down: bool = true) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = down
	target._input(event)

func _mouse(target: Control, position: Vector2) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = target.get_global_transform_with_canvas() * position
	event.pressed = true
	target._input(event)

func _open() -> void:
	screen = DailyScene.instantiate()
	screen.save_path = test_path
	root.add_child(screen)
	await process_frame

func _close() -> void:
	screen.queue_free()
	await process_frame
	screen = null

func _run() -> void:
	test_path = "user://third_shift_m2_test_%d.json" % Time.get_ticks_usec()
	await _open()
	_check(screen.daily.phase == Daily.Phase.HOME and screen.daily.day == 1, "Fresh M2 scene opens on evening of day one")
	_key(screen, KEY_2)
	_check(screen.daily.phase == Daily.Phase.COMMUTE, "Home number key chooses second option")
	_check(screen.daily.phase == Daily.Phase.COMMUTE and screen.daily.money == 11, "Preparations debit exactly once")
	_mouse(screen, Vector2(700, 160))
	_check(screen.daily.phase == Daily.Phase.DINER, "Mouse opens optional diner screen")
	_mouse(screen, Vector2(700, 271))
	_check(screen.daily.phase == Daily.Phase.SHIFT, "Mouse accepts second diner order")
	await process_frame
	_check(screen.station != null and screen.daily.phase == Daily.Phase.SHIFT, "Actual M1 scene embedded when leaving diner")
	_check(screen.daily.money == 9, "Coffee purchase charged once")
	if screen.station == null:
		_finish()
		return
	var before_focus: float = screen.daily.focus
	var before_health: float = screen.daily.health
	_check(screen.station.campaign_mode, "Embedded station configured for campaign return")
	_check(screen.station.campaign_arrival_text == screen.daily.feedback and not screen.daily.feedback.is_empty(), "Diner response remains visible on arrival")
	_check(is_equal_approx(screen.station.model.focus, before_focus) and is_equal_approx(screen.station.model.health, before_health), "M1 starts with daily stats")
	_check(not screen.choose_option("bar"), "Morning choices are blocked while station active")
	_check(FileAccess.file_exists(test_path), "Safe pre-shift checkpoint exists")

	await _close()
	await _open()
	_check(screen.daily.phase == Daily.Phase.SHIFT and screen.station != null, "Reopen returns to pre-shift checkpoint")
	if screen.station == null:
		_finish()
		return
	var station: Control = screen.station
	station.set_process(false) # Advance genuine M1 rules deterministically.
	var shift: Shift = station.model
	_check(shift.phase == Shift.Phase.READY and shift.completed_parts == 0, "Restored shift starts fresh, not mid-shift")
	_check(is_equal_approx(shift.focus, before_focus) and is_equal_approx(shift.health, before_health), "Carried stats restored")
	_key(station, KEY_ENTER)
	_check(shift.phase == Shift.Phase.WORK, "Campaign clock-in works")
	for bolt in range(4):
		_key(station, KEY_1 + bolt)
		_key(station, KEY_SPACE)
		shift.advance(shift.target_seconds())
		_key(station, KEY_SPACE, false)
	_check(shift.completed_parts == 1 and shift.correct_bolts == 4, "Assembly interaction still works in campaign")
	_key(station, KEY_B)
	_check(shift.phase == Shift.Phase.BREAK, "Smoke break works in campaign")
	shift.advance(shift.remaining)
	_check(shift.phase == Shift.Phase.RESULTS, "Campaign station reaches original results")
	var earned: int = shift.result()["total_pay"]
	var after_focus: float = shift.focus
	var after_health: float = shift.health
	var pre_pay: int = screen.daily.money
	_key(station, KEY_ENTER)
	await process_frame
	_check(screen.station == null and screen.daily.phase == Daily.Phase.MORNING, "Result acknowledgment returns to morning UI")
	_check(screen.daily.money == pre_pay + earned, "Exactly one shift payment credited")
	_check(is_equal_approx(screen.daily.focus, after_focus) and is_equal_approx(screen.daily.health, after_health), "Work and smoke consequences carried to morning")
	_check(not screen.daily.settle_shift(shift), "Duplicate settlement rejected")
	var morning_money: int = screen.daily.money
	await _close()
	await _open()
	_check(screen.daily.phase == Daily.Phase.MORNING and screen.station == null, "Reopen resumes paid morning checkpoint")
	_check(screen.daily.money == morning_money, "Resume cannot credit same shift again")
	_check(screen.choose_option("liquor_store") and screen.daily.phase == Daily.Phase.STORE, "After-work choice opens Super-K")
	_check(screen.daily.money == morning_money, "Store arrival is free")
	_check(screen.location_scene.avatar.character_id == "ray", "Store scene uses the designed clerk")
	_check(screen.choose_option("store_bottle") and screen.daily.phase == Daily.Phase.REST, "Purchase advances to rest")
	_check(screen.daily.money == morning_money - 6, "After-work purchase carried")
	_check(screen.choose_option("sleep"), "Daytime sleep accepted")
	_check(screen.daily.phase == Daily.Phase.HOME and screen.daily.day == 2, "Cycle repeats next evening")
	var day_two_money: int = screen.daily.money
	var day_two_health: float = screen.daily.health
	await _close()
	await _open()
	_check(screen.daily.day == 2 and screen.daily.phase == Daily.Phase.HOME, "Day-two checkpoint restored")
	_check(screen.daily.money == day_two_money and is_equal_approx(screen.daily.health, day_two_health), "Money and health persist across app sessions")
	_key(screen, KEY_N)
	_check(screen.confirm_reset, "New game requires explicit confirmation")
	_key(screen, KEY_1)
	_check(screen.confirm_reset and screen.daily.day == 2 and screen.daily.phase == Daily.Phase.HOME, "Confirmation blocks routine choices")
	_key(screen, KEY_ESCAPE)
	_check(not screen.confirm_reset and screen.daily.day == 2 and screen.daily.money == day_two_money, "Cancel new game preserves current campaign")
	_key(screen, KEY_N)
	_key(screen, KEY_ENTER)
	_check(screen.daily.phase == Daily.Phase.HOME and screen.daily.day == 1 and screen.daily.money == 12, "Confirmed new game resets campaign")
	await _close()
	await _open()
	_check(screen.daily.day == 1 and screen.daily.money == 12, "New game checkpoint persists")
	_check(screen.choose_option("skip_prep") and screen.choose_option("go_to_work"), "Diner can be bypassed")
	await process_frame
	_check(screen.station != null and screen.daily.phase == Daily.Phase.SHIFT, "Direct-to-work route embeds station")
	await _close()
	# Invalid checkpoint recovery: preserve the old bytes until a deliberate choice.
	var broken_save := FileAccess.open(test_path, FileAccess.WRITE)
	if broken_save == null:
		_check(false, "Could not create isolated invalid checkpoint")
		_finish()
		return
	broken_save.store_string("invalid json")
	broken_save.close()
	await _open()
	_check(screen.daily.phase == Daily.Phase.HOME and screen.daily.day == 1, "Invalid checkpoint falls back to fresh start")
	_check(screen.save_status.begins_with("Invalid"), "Invalid checkpoint shows feedback")
	_check(FileAccess.get_file_as_string(test_path) == "invalid json", "Invalid checkpoint not overwritten at launch")
	_check(screen.choose_option("skip_prep"), "Deliberate choice saves fresh checkpoint")
	await _close()
	await _open()
	_check(screen.daily.phase == Daily.Phase.COMMUTE, "Fresh checkpoint restores after invalid-save recovery")
	await _close()
	_finish()

func _finish() -> void:
	if is_instance_valid(screen):
		screen.queue_free()
	if FileAccess.file_exists(test_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	print("Daily loop scene: %d checks, %d failures." % [checks, failures])
	quit(0 if failures == 0 else 1)
