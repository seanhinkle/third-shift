extends Control
## Campaign controller. The standalone M1 station remains runnable separately.
## The model owns all choices, prices, stat effects and pay; this scene handles
## input, presentation, safe checkpoint saves and station instancing.

const DailyArt = preload("res://scripts/daily_art.gd")
const StationScene = preload("res://scenes/station.tscn")
const Portrait = preload("res://scripts/character_portrait.gd")
const Cast = preload("res://scripts/character_catalog.gd")
const VisitScene = preload("res://scripts/location_scene.gd")
const DetailsView = preload("res://scripts/scene_details_view.gd")
const COAL := Color("1b2028")
const BLACK := Color("15191d")
const STEEL := Color("35454d")
const GREEN := Color("526861")
const CREAM := Color("d2d1ae")
const YELLOW := Color("c5a044")
const TEXT := Color("e4e0cc")
const MUTED := Color("9ba7a3")
const GOOD := Color("84b68c")
const LOW := Color("dc8b67")
const NEW_GAME_RECT := Rect2(790, 491, 146, 34)
const CANCEL_RECT := Rect2(280, 312, 190, 45)
const RESET_RECT := Rect2(490, 312, 190, 45)
const WEB_SAVED := "third-shift:checkpoint-written"
const WEB_STORAGE_UNAVAILABLE := "third-shift:storage-unavailable"

var daily: DailyModel = DailyModel.new()
var station: Control = null
var saving_enabled: bool = true
var save_path: String = "user://third_shift_m2.json"
var save_status: String = ""
var confirm_reset: bool = false
var font: Font = ThemeDB.fallback_font
var diner_portrait: Control
var destination_portraits: Dictionary = {}
var location_scene: Control
var _portrait_phase: int = -1
var _presentation_focused: bool = true
var detail_view: Control

func _ready() -> void:
	_create_portraits()
	_load_checkpoint()
	detail_view = DetailsView.new()
	detail_view.daily = daily
	detail_view.activated.connect(interact_detail)
	add_child(detail_view)
	if daily.phase == DailyModel.Phase.SHIFT:
		_open_station()
	queue_redraw()

func _process(_delta: float) -> void:
	_sync_portraits()
	if station == null:
		queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_presentation_focused = false
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_presentation_focused = true

func _create_portraits() -> void:
	location_scene = VisitScene.new()
	location_scene.background_in_parent = true
	location_scene.position = Vector2(22, 125)
	location_scene.size = Vector2(522, 266)
	location_scene.visible = false
	add_child(location_scene)
	diner_portrait = Portrait.new()
	diner_portrait.set_character(Cast.speaker("DINER"))
	diner_portrait.position = Vector2(231, 155)
	diner_portrait.size = Vector2(128, 128)
	diner_portrait.visible = false
	add_child(diner_portrait)
	for id in ["go_home", "bar", "liquor_store"]:
		var actor: Control = Portrait.new()
		actor.set_character(Cast.choice_portrait(id))
		actor.size = Vector2(64, 64)
		actor.visible = false
		add_child(actor)
		destination_portraits[id] = actor

func _sync_portraits() -> void:
	if diner_portrait == null:
		return
	var showing := station == null and not confirm_reset
	if detail_view != null:
		detail_view.visible = showing
		detail_view.animation_paused = not _presentation_focused
	var visiting := daily.phase in [DailyModel.Phase.BAR, DailyModel.Phase.STORE]
	location_scene.visible = showing and visiting
	location_scene.set_animation_paused(not _presentation_focused)
	diner_portrait.visible = showing and daily.phase == DailyModel.Phase.DINER
	diner_portrait.animation_paused = not _presentation_focused
	if daily.phase != _portrait_phase:
		_portrait_phase = daily.phase
		if daily.phase == DailyModel.Phase.DINER:
			diner_portrait.talk_for(3.2)
		elif visiting:
			location_scene.set_location(DailyModel.PHASE_KEYS[daily.phase])
			location_scene.speak()
	for id in destination_portraits:
		var actor: Control = destination_portraits[id]
		actor.visible = false
		actor.animation_paused = not _presentation_focused
	if showing and daily.phase == DailyModel.Phase.MORNING:
		var options := daily.choices()
		for i in range(options.size()):
			var id := str(options[i].get("id", ""))
			if destination_portraits.has(id):
				var actor: Control = destination_portraits[id]
				actor.position = _choice_rect(i).position + Vector2(294, 22)
				actor.visible = true

