extends RefCounted
class_name DailyModel
## Presentation-free day loop. Only the assembly model advances timed work.
## Content and stat effects live in data/daily.json. The choices and numbers are
## playtest proposals, not historical prices or finalized narrative canon.

enum Phase { HOME, COMMUTE, DINER, SHIFT, MORNING, REST }

const DAILY_PATH := "res://data/daily.json"
const SAVE_VERSION := 1
# JSON uses numeric values (typically floats); keep counters within the exactly
# representable integer range of a JSON double to preserve saved money/day.
const MAX_SAFE_INT := 9007199254740991
const PHASE_KEYS := ["HOME", "COMMUTE", "DINER", "SHIFT", "MORNING", "REST"]
const TRANSITIONS := {
	"HOME": ["COMMUTE"],
	"COMMUTE": ["DINER", "SHIFT"],
	"DINER": ["SHIFT"],
	"SHIFT": [],
	"MORNING": ["REST"],
	"REST": ["HOME"]
}

var config: Dictionary = {}
var phase: Phase = Phase.HOME
var day: int = 1
var money: int = 12
var focus: float = 55.0
var health: float = 100.0
var feedback: String = ""
var last_shift: Dictionary = {}
var _active_shift: ShiftModel = null


func _init() -> void:
	if FileAccess.file_exists(DAILY_PATH):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DAILY_PATH))
		if parsed is Dictionary:
			config = parsed
	if not _valid_config(config):
		config = {}
		push_error("Third Shift: data/daily.json is missing or invalid. Check its fields and phase transitions.")
	reset()


## Clear the campaign, preserving the loaded editable configuration.
func reset() -> void:
	phase = Phase.HOME
	var start: Dictionary = config.get("start", {})
	day = int(start.get("day", 1))
	money = int(start.get("money", 12))
	focus = clampf(float(start.get("focus", 55.0)), 0.0, 100.0)
	health = clampf(float(start.get("health", 100.0)), 0.0, 100.0)
	feedback = str(config.get("new_day_feedback", "Daily content unavailable."))
	last_shift = {}
	_active_shift = null


func phase_title() -> String:
	return str(_screen().get("title", PHASE_KEYS[phase]))


func phase_time() -> String:
	return str(_screen().get("time", ""))


func phase_description() -> String:
	return str(_screen().get("description", "Daily content unavailable."))


## Copies prevent a UI's hover/preview changes from mutating game content.
func choices() -> Array:
	var available: Array = _screen().get("choices", [])
	var result: Array = available.duplicate(true)
	for option: Dictionary in result:
		# JSON stores numbers as floats; expose the documented native types.
		option["cost"] = int(option["cost"])
		option["focus_delta"] = float(option["focus_delta"])
		option["health_delta"] = float(option["health_delta"])
	return result


func can_choose(id: String) -> bool:
	var option := _find_choice(id)
	if option.is_empty() or not _valid_choice(option, PHASE_KEYS[phase]):
		return false
	if money < int(option["cost"]):
		return false
	return phase != Phase.REST or day < MAX_SAFE_INT


## Applies exactly one choice from the current phase; old/disabled choices are
## rejected without changing money, focus, health, phase, or feedback.
func choose(id: String) -> bool:
	if not can_choose(id):
		return false
	var option := _find_choice(id)
	money -= int(option["cost"])
	focus = clampf(focus + float(option["focus_delta"]), 0.0, 100.0)
	health = clampf(health + float(option["health_delta"]), 0.0, 100.0)
	feedback = str(option["response"])
	if phase == Phase.REST:
		day += 1
	phase = PHASE_KEYS.find(str(option["next"])) as Phase
	return true


## The station owns the clock and bolt interaction, unchanged from M1. Cache
## one owned instance per shift to prevent an accidental second clock-in.
## Daily stats remain the pre-shift checkpoint until pay is settled.
func make_shift() -> ShiftModel:
	if phase != Phase.SHIFT:
		return null
	if _active_shift != null:
		return _active_shift
	_active_shift = ShiftModel.new()
	_active_shift.config["focus_start"] = focus
	_active_shift.config["health_start"] = health
	_active_shift.reset()
	return _active_shift


