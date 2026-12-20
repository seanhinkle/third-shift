extends SceneTree
## Deterministic M2 campaign tests; no scene, save files, or hardware input.
## Run from the project root after import:
## godot --headless --path . --script res://tests/test_daily_model.gd
## A nonzero exit means a model expectation failed.

const Daily = preload("res://scripts/daily_model.gd")
const Shift = preload("res://scripts/shift_model.gd")

var checks: int = 0
var failures: int = 0


func _initialize() -> void:
	_test_prepare_and_routes()
	_test_diner()
	_test_affordability()
	_test_linked_shifts()
	_test_morning_choices()
	_test_snapshot_roundtrips()
	_test_bad_snapshots()
	_test_reset()
	print("Daily model: %d checks, %d failures." % [checks, failures])
	quit(0 if failures == 0 else 1)


func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: ", message)


func _near(actual: float, expected: float, message: String) -> void:
	_check(is_equal_approx(actual, expected), "%s (expected %s, got %s)" % [message, expected, actual])


func _expect_state(model: Daily, phase: int, day: int, money: int, focus: float, health: float, context: String) -> void:
	_check(model.phase == phase, context + ": phase")
	_check(model.day == day, context + ": day")
	_check(model.money == money, context + ": money")
	_near(model.focus, focus, context + ": focus")
	_near(model.health, health, context + ": health")


func _options(model: Daily, expected_ids: Array) -> void:
	var ids: Array = []
	for row: Dictionary in model.choices():
		ids.append(row["id"])
		_check(not str(row.get("label", "")).is_empty() and not str(row.get("description", "")).is_empty(), "Choice exposes label and description")
		_check(row.has("cost") and row.has("focus_delta") and row.has("health_delta"), "Choice exposes its effects")
	_check(ids.size() == expected_ids.size() and expected_ids.all(func(id): return ids.has(id)), "Only the expected choices are offered")
	_check(not model.phase_title().is_empty() and not model.phase_time().is_empty() and not model.phase_description().is_empty(), "Phase has readable title, time and scene description")


func _choose(model: Daily, id: String) -> void:
	_check(model.can_choose(id), "Available choice is enabled: " + id)
	_check(model.choose(id), "Available choice succeeds: " + id)


func _route_direct(model: Daily) -> void:
	_choose(model, "skip_prep")
	_choose(model, "go_to_work")


func _route_diner(model: Daily) -> void:
	_choose(model, "skip_prep")
	_choose(model, "diner")


func _finish_shift(shift: Shift, parts: int, take_break: bool = false) -> void:
	if shift == null:
		_check(false, "Cannot simulate a missing shift")
		return
	_check(shift.start(), "Factory shift clocks in")
	var completed := 0
	for part in range(parts):
		for bolt in range(shift.bolts.size()):
			if not shift.begin_hold(bolt):
				_check(false, "Cannot start bolt %d of part %d" % [bolt, part])
				return
			shift.advance(shift.target_seconds())
			if not shift.release_hold():
				_check(false, "Cannot finish bolt %d of part %d" % [bolt, part])
				return
		completed += 1
	_check(completed == parts and shift.completed_parts == parts, "Actual M1 mechanic ships the intended parts")
	if take_break:
		var old_health := shift.health
		var old_focus := shift.focus
		_check(shift.start_break(), "Factory smoke break is available")
		_near(shift.health, maxf(0.0, old_health - float(shift.config["smoke_health_cost"])), "Smoke break health cost")
		_near(shift.focus, minf(100.0, old_focus + float(shift.config["smoke_focus_restore"])), "Smoke break focus boost")
	shift.advance(shift.remaining)
	_check(shift.phase == Shift.Phase.RESULTS, "Shift reaches the bell")


func _at_morning() -> Daily:
	var model := Daily.new()
	_route_direct(model)
	var shift := model.make_shift()
	_finish_shift(shift, 0)
	_check(model.settle_shift(shift), "Complete zero-output shift settles base pay")
	return model


