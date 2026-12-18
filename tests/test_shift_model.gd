extends SceneTree
## Deterministic M1 model tests. Run from the project root:
## godot --headless --path . --script res://tests/test_shift_model.gd
## A nonzero exit means a model expectation failed. This runner does not check the
## rendered station, hardware input, or whether the work loop feels satisfying.

const Model = preload("res://scripts/shift_model.gd")

var checks: int = 0
var failures: int = 0


func _initialize() -> void:
	_test_ready_and_reset()
	_test_bolt_accounting()
	_test_accuracy_and_partial()
	_test_scoring()
	_test_focus_and_break()
	_test_break_crossing()
	_test_bell()
	_test_pause()
	_test_invalid_delta()
	print("Shift model: %d checks, %d failures." % [checks, failures])
	quit(0 if failures == 0 else 1)


func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: ", message)


func _near(actual: float, expected: float, message: String) -> void:
	_check(is_equal_approx(actual, expected), "%s (expected %s, got %s)" % [message, expected, actual])


func _new_working_model() -> Model:
	var model := Model.new()
	model.start()
	return model


func _bolt(model: Model, index: int, accurate: bool = true) -> bool:
	# Use the model's actual window instead of baking in a proposed torque value.
	if not model.begin_hold(index):
		return false
	var seconds := model.target_seconds()
	if not accurate:
		seconds = model.minimum_seconds() + 0.001
		if seconds >= model.target_seconds() - model.tolerance_seconds():
			seconds = model.target_seconds() + model.tolerance_seconds() + 0.08
	model.advance(seconds)
	return model.release_hold()


func _simulate_shift(part_count: int, accurate_count: int) -> Model:
	var model := _new_working_model()
	var completed_bolts := 0
	for part in range(part_count):
		for bolt in range(model.bolts.size()):
			if not _bolt(model, bolt, completed_bolts < accurate_count):
				_check(false, "Scoring scenario completed before the bell (part %d, bolt %d)" % [part + 1, bolt + 1])
				return model
			completed_bolts += 1
	model.advance(model.remaining)
	_check(model.phase == Model.Phase.RESULTS, "Scoring scenario reached results")
	_check(model.completed_parts == part_count, "Scoring scenario shipped the requested part count")
	_check(model.correct_bolts == accurate_count, "Scoring scenario recorded the requested accurate bolt count")
	return model


func _test_ready_and_reset() -> void:
	print("- Ready, zero output, start, reset")
	var model := Model.new()
	_check(model.phase == Model.Phase.READY, "Fresh model starts READY")
	var starting_time := model.remaining
	var starting_focus := model.focus
	var starting_health := model.health
	_near(starting_time, model.duration, "Ready model has a full shift clock")
	_check(model.bolts.size() == 4, "M1 uses four bolts per part")
	_check(model.bolts.count(-1) == 4, "Fresh part has all bolts untightened")
	_check(not model.begin_hold(0), "Cannot tighten in READY")
	_check(not model.release_hold(), "Cannot release in READY")
	_check(not model.start_break(), "Cannot break in READY")
	model.advance(2.0)
	_near(model.remaining, starting_time, "READY clock does not advance")
	model.start()
	_check(model.phase == Model.Phase.WORK, "Start enters WORK")
	model.advance(model.duration)
	_check(model.phase == Model.Phase.RESULTS, "Waiting through the shift reaches RESULTS")
	_near(model.remaining, 0.0, "Clock stops at zero")
	_near(model.accuracy(), 0.0, "No-output accuracy is finite zero")
	_near(float(model.result()["production_pay"]), 0.0, "No-output shift earns no production pay")
	_near(float(model.result()["quality_bonus"]), 0.0, "No-output shift earns no quality bonus")
	_near(float(model.result()["total_pay"]), float(model.result()["base_pay"]), "No-output shift earns only base pay")
	model.reset()
	_check(model.phase == Model.Phase.READY, "Reset returns to READY")
	_near(model.remaining, starting_time, "Reset restores full shift time")
	_near(model.focus, starting_focus, "Reset restores starting focus")
	_near(model.health, starting_health, "Reset restores starting health")
	_check(model.completed_parts == 0 and model.correct_bolts == 0 and model.shipped_bolts == 0, "Reset clears production and quality")
	_check(model.bolts.count(-1) == 4 and model.active_bolt == -1, "Reset clears the part and active tool")
	_check(not model.break_used and not model.paused, "Reset restores break and pause state")
	model.start()
	_check(model.phase == Model.Phase.WORK, "Reset game can start another shift")


