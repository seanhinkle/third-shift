class_name SceneDetails
extends RefCounted
## Bounded, stat-neutral prop interactions. Campaign owns this state; views
## own animation only. Content is deliberately limited to existing day screens.
const PATH := "res://data/scene_details.json"
const KEYS := ["HOME", "COMMUTE", "DINER", "MORNING", "REST", "BAR", "STORE"]
const STYLES := ["fridge", "papers", "curtains", "stool", "bell", "lights", "coasters", "label"]
var entries: Array = []
var seen: Dictionary = {}
var memory: Dictionary = {}
var visit: Dictionary = {}

func _init() -> void:
	if FileAccess.file_exists(PATH):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if parsed is Dictionary and valid_content(parsed):
			entries = parsed["props"].duplicate(true)
	if entries.is_empty():
		push_error("Third Shift: scene detail content missing or invalid.")

func reset() -> void:
	seen.clear()
	memory.clear()
	visit.clear()

func leave_room() -> void:
	visit.clear()

func items(key: String) -> Array:
	var result: Array = []
	for entry: Dictionary in entries:
		if entry["phase"] == key:
			result.append(entry.duplicate(true))
	return result

func item(id: String) -> Dictionary:
	for entry: Dictionary in entries:
		if entry["id"] == id:
			return entry.duplicate(true)
	return {}

func value(id: String) -> int:
	var entry := item(id)
	if entry.is_empty():
		return 0
	return int(memory.get(id, 0) if entry.get("persistent", false) else visit.get(id, 0))

func interact(key: String, id: String, day: int) -> Dictionary:
	var entry := item(id)
	if entry.is_empty() or entry["phase"] != key or day < 1:
		return {}
	var previous: Dictionary = seen.get(id, {})
	var later := not previous.is_empty() and int(previous["last"]) < day
	if entry.get("later_requires_milestone",false) and int(memory.get(id,0)) == 0:
		later = false
	var current := value(id)
	var next: int = mini(current + 1, entry["states"].size() - 1) if entry.get("saturate",false) else (current + 1) % entry["states"].size()
	if entry.get("persistent", false):
		memory[id] = next
	else:
		visit[id] = next
	seen[id] = {"first": int(previous.get("first", day)), "last": day}
	var text: String = entry["responses"][next]
	if next == current and not str(entry.get("repeat", "")).is_empty():
		text = str(entry["repeat"])
	if later and not str(entry.get("later", "")).is_empty():
		text = str(entry["later"]) if entry.get("later_replaces",false) else text + "\n\n" + str(entry["later"])
	if next == entry["states"].size()-1 and entry.get("remember_last",false):
		memory[id] = 1
	return {"id": id, "label": entry["label"], "state": entry["states"][next],
		"text": text, "action": entry.get("actions",[])[next] if entry.has("actions") else entry["action"], "speaker": "" if next == current and entry.get("quiet_repeat",false) else entry.get("speaker", ""),
		"value": next, "later": later}

func snapshot() -> Dictionary:
	return {"seen": seen.duplicate(true), "memory": memory.duplicate(), "visit": visit.duplicate()}

func restore(candidate: Dictionary, key: String, day: int) -> bool:
	for field: String in ["seen", "memory", "visit"]:
		if not (candidate.get(field) is Dictionary) or candidate[field].size() > entries.size():
			return false
	for id: Variant in candidate["seen"]:
		if not (id is String) or item(id).is_empty():
			return false
		var times: Variant = candidate["seen"][id]
		if not (times is Dictionary) or not whole(times.get("first"), 1, day) or not whole(times.get("last"), 1, day):
			return false
		if int(times["first"]) > int(times["last"]):
			return false
	for field: String in ["memory", "visit"]:
		for id: Variant in candidate[field]:
			if not (id is String):
				return false
			var entry := item(id)
			if entry.is_empty() or not candidate["seen"].has(id):
				return false
			var milestone: bool = field == "memory" and entry.get("remember_last",false)
			if not milestone and bool(entry.get("persistent", false)) != (field == "memory"):
				return false
			if field == "visit" and entry["phase"] != key:
				return false
			if not whole(candidate[field][id], 0, 1 if milestone else entry["states"].size() - 1):
				return false
	seen = {}
	for id: String in candidate["seen"]:
		seen[id] = {"first":int(candidate["seen"][id]["first"]), "last":int(candidate["seen"][id]["last"])}
	memory = {}
	for id: String in candidate["memory"]: memory[id] = int(candidate["memory"][id])
	visit = {}
	for id: String in candidate["visit"]: visit[id] = int(candidate["visit"][id])
	return true

static func whole(value: Variant, low: int, high: int) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value) == floorf(float(value)) and float(value) >= low and float(value) <= high

static func valid_content(candidate: Dictionary) -> bool:
	if not (candidate.get("props") is Array) or candidate["props"].is_empty() or candidate["props"].size() > 24:
		return false
	var ids := {}
	var phase_counts := {}
	for entry: Variant in candidate["props"]:
		if not (entry is Dictionary):
			return false
		for field: String in ["id", "phase", "label", "action", "style"]:
			if not (entry.get(field) is String) or str(entry[field]).is_empty():
				return false
		if ids.has(entry["id"]) or not entry["phase"] in KEYS or not entry["style"] in STYLES:
			return false
		ids[entry["id"]] = true
		phase_counts[entry["phase"]] = int(phase_counts.get(entry["phase"],0)) + 1
		if phase_counts[entry["phase"]] > 3:
			return false
		if not (entry.get("persistent", false) is bool) or not (entry.get("later", "") is String) or not (entry.get("speaker", "") is String):
			return false
		if not (entry.get("rect") is Array) or entry["rect"].size() != 4:
			return false
		var rect: Array = entry["rect"]
		for coordinate: Variant in rect:
			if not (coordinate is int or coordinate is float) or not is_finite(float(coordinate)):
				return false
		if rect[0] < 0 or rect[1] < 0 or rect[2] < 16 or rect[3] < 14 or rect[0] + rect[2] > 522 or rect[1] + rect[3] > 266:
			return false
		if not (entry.get("states") is Array) or not (entry.get("responses") is Array):
			return false
		if entry["states"].size() < 2 or entry["states"].size() > 5 or entry["states"].size() != entry["responses"].size():
			return false
		if entry.has("actions"):
			if not (entry["actions"] is Array) or entry["actions"].size() != entry["states"].size():
				return false
			for action: Variant in entry["actions"]:
				if not (action is String) or str(action).is_empty(): return false
		for flag: String in ["saturate","remember_last","later_requires_milestone","later_replaces","quiet_repeat"]:
			if entry.has(flag) and not (entry[flag] is bool): return false
		if not (entry.get("repeat", "") is String): return false
		for field: String in ["states", "responses"]:
			for text: Variant in entry[field]:
				if not (text is String) or str(text).is_empty():
					return false
	return true
