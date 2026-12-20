extends SceneTree
## Short native visual walkthrough. Advances owned shift models only in this
## test fixture, never adds a time-skip to the released game or touches a save.
const DailyScene = preload("res://scenes/day_loop.tscn")
const OUT := "res://build/morning-review/"
var screen: Control

func _initialize() -> void:
	call_deferred("_run")

func _hold(frames: int) -> void:
	for i in range(frames):
		await process_frame

func _capture(name: String) -> void:
	await RenderingServer.frame_post_draw
	var error := root.get_texture().get_image().save_png(OUT + name + ".png")
	if error != OK:
		printerr("Capture failed: ", name)
		quit(1)

func _finish_shift() -> void:
	await process_frame
	screen.station.model.start()
	screen.station.model.advance(screen.station.model.duration)
	screen.station._acknowledge_results()
	await process_frame

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	screen = DailyScene.instantiate()
	screen.saving_enabled = false
	root.add_child(screen)
	await process_frame
	screen.choose_option("skip_prep")
	screen.choose_option("diner")
	await _hold(18)
	await _capture("01-diner-day-one")
	screen.choose_option("just_coffee")
	await _finish_shift()
	screen.choose_option("bar")
	await _hold(24)
	await _capture("02-white-horse-arrival")
	screen.choose_option("bar_chat")
	await _hold(36)
	await _capture("03-white-horse-conversation")
	screen.confirm_reset = true
	screen._sync_portraits()
	await _hold(2)
	await _capture("04-reset-modal")
	screen.confirm_reset = false
	screen._sync_portraits()
	screen.choose_option("bar_drink")
	await _hold(18)
	await _capture("05-home-after-bar")
	screen.choose_option("sleep")
	screen.choose_option("skip_prep")
	screen.choose_option("diner")
	await _hold(18)
	await _capture("06-diner-day-two")
	screen.choose_option("just_coffee")
	await _finish_shift()
	screen.choose_option("liquor_store")
	await _hold(24)
	await _capture("07-super-k-arrival")
	screen.choose_option("store_chat")
	await _hold(36)
	await _capture("08-super-k-conversation")
	screen.choose_option("store_bottle")
	await _hold(18)
	await _capture("09-home-after-store")
	screen.choose_option("sleep")
	screen.choose_option("skip_prep")
	screen.choose_option("diner")
	await _hold(18)
	await _capture("10-diner-day-three")
	screen.queue_free()
	await process_frame
	print("Morning visits reviewed through three authored days; no player save touched")
	quit(0)