func _test_bolt_accounting() -> void:
	print("- Hold/release, cancellation, duplicate prevention, one part")
	var model := _new_working_model()
	_check(not model.begin_hold(-1), "Reject a negative bolt index")
	_check(not model.begin_hold(model.bolts.size()), "Reject an out-of-range bolt index")
	_check(model.active_bolt == -1, "Invalid input does not start a hold")
	_check(model.begin_hold(0), "Begin a valid hold")
	_check(not model.begin_hold(1), "Cannot begin another bolt while holding")
	model.cancel_hold()
	_check(model.active_bolt == -1 and model.bolts[0] == -1, "Cancelling does not tighten the bolt")
	_check(not model.release_hold(), "A cancelled hold cannot be released")
	_check(model.begin_hold(0), "Can try a bolt after cancel")
	# Quick tap uses strictly less than the configured minimum.
	model.advance(model.minimum_seconds() * 0.25)
	_check(not model.release_hold(), "Too-short hold is rejected")
	_check(model.bolts[0] == -1 and model.completed_parts == 0, "Quick tap cannot create output")
	_check(_bolt(model, 0), "Correctly held bolt is accepted")
	_check(model.bolts[0] == 1, "Center of timing window is accurate")
	_check(not model.begin_hold(0), "Cannot tighten the same bolt twice")
	_check(model.completed_parts == 0, "One bolt is not a shipped part")
	_check(_bolt(model, 1, false), "Off-target but long-enough hold is accepted")
	_check(model.bolts[1] == 0, "Off-target hold is inaccurate")
	_check(_bolt(model, 2), "Third bolt is accepted")
	_check(model.completed_parts == 0, "Three bolts are not a shipped part")
	_check(_bolt(model, 3), "Fourth bolt is accepted")
	_check(model.completed_parts == 1, "Four distinct bolts ship exactly one part")
	_check(model.bolts.count(-1) == 4, "Next component is reset")
	_check(not model.release_hold(), "Repeated release cannot ship another part")
	_check(model.completed_parts == 1, "Repeated release leaves output unchanged")
	_check(model.shipped_bolts == 4 and model.correct_bolts == 3, "Shipped counters reflect four bolts, three accurate")
	_near(model.accuracy(), 75.0, "One inaccurate bolt of four yields 75% shipped accuracy")


func _test_accuracy_and_partial() -> void:
	print("- Partial part and shipped-only accuracy")
	var model := _new_working_model()
	for i in range(4):
		_check(_bolt(model, i), "Finish accurate bolt %d" % (i + 1))
	_check(_bolt(model, 0, false), "Begin an inaccurate second part")
	_check(_bolt(model, 1, false), "Continue the inaccurate second part")
	_near(model.accuracy(), 100.0, "Unshipped bolts do not change shipped-only accuracy")
	model.advance(model.remaining)
	_check(model.completed_parts == 1, "Incomplete second part does not ship at the bell")
	_check(model.shipped_bolts == 4 and model.correct_bolts == 4, "Partial part leaves shipped counters unchanged")
	_near(model.accuracy(), 100.0, "Results show shipped-only accuracy")