## The only way to collect wages: the instance owned by this campaign must
## have reached results. Changing phase and invalidating ownership prevent
## duplicate pay regardless of how often the scene sends a completion event.
func settle_shift(shift: ShiftModel) -> bool:
	if phase != Phase.SHIFT or shift == null or shift != _active_shift:
		return false
	if shift.phase != ShiftModel.Phase.RESULTS or shift.remaining > 0.0:
		return false
	var outcome := shift.result()
	outcome["day"] = day
	outcome["parts"] = shift.completed_parts
	outcome["accuracy"] = shift.accuracy()
	outcome["correct_bolts"] = shift.correct_bolts
	outcome["shipped_bolts"] = shift.shipped_bolts
	outcome["break_used"] = shift.break_used
	outcome["focus"] = shift.focus
	outcome["health"] = shift.health
	if not _valid_summary(outcome):
		return false
	var pay := int(outcome["total_pay"])
	if money > MAX_SAFE_INT - pay:
		return false
	money += pay
	focus = shift.focus
	health = shift.health
	last_shift = outcome.duplicate(true)
	_active_shift = null
	phase = Phase.MORNING
	feedback = str(config.get("shift_settled_feedback", "Shift complete."))
	return true


## Safe checkpoints are phase-level only. A SHIFT snapshot always records the
## campaign's pre-shift stats, not partial work or a partially credited wage.
func snapshot() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"phase": int(phase),
		"day": day,
		"money": money,
		"focus": focus,
		"health": health,
		"feedback": feedback,
		"last_shift": last_shift.duplicate(true)
	}


## Accepts JSON round-tripped values as well as native GDScript values. Reject
## malformed snapshots completely before changing anything. Restoring SHIFT
## clears the owned instance so make_shift() creates a fresh READY station.
func restore(saved: Dictionary) -> bool:
	if not _whole_number(saved.get("version"), SAVE_VERSION, SAVE_VERSION):
		return false
	if not _whole_number(saved.get("phase"), Phase.HOME, Phase.REST):
		return false
	if not _whole_number(saved.get("day"), 1, MAX_SAFE_INT):
		return false
	if not _whole_number(saved.get("money"), 0, MAX_SAFE_INT):
		return false
	if not _number_in(saved.get("focus"), 0.0, 100.0) or not _number_in(saved.get("health"), 0.0, 100.0):
		return false
	if not (saved.get("feedback") is String) or not (saved.get("last_shift") is Dictionary):
		return false
	var saved_phase := int(saved["phase"]) as Phase
	var saved_day := int(saved["day"])
	var summary: Dictionary = saved["last_shift"]
	# The morning and rest screens follow a settled shift on this day. Earlier
	# phases may only show the last completed shift, on a prior day.
	if saved_phase == Phase.MORNING or saved_phase == Phase.REST:
		if not _valid_summary(summary) or int(summary["day"]) != saved_day:
			return false
	elif not summary.is_empty():
		if not _valid_summary(summary) or int(summary["day"]) >= saved_day:
			return false
	elif saved_day > int(config.get("start", {}).get("day", 1)):
		return false
	phase = saved_phase
	day = saved_day
	money = int(saved["money"])
	focus = float(saved["focus"])
	health = float(saved["health"])
	feedback = str(saved["feedback"])
	last_shift = _copy_summary(summary)
	_active_shift = null
	return true


func _screen() -> Dictionary:
	var screens: Dictionary = config.get("screens", {})
	return screens.get(PHASE_KEYS[phase], {})


func _find_choice(id: String) -> Dictionary:
	for option: Dictionary in choices():
		if option.get("id") == id:
			return option
	return {}


static func _number_in(value: Variant, low: float, high: float) -> bool:
	if not (value is int or value is float):
		return false
	var number := float(value)
	return is_finite(number) and number >= low and number <= high