func _test_prepare_and_routes() -> void:
	print("- Evening preparation, route choice, phase guards")
	var model := Daily.new()
	_expect_state(model, Daily.Phase.HOME, 1, 12, 55.0, 100.0, "New game")
	_check(model.last_shift.is_empty(), "No settled shift at new game")
	_options(model, ["coffee_toast", "coffee_cigarette", "skip_prep"])
	_check(model.make_shift() == null, "Cannot make shift from home")
	_check(not model.can_choose("bar") and not model.choose("bar"), "A morning choice is invalid at home")
	_check(not model.choose("unknown"), "Unknown choice rejected")
	_expect_state(model, Daily.Phase.HOME, 1, 12, 55.0, 100.0, "Rejected choices do not change stats")
	_choose(model, "coffee_toast")
	_expect_state(model, Daily.Phase.COMMUTE, 1, 10, 67.0, 100.0, "Toast and coffee clamp health")
	_check(not model.choose("coffee_toast"), "Preparation cannot be repeated during commute")
	_options(model, ["diner", "go_to_work"])
	_choose(model, "go_to_work")
	_expect_state(model, Daily.Phase.SHIFT, 1, 10, 67.0, 100.0, "Direct route")
	_check(model.choices().is_empty(), "No non-factory choice while in SHIFT")
	_check(not model.choose("sleep"), "Can't skip work straight to sleep")
	model.reset()
	_choose(model, "coffee_cigarette")
	_expect_state(model, Daily.Phase.COMMUTE, 1, 11, 77.0, 97.0, "Cigarette preparation")
	model.reset()
	_route_diner(model)
	_expect_state(model, Daily.Phase.DINER, 1, 12, 55.0, 100.0, "Skipping prep and choosing diner")
	_options(model, ["breakfast", "just_coffee", "leave_diner"])


func _test_diner() -> void:
	print("- Diner costs, health/focus effects and skipping")
	var model := Daily.new()
	_choose(model, "coffee_cigarette")
	_choose(model, "diner")
	_choose(model, "breakfast")
	_expect_state(model, Daily.Phase.SHIFT, 1, 6, 92.0, 100.0, "Breakfast after smoking")
	_check(not model.feedback.is_empty(), "Diner selection produces a response")
	_check(not model.choose("breakfast"), "Cannot purchase breakfast twice")
	model.reset()
	_route_diner(model)
	_choose(model, "just_coffee")
	_expect_state(model, Daily.Phase.SHIFT, 1, 10, 63.0, 100.0, "Diner coffee")
	model.reset()
	_route_diner(model)
	_choose(model, "leave_diner")
	_expect_state(model, Daily.Phase.SHIFT, 1, 12, 55.0, 100.0, "Diner without purchase")


func _test_affordability() -> void:
	print("- Affordability, exact-price purchase and stat bounds")
	var model := Daily.new()
	model.money = 0
	_check(not model.can_choose("coffee_cigarette") and not model.choose("coffee_cigarette"), "Reject unaffordable preparation")
	_expect_state(model, Daily.Phase.HOME, 1, 0, 55.0, 100.0, "No money is not charged")
	_route_diner(model)
	_check(not model.can_choose("breakfast") and not model.choose("breakfast"), "Reject unaffordable diner breakfast")
	_check(not model.can_choose("just_coffee") and not model.choose("just_coffee"), "Reject unaffordable diner coffee")
	_choose(model, "leave_diner")
	_expect_state(model, Daily.Phase.SHIFT, 1, 0, 55.0, 100.0, "Free route always possible")
	model.reset()
	model.money = 1
	model.focus = 98.0
	model.health = 1.0
	_choose(model, "coffee_cigarette")
	_expect_state(model, Daily.Phase.COMMUTE, 1, 0, 100.0, 0.0, "Exact-price choice and both clamps")

	var morning := _at_morning()
	morning.money = 0
	_check(morning.can_choose("bar"), "A bar visit is free before deciding whether to buy")
	_check(morning.can_choose("liquor_store"), "A store visit is free before deciding whether to buy")
	_choose(morning, "go_home")
	_check(morning.money == 0 and morning.phase == Daily.Phase.REST, "Free home option remains possible")