func _test_scoring() -> void:
	print("- Volume priority, quota and quality thresholds")
	var fresh := Model.new()
	var quota: int = int(fresh.result()["quota"])
	var threshold: float = float(fresh.result()["quality_threshold"])
	var bolts_per_part: int = fresh.bolts.size()
	_check(quota > 1 and threshold > 0.0 and threshold <= 100.0, "Quota and threshold are valid")
	# 85% of 96 bolts is not representable exactly: ceil() finds the first
	# achievable qualifying count; one fewer is the immediately failing count.
	var min_correct: int = ceili(float(quota * bolts_per_part) * threshold / 100.0)
	var slow := _simulate_shift(quota - 1, (quota - 1) * bolts_per_part)
	var poor := _simulate_shift(quota, min_correct - 1)
	var passing := _simulate_shift(quota, min_correct)
	var more_parts := quota + 1
	var more := _simulate_shift(more_parts, more_parts * bolts_per_part)
	# With default settings, 25 parts gives 100 bolts and an exact 85%.
	# If the tuning changes, the preceding rounded-boundary cases still apply.
	var exact_bolt_count := float(more_parts * bolts_per_part) * threshold / 100.0
	if is_equal_approx(exact_bolt_count, roundf(exact_bolt_count)):
		var exact := _simulate_shift(more_parts, int(roundf(exact_bolt_count)))
		_near(exact.accuracy(), threshold, "Exact quality threshold is representable")
		_check(float(exact.result()["quality_bonus"]) > 0.0, "Threshold is inclusive: equality awards the quality bonus")
	_near(slow.accuracy(), 100.0, "Missing quota despite perfect accuracy")
	_near(float(slow.result()["quality_bonus"]), 0.0, "Missing quota denies bonus")
	_check(poor.accuracy() < threshold, "Below-threshold count is below exact percentage")
	_near(float(poor.result()["quality_bonus"]), 0.0, "Reaching quota alone denies bonus")
	_check(passing.accuracy() >= threshold, "First representable passing count meets threshold")
	_check(float(passing.result()["quality_bonus"]) > 0.0, "Reaching both targets awards the bonus")
	_check(float(poor.result()["production_pay"]) > float(slow.result()["production_pay"]), "More output earns more production pay, even with lower accuracy")
	_check(float(poor.result()["total_pay"]) > float(slow.result()["total_pay"]), "Higher output and acceptable quality beat slower perfect output without bonus")
	_check(float(more.result()["total_pay"]) > float(passing.result()["total_pay"]), "At qualifying quality, more output earns more total pay")
	for scenario in [slow, poor, passing, more]:
		var pay: Dictionary = scenario.result()
		_near(float(pay["total_pay"]), float(pay["base_pay"]) + float(pay["production_pay"]) + float(pay["quality_bonus"]), "Result adds base, production and quality payments")
	_near(float(poor.result()["production_pay"]), float(passing.result()["production_pay"]), "Equal volume earns equal production pay regardless of accuracy")


