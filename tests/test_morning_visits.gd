extends SceneTree
## Genuine daily/shift routes, migration, conversation persistence and scene I/O.
## The scene test uses its own temporary file, never the default player save.
const Daily = preload("res://scripts/daily_model.gd")
const DailyScene = preload("res://scenes/day_loop.tscn")
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", label)

func _choose(model: Daily, id: String) -> void:
	_check(model.choose(id), "Choose " + id)

func _settle(model: Daily) -> void:
	var shift := model.make_shift()
	_check(shift != null and shift.start(), "Start genuine shift")
	shift.advance(shift.duration)
	_check(model.settle_shift(shift), "Settle genuine shift exactly once")
	_check(not model.settle_shift(shift), "A later visit cannot collect pay again")

func _morning() -> Daily:
	var model := Daily.new()
	_choose(model, "skip_prep")
	_choose(model, "go_to_work")
	_settle(model)
	return model

func _reject(model: Daily, bad: Dictionary, label: String) -> void:
	var before := model.snapshot()
	_check(not model.restore(bad) and model.snapshot() == before, label)

func _run() -> void:
	for spec in [["bar", Daily.Phase.BAR, "bar_chat", "bar_drink", "leave_bar", 4, -10.0, -4.0], ["liquor_store", Daily.Phase.STORE, "store_chat", "store_bottle", "leave_store", 6, -8.0, -5.0]]:
		var model := _morning()
		var before := model.snapshot()
		_choose(model, spec[0])
		_check(model.phase == spec[1] and model.money == before["money"] and model.focus == before["focus"] and model.health == before["health"], "Arrival changes no wallet or condition")
		_choose(model, spec[2])
		_check(model.phase == spec[1] and model.money == before["money"] and model.focus == before["focus"] and model.health == before["health"], "Conversation stays in venue and cannot farm stats")
		var talked := model.snapshot()
		_check(not model.choose(spec[2]) and model.snapshot() == talked, "Repeated talk input is rejected without side effects")
		var reopened := Daily.new()
		_check(reopened.restore(JSON.parse_string(JSON.stringify(talked))), "Visit JSON checkpoint restores")
		_check(reopened.phase == spec[1] and not reopened.can_choose(spec[2]), "Reload preserves venue and used conversation")
		_choose(reopened, spec[3])
		_check(reopened.phase == Daily.Phase.REST and reopened.money == before["money"] - spec[5], "Only a purchase debits the existing price")
		_check(is_equal_approx(reopened.focus, maxf(0.0, before["focus"] + spec[6])) and is_equal_approx(reopened.health, maxf(0.0, before["health"] + spec[7])), "Purchase preserves the existing condition effects")
		var purchased := reopened.snapshot()
		_check(not reopened.choose(spec[3]) and reopened.snapshot() == purchased, "Duplicate purchase cannot double charge")
		_check(reopened.snapshot()["used_choices"].is_empty(), "Leaving clears visit-local conversation state")
		var poor := _morning()
		poor.money = 0
		_choose(poor, spec[0])
		_choose(poor, spec[2])
		_check(not poor.choose(spec[3]) and poor.money == 0, "Unaffordable purchase stays blocked after free chat")
		_choose(poor, spec[4])
		_check(poor.phase == Daily.Phase.REST and poor.money == 0, "Free exit remains available with no money")
		_choose(poor, "sleep")
		_choose(poor, "skip_prep")
		_choose(poor, "go_to_work")
		_settle(poor)
		_choose(poor, spec[0])
		_check(poor.can_choose(spec[2]), "Conversation becomes available on the next visit")

	# Migrate every original v1 phase from actual valid routes; IDs 0-5 stay put.
	var legacy := Daily.new()
	var checkpoints: Array = [legacy.snapshot()]
	_choose(legacy, "skip_prep")
	checkpoints.append(legacy.snapshot())
	_choose(legacy, "diner")
	checkpoints.append(legacy.snapshot())
	_choose(legacy, "leave_diner")
	checkpoints.append(legacy.snapshot())
	_settle(legacy)
	checkpoints.append(legacy.snapshot())
	_choose(legacy, "go_home")
	checkpoints.append(legacy.snapshot())
	for saved: Dictionary in checkpoints:
		saved["version"] = 1
		saved.erase("used_choices")
		var migrated := Daily.new()
		_check(migrated.restore(JSON.parse_string(JSON.stringify(saved))), "Original v1 phase %s migrates" % saved["phase"])
		_check(migrated.phase == saved["phase"] and migrated.money == saved["money"] and migrated.day == saved["day"] and migrated.feedback == saved["feedback"], "Migration preserves checkpoint values")
		_check(migrated.snapshot()["version"] == Daily.SAVE_VERSION and migrated.snapshot()["used_choices"].is_empty(), "Next write uses current schema with empty visit state")
	var visit := _morning()
	_choose(visit, "bar")
	_choose(visit, "bar_chat")
	for used: Variant in [null, {}, ["bar_chat", "bar_chat"], ["store_chat"], ["bar_drink"], [3], ["unknown"]]:
		var bad := visit.snapshot()
		bad["used_choices"] = used
		_reject(visit, bad, "Invalid conversation checkpoint is rejected atomically")
	var missing := visit.snapshot()
	missing.erase("used_choices")
	_reject(visit, missing, "A v2 checkpoint requires visit state")
	var wrong_version := visit.snapshot()
	wrong_version["version"] = 1
	_reject(visit, wrong_version, "New phase IDs are invalid in an old-version file")
	var unpaid := visit.snapshot()
	unpaid["last_shift"] = {}
	_reject(visit, unpaid, "Cannot restore a morning visit without a settled shift")
	for field in ["cost", "focus_delta", "health_delta"]:
		var candidate := visit.config.duplicate(true)
		candidate["screens"]["BAR"]["choices"][1][field] = 1
		_check(not Daily._valid_config(candidate), "A conversation loop cannot change " + field)
	var trap := visit.config.duplicate(true)
	trap["screens"]["BAR"]["choices"].remove_at(2)
	_check(not Daily._valid_config(trap), "A free conversation does not substitute for a free exit")

	# Actual four-day routines: the first three authored days differ, then hold.
	for route in [["bar", "bar_chat", "leave_bar"], ["liquor_store", "store_chat", "leave_store"]]:
		var model := Daily.new()
		var diner_lines: Array[String] = []
		var venue_lines: Array[String] = []
		for day in range(1, 5):
			_choose(model, "skip_prep")
			_choose(model, "diner")
			diner_lines.append(model.phase_description())
			_choose(model, "just_coffee")
			_settle(model)
			_choose(model, route[0])
			_choose(model, route[1])
			venue_lines.append(model.feedback)
			_choose(model, route[2])
			_choose(model, "sleep")
		_check(diner_lines[0] != diner_lines[1] and diner_lines[1] != diner_lines[2] and diner_lines[2] == diner_lines[3], "Diner changes over three days without looping back")
		_check(venue_lines[0] != venue_lines[1] and venue_lines[1] != venue_lines[2] and venue_lines[2] == venue_lines[3], "Venue conversation changes, then holds the last authored day")

	# Actual scene checkpoint reload into a visited venue, with a temporary save.
	var path := "user://third_shift_visits_test_%d.json" % Time.get_ticks_usec()
	var screen: Control = DailyScene.instantiate()
	screen.saving_enabled = false
	screen.save_path = path
	root.add_child(screen)
	await process_frame
	screen.choose_option("skip_prep")
	screen.choose_option("go_to_work")
	await process_frame
	screen.station.model.start()
	screen.station.model.advance(screen.station.model.duration)
	screen.station._acknowledge_results()
	await process_frame
	screen.saving_enabled = true
	_check(screen.choose_option("bar"), "Scene opens White Horse")
	_check(screen.location_scene.visible and screen.location_scene.avatar.character_id == "joan", "White Horse uses the existing bartender rig")
	_check(screen.choose_option("bar_chat"), "Scene plays the optional conversation")
	screen.queue_free()
	await process_frame
	screen = DailyScene.instantiate()
	screen.save_path = path
	root.add_child(screen)
	await process_frame
	_check(screen.daily.phase == Daily.Phase.BAR and not screen.daily.can_choose("bar_chat"), "File reload returns to the venue after its conversation")
	_check(screen.location_scene.visible and screen.location_scene.avatar.character_id == "joan", "Reload restores the correct scene and speaker")
	screen.confirm_reset = true
	screen._sync_portraits()
	_check(not screen.location_scene.visible, "Venue cannot draw above reset confirmation")
	screen.confirm_reset = false
	screen._sync_portraits()
	_check(not screen.location_scene.set_location("MISSING") and screen.location_scene.location_key == "BAR", "Bad location requests preserve the view")
	screen.choose_option("leave_bar")
	_check(screen.daily.phase == Daily.Phase.REST and not screen.location_scene.visible, "Leaving returns to the bedroom and hides the venue")
	var second_click := InputEventMouseButton.new()
	second_click.button_index = MOUSE_BUTTON_LEFT
	second_click.pressed = true
	second_click.double_click = true
	second_click.position = Vector2(700, 160)
	screen._input(second_click)
	_check(screen.daily.phase == Daily.Phase.REST, "A second double-click press cannot select the next scene's sleep option")
	screen.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("Morning visits: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
