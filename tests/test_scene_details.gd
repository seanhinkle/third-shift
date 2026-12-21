extends SceneTree
## Meaningful campaign/save/input integration. Never uses the player's save.
const Daily = preload("res://scripts/daily_model.gd")
const Scene = preload("res://scenes/day_loop.tscn")
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ",label)

func key(scene: Control, code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	scene._input(event)

func reject(model: Daily, bad: Dictionary, label: String) -> void:
	var before := model.snapshot()
	check(not model.restore(bad) and model.snapshot() == before,label)

func morning(model: Daily) -> void:
	check(model.choose("skip_prep"),"Free preparation remains available")
	check(model.choose("go_to_work"),"Free direct work route remains available")
	var shift := model.make_shift()
	check(shift.start(),"Start genuine model-owned shift")
	shift.advance(shift.duration)
	check(model.settle_shift(shift),"Genuine shift pays once")
	check(not model.settle_shift(shift),"A prop cannot reopen settled pay")

func _fixtures() -> void:
	var fixtures := {}
	var home := Daily.new()
	fixtures["home"] = home.snapshot()
	home.interact_detail("H02")
	morning(home)
	home.choose("go_home")
	fixtures["rest"] = home.snapshot()
	home.choose("sleep")
	fixtures["home_day_two"] = home.snapshot()
	var diner := Daily.new()
	diner.choose("skip_prep")
	for option: Dictionary in diner.choices():
		if option["next"] == "DINER":
			diner.choose(option["id"])
			break
	fixtures["diner"] = diner.snapshot()
	diner.interact_detail("D06")
	for i in range(10): diner.interact_detail("D12")
	check(diner.details.value("D12") == 3,"Repeated bell rings saturate rather than generating endless speech")
	diner.interact_detail("D06")
	check(diner.details.value("D06") == 1,"Repair remains fixed on repeat inspection")
	for option: Dictionary in diner.choices():
		if option["cost"] == 0: diner.choose(option["id"]); break
	var shift := diner.make_shift()
	shift.start()
	shift.advance(shift.duration)
	diner.settle_shift(shift)
	diner.choose("go_home")
	diner.choose("sleep")
	diner.choose("skip_prep")
	for option: Dictionary in diner.choices():
		if option["next"] == "DINER": diner.choose(option["id"]); break
	fixtures["diner_day_two"] = diner.snapshot()
	for route in ["bar","liquor_store"]:
		var model := Daily.new()
		morning(model)
		model.choose(route)
		fixtures["bar" if route == "bar" else "store"] = model.snapshot()
	var toy := Daily.new()
	toy.details.interact("BAR","B04",1)
	check(not toy.details.interact("BAR","B04",2)["later"],"Coaster callback is not awarded without a collapse")
	toy.details.interact("BAR","B04",2)
	check(toy.details.memory.get("B04",0) == 1,"Authored collapse creates its bounded later cue")
	check(toy.details.interact("BAR","B04",3)["later"],"Coaster callback follows an actual previous-day collapse")
	for checkpoint: Dictionary in fixtures.values():
		var verified := Daily.new()
		check(verified.restore(checkpoint),"Browser fixture is a valid model-owned checkpoint")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build"))
	var file := FileAccess.open("res://build/detail-fixtures.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(fixtures))
	file.close()

func _run() -> void:
	var model := Daily.new()
	var home := model.details.items("HOME")
	check(not home.is_empty(),"First batch includes home objects")
	if home.is_empty():
		quit(1)
		return
	var id: String = home[0]["id"]
	var before := model.snapshot()
	for i in range(15):
		check(not model.interact_detail(id).is_empty(),"Repeated prop input has a valid bounded response")
	var after := model.snapshot()
	for field in ["phase","day","money","focus","health","last_shift","used_choices"]:
		check(after[field] == before[field],"Prop does not alter campaign " + field)
	check(model.details.seen.size() == 1,"Repeated clicks do not create unbounded seen records")
	check(model.details.value(id) < home[0]["states"].size(),"Cyclic state stays bounded")
	var loaded := Daily.new()
	check(loaded.restore(JSON.parse_string(JSON.stringify(after))),"Actual JSON round-trip restores v3 prop state")
	check(loaded.details.snapshot() == model.details.snapshot(),"Restored values and observation memory match")
	for version in [1,2]:
		var legacy := before.duplicate(true)
		legacy["version"] = version
		legacy.erase("details")
		if version == 1: legacy.erase("used_choices")
		var migrated := Daily.new()
		check(migrated.restore(legacy),"Version %d still loads" % version)
		check(migrated.money == before["money"] and migrated.details.seen.is_empty(),"Legacy migration preserves money with empty detail memory")
		check(migrated.snapshot()["version"] == 3,"Next checkpoint uses version3")
	var bad := after.duplicate(true)
	bad.erase("details")
	reject(model,bad,"Missing v3 details rejects atomically")
	bad = after.duplicate(true)
	bad["details"]["seen"]["unknown_prop"] = {"first":1,"last":1}
	reject(model,bad,"Unknown persistent IDs reject atomically")
	bad = after.duplicate(true)
	bad["details"]["seen"][id]["last"] = 999
	reject(model,bad,"Future observation timestamps reject atomically")
	bad = after.duplicate(true)
	var field := "memory" if home[0].get("persistent",false) else "visit"
	bad["details"][field][id] = 0.5
	reject(model,bad,"Fractional prop state rejects atomically")
	var frozen := model.snapshot()
	check(model.interact_detail("not_a_prop").is_empty() and model.snapshot() == frozen,"Invalid prop is a no-op")
	morning(model)
	check(model.details.visit.is_empty(),"Leaving rooms clears visit-local state")
	for route in ["bar","liquor_store"]:
		var visiting := Daily.new()
		check(visiting.restore(model.snapshot()),"Restore a genuinely paid morning")
		check(visiting.choose(route),"Enter venue freely")
		var stats := [visiting.money,visiting.focus,visiting.health]
		for prop: Dictionary in visiting.details.items(Daily.PHASE_KEYS[visiting.phase]):
			check(not visiting.interact_detail(prop["id"]).is_empty(),"Venue object responds")
		check([visiting.money,visiting.focus,visiting.health] == stats,"Venue inspection cannot purchase or consume")
		check(visiting.choose("leave_bar" if route == "bar" else "leave_store"),"Free venue exit survives all observations")
		check(visiting.choose("sleep"),"Sleep follows free exit")
		var callback := visiting.interact_detail(id)
		check(not callback.is_empty() and visiting.day == 2 and callback["later"],"Seen home object earns a next-day callback")
		check(visiting.details.seen[id]["first"] == 1,"Same campaign preserves the actual first observation day")
	# Actual controller input and disk checkpoint, with an isolated path.
	var path := "user://details_test_%d.json" % Time.get_ticks_usec()
	var scene: Control = Scene.instantiate()
	scene.save_path = path
	root.add_child(scene)
	await process_frame
	key(scene,KEY_I)
	check(scene.detail_view.looking,"I opens the equivalent keyboard list")
	key(scene,KEY_1)
	check(not scene.detail_view.response.is_empty(),"Number selects a prop while list is open")
	var original_phase: int = scene.daily.phase
	key(scene,KEY_2)
	check(scene.daily.phase == original_phase,"Modal numeric input cannot buy preparation")
	check(not scene.choose_option("skip_prep"),"Direct controller choice is blocked behind the prop modal")
	var persisted: Dictionary = scene.daily.details.snapshot()
	check(FileAccess.file_exists(path),"Interacting writes the normal safe checkpoint")
	key(scene,KEY_ESCAPE)
	check(not scene.detail_view.is_open(),"Escape leaves the prop without advancing the day")
	scene.queue_free()
	await process_frame
	scene = Scene.instantiate()
	scene.save_path = path
	root.add_child(scene)
	await process_frame
	check(scene.daily.details.snapshot() == persisted,"Scene close/reopen restores actual saved prop state")
	check(not scene.detail_view.is_open(),"Reopen keeps world state without reopening a stale modal")
	check(scene.choose_option("skip_prep") and scene.choose_option("go_to_work"),"Normal numbered-route choices remain usable")
	var shift_snapshot: float = scene.station.model.remaining
	check(not scene.interact_detail(id) and scene.station.model.remaining == shift_snapshot,"Station owns input; prop interaction cannot change the shift clock")
	scene.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	_fixtures()
	print("Scene details: %d checks, %d failures" % [checks,failures])
	quit(0 if failures == 0 else 1)
