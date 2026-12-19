extends Control
## Original temporary presentation for the M1 station prototype. All game state
## and scoring are owned by ShiftModel; this script renders it and routes input.
## Standalone mode remains M1 practice; campaign mode hands completed results back.

signal shift_acknowledged(shift_model: ShiftModel)

var campaign_mode := false
var campaign_arrival_text := "" # Editable arrival / diner response from daily content.
var _acknowledged := false

const COAL := Color("1b2028")
const BLACK := Color("15191d")
const STEEL := Color("35454d")
const GREEN := Color("526861")
const CREAM := Color("d2d1ae")
const YELLOW := Color("c5a044")
const EMBER := Color("b65c3b")
const MIST := Color("a6b1b4")
const TEXT := Color("e4e0cc")
const MUTED := Color("9ba7a3")
const OK := Color("84b68c")
const LOW := Color("dc8b67")
const BOLT_POS := [Vector2(224, 242), Vector2(454, 242), Vector2(224, 336), Vector2(454, 336)]
const BREAK_BUTTON := Rect2(674, 410, 258, 42)
const PAUSE_BUTTON := Rect2(674, 459, 258, 42)
const START_BUTTON := Rect2(343, 363, 274, 48)
const RESUME_BUTTON := Rect2(343, 324, 274, 48)
const RESULT_BUTTON := Rect2(343, 430, 274, 48)
const FRAME := Rect2(18, 88, 638, 356)
const Portrait = preload("res://scripts/character_portrait.gd")
const Cast = preload("res://scripts/character_catalog.gd")

var model: ShiftModel = ShiftModel.new()
var selected := 0
var source := "" # Only the input that began a wrench hold is allowed to release it.
var font: Font = ThemeDB.fallback_font
var break_portrait: Control
var _showed_break: bool = false

func _ready() -> void:
	# A single fixed logical frame fits letterboxed at any supported aspect ratio.
	# Only the model advances simulation clocks.
	model.reset()
	break_portrait = Portrait.new()
	break_portrait.set_character(Cast.break_actor())
	break_portrait.position = Vector2(290, 142)
	break_portrait.size = Vector2(128, 128)
	break_portrait.smoking = true
	break_portrait.visible = false
	add_child(break_portrait)
	queue_redraw()

func _process(delta: float) -> void:
	model.advance(delta)
	if model.active_bolt < 0:
		source = ""
	var on_break: bool = model.phase == ShiftModel.Phase.BREAK
	break_portrait.visible = on_break and not model.paused
	break_portrait.animation_paused = model.paused
	if on_break and not _showed_break:
		break_portrait.play_smoke()
	_showed_break = on_break
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(model):
		if model.phase == ShiftModel.Phase.WORK or model.phase == ShiftModel.Phase.BREAK:
			model.cancel_hold()
			source = ""
			model.set_paused(true)

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.echo:
			return
		if event.pressed:
			if event.keycode == KEY_M:
				Portrait.reduced_motion_enabled = not Portrait.reduced_motion_enabled
				get_viewport().set_input_as_handled()
				return
			if event.keycode == KEY_ENTER:
				if model.phase == ShiftModel.Phase.RESULTS:
					_acknowledge_results()
					return
				if model.phase == ShiftModel.Phase.READY:
					_begin_shift()
					return
				if model.paused:
					_toggle_pause()
					return
			if event.keycode == KEY_P or event.keycode == KEY_ESCAPE:
				_toggle_pause()
				return
			if event.keycode == KEY_B:
				_take_break()
				return
			if model.phase == ShiftModel.Phase.WORK and not model.paused:
				if event.keycode >= KEY_1 and event.keycode <= KEY_4 and model.active_bolt < 0:
					selected = event.keycode - KEY_1
				elif event.keycode == KEY_SPACE:
					_start_hold(selected, "keyboard")
		elif event.keycode == KEY_SPACE and source == "keyboard":
			_end_hold()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not event.pressed:
			if source == "mouse":
				_end_hold()
			return
		var pos: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
		if model.phase == ShiftModel.Phase.READY:
			if START_BUTTON.has_point(pos):
				_begin_shift()
		elif model.phase == ShiftModel.Phase.RESULTS:
			if RESULT_BUTTON.has_point(pos):
				_acknowledge_results()
		elif model.paused:
			if RESUME_BUTTON.has_point(pos):
				_toggle_pause()
		elif model.phase == ShiftModel.Phase.WORK:
			if BREAK_BUTTON.has_point(pos):
				_take_break()
			elif PAUSE_BUTTON.has_point(pos):
				_toggle_pause()
			else:
				for idx in range(BOLT_POS.size()):
					if Rect2(BOLT_POS[idx] - Vector2(35, 35), Vector2(70, 70)).has_point(pos):
						_start_hold(idx, "mouse")
						break
		elif model.phase == ShiftModel.Phase.BREAK and PAUSE_BUTTON.has_point(pos):
			_toggle_pause()