func _test_linked_shifts() -> void:
	print("- Genuine M1 settlement, repeat prevention and multiday progression")
	var model := Daily.new()
	_choose(model, "coffee_cigarette")
	_choose(model, "diner")
	_choose(model, "breakfast")
	var shift := model.make_shift()
	_check(shift != null, "SHIFT provides a real ShiftModel")
	if shift == null:
		return
	_check(model.make_shift() == shift, "Campaign creates only one active shift")
	_near(shift.focus, model.focus, "Daily focus is the actual shift starting focus")
	_near(shift.health, model.health, "Daily health is the actual shift starting health")
	_check(not model.settle_shift(shift), "A ready shift cannot settle")
	var foreign := Shift.new()
	_finish_shift(foreign, 1)
	_check(not model.settle_shift(foreign), "Foreign completed shift cannot settle")
	_expect_state(model, Daily.Phase.SHIFT, 1, 6, 92.0, 100.0, "Rejected settlement leaves campaign unchanged")
	_finish_shift(shift, int(shift.config["production_quota"]), true)
	var result := shift.result()
	_check(result["production_pay"] > 0 and result["quality_bonus"] > 0, "Actual production and accuracy earn both M1 rewards")
	_check(model.settle_shift(shift), "Owned completed shift settles")
	var after_pay: int = 6 + int(result["total_pay"])
	_expect_state(model, Daily.Phase.MORNING, 1, after_pay, shift.focus, shift.health, "Morning includes exact M1 pay and final stats")
	var summary := model.last_shift
	_check(summary.get("parts") == shift.completed_parts and summary.get("total_pay") == result["total_pay"] and summary.get("quality_bonus") == result["quality_bonus"], "Summary preserves parts and pay breakdown")
	_near(float(summary.get("accuracy", -1.0)), shift.accuracy(), "Summary preserves exact accuracy")
	_check(summary.get("break_used") == true, "Summary records smoke break")
	_check(not model.settle_shift(shift), "Same shift cannot be credited twice")
	_check(model.make_shift() == null, "Morning cannot create a fresh factory shift")
	_check(model.money == after_pay, "Repeated settlement never adds money")
	_choose(model, "bar")
	_expect_state(model, Daily.Phase.BAR, 1, after_pay, shift.focus, shift.health, "Bar arrival is free")
	_choose(model, "bar_drink")
	_expect_state(model, Daily.Phase.REST, 1, after_pay - 4, maxf(0.0, shift.focus - 10.0), maxf(0.0, shift.health - 4.0), "Bar stop")
	var sleep_focus := minf(100.0, model.focus + 35.0)
	var sleep_health := minf(100.0, model.health + 2.0)
	_choose(model, "sleep")
	_expect_state(model, Daily.Phase.HOME, 2, after_pay - 4, sleep_focus, sleep_health, "Day 2 after sleep")
	_check(not model.choose("sleep"), "Day cannot be advanced by repeating sleep at home")
	_route_direct(model)
	var shift2 := model.make_shift()
	_check(shift2 != null and shift2 != shift, "Next shift is a separate instance")
	if shift2 == null:
		return
	_check(not model.settle_shift(shift), "Previous day's shift cannot be credited on day 2")
	_near(shift2.focus, sleep_focus, "Day 2 uses persisted focus")
	_near(shift2.health, sleep_health, "Day 2 uses persisted health")
	_finish_shift(shift2, 1)
	var pay2 := int(shift2.result()["total_pay"])
	_check(model.settle_shift(shift2), "Day 2 settles once")
	_expect_state(model, Daily.Phase.MORNING, 2, after_pay - 4 + pay2, shift2.focus, shift2.health, "Day 2 payout")
	_choose(model, "liquor_store")
	_expect_state(model, Daily.Phase.STORE, 2, after_pay - 4 + pay2, shift2.focus, shift2.health, "Store arrival is free")
	_choose(model, "store_bottle")
	_expect_state(model, Daily.Phase.REST, 2, after_pay - 4 + pay2 - 6, maxf(0.0, shift2.focus - 8.0), maxf(0.0, shift2.health - 5.0), "Liquor store stop")
	var final_focus := minf(100.0, model.focus + 35.0)
	var final_health := minf(100.0, model.health + 2.0)
	_choose(model, "sleep")
	_expect_state(model, Daily.Phase.HOME, 3, after_pay - 4 + pay2 - 6, final_focus, final_health, "Day 3 keeps accumulated money and stats")
	_check(model.last_shift.get("parts") == 1, "Only the latest settled shift is summarized")


func _test_morning_choices() -> void:
	print("- Morning home and sleep clamps")
	var model := _at_morning()
	_options(model, ["go_home", "bar", "liquor_store"])
	var previous_money := model.money
	var focus := model.focus
	var health := model.health
	_choose(model, "go_home")
	_expect_state(model, Daily.Phase.REST, 1, previous_money, focus, health, "Returning straight home")
	_options(model, ["sleep"])
	model.focus = 97.0
	model.health = 99.0
	_choose(model, "sleep")
	_expect_state(model, Daily.Phase.HOME, 2, previous_money, 100.0, 100.0, "Sleep caps recovery at 100")


func _roundtrip(source: Daily, label: String) -> Daily:
	# Roundtrip through JSON rather than in-memory clone alone; Godot's decoded
	# numbers may be floats even for integral fields.
	var encoded := JSON.stringify(source.snapshot())
	var parsed: Variant = JSON.parse_string(encoded)
	_check(parsed is Dictionary, label + ": JSON roundtrip produces dictionary")
	var restored := Daily.new()
	if not parsed is Dictionary:
		return restored
	_check(restored.restore(parsed), label + ": valid JSON checkpoint restores")
	_expect_state(restored, source.phase, source.day, source.money, source.focus, source.health, label)
	_check(restored.feedback == source.feedback, label + ": feedback restored")
	# JSON's decoded numeric types/precision need not match GDScript's native
	# representations, so compare every field semantically rather than as text.
	_check(restored.last_shift.size() == source.last_shift.size(), label + ": all summary fields restored")
	for key: Variant in source.last_shift:
		var expected: Variant = source.last_shift[key]
		var actual: Variant = restored.last_shift.get(key)
		if expected is int or expected is float:
			_check((actual is int or actual is float) and is_equal_approx(float(actual), float(expected)), label + ": summary " + str(key))
		else:
			_check(actual == expected, label + ": summary " + str(key))
	return restored