func _test_focus_and_break() -> void:
	print("- Focus affordance, single smoke break, clock and health tradeoff")
	var model := _new_working_model()
	var starting_focus := model.focus
	var starting_window := model.tolerance_seconds()
	model.advance(model.duration * 0.45)
	var depleted_focus := model.focus
	var depleted_window := model.tolerance_seconds()
	var before_time := model.remaining
	var before_health := model.health
	_check(depleted_focus < starting_focus, "Working time depletes focus")
	_check(depleted_window < starting_window, "Lower focus narrows the torque window")
	_check(model.start_break(), "Accept first smoke break while WORK is active")
	_check(model.phase == Model.Phase.BREAK and model.break_used, "Break changes phase and consumes its one-use flag")
	var lines: Array = model.config["smoke_lines"]
	_check(lines.has("OH god I needed this") and lines.has("Sharks are the king of the sea"), "Config includes both supplied smoke lines")
	_check(model.break_dialogue == str(lines[0]), "Break starts with the first editable line")
	var break_time := model.break_remaining
	_check(break_time > 0.0 and break_time < before_time, "Break has a positive duration within the remaining shift")
	var break_focus := model.focus
	var break_health := model.health
	_check(not model.start_break(), "Repeated request while on break is rejected")
	_near(model.focus, break_focus, "Rejected repeated break does not restore extra focus")
	_near(model.health, break_health, "Rejected repeated break does not cost extra health")
	_near(model.break_remaining, break_time, "Rejected repeated break does not restart the break timer")
	_check(not model.begin_hold(0) and not model.release_hold(), "No assembly input is accepted during break")
	model.advance(break_time * 0.5)
	_check(model.break_dialogue == str(lines[1]), "Second editable line is shown halfway through the default two-line break")
	model.advance(model.break_remaining)
	_check(model.phase == Model.Phase.WORK, "Break ends and returns to work")
	_near(model.remaining, before_time - break_time, "Break consumes the same shift clock")
	_check(model.completed_parts == 0, "No parts ship during break")
	_check(model.focus > depleted_focus, "Break restores focus")
	_check(model.tolerance_seconds() > depleted_window, "Restored focus widens the timing window")
	_check(model.health < before_health, "Break costs health")
	var after_focus := model.focus
	var after_health := model.health
	_check(not model.start_break(), "A second smoke break is rejected after the first")
	_near(model.focus, after_focus, "Second break request cannot change focus")
	_near(model.health, after_health, "Second break request cannot change health")
	model.reset()
	model.start()
	_check(model.start_break(), "Reset makes a smoke break available in the next shift")


func _test_break_crossing() -> void:
	print("- Break cancels active wrench; large frame crossing back into work")
	var model := _new_working_model()
	_check(model.begin_hold(0), "Begin a hold before smoke break")
	model.advance(model.minimum_seconds() * 0.5)
	var before_time := model.remaining
	_check(model.start_break(), "Accept smoke break during a hold")
	_check(model.active_bolt == -1 and model.bolts[0] == -1, "Starting a break cancels the unsent wrench action")
	var break_time := model.break_remaining
	var break_focus := model.focus
	model.advance(break_time + 2.0)
	_check(model.phase == Model.Phase.WORK, "One large frame can finish break and continue into work")
	_near(model.remaining, before_time - break_time - 2.0, "Clock consumes complete large frame")
	_near(model.focus, break_focus - 2.0 * float(model.config["focus_decay_per_second"]), "Only the time after the break causes working focus decay")
	_check(model.active_bolt == -1 and model.bolts[0] == -1, "Unreleased bolt is still empty after break")


func _test_bell() -> void:
	print("- Shift boundary, break near bell, immutable results")
	var model := _new_working_model()
	for i in range(3):
		_check(_bolt(model, i), "Complete bolt before exact-boundary test")
	var last_hold := model.target_seconds()
	model.advance(model.remaining - last_hold)
	_check(model.begin_hold(3), "Begin final bolt near bell")
	model.advance(model.remaining)
	_check(model.phase == Model.Phase.RESULTS, "Exact shift boundary ends the shift")
	_near(model.remaining, 0.0, "Bell clamps the clock to zero")
	_check(not model.release_hold(), "Cannot release after the bell")
	_check(model.completed_parts == 0, "Unreleased last bolt at exact bell doesn't ship the part")
	var frozen := model.result().duplicate(true)
	var frozen_focus := model.focus
	var frozen_health := model.health
	_check(not model.begin_hold(0) and not model.start_break(), "Results reject work and smoke input")
	model.advance(99.0)
	_check(model.result() == frozen, "Results remain fixed after the bell")
	_near(model.focus, frozen_focus, "Post-shift clock cannot affect focus")
	_near(model.health, frozen_health, "Post-shift clock cannot affect health")

	var just_before := _new_working_model()
	for i in range(3):
		_check(_bolt(just_before, i), "Complete bolt before near-boundary test")
	just_before.advance(just_before.remaining - just_before.target_seconds() - 0.05)
	_check(_bolt(just_before, 3), "Final bolt released just before bell is accepted")
	_check(just_before.completed_parts == 1, "Part released just before bell is shipped")
	just_before.advance(just_before.remaining)
	_check(just_before.completed_parts == 1 and just_before.phase == Model.Phase.RESULTS, "Bell preserves a legitimately shipped last part")

	var breaker := _new_working_model()
	breaker.advance(breaker.duration - 0.1)
	_check(breaker.start_break(), "Can request smoke break with only a sliver of shift left")
	breaker.advance(1.0)
	_check(breaker.phase == Model.Phase.RESULTS, "Shift end wins over unfinished break")
	_check(not breaker.start_break() and not breaker.begin_hold(0), "No input can revive a shift ended on break")
	_near(breaker.remaining, 0.0, "Break near bell cannot drive clock below zero")