func _acknowledge_results() -> void:
	if not campaign_mode:
		_begin_shift()
		return
	if _acknowledged or model.phase != ShiftModel.Phase.RESULTS:
		return
	_acknowledged = true
	# Do not route the result click into a newly visible morning option.
	get_viewport().set_input_as_handled()
	shift_acknowledged.emit(model)

func _begin_shift() -> void:
	_acknowledged = false
	model.reset()
	selected = 0
	source = ""
	model.start()

func _start_hold(index: int, from: String) -> void:
	if source != "":
		return
	selected = index
	if model.begin_hold(index):
		source = from

func _end_hold() -> void:
	var before := model.completed_parts
	var was := model.active_bolt
	model.release_hold()
	source = ""
	# Select the next available bolt for keyboard players; number keys allow
	# deliberate selection in any order. Never silently change active targets.
	if model.completed_parts > before:
		selected = 0
	elif was >= 0 and model.bolts[was] != -1:
		for offset in range(1, BOLT_POS.size() + 1):
			var next := (was + offset) % BOLT_POS.size()
			if model.bolts[next] == -1:
				selected = next
				break

func _toggle_pause() -> void:
	if model.phase != ShiftModel.Phase.WORK and model.phase != ShiftModel.Phase.BREAK:
		return
	if not model.paused:
		model.cancel_hold()
		source = ""
	model.set_paused(not model.paused)

func _take_break() -> void:
	if model.phase == ShiftModel.Phase.WORK and not model.paused and not model.break_used and model.active_bolt < 0:
		if model.start_break():
			source = ""

# Small explicit drawing helpers, avoiding imported fonts or artwork. The shop's
# low-value geometric background is separate from the high-contrast interaction.
func _rect(x: float, y: float, w: float, h: float, color: Color) -> void:
	draw_rect(Rect2(x, y, w, h), color)

func _outline(box: Rect2, color: Color, width: float = 1.0) -> void:
	draw_rect(box, color, false, width)

func _txt(value: String, x: float, y: float, fs: int = 16, color: Color = TEXT) -> void:
	draw_string(font, Vector2(x, y), value, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)

func _center(value: String, box: Rect2, y: float, fs: int = 16, color: Color = TEXT) -> void:
	draw_string(font, Vector2(box.position.x, y), value, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, fs, color)

func _right(value: String, x: float, y: float, fs: int = 16, color: Color = TEXT) -> void:
	var width := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	_txt(value, x - width, y, fs, color)

func _line(a: Vector2, b: Vector2, color: Color, width: float = 2.0) -> void:
	draw_line(a, b, color, width, false)

func _panel(box: Rect2, fill: Color = BLACK, accent: Color = STEEL) -> void:
	draw_rect(box, fill)
	_outline(box, accent, 2)

func _button(box: Rect2, label: String, enabled: bool = true, primary: bool = false) -> void:
	var hovered := enabled and box.has_point(get_local_mouse_position())
	var fill := Color("2b3539") if enabled else Color("262b2c")
	var border := YELLOW if primary or hovered else Color("53605b")
	if hovered:
		fill = Color("424d42")
	if not enabled:
		border = Color("444b48")
	_panel(box, fill, border)
	_rect(box.position.x + 3, box.position.y + 3, box.size.x - 6, 2, border.darkened(0.35))
	_center(label, box, box.position.y + box.size.y * 0.5 + 6, 16, TEXT if enabled else MUTED)

func _display_accuracy() -> float:
	# Truncate rather than round at the reward boundary; 84.99% is not 85%.
	return floorf(model.accuracy() * 10.0) / 10.0

