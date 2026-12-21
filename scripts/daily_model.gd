extends RefCounted
class_name DailyModel
## Presentation-free day loop. Only the assembly model advances timed work.
## Content and stat effects live in data/daily.json. The choices and numbers are
## playtest proposals, not historical prices or finalized narrative canon.

enum Phase { HOME, COMMUTE, DINER, SHIFT, MORNING, REST, BAR, STORE }

const DAILY_PATH := "res://data/daily.json"
const Details = preload("res://scripts/scene_details.gd")
const SAVE_VERSION := 3
# JSON uses numeric values (typically floats); keep counters within the exactly
# representable integer range of a JSON double to preserve saved money/day.
const MAX_SAFE_INT := 9007199254740991
const PHASE_KEYS := ["HOME", "COMMUTE", "DINER", "SHIFT", "MORNING", "REST", "BAR", "STORE"]
const TRANSITIONS := {
	"HOME": ["COMMUTE"],
	"COMMUTE": ["DINER", "SHIFT"],
	"DINER": ["SHIFT"],
	"SHIFT": [],
	"MORNING": ["REST", "BAR", "STORE"],
	"REST": ["HOME"],
	"BAR": ["BAR", "REST"],
	"STORE": ["STORE", "REST"]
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
var _used_choices: Array[String] = []
var details = Details.new()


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
	_used_choices.clear()
	details.reset()


func phase_title() -> String:
	return str(_screen().get("title", PHASE_KEYS[phase]))


func phase_time() -> String:
	return str(_screen().get("time", ""))


func phase_description() -> String:
	return str(_variant().get("description", _screen().get("description", "Daily content unavailable.")))


## Copies prevent a UI's hover/preview changes from mutating game content.
func choices() -> Array:
	var available: Array = _screen().get("choices", [])
	var result: Array = available.duplicate(true)
	for option: Dictionary in result:
		# JSON stores numbers as floats; expose the documented native types.
		option["cost"] = int(option["cost"])
		option["focus_delta"] = float(option["focus_delta"])
		option["health_delta"] = float(option["health_delta"])
		option["used"] = str(option["id"]) in _used_choices
	return result


func can_choose(id: String) -> bool:
	var option := _find_choice(id)
	if option.is_empty() or not _valid_choice(option, PHASE_KEYS[phase]):
		return false
	if id in _used_choices:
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
	var responses: Dictionary = _variant().get("responses", {})
	feedback = str(responses.get(id, option["response"]))
	if phase == Phase.REST:
		day += 1
	var next_phase := PHASE_KEYS.find(str(option["next"])) as Phase
	if next_phase != phase:
		_used_choices.clear()
		details.leave_room()
	elif bool(option.get("once_per_visit", false)):
		_used_choices.append(id)
	phase = next_phase
	return true


## Details are free observations/prop states, never purchases or production.
## The controller additionally blocks them while any station owns input.
func interact_detail(id: String) -> Dictionary:
	if phase == Phase.SHIFT:
		return {}
	return details.interact(PHASE_KEYS[phase], id, day)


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
	details.leave_room()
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
		"last_shift": last_shift.duplicate(true),
		"used_choices": _used_choices.duplicate(),
		"details": details.snapshot()
	}


## Accepts JSON round-tripped values as well as native GDScript values. Reject
## malformed snapshots completely before changing anything. Restoring SHIFT
## clears the owned instance so make_shift() creates a fresh READY station.
func restore(saved: Dictionary) -> bool:
	if not _whole_number(saved.get("version"), 1, SAVE_VERSION):
		return false
	# Existing v1 enum values stay unchanged. New visit IDs are appended.
	var maximum_phase := Phase.REST if int(saved["version"]) == 1 else Phase.STORE
	if not _whole_number(saved.get("phase"), Phase.HOME, maximum_phase):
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
	if saved_phase in [Phase.MORNING, Phase.REST, Phase.BAR, Phase.STORE]:
		if not _valid_summary(summary) or int(summary["day"]) != saved_day:
			return false
	elif not summary.is_empty():
		if not _valid_summary(summary) or int(summary["day"]) >= saved_day:
			return false
	elif saved_day > int(config.get("start", {}).get("day", 1)):
		return false
	var used: Variant = saved.get("used_choices", []) if int(saved["version"]) >= 2 else []
	if not (used is Array) or used.size() > 3 or (int(saved["version"]) >= 2 and not saved.has("used_choices")):
		return false
	var restored_used: Array[String] = []
	var options: Array = config.get("screens", {}).get(PHASE_KEYS[saved_phase], {}).get("choices", [])
	for id: Variant in used:
		if not (id is String) or id in restored_used:
			return false
		var found := false
		for option: Dictionary in options:
			if option["id"] == id and bool(option.get("once_per_visit", false)):
				found = true
		if not found:
			return false
		restored_used.append(id)
	var restored_details = Details.new()
	if int(saved["version"]) >= 3:
		if not (saved.get("details") is Dictionary) or not restored_details.restore(saved["details"], PHASE_KEYS[saved_phase], saved_day):
			return false
	phase = saved_phase
	day = saved_day
	money = int(saved["money"])
	focus = float(saved["focus"])
	health = float(saved["health"])
	feedback = str(saved["feedback"])
	last_shift = _copy_summary(summary)
	_active_shift = null
	_used_choices = restored_used
	details = restored_details
	return true


func _screen() -> Dictionary:
	var screens: Dictionary = config.get("screens", {})
	return screens.get(PHASE_KEYS[phase], {})


func _variant() -> Dictionary:
	var variants: Array = _screen().get("variants", [])
	if variants.is_empty():
		return {}
	# The last authored day remains in use, rather than resetting the decline.
	return variants[mini(day - 1, variants.size() - 1)]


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
	if option.has("once_per_visit") and not (option["once_per_visit"] is bool):
		return false
	# A self-transition is a single, free, stat-neutral conversation, never a
	# repeatable purchase or an accidental focus/health farming loop.
	if option["next"] == key:
		if not bool(option.get("once_per_visit", false)) or int(option["cost"]) != 0:
			return false
		if float(option["focus_delta"]) != 0.0 or float(option["health_delta"]) != 0.0:
			return false
	elif bool(option.get("once_per_visit", false)):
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
			if int(option["cost"]) == 0 and option["next"] != key:
				has_free_choice = true
		if key != "SHIFT" and not has_free_choice:
			return false
		if not (screen.get("variants", []) is Array):
			return false
		for variant: Variant in screen.get("variants", []):
			if not (variant is Dictionary):
				return false
			if variant.has("description") and (not (variant["description"] is String) or str(variant["description"]).is_empty()):
				return false
			if not (variant.get("responses", {}) is Dictionary):
				return false
			for id: Variant in variant.get("responses", {}):
				if not seen.has(id) or not (variant["responses"][id] is String) or str(variant["responses"][id]).is_empty():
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
