extends Control
## Direct room hotspots and a keyboard-equivalent list. The campaign performs
## the action and checkpoint; this view only presents its returned response.
signal activated(id: String)
const Art = preload("res://scripts/detail_art.gd")
const Portrait = preload("res://scripts/character_portrait.gd")
const ROOM := Vector2(22,125)
const LOOK := Rect2(408,82,136,32)
const PANEL := Rect2(558,82,386,384)
const AGAIN := Rect2(574,365,354,39)
const CLOSE := Rect2(574,412,354,38)
const INK := Color("1b2028")
const TEXT := Color("e4e0cc")
const MUTED := Color("a5afa4")
const GOLD := Color("c5a044")
var daily: DailyModel
var looking: bool = false
var response: Dictionary = {}
var focus_index: int = 0
var animation_paused: bool = false
var sound_enabled: bool = true
var _elapsed: float = 10.0
var _animated_id: String = ""
var _room_stamp: String = ""
var _audio: AudioStreamPlayer
var font: Font = ThemeDB.fallback_font

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(960,540)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if daily != null:
		_room_stamp = "%d:%d" % [daily.phase,daily.day]
	_audio = AudioStreamPlayer.new()
	_audio.volume_db = -25.0
	add_child(_audio)

func _process(delta: float) -> void:
	if daily == null:
		return
	var stamp := "%d:%d" % [daily.phase,daily.day]
	if stamp != _room_stamp:
		_room_stamp = stamp
		close()
		_animated_id = ""
	if not animation_paused:
		_elapsed += delta
	queue_redraw()

func is_open() -> bool:
	return looking or not response.is_empty()

func close() -> void:
	looking = false
	response = {}
	focus_index = 0
	queue_redraw()

func available() -> Array:
	if daily == null:
		return []
	return daily.details.items(DailyModel.PHASE_KEYS[daily.phase])

func show_response(result: Dictionary) -> void:
	if result.is_empty():
		return
	response = result.duplicate(true)
	_room_stamp = "%d:%d" % [daily.phase,daily.day]
	looking = false
	focus_index = 0
	_animated_id = str(result["id"])
	_elapsed = 0.0
	if sound_enabled:
		_sound(str(daily.details.item(_animated_id).get("style", "")))
	queue_redraw()

func context() -> Dictionary:
	return {"looking": looking, "response": response.duplicate(true),
		"selected": _animated_id, "sound_enabled": sound_enabled}

func _rect(entry: Dictionary) -> Rect2:
	var a: Array = entry["rect"]
	return Rect2(ROOM + Vector2(a[0],a[1]),Vector2(a[2],a[3]))

func _list_rect(index: int) -> Rect2:
	return Rect2(574,140+index*58,354,47)

func handle_input(event: InputEvent, pos: Vector2) -> bool:
	var items := available()
	if items.is_empty():
		return false
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_M,KEY_F8]:
			return false
		if event.keycode == KEY_I:
			var was_open := is_open()
			close()
			looking = not was_open
			return true
		if is_open():
			if event.keycode == KEY_ESCAPE:
				close()
			elif event.keycode == KEY_S:
				sound_enabled = not sound_enabled
				if not sound_enabled: _audio.stop()
			elif event.keycode in [KEY_TAB,KEY_DOWN,KEY_RIGHT,KEY_UP,KEY_LEFT]:
				var count := items.size()+1 if looking else 2
				var step := -1 if event.keycode in [KEY_UP,KEY_LEFT] or event.shift_pressed else 1
				focus_index = posmod(focus_index+step,count)
			elif event.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
				_activate_focus(items)
			elif looking and event.keycode >= KEY_1 and event.keycode <= KEY_3:
				var index: int = event.keycode-KEY_1
				if index < items.size(): activated.emit(str(items[index]["id"]))
			return true
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if event.double_click:
			return is_open() or LOOK.has_point(pos)
		if is_open():
			if not PANEL.has_point(pos):
				for entry: Dictionary in items:
					if _rect(entry).grow(4).has_point(pos):
						activated.emit(str(entry["id"]))
						return true
			if looking:
				for i in range(items.size()):
					if _list_rect(i).has_point(pos):
						activated.emit(str(items[i]["id"]))
						return true
				if CLOSE.has_point(pos): close()
			else:
				if AGAIN.has_point(pos): activated.emit(str(response["id"]))
				elif CLOSE.has_point(pos): close()
			return true # A modal never clicks through to a purchase or sleep.
		if LOOK.has_point(pos):
			looking = true
			focus_index = 0
			return true
		for entry: Dictionary in items:
			if _rect(entry).grow(4).has_point(pos):
				activated.emit(str(entry["id"]))
				return true
	return false

