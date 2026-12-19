extends Control
## Standalone presentation workbench. It never opens a campaign save.
const Portrait = preload("res://scripts/character_portrait.gd")
const Cast = preload("res://scripts/character_catalog.gd")
const STATES := ["idle", "talk", "listen", "tired", "smoke"]
var actors: Array[Control] = []
var state: String = "idle"
var paused: bool = false
var focused: bool = true

func _ready() -> void:
	var ids: Array = Cast.ids()
	for i in range(ids.size()):
		var actor: Control = Portrait.new()
		actor.set_character(str(ids[i]))
		# Manual state comparisons must not be interrupted by habitual actions.
		actor.automatic_smoke = false
		actor.position = Vector2(23 + (i % 3) * 310, 80 + (i / 3) * 142)
		actor.size = Vector2(128, 128)
		add_child(actor)
		actors.append(actor)
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		focused = false
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		focused = true

func _process(_delta: float) -> void:
	for actor in actors:
		actor.animation_paused = paused or not focused
	queue_redraw()

func _input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.keycode >= KEY_1 and event.keycode <= KEY_5:
		state = STATES[event.keycode - KEY_1]
		for actor in actors:
			actor.smoking = state == "smoke"
			if state == "smoke":
				actor.play_smoke()
			else:
				actor.set_state(state)
	elif event.keycode == KEY_SPACE:
		paused = not paused
	elif event.keycode == KEY_M:
		Portrait.reduced_motion_enabled = not Portrait.reduced_motion_enabled
	elif event.keycode == KEY_ESCAPE:
		get_tree().change_scene_to_file("res://scenes/day_loop.tscn")

func _draw() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color("1b2028"))
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(20, 28), "THIRD SHIFT / CAST MOTION PREVIEW", HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color("d2d1ae"))
	draw_string(font, Vector2(20, 51), "1 idle   2 talk   3 listen   4 tired   5 smoke   |   Space pause   M reduce motion   Esc game", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("a6b1b4"))
	for i in range(actors.size()):
		var x := 18 + (i % 3) * 310
		var y := 76 + (i / 3) * 142
		draw_rect(Rect2(x, y, 300, 137), Color("35454d"), false, 1)
		var actor: Control = actors[i]
		draw_string(font, Vector2(x + 143, y + 29), str(actor.definition.get("name", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("d2d1ae"))
		var role := str(actor.definition.get("role", ""))
		# Narrow labels are two short lines, never squeezed over the portrait.
		if role == "White Horse bartender": role = "White Horse\nbartender"
		if role == "Fictional Super-K clerk": role = "Super-K clerk\n(fictional)"
		var lines := role.split("\n")
		for n in range(lines.size()):
			draw_string(font, Vector2(x + 143, y + 51 + n * 16), lines[n], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("a6b1b4"))
		draw_string(font, Vector2(x + 143, y + 101), str(actor.motion.state), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("c5a044"))
	var status := "PAUSED" if paused else ("REDUCED MOTION" if Portrait.reduced_motion_enabled else "LIVE MOTION")
	draw_string(font, Vector2(20, 524), status + "  /  Shared 64px grid; working names. Walking and full-body actions are separate future assets.", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("a6b1b4"))
