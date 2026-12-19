class_name CharacterCatalog
extends RefCounted
## Stable identity and scene bindings. No campaign state or invented dialogue.
static var _data: Dictionary = {}

static func data() -> Dictionary:
	if _data.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters.json"))
		if parsed is Dictionary:
			_data = parsed
	return _data.duplicate(true)

static func ids() -> Array:
	return data().get("characters", {}).keys()

static func character(id: String) -> Dictionary:
	var entry: Variant = data().get("characters", {}).get(id, {})
	return entry if entry is Dictionary else {}

static func speaker(screen_name: String) -> String:
	return str(data().get("screen_speakers", {}).get(screen_name, ""))

static func choice_portrait(choice_id: String) -> String:
	return str(data().get("choice_portraits", {}).get(choice_id, ""))

static func break_actor() -> String:
	return str(data().get("smoke_break_actor", "player"))