func _test_snapshot_roundtrips() -> void:
	print("- JSON checkpoints in every safe phase, including pre-shift")
	var model := Daily.new()
	_roundtrip(model, "HOME")
	_choose(model, "coffee_cigarette")
	_roundtrip(model, "COMMUTE")
	_choose(model, "diner")
	_roundtrip(model, "DINER")
	_choose(model, "just_coffee")
	var shift := model.make_shift()
	if shift == null:
		_check(false, "Missing shift during checkpoint test")
		return
	_check(shift.start(), "Start partial work before checkpoint")
	_check(shift.begin_hold(0), "Begin pending wrench hold")
	shift.advance(shift.target_seconds())
	shift.release_hold()
	_check(shift.start_break(), "Spend shift health and focus before checkpoint")
	var restored := _roundtrip(model, "SHIFT with incomplete work")
	var fresh_shift := restored.make_shift()
	_check(fresh_shift != null and fresh_shift != shift, "Restored checkpoint creates a fresh owned shift")
	if fresh_shift != null:
		_check(fresh_shift.phase == Shift.Phase.READY and fresh_shift.completed_parts == 0 and fresh_shift.bolts.count(-1) == 4 and not fresh_shift.break_used, "Shift restarts before clock-in; no partially saved bonuses")
		_near(fresh_shift.remaining, fresh_shift.duration, "Restored shift gets a full clock")
		_near(fresh_shift.focus, model.focus, "Pre-shift focus remains the checkpoint value")
		_near(fresh_shift.health, model.health, "Pre-shift health remains the checkpoint value")
	_check(not restored.settle_shift(shift), "Restored game cannot claim original active shift")
	shift.advance(shift.remaining)
	_check(model.settle_shift(shift), "Original fixture shift settles")
	restored = _roundtrip(model, "MORNING after pay")
	_check(not restored.settle_shift(shift), "Reopening an already-paid morning cannot credit shift again")
	_choose(model, "liquor_store")
	_roundtrip(model, "STORE before purchase")
	_choose(model, "store_bottle")
	_roundtrip(model, "REST")
	_choose(model, "sleep")
	_roundtrip(model, "HOME day 2")
	var copy := model.snapshot()
	copy["last_shift"]["total_pay"] = -1
	_check(model.last_shift.get("total_pay", -1) >= 0, "Snapshot is a defensive copy, not a mutable payout reference")


func _reject_snapshot(model: Daily, bad: Dictionary, label: String) -> void:
	var before := JSON.stringify(model.snapshot(), "", true)
	_check(not model.restore(bad), label + ": restore rejects invalid snapshot")
	_check(JSON.stringify(model.snapshot(), "", true) == before, label + ": rejected restore is atomic")


func _test_bad_snapshots() -> void:
	print("- Invalid snapshot shape, values and phase integrity")
	var model := _at_morning()
	_reject_snapshot(model, {}, "Empty save")
	var cases := [
		["version", 999],
		["phase", -1],
		["phase", "MORNING"],
		["day", 0],
		["day", 1.5],
		["money", -1],
		["money", "32"],
		["focus", 101.0],
		["health", -0.1],
		["feedback", 17],
		["last_shift", "invalid"],
	]
	for row: Array in cases:
		var bad := model.snapshot()
		bad[row[0]] = row[1]
		_reject_snapshot(model, bad, "Invalid " + str(row[0]) + " = " + str(row[1]))
	var missing := model.snapshot()
	missing.erase("money")
	_reject_snapshot(model, missing, "Missing wallet")
	var inconsistent := model.snapshot()
	inconsistent["last_shift"]["total_pay"] = -1
	_reject_snapshot(model, inconsistent, "Negative payout summary")
	var missing_summary := model.snapshot()
	missing_summary["last_shift"] = {}
	_reject_snapshot(model, missing_summary, "Morning cannot omit completed shift summary")


func _test_reset() -> void:
	print("- Explicit reset discards prior campaign and active shift ownership")
	var model := _at_morning()
	_choose(model, "go_home")
	_choose(model, "sleep")
	_route_direct(model)
	var stale := model.make_shift()
	_finish_shift(stale, 0)
	model.reset()
	_expect_state(model, Daily.Phase.HOME, 1, 12, 55.0, 100.0, "Reset")
	_check(model.last_shift.is_empty(), "Reset clears summary")
	_route_direct(model)
	var fresh := model.make_shift()
	_check(fresh != null and fresh != stale, "Reset creates a genuinely new shift")
	_check(not model.settle_shift(stale), "Reset invalidates old shift ownership")