func choose_option(id: String) -> bool:
	# A choice can only be made from its own phase. The station owns all input
	# while the shift is active, and confirmation blocks accidental choices.
	if station != null or confirm_reset or (detail_view != null and detail_view.is_open()):
		return false
	var previous_phase := daily.phase
	if not daily.can_choose(id) or not daily.choose(id):
		queue_redraw()
		return false
	_save_checkpoint()
	if daily.phase == DailyModel.Phase.SHIFT:
		_open_station()
	_sync_portraits()
	if previous_phase == daily.phase and daily.phase in [DailyModel.Phase.BAR, DailyModel.Phase.STORE]:
		location_scene.speak()
	queue_redraw()
	return true

func interact_detail(id: String) -> bool:
	if station != null or confirm_reset:
		return false
	var result := daily.interact_detail(id)
	if result.is_empty():
		return false
	_save_checkpoint()
	detail_view.show_response(result)
	if str(result.get("speaker", "")) == "DINER":
		diner_portrait.talk_for(2.4)
	elif str(result.get("speaker", "")) in ["BAR", "STORE"]:
		location_scene.speak(2.4)
	queue_redraw()
	return true

func detail_context() -> Dictionary:
	return detail_view.context() if detail_view != null else {}

func _open_station() -> void:
	if station != null or daily.phase != DailyModel.Phase.SHIFT:
		return
	var shift := daily.make_shift()
	if shift == null:
		save_status = "Could not open shift."
		return
	var node: Control = StationScene.instantiate()
	node.set("campaign_mode", true)
	node.set("model", shift)
	var arrival_text := daily.feedback
	if save_status.begins_with("Save failed"):
		arrival_text += " (Progress not saved.)"
	node.set("campaign_arrival_text", arrival_text)
	node.connect("shift_acknowledged", _on_shift_acknowledged)
	station = node
	add_child(node)
	queue_redraw()

func _on_shift_acknowledged(shift_model: ShiftModel) -> void:
	# A station is retained until its own completed model has been accepted.
	# Settlement in DailyModel is exact-once even if signaled more than once.
	if station == null or not daily.settle_shift(shift_model):
		return
	var finished := station
	station = null
	_save_checkpoint()
	get_viewport().set_input_as_handled()
	remove_child(finished)
	finished.queue_free()
	queue_redraw()

func _load_checkpoint() -> void:
	if not saving_enabled:
		return
	if OS.has_feature("web"):
		var stored: Variant = _web_checkpoint(false)
		if stored is String and stored == WEB_STORAGE_UNAVAILABLE:
			save_status = "Save storage unavailable. Progress will not survive reopening."
			return
		if stored is String:
			_restore_checkpoint_text(stored)
			return
		# No browser checkpoint yet: accept a legacy filesystem checkpoint.
	if not FileAccess.file_exists(save_path):
		return
	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		save_status = "Save unreadable. Starting a fresh game."
		return
	var contents := file.get_as_text()
	file.close()
	_restore_checkpoint_text(contents)

func _restore_checkpoint_text(contents: String) -> void:
	var parser := JSON.new()
	var parse_error := parser.parse(contents)
	if parse_error == OK and parser.data is Dictionary and daily.restore(parser.data):
		save_status = "Checkpoint resumed."
	else:
		# Do not immediately overwrite the old save on launch: a subsequent
		# deliberate choice creates a new checkpoint.
		save_status = "Invalid save. Starting a fresh game."
		daily.reset()

func _save_checkpoint() -> bool:
	if not saving_enabled:
		return true
	if OS.has_feature("web"):
		# FileAccess's browser filesystem is synchronized asynchronously. A rapid
		# choice followed by reload could restore the previous phase. Store this
		# small phase snapshot synchronously before reporting a saved checkpoint.
		var saved: Variant = _web_checkpoint(true)
		var success: bool = saved is String and saved == WEB_SAVED
		save_status = "Checkpoint saved." if success else "Save failed; progress not saved."
		return success
	# Write a complete temporary checkpoint, then replace the last valid file.
	# During a shift, only the arrival checkpoint is saved. The morning
	# checkpoint is committed after settlement, not while pay is in progress.
	var temp_path := save_path + ".tmp"
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		save_status = "Save failed; progress not saved."
		return false
	file.store_string(JSON.stringify(daily.snapshot()))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp_path))
		save_status = "Save failed; progress not saved."
		return false
	var error := DirAccess.rename_absolute(ProjectSettings.globalize_path(temp_path), ProjectSettings.globalize_path(save_path))
	if error != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp_path))
		save_status = "Save failed; progress not saved."
		return false
	save_status = "Checkpoint saved."
	return true