func _clock(value: float) -> String:
	var secs := maxi(0, ceili(value))
	return "%02d:%02d" % [secs / 60, secs % 60]

func _draw() -> void:
	_rect(0, 0, 960, 540, COAL)
	_draw_header()
	_draw_factory()
	_draw_workbench()
	_draw_status()
	_draw_footer()
	if model.phase == ShiftModel.Phase.READY:
		_draw_ready()
	elif model.phase == ShiftModel.Phase.RESULTS:
		_draw_results()
	elif model.paused:
		_draw_pause()
	elif model.phase == ShiftModel.Phase.BREAK:
		_draw_break()

func _draw_header() -> void:
	_rect(0, 0, 960, 72, BLACK)
	_rect(0, 70, 960, 2, YELLOW.darkened(0.35))
	_rect(18, 18, 4, 36, YELLOW)
	_txt("THIRD SHIFT", 34, 41, 28, CREAM)
	_txt("FLINT, MICHIGAN   /   ENGINE ASSEMBLY", 36, 58, 12, MUTED)
	_txt("STATION 04", 674, 30, 13, MUTED)
	_txt("NIGHT CREW", 674, 49, 18, CREAM)
	_rect(835, 17, 103, 42, Color("29342e"))
	_outline(Rect2(835, 17, 103, 42), GREEN, 2)
	_center(_clock(model.remaining), Rect2(835, 17, 103, 42), 46, 25, YELLOW if model.remaining <= 15 else CREAM)

func _draw_factory() -> void:
	# Pixel cluster silhouettes, not a reconstruction of a specific plant.
	_panel(FRAME, Color("293537"), Color("4d5b59"))
	_rect(20, 90, 634, 92, Color("303c40"))
	_rect(20, 90, 634, 18, Color("202b31"))
	for n in range(5):
		var x := 28 + n * 125
		_rect(x, 109, 6, 77, Color("485653"))
		_rect(x + 4, 111, 3, 73, Color("607069"))
		_line(Vector2(x, 109), Vector2(x + 105, 150), Color("3b494a"), 4)
		_rect(x + 18, 111, 78, 4, Color("969781"))
		_rect(x + 30, 115, 54, 2, Color("c0c0a1"))
		_rect(x + 19, 151, 60, 29, Color("293333"))
		_rect(x + 20, 154, 57, 4, Color("485b53"))
		_rect(x + 25, 164, 4, 6, Color("72826c"))
	_rect(20, 182, 634, 30, Color("242e30"))
	for n in range(14):
		_rect(26 + n * 45, 202, 25, 3, Color("39474a"))
	_rect(20, 210, 634, 5, Color("586762"))
	_rect(20, 216, 634, 194, Color("3b494b"))
	for n in range(5):
		_rect(33 + n * 127, 220, 32, 178, Color("303b3c"))
	# Some shop details: parts bin, shop notice and old equipment housing.
	_rect(34, 231, 82, 91, Color("28332f"))
	_rect(38, 235, 74, 69, GREEN)
	_rect(38, 235, 74, 8, Color("829286"))
	_rect(47, 253, 56, 38, Color("45564c"))
	_rect(50, 261, 20, 12, Color("77817a"))
	_rect(76, 254, 18, 18, Color("636f67"))
	_rect(36, 305, 78, 17, Color("232d2a"))
	_rect(42, 309, 65, 11, CREAM.darkened(0.3))
	_txt("PARTS", 50, 318, 10, BLACK)
	_rect(573, 230, 64, 106, Color("242c2d"))
	_rect(579, 237, 52, 48, Color("475a52"))
	_rect(582, 240, 46, 19, Color("263c32"))
	_txt("RUN", 591, 254, 11, OK)
	_rect(587, 268, 9, 8, Color("879b5c"))
	_rect(603, 268, 9, 8, Color("925440"))
	_rect(579, 289, 52, 8, Color("718075"))
	_rect(579, 303, 52, 29, Color("394640"))
	# Foreground conveyor with old painted safety frame.
	_rect(20, 373, 634, 50, Color("293335"))
	for n in range(23):
		var x := 27 + n * 28
		_rect(x, 386, 23, 18, Color("56635e"))
		_rect(x + 1, 386, 21, 3, Color("687874"))
	_rect(20, 419, 634, 21, Color("816b35"))
	_rect(20, 419, 634, 4, YELLOW)
	for n in range(18):
		_rect(26 + n * 36, 430, 14, 8, Color("323333"))
	_txt("LINE A  /  FIXTURE 04", 36, 174, 13, CREAM.darkened(0.17))