static func _whole_number(value: Variant, low: int, high: int) -> bool:
	return _number_in(value, float(low), float(high)) and float(value) == floorf(float(value))


static func _valid_choice(option: Dictionary, key: String) -> bool:
	for field: String in ["id", "label", "description", "response", "next"]:
		if not (option.get(field) is String) or str(option[field]).is_empty():
			return false
	if not _whole_number(option.get("cost"), 0, MAX_SAFE_INT):
		return false
	if not _number_in(option.get("focus_delta"), -100.0, 100.0):
		return false
	if not _number_in(option.get("health_delta"), -100.0, 100.0):
		return false
	return option["next"] in TRANSITIONS.get(key, [])


static func _valid_config(candidate: Dictionary) -> bool:
	if not (candidate.get("start") is Dictionary) or not (candidate.get("screens") is Dictionary):
		return false
	var start: Dictionary = candidate["start"]
	var screens: Dictionary = candidate["screens"]
	if not _whole_number(start.get("day"), 1, MAX_SAFE_INT) or not _whole_number(start.get("money"), 0, MAX_SAFE_INT):
		return false
	if not _number_in(start.get("focus"), 0.0, 100.0) or not _number_in(start.get("health"), 0.0, 100.0):
		return false
	for key: String in PHASE_KEYS:
		if not (screens.get(key) is Dictionary):
			return false
		var screen: Dictionary = screens[key]
		for field: String in ["title", "time", "description"]:
			if not (screen.get(field) is String) or str(screen[field]).is_empty():
				return false
		if not (screen.get("choices") is Array):
			return false
		var options: Array = screen["choices"]
		if key != "SHIFT" and (options.is_empty() or options.size() > 3):
			return false
		if key == "SHIFT" and not options.is_empty():
			return false
		var seen := {}
		var has_free_choice := false
		for option: Variant in options:
			if not (option is Dictionary) or not _valid_choice(option, key):
				return false
			if seen.has(option["id"]):
				return false
			seen[option["id"]] = true
			if int(option["cost"]) == 0:
				has_free_choice = true
		if key != "SHIFT" and not has_free_choice:
			return false
	return true


static func _valid_summary(summary: Dictionary) -> bool:
	if not _whole_number(summary.get("day"), 1, MAX_SAFE_INT):
		return false
	for key: String in ["parts", "correct_bolts", "shipped_bolts", "base_pay", "production_pay", "quality_bonus", "total_pay", "quota"]:
		if not _whole_number(summary.get(key), 0, MAX_SAFE_INT):
			return false
	for key: String in ["accuracy", "quality_threshold", "focus", "health"]:
		if not _number_in(summary.get(key), 0.0, 100.0):
			return false
	if not (summary.get("break_used") is bool):
		return false
	var correct := int(summary["correct_bolts"])
	var shipped := int(summary["shipped_bolts"])
	var parts := int(summary["parts"])
	if correct > shipped or parts > shipped or (parts == 0) != (shipped == 0):
		return false
	if parts > 0 and shipped % parts != 0:
		return false
	var expected_accuracy := 0.0 if shipped == 0 else 100.0 * float(correct) / float(shipped)
	if not is_equal_approx(float(summary["accuracy"]), expected_accuracy):
		return false
	if int(summary["total_pay"]) != int(summary["base_pay"]) + int(summary["production_pay"]) + int(summary["quality_bonus"]):
		return false
	if int(summary["quality_bonus"]) > 0 and (parts == 0 or parts < int(summary["quota"]) or expected_accuracy < float(summary["quality_threshold"])):
		return false
	return true


static func _copy_summary(summary: Dictionary) -> Dictionary:
	if summary.is_empty():
		return {}
	var result := summary.duplicate(true)
	for key: String in ["day", "parts", "correct_bolts", "shipped_bolts", "base_pay", "production_pay", "quality_bonus", "total_pay", "quota"]:
		result[key] = int(result[key])
	for key: String in ["accuracy", "quality_threshold", "focus", "health"]:
		result[key] = float(result[key])
	return result