func _web_checkpoint(write: bool) -> Variant:
	# JSON-encode both strings before embedding them into JavaScript. No save
	# content is executed. Desktop builds never need the Web-only singleton.
	if not Engine.has_singleton("JavaScriptBridge"):
		return WEB_STORAGE_UNAVAILABLE
	var bridge := Engine.get_singleton("JavaScriptBridge")
	var key := JSON.stringify("third-shift:" + save_path)
	# Explicit text acknowledgments avoid depending on boolean marshaling across
	# the bridge. Read the value back before claiming the write succeeded.
	var saved_status := JSON.stringify(WEB_SAVED)
	var unavailable_status := JSON.stringify(WEB_STORAGE_UNAVAILABLE)
	var code: String
	if write:
		var value := JSON.stringify(JSON.stringify(daily.snapshot()))
		code = "(() => { try { const value = %s; window.localStorage.setItem(%s, value); return window.localStorage.getItem(%s) === value ? %s : %s; } catch (_) { return %s; } })()" % [value, key, key, saved_status, unavailable_status, unavailable_status]
	else:
		code = "(() => { try { return window.localStorage.getItem(%s); } catch (_) { return %s; } })()" % [key, unavailable_status]
	return bridge.call("eval", code, true)

func _new_game() -> void:
	if detail_view != null:
		detail_view.close()
		detail_view.visible = false
	confirm_reset = true
	queue_redraw()

func _confirm_new_game() -> void:
	if not confirm_reset or station != null:
		return
	confirm_reset = false
	daily.reset()
	_save_checkpoint()
	queue_redraw()

func _choice_rect(index: int) -> Rect2:
	return Rect2(566, 125 + 115 * index, 370, 106)

func _input(event: InputEvent) -> void:
	if station != null:
		return
	var pointer := Vector2.ZERO
	if event is InputEventMouse:
		pointer = get_global_transform_with_canvas().affine_inverse() * event.position
	if not confirm_reset and detail_view != null and detail_view.handle_input(event,pointer):
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_M:
			Portrait.reduced_motion_enabled = not Portrait.reduced_motion_enabled
			get_viewport().set_input_as_handled()
			return
		if confirm_reset:
			if event.keycode == KEY_ENTER:
				_confirm_new_game()
			elif event.keycode == KEY_ESCAPE:
				confirm_reset = false
				queue_redraw()
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_N:
			_new_game()
			get_viewport().set_input_as_handled()
			return
		if event.keycode >= KEY_1 and event.keycode <= KEY_3:
			var options := daily.choices()
			var index: int = event.keycode - KEY_1
			if index < options.size():
				get_viewport().set_input_as_handled()
				choose_option(str(options[index].get("id", "")))
			return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if event.double_click:
			# The second press must not activate a new scene's button at the
			# same position (for example buying a drink, then instantly sleeping).
			get_viewport().set_input_as_handled()
			return
		var pos: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
		if confirm_reset:
			if RESET_RECT.has_point(pos):
				_confirm_new_game()
			elif CANCEL_RECT.has_point(pos):
				confirm_reset = false
				queue_redraw()
			get_viewport().set_input_as_handled()
			return
		if NEW_GAME_RECT.has_point(pos):
			_new_game()
			get_viewport().set_input_as_handled()
			return
		var options := daily.choices()
		for i in range(options.size()):
			if _choice_rect(i).has_point(pos):
				get_viewport().set_input_as_handled()
				choose_option(str(options[i].get("id", "")))
				return

func _r(x: float, y: float, w: float, h: float, color: Color) -> void:
	draw_rect(Rect2(x, y, w, h), color)

func _outline(box: Rect2, color: Color, width: float = 1.0) -> void:
	draw_rect(box, color, false, width)

func _txt(value: String, x: float, y: float, fs: int = 16, color: Color = TEXT) -> void:
	draw_string(font, Vector2(x, y), value, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)

func _width(value: String, fs: int) -> float:
	return font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x