func _draw_workbench() -> void:
	# The fixture is a distinct, brighter high-contrast work area.
	_rect(138, 202, 398, 180, Color("252c2c"))
	_rect(148, 208, 380, 172, Color("8a743b"))
	_rect(148, 208, 380, 6, YELLOW)
	_rect(157, 215, 362, 151, Color("343e3b"))
	_rect(180, 214, 317, 154, Color("20292b"))
	_rect(190, 218, 297, 144, Color("647370"))
	_rect(198, 226, 281, 126, Color("a0a9a0"))
	_rect(198, 226, 281, 6, Color("c0c8b7"))
	_rect(198, 347, 281, 5, Color("66736d"))
	_rect(255, 242, 168, 94, Color("798880"))
	_rect(267, 252, 144, 74, Color("4b5c58"))
	_rect(273, 256, 132, 66, Color("8b9b8e"))
	for n in range(6):
		var x := 279 + n * 21
		_rect(x, 262, 12, 54, Color("52675f"))
		_rect(x, 262, 4, 54, Color("b6beab"))
	_rect(284, 280, 110, 20, Color("566760"))
	_center("COVER A", Rect2(284, 280, 110, 20), 295, 13, CREAM)
	# Clamp blocks and a parked pneumatic driver.
	_rect(144, 270, 37, 40, Color("2a3030"))
	_rect(151, 276, 27, 24, YELLOW.darkened(0.18))
	_rect(497, 270, 37, 40, Color("2a3030"))
	_rect(501, 276, 26, 24, YELLOW.darkened(0.18))
	_draw_air_tool()
	for idx in range(BOLT_POS.size()):
		_draw_bolt(idx)
	# Work counter stamped on the fixture frame (same count as HUD).
	_rect(274, 367, 128, 16, Color("272f2c"))
	_center("NEXT: %03d" % (model.completed_parts + 1), Rect2(274, 367, 128, 16), 380, 12, CREAM)

func _octagon(center: Vector2, radius: float) -> PackedVector2Array:
	var corner := radius * 0.55
	return PackedVector2Array([
		center + Vector2(-corner, -radius), center + Vector2(corner, -radius),
		center + Vector2(radius, -corner), center + Vector2(radius, corner),
		center + Vector2(corner, radius), center + Vector2(-corner, radius),
		center + Vector2(-radius, corner), center + Vector2(-radius, -corner)])

func _draw_bolt(idx: int) -> void:
	var pos: Vector2 = BOLT_POS[idx]
	var bolt: int = model.bolts[idx]
	var hover: bool = Rect2(pos - Vector2(35, 35), Vector2(70, 70)).has_point(get_local_mouse_position())
	var available: bool = model.phase == ShiftModel.Phase.WORK and not model.paused and bolt == -1
	var active: bool = model.active_bolt == idx
	var accent := YELLOW if active or (available and (selected == idx or hover)) else CREAM.darkened(0.4)
	if bolt == 1:
		accent = OK
	elif bolt == 0:
		accent = LOW
	_rect(pos.x - 29, pos.y - 29, 58, 58, Color("515e57"))
	_outline(Rect2(pos - Vector2(29, 29), Vector2(58, 58)), accent, 3 if selected == idx and available else 1.5)
	draw_colored_polygon(_octagon(pos, 18), Color("343c38"))
	draw_colored_polygon(_octagon(pos, 14), accent.darkened(0.15))
	draw_colored_polygon(_octagon(pos, 9), Color("272f2b"))
	if bolt == 1:
		_line(pos + Vector2(-6, 0), pos + Vector2(-1, 6), OK, 3)
		_line(pos + Vector2(-1, 6), pos + Vector2(8, -6), OK, 3)
	elif bolt == 0:
		_line(pos + Vector2(-5, -5), pos + Vector2(5, 5), LOW, 3)
		_line(pos + Vector2(-5, 5), pos + Vector2(5, -5), LOW, 3)
	elif active:
		draw_colored_polygon(_octagon(pos, 10), YELLOW)
		_line(pos + Vector2(-6, -6), pos + Vector2(6, 6), BLACK, 3)
	_rect(pos.x - 27, pos.y - 27, 17, 15, BLACK)
	_txt(str(idx + 1), pos.x - 24, pos.y - 15, 11, CREAM)