func _test_pause() -> void:
	print("- Pause freezes work and break clocks")
	var model := _new_working_model()
	_check(model.begin_hold(0), "Begin a hold for pause test")
	model.advance(model.target_seconds() * 0.25)
	model.set_paused(true)
	_check(model.paused, "Pause flag is set")
	var before_time := model.remaining
	var before_hold := model.held_seconds
	var before_focus := model.focus
	model.advance(1.0)
	_near(model.remaining, before_time, "Pause freezes shift time")
	_near(model.held_seconds, before_hold, "Pause freezes active torque timer")
	_near(model.focus, before_focus, "Pause freezes focus")
	_check(not model.release_hold() and not model.start_break(), "Paused model rejects release and smoke input")
	model.set_paused(false)
	_check(not model.paused, "Unpause clears flag")
	_check(model.active_bolt == 0, "Active hold is preserved across pause")
	model.advance(model.target_seconds() - model.held_seconds)
	_check(model.release_hold(), "Resumed hold can be released normally")
	_check(model.start_break(), "Break can start after resuming work")
	model.set_paused(true)
	var before_break := model.break_remaining
	before_time = model.remaining
	model.advance(1.0)
	_near(model.break_remaining, before_break, "Pause freezes break timer")
	_near(model.remaining, before_time, "Pause also freezes shift clock during break")
	model.set_paused(false)
	model.advance(before_break)
	_check(model.phase == Model.Phase.WORK, "Resumed break ends normally")


func _test_invalid_delta() -> void:
	print("- Invalid clock input cannot end a shift or change work/break state")
	var model := _new_working_model()
	model.begin_hold(0)
	model.advance(model.target_seconds() * 0.25)
	var before_time := model.remaining
	var before_hold := model.held_seconds
	var before_focus := model.focus
	for delta in [NAN, INF, -INF, -1.0, 0.0]:
		model.advance(delta)
		_check(model.phase == Model.Phase.WORK and model.active_bolt == 0, "Invalid delta preserves work phase and held bolt: %s" % delta)
		_near(model.remaining, before_time, "Invalid delta preserves shift clock: %s" % delta)
		_near(model.held_seconds, before_hold, "Invalid delta preserves wrench clock: %s" % delta)
		_near(model.focus, before_focus, "Invalid delta preserves focus: %s" % delta)
	model.advance(model.target_seconds() - model.held_seconds)
	_check(model.release_hold() and model.bolts[0] == 1, "A valid delta still completes the existing hold normally")
	model.start_break()
	before_time = model.remaining
	var before_break := model.break_remaining
	before_focus = model.focus
	var before_health := model.health
	for delta in [NAN, INF, -INF]:
		model.advance(delta)
		_check(model.phase == Model.Phase.BREAK, "Invalid delta preserves break phase: %s" % delta)
		_near(model.remaining, before_time, "Invalid delta preserves shift clock on break: %s" % delta)
		_near(model.break_remaining, before_break, "Invalid delta preserves break clock: %s" % delta)
		_near(model.focus, before_focus, "Invalid delta preserves break focus: %s" % delta)
		_near(model.health, before_health, "Invalid delta preserves health: %s" % delta)
	model.advance(before_break)
	_check(model.phase == Model.Phase.WORK, "Break still ends after a valid clock update")
