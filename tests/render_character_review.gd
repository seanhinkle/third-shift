extends SceneTree
## Deterministic native review/movie. Requires a real rendering display (X11 is
## sufficient with software OpenGL). Never opens or modifies a campaign save.
const PreviewScene = preload("res://scenes/character_preview.tscn")
const DailyScene = preload("res://scenes/day_loop.tscn")
const StationScene = preload("res://scenes/station.tscn")
const OUT := "res://build/character-review/"

func _initialize() -> void:
	call_deferred("_run")

func _capture(name: String) -> void:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var error := image.save_png(OUT + name + ".png")
	if error != OK:
		printerr("Capture failed: ", name, " / ", error)
		quit(1)

func _key(target: Control, code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	target._input(event)

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var preview: Control = PreviewScene.instantiate()
	root.add_child(preview)
	await process_frame
	for code in [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5]:
		_key(preview, code)
		for i in range(48):
			await process_frame
			if i == 22:
				await _capture("cast-" + str(preview.state))
	_key(preview, KEY_1)
	for actor in preview.actors:
		actor.auto_advance = false
		actor.motion.elapsed = 4.7 - actor.motion.phase + 0.05
		actor.advance_animation(0.0)
	await process_frame
	await _capture("cast-blink-alignment")
	_key(preview, KEY_M)
	for actor in preview.actors:
		actor.advance_animation(0.0)
	await process_frame
	await _capture("cast-reduced-motion")
	_key(preview, KEY_M)
	preview.queue_free()
	await process_frame
	var screen: Control = DailyScene.instantiate()
	screen.saving_enabled = false
	root.add_child(screen)
	await process_frame
	screen.choose_option("skip_prep")
	screen.choose_option("diner")
	await process_frame
	await _capture("diner")
	screen.daily.phase = DailyModel.Phase.MORNING
	await process_frame
	await _capture("morning")
	screen.queue_free()
	await process_frame
	var station: Control = StationScene.instantiate()
	root.add_child(station)
	await process_frame
	station.model.start()
	station.model.start_break()
	await process_frame
	await _capture("smoke-break")
	station.model.set_paused(true)
	await process_frame
	await _capture("paused-break")
	station.queue_free()
	await process_frame
	print("Character review captured under build/character-review; no player save touched")
	quit(0)