func _center(value: String, box: Rect2, y: float, fs: int = 16, color: Color = TEXT) -> void:
	_txt(value, box.position.x + (box.size.x - _width(value, fs)) * 0.5, y, fs, color)

func _fit(value: String, max_width: float, fs: int) -> String:
	if _width(value, fs) <= max_width:
		return value
	var clipped := value
	while clipped.length() > 0 and _width(clipped + "…", fs) > max_width:
		clipped = clipped.left(clipped.length() - 1)
	return clipped + "…"

func _wrap(value: String, max_width: float, fs: int, max_lines: int) -> Array[String]:
	var lines: Array[String] = []
	var current := ""
	var words := value.replace("\n", " ").split(" ", false)
	for i in range(words.size()):
		var word := words[i]
		var candidate := word if current.is_empty() else current + " " + word
		if _width(candidate, fs) > max_width and not current.is_empty():
			if lines.size() == max_lines - 1:
				lines.append(_fit(current + " " + word + ("…" if i < words.size() - 1 else ""), max_width, fs))
				return lines
			lines.append(_fit(current, max_width, fs))
			current = word
		else:
			current = candidate
		if i == words.size() - 1 and not current.is_empty():
			lines.append(_fit(current, max_width, fs))
	return lines

func _wrapped(value: String, x: float, first_baseline: float, max_width: float, fs: int, line_height: float, max_lines: int, color: Color) -> void:
	var lines := _wrap(value, max_width, fs, max_lines)
	for i in range(lines.size()):
		_txt(lines[i], x, first_baseline + i * line_height, fs, color)

func _draw() -> void:
	if station != null:
		return
	_r(0, 0, 960, 540, COAL)
	_draw_header()
	_draw_location()
	_draw_choices()
	_draw_footer()
	if confirm_reset:
		_draw_confirmation()

func _draw_header() -> void:
	_r(0, 0, 960, 75, BLACK)
	_r(0, 74, 960, 2, YELLOW.darkened(0.35))
	_r(20, 17, 4, 44, YELLOW)
	_txt("THIRD SHIFT", 34, 39, 27, CREAM)
	_txt("DAY %d  /  %s" % [daily.day, daily.phase_time()], 35, 59, 14, MUTED)
	_txt("MONEY", 485, 29, 12, MUTED)
	_txt("$%d" % daily.money, 485, 55, 22, CREAM)
	_draw_stat("FOCUS", daily.focus, 665, YELLOW)
	_draw_stat("HEALTH", daily.health, 810, GOOD)

func _draw_stat(label: String, value: float, x: float, tint: Color) -> void:
	_txt(label, x, 29, 12, MUTED)
	_txt("%d" % roundi(value), x, 49, 18, TEXT)
	_r(x, 58, 112, 6, STEEL.darkened(0.2))
	_r(x, 58, 112.0 * clampf(value / 100.0, 0, 1), 6, tint)

func _draw_location() -> void:
	_txt(_fit(daily.phase_title(), 376 if detail_view != null and not detail_view.available().is_empty() else 522, 24), 22, 111, 24, CREAM)
	draw_set_transform(Vector2(22, 125))
	if daily.phase in [DailyModel.Phase.BAR, DailyModel.Phase.STORE]:
		location_scene.paint_background(self)
	else:
		DailyArt.paint(self, daily.phase)
	draw_set_transform(Vector2.ZERO)
	_outline(Rect2(21, 124, 524, 268), STEEL, 2)
	_r(22, 402, 522, 126, BLACK)
	_outline(Rect2(22, 402, 522, 126), STEEL)
	var start_y := 424
	if daily.phase == DailyModel.Phase.MORNING and not daily.last_shift.is_empty():
		var result := daily.last_shift
		var pay := int(result.get("total_pay", 0))
		var parts := int(result.get("parts", 0))
		var accuracy := floorf(float(result.get("accuracy", 0)) * 10.0) / 10.0
		_txt("LAST SHIFT   %d PARTS  •  %.1f%% ACCURACY  •  +$%d" % [parts, accuracy, pay], 36, 423, 14, YELLOW)
		start_y = 445
	_wrapped(daily.phase_description(), 36, start_y, 494, 15, 20, 2, TEXT)
	if not daily.feedback.is_empty():
		_wrapped(daily.feedback, 36, 500, 494, 14, 17, 2, CREAM)

