extends RefCounted
class_name ShiftModel
## Presentation-free assembly shift model for the first playable prototype.
## All time is simulated by advance(delta) in seconds; no scene-tree timer is required.
## Call start(), begin_hold(index), advance(delta), release_hold(), and start_break()
## from the presentation. reset() returns the model to the READY state.
## Focus and health are 0–100; accuracy is the percentage of accurate shipped bolts.
## The balance file is tunable prototype data, not a historically researched wage model.

enum Phase { READY, WORK, BREAK, RESULTS }

const BALANCE_PATH := "res://data/balance.json"
# The fallbacks keep the prototype operable if the data file cannot be read.
# They are not additional balance settings; edit data/balance.json instead.
const DEFAULT_CONFIG := {
	"shift_seconds": 120.0,
	"bolts_per_part": 4,
	"production_quota": 24,
	"quality_threshold": 85.0,
	"base_pay": 20,
	"part_rate": 1,
	"quality_bonus": 10,
	"focus_start": 75.0,
	"health_start": 100.0,
	"focus_decay_per_second": 0.55,
	"smoke_break_seconds": 8.0,
	"smoke_focus_restore": 35.0,
	"smoke_health_cost": 4.0,
	"torque_target_seconds": 0.62,
	"torque_minimum_seconds": 0.43,
	"tolerance_at_zero_focus": 0.055,
	"tolerance_at_full_focus": 0.155,
	"smoke_lines": ["OH god I needed this", "Sharks are the king of the sea"]
}

var config: Dictionary
var phase: Phase = Phase.READY
var paused: bool = false
var remaining: float = 0.0
var duration: float = 0.0
var focus: float = 0.0
var health: float = 0.0
var completed_parts: int = 0
var correct_bolts: int = 0
var shipped_bolts: int = 0
# Four visible sockets in the M1 station: -1 empty, 0 inaccurate, 1 accurate.
# The scene uses four sockets; bolts_per_part should remain four until UI is adapted.
var bolts: Array[int] = []
var active_bolt: int = -1
var held_seconds: float = 0.0
var break_remaining: float = 0.0
var break_used: bool = false
var feedback: String = ""
var break_dialogue: String = ""
var _break_duration: float = 0.0


func _init() -> void:
	config = DEFAULT_CONFIG.duplicate(true)
	if FileAccess.file_exists(BALANCE_PATH):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH))
		if parsed is Dictionary:
			config.merge(parsed, true)
		else:
			push_warning("Third Shift: balance.json is invalid; using prototype defaults.")
	else:
		push_warning("Third Shift: balance.json not found; using prototype defaults.")
	reset()


## Clear all shift state, preserving config so playtests can tune values then reset.
func reset() -> void:
	phase = Phase.READY
	paused = false
	duration = maxf(0.001, float(config["shift_seconds"]))
	remaining = duration
	focus = clampf(float(config["focus_start"]), 0.0, 100.0)
	health = clampf(float(config["health_start"]), 0.0, 100.0)
	completed_parts = 0
	correct_bolts = 0
	shipped_bolts = 0
	_new_part()
	cancel_hold()
	break_remaining = 0.0
	_break_duration = 0.0
	break_used = false
	feedback = "Ready to clock in."
	break_dialogue = ""


func start() -> bool:
	if phase != Phase.READY or paused:
		return false
	phase = Phase.WORK
	feedback = "Tighten all four bolts to ship a part."
	return true


## Advance the single shift clock. A break consumes the same clock, including when
## one long frame crosses the end of the break. Focus decays only during work.
## At the bell, an unreleased wrench can never complete a bolt retrospectively.
func advance(delta: float) -> void:
	if paused or (phase != Phase.WORK and phase != Phase.BREAK) or not is_finite(delta) or delta <= 0.0:
		return
	var elapsed := minf(delta, remaining)
	remaining = maxf(0.0, remaining - elapsed)
	var work_time := elapsed
	if phase == Phase.BREAK:
		var break_time := minf(elapsed, break_remaining)
		break_remaining = maxf(0.0, break_remaining - break_time)
		work_time -= break_time
		_update_break_dialogue()
		if break_remaining <= 0.0:
			phase = Phase.WORK
			feedback = "Break over. Back to the line."
			break_dialogue = ""
	if phase == Phase.WORK:
		focus = clampf(focus - work_time * maxf(0.0, float(config["focus_decay_per_second"])), 0.0, 100.0)
		if active_bolt != -1:
			held_seconds += work_time
	if remaining <= 0.0:
		_end_shift()


