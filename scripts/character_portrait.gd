class_name CharacterPortrait
extends Control
## Reusable view: source identity + shared motion + an instance-local material.
## The view owns no stats, rewards, dialogue, phase transitions or save writes.
const Motion = preload("res://scripts/character_motion.gd")
const Catalog = preload("res://scripts/character_catalog.gd")
const PortraitShader = preload("res://assets/characters/portrait.gdshader")
static var reduced_motion_enabled: bool = false # Session preference, not campaign state.

var character_id: String = ""
var definition: Dictionary = {}
var motion: RefCounted
var animation_paused: bool = false
var smoking: bool = false
var auto_advance: bool = true
var automatic_smoke: bool = true
var _texture: Texture2D
var _region: Rect2
var _pose: Dictionary = {}
var _talk_remaining: float = -1.0
var _smoke_wait: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	clip_contents = true
	if character_id.is_empty():
		set_character("player")

func set_character(id: String) -> bool:
	if id == character_id:
		return true
	var entry: Dictionary = Catalog.character(id)
	if entry.is_empty():
		return false
	character_id = id
	definition = entry
	_texture = load(str(entry["atlas"]))
	var r: Array = entry["region"]
	_region = Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3]))
	motion = Motion.new(float(entry.get("phase", 0.0)))
	_talk_remaining = -1.0
	_smoke_wait = 0.0
	smoking = false
	var instance_material := ShaderMaterial.new()
	instance_material.shader = PortraitShader
	var dimensions := _texture.get_size()
	instance_material.set_shader_parameter("cell_uv", Vector4(_region.position.x / dimensions.x, _region.position.y / dimensions.y, _region.size.x / dimensions.x, _region.size.y / dimensions.y))
	var eyes: Array = entry["eyes"]
	instance_material.set_shader_parameter("left_eye", Vector2(eyes[0][0], eyes[0][1]))
	instance_material.set_shader_parameter("right_eye", Vector2(eyes[1][0], eyes[1][1]))
	var mouth: Array = entry["mouth"]
	instance_material.set_shader_parameter("mouth", Vector2(mouth[0], mouth[1]))
	material = instance_material
	_update_pose()
	return true

func set_state(id: String) -> bool:
	if motion == null:
		return false
	_talk_remaining = -1.0
	return motion.set_state(id)

func talk_for(seconds: float) -> void:
	if motion != null and is_finite(seconds) and seconds > 0.0:
		motion.set_state("talk")
		_talk_remaining = seconds

func play_smoke() -> bool:
	return motion != null and motion.play_once("smoke")

func _process(delta: float) -> void:
	if auto_advance and is_visible_in_tree():
		advance_animation(delta, animation_paused)

func advance_animation(delta: float, paused: bool = false) -> void:
	if motion == null:
		return
	if not paused and is_finite(delta) and delta > 0.0:
		var has_cigarette := automatic_smoke and (bool(definition.get("always_cigarette", false)) or smoking)
		var interval := maxf(float(definition.get("smoke_interval", 5.4)), 0.1)
		if has_cigarette and _smoke_wait + delta >= interval and not motion.one_shot:
			var before_action := maxf(0.0, interval - _smoke_wait)
			_advance_talk(before_action)
			motion.play_once("smoke")
			_advance_talk(delta - before_action)
			_smoke_wait = fposmod(_smoke_wait + delta, interval)
		else:
			_advance_talk(delta)
			if has_cigarette:
				_smoke_wait += delta
	_update_pose()

func _advance_talk(delta: float) -> void:
	# Split at the end of a speech burst so its last frame is independent of FPS.
	if _talk_remaining > 0.0:
		var talking := minf(delta, _talk_remaining)
		motion.advance(talking)
		delta -= talking
		_talk_remaining = maxf(0.0, _talk_remaining - talking)
		if _talk_remaining == 0.0:
			motion.set_state("listen")
	motion.advance(delta)

func _update_pose() -> void:
	_pose = motion.sample(reduced_motion_enabled)
	material.set_shader_parameter("blink", bool(_pose["blink"]))
	material.set_shader_parameter("mouth_shape", int(_pose["mouth"]))
	material.set_shader_parameter("cigarette", bool(definition.get("always_cigarette", false)) or smoking)
	material.set_shader_parameter("smoke_stage", int(_pose["smoke"]))
	material.set_shader_parameter("smoke_progress", float(_pose["smoke_progress"]))
	queue_redraw()

func _draw() -> void:
	if _texture == null or _pose.is_empty():
		return
	var split := float(motion.definitions.get("head_split_y", 44))
	var ratio := split / 64.0
	var head_height := _region.size.y * ratio
	var body_source := Rect2(_region.position + Vector2(0, head_height), Vector2(_region.size.x, _region.size.y - head_height))
	var head_source := Rect2(_region.position, Vector2(_region.size.x, head_height))
	# Only integer logical pixel offsets; torso and cell pivot stay fixed.
	draw_texture_rect_region(_texture, Rect2(0, size.y * ratio, size.x, size.y * (1.0 - ratio)), body_source)
	draw_texture_rect_region(_texture, Rect2(0, int(_pose["head_y"]) * size.y / 64.0, size.x, size.y * ratio), head_source)
