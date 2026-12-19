extends SceneTree
## Behavioral presentation checks, with no writes to the player's save.
const Motion = preload("res://scripts/character_motion.gd")
const Portrait = preload("res://scripts/character_portrait.gd")
const Cast = preload("res://scripts/character_catalog.gd")
const DailyScene = preload("res://scenes/day_loop.tscn")
const PreviewScene = preload("res://scenes/character_preview.tscn")
const StationScene = preload("res://scenes/station.tscn")
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", label)

func _run() -> void:
	var a := Motion.new(0.7)
	var b := Motion.new(0.7)
	a.set_state("talk")
	b.set_state("talk")
	for i in range(90): a.advance(1.0 / 30.0)
	for i in range(180): b.advance(1.0 / 60.0)
	_check(is_equal_approx(a.clip_time, b.clip_time) and a.sample() == b.sample(), "30/60fps produce the same pose and timing")
	var before := a.clip_time
	_check(a.set_state("talk") and is_equal_approx(before, a.clip_time), "Repeated state refresh does not restart talking")
	_check(not a.set_state("missing") and a.state == "talk", "Invalid states preserve playback")
	_check(not a.set_state("smoke"), "Nonlooping action cannot become a permanent loop")
	a.advance(10.0, true)
	_check(is_equal_approx(a.clip_time, before), "Pause freezes presentation")
	a.advance(-1.0)
	a.advance(NAN)
	_check(is_equal_approx(a.clip_time, before), "Invalid delta never corrupts the clock")
	a.set_state("listen")
	_check(a.play_once("smoke") and not a.play_once("smoke"), "A repeated trigger cannot restart an inhale")
	a.set_state("tired")
	_check(a.state == "smoke", "Requested base state waits for the action to finish")
	a.advance(a.duration("smoke") + 0.4)
	_check(a.state == "tired" and not a.one_shot and is_equal_approx(a.clip_time, 0.4), "Action returns to requested base state with leftover time")
	var neutral := a.sample(true)
	_check(neutral["head_y"] == 0 and neutral["mouth"] == 0 and not neutral["blink"] and neutral["smoke"] == 0, "Reduced motion removes all animated channels")
	_check(is_equal_approx(b.elapsed, 3.0), "Another actor's clock is independent")
	a.advance(10000.0)
	_check(a.clip_time >= 0.0 and a.clip_time < a.duration(a.state), "Large frame deltas remain bounded")

	var ids: Array = Cast.ids()
	_check(ids.size() == 9, "All nine designed characters have stable runtime IDs")
	var occupied := {}
	for id in ids:
		var d := Cast.character(str(id))
		var texture: Texture2D = load(str(d["atlas"]))
		var r: Array = d["region"]
		_check(r[0] >= 0 and r[1] >= 0 and r[0] + r[2] <= texture.get_width() and r[1] + r[3] <= texture.get_height(), "%s has an in-bounds atlas cell" % id)
		var key := str(d["atlas"]) + str(r)
		_check(not occupied.has(key), "%s does not reuse someone else's cell" % id)
		occupied[key] = true
		var good := true
		for p in d["eyes"] + [d["mouth"]]:
			good = good and p[0] >= 0 and p[0] < 64 and p[1] >= 0 and p[1] < 44
		_check(good, "%s facial anchors are inside the head layer" % id)
	_check(Cast.speaker("DINER") == "patty" and Cast.break_actor() == "player", "Scene speakers use stable IDs")
	_check(Cast.choice_portrait("bar") == "joan" and Cast.choice_portrait("liquor_store") == "ray", "Morning destinations use the right characters")
	_check(Cast.character("unknown").is_empty(), "Unknown characters have a safe empty lookup")
	var copy := Cast.character("patty")
	copy["name"] = "changed"
	_check(Cast.character("patty")["name"] == "Patty", "Callers cannot mutate the shared cast")

	var p := Portrait.new()
	var q := Portrait.new()
	p.set_character("patty")
	q.set_character("patty")
	p.auto_advance = false
	q.auto_advance = false
	root.add_child(p)
	root.add_child(q)
	_check(p.material != q.material, "Actors have separate shader state")
	p.talk_for(0.3)
	p.advance_animation(0.5)
	_check(p.motion.base_state == "listen" and q.motion.state == "idle", "Talk burst ends without changing another actor")
	_check(is_equal_approx(p.motion.clip_time, 0.2), "Speech transition preserves only the leftover frame time")
	_check(not p.set_character("missing") and p.character_id == "patty", "Invalid identity preserves the current actor")
	var elapsed: float = p.motion.elapsed
	p.advance_animation(2.0, true)
	_check(is_equal_approx(elapsed, p.motion.elapsed), "View pause also freezes its own clock")
	Portrait.reduced_motion_enabled = true
	p.advance_animation(0.2)
	_check(p._pose["head_y"] == 0 and p._pose["mouth"] == 0, "Session motion preference reaches the view")
	Portrait.reduced_motion_enabled = false
	p.set_character("joan")
	q.set_character("joan")
	p.talk_for(3.2)
	q.talk_for(3.2)
	for i in range(240): p.advance_animation(1.0 / 30.0)
	for i in range(480): q.advance_animation(1.0 / 60.0)
	_check(p.motion.state == q.motion.state and is_equal_approx(p.motion.clip_time, q.motion.clip_time), "Speech and habitual smoke triggers agree at 30/60fps")
	p.queue_free()
	q.queue_free()

	var screen: Control = DailyScene.instantiate()
	screen.saving_enabled = false
	root.add_child(screen)
	await process_frame
	_check(not screen.diner_portrait.visible, "Diner actor is hidden in the kitchen")
	screen.choose_option("skip_prep")
	screen.choose_option("diner")
	screen._sync_portraits()
	_check(screen.diner_portrait.visible and screen.diner_portrait.character_id == "patty", "Actual diner screen shows the designed waitress")
	var snapshot: Dictionary = screen.daily.snapshot().duplicate(true)
	screen.diner_portrait.advance_animation(8.0)
	_check(screen.daily.snapshot() == snapshot, "Talking and smoking cannot alter money, health, phase or saved data")
	screen.confirm_reset = true
	screen._sync_portraits()
	_check(not screen.diner_portrait.visible, "Portrait cannot draw over the reset modal")
	screen.confirm_reset = false
	screen.daily.phase = DailyModel.Phase.MORNING
	screen._sync_portraits()
	_check(screen.destination_portraits["bar"].visible and screen.destination_portraits["liquor_store"].visible, "Destination previews appear only on morning choices")
	screen.queue_free()
	await process_frame
	var station: Control = StationScene.instantiate()
	root.add_child(station)
	station.set_process(false)
	station.break_portrait.auto_advance = false
	_check(station.break_portrait.character_id == "player" and not station.break_portrait.visible, "Station uses the same hidden player rig before a break")
	station.model.start()
	station._take_break()
	station._process(0.0)
	_check(station.break_portrait.visible and station.break_portrait.motion.state == "smoke", "Break begins the player's one-shot smoking action")
	station.break_portrait.advance_animation(0.4)
	var frozen: float = station.break_portrait.motion.elapsed
	station._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	station._process(0.1)
	station.break_portrait.advance_animation(1.0, station.break_portrait.animation_paused)
	_check(station.model.paused and not station.break_portrait.visible and is_equal_approx(frozen, station.break_portrait.motion.elapsed), "Focus loss hides and freezes the break portrait behind pause")
	station.model.set_paused(false)
	station._process(0.0)
	_check(station.break_portrait.visible, "Resume restores the same portrait")
	station.model.advance(station.model.break_remaining)
	station._process(0.0)
	_check(not station.break_portrait.visible, "Returning to work hides the smoke actor")
	station.queue_free()
	await process_frame
	var preview: Control = PreviewScene.instantiate()
	root.add_child(preview)
	await process_frame
	_check(preview.actors.size() == 9, "Standalone preview instantiates the whole cast")
	preview.queue_free()
	await process_frame
	print("Character animation: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
