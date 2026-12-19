class_name CharacterMotion
extends RefCounted
## A small, deterministic presentation clock. It never advances game rules.
var definitions: Dictionary
var state: String = "idle"
var base_state: String = "idle"
var elapsed: float = 0.0
var clip_time: float = 0.0
var phase: float = 0.0
var one_shot: bool = false

func _init(offset: float = 0.0) -> void:
	definitions = JSON.parse_string(FileAccess.get_file_as_string("res://data/character_animations.json"))
	phase = offset

func duration(id: String) -> float:
	var seconds := 0.0
	for frame in definitions.get("clips", {}).get(id, {}).get("frames", []):
		seconds += float(frame.get("duration", 0.0))
	return seconds

func set_state(id: String) -> bool:
	var clip: Dictionary = definitions.get("clips", {}).get(id, {})
	if clip.is_empty() or not bool(clip.get("loop", false)):
		return false
	base_state = id
	# Repeated scene refreshes must not restart a clip or interrupt an inhale.
	if not one_shot and state != id:
		state = id
		clip_time = 0.0
	return true

func play_once(id: String) -> bool:
	var clip: Dictionary = definitions.get("clips", {}).get(id, {})
	if one_shot or clip.is_empty() or bool(clip.get("loop", true)):
		return false
	state = id
	clip_time = 0.0
	one_shot = true
	return true

func advance(delta: float, paused: bool = false) -> void:
	if paused or not is_finite(delta) or delta <= 0.0:
		return
	elapsed += delta
	clip_time += delta
	var length := duration(state)
	if length <= 0.0:
		return
	if one_shot and clip_time >= length:
		clip_time -= length
		state = base_state
		one_shot = false
		length = duration(state)
	if not one_shot and length > 0.0:
		clip_time = fposmod(clip_time, length)

func sample(reduced_motion: bool = false) -> Dictionary:
	var pose := {"head_y": 0, "mouth": 0, "smoke": 0, "blink": false, "smoke_progress": 0.0}
	if reduced_motion:
		return pose
	var remaining := clip_time
	var frames: Array = definitions.get("clips", {}).get(state, {}).get("frames", [])
	for frame in frames:
		if remaining < float(frame.get("duration", 0.0)):
			for channel in ["head_y", "mouth", "smoke"]:
				pose[channel] = int(frame.get(channel, 0))
			break
		remaining -= float(frame.get("duration", 0.0))
	var blink_duration := float(definitions.get("tired_blink_duration" if state == "tired" else "blink_duration", 0.12))
	pose["blink"] = fposmod(elapsed + phase, float(definitions.get("blink_period", 4.7))) < blink_duration
	if state == "smoke":
		pose["smoke_progress"] = clampf((clip_time - 1.5) / 1.1, 0.0, 1.0)
	return pose
