extends RefCounted
## Original fixed-grid placeholder illustrations for M2. Each location has a
## distinct silhouette, lighting and period props; all coordinates are local.
const WIDTH := 522
const HEIGHT := 266
const COAL := Color("1b2028")
const NIGHT := Color("34404b")
const STEEL := Color("35454d")
const GREEN := Color("526861")
const BRICK := Color("9a8064")
const CREAM := Color("d2d1ae")
const YELLOW := Color("c5a044")
const EMBER := Color("b65c3b")
const MIST := Color("a6b1b4")
const DARK_WOOD := Color("59483e")
const WOOD := Color("85674e")
const MAROON := Color("683f48")

static func _r(c: CanvasItem, x: float, y: float, w: float, h: float, color: Color) -> void:
	c.draw_rect(Rect2(x, y, w, h), color)

static func _l(c: CanvasItem, x1: float, y1: float, x2: float, y2: float, color: Color, width: float = 2.0) -> void:
	c.draw_line(Vector2(x1, y1), Vector2(x2, y2), color, width, false)

static func _poly(c: CanvasItem, coordinates: PackedVector2Array, color: Color) -> void:
	c.draw_colored_polygon(coordinates, color)

static func _sign(c: CanvasItem, value: String, x: float, y: float, size: int, color: Color) -> void:
	c.draw_string(ThemeDB.fallback_font, Vector2(x, y), value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

static func paint(c: CanvasItem, phase: int) -> void:
	# The phase enum is ordered HOME, COMMUTE, DINER, SHIFT, MORNING, REST.
	match phase:
		0: _kitchen(c)
		1: _commute(c, false)
		2: _diner(c)
		4: _commute(c, true)
		5: _bedroom(c)
		_: _commute(c, false)
	c.draw_rect(Rect2(0, 0, WIDTH, HEIGHT), COAL, false, 2)

static func _kitchen(c: CanvasItem) -> void:
	_r(c, 0, 0, WIDTH, HEIGHT, Color("9a977c"))
	# Old wallpaper above easy-clean lower wall, no structural damage.
	_r(c, 0, 160, WIDTH, 106, Color("776f5a"))
	for xx in range(0, WIDTH, 18):
		_r(c, xx, 8, 2, 152, Color("a5a086"))
	_r(c, 0, 160, WIDTH, 4, DARK_WOOD)
	_poly(c, [Vector2(0, 209), Vector2(522, 209), Vector2(522, 266), Vector2(0, 266)], Color("68655a"))
	for ix in range(0, WIDTH, 32):
		_r(c, ix, 210, 2, 56, Color("867c65"))
	for yy in range(216, HEIGHT, 16):
		_r(c, 0, yy, WIDTH, 2, Color("867c65"))
	# Window at the back: blue evening and quiet detached houses.
	_r(c, 198, 20, 138, 106, DARK_WOOD)
	_r(c, 204, 26, 126, 91, Color("415660"))
	_r(c, 204, 89, 126, 28, Color("2c3940"))
	for xx in [210, 258, 297]:
		_r(c, xx, 67, 25, 30, Color("667173"))
		_poly(c, [Vector2(xx - 7, 67), Vector2(xx + 12, 51), Vector2(xx + 32, 67)], Color("30383b"))
		_r(c, xx + 4, 76, 8, 10, Color("ad935e"))
	_r(c, 264, 26, 4, 91, DARK_WOOD)
	_r(c, 204, 75, 126, 3, DARK_WOOD)
	_r(c, 194, 117, 146, 8, CREAM)
	for xx in [194, 321]:
		for i in range(0, 17, 4):
			_r(c, xx + i, 19, 3, 110, Color("a69d88") if i % 8 == 0 else Color("857f6d"))
	# Worn veneer cabinets, cream laminate, sink.
	_r(c, 340, 20, 182, 91, DARK_WOOD)
	for xx in [345, 405, 465]:
		_r(c, xx, 25, 51, 79, WOOD)
		_r(c, xx + 4, 29, 43, 71, Color("775c47"))
		_r(c, xx + 42, 63, 3, 14, CREAM)
	_r(c, 152, 144, 370, 9, CREAM)
	_r(c, 152, 153, 370, 56, DARK_WOOD)
	for xx in [158, 232, 306, 380, 454]:
		_r(c, xx, 159, 65, 45, WOOD)
		_r(c, xx + 44, 165, 12, 3, CREAM)
	_r(c, 341, 144, 52, 5, STEEL)
	_r(c, 365, 129, 5, 15, MIST)
	_r(c, 365, 129, 11, 4, MIST)
	# Top-freezer fridge and cheap taped shopping list.
	_r(c, 34, 41, 106, 170, Color("b4b1a0"))
	_r(c, 40, 47, 94, 157, Color("d5d0b5"))
	_r(c, 40, 93, 94, 4, Color("999785"))
	_r(c, 120, 77, 5, 29, STEEL)
	_r(c, 120, 107, 5, 28, STEEL)
	_r(c, 51, 113, 24, 34, CREAM)
	for yy in [121, 127, 134, 140]:
		_r(c, 56, yy, 14, 2, Color("9a937b"))
	_r(c, 60, 109, 8, 7, EMBER)
	# Stove, kettle and retro coffee maker.
	_r(c, 410, 145, 95, 64, Color("b3aa8f"))
	_r(c, 410, 141, 95, 15, STEEL)
	for xx in [420, 444, 468, 492]:
		_r(c, xx, 143, 11, 8, COAL)
	_r(c, 426, 167, 66, 30, COAL)
	_r(c, 431, 171, 56, 22, Color("5b6260"))
	_r(c, 438, 129, 17, 13, STEEL)
	_r(c, 443, 122, 7, 7, COAL)
	_r(c, 174, 114, 28, 29, COAL)
	_r(c, 178, 129, 17, 14, Color("68584c"))
	_r(c, 196, 132, 7, 6, Color("b4b5a0"))
	# Table, chair backs, thermos, toast, coffee cup under practical overhead light.
	_r(c, 82, 185, 45, 54, DARK_WOOD)
	_r(c, 87, 190, 35, 18, WOOD)
	_r(c, 90, 229, 4, 32, STEEL)
	_r(c, 116, 229, 4, 32, STEEL)
	_poly(c, [Vector2(105, 208), Vector2(320, 208), Vector2(354, 230), Vector2(79, 230)], Color("b9a17c"))
	_r(c, 80, 230, 273, 6, DARK_WOOD)
	for xx in [95, 332]:
		_r(c, xx, 236, 5, 27, MIST)
	_r(c, 242, 197, 15, 15, CREAM)
	_r(c, 257, 200, 6, 8, CREAM)
	_r(c, 244, 198, 11, 3, DARK_WOOD)
	_r(c, 274, 204, 30, 7, CREAM)
	_r(c, 280, 198, 18, 8, Color("b08e54"))
	_r(c, 147, 177, 24, 33, GREEN)
	_r(c, 150, 171, 18, 8, COAL)
	_r(c, 151, 199, 16, 5, Color("687d72"))

static func _car(c: CanvasItem, x: float, y: float, tint: Color) -> void:
	_r(c, x + 2, y + 20, 80, 15, COAL)
	_r(c, x + 5, y + 14, 74, 15, tint)
	_r(c, x + 23, y + 5, 35, 11, tint)
	_r(c, x + 27, y + 7, 13, 9, NIGHT)
	_r(c, x + 43, y + 7, 13, 9, NIGHT)
	_r(c, x + 5, y + 18, 6, 5, CREAM)
	_r(c, x + 70, y + 18, 9, 5, EMBER)
	for xx in [x + 12, x + 59]:
		_r(c, xx, y + 26, 13, 10, COAL)
		_r(c, xx + 3, y + 28, 7, 5, MIST)

static func _commute(c: CanvasItem, morning: bool) -> void:
	var sky := Color("9aa6ad") if morning else Color("444e62")
	var haze := Color("c0bbb0") if morning else Color("695e6f")
	_r(c, 0, 0, WIDTH, HEIGHT, sky)
	_r(c, 0, 81, WIDTH, 44, haze)
	for xx in [38, 72, 133, 171, 242, 307, 377, 430]:
		_r(c, xx, 67, 4, 70, Color("65706d") if morning else Color("343d43"))
		_r(c, xx - 12, 80, 26, 31, Color("65706d") if morning else Color("343d43"))
	# Large operating brick factory mass, entrance glow, roof vents.
	_r(c, 166, 82, 356, 93, Color("7e7770") if morning else Color("685f59"))
	_r(c, 162, 79, 360, 7, COAL)
	_r(c, 220, 48, 15, 36, STEEL)
	_r(c, 410, 59, 12, 24, STEEL)
	_r(c, 299, 74, 38, 9, STEEL)
	for xx in range(182, 514, 25):
		_r(c, xx, 110, 17, 21, Color("b0a58a") if morning else Color("bfa376"))
		_r(c, xx + 8, 110, 2, 21, STEEL)
	_r(c, 352, 93, 81, 76, Color("a09076"))
	_r(c, 357, 97, 71, 8, Color("5a6569"))
	for xx in [359, 381, 403]:
		_r(c, xx, 113, 18, 46, Color("d6ba7c"))
		_r(c, xx + 8, 113, 2, 46, STEEL)
	_r(c, 346, 163, 91, 6, MIST)
	# Fences and the everyday traffic of a still-functioning plant.
	_r(c, 0, 175, WIDTH, 91, Color("555d61") if morning else Color("343e45"))
	_r(c, 0, 175, WIDTH, 5, MIST.darkened(0.35))
	for xx in range(180, 512, 38):
		_r(c, xx, 154, 3, 30, MIST.darkened(0.45))
	_l(c, 175, 157, 521, 157, MIST.darkened(0.45))
	_l(c, 175, 170, 521, 170, MIST.darkened(0.45))
	for xx in [37, 145, 249, 367, 475]:
		_r(c, xx, 223, 40, 3, Color("bbc0ab").darkened(0.30))
	_car(c, 235, 181, Color("566b67"))
	_car(c, 332, 179, Color("887267"))
	_car(c, 432, 182, Color("777b80"))
	# Modest detached house in front of the industrial neighborhood.
	_r(c, 0, 145, 166, 30, Color("666a58"))
	_r(c, 20, 103, 116, 59, Color("a6a690"))
	_poly(c, [Vector2(10, 106), Vector2(74, 66), Vector2(148, 106)], Color("444649"))
	_r(c, 24, 103, 109, 5, STEEL)
	for yy in range(114, 162, 9):
		_r(c, 23, yy, 110, 2, Color("888c7b"))
	_r(c, 31, 119, 27, 24, Color("464b4b"))
	_r(c, 34, 122, 21, 18, Color("c0b38a") if morning else Color("c4a471"))
	_r(c, 44, 121, 2, 21, STEEL)
	_r(c, 82, 116, 25, 46, Color("585e58"))
	_r(c, 78, 109, 33, 5, GREEN)
	_r(c, 80, 163, 32, 7, MIST)
	_r(c, 75, 170, 42, 6, MIST.darkened(0.3))
	_car(c, 29, 180, Color("8c574e"))
	# Damp patches and tire tracks; nothing collapsed.
	for xx in [13, 117, 198, 289, 439]:
		_r(c, xx, 246, 40, 5, Color("465256"))
	_r(c, 156, 45, 4, 141, COAL)
	_r(c, 149, 45, 18, 4, COAL)
	if not morning:
		_r(c, 148, 49, 18, 3, YELLOW)

static func _diner(c: CanvasItem) -> void:
	_r(c, 0, 0, WIDTH, HEIGHT, Color("a48f72"))
	_r(c, 0, 0, WIDTH, 18, DARK_WOOD)
	_r(c, 0, 155, WIDTH, 111, MAROON)
	for xx in range(0, WIDTH, 28):
		_r(c, xx, 158, 2, 108, Color("7a4650"))
	# Dark storefront windows and round bulbs, warmer than the rest of the night.
	for xx in [14, 126, 238]:
		_r(c, xx, 26, 104, 100, DARK_WOOD)
		_r(c, xx + 5, 31, 94, 90, NIGHT)
		_r(c, xx + 51, 31, 3, 90, DARK_WOOD)
		_r(c, xx + 5, 78, 94, 4, DARK_WOOD)
		_r(c, xx + 12, 86, 24, 11, Color("525d60"))
		_r(c, xx + 70, 59, 12, 30, Color("666b68"))
	for xx in [54, 166, 279, 438]:
		_r(c, xx, 4, 3, 34, COAL)
		_r(c, xx - 13, 37, 29, 7, Color("7a6b4f"))
		_r(c, xx - 10, 45, 23, 4, CREAM)
	# Counter and stools.
	_poly(c, [Vector2(0, 158), Vector2(522, 158), Vector2(522, 176), Vector2(0, 190)], Color("ddc7a2"))
	_r(c, 0, 176, 522, 11, Color("8d8170"))
	_r(c, 0, 187, 522, 6, CREAM)
	for xx in [40, 142, 244, 346, 448]:
		_r(c, xx, 207, 48, 13, COAL)
		_r(c, xx + 2, 204, 44, 11, Color("8b5259"))
		_r(c, xx + 21, 220, 6, 37, MIST)
		_r(c, xx + 8, 256, 32, 4, MIST)
	_r(c, 21, 150, 18, 14, CREAM)
	_r(c, 38, 153, 5, 7, CREAM)
	_r(c, 38, 155, 4, 3, DARK_WOOD)
	_r(c, 88, 147, 16, 18, COAL)
	_r(c, 90, 149, 12, 12, Color("c5b28a"))
	_r(c, 109, 148, 9, 17, Color("b8b8ac"))
	# Waitress at the counter: anonymous, warm but tired.
	_r(c, 237, 64, 34, 38, Color("3d3332"))
	_r(c, 240, 69, 28, 33, Color("bd957e"))
	_r(c, 240, 69, 28, 11, Color("443631"))
	_r(c, 235, 75, 7, 24, Color("443631"))
	_r(c, 248, 83, 3, 3, COAL)
	_r(c, 260, 83, 3, 3, COAL)
	_r(c, 251, 94, 11, 2, Color("855b55"))
	_r(c, 218, 104, 72, 55, Color("8e5c62"))
	_r(c, 234, 105, 37, 54, CREAM)
	_r(c, 218, 116, 11, 40, Color("bd957e"))
	_r(c, 281, 113, 10, 39, Color("bd957e"))
	_r(c, 291, 141, 25, 12, Color("bd957e"))
	# Coffee urn and paper menu board.
	_r(c, 365, 40, 132, 71, DARK_WOOD)
	_r(c, 370, 45, 122, 61, Color("3f4b47"))
	_sign(c, "BREAKFAST", 381, 67, 13, CREAM)
	_sign(c, "COFFEE", 381, 90, 13, CREAM)
	_r(c, 407, 116, 55, 42, COAL)
	_r(c, 414, 120, 40, 28, MIST)
	_r(c, 420, 125, 29, 21, Color("574d44"))
	_r(c, 430, 148, 15, 6, STEEL)
	_r(c, 468, 132, 32, 24, Color("c7baa3"))
	_r(c, 472, 128, 24, 6, CREAM)
	_r(c, 332, 152, 21, 11, CREAM)
	_r(c, 354, 154, 7, 7, CREAM)

static func _bedroom(c: CanvasItem) -> void:
	_r(c, 0, 0, WIDTH, HEIGHT, Color("85817b"))
	_r(c, 0, 192, WIDTH, 74, Color("6b6258"))
	_r(c, 0, 188, WIDTH, 5, DARK_WOOD)
	# The daylight leaking around closed curtains is brighter than the room.
	_r(c, 276, 20, 194, 123, Color("484b4b"))
	_r(c, 281, 25, 184, 114, Color("c3beb0"))
	_r(c, 366, 25, 5, 114, MIST)
	_r(c, 270, 18, 207, 4, DARK_WOOD)
	for xx in range(280, 470, 10):
		_r(c, xx, 25, 8, 119, Color("6e746d") if xx % 20 == 0 else Color("777d75"))
	_r(c, 368, 27, 4, 109, Color("b1b2a1"))
	_r(c, 275, 143, 198, 6, CREAM.darkened(0.2))
	# Cheap dresser, clock radio, folded clothes.
	_r(c, 22, 107, 122, 118, DARK_WOOD)
	for yy in [111, 146, 181]:
		_r(c, 29, yy, 108, 30, WOOD)
		_r(c, 72, yy + 13, 19, 4, MIST)
	_r(c, 42, 84, 55, 22, COAL)
	_r(c, 47, 88, 28, 12, Color("1b2724"))
	_sign(c, "7:22", 48, 99, 10, Color("c3725a"))
	_r(c, 81, 89, 11, 10, STEEL)
	_r(c, 103, 91, 31, 14, GREEN)
	_r(c, 108, 85, 23, 6, Color("798176"))
	# Bed and worn bedspread, intact mattress and pillow.
	_r(c, 175, 122, 31, 116, DARK_WOOD)
	_poly(c, [Vector2(187, 140), Vector2(453, 140), Vector2(504, 187), Vector2(212, 187)], CREAM.darkened(0.17))
	_r(c, 212, 187, 292, 35, Color("a19c8f"))
	_r(c, 212, 222, 292, 12, DARK_WOOD)
	_r(c, 217, 234, 9, 16, DARK_WOOD)
	_r(c, 480, 234, 9, 16, DARK_WOOD)
	_poly(c, [Vector2(285, 143), Vector2(453, 143), Vector2(500, 185), Vector2(322, 185)], GREEN)
	_r(c, 322, 185, 178, 33, Color("4a5b56"))
	_l(c, 321, 154, 460, 181, Color("718078"), 2)
	_l(c, 343, 153, 482, 181, Color("718078"), 2)
	_poly(c, [Vector2(197, 145), Vector2(267, 145), Vector2(289, 164), Vector2(209, 164)], Color("d2cabc"))
	# Work boots next to the bed and a jacket on a hook.
	_r(c, 130, 232, 21, 22, COAL)
	_r(c, 144, 248, 15, 9, DARK_WOOD)
	_r(c, 160, 232, 21, 22, COAL)
	_r(c, 174, 248, 15, 9, DARK_WOOD)
	_r(c, 185, 24, 4, 8, DARK_WOOD)
	_poly(c, [Vector2(170, 36), Vector2(194, 25), Vector2(212, 38), Vector2(222, 90), Vector2(198, 100), Vector2(167, 90)], Color("414e53"))
	_r(c, 189, 30, 3, 66, STEEL)
