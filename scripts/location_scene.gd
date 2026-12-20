class_name LocationScene
extends Control
## Fixed view = background + existing actor rig + small foreground occluders.
## The foreground samples the same source, so counters/registers remain in
## front of the actor without flattened people or duplicate animation code.
const Portrait = preload("res://scripts/character_portrait.gd")
const Cast = preload("res://scripts/character_catalog.gd")
const VIEW := Vector2(522, 266)

class Foreground extends Control:
	var host: Control
	func _draw() -> void:
		if is_instance_valid(host):
			host.paint_foreground(self)

var definitions: Dictionary = {}
var location_key: String = ""
var avatar: Control
var background_in_parent: bool = false
var _foreground: Control
var _definition: Dictionary = {}
var _texture: Texture2D
var _crop: Rect2

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	clip_contents = true
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/locations.json"))
	if parsed is Dictionary:
		definitions = parsed
	avatar = Portrait.new()
	avatar.visible = false
	add_child(avatar)
	_foreground = Foreground.new()
	_foreground.host = self
	_foreground.size = VIEW
	_foreground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_foreground)

func set_location(key: String) -> bool:
	if key == location_key:
		return true
	var entry: Dictionary = definitions.get("locations", {}).get(key, {})
	var actor := Cast.speaker(key)
	if entry.is_empty() or actor.is_empty() or avatar == null:
		return false
	var texture: Texture2D = load(str(entry.get("background", "")))
	if texture == null or not avatar.set_character(actor):
		return false
	location_key = key
	_definition = entry
	_texture = texture
	# Preserve aspect ratio; take a centered crop rather than stretching art.
	var source_size := texture.get_size()
	var width := minf(source_size.x, source_size.y * VIEW.x / VIEW.y)
	var height := width * VIEW.y / VIEW.x
	_crop = Rect2((source_size - Vector2(width, height)) * 0.5, Vector2(width, height))
	var position_data: Array = entry["portrait_position"]
	avatar.position = Vector2(position_data[0], position_data[1])
	var pixels := float(entry["portrait_size"])
	avatar.size = Vector2(pixels, pixels)
	avatar.visible = true
	queue_redraw()
	_foreground.queue_redraw()
	return true

func speak(seconds: float = 3.2) -> void:
	if avatar != null:
		avatar.talk_for(seconds)

func set_animation_paused(paused: bool) -> void:
	if avatar != null:
		avatar.animation_paused = paused

func _draw() -> void:
	if not background_in_parent:
		paint_background(self)

func paint_background(canvas: CanvasItem) -> void:
	if _texture != null:
		canvas.draw_texture_rect_region(_texture, Rect2(Vector2.ZERO, VIEW), _crop)

func paint_foreground(canvas: CanvasItem) -> void:
	if _texture == null:
		return
	for rect: Array in _definition.get("foreground_rects", []):
		var destination := Rect2(rect[0], rect[1], rect[2], rect[3])
		var source := Rect2(_crop.position + destination.position * _crop.size / VIEW, destination.size * _crop.size / VIEW)
		canvas.draw_texture_rect_region(_texture, destination, source)