## Only an unfastened bolt can be held, and only one at a time.
func begin_hold(index: int) -> bool:
	if phase != Phase.WORK or paused or active_bolt != -1:
		return false
	if index < 0 or index >= bolts.size() or bolts[index] != -1:
		return false
	active_bolt = index
	held_seconds = 0.0
	feedback = "Hold the wrench, then release in the torque window."
	return true


## Releasing too soon is rejected; any longer hold fastens exactly one bolt.
## An outside-window hold still counts toward production but not toward accuracy.
## An unfinished component does not ship and its bolts do not count in accuracy.
func release_hold() -> bool:
	if phase != Phase.WORK or paused or active_bolt == -1:
		return false
	var index := active_bolt
	var elapsed := held_seconds
	cancel_hold()
	if elapsed < minimum_seconds():
		feedback = "Too quick. Bolt not fastened."
		return false

	var accurate := absf(elapsed - target_seconds()) <= tolerance_seconds()
	bolts[index] = 1 if accurate else 0
	feedback = "Torque OK." if accurate else "Torque out of spec."
	if not bolts.has(-1):
		completed_parts += 1
		shipped_bolts += bolts.size()
		correct_bolts += bolts.count(1)
		feedback = "Part shipped. Next component ready."
		_new_part()
	return true


## Discard in-progress wrench timing without changing a socket.
func cancel_hold() -> void:
	active_bolt = -1
	held_seconds = 0.0


## Once per shift. The health cost and focus recovery apply once at the beginning.
## The player may take a break near the bell; end-of-shift takes precedence.
func start_break() -> bool:
	if phase != Phase.WORK or paused or break_used or remaining <= 0.0:
		return false
	cancel_hold()
	break_used = true
	_break_duration = maxf(0.001, float(config["smoke_break_seconds"]))
	break_remaining = _break_duration
	phase = Phase.BREAK
	focus = clampf(focus + maxf(0.0, float(config["smoke_focus_restore"])), 0.0, 100.0)
	health = clampf(health - maxf(0.0, float(config["smoke_health_cost"])), 0.0, 100.0)
	feedback = "Smoke break. Focus restored; health reduced."
	_update_break_dialogue()
	return true


## Preserve the exact held/break/shift clocks; presentation may cancel a hold on
## lost input focus separately. Pausing the READY or RESULTS state is a no-op.
func set_paused(value: bool) -> void:
	if phase == Phase.WORK or phase == Phase.BREAK:
		paused = value


## The quality denominator is shipped bolts only. A zero-output shift is 0%.
func accuracy() -> float:
	if shipped_bolts == 0:
		return 0.0
	return 100.0 * float(correct_bolts) / float(shipped_bolts)


func target_seconds() -> float:
	return maxf(0.001, float(config["torque_target_seconds"]))


## The player is responsible for timing; focus only widens/narrows the window.
func tolerance_seconds() -> float:
	return maxf(0.0, lerpf(
		float(config["tolerance_at_zero_focus"]),
		float(config["tolerance_at_full_focus"]),
		clampf(focus / 100.0, 0.0, 1.0)
	))


func minimum_seconds() -> float:
	return maxf(0.001, float(config["torque_minimum_seconds"]))


## Computed from tracked output (not from the displayed rounded percentage).
## Use at any phase for projected results, and at RESULTS for final results.
func result() -> Dictionary:
	var quota := maxi(0, int(config["production_quota"]))
	var threshold := clampf(float(config["quality_threshold"]), 0.0, 100.0)
	var base := int(config["base_pay"])
	var production := completed_parts * int(config["part_rate"])
	var bonus := 0
	if completed_parts > 0 and completed_parts >= quota and accuracy() >= threshold:
		bonus = int(config["quality_bonus"])
	return {
		"base_pay": base,
		"production_pay": production,
		"quality_bonus": bonus,
		"total_pay": base + production + bonus,
		"quota": quota,
		"quality_threshold": threshold
	}


func _new_part() -> void:
	bolts.clear()
	bolts.resize(maxi(1, int(config["bolts_per_part"])))
	bolts.fill(-1)


func _update_break_dialogue() -> void:
	var lines: Array = config["smoke_lines"]
	if lines.is_empty():
		break_dialogue = ""
		return
	var progress := clampf(1.0 - break_remaining / _break_duration, 0.0, 1.0)
	var line_index := mini(lines.size() - 1, int(progress * lines.size()))
	break_dialogue = str(lines[line_index])


func _end_shift() -> void:
	phase = Phase.RESULTS
	paused = false
	remaining = 0.0
	break_remaining = 0.0
	break_dialogue = ""
	cancel_hold()
	feedback = "Shift complete."