func _activate_focus(items: Array) -> void:
	if looking:
		if focus_index < items.size(): activated.emit(str(items[focus_index]["id"]))
		else: close()
	elif focus_index == 0:
		activated.emit(str(response["id"]))
	else:
		close()

func _text(value: String, x: float, y: float, pixels: int = 16, color: Color = TEXT) -> void:
	draw_string(font,Vector2(x,y),value,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,color)

func _wrapped(value: String, x: float, y: float, width: float, pixels: int = 17) -> void:
	var line := ""
	var baseline := y
	for paragraph in value.split("\n"):
		for word in paragraph.split(" ",false):
			var next := word if line.is_empty() else line+" "+word
			if font.get_string_size(next,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x > width and not line.is_empty():
				_text(line,x,baseline,pixels)
				baseline += pixels+5
				line = word
			else: line = next
		if not line.is_empty():
			_text(line,x,baseline,pixels)
			baseline += pixels+5
			line = ""

func _button(box: Rect2, label: String, selected: bool) -> void:
	draw_rect(box,Color("35454d") if selected else INK)
	draw_rect(box,GOLD if selected else MUTED,false,2)
	_text(label,box.position.x+13,box.position.y+box.size.y*0.5+6,16)

func _draw() -> void:
	if daily == null:
		return
	var items := available()
	if items.is_empty():
		return
	draw_set_transform(ROOM)
	for entry: Dictionary in items:
		entry["returning"] = daily.details.seen.has(entry["id"]) and int(daily.details.seen[entry["id"]]["first"]) < daily.day
		entry["milestone"] = daily.details.memory.get(entry["id"],0)
		Art.paint(self,entry,daily.details.value(str(entry["id"])),_elapsed if entry["id"] == _animated_id else 10.0,
			not Portrait.reduced_motion_enabled and not animation_paused)
	draw_set_transform(Vector2.ZERO)
	_button(LOOK,"Look around [I]",false)
	if not is_open():
		var mouse := get_local_mouse_position()
		for entry: Dictionary in items:
			var rect := _rect(entry).grow(4)
			if rect.has_point(mouse):
				draw_rect(rect,GOLD,false,2)
				var label: String = entry["label"]
				var label_width := font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+18
				var x := clampf(rect.position.x,24,542-label_width)
				draw_rect(Rect2(x,maxf(128,rect.position.y-24),label_width,23),INK)
				_text(label,x+8,maxf(145,rect.position.y-7),15)
		return
	if looking:
		for i in range(items.size()):
			var target := _rect(items[i]).grow(4)
			draw_rect(target,GOLD,false,2)
			_text(str(i+1),target.position.x+3,target.position.y+16,16)
	draw_rect(PANEL,INK)
	draw_rect(PANEL,GOLD,false,2)
	if looking:
		_text("Look around",574,115,23)
		for i in range(items.size()):
			_button(_list_rect(i),"%d   %s" % [i+1,items[i]["label"]],focus_index == i)
		_button(CLOSE,"Back to the room [Esc]",focus_index == items.size())
	else:
		_text(str(response["label"]),574,115,22)
		_text(str(response["state"]),574,140,14,GOLD)
		_wrapped(str(response["text"]),574,175,350,16)
		_button(AGAIN,str(response["action"]),focus_index == 0)
		_button(CLOSE,"Leave it [Esc]",focus_index == 1)
	_text("Tab / arrows, Enter. S: sound %s" % ("on" if sound_enabled else "off"),574,459,14,MUTED)

func _sound(style: String) -> void:
	if _audio == null:
		return
	# Original quiet synthesized prop ticks. Captions convey the same action.
	var hz := 880.0 if style == "bell" else 190.0
	var data := PackedByteArray()
	var count := 2205
	data.resize(count*2)
	for i in range(count):
		var t := float(i)/22050.0
		var envelope := pow(1.0-float(i)/count,3.0)
		var wave := (sin(TAU*hz*t)+0.3*sin(TAU*hz*1.51*t))*envelope
		data.encode_s16(i*2,int(wave*14000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.data = data
	_audio.stream = stream
	_audio.play()