func _draw_air_tool() -> void:
	var base := Vector2(561, 345)
	if model.active_bolt >= 0:
		base = BOLT_POS[model.active_bolt] + Vector2(31, 26)
		# Socket head is close to the active bolt, without obscuring it.
		_line(base + Vector2(-21, -19), base + Vector2(-32, -26), MIST, 7)
	var hose_end := Vector2(648, 355)
	var along := base + Vector2(13, 30)
	_line(hose_end, Vector2(637, 388), Color("15191d"), 5)
	_line(Vector2(637, 388), along + Vector2(8, 8), Color("15191d"), 5)
	_line(along + Vector2(8, 8), along, Color("15191d"), 5)
	_rect(base.x - 20, base.y - 13, 43, 21, BLACK)
	_rect(base.x - 19, base.y - 12, 41, 14, MIST.darkened(0.2))
	_rect(base.x - 16, base.y - 12, 29, 4, MIST)
	_rect(base.x - 18, base.y + 2, 34, 5, STEEL)
	_rect(base.x + 4, base.y + 6, 17, 25, BLACK)
	_rect(base.x + 6, base.y + 6, 13, 21, GREEN)
	_rect(base.x + 5, base.y + 9, 5, 15, YELLOW.darkened(0.35))

func _draw_status() -> void:
	_panel(Rect2(674, 88, 258, 142), BLACK)
	_txt("PARTS SHIPPED", 687, 108, 13, MUTED)
	_txt("%03d" % model.completed_parts, 686, 151, 39, CREAM)
	var quota: int = model.result().quota
	_right("/ %d" % quota, 918, 151, 22, MUTED)
	var part_ratio := clampf(float(model.completed_parts) / maxf(quota, 1.0), 0.0, 1.0)
	_rect(687, 162, 232, 10, STEEL)
	_rect(687, 162, floor(232.0 * part_ratio), 10, YELLOW)
	_txt("Quota", 687, 192, 13, MUTED)
	_right("MET" if model.completed_parts >= quota else "%d TO GO" % maxi(0, quota - model.completed_parts), 918, 192, 14, OK if model.completed_parts >= quota else CREAM)
	_txt("Production comes first", 687, 213, 13, CREAM)
	_panel(Rect2(674, 239, 258, 79), BLACK)
	_txt("QUALITY  /  SHIPPED BOLTS", 687, 258, 12, MUTED)
	_txt("%.1f%%" % _display_accuracy(), 686, 294, 28, CREAM)
	var quality_target: float = model.result().quality_threshold
	_right("%0.0f%% target" % quality_target, 918, 284, 13, MUTED)
	_right("%d/%d correct" % [model.correct_bolts, model.shipped_bolts], 918, 302, 12, MUTED)
	_panel(Rect2(674, 327, 258, 75), BLACK)
	_draw_stat("FOCUS", model.focus, 687, 347, YELLOW)
	_draw_stat("HEALTH", model.health, 687, 380, OK)
	var can_break: bool = model.phase == ShiftModel.Phase.WORK and not model.break_used and not model.paused and model.active_bolt < 0
	var break_label := "BREAK USED" if model.break_used else "B  /  TAKE A SMOKE BREAK"
	_button(BREAK_BUTTON, break_label, can_break)
	_button(PAUSE_BUTTON, "P  /  PAUSE" if not model.paused else "PAUSED", model.phase == ShiftModel.Phase.WORK or model.phase == ShiftModel.Phase.BREAK)

func _draw_stat(label: String, value: float, x: float, y: float, color: Color) -> void:
	_txt(label, x, y, 12, MUTED)
	_right("%d%%" % roundi(value), 918, y, 14, CREAM)
	_rect(x, y + 4, 232, 8, STEEL)
	_rect(x, y + 4, floor(232.0 * clampf(value / 100.0, 0.0, 1.0)), 8, color)