func _draw_choices() -> void:
	_txt("What do you do?", 566, 111, 20, CREAM)
	var options := daily.choices()
	for i in range(options.size()):
		var option: Dictionary = options[i]
		var enabled := daily.can_choose(str(option.get("id", "")))
		var box := _choice_rect(i)
		var has_portrait := daily.phase == DailyModel.Phase.MORNING and not Cast.choice_portrait(str(option.get("id", ""))).is_empty()
		var hovered := box.has_point(get_local_mouse_position()) and enabled
		var fill := Color("29363a") if enabled else Color("262b2c")
		if hovered:
			fill = Color("394b45")
		draw_rect(box, fill)
		_outline(box, YELLOW if hovered else (STEEL if enabled else Color("424747")), 2)
		_r(box.position.x + 7, box.position.y + 8, 24, 23, BLACK)
		_center(str(i + 1), Rect2(box.position.x + 7, box.position.y + 8, 24, 23), box.position.y + 25, 16, CREAM if enabled else MUTED)
		_txt(_fit(str(option.get("label", "")), 240 if has_portrait else 316, 17), box.position.x + 39, box.position.y + 26, 17, TEXT if enabled else MUTED)
		_wrapped(str(option.get("description", "")), box.position.x + 13, box.position.y + 48, 270 if has_portrait else 344, 14, 17, 2, CREAM if enabled else MUTED)
		_draw_effects(option, box, enabled)

func _draw_effects(option: Dictionary, box: Rect2, enabled: bool) -> void:
	var price: int = int(option.get("cost", 0))
	var fd := float(option.get("focus_delta", 0.0))
	var hd := float(option.get("health_delta", 0.0))
	var effect_y := box.position.y + 92
	var price_text := "Free" if price == 0 else "$%d" % price
	if not enabled:
		price_text = "Already talked" if bool(option.get("used", false)) else ("Need $%d" % price if daily.money < price else "Unavailable")
	_txt(_fit(price_text, 100, 13), box.position.x + 13, effect_y, 13, CREAM if enabled else LOW)
	if str(option.get("next", "")) == DailyModel.PHASE_KEYS[daily.phase]:
		return # A stat-neutral conversation needs no focus/health clutter.
	var focus_tint := GOOD if fd > 0 else (LOW if fd < 0 else MUTED)
	var health_tint := GOOD if hd > 0 else (LOW if hd < 0 else MUTED)
	_txt("Focus %s" % _signed(fd), box.position.x + 118, effect_y, 13, focus_tint if enabled else MUTED)
	_txt("Health %s" % _signed(hd), box.position.x + 242, effect_y, 13, health_tint if enabled else MUTED)

func _signed(value: float) -> String:
	return "+%d" % roundi(value) if value > 0 else "%d" % roundi(value)

func _draw_footer() -> void:
	_txt("Choose 1–3 / click.  M: %s motion" % ("restore" if Portrait.reduced_motion_enabled else "reduce"), 566, 481, 13, MUTED)
	if saving_enabled and not save_status.is_empty():
		var tint := LOW if save_status.begins_with("Save failed") or save_status.begins_with("Invalid") else MUTED
		_wrapped(save_status, 566, 505, 211, 13, 16, 2, tint)
	draw_rect(NEW_GAME_RECT, BLACK)
	_outline(NEW_GAME_RECT, STEEL)
	_center("New game [N]", NEW_GAME_RECT, NEW_GAME_RECT.position.y + 22, 14, CREAM)

func _draw_confirmation() -> void:
	_r(0, 0, 960, 540, Color(0.07, 0.08, 0.09, 0.86))
	var box := Rect2(236, 175, 488, 208)
	draw_rect(box, BLACK)
	_outline(box, YELLOW, 2)
	_center("Start a new game?", box, 220, 24, CREAM)
	_center("This resets your current day, cash and stats.", box, 252, 15, TEXT)
	_center("Your existing checkpoint will be replaced.", box, 275, 15, MUTED)
	draw_rect(CANCEL_RECT, STEEL)
	_outline(CANCEL_RECT, CREAM)
	_center("Cancel [Esc]", CANCEL_RECT, 341, 16, CREAM)
	draw_rect(RESET_RECT, Color("62483e"))
	_outline(RESET_RECT, LOW)
	_center("Reset [Enter]", RESET_RECT, 341, 16, TEXT)