func _draw_footer() -> void:
	var gauge := Rect2(30, 461, 358, 17)
	_txt("TORQUE", 30, 455, 13, MUTED)
	var target := model.target_seconds()
	var tolerance := model.tolerance_seconds()
	var span := maxf(target * 1.75, target + tolerance + 0.25)
	var win_a := clampf((target - tolerance) / span, 0.0, 1.0)
	var win_b := clampf((target + tolerance) / span, 0.0, 1.0)
	draw_rect(gauge, BLACK)
	_rect(gauge.position.x, gauge.position.y, gauge.size.x * clampf(model.minimum_seconds() / span, 0.0, 1.0), gauge.size.y, STEEL)
	_rect(gauge.position.x + gauge.size.x * win_a, gauge.position.y, gauge.size.x * (win_b - win_a), gauge.size.y, GREEN)
	var middle := gauge.position.x + gauge.size.x * clampf(target / span, 0.0, 1.0)
	_rect(middle - 1, gauge.position.y, 3, gauge.size.y, CREAM)
	var held := clampf(model.held_seconds / span, 0.0, 1.0)
	if model.active_bolt >= 0:
		var marker := clampf(gauge.position.x + gauge.size.x * held, gauge.position.x + 3, gauge.end.x - 3)
		_rect(marker - 3, gauge.position.y - 3, 6, gauge.size.y + 6, YELLOW)
	_outline(gauge, Color("7e8d80"), 1)
	_txt("RELEASE IN GREEN", 30, 495, 12, OK)
	_right("Focus changes tolerance", 388, 495, 12, MUTED)
	var status := "Select a bolt" if model.feedback.is_empty() else model.feedback
	var display := status
	if font.get_string_size(display, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x > 248.0:
		# Avoid overlap if future dialogue has a long feedback line.
		while display.length() > 0 and font.get_string_size(display + "…", HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x > 248.0:
			display = display.left(-1)
		display += "…"
	_txt("WRENCH  /  STATUS", 410, 455, 12, MUTED)
	_txt(display, 410, 475, 14, CREAM)
	_txt("Bolt %d selected" % (selected + 1), 410, 495, 12, MUTED)
	_rect(18, 508, 914, 1, Color("465451"))
	_txt("1–4 select   ·   Hold SPACE / mouse button to tighten   ·   Release in green", 30, 527, 13, CREAM)
	_right("P pause  /  B break", 920, 527, 12, MUTED)

func _shade_and_panel(box: Rect2) -> void:
	_rect(0, 72, 960, 468, Color(0.035, 0.045, 0.055, 0.83))
	_panel(box, Color("202a2b"), Color("637169"))
	_rect(box.position.x + 2, box.position.y + 2, box.size.x - 4, 4, YELLOW)

func _wrap_arrival(value: String, max_width: float) -> PackedStringArray:
	var lines := PackedStringArray()
	var line := ""
	for word in value.split(" ", false):
		var candidate := word if line.is_empty() else line + " " + word
		if not line.is_empty() and font.get_string_size(candidate, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x > max_width:
			lines.append(line)
			line = word
		else:
			line = candidate
	if not line.is_empty():
		lines.append(line)
	return lines

func _draw_ready() -> void:
	var box := Rect2(235, 125, 490, 310)
	if campaign_mode:
		box = Rect2(215, 91, 530, 344)
	_shade_and_panel(box)
	_center("ENGINE ASSEMBLY", box, 135 if campaign_mode else 173, 28, CREAM)
	_center("OVERNIGHT SHIFT  /  FLINT, MI", box, 157 if campaign_mode else 198, 13, MUTED)
	if campaign_mode and not campaign_arrival_text.is_empty():
		# The diner response/arrival line is readable before clocking in.
		var lines := _wrap_arrival(campaign_arrival_text, box.size.x - 42)
		for index in range(mini(lines.size(), 3)):
			var line := lines[index]
			if index == 2 and lines.size() > 3:
				line += "…"
			_center(line, box, 177 + 16 * index, 14, TEXT)
	_center("Fast work pays. Accurate work earns the bonus.", box, 231, 16, TEXT)
	_center("1–4 to select a bolt, hold SPACE to tighten.", box, 260, 15, CREAM)
	_center("Or click and hold directly on a bolt.", box, 281, 15, CREAM)
	_center("Release as the torque marker enters the green zone.", box, 303, 15, OK)
	_center("Four bolts ship one part. One smoke break is available.", box, 328, 14, MUTED)
	_button(START_BUTTON, "ENTER  /  CLOCK IN", true, true)

func _draw_pause() -> void:
	var box := Rect2(260, 187, 440, 210)
	_shade_and_panel(box)
	_center("SHIFT PAUSED", box, 236, 27, CREAM)
	_center("The line clock and break clock are stopped.", box, 273, 15, MUTED)
	_center("Any unfinished wrench hold was cancelled.", box, 296, 15, CREAM)
	_button(RESUME_BUTTON, "ENTER / P  ·  RESUME", true, true)

func _draw_break() -> void:
	# Cold side door; the same player portrait rig used in the cast preview.
	var box := Rect2(120, 122, 520, 306)
	_shade_and_panel(box)
	_rect(131, 135, 498, 152, Color("27333c"))
	_rect(131, 235, 498, 52, Color("374242"))
	_rect(131, 141, 160, 94, Color("464a47"))
	for n in range(7):
		_rect(131, 143 + n * 13, 160, 2, Color("383d3a"))
	_rect(160, 147, 70, 88, Color("252a28"))
	_rect(164, 151, 62, 84, Color("74704e"))
	_rect(172, 158, 46, 71, Color("a69a67"))
	_rect(227, 144, 25, 4, CREAM)
	_rect(231, 148, 17, 3, YELLOW)
	for n in range(8):
		_rect(325 + n * 39, 224, 3, 39, Color("5c6866"))
	_line(Vector2(322, 235), Vector2(629, 235), Color("5c6866"), 3)
	_txt("SIDE DOOR", 146, 275, 12, MUTED)
	_right("BREAK: %ds" % ceili(model.break_remaining), 610, 275, 16, YELLOW)
	_center("SMOKE BREAK", box, 310, 18, CREAM)
	var line: String = model.break_dialogue
	_center("“%s”" % line, box, 341, 19, TEXT)
	_center("Focus recovers, health falls; the line clock keeps running.", box, 371, 14, MUTED)
	_center("Return to the station automatically when the break ends.", box, 398, 14, CREAM)

func _draw_results() -> void:
	var box := Rect2(207, 100, 546, 397)
	_shade_and_panel(box)
	_center("SHIFT COMPLETE", box, 146, 28, CREAM)
	_center("ASSEMBLY LINE  /  END OF SHIFT", box, 168, 12, MUTED)
	var r := model.result()
	_txt("Parts shipped", 240, 201, 15, MUTED)
	_txt("%d / %d" % [model.completed_parts, r.quota], 240, 233, 27, CREAM)
	_txt("Accuracy", 490, 201, 15, MUTED)
	_txt("%.1f%% / %.0f%%" % [_display_accuracy(), float(r.quality_threshold)], 490, 233, 27, CREAM)
	_rect(239, 247, 480, 1, Color("526861"))
	_txt("Base pay", 240, 274, 15, MUTED)
	_right("$%s" % str(r.base_pay), 718, 274, 17, TEXT)
	_txt("Production pay", 240, 300, 15, CREAM)
	_right("$%s" % str(r.production_pay), 718, 300, 18, CREAM)
	_txt("Quality bonus", 240, 326, 15, MUTED)
	_right("$%s" % str(r.quality_bonus), 718, 326, 18, OK if float(r.quality_bonus) > 0 else MUTED)
	var eligibility := "Both production quota and quality target met." if float(r.quality_bonus) > 0 else "Bonus requires both the quota and the quality target."
	_txt(eligibility, 240, 348, 13, OK if float(r.quality_bonus) > 0 else MUTED)
	_rect(239, 358, 480, 1, Color("526861"))
	_txt("TOTAL PAY", 240, 387, 17, CREAM)
	_right("$%s" % str(r.total_pay), 718, 394, 31, YELLOW)
	_txt("Focus %d%%  ·  Health %d%%" % [roundi(model.focus), roundi(model.health)], 240, 414, 14, MUTED)
	_button(RESULT_BUTTON, "ENTER  /  CONTINUE TO MORNING" if campaign_mode else "ENTER  /  PLAY ANOTHER SHIFT", true, true)
